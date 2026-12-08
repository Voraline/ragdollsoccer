local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local v = {
	{ "Locker", "Header" }
}

local Client = script:FindFirstAncestor("Client")

local v2 = {}
local v3 = 1
local v4 = false
local v5 = nil
local v6 = nil
local v7 = {}
local v8 = {}
local v9 = true
local v10 = {}
local v11 = 1

local function preferredInput()
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		local name = result.Name
		return if name == "MicroGamepad" then "Gamepad" else name
	else
		local lastInputType = UserInputService:GetLastInputType()

		if lastInputType.Name:sub(1, 7) == "Gamepad" then
			return "Gamepad"
		end

		if lastInputType == Enum.UserInputType.Touch then
			return "Touch"
		end

		return "KeyboardAndMouse"
	end
end

local function wantedGrow() -- 2 equivalent calls inferred from this helper
	local closeTapAreaOn = ReplicatedStorage:GetAttribute("CloseTapAreaOn") ~= false

	if not v4 and (not closeTapAreaOn or preferredInput() ~= "Touch") then
		return 1
	end

	local closeTapAreaGrow = ReplicatedStorage:GetAttribute("CloseTapAreaGrow")
	return (math.clamp(type(closeTapAreaGrow) ~= "number" and 1.7 or closeTapAreaGrow, 1, 2.5))
end

local function wantedBarScale() -- 2 equivalent calls inferred from this helper
	if ReplicatedStorage:GetAttribute("MobileHeadersOn") ~= true or preferredInput() ~= "Touch" then
		return 1
	end

	local mobileHeadersScale = ReplicatedStorage:GetAttribute("MobileHeadersScale")
	return (math.clamp(type(mobileHeadersScale) ~= "number" and 1.6 or mobileHeadersScale, 1, 1.8))
end

local function builtOf(instance)
	local v12 = instance:GetAttribute("TapSize")
	local selected = instance:GetAttribute("TapPos")
	local tapAnchor = instance:GetAttribute("TapAnchor")

	if typeof(v12) ~= "UDim2" then
		v12 = instance.Size
	end

	if typeof(selected) ~= "UDim2" then
		selected = instance.Position
	end

	if typeof(tapAnchor) == "Vector2" then
		return v12, selected, tapAnchor
	end

	return v12, selected, instance.AnchorPoint
end

local function noteBuilt(instance) -- 2 equivalent calls inferred from this helper
	instance:SetAttribute("TapSize", instance.Size)
	instance:SetAttribute("TapPos", instance.Position)
	instance:SetAttribute("TapAnchor", instance.AnchorPoint)
end

local function builtAspect(instance) -- 3 equivalent calls inferred from this helper
	local tapAspect = instance:GetAttribute("TapAspect")

	if type(tapAspect) == "number" then
		return tapAspect
	end

	return instance.AspectRatio
end

local function rectShare(instance, udim: UDim2, udim2: UDim2, vector2: Vector2, absoluteSize: Vector2)
	local v12 = udim.X.Scale * absoluteSize.X + udim.X.Offset
	local v13 = udim.Y.Scale * absoluteSize.Y + udim.Y.Offset

	local uiAspectRatioConstraint = instance:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		local v14 = builtAspect(uiAspectRatioConstraint) -- inferred equivalent call

		if v14 > 0 then
			if uiAspectRatioConstraint.AspectType == Enum.AspectType.ScaleWithParentSize then
				if uiAspectRatioConstraint.DominantAxis == Enum.DominantAxis.Width then
					v13 = v12 / v14
				else
					v12 = v13 * v14
				end
			elseif v13 > 0 and v14 < v12 / v13 then
				v12 = v13 * v14
			else
				v13 = v12 / v14
			end
		end
	end

	local v14 = udim2.X.Scale * absoluteSize.X + udim2.X.Offset - vector2.X * v12
	local v15 = udim2.Y.Scale * absoluteSize.Y + udim2.Y.Offset - vector2.Y * v13
	return v14 / absoluteSize.X, v15 / absoluteSize.Y, v12 / absoluteSize.X, v13 / absoluteSize.Y
end

