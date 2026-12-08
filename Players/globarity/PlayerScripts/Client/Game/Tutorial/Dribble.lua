local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local MannequinAnimation = require(Game:WaitForChild("MannequinAnimation"))
local PokeLegs = require(Game:WaitForChild("MannequinAnimation"):WaitForChild("PokeLegs"))
local parent = script.Parent.Parent
local MannequinClient = require((parent:WaitForChild("MannequinClient")))
local GameCamera = require((parent:WaitForChild("GameCamera")))

local BallPath = Dribble.BallPath
local Contacts = Dribble.Contacts
local Motion = Dribble.Motion
local Rules = Dribble.Rules
local TouchPlanner = Dribble.TouchPlanner
local Tuning = MannequinAnimation.Tuning

local BALL_RADIUS = Rules.BALL_RADIUS

local ballTurn = Rules.BallTurn or Rules.Turn
local frozen = table.freeze({})

local Dribble2 = {}
Dribble2.__index = Dribble2

local v = {}

local function flat(vector3: Vector3) -- 39 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local now = os.clock()
local serverTimeNow = workspace:GetServerTimeNow()
RunService.PostSimulation:Connect(function()
	now = os.clock()
	serverTimeNow = workspace:GetServerTimeNow()
end)

local count = 0

function Dribble2.new(model, ball, data)
	local object = setmetatable({}, Dribble2)
	object.model = model
	object.ball = ball
	object.player = data.player == true
	object.team = data.team
	object.mouth = data.mouth
	object.serverTime = data.serverTime == true
	object.others = data.others
	object.root = model:WaitForChild("Root")
	object.cm = model:WaitForChild("ControllerManager")
	object.ground = object.cm:WaitForChild("GroundController")
	object.feet = { model:WaitForChild("LeftFoot"), (model:WaitForChild("RightFoot")) }
	object.anim = nil
	object.planner = nil
	object.canTake = false
	object.lostAt = -1e999
	object.kickedAt = -1e999
	object.kickRunUp = -1e999
	object.ballTurn = nil
	object.lastBall = nil
	object.lastLocal = nil
	object.limbPrev = {}
	object.onTaken = nil
	object.onLost = nil
	object.legGate = nil
	table.insert(v, object)
	return object
end

function Dribble2:animator()
	if not self.anim then
		self.anim = MannequinClient.getAnimator(self.model)
	end

	return self.anim
end

function Dribble2:has(): boolean
	return self.planner ~= nil and self.ball.mode == "path" and self.ball.owner == self
end

local function start(object, p, flag: boolean, leg: number, p2)
	object.lastLocal = nil
	object.planner = p2 or TouchPlanner.new(p)

	if flag then
		object.planner.state = "Held"
		local planner = object.planner
		planner.hold = {
			leg = leg,
			point = p.p1,
			facing = flat(object.root.CFrame.LookVector).Unit -- inferred equivalent call
		}
	end

	object.ball:setPath(p, object)
end

local function drop(p) -- 3 equivalent calls inferred from this helper
	p.planner = nil
	p.lastLocal = nil
end

function Dribble2:give(p: number?)
	local now2 = os.clock()
	local leg = p or Rules.Touch.PreferredLeg
	local unit = flat(self.root.CFrame.LookVector).Unit -- inferred equivalent call
	local v2 = flat(self.root.Position) + unit * Rules.Side.Front -- inferred equivalent call
	local vector3 = Vector3.new(v2.X, self.ball.world.groundY, v2.Z)
	count += 1
	local animator = self:animator()
	local v3 = {
		pid = count,
		seq = 1,
		leg = leg,
		part = "Sole",
		kind = "Stop",
		stride = not animator and 0 or animator.phase,
		root = flat(self.root.Position), -- inferred equivalent call
		nleg = 0,
		nt = now2
	}

	start(
		self,
		BallPath.carry(v3, now2 - 1, vector3, Vector3.new(0, 0, 0), now2 - 0.5, vector3, Vector3.new(0, 0, 0)),
		true,
		leg
	)
end

function Dribble2:release(p: string, vector3: Vector3, vector3_2: Vector3, p2: number, vector3_3: Vector3?, p3: string?)
	if not self.planner then
		return
	end

	drop(self) -- inferred equivalent call
	self.ball:setFree(vector3, vector3_2, vector3_3, p2, self, p3, p)

	if p == "pass" then
		self.kickedAt = p2
	else
		self.lostAt = p2
	end

	if self.onLost then
		task.spawn(self.onLost, p)
	end
