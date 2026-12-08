local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Button = require((script.Parent.Parent:WaitForChild("UI"):WaitForChild("Button")))

local color = Color3.fromHex("2bffac")

local v = { "Cancel" }

local TouchLayout = {}
TouchLayout.test = nil
local v2 = nil
local positions = {}
local sizes = {}
local v3 = {}
local v4 = {}
local v5 = false

local function buttonsFrame() -- 5 equivalent calls inferred from this helper
	local mobile = v2 and v2:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")
	return if buttons and buttons:IsA("Frame") then buttons else nil
end

local function eachButton(fn)
	local buttons = buttonsFrame() -- inferred equivalent call

	for _, button in not buttons and {} or buttons:GetChildren() do
		if button:IsA("GuiButton") then
			fn(button)
		end
	end
end

local function freeButton(childName: string, gameUI) -- 2 equivalent calls inferred from this helper
	local v6 = gameUI or v2
	local mobile = v6 and v6:FindFirstChild("Mobile")
	local button = mobile and mobile:FindFirstChild(childName)
	return if button and button:IsA("GuiButton") then button else nil
end

local function touchArea()
	local mobile = v2 and v2:FindFirstChild("Mobile")
	local touchArea2 = mobile and mobile:GetAttribute("TouchArea")

	if typeof(touchArea2) == "Rect" and touchArea2.Width > 1 and touchArea2.Height > 1 then
		return touchArea2.Min, Vector2.new(touchArea2.Width, touchArea2.Height)
	end

	local zero = Vector2.zero

	if v2 then
		return zero, v2.AbsoluteSize
	end

	return zero, Vector2.one
end

function TouchLayout.init(instance)
	v2 = instance
	local mobile = instance:WaitForChild("Mobile", 15)

	if mobile then
		mobile:WaitForChild("Buttons", 15)
	end

	eachButton(function(data)
		positions[data.Name] = data.Position
		sizes[data.Name] = data.Size
	end)

	for _, v6 in v do
		local button = freeButton(v6, StarterGui:FindFirstChild("GameUI")) -- inferred equivalent call

		if not button then
			continue
		end

		positions[v6] = button.Position
		sizes[v6] = button.Size
	end
end

local function sizeRange()
	local buttons = buttonsFrame() -- inferred equivalent call
	local sizeMin = buttons and buttons:GetAttribute("SizeMin")
	local sizeMax = buttons and buttons:GetAttribute("SizeMax")
	local v6 = (type(sizeMin) ~= "number" or not (sizeMin > 0)) and 0.7 or sizeMin

	if type(sizeMax) == "number" and v6 <= sizeMax then
		return v6, sizeMax
	end

	return v6, (math.max(1.5, v6))
end

local function snapSize(p: number) -- 2 equivalent calls inferred from this helper
	if p ~= p then
		return 1
	end

	local v6, v7 = sizeRange()
	local v8 = math.clamp(math.round(p / 0.05) * 0.05, v6, v7)
	return if math.abs(v8 - 1) < 1e-6 then 1 else v8
end

local function scaled(udim: UDim2, p: number) -- 4 equivalent calls inferred from this helper
	return UDim2.new(udim.X.Scale * p, udim.X.Offset * p, udim.Y.Scale * p, udim.Y.Offset * p)
end

local function applyAll()
	eachButton(function(state)
		local position = v3[state.Name] or positions[state.Name]

		if position and state.Position ~= position then
			state.Position = position
		end

		local v6 = sizes[state.Name]

		if v6 then
			local size = scaled(v6, v4[state.Name] or 1) -- inferred equivalent call

			if state.Size ~= size then
				state.Size = size
			end
		end
	end)

	for _, childName in v do
		local mobile = v2 and v2:FindFirstChild("Mobile")
		local button = mobile and mobile:FindFirstChild(childName)

		if not (button and button:IsA("GuiButton")) then
			button = nil
		end

		if not button then
			continue
		end

		local v6 = v3[childName]

		if button:GetAttribute("LayoutPosition") ~= v6 then
			button:SetAttribute("LayoutPosition", v6)
		end

		local v7 = v4[childName]

		if button:GetAttribute("LayoutSize") ~= v7 then
			button:SetAttribute("LayoutSize", v7)
		end
	end