local function nearbyRects(button, parent)
	local absoluteSize = parent.AbsoluteSize
	local absolutePosition = parent.AbsolutePosition
	local result = {}

	for _, guiObject in parent:GetChildren() do
		if not (guiObject ~= button and guiObject:IsA("GuiObject")) then
			continue
		end

		if guiObject:IsA("GuiButton") then
			local v12, v13, v14 = builtOf(guiObject)
			local v15, v16, v17, v18 = rectShare(guiObject, v12, v13, v14, absoluteSize)
			table.insert(result, {
				v15,
				v16,
				v15 + v17,
				v16 + v18
			})
		end

		local descendants = guiObject:GetDescendants()

		if not (#descendants <= 400) then
			continue
		end

		for _, button2 in descendants do
			if not button2:IsA("GuiButton") then
				continue
			end

			local absolutePosition2 = button2.AbsolutePosition
			local absoluteSize2 = button2.AbsoluteSize

			if not (absoluteSize2.X > 0 and absoluteSize2.Y > 0) then
				continue
			end

			local v12 = (absolutePosition2.X - absolutePosition.X) / absoluteSize.X
			local v13 = (absolutePosition2.Y - absolutePosition.Y) / absoluteSize.Y
			table.insert(result, {
				v12,
				v13,
				v12 + absoluteSize2.X / absoluteSize.X,
				v13 + absoluteSize2.Y / absoluteSize.Y
			})
		end
	end

	return result
end

local function isCloseX(parent)
	local icon = parent:FindFirstChild("Icon")

	if not (icon and icon:IsA("ImageLabel") and string.find(icon.Image, "96952392482424", 1, true)) then
		return false
	end

	local parent2 = parent.Parent

	if not parent2 or not parent2:IsA("GuiObject") or parent2.AutomaticSize ~= Enum.AutomaticSize.None then
		return false
	end

	for _, child in parent2:GetChildren() do
		if child:IsA("UIGridStyleLayout") or child:IsA("UIPadding") then
			return false
		end
	end

	local v12 = false

	for _, child in parent:GetChildren() do
		if child:IsA("UIAspectRatioConstraint") then
			local v13 = builtAspect(child) -- inferred equivalent call

			if v13 >= 0.75 then
				v12 = v13 <= 1.34
			else
				v12 = false
			end
		elseif
			child:IsA("UIStroke")
			or child:IsA("UIPadding")
			or child:IsA("UIGridStyleLayout")
			or child:IsA("UISizeConstraint")
			or child:IsA("UIGradient") and child.Name ~= "TapHide"
		then
			return false
		end
	end

	return v12
end

local function same(udim: UDim2, udim2: UDim2): boolean
	return math.abs(udim.X.Scale - udim2.X.Scale) < 0.00001
		and math.abs(udim.Y.Scale - udim2.Y.Scale) < 0.00001
		and udim.X.Offset == udim2.X.Offset
		and udim.Y.Offset == udim2.Y.Offset
end

local function write(state, state2, size: UDim2, position: UDim2, anchorPoint: Vector2) -- 4 equivalent calls inferred from this helper
	state2.AnchorPoint = anchorPoint
	state2.Position = position
	state2.Size = size
	state.wrote[state2] = { size = state2.Size, pos = state2.Position, anchor = state2.AnchorPoint }
end

local function boosted(button, udim: UDim2) -- 1 equivalent call inferred from this helper
	local parent = button.Parent

	if v11 <= 1.001 or not (parent and v10[parent]) then
		return udim
	end

	local v12 = v11
	return UDim2.new(
		udim.X.Scale * v12,
		math.round(udim.X.Offset * v12),
		udim.Y.Scale,
		(math.round(udim.Y.Offset * v12))
	)
end

local function place(state)
	local button = state.button
	local v12, position, anchorPoint = builtOf(button)
	v12 = boosted(button, v12) -- inferred equivalent call
	local uiAspectRatioConstraint = button:FindFirstChildOfClass("UIAspectRatioConstraint")
	local parent = button.Parent

	if v3 <= 1.001 then
		state.busy = true

		if uiAspectRatioConstraint then
			uiAspectRatioConstraint.AspectRatio = builtAspect(uiAspectRatioConstraint) -- inferred equivalent call
		end

		write(state, button, v12, position, anchorPoint) -- inferred equivalent call

		for _, kid in state.kids do
			local size, position2, anchorPoint2 = builtOf(kid)
			write(state, kid, size, position2, anchorPoint2) -- inferred equivalent call
		end

		state.busy = false
		state.hide.Enabled = false
		state.look.Visible = false
	else
		if not (parent and parent:IsA("GuiObject")) then
			return
		end

		local absoluteSize = parent.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		state.aspect = absoluteSize.X / absoluteSize.Y
		local v13, v14, v15, v16 = rectShare(button, v12, position, anchorPoint, absoluteSize)

		if v15 <= 0 or v16 <= 0 then
			return
		end

		local v17 = v13 + v15
		local v18 = v14 + v16
		local v19 = (v3 - 1) / 2 * v15
		local v20 = (v3 - 1) / 2 * v16

		local v21 = math.clamp(1 - v18, 0, v20)
		local v22 = v19

		for _, v23 in nearbyRects(button, parent) do
			local v24 = v23[1]
			local v25 = v23[2]
			local v26 = v23[3]
			local v27 = v23[4]

			if v26 <= v13 - v19 or v17 + v22 <= v24 or v27 <= v14 - v20 or v18 + v21 <= v25 then
				continue
			end

			local v28 = v26 <= v13
			local v29 = v17 <= v24
			local v30 = v27 <= v14
			local v31 = v18 <= v25

			if not (v28 or v29 or v30 or v31) then
				continue
			end

			local v32 = not v28 and 1e999 or (v19 - (v13 - v26)) / v15
			local v35 = not v29 and 1e999 or (v22 - (v24 - v17)) / v15
			local v36 = not v30 and 1e999 or (v20 - (v14 - v27)) / v16
			local v37 = math.min(v32, v35, v36, not v31 and 1e999 or (v21 - (v25 - v18)) / v16)

			if v37 == v32 then
				v19 = v13 - v26
			elseif v37 == v35 then
				v22 = v24 - v17
			elseif v37 == v36 then
				v20 = v14 - v27
			else
				v21 = v25 - v18
			end
		end

		local v23 = v15 + v19 + v22
		local v24 = v16 + v20 + v21
		state.busy = true

		if uiAspectRatioConstraint then
			uiAspectRatioConstraint.AspectRatio = v23 * absoluteSize.X / (v24 * absoluteSize.Y)
		end

		write( -- inferred equivalent call
			state,
			button,
			UDim2.fromScale(v23, v24),
			UDim2.fromScale(v13 + v15 / 2, v14 + v16 / 2),
			Vector2.new((v19 + v15 / 2) / v23, (v20 + v16 / 2) / v24)
		)

		for _, kid in state.kids do
			local v25, v26, anchorPoint2 = builtOf(kid)

			write( -- inferred equivalent call
				state,
				kid,
				UDim2.new(v25.X.Scale * v15 / v23, v25.X.Offset, v25.Y.Scale * v16 / v24, v25.Y.Offset),
				UDim2.new((v19 + v26.X.Scale * v15) / v23, v26.X.Offset, (v20 + v26.Y.Scale * v16) / v24, v26.Y.Offset),
				anchorPoint2
			)
		end

		state.busy = false
		state.look.AnchorPoint = Vector2.zero
		state.look.Position = UDim2.fromScale(v19 / v23, v20 / v24)
		state.look.Size = UDim2.fromScale(v15 / v23, v16 / v24)
		state.hide.Transparency = NumberSequence.new(v4 and 0.55 or 1)
		state.hide.Enabled = true
		state.look.Visible = true
	end
end

local function moved(p, instance)
	if p.busy then
		return
	end

	local v12 = p.wrote[instance]
	local v13

	if v12 == nil then
		v13 = false
	else
		v13 = same(instance.Size, v12.size)
	end

	local v14

	if v12 == nil then
		v14 = false
	else
		v14 = same(instance.Position, v12.pos)
	end

	local v15

	if v12 == nil then
		v15 = false
	else
		v15 = (instance.AnchorPoint - v12.anchor).Magnitude < 0.00001
	end

	if v13 and v14 and v15 then
		return
	end

	if not v13 then
		instance:SetAttribute("TapSize", instance.Size)
	end

	if not v14 then
		instance:SetAttribute("TapPos", instance.Position)
	end

	if not v15 then
		instance:SetAttribute("TapAnchor", instance.AnchorPoint)
	end

	place(p)
end

local function addKid(data, guiObject)
	if not guiObject:IsA("GuiObject") or guiObject == data.look or table.find(data.kids, guiObject) then
		return
	end

	if typeof(guiObject:GetAttribute("TapSize")) ~= "UDim2" then
		noteBuilt(guiObject) -- inferred equivalent call
	end

	table.insert(data.kids, guiObject)

	if guiObject.ZIndex <= data.look.ZIndex then
		pcall(function()
			data.look.ZIndex = guiObject.ZIndex - 1
		end)
	end

	for _, propertyName in { "Size", "Position", "AnchorPoint" } do
		table.insert(data.conns, guiObject:GetPropertyChangedSignal(propertyName):Connect(function()
			if guiObject.Parent == data.button then
				moved(data, guiObject)
			end
		end))
	end
end

local function restTransparency(parent)
	local v12 = v5

	if not v12 then
		return parent.BackgroundTransparency
	end

	local v13 = parent
	local v14 = {}

	while v13 and v13 ~= v12 do
		table.insert(v14, 1, v13.Name)
		v13 = v13.Parent
	end

	if v13 ~= v12 then
		return parent.BackgroundTransparency
	end

	local guiObject = StarterGui:FindFirstChild(v12.Name)

	for _, childName in v14 do
		if guiObject then
			guiObject = guiObject:FindFirstChild(childName)
		else
			guiObject = nil
		end
	end

	if guiObject and guiObject:IsA("GuiObject") then
		return guiObject.BackgroundTransparency
	end

	return parent.BackgroundTransparency
end

local function untrack(state)
	for _, conn in state.conns do
		conn:Disconnect()
	end

	table.clear(state.conns)

	if state.parentConn then
		state.parentConn:Disconnect()
		state.parentConn = nil
	end

	if v2[state.button] == state then
		v2[state.button] = nil
	end
end

local function hookParent(state)
	if state.parentConn then
		state.parentConn:Disconnect()
		state.parentConn = nil
	end

	local parent = state.button.Parent

	if parent and parent:IsA("GuiObject") then
		state.parentConn = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if v3 <= 1.001 then
				return
			end

			local absoluteSize = parent.AbsoluteSize

			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
				return
			end

			local v12 = absoluteSize.X / absoluteSize.Y

			if state.aspect <= 0 or math.abs(v12 - state.aspect) > state.aspect * 0.005 then
				place(state)
			end
		end)
	end
