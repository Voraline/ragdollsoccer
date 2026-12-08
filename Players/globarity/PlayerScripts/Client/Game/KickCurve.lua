local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Kick = require(Game:WaitForChild("Kick"))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))

local Rules = Kick.Rules

local v = {
	MouseLeftButton = Enum.UserInputType.MouseButton1,
	MouseRightButton = Enum.UserInputType.MouseButton2,
	MouseMiddleButton = Enum.UserInputType.MouseButton3
}

local v2 = { "Kick", "Lob", "Pass", "Shoot" }

local KickCurve = {}

local v3 = 0
local flag = false
local v4 = false
local v5 = false
local kickCurve = nil
local v6 = {}
local v7 = {}
local v8 = nil
local v9 = nil
local total = Vector2.zero
local zero = Vector2.zero
local v10 = 0
local v11 = 0
local v12 = false
local v13 = Vector2.zero
local stickTaken = nil
local v14 = 0
local v15 = 0
local v16 = 1 / 60

local v17 = nil

local function flipped(): boolean
	if ReplicatedStorage:GetAttribute("InvertCurveOn") ~= true then
		return false
	end

	if v17 == nil then
		local settings = script.Parent:FindFirstChild("Settings")
		local success, result

		if settings and settings:IsA("ModuleScript") then
			success, result = pcall(require, settings)
		else
			success = false
		end

		if not success or type(result) ~= "table" or type(result.get) ~= "function" then
			result = false
		end

		v17 = result
	end

	return v17 ~= false and v17.get("InvertCurve") == true
end

function KickCurve.value()
	if flipped() then
		return -v3
	end

	return v3
end

function KickCurve.spin()
	return KickCurve.value() * Rules.Curve.Spin
end

local function down(instance): boolean
	if instance:GetState() == true then
		return true
	end

	for _, inputBinding in instance:GetChildren() do
		if not inputBinding:IsA("InputBinding") then
			continue
		end

		local keyCode = inputBinding.KeyCode

		if keyCode == Enum.KeyCode.Unknown then
			continue
		end

		local name = keyCode.Name

		if v[name] then
			if UserInputService:IsMouseButtonPressed(v[name]) then
				return true
			end
		elseif name:match("^Button") or name:match("^DPad") then
			if UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, keyCode) then
				return true
			end
		elseif UserInputService:IsKeyDown(keyCode) then
			return true
		end
	end

	return false
end

local function gameUI() -- 5 equivalent calls inferred from this helper
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI2 = playerGui and playerGui:FindFirstChild("GameUI")
	return if gameUI2 and gameUI2:IsA("ScreenGui") then gameUI2 else nil
end

local v18 = nil
local function stickOwn()
	if v18 == nil then
		local mobileControls = script.Parent:FindFirstChild("MobileControls")
		local v19

		if mobileControls and mobileControls:IsA("ModuleScript") then
			v19 = require(mobileControls)
		else
			v19 = false
		end

		v18 = v19
	end

	local stickTouch = v18 and v18.stickTouch

	if type(stickTouch) == "function" then
		return (stickTouch())
	end

	return nil
end

local v19 = nil
local v20 = nil

local function stickCurls()
	if v19 == nil then
		local settings = script.Parent:FindFirstChild("Settings")
		local v21

		if settings and settings:IsA("ModuleScript") then
			v21 = require(settings)
		else
			v21 = false
		end

		v19 = v21
	end

	if not v19 or v19.get("StickCurve") ~= true then
		return false
	end

	local gameUI2 = gameUI() -- inferred equivalent call
	local mobile = gameUI2 and gameUI2:FindFirstChild("Mobile")
	local stick = mobile and mobile:FindFirstChild("Stick")
	return stick ~= nil and stick:IsA("GuiObject") and stick.Visible
end

