local RunService = game:GetService("RunService")

local Promise = require(script.Parent.Promise)

local WaitFor = {}

WaitFor.Error = { Unparented = "Unparented", ParentChanged = "ParentChanged" }

local function PromiseWatchAncestry(instance, p)
	return Promise.race({
		p,
		Promise.fromEvent(instance.AncestryChanged, function(_, p2): boolean
			return p2 == nil
		end):andThen(function()
			return Promise.reject(WaitFor.Error.Unparented)
		end)
	})
end

function WaitFor.Child(instance, childName: string, value: number?)
	local child = instance:FindFirstChild(childName)

	if child then
		return Promise.resolve(child)
	end

	return PromiseWatchAncestry(instance, Promise.fromEvent(instance.ChildAdded, function(p): boolean
		return p.Name == childName
	end):timeout(value or 60))
end

function WaitFor.Children(p, list, p2: number?)
	local v = table.create(#list)

	for i, item in ipairs(list) do
		v[i] = WaitFor.Child(p, item, p2)
	end

	return Promise.all(v):andThen(function(list2)
		for _, item in ipairs(list2) do
			if item.Parent ~= p then
				return Promise.reject(WaitFor.Error.ParentChanged)
			end
		end

		return list2
	end)
end

function WaitFor.Descendant(instance, childName: string, value: number?)
	local child = instance:FindFirstChild(childName, true)

	if child then
		return Promise.resolve(child)
	end

	return PromiseWatchAncestry(instance, Promise.fromEvent(instance.DescendantAdded, function(p): boolean
		return p.Name == childName
	end):timeout(value or 60))
end

function WaitFor.Descendants(ancestor, list, p: number?)
	local v = table.create(#list)

	for i, item in ipairs(list) do
		v[i] = WaitFor.Descendant(ancestor, item, p)
	end

	return Promise.all(v):andThen(function(list2)
		for _, item in ipairs(list2) do
			if not item:IsDescendantOf(ancestor) then
				return Promise.reject(WaitFor.Error.ParentChanged)
			end
		end

		return list2
	end)
end

function WaitFor.PrimaryPart(instance, value: number?)
	local primaryPart = instance.PrimaryPart

	if primaryPart then
		return Promise.resolve(primaryPart)
	end

	return PromiseWatchAncestry(
		instance,
		Promise.fromEvent(instance:GetPropertyChangedSignal("PrimaryPart"), function(): boolean
			primaryPart = instance.PrimaryPart
			return primaryPart ~= nil
		end):andThen(function()
			return primaryPart
		end):timeout(value or 60)
	)
end

function WaitFor.ObjectValue(p, value: number?)
	local v = p.Value

	if v then
		return Promise.resolve(v)
	end

	return PromiseWatchAncestry(p, Promise.fromEvent(p.Changed, function(p2): boolean
		v = p2
		return v ~= nil
	end):andThen(function()
		return v
	end):timeout(value or 60))
end

function WaitFor.Custom(callback, value: number?)
	local v = callback()

	if v == nil then
		return Promise.new(function(callback2, _, callback3)
			local heartbeatConnection = nil
			local function OnDone() -- 1 equivalent call inferred from this helper
				heartbeatConnection:Disconnect()
			end
			local function Update()
				local v2 = callback()

				if v2 ~= nil then
					OnDone() -- inferred equivalent call
					callback2(v2)
				end
			end
			heartbeatConnection = RunService.Heartbeat:Connect(Update)
			callback3(OnDone)
		end):timeout(value or 60)
	end

	return Promise.resolve(v)
end

return WaitFor