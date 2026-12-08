local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))
local Pitch = require((Game.ProMode:WaitForChild("Pitch")))

local LocalPlayer = Players.LocalPlayer
local parent = script.Parent.Parent

local RunUp = {
	MIN_SPEED = 9,
	SIDE_MAX = 0.8,
	SET_OFF = 0.15,
	START_MAX = 4,
	STRIKE_LEAD = 0.55,
	STRIKE_NEAR = 3.2,
	MEET = 1.6,
	REACH = 0.9,
	PLAYED = 1.5,
	PAST = 3,
	LOCKED = { "Slide", "DiveJump", "KeeperDive" },
	FACE_NEAR = 4,
	FACE_AT = 40,
	VIEW = "BallView",
	LINE_GAP = 0.5,
	THICK = 1.5,
	HEIGHT = 40,
	PAST_TOUCHLINE = 60,
	WALLED = 1.5,
	OUT = 4,
	STUCK = 0.8,
	KEYS_BACK = 1.5
}

local child = nil
local mannequin = nil
local v = nil
local v2 = nil
local v3 = nil
local v4 = nil
local v5 = {}

local v6 = 0
local v7 = false
local flag = false
local v8 = false
local v9 = false
local v10 = false

local v11 = nil
local v12 = 0
local flag2 = false
local position = nil
local v13 = 0
local v14 = 0

local function flat(vector3: Vector3) -- 10 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function action(childName: string) -- 2 equivalent calls inferred from this helper
	local inputAction = mannequin and mannequin:FindFirstChild(childName)

	if inputAction and inputAction:IsA("InputAction") then
		return inputAction
	end

	return nil
end

local function lock(flag3: boolean) -- 2 equivalent calls inferred from this helper
	if flag3 and #v5 == 0 then
		for _, v15 in RunUp.LOCKED do
			local inputAction = action(v15) -- inferred equivalent call

			if not (inputAction and inputAction.Enabled) then
				continue
			end

			inputAction.Enabled = false
			table.insert(v5, inputAction)
		end
	elseif not flag3 and #v5 > 0 then
		for _, v15 in v5 do
			v15.Enabled = true
		end

		table.clear(v5)
	end
end

local function locked() -- 1 equivalent call inferred from this helper
	return v ~= nil and v.isLocked ~= nil and v.isLocked()
end

local function shootout(): boolean -- 2 equivalent calls inferred from this helper
	return child ~= nil and child:GetAttribute("Phase") == "Shootout"
end

local function taking()
	local runUpTaker = child and child:GetAttribute("RunUpTaker")
	local runUp = child and child:GetAttribute("RunUp")
	local v15 = shootout() -- inferred equivalent call

	if v15 then
		if type(runUp) == "number" and runUp ~= 0 and type(runUpTaker) == "number" and runUpTaker ~= 0 then
			return runUpTaker == LocalPlayer.UserId
		end

		return false
	end

	return v15
end

local function mayPickup(): boolean
	return not taking()
end

local function standingOnGround(character, controllerManager): boolean -- 1 equivalent call inferred from this helper
	local bodyState = character:GetAttribute("BodyState")
	local groundController = controllerManager:FindFirstChild("GroundController")
	return (bodyState == nil or bodyState == "Animated")
		and groundController ~= nil
		and controllerManager.ActiveController == groundController
end

