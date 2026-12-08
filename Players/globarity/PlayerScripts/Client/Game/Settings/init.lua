local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Client = script:FindFirstAncestor("Client")
local parent = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Signal = require(Shared:WaitForChild("Signal"))
local InputActions = require((Client:WaitForChild("InputActions")))
local TopbarPlus = require((Client:WaitForChild("TopbarPlus")))
local ui = parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local GameCamera = require((parent:WaitForChild("GameCamera")))
local Remap = require((script:WaitForChild("Remap")))
local Store = require((script:WaitForChild("Store")))
local TouchLayout = require((script:WaitForChild("TouchLayout")))

local lowPerf = parent:FindFirstChild("LowPerf")
local module

if lowPerf and lowPerf:IsA("ModuleScript") then
	module = require(lowPerf)
else
	module = nil
end

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("fff9eb")
local color3 = Color3.fromHex("2bffac")

local v = {
	Music = {
		min = 0,
		max = 1,
		step = 0.05,
		text = function(p)
			return `{math.round(p * 100)}%`
		end
	},
	SoundEffects = {
		min = 0,
		max = 1,
		step = 0.05,
		text = function(p)
			return `{math.round(p * 100)}%`
		end
	},
	FieldOfView = {
		min = 50,
		max = 100,
		step = 1,
		text = function(p)
			return (tostring((math.round(p))))
		end
	},
	Sensitivity = {
		min = 0.2,
		max = 3,
		step = 0.1,
		text = function(p)
			return string.format("%.1fx", p)
		end
	},
	KickPreviewTransparency = {
		min = 0,
		max = 1,
		step = 0.05,
		text = function(p)
			return string.format("%.2f", p)
		end
	},
	NameTagDistance = {
		min = 10,
		max = 100,
		step = 5,
		text = function(p)
			if p >= 100 then
				return "MAX"
			end

			return `{math.round(p)} M`
		end
	},
	NameTagSize = {
		min = 50,
		max = 200,
		step = 10,
		text = function(p)
			return `{math.round(p)}%`
		end
	},
	PassIndicatorSize = {
		min = 50,
		max = 200,
		step = 10,
		text = function(p)
			return `{math.round(p)}%`
		end
	}
}

local kickPreviewColor = {
	{ name = "White", color = Color3.fromHex("ffffff") },
	{ name = "Mint", color = Color3.fromHex("2bffac") },
	{ name = "Yellow", color = Color3.fromHex("ffe14d") },
	{ name = "Orange", color = Color3.fromHex("ff9a3d") },
	{ name = "Red", color = Color3.fromHex("ff4d5e") },
	{ name = "Pink", color = Color3.fromHex("ff6fd8") },
	{ name = "Purple", color = Color3.fromHex("a98bff") },
	{ name = "Blue", color = Color3.fromHex("4db8ff") }
}

local ballHighlightColor = {
	{ name = "Black", color = Color3.fromHex("000000") },
	{ name = "White", color = Color3.fromHex("ffffff") },
	{ name = "Mint", color = Color3.fromHex("2bffac") },
	{ name = "Yellow", color = Color3.fromHex("ffe14d") },
	{ name = "Orange", color = Color3.fromHex("ff9a3d") },
	{ name = "Red", color = Color3.fromHex("ff4d5e") },
	{ name = "Purple", color = Color3.fromHex("a98bff") },
	{ name = "Blue", color = Color3.fromHex("4db8ff") }
}

local v2 = { KickPreviewColor = kickPreviewColor, BallHighlightColor = ballHighlightColor }

local v3 = {
	Music = 1,
	SoundEffects = 1,
	FieldOfView = 70,
	Sensitivity = 1,
	ToggleSprint = false,
	AutoSprint = false,
	KickPreview = true,
	TeamKickPreview = true,
	PreviewFadeBody = false,
	PreviewFadeMeter = true,
	OpponentShotFlash = true,
	StickCurve = true,
	InvertCurve = false,
	KickPreviewColor = 1,
	KickPreviewTransparency = 0.6,
	BallHighlight = false,
	BallHighlightColor = 1,
	TeamSwitchOffers = true,
	NameTags = true,
	NameTagDistance = 100,
	NameTagPing = false,
	NameTagSize = 100,
	PassIndicatorSize = 100,
	LowPerformance = false,
	SimpleKeeperDives = false,
	SimpleDiveButton = true
}

local v4 = { ToggleSprint = "AutoSprint", AutoSprint = "ToggleSprint" }

local Settings = {}
Settings.changed = Signal.new()

local clone = table.clone(v3)

function Settings.get(p: string)
	return clone[p]
end

Settings.PREVIEW_COLORS = kickPreviewColor
Settings.NAME_TAG_ALL = 100

Settings.OVERHEAD_SIZES_ON = "OverheadSizesOn"

local function overheadScale(p: string) -- 2 equivalent calls inferred from this helper
	local v5 = clone[p]
	local v6 = v[p]

	if ReplicatedStorage:GetAttribute("OverheadSizesOn") == true and type(v5) == "number" and v6 then
		return math.clamp(v5, v6.min, v6.max) / 100
	end

	return 1
end

function Settings.nameTagScale()
	return overheadScale("NameTagSize") -- inferred equivalent call
end

function Settings.passIndicatorScale()
	return overheadScale("PassIndicatorSize") -- inferred equivalent call
end

function Settings.previewColor()
	return (kickPreviewColor[clone.KickPreviewColor] or kickPreviewColor[1]).color
end

Settings.BALL_HIGHLIGHT_COLORS = ballHighlightColor

function Settings.ballHighlightColor()
	return (ballHighlightColor[clone.BallHighlightColor] or ballHighlightColor[1]).color
end

