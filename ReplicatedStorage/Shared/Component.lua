local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Promise = require(script.Parent.Promise)
local Signal = require(script.Parent.Signal)
local Symbol = require(script.Parent.Symbol)
local Trove = require(script.Parent.Trove)

local isServer = RunService:IsServer()
local v = { workspace, game:GetService("Players") }

local symbol = Symbol("Ancestors")
local symbol2 = Symbol("InstancesToComponents")
local symbol3 = Symbol("LockConstruct")
local symbol4 = Symbol("Components")
local symbol5 = Symbol("Trove")
local symbol6 = Symbol("Extensions")
local symbol7 = Symbol("ActiveExtensions")
local symbol8 = Symbol("Starting")
local symbol9 = Symbol("Started")

local count = 0
local function NextRenderName() -- 1 equivalent call inferred from this helper
	count += 1
	return "ComponentRender" .. tostring(count)
end

local function InvokeExtensionFn(p, p2: string)
	for _, v2 in ipairs(p[symbol7]) do
		local v3 = v2[p2]

		if type(v3) == "function" then
			v3(p)
		end
	end
end

local function ShouldConstruct(self): boolean
	for _, v2 in ipairs(self[symbol7]) do
		local shouldConstruct = v2.ShouldConstruct

		if type(shouldConstruct) == "function" and not shouldConstruct(self) then
			return false
		end
	end

	return true
end