end

local function track(parent)
	if v2[parent] or not isCloseX(parent) then
		return
	end

	if typeof(parent:GetAttribute("TapSize")) ~= "UDim2" then
		noteBuilt(parent) -- inferred equivalent call
	end

	local uiAspectRatioConstraint = parent:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint and type(uiAspectRatioConstraint:GetAttribute("TapAspect")) ~= "number" then
		uiAspectRatioConstraint:SetAttribute("TapAspect", uiAspectRatioConstraint.AspectRatio)
	end

	local tapLook = parent:FindFirstChild("TapLook")

	if not (tapLook and tapLook:IsA("Frame")) then
		tapLook = Instance.new("Frame")
		tapLook.Name = "TapLook"
		tapLook.BorderSizePixel = 0
		tapLook.Active = false
		tapLook.Selectable = false
		tapLook.Visible = false
		tapLook.BackgroundColor3 = parent.BackgroundColor3
		tapLook.BackgroundTransparency = restTransparency(parent)
		tapLook.ZIndex = parent.ZIndex
		local uiCorner = parent:FindFirstChildOfClass("UICorner")

		if uiCorner then
			local clone = uiCorner:Clone()
			clone.Parent = tapLook
		end
	end

	local tapHide = parent:FindFirstChild("TapHide")

	if not (tapHide and tapHide:IsA("UIGradient")) then
		tapHide = Instance.new("UIGradient")
		tapHide.Name = "TapHide"
		tapHide.Transparency = NumberSequence.new(1)
		tapHide.Enabled = false
	end

	local v12 = {
		button = parent,
		look = tapLook,
		hide = tapHide,
		kids = {},
		wrote = {},
		aspect = 0,
		busy = false,
		conns = {},
		parentConn = nil
	}

	v2[parent] = v12

	for _, child in parent:GetChildren() do
		addKid(v12, child)
	end

	tapLook.Parent = parent
	tapHide.Parent = parent

	for _, propertyName in { "Size", "Position", "AnchorPoint" } do
		table.insert(v12.conns, parent:GetPropertyChangedSignal(propertyName):Connect(function()
			moved(v12, parent)
		end))
	end

	local function copyLook()
		tapLook.BackgroundColor3 = parent.BackgroundColor3
		tapLook.BackgroundTransparency = parent.BackgroundTransparency
	end
	table.insert(v12.conns, parent:GetPropertyChangedSignal("BackgroundColor3"):Connect(copyLook))
	table.insert(v12.conns, parent:GetPropertyChangedSignal("BackgroundTransparency"):Connect(copyLook))
	table.insert(v12.conns, parent.ChildAdded:Connect(function(guiObject)
		if guiObject:IsA("GuiObject") and guiObject ~= tapLook then
			addKid(v12, guiObject)
			place(v12)
		end
	end))

	table.insert(v12.conns, parent.ChildRemoved:Connect(function(child)
		local index = table.find(v12.kids, child)

		if index then
			table.remove(v12.kids, index)
			v12.wrote[child] = nil
		end
	end))

	table.insert(v12.conns, parent.AncestryChanged:Connect(function()
		if not parent:IsDescendantOf(game) then
			untrack(v12)
			return
		end

		hookParent(v12)
		place(v12)
	end))

	hookParent(v12)
	place(v12)