end

local function layoutVersion() -- 2 equivalent calls inferred from this helper
	local buttons = buttonsFrame() -- inferred equivalent call
	local layoutVersion2 = buttons and buttons:GetAttribute("LayoutVersion")

	if type(layoutVersion2) == "number" then
		return layoutVersion2
	end

	return 1
end

function TouchLayout.load(p)
	table.clear(v3)
	table.clear(v4)
	local v6 = (type(p) ~= "table" or type(p.LayoutVersion) ~= "table") and 1 or p.LayoutVersion[1]

	if v6 == 2 then
		v6 = layoutVersion() == 3 and 3 or 2 -- inferred equivalent call
	end

	if type(p) == "table" and v6 == layoutVersion() then -- inferred equivalent call
		for k, v7 in p do
			if not (type(k) == "string" and type(v7) == "table" and type(v7[1]) == "number") then
				continue
			end

			if positions[k] and type(v7[2]) == "number" then
				v3[k] = UDim2.fromScale(math.clamp(v7[1], -2, 2), (math.clamp(v7[2], -2, 2)))
			elseif k:sub(1, 5) == "Size_" then
				local v8 = k:sub(6)
				local v9 = snapSize(v7[1]) -- inferred equivalent call

				if sizes[v8] and v9 ~= 1 then
					v4[v8] = v9
				end
			end
		end
	end

	applyAll()
end

function TouchLayout.save()
	local result = {}

	for k, v6 in v3 do
		result[k] = { math.round(v6.X.Scale * 10000) / 10000, math.round(v6.Y.Scale * 10000) / 10000 }
	end

	for k, v6 in v4 do
		result["Size_" .. k] = { math.round(v6 * 100) / 100, 0 }
	end

	local buttons = buttonsFrame() -- inferred equivalent call
	local layoutVersion2 = buttons and buttons:GetAttribute("LayoutVersion")
	result.LayoutVersion = { type(layoutVersion2) ~= "number" and 1 or layoutVersion2, 0 }
	return result
end

function TouchLayout.reset()
	table.clear(v3)
	table.clear(v4)
	applyAll()
end

function TouchLayout.isEditing()
	return v5
end