local function stickCurl()
	if stickOwn() == nil then
		return 0
	end

	local inputAction = v20

	if not (inputAction and inputAction.Parent) then
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
		inputAction = mannequin and mannequin:FindFirstChild("Move")

		if not (inputAction and inputAction:IsA("InputAction")) then
			inputAction = nil
		end

		v20 = inputAction
	end

	local state

	if inputAction then
		state = inputAction:GetState()
	end

	if typeof(state) ~= "Vector2" or state.Magnitude < 0.001 then
		return 0
	end

	local v21 = state.X / state.Magnitude
	local v22 = math.clamp((math.abs(v21) - 0.5) / 0.4, 0, 1)

	if v21 > 0 then
		return -v22
	end

	return v22
end

KickCurve.fakeStick = nil

local function padCurl() -- 1 equivalent call inferred from this helper
	local x = (KickCurve.fakeStick or v13).X
	local v21 = math.clamp((math.abs(x) - 0.15) / 0.7, 0, 1)

	if x > 0 then
		return -v21
	end

	return v21
end

local function stickTaken2()
	if v12 then
		return true
	end

	local v21 = stickTaken

	if v21 then
		return (v21())
	end

	return false
end

local function screenHeight() -- 4 equivalent calls inferred from this helper
	local gameUI2 = gameUI() -- inferred equivalent call

	if gameUI2 then
		return (math.max(gameUI2.AbsoluteSize.Y, 1))
	end

	return 1
end

local function onKickButton(vector2: Vector2): boolean
	local gameUI2 = gameUI() -- inferred equivalent call
	local mobile = gameUI2 and gameUI2:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")

	if not (buttons and buttons:IsA("GuiObject") and buttons.Visible) then
		return false
	end

	for _, childName in v2 do
		local guiObject = buttons:FindFirstChild(childName)

		if not (guiObject and guiObject:IsA("GuiObject") and guiObject.Visible) then
			continue
		end

		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize = guiObject.AbsoluteSize

		if
			vector2.X >= absolutePosition.X
			and vector2.X <= absolutePosition.X + absoluteSize.X
			and vector2.Y >= absolutePosition.Y
			and vector2.Y <= absolutePosition.Y + absoluteSize.Y
		then
			return true
		end
	end

	return false
end

local function turn(vector2: Vector2) -- 3 equivalent calls inferred from this helper
	local gameUI2 = gameUI() -- inferred equivalent call
	local mobile = gameUI2 and gameUI2:FindFirstChild("Mobile")
	local turnSpeed = mobile and mobile:GetAttribute("TurnSpeed")
	GameCamera.turnBy(vector2 * (type(turnSpeed) ~= "number" and 2.4 or turnSpeed))
end

local function lifted(k): boolean -- 1 equivalent call inferred from this helper
	local userInputState = k.UserInputState
	return userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel
end

local function positionOf(p) -- 2 equivalent calls inferred from this helper
	local position = p.Position
	return Vector2.new(position.X, position.Y)
end

local function moving(p, p2: number): boolean -- 3 equivalent calls inferred from this helper
	return p.runStart > 0 and p2 - p.fastAt <= 0.05
end

local function flicking(p, now: number) -- 2 equivalent calls inferred from this helper
	return moving(p, now) and now - p.runStart <= 0.15 -- inferred equivalent call
end

local function track(state, now: number, p: number) -- 2 equivalent calls inferred from this helper
	local magnitude = (state.at - state.stepAt).Magnitude

	if screenHeight() * 1.2 * p <= magnitude then -- inferred equivalent call
		if not moving(state, now) then -- inferred equivalent call
			state.runStart = now - p
			state.runFrom = state.stepAt
		end

		state.fastAt = now
	end

	state.stepAt = state.at
end