end

function Dribble2:holdTouches(kickRunUp: number)
	self.kickRunUp = kickRunUp

	if self.planner then
		self.planner:holdTouches(kickRunUp)
	end
end

function Dribble2:kickState()
	if self:has() then
		return {
			planner = self.planner,
			seg = self.planner.seg,
			pid = self.planner.seg.pid,
			P = self.ball.world.P,
			root = self.root
		}
	end

	return nil
end

local function isOpponent(p, p2): boolean -- 3 equivalent calls inferred from this helper
	return p2 ~= p and p2.team ~= p.team
end

local function opponents(object)
	local result = {}

	for _, v2 in v do
		if not (isOpponent(object, v2) and v2.model.Parent) then -- inferred equivalent call
			continue
		end

		local v3 = flat(v2.root.Position) -- inferred equivalent call

		if (v3 - flat(object.root.Position)).Magnitude < 20 then -- inferred equivalent call
			table.insert(result, v3)
		end
	end

	if not object.others then
		return result
	end

	for _, v2 in object.others() do
		if not ((flat(v2) - flat(object.root.Position)).Magnitude < 20) then -- inferred equivalent call
			continue
		end

		table.insert(result, flat(v2)) -- inferred equivalent call
	end

	return result
end

local function physAt(object) -- 2 equivalent calls inferred from this helper
	return if object.serverTime then serverTimeNow else now
end

local function keepLimbs(object, vector3: Vector3?)
	local cframesByPart = {}

	for _, v2 in v do
		if
			v2 ~= object
			and not (isOpponent(object, v2) and vector3 and (v2.root.Position - vector3).Magnitude < 30) -- inferred equivalent call
		then
			continue
		end

		for _, childName in Rules.Poke.DownLimbs do
			local part = v2.model:FindFirstChild(childName)

			if part and part:IsA("BasePart") then
				cframesByPart[part] = part.CFrame
			end
		end
	end

	object.limbPrev = cframesByPart
end

