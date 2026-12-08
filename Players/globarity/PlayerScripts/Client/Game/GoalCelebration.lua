local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local GoalCelebration = require((Game:WaitForChild("GoalCelebration")))
local InstantReplay = require((Game:WaitForChild("InstantReplay")))
local Placement = require((Game:WaitForChild("Placement")))
local Emotes = require((Game:WaitForChild("Emotes")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))

local LocalPlayer = Players.LocalPlayer

local GoalCelebration2 = {
	PAN_AFTER = 0.45,
	PAN = 1.5,
	LOOK_SHARE = 0.65,
	LIFT = 7,
	BACK = 1.2,
	BODY = 8.4,
	FILL = { 0.2, 0.2 },
	HEIGHT = 12,
	AIM_UP = 0.3,
	SIDE = 0.5235987755982988,
	ORBIT = 0,
	MAX_OFF = 1.0471975511965976,
	NEAR = 6,
	["SPOT_MINE"] = Vector2.new(0.36, 0.5),
	SPOT = Vector2.new(0.44, 0.5),
	FOLLOW = 0.4,
	KEEP_IN = 0.24434609527920614,
	TRACK = 0.06,
	AIM_LEAD = 0.5,
	TRAIL = 0.5,
	KEEP_OFF = 14,
	CLEAR = 1,
	MIN_DIST = 10,
	MAX_DIST = 45,
	WAIT_PLAN = 0.6,
	PLAY_AFTER_BUY = 0.6,
	STILL = 2.5,
	STOP_WAIT = 1.2,
	DEBUG = false
}

local function now() -- 8 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function say(p: string) -- 10 equivalent calls inferred from this helper
	if GoalCelebration2.DEBUG or workspace:GetAttribute("GoalCelebrationDebug") == true then
		print(string.format("[GoalCelebration] %s (%.2f)", p, now()))
	end
end

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function child(childName: string, childName2: string)
	local child2 = script.Parent:FindFirstChild(childName)
	local moduleScript = child2 and child2:FindFirstChild(childName2)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function flat(vector3: Vector3) -- 13 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function smooth(value: number) -- 5 equivalent calls inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v * v * (3 - v * 2)
end

local function damp(aim: Vector3, vector3: Vector3, aimVel: Vector3, follow: number, p: number) -- 1 equivalent call inferred from this helper
	local v = 2 / math.max(follow, 0.001)
	local v2 = v * p
	local v3 = 1 / (v2 + 1 + v2 * 0.48 * v2 + v2 * 0.235 * v2 * v2)
	local v4 = aim - vector3
	local v5 = (aimVel + v4 * v) * p
	return vector3 + (v4 + v5) * v3, (aimVel - v5 * v) * v3
end