local function GetActiveExtensions(self, list)
	local result = table.create(#list)
	local flag = true

	for _, item in ipairs(list) do
		local shouldExtend = item.ShouldExtend

		if type(shouldExtend) ~= "function" or shouldExtend(self) then
			table.insert(result, item)
		else
			flag = false
		end
	end

	return if flag then list else result
end

local Component = {}
Component.__index = Component

function Component.new(data)
	local class = {}
	class.__index = class
	function class.__tostring()
		return "Component<" .. data.Tag .. ">"
	end

	class[symbol] = data.Ancestors or v
	class[symbol2] = {}
	class[symbol4] = {}
	class[symbol3] = {}
	class[symbol5] = Trove.new()
	class[symbol6] = data.Extensions or {}
	class[symbol9] = false
	class.Tag = data.Tag
	class.Started = class[symbol5]:Construct(Signal)
	class.Stopped = class[symbol5]:Construct(Signal)
	setmetatable(class, Component)
	class:_setup()
	return class
end

function Component._instantiate(p, instance)
	local self = setmetatable({}, p)
	self.Instance = instance
	self[symbol7] = GetActiveExtensions(self, p[symbol6])

	if not ShouldConstruct(self) then
		return nil
	end

	InvokeExtensionFn(self, "Constructing")

	if type(self.Construct) == "function" then
		self:Construct()
	end

	InvokeExtensionFn(self, "Constructed")
	return self
end

function Component:_setup()
	local v2 = {}

	local function StartComponent(object)
		object[symbol8] = coroutine.running()

		InvokeExtensionFn(object, "Starting")

		object:Start()

		if object[symbol8] == nil then
			return
		end

		InvokeExtensionFn(object, "Started")

		local v3 = typeof(object.HeartbeatUpdate) == "function"
		local v4 = typeof(object.SteppedUpdate) == "function"
		local v5 = typeof(object.RenderSteppedUpdate) == "function"

		if v3 then
			object._heartbeatUpdate = RunService.Heartbeat:Connect(function(dt)
				object:HeartbeatUpdate(dt)
			end)
		end

		if v4 then
			object._steppedUpdate = RunService.Stepped:Connect(function(_, dt)
				object:SteppedUpdate(dt)
			end)
		end

		if v5 and not isServer then
			if object.RenderPriority then
				object._renderName = NextRenderName() -- inferred equivalent call
				RunService:BindToRenderStep(object._renderName, object.RenderPriority, function(p)
					object:RenderSteppedUpdate(p)
				end)
			else
				object._renderSteppedUpdate = RunService.RenderStepped:Connect(function(dt)
					object:RenderSteppedUpdate(dt)
				end)
			end
		end

		object[symbol9] = true
		object[symbol8] = nil

		self.Started:Fire(object)
	end

	local function StopComponent(object)
		if object[symbol8] then
			local v3 = object[symbol8]

			if coroutine.status(v3) == "normal" then
				task.defer(function()
					pcall(function()
						task.cancel(v3)
					end)
				end)
			else
				pcall(function()
					task.cancel(v3)
				end)
			end

			object[symbol8] = nil
		end

		if object._heartbeatUpdate then
			object._heartbeatUpdate:Disconnect()
		end

		if object._steppedUpdate then
			object._steppedUpdate:Disconnect()
		end

		if object._renderSteppedUpdate then
			object._renderSteppedUpdate:Disconnect()
		elseif object._renderName then
			RunService:UnbindFromRenderStep(object._renderName)
		end

		InvokeExtensionFn(object, "Stopping")
		object:Stop()
		InvokeExtensionFn(object, "Stopped")
		self.Stopped:Fire(object)
	end

	local function SafeConstruct(p, p2)
		if self[symbol3][p] ~= p2 then
			return nil
		end

		local instance = self:_instantiate(p)
		return if self[symbol3][p] == p2 then instance else nil
	end

	local function TryConstructComponent(p) -- 2 equivalent calls inferred from this helper
		if self[symbol2][p] then
			return
		end

		local v3 = (self[symbol3][p] or 0) + 1
		self[symbol3][p] = v3
		task.defer(function()
			local v4 = p
			local v5 = v3
			local v6

			if self[symbol3][v4] == v5 then
				v6 = self:_instantiate(v4)

				if self[symbol3][v4] ~= v5 then
					v6 = nil
				end
			else
				v6 = nil
			end

			if not v6 then
				return
			end

			self[symbol2][p] = v6
			table.insert(self[symbol4], v6)
			task.defer(function()
				if self[symbol2][p] == v6 then
					StartComponent(v6)
				end
			end)
		end)
	end

	local function TryDeconstructComponent(p)
		local v3 = self[symbol2][p]

		if not v3 then
			return
		end

		self[symbol2][p] = nil
		self[symbol3][p] = nil
		local v4 = self[symbol4]
		local index = table.find(v4, v3)

		if index then
			local count2 = #v4
			v4[index] = v4[count2]
			v4[count2] = nil
		end

		if v3[symbol9] or v3[symbol8] then
			task.spawn(StopComponent, v3)
		end
	end

	local function StartWatchingInstance(instance)
		if v2[instance] then
			return
		end

		local function IsInAncestorList(): boolean -- 2 equivalent calls inferred from this helper
			for _, ancestor in ipairs(self[symbol]) do
				if instance:IsDescendantOf(ancestor) then
					return true
				end
			end

			return false
		end

		v2[instance] = self[symbol5]:Connect(instance.AncestryChanged, function(_, p)
			if p and IsInAncestorList() then -- inferred equivalent call
				TryConstructComponent(instance) -- inferred equivalent call
				return
			end

			TryDeconstructComponent(instance)
		end)

		if IsInAncestorList() then -- inferred equivalent call
			TryConstructComponent(instance) -- inferred equivalent call
		end
	end

	local function InstanceTagged(p)
		StartWatchingInstance(p)
	end

	local function InstanceUntagged(p)
		local v3 = v2[p]

		if v3 then
			v2[p] = nil
			self[symbol5]:Remove(v3)
		end

		TryDeconstructComponent(p)
	end

	self[symbol5]:Connect(CollectionService:GetInstanceAddedSignal(self.Tag), InstanceTagged)
	self[symbol5]:Connect(CollectionService:GetInstanceRemovedSignal(self.Tag), InstanceUntagged)

	local tagged = CollectionService:GetTagged(self.Tag)

	for _, v3 in ipairs(tagged) do
		task.defer(InstanceTagged, v3)
	end
end

function Component.GetAll(p)
	return p[symbol4]
end

function Component:FromInstance(p)
	return self[symbol2][p]
end

function Component:WaitForInstance(p, value: number?)
	local v2 = self:FromInstance(p)

	if v2 and v2[symbol9] then
		return Promise.resolve(v2)
	end

	return Promise.fromEvent(self.Started, function(p2)
		local selected = p2.Instance == p

		if selected then
			v2 = p2
		end

		return selected
	end):andThen(function()
		return v2
	end):timeout(type(value) ~= "number" and 60 or value)
end

function Component:Construct() end

function Component:Start() end

function Component:Stop() end

function Component.GetComponent(p, p2)
	return p2[symbol2][p.Instance]
end

function Component:Destroy()
	self[symbol5]:Destroy()
end

return Component