local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TweenUtil = require(Shared:WaitForChild("TweenUtil"))
local Button = require((script.Parent:WaitForChild("Button")))

local tweenInfo = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local v = {
	{ className = "GuiObject", property = "BackgroundTransparency" },
	{ className = "TextLabel", property = "TextTransparency" },
	{ className = "TextButton", property = "TextTransparency" },
	{ className = "TextBox", property = "TextTransparency" },
	{ className = "ImageLabel", property = "ImageTransparency" },
	{ className = "ImageButton", property = "ImageTransparency" },
	{ className = "ViewportFrame", property = "ImageTransparency" },
	{ className = "UIStroke", property = "Transparency" }
}

local Window = {}
Window.__index = Window

function Window:new(p)
	local parent = if p and p.pop then p.pop else self
	local scale = parent:FindFirstChild("Scale")

	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "Scale"
		scale.Parent = parent
	end

	local object = setmetatable({
		_root = self,
		_scale = scale,
		_open = true,
		_token = 0,
		_rest = {},
		_out = {},
		_changed = true
	}, Window)

	local closeButton = self:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		Button.bind(closeButton, {
			onActivated = function()
				object:close()
			end
		})
	end

	if not (p and p.startOpen) then
		object:_remember()
		object._open = false
		self.Visible = false
	end

	return object
end

function Window:isOpen()
	return self._open
end

local function noteRest(p, instance)
	if p._rest[instance] or not (instance:IsA("GuiObject") or instance:IsA("UIStroke")) then
		return
	end

	local v2 = {}

	for _, v3 in v do
		if instance:IsA(v3.className) then
			v2[v3.property] = instance[v3.property]
		end
	end

	p._rest[instance] = v2
end

local function watchChanges(state) -- 1 equivalent call inferred from this helper
	local descendantAddedConnection = nil
	local descendantRemovingConnection = nil
	local function changed(instance)
		if state._changed or not (instance:IsA("GuiObject") or instance:IsA("UIStroke")) then
			return
		end

		state._changed = true

		if descendantAddedConnection then
			descendantAddedConnection:Disconnect()
		end

		if descendantRemovingConnection then
			descendantRemovingConnection:Disconnect()
		end
	end
	descendantAddedConnection = state._root.DescendantAdded:Connect(changed)
	descendantRemovingConnection = state._root.DescendantRemoving:Connect(changed)
end

function Window:_remember()
	if not self._changed then
		return
	end

	self._changed = false
	local descendants = self._root:GetDescendants()
	local set = { [self._root] = true }

	for _, descendant in descendants do
		set[descendant] = true
	end

	for k in self._rest do
		if set[k] then
			continue
		end

		self._rest[k] = nil
		self._out[k] = nil
	end

	noteRest(self, self._root)

	for _, descendant in descendants do
		noteRest(self, descendant)
	end

	watchChanges(self) -- inferred equivalent call
end

function Window:_shown()
	local v2 = {}
	local rest = self._rest
	local function add(p) -- 2 equivalent calls inferred from this helper
		local v3 = rest[p]

		if not v3 then
			noteRest(self, p)
			v3 = rest[p]
		end

		if v3 and next(v3) ~= nil then
			table.insert(v2, p)
		end
	end

	local function walk(scrollingFrame)
		local absolutePosition = nil
		local v3 = nil

		if scrollingFrame:IsA("ScrollingFrame") then
			local absoluteSize = scrollingFrame.AbsoluteSize

			if absoluteSize.X > 0 and absoluteSize.Y > 0 then
				absolutePosition = scrollingFrame.AbsolutePosition
				v3 = scrollingFrame.AbsolutePosition + absoluteSize
			end
		end

		for _, child in scrollingFrame:GetChildren() do
			if
				not (not child:IsA("GuiObject") or child.Visible)
				or (child:IsA("PVInstance") or child:IsA("Camera"))
			then
				continue
			end

			if absolutePosition and v3 and child:IsA("GuiObject") then
				local absoluteSize = child.AbsoluteSize
				local absolutePosition2 = child.AbsolutePosition

				if
					absoluteSize.X > 0
					and absoluteSize.Y > 0
					and (absolutePosition2.X >= v3.X or absolutePosition2.Y >= v3.Y or absolutePosition2.X + absoluteSize.X <= absolutePosition.X or absolutePosition2.Y + absoluteSize.Y <= absolutePosition.Y)
				then
					continue
				end
			end

			add(child) -- inferred equivalent call
			walk(child)
		end
	end
	add(self._root) -- inferred equivalent call
	walk(self._root)
	return v2
end

function Window:_fade(items, p, flag: boolean)
	for _, item in items do
		local v2 = {}

		for k, v3 in self._rest[item] or {} do
			v2[k] = not flag and 1 or v3
		end

		if next(v2) then
			TweenUtil.Play(item, p, v2)
		end
	end
end

function Window:open()
	if self._open then
		return
	end

	self._open = true
	self._token += 1
	self:_remember()
	local shown = self:_shown()
	local set = {}

	for _, v2 in shown do
		set[v2] = true
	end

	for k in self._out do
		local v2 = self._rest[k]

		if not v2 or set[k] then
			continue
		end

		for k2, v3 in v2 do
			k[k2] = v3
		end

		TweenUtil.Play(k, 0, v2)
	end

	table.clear(self._out)

	for _, v2 in shown do
		for k in self._rest[v2] do
			v2[k] = 1
		end
	end

	self._scale.Scale = 0.9
	self._root.Visible = true
	TweenUtil.Play(self._scale, tweenInfo, { Scale = 1 })
	self:_fade(shown, tweenInfo2, true)
end

function Window:close()
	if not self._open then
		return
	end

	self._open = false
	self._token += 1
	local token = self._token
	self:_remember()
	local shown = self:_shown()

	for _, v2 in shown do
		self._out[v2] = true
	end

	TweenUtil.Play(self._scale, tweenInfo3, { Scale = 0.95 })
	self:_fade(shown, tweenInfo3, false)
	task.delay(tweenInfo3.Time, function()
		if self._token == token then
			self._root.Visible = false
		end
	end)
end

function Window:toggle()
	if self._open then
		self:close()
	else
		self:open()
	end
end

function Window:setRest(p, p2: string, p3: number)
	local v2 = self._rest[p]

	if not v2 or v2[p2] == nil then
		p[p2] = p3
		return
	end

	v2[p2] = p3

	if self._open or not self._out[p] then
		p[p2] = p3
		TweenUtil.Play(p, 0, { [p2] = p3 })
	end
end

function Window:adopt(folder, folder2)
	local v2 = { folder2, unpack(folder2:GetDescendants()) }
	local v3 = { folder, unpack(folder:GetDescendants()) }

	if #v2 ~= #v3 then
		return
	end

	for k, v4 in v2 do
		local v5 = self._rest[v4]
		local v6 = v3[k]

		if not (v5 and v6.ClassName == v4.ClassName and v6.Name == v4.Name) then
			continue
		end

		local v7 = {}

		for k2, v8 in v5 do
			v6[k2] = v8
			v7[k2] = v8
		end

		self._rest[v6] = v7
	end
end

return Window