local function smoother(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v * v * v * (v * (v * 6 - 15) + 10)
end

local function v(): boolean
	return false
end

local function inMatch(): boolean -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil
		and character:GetAttribute("Team") ~= nil
		and LocalPlayer:GetAttribute("InTutorial") ~= true
		and not v()
end

local function bodyPoint(character)
	local v2

	if character:GetAttribute("BodyState") == "Animated" then
		v2 = character
	else
		v2 = workspace:FindFirstChild(character.Name .. " (drawn)") or character
	end

	local pelvis = v2:FindFirstChild("Pelvis")

	if pelvis and pelvis:IsA("BasePart") then
		return pelvis.Position
	end

	local root = character:FindFirstChild("Root")
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function ballPoint()
	local ballView = workspace:FindFirstChild("BallView")

	if ballView and ballView:IsA("BasePart") then
		return ballView.Position
	end

	for _, part in CollectionService:GetTagged("SoccerBall") do
		if part:IsA("BasePart") then
			return part.Position
		end
	end

	return nil
end

local v2 = nil
local count = 0
local v3 = nil
local v4 = nil
local v5 = nil
local v6 = nil
local v7 = "KickoffHold"

local function rotate(vector3: Vector3, p: number) -- 4 equivalent calls inferred from this helper
	return CFrame.Angles(0, p, 0):VectorToWorldSpace(vector3)
end

local function signedAngle(vector3: Vector3, vector3_2: Vector3) -- 4 equivalent calls inferred from this helper
	return (math.atan2(
		vector3.Z * vector3_2.X - vector3.X * vector3_2.Z,
		vector3.X * vector3_2.X + vector3.Z * vector3_2.Z
	))
end

local function refreshRays(p)
	local filterDescendantsInstances = {}

	for _, v8 in CollectionService:GetTagged("MannequinCharacter") do
		table.insert(filterDescendantsInstances, v8)
		local child2 = workspace:FindFirstChild(v8.Name .. " (drawn)")

		if child2 then
			table.insert(filterDescendantsInstances, child2)
		end
	end

	local ballView = workspace:FindFirstChild("BallView")

	if ballView then
		table.insert(filterDescendantsInstances, ballView)
	end

	for _, v8 in CollectionService:GetTagged("SoccerBall") do
		table.insert(filterDescendantsInstances, v8)
	end

	p.rays.FilterDescendantsInstances = filterDescendantsInstances
	p.raysAt = os.clock()
end

local function clearOf(state, aim: Vector3, vector3: Vector3)
	local v8 = vector3 - aim

	if v8.Magnitude < 0.1 then
		return vector3
	end

	local raycastResult = workspace:Raycast(aim, v8, state.rays)
	local count2 = 0

	while
		raycastResult
		and count2 < 6
		and (raycastResult.Instance.Transparency >= 0.95 or not raycastResult.Instance.CanCollide)
	do
		state.rays:AddToFilter(raycastResult.Instance)
		count2 += 1
		raycastResult = workspace:Raycast(aim, v8, state.rays)
	end

	if not raycastResult then
		return vector3
	end

	local v9 = math.max((raycastResult.Position - aim).Magnitude - GoalCelebration2.CLEAR, 1.5)
	return aim + v8.Unit * v9
end

local function framed(vector3: Vector3, vector3_2: Vector3, vector2: Vector2)
	local currentCamera = workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local v8 = viewportSize.X / math.max(viewportSize.Y, 1)
	local v9 = math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local v10 = v9 * v8
	local v11 = math.atan((0.5 - vector2.X) * 2 * v10)
	local v12 = math.atan((vector2.Y - 0.5) * 2 * v9)
	return CFrame.lookAt(vector3, vector3_2) * CFrame.Angles(0, -v11, 0) * CFrame.Angles(v12, 0, 0)
end

local fn

local function step(state, cframe: CFrame, p: number)
	if state.ended then
		return nil
	end

	local now2 = os.clock()

	if now2 < state.t0 then
		return nil
	end

	if not inMatch() then -- inferred equivalent call
		fn(state)
		return nil
	end

	if state.cut <= now2 and not state.backFrom then
		if v5 and v5.playing and v5.playing() then
			fn(state)
			return nil
		end

		state.backFrom = now2
		say("no replay: back to the game's view") -- inferred equivalent call
	end

	local character = state.scorer.Character
	local v8

	if character and state.scorer.Parent then
		v8 = bodyPoint(character)
	end

	if not (v8 or state.aim) then
		fn(state)
		return nil
	end

	if not (v8 or state.backFrom) then
		state.backFrom = now2
	end

	if v8 then
		local track2 = v8 + Vector3.new(0, GoalCelebration2.AIM_UP, 0)
		local track = state.track

		if track then
			track2 = track:Lerp(track2, 1 - math.exp(-p / GoalCelebration2.TRACK))
		end

		state.track = track2

		if track and p > 0 then
			state.vel = state.vel:Lerp((track2 - track) / p, 1 - math.exp(-p / 0.15))
		end

		local aim2 = track2 + flat(state.vel) * (GoalCelebration2.FOLLOW * GoalCelebration2.AIM_LEAD) -- inferred equivalent call
		local aim = state.aim

		if aim then
			local aim3, aimVel = damp(aim, aim2, state.aimVel, GoalCelebration2.FOLLOW, p) -- inferred equivalent call
			state.aim = aim3
			state.aimVel = aimVel
		else
			state.aim = aim2
		end
	end

	local aim = state.aim

	if now2 - state.groundAt > 0.25 then
		state.ground = Placement.groundY(aim)
		state.groundAt = now2
	end

	if now2 - state.raysAt > 0.5 then
		refreshRays(state)
	end

	local v9 = math.max(state.close - state.t0, 1)
	local v10 = math.clamp((now2 - state.t0) / v9, 0, 1)
	local v11 = math.tan(math.rad(workspace.CurrentCamera.FieldOfView) / 2)
	local v12 = GoalCelebration2.FILL[1] + (GoalCelebration2.FILL[2] - GoalCelebration2.FILL[1]) * smooth(v10) -- inferred equivalent call
	local v13 = math.clamp(
		GoalCelebration2.BODY / (v12 * 2 * v11),
		GoalCelebration2.MIN_DIST,
		GoalCelebration2.MAX_DIST
	)

	local track = state.track
	local v14

	if track then
		v14 = track + flat(state.vel) * GoalCelebration2.TRACK -- inferred equivalent call
	else
		v14 = aim
	end

	local vector3 = Vector3.new(v14.X, state.ground, v14.Z)
	local vector3_2 = Vector3.new(0, GoalCelebration2.HEIGHT, 0)
	local KEEP_OFF = GoalCelebration2.KEEP_OFF
	local vector = flat(state.vel) -- inferred equivalent call
	local v15 = math.min(p, 0.1)
	local pos = state.pos

	local v16 = rotate(state.base, state.turn * (GoalCelebration2.SIDE - GoalCelebration2.ORBIT * (now2 - state.t0))) -- inferred equivalent call
	local pos2

	if pos then
		local v17 = vector3 + v16 * v13 + vector3_2 + vector * GoalCelebration2.TRAIL
		local camVel = state.camVel
		local v18 = 2 / math.max(GoalCelebration2.TRAIL, 0.001)
		local v19 = v18 * v15
		local v20 = 1 / (v19 + 1 + v19 * 0.48 * v19 + v19 * 0.235 * v19 * v19)
		local v21 = pos - v17
		local v22 = (camVel + v21 * v18) * v15
		pos2 = v17 + (v21 + v22) * v20
		state.camVel = (camVel - v22 * v18) * v20

		local v23 = flat(pos2 - vector3) -- inferred equivalent call

		if v23.Magnitude < KEEP_OFF then
			if v23.Magnitude > 0.1 then
				v16 = v23.Unit
			end

			pos2 = Vector3.new(vector3.X, pos2.Y, vector3.Z) + v16 * KEEP_OFF
			local v24 = math.max(vector:Dot(v16), 0) - state.camVel:Dot(v16)

			if v24 > 0 then
				state.camVel += v16 * v24
			end
		end
	else
		local characterRoot = character and character:FindFirstChild("Root")

		if characterRoot and characterRoot:IsA("BasePart") then
			state.vel = flat(characterRoot.AssemblyLinearVelocity) -- inferred equivalent call
			vector = state.vel
		end

		pos2 = vector3 + v16 * v13 + vector3_2
		state.camVel = vector
	end

	if pos2.Y < state.ground + 1 then
		pos2 = Vector3.new(pos2.X, state.ground + 1, pos2.Z)
	end

	state.pos = pos2

	local pull = (pos2 - clearOf(state, aim, pos2)).Magnitude

	if not (state.pull <= pull) then
		pull = state.pull + (pull - state.pull) * (1 - math.exp(-v15 / 0.3))
	end

	state.pull = pull
	local v17 = aim - pos2

	if state.pull > 0.01 and v17.Magnitude > 0.1 then
		pos2 += v17.Unit * math.min(state.pull, (math.max(v17.Magnitude - 1, 0)))
	end

	local track2 = state.track
	local v18

	if track2 then
		local v19 = aim - pos2
		local v20 = track2 - pos2

		if v19.Magnitude > 0.1 and v20.Magnitude > 0.1 then
			local v21 = math.acos((math.clamp(v19.Unit:Dot(v20.Unit), -1, 1)))

			if GoalCelebration2.KEEP_IN < v21 then
				v18 = pos2 + v19.Unit:Lerp(v20.Unit, 1 - GoalCelebration2.KEEP_IN / v21).Unit * v20.Magnitude
			else
				v18 = aim
			end
		else
			v18 = aim
		end
	else
		v18 = aim
	end

	local v19

	if state.mine then
		v19 = GoalCelebration2.SPOT_MINE
	else
		v19 = GoalCelebration2.SPOT
	end

	local v20 = framed(pos2, v18, v19)

	local v21 = (now2 - state.t0) / GoalCelebration2.PAN

	if v21 < 1 then
		local v22 = smoother(v21) -- inferred equivalent call
		local v23 = smooth(v21 / GoalCelebration2.LOOK_SHARE) -- inferred equivalent call
		local v24 = smooth(v21 * 1.6) -- inferred equivalent call
		local position = cframe.Position
		local v25 = flat(position - vector3) -- inferred equivalent call
		local v26 = flat(v20.Position - vector3) -- inferred equivalent call
		local magnitude = v25.Magnitude
		local magnitude2 = v26.Magnitude
		local swingTurn2 = not (magnitude > 0.5 and magnitude2 > 0.5) and 0 or signedAngle(v25, v26) -- inferred equivalent call
		local swingTurn = state.swingTurn

		if swingTurn then
			swingTurn2 = swingTurn + ((swingTurn2 - swingTurn + 3.141592653589793) % 6.283185307179586 - 3.141592653589793)
		end

		state.swingTurn = swingTurn2
		local v27

		if magnitude > 0.5 then
			v27 = rotate(v25.Unit, swingTurn2 * v22) -- inferred equivalent call
		else
			v27 = not (magnitude2 > 0.5) and Vector3.new(1, 0, 0) or v26.Unit
		end

		local v28 = position.Y + (v20.Position.Y - position.Y) * v22 + GoalCelebration2.LIFT * 4 * v22 * (1 - v22) * math.clamp((v20.Position - position).Magnitude / 60, 0, 1)
		local v29 = Vector3.new(vector3.X, v28, vector3.Z) + v27 * (magnitude + (magnitude2 - magnitude) * v24)
		v20 = framed(
			v20.Position + (v29 - v20.Position) * (1 - smooth((v21 - 0.55) / 0.45)), -- inferred equivalent call
			(position + cframe.LookVector * (aim - position).Magnitude):Lerp(v18, v23),
			Vector2.new(0.5, 0.5):Lerp(v19, v23)
		)
	end

	local backFrom = state.backFrom

	if not backFrom then
		return v20
	end

	local v22 = smooth((now2 - backFrom) / GoalCelebration2.BACK) -- inferred equivalent call

	if v22 >= 1 then
		fn(state)
		return nil
	end

	local position = v20.Position
	local position2 = cframe.Position
	local v23 = flat(position - vector3) -- inferred equivalent call
	local v24 = flat(position2 - vector3) -- inferred equivalent call
	local magnitude = v23.Magnitude
	local magnitude2 = v24.Magnitude
	local v25 = position:Lerp(position2, v22)

	if magnitude > 0.5 and magnitude2 > 0.5 then
		local backTurn2 = signedAngle(v23, v24) -- inferred equivalent call
		local backTurn = state.backTurn

		if backTurn then
			backTurn2 = backTurn + ((backTurn2 - backTurn + 3.141592653589793) % 6.283185307179586 - 3.141592653589793)
		end

		state.backTurn = backTurn2
		v25 = Vector3.new(vector3.X, position.Y + (position2.Y - position.Y) * v22, vector3.Z) + rotate(v23.Unit, backTurn2 * v22) * (magnitude + (magnitude2 - magnitude) * v22) -- inferred equivalent call
	end

	return framed(
		v25,
		v18:Lerp(position2 + cframe.LookVector * (aim - position2).Magnitude, v22),
		v19:Lerp(Vector2.new(0.5, 0.5), v22)
	)
end

local function playFacing(state, p: string)
	if not v4 then
		return false
	end

	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local yaw = nil
	local pos = state.pos or workspace.CurrentCamera.CFrame.Position

	if characterRoot and characterRoot:IsA("BasePart") then
		local v8 = flat(pos - characterRoot.Position) -- inferred equivalent call

		if v8.Magnitude > 1 then
			yaw = math.atan2(-v8.X, -v8.Z)
		end
	end

	local v8 = v4.playOwn(p, { moving = true, yaw = yaw })
	say(string.format("play %s: %s", p, (tostring(v8)))) -- inferred equivalent call
	return v8
end

local function refuse(state, p: string?)
	if not v4 then
		return "NOT NOW"
	end

	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local yaw = nil
	local pos = state.pos or workspace.CurrentCamera.CFrame.Position

	if characterRoot and characterRoot:IsA("BasePart") then
		local v8 = flat(pos - characterRoot.Position) -- inferred equivalent call

		if v8.Magnitude > 1 then
			yaw = math.atan2(-v8.X, -v8.Z)
		end
	end

	return v4.refuse(p, { moving = true, yaw = yaw })
end

local function kickoffHeld(): boolean -- 2 equivalent calls inferred from this helper
	local attribute = LocalPlayer:GetAttribute(v7)
	return type(attribute) == "number" and now() < attribute -- inferred equivalent call
end

local function pick(state, p: string): boolean
	if state.picked or refuse(state, p) then
		return false
	end

	local track = Emotes.track(p)

	if not track then
		return false
	end

	state.picked = true
	local v8 = v6
	local flag

	if v8 and type(v8.hold) == "function" and not (v8.holding and v8.holding()) then
		v8.hold(now() + GoalCelebration2.STOP_WAIT + 0.3, true) -- inferred equivalent call
		flag = true
	else
		flag = false
	end

	local function letGo() -- 2 equivalent calls inferred from this helper
		if flag and v8.holding and v8.holding() and not kickoffHeld() then -- inferred equivalent call
			v8.release()
		end

		flag = false
	end
	say("picked " .. p .. ": stopping") -- inferred equivalent call
	task.spawn(function()
		local lastTime = os.clock()

		while os.clock() - lastTime < GoalCelebration2.STOP_WAIT do
			local character = LocalPlayer.Character
			local characterRoot = character and character:FindFirstChild("Root")

			if not (characterRoot and characterRoot:IsA("BasePart")) then
				break
			end

			local assemblyLinearVelocity = characterRoot.AssemblyLinearVelocity

			if Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude <= GoalCelebration2.STILL then
				break
			end

			RunService.Heartbeat:Wait()
		end

		if state.ended or os.clock() >= state.close or not playFacing(state, p) then
			say("pick " .. p .. " didn't play") -- inferred equivalent call
			state.picked = false
			letGo() -- inferred equivalent call
		else
			local v9 = now() -- inferred equivalent call

			if flag and not kickoffHeld() then -- inferred equivalent call
				v8.hold(v9 + track.duration, true)
			end

			local character = LocalPlayer.Character
			local v10 = false

			while
				flag
				and now() < v9 + track.duration -- inferred equivalent call
				and character
				and character.Parent
				and LocalPlayer.Character == character
			do
				if Emotes.decode(character:GetAttribute(Emotes.ATTRIBUTE)) == p then
					v10 = true
				elseif v10 or now() - v9 > 2 then -- inferred equivalent call
					break
				end

				task.wait(0.1)
			end

			if now() < v9 + track.duration then -- inferred equivalent call
				say("pick " .. p .. " stopped early: controls back") -- inferred equivalent call
				letGo() -- inferred equivalent call
			end
		end
	end)
	return true
end

local function buy(state, p)
	if type(p) ~= "table" or type(p.productId) ~= "number" or p.productId == 0 then
		return
	end

	local uiSounds = script.Parent:FindFirstChild("UISounds")
	local result

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success
		success, result = pcall(require, uiSounds)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	if result and type(result.play) == "function" then
		pcall(result.play, "Purchase")
	end

	Net:RemoteEvent(GoalCelebration.BUY):FireServer(p.name)
	say("buy " .. tostring(p.name)) -- inferred equivalent call
	MarketplaceService:PromptProductPurchase(LocalPlayer, p.productId)
	local name = p.name
	local promptProductPurchaseFinishedConnection = nil
	promptProductPurchaseFinishedConnection = MarketplaceService.PromptProductPurchaseFinished:Connect(function(p2: number, p3: number, flag: boolean)
		if p2 ~= LocalPlayer.UserId or p3 ~= p.productId then
			return
		end

		if promptProductPurchaseFinishedConnection then
			promptProductPurchaseFinishedConnection:Disconnect()
		end

		if not flag then
			return
		end

		task.spawn(function()
			local total = 0

			while total < 8 and not (v3 and v3.has and v3.has(name)) do
				total += task.wait(0.1)
			end

			task.wait(GoalCelebration2.PLAY_AFTER_BUY)

			if state.ended or os.clock() >= state.close or not (v3 and v3.has and v3.has(name)) then
				return
			end

			if pick(state, name) and v3.uncelebrate then
				v3.uncelebrate()
			end
		end)
	end)

	task.delay(120, function()
		if promptProductPurchaseFinishedConnection and promptProductPurchaseFinishedConnection.Connected then
			promptProductPurchaseFinishedConnection:Disconnect()
		end
	end)
end

local function openWheel(state)
	if not v3 or type(v3.celebrate) ~= "function" then
		return
	end

	task.spawn(function()
		local success, result = pcall(function()
			return Net:Invoke(GoalCelebration.OFFER)
		end)

		if state.ended or not success or type(result) ~= "table" or type(result.name) ~= "string" then
			return
		end

		say("offer " .. result.name) -- inferred equivalent call
		state.offer = result

		if state.wheelOpen and v3.setOffer then
			v3.setOffer(result)
		end
	end)
	local v8 = state.t0 - os.clock()

	if v8 > 0 then
		task.wait(v8)
	end

	if state.ended or v2 ~= state or os.clock() >= state.close then
		return
	end

	state.wheelOpen = true
	v3.celebrate({
		offer = state.offer,
		play = function(p: string)
			return pick(state, p)
		end,
		refuse = function(p: string?)
			return refuse(state, p)
		end,
		buy = function(p)
			buy(state, p)
		end,
		closed = function()
			state.wheelOpen = false
		end
	})

	local v9 = state.close - os.clock()

	if v9 > 0 then
		task.wait(v9)
	end

	if state.wheelOpen and v3.uncelebrate then
		v3.uncelebrate(InstantReplay.TRANSITION)
	end
end

fn = function(state)
	if state.ended then
		return
	end

	state.ended = true

	if v2 == state then
		v2 = nil
	end

	if GameCamera.override and GameCamera.overrideOwner == state then
		GameCamera.override = nil
		GameCamera.overrideOwner = nil
	end

	if state.wheelOpen and v3 and v3.uncelebrate then
		v3.uncelebrate()
	end

	say("over") -- inferred equivalent call
end

local function begin(p, plan)
	local playerByUserId

	if type(p.scorer) == "number" and p.scorer ~= 0 then
		playerByUserId = Players:GetPlayerByUserId(p.scorer)
	end

	if playerByUserId and playerByUserId.Character and inMatch() then -- inferred equivalent call
		local v8 = v2

		if v8 then
			fn(v8)
		end

		local v9 = now() -- inferred equivalent call
		local now2 = os.clock()
		local v10

		if plan and type(plan.goal) == "number" then
			v10 = plan.goal
		else
			v10 = v9
		end

		local v11

		if plan and type(plan.start) == "number" then
			v11 = plan.start
		else
			v11 = v9 + InstantReplay.DELAY
		end

		local v12 = (not v5 or type(v5.DIP_IN) ~= "number") and 0.12 or v5.DIP_IN
		local function at(p2: number) -- 3 equivalent calls inferred from this helper
			return now2 + (p2 - v9)
		end

		count += 1
		local overrideOwner = {
			id = count,
			scorer = playerByUserId,
			mine = playerByUserId == LocalPlayer,
			plan = plan,
			t0 = at(v10 + GoalCelebration2.PAN_AFTER), -- inferred equivalent call
			close = at(v11), -- inferred equivalent call
			cut = at(v11 + InstantReplay.TRANSITION + v12 + 0.05), -- inferred equivalent call
			base = Vector3.new(1, 0, 0),
			turn = 1,
			aim = nil,
			track = nil,
			vel = Vector3.new(0, 0, 0),
			aimVel = Vector3.new(0, 0, 0),
			pos = nil,
			camVel = Vector3.new(0, 0, 0),
			pull = 0,
			picked = false,
			ground = 0,
			groundAt = -1e999,
			rays = RaycastParams.new(),
			raysAt = -1e999,
			backFrom = nil,
			ended = false,
			offer = nil,
			wheelOpen = false
		}

		overrideOwner.rays.FilterType = Enum.RaycastFilterType.Exclude
		overrideOwner.rays.IgnoreWater = true
		refreshRays(overrideOwner)

		local v13 = bodyPoint(playerByUserId.Character) or Vector3.new(0, 0, 0)
		local v14 = ballPoint() or v13
		local v15 = flat((Placement.centreSpot() or Vector3.new(0, 0, 0)) - v14) -- inferred equivalent call
		local v16 = not (v15.Magnitude > 1) and Vector3.new(1, 0, 0) or v15.Unit
		local v17 = flat(v13 - v14) -- inferred equivalent call
		local base

		if v17.Magnitude > GoalCelebration2.NEAR then
			base = rotate( -- inferred equivalent call
				v16,
				math.clamp(signedAngle(v16, v17.Unit), -GoalCelebration2.MAX_OFF, GoalCelebration2.MAX_OFF) -- inferred equivalent call
			)
		else
			base = v16
		end

		overrideOwner.base = base

		local v18 = if v17.Magnitude > 0.5 then v17.Unit else v16
		overrideOwner.turn = signedAngle(v16, v18) > 0 and -1 or 1 -- inferred equivalent call
		overrideOwner.ground = Placement.groundY(v13)
		overrideOwner.groundAt = now2
		v2 = overrideOwner
		say(string.format( -- inferred equivalent call
			"%s scored: swing in %.2f s, replay cut in %.2f s%s",
			playerByUserId.Name,
			overrideOwner.t0 - now2,
			overrideOwner.cut - now2,
			overrideOwner.mine and ", wheel on" or ""
		))

		function GameCamera.override(cframe: CFrame, p2: number)
			return step(overrideOwner, cframe, p2)
		end

		GameCamera.overrideOwner = overrideOwner

		if overrideOwner.mine then
			task.spawn(openWheel, overrideOwner)
		end

		return
	end

	say("no moment: " .. (playerByUserId and (playerByUserId.Character and "not in the match" or "no body") or "nobody credited")) -- inferred equivalent call
end

function GoalCelebration2.test(p, p2: number?)
	local goal = now() -- inferred equivalent call
	begin({
		scorer = (p or LocalPlayer).UserId
	}, {
		id = -1,
		goal = goal,
		start = goal + (p2 or InstantReplay.DELAY)
	})
end

function GoalCelebration2.current()
	local v8 = v2

	if v8 then
		return { scorer = v8.scorer, mine = v8.mine, offer = v8.offer, wheelOpen = v8.wheelOpen }
	end

	return nil
end

function GoalCelebration2.OnStart()
	local lobby = script.Parent:FindFirstChild("Lobby")
	local result

	if lobby and lobby:IsA("ModuleScript") then
		local success
		success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	if result and type(result.isIn) == "function" then
		v = result.isIn
	end

	v3 = child("Emotes", "Wheel")
	v4 = child("Emotes", "Playback")
	local instantReplay = script.Parent:FindFirstChild("InstantReplay")
	local result2

	if instantReplay and instantReplay:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, instantReplay)

		if not success or type(result2) ~= "table" then
			result2 = nil
		end
	end

	v5 = result2
	local kickoffHold = script.Parent:FindFirstChild("KickoffHold")
	local result3

	if kickoffHold and kickoffHold:IsA("ModuleScript") then
		local success
		success, result3 = pcall(require, kickoffHold)

		if not success or type(result3) ~= "table" then
			result3 = nil
		end
	end

	v6 = result3
	local kickoffHold2 = Game:FindFirstChild("KickoffHold")

	if kickoffHold2 and kickoffHold2:IsA("ModuleScript") then
		local success, result4 = pcall(require, kickoffHold2)

		if success and type(result4) == "table" and type(result4.ATTR) == "string" then
			v7 = result4.ATTR
		end
	end

	local v8 = nil
	local v9 = -1e999
	local v10 = nil
	local v11 = -1e999
	local function tryBegin() -- 2 equivalent calls inferred from this helper
		if v8 and v10 and math.abs(v9 - v11) < 1.5 then
			local v12 = v8
			local plan = v10
			v8 = nil
			v10 = nil
			begin(v12, plan)
		end
	end
	task.spawn(function()
		local goalPopup = ReplicatedStorage:WaitForChild("GoalPopup", 60)

		if goalPopup and goalPopup:IsA("RemoteEvent") then
			goalPopup.OnClientEvent:Connect(function(p)
				if type(p) ~= "table" then
					return
				end

				local now2 = os.clock()
				v8 = p
				v9 = now2
				tryBegin() -- inferred equivalent call
				task.delay(GoalCelebration2.WAIT_PLAN, function()
					if v8 == p then
						v8 = nil
						begin(p, nil)
					end
				end)
			end)
		end
	end)
	task.spawn(function()
		local remoteEvent = ReplicatedStorage:WaitForChild(InstantReplay.REMOTE, 60)

		if remoteEvent and remoteEvent:IsA("RemoteEvent") then
			remoteEvent.OnClientEvent:Connect(function(p, p2)
				if p == "play" and type(p2) == "table" and type(p2.goal) == "number" then
					local now2 = os.clock()
					v10 = p2
					v11 = now2
					tryBegin() -- inferred equivalent call
					task.delay(GoalCelebration2.WAIT_PLAN + 0.5, function()
						if v10 == p2 then
							v10 = nil
						end
					end)
				elseif p == "stop" then
					local v12 = v2

					if v12 and v12.plan and v12.plan.id == p2 and not v12.backFrom then
						v12.backFrom = os.clock()
					end
				end
			end)
		end
	end)

	if RunService:IsStudio() then
		local goalCelebrationTest = Instance.new("BindableFunction")
		goalCelebrationTest.Name = "GoalCelebrationTest"
		function goalCelebrationTest.OnInvoke(childName: string?, p: number?): boolean
			local player

			if type(childName) == "string" then
				player = Players:FindFirstChild(childName)
			end

			local test = GoalCelebration2.test

			if not (player and player:IsA("Player")) then
				player = nil
			end

			test(player, p)
			return true
		end

		goalCelebrationTest.Parent = LocalPlayer:WaitForChild("PlayerScripts")
	end
end

return GoalCelebration2