end

local function shownRect(p)
	local absolutePosition = p.AbsolutePosition
	local absoluteSize = p.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return nil
	end

	local x = absolutePosition.X
	local y = absolutePosition.Y
	local v12 = absolutePosition.X + absoluteSize.X
	local v13 = absolutePosition.Y + absoluteSize.Y
	local instance = p

	while instance do
		if instance:IsA("LayerCollector") then
			if instance.Enabled then
				return { x, y, v12, v13 }
			end

			return nil
		end

		if instance:IsA("GuiObject") then
			if not instance.Visible then
				return nil
			end

			if instance ~= p and instance.ClipsDescendants then
				local absolutePosition2 = instance.AbsolutePosition
				local absoluteSize2 = instance.AbsoluteSize
				x = math.max(x, absolutePosition2.X)
				y = math.max(y, absolutePosition2.Y)
				v12 = math.min(v12, absolutePosition2.X + absoluteSize2.X)
				v13 = math.min(v13, absolutePosition2.Y + absoluteSize2.Y)

				if v12 <= x or v13 <= y then
					return nil
				end
			end
		end

		instance = instance.Parent
	end

	return nil
end

local function overlaps(list, rect): boolean -- 2 equivalent calls inferred from this helper
	return list[1] < rect[3] and rect[1] < list[3] and list[2] < rect[4] and rect[2] < list[4]
