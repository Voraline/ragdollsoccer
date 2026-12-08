local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require((Game:WaitForChild("Dribble")))
local Rules = Dribble.Rules
local Button = require((script.Parent:WaitForChild("UI"):WaitForChild("Button")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))

local color = Color3.fromHex("FFFFFF")

local tweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v = {
	[Enum.ScreenOrientation.LandscapeLeft] = "Right",
	[Enum.ScreenOrientation.LandscapeRight] = "Left"
}

local v2 = { Shoot = true, Pass = true }

local v3 = { "KickTools", "Controls" }

local v4 = { Slide = "Slide", Poke = "Poke" }

local color2 = Color3.fromHex("171512")

local v5 = {
	Shoot = { "Kick", "KickStrike" },
	Pass = { "Kick", "KickLob" },
	Slide = { "Mannequin", "Slide" },
	Poke = { "Poke", "Poke" },
	Lock = { "Camera", "ShiftLock" },
	Call = { "Mannequin", "CallRight" }
}

local MobileControls = {
	stickHistory = function(_: number?)
		return {}
	end,
	stickTouch = function(): nil
		return nil
	end,
	aiming = function(): boolean
		return false
	end,
	owns = function(_): boolean
		return false
	end,
	litFor = {}
}

local function numberAttr(instance, attributeName: string, p: number) -- 17 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else p
end

local function characterById(p: number)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and numberAttr(model, Rules.ATTR_CHARACTER_ID, 0) == p then -- inferred equivalent call
			return model
		end
	end

	return nil
end

local function situation()
	local character = LocalPlayer.Character
	local v6 = CollectionService:GetTagged("SoccerBall")[1]
	local v7

	if character then
		v7 = numberAttr(character, Rules.ATTR_CHARACTER_ID, 0) -- inferred equivalent call
	else
		v7 = 0
	end

	local v8

	if v6 then
		v8 = numberAttr(v6, Rules.ATTR_POSSESSOR, 0) -- inferred equivalent call
	else
		v8 = 0
	end

	local v9

	if v8 == 0 then
		v9 = false
	else
		v9 = v8 == v7
	end

	local opponentHasBall

	if v8 == 0 or v9 then
		opponentHasBall = false
	else
		local v10 = characterById(v8)
		local team

		if character then
			team = character:GetAttribute("Team")
		end

		if v10 == nil then
			opponentHasBall = false
		else
			opponentHasBall = team == nil or v10:GetAttribute("Team") ~= team
		end
	end

	local v10 = {
		CanKick = v8 == 0 or v9,
		HaveBall = v9,
		NoBall = not v9,
		OpponentHasBall = opponentHasBall,
		Keeper = character ~= nil and character:GetAttribute("Role") == "Goalkeeper",
		PokeOrDrop = 0
	}

	if opponentHasBall then
		v9 = opponentHasBall
	elseif v9 then
		if v6 == nil then
			v9 = false
		else
			v9 = v6:GetAttribute(Rules.ATTR_PATH) == ""
		end
	end

	v10.PokeOrDrop = v9
	return v10
end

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

local function areaFor(absolutePosition: Vector2, absoluteSize: Vector2, absolutePosition2: Vector2, absoluteSize2: Vector2, currentScreenOrientation)
	local v6 = math.max(absolutePosition2.X - absolutePosition.X, 0)
	local v7 = math.max(absolutePosition.X + absoluteSize.X - absolutePosition2.X - absoluteSize2.X, 0)
	local v8 = math.max(absolutePosition2.Y - absolutePosition.Y, 0)

	if v6 > 0 and v7 > 0 and math.abs(v6 - v7) <= 1 then
		local v9

		if currentScreenOrientation then
			v9 = v[currentScreenOrientation]
		end

		if v9 == "Left" then
			v7 = 0
		elseif v9 == "Right" then
			v6 = 0
		end
	end

	return {
		x = absolutePosition.X - absolutePosition2.X + v6,
		y = absolutePosition.Y - absolutePosition2.Y + v8,
		w = math.max(absoluteSize.X - v6 - v7, 1),
		h = math.max(absoluteSize.Y - v8, 1)
	}
end

local function fadesOf(folder)
	local v6 = {}
	local function add(instance, prop: string) -- 4 equivalent calls inferred from this helper
		local base = instance[prop]

		if base < 1 then
			table.insert(v6, { inst = instance, prop = prop, base = base })
		end
	end

	for _, instance in { folder, unpack(folder:GetDescendants()) } do
		if instance:IsA("GuiObject") then
			add(instance, "BackgroundTransparency") -- inferred equivalent call
		end

		if instance:IsA("TextLabel") then
			add(instance, "TextTransparency") -- inferred equivalent call
		elseif instance:IsA("ImageLabel") then
			add(instance, "ImageTransparency") -- inferred equivalent call
		elseif instance:IsA("UIStroke") then
			add(instance, "Transparency") -- inferred equivalent call
		end
	end

	return v6