local function touchStarted(p, vector2: Vector2)
	v7[p] = nil
	local v21 = onKickButton(vector2)
	local gameUI2 = gameUI() -- inferred equivalent call

	if not (v21 or gameUI2 and vector2.X <= 0.5 * gameUI2.AbsoluteSize.X) then
		return
	end

	v7[p] = {
		landed = os.clock(),
		from = vector2,
		at = vector2,
		stepAt = vector2,
		turning = false,
		last = vector2,
		turned = Vector2.zero,
		runStart = 0,
		runFrom = vector2,
		fastAt = 0,
		flicked = false,
		stick = not v21
	}

	if v21 and flag and v8 == nil then
		v8 = p
	end
end

local function touchMoved(p, vector2: Vector2) -- 1 equivalent call inferred from this helper
	local v21 = v7[p]

	if not v21 then
		return
	end

	v21.at = vector2

	if v21.stick then
		return
	end

	if v21.turning then
		v21.turned += vector2 - v21.last
		v21.last = vector2
	else
		local magnitude = (vector2 - v21.from).Magnitude

		if screenHeight() * 0.015 <= magnitude then -- inferred equivalent call
			v21.turning = true
			v21.last = vector2
		end
	end
end

local function stickFinger()
	local v21 = stickOwn()

	if v21 ~= nil then
		return v7[v21]
	end

	local v22 = nil

	for k, v23 in v7 do
		if not v23.stick then
			continue
		end

		local userInputState = k.UserInputState

		if not (userInputState ~= Enum.UserInputState.End and userInputState ~= Enum.UserInputState.Cancel and (v22 == nil or v23.landed > v22.landed)) then
			continue
		end

		v22 = v23
	end

	return v22
end

local function stickFlick(now: number)
	local v21 = stickFinger()

	if v21 and moving(v21, now) and not (v21.runStart < v10 - v16) then -- inferred equivalent call
		local v22 = screenHeight() -- inferred equivalent call
		local v23 = v21.at - v21.runFrom
		local v24 = math.abs(v23.X) / math.max(now - v21.runStart, v16) / v22
		local x = math.abs(v23.X)

		if x < v22 * 0.08 or x < math.abs(v23.Y) * 2 or v24 < 1.2 then
			return
		end

		local v25 = math.clamp((v24 - 1.2) / 2.8, 0, 1) * 0.75 + 0.25

		if v14 < v25 then
			v14 = v25

			if v23.X > 0 then
				v25 = -v25
			end

			v3 = v25
		end
	end
end

function KickCurve.begin(flag2: boolean?)
	v3 = 0
	flag = true
	v4 = flag2 == true
	v11 = 0
	v5 = stickCurls()

	if v5 then
		v3 = stickCurl()
	end

	if kickCurve then
		kickCurve:SetEnabled(true)
	end

	zero += total
	total = Vector2.zero
	v8 = nil
	local v21 = -1e999

	for k, v22 in v7 do
		if v22.stick then
			continue
		end

		local userInputState = k.UserInputState

		if not (userInputState ~= Enum.UserInputState.End and userInputState ~= Enum.UserInputState.Cancel and v21 < v22.landed) then
			continue
		end

		v8 = k
		v21 = v22.landed
	end
end

function KickCurve.finish()
	flag = false

	if v5 then
		v3 = stickCurl()
		v8 = nil
		zero += total
		total = Vector2.zero
	else
		local now = os.clock()
		local v21 = os.clock() + 0.3
		v10 = now
		v11 = v21
		v14 = 0
		local v22 = v8
		v8 = nil
		local v23 = v22 and v7[v22]

		if v23 then
			local now2 = os.clock()
			v23.at = positionOf(v22) -- inferred equivalent call
			track(v23, now2, math.max(now2 - v15, v16)) -- inferred equivalent call

			if v22.UserInputState == Enum.UserInputState.End then
				if flicking(v23, now2) then -- inferred equivalent call
					local v24 = screenHeight() -- inferred equivalent call
					local v25 = v23.at.X - v23.runFrom.X
					local v26 = math.abs(v25) / math.max(now2 - v23.runStart, v16) / v24
					local v27 = math.abs(v25)

					if v24 * 0.08 <= v27 and v26 >= 1.2 then
						local v28 = math.clamp((v26 - 1.2) / 2.8, 0, 1) * 0.75 + 0.25

						if v25 > 0 then
							v28 = -v28
						end

						v3 = v28
					end

					v23.flicked = true
					total = Vector2.zero
				else
					zero += total
					total = Vector2.zero
				end
			else
				zero += total
				total = Vector2.zero
			end

			v9 = v23
		else
			zero += total
			total = Vector2.zero
		end
	end