local function stepTaker()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local controllerManager = character and character:FindFirstChildOfClass("ControllerManager")

	if character and characterRoot and characterRoot:IsA("BasePart") and controllerManager and taking() then
		local runUpId = child:GetAttribute("RunUpId")

		if runUpId ~= v6 then
			v6 = type(runUpId) ~= "number" and 0 or runUpId
			v7 = false
			flag = false
			v8 = false
			v9 = false
			v10 = false
		end

		local runUpBall = child:GetAttribute("RunUpBall")
		local runUp = child:GetAttribute("RunUp")

		if typeof(runUpBall) == "Vector3" then
			local part = workspace:FindFirstChild(RunUp.VIEW)

			if part and part:IsA("BasePart") then
				if flat(part.Position - runUpBall).Magnitude <= RunUp.PLAYED then -- inferred equivalent call
					flag = true
				elseif flag then
					v8 = true
				end
			end

			if (characterRoot.Position.X - runUpBall.X) * runUp > RunUp.PAST then
				v8 = true
			end

			if not v8 then
				lock(true)

				if not standingOnGround(character, controllerManager) then -- inferred equivalent call
					return
				end

				local v15 = flat(runUpBall - characterRoot.Position) -- inferred equivalent call
				local magnitude = v15.Magnitude
				local facingDirection

				if magnitude > 0.001 then
					facingDirection = v15 / magnitude
				else
					facingDirection = Vector3.new(runUp, 0, 0)
				end

				local runUpGo = child:GetAttribute("RunUpGo")
				local vector = flat(controllerManager.MovingDirection) -- inferred equivalent call

				if not v7 and not v10 and v and type(v.face) == "function" then
					local runUpFrom = child:GetAttribute("RunUpFrom")

					if
						typeof(runUpFrom) == "Vector3"
						and flat(characterRoot.Position - runUpFrom).Magnitude <= RunUp.FACE_NEAR -- inferred equivalent call
					then
						v10 = true
						v.face(runUpBall + Vector3.new(runUp * RunUp.FACE_AT, 0, 0))
					end
				end

				if not v7 then
					local v16

					if type(runUpGo) == "number" then
						v16 = runUpGo > 0
					else
						v16 = false
					end

					if
						v16
						and (vector.Magnitude >= RunUp.SET_OFF or workspace:GetServerTimeNow() - runUpGo > RunUp.START_MAX)
					then
						v7 = true
					else
						controllerManager.MovingDirection = Vector3.new(0, 0, 0)

						if not locked() then -- inferred equivalent call
							controllerManager.FacingDirection = facingDirection
						end

						return
					end
				end

				if magnitude < RunUp.REACH then
					return
				end

				local v16 = math.max(controllerManager.BaseMoveSpeed, 1)
				local dot = vector:Dot(facingDirection)
				local v17 = vector - facingDirection * dot
				local v18 = RunUp.MIN_SPEED / v16

				if v18 > 1 then
					controllerManager.BaseMoveSpeed = RunUp.MIN_SPEED
					local _MIN_SPEED = RunUp.MIN_SPEED
					v18 = 1
					v17 = Vector3.new(0, 0, 0)
				end

				local v19 = math.max(dot, v18)
				local v20 = math.min(RunUp.SIDE_MAX, (math.sqrt((math.max(1 - v19 * v19, 0)))))

				if v20 < v17.Magnitude then
					v17 = not (v17.Magnitude > 0.0001) and Vector3.new(0, 0, 0) or v17.Unit * v20
				end

				controllerManager.MovingDirection = facingDirection * v19 + v17

				if not v9 and v3 and type(v3.strikeNow) == "function" then
					local v21 = math.max(
						flat(characterRoot.AssemblyLinearVelocity):Dot(facingDirection), -- inferred equivalent call
						RunUp.MIN_SPEED
					)

					if
						(magnitude <= RunUp.STRIKE_NEAR or (magnitude - RunUp.MEET) / v21 <= RunUp.STRIKE_LEAD)
						and v3.strikeNow()
					then
						v9 = true
					end
				end

				return
			end
		end

		lock(false) -- inferred equivalent call
	else
		lock(false) -- inferred equivalent call
	end
end

local function clearWalls() -- 3 equivalent calls inferred from this helper
	if v11 then
		v11:Destroy()
		v11 = nil
	end

	v12 = 0
end