end

local function fade(items, p: number, duration: number)
	local tweenInfo2 = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	for _, item in items do
		local v6 = item.base + (1 - item.base) * p

		if duration > 0 then
			TweenService:Create(item.inst, tweenInfo2, { [item.prop] = v6 }):Play()
		else
			item.inst[item.prop] = v6
		end
	end
end

function MobileControls.OnStart()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI = playerGui:WaitForChild("GameUI", 10)

	if not gameUI then
		warn("[MobileControls] no GameUI yet: no touch controls until it appears")
		gameUI = playerGui:WaitForChild("GameUI")
	end

	local mobile = gameUI:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")
	local stick = mobile and mobile:FindFirstChild("Stick")

	if not (mobile and buttons and buttons:IsA("GuiObject") and stick and stick:IsA("GuiObject")) then
		warn("[MobileControls] GameUI has no Mobile.Buttons and Mobile.Stick (code/mobile/BuildMobileUI.luau builds them)")
		return
	end

	local knob = stick:FindFirstChild("Knob")
	local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")

	local cancel = mobile:FindFirstChild("Cancel")

	if not (cancel and cancel:IsA("GuiButton")) then
		cancel = nil
	end

	local function findAction(childName: string, childName2: string)
		local child = playerScripts:WaitForChild(childName, 30)
		local inputAction

		if child then
			inputAction = child:WaitForChild(childName2, 30)
		end

		if inputAction and inputAction:IsA("InputAction") then
			return inputAction
		end

		warn(("[MobileControls] no %s.%s yet: its touch control does nothing"):format(childName, childName2))
		return nil
	end

	local function addBinding(action, name: string, button) -- 3 equivalent calls inferred from this helper
		local inputBinding = Instance.new("InputBinding")
		inputBinding.Name = name

		if button then
			inputBinding.UIButton = button
		else
			inputBinding.Type = Enum.InputBindingType.Scriptable
		end

		inputBinding.Parent = action
		return inputBinding
	end

	local function bindLook(state) -- 2 equivalent calls inferred from this helper
		if state.unbind then
			state.unbind()
		end

		state.unbind = Button.bind(state.button, { onActivated = state.activated })
	end

	local function setOn(lock, on: boolean) -- 1 equivalent call inferred from this helper
		if lock.on == on then
			return
		end

		lock.on = on
		local backgroundColor = buttons:GetAttribute("OnColor")
		local fill = lock.fill

		if not on or typeof(backgroundColor) ~= "Color3" then
			backgroundColor = lock.offColor
		end

		fill.BackgroundColor3 = backgroundColor
		bindLook(lock) -- inferred equivalent call
	end

	local v6 = {}
	local v7 = nil

	for _, button in buttons:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local guiObject = button:FindFirstChild("Fill")

		if not (guiObject and guiObject:IsA("GuiObject")) then
			guiObject = button
		end

		local litWhen = button:GetAttribute("LitWhen")
		local v8 = {
			button = button,
			fill = guiObject,
			offColor = guiObject.BackgroundColor3,
			when = 0,
			lit = nil,
			on = false,
			fades = 0,
			activated = nil,
			unbind = nil,
			hold = nil,
			holder = nil,
			cooldown = nil
		}

		if type(litWhen) ~= "string" or litWhen == "" then
			litWhen = nil
		end

		v8.when = litWhen

		v8.fades = fadesOf(button)

		v6[button.Name] = v8
		bindLook(v8) -- inferred equivalent call
		local name = v4[button.Name]

		if name then
			local cooldown = Instance.new("Frame")
			cooldown.Name = "Cooldown"
			cooldown.AnchorPoint = Vector2.new(0.5, 0.5)
			cooldown.Position = UDim2.fromScale(0.5, 0.5)
			cooldown.Size = UDim2.fromScale(1, 1)
			cooldown.BackgroundColor3 = color2
			cooldown.BorderSizePixel = 0
			cooldown.ZIndex = 10
			cooldown.Visible = false
			local uiCorner = guiObject:FindFirstChildOfClass("UICorner")

			if uiCorner then
				local clone = uiCorner:Clone()
				clone.Parent = cooldown
			end

			local uiGradient = Instance.new("UIGradient")
			uiGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.499, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 0)
			})

			uiGradient.Parent = cooldown
			cooldown.Parent = guiObject
			v8.cooldown = { name = name, cover = cooldown, edge = uiGradient }
		end

		local v9 = v5[button.Name]

		if v9 then
			task.spawn(function()
				local action = findAction(v9[1], v9[2])

				if action and v2[button.Name] then
					v8.hold = addBinding(action, "Touch" .. button.Name) -- inferred equivalent call
				elseif action then
					addBinding(action, "Touch" .. button.Name, button) -- inferred equivalent call
				end
			end)
		end
	end

	local v8 = nil
	local v9 = false
	task.spawn(function()
		local action = findAction("Mannequin", "Move")

		if action then
			local touchStick = Instance.new("InputBinding")
			touchStick.Name = "TouchStick"

			touchStick.Type = Enum.InputBindingType.Scriptable

			touchStick.Parent = action

			v8 = touchStick
		end

		local action2 = findAction("Mannequin", "Sprint")

		if action2 then
			local inputBinding = addBinding(action2, "TouchSprint") -- inferred equivalent call
			v7 = inputBinding
			inputBinding:Fire(v9)
		end
	end)

	local v10 = nil
	task.spawn(function()
		v10 = findAction("Kick", "KickTool")
	end)

	local position = stick.Position
	local v11 = fadesOf(stick)

	local v12 = Vector2.zero

	local v13 = Vector2.zero

	local fill = knob and knob:FindFirstChild("Fill")
	local v14 = {}
	local v15 = nil
	local v16 = {}
	local v17 = nil
	local v18 = {}

	local result = {}
	local lastTime = 0
	local v19 = nil

	for i = 1, 6 do
		local frame = Instance.new("Frame")
		frame.Name = "TrailDot" .. i
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Size = UDim2.fromScale(0.045, 0.045)
		local backgroundColor

		if fill and fill:IsA("GuiObject") then
			backgroundColor = fill.BackgroundColor3
		else
			backgroundColor = color
		end

		frame.BackgroundColor3 = backgroundColor
		frame.BackgroundTransparency = 0.3
		frame.BorderSizePixel = 0
		frame.ZIndex = 2
		frame.Visible = false
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = frame
		frame.Parent = stick
		table.insert(v14, frame)
	end

	if knob and knob.ZIndex <= 2 then
		knob.ZIndex = 3
	end

	local v20 = 1
	local v21 = {}

	for i = 1, 16 do
		local from = 1 - (1 - (i - 1) / 16) * 0.3
		local v22 = 1 - ((i - 0.5) / 16) ^ 2 * 0.85
		local seen = v22 / v20

		local frame = Instance.new("Frame")
		frame.Name = "SprintEdge" .. i
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Size = UDim2.fromScale(from, from)
		frame.BackgroundTransparency = 1
		frame.ZIndex = 2
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Transparency = 1
		uiStroke.Parent = frame
		frame.Parent = stick
		table.insert(v21, { stroke = uiStroke, seen = seen, from = from })
		v20 = v22
	end

	local function sizeEdges() -- 1 equivalent call inferred from this helper
		local v22 = stick.AbsoluteSize.X / 2

		for _, v23 in v21 do
			v23.stroke.Thickness = math.max((1 - v23.from) * v22, 0)
		end
	end
	stick:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeEdges)
	sizeEdges() -- inferred equivalent call

	local function toScale(vector2: Vector2)
		local absoluteSize = gameUI.AbsoluteSize
		return UDim2.fromScale(vector2.X / math.max(absoluteSize.X, 1), vector2.Y / math.max(absoluteSize.Y, 1))
	end

	local clipToDeviceSafeArea = gameUI.ClipToDeviceSafeArea
	local touchArea = Instance.new("ScreenGui")
	touchArea.Name = "TouchArea"
	touchArea.ScreenInsets = Enum.ScreenInsets.None
	touchArea.IgnoreGuiInset = true
	touchArea.ResetOnSpawn = false
	local screen = Instance.new("Frame")
	screen.Name = "Screen"
	screen.BackgroundTransparency = 1
	screen.Size = UDim2.fromScale(1, 1)
	screen.Parent = touchArea
	touchArea.Parent = playerGui
	local v22 = { x = 0, y = 0, w = 1, h = 1 }

	local v23 = {
		panelPosition = buttons.Position,
		panelSize = buttons.Size,
		stickPosition = stick.Position,
		stickSize = stick.Size,
		cancelPosition = 0,
		cancelSize = 0
	}
	local cancelPosition

	if cancel then
		cancelPosition = cancel.Position
	else
		cancelPosition = UDim2.new()
	end

	v23.cancelPosition = cancelPosition
	local cancelSize

	if cancel then
		cancelSize = cancel.Size
	else
		cancelSize = UDim2.new()
	end

	v23.cancelSize = cancelSize

	local function inArea(udim: UDim2, flag: boolean) -- 3 equivalent calls inferred from this helper
		local absoluteSize = gameUI.AbsoluteSize
		local v24 = math.max(absoluteSize.X, 1)
		local v25 = math.max(absoluteSize.Y, 1)
		return UDim2.new(
			(not flag and 0 or v22.x / v24) + udim.X.Scale * v22.w / v24,
			udim.X.Offset,
			(not flag and 0 or v22.y / v25) + udim.Y.Scale * v22.h / v25,
			udim.Y.Offset
		)
	end

	local function set(p, p2: string, udim: UDim2) -- 6 equivalent calls inferred from this helper
		if p[p2] ~= udim then
			p[p2] = udim
		end
	end

	local function capped(instance, udim: UDim2, p: number)
		local absoluteSize = gameUI.AbsoluteSize
		local v24 = udim.X.Scale * absoluteSize.X + udim.X.Offset
		local v25 = udim.Y.Scale * absoluteSize.Y + udim.Y.Offset
		local uiAspectRatioConstraint = instance:FindFirstChildOfClass("UIAspectRatioConstraint")

		if uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > 0 then
			v25 = math.min(v25, v24 / uiAspectRatioConstraint.AspectRatio)
		end

		if p <= 0 or v25 <= p then
			return udim
		end

		local v26 = p / v25
		return UDim2.new(udim.X.Scale * v26, udim.X.Offset * v26, udim.Y.Scale * v26, udim.Y.Offset * v26)
	end

	local function placeInArea()
		if gameUI.AbsoluteSize.X < 1 or screen.AbsoluteSize.X < 1 then
			return
		end

		v22 = areaFor(
			screen.AbsolutePosition,
			screen.AbsoluteSize,
			gameUI.AbsolutePosition,
			gameUI.AbsoluteSize,
			playerGui.CurrentScreenOrientation
		)

		local rect = Rect.new(v22.x, v22.y, v22.x + v22.w, v22.y + v22.h)

		if mobile:GetAttribute("TouchArea") ~= rect then
			mobile:SetAttribute("TouchArea", rect)
		end

		set(buttons, "Position", inArea(v23.panelPosition, true)) -- inferred equivalent call
		set(buttons, "Size", capped(buttons, inArea(v23.panelSize, false), numberAttr(buttons, "MaxHeight", 360))) -- inferred equivalent call
		set(stick, "Size", capped(stick, inArea(v23.stickSize, false), numberAttr(stick, "MaxSize", 150))) -- inferred equivalent call

		if cancel then
			local v24 = cancel:GetAttribute("LayoutPosition")
			local layoutSize = cancel:GetAttribute("LayoutSize")
			local v25 = (type(layoutSize) ~= "number" or not (layoutSize > 0)) and 1 or layoutSize

			if typeof(v24) ~= "UDim2" then
				v24 = v23.cancelPosition
			end

			set(cancel, "Position", inArea(v24, true)) -- inferred equivalent call

			local v26 = capped(cancel, inArea(v23.cancelSize, false), numberAttr(cancel, "MaxSize", 67)) -- inferred equivalent call
			set(cancel, "Size", UDim2.new(v26.X.Scale * v25, v26.X.Offset * v25, v26.Y.Scale * v25, v26.Y.Offset * v25)) -- inferred equivalent call
		end

		position = inArea(v23.stickPosition, true)

		if v15 == nil then
			set(stick, "Position", position) -- inferred equivalent call
		end
	end

	for _, v24 in { gameUI, screen } do
		v24:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeInArea)
		v24:GetPropertyChangedSignal("AbsolutePosition"):Connect(placeInArea)
	end

	playerGui:GetPropertyChangedSignal("CurrentScreenOrientation"):Connect(placeInArea)

	if cancel then
		cancel.AttributeChanged:Connect(placeInArea)
	end

	local function onScreen(vector2: Vector2)
		local v24 = stick.AbsoluteSize.X / 2 + v22.h * 0.02
		local v25 = v22.x + v24
		local v26 = v22.x + v22.w - v24
		local v27 = v22.y + v24
		local v28 = v22.y + v22.h - v24
		return Vector2.new(
			math.clamp(vector2.X, v25, (math.max(v25, v26))),
			(math.clamp(vector2.Y, v27, (math.max(v27, v28))))
		)
	end

	local v24 = Vector2.zero
	local function setMove(vector2: Vector2) -- 3 equivalent calls inferred from this helper
		v24 = vector2

		if v8 then
			v8:Fire(vector2)
		end
	end
	local function setKnob(vector2: Vector2) -- 2 equivalent calls inferred from this helper
		if knob then
			local v25 = math.max(stick.AbsoluteSize.X, 1)
			knob.Position = UDim2.fromScale(0.5 + vector2.X / v25, 0.5 + vector2.Y / v25)
		end
	end
	local function record(at: Vector2)
		local now = os.clock()
		table.insert(v16, { t = now, at = at })

		while #v16 > 1 and now - v16[1].t > 0.5 do
			table.remove(v16, 1)
		end
	end

	local function showTrail(vector2: Vector2)
		local v25 = math.max(stick.AbsoluteSize.X, 1)
		local v26 = not knob and 0 or knob.AbsoluteSize.X / 2
		local v27 = v25 * 0.25 / 2
		local v28 = vector2.Magnitude - v26 * 1.15
		local visible = v9 and v27 < v28
		local v29

		if vector2.Magnitude > 0 then
			v29 = vector2.Unit
		else
			v29 = Vector2.zero
		end

		for k, v30 in v14 do
			v30.Visible = visible

			if not visible then
				continue
			end

			local v31 = v29 * (v27 + (v28 - v27) * (k - 1) / math.max(#v14 - 1, 1))
			v30.Position = UDim2.fromScale(0.5 + v31.X / v25, 0.5 + v31.Y / v25)
		end
	end
	local function setSprint(flag: boolean)
		if flag == v9 then
			return
		end

		v9 = flag

		if v7 then
			v7:Fire(flag)
		end

		local sprintColor = stick:GetAttribute("SprintColor")

		for _, v25 in v21 do
			local stroke = v25.stroke
			local color3

			if typeof(sprintColor) == "Color3" then
				color3 = sprintColor
			else
				color3 = color
			end

			stroke.Color = color3
			TweenService:Create(v25.stroke, tweenInfo, {
				Transparency = not flag and 1 or v25.seen
			}):Play()
		end
	end
	local function releaseStick()
		v15 = nil
		v17 = nil
		setSprint(false)
		showTrail(Vector2.zero)
		setMove(Vector2.zero) -- inferred equivalent call
		setKnob(Vector2.zero) -- inferred equivalent call
		record(Vector2.zero)
		stick.Position = position
		fade(v11, numberAttr(stick, "RestTransparency", 0.6), 0.15) -- inferred equivalent call
	end

	local function roomFrom(vector2: Vector2, vector2_2: Vector2, p: number)
		local v25 = v22.h * 0.005
		local minValue = 1e999

		if vector2_2.X < 0 then
			minValue = math.min(minValue, (vector2.X - v22.x - v25) / -vector2_2.X)
		elseif vector2_2.X > 0 then
			minValue = math.min(minValue, (v22.x + v22.w - v25 - vector2.X) / vector2_2.X)
		end

		if vector2_2.Y < 0 then
			minValue = math.min(minValue, (vector2.Y - v22.y - v25) / -vector2_2.Y)
		elseif vector2_2.Y > 0 then
			minValue = math.min(minValue, (v22.y + v22.h - v25 - vector2.Y) / vector2_2.Y)
		end

		return (math.max(minValue, p * 0.15))
	end

	local function stickTo(vector2: Vector2)
		local v25 = stick.AbsoluteSize.X / 2

		if v25 < 1 then
			return
		end

		if v17 and (vector2 - v17).Magnitude >= v22.h * 0.015 then
			v17 = nil
		end

		local v26

		if v17 then
			v26 = Vector2.zero
		else
			v26 = vector2 - v13
		end

		local v27 = if v26.Magnitude > 0 then v26.Unit else Vector2.zero
		local v28

		if v26.Magnitude > 0 then
			local v29 = math.max(numberAttr(stick, "Reach", 1), 0.5) -- inferred equivalent call
			v28 = math.min(v26.Magnitude / math.min(v25, roomFrom(v13, v27, v25)), v29)
		else
			v28 = 0
		end

		local v29 = v27 * v28 * v25
		setKnob(v29) -- inferred equivalent call
		local v30 = numberAttr(stick, "SprintAt", 0.9) -- inferred equivalent call

		if v9 then
			v30 -= 0.05
		end

		setSprint(v30 <= v28)
		showTrail(v29)
		record(Vector2.new(v29.X, -v29.Y) / v25)

		if v28 <= math.clamp(numberAttr(stick, "Deadzone", 0.12), 0, 0.9) then -- inferred equivalent call
			setMove(Vector2.zero) -- inferred equivalent call
		else
			setMove(Vector2.new(v27.X, -v27.Y)) -- inferred equivalent call
		end
	end

	function MobileControls.stickTouch()
		return v15
	end

	function MobileControls.stickMove()
		return v24, v9
	end

	function MobileControls.stickHistory(value: number?)
		local v25 = os.clock() - math.min(value or 0.5, 0.5)
		local result2 = {}

		for _, v26 in v16 do
			if v25 <= v26.t then
				table.insert(result2, { t = v26.t, x = v26.at.X, y = v26.at.Y })
			end
		end

		return result2
	end

	local v25 = false

	local v26 = {}

	local function holdButtonAt(vector2: Vector2)
		for k in v2 do
			local v27 = v6[k]

			if not (v27 and v27.hold and v27.button.Visible) then
				continue
			end

			local absolutePosition = v27.button.AbsolutePosition
			local absoluteSize = v27.button.AbsoluteSize

			if
				vector2.X >= absolutePosition.X
				and vector2.X <= absolutePosition.X + absoluteSize.X
				and vector2.Y >= absolutePosition.Y
				and vector2.Y <= absolutePosition.Y + absoluteSize.Y
			then
				return v27
			end
		end

		return nil
	end

	local function releaseHold(p) -- 2 equivalent calls inferred from this helper
		local v27 = v26[p]

		if not v27 then
			return
		end

		v26[p] = nil
		v27.entry.holder = nil

		if v27.entry.hold then
			v27.entry.hold:Fire(false)
		end
	end

	local function lifted(instance): boolean -- 6 equivalent calls inferred from this helper
		if typeof(instance) ~= "Instance" then
			return false
		end

		local userInputState = instance.UserInputState
		return userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel
	end

	local function freeTouches(p)
		local result2 = {}

		for k, v27 in v18 do
			if k == p or v26[k] then
				continue
			end

			table.insert(result2, v27)
		end

		return result2
	end

	function MobileControls.aiming(): boolean
		for k in v26 do
			if not lifted(k) then -- inferred equivalent call
				return true
			end
		end

		return false
	end

	local v27 = {}
	local v28 = false
	local v29 = not cancel and {} or fadesOf(cancel)

	if cancel then
		Button.bind(cancel)
	end

	local v30 = nil
	local flag = false
	local function kicks()
		if flag then
			return v30
		end

		flag = true
		local kickClient = script.Parent:FindFirstChild("KickClient")

		if kickClient and kickClient:IsA("ModuleScript") then
			local success, result2 = pcall(require, kickClient)

			if success and type(result2) == "table" then
				v30 = result2
			end
		end

		return v30
	end

	local function cancelWanted(): boolean -- 1 equivalent call inferred from this helper
		if not (cancel and v25 and buttons.Visible) then
			return false
		end

		local v31 = kicks()
		return v31 ~= nil and type(v31.cancellable) == "function" and v31.cancellable() == true
	end

	local function showCancel(flag2: boolean)
		local v31 = cancel

		if not v31 or flag2 == v28 then
			return
		end

		v28 = flag2

		if flag2 then
			TweenInfo.new(0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

			for _, v32 in v29 do
				local v36 = v32.base + (1 - v32.base) * 1

				v32.inst[v32.prop] = v36
			end

			v31.Visible = true
			fade(v29, 0, 0.1)
		else
			fade(v29, 1, 0.1)
			task.delay(0.1, function()
				if not v28 then
					v31.Visible = false
				end
			end)
		end
	end

	local function onCancel(vector2: Vector2): boolean -- 1 equivalent call inferred from this helper
		local v31 = cancel

		if not (v31 and v28 and v31.Visible) then
			return false
		end

		local absolutePosition = v31.AbsolutePosition
		local absoluteSize = v31.AbsoluteSize
		return vector2.X >= absolutePosition.X
			and vector2.X <= absolutePosition.X + absoluteSize.X
			and vector2.Y >= absolutePosition.Y
			and vector2.Y <= absolutePosition.Y + absoluteSize.Y
	end

	function MobileControls.owns(p): boolean
		if v26[p] == nil and v18[p] == nil and v27[p] == nil and result[p] == nil then
			if v15 == nil then
				return false
			end

			return p == v15
		end

		return true
	end

	local function takeFree(p, vector2: Vector2)
		local flag2 = false

		if v15 ~= nil and p ~= v15 and os.clock() - lastTime >= 0.25 then
			local v31 = stick.AbsoluteSize.X / 2

			if v31 >= 1 and (vector2 - v12).Magnitude <= numberAttr(stick, "TakeOver", 1.25) * v31 then -- inferred equivalent call
				result[v15] = true
				releaseStick()
				flag2 = true
			end
		end

		local v31, v32, v36, absoluteSize

		if flag2 then
			v15 = p
			lastTime = os.clock()
			v12 = onScreen(vector2)
			v13 = vector2

			if (vector2 - v12).Magnitude > 0.5 then
				v31 = vector2
			end

			v17 = v31
			v32 = stick
			v36 = v12
			absoluteSize = gameUI.AbsoluteSize
			v32.Position = UDim2.fromScale(v36.X / math.max(absoluteSize.X, 1), v36.Y / math.max(absoluteSize.Y, 1))
			fade(v11, 0, 0.08)
			stickTo(vector2)
		else
			if v15 == nil and vector2.X - v22.x <= numberAttr(stick, "ZoneWidth", 0.5) * v22.w then -- inferred equivalent call
				local v38 = vector2.Y - v22.y

				if numberAttr(stick, "ZoneTop", 0.35) * v22.h <= v38 then -- inferred equivalent call
					v15 = p
					lastTime = os.clock()
					v12 = onScreen(vector2)
					v13 = vector2

					if (vector2 - v12).Magnitude > 0.5 then
						v31 = vector2
					end

					v17 = v31
					v32 = stick
					v36 = v12
					absoluteSize = gameUI.AbsoluteSize
					v32.Position = UDim2.fromScale(
						v36.X / math.max(absoluteSize.X, 1),
						v36.Y / math.max(absoluteSize.Y, 1)
					)
					fade(v11, 0, 0.08)
					stickTo(vector2)
					return
				end
			end

			v18[p] = vector2

			local v37 = freeTouches(p)
			local v38

			if #v37 == 1 then
				v38 = (vector2 - v37[1]).Magnitude
			end

			v19 = v38
		end
	end
	local function touchEnded(instance)
		result[instance] = nil
		releaseHold(instance) -- inferred equivalent call
		local v31 = v27[instance]

		if v31 then
			v27[instance] = nil
			local v32

			if typeof(instance) == "Instance" then
				v32 = instance.UserInputState == Enum.UserInputState.Cancel
			else
				v32 = false
			end

			if not v32 and os.clock() - v31.t <= 0.5 then
				local v36 = kicks()

				if v36 and type(v36.cancel) == "function" then
					v36.cancel()
				end
			end
		end

		if instance == v15 then
			releaseStick()
		elseif v18[instance] then
			v18[instance] = nil
			v19 = nil
		end
	end
	local function touchBegan(holder, vector2: Vector2, flag2: boolean)
		if not v25 then
			return
		end

		if v26[holder] or v18[holder] or v27[holder] or result[holder] or v15 ~= nil and holder == v15 then
			touchEnded(holder)
		end

		local from = vector2 - gameUI.AbsolutePosition

		if onCancel(vector2) then -- inferred equivalent call
			v27[holder] = { from = from, t = os.clock() }
			return
		end

		local entry = holdButtonAt(vector2)

		if entry then
			if entry.holder ~= nil then
				touchEnded(entry.holder)
			end

			entry.holder = holder
			v26[holder] = { entry = entry, from = from, turning = false }
			v18[holder] = from

			if entry.hold then
				entry.hold:Fire(true)
			end
		else
			if flag2 then
				return
			end

			takeFree(holder, from)
		end
	end
	local function touchMoved(p, vector2: Vector2)
		local v31 = vector2 - gameUI.AbsolutePosition
		local v32 = v27[p]

		if v32 then
			if (v31 - v32.from).Magnitude < v22.h * 0.03 then
				return
			end

			v27[p] = nil
			takeFree(p, v32.from)
		end

		if p == v15 then
			lastTime = os.clock()
			stickTo(v31)
		else
			local v36 = v18[p]

			if not v36 then
				return
			end

			local v37 = v26[p]

			if v37 and not v37.turning then
				if (v31 - v37.from).Magnitude < 0.015 * gameUI.AbsoluteSize.Y then
					return
				end

				v37.turning = true
				v36 = v31
			end

			v18[p] = v31

			local v38 = v37 and {} or freeTouches(p)

			if #v38 == 0 then
				local turnBy = GameCamera.turnBy

				if turnBy then
					turnBy((v31 - v36) * numberAttr(mobile, "TurnSpeed", 2.4)) -- inferred equivalent call
				end
			elseif #v38 == 1 then
				local magnitude = (v31 - v38[1]).Magnitude
				local zoomBy = GameCamera.zoomBy

				if v19 and magnitude > 1 and zoomBy then
					zoomBy(v19 / magnitude)
				end

				v19 = magnitude
			end
		end
	end
	local function releaseAll() -- 1 equivalent call inferred from this helper
		for k in v26 do
			releaseHold(k) -- inferred equivalent call
		end

		if v15 ~= nil then
			releaseStick()
		end

		table.clear(v18)
		table.clear(v27)
		table.clear(result)
		v19 = nil
	end

	local function letGoForMenu()
		if v15 ~= nil then
			result[v15] = true
			releaseStick()
		end

		for k in v18 do
			if v26[k] then
				continue
			end

			result[k] = true
			v18[k] = nil
		end

		v19 = nil
	end

	local function dropLifted()
		for k in v26 do
			if lifted(k) then -- inferred equivalent call
				touchEnded(k)
			end
		end

		for k in v18 do
			if lifted(k) then -- inferred equivalent call
				touchEnded(k)
			end
		end

		for k in v27 do
			if lifted(k) then -- inferred equivalent call
				touchEnded(k)
			end
		end

		if v15 ~= nil and lifted(v15) then -- inferred equivalent call
			touchEnded(v15)
		end

		for k in result do
			if lifted(k) then -- inferred equivalent call
				result[k] = nil
			end
		end
	end

	UserInputService.TouchStarted:Connect(function(holder, flag2: boolean)
		touchBegan(holder, Vector2.new(holder.Position.X, holder.Position.Y), flag2)
	end)
	UserInputService.TouchMoved:Connect(function(p)
		touchMoved(p, Vector2.new(p.Position.X, p.Position.Y))
	end)
	UserInputService.TouchEnded:Connect(touchEnded)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			touchEnded(input)
		end
	end)
	UserInputService.WindowFocusReleased:Connect(releaseAll)
	GuiService.MenuOpened:Connect(letGoForMenu)

	if RunService:IsStudio() then
		MobileControls.test = {
			began = touchBegan,
			moved = touchMoved,
			ended = touchEnded,
			areaFor = areaFor,
			area = function()
				return v22
			end,
			cancelShown = function()
				return v28
			end,
			menuOpened = letGoForMenu,
			dropped = function()
				return result
			end
		}
	end

	local function keepHidden(guiObject) -- 2 equivalent calls inferred from this helper
		if v25 and guiObject:IsA("GuiObject") and guiObject.Visible and table.find(v3, guiObject.Name) then
			guiObject.Visible = false
		end
	end
	local function watchReplaced(guiObject)
		if guiObject:IsA("GuiObject") and table.find(v3, guiObject.Name) then
			guiObject:GetPropertyChangedSignal("Visible"):Connect(function()
				keepHidden(guiObject) -- inferred equivalent call
			end)
			keepHidden(guiObject) -- inferred equivalent call
		end
	end

	for _, child in gameUI:GetChildren() do
		watchReplaced(child)
	end

	gameUI.ChildAdded:Connect(watchReplaced)

	local function restoreReplaced()
		local kickTools = gameUI:FindFirstChild("KickTools")

		if kickTools and kickTools:IsA("GuiObject") then
			kickTools.Visible = preferredInput() ~= "Gamepad"
		end

		local controls = gameUI:FindFirstChild("Controls")

		if controls and controls:IsA("GuiObject") then
			controls.Visible = preferredInput() ~= "Touch"
		end
	end

	local function show()
		local visible = preferredInput() == "Touch" or mobile:GetAttribute("AlwaysShow") == true

		if visible == v25 then
			return
		end

		v25 = visible
		gameUI.ClipToDeviceSafeArea = not visible and clipToDeviceSafeArea
		placeInArea()
		buttons.Visible = visible

		if v10 then
			v10.Enabled = not visible
		end

		if visible then
			for _, childName in v3 do
				local guiObject = gameUI:FindFirstChild(childName)

				if not (guiObject and v25 and guiObject:IsA("GuiObject") and guiObject.Visible) then
					continue
				end

				if not table.find(v3, guiObject.Name) then
					continue
				end

				guiObject.Visible = false
			end

			releaseStick()
		else
			restoreReplaced()
			releaseAll() -- inferred equivalent call
			local v31 = cancel

			if v31 and v28 ~= false then
				v28 = false

				fade(v29, 1, 0.1)
				task.delay(0.1, function()
					if not v28 then
						v31.Visible = false
					end
				end)
			end
		end

		stick.Visible = visible
	end

	local v31 = 0
	RunService.Heartbeat:Connect(function()
		if not v25 then
			return
		end

		dropLifted()

		local now = os.clock()

		if v31 <= now then
			v31 = now + 0.5
			placeInArea()
		end

		if v10 and v10.Enabled then
			v10.Enabled = false
		end

		for _, childName in v3 do
			local guiObject = gameUI:FindFirstChild(childName)

			if not (guiObject and v25 and guiObject:IsA("GuiObject") and guiObject.Visible) then
				continue
			end

			if not table.find(v3, guiObject.Name) then
				continue
			end

			guiObject.Visible = false
		end

		local v32 = situation()
		local v36 = math.clamp(numberAttr(buttons, "Dim", 0.55), 0, 1) -- inferred equivalent call
		local v37 = numberAttr(buttons, "FadeTime", 0.15) -- inferred equivalent call

		for k, v38 in v6 do
			local v39 = MobileControls.litFor[k]

			if not (v38.when or v39) then
				continue
			end

			local lit

			if v39 then
				lit = v39()
			else
				lit = v32[v38.when] ~= false
			end

			if lit == v38.lit then
				continue
			end

			fade(v38.fades, lit and 0 or v36, v38.lit == nil and 0 or v37)
			v38.lit = lit
		end

		local serverTimeNow = workspace:GetServerTimeNow()
		local v38 = math.clamp(numberAttr(buttons, "CooldownDark", 0.6), 0, 1) -- inferred equivalent call

		for _, v39 in v6 do
			local cooldown = v39.cooldown

			if not cooldown then
				continue
			end

			local attribute = LocalPlayer:GetAttribute(cooldown.name .. "ReadyAt")
			local attribute2 = LocalPlayer:GetAttribute(cooldown.name .. "Cooldown")
			local v40 = (type(attribute) ~= "number" or type(attribute2) ~= "number" or not (attribute2 > 0)) and 0
				or math.clamp((attribute - serverTimeNow) / attribute2, 0, 1)

			cooldown.cover.Visible = v40 > 0

			if not (v40 > 0) then
				continue
			end

			cooldown.cover.BackgroundTransparency = 1 - v38

			cooldown.edge.Offset = Vector2.new(0.5 - v40, 0)
		end

		local lock = v6.Lock

		if lock then
			setOn(lock, GameCamera.isLocked()) -- inferred equivalent call
		end

		showCancel(cancelWanted()) -- inferred equivalent call
	end)

	pcall(function()
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)
	end)
	UserInputService.LastInputTypeChanged:Connect(show)
	mobile:GetAttributeChangedSignal("AlwaysShow"):Connect(show)
	show()
end

return MobileControls