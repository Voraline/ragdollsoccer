local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local skillMoves = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("SkillMoves")
local Gestures = require((skillMoves:WaitForChild("Gestures")))

local tweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo3 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local TouchStick = {}
TouchStick.keeper = nil

local function fn(): boolean
	return false
end

function TouchStick.touching()
	return fn()
end

local function fn2(): boolean
	return false
end

local v = nil
local uiScale = nil
local uiStroke = nil
local count = 0

function TouchStick.flash(text: string)
	local v2 = v

	if not (v2 and fn2()) then
		return
	end

	count += 1
	local v3 = count
	v2.Text = text
	v2.TextTransparency = 0

	if uiStroke then
		uiStroke.Transparency = 0
	end

	if uiScale then
		uiScale.Scale = 0.75
		TweenService:Create(uiScale, tweenInfo, { Scale = 1 }):Play()
	end

	task.delay(0.75, function()
		if v3 ~= count then
			return
		end

		TweenService:Create(v2, tweenInfo2, { TextTransparency = 1 }):Play()

		if uiStroke then
			TweenService:Create(uiStroke, tweenInfo2, { Transparency = 1 }):Play()
		end
	end)
end

function TouchStick.start(callback)
	local mobile = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild("Mobile", 30)
	local buttons = mobile and mobile:WaitForChild("Buttons", 30)
	local dribble = buttons and buttons:WaitForChild("Dribble", 30)

	if not (dribble and dribble:IsA("GuiButton")) then
		warn("[SkillMoves] no GameUI.Mobile.Buttons.Dribble: no touch dribble stick")
		return
	end

	fn2 = function()
		return dribble.Visible and buttons.Visible
	end

	local knob = dribble:FindFirstChild("Knob")
	local moveName = dribble:FindFirstChild("MoveName")

	if moveName then
		v = moveName
		uiScale = moveName:FindFirstChildOfClass("UIScale")
		uiStroke = moveName:FindFirstChildOfClass("UIStroke")
		moveName.TextTransparency = 1

		if uiStroke then
			uiStroke.Transparency = 1
		end
	end

	local backgroundColor = Color3.fromHex("FFF9EB")
	local fill = knob and knob:FindFirstChild("Fill")

	if fill and fill:IsA("GuiObject") then
		backgroundColor = fill.BackgroundColor3
	end

	local v2 = {}

	for i = 1, 7 do
		local frame = Instance.new("Frame")
		frame.Name = "TrailDot" .. i
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Size = UDim2.fromScale((1 - (i - 1) * 0.5 / 7) * 0.075, (1 - (i - 1) * 0.5 / 7) * 0.075)
		frame.BackgroundColor3 = backgroundColor

		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.ZIndex = 2
		frame.Visible = false
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = frame
		frame.Parent = dribble
		v2[i] = frame
	end

	local mobileControls = script.Parent.Parent:WaitForChild("MobileControls", 10)
	local module

	if mobileControls and mobileControls:IsA("ModuleScript") then
		module = require(mobileControls)
	else
		module = nil
	end

	local function aiming() -- 2 equivalent calls inferred from this helper
		return module ~= nil and module.aiming ~= nil and module.aiming()
	end

	local function theirs(input) -- 1 equivalent call inferred from this helper
		return module ~= nil and module.owns ~= nil and module.owns(input)
	end

	local stick = Gestures.stick({ downUpRainbow = true })
	local v3 = nil
	fn = function(): boolean
		return v3 ~= nil
	end

	local at2 = Vector2.zero
	local v4 = {}

	local function pushTo(vector2: Vector2)
		local absoluteSize = dribble.AbsoluteSize

		if absoluteSize.X < 1 then
			return
		end

		local v5 = (vector2 - (dribble.AbsolutePosition + absoluteSize / 2)) / (absoluteSize.X / 2)

		if v5.Magnitude > 1 then
			v5 = v5.Unit
		end

		at2 = v5

		if knob then
			knob.Position = UDim2.fromScale(0.5 + v5.X * 0.36, 0.5 + v5.Y * 0.36)
		end
	end
	local function lift(p)
		if p ~= v3 then
			return
		end

		v3 = nil
		at2 = Vector2.zero

		if knob then
			TweenService:Create(knob, tweenInfo3, { Position = UDim2.fromScale(0.5, 0.5) }):Play()
		end
	end

	dribble.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and v3 == nil and not aiming() and not theirs(input) then -- inferred equivalent call
			v3 = input
			pushTo(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)
	UserInputService.TouchMoved:Connect(function(p)
		if p == v3 then
			pushTo(Vector2.new(p.Position.X, p.Position.Y))
		end
	end)
	UserInputService.TouchEnded:Connect(lift)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			lift(input)
		end
	end)

	RunService:BindToRenderStep("SkillMovesTouch", Enum.RenderPriority.Input.Value, function()
		local now = os.clock()
		local v5 = v3

		if v5 and (v5.UserInputState == Enum.UserInputState.End or v5.UserInputState == Enum.UserInputState.Cancel) then
			lift(v5)
		end

		if fn2() then
			if aiming() then -- inferred equivalent call
				if v3 then
					lift(v3)
				end

				stick:reset()
			else
				local keeper = TouchStick.keeper

				if keeper and keeper.takes() then
					stick:reset()
					keeper.feed(now, v3, Vector2.new(at2.X, -at2.Y))
				else
					local feed = stick:feed(now, at2.X, -at2.Y)

					if feed then
						callback(feed, "Touch")
					end
				end
			end

			if v3 or #v4 > 0 and now - v4[#v4].t < 0.32 then
				table.insert(v4, { t = now, at = at2 })
			end

			while #v4 > 0 and now - v4[1].t > 0.32 do
				table.remove(v4, 1)
			end

			local v6 = #v4

			for k, v7 in v2 do
				local v8 = k * 0.32 / 8
				local at = nil

				for i = v6, 1, -1 do
					if v8 <= now - v4[i].t then
						at = v4[i].at
						break
					end
				end

				if at and (at - at2).Magnitude > 0.08 then
					v7.Visible = true
					v7.Position = UDim2.fromScale(0.5 + at.X * 0.36, 0.5 + at.Y * 0.36)
					v7.BackgroundTransparency = (k - 1) * 0.65 / 7 + 0.25
				else
					v7.Visible = false
				end
			end
		else
			if v3 then
				lift(v3)
			end

			stick:reset()
		end
	end)
end

return TouchStick