local v5 = false
local v6 = false
local v7 = false
local flag = false
local v8 = false
local v9 = nil
local v10 = nil
local v11 = false
local textsByLabel = {}

local function driveSprint() -- 5 equivalent calls inferred from this helper
	local v12 = v5 and v7 or v6 and not flag

	if v10 and v12 ~= v8 then
		v8 = v12
		v10:Fire(v12)
	end
end

local function applySprint() -- 2 equivalent calls inferred from this helper
	if not v5 then
		v7 = false
	end

	Remap.park("Sprint", v5 or v6)
	driveSprint() -- inferred equivalent call

	for k, v12 in textsByLabel do
		k.Text = v6 and "Jog" or v12
	end
end

local fn

local v12 = {
	Music = function(volume)
		local music = SoundService:FindFirstChild("Music")

		if not music then
			music = Instance.new("SoundGroup")
			music.Name = "Music"
			music.Parent = SoundService
		end

		if music:IsA("SoundGroup") then
			music.Volume = volume
		end
	end,
	SoundEffects = function(masterVolume)
		local soundController = parent:FindFirstChild("SoundController")
		local config = soundController and soundController:FindFirstChild("Config")

		if config and config:IsA("ModuleScript") then
			local module2 = require(config)
			module2.MasterVolume = masterVolume
		end
	end,
	FieldOfView = 0,
	Sensitivity = 0,
	ToggleSprint = 0,
	AutoSprint = 0,
	KickPreview = 0,
	TeamKickPreview = 0,
	OpponentShotFlash = 0,
	PreviewFadeBody = 0,
	PreviewFadeMeter = 0,
	StickCurve = 0,
	InvertCurve = 0,
	KickPreviewColor = 0,
	KickPreviewTransparency = 0,
	BallHighlight = 0,
	BallHighlightColor = 0,
	TeamSwitchOffers = 0,
	NameTags = 0,
	NameTagDistance = 0,
	NameTagPing = 0,
	NameTagSize = 0,
	PassIndicatorSize = 0,
	LowPerformance = 0,
	SimpleDiveButton = 0,
	SimpleKeeperDives = 0
}
local function FieldOfView(fieldOfView) -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		currentCamera.FieldOfView = fieldOfView
	end
end

v12.FieldOfView = FieldOfView

function v12.Sensitivity(p)
	if GameCamera.setTurnSpeed then
		GameCamera.setTurnSpeed(p)
	end
end
function v12.ToggleSprint(p)
	v5 = p
	applySprint() -- inferred equivalent call
end
function v12.AutoSprint(p)
	v6 = p
	applySprint() -- inferred equivalent call
end

function v12.KickPreview() end
function v12.TeamKickPreview() end
function v12.OpponentShotFlash() end
function v12.PreviewFadeBody() end
function v12.PreviewFadeMeter() end
function v12.StickCurve() end
function v12.InvertCurve() end
function v12.KickPreviewColor() end
function v12.KickPreviewTransparency() end
function v12.BallHighlight() end
function v12.BallHighlightColor() end
function v12.TeamSwitchOffers() end
function v12.NameTags() end
function v12.NameTagDistance() end
function v12.NameTagPing() end
function v12.NameTagSize() end
function v12.PassIndicatorSize() end

function v12.LowPerformance(p)
	if module then
		module.setWanted(p == true)
	end
end

function v12.SimpleDiveButton() end

function v12.SimpleKeeperDives(p)
	local v13 = p and "Simple" or "Classic"

	for _, v14 in Remap.KEYBOARD do
		if v14.mode then
			Remap.park(v14.id, v14.mode ~= v13)
		end
	end

	if fn then
		fn()
	end
end

local function snap(p: string, value: number) -- 1 equivalent call inferred from this helper
	local v13 = v[p]
	local v14 = math.clamp(value, v13.min, v13.max)
	return (math.clamp(v13.min + math.round((v14 - v13.min) / v13.step) * v13.step, v13.min, v13.max))
end

local function device(): string
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		local name = result.Name

		if name == "Gamepad" or name == "MicroGamepad" then
			return "Gamepad"
		end

		return if name == "Touch" then "Touch" else "Keyboard"
	else
		local lastInputType = UserInputService:GetLastInputType()

		if lastInputType.Name:sub(1, 7) == "Gamepad" then
			return "Gamepad"
		end

		if lastInputType == Enum.UserInputType.Touch then
			return "Touch"
		end

		return "Keyboard"
	end
end

local function usingGamepad(): boolean -- 4 equivalent calls inferred from this helper
	return UserInputService:GetLastInputType().Name:sub(1, 7) == "Gamepad"
end