end

local function guardRect(instance)
	local icon = instance:FindFirstChild("Icon")

	if not icon or not icon:IsA("ImageLabel") or not icon.Visible or icon.ImageTransparency > 0.95 then
		return nil
	end

	local v12 = v2[instance]
	local v13 = if v12 and v12.look.Visible then v12.look else instance
	local v14 = shownRect(v13)

	if not v14 then
		return nil
	end

	local v15 = v14[1] - 6
	local v16 = v14[2] - 6
	local v17 = v14[3] + 6
	local v18 = v14[4] + 6
	local parent = instance.Parent

	if parent and parent:IsA("GuiObject") then
		local v19 = shownRect(parent)

		if v19 then
			v15 = math.min(v15, v19[1])
			v17 = math.max(v17, v19[3])

			if v19[4] - v19[2] <= 3 * (v14[4] - v14[2]) then
				v16 = math.min(v16, v19[2])
				v18 = math.max(v18, v19[4])
			end
		end
	end

	return { v15, v16, v17, v18 }
end

local function release(k, data)
	if data.conn then
		data.conn:Disconnect()
	end

	v7[k] = nil
	local widget = data.widget
	widget:SetAttribute("CloseTapHidden", nil)

	if k.isDestroyed or not widget.Parent then
		return
	end

	local visible = k.isEnabled

	if type(visible) ~= "boolean" then
		visible = data.want ~= false
	end

	widget.Visible = visible
