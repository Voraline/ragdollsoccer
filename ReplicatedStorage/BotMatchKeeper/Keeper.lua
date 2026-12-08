local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")

local Services = require((script.Parent:WaitForChild("Services")))
local BallService = Services.BallService
local PossessionService = Services.PossessionService
local MannequinCharacters = Services.MannequinCharacters
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local Tuning = require((Game:WaitForChild("MannequinAnimation"):WaitForChild("Tuning")))
local BallSim = require((Game:WaitForChild("BallSim")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local Kick = require((Game:WaitForChild("Kick")))
local KeeperRules = require((Game:WaitForChild("KeeperRules")))

local AIGoalie = require((Game:WaitForChild("AIGoalie")))
local Config = require((script.Parent:WaitForChild("Config")))
local Reach = require((script.Parent:WaitForChild("Reach")))
local Distribute = require((script.Parent:WaitForChild("Distribute")))
local Smother = require((script.Parent:WaitForChild("Smother")))

local v = nil
local object = setmetatable({}, { __mode = "k" })
local function paceOf(p)
	if type(p) ~= "table" then
		return 1
	end

	local v2 = object[p]

	if v2 then
		return v2
	end

	if v == nil then
		local shotPace = script.Parent.Parent:FindFirstChild("ShotPace")
		local success, result = pcall(function()
			if shotPace and shotPace:IsA("ModuleScript") then
				local module = require(shotPace)
				return module
			end

			return false
		end)

		if not success then
			result = false
		end

		v = result
	end

	local v3 = 1

	if v and type(v.of) == "function" then
		local success, result = pcall(v.of, p)

		if success and type(result) == "number" and result >= 0.8 and result < 1 then
			v3 = result
		end
	end

	object[p] = v3
	return v3
end

local function now() -- 6 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3: Vector3) -- 43 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function lerp(depthNear: number, depthFar: number, p: number) -- 1 equivalent call inferred from this helper
	return depthNear + (depthFar - depthNear) * p
end

local function smooth(value: number) -- 3 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - v2 * 2)
end

local function ballPart() -- 9 equivalent calls inferred from this helper
	local part = CollectionService:GetTagged("SoccerBall")[1]
	return if part and part:IsA("BasePart") then part else nil
end

local v2 = {}
local v3 = {
	LeftHand = true,
	RightHand = true,
	LeftForearm = true,
	RightForearm = true,
	LeftUpperArm = true,
	RightUpperArm = true
}

local v4 = { "LeftHand", "RightHand" }
local v5 = { "LeftFoot", "RightFoot", "LeftShin", "RightShin" }

for _, dive in Reach.dives do
	if not (dive.block or not (dive.lift > Tuning.Dive.Jumping.Lift + 0.001)) then
		continue
	end

	local rows = {}

	for k, v6 in dive.at do
		local vector3 = Vector3.new(v6[7], v6[8], 0)
		local v7

		if dive.block then
			v7 = Vector3.new(vector3.X, math.max(vector3.Y - 4, 0.3), 0)
		else
			v7 = Vector3.new(vector3.X - math.min(math.max(vector3.X, 0) * 0.6, 4.2), math.max(vector3.Y - 3.8, 0.3), 0)
		end

		rows[k] = {
			Vector3.new(v6[1], v6[2], 0),
			Vector3.new(v6[3], v6[4], 0),
			Vector3.new(v6[5], v6[6], 0),
			vector3,
			v7
		}
	end

	table.insert(v2, { power = dive.power, lift = dive.lift, block = dive.block, rows = rows })
end

local v6 = v2[1]

for _, v7 in v2 do
	if v7.block and (not v6.block or v7.lift > v6.lift) then
		v6 = v7
	end
end

local v7 = {}
local v8 = 0

for _, v9 in v2 do
	for k, row in v9.rows do
		v7[k] = math.max(v7[k] or 0, row[1].X, row[2].X, row[3].X)
		v8 = math.max(v8, row[1].Y, row[2].Y)
	end
end

for i = 2, #v7 do
	v7[i] = math.max(v7[i], v7[i - 1])
end

local function segmentGap(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3) -- 6 equivalent calls inferred from this helper
	local vector = vector3_3 - vector3_2
	local dot = vector:Dot(vector)
	return (vector3 - (vector3_2 + vector * (not (dot > 1e-9) and 0 or math.clamp((vector3 - vector3_2):Dot(vector) / dot, 0, 1)))).Magnitude
end

