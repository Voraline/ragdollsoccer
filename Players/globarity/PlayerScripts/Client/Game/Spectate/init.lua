local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalizationService = game:GetService("LocalizationService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local Spectate = {
	STATE_WAIT = 90,
	TAP_GAP = 0.3,
	STEP = "PrivateSpectate",
	PRIORITY = Enum.RenderPriority.Camera.Value + 1,
	KEYS_PRIORITY = 180,
	FLY_PRIORITY = 101,
	MOUSE = "RIGHT MOUSE",
	GANTRY_BACKS = { 0.62, 0.48, 0.34, 0.2, 0.08 },
	GANTRY_UP = 0.55,
	GANTRY_OVER = 8,
	STADIUM = "ProStadium",
	BAR_SHRINK = 0.9,
	ID_GAP = 4,
	ID_GUI = "PrivateServerId",
	TRIANGLE = "rbxassetid://71828174823310",
	ARROW = 0.64,
	HELD = Color3.fromHex("EAEEEC"),
	PAUSE_W = 110,
	HIDE_W = 104,
	SHOT_WIDTH = 0.5,
	FOV_MIN = 14,
	FOV_MAX = 40,
	PAN = 2.4,
	ZOOM = 1.2,
	BALL_BACK = 26,
	BALL_UP = 11,
	BALL_FOV = 60,
	BALL_FOLLOW = 3.2,
	BALL_TURN = 1.3,
	BALL_GOING = 6,
	BALL_JUMP = 40,
	FREE_SPEED = 34,
	FREE_FAST = 95,
	FREE_EASE = 7,
	FREE_PITCH = 80,
	FREE_TURN_JUMP = 50,
	ROOM = 30,
	CEILING = 130,
	FLOOR = 1.5
}

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")
local color4 = Color3.fromHex("8A8274")
local color5 = Color3.fromHex("C9BC9F")
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local rbxassetfontsfamiliesRobotoCondensedjson2 = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.ExtraBold
)
local v = { "Broadcast", "Ball", "Free" }

function Spectate.OnStart()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
	local proMode = Game:FindFirstChild("ProMode")
	local privatePro = Game:FindFirstChild("PrivatePro")
	local privateRules = Game:FindFirstChild("PrivateRules")

	if not (proMode and privatePro and privateRules) then
		return
	end

	local module = require(proMode)

	if type(module.isPrivatePlace) ~= "function" or not (module.isPrivatePlace() and module.isPro()) then
		return
	end

	local module2 = require(privatePro)

	if workspace:GetAttribute(module2.SERVER_ATTR) ~= true then
		return
	end

	local module3 = require(privateRules)
	local child = ReplicatedStorage:WaitForChild(module3.STATE, Spectate.STATE_WAIT)
	local remoteEvent = child and child:WaitForChild(module3.REMOTE, 10)

	if not (child and remoteEvent and remoteEvent:IsA("RemoteEvent") and type(child:GetAttribute(module3.SPOTS_ATTR)) == "number") then
		return
	end

	local success, result = pcall(Spectate._run, child, remoteEvent, module3, proMode)

	if not success then
		warn("[Spectate] " .. tostring(result))
	end
end