function TouchLayout.edit(callback)
	local v6 = v2
	local buttons = buttonsFrame() -- inferred equivalent call
	local layoutEditor = v6 and v6:FindFirstChild("LayoutEditor")

	if v5 or not (v6 and buttons and layoutEditor and layoutEditor:IsA("GuiObject")) then
		callback(false)
		return
	end

	v5 = true
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local settingsLayout = Instance.new("ScreenGui")
	settingsLayout.Name = "SettingsLayout"
	settingsLayout.IgnoreGuiInset = v6.IgnoreGuiInset
	settingsLayout.ScreenInsets = v6.ScreenInsets
	settingsLayout.ZIndexBehavior = v6.ZIndexBehavior
	settingsLayout.ResetOnSpawn = false
	settingsLayout.DisplayOrder = v6.DisplayOrder + 50
	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.fromHex("171512")
	shade.BackgroundTransparency = 0.45
	shade.BorderSizePixel = 0
	shade.Active = true
	shade.ZIndex = 0
	shade.Parent = settingsLayout

	local gameUI = StarterGui:FindFirstChild("GameUI")
	local mobile = gameUI and gameUI:FindFirstChild("Mobile")
	local frame = mobile and mobile:FindFirstChild("Buttons")

	if frame then
		if not frame:IsA("Frame") then
			frame = buttons
		end
	else
		frame = buttons
	end

	local clone = frame:Clone()

	for _, descendant in clone:GetDescendants() do
		if descendant.Name == "Cooldown" then
			descendant:Destroy()
		end
	end

	local v7 = {}

	for _, guiObject in clone:GetChildren() do
		local guiObject2 = buttons:FindFirstChild(guiObject.Name)

		if guiObject:IsA("GuiObject") and guiObject2 and guiObject2:IsA("GuiObject") then
			guiObject.Position = guiObject2.Position
		end

		if not guiObject:IsA("GuiButton") then
			continue
		end

		v7[guiObject] = sizes[guiObject.Name] or guiObject.Size
		guiObject.Size = scaled(v7[guiObject], v4[guiObject.Name] or 1) -- inferred equivalent call
	end

	clone.AnchorPoint = buttons.AnchorPoint
	clone.Position = buttons.Position
	clone.Size = buttons.Size
	clone.Visible = true
	clone.ZIndex = 2
	clone.Parent = settingsLayout

	local childNamesByClone = {}

	for _, childName in v do
		local mobile2 = v2 and v2:FindFirstChild("Mobile")
		local button = mobile2 and mobile2:FindFirstChild(childName)

		if not (button and button:IsA("GuiButton")) then
			button = nil
		end

		local v8 = freeButton(childName, StarterGui:FindFirstChild("GameUI")) or button -- inferred equivalent call

		if not (button and v8) then
			continue
		end

		local clone2 = v8:Clone()
		clone2.Position = button.Position
		clone2.Size = button.Size
		v7[clone2] = scaled(button.Size, 1 / (v4[childName] or 1)) -- inferred equivalent call
		clone2.ZIndex = math.max(clone2.ZIndex, 2)
		clone2.Parent = settingsLayout
		childNamesByClone[clone2] = childName
	end

	local result = {}
	local v8 = {}
	local connections = {}

	for k, v9 in v3 do
		result[k] = v9
	end

	local result2 = {}

	for k, v9 in v4 do
		result2[k] = v9
	end

	local v9 = nil
	local function moveTo(state, vector2: Vector2)
		local absolutePosition = shade.AbsolutePosition
		local absoluteSize = shade.AbsoluteSize
		local halfAbsoluteSize = state.AbsoluteSize / 2
		local v10 = Vector2.new(
			math.clamp(
				vector2.X,
				absolutePosition.X + halfAbsoluteSize.X,
				absolutePosition.X + math.max(halfAbsoluteSize.X, absoluteSize.X - halfAbsoluteSize.X)
			),
			(math.clamp(
				vector2.Y,
				absolutePosition.Y + halfAbsoluteSize.Y,
				absolutePosition.Y + math.max(halfAbsoluteSize.Y, absoluteSize.Y - halfAbsoluteSize.Y)
			))
		) - state.AbsoluteSize * (Vector2.new(0.5, 0.5) - state.AnchorPoint)
		local v11 = childNamesByClone[state]

		if v11 then
			local v12 = v10 - absolutePosition
			state.Position = UDim2.fromScale(v12.X / math.max(absoluteSize.X, 1), v12.Y / math.max(absoluteSize.Y, 1))
			local v13, v14 = touchArea()
			local v15 = (v12 - v13) / v14
			result[v11] = UDim2.fromScale(v15.X, v15.Y)
		else
			local v12 = (v10 - clone.AbsolutePosition) / clone.AbsoluteSize
			local udim = UDim2.fromScale(v12.X, v12.Y)
			state.Position = udim
			result[state.Name] = udim
		end
	end

	local resize = layoutEditor:FindFirstChild("Resize")
	local label = resize and resize:FindFirstChild("Label")
	local slider = resize and resize:FindFirstChild("Slider")
	local track = slider and slider:FindFirstChild("Track")
	local fill = track and track:FindFirstChild("Fill")
	local knob = slider and slider:FindFirstChild("Knob")
	local value = resize and resize:FindFirstChild("Value")
	local text = value and value:FindFirstChild("Text")
	local hint = resize and resize:FindFirstChild("Hint")
	local v10 = nil
	local picked = Instance.new("UIStroke")
	picked.Name = "Picked"
	picked.Color = color
	picked.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	picked.LineJoinMode = Enum.LineJoinMode.Round
	table.insert(v8, function()
		picked:Destroy()
	end)
	local function showSize()
		local v11 = v10
		local v12 = v11 and result2[v11.Name] or 1
		local v13, v14 = sizeRange()
		local v15 = not (v13 < v14) and 1 or math.clamp((v12 - v13) / (v14 - v13), 0, 1)

		if fill and fill:IsA("GuiObject") then
			fill.Size = UDim2.fromScale(v15, fill.Size.Y.Scale)
		end

		if knob and knob:IsA("GuiObject") then
			knob.Position = UDim2.fromScale(v15, knob.Position.Y.Scale)
		end

		if text and text:IsA("TextLabel") then
			text.Text = `{math.round(v12 * 100)}%`
		end

		for _, guiObject in { label, slider, value } do
			if guiObject and guiObject:IsA("GuiObject") then
				guiObject.Visible = v11 ~= nil
			end
		end

		if hint and hint:IsA("GuiObject") then
			hint.Visible = v11 == nil
		end

		picked.Thickness = math.max(2, (math.round(shade.AbsoluteSize.Y * 0.007)))
	end
	local function pick(parent) -- 1 equivalent call inferred from this helper
		v10 = parent
		picked.Parent = parent
		showSize()
	end

	local v11 = {}
	local function setSize(state, p: number) -- 1 equivalent call inferred from this helper
		local v12 = snapSize(p) -- inferred equivalent call

		if v12 == (result2[state.Name] or 1) then
			return
		end

		local name = state.Name
		local v13

		if v12 ~= 1 then
			v13 = v12
		end

		result2[name] = v13
		state.Size = scaled(v7[state] or state.Size, v12) -- inferred equivalent call
		v11[state] = true
		showSize()
	end
	local v12 = nil
	local function slideTo(x: number)
		local v13 = v10

		if not (v13 and track and track:IsA("GuiObject")) then
			return
		end

		local v14, v15 = sizeRange()
		setSize( -- inferred equivalent call
			v13,
			v14 + math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1) * (v15 - v14)
		)
	end

	if slider and slider:IsA("GuiButton") then
		table.insert(connections, slider.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType

			if
				v12 == nil
				and (userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1)
			then
				v12 = input
				slideTo(input.Position.X)
			end
		end))
	end

	showSize()

	local v13 = {}
	eachButton(function(p)
		v13[p] = p.Visible
		p.Visible = false
	end)
	table.insert(connections, RunService.Heartbeat:Connect(function()
		for k in v13 do
			if not k.Visible then
				continue
			end

			v13[k] = true
			k.Visible = false
		end

		for k in v11 do
			v11[k] = nil
			local absolutePosition = shade.AbsolutePosition
			local absoluteSize = shade.AbsoluteSize
			local absolutePosition2 = k.AbsolutePosition
			local absoluteSize2 = k.AbsoluteSize

			if not (absolutePosition2.X < absolutePosition.X - 0.5 or absolutePosition2.Y < absolutePosition.Y - 0.5 or absolutePosition2.X + absoluteSize2.X > absolutePosition.X + absoluteSize.X + 0.5 or absolutePosition2.Y + absoluteSize2.Y > absolutePosition.Y + absoluteSize.Y + 0.5) then
				continue
			end

			moveTo(k, absolutePosition2 + absoluteSize2 / 2)
		end
	end))

	local parent = layoutEditor.Parent
	layoutEditor.Parent = settingsLayout
	layoutEditor.Visible = true

	local function grabbable(state) -- 2 equivalent calls inferred from this helper
		state.Visible = true
		state.AutoButtonColor = false
		table.insert(connections, state.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType

			if
				v9 == nil
				and (userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1)
			then
				v9 = {
					button = state,
					input = input,
					grab = state.AbsolutePosition + state.AbsoluteSize / 2 - Vector2.new(input.Position.X, input.Position.Y)
				}
				pick(state) -- inferred equivalent call
			end
		end))
	end

	for _, button in clone:GetChildren() do
		if button:IsA("GuiButton") then
			grabbable(button) -- inferred equivalent call
		end
	end

	for k in childNamesByClone do
		grabbable(k) -- inferred equivalent call
	end

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		local v14 = v9

		if v14 then
			local v15 = v14.input.UserInputType == Enum.UserInputType.MouseButton1

			if input == v14.input or v15 and input.UserInputType == Enum.UserInputType.MouseMovement then
				moveTo(v14.button, Vector2.new(input.Position.X, input.Position.Y) + v14.grab)
			end
		end

		local v15 = v12

		if v15 then
			local v16 = v15.UserInputType == Enum.UserInputType.MouseButton1

			if input == v15 or v16 and input.UserInputType == Enum.UserInputType.MouseMovement then
				slideTo(input.Position.X)
			end
		end
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		local v14 = v9

		if
			v14
			and (input == v14.input or input.UserInputType == v14.input.UserInputType and input.UserInputType == Enum.UserInputType.MouseButton1)
		then
			v9 = nil
		end

		local v15 = v12

		if
			v15
			and (input == v15 or input.UserInputType == v15.UserInputType and input.UserInputType == Enum.UserInputType.MouseButton1)
		then
			v12 = nil
		end
	end))

	local function finish(flag: boolean)
		if not v5 then
			return
		end

		v5 = false

		for _, connection in connections do
			connection:Disconnect()
		end

		for _, v14 in v8 do
			v14()
		end

		if flag then
			table.clear(v3)

			for k, v14 in result do
				if v14 ~= positions[k] then
					v3[k] = v14
				end
			end

			table.clear(v4)

			for k, v14 in result2 do
				v4[k] = v14
			end

			applyAll()
		end

		for k, visible in v13 do
			k.Visible = visible
		end

		layoutEditor.Visible = false
		layoutEditor.Parent = parent
		settingsLayout:Destroy()
		callback(flag)
	end

	local function resetAll()
		table.clear(result)
		table.clear(result2)

		for _, button in clone:GetChildren() do
			if button:IsA("GuiButton") and positions[button.Name] then
				button.Position = positions[button.Name]
			end

			if button:IsA("GuiButton") and v7[button] then
				button.Size = v7[button]
			end
		end

		local v14, v15 = touchArea()
		local absoluteSize = shade.AbsoluteSize

		for k, v16 in childNamesByClone do
			local v17 = positions[v16]

			if v17 then
				local v18 = v14 + Vector2.new(v17.X.Scale * v15.X, v17.Y.Scale * v15.Y)
				k.Position = UDim2.fromScale(v18.X / math.max(absoluteSize.X, 1), v18.Y / math.max(absoluteSize.Y, 1))
			end

			if v7[k] then
				k.Size = v7[k]
			end
		end

		showSize()
	end
	local done = layoutEditor:FindFirstChild("Done")
	local reset = layoutEditor:FindFirstChild("Reset")

	if done and done:IsA("GuiButton") then
		table.insert(v8, Button.bind(done, {
			onActivated = function()
				finish(true)
			end
		}))
	end

	if reset and reset:IsA("GuiButton") then
		table.insert(v8, Button.bind(reset, { onActivated = resetAll }))
	end

	settingsLayout.Parent = playerGui

	if RunService:IsStudio() then
		TouchLayout.test = {
			copy = clone,
			free = childNamesByClone,
			moveTo = moveTo,
			pick = pick,
			setSize = setSize,
			slideTo = slideTo,
			picked = function()
				return v10
			end,
			working = function()
				return result, result2
			end,
			reset = resetAll,
			done = function()
				finish(true)
			end
		}

		table.insert(v8, function()
			TouchLayout.test = nil
		end)
	end
end

return TouchLayout