end

local function hold(p, widget, by, rect)
	local v12 = {
		widget = widget,
		by = by,
		rect = rect,
		want = nil,
		conn = nil
	}
	v7[p] = v12
	widget.Visible = false
	widget:SetAttribute("CloseTapHidden", true)

	v12.conn = widget:GetPropertyChangedSignal("Visible"):Connect(function()
		if v7[p] == v12 and widget.Visible then
			v12.want = true
			widget.Visible = false
		end
	end)
end

local function guardStep()
	local v12 = {}

	if v9 then
		local v13 = v5

		for k in v8 do
			if v13 and k:IsDescendantOf(v13) then
				local rect = guardRect(k)

				if rect then
					table.insert(v12, { rect = rect, by = k })
				end
			else
				v8[k] = nil
			end
		end
	end

	for k, v13 in v7 do
		local v14 = false

		if v9 and not k.isDestroyed and v13.widget.Parent then
			for _, v15 in v12 do
				if v15.by == v13.by then
					v14 = true
					break
				end
			end

			if not v14 then
				for _, v15 in v12 do
					if overlaps(v13.rect, v15.rect) then -- inferred equivalent call
						v13.by = v15.by
						v14 = true
						break
					end
				end
			end
		end

		if not v14 then
			release(k, v13)
		end
	end

	if #v12 == 0 then
		return
	end

	for _, v13 in v6.getIcons() do
		if v7[v13] or v13.isDestroyed then
			continue
		end

		local widget = v13.widget

		if not (typeof(widget) == "Instance" and widget:IsA("GuiObject")) then
			continue
		end

		local rect = shownRect(widget)

		if not rect then
			continue
		end

		for _, v14 in v12 do
			if overlaps(rect, v14.rect) then -- inferred equivalent call
				hold(v13, widget, v14.by, rect)
				break
			end
		end
	end
end

local function startGuard()
	local topbarPlus = Client and Client:FindFirstChild("TopbarPlus")

	if not (topbarPlus and topbarPlus:IsA("ModuleScript")) then
		return
	end

	local success, result = pcall(require, topbarPlus)

	if not success or type(result) ~= "table" or type(result.getIcons) ~= "function" then
		warn("[CloseTapAreas] top bar guard off: TopbarPlus didn't load")
		return
	end

	v6 = result
	v9 = ReplicatedStorage:GetAttribute("CloseTapGuardOn") ~= false
	ReplicatedStorage:GetAttributeChangedSignal("CloseTapGuardOn"):Connect(function()
		v9 = ReplicatedStorage:GetAttribute("CloseTapGuardOn") ~= false
	end)
	task.spawn(function()
		local v12 = false

		while true do
			task.wait(0.2)
			local success2, result2 = pcall(guardStep)

			if success2 or v12 then
				continue
			end

			warn("[CloseTapAreas] top bar guard: " .. tostring(result2))
			v12 = true
		end
	end)
end

local function consider(guiObject)
	local v12 = nil

	if guiObject:IsA("GuiButton") then
		v12 = guiObject
	elseif guiObject:IsA("ImageLabel") and guiObject.Name == "Icon" then
		local parent = guiObject.Parent

		if parent and parent:IsA("GuiButton") then
			v12 = parent
		end
	end

	if not v12 then
		return
	end

	local icon = v12:FindFirstChild("Icon")

	if icon and icon:IsA("ImageLabel") and string.find(icon.Image, "96952392482424", 1, true) then
		v8[v12] = true
	end

	track(v12)