function Spectate._run(instance, object, data, instance2)
	local parent = script.Parent
	local parent2 = parent.Parent
	local v2 = require((parent2:WaitForChild("InputActions")))
	local ui = parent:WaitForChild("UI")
	local Button = require((ui:WaitForChild("Button")))
	local GameCamera = require((parent:WaitForChild("GameCamera")))
	local MannequinClient = require((parent:WaitForChild("MannequinClient")))
	local Lobby = require((parent:WaitForChild("Lobby")))
	local Pitch = require((instance2:WaitForChild("Pitch")))
	local function optional(childName: string)
		local moduleScript = parent:FindFirstChild(childName)

		if not (moduleScript and moduleScript:IsA("ModuleScript")) then
			return nil
		end

		local success, result = pcall(require, moduleScript)

		if success and type(result) == "table" then
			return result
		end

		return nil
	end

	local moduleScript = parent:FindFirstChild("MobileControls")
	local result

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local success
		success, result = pcall(require, moduleScript)

		if not success or type(result) ~= "table" then
			result = nil
		end
	else
		result = nil
	end

	moduleScript = parent:FindFirstChild("PadGlyphs")
	local result2

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, moduleScript)

		if not success or type(result2) ~= "table" then
			result2 = nil
		end
	else
		result2 = nil
	end

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local watch = data.WATCH
	local currentCamera = workspace.CurrentCamera

	local v3 = nil
	task.spawn(function()
		local success, result3 = pcall(function()
			return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
		end)

		if success then
			v3 = result3
		end
	end)
	local function tr(p: string)
		local v4 = v3

		if v4 then
			local success, result3 = pcall(function()
				return v4:Translate(game, p)
			end)

			if success and type(result3) == "string" and result3 ~= "" then
				return result3
			end
		end

		return p
	end

	local function spots() -- 4 equivalent calls inferred from this helper
		local attribute = instance:GetAttribute(data.WATCHING_ATTR)
		local attribute2 = instance:GetAttribute(data.SPOTS_ATTR)
		local selected = type(attribute) ~= "number" and 0 or attribute

		if type(attribute2) == "number" then
			return selected, attribute2
		end

		return selected, data.SPOTS
	end

	local function spectating(): boolean -- 4 equivalent calls inferred from this helper
		return LocalPlayer:GetAttribute(data.SPECTATING_ATTR) == true
	end

	local v4 = -1e999
	local function ask(flag: boolean) -- 2 equivalent calls inferred from this helper
		local now = os.clock()

		if now - v4 < Spectate.TAP_GAP then
			return
		end

		v4 = now
		object:FireServer("spectate", flag)
	end

	local function place(p, p2, p3: number, p4: number, p5: number, p6: number) -- 4 equivalent calls inferred from this helper
		p.Position = UDim2.fromScale(p3 / p2.w, p4 / p2.h)
		p.Size = UDim2.fromScale(p5 / p2.w, p6 / p2.h)
	end
	local function frame(parent3, name: string, p, p2: number, p3: number, p4: number, p5: number, color6: Color3?) -- 4 equivalent calls inferred from this helper
		local frame2 = Instance.new("Frame")
		frame2.Name = name
		frame2.BorderSizePixel = 0
		frame2.BackgroundTransparency = color6 and 0 or 1
		frame2.BackgroundColor3 = color6 or color
		place(frame2, p, p2, p3, p4, p5) -- inferred equivalent call
		frame2.Parent = parent3
		return frame2
	end

	local function text(parent3, name: string, p, p2: number, p3: number, p4: number, p5: number, text2: string, color6: Color3, p6, p7)
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = name
		textLabel.BackgroundTransparency = 1
		textLabel.BorderSizePixel = 0
		textLabel.Text = text2
		textLabel.TextColor3 = color6
		textLabel.TextScaled = true
		textLabel.FontFace = p7 or rbxassetfontsfamiliesRobotoCondensedjson
		textLabel.TextXAlignment = p6 or Enum.TextXAlignment.Left
		textLabel.AutoLocalize = false
		place(textLabel, p, p2, p3, p4, p5) -- inferred equivalent call
		textLabel.Parent = parent3
		return textLabel
	end

	local function plainButton(parent3, name: string, p, p2: number, p3: number, p4: number, p5: number, backgroundColor: Color3) -- 4 equivalent calls inferred from this helper
		local textButton = Instance.new("TextButton")
		textButton.Name = name
		textButton.BorderSizePixel = 0
		textButton.AutoButtonColor = false
		textButton.AutoLocalize = false
		textButton.Text = ""
		textButton.BackgroundColor3 = backgroundColor
		place(textButton, p, p2, p3, p4, p5) -- inferred equivalent call
		textButton.Parent = parent3
		return textButton
	end

	local v5 = {}
	local function stroke(parent3, color6: Color3, thickness: number, spectateBar, h: number)
		local uiStroke = Instance.new("UIStroke")
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Color = color6
		uiStroke.Thickness = thickness
		uiStroke.LineJoinMode = Enum.LineJoinMode.Miter
		uiStroke.Parent = parent3
		table.insert(v5, { s = uiStroke, px = thickness, top = spectateBar, refH = h })
		return uiStroke
	end

	local function fitStrokes()
		for _, v6 in v5 do
			local y = v6.top.AbsoluteSize.Y

			if y > 0 then
				v6.s.Thickness = math.max(1, v6.px * y / v6.refH)
			end
		end
	end

	local v6 = {}
	local function bindAs(instance3, backgroundColor: Color3, onActivated)
		local v7 = v6[instance3]

		if v7 then
			v7()
			v6[instance3] = nil
		end

		instance3.BackgroundColor3 = backgroundColor

		TweenService:Create(instance3, TweenInfo.new(0), { BackgroundColor3 = backgroundColor }):Play()
		local scale = instance3:FindFirstChild("Scale")

		if not onActivated and scale and scale:IsA("UIScale") then
			TweenService:Create(scale, TweenInfo.new(0), { Scale = 1 }):Play()
		end

		if onActivated then
			v6[instance3] = Button.bind(instance3, { onActivated = onActivated })
		end
	end
	local function glyph(p)
		if result2 and type(result2.image) == "function" then
			local success, result3 = pcall(result2.image, p)

			if success and type(result3) == "string" then
				return result3
			end
		end

		return UserInputService:GetImageForKeyCode(p)
	end

	local v7 = nil
	local function pressSpectate()
		local v8, v9 = spots() -- inferred equivalent call

		if spectating() or v9 <= v8 then -- inferred equivalent call
			return
		end

		ask(true) -- inferred equivalent call
	end
	local v8 = nil
	local function paintButton()
		local v9 = v7

		if not v9 then
			return
		end

		local v10, v11 = spots() -- inferred equivalent call
		local v12

		if v11 <= v10 then
			v12 = not spectating() -- inferred equivalent call
		else
			v12 = false
		end

		local spectate = watch.SPECTATE
		local v13 = v3
		local result3

		if v13 then
			local success
			success, result3 = pcall(function()
				return v13:Translate(game, spectate)
			end)

			if not success or type(result3) ~= "string" or result3 == "" then
				result3 = spectate
			end
		else
			result3 = spectate
		end

		local v14 = string.format(watch.SPOTS, v10, v11)
		local v15 = v3
		local result4

		if v15 then
			local success
			success, result4 = pcall(function()
				return v15:Translate(game, v14)
			end)

			if not success or type(result4) ~= "string" or result4 == "" then
				result4 = v14
			end
		else
			result4 = v14
		end

		v9.Text = result3 .. "  " .. result4

		if v12 ~= v8 then
			v8 = v12
			v9.Interactable = not v12
			local textColor = if v12 then color4 else color
			v9.TextColor3 = textColor
			local v16 = if v12 then color5 else color2
			local v17

			if not v12 then
				v17 = pressSpectate
			end

			bindAs(v9, v16, v17)
		end
	end
	task.spawn(function()
		local teamSelect = gameUI:WaitForChild("TeamSelect", 60)
		local keeperToggle = teamSelect and teamSelect:WaitForChild("KeeperToggle", 60)

		if not (teamSelect and keeperToggle) then
			return
		end

		keeperToggle.Position = UDim2.fromScale(0.285, keeperToggle.Position.Y.Scale)
		local spectateToggle = Instance.new("TextButton")
		spectateToggle.Name = "SpectateToggle"
		spectateToggle.AnchorPoint = keeperToggle.AnchorPoint
		spectateToggle.Position = UDim2.fromScale(0.715, keeperToggle.Position.Y.Scale)
		spectateToggle.Size = keeperToggle.Size
		spectateToggle.BorderSizePixel = 0
		spectateToggle.AutoButtonColor = false
		spectateToggle.AutoLocalize = false
		spectateToggle.TextScaled = true
		spectateToggle.TextColor3 = color
		spectateToggle.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
		spectateToggle.ZIndex = keeperToggle.ZIndex
		local uiStroke = Instance.new("UIStroke")
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Color = color
		uiStroke.Thickness = 1.5
		uiStroke.Parent = spectateToggle
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingTop = UDim.new(0.18, 0)
		uiPadding.PaddingBottom = UDim.new(0.18, 0)
		uiPadding.Parent = spectateToggle
		spectateToggle.Parent = teamSelect
		v7 = spectateToggle
		paintButton()
	end)

	local v9 = { w = 870, h = 60 }
	local spectateBar = Instance.new("Frame")
	spectateBar.Name = "SpectateBar"
	spectateBar.BackgroundColor3 = color
	spectateBar.BorderSizePixel = 0
	spectateBar.AnchorPoint = Vector2.new(0.5, 1)
	spectateBar.Visible = false
	spectateBar.ZIndex = 4
	stroke(spectateBar, color2, 2, spectateBar, v9.h)
	moduleScript = "Title"
	local v10 = 16
	local v11 = 10
	local v12 = 130
	local v13 = 21
	local spectating2 = watch.SPECTATING
	local v14 = v3
	local result3

	if v14 then
		local success
		success, result3 = pcall(function()
			return v14:Translate(game, spectating2)
		end)

		if not success or type(result3) ~= "string" or result3 == "" then
			result3 = spectating2
		end
	else
		result3 = spectating2
	end

	text(
		spectateBar,
		moduleScript,
		v9,
		v10,
		v11,
		v12,
		v13,
		result3,
		color2,
		nil,
		rbxassetfontsfamiliesRobotoCondensedjson2
	)
	local v15 = text(spectateBar, "Spots", v9, 16, 33, 130, 15, "", color3)

	local v16 = { Broadcast = watch.BROADCAST, Ball = watch.BALL, Free = watch.FREE }
	local v17 = { w = 442, h = 42 }

	moduleScript = v17.w
	v10 = v17.h
	local parent3 = frame(spectateBar, "Cameras", v9, 158, 9, moduleScript, v10) -- inferred equivalent call
	stroke(parent3, color2, 2, spectateBar, v9.h)
	local v18 = { Broadcast = 186, Ball = 128, Free = 128 }
	local total = 0
	local v19 = {}
	local v20 = {}
	local v21 = "Broadcast"

	local function fn() end

	for _, v22 in v do
		local v23 = v18[v22]
		local v24 = v17.h
		local v25 = color
		local textButton = plainButton(parent3, v22, v17, total, 0, v23, v24, v25) -- inferred equivalent call
		v23 = "Label"
		local v26 = { w = v18[v22], h = v17.h }
		v24 = 10
		v25 = 12
		local v27 = v18[v22] - 20
		local v28 = v16[v22]
		local v29 = v3

		if v29 then
			local v30 = v28
			local success, result4 = pcall(function()
				return v29:Translate(game, v30)
			end)

			if success and type(result4) == "string" and result4 ~= "" then
				v28 = result4
			end
		end

		v19[v22] = text(textButton, v23, v26, v24, v25, v27, 18, v28, color2, Enum.TextXAlignment.Center)
		v20[v22] = textButton
		total += v18[v22]
	end

	moduleScript = 158 + v17.w + 12
	v10 = color2
	local parent4 = frame(spectateBar, "Key", v9, moduleScript, 17, 26, 26, v10) -- inferred equivalent call
	local v22 = text(
		parent4,
		"Letter",
		{ w = 26, h = 26 },
		0,
		4,
		26,
		18,
		"C",
		color,
		Enum.TextXAlignment.Center,
		rbxassetfontsfamiliesRobotoCondensedjson2
	)
	local glyph2 = Instance.new("ImageLabel")
	glyph2.Name = "Glyph"
	glyph2.BackgroundTransparency = 1
	glyph2.Size = UDim2.fromScale(0.84, 0.84)
	glyph2.Position = UDim2.fromScale(0.08, 0.08)
	glyph2.Visible = false
	glyph2.Parent = parent4
	v10 = "Switch"
	v11 = moduleScript + 32
	v12 = 22
	v13 = 84
	result3 = 15
	local switch = watch.SWITCH
	local v23 = v3
	local result4

	if v23 then
		local success
		success, result4 = pcall(function()
			return v23:Translate(game, switch)
		end)

		if not success or type(result4) ~= "string" or result4 == "" then
			result4 = switch
		end
	else
		result4 = switch
	end

	local v24 = text(spectateBar, v10, v9, v11, v12, v13, result3, result4, color2)
	v10 = moduleScript + 32 + 84 + 8
	moduleScript = v9.w - 8 - v10
	v11 = color2
	local textButton = plainButton(spectateBar, "Back", v9, v10, 9, moduleScript, 42, v11) -- inferred equivalent call
	v11 = "Label"
	local v25 = { w = moduleScript, h = 42 }
	v12 = 10
	v13 = 12
	result3 = moduleScript - 20
	moduleScript = 18
	local back = watch.BACK
	local v26 = v3

	if v26 then
		local success
		success, result4 = pcall(function()
			return v26:Translate(game, back)
		end)

		if not success or type(result4) ~= "string" or result4 == "" then
			result4 = back
		end
	else
		result4 = back
	end

	text(textButton, v11, v25, v12, v13, result3, moduleScript, result4, color, Enum.TextXAlignment.Center)
	bindAs(textButton, color2, function()
		ask(false) -- inferred equivalent call
	end)

	local v27 = v9.w
	moduleScript = Spectate.PAUSE_W
	v11 = color2
	local textButton2 = plainButton(spectateBar, "Pause", v9, v10, 9, moduleScript, 42, v11) -- inferred equivalent call
	moduleScript = "Label"
	local v28 = { w = Spectate.PAUSE_W, h = 42 }
	v11 = 10
	v12 = 12
	v13 = Spectate.PAUSE_W - 20
	result3 = 18
	local pause = data.UI.PAUSE
	local v29 = v3

	if v29 then
		local success
		success, result4 = pcall(function()
			return v29:Translate(game, pause)
		end)

		if not success or type(result4) ~= "string" or result4 == "" then
			result4 = pause
		end
	else
		result4 = pause
	end

	local v30 = text(textButton2, moduleScript, v28, v11, v12, v13, result3, result4, color, Enum.TextXAlignment.Center)
	textButton2.Visible = false

	local v31 = nil
	local hide

	if type(data.extras) == "function" and data.extras(instance).hideUi == true and type(watch.HIDE) == "string" then
		local v32 = Spectate.HIDE_W
		local backgroundColor = color2
		hide = Instance.new("TextButton")
		hide.Name = "Hide"
		hide.BorderSizePixel = 0
		hide.AutoButtonColor = false
		hide.AutoLocalize = false
		hide.Text = ""
		hide.BackgroundColor3 = backgroundColor
		place(hide, v9, v10, 9, v32, 42) -- inferred equivalent call
		hide.Parent = spectateBar

		v32 = "Label"
		local v38 = { w = Spectate.HIDE_W, h = 42 }
		backgroundColor = 10
		local v40 = Spectate.HIDE_W - 20
		local hide2 = watch.HIDE
		local v42 = v3
		local result5

		if v42 then
			local success
			success, result5 = pcall(function()
				return v42:Translate(game, hide2)
			end)

			if not success or type(result5) ~= "string" or result5 == "" then
				result5 = hide2
			end
		else
			result5 = hide2
		end

		text(hide, v32, v38, backgroundColor, 12, v40, 18, result5, color, Enum.TextXAlignment.Center)
	else
		hide = nil
	end

	local v32 = {}

	for _, guiObject in spectateBar:GetChildren() do
		if guiObject:IsA("GuiObject") then
			table.insert(v32, {
				g = guiObject,
				x = guiObject.Position.X.Scale * v9.w,
				w = guiObject.Size.X.Scale * v9.w
			})
		end
	end

	local function setBarEnd(visible: boolean)
		local v37 = Spectate.PAUSE_W + 8
		local v38 = not hide and 0 or Spectate.HIDE_W + 8
		v27 = v9.w + v38 + (not visible and 0 or v37)

		for _, v39 in v32 do
			local x = v39.x
			local v40

			if v39.g == textButton then
				v40 = v38 + (not visible and 0 or v37)
			else
				v40 = v39.g ~= textButton2 and 0 or v38
			end

			local v41 = x + v40
			v39.g.Position = UDim2.fromScale(v41 / v27, v39.g.Position.Y.Scale)
			v39.g.Size = UDim2.fromScale(v39.w / v27, v39.g.Size.Y.Scale)
		end

		textButton2.Visible = visible
	end

	if hide then
		setBarEnd(false)
	end

	spectateBar.Parent = gameUI

	local v37 = { w = 640, h = 36 }
	local spectateKeys = Instance.new("Frame")
	spectateKeys.Name = "SpectateKeys"
	spectateKeys.BackgroundColor3 = color
	spectateKeys.BackgroundTransparency = 0.15
	spectateKeys.BorderSizePixel = 0
	spectateKeys.AnchorPoint = Vector2.new(0.5, 1)
	spectateKeys.Visible = false
	spectateKeys.ZIndex = 4
	spectateKeys.Parent = gameUI
	local v38 = nil
	local function fillHint(flag: boolean)
		local v39 = flag and "pad" or "keys"

		if v38 == v39 then
			return
		end

		v38 = v39
		spectateKeys:ClearAllChildren()
		local v40

		if flag then
			v40 = {
				{
					keys = { Enum.KeyCode.Thumbstick1 },
					does = watch.MOVE
				},
				{
					keys = { Enum.KeyCode.Thumbstick2 },
					does = watch.LOOK
				},
				{
					keys = { Enum.KeyCode.ButtonL2, Enum.KeyCode.ButtonR2 },
					does = watch.UP_DOWN
				},
				{
					keys = { Enum.KeyCode.ButtonL3 },
					does = watch.FASTER
				}
			}
		else
			v40 = {
				{
					keys = { "W A S D" },
					does = watch.MOVE
				},
				{
					keys = { Spectate.MOUSE },
					does = watch.LOOK
				},
				{
					keys = { "Q E" },
					does = watch.UP_DOWN
				},
				{
					keys = { "SHIFT" },
					does = watch.FASTER
				}
			}
		end

		local total2 = 12

		for k, v41 in v40 do
			for k2, key in v41.keys do
				if typeof(key) == "EnumItem" then
					local parent5 = frame(spectateKeys, "Key" .. k .. "_" .. k2, v37, total2, 6, 24, 24, color) -- inferred equivalent call
					local imageLabel = Instance.new("ImageLabel")
					imageLabel.BackgroundTransparency = 1
					imageLabel.Size = UDim2.fromScale(0.9, 0.9)
					imageLabel.Position = UDim2.fromScale(0.05, 0.05)
					local result5

					if result2 and type(result2.image) == "function" then
						local success
						success, result5 = pcall(result2.image, key)

						if not success or type(result5) ~= "string" then
							result5 = UserInputService:GetImageForKeyCode(key)
						end
					else
						result5 = UserInputService:GetImageForKeyCode(key)
					end

					imageLabel.Image = result5
					imageLabel.Parent = parent5
					total2 += 26
				else
					if key == Spectate.MOUSE then
						local v42 = v3

						if v42 then
							local v43 = key
							local success, result5 = pcall(function()
								return v42:Translate(game, v43)
							end)

							if success and type(result5) == "string" and result5 ~= "" then
								key = result5
							end
						end
					end

					local v42 = 14 + 8.4 * (utf8.len(key) or #key)
					text(
						frame(spectateKeys, "Key" .. k .. "_" .. k2, v37, total2, 6, v42, 24, color2), -- inferred equivalent call
						"Label",
						{ w = v42, h = 24 },
						6,
						5,
						v42 - 12,
						14,
						key,
						color,
						Enum.TextXAlignment.Center,
						rbxassetfontsfamiliesRobotoCondensedjson2
					)
					total2 += v42 + 2
				end
			end

			local v42 = v41.does
			local v43 = v3

			if v43 then
				local v44 = v42
				local success, result5 = pcall(function()
					return v43:Translate(game, v44)
				end)

				if success and type(result5) == "string" and result5 ~= "" then
					v42 = result5
				end
			end

			local v44 = 6 + 8 * (utf8.len(v42) or #v42)
			text(spectateKeys, "Does" .. k, v37, total2 + 4, 11, v44, 14, v42, color2)
			total2 += 4 + v44 + 14
		end

		for _, guiObject in spectateKeys:GetChildren() do
			if not guiObject:IsA("GuiObject") then
				continue
			end

			guiObject.Position = UDim2.fromScale(
				guiObject.Position.X.Scale * v37.w / total2,
				guiObject.Position.Y.Scale
			)
			guiObject.Size = UDim2.fromScale(guiObject.Size.X.Scale * v37.w / total2, guiObject.Size.Y.Scale)
		end

		spectateKeys:SetAttribute("Units", total2)
	end

	local v39 = { w = 116, h = 54 }
	local spectateUpDown = Instance.new("Frame")
	spectateUpDown.Name = "SpectateUpDown"
	spectateUpDown.BackgroundTransparency = 1
	spectateUpDown.AnchorPoint = Vector2.new(1, 1)
	spectateUpDown.Visible = false
	spectateUpDown.ZIndex = 4
	spectateUpDown.Parent = gameUI
	local v40 = 0

	local function liftButton(name: string, p: number, rotation: number, p2: number)
		local parent5 = plainButton(spectateUpDown, name, v39, p, 0, 54, 54, color2) -- inferred equivalent call
		local arrow = Instance.new("ImageLabel")
		arrow.Name = "Arrow"
		arrow.BackgroundTransparency = 1
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.fromScale(0.5, 0.5)
		arrow.Size = UDim2.fromScale(Spectate.ARROW, Spectate.ARROW)
		arrow.Image = Spectate.TRIANGLE
		arrow.ScaleType = Enum.ScaleType.Fit
		arrow.ImageColor3 = color
		arrow.Rotation = rotation
		arrow.Parent = parent5
		parent5.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1 then
				v40 = p2
				parent5.BackgroundColor3 = Spectate.HELD
			end
		end)
		parent5.InputEnded:Connect(function(input)
			local userInputType = input.UserInputType

			if
				(userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1)
				and v40 == p2
			then
				v40 = 0
			end

			if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1 then
				parent5.BackgroundColor3 = color2
			end
		end)

		spectateUpDown:GetPropertyChangedSignal("Visible"):Connect(function()
			if not spectateUpDown.Visible then
				parent5.BackgroundColor3 = color2
			end
		end)
	end
	liftButton("Down", 0, 90, -1)
	liftButton("Up", 62, -90, 1)

	local function inputKind(): string -- 3 equivalent calls inferred from this helper
		local lastInputType = UserInputService:GetLastInputType()

		if lastInputType == Enum.UserInputType.Touch then
			return "touch"
		end

		if string.find(lastInputType.Name, "Gamepad") then
			return "pad"
		end

		return "keys"
	end

	local v41 = inputKind() -- inferred equivalent call
	local v42 = { Play = "Button", Music = "Player" }
	local function shown(childName: string)
		local guiObject = gameUI:FindFirstChild(childName)

		if not (guiObject and guiObject:IsA("GuiObject") and guiObject.Visible) then
			return nil
		end

		local guiObject2 = v42[childName] and guiObject:FindFirstChild(v42[childName]) or guiObject

		if guiObject2:IsA("GuiObject") and guiObject2.Visible and guiObject2.AbsoluteSize.Y > 0 then
			return guiObject2
		end

		return nil
	end

	local v43 = { "Coins", "PrivateRulesButton" }

	local function layout()
		local absoluteSize = gameUI.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local v44 = (absoluteSize.Y < 560 and 1.45 or 1) * v9.h / 720 * absoluteSize.Y
		local v45 = v44 * v27 / v9.h
		local v46 = absoluteSize.X * 0.94

		if v46 < v45 then
			v44 = v46 * v9.h / v27
			v45 = v46
		end

		local v47 = 1 / 60 * absoluteSize.Y
		local v48 = absoluteSize.Y - 1 / 36 * absoluteSize.Y
		local maxValue = 0
		local minY = 1e999

		for _, childName in v43 do
			local guiObject = gameUI:FindFirstChild(childName)

			if not (guiObject and guiObject:IsA("GuiObject") and guiObject.Visible) then
				continue
			end

			for _, guiObject2 in guiObject:GetChildren() do
				if not (guiObject2:IsA("GuiObject") and guiObject2.Visible and guiObject2.AbsoluteSize.X > 0 and guiObject2.AbsoluteSize.Y > 0) then
					continue
				end

				local v49 = guiObject2.AbsolutePosition - gameUI.AbsolutePosition
				local v50 = v49.Y + guiObject2.AbsoluteSize.Y

				if not (v48 - v44 < v50) then
					continue
				end

				maxValue = math.max(maxValue, v49.X + guiObject2.AbsoluteSize.X + v47)
				minY = math.min(minY, v49.Y)
			end
		end

		local v49 = math.max(absoluteSize.X / 2 - v45 / 2, maxValue)
		local v50 = absoluteSize.X - v47 - v49

		if v50 < v45 then
			if v45 * Spectate.BAR_SHRINK <= v50 then
				v44 = v50 * v9.h / v27
				v45 = v50
			else
				v49 = absoluteSize.X / 2 - v45 / 2
				v48 = math.min(v48, minY - v47)
			end
		end

		for _ = 1, 2 do
			for _, v51 in { "Play", "Music" } do
				local v52 = shown(v51)

				if not v52 then
					continue
				end

				local v53 = v52.AbsolutePosition - gameUI.AbsolutePosition

				if not (v53.X < v49 + v45 and v49 < v53.X + v52.AbsoluteSize.X) then
					continue
				end

				local v54 = v53.Y + v52.AbsoluteSize.Y

				if v48 - v44 < v54 and v53.Y < v48 then
					v48 = v53.Y - v47
				end
			end
		end

		local screenGui = LocalPlayer.PlayerGui:FindFirstChild(Spectate.ID_GUI)
		local chip = screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled and screenGui:FindFirstChild("Chip")

		if chip and chip:IsA("GuiObject") and chip.Visible and chip.AbsoluteSize.X > 0 and chip.AbsoluteSize.Y > 0 then
			local v51 = chip.AbsolutePosition - gameUI.AbsolutePosition

			if v51.X < v49 + v45 and v49 < v51.X + chip.AbsoluteSize.X and v51.Y - Spectate.ID_GAP < v48 then
				v48 = v51.Y - Spectate.ID_GAP
			end
		end

		local v51 = v49 + v45 / 2
		spectateBar.Size = UDim2.fromOffset(v45, v44)
		spectateBar.Position = UDim2.fromOffset(v51, v48)
		local v52 = v44 / v9.h
		local v53 = spectateKeys:GetAttribute("Units")

		if type(v53) ~= "number" then
			v53 = v37.w
		end

		local v54 = v53 * v52
		spectateKeys.Size = UDim2.fromOffset(v54, v37.h * v52)
		spectateKeys.Position = UDim2.fromOffset(v51, v48 - v44 - 8 * v52)
		local v55 = math.max(v52, 648 / absoluteSize.Y * v52) * 1.15
		spectateUpDown.Size = UDim2.fromOffset(v39.w * v55, v39.h * v55)
		spectateUpDown.Position = UDim2.fromOffset(v49 + v45, v48 - v44 - 10 * v52)
		fitStrokes()
	end
	local function relayout() -- 1 equivalent call inferred from this helper
		if spectateBar.Visible then
			layout()
		end
	end

	local function hostHere(): boolean -- 1 equivalent call inferred from this helper
		local owner = instance:GetAttribute("Owner")

		if type(owner) == "number" and owner ~= 0 and owner == LocalPlayer.UserId then
			return true
		end

		return table.find(data.cohosts(instance), LocalPlayer.UserId) ~= nil
	end

	local function stageNow() -- 2 equivalent calls inferred from this helper
		local attribute = instance:GetAttribute(data.STAGE_ATTR)
		return if type(attribute) == "string" then attribute else ""
	end

	local v44 = -1e999
	local function pausePressed()
		local now = os.clock()

		if now - v44 < Spectate.TAP_GAP then
			return
		end

		local v45 = stageNow() -- inferred equivalent call

		if v45 == data.STAGES.Live then
			v44 = now
			object:FireServer("pause")
		elseif v45 == data.STAGES.Paused then
			v44 = now
			object:FireServer("resume")
		end
	end
	local v45 = ""
	local function paintPause()
		local v46 = stageNow() -- inferred equivalent call
		local v47

		if v46 == data.STAGES.Live or v46 == data.STAGES.Paused or v46 == data.STAGES.Resuming then
			v47 = hostHere() -- inferred equivalent call
		else
			v47 = false
		end

		if v47 ~= textButton2.Visible then
			setBarEnd(v47)
			relayout() -- inferred equivalent call
		end

		if not v47 then
			v45 = ""
			return
		end

		local v48 = v46 ~= data.STAGES.Live
		local interactable = v46 ~= data.STAGES.Resuming
		local v50

		if v48 then
			v50 = data.UI.RESUME
		else
			v50 = data.UI.PAUSE
		end

		local v51 = v3
		local result5

		if v51 then
			local success
			success, result5 = pcall(function()
				return v51:Translate(game, v50)
			end)

			if not success or type(result5) ~= "string" or result5 == "" then
				result5 = v50
			end
		else
			result5 = v50
		end

		v30.Text = result5
		local v52 = (v48 and "R" or "P") .. (interactable and "1" or "0")

		if v52 ~= v45 then
			v45 = v52
			local textColor = if interactable then color else color4
			v30.TextColor3 = textColor
			textButton2.Interactable = interactable
			local v54 = if interactable then color2 else color5
			local v55

			if interactable then
				v55 = pausePressed
			end

			bindAs(textButton2, v54, v55)
		end
	end

	for _, v46 in { data.STAGE_ATTR, data.HOSTS_ATTR, "Owner" } do
		instance:GetAttributeChangedSignal(v46):Connect(paintPause)
	end

	gameUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)

	for _, childName in { "Play", "Music" } do
		local child = gameUI:FindFirstChild(childName)

		if not child then
			continue
		end

		child:GetPropertyChangedSignal("Visible"):Connect(relayout)
		local child2 = child:FindFirstChild(v42[childName])

		if child2 then
			child2:GetPropertyChangedSignal("Visible"):Connect(relayout)
		end
	end

	local object2 = setmetatable({}, { __mode = "k" })

	local flag = false
	local function hookId()
		if flag then
			return
		end

		local screenGui = LocalPlayer.PlayerGui:FindFirstChild(Spectate.ID_GUI)
		local chip = screenGui and screenGui:FindFirstChild("Chip")

		if screenGui and screenGui:IsA("ScreenGui") and chip and chip:IsA("GuiObject") then
			flag = true
			screenGui:GetPropertyChangedSignal("Enabled"):Connect(relayout)

			for _, propertyName in { "Visible", "AbsolutePosition", "AbsoluteSize" } do
				chip:GetPropertyChangedSignal(propertyName):Connect(relayout)
			end
		end
	end
	local function hookRow()
		hookId()

		for _, childName in v43 do
			local child = gameUI:FindFirstChild(childName)

			if not child then
				continue
			end

			for _, guiObject in child:GetChildren() do
				if not guiObject:IsA("GuiObject") or object2[guiObject] then
					continue
				end

				object2[guiObject] = true
				guiObject:GetPropertyChangedSignal("Visible"):Connect(relayout)
			end
		end
	end

	local function paintBar()
		paintPause()
		local v46, v47 = spots() -- inferred equivalent call
		local v48 = string.format(watch.SPOTS_LINE, v46, v47)
		local v49 = v3
		local result5

		if v49 then
			local success
			success, result5 = pcall(function()
				return v49:Translate(game, v48)
			end)

			if not success or type(result5) ~= "string" or result5 == "" then
				result5 = v48
			end
		else
			result5 = v48
		end

		v15.Text = result5

		for _, v50 in v do
			local v51 = v50 == v21
			local v52 = v19[v50]
			local textColor = if v51 then color else color2
			v52.TextColor3 = textColor
			local fontFace

			if v51 then
				fontFace = rbxassetfontsfamiliesRobotoCondensedjson2
			else
				fontFace = rbxassetfontsfamiliesRobotoCondensedjson
			end

			v52.FontFace = fontFace
			local v55 = v20[v50]
			local v56 = if v51 then color3 else color
			bindAs(v55, v56, not v51 and function()
				fn(v50)
			end or nil)
		end

		local v50 = v41
		local v51 = v50 == "touch"
		local visible = v50 == "pad"
		parent4.Visible = not v51
		v24.Visible = not v51
		v22.Visible = not visible
		glyph2.Visible = visible
		local backgroundColor = if visible then color else color2
		parent4.BackgroundColor3 = backgroundColor

		if visible then
			local buttonY = Enum.KeyCode.ButtonY
			local result6

			if result2 and type(result2.image) == "function" then
				local success
				success, result6 = pcall(result2.image, buttonY)

				if not success or type(result6) ~= "string" then
					result6 = UserInputService:GetImageForKeyCode(buttonY)
				end
			else
				result6 = UserInputService:GetImageForKeyCode(buttonY)
			end

			glyph2.Image = result6
		end

		local v54

		if v21 == "Free" then
			v54 = spectating() -- inferred equivalent call
		else
			v54 = false
		end

		if v54 and not v51 then
			fillHint(visible)
		end

		spectateKeys.Visible = v54 and not v51
		spectateUpDown.Visible = v54 and v51
		layout()
	end

	local flag2 = false
	local shapeMove = nil
	local function shape(vector2: Vector2)
		if flag2 then
			return Vector2.zero
		end

		local v46 = shapeMove

		if v46 then
			return (v46(vector2))
		end

		return vector2
	end

	local function holdBody() -- 1 equivalent call inferred from this helper
		if MannequinClient.shapeMove ~= shape then
			shapeMove = MannequinClient.shapeMove
			MannequinClient.shapeMove = shape
		end

		flag2 = true
	end

	local flag3 = false
	local function fn2() end
	local spectateFly = v2.new("SpectateFly", { Priority = Spectate.FLY_PRIORITY, Enabled = false })
	spectateFly.Instance:SetAttribute("WorksInLobby", true)
	local v46 = spectateFly:Bind("Move", {
		Type = Enum.InputActionType.Direction2D,
		Bindings = {
			{
				Up = Enum.KeyCode.W,
				Down = Enum.KeyCode.S,
				Left = Enum.KeyCode.A,
				Right = Enum.KeyCode.D
			},
			{ KeyCode = Enum.KeyCode.Thumbstick1 }
		}
	})

	local v47 = spectateFly:Bind("Fast", {
		Bindings = { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 }
	})
	local spectateKeys2 = v2.new("SpectateKeys", {
		Priority = Spectate.KEYS_PRIORITY,
		Sink = true,
		Enabled = false
	})
	spectateKeys2.Instance:SetAttribute("WorksInLobby", true)
	spectateKeys2:Bind("Switch", {
		Bindings = { Enum.KeyCode.C, Enum.KeyCode.ButtonY },
		Pressed = function()
			if flag3 then
				fn2()
			end
		end
	})

	local v48 = spectateKeys2:Bind("Up", {
		Bindings = { Enum.KeyCode.E, Enum.KeyCode.ButtonR2 }
	})
	local v49 = spectateKeys2:Bind("Down", {
		Bindings = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL2 }
	})

	if hide then
		local clean = script:FindFirstChild("Clean")

		if clean and clean:IsA("ModuleScript") then
			local success, result5 = pcall(function()
				local module = require(clean)
				return module.new({
					gui = gameUI,
					tr = tr,
					W = watch,
					glyph = glyph,
					inputKind = inputKind,
					onChange = function(flag4: boolean)
						if not flag4 and flag3 then
							task.defer(paintBar)
						end
					end
				})
			end)

			if success then
				v31 = result5
			else
				warn("[Spectate] hide UI: " .. tostring(result5))
			end
		end

		if v31 then
			bindAs(hide, color2, function()
				if flag3 then
					v31.set(true)
				end
			end)
			spectateKeys2:Bind("Hide", {
				Bindings = { Enum.KeyCode.H, Enum.KeyCode.ButtonX },
				Pressed = function()
					if flag3 then
						v31.toggle()
					end
				end
			})
		else
			hide.Visible = false
			hide = nil
			setBarEnd(textButton2.Visible)
		end
	end

	local function ball()
		local ballView = workspace:FindFirstChild("BallView")

		if ballView and ballView:IsA("BasePart") then
			return ballView
		end

		for _, part in CollectionService:GetTagged("SoccerBall") do
			if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
				return part
			end
		end

		return nil
	end

	local function keepIn(data2, vector3: Vector3, p: number?)
		local centre = data2.centre
		return (Vector3.new(
			math.clamp(
				vector3.X,
				centre.X - data2.halfLength - Spectate.ROOM,
				centre.X + data2.halfLength + Spectate.ROOM
			),
			math.clamp(vector3.Y, data2.groundY + (p or Spectate.FLOOR), data2.groundY + Spectate.CEILING),
			(math.clamp(
				vector3.Z,
				centre.Z - data2.halfWidth - Spectate.ROOM,
				centre.Z + data2.halfWidth + Spectate.ROOM
			))
		))
	end

	local function ease(p: number, p2: number) -- 6 equivalent calls inferred from this helper
		return 1 - math.exp(-p * p2)
	end

	local v50 = nil
	local function findGantry(data2)
		local centre = data2.centre
		local halfWidth = data2.halfWidth
		local halfLength = data2.halfLength
		local lobby = workspace:FindFirstChild("Lobby")

		local v51 = lobby and lobby:IsA("Model") and lobby:GetPivot().Position.Z > centre.Z and -1 or 1

		local v52 = halfWidth * Spectate.GANTRY_UP
		local parts = {}
		local model = workspace:FindFirstChild(Spectate.STADIUM)

		if model and model:IsA("Model") then
			local boundingBox, v53 = model:GetBoundingBox()
			v52 = math.max(v52, boundingBox.Position.Y + v53.Y / 2 + Spectate.GANTRY_OVER - data2.groundY)

			for _, part in model:GetDescendants() do
				if not part:IsA("BasePart") or part.CanQuery then
					continue
				end

				part.CanQuery = true
				table.insert(parts, part)
			end
		end

		local filterDescendantsInstances = {}

		for _, v54 in Players:GetPlayers() do
			if v54.Character then
				table.insert(filterDescendantsInstances, v54.Character)
			end
		end

		local v54 = ball()

		if v54 then
			table.insert(filterDescendantsInstances, v54)
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		local function clear(vector3: Vector3, vector3_2: Vector3): boolean
			for _ = 1, 16 do
				raycastParams.FilterDescendantsInstances = filterDescendantsInstances
				local raycastResult = workspace:Raycast(vector3, vector3_2 - vector3, raycastParams)

				if not raycastResult then
					return true
				end

				local instance3 = raycastResult.Instance

				if instance3:IsA("BasePart") and instance3.Transparency > 0.9 then
					table.insert(filterDescendantsInstances, instance3)
				else
					return false
				end
			end

			return false
		end

		local vector3 = Vector3.new(centre.X, data2.groundY + 0.5, centre.Z)
		local v55 = {
			vector3,
			vector3 + Vector3.new(halfLength * 0.8, 0, 0),
			vector3 - Vector3.new(halfLength * 0.8, 0, 0),
			vector3 + Vector3.new(0, 0, v51 * halfWidth * 0.95),
			vector3 - Vector3.new(0, 0, v51 * halfWidth * 0.9)
		}

		local v56 = nil
		local success, result5 = pcall(function()
			for _, v57 in Spectate.GANTRY_BACKS do
				local vector3_2 = Vector3.new(centre.X, data2.groundY + v52, centre.Z + v51 * halfWidth * (1 + v57))
				local flag4 = true

				for _, v59 in v55 do
					if not clear(vector3_2, v59) then
						flag4 = false
						break
					end
				end

				if flag4 then
					v56 = vector3_2
					break
				end
			end
		end)

		for _, v57 in parts do
			v57.CanQuery = false
		end

		if not success then
			warn("[Spectate] " .. tostring(result5))
		end

		return v56 or Vector3.new(centre.X, data2.groundY + v52, centre.Z + v51 * (halfWidth + 4))
	end

	local v51 = nil
	local v52 = nil
	local function broadcast(data2, p: number, flag4: boolean)
		if not v50 then
			v50 = findGantry(data2)
		end

		local v53 = v50
		local centre = data2.centre
		local v54 = ball()
		local v55 = if v54 then v54.Position else centre
		local vector3 = Vector3.new(
			math.clamp(v55.X, centre.X - data2.halfLength, centre.X + data2.halfLength),
			data2.groundY + 1,
			(math.clamp(v55.Z, centre.Z - data2.halfWidth, centre.Z + data2.halfWidth))
		)

		local v56 = v51

		if not flag4 and v56 then
			vector3 = v56:Lerp(vector3, ease(Spectate.PAN, p)) -- inferred equivalent call
		end

		v51 = vector3
		local v57 = v51
		local viewportSize = currentCamera.ViewportSize
		local v58 = not (viewportSize.Y > 0) and 16 / 9 or viewportSize.X / viewportSize.Y
		local v59 = math.clamp(
			math.deg(math.atan(Spectate.SHOT_WIDTH * 2 * data2.halfLength / (2 * (v57 - v53).Magnitude * v58)) * 2),
			Spectate.FOV_MIN,
			Spectate.FOV_MAX
		)
		local v60 = v52

		if not flag4 and v60 then
			v59 = v60 + (v59 - v60) * ease(Spectate.ZOOM, p) -- inferred equivalent call
		end

		v52 = v59
		return CFrame.lookAt(v53, v57), v57, v52
	end

	local v53 = nil
	local v54 = Vector3.new(0, 0, 0)
	local v55 = Vector3.new(1, 0, 0)
	local v56 = nil
	local v57 = nil
	local function ballView(p, p2: number, flag4: boolean)
		local centre = p.centre
		local v58 = ball()
		local v59 = if v58 then v58.Position else centre
		local v60 = v53
		local v61 = flag4 or not v60 or (v59 - v60).Magnitude > Spectate.BALL_JUMP

		if v61 then
			v54 = Vector3.new(0, 0, 0)

			v55 = Vector3.new(v59.X >= centre.X and 1 or -1, 0, 0)
		elseif p2 > 0 and v60 then
			v54 = v54:Lerp((v59 - v60) / p2, 1 - math.exp(p2 * -6))
		end

		v53 = v59
		local vector3 = Vector3.new(v54.X, 0, v54.Z)

		if vector3.Magnitude > Spectate.BALL_GOING then
			local unit = vector3.Unit
			local lerped = v55:Lerp(unit, ease(Spectate.BALL_TURN, p2)) -- inferred equivalent call

			if lerped.Magnitude > 0.05 then
				unit = lerped.Unit
			end

			v55 = unit
		end

		local v62 = keepIn(p, v59 - v55 * Spectate.BALL_BACK + Vector3.new(0, Spectate.BALL_UP, 0), 3)
		local v63 = v56

		if not v61 and v63 then
			v62 = v63:Lerp(v62, ease(Spectate.BALL_FOLLOW, p2)) -- inferred equivalent call
		end

		v56 = v62
		local v64 = v59 + Vector3.new(0, 1.5, 0)
		local v65 = v57

		if not v61 and v65 then
			v64 = v65:Lerp(v64, ease(Spectate.BALL_FOLLOW * 2, p2)) -- inferred equivalent call
		end

		v57 = v64
		return CFrame.lookAt(v56, v57), v57, Spectate.BALL_FOV
	end

	local v58 = nil
	local v59 = 0
	local v60 = 0
	local v61 = Vector3.new(0, 0, 0)
	local v62 = nil
	local v63 = nil
	local v64 = 70
	local function anglesOf(cframe: CFrame) -- 2 equivalent calls inferred from this helper
		local lookVector = cframe.LookVector
		return math.atan2(-lookVector.X, -lookVector.Z), (math.asin((math.clamp(lookVector.Y, -1, 1))))
	end

	local function startFree(cframe: CFrame) -- 2 equivalent calls inferred from this helper
		v58 = cframe.Position
		v59, v60 = anglesOf(cframe) -- inferred equivalent call
		v61 = Vector3.new(0, 0, 0)
		v62 = nil
		v63 = nil
	end
	local function moveInput()
		local v65 = v46:GetState()

		if typeof(v65) ~= "Vector2" then
			v65 = Vector2.zero
		end

		local v66 = v47:GetState() == true
		local x = v65.X
		local y = v65.Y
		local stickMove = result and result.stickMove

		if type(stickMove) == "function" then
			local success, result5, v67 = pcall(stickMove)

			if success and typeof(result5) == "Vector2" and result5.Magnitude > 0.05 then
				x += result5.X
				y += result5.Y
				v66 = v66 or v67 == true
			end
		end

		local v67 = v40 + (v48:GetState() == true and 1 or 0) - (v49:GetState() == true and 1 or 0)
		return Vector3.new(math.clamp(x, -1, 1), math.clamp(v67, -1, 1), (math.clamp(y, -1, 1))), v66
	end

	local function freeView(p, p2: number, cframe: CFrame, flag4: boolean)
		local v65, v66 = anglesOf(cframe) -- inferred equivalent call
		local v67 = v62
		local v68 = v63

		if flag4 then
			if v67 and v68 then
				local v69 = (v65 - v67 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
				local v70 = v66 - v68

				if
					math.abs((math.deg(v69))) < Spectate.FREE_TURN_JUMP
					and math.abs((math.deg(v70))) < Spectate.FREE_TURN_JUMP
				then
					v59 += v69
					v60 = math.clamp(v60 + v70, -math.rad(Spectate.FREE_PITCH), (math.rad(Spectate.FREE_PITCH)))
				end
			end
		else
			v65 = v67 or v65
			v66 = v68 or v66
		end

		v62 = v65
		v63 = v66
		local cframe2 = CFrame.fromEulerAnglesYXZ(v60, v59, 0)
		local v69, v70 = moveInput()
		local v71

		if v70 then
			v71 = Spectate.FREE_FAST
		else
			v71 = Spectate.FREE_SPEED
		end

		local cframe3 = CFrame.fromEulerAnglesYXZ(0, v59, 0)
		local v72 = (cframe2.LookVector * v69.Z + cframe3.RightVector * v69.X + Vector3.new(0, 1, 0) * v69.Y) * v71
		v61 = v61:Lerp(v72, ease(Spectate.FREE_EASE, p2)) -- inferred equivalent call
		local v73 = keepIn(p, (v58 or cframe.Position) + v61 * p2)
		v58 = v73
		return CFrame.new(v73) * cframe2, v73 + cframe2.LookVector * 12, v64
	end

	local fieldOfView = nil
	local v65 = nil
	local v66 = true

	local flag4 = false

	fn = function(p: string)
		if p == v21 then
			return
		end

		if p == "Free" then
			startFree(v65 or currentCamera.CFrame) -- inferred equivalent call
		end

		v21 = p
		v66 = true
		paintBar()
	end
	fn2 = function()
		local index = table.find(v, v21) or 1
		fn(v[index % #v + 1])
	end

	local function step(p: number)
		if not flag3 then
			return
		end

		if GameCamera.override == nil then
			local v67 = Pitch.get()

			if not v67 then
				return
			end

			local cframe = currentCamera.CFrame
			local v68 = v66
			v66 = false
			local cframe2, v70, fieldOfView2

			if v21 == "Broadcast" then
				cframe2, v70, fieldOfView2 = broadcast(v67, p, v68)
			elseif v21 == "Ball" then
				cframe2, v70, fieldOfView2 = ballView(v67, p, v68)
			else
				if not v58 then
					startFree(v65 or cframe) -- inferred equivalent call
				end

				cframe2, v70, fieldOfView2 = freeView(v67, p, cframe, v65 == nil or cframe ~= v65)
			end

			currentCamera.CameraType = Enum.CameraType.Scriptable
			currentCamera.CFrame = cframe2
			currentCamera.Focus = CFrame.new(v70)
			currentCamera.FieldOfView = fieldOfView2
			v65 = cframe2
		else
			v66 = true
			v62 = nil
			v63 = nil
		end
	end

	v2 = workspace:FindFirstChild("Field_Roblox")

	if v2 then
		v2:GetAttributeChangedSignal("FieldVersion"):Connect(function()
			v50 = nil
		end)
	end

	local function start()
		if flag3 then
			return
		end

		flag3 = true
		holdBody() -- inferred equivalent call

		if LocalPlayer:GetAttribute("QuietLobby") ~= true then
			LocalPlayer:SetAttribute("QuietLobby", true)
			flag4 = true
		end

		fieldOfView = currentCamera.FieldOfView
		v64 = currentCamera.FieldOfView
		v66 = true
		v50 = nil
		v58 = nil

		if type(Lobby.closePicker) == "function" then
			pcall(Lobby.closePicker)
		end

		spectateFly:SetEnabled(true)
		spectateKeys2:SetEnabled(true)
		RunService:BindToRenderStep(Spectate.STEP, Spectate.PRIORITY, step)
		spectateBar.Visible = true

		v41 = inputKind() -- inferred equivalent call
		hookRow()
		paintBar()
		paintButton()

		task.delay(0.3, function()
			if flag3 then
				layout()
			end
		end)
	end
	local function stop()
		if not flag3 then
			return
		end

		if v31 then
			v31.set(false)
		end

		flag3 = false
		flag2 = false

		if flag4 then
			flag4 = false

			if LocalPlayer:GetAttribute("QuietLobby") == true then
				LocalPlayer:SetAttribute("QuietLobby", nil)
			end
		end

		RunService:UnbindFromRenderStep(Spectate.STEP)
		spectateFly:SetEnabled(false)
		spectateKeys2:SetEnabled(false)
		spectateBar.Visible = false
		spectateKeys.Visible = false
		spectateUpDown.Visible = false
		v40 = 0
		v58 = nil
		v65 = nil

		if fieldOfView then
			currentCamera.FieldOfView = fieldOfView
		end

		pcall(GameCamera.cut)
		paintButton()
	end
	local function follow() -- 1 equivalent call inferred from this helper
		if spectating() then -- inferred equivalent call
			start()
		else
			stop()
		end
	end
	LocalPlayer:GetAttributeChangedSignal(data.SPECTATING_ATTR):Connect(follow)
	instance:GetAttributeChangedSignal(data.WATCHING_ATTR):Connect(function()
		paintButton()

		if flag3 then
			local v67, v68 = spots() -- inferred equivalent call
			local v69 = string.format(watch.SPOTS_LINE, v67, v68)
			local v70 = v3
			local result5

			if v70 then
				local success
				success, result5 = pcall(function()
					return v70:Translate(game, v69)
				end)

				if not success or type(result5) ~= "string" or result5 == "" then
					result5 = v69
				end
			else
				result5 = v69
			end

			v15.Text = result5
		end
	end)
	UserInputService.LastInputTypeChanged:Connect(function()
		local v67 = inputKind() -- inferred equivalent call

		if v67 ~= v41 then
			v41 = v67

			if flag3 then
				paintBar()
			end
		end
	end)
	follow() -- inferred equivalent call
end

return Spectate