local function gapTo(p, p2: number, vector3: Vector3)
	local rows = p.rows
	local v9 = math.clamp(p2 / Reach.STEP, 0, #rows - 1)
	local v10 = math.floor(v9)
	local v11 = v9 - v10
	local row = rows[v10 + 1]
	local row2 = rows[math.min(v10 + 2, #rows)]
	local lerped = row[1]:Lerp(row2[1], v11)
	local lerped2 = row[2]:Lerp(row2[2], v11)
	local lerped3 = row[3]:Lerp(row2[3], v11)
	local lerped4 = row[4]:Lerp(row2[4], v11)
	local lerped5 = row[5]:Lerp(row2[5], v11)
	local v12 = math.min((vector3 - lerped).Magnitude, (vector3 - lerped2).Magnitude) - Config.HandReach
	local v13 = segmentGap(vector3, lerped, lerped3) - Config.ArmReach -- inferred equivalent call
	local v14 = math.min(v12, v13, segmentGap(vector3, lerped2, lerped3) - Config.ArmReach) -- inferred equivalent call
	local v15 = segmentGap(vector3, lerped3, lerped4) - Config.BodyReach -- inferred equivalent call
	return (math.min(v14, v15, segmentGap(vector3, lerped4, lerped5) - Config.LegReach)) -- inferred equivalent call
end

local function score(p, p2: number) -- 2 equivalent calls inferred from this helper
	return math.max(p2, -Config.Comfort) + Config.PowerCost * p.power + Config.LiftCost * p.lift
end

local function shuffled(p: number, value: number) -- 4 equivalent calls inferred from this helper
	local shuffleSpeed = Config.ShuffleSpeed
	local shuffleAccel = Config.ShuffleAccel
	local v9 = math.clamp(value, -shuffleSpeed, shuffleSpeed)
	local v10 = (shuffleSpeed - v9) / shuffleAccel

	if p <= v10 then
		return v9 * p + 0.5 * shuffleAccel * p * p
	end

	return v9 * v10 + 0.5 * shuffleAccel * v10 * v10 + shuffleSpeed * (p - v10)
end

local function offPlane(p: number) -- 4 equivalent calls inferred from this helper
	return (math.max(math.abs(p) - Config.MeetDepth, 0))
end

local function beyond(p: number, p2: number, p3: number, p4: number, value: number): boolean
	if v8 + Config.HandReach < p2 then
		return true
	end

	local v9 = math.clamp(math.floor(p4 / Reach.STEP) + 2, 1, #v7)
	local v10 = math.sqrt(p * p + offPlane(p3) ^ 2) -- inferred equivalent call
	return math.max(shuffled(p4, value), 0) + v7[v9] + Config.HandReach < v10 -- inferred equivalent call
end

local Keeper = {}
Keeper.__index = Keeper

function Keeper.new(goal)
	local object2 = setmetatable({}, Keeper)
	object2.goal = goal
	object2.out = Vector3.new(-goal.side, 0, 0)
	object2.rng = Random.new()
	local params = World.params()
	local v9 = World.get().groundY - params.radius
	local setAt = Vector3.new(goal.lineX, v9, goal.z) + object2.out * Config.DepthFar

	local bot = MannequinCharacters.spawnBot(
		goal.team .. "AIGoalie",
		MannequinRig.keeperColors(goal.team),
		setAt,
		object2.out
	)
	bot:SetAttribute("Team", goal.team)
	bot:SetAttribute("Role", "Goalkeeper")
	bot:SetAttribute("AIGoalie", true)
	object2.model = bot
	object2.root = bot:FindFirstChild("Root")
	object2.cm = bot:FindFirstChildOfClass("ControllerManager")
	object2.collider = bot:FindFirstChild("Collider")

	local parts = {}

	for _, childName in MannequinRig.PARTS do
		local part = bot:FindFirstChild(childName)

		if part and part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end

	object2.limbs = parts

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = parts
	raycastParams.CollisionGroup = "Ball"
	raycastParams.RespectCanCollide = false
	object2.cast = raycastParams
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.FilterDescendantsInstances = parts
	overlapParams.CollisionGroup = "Ball"
	overlapParams.RespectCanCollide = false
	object2.overlap = overlapParams

	local limbHalf = {}
	local limbReach = {}

	for k, v10 in parts do
		limbHalf[k] = v10.Size / 2
		limbReach[k] = v10.Size.Magnitude / 2
	end

	object2.limbHalf = limbHalf
	object2.limbReach = limbReach
	object2.poses = {}
	object2.drawnNear = {}
	object2.poseSpread = 0
	object2.early = Config.SeenLate[1]
	object2.late = Config.SeenLate[2]
	object2.lateAt = -1e999

	object2.ev = nil
	object2.path = nil
	object2.readyAt = 0
	object2.setAt = setAt
	object2.swept = now() -- inferred equivalent call
	object2.ignoreUntil = -1e999
	object2.aim = nil

	object2.mode = "guard"
	object2.act = {}
	object2.clearActAt = nil
	object2.sliding = false
	object2.slideReadyAt = 0
	object2.smotherLast = nil
	object2.punchShown = nil
	object2:_setAct("", 0)
	return object2
end

function Keeper.alive(p): boolean
	return p.model.Parent ~= nil
end

function Keeper.destroy(p)
	if p.mode ~= "guard" then
		local part = ballPart() -- inferred equivalent call

		if part then
			PossessionService.keeperRelease(
				p.model,
				part.Position,
				Vector3.new(0, 0, 0),
				Vector3.new(0, 0, 0),
				now(), -- inferred equivalent call
				"lost"
			)
		end
	end

	Smother.set(p.model, nil)
	p.model:Destroy()
end

function Keeper:id()
	local dribbleId = self.model:GetAttribute("DribbleId")
	return if type(dribbleId) == "number" then dribbleId else 0
end

function Keeper:_predict(p)
	local v9 = World.get()
	local v10 = { groundY = v9.groundY, frames = {}, bodies = {} }
	local params = World.params()
	local flight = World.FLIGHT
	local v11 = BallSim.fromEvent(flight, p, v9.groundY)
	local ts = { v11.t }
	local pos = { v11.pos }
	local step = BallSim.STEP

	for _ = 1, math.ceil(Config.Horizon / step) do
		if BallSim.resting(v11, flight) then
			break
		end

		v11 = BallSim.step(flight, v11, step, params, v10, false, step * BallSim.BODY_EVERY, nil)
		table.insert(ts, v11.t)
		table.insert(pos, v11.pos)
	end

	local goal = self.goal
	local v12 = v9.groundY - params.radius
	local onTarget = false

	for i = 1, #pos - 1 do
		local v13 = (pos[i].X - goal.lineX) * goal.side
		local v14 = (pos[i + 1].X - goal.lineX) * goal.side

		if v13 < 0 and v14 >= 0 then
			local lerped = pos[i]:Lerp(pos[i + 1], v13 / (v13 - v14))
			local onTargetMargin = Config.OnTargetMargin

			if math.abs(lerped.Z - goal.z) < goal.halfWidth + onTargetMargin then
				onTarget = lerped.Y - v12 < goal.height + onTargetMargin
			else
				onTarget = false
			end

			break
		end
	end

	local v13 = flat(p.vel) -- inferred equivalent call
	local vector

	if v13.Magnitude > 5 and v13.Unit:Dot(self.out) < -0.2 then
		vector = -v13.Unit
	else
		vector = self.out
	end

	if vector:Dot(self.out) < 0.3 then
		vector = (vector + self.out * (0.3 - vector:Dot(self.out))).Unit
	end

	self.path = {
		ts = ts,
		ps = pos,
		onTarget = onTarget,
		face = vector,
		distance = flat(pos[1] - Vector3.new(goal.lineX, 0, goal.z)).Magnitude -- inferred equivalent call
	}
end

function Keeper:_pathAt(p: number)
	local path = self.path

	if not path then
		return nil
	end

	local ts = path.ts
	local ps = path.ps
	local count = #ts

	if p < ts[1] or ts[count] < p then
		return nil
	end

	local v9 = math.clamp(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1, (math.max(count - 1, 1)))

	if count == 1 then
		return ps[1]
	end

	local v10 = math.clamp((p - ts[v9]) / (ts[v9 + 1] - ts[v9]), 0, 1)
	return ps[v9]:Lerp(ps[v9 + 1], v10)
end

function Keeper:_read(p: number)
	local ev

	if BallService.running() then
		ev = BallService.current()
	end

	if ev then
		if ev == self.ev then
			local sample, vel, spin = BallService.sample(p)
			local pathAt = self:_pathAt(p)

			if not pathAt or (sample - pathAt).Magnitude > 0.5 then
				local path = self.path
				self:_predict({
					t = p,
					pos = sample,
					vel = vel,
					spin = spin,
					kind = "path",
					n = 0
				})

				if path then
					self.path.onTarget = self.path.onTarget or path.onTarget
					self.path.catch = path.catch
					self.path.punch = path.punch
					self.path.distance = path.distance
					self.path.claim = path.claim
				end
			end
		else
			self.ev = ev
			self:_punchOff()
			local v9 = Config.Reaction
			local setFor = self.setFor

			if
				setFor
				and ev.by ~= self:id()
				and flat(ev.pos - setFor.at).Magnitude <= Config.SetNear -- inferred equivalent call
				and ev.t >= setFor.t - Config.SetEarly
				and ev.t <= setFor.t + Config.SetLate
			then
				v9 = Config.ReactionSet
			end

			self.setFor = nil
			self.readyAt = ev.t + self.rng:NextNumber(v9[1], v9[2])
			local part = ballPart() -- inferred equivalent call
			local v10 = if part then part.Position else ev.pos
			self.setAt = self:_spotFor(v10)

			if p - ev.t < 0.5 then
				self:_predict(ev)
			else
				local sample, vel, spin = BallService.sample(p)
				self:_predict({
					t = p,
					pos = sample,
					vel = vel,
					spin = spin,
					kind = "path",
					n = 0
				})
			end

			local shotPace = paceOf(ev)
			self.shotPace = shotPace
			self.paceLate = not (shotPace < 1 and self.path) and 0 or self:_paceLate(ev, shotPace)
			self.readyAt += self.paceLate
		end
	else
		self.ev = nil
		self.path = nil
	end
end

function Keeper:_paceLate(p, p2: number)
	local path = self.path
	local setAt = self.setAt

	if not path or typeof(setAt) ~= "Vector3" or not (p2 > 0 and p2 < 1) then
		return 0
	end

	local goal = self.goal
	local v9 = flat(setAt) -- inferred equivalent call
	local v10 = 1e999
	local v11 = nil

	for k, v12 in path.ps do
		local magnitude = (flat(v12) - v9).Magnitude -- inferred equivalent call

		if magnitude < v10 then
			v11 = path.ts[k]
			v10 = magnitude
		end

		if (v12.X - goal.lineX) * goal.side >= 0 then
			break
		end
	end

	if v11 then
		return math.max(v11 - p.t, 0) * (1 - p2)
	end

	return 0
end

function Keeper:_meet(p: number, vector3: Vector3)
	local path = self.path

	if not (path and path.onTarget) then
		return nil, nil
	end

	local ts = path.ts
	local ps = path.ps
	local goal = self.goal
	local face = path.face

	for i = math.max(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1), #ps - 1 do
		local v9 = ps[i]
		local v10 = ps[i + 1]
		local v11 = (v9 - vector3):Dot(face) - Config.MeetAhead
		local v12 = (v10 - vector3):Dot(face) - Config.MeetAhead

		if v11 > 0 and v12 <= 0 then
			local v13 = v11 / (v11 - v12)
			local lerped = v9:Lerp(v10, v13)

			if math.abs(lerped.Z - goal.z) <= goal.halfWidth + Config.MeetWide then
				return ts[i] + (ts[i + 1] - ts[i]) * v13, lerped
			end
		end

		local v13 = (v9.X - goal.lineX) * goal.side
		local v14 = (v10.X - goal.lineX) * goal.side

		if v13 < 0 and v14 >= 0 then
			local v15 = v13 / (v13 - v14)
			return ts[i] + (ts[i + 1] - ts[i]) * v15, v9:Lerp(v10, v15)
		end
	end

	return nil, nil
end

function Keeper:_spotFor(vector3: Vector3)
	local goal = self.goal
	local out = self.out
	local v9 = World.get().groundY - World.params().radius
	local vector3_2 = Vector3.new(goal.lineX, v9, goal.z)
	local v10 = flat(vector3 - vector3_2) -- inferred equivalent call
	local magnitude = v10.Magnitude
	local vector

	if magnitude > 1 then
		vector = v10 / magnitude
	else
		vector = out
	end

	if vector:Dot(out) < 0.35 then
		local v11 = flat(vector - out * vector:Dot(out)) -- inferred equivalent call
		local v12 = not (v11.Magnitude > 0.001) and Vector3.new(0, 0, 0) or v11.Unit
		vector = out * 0.35 + v12 * 0.9367496997597597
	end

	local v11 = lerp( -- inferred equivalent call
		Config.DepthNear,
		Config.DepthFar,
		math.clamp((magnitude - Config.NearBall) / (Config.FarBall - Config.NearBall), 0, 1)
	)
	local v12 = vector3_2 + vector * (v11 / vector:Dot(out))
	local v13 = goal.halfWidth - Config.PostInset
	local v14 = math.clamp(v12.Z - goal.z, -v13, v13)

	local v15 = (goal.lineX - vector3.X) * goal.side
	local v16 = math.abs(vector3.Z - goal.z)

	if v15 <= 0.5 then
		v11 = Config.DepthTight
	elseif v16 > 0.001 then
		v11 = math.clamp(math.abs(v14) * v15 / v16, Config.DepthTight, v11)
	end

	return (Vector3.new(goal.lineX - goal.side * v11, v9, goal.z + v14))
end

function Keeper:_faceFor(vector3: Vector3)
	local out = self.out
	local v9 = flat(vector3 - self.root.Position) -- inferred equivalent call

	if v9.Magnitude < 0.001 then
		return out
	end

	local unit = v9.Unit

	if unit:Dot(out) >= math.cos(Config.FaceWide) then
		return unit
	end

	local v10 = unit - out * unit:Dot(out)
	local v11

	if v10.Magnitude > 0.001 then
		v11 = v10.Unit
	else
		v11 = out:Cross(Vector3.new(0, 1, 0))
	end

	return out * math.cos(Config.FaceWide) + v11 * math.sin(Config.FaceWide)
end

function Keeper:_move(movingDirection: Vector3, baseMoveSpeed: number, vector3: Vector3)
	local cm = self.cm
	local groundSensor = self.root:FindFirstChild("GroundSensor")
	cm.ActiveController = cm:FindFirstChild(groundSensor and groundSensor.SensedPart and "GroundController" or "AirController")
	cm.BaseMoveSpeed = baseMoveSpeed
	cm.MovingDirection = movingDirection
	local v9 = flat(vector3) -- inferred equivalent call

	if v9.Magnitude > 0.001 then
		cm.FacingDirection = v9.Unit
	end
end

local function cross2(vector2: Vector2, vector2_2: Vector2) -- 3 equivalent calls inferred from this helper
	return vector2.X * vector2_2.Y - vector2.Y * vector2_2.X
end

local function pointGap2(vector2: Vector2, vector2_2: Vector2, vector2_3: Vector2) -- 4 equivalent calls inferred from this helper
	local vector = vector2_3 - vector2_2
	local dot = vector:Dot(vector)
	return (vector2 - (vector2_2 + vector * (not (dot > 1e-9) and 0 or math.clamp((vector2 - vector2_2):Dot(vector) / dot, 0, 1)))).Magnitude
end

local function segmentsGap(vector2: Vector2, vector2_2: Vector2, vector2_3: Vector2, vector2_4: Vector2)
	local v9 = vector2_2 - vector2
	local v10 = vector2_4 - vector2_3
	local v11 = cross2(v9, v10) -- inferred equivalent call

	if math.abs(v11) > 1e-9 then
		local v12 = cross2(vector2_3 - vector2, v10) / v11 -- inferred equivalent call
		local v13 = cross2(vector2_3 - vector2, v9) / v11 -- inferred equivalent call

		if v12 >= 0 and v12 <= 1 and v13 >= 0 and v13 <= 1 then
			return 0
		end
	end

	return (math.min(
		pointGap2(vector2, vector2_3, vector2_4), -- inferred equivalent call
		pointGap2(vector2_2, vector2_3, vector2_4), -- inferred equivalent call
		pointGap2(vector2_3, vector2, vector2_2), -- inferred equivalent call
		pointGap2(vector2_4, vector2, vector2_2) -- inferred equivalent call
	))
end

function Keeper:_via(vector3: Vector3)
	local goal = self.goal
	local side = goal.side
	local position = self.root.Position

	local v9 = (goal.lineX - position.X) * side
	local collider = self.collider
	local v10 = (not collider and 1.05 or collider.Size.Y / 2) + Config.PostRadius + Config.FrameRoom
	local v11 = v10 + Config.FrameAhead

	if v11 - 0.4 <= v9 then
		return vector3, false
	end

	local v12 = position.Z - goal.z
	local v13 = goal.halfWidth + Config.PostRadius
	local netDepth = Config.NetDepth
	local vector2 = Vector2.new(v9, v12)
	local vector2_2 = Vector2.new((goal.lineX - vector3.X) * side, vector3.Z - goal.z)
	local vector2_3 = Vector2.new(0, -v13)
	local vector2_4 = Vector2.new(0, v13)
	local vector2_5 = Vector2.new(-netDepth, -v13)
	local vector2_6 = Vector2.new(-netDepth, v13)

	if
		v10 <= segmentsGap(vector2, vector2_2, vector2_3, vector2_5)
		and v10 <= segmentsGap(vector2, vector2_2, vector2_4, vector2_6)
		and v10 <= segmentsGap(vector2, vector2_2, vector2_5, vector2_6)
	then
		return vector3, false
	end

	local v14 = v12 >= 0 and 1 or -1
	local v15

	if math.abs(v12) < v13 and -netDepth < v9 then
		v15 = math.clamp(v12, -(v13 - v10), v13 - v10)
	elseif math.abs(v12) < v13 + v10 and v9 <= -netDepth then
		v15 = v14 * (v13 + v11)
		v11 = v9
	else
		v15 = v14 * (v13 + v11)
	end

	return Vector3.new(goal.lineX - side * v11, vector3.Y, goal.z + v15), true
end

function Keeper:_wayTo(vector3: Vector3, value: number?)
	local v9, v10 = self:_via(vector3)
	local v11 = flat(v9 - self.root.Position) -- inferred equivalent call
	local magnitude = v11.Magnitude

	if v10 then
		if magnitude > 0.001 then
			return v11.Unit
		end

		return Vector3.new(0, 0, 0)
	elseif magnitude > 0.3 then
		return v11.Unit * math.clamp(magnitude / Config.ArriveRadius, value or 0, 1)
	else
		return Vector3.new(0, 0, 0)
	end
end

function Keeper:_goTo(vector3: Vector3, vector3_2: Vector3)
	local v9

	if flat(vector3 - self.root.Position).Magnitude > Config.RunBeyond then -- inferred equivalent call
		v9 = Config.RunSpeed
	else
		v9 = Config.MoveSpeed
	end

	self:_move(self:_wayTo(vector3), v9, vector3_2)
end

function Keeper:_plan(p: number, p2: number, p3: number, value: number, p4: number, p5: number?)
	local v9 = v2[1]
	local v10 = offPlane(p4) -- inferred equivalent call
	local v11 = math.sqrt(p * p + v10 * v10)
	local total = 0
	local v12 = 1e999
	local v13 = 1e999
	local minValue = 1e999
	local v14 = 1e999
	local v15 = 0

	while total <= p3 + 1e-6 do
		local v16

		if v11 > 1e-6 then
			v16 = 1 - math.min(shuffled(total, value), v11) / v11 -- inferred equivalent call
		else
			v16 = 0
		end

		local vector3 = Vector3.new(p * v16, p2, v10 * v16)

		for _, v17 in v2 do
			local v18 = gapTo(v17, p3 - total, vector3)
			local v19 = score(v17, v18) -- inferred equivalent call

			if total == 0 and v19 < v12 then
				v14 = v18
				v9 = v17
				v12 = v19
			end

			if v19 < v13 then
				v15 = total
				v13 = v19
			end

			minValue = math.min(minValue, v18)
		end

		total += p5 or Reach.STEP
	end

	return v9, v14, v12, v13, v15, minValue
end

local function needed(p: number, p2: number, p3: number, p4: number)
	local vector3 = Vector3.new(p, p2, offPlane(p4)) -- inferred equivalent call
	local v9 = nil

	for _, v10 in v2 do
		if v10.block or not (gapTo(v10, p3, vector3) <= 0) then
			continue
		end

		local v11 = v10.power + Config.HighCost * v10.lift

		if not v9 or v11 < v9 then
			v9 = v11
		end
	end

	return v9
end

function Keeper:_save(p: number, p2: number, vector3: Vector3)
	local root = self.root
	local path = self.path
	local face = path.face
	local unit = face:Cross(Vector3.new(0, 1, 0)).Unit
	local v9 = World.get().groundY - World.params().radius
	local vector3_2 = Vector3.new(root.Position.X, v9, root.Position.Z)
	local v10 = 0
	local v11 = 0
	local v12 = 0
	local v13 = 0
	local v14 = 0
	local v15 = unit

	local function meetAt(vector3_3: Vector3, p3: number)
		local dot = (vector3_3 - vector3_2):Dot(unit)
		local v16 = dot >= 0 and 1 or -1
		local v17 = math.abs(dot)
		local v18 = vector3_3.Y - v9
		local v19 = (vector3_3 - vector3_2):Dot(face) - Config.MeetAhead
		local v20 = math.max(p3 - p, 0)
		v10 = v17
		v11 = v18
		v12 = v19
		v13 = v20
		v14 = root.AssemblyLinearVelocity:Dot(unit) * v16
		v15 = unit * v16
	end

	local function atBody(vector3_3: Vector3, p3: number): boolean
		local v16 = math.max(-(v12 + Config.MeetAhead), 0)
		local v17 = math.sqrt(v10 * v10 + v16 * v16)

		if v11 > Config.BlockHeight then
			return false
		end

		if v17 - math.max(shuffled(v13, v14), 0) > Config.BlockAcross * 0.8 then -- inferred equivalent call
			return false
		end

		local v18 = v15 * v10 - face * v16
		self:_move(
			not (v17 > 0.001) and Vector3.new(0, 0, 0) or v18.Unit * math.clamp(v17 / 1.5, 0, 1),
			Config.ShuffleSpeed,
			face
		)
		self:_punchPlan(p, p3, vector3_3)
		return true
	end

	meetAt(vector3, p2)

	if atBody(vector3, p2) then
		return
	end

	local bodySooner, v16 = self:_bodySooner(p, p2, vector3_2)

	if bodySooner and v16 then
		meetAt(v16, bodySooner)

		if atBody(v16, bodySooner) then
			return
		end

		meetAt(vector3, p2)
	end

	local v17, v18, v19, v20, v21, v22 = self:_plan(v10, v11, v13, v14, v12)

	if v22 > 0 then
		local meetSooner, v23 = self:_meetSooner(p, p2, vector3_2)

		if meetSooner and v23 then
			meetAt(v23, meetSooner)

			if atBody(v23, meetSooner) then
				return
			end

			v17, v18, v19, v20, v21 = self:_plan(v10, v11, v13, v14, v12)
		end
	end

	self:_punchOff()
	local v23 = offPlane(v12) -- inferred equivalent call

	if v17.block then
		v17 = v6
		local v24 = v13
		v18 = gapTo(v17, v24, Vector3.new(v10, v11, v23))
	end

	if v21 > 0 and v20 < v19 - Config.WaitGain or v17.block and Config.BlockLatest < v13 then
		local v24

		if path.distance >= Config.SureFrom then
			v24 = Config.RunSpeed
		else
			v24 = Config.ShuffleSpeed
		end

		local v25 = v15 * v10 + face * (math.sign(v12) * v23)
		local v26 = if v25.Magnitude > 0.001 then v25.Unit else v15
		self:_move(v26 * (not v17.block and 1 or math.clamp(v25.Magnitude / 1.5, 0, 1)), v24, face)
	else
		local v24 = v10

		if v18 <= 0 and not v17.block then
			local v25 = needed(v10, v11, v13, v12) or v17.power + Config.HighCost * v17.lift
			local v26 = math.clamp((path.distance - Config.NearShot) / (Config.FarShot - Config.NearShot), 0, 1)
			local v27 = math.clamp(
				Config.SaveEasy - (Config.SaveEasy - Config.SaveHard) * math.clamp(v25, 0, 1) ^ Config.HardCurve + Config.DistantBonus * v26,
				0,
				1
			)

			if
				(path.distance >= Config.SureFrom and 1 or v27) < self.rng:NextNumber()
				and v10 - Config.MissShort > Config.BlockAcross
			then
				v24 = v10 - Config.MissShort
				local vector3_3 = Vector3.new(v24, v11, v23)
				local v28 = 1e999

				for _, v29 in v2 do
					if v29.block then
						continue
					end

					local v30 = score(v29, gapTo(v29, v13, vector3_3)) -- inferred equivalent call

					if not (v30 < v28) then
						continue
					end

					v17 = v29
					v28 = v30
				end
			end
		end

		self.aim = vector3_2 + v15 * v24 + face * (Config.MeetAhead + v12) + Vector3.new(0, 1, 0) * v11

		if Config.Debug then
			local model = self.model
			local v25 = v10
			local v26 = v11
			local v27 = v12
			local v28 = v13
			model:SetAttribute(
				"AIDebug",
				string.format(
					"along %.1f up %.1f ahead %.1f T %.2f dive %.2f/%.2f%s gap %.2f%s",
					v25,
					v26,
					v27,
					v28,
					v17.power,
					v17.lift,
					v17.block and " block" or "",
					v18,
					v24 == v10 and "" or " MISSED ON PURPOSE"
				)
			)
		end

		MannequinCharacters.dive(self.model, v17.block and Vector3.new(0, 0, 0) or v15, v17.power, v17.lift, face)

		local animator = MannequinCharacters.getAnimator(self.model)
		local v25 = animator and animator:getBody()

		if v25 and self.model:GetAttribute("BodyState") == "Diving" then
			v25.aim = self.aim
		end
	end
end

function Keeper:_bodySooner(p: number, p2: number, vector3: Vector3)
	local path = self.path
	local ts = path.ts
	local ps = path.ps
	local goal = self.goal
	local face = path.face
	local unit = face:Cross(Vector3.new(0, 1, 0)).Unit
	local v9 = World.get().groundY - World.params().radius
	local assemblyLinearVelocity = self.root.AssemblyLinearVelocity
	local v10 = math.max(math.round(Config.SoonerStep / BallSim.STEP), 1)

	for i = math.max(math.floor((p - ts[1]) / BallSim.STEP) + 2, 1), #ps, v10 do
		local v11 = ts[i]

		if p2 <= v11 then
			break
		end

		local v12 = ps[i]
		local vector = v12 - vector3
		local dot = vector:Dot(face)

		if not (math.abs(dot) <= Config.BlockAcross and v12.Y - v9 <= Config.BlockHeight) then
			continue
		end

		if not (math.abs(v12.Z - goal.z) <= goal.halfWidth + Config.MeetWide) then
			continue
		end

		local dot2 = vector:Dot(unit)
		local v13 = math.max(-dot, 0)
		local v14 = math.sqrt(dot2 * dot2 + v13 * v13)
		local v15 = assemblyLinearVelocity:Dot(unit) * (dot2 >= 0 and 1 or -1)

		if v14 - math.max(shuffled(v11 - p, v15), 0) <= Config.BlockAcross * 0.8 then -- inferred equivalent call
			return v11, v12
		end
	end

	return nil, nil
end

function Keeper:_meetSooner(p: number, p2: number, vector3: Vector3)
	local path = self.path
	local sooner = path.sooner

	if sooner and p < sooner.upTo and (sooner.t == nil or p < sooner.t) then
		return sooner.t, sooner.at
	end

	local ts = path.ts
	local ps = path.ps
	local goal = self.goal
	local face = path.face
	local unit = face:Cross(Vector3.new(0, 1, 0)).Unit
	local v9 = World.get().groundY - World.params().radius
	local assemblyLinearVelocity = self.root.AssemblyLinearVelocity

	local v10 = {}

	for i = math.max(math.floor((p - ts[1]) / BallSim.STEP) + 2, 1), #ps do
		if p2 <= ts[i] then
			break
		end

		local v11 = ps[i]

		if not (math.abs(v11.Z - goal.z) <= goal.halfWidth + Config.MeetWide and (goal.lineX - v11.X) * goal.side >= 0) then
			continue
		end

		table.insert(v10, i)
	end

	local v11 = math.max(#v10 / Config.SoonerLooks, 1)
	local total = 1
	local v12 = nil
	local at = nil

	while total <= #v10 do
		local v13 = v10[math.floor(total)]
		total += v11
		local v14 = ts[v13]
		local v15 = ps[v13]
		local vector = v15 - vector3
		local dot = vector:Dot(unit)
		local v16 = dot >= 0 and 1 or -1
		local v17 = math.abs(dot)
		local v18 = v15.Y - v9
		local v19 = vector:Dot(face) - Config.MeetAhead
		local v20 = v14 - p
		local v21 = assemblyLinearVelocity:Dot(unit) * v16

		if beyond(v17, v18, v19, v20, v21) then
			continue
		end

		local _, _, _, _, _, v22 = self:_plan(v17, v18, v20, v21, v19, Reach.STEP * 2)

		if v22 <= 0 then
			at = v15
			v12 = v14
			break
		end
	end

	path.sooner = {
		t = v12,
		at = at,
		upTo = p + Config.SoonerEvery
	}
	return v12, at
end

function Keeper:_under(p: number, p2: number, vector3: Vector3): boolean
	local v9 = World.get().groundY - World.params().radius

	if vector3.Y - v9 <= Config.HighReach or p2 - p <= Config.BlockLatest + 0.1 then
		return false
	end

	local path = self.path
	local ts = path.ts
	local ps = path.ps
	local goal = self.goal
	local face = path.face
	local root = self.root
	local vector3_2 = Vector3.new(root.Position.X, v9, root.Position.Z)
	local v10 = nil
	local v11 = nil
	local v12 = nil
	local v13 = nil
	local v14 = 1e999

	for i = math.max(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1), #ps do
		local v15 = ps[i]
		local v16 = Vector3.new(v15.X, v9, v15.Z) - face * Config.MeetAhead

		if (goal.lineX - v16.X) * goal.side < Config.LineStand then
			break
		end

		if (v16 - vector3_2).Magnitude / Config.RunSpeed + Config.BackLead <= ts[i] - p then
			local v17 = v15.Y - v9

			if v17 <= Config.BlockHeight then
				v13 = v16
				v10 = v13
				break
			end

			if not v11 and v17 <= Config.HighReach then
				v11 = v16
			end

			if v17 < v14 then
				v14 = v17
				v13 = v16
				v12 = v13
			else
				v13 = v16
			end
		else
			v13 = v16
		end
	end

	if v10 then
		v13 = v10
	elseif v11 then
		v13 = v11
	elseif v12 then
		v13 = v12
	elseif not (path.distance >= Config.SureFrom) then
		v13 = nil
	end

	if not v13 or (v13 - vector3_2).Magnitude < Config.ArriveRadius * 0.25 then
		return false
	end

	self:_punchOff()
	self:_move(self:_wayTo(v13, 0.2), Config.RunSpeed, face)
	return true
end

function Keeper:_saving()
	local path = self.path
	local v9

	if path == nil then
		return self.model:GetAttribute("BodyState") ~= "Animated"
	end

	v9 = path.onTarget

	if not v9 then
		if path.claim == nil then
			return self.model:GetAttribute("BodyState") ~= "Animated"
		end

		return true
	end

	return v9
end

function Keeper:_jumping(): boolean
	local animator = MannequinCharacters.getAnimator(self.model)
	local v9 = animator and animator:getBody()
	return v9 ~= nil and v9.mode == "Block" and not v9.landed
end

function Keeper:_touch(swept: number, vector3: Vector3, vector3_2: Vector3, vector: Vector3, vector3_3: Vector3, p, vector3_4: Vector3, p2): boolean
	local vector2 = vector3_2 - vector3_4
	local dot = vector2:Dot(vector3_3)

	if -Config.SoftMinSpeed < dot then
		return false
	end

	local radius = World.params().radius
	local out = self.out

	local v9 = paceOf(p2)
	local v10

	if v9 < 1 then
		v10 = vector3_2 / v9 - vector3_4
	else
		v10 = vector2
	end

	if self:_saving() and self:_catches(v10) and PossessionService.keeperTake(self.model) then
		self:_caught(swept, vector3)
		return true
	end

	local v11 = World.get().groundY - radius

	if
		not self:_saving()
		and not self:_ownBall(p2, swept)
		and vector3.Y - v11 <= Config.GatherHeight
		and vector3_2.Magnitude / v9 <= Config.GatherSpeed
		and self:_mayHandle(vector3)
		and PossessionService.keeperTake(self.model)
	then
		self:_caught(swept, vector3)
		return true
	end

	local path = self.path
	local v12, v13

	if self:_saving() and p and v3[p.Name] and path and path.claim and self:_jumping() then
		local rng = self.rng
		local v14 = vector3.Z - self.goal.z
		local wide

		if math.abs(v14) > 1 then
			wide = math.sign(v14)
		elseif math.abs(vector3_2.Z) > 1 then
			wide = math.sign(vector3_2.Z)
		else
			wide = rng:NextNumber() < 0.5 and -1 or 1
		end

		local v15 = {
			wide = wide,
			turn = rng:NextNumber(-Config.PunchTurn, Config.PunchTurn)
		}

		local number = rng:NextNumber(Config.PunchKeep[1], Config.PunchKeep[2])
		v12 = self:_punchDir(v15) * math.clamp(
			v10.Magnitude * number + Config.PunchAdd,
			Config.PunchSpeed[1],
			Config.PunchSpeed[2]
		)
		v13 = vector * Config.PunchSpin
	elseif self:_saving() and p and v3[p.Name] then
		local rng = self.rng
		local goal = self.goal
		local number = rng:NextNumber(Config.ParryKeep[1], Config.ParryKeep[2])
		local v14 = math.clamp(v10.Magnitude * number, Config.ParrySpeed[1], Config.ParrySpeed[2])
		local v15 = vector3.Z - goal.z
		local v16

		if math.abs(v15) > 1 then
			v16 = math.sign(v15)
		elseif math.abs(vector3_2.Z) > 1 then
			v16 = math.sign(vector3_2.Z)
		else
			v16 = rng:NextNumber() < 0.5 and -1 or 1
		end

		local v17 = vector3.Y - (World.get().groundY - radius) > Config.HighBall
		local v18 = out * Config.ParryOut + Vector3.new(0, 0, 1) * (v16 * Config.ParryWide)
		local v19

		if v17 then
			v19 = Config.ParryUpHigh
		else
			v19 = Config.ParryUp
		end

		local unit = (v18 + Vector3.new(0, 1, 0) * v19).Unit
		local v20 = vector2 - vector3_3 * (2 * dot)

		if v20.Magnitude > 0.001 then
			unit = (unit * (1 - Config.ParryBounce) + v20.Unit * Config.ParryBounce).Unit
		end

		if unit:Dot(out) < 0.3 then
			unit = (unit + out * (0.3 - unit:Dot(out))).Unit
		end

		v12 = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), rng:NextNumber(-Config.ParryTurn, Config.ParryTurn)) * unit * v14
		v13 = vector * Config.ParrySpin
	elseif self:_saving() then
		local rng = self.rng
		local v14 = flat(vector3_3) -- inferred equivalent call
		local vector4

		if v14.Magnitude > 0.001 then
			vector4 = v14.Unit
		else
			vector4 = out
		end

		if vector4:Dot(out) < Config.BlockOut then
			vector4 = (vector4 + out * (Config.BlockOut - vector4:Dot(out))).Unit
		end

		local unit = (vector4 + Vector3.new(0, 1, 0) * math.clamp(vector3_3.Y, Config.BlockUp[1], Config.BlockUp[2])).Unit
		local v15 = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), rng:NextNumber(-Config.ParryTurn, Config.ParryTurn)) * unit
		local number = rng:NextNumber(Config.BlockKeep[1], Config.BlockKeep[2])
		v12 = v15 * math.clamp(v10.Magnitude * number, Config.BlockSpeed[1], Config.BlockSpeed[2])
		v13 = vector * Config.BlockSpin
	else
		local v14 = -(1 + Config.SoftBounce) * dot
		local v15 = -(vector2 - vector3_3 * dot + vector:Cross(-vector3_3 * radius)) / 3.5
		local v16 = Config.SoftFriction * v14

		if v16 < v15.Magnitude then
			v15 = not (v15.Magnitude > 1e-9) and Vector3.new(0, 0, 0) or v15.Unit * v16
		end

		v12 = vector3_2 + vector3_3 * v14 + v15
		v13 = vector + (-vector3_3 * radius):Cross(v15) / (0.4 * radius * radius)
	end

	BallService.free(
		swept,
		vector3 + vector3_3 * 0.02,
		v12,
		v13,
		"body",
		self:id(),
		type(p2.pid) ~= "number" and 0 or p2.pid
	)
	self.ignoreUntil = swept + Config.IgnoreAfter
	self.swept = swept
	return true
end

function Keeper:_colliderHit(vector3: Vector3, vector3_2: Vector3, p: number)
	local collider = self.collider

	if not collider or self.model:GetAttribute("BodyState") ~= "Animated" then
		return nil, nil
	end

	local position = collider.Position
	local v9 = collider.Size.X / 2
	local v10 = collider.Size.Y / 2 + p
	local vector = flat(vector3 - position) -- inferred equivalent call
	local vector2 = flat(vector3_2 - vector3) -- inferred equivalent call
	local dot = vector2:Dot(vector2)
	local v11 = 2 * vector:Dot(vector2)
	local v12 = vector:Dot(vector) - v10 * v10
	local v13

	if v12 <= 0 then
		v13 = 0
	else
		if dot < 1e-9 then
			return nil, nil
		end

		local v14 = v11 * v11 - 4 * dot * v12

		if v14 < 0 then
			return nil, nil
		end

		v13 = (-v11 - math.sqrt(v14)) / (2 * dot)

		if v13 < 0 or v13 > 1 then
			return nil, nil
		end
	end

	local lerped = vector3:Lerp(vector3_2, v13)
	local v14 = math.abs(lerped.Y - position.Y)

	if v9 + p * 0.5 < v14 then
		return nil, nil
	end

	local v15 = flat(lerped - position) -- inferred equivalent call

	if v15.Magnitude > 0.0001 then
		return v13, v15.Unit
	end

	return v13, -flat(vector3_2 - vector3).Unit -- inferred equivalent call
end

function Keeper:_seenLate()
	local now2 = os.clock()

	if not (now2 - self.lateAt >= 1) then
		return self.early, self.late
	end

	self.lateAt = now2
	local minValue = 1e999
	local maxValue = 0

	for _, v9 in Services.pings() do
		minValue = math.min(minValue, v9)
		maxValue = math.max(maxValue, v9)
	end

	local v9 = maxValue < minValue and 0 or minValue

	self.early = math.min(Config.SeenLate[1] + v9 / 2, Config.SeenLateMax)
	self.late = math.min(Config.SeenLate[2] + maxValue / 2, Config.SeenLateMax)

	return self.early, self.late
end

function Keeper:_keepPose(p: number)
	local poses = self.poses
	local pos = poses[#poses]

	if pos and p - pos.t < 1 / 90 then
		return
	end

	local cframes = table.create(#self.limbs)

	for k, limb in self.limbs do
		cframes[k] = limb.CFrame
	end

	local position = self.root.Position
	table.insert(poses, { t = p, root = position, cfs = cframes })
	local _, v9 = self:_seenLate()
	local v10 = p - v9 - 0.1

	while #poses > 2 and poses[1].t < v10 do
		table.remove(poses, 1)
	end

	local maxMagnitude = 0

	for _, pos2 in poses do
		maxMagnitude = math.max(maxMagnitude, (pos2.root - position).Magnitude)
	end

	self.poseSpread = maxMagnitude
end

function Keeper:_drawnHit(p: number, p2: number, vector3: Vector3, vector3_2: Vector3, p3)
	local poses = self.poses
	local seenLate, v9 = self:_seenLate()
	local v10 = p - v9
	local v11 = p2 - seenLate

	if p3.by == self:id() then
		v10 = math.max(v10, p3.t)
	end

	local v12 = nil
	local v13 = nil

	for k, pos in poses do
		if not (v10 <= pos.t and pos.t <= v11) then
			continue
		end

		v13 = k
		v12 = v12 or k
	end

	if not (v12 and v13) then
		return nil
	end

	local radius = World.params().radius
	local limbs = self.limbs
	local limbHalf = self.limbHalf
	local limbReach = self.limbReach

	local drawnNear = self.drawnNear
	table.clear(drawnNear)

	for i = v12, v13 do
		local pos = poses[i]

		if not (segmentGap(pos.root, vector3, vector3_2) <= 8 + radius) then -- inferred equivalent call
			continue
		end

		for k, cf in pos.cfs do
			if not (segmentGap(cf.Position, vector3, vector3_2) < limbReach[k] + radius) then -- inferred equivalent call
				continue
			end

			table.insert(drawnNear, i)
			table.insert(drawnNear, k)
		end
	end

	if #drawnNear == 0 then
		return nil
	end

	local function depth(p4: number, p5: number, p6: number)
		local pointToObjectSpace = poses[p4].cfs[p5]:PointToObjectSpace(vector3:Lerp(vector3_2, p6))
		local v14 = limbHalf[p5]
		return radius - (pointToObjectSpace - Vector3.new(
			math.clamp(pointToObjectSpace.X, -v14.X, v14.X),
			math.clamp(pointToObjectSpace.Y, -v14.Y, v14.Y),
			(math.clamp(pointToObjectSpace.Z, -v14.Z, v14.Z))
		)).Magnitude
	end

	local v14 = math.clamp(math.ceil((vector3_2 - vector3).Magnitude / 0.5), 1, 8)

	for i = 1, v14 do
		local v15 = 0
		local v16 = 0
		local v17 = 0

		for j = 1, #drawnNear, 2 do
			local v18 = depth(drawnNear[j], drawnNear[j + 1], i / v14)

			if not (v15 < v18) then
				continue
			end

			v16 = drawnNear[j]
			v17 = drawnNear[j + 1]
			v15 = v18
		end

		if v15 > 0 then
			local v18 = (i - 1) / v14
			local v19 = i / v14

			for _ = 1, 5 do
				local midpoint = (v18 + v19) / 2

				if depth(v16, v17, midpoint) > 0 then
					v19 = midpoint
				else
					v18 = midpoint
				end
			end

			local pos = poses[v16]
			local cf = pos.cfs[v17]
			local lerped = vector3:Lerp(vector3_2, v19)
			local pointToObjectSpace = cf:PointToObjectSpace(lerped)
			local v20 = limbHalf[v17]
			local vector3_3 = Vector3.new(
				math.clamp(pointToObjectSpace.X, -v20.X, v20.X),
				math.clamp(pointToObjectSpace.Y, -v20.Y, v20.Y),
				(math.clamp(pointToObjectSpace.Z, -v20.Z, v20.Z))
			)
			local v21 = pointToObjectSpace - vector3_3
			local magnitude = v21.Magnitude
			local nrm

			if magnitude > 0.0001 then
				nrm = cf:VectorToWorldSpace(v21 / magnitude)
			else
				nrm = flat(lerped - pos.root).Unit -- inferred equivalent call
			end

			if nrm ~= nrm then
				nrm = self.out
			end

			local v22 = poses[v16 + 1] or poses[v16 - 1]
			local vp

			if v22 and math.abs(v22.t - pos.t) > 0.0001 then
				vp = (v22.cfs[v17] * vector3_3 - cf * vector3_3) / (v22.t - pos.t)

				if vp.Magnitude > 60 then
					vp = vp.Unit * 60
				end
			else
				vp = Vector3.new(0, 0, 0)
			end

			return {
				f = v19,
				c = lerped + nrm * math.max(radius - magnitude, 0),
				nrm = nrm,
				part = limbs[v17],
				vp = vp
			}
		end
	end

	return nil
end

function Keeper:_contacts(swept: number)
	local v9

	if BallService.running() then
		v9 = BallService.current()
	end

	if not v9 then
		self.swept = swept
		return
	end

	local v10 = math.max(self.swept, v9.t, self.ignoreUntil)
	local v11 = swept + Config.LookAhead

	if v11 <= v10 then
		return
	end

	local root = self.root
	local radius = World.params().radius
	local v12, v13, v14 = BallService.sample(v10)
	local sample = BallService.sample(v11)
	local v15 = 12 + (sample - v12).Magnitude + self.poseSpread

	if v15 < (v12 - root.Position).Magnitude and v15 < (sample - root.Position).Magnitude then
		self.swept = swept
		return
	end

	for _, part in workspace:GetPartBoundsInRadius(v12, radius, self.overlap) do
		if not part:IsA("BasePart") then
			continue
		end

		local cframe = part.CFrame
		local pointToObjectSpace = cframe:PointToObjectSpace(v12)
		local halfSize = part.Size / 2
		local v16 = pointToObjectSpace - Vector3.new(
			math.clamp(pointToObjectSpace.X, -halfSize.X, halfSize.X),
			math.clamp(pointToObjectSpace.Y, -halfSize.Y, halfSize.Y),
			(math.clamp(pointToObjectSpace.Z, -halfSize.Z, halfSize.Z))
		)
		local magnitude = v16.Magnitude

		if not (magnitude < radius) then
			continue
		end

		local v17

		if magnitude > 0.0001 then
			v17 = cframe:VectorToWorldSpace(v16 / magnitude)
		else
			v17 = flat(v12 - root.Position).Unit -- inferred equivalent call
		end

		if v17 ~= v17 then
			v17 = self.out
		end

		if self:_touch(v10, v12 + v17 * (radius - magnitude), v13, v14, v17, part, part:GetVelocityAtPosition(v12), v9) then
			return
		end
	end

	local step = BallSim.STEP

	while v10 < v11 - 1e-6 do
		local v16 = math.min(v10 + step, v11)
		local sample2, v17, v18 = BallService.sample(v16)
		local v19 = sample2 - v12
		local v20 = nil
		local v21 = nil
		local instance = nil

		if v19.Magnitude > 0.0001 then
			local spherecast = workspace:Spherecast(v12, radius, v19, self.cast)

			if spherecast and spherecast.Instance:IsA("BasePart") then
				v20 = math.clamp(spherecast.Distance / v19.Magnitude, 0, 1)
				v21 = spherecast.Normal
				instance = spherecast.Instance
			end
		end

		local colliderHit, v22 = self:_colliderHit(v12, sample2, radius)

		if colliderHit and v22 and (not v20 or colliderHit < v20) then
			v21 = v22
			v20 = colliderHit
			instance = nil
		end

		local drawnHit = self:_drawnHit(v10, v16, v12, sample2, v9)

		if drawnHit and (not v20 or drawnHit.f < v20) then
			local f = drawnHit.f

			if self:_touch(
				v10 + (v16 - v10) * f,
				drawnHit.c,
				v13:Lerp(v17, f),
				v14:Lerp(v18, f),
				drawnHit.nrm,
				drawnHit.part,
				drawnHit.vp,
				v9
			) then
				return
			end
		end

		if v20 and v21 then
			local lerped = v12:Lerp(sample2, v20)
			local v23

			if instance then
				v23 = instance:GetVelocityAtPosition(lerped - v21 * radius)
			else
				v23 = root.AssemblyLinearVelocity
			end

			if self:_touch(
				v10 + (v16 - v10) * v20,
				lerped,
				v13:Lerp(v17, v20),
				v14:Lerp(v18, v20),
				v21,
				instance,
				v23,
				v9
			) then
				return
			end

			if drawnHit and v20 <= drawnHit.f then
				local f = drawnHit.f

				if self:_touch(
					v10 + (v16 - v10) * f,
					drawnHit.c,
					v13:Lerp(v17, f),
					v14:Lerp(v18, f),
					drawnHit.nrm,
					drawnHit.part,
					drawnHit.vp,
					v9
				) then
					return
				end
			end
		end

		v14 = v18
		v13 = v17
		v12 = sample2
		v10 = v16
	end

	self.swept = swept
end

local function catchChance(p: number)
	if p <= Config.CatchSure then
		return 1
	end

	if p <= Config.CatchEasy then
		local catchChance2 = Config.CatchChance
		local v9 = (p - Config.CatchSure) / (Config.CatchEasy - Config.CatchSure)
		return (catchChance2 - 1) * v9 + 1
	else
		local v9 = math.clamp((p - Config.CatchEasy) / (Config.CatchSpeed - Config.CatchEasy), 0, 1)
		return Config.CatchChance * (1 - v9)
	end
end

function Keeper:_pathVel(p: number)
	local ts = self.path.ts
	local ps = self.path.ps
	local count = #ts

	if count < 2 then
		return Vector3.new(0, 0, 0)
	end

	local v9 = math.clamp(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1, count - 1)
	return (ps[v9 + 1] - ps[v9]) / math.max(ts[v9 + 1] - ts[v9], 0.0001)
end

function Keeper:_punchMeet(p: number)
	local path = self.path
	local ts = path.ts
	local ps = path.ps
	local goal = self.goal
	local v9 = self.root.Position + AIGoalie.PUNCH_FROM
	local punchReach = Config.PunchReach

	for i = math.max(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1), #ps - 1 do
		local v10 = ps[i]
		local v11 = ps[i + 1]
		local magnitude = (v10 - v9).Magnitude
		local magnitude2 = (v11 - v9).Magnitude

		if magnitude <= punchReach then
			return ts[i], v10
		end

		if magnitude2 <= punchReach then
			local v12 = (magnitude - punchReach) / (magnitude - magnitude2)
			return ts[i] + (ts[i + 1] - ts[i]) * v12, v10:Lerp(v11, v12)
		elseif (v11.X - goal.lineX) * goal.side >= 0 then
			return nil, nil
		end
	end

	return nil, nil
end

function Keeper:_punchDir(p)
	local unit = (self.out + Vector3.new(0, 0, 1) * (p.wide * Config.PunchWide) + Vector3.new(0, 1, 0) * Config.PunchUp).Unit
	return CFrame.fromAxisAngle(Vector3.new(0, 1, 0), p.turn) * unit
end

function Keeper:_punchPlan(p: number, p2: number, vector3: Vector3)
	local path = self.path

	if path.catch == nil then
		local rng = self.rng
		local pathVel = self:_pathVel(p2)
		local v9 = World.get().groundY - World.params().radius
		path.catch = self.model:GetAttribute("BodyState") == "Animated"
			and rng:NextNumber() < catchChance(pathVel.Magnitude / paceOf(self.ev))

		if not path.catch and vector3.Y - v9 >= Config.PunchLow then
			local v10 = vector3.Z - self.goal.z
			local wide

			if math.abs(v10) > 1 then
				wide = math.sign(v10)
			elseif math.abs(pathVel.Z) > 1 then
				wide = math.sign(pathVel.Z)
			else
				wide = rng:NextNumber() < 0.5 and -1 or 1
			end

			path.punch = {
				wide = wide,
				turn = rng:NextNumber(-Config.PunchTurn, Config.PunchTurn),
				keep = rng:NextNumber(Config.PunchKeep[1], Config.PunchKeep[2])
			}
		end
	end

	local punch = path.punch

	if not punch or punch.done then
		return
	end

	local punchMeet, v9 = self:_punchMeet(p)
	punch.t = punchMeet
	local v10 = punchMeet or p2
	local v11 = v9 or vector3

	local punchShown = self.punchShown

	if not punchShown or math.abs(punchShown.t - v10) > 0.01 or (punchShown.c - v11).Magnitude > 0.15 then
		self.punchShown = { t = v10, c = v11 }
		self.clearActAt = nil
		self:_setAct("punch", v10, self:_punchDir(punch), v11)
	end
end

function Keeper:_punchOff()
	if self.punchShown then
		self.punchShown = nil
		self:_setAct("", 0)
	end
end

function Keeper:_punchDue(p: number)
	local path = self.path
	local punch = path and path.punch

	if not punch or punch.done or not punch.t or p + Config.LookAhead < punch.t then
		return
	end

	local t = punch.t
	local v9

	if BallService.running() then
		v9 = BallService.current()
	end

	if not v9 or t < p - 0.05 or t < v9.t or self.model:GetAttribute("BodyState") ~= "Animated" then
		return
	end

	local sample, v10, v11 = BallService.sample(t)

	if (sample - (self.root.Position + AIGoalie.PUNCH_FROM)).Magnitude > Config.PunchReach + 0.6 then
		return
	end

	punch.done = true
	self.punchShown = nil
	local punchDir = self:_punchDir(punch)
	local v12 = math.clamp(
		v10.Magnitude / paceOf(v9) * punch.keep + Config.PunchAdd,
		Config.PunchSpeed[1],
		Config.PunchSpeed[2]
	)
	BallService.free(
		t,
		sample,
		punchDir * v12,
		v11 * Config.PunchSpin,
		"body",
		self:id(),
		type(v9.pid) ~= "number" and 0 or v9.pid
	)
	self:_setAct("punch", t, punchDir, sample)
	self.clearActAt = t + AIGoalie.PUNCH_END + 0.05
	self.ignoreUntil = t + Config.IgnoreAfter
	self.swept = t
end

function Keeper:step(_: number)
	local model = self.model

	if not model.Parent then
		return
	end

	local v9 = now() -- inferred equivalent call
	self:_keepPose(v9)
	local v10 = self:id()

	if v10 ~= 0 then
		BallService.spare(v10, v9)
	end

	if self.clearActAt and self.clearActAt <= v9 then
		self.clearActAt = nil
		self:_setAct("", 0)
	end

	if self.sliding and model:GetAttribute("BodyState") == "Animated" then
		self.sliding = false

		if self.mode == "guard" then
			Smother.set(model, nil)
		end
	end

	if self.mode ~= "guard" then
		self:_withBall(v9)
		return
	end

	if self.sliding and self:_smother(v9) then
		return
	end

	self:_read(v9)
	self:_punchDue(v9)
	self:_contacts(v9)
	self:_claimReach(v9)

	self:_read(v9)

	if self.mode ~= "guard" then
		return
	end

	if model:GetAttribute("BodyState") ~= "Animated" then
		self:_idle()
		return
	end

	self.aim = nil
	local part = ballPart() -- inferred equivalent call

	if not part then
		self:_move(Vector3.new(0, 0, 0), Config.MoveSpeed, self.out)
		return
	end

	local root = self.root

	if self.clearActAt and not (self.path and self.path.onTarget) then
		local moveSpeed = Config.MoveSpeed
		self:_move(Vector3.new(0, 0, 0), moveSpeed, flat(root.CFrame.LookVector)) -- inferred equivalent call
	else
		if self.path and v9 < self.readyAt then
			self:_goTo(self.setAt, self:_faceFor(part.Position))
			return
		end

		local v11 = World.get().groundY - World.params().radius
		local meet, v12 = self:_meet(v9, (Vector3.new(root.Position.X, v11, root.Position.Z)))

		if meet and v12 then
			if not self:_under(v9, meet, v12) then
				self:_save(v9, meet, v12)
			end
		else
			if self:_claim(v9) then
				return
			end

			self:_punchOff()

			if self:_rush(v9) or self:_gather(v9) then
				return
			end

			local playedAt, v13 = self:_playedAt(v9)
			self.setFor = playedAt and v13 and { at = playedAt, t = v13 } or nil
			local v14 = playedAt or part.Position
			self:_goTo(self:_spotFor(v14), self:_faceFor(v14))
		end
	end
end

function Keeper:_idle()
	local animator = MannequinCharacters.getAnimator(self.model)
	local v9 = animator and animator:getBody()

	if v9 then
		v9:holdController()
	end

	self.cm.MovingDirection = Vector3.new(0, 0, 0)
end

local function gapToPart(part, lerped: Vector3)
	local pointToObjectSpace = part.CFrame:PointToObjectSpace(lerped)
	local halfSize = part.Size / 2
	return (pointToObjectSpace - Vector3.new(
		math.clamp(pointToObjectSpace.X, -halfSize.X, halfSize.X),
		math.clamp(pointToObjectSpace.Y, -halfSize.Y, halfSize.Y),
		(math.clamp(pointToObjectSpace.Z, -halfSize.Z, halfSize.Z))
	)).Magnitude
end

function Keeper:_rival(instance): boolean
	local team = self.goal.team

	if instance:GetAttribute("Team") ~= team then
		return true
	end

	for _, v9 in Services.bodies() do
		local team2 = v9:GetAttribute("Team")

		if team2 and team2 ~= team then
			return false
		end
	end

	return true
end

function Keeper:_inArea(vector3: Vector3, p: number): boolean
	local goal = self.goal
	local v9 = (goal.lineX - vector3.X) * goal.side

	if v9 < 0 then
		return false
	end

	local areaMargin = Config.AreaMargin
	return v9 <= Config.AreaDepth + areaMargin and math.abs(vector3.Z - goal.z) <= Config.AreaWidth + areaMargin
		or flat(vector3 - Vector3.new(goal.lineX, vector3.Y, goal.z)).Magnitude <= p -- inferred equivalent call
end

function Keeper:_mayHandle(vector3: Vector3)
	local goal = self.goal

	if (goal.lineX - vector3.X) * goal.side < 0 then
		return false
	end

	local area = KeeperRules.area(goal.team)

	if not area then
		return self:_inArea(vector3, Config.GatherRange)
	end

	local v9 = area.side ~= goal.side and {
		side = goal.side,
		centre = area.centre,
		front = area.front,
		half = area.half,
		line = area.line
	} or area

	local inside, _, v10 = KeeperRules.inside(v9, vector3)
	return inside >= 0 and v10 >= 0
end

function Keeper:_rush(p: number): boolean
	local _goal = self.goal
	local possessor = PossessionService.getPossessor()

	if not possessor or possessor == self.model or not self:_rival(possessor) then
		return false
	end

	local part = ballPart() -- inferred equivalent call
	local root = possessor:FindFirstChild("Root")

	if not (part and root and root:IsA("BasePart")) then
		return false
	end

	local root2 = self.root
	local position = part.Position

	if not self:_inArea(position, Config.RushZone) then
		return false
	end

	local vector = flat(root.AssemblyLinearVelocity) -- inferred equivalent call

	local v9 = flat(position + vector * Config.SlideLead - root2.Position) -- inferred equivalent call

	if
		self.slideReadyAt <= p
		and v9.Magnitude <= Config.SlideRange
		and v9.Magnitude > 0.001
		and MannequinCharacters.slide
	then
		local unit = v9.Unit

		self:_slide(position, unit, vector:Dot(unit:Cross(Vector3.new(0, 1, 0))) >= 0 and 2 or 1)
		return true
	else
		local v10 = 0

		for _ = 1, 4 do
			v10 = math.min(flat(position + vector * v10 - root2.Position).Magnitude / Config.RunSpeed, Config.RushAhead) -- inferred equivalent call
		end

		local v11 = flat(self:_via(position + vector * v10) - root2.Position) -- inferred equivalent call
		local v12 = if v11.Magnitude > 0.001 then v11.Unit else self.out
		self:_move(v12, Config.RunSpeed, v12)
		return true
	end
end

function Keeper:_slide(vector3: Vector3, vector3_2: Vector3, p: number)
	self.sliding = true
	self.slideReadyAt = now() + Config.SlideRest -- inferred equivalent call
	self.smotherLast = nil
	Smother.set(self.model, "reach", vector3)
	MannequinCharacters.slide(self.model, vector3_2, p)
end

function Keeper:_smother(p: number): boolean
	local model = self.model
	local animator = MannequinCharacters.getAnimator(model)
	local v9 = animator and animator:getBody()
	local part2 = ballPart() -- inferred equivalent call

	if not part2 or not v9 or v9.mode ~= "Slide" or v9.slideEnd ~= nil then
		Smother.set(model, nil)
		return false
	end

	local position = part2.Position
	local smotherLast = self.smotherLast or position
	self.smotherLast = position
	Smother.set(model, "reach", position)
	local possessor = PossessionService.getPossessor()

	if possessor == model or possessor and not self:_rival(possessor) then
		return false
	end

	local radius = World.params().radius
	local v10 = false

	for i = 0, 3 do
		local lerped = smotherLast:Lerp(position, i / 3)

		for _, childName in v4 do
			local part = model:FindFirstChild(childName)

			if not (part and part:IsA("BasePart") and gapToPart(part, lerped) <= radius + Config.SmotherReach) then
				continue
			end

			v10 = true
		end

		for _, childName in v5 do
			local part = model:FindFirstChild(childName)

			if not (part and part:IsA("BasePart") and gapToPart(part, lerped) <= radius + 0.15) then
				continue
			end

			v10 = true
		end
	end

	if not (v10 and PossessionService.keeperTake(model, true)) then
		return false
	end

	self:_caught(p, position)
	self.act.down = true
	Smother.set(model, "hold")
	return true
end

function Keeper:_setAct(p: string, p2: number, vector3: Vector3?, vector3_2: Vector3?)
	local model = self.model
	model:SetAttribute(AIGoalie.ATTR_ACT, p)
	model:SetAttribute(AIGoalie.ATTR_AT, p2)
	model:SetAttribute(AIGoalie.ATTR_DIR, vector3 or Vector3.new(0, 0, 0))
	model:SetAttribute(AIGoalie.ATTR_BALL, vector3_2 or Vector3.new(0, 0, 0))
end

function Keeper:_catches(vector3: Vector3)
	local path = self.path

	if self.model:GetAttribute("BodyState") == "Animated" then
		if path and path.catch ~= nil then
			return path.catch
		end

		return self.rng:NextNumber() < catchChance(vector3.Magnitude)
	end

	return path ~= nil and path.claim ~= nil and path.catch == true and self:_jumping()
end

function Keeper:_caught(p: number, from: Vector3)
	local at = now() -- inferred equivalent call
	self.mode = "hold"
	self.act = {
		from = from,
		at = at,
		sendAt = at + self.rng:NextNumber(Config.HoldTime[1], Config.HoldTime[2]),
		air = self.model:GetAttribute("BodyState") ~= "Animated"
	}

	self.clearActAt = nil
	self.path = nil
	self.ev = nil
	self:_setAct("hold", p)
end

function Keeper:_holdPoint()
	return self:_outOfGoal(self.root.CFrame * AIGoalie.HOLD)
end

function Keeper:_airHold()
	local model = self.model
	local leftHand = model:FindFirstChild("LeftHand")
	local rightHand = model:FindFirstChild("RightHand")

	if not (leftHand and rightHand and leftHand:IsA("BasePart") and rightHand:IsA("BasePart")) then
		return self:_holdPoint()
	end

	local midpoint = (leftHand.Position + rightHand.Position) / 2
	local chest = model:FindFirstChild("Chest")
	local v9

	if chest and chest:IsA("BasePart") then
		v9 = chest.Position
	else
		v9 = self.root.Position
	end

	local v10 = midpoint - v9
	return self:_outOfGoal(midpoint + (not (v10.Magnitude > 0.001) and Vector3.new(0, 1, 0) or v10.Unit) * (World.params().radius * 0.75))
end

function Keeper:_outOfGoal(vector3: Vector3)
	local goal = self.goal
	local radius = World.params().radius
	local v9 = World.get().groundY - radius

	if math.abs(vector3.Z - goal.z) >= goal.halfWidth + radius or vector3.Y - v9 >= goal.height + radius then
		return vector3
	end

	return (Vector3.new(
		goal.lineX - goal.side * math.max((goal.lineX - vector3.X) * goal.side, radius + 0.5),
		vector3.Y,
		vector3.Z
	))
end

function Keeper:_carryOut()
	local goal = self.goal
	local position = self.root.Position

	if (goal.lineX - position.X) * goal.side >= Config.CarryOut then
		return nil
	end

	local v9 = position.Z - goal.z
	local v10 = math.abs(v9) - goal.halfWidth

	if not ((goal.lineX - position.X) * goal.side < 0.5 and math.abs(v10) < Config.PostClear) then
		return self.out
	end

	local v11

	if v10 < 0 then
		v11 = -math.sign(v9)
	else
		v11 = math.sign(v9)
	end

	return (self.out + Vector3.new(0, 0, v11)).Unit
end

function Keeper:_placeBall(position: Vector3, assemblyLinearVelocity: Vector3)
	local part = ballPart() -- inferred equivalent call

	if part then
		part.CFrame = CFrame.new(position) * part.CFrame.Rotation
		part.AssemblyLinearVelocity = assemblyLinearVelocity
	end
end

function Keeper:_withBall(at: number)
	local model = self.model
	local root = self.root
	local act = self.act

	if PossessionService.getPossessor() ~= model then
		self:_endAct(at, 0)
		return
	end

	local part = ballPart() -- inferred equivalent call

	if act.down then
		if model:GetAttribute("BodyState") == "Animated" then
			act.down = false
			Smother.set(model, nil)
			local from

			if part then
				from = part.Position
			else
				from = self:_holdPoint()
			end

			act.from = from
			act.at = at
			act.sendAt = at + self.rng:NextNumber(Config.HoldTime[1], Config.HoldTime[2])
		else
			self:_idle()
			local v9 = self:_outOfGoal(Smother.holdPoint(model) or root.Position)
			local vector3 = Vector3.new(v9.X, math.max(v9.Y, World.get().groundY), v9.Z)
			local v10 = (at - act.at) / AIGoalie.GATHER

			if v10 < 1 then
				vector3 = act.from:Lerp(vector3, smooth(v10)) -- inferred equivalent call
			end

			self:_placeBall(vector3, Vector3.new(0, 0, 0))
			return
		end
	end

	if act.air then
		if model:GetAttribute("BodyState") == "Animated" or not self:_jumping() then
			if model:GetAttribute("BodyState") == "Animated" then
				act.air = false
				local from

				if part then
					from = part.Position
				else
					from = self:_holdPoint()
				end

				act.from = from
				act.at = at
				act.sendAt = at + self.rng:NextNumber(Config.HoldTime[1], Config.HoldTime[2])
			end
		else
			self:_idle()
			self:_placeBall(self:_airHold(), root.AssemblyLinearVelocity)
			return
		end
	end

	if model:GetAttribute("BodyState") == "Animated" then
		local pass = act.pass

		if self.mode == "hold" then
			local carryOut = self:_carryOut()

			if carryOut then
				act.carryFrom = act.carryFrom or at

				if
					act.carryFrom + Config.CarryWait <= at
					and (self.goal.lineX - root.Position.X) * self.goal.side > 1
				then
					carryOut = nil
				end
			else
				act.carryFrom = nil
			end

			if carryOut then
				self:_move(carryOut, Config.MoveSpeed, self.out)
				act.pass = nil

				act.sendAt = math.max(act.sendAt, at + Config.TurnTime)
				pass = nil
			else
				local v9

				if pass and act.sendAt - Config.TurnTime <= at then
					v9 = pass.dir
				else
					v9 = self.out
				end

				self:_move(Vector3.new(0, 0, 0), Config.MoveSpeed, v9)
			end

			local v9 = (at - act.at) / AIGoalie.GATHER
			local v10

			if v9 < 1 then
				v10 = act.from:Lerp(self:_holdPoint(), smooth(v9)) -- inferred equivalent call
			else
				v10 = self:_holdPoint()
			end

			self:_placeBall(v10, Vector3.new(0, 0, 0))

			if carryOut or pass or not (act.sendAt - Config.TurnTime <= at and (act.lookAt or 0) <= at) then
				if pass and act.sendAt <= at then
					local v11 = flat(root.CFrame.LookVector) -- inferred equivalent call

					if v11.Magnitude > 0.001 and v11.Unit:Dot(pass.dir) > 0.97 or act.sendAt + Config.TurnWait < at then
						if not Distribute.awayFromGoal(self.goal, root.Position, pass) then
							act.pass = nil
						elseif
							act.forceAt and act.forceAt <= at
							or Distribute.stillSafe(self.goal.team, root.Position, pass)
						then
							self:_send(at)
						else
							act.pass = nil
						end
					end
				end
			else
				act.lookFrom = act.lookFrom or at
				local v11

				if Distribute.pressed(self.goal.team, root.Position) then
					v11 = Config.PressWait
				else
					v11 = Config.SafeWait
				end

				local v12 = act.lookFrom + v11 <= at

				if v12 then
					act.forceAt = act.forceAt or at + Config.ForceAfter
				end

				local chosen = Distribute.choose(
					model,
					self.goal.team,
					root.Position,
					self.out,
					self.rng,
					v12,
					self.goal
				)

				if not chosen then
					act.lookAt = at + Config.SafeLook
					return
				end

				act.pass = chosen

				act.sendAt = math.max(act.sendAt, at + Config.TurnTime)
			end
		elseif self.mode == "move" then
			local move = act.move
			local rate = act.rate
			local v9 = (at - act.start) * rate
			local step = move.step
			self:_move(
				not (step[1] <= v9 and v9 < step[2]) and Vector3.new(0, 0, 0) or pass.dir,
				step[3] * rate,
				pass.dir
			)

			if move.release <= v9 then
				local ballFor = self:_ballFor(move, move.release)
				local v10 = Vector3.new(0, 0, 0)
				local v11

				if pass.kind == "roll" then
					v11, v10 = Distribute.solveRoll(ballFor, pass.to)
				else
					v11 = Distribute.solve(ballFor, pass.to, pass.T, Vector3.new(0, 0, 0))
				end

				if Distribute.intoGoal(self.goal, ballFor, v11) then
					self:_ownGoalGuard(pass)
					local v12 = flat(ballFor) + self.out * Config.PassMin -- inferred equivalent call

					if pass.kind == "roll" then
						v11, v10 = Distribute.solveRoll(ballFor, v12)
					else
						v11 = Distribute.solve(ballFor, v12, Config.ThrowTime[1], Vector3.new(0, 0, 0))
					end
				end

				self:_let(
					act.start + move.release / rate,
					ballFor,
					v11,
					v10,
					"lost",
					(AIGoalie.length(move) - move.release) / rate,
					true
				)
			else
				local ballFor = self:_ballFor(move, v9)
				self:_placeBall(ballFor, (self:_ballFor(move, v9 + rate / 60) - ballFor) * 60)
			end
		elseif self.mode == "punt" then
			self:_move(Vector3.new(0, 0, 0), Config.MoveSpeed, pass.dir)

			if act.strike <= at then
				self:_let(act.strike, act.ball, act.vel, Vector3.new(0, 0, 0), "kick", 0.5, true)
			elseif act.drop <= at then
				local v9 = at - act.drop
				local gravity = World.params().gravity
				self:_placeBall(
					act.from + act.push * v9 - Vector3.new(0, 1, 0) * (0.5 * gravity * v9 * v9),
					act.push - Vector3.new(0, 1, 0) * (gravity * v9)
				)
			else
				local v9 = smooth((at - act.start) / AIGoalie.PUNT_EXTEND) -- inferred equivalent call
				self:_placeBall(act.held:Lerp(act.from, v9), Vector3.new(0, 0, 0))
			end
		end
	else
		self:_idle()
		local v9 = if part then part.Position else root.Position
		self:_let(at, v9, root.AssemblyLinearVelocity * 0.5 + Vector3.new(0, 4, 0), Vector3.new(0, 0, 0), "lost", 0)
	end
end

function Keeper:_ballFor(p, p2: number)
	local position = self.root.Position
	local v9 = self:_outOfGoal(CFrame.lookAt(position, position + self.act.pass.dir) * AIGoalie.ballAt(p, p2, World.params().radius))
	return (Vector3.new(v9.X, math.max(v9.Y, World.get().groundY + 0.05), v9.Z))
end

function Keeper:_ownGoalGuard(p)
	local RunService = game:GetService("RunService")

	if RunService:IsStudio() then
		local v9 = string.format("%s's %s", tostring(self.goal.team), (tostring(p.kind)))
		warn("[AIGoalie] " .. v9 .. " was going into its own goal: sent out straight instead")
	end
end

function Keeper:_send(start: number)
	local act = self.act
	local pass = act.pass
	local root = self.root
	act.start = start

	if pass.kind == "roll" or pass.kind == "throw" then
		self.mode = "move"
		local move

		if pass.kind == "roll" then
			move = AIGoalie.ROLL
		else
			move = AIGoalie.THROW
		end

		act.move = move
		act.rate = Config.MovePace
		self:_setAct(pass.kind, start, pass.dir)
		self.model:SetAttribute(AIGoalie.ATTR_RATE, act.rate)
	else
		local position = root.Position
		local cframe = CFrame.lookAt(position, position + pass.dir)
		self.mode = "punt"
		local v9 = World.get()
		local reach, v10 = Kick.Plan.reach(Kick.Families.Volley, AIGoalie.PUNT_H)
		local punt, from, v11, push = AIGoalie.punt(cframe, v9.groundY, World.params().gravity, reach, v10)
		act.held = self:_holdPoint()
		act.from = from
		act.push = push
		act.drop = start + AIGoalie.PUNT_EXTEND
		act.strike = act.drop + v11
		act.ball = punt
		act.vel = Distribute.solve(punt, pass.to, pass.T, Vector3.new(0, 0, 0))

		if Distribute.intoGoal(self.goal, punt, act.vel) then
			self:_ownGoalGuard(pass)
			act.vel = Distribute.solve(
				punt,
				flat(punt) + self.out * Config.ClearRange[1], -- inferred equivalent call
				Config.PuntTime[1],
				Vector3.new(0, 0, 0)
			)
		end

		self:_setAct("punt", act.strike, pass.dir, punt)
	end
end

function Keeper:_let(p: number, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: string, p3: number, flag: boolean?)
	PossessionService.keeperRelease(self.model, vector3, vector3_2, vector3_3, p, p2)
	local sentAt

	if flag then
		sentAt = p
	end

	self.sentAt = sentAt

	self.ignoreUntil = p + Config.IgnoreAfter
	self.swept = now() -- inferred equivalent call
	self:_endAct(p, p3)
end

function Keeper:_endAct(p: number, p2: number)
	self.mode = "guard"
	self.act = {}

	if p2 > 0 then
		self.clearActAt = p + p2 + 0.1
		return
	end

	self.clearActAt = nil
	self:_setAct("", 0)
end

function Keeper:_sent(p): boolean
	return p ~= nil and p.by == self:id() and math.abs(p.t - (self.sentAt or -1e999)) < 0.001
end

function Keeper:_ownBall(p, p2: number)
	return p ~= nil and p.by == self:id() and (self:_sent(p) or p2 - p.t < Config.GatherOwn)
end

function Keeper:_gather(p: number): boolean
	if not BallService.running() then
		return false
	end

	local current = BallService.current()
	local sample, v9 = BallService.sample(p)
	local root = self.root

	if self:_ownBall(current, p) then
		if
			not self:_sent(current)
			and self:_mayHandle(sample)
			and flat(sample - root.Position).Magnitude <= Config.LooseNear -- inferred equivalent call
		then
			self:_move(Vector3.new(0, 0, 0), Config.MoveSpeed, self:_faceFor(sample))
			return true
		end

		return false
	else
		local v10 = World.get()
		local radius = World.params().radius
		local v11 = v10.groundY - radius
		local v12 = sample.Y - v11 <= Config.GatherHeight

		if
			v12
			and v9.Magnitude <= Config.GatherSpeed
			and self:_mayHandle(sample)
			and flat(sample - root.Position).Magnitude <= Config.GatherReach + radius -- inferred equivalent call
		then
			if not PossessionService.keeperTake(self.model) then
				return false
			end

			self:_caught(p, sample)
			return true
		end

		local path = self.path

		if not path then
			return false
		end

		local ts = path.ts
		local ps = path.ps
		local v13 = ts[#ts] - ts[1] < Config.Horizon - 0.1
		local v14 = flat(root.Position) -- inferred equivalent call
		local v15 = nil
		local v16 = false
		local v17 = 1e999

		for i = math.clamp(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1, #ps), #ps do
			local v18 = ps[i]

			if not (v18.Y - v11 <= Config.GatherHeight) then
				continue
			end

			local v19 = self:_inArea(v18, Config.GatherRange)

			if not (v19 or (flat(v18) - v14).Magnitude <= Config.LooseNear and self:_mayHandle(v18)) then -- inferred equivalent call
				continue
			end

			local v20 = ((flat(v18) - v14).Magnitude - Config.GatherReach) / Config.RunSpeed -- inferred equivalent call

			if v20 <= ts[i] - p or i == #ps and v13 then
				v17 = math.max(ts[i], p + v20)
				v15 = v18
				v16 = not v19
				break
			end
		end

		if not v15 then
			return false
		end

		if not v12 or v16 then
			local firstRival = self:_firstRival(p)

			if firstRival and firstRival < v17 + (not v16 and 0 or Config.ClaimFirst) then
				return false
			end
		end

		local v18 = flat(sample - root.Position) -- inferred equivalent call
		local v19 = if v18.Magnitude > 0.001 then v18.Unit else self.out

		local v20 = flat(sample + v9 * Config.SlideLead - root.Position) -- inferred equivalent call

		if
			v12
			and self.slideReadyAt <= p
			and v20.Magnitude <= Config.SlideRange
			and v20.Magnitude > 0.001
			and MannequinCharacters.slide
		then
			for _, model in CollectionService:GetTagged("MannequinCharacter") do
				if not (model ~= self.model and model:IsA("Model") and self:_rival(model)) then
					continue
				end

				local root2 = model:FindFirstChild("Root")

				if
					root2
					and root2:IsA("BasePart")
					and flat(sample - root2.Position).Magnitude <= Config.ContestRange -- inferred equivalent call
				then
					local unit = v20.Unit
					self:_slide(sample, unit, flat(v9):Dot(unit:Cross(Vector3.new(0, 1, 0))) >= 0 and 2 or 1) -- inferred equivalent call
					return true
				end
			end
		end

		self:_move(self:_wayTo(v15), Config.RunSpeed, v19)
		return true
	end
end

function Keeper:_firstRival(rivalAt: number)
	local path = self.path

	if not path then
		return nil, nil
	end

	if path.rivalAt == rivalAt then
		return path.rivalT, path.rivalQ
	end

	local ev = self.ev
	local v9 = {}

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model ~= self.model and model:IsA("Model") and model:GetAttribute("BodyState") == "Animated" and self:_rival(model)) then
			continue
		end

		local root = model:FindFirstChild("Root")

		if not (root and root:IsA("BasePart")) then
			continue
		end

		local dribbleId = model:GetAttribute("DribbleId")
		local v10 = {
			p = flat(root.Position), -- inferred equivalent call
			played = ev ~= nil and dribbleId ~= nil and dribbleId == ev.by
		}
		table.insert(v9, v10)
	end

	local ts = path.ts
	local ps = path.ps
	local count = #ps
	local v10 = World.get().groundY - World.params().radius
	local v11 = math.clamp(math.floor((rivalAt - ts[1]) / BallSim.STEP) + 1, 1, count)
	local rivalT = nil
	local rivalQ = nil

	if #v9 > 0 then
		for i = v11, count, 2 do
			local v12 = ps[i]

			if not (v12.Y - v10 <= Config.RivalHigh) then
				continue
			end

			local v13 = ts[i] - rivalAt
			local v14 = flat(v12) -- inferred equivalent call

			for _, v15 in v9 do
				if
					not (v15.played and ts[i] - ev.t < Config.RivalSelf)
					and (v14 - v15.p).Magnitude - Config.RivalReach <= Config.RivalSpeed * v13
				then
					rivalT = ts[i]
					rivalQ = v12
					break
				end
			end

			if rivalT then
				break
			end
		end

		if not rivalT and ts[count] - ts[1] < Config.Horizon - 0.1 then
			rivalQ = ps[count]
			local minValue = 1e999

			for _, v12 in v9 do
				minValue = math.min(
					minValue,
					((flat(rivalQ) - v12.p).Magnitude - Config.RivalReach) / Config.RivalSpeed -- inferred equivalent call
				)
			end

			rivalT = math.max(ts[count], rivalAt + minValue)
		end
	end

	path.rivalAt = rivalAt
	path.rivalT = rivalT
	path.rivalQ = rivalQ
	return rivalT, rivalQ
end

function Keeper:_playedAt(p: number)
	local part = ballPart() -- inferred equivalent call

	if not (part and self.path and BallService.running()) then
		return nil, nil
	end

	if part.Position.Y - (World.get().groundY - World.params().radius) <= Config.GatherHeight then
		return nil, nil
	end

	local firstRival, v9 = self:_firstRival(p)
	return v9, firstRival
end

function Keeper:_claimFor(p: number)
	local path = self.path
	local ts = path.ts
	local ps = path.ps
	local goal = self.goal
	local face = path.face
	local v9 = World.get().groundY - World.params().radius
	local v10 = flat(self.root.Position) -- inferred equivalent call

	for i = math.clamp(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1, #ps), #ps do
		local at = ps[i]
		local v11 = at.Y - v9

		if v11 <= Config.GatherHeight then
			return nil
		end

		if not (v11 <= Config.ClaimHigh and self:_inArea(at, Config.GatherRange)) then
			continue
		end

		local stand = Vector3.new(at.X, v9, at.Z) - face * Config.MeetAhead

		if
			(goal.lineX - stand.X) * goal.side >= Config.LineStand
			and (flat(stand) - v10).Magnitude / Config.RunSpeed + Config.ClaimLead <= ts[i] - p -- inferred equivalent call
		then
			local firstRival = self:_firstRival(p)

			if firstRival and ts[i] > firstRival - Config.ClaimFirst then
				return nil
			end

			return { t = ts[i], at = at, stand = stand }
		end
	end

	return nil
end

function Keeper:_claim(p: number): boolean
	local path = self.path

	if not path or path.onTarget or not BallService.running() then
		return false
	end

	local claim = path.claim

	if not claim then
		if self:_ownBall(self.ev, p) then
			return false
		end

		claim = self:_claimFor(p)

		if not claim then
			return false
		end

		path.claim = claim
		path.catch = self.rng:NextNumber() < Config.ClaimCatch
	end

	if claim.t < p then
		return false
	end

	local root = self.root

	if not (flat(claim.stand - root.Position).Magnitude > Config.ClaimNear and claim.t - p > Config.BlockLatest) then -- inferred equivalent call
		self:_save(p, claim.t, claim.at)
		return true
	end

	self:_punchOff()
	local part = ballPart() -- inferred equivalent call
	local v9

	if part then
		v9 = flat(part.Position - root.Position) -- inferred equivalent call
	else
		v9 = self.out
	end

	self:_move(self:_wayTo(claim.stand, 0.2), Config.RunSpeed, v9)
	return true
end

function Keeper:_claimReach(p: number)
	local path = self.path
	local v9

	if BallService.running() then
		v9 = BallService.current()
	end

	if not path or not path.claim or not v9 or v9 ~= self.ev or p < self.ignoreUntil or not self:_jumping() then
		return
	end

	local model = self.model
	local part = model:FindFirstChild("LeftHand")
	local rightHand = model:FindFirstChild("RightHand")

	if not (part and rightHand and part:IsA("BasePart") and rightHand:IsA("BasePart")) then
		return
	end

	local v10 = math.max(path.claimSwept or p - 0.05, v9.t)
	local claimSwept = p + Config.LookAhead
	path.claimSwept = claimSwept

	if claimSwept <= v10 then
		return
	end

	local sample = BallService.sample(v10)
	local vector = BallService.sample(claimSwept) - sample
	local dot = vector:Dot(vector)
	local v11 = 1e999
	local v12 = nil
	local v13 = 0

	for _, v14 in {
		{ part.Position, part },
		{ rightHand.Position, rightHand },
		{ (part.Position + rightHand.Position) / 2, part }
	} do
		local v15 = not (dot > 1e-9) and 0 or math.clamp((v14[1] - sample):Dot(vector) / dot, 0, 1)
		local v16 = sample + vector * v15
		local magnitude = (v16 - v14[1]).Magnitude

		if not (magnitude < v11) then
			continue
		end

		part = v14[2]
		v13 = v15
		v12 = v16
		v11 = magnitude
	end

	if not v12 or World.params().radius + Config.ClaimReach < v11 then
		return
	end

	local v14 = v10 + (claimSwept - v10) * v13
	local _, v15, v16 = BallService.sample(v14)
	local assemblyLinearVelocity = part.AssemblyLinearVelocity
	local v17 = v15 - assemblyLinearVelocity
	local v18

	if v17.Magnitude > 0.001 then
		v18 = -v17.Unit
	else
		v18 = self.out
	end

	self:_touch(v14, v12, v15, v16, v18, part, assemblyLinearVelocity, v9)
end

return Keeper