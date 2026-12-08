local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local TweenUtil = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TweenUtil")))

local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local color = Color3.new(1, 1, 1)
local color2 = Color3.new(0, 0, 0)

local v = nil
local v2 = nil
local v3 = nil
local buttonsByName = {}
local v4 = {}
local v5 = nil
local v6 = ""

local function find()
	if v then
		return
	end

	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")

	if not (gameUI and gameUI:IsA("ScreenGui")) then
		return
	end

	v = gameUI
	local kickTools = gameUI:FindFirstChild("KickTools")

	if kickTools and kickTools:IsA("Frame") then
		v2 = kickTools

		for _, button in kickTools:GetChildren() do
			if button:IsA("GuiButton") then
				buttonsByName[button.Name] = button
			end
		end
	end

	local kickMeter = gameUI:FindFirstChild("KickMeter")

	if kickMeter and kickMeter:IsA("Frame") then
		v3 = kickMeter
		kickMeter.Visible = false
	end

	if not (v2 and v3) then
		warn("[KickUI] GameUI is missing KickTools or KickMeter (code/kick/BuildKickUI.luau builds them)")
	end
end

local KickUI = {
	["waitReady"] = nil,
	["waitReady"] = nil,
	["waitReady"] = nil,
	["waitReady"] = nil,
	waitReady = function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

		if not playerGui:WaitForChild("GameUI", 10) then
			warn("[KickUI] no GameUI yet: the kick has no meter or tool bar until it appears")
			playerGui:WaitForChild("GameUI")
		end

		find()
	end
}

local function color3(instance, attributeName: string, color4: Color3) -- 5 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if typeof(attribute) == "Color3" then attribute else color4
end

local function shown(p, color4: Color3) -- 1 equivalent call inferred from this helper
	if p.GuiState == Enum.GuiState.Hover then
		return color4:Lerp(color, 0.22)
	end

	if p.GuiState == Enum.GuiState.Press then
		return color4:Lerp(color2, 0.08)
	end

	return color4
end

local function shine(guiObject)
	local shine2 = guiObject:FindFirstChild("Shine")

	if not shine2 then
		shine2 = Instance.new("Frame")
		shine2.Name = "Shine"
		shine2.BackgroundColor3 = color
		shine2.BorderSizePixel = 0
		shine2.Size = UDim2.fromScale(1, 1)
		shine2.ZIndex = guiObject.ZIndex + 2
		shine2.Visible = false
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 20
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 1),
			NumberSequenceKeypoint.new(0.44, 0.6),
			NumberSequenceKeypoint.new(0.5, 0.25),
			NumberSequenceKeypoint.new(0.56, 0.6),
			NumberSequenceKeypoint.new(0.7, 1),
			NumberSequenceKeypoint.new(1, 1)
		})

		uiGradient.Parent = shine2
		shine2.Parent = guiObject
	end

	local uiGradient = shine2:FindFirstChildOfClass("UIGradient")

	if not (shine2:IsA("GuiObject") and uiGradient) then
		return
	end

	uiGradient.Offset = Vector2.new(-1, 0)
	shine2.Visible = true
	TweenUtil.Play(uiGradient, tweenInfo2, { Offset = Vector2.new(1, 0) }).Completed:Once(function(p)
		if p == Enum.PlaybackState.Completed then
			shine2.Visible = false
		end
	end)
end

function KickUI.setTool(p: string)
	find()
	local v7 = v2

	if not v7 or p == v6 then
		return
	end

	local v8 = v6 == ""
	v6 = p
	local v9 = color3(v7, "SelectedColor", Color3.fromHex("2BFFAC")) -- inferred equivalent call
	local v10 = color3(v7, "IdleColor", Color3.fromHex("FFF9EB")) -- inferred equivalent call

	for k, v11 in buttonsByName do
		local v12 = v4[k]

		if v12 then
			v12()
		end

		local guiObject = v11:FindFirstChild("Fill")

		if guiObject then
			if not guiObject:IsA("GuiObject") then
				guiObject = v11
			end
		else
			guiObject = v11
		end

		local backgroundColor3 = guiObject.BackgroundColor3
		local backgroundColor = if k == p then v9 else v10
		guiObject.BackgroundColor3 = backgroundColor
		v4[k] = Button.bind(v11, {
			onActivated = function()
				if v5 then
					v5(k)
				end
			end
		})

		if v8 then
			continue
		end

		guiObject.BackgroundColor3 = backgroundColor3
		local play = TweenUtil.Play
		backgroundColor = shown(v11, backgroundColor) -- inferred equivalent call
		play(guiObject, tweenInfo, { BackgroundColor3 = backgroundColor })

		if k == p then
			shine(guiObject)
		end
	end
end

function KickUI.onToolChosen(callback)
	v5 = callback
end

function KickUI.setToolsVisible(visible: boolean)
	find()

	if v2 then
		v2.Visible = visible
	end
end

function KickUI.showMeter(value: number, text: string, flag: boolean, vector3: Vector3, value2: number?)
	find()
	local v7 = v3
	local v8 = v

	if not (v7 and v8) then
		return
	end

	local currentCamera = workspace.CurrentCamera
	local v9 = vector3 + Vector3.new(0, 1.2, 0)
	local worldToScreenPoint, v10 = currentCamera:WorldToScreenPoint(v9 + currentCamera.CFrame.RightVector * 1.9)

	if not v10 then
		v7.Visible = false
		return
	end

	local absoluteSize = v8.AbsoluteSize

	if absoluteSize.X < 1 or absoluteSize.Y < 1 then
		return
	end

	local v11 = math.max(worldToScreenPoint.X, currentCamera:WorldToScreenPoint(v9).X + 0.14 * absoluteSize.Y)
	local v12 = Vector2.new(v11, worldToScreenPoint.Y) - v8.AbsolutePosition
	v7.Position = UDim2.fromScale(v12.X / absoluteSize.X, v12.Y / absoluteSize.Y)
	local tube = v7:FindFirstChild("Tube")
	local fill

	if tube then
		fill = tube:FindFirstChild("Fill", true)
	else
		fill = v7:FindFirstChild("Fill", true)
	end

	if fill and fill:IsA("GuiObject") then
		fill.Size = UDim2.fromScale(fill.Size.X.Scale, (math.clamp(value, 0, 1)))
		local color4

		if flag then
			color4 = Color3.fromHex("FFB020")
			color4 = color3(v7, "MaxColor", color4) -- inferred equivalent call
		else
			color4 = Color3.fromHex("2BFFAC")
			color4 = color3(v7, "FillColor", color4) -- inferred equivalent call
		end

		fill.BackgroundColor3 = color4
	end

	local heightTube = v7:FindFirstChild("HeightTube")
	local fill2 = heightTube and heightTube:FindFirstChild("Fill", true)

	if fill2 and fill2:IsA("GuiObject") then
		fill2.Size = UDim2.fromScale(fill2.Size.X.Scale, (math.clamp(value2 or 0, 0, 1)))
		fill2.BackgroundColor3 = color3(heightTube, "FillColor", Color3.fromHex("4CD8FF")) -- inferred equivalent call
	end

	local plate = v7:FindFirstChild("Plate")
	local label

	if plate then
		label = plate:FindFirstChild("Label", true)
	else
		label = v7:FindFirstChild("Label", true)
	end

	if label and label:IsA("TextLabel") then
		label.Text = text
	end

	v7.Visible = true
end

function KickUI.hideMeter()
	if v3 then
		v3.Visible = false
	end
end

return KickUI