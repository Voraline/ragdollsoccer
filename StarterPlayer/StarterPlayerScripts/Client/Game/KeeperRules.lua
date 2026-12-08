local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local KeeperRules = require((Game:WaitForChild("KeeperRules")))
local Placement = require((Game:WaitForChild("Placement")))
local Net = require(Shared:WaitForChild("Net"))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))

local LocalPlayer = Players.LocalPlayer

local KeeperRules2 = {
	BRAKE = 110,
	PULL = 8,
	PULL_RATE = 4,
	DIVE_REACH = 10,
	FREE_MAX = 15
}

local v = nil
local v2 = nil
local v3 = nil
local v4 = 0
local v5 = 0
local flag = false
local flag2 = false

local function outSpeed(p: number, flag3: boolean) -- 1 equivalent call inferred from this helper
	if p >= 0 then
		return (math.sqrt(2 * KeeperRules2.BRAKE * p))
	end

	if flag3 then
		return -math.min(KeeperRules2.PULL, KeeperRules2.PULL_RATE * -p)
	end

	return 0
end

local function hold(vector: Vector3, p: number, vector3: Vector3, p2: number, flag3: boolean) -- 4 equivalent calls inferred from this helper
	local v6 = outSpeed(p, flag3) / p2 -- inferred equivalent call

	local dot = vector:Dot(vector3)

	if v6 < dot then
		return vector - vector3 * (dot - v6)
	end

	return vector
end

local function limitMove(instance, vector: Vector3, flag3: boolean?)
	if v ~= "In" and v ~= "Back" or instance ~= v3 or not v2 or flag3 and not KeeperRules.STAY_IN_BOX then
		return vector
	end

	local root = instance:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		return vector
	end

	local inside, v6, v7, v8 = KeeperRules.inside(v2, root.Position)

	if flag3 then
		if inside < KeeperRules2.DIVE_REACH and vector:Dot(v6) > 0 then
			vector -= v6 * vector:Dot(v6)
		end

		if v7 < KeeperRules2.DIVE_REACH and vector:Dot(v8) > 0 then
			vector -= v8 * vector:Dot(v8)
		end

		if vector.Magnitude >= 0.2 then
			return vector.Unit
		end

		return Vector3.new(0, 0, 0)
	else
		local controllerManager = instance:FindFirstChildOfClass("ControllerManager")
		local v9 = math.max(not controllerManager and 1 or controllerManager.BaseMoveSpeed, 1)
		local v10

		if v == "In" then
			v10 = GameCamera.isLocked()
		else
			v10 = false
		end

		vector = hold(vector, inside, v6, v9, v10) -- inferred equivalent call
		return hold(vector, v7, v8, v9, v10) -- inferred equivalent call
	end
end

local function holding() -- 1 equivalent call inferred from this helper
	return MannequinClient.keeperBusy ~= nil and MannequinClient.keeperBusy()
end

local function keeperHere(p): boolean
	return KeeperRules.inBox(p, KeeperRules.BOX_SLACK) ~= false
end

local function step()
	local character = LocalPlayer.Character
	local v6

	if character and KeeperRules.inGoal(character) then
		v6 = KeeperRules.area(character:GetAttribute("Team"))
	end

	local characterRoot = character and character:FindFirstChild("Root")
	local controllerManager = character and character:FindFirstChildOfClass("ControllerManager")

	if character and v6 and characterRoot and characterRoot:IsA("BasePart") and controllerManager then
		v2 = v6
		local position = characterRoot.Position
		local inside, v7, v8, v9 = KeeperRules.inside(v6, position)
		local v10

		if inside >= 0 then
			v10 = v8 >= 0
		else
			v10 = false
		end

		if KeeperRules.STAY_IN_BOX then
			if character ~= v3 or v6.side ~= v4 or v == nil then
				local side = v6.side
				v3 = character
				v4 = side
				v = v10 and "In" or "Back"
			end

			if flag2 then
				flag2 = false
				v = v10 and "In" or "Free"
				v5 = os.clock() + KeeperRules2.FREE_MAX
				flag = false
			end

			if v10 then
				v = "In"
			elseif v == "Free" then
				if KeeperRules.atFeet(character) then
					flag = true
				elseif flag then
					v = "Back"
				else
					local now = os.clock()

					if v5 < now then
						v = "Back"
					end
				end
			end

			if v == "Free" then
				return
			end
		else
			local side = v6.side
			v3 = character
			v4 = side
			flag2 = false
			v = holding() and "In" or nil -- inferred equivalent call

			if not v then
				return
			end
		end

		local animator = MannequinClient.getAnimator(character)
		local body = animator and animator.body
		local bodyState = character:GetAttribute("BodyState")
		local groundController = controllerManager:FindFirstChild("GroundController")

		if
			bodyState ~= nil and bodyState ~= "Animated"
			or body and body.active
			or not groundController
			or controllerManager.ActiveController ~= groundController
		then
			return
		end

		local v11 = v == "In"
		local v12 = math.max(controllerManager.BaseMoveSpeed, 1)
		local movingDirection = hold(hold(controllerManager.MovingDirection, inside, v7, v12, v11), v8, v9, v12, v11) -- inferred equivalent call

		if movingDirection.Magnitude > 1 then
			movingDirection = movingDirection.Unit
		end

		controllerManager.MovingDirection = movingDirection

		if v ~= "In" then
			return
		end

		local assemblyLinearVelocity = characterRoot.AssemblyLinearVelocity
		local vector3 = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z)
		local v13 = (not (inside >= 0) and 0 or math.sqrt(2 * KeeperRules2.BRAKE * inside)) / 1

		local dot = vector3:Dot(v7)
		local vector

		if v13 < dot then
			vector = vector3 - v7 * (dot - v13)
		else
			vector = vector3
		end

		local v14 = (not (v8 >= 0) and 0 or math.sqrt(2 * KeeperRules2.BRAKE * v8)) / 1

		local dot2 = vector:Dot(v9)

		if v14 < dot2 then
			vector -= v9 * (dot2 - v14)
		end

		if vector ~= vector3 then
			characterRoot.AssemblyLinearVelocity = Vector3.new(vector.X, assemblyLinearVelocity.Y, vector.Z)

			controllerManager.ActiveController = nil
			controllerManager.ActiveController = groundController
		end
	else
		v = nil
		v2 = nil
		v3 = nil
		flag2 = false
	end
end

function KeeperRules2.OnStart()
	MannequinClient.limitMove = limitMove
	MannequinClient.keeperHere = keeperHere
	Net:RemoteEvent(Placement.REMOTE).OnClientEvent:Connect(function(p)
		if p == LocalPlayer.Character then
			flag2 = true
		end
	end)
	local v6 = false
	RunService:BindToRenderStep("KeeperBox", Enum.RenderPriority.Input.Value + 5, function()
		local success, result = xpcall(step, debug.traceback)

		if not (success or v6) then
			v6 = true
			warn("[KeeperRules] " .. tostring(result))
		end
	end)
end

return KeeperRules2