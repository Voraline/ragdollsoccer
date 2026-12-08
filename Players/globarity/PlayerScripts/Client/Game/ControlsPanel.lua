local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require((Game:WaitForChild("Dribble")))
local Rules = Dribble.Rules
local BallSide = require((script.Parent:WaitForChild("BallSide")))
local KeeperRules = require((Game:WaitForChild("KeeperRules")))

local KickClient = script.Parent:FindFirstChild("KickClient")
local module

if KickClient and KickClient:IsA("ModuleScript") then
	module = require(KickClient)
else
	module = nil
end

local Lobby = script.Parent:FindFirstChild("Lobby")
local module2

if Lobby and Lobby:IsA("ModuleScript") then
	module2 = require(Lobby)
else
	module2 = nil
end

local PadGlyphs = script.Parent:FindFirstChild("PadGlyphs")
local module3

if PadGlyphs and PadGlyphs:IsA("ModuleScript") then
	module3 = require(PadGlyphs)
else
	module3 = nil
end

local color = Color3.fromHex("171512")

local function numberAttr(instance, attributeName: string) -- 6 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else 0
end

local function characterById(p: number)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and numberAttr(model, Rules.ATTR_CHARACTER_ID) == p then -- inferred equivalent call
			return model
		end
	end

	return nil
end