local function walk(vector: Vector3)
	local move = action("Move") -- inferred equivalent call

	if not move then
		return
	end

	local cframe = workspace.CurrentCamera.CFrame
	local v15 = flat(cframe.LookVector) -- inferred equivalent call
	local v16 = flat(cframe.RightVector) -- inferred equivalent call
	local v17 = not (v15.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v15.Unit
	local v18 = not (v16.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v16.Unit
	move:Fire(Vector2.new(vector:Dot(v18), vector:Dot(v17)))
end

local function release() -- 4 equivalent calls inferred from this helper
	if flag2 then
		flag2 = false
		walk(Vector3.new(0, 0, 0))

		if v4 and type(v4.resume) == "function" then
			v4.resume()
		end
	end

	position = nil
end

local function buildWall(keepHalf: number, p)
	local proHalfwayKeepOut = Instance.new("Folder")
	proHalfwayKeepOut.Name = "ProHalfwayKeepOut"
	local proHalfwayKeepOut2 = Instance.new("Part")
	proHalfwayKeepOut2.Name = "ProHalfwayKeepOut"
	proHalfwayKeepOut2.Anchored = true
	proHalfwayKeepOut2.CanCollide = true
	proHalfwayKeepOut2.CanQuery = false
	proHalfwayKeepOut2.CanTouch = false
	proHalfwayKeepOut2.CastShadow = false
	proHalfwayKeepOut2.Transparency = 1
	proHalfwayKeepOut2.Size = Vector3.new(RunUp.THICK, RunUp.HEIGHT, 2 * (p.halfWidth + RunUp.PAST_TOUCHLINE))
	local v15 = Pitch.at(keepHalf * (RunUp.LINE_GAP + RunUp.THICK / 2), 0)
	proHalfwayKeepOut2.CFrame = CFrame.new(v15.X, p.groundY + RunUp.HEIGHT / 2, v15.Z)
	proHalfwayKeepOut2.CollisionGroup = "PlayerBlocker"
	proHalfwayKeepOut2.Parent = proHalfwayKeepOut
	proHalfwayKeepOut.Parent = workspace
	v11 = proHalfwayKeepOut
	v12 = keepHalf
end

local function stepHalf()
	local v15 = Pitch.get()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local keepHalf = child and child:GetAttribute("KeepHalf")

	if
		v15
		and character
		and characterRoot
		and characterRoot:IsA("BasePart")
		and shootout() -- inferred equivalent call
		and type(keepHalf) == "number"
		and keepHalf ~= 0
	then
		local team = character:GetAttribute("Team")
		local v16 = team == "Blue" or team == "Red"
		local v17

		if character:GetAttribute("Role") == "Goalkeeper" then
			v17 = v16 and ProMode.ownSide(team) == keepHalf
		else
			v17 = false
		end

		if v16 and not (v17 or taking()) then
			if v11 and (v12 ~= keepHalf or v11.Parent == nil) then
				clearWalls() -- inferred equivalent call
			end

			local local_, v18 = Pitch.local_(characterRoot.Position)
			local v19 = local_ * keepHalf

			if v11 then
				if v19 < RunUp.LINE_GAP then
					release() -- inferred equivalent call
					return
				end

				clearWalls() -- inferred equivalent call
			end

			if v19 <= -RunUp.WALLED then
				buildWall(keepHalf, v15)
				release() -- inferred equivalent call
				return
			else
				local now = os.clock()

				if now < v14 then
					return
				end

				local v20 = character:GetAttribute("BodyState") == nil
					or character:GetAttribute("BodyState") == "Animated"
				local v21, v22, v23

				if position and v20 and not (flat(characterRoot.Position - position).Magnitude >= 1) then -- inferred equivalent call
					if now - v13 > RunUp.STUCK then
						release() -- inferred equivalent call
						v14 = now + RunUp.KEYS_BACK
					else
						flag2 = true
						v21 = v15.halfWidth - 3
						v22 = Pitch.at(-keepHalf * RunUp.OUT, (math.clamp(v18, -v21, v21))) - characterRoot.Position
						v23 = flat(v22) -- inferred equivalent call
						walk(not (v20 and v23.Magnitude > 0.1) and Vector3.new(0, 0, 0) or v23.Unit)
					end

					return
				end

				position = characterRoot.Position
				v13 = now

				flag2 = true
				v21 = v15.halfWidth - 3
				v22 = Pitch.at(-keepHalf * RunUp.OUT, (math.clamp(v18, -v21, v21))) - characterRoot.Position
				v23 = flat(v22) -- inferred equivalent call
				walk(not (v20 and v23.Magnitude > 0.1) and Vector3.new(0, 0, 0) or v23.Unit)
				return
			end
		end
	end

	release() -- inferred equivalent call
	clearWalls() -- inferred equivalent call
end

local function guarded(p: string, callback) -- 2 equivalent calls inferred from this helper
	local v15 = false
	return function()
		local success, result = xpcall(callback, debug.traceback)

		if not (success or v15) then
			v15 = true
			warn("[Pro] " .. p .. ": " .. tostring(result))
		end
	end
end

local function module(childName: string)
	local moduleScript = parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success then result else nil
end

function RunUp.start()
	child = ReplicatedStorage:WaitForChild(ProMode.STATE)
	local gameCamera = parent:FindFirstChild("GameCamera")
	local result

	if gameCamera and gameCamera:IsA("ModuleScript") then
		local success
		success, result = pcall(require, gameCamera)

		if not success then
			result = nil
		end
	end

	v = result
	local dribbleClient = parent:FindFirstChild("DribbleClient")
	local result2

	if dribbleClient and dribbleClient:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, dribbleClient)

		if not success then
			result2 = nil
		end
	end

	v2 = result2
	local kickClient = parent:FindFirstChild("KickClient")
	local result3

	if kickClient and kickClient:IsA("ModuleScript") then
		local success
		success, result3 = pcall(require, kickClient)

		if not success then
			result3 = nil
		end
	end

	v3 = result3
	local heldMove = parent:FindFirstChild("HeldMove")
	local result4

	if heldMove and heldMove:IsA("ModuleScript") then
		local success
		success, result4 = pcall(require, heldMove)

		if not success then
			result4 = nil
		end
	end

	v4 = result4

	if v2 then
		v2.mayPickup = mayPickup
	end

	local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")
	task.spawn(function()
		mannequin = playerScripts:WaitForChild("Mannequin", 60)
	end)
	RunService:BindToRenderStep("ProRunUpHalf", Enum.RenderPriority.Input.Value, guarded("RunUp", stepHalf)) -- inferred equivalent call
	RunService:BindToRenderStep("ProRunUp", Enum.RenderPriority.Input.Value + 2, guarded("RunUp", stepTaker)) -- inferred equivalent call
end

return RunUp