local function legsMeet(object, object2, lastLocal: Vector3, sample: Vector3, vector3: Vector3, p: number)
	local v2 = flat(sample - object2.root.Position) -- inferred equivalent call
	local v3 = not (v2.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v2.Unit

	local animator = object2:animator()
	local pokeS = animator and animator.pokeS
	local v4 = pokeS and PokeLegs.reaching(animator) and (pokeS.K == 1 and "Left" or "Right") or nil

	local tackleBoost = Rules.Poke.TackleBoost
	local v5

	if tackleBoost == nil or animator == nil then
		v5 = false
	else
		v5 = PokeLegs.active(animator) and PokeLegs.firstTouch(animator) == nil
	end

	for _, childName in Contacts.limbNames(false) do
		local part = object2.model:FindFirstChild(childName)
		local v6 = part and object.limbPrev[part]

		if not (part and part:IsA("BasePart") and v6) then
			continue
		end

		local size = part.Size

		if v4 and (childName == v4 .. "Foot" or childName == v4 .. "Shin") then
			size += Vector3.new(0.4, 0.4, 0.4)
		end

		local v7, v8 = Contacts.limb(v6, part.CFrame, size, lastLocal, sample, vector3, p, v3, math.random() * 2 - 1)

		if not v7 then
			continue
		end

		if not v5 then
			return v7, v8
		end

		local v9 = tackleBoost[1] + (tackleBoost[2] - tackleBoost[1]) * math.random()
		local v10 = flat(object2.root.CFrame.LookVector) -- inferred equivalent call
		local tackleSpread = Rules.Poke.TackleSpread

		if tackleSpread and v10.Magnitude > 0.001 then
			local vectorToWorldSpace = CFrame.Angles(0, (math.random() * 2 - 1) * tackleSpread, 0):VectorToWorldSpace(v10.Unit)
			local v11 = flat(v7).Magnitude * v9 -- inferred equivalent call
			return Vector3.new(vectorToWorldSpace.X * v11, v7.Y, vectorToWorldSpace.Z * v11), v8
		end

		v7 = Vector3.new(v7.X * v9, v7.Y, v7.Z * v9)

		return v7, v8
	end

	return nil, nil
end

local function pathContact(object, p: number, p2: number, p3): boolean
	local seg = object.planner.seg
	local sample, v2 = BallPath.sample(seg, p, p3)
	local lastLocal = object.lastLocal or sample
	object.lastLocal = sample
	local obstacle, v3 = Contacts.obstacle(lastLocal, sample, v2, { object.ball.part })

	if obstacle then
		object:release("hit", obstacle, v3, p)
		return true
	end

	local mouth = object.mouth

	if mouth and (lastLocal.X - mouth.x) * mouth.out <= 0 and (sample.X - mouth.x) * mouth.out > 0 then
		local v4 = (mouth.x - lastLocal.X) / (sample.X - lastLocal.X)

		if math.abs(lastLocal.Z + (sample.Z - lastLocal.Z) * math.clamp(v4, 0, 1) - mouth.z) <= mouth.halfWidth then
			object:release("line", sample, v2, p)
			return true
		end
	end

	for _, freeBy in v do
		if not (isOpponent(object, freeBy) and freeBy.model.Parent and flat(freeBy.root.Position - sample).Magnitude < Rules.Poke.Range) then -- inferred equivalent call
			continue
		end

		if not (object.legGate == nil or object.legGate(freeBy)) then
			continue
		end

		local v4, v5 = legsMeet(object, freeBy, lastLocal, sample, v2, p2)

		if v4 and v5 then
			object:release("poke", v5, v4, p)

			object.ball.freeBy = freeBy
			return true
		end
	end

	return false
end

local function firstTouchCtx(object, lastTouchTime: number, p: number, sprint: boolean)
	local cm = object.cm
	local root = object.root
	local animator = object:animator()
	local vel = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local v2 = object.player and GameCamera.isLocked()
	local v3 = flat(workspace.CurrentCamera.CFrame.LookVector) -- inferred equivalent call
	local v4 = animator.phase

	if animator.gaitActive then
		v4 = (animator.phase + animator.freq * p) % 1
	end

	local v5 = math.clamp(lastTouchTime - physAt(object), 0, 1 / 30) -- inferred equivalent call
	local v6 = {
		now = lastTouchTime,
		pos = flat(root.Position + vel * v5), -- inferred equivalent call
		vel = vel,
		facing = flat(root.CFrame.LookVector).Unit, -- inferred equivalent call
		input = flat(cm.MovingDirection), -- inferred equivalent call
		sprint = sprint,
		locked = v2 == true,
		view = 0,
		topSpeed = 0,
		accelTime = 0,
		decelTime = 0,
		gait = 0,
		tuning = 0,
		P = 0,
		opponents = 0,
		stride = 0,
		turnSpeed = 0,
		turn = 0
	}
	local view

	if v2 and v3.Magnitude > 0.001 then
		view = v3.Unit
	end

	v6.view = view
	v6.topSpeed = cm.BaseMoveSpeed * Rules.Move.SpeedFactor
	v6.accelTime = object.ground.AccelerationTime
	v6.decelTime = object.ground.DecelerationTime
	v6.gait = {
		active = animator.gaitActive,
		phase = v4,
		freq = animator.freq,
		beta = animator.beta,
		legs = animator.legs
	}
	v6.tuning = Tuning
	v6.P = object.ball.world.P
	v6.opponents = opponents(object)
	v6.stride = v4
	v6.turnSpeed = cm.BaseTurnSpeed
	local turn

	if not v2 then
		turn = ballTurn
	end

	v6.turn = turn
	return v6
end

local function tryPickup(object, lastTouchTime: number, p: number)
	local ball = object.ball

	if ball.mode == "path" then
		object.lastBall = nil
		return
	end

	local sample, v2 = ball:sample(lastTouchTime)
	local lastBall = object.lastBall
	object.lastBall = sample

	if lastBall and (sample - lastBall).Magnitude > Rules.Pickup.MaxSweep then
		lastBall = nil
	end

	if
		not object.canTake
		or (lastTouchTime - object.lostAt < Rules.Pickup.LostLock or lastTouchTime - object.kickedAt < Rules.Pickup.KickLock)
		or ball.freeBy == object and lastTouchTime - ball.freeAt < Rules.Pickup.KickLock
	then
		return
	end

	local animator = object:animator()
	local cm = object.cm
	local root = object.root
	local activeController = cm.ActiveController

	if not animator or activeController == nil or activeController.Name == "BodyIdleController" then
		return
	end

	local groundY = ball.world.groundY

	if sample.Y - (groundY - BALL_RADIUS) > Rules.Pickup.MaxHeight then
		return
	end

	local v3 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local magnitude = (v2 - v3).Magnitude
	local v4

	if Rules.takeable then
		v4 = Rules.takeable(v2, v3)
	else
		v4 = magnitude <= Rules.Pickup.MaxRelSpeed
	end

	if not v4 then
		return
	end

	local root2 = flat(root.Position) -- inferred equivalent call
	local v5 = lastBall or sample
	local magnitude2 = (sample - v5).Magnitude
	local v6 = sample + v2 * math.min(p, 1 / 60)
	local v7 = magnitude2 + (v6 - sample).Magnitude
	local v8 = math.clamp(math.ceil(v7 / 0.4), 1, 12)
	local v9 = nil
	local minValue = 1e999

	for i = magnitude2 > 1e-6 and 1 or 0, v8 do
		local v10 = v7 * i / v8
		local v11

		if v10 < magnitude2 then
			v11 = v5:Lerp(sample, v10 / magnitude2)
		elseif magnitude2 + 1e-6 < v7 then
			v11 = sample:Lerp(v6, (v10 - magnitude2) / (v7 - magnitude2))
		else
			v11 = sample
		end

		for _, foot in object.feet do
			local v12

			if Rules.Pickup.OutFrom then
				v12 = not (flat(foot.Position - root.Position).Magnitude > Rules.Pickup.OutFrom) and 0 -- inferred equivalent call
					or Rules.Pickup.OutSlack
			else
				v12 = 0
			end

			minValue = math.min(
				minValue,
				(v11 - Contacts.closestOnBox(foot.CFrame, foot.Size, v11)).Magnitude - BALL_RADIUS - v12
			)
		end

		if minValue <= Rules.Pickup.FootReach then
			v9 = v11
			break
		end

		if flat(v11 - root2).Magnitude <= Rules.Pickup.BodyReach then -- inferred equivalent call
			v9 = v11
			break
		end
	end

	if not v9 then
		return
	end

	local v10 = 1e999
	local leg = 0

	for k, foot in object.feet do
		local magnitude3 = (v9 - Contacts.closestOnBox(foot.CFrame, foot.Size, v9)).Magnitude

		if not (magnitude3 < v10) then
			continue
		end

		leg = k
		v10 = magnitude3
	end

	local ground = object.ground
	local vector3 = Vector3.new(v9.X, groundY, v9.Z)
	local magnitude3 = v3.Magnitude
	local v11 = flat(cm.MovingDirection) -- inferred equivalent call
	local unit = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
	local v12

	if v11.Magnitude > 0.1 then
		v12 = v11.Unit
	else
		v12 = if magnitude3 > 2 then v3.Unit else unit
	end

	local settleTime = Rules.Pickup.SettleTime
	local v13 = math.clamp(settleTime[1] + magnitude / 150, settleTime[1], settleTime[2])
	local v14

	if magnitude3 < 3 then
		v14 = v11.Magnitude < 0.1
	else
		v14 = false
	end

	local v15 = object.player and GameCamera.isLocked()
	local p2 = ball.world.P

	local v16 = false
	local v17, v18

	if v14 then
		v17 = root2 + unit * Rules.Side.Front
		v18 = Vector3.new(0, 0, 0)
	else
		local v19 = cm.BaseMoveSpeed * Rules.Move.SpeedFactor
		local sprintLead = Rules.Pickup.SprintLead
		local v20

		if not v15 then
			v20 = ballTurn
		end

		local trajectory = Motion.trajectory(
			root2,
			v3,
			v11 * v19,
			v19,
			ground.AccelerationTime,
			ground.DecelerationTime,
			settleTime[2] + sprintLead,
			v20
		)
		local function settle(p3: number)
			local v21, v22 = Motion.at(trajectory, p3)
			local magnitude4 = v22.Magnitude
			local v23 = Rules.Pickup.SettleAhead + magnitude4 * 0.05
			local dot = (vector3 + flat(v2) * p3 - v21):Dot(v12) -- inferred equivalent call

			if Rules.Pickup.SettleMax and v23 < dot then
				v23 = math.min(dot, Rules.Pickup.SettleMax)
			end

			return v21 + v12 * v23, magnitude4
		end

		local v21
		v17, v21 = settle(v13)

		for _ = 1, 3 do
			local magnitude4 = flat(v17 - vector3).Magnitude -- inferred equivalent call

			if magnitude4 <= Rules.Pickup.MaxCarry or v13 <= settleTime[1] then
				break
			end

			v13 = math.max(settleTime[1], v13 * Rules.Pickup.MaxCarry / magnitude4)
			v17, v21 = settle(v13)
		end

		v18 = v12 * math.min(v21, Rules.Touch.MaxLaunch)
		v16 = not v15

		if v16 then
			if v11.Magnitude > 0.1 then
				v16 = cm.BaseMoveSpeed > Tuning.Speed.Jog + 0.5
			else
				v16 = false
			end
		end

		if v16 then
			local v22 = (Motion.at(trajectory, v13 + sprintLead) - v17):Dot(v12) + Rules.Pickup.SprintAhead
			v18 = v12 * math.max(BallPath.solve(math.max(v22, 0), sprintLead, p2, Rules.Touch.MaxLaunch), v18.Magnitude)
		end
	end

	local v19 = flat(v17 - vector3).Magnitude - Rules.Pickup.MaxCarry -- inferred equivalent call

	if v19 > 0 then
		v17 = vector3 + flat(v17 - vector3).Unit * Rules.Pickup.MaxCarry -- inferred equivalent call

		if not v14 and Rules.Pickup.CatchUp then
			local v20 = math.min(v18.Magnitude + v19 / Rules.Pickup.CatchUp, Rules.Touch.MaxLaunch)

			if v18.Magnitude > 0.1 then
				v18 = v18.Unit * v20
			else
				v18 = v12 * v20
			end
		end
	end

	local vector3_2 = Vector3.new(v17.X, groundY, v17.Z)
	local v20 = flat(v2) -- inferred equivalent call
	local v21 = 2 * flat(vector3_2 - vector3).Magnitude / v13 -- inferred equivalent call

	if v21 < v20.Magnitude then
		v20 = v20.Unit * v21
	end

	if not v14 and Rules.Pickup.KeepOut then
		local dot = flat(vector3 - root2):Dot(v12) -- inferred equivalent call
		local v22 = math.min(dot, Rules.Pickup.KeepOut)
		local dot2 = (v20 - v3):Dot(v12)
		local v23 = -Rules.Pickup.CloseIn * math.max(dot - v22, 0) / v13

		if dot2 < v23 then
			v20 += v12 * (v23 - dot2)
		end
	end

	count += 1
	local v22 = {
		pid = count,
		seq = 1,
		leg = leg,
		part = v14 and "Sole" or "Inside",
		kind = v14 and "Stop" or "Start",
		stride = animator.phase,
		root = root2,
		nleg = 0,
		nt = lastTouchTime
	}
	local v23, v24

	if not (v14 or not BallPath.kick) then
		v24 = TouchPlanner.new(BallPath.kick(table.clone(v22), lastTouchTime, vector3, flat(v2))) -- inferred equivalent call
		v24.seg.seq = 0
		v23 = v24:firstTouch(firstTouchCtx(object, lastTouchTime, p, v16), vector3, leg, v22.part, nil)

		if not v23 then
			v24 = nil
		end
	end

	start(
		object,
		v23 or BallPath.carry(v22, lastTouchTime, vector3, v20, lastTouchTime + v13, vector3_2, v18),
		v14,
		leg,
		v24
	)

	if object.planner and not v24 and v16 then
		object.planner.lastTouchTime = lastTouchTime
	end

	if object.onTaken then
		task.spawn(object.onTaken)
	end
end

function Dribble2:step(now2: number, p: number)
	if not self.model.Parent then
		return
	end

	local animator = self:animator()

	if not animator then
		return
	end

	if self.planner and not self:has() then
		drop(self) -- inferred equivalent call
	end

	local ball = self.ball
	self.ballTurn = nil

	if self.planner then
		self.lastBall = nil

		local cm = self.cm
		local root = self.root
		local ground = self.ground
		local p2 = ball.world.P

		local unit = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
		local locked = self.player and GameCamera.isLocked()
		local v2 = flat(workspace.CurrentCamera.CFrame.LookVector) -- inferred equivalent call
		local unit2

		if locked and v2.Magnitude > 0.001 then
			unit2 = v2.Unit
		end

		local input = flat(cm.MovingDirection) -- inferred equivalent call
		local turn

		if now2 < self.kickRunUp or animator.kick ~= nil then
			turn = Rules.Turn
		else
			turn = ballTurn
		end

		local ballTurn2

		if turn == Rules.BallTurn then
			ballTurn2 = turn
		end

		self.ballTurn = ballTurn2
		animator.ballTurn = self.ballTurn
		local topSpeed, sprint, turnaround = Motion.withBall(
			cm,
			ground,
			root.AssemblyLinearVelocity,
			unit,
			locked == true,
			unit2,
			Tuning.Speed,
			Rules.Move,
			turn
		)
		local vel = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
		local v3 = math.clamp(now2 - physAt(self), 0, 1 / 30) -- inferred equivalent call
		local v4 = animator.phase

		if animator.gaitActive then
			v4 = (animator.phase + animator.freq * p) % 1
		end

		local planner = self.planner
		local v5 = {
			now = now2,
			pos = flat(root.Position + vel * v3), -- inferred equivalent call
			vel = vel,
			facing = unit,
			input = input,
			sprint = sprint,
			locked = locked,
			view = unit2,
			topSpeed = topSpeed,
			accelTime = ground.AccelerationTime,
			decelTime = ground.DecelerationTime,
			gait = {
				active = animator.gaitActive,
				phase = v4,
				freq = animator.freq,
				beta = animator.beta,
				legs = animator.legs
			},
			tuning = Tuning,
			P = p2,
			opponents = opponents(self),
			stride = v4,
			turnSpeed = cm.BaseTurnSpeed,
			turn = 0,
			turnaround = 0
		}

		if locked then
			turn = nil
		end

		v5.turn = turn

		v5.turnaround = turnaround

		local v6 = planner:update(v5)

		if planner.handOver then
			planner.handOver = nil

			if PokeLegs.handOver then
				PokeLegs.handOver(animator)
			end
		end

		if v6 then
			if v6.kind == "Touch" and v6.seg then
				ball:setPath(v6.seg, self)
			elseif v6.kind == "Release" then
				self:release(v6.reason or "lost", v6.pos, v6.vel, now2)
				keepLimbs(self, nil)
				return
			end
		end

		local sample = BallPath.sample(planner.seg, now2, p2)
		local v7 = pathContact(self, now2, p, p2)
		keepLimbs(self, sample)

		if v7 then
			return
		end

		if planner.face and (planner.faceCut or not locked) then
			cm.FacingDirection = planner.face
		end

		local assist = planner.assist

		if assist then
			local v8 = flat(assist.target) -- inferred equivalent call
			local magnitude = v8.Magnitude

			if magnitude < 0.001 then
				cm.MovingDirection = Vector3.new(0, 0, 0)
			elseif magnitude <= topSpeed then
				cm.MovingDirection = v8 / topSpeed
			else
				cm.BaseMoveSpeed = magnitude
				cm.MovingDirection = v8 / magnitude
			end
		end
	else
		tryPickup(self, now2, p)
		keepLimbs(self, ball.pos)
	end
end

function Dribble2.keepTurn(p)
	local anim = p.anim

	if anim and p.ballTurn then
		anim.ballTurn = p.ballTurn
	end
end

function Dribble2:feed(p: number, _: number)
	local animator = self:animator()

	if not (animator and self.model.Parent) then
		return
	end

	local ball = self.ball
	local planner = self.planner

	if planner and self:has() then
		local p2 = ball.world.P
		local seg = planner.seg
		animator.touch = planner:legTouches(p, p2)
		animator.sole = planner:soleOn(p, p2)
		animator.dribbling = self.cm.BaseMoveSpeed > Tuning.Speed.Jog * Rules.Move.SpeedFactor + 0.5 and 0.35 or 1
		animator.cut = (planner.cutSince or planner.lastCutTime and p - planner.lastCutTime < 0.35) and 1 or 0
		function animator.ballAt(p3: number)
			return (BallPath.sample(seg, p + p3, p2))
		end
	else
		animator.touch = frozen
		animator.sole = nil
		animator.dribbling = 0
		animator.cut = 0

		local pos = ball.pos
		local vel = ball.vel

		if pos.Y - ball.world.groundY < 0.6 and (self.root.Position - pos).Magnitude < 30 then
			local v2 = flat(vel) -- inferred equivalent call

			function animator.ballAt(p2: number)
				return pos + v2 * p2
			end
		else
			animator.ballAt = nil
		end
	end
end

function Dribble2.destroy(p)
	drop(p) -- inferred equivalent call
	local index = table.find(v, p)

	if index then
		table.remove(v, index)
	end

	local anim = p.anim

	if anim and p.model.Parent then
		anim.touch = frozen
		anim.sole = nil
		anim.dribbling = 0
		anim.cut = 0
		anim.ballAt = nil
		anim.kick = nil
		anim.poke = nil
	end
end

function Dribble2.all()
	return v
end

return Dribble2