function Settings.OnStart()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local settings = gameUI:WaitForChild("Settings", 15)

	if not (settings and settings:IsA("GuiObject")) then
		warn("[Settings] GameUI has no Settings frame (code/settings/BuildSettingsUI.luau builds it)")
		return
	end

	local general = settings:WaitForChild("General")
	local controls = settings:WaitForChild("Controls")
	local tabs = settings:WaitForChild("Tabs")
	local v13 = Window.new(settings, { startOpen = false })

	local v14 = { General = 0, Keyboard = 0, Gamepad = 0, Touch = 0 }
	v14.General = {}
	v14.Keyboard = {}
	v14.Gamepad = {}
	v14.Touch = {}

	local flag2 = false
	local flag3 = false
	local set = {}
	local function save(...)
		flag3 = true

		if flag2 then
			local general2 = {}

			for k, v15 in clone do
				local v16 = v3[k]

				if not (v15 ~= v16 and (type(v15) ~= "number" or type(v16) ~= "number" or not (math.abs(v15 - v16) < 1e-6))) then
					continue
				end

				general2[k] = v15
			end

			v14 = {
				General = general2,
				Keyboard = Remap.save("Keyboard"),
				Gamepad = Remap.save("Gamepad"),
				Touch = TouchLayout.save()
			}

			Store.save(v14)
		else
			for _, v15 in { ... } do
				set[v15] = true
			end
		end
	end

	local opponentShotFlash = general:FindFirstChild("OpponentShotFlash")

	local invertCurve = general:FindFirstChild("InvertCurve")

	local children = {}

	for _, childName in { "NameTagSize", "PassIndicatorSize" } do
		local child = general:FindFirstChild(childName)

		if child then
			table.insert(children, child)
		end
	end

	local children2 = {}

	for _, childName in { "GraphicsHeading", "LowPerformance" } do
		local child = general:FindFirstChild(childName)

		if child then
			table.insert(children2, child)
		end
	end

	local mobile = gameUI:FindFirstChild("Mobile")
	local stick = mobile and mobile:FindFirstChild("Stick")
	local stickCurve = general:FindFirstChild("StickCurve")
	local function fitGeneral()
		if stickCurve and stickCurve:IsA("GuiObject") then
			stickCurve.Visible = stick ~= nil and stick:IsA("GuiObject") and stick.Visible
		end

		if opponentShotFlash and opponentShotFlash:IsA("GuiObject") then
			opponentShotFlash.Visible = ReplicatedStorage:GetAttribute("ShotFlashOn") == true
		end

		if invertCurve and invertCurve:IsA("GuiObject") then
			invertCurve.Visible = ReplicatedStorage:GetAttribute("InvertCurveOn") == true
		end

		for _, guiObject in children do
			if guiObject:IsA("GuiObject") then
				guiObject.Visible = ReplicatedStorage:GetAttribute("OverheadSizesOn") == true
			end
		end

		for _, guiObject in children2 do
			if guiObject:IsA("GuiObject") then
				guiObject.Visible = ReplicatedStorage:GetAttribute("LowPerfModeOn") == true
			end
		end

		if not general:IsA("ScrollingFrame") then
			return
		end

		local v15 = {}
		local total = 0

		for _, guiObject in general:GetChildren() do
			if not (guiObject:IsA("GuiObject") and guiObject.Visible) then
				continue
			end

			local height = guiObject:IsA("TextLabel") and 0.064 or 0.146
			table.insert(v15, { object = guiObject, height = height })
			total += height
		end

		local v16 = math.max(total + math.max(#v15 - 1, 0) * 0.024, 1)

		general.CanvasSize = UDim2.fromScale(0, v16 * general.Size.Y.Scale)

		for _, v17 in v15 do
			v17.object.Size = UDim2.fromScale(v17.object.Size.X.Scale, v17.height / v16)
		end

		local uiListLayout = general:FindFirstChildOfClass("UIListLayout")

		if uiListLayout then
			uiListLayout.Padding = UDim.new(0.024 / v16, 0)
		end
	end
	fitGeneral()

	if stick then
		stick:GetPropertyChangedSignal("Visible"):Connect(fitGeneral)
	end

	ReplicatedStorage:GetAttributeChangedSignal("ShotFlashOn"):Connect(fitGeneral)
	ReplicatedStorage:GetAttributeChangedSignal("InvertCurveOn"):Connect(fitGeneral)
	ReplicatedStorage:GetAttributeChangedSignal("OverheadSizesOn"):Connect(fitGeneral)
	ReplicatedStorage:GetAttributeChangedSignal("LowPerfModeOn"):Connect(fitGeneral)

	local v15 = {}
	local function set2(p: string, value, flag4: boolean?)
		if v[p] then
			value = snap(p, value) -- inferred equivalent call
		elseif v2[p] then
			value = (type(value) ~= "number" or not v2[p][math.round(value)]) and 1 or math.round(value)
		end

		clone[p] = value
		v12[p](value)

		if v15[p] then
			v15[p](value)
		end

		local v16 = v4[p]

		if value == true and v16 and clone[v16] == true then
			set2(v16, false, true)

			if not flag4 then
				Settings.changed:Fire(v16, false)
			end
		end

		if not flag4 then
			Settings.changed:Fire(p, value)

			if value ~= true then
				v16 = nil
			end

			save(p, v16)
		end
	end

	local function dragTo(p, x: number) -- 2 equivalent calls inferred from this helper
		local v16 = v[p.name]
		local v17 = math.clamp((x - p.track.AbsolutePosition.X) / math.max(p.track.AbsoluteSize.X, 1), 0, 1)
		set2(p.name, v16.min + v17 * (v16.max - v16.min))
	end

	local childNamesBySlider = {}
	local v16 = nil
	local v17 = {}

	for childName, v18 in v do
		local child = general:FindFirstChild(childName)
		local slider = child and child:FindFirstChild("Slider")

		if not (slider and slider:IsA("GuiButton")) then
			continue
		end

		local track = slider:FindFirstChild("Track")
		local fill = track and track:FindFirstChild("Fill")
		local knob = slider:FindFirstChild("Knob")
		local value = child:FindFirstChild("Value")
		local text = value and value:FindFirstChild("Text")
		childNamesBySlider[slider] = childName

		slider.NextSelectionLeft = slider
		slider.NextSelectionRight = slider
		v15[childName] = function(p)
			local v19 = (p - v18.min) / (v18.max - v18.min)

			if fill then
				fill.Size = UDim2.fromScale(v19, 1)
			end

			if knob then
				knob.Position = UDim2.fromScale(v19, knob.Position.Y.Scale)
			end

			if text then
				text.Text = v18.text(p)
			end
		end
		slider.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
				v16 = { name = childName, track = track, input = input }
				dragTo(v16, input.Position.X) -- inferred equivalent call
			end
		end)
	end

	UserInputService.InputChanged:Connect(function(input)
		local v18 = v16

		if not v18 then
			return
		end

		local v19 = v18.input.UserInputType == Enum.UserInputType.MouseButton1

		if input == v18.input or v19 and input.UserInputType == Enum.UserInputType.MouseMovement then
			dragTo(v18, input.Position.X) -- inferred equivalent call
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local v18 = v16

		if
			v18
			and (input == v18.input or input.UserInputType == Enum.UserInputType.MouseButton1 and v18.input.UserInputType == input.UserInputType)
		then
			v16 = nil
		end
	end)

	v17.General = general:FindFirstChild("Music").Slider

	local function switchLook(toggle) -- 3 equivalent calls inferred from this helper
		local knob = toggle:FindFirstChild("Knob")
		local state = toggle:FindFirstChild("State")
		local v18

		if knob then
			v18 = knob.BackgroundColor3
		else
			v18 = color3
		end

		return function(p)
			if knob then
				knob.Position = UDim2.fromScale(p and 0.5 or 0.04, knob.Position.Y.Scale)
				local backgroundColor = if p then color3 else v18
				knob.BackgroundColor3 = backgroundColor
			end

			if state then
				state.Text = p and "ON" or "OFF"
				state.Position = UDim2.fromScale(p and 0.25 or 0.75, state.Position.Y.Scale)
			end
		end
	end

	for _, childName in {
		"ToggleSprint",
		"AutoSprint",
		"KickPreview",
		"TeamKickPreview",
		"OpponentShotFlash",
		"PreviewFadeBody",
		"PreviewFadeMeter",
		"StickCurve",
		"InvertCurve",
		"BallHighlight",
		"TeamSwitchOffers",
		"NameTags",
		"NameTagPing",
		"LowPerformance"
	} do
		local child = general:FindFirstChild(childName)
		local toggle = child and child:FindFirstChild("Toggle")

		if not (toggle and toggle:IsA("GuiButton")) then
			continue
		end

		v15[childName] = switchLook(toggle) -- inferred equivalent call
		Button.bind(toggle, {
			onActivated = function()
				set2(childName, not clone[childName])
			end
		})
	end

	for childName, v18 in v2 do
		local child = general:FindFirstChild(childName)
		local swatches = child and child:FindFirstChild("Swatches")
		local template = swatches and swatches:FindFirstChild("Template")

		if not (template and template:IsA("GuiButton")) then
			continue
		end

		template.Visible = false
		local clones = {}

		for k, v19 in v18 do
			local clone2 = template:Clone()
			clone2.Name = v19.name
			clone2.LayoutOrder = k
			clone2.Visible = true
			local fill = clone2:FindFirstChild("Fill", true)

			if fill and fill:IsA("GuiObject") then
				fill.BackgroundColor3 = v19.color
			end

			clone2.Parent = swatches
			clones[k] = clone2
			local v20 = k
			Button.bind(clone2, {
				onActivated = function()
					set2(childName, v20)
				end
			})
		end

		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local ring = template:FindFirstChild("Ring")
		local v19

		if ring and ring:IsA("GuiObject") then
			v19 = ring.BackgroundColor3
		else
			v19 = color2
		end

		v15[childName] = function(p)
			for k, v20 in clones do
				local ring2 = v20:FindFirstChild("Ring")

				if not (ring2 and ring2:IsA("GuiObject")) then
					continue
				end

				local backgroundColor = if k == p then color else v19
				TweenService:Create(ring2, tweenInfo, { BackgroundColor3 = backgroundColor }):Play()
			end
		end
	end

	local controls2 = gameUI:FindFirstChild("Controls")

	for _, childName in { "Keyboard" } do
		local child = controls2 and controls2:FindFirstChild(childName)
		local sprint = child and child:FindFirstChild("Sprint")
		local label = sprint and sprint:FindFirstChild("Label")

		if label and label:IsA("TextLabel") then
			textsByLabel[label] = label.Text
		end
	end

	task.spawn(function()
		local mannequin = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Mannequin", 30)
		local sprint = mannequin and mannequin:WaitForChild("Sprint", 30)

		if not (sprint and sprint:IsA("InputAction")) then
			warn("[Settings] no Mannequin.Sprint: Toggle sprint and Auto sprint do nothing")
			return
		end

		local toggleSprint = Instance.new("InputBinding")
		toggleSprint.Name = "ToggleSprint"
		toggleSprint.Type = Enum.InputBindingType.Scriptable
		toggleSprint.Parent = sprint
		v9 = sprint
		v10 = toggleSprint
		driveSprint() -- inferred equivalent call
	end)
	UserInputService.InputBegan:Connect(function(input)
		if v11 or not Remap.isKey(input, "Sprint") or UserInputService:GetFocusedTextBox() then
			return
		end

		flag = true

		if v5 then
			v7 = not v7
		end

		driveSprint() -- inferred equivalent call
	end)
	UserInputService.InputEnded:Connect(function(input)
		if flag and Remap.isKey(input, "Sprint") then
			flag = false
			driveSprint() -- inferred equivalent call
		end
	end)

	UserInputService.WindowFocusReleased:Connect(function()
		if flag then
			flag = false
			driveSprint() -- inferred equivalent call
		end
	end)

	RunService:BindToRenderStep("SettingsSprint", Enum.RenderPriority.Input.Value, function()
		local v18 = v9
		local v19 = v10

		if not v8 or not v18 or not v19 or not v18.Enabled or v18:GetState() == true then
			return
		end

		local parent2 = v18.Parent

		if parent2 and parent2:IsA("InputContext") and not parent2.Enabled then
			return
		end

		v19:Fire(false)
		v19:Fire(true)
	end)

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		FieldOfView(clone.FieldOfView) -- inferred equivalent call
	end)

	local device2 = controls:FindFirstChild("Device")
	local hint = controls:FindFirstChild("Hint")
	local list = controls:FindFirstChild("List")
	local template = list and list:FindFirstChild("Template")
	local touch = controls:FindFirstChild("Touch")
	local editLayout = touch and touch:FindFirstChild("EditLayout")
	local v18 = {
		Keyboard = "Click a key to change it, then press the new key or mouse button. Esc cancels.",
		Gamepad = "Press A on a button to change it, then press the new button. View cancels.",
		Touch = ""
	}

	local v19 = { Keyboard = "KEYBOARD AND MOUSE", Gamepad = "GAMEPAD", Touch = "TOUCH SCREEN" }

	local v20 = nil
	local device3 = ""

	local roles = controls:FindFirstChild("Roles")
	local v21 = "Fielder"
	local clones = {}
	local v22 = nil
	local v23 = {}
	local v24 = nil
	local count = 0

	local function showHint(p: string?, duration: number?) -- 1 equivalent call inferred from this helper
		count += 1

		if not hint then
			return
		end

		hint.Text = p or v18[device3] or ""

		if duration then
			local v25 = count
			task.delay(duration, function()
				if count == v25 and hint then
					local text

					if v24 then
						text = hint.Text
					else
						text = v18[device3] or ""
					end

					hint.Text = text
				end
			end)
		end
	end

	local function refreshKeys()
		for _, v25 in v23 do
			if v25.control.id then
				Remap.showOn(v25.key, Remap.key(device3, v25.control.id))
			end
		end

		Remap.showKeys(gameUI)
	end

	local settingsCapture = InputActions.new("SettingsCapture", {
		Priority = 1000,
		Sink = true,
		Enabled = false
	})

	local v25 = {}

	for _, v26 in Enum.KeyCode:GetEnumItems() do
		if v26 == Enum.KeyCode.Unknown or v26 == Enum.KeyCode.Escape or v26.Name:match("^Thumbstick") then
			continue
		end

		table.insert(v25, v26)
	end

	local parent2 = settingsCapture:Bind("Any", { Bindings = {} })

	for k, keyCode in v25 do
		pcall(function()
			local inputBinding = Instance.new("InputBinding")
			inputBinding.Name = "Binding" .. k
			inputBinding.KeyCode = keyCode
			inputBinding.Parent = parent2
		end)
	end

	local settingsMenu = InputActions.new("SettingsMenu", {
		Priority = 1000,
		Sink = true,
		Enabled = false
	})
	settingsMenu:Bind("Window", {
		Bindings = {
			Enum.KeyCode.MouseLeftButton,
			Enum.KeyCode.MouseRightButton,
			Enum.KeyCode.MouseMiddleButton,
			Enum.KeyCode.ButtonA,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.ButtonX,
			Enum.KeyCode.ButtonY,
			Enum.KeyCode.ButtonL1,
			Enum.KeyCode.ButtonL2,
			Enum.KeyCode.ButtonR1,
			Enum.KeyCode.ButtonR2,
			Enum.KeyCode.ButtonL3,
			Enum.KeyCode.DPadLeft,
			Enum.KeyCode.DPadRight,
			Enum.KeyCode.DPadDown
		}
	})

	local function stopCapture() -- 10 equivalent calls inferred from this helper
		local v26 = v24
		v24 = nil
		v11 = false
		settingsCapture:SetEnabled(false)

		if v26 then
			refreshKeys()

			if usingGamepad() and v26.key:IsDescendantOf(settings) then -- inferred equivalent call
				GuiService.SelectedObject = v26.key
			end
		end

		count += 1

		if not hint then
			return
		end

		hint.Text = v18[device3] or ""
	end

	local function startCapture(options, key)
		if v24 then
			stopCapture() -- inferred equivalent call
		end

		v24 = { device = device3, id = options.id, key = key, since = os.clock() }
		v11 = true
		local text = key:FindFirstChild("Text")
		local glyph = key:FindFirstChild("Glyph")

		if text then
			text.Text = "..."
			text.Visible = true
		end

		if glyph then
			glyph.Visible = false
		end

		showHint(device3 == "Gamepad" and "Press the new button. View cancels." or "Press the new key or mouse button. Esc cancels.") -- inferred equivalent call
		settingsCapture:SetEnabled(true)
	end

	UserInputService.InputBegan:Connect(function(input)
		local v26 = v24

		if not v26 or os.clock() - v26.since < 0.1 then
			return
		end

		if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonSelect then
			stopCapture() -- inferred equivalent call
		else
			local key = Remap.keyOf(input, v26.device)

			if not key then
				return
			end

			local refuse = Remap.refuse(v26.device, key, v26.id)

			if refuse then
				local v27 = refuse .. ". Pick another."
				count += 1

				if not hint then
					return
				end

				hint.Text = v27 or v18[device3] or ""

				local v28 = count
				task.delay(2.5, function()
					if count == v28 and hint then
						local text

						if v24 then
							text = hint.Text
						else
							text = v18[device3] or ""
						end

						hint.Text = text
					end
				end)
			else
				Remap.set(v26.device, v26.id, key)

				task.defer(function()
					stopCapture() -- inferred equivalent call
				end)
				save(v26.device)
			end
		end
	end)

	local function buildList(p: string)
		for _, v26 in v23 do
			v26.key.Parent.Parent:Destroy()
		end

		table.clear(v23)

		for _, v26 in clones do
			v26:Destroy()
		end

		table.clear(clones)
		v22 = nil

		if not (template and list) then
			return
		end

		local count2 = 0
		local function add(text: string, options, options2)
			count2 += 1
			local clone2 = template:Clone()
			local name

			if options then
				name = options.id or text
			else
				name = text
			end

			clone2.Name = name
			clone2.LayoutOrder = count2
			clone2.Visible = true
			local plate = clone2:FindFirstChild("Plate")
			local label = plate:FindFirstChild("Label")
			local key = plate:FindFirstChild("Key")
			label.Text = text

			if options then
				Button.bind(key, {
					onActivated = function()
						startCapture(options, key)
					end
				})
			else
				key.Active = false
				key.Selectable = false
				key.AutoButtonColor = false
				plate.BackgroundTransparency = 0.5
				label.TextTransparency = 0.45
				key.BackgroundTransparency = 0.45
				local v26 = options2 or {}
				local v27 = {}

				for _, v28 in v26 do
					table.insert(v27, Remap.label(v28))
				end

				local text2 = key:FindFirstChild("Text")

				if #v26 == 1 and Remap.glyph(v26[1]) ~= "" then
					Remap.showOn(key, v26[1])
				elseif text2 then
					text2.Text = #v27 == 4 and v26[1] == "W" and "WASD" or table.concat(v27, " / ")
					text2.TextTransparency = 0.3
				end
			end

			clone2.Parent = list
			table.insert(v23, {
				control = options or {},
				key = key
			})
		end

		if p == "Touch" then
			return
		end

		local controls3 = nil
		local toggleTemplate = list:FindFirstChild("ToggleTemplate")

		if p == "Keyboard" and v21 == "Goalkeeper" and toggleTemplate and toggleTemplate:IsA("GuiObject") then
			count2 += 1
			local simpleKeeperDives = toggleTemplate:Clone()
			simpleKeeperDives.Name = "SimpleKeeperDives"
			simpleKeeperDives.LayoutOrder = count2
			simpleKeeperDives.Visible = true
			local toggle = simpleKeeperDives:FindFirstChild("Toggle", true)

			if toggle and toggle:IsA("GuiButton") then
				local v26 = switchLook(toggle) -- inferred equivalent call
				v26(clone.SimpleKeeperDives == true)
				v22 = v26
				Button.bind(toggle, {
					onActivated = function()
						set2("SimpleKeeperDives", not clone.SimpleKeeperDives)
					end
				})
				controls3 = toggle
			end

			simpleKeeperDives.Parent = list
			table.insert(clones, simpleKeeperDives)
		end

		local v26 = clone.SimpleKeeperDives == true and "Simple" or "Classic"
		local v27 = {}

		for _, v28 in Remap.GOALKEEPER[p] do
			v27[v28.id] = v28
		end

		if v21 == "Goalkeeper" then
			for _, v28 in Remap.FIXED[p] do
				if v28.tab == "Goalkeeper" then
					add(v28.name, nil, v28.keys)
				end
			end

			local v28 = {}

			for _, v29 in Remap.controls(p) do
				v28[v29.id] = v29
			end

			for _, v29 in Remap.GOALKEEPER[p] do
				local v30 = v28[v29.id]

				if not (v30 and (v30.mode == nil or v30.mode == v26)) then
					continue
				end

				local v31

				if v26 == "Simple" and v29.simple then
					v31 = v29.simple
				else
					v31 = v29.name
				end

				add(v31, v30)
			end
		else
			for _, v28 in Remap.controls(p) do
				local v29 = v27[v28.id]

				if not (v29 == nil or v29.fielder) then
					continue
				end

				local v30 = if v29 then v29.fielder else v28.name
				add(v30, v28)
			end
		end

		for _, v28 in Remap.FIXED[p] do
			if v28.tab == "Both" or v28.tab == nil and v21 ~= "Goalkeeper" then
				add(v28.name, nil, v28.keys)
			end
		end

		local scale = template.Size.Y.Scale
		local v28 = math.max((#v23 + #clones) * scale, 1)
		list.CanvasSize = UDim2.fromScale(0, v28)

		for _, v29 in v23 do
			v29.key.Parent.Parent.Size = UDim2.fromScale(template.Size.X.Scale, scale / v28)
		end

		for _, v29 in clones do
			v29.Size = UDim2.fromScale(template.Size.X.Scale, scale / v28)
		end

		local v29 = v23[1]

		if not controls3 then
			controls3 = if v29 then v29.key else nil
		end

		v17.Controls = controls3
	end

	local function showDevice()
		local v26 = device()

		if v26 == device3 then
			return
		end

		if v24 then
			stopCapture() -- inferred equivalent call
		end

		device3 = v26

		if device2 then
			device2.Text = v19[v26]
		end

		count += 1

		if hint then
			hint.Text = v18[device3] or ""
		end

		if list then
			list.Visible = v26 ~= "Touch"
		end

		if touch then
			touch.Visible = v26 == "Touch"
		end

		if roles and roles:IsA("GuiObject") then
			roles.Visible = v26 ~= "Touch"
		end

		buildList(v26)
		refreshKeys()

		if v26 == "Touch" and editLayout then
			v17.Controls = editLayout
		end
	end

	fn = function()
		if device3 == "Keyboard" and v21 == "Goalkeeper" then
			if v24 then
				stopCapture() -- inferred equivalent call
			end

			local canvasPosition = list.CanvasPosition
			buildList("Keyboard")
			refreshKeys()
			list.CanvasPosition = canvasPosition
		end
	end

	function v15.SimpleKeeperDives(p)
		if v22 then
			v22(p)
		end
	end

	local function showRoles()
		for _, v26 in not roles and {} or roles:GetChildren() do
			local plate = v26:FindFirstChild("Plate")
			local label = plate and plate:FindFirstChild("Label")

			if not (plate and label) then
				continue
			end

			local backgroundColor

			if v26.Name == v21 then
				backgroundColor = color
			else
				backgroundColor = color2
			end

			plate.BackgroundColor3 = backgroundColor
			local textColor = if v26.Name == v21 then color2 else color
			label.TextColor3 = textColor
		end
	end
	showRoles()

	for _, button in not roles and {} or roles:GetChildren() do
		if button:IsA("GuiButton") then
			Button.bind(button, {
				onActivated = function()
					if v21 == button.Name then
						return
					end

					if v24 then
						stopCapture() -- inferred equivalent call
					end

					v21 = button.Name
					showRoles()

					if device3 == "Keyboard" or device3 == "Gamepad" then
						buildList(device3)
						refreshKeys()
						list.CanvasPosition = Vector2.zero
					end
				end
			})
		end
	end

	local simpleDiveButton = touch and touch:FindFirstChild("SimpleDiveButton")
	local toggle = simpleDiveButton and simpleDiveButton:FindFirstChild("Toggle", true)

	if toggle and toggle:IsA("GuiButton") then
		v15.SimpleDiveButton = switchLook(toggle) -- inferred equivalent call
		Button.bind(toggle, {
			onActivated = function()
				set2("SimpleDiveButton", not clone.SimpleDiveButton)
			end
		})
	end

	if editLayout then
		Button.bind(editLayout, {
			onActivated = function()
				v13:close()
				TouchLayout.edit(function(p)
					if p then
						save("Touch")
					end

					if v20.isSelected then
						v13:open()
					end
				end)
			end
		})
	end

	local v26 = "General"
	local function selectTab(p: string)
		v26 = p

		if v24 then
			stopCapture() -- inferred equivalent call
		end

		general.Visible = p == "General"
		controls.Visible = p == "Controls"

		for _, child in tabs:GetChildren() do
			local plate = child:FindFirstChild("Plate")
			local label = plate and plate:FindFirstChild("Label")

			if not (plate and label) then
				continue
			end

			local backgroundColor

			if child.Name == p then
				backgroundColor = color
			else
				backgroundColor = color2
			end

			plate.BackgroundColor3 = backgroundColor
			local textColor = if child.Name == p then color2 else color
			label.TextColor3 = textColor
		end

		if p == "Controls" then
			showDevice()
		end
	end

	for _, button in tabs:GetChildren() do
		if button:IsA("GuiButton") then
			Button.bind(button, {
				onActivated = function()
					selectTab(button.Name)
				end
			})
		end
	end

	local v27 = {
		General = {
			title = "RESET SETTINGS",
			text = "Are you sure you want to reset your General settings?"
		},
		Keyboard = {
			title = "RESET CONTROLS",
			text = "Are you sure you want to reset your keyboard and mouse controls?"
		},
		Gamepad = {
			title = "RESET CONTROLS",
			text = "Are you sure you want to reset your gamepad controls?"
		},
		Touch = {
			title = "RESET CONTROLS",
			text = "Are you sure you want to reset your button layout?"
		}
	}

	local tweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tweenInfo2 = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

	local function resetTab(p: string)
		local v28 = {}

		if p == "General" then
			for k, v29 in v3 do
				set2(k, v29, true)
				table.insert(v28, k)
			end

			for k in v3 do
				Settings.changed:Fire(k, clone[k])
			end
		elseif device3 == "Touch" then
			TouchLayout.reset()
			v28 = { "Touch" }
		else
			if v24 then
				stopCapture() -- inferred equivalent call
			end

			Remap.load(device3, nil)
			refreshKeys()
			v28 = { device3 }
		end

		save(table.unpack(v28))
	end

	local reset = settings:FindFirstChild("Reset")
	local resetConfirm = settings:FindFirstChild("ResetConfirm")
	local card = resetConfirm and resetConfirm:FindFirstChild("Card")
	local v28 = nil
	local title = nil
	local text = nil
	local selectedObject2 = nil
	local backgroundTransparency = 0.45
	local v29 = nil
	local count2 = 0
	local guiObjects = {}

	local function confirmWords() -- 2 equivalent calls inferred from this helper
		local v30 = v27[v29 == "General" and "General" or device3] or v27.General

		if title then
			title.Text = v30.title
		end

		if text then
			text.Text = v30.text
		end
	end

	local function closeConfirm()
		if not v29 then
			return
		end

		v29 = nil
		count2 += 1
		local v30 = count2

		for _, v31 in guiObjects do
			v31.Interactable = true
		end

		table.clear(guiObjects)
		v28:close()
		local v31 = resetConfirm
		TweenService:Create(v31, tweenInfo2, { BackgroundTransparency = 1 }):Play()
		task.delay(tweenInfo2.Time, function()
			if count2 == v30 then
				v31.Visible = false
			end
		end)
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(v31) then
			local selectedObject3

			if v13:isOpen() and usingGamepad() and reset and reset:IsA("GuiButton") then -- inferred equivalent call
				selectedObject3 = reset
			end

			GuiService.SelectedObject = selectedObject3
		end
	end

	local function openConfirm()
		if v29 then
			return
		end

		if not v28 then
			resetTab(v26)
			return
		end

		if v24 then
			stopCapture() -- inferred equivalent call
		end

		v16 = nil
		v29 = v26
		count2 += 1
		confirmWords() -- inferred equivalent call

		for _, guiObject in settings:GetChildren() do
			if not (guiObject ~= resetConfirm and guiObject:IsA("GuiObject") and guiObject.Interactable) then
				continue
			end

			guiObject.Interactable = false
			table.insert(guiObjects, guiObject)
		end

		local v30 = resetConfirm
		v30.BackgroundTransparency = 1
		v30.Visible = true
		TweenService:Create(v30, tweenInfo, { BackgroundTransparency = backgroundTransparency }):Play()
		v28:open()

		if usingGamepad() and selectedObject2 then -- inferred equivalent call
			GuiService.SelectedObject = selectedObject2
		end
	end

	if resetConfirm and resetConfirm:IsA("GuiObject") and card and card:IsA("GuiObject") then
		backgroundTransparency = resetConfirm.BackgroundTransparency
		resetConfirm.Visible = false
		v28 = Window.new(card, { startOpen = false })
		title = card:FindFirstChild("Title", true)
		text = card:FindFirstChild("Text", true)
		local yes = card:FindFirstChild("Yes", true)
		local no = card:FindFirstChild("No", true)
		local close = card:FindFirstChild("Close", true)

		if yes and yes:IsA("GuiButton") then
			Button.bind(yes, {
				onActivated = function()
					local v30 = v29

					if v30 then
						closeConfirm()
						resetTab(v30)
					end
				end
			})
		end

		if no and no:IsA("GuiButton") then
			selectedObject2 = no
			Button.bind(no, { onActivated = closeConfirm })
		end

		if close and close:IsA("GuiButton") then
			Button.bind(close, { onActivated = closeConfirm })
		end
	elseif resetConfirm then
		warn("[Settings] GameUI.Settings.ResetConfirm has no Card: RESET resets without asking")
	end

	if reset and reset:IsA("GuiButton") then
		Button.bind(reset, { onActivated = openConfirm })
	end

	v20 = TopbarPlus.new()
	v20:setName("Settings")
	v20:setImage("rbxassetid://83856488546719")
	v20:setLabel("Settings")

	local v30 = false
	local function onOpen()
		selectTab(v26)
		v13:open()
		settingsMenu:SetEnabled(true)
		v30 = GameCamera.isLocked()

		if v30 then
			GameCamera.setLocked(false)
		end

		if usingGamepad() then -- inferred equivalent call
			GuiService.SelectedObject = v17[v26]
		end
	end
	local function onClose()
		closeConfirm()

		if v24 then
			stopCapture() -- inferred equivalent call
		end

		v16 = nil
		v13:close()
		settingsMenu:SetEnabled(false)
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(settings) then
			GuiService.SelectedObject = nil
		end

		if v30 then
			v30 = false
			GameCamera.setLocked(true)
		end
	end
	v20.selected:Connect(onOpen)
	v20.deselected:Connect(onClose)

	local tutorial = general:FindFirstChild("Tutorial")
	local replay = tutorial and tutorial:FindFirstChild("Replay")

	if replay and replay:IsA("GuiButton") then
		Button.bind(replay, {
			onActivated = function()
				v20:deselect()
				local tutorial2 = parent:FindFirstChild("Tutorial")

				if tutorial2 and tutorial2:IsA("ModuleScript") then
					local success, result = pcall(function()
						local module2 = require(tutorial2)
						module2.replay()
					end)

					if not success then
						warn("[Settings] Tutorial.replay failed: " .. tostring(result))
					end
				end
			end
		})
	end

	local closeButton = settings:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(function()
			v20:deselect()
		end)
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and v13:isOpen() and not v24 then
			if v29 then
				closeConfirm()
			else
				v20:deselect()
			end
		end
	end)

	local v31 = 0
	UserInputService.InputChanged:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick1 then
			v31 = not (math.abs(input.Position.X) > 0.6) and 0 or math.sign(input.Position.X)
		end
	end)
	local v32 = 0
	local v39 = 0
	RunService.Heartbeat:Connect(function()
		local selectedObject = GuiService.SelectedObject
		local v40 = selectedObject and childNamesBySlider[selectedObject]

		if not (v40 and v13:isOpen()) then
			v32 = 0
			return
		end

		local v41 = v31
		local v42 = UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadLeft) and -1
			or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadRight) and 1
			or v41

		local now = os.clock()

		if v42 == 0 then
			v32 = 0
		elseif v42 == v32 then
			if v39 <= now then
				v39 = now + 0.06
				set2(v40, clone[v40] + v42 * v[v40].step)
			end
		else
			v32 = v42
			v39 = now + 0.35
			set2(v40, clone[v40] + v42 * v[v40].step)
		end
	end)

	local function onInputSwitch()
		if controls.Visible or device3 ~= "" then
			showDevice()
		end

		if v29 then
			confirmWords() -- inferred equivalent call
		end
	end
	pcall(function()
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(onInputSwitch)
	end)
	UserInputService.LastInputTypeChanged:Connect(onInputSwitch)

	for k, v40 in v3 do
		set2(k, v40, true)
	end

	selectTab("General")
	task.spawn(function()
		TouchLayout.init(gameUI)
		Remap.init()

		local loaded, v40 = Store.load()
		local v41 = 1

		while loaded == nil and LocalPlayer.Parent do
			if v41 == 3 then
				warn(`[Settings] the saved settings haven't come in yet ({v40 or "?"}); still asking`)
			end

			task.wait((math.min(v41 * 2, 15)))
			v41 += 1
			loaded, v40 = Store.load()
		end

		if type(loaded) ~= "table" then
			refreshKeys()
			return
		end

		local v42 = type(loaded.General) ~= "table" and {} or loaded.General

		for k, v43 in v3 do
			local v44 = v42[k]

			if typeof(v44) ~= typeof(v43) or set[k] then
				continue
			end

			set2(k, v44, true)
		end

		for _, v43 in { "Keyboard", "Gamepad" } do
			if set[v43] then
				continue
			end

			local load = Remap.load
			local v44

			if type(loaded[v43]) == "table" then
				v44 = loaded[v43]
			end

			load(v43, v44)
		end

		if not set.Touch then
			TouchLayout.load(loaded.Touch)
		end

		flag2 = true
		table.clear(set)

		if flag3 then
			save()
		end

		refreshKeys()
	end)
end

return Settings