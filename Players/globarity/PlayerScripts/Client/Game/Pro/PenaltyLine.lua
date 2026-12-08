local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))
local Pitch = require((Game.ProMode:WaitForChild("Pitch")))

local LocalPlayer = Players.LocalPlayer

local PenaltyLine = {
	LINE_STAND = 1.2,
	BAND = 0.6,
	BACK = 3,
	POST = 2,
	MOVED = 4,
	LOCKED = { "KeeperDive", "Slide" },
	VIEW = "BallView"
}

local child = nil
local mannequin = nil
local v = nil
local v2 = {}
local flag = false
local flag2 = false
local v3 = nil

local function flat(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function action(childName: string) -- 1 equivalent call inferred from this helper
	local inputAction = mannequin and mannequin:FindFirstChild(childName)

	if inputAction and inputAction:IsA("InputAction") then
		return inputAction
	end

	return nil
end

local function lock(flag3: boolean) -- 1 equivalent call inferred from this helper
	if flag3 and #v2 == 0 then
		for _, v4 in PenaltyLine.LOCKED do
			local inputAction = action(v4) -- inferred equivalent call

			if not (inputAction and inputAction.Enabled) then
				continue
			end

			inputAction.Enabled = false
			table.insert(v2, inputAction)
		end
	elseif not flag3 and #v2 > 0 then
		for _, v4 in v2 do
			v4.Enabled = true
		end

		table.clear(v2)
	end
end

local function locked() -- 1 equivalent call inferred from this helper
	return v ~= nil and v.isLocked ~= nil and v.isLocked()
end

local function holding(character)
	local lineKeep = child:GetAttribute("LineKeep")
	local lineAt = child:GetAttribute("LineAt")

	if type(lineKeep) == "number" and lineKeep ~= 0 and typeof(lineAt) == "Vector3" then
		local team = character:GetAttribute("Team")

		if
			character:GetAttribute("Role") ~= "Goalkeeper"
			or team ~= "Blue" and team ~= "Red"
			or ProMode.ownSide(team) ~= lineKeep
		then
			return nil, nil
		end

		local part = workspace:FindFirstChild(PenaltyLine.VIEW)

		if part and part:IsA("BasePart") then
			if flat(part.Position - lineAt).Magnitude <= PenaltyLine.MOVED then -- inferred equivalent call
				flag = true
			elseif flag then
				flag2 = true
			end
		end

		if flag2 then
			return nil, nil
		end

		return lineKeep, lineAt
	end

	flag = false
	flag2 = false
	return nil, nil
end

local function stepMove()
	v3 = nil
	local v4 = Pitch.get()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local controllerManager = character and character:FindFirstChildOfClass("ControllerManager")

	if v4 and character and characterRoot and characterRoot:IsA("BasePart") and controllerManager then
		local side, spot = holding(character)
		local goal

		if side then
			goal = v4.goals[side]
		end

		if side and spot and goal then
			v3 = { side = side, spot = spot, goal = goal }
			lock(true)

			local bodyState = character:GetAttribute("BodyState")
			local groundController = controllerManager:FindFirstChild("GroundController")

			if
				bodyState ~= nil and bodyState ~= "Animated"
				or not groundController
				or controllerManager.ActiveController ~= groundController
			then
				return
			end

			local position = characterRoot.Position
			local v5 = (goal.lineX - position.X) * side
			local v6 = position.Z - goal.z
			local v7 = math.max(goal.halfWidth - PenaltyLine.POST, 0)

			local z = controllerManager.MovingDirection.Z
			local v8 = math.abs(v6)
			local v9

			if v7 + 0.5 < v8 then
				v9 = -math.sign(v6) * math.clamp((math.abs(v6) - v7) / PenaltyLine.BACK, 0.25, 1)
			else
				v9 = v7 <= v6 and z > 0 and 0 or v6 <= -v7 and z < 0 and 0 or z
			end

			local v10 = v5 - PenaltyLine.LINE_STAND

			local movingDirection = Vector3.new(
				not (math.abs(v10) > PenaltyLine.BAND) and 0 or side * math.sign(v10) * math.clamp(math.abs(v10) / PenaltyLine.BACK, 0.25, 1),
				0,
				v9
			)

			if movingDirection.Magnitude > 1 then
				movingDirection = movingDirection.Unit
			end

			controllerManager.MovingDirection = movingDirection
			return
		end
	end

	lock(false) -- inferred equivalent call
end

local function stepFace()
	local v4 = v3
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local controllerManager = character and character:FindFirstChildOfClass("ControllerManager")

	if not (v4 and character and characterRoot and characterRoot:IsA("BasePart") and controllerManager) then
		return
	end

	local bodyState = character:GetAttribute("BodyState")
	local groundController = controllerManager:FindFirstChild("GroundController")

	if
		bodyState ~= nil and bodyState ~= "Animated"
		or not groundController
		or controllerManager.ActiveController ~= groundController
	then
		return
	end

	if not locked() then -- inferred equivalent call
		local v5 = flat(v4.spot - characterRoot.Position) -- inferred equivalent call

		if v5.Magnitude > 0.001 then
			controllerManager.FacingDirection = v5.Unit
		end
	end

	local v5 = (v4.goal.lineX - characterRoot.Position.X) * v4.side - PenaltyLine.LINE_STAND
	local assemblyLinearVelocity = characterRoot.AssemblyLinearVelocity
	local v6 = -v4.side * assemblyLinearVelocity.X

	if PenaltyLine.BAND < v5 and v6 > 0 or v5 < -PenaltyLine.BAND and v6 < 0 then
		characterRoot.AssemblyLinearVelocity = Vector3.new(0, assemblyLinearVelocity.Y, assemblyLinearVelocity.Z)

		controllerManager.ActiveController = nil
		controllerManager.ActiveController = groundController
	end
end

local function guarded(p: string, callback) -- 2 equivalent calls inferred from this helper
	local v4 = false
	return function()
		local success, result = xpcall(callback, debug.traceback)

		if not (success or v4) then
			v4 = true
			warn("[Pro] " .. p .. ": " .. tostring(result))
		end
	end
end

function PenaltyLine.start()
	child = ReplicatedStorage:WaitForChild(ProMode.STATE)
	local gameCamera = script.Parent.Parent:FindFirstChild("GameCamera")

	if gameCamera and gameCamera:IsA("ModuleScript") then
		local module = require(gameCamera)
		v = module
	end

	local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")
	task.spawn(function()
		mannequin = playerScripts:WaitForChild("Mannequin", 60)
	end)
	RunService:BindToRenderStep("ProPenaltyLine", Enum.RenderPriority.Input.Value + 3, guarded("PenaltyLine", stepMove)) -- inferred equivalent call
	RunService:BindToRenderStep(
		"ProPenaltyLineFace",
		Enum.RenderPriority.Input.Value + 6,
		guarded("PenaltyLine", stepFace) -- inferred equivalent call
	)
end

return PenaltyLine