end

local function placeBar(p)
	local frame = p.frame
	local barSize = frame:GetAttribute("BarSize")
	local barPos = frame:GetAttribute("BarPos")

	if typeof(barSize) ~= "UDim2" or typeof(barPos) ~= "UDim2" then
		return
	end

	local v12 = v11
	local v13 = (1 - frame.AnchorPoint.Y) * (v12 - 1)
	p.busy = true
	frame.Size = UDim2.new(
		barSize.X.Scale,
		barSize.X.Offset,
		barSize.Y.Scale * v12,
		(math.round(barSize.Y.Offset * v12))
	)
	frame.Position = UDim2.new(
		barPos.X.Scale,
		barPos.X.Offset,
		barPos.Y.Scale - v13 * barSize.Y.Scale,
		barPos.Y.Offset - math.round(v13 * barSize.Y.Offset)
	)

	p.wrote = { size = frame.Size, pos = frame.Position, anchor = frame.AnchorPoint }
	p.busy = false
end

local function trackBar(guiObject)
	if v10[guiObject] then
		return
	end

	if typeof(guiObject:GetAttribute("BarSize")) ~= "UDim2" or typeof(guiObject:GetAttribute("BarPos")) ~= "UDim2" then
		guiObject:SetAttribute("BarSize", guiObject.Size)
		guiObject:SetAttribute("BarPos", guiObject.Position)
	end

	local v12 = { frame = guiObject, wrote = nil, busy = false }
	v10[guiObject] = v12

	local function changed()
		local wrote = v12.wrote

		if v12.busy or not wrote then
			return
		end

		local v13 = same(guiObject.Size, wrote.size)
		local v14 = same(guiObject.Position, wrote.pos)

		if v13 and v14 then
			return
		end

		if not v13 then
			guiObject:SetAttribute("BarSize", guiObject.Size)
		end

		if not v14 then
			guiObject:SetAttribute("BarPos", guiObject.Position)
		end

		placeBar(v12)
	end
	guiObject:GetPropertyChangedSignal("Size"):Connect(changed)
	guiObject:GetPropertyChangedSignal("Position"):Connect(changed)
	placeBar(v12)
end

local function refresh()
	v3 = wantedGrow() -- inferred equivalent call
	v11 = wantedBarScale() -- inferred equivalent call

	for _, v12 in v10 do
		placeBar(v12)
	end

	for _, v12 in v2 do
		place(v12)
	end
end

return {
	OnStart = function()
		local gameUI = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
		v5 = gameUI

		if RunService:IsStudio() then
			v4 = workspace:GetAttribute("CloseTapDebug") == true
			workspace:GetAttributeChangedSignal("CloseTapDebug"):Connect(function()
				v4 = workspace:GetAttribute("CloseTapDebug") == true
				refresh()
			end)
		end

		v3 = wantedGrow() -- inferred equivalent call
		v11 = wantedBarScale() -- inferred equivalent call

		for _, v12 in v do
			local guiObject = gameUI

			for _, childName in v12 do
				if guiObject then
					guiObject = guiObject:FindFirstChild(childName)
				else
					guiObject = nil
				end
			end

			if guiObject and guiObject:IsA("GuiObject") then
				trackBar(guiObject)
			end
		end

		gameUI.DescendantAdded:Connect(consider)

		for i, descendant in gameUI:GetDescendants() do
			consider(descendant)

			if i % 1500 == 0 then
				task.wait()
			end
		end

		ReplicatedStorage:GetAttributeChangedSignal("CloseTapAreaOn"):Connect(refresh)
		ReplicatedStorage:GetAttributeChangedSignal("CloseTapAreaGrow"):Connect(refresh)
		ReplicatedStorage:GetAttributeChangedSignal("MobileHeadersOn"):Connect(refresh)
		ReplicatedStorage:GetAttributeChangedSignal("MobileHeadersScale"):Connect(refresh)
		pcall(function()
			UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
		end)
		startGuard()
	end
}