local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))

local PadStick = {}
PadStick.fake = nil
PadStick.DEAD = 0.15
PadStick.JOG_FULL = 0.78
PadStick.WALK_LEAST = 0.15
PadStick.SPRINT_AT = 0.92
PadStick.SPRINT_SLACK = 0.06
local v = Enum.UserInputType.Gamepad1
local v2 = Vector2.zero
local v3 = false
local v4 = nil
local v5 = nil
local v6 = nil
local v7 = false

local function readPad()
	local fake = PadStick.fake

	if fake then
		return fake
	end

	if not UserInputService.GamepadEnabled then
		return Vector2.zero
	end

	local success, gamepadState = pcall(UserInputService.GetGamepadState, UserInputService, v)

	if not success or type(gamepadState) ~= "table" then
		return Vector2.zero
	end

	for _, v8 in gamepadState do
		if v8.KeyCode == Enum.KeyCode.Thumbstick1 then
			local position = v8.Position
			return Vector2.new(position.X, position.Y)
		end
	end

	return Vector2.zero
end

function PadStick.stick()
	return v2
end

function PadStick.sprinting()
	return v7
end

function PadStick.share(p: number)
	if p <= 0.15 then
		return 0
	end

	return math.clamp((p - 0.15) / 0.63, 0, 1) * 0.85 + 0.15
end

function PadStick.shape(vector2: Vector2)
	local magnitude = v2.Magnitude

	if magnitude > 0.15 and vector2.Magnitude > 0.001 then
		return vector2.Unit * PadStick.share(magnitude)
	end

	if magnitude > 0 and vector2.Magnitude < 0.3 then
		vector2 = Vector2.zero
	end

	return vector2
end

local function findAction(childName: string, childName2: string)
	local child = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild(childName, 30)
	local inputAction

	if child then
		inputAction = child:WaitForChild(childName2, 30)
	end

	if inputAction and inputAction:IsA("InputAction") then
		return inputAction
	end

	warn(`[PadStick] no {childName}.{childName2}: the gamepad's stick doesn't sprint`)
	return nil
end

local function isPad(p): boolean -- 2 equivalent calls inferred from this helper
	return p.Name:match("^Gamepad%d") ~= nil
end

function PadStick.OnStart()
	MannequinClient.shapeMove = PadStick.shape
	local lastInputType = UserInputService:GetLastInputType()

	if isPad(lastInputType) then -- inferred equivalent call
		v = lastInputType
	end

	UserInputService.LastInputTypeChanged:Connect(function(p)
		if isPad(p) then -- inferred equivalent call
			v = p
		end
	end)
	task.spawn(function()
		v4 = findAction("Mannequin", "Move")
		local action = findAction("Mannequin", "Sprint")

		if action then
			local padSprint = Instance.new("InputBinding")
			padSprint.Name = "PadSprint"
			padSprint.Type = Enum.InputBindingType.Scriptable
			padSprint.Parent = action
			v5 = action
			v6 = padSprint
		end
	end)

	RunService:BindToRenderStep("PadStick", Enum.RenderPriority.Input.Value, function()
		v2 = readPad()
		local magnitude = v2.Magnitude
		local state = v4 and v4:GetState()
		local v8 = typeof(state) == "Vector2"
			and state.Magnitude >= 0.5
			and (magnitude >= 0.92 or v3 and magnitude >= 0.8600000000000001)

		v3 = v8
		local v9 = v5
		local v10 = v6

		if not (v9 and v10) then
			return
		end

		if v8 == v7 then
			if not v7 or not v9.Enabled or v9:GetState() == true then
				return
			end

			local parent = v9.Parent

			if parent and parent:IsA("InputContext") and not parent.Enabled then
				return
			end

			v10:Fire(false)
			v10:Fire(true)
		else
			v7 = v8
			v10:Fire(v8)
		end
	end)
end

return PadStick