end

function KickCurve.OnStart()
	kickCurve = InputActions.new("KickCurve", { Priority = 140, Sink = true, Enabled = false })
	v6 = {
		kickCurve:Bind("CurveLeft", {
			Bindings = { Enum.KeyCode.Q }
		}),
		kickCurve:Bind("CurveRight", {
			Bindings = { Enum.KeyCode.E }
		}),
		kickCurve:Bind("CurveStick", {
			Bindings = { Enum.KeyCode.ButtonL1 }
		})
	}

	UserInputService.InputChanged:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v13 = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v13 = Vector2.zero
		end
	end)

	UserInputService.TouchStarted:Connect(function(p)
		touchStarted(p, positionOf(p))
	end)
	UserInputService.TouchMoved:Connect(function(p)
		touchMoved(p, positionOf(p)) -- inferred equivalent call
	end)

	if RunService:IsStudio() then
		KickCurve.test = { started = touchStarted, moved = touchMoved }
	end

	RunService:BindToRenderStep("KickCurve", Enum.RenderPriority.Input.Value + 1, function(p: number)
		local now = os.clock()
		v15 = now
		v16 = p
		local v21 = down(v6[1])
		local v22 = down(v6[2])
		local v23 = down(v6[3])
		v4 = v4 and v21

		v12 = v23 and (flag or v12)

		if GameCamera.stickTaken ~= stickTaken2 then
			stickTaken = GameCamera.stickTaken
			GameCamera.stickTaken = stickTaken2
		end

		if flag then
			local v24 = (v21 and not v4 and 1 or 0) - (v22 and 1 or 0)

			if v24 ~= 0 then
				v3 = math.clamp(v3 + v24 * p / Rules.Curve.FullTime, -1, 1)
			end

			if v5 then
				v3 = stickCurl()
			end

			if v12 then
				v3 = padCurl() -- inferred equivalent call
			end
		elseif kickCurve.Instance.Enabled and not (v21 or v22 or v23) then
			kickCurve:SetEnabled(false)
		end

		for _, v24 in v7 do
			track(v24, now, p) -- inferred equivalent call
		end

		if not flag and now <= v11 then
			stickFlick(now)
		end

		local v24 = v9
		v9 = nil

		if v24 and v24.flicked and v24.turned ~= Vector2.zero then
			turn(-v24.turned) -- inferred equivalent call
		end

		local v25

		if flag and v8 ~= nil and not v5 then
			v25 = v7[v8]
		end

		if v25 then
			if flicking(v25, now) then -- inferred equivalent call
				if v25.turned ~= Vector2.zero then
					turn(-v25.turned) -- inferred equivalent call
					total += v25.turned
				end
			elseif total ~= Vector2.zero then
				zero += total
				total = Vector2.zero
			end
		elseif total ~= Vector2.zero then
			zero += total
			total = Vector2.zero
		end

		for k, v26 in v7 do
			v26.turned = Vector2.zero

			if k ~= v8 and lifted(k) then -- inferred equivalent call
				v7[k] = nil
			end
		end

		if zero ~= Vector2.zero then
			local v26

			if zero.Magnitude < 0.5 then
				v26 = zero
			else
				v26 = zero * (1 - math.exp(-p / 0.05))
			end

			turn(v26) -- inferred equivalent call
			zero -= v26
		end
	end)
end

return KickCurve