local function situation()
	local character = LocalPlayer.Character
	local v = CollectionService:GetTagged("SoccerBall")[1]
	local v2

	if character then
		v2 = numberAttr(character, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
	else
		v2 = 0
	end

	local v3

	if v then
		v3 = numberAttr(v, Rules.ATTR_POSSESSOR) -- inferred equivalent call
	else
		v3 = 0
	end

	local haveBall

	if v3 == 0 then
		haveBall = false
	else
		haveBall = v3 == v2
	end

	local opponentHasBall

	if v3 == 0 or haveBall then
		opponentHasBall = false
	else
		local v4 = characterById(v3)
		local team

		if character then
			team = character:GetAttribute("Team")
		end

		if v4 == nil then
			opponentHasBall = false
		else
			opponentHasBall = team == nil or v4:GetAttribute("Team") ~= team
		end
	end

	local v4 = BallSide.get()
	local firstToBall = BallSide.firstToBall()
	local inHands

	if haveBall then
		if v == nil then
			inHands = false
		else
			inHands = v:GetAttribute(Rules.ATTR_PATH) == ""
		end
	else
		inHands = haveBall
	end

	local keeper

	if character == nil then
		keeper = false
	else
		keeper = character:GetAttribute("Role") == "Goalkeeper"
	end

	local v5 = keeper and KeeperRules.inBox(character, KeeperRules.BOX_SLACK) ~= false
	local goalieControls

	if keeper then
		if v5 then
			goalieControls = (not haveBall or inHands) and true or false or inHands
		else
			goalieControls = inHands
		end
	else
		goalieControls = keeper
	end

	return {
		CanKick = v3 == 0 or haveBall,
		HaveBall = haveBall,
		NoBall = not haveBall,
		OpponentHasBall = opponentHasBall,
		NoOpponentBall = v4 ~= "Opponent",
		FirstToBall = firstToBall,
		NotFirstToBall = not firstToBall,
		Keeper = keeper,
		GoalieControls = goalieControls,
		FielderControls = not goalieControls,
		KeeperInBox = v5 and not inHands,
		NotKeeperInBox = not v5,
		InHands = inHands,
		NotInHands = not inHands,
		Charging = module ~= nil and module.cancellable ~= nil and module.cancellable()
	}
end

local v = nil
local function diveMode(): string
	if v == nil then
		local settings = script.Parent:FindFirstChild("Settings")
		local v2

		if settings and settings:IsA("ModuleScript") then
			v2 = require(settings)
		else
			v2 = false
		end

		v = v2
	end

	if v and v.get("SimpleKeeperDives") == true then
		return "Simple"
	end

	return "Classic"
end

local function roleShows(role: string?, flag: boolean) -- 1 equivalent call inferred from this helper
	if role == "Goalkeeper" then
		return flag
	end

	return role ~= "Fielder" or not flag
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

local function nameKeys(folder)
	for _, descendant in folder:GetDescendants() do
		local keyCode = descendant:GetAttribute("KeyCode")

		if type(keyCode) ~= "string" then
			continue
		end

		local success, result = pcall(function()
			return Enum.KeyCode[keyCode]
		end)

		if not (success and typeof(result) == "EnumItem") then
			continue
		end

		local text = descendant:FindFirstChild("Text")
		local glyph = descendant:FindFirstChild("Glyph")

		if keyCode:match("^Button") or keyCode:match("^DPad") or keyCode:match("^Thumbstick") then
			local image

			if module3 then
				image = module3.image(result)
			else
				image = UserInputService:GetImageForKeyCode(result)
			end

			local visible

			if image == "" or glyph == nil then
				visible = false
			else
				visible = glyph:IsA("ImageLabel")
			end

			if visible then
				glyph.Image = image
			end

			if glyph and glyph:IsA("GuiObject") then
				glyph.Visible = visible
			end

			if text and text:IsA("GuiObject") then
				text.Visible = not visible
			end
		elseif #keyCode == 1 and text and text:IsA("TextLabel") then
			local stringForKeyCode = UserInputService:GetStringForKeyCode(result)

			if #stringForKeyCode == 1 then
				text.Text = stringForKeyCode:upper()
			end
		end
	end
end

local function partsOf(folder)
	local v2 = {}
	local function add(instance, prop: string, dim: string) -- 4 equivalent calls inferred from this helper
		local base = instance[prop]

		if base < 1 then
			table.insert(v2, { inst = instance, prop = prop, base = base, dim = dim })
		end
	end
	local keys = folder:FindFirstChild("Keys")

	for _, instance in { folder, unpack(folder:GetDescendants()) } do
		local v3

		if keys == nil then
			v3 = false
		else
			v3 = instance == keys or instance:IsDescendantOf(keys)
		end

		if instance:IsA("GuiObject") then
			add(instance, "BackgroundTransparency", v3 and "DimKey" or "DimBackground") -- inferred equivalent call
		end

		if instance:IsA("TextLabel") then
			add(instance, "TextTransparency", v3 and "DimKey" or "DimText") -- inferred equivalent call
		elseif instance:IsA("ImageLabel") then
			add(instance, "ImageTransparency", v3 and "DimKey" or "DimText") -- inferred equivalent call
		elseif instance:IsA("UIStroke") then
			add(instance, "Transparency", v3 and "DimKey" or "DimBackground") -- inferred equivalent call
		end
	end

	return v2
end

local function addShade(instance, folder)
	local zIndex = folder.ZIndex

	for _, guiObject in folder:GetDescendants() do
		if guiObject:IsA("GuiObject") then
			zIndex = math.max(zIndex, guiObject.ZIndex)
		end
	end

	local cooldownDark = instance:GetAttribute("CooldownDark")
	local cooldown = Instance.new("Frame")
	cooldown.Name = "Cooldown"

	cooldown.AnchorPoint = Vector2.new(1, 0)
	cooldown.Position = UDim2.fromScale(1, 0)
	cooldown.Size = UDim2.fromScale(1, 1)
	cooldown.BackgroundColor3 = color
	cooldown.BackgroundTransparency = 1 - math.clamp(type(cooldownDark) ~= "number" and 0.55 or cooldownDark, 0, 1)
	cooldown.BorderSizePixel = 0
	cooldown.ZIndex = zIndex + 1
	cooldown.Visible = false
	cooldown.Parent = folder
	return cooldown
end

local function rowsOf(controls, instance)
	local result = {}

	for _, guiObject in instance:GetChildren() do
		local litWhen = guiObject:GetAttribute("LitWhen")
		local showWhen = guiObject:GetAttribute("ShowWhen")
		local cooldownOf = guiObject:GetAttribute("CooldownOf")
		local diveMode2 = guiObject:GetAttribute("DiveMode")
		local role = guiObject:GetAttribute("Role")
		local when = type(litWhen) ~= "string" and "" or litWhen
		local show = type(showWhen) ~= "string" and "" or showWhen

		if type(cooldownOf) ~= "string" or cooldownOf == "" then
			cooldownOf = nil
		end

		if type(diveMode2) ~= "string" or diveMode2 == "" then
			diveMode2 = nil
		end

		if type(role) ~= "string" or role == "" then
			role = nil
		end

		if not (guiObject:IsA("GuiObject") and (when ~= "" or show ~= "" or cooldownOf or diveMode2 or role)) then
			continue
		end

		local shade

		if cooldownOf then
			shade = addShade(controls, guiObject)
		end

		table.insert(result, {
			frame = guiObject,
			when = when,
			show = show,
			mode = diveMode2,
			role = role,
			lit = nil,
			parts = partsOf(guiObject),
			cooldown = cooldownOf,
			shade = shade
		})
	end

	return result
end

local function cooldownProgress(cooldown: string)
	local attribute = LocalPlayer:GetAttribute(cooldown .. "ReadyAt")

	if type(attribute) ~= "number" then
		return nil
	end

	local v2 = attribute - workspace:GetServerTimeNow()

	if v2 <= 0 then
		return nil
	end

	local v3 = numberAttr(LocalPlayer, cooldown .. "Cooldown") -- inferred equivalent call

	if v3 <= 0 then
		return 0
	end

	return (math.clamp(1 - v2 / v3, 0, 1))
end

local function setLit(controls, p, lit: boolean, flag: boolean, flag2: boolean?)
	p.lit = lit
	local v2 = numberAttr(controls, "FadeTime") -- inferred equivalent call
	local tweenInfo = TweenInfo.new(not flag and 0 or v2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	for _, part in p.parts do
		local v3

		if lit then
			v3 = 0
		else
			v3 = math.clamp(numberAttr(controls, part.dim), 0, 1) -- inferred equivalent call
		end

		local v4 = part.base + (1 - part.base) * v3

		if flag2 and flag and v2 > 0 then
			part.inst[part.prop] = 1
		end

		if flag and v2 > 0 then
			TweenService:Create(part.inst, tweenInfo, { [part.prop] = v4 }):Play()
		else
			part.inst[part.prop] = v4
		end
	end
end

local v2 = pcall(function()
	return Instance.new("TextLabel").LocalizedText
end)

local function shownText(p) -- 3 equivalent calls inferred from this helper
	if v2 then
		local localizedText = p.LocalizedText

		if type(localizedText) == "string" and localizedText ~= "" then
			return localizedText
		end
	end

	return p.ContentText
end

local v3 = {}
local set = {}

local function boundsOf(text: string, fontFace, size: number)
	local v4 = fontFace.Family .. "|" .. fontFace.Weight.Name .. "|" .. fontFace.Style.Name .. "|" .. size .. "|" .. text
	local v5 = v3[v4]

	if v5 or set[v4] then
		return v5
	end

	set[v4] = true
	task.spawn(function()
		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Text = text
		getTextBoundsParams.Font = fontFace
		getTextBoundsParams.Size = size
		getTextBoundsParams.Width = 100000
		local success, result = pcall(function()
			return TextService:GetTextBoundsAsync(getTextBoundsParams)
		end)

		if success and typeof(result) == "Vector2" then
			v3[v4] = result
			return
		end

		v3[v4] = Vector2.zero
		warn("[ControlsPanel] couldn't measure a row's text:", result)
	end)
	return nil
end

local function widthsFor(p, p2: number)
	local text = shownText(p) -- inferred equivalent call

	if text == "" then
		return 0, 0
	end

	local fontFace = p.FontFace

	local v4 = boundsOf(text, fontFace, 100)

	if not v4 then
		return nil, nil
	end

	if v4.Y <= 0 then
		return 0, 0
	end

	local v5 = math.clamp(math.floor(p2 * 100 / v4.Y), 1, 100)
	local v6 = boundsOf(text, fontFace, v5)

	if v6 and p2 < v6.Y and v5 > 1 then
		v5 -= 1
		v6 = boundsOf(text, fontFace, v5)
	end

	local v7

	if v5 > 1 then
		v7 = boundsOf(text, fontFace, v5 - 1)
	else
		v7 = v6
	end

	if v6 and v7 then
		return v6.X, v7.X
	end

	return nil, nil
end

local function leftOf(data) -- 5 equivalent calls inferred from this helper
	return data.Position.X.Scale - data.AnchorPoint.X * data.Size.X.Scale
end

local function setX(state, p: number, p2: number)
	local position = state.Position
	local size = state.Size
	state.Size = UDim2.new(p2, size.X.Offset, size.Y.Scale, size.Y.Offset)
	state.Position = UDim2.new(p + state.AnchorPoint.X * p2, position.X.Offset, position.Y.Scale, position.Y.Offset)
end

local function fitOf(guiObject, translateKeys: boolean)
	local keys = guiObject:FindFirstChild("Keys")
	local label = guiObject:FindFirstChild("Label")

	if not (keys and keys:IsA("GuiObject") and label and label:IsA("TextLabel")) then
		return nil
	end

	if leftOf(label) < leftOf(keys) + keys.Size.X.Scale - 0.01 then -- inferred equivalent call
		return nil
	end

	local pieces = {}

	for _, guiObject2 in keys:GetChildren() do
		if not guiObject2:IsA("GuiObject") then
			continue
		end

		table.insert(pieces, {
			inst = guiObject2,
			left = leftOf(guiObject2), -- inferred equivalent call
			width = guiObject2.Size.X.Scale
		})

		local text = guiObject2:FindFirstChild("Text")

		if text and text:IsA("TextLabel") then
			text.AutoLocalize = translateKeys
		end
	end

	table.sort(pieces, function(a, b): boolean
		return a.left < b.left
	end)

	return {
		row = guiObject,
		keys = keys,
		label = label,
		width = guiObject.Size.X.Scale,
		keysLeft = leftOf(keys), -- inferred equivalent call
		keysWidth = keys.Size.X.Scale,
		labelLeft = leftOf(label), -- inferred equivalent call
		labelWidth = label.Size.X.Scale,
		pieces = pieces,
		applied = nil,
		seen = ""
	}
end

local function unfit(state)
	if state.applied == nil then
		return
	end

	state.applied = nil
	local row = state.row
	row.Size = UDim2.new(state.width, row.Size.X.Offset, row.Size.Y.Scale, row.Size.Y.Offset)
	setX(state.keys, state.keysLeft, state.keysWidth)
	setX(state.label, state.labelLeft, state.labelWidth)

	for _, piece in state.pieces do
		setX(piece.inst, piece.left, piece.width)
	end
end

local function fit(state, x: number, y: number, p: number): boolean
	local row = state.row
	local v4 = row.Size.Y.Scale * y + row.Size.Y.Offset
	local v5 = state.width * x

	if v4 <= 0 or v5 <= 0 then
		return true
	end

	local v6 = state.keys.Size.Y.Scale * v4 + state.keys.Size.Y.Offset
	local v7 = state.keysWidth * v5
	local v8 = 0
	local v9 = 0
	local v10 = {}
	local v11 = {}
	local v12 = false

	for k, piece in state.pieces do
		local v13 = piece.left * v7
		local v14 = piece.width * v7

		local text = piece.inst:FindFirstChild("Text")
		local v15

		if text and text:IsA("TextLabel") and text.Visible and piece.inst.Visible and text.Size.X.Scale > 0 then
			local v16 = piece.inst.Size.Y.Scale * v6 + piece.inst.Size.Y.Offset
			local v17, v18 = widthsFor(text, text.Size.Y.Scale * v16 + text.Size.Y.Offset)

			if v17 == nil or v18 == nil then
				return false
			end

			local scale = text.Size.X.Scale
			local offset = text.Size.X.Offset

			if v14 < (v18 - offset) / scale then
				v15 = math.max(v14, (v17 - offset) / scale * 1.04 + 1)
				v12 = true
			else
				v15 = v14
			end
		else
			v15 = v14
		end

		local v16

		if k == 1 then
			v16 = v13
		else
			v16 = v9 + (v13 - v8)
		end

		v10[k] = v16
		v11[k] = v15
		v8 = v13 + v14
		v9 = v16 + v15
	end

	local v13

	if #state.pieces > 0 then
		v13 = math.max(v7, v9 + (v7 - v8))
	else
		v13 = v7
	end

	local v14, v15 = widthsFor(state.label, state.label.Size.Y.Scale * v4 + state.label.Size.Y.Offset)

	if v14 == nil or v15 == nil then
		return false
	end

	local v16 = state.labelWidth * v5
	local v17

	if v16 < v15 then
		v17 = math.max(v16, v14 * 1.04 + 1)
		v12 = true
	else
		v17 = v16
	end

	if not v12 then
		unfit(state)
		return true
	end

	local v18 = state.keysLeft * v5
	local v19 = v18 + v13 + (state.labelLeft * v5 - (v18 + v7))
	local v20 = v5 - (state.labelLeft + state.labelWidth) * v5
	local v21 = v19 + v17 + v20

	local v22 = math.max(v5, p * x)

	if v22 < v21 then
		v17 = math.max(v16, v17 - (v21 - v22))
		v21 = v19 + v17 + v20
	end

	if v21 <= v5 then
		unfit(state)
		return true
	end

	row.Size = UDim2.new(v21 / x, row.Size.X.Offset, row.Size.Y.Scale, row.Size.Y.Offset)
	state.applied = row.Size.X.Scale
	setX(state.keys, v18 / v21, v13 / v21)
	setX(state.label, v19 / v21, v17 / v21)

	for k, piece in state.pieces do
		setX(piece.inst, v10[k] / v13, v11[k] / v13)
	end

	return true
end

local function seenOf(data, x: number, y: number, p: number)
	local v4 = {
		tostring(x),
		tostring(y),
		tostring(p),
		(tostring(data.row.Size.Y.Scale))
	}
	table.insert(v4, shownText(data.label)) -- inferred equivalent call

	for _, piece in data.pieces do
		local text = piece.inst:FindFirstChild("Text")

		if not (text and text:IsA("TextLabel")) then
			continue
		end

		local v5 = text.Visible and piece.inst.Visible and "+" or "-"
		table.insert(v4, v5 .. shownText(text)) -- inferred equivalent call
	end

	return table.concat(v4, "\n")
end

local function keepFitted(controls, items) -- 1 equivalent call inferred from this helper
	local v4 = {}
	task.spawn(function()
		while controls:IsDescendantOf(game) do
			local maxRowWidth = controls:GetAttribute("MaxRowWidth")
			local v5 = (type(maxRowWidth) ~= "number" or not (maxRowWidth > 0)) and 2 or maxRowWidth
			local translateKeys = controls:GetAttribute("TranslateKeys") == true

			for _, item in items do
				local x = item.AbsoluteSize.X
				local y = item.AbsoluteSize.Y

				if x <= 0 or y <= 0 then
					continue
				end

				for _, guiObject in item:GetChildren() do
					if not guiObject:IsA("GuiObject") then
						continue
					end

					local v6 = v4[guiObject]

					if v6 and math.abs(guiObject.Size.X.Scale - (v6.applied or v6.width)) > 0.0001 then
						v6 = nil
					end

					if v6 == nil then
						v6 = fitOf(guiObject, translateKeys) or false
						v4[guiObject] = v6
					end

					if not v6 then
						continue
					end

					local seen = seenOf(v6, x, y, v5)

					if seen ~= v6.seen and fit(v6, x, y, v5) then
						v6.seen = seen
					end
				end
			end

			for k in v4 do
				if k.Parent == nil then
					v4[k] = nil
				end
			end

			task.wait(0.25)
		end
	end)
end

return {
	OnStart = function()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local gameUI = playerGui:WaitForChild("GameUI", 10)

		if not gameUI then
			warn("[ControlsPanel] no GameUI yet: no controls panel until it appears")
			gameUI = playerGui:WaitForChild("GameUI")
		end

		local controls = gameUI:FindFirstChild("Controls")

		if not (controls and controls:IsA("GuiObject")) then
			warn("[ControlsPanel] GameUI has no Controls (code/controls/BuildControlsUI.luau builds it)")
			return
		end

		local keyboard = controls:FindFirstChild("Keyboard")
		local gamepad = controls:FindFirstChild("Gamepad")
		local v4 = {}

		if keyboard then
			v4.KeyboardAndMouse = rowsOf(controls, keyboard)
		end

		if gamepad then
			v4.Gamepad = rowsOf(controls, gamepad)
		end

		local function renameKeys() -- 3 equivalent calls inferred from this helper
			local success, result = pcall(nameKeys, controls)

			if not success then
				warn("[ControlsPanel] couldn't name the keys on this device:", result)
			end
		end
		local v5 = ""
		local flag = false
		local function show()
			local v6 = preferredInput()

			if v6 == "Touch" then
				if controls.Visible then
					flag = true
				end

				controls.Visible = false
			elseif flag then
				flag = false
				controls.Visible = true
			end

			if keyboard and keyboard:IsA("GuiObject") then
				keyboard.Visible = v6 == "KeyboardAndMouse"
			end

			if gamepad and gamepad:IsA("GuiObject") then
				gamepad.Visible = v6 == "Gamepad"
			end

			if v6 ~= v5 then
				v5 = v6

				if v6 ~= "Touch" then
					renameKeys() -- inferred equivalent call
				end
			end
		end
		pcall(function()
			UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)
		end)
		UserInputService.LastInputTypeChanged:Connect(show)

		UserInputService.GamepadConnected:Connect(function()
			show()
			renameKeys() -- inferred equivalent call
		end)
		UserInputService.GamepadDisconnected:Connect(show)
		show()

		if module3 then
			module3.watch(function()
				if v5 ~= "Touch" then
					renameKeys() -- inferred equivalent call
				end
			end)
		end

		local v6 = {}

		if keyboard and keyboard:IsA("GuiObject") then
			table.insert(v6, keyboard)
		end

		if gamepad and gamepad:IsA("GuiObject") then
			table.insert(v6, gamepad)
		end

		keepFitted(controls, v6) -- inferred equivalent call
		local v7 = nil
		local v8 = nil
		RunService.Heartbeat:Connect(function()
			local v9 = v4[v5]

			if not (v9 and controls.Visible) then
				return
			end

			local v10 = situation()
			local v11 = diveMode()
			local goalieControls = v10.GoalieControls

			if v7 == nil then
				v7 = goalieControls
			elseif goalieControls == v7 then
				v8 = nil
			else
				local now = os.clock()
				local v12 = v8 or now
				v8 = v12

				if now - v12 >= 0.2 then
					v7 = goalieControls
					v8 = nil
				end
			end

			local character = LocalPlayer.Character
			local benched

			if module2 then
				benched = module2.benched
			end

			local v12

			if character == nil or character:GetAttribute("Team") == nil then
				v12 = false
			else
				v12 = benched == nil or not benched()
			end

			for _, v13 in v9 do
				local lit = v10[v13.when] ~= false

				if v13.show ~= "" or v13.mode or v13.role then
					local visible

					if v10[v13.show] == false or v13.mode ~= nil and v13.mode ~= v11 then
						visible = false
					else
						local role = v13.role
						visible = v7 == true
						visible = roleShows(role, visible) -- inferred equivalent call
					end

					if v13.frame.Visible ~= visible and (v12 or not visible) then
						v13.frame.Visible = visible

						if visible and v13.lit ~= nil then
							setLit(controls, v13, lit, true, true)
						end
					end
				end

				if lit ~= v13.lit then
					setLit(controls, v13, lit, v13.lit ~= nil)
				end

				local shade = v13.shade

				if not (shade and v13.cooldown) then
					continue
				end

				local v14 = cooldownProgress(v13.cooldown)
				shade.Visible = v14 ~= nil

				if v14 then
					shade.Size = UDim2.fromScale(1 - v14, 1)
				end
			end
		end)
	end
}