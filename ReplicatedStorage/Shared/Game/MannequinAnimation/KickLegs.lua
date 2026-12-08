local IK = require(script.Parent:WaitForChild("IK"))
local Layers = require(script.Parent:WaitForChild("Layers"))

local HeaderBody = require(script.Parent:WaitForChild("HeaderBody"))

local BicycleBody = require(script.Parent:WaitForChild("BicycleBody"))

local DiveBody = require(script.Parent:WaitForChild("DiveBody"))

local KickLegs = {}

local v = { -1, 1 }
local v2 = { 0, 0.5 }

local Rules = require(script.Parent.Parent:WaitForChild("Dribble"):WaitForChild("Rules"))
local BALL_RADIUS = Rules.BALL_RADIUS

local frozen = table.freeze({ kind = "Kick" })

local v3 = {
	Laces = { at = Vector3.new(0, 0.5, -0.42), n = Vector3.new(0, 1, 0) },
	Inside = { at = Vector3.new(-0.24, 0.3, -0.42), n = Vector3.new(-1, 0, 0) },
	Outside = { at = Vector3.new(0.24, 0.3, -0.58), n = Vector3.new(1, 0, 0) },
	Instep = {
		at = Vector3.new(-0.17, 0.42, -0.48),
		n = (Vector3.new(-0.7, 0.7, 0)).Unit
	},
	Toe = { at = Vector3.new(0, 0.25, -1.01), n = Vector3.new(0, 0, -1) },
	Heel = { at = Vector3.new(0, 0.3, 0.32), n = Vector3.new(0, 0, 1) }
}

local function smoothstep(value: number) -- 30 equivalent calls inferred from this helper
	local v4 = math.clamp(value, 0, 1)
	return v4 * v4 * (3 - v4 * 2)
end

local function lerp(p: number, p2: number, p3: number) -- 4 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local function wrapAngle(p: number) -- 11 equivalent calls inferred from this helper
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

local function flat(vector3: Vector3) -- 13 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function yawOf(vector3: Vector3) -- 11 equivalent calls inferred from this helper
	return (math.atan2(-vector3.X, -vector3.Z))
end

local function keyed(list, p: number)
	if p <= list[1][1] then
		return list[1][2]
	end

	for i = 2, #list do
		local item = list[i]

		if p <= item[1] then
			local item2 = list[i - 1]
			return item2[2] + (item[2] - item2[2]) * smoothstep((p - item2[1]) / math.max(item[1] - item2[1], 0.0001)) -- inferred equivalent call
		end
	end

	return list[#list][2]
end

local function spline(list, p: number)
	local v4 = { list[1] }

	for i = 2, #list do
		if list[i][1] > v4[#v4][1] + 0.03 then
			table.insert(v4, list[i])
		end
	end

	local count = #v4

	if p <= v4[1][1] then
		return v4[1][2]
	end

	if v4[count][1] <= p then
		return v4[count][2]
	end

	local v5 = 2

	while v4[v5][1] < p do
		v5 += 1
	end

	local function slope(p2: number)
		if p2 == 1 or p2 == count then
			return 0
		end

		local v6 = v4[p2 - 1]
		local v7 = v4[p2]
		local v8 = v4[p2 + 1]
		local v9 = v7[1] - v6[1]
		local v10 = v8[1] - v7[1]
		local v11 = (v7[2] - v6[2]) / v9
		local v12 = (v8[2] - v7[2]) / v10

		if v11 * v12 <= 0 then
			return 0
		end

		local v13 = 2 * v10 + v9
		local v14 = v10 + 2 * v9
		return (v13 + v14) / (v13 / v11 + v14 / v12)
	end

	local v6 = v4[v5 - 1]
	local v7 = v4[v5]
	local v8 = v7[1] - v6[1]
	local v9 = (p - v6[1]) / v8
	local v10 = slope(v5 - 1) * v8
	local v11 = slope(v5) * v8
	local v12 = v9 * v9
	local v13 = v9 * v9 * v9
	return (2 * v13 - 3 * v12 + 1) * v6[2] + (v13 - 2 * v12 + v9) * v10 + (-2 * v13 + 3 * v12) * v7[2] + (v13 - v12) * v11
end

local function curve(family, p, p2: number) -- 11 equivalent calls inferred from this helper
	if family.flow then
		return spline(p, p2)
	end

	return keyed(p, p2)
end

local function windUpOf(family, value: number) -- 3 equivalent calls inferred from this helper
	local windUp = family.windUp

	if not windUp then
		return 0
	end

	return lerp(windUp[1], windUp[2], math.clamp(value, 0, 1)) -- inferred equivalent call
end

local function hermite(vector3: Vector3, vector3_2: Vector3, p: number, vector3_3: Vector3, vector3_4: Vector3, p2: number, p3: number)
	local v4 = math.max(p2 - p, 0.0001)
	local v5 = math.clamp((p3 - p) / v4, 0, 1)
	local v6 = v5 * v5
	local v7 = v5 * v5 * v5
	return
		vector3 * (v7 * 2 - v6 * 3 + 1) + vector3_2 * ((v7 - v6 * 2 + v5) * v4) + vector3_3 * (v7 * -2 + v6 * 3) + vector3_4 * ((v7 - v6) * v4),
		(vector3 * (v6 * 6 - v5 * 6) + vector3_3 * (v6 * -6 + v5 * 6)) / v4 + vector3_2 * (v6 * 3 - v5 * 4 + 1) + vector3_4 * (v6 * 3 - v5 * 2)
end

local function hermite1(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number)
	local v4 = math.max(p6 - p3, 0.0001)
	local v5 = math.clamp((p7 - p3) / v4, 0, 1)
	local v6 = v5 * v5
	local v7 = v5 * v5 * v5
	return
		p * (v7 * 2 - v6 * 3 + 1) + p2 * ((v7 - v6 * 2 + v5) * v4) + p4 * (v7 * -2 + v6 * 3) + p5 * ((v7 - v6) * v4),
		(p * (v6 * 6 - v5 * 6) + p4 * (v6 * -6 + v5 * 6)) / v4 + p2 * (v6 * 3 - v5 * 4 + 1) + p5 * (v6 * 3 - v5 * 2)
end

local function footRot(p: number, p2: number) -- 12 equivalent calls inferred from this helper
	return CFrame.Angles(0, p, 0) * CFrame.Angles(p2, 0, 0)
end

local function groundFor(object, p: number, vector3: Vector3, p2: number, normal: Vector3, p3: number)
	local leg = object.m.legs[p]
	local v4 = CFrame.fromRotationBetweenVectors(Vector3.new(0, 1, 0), normal) * CFrame.Angles(0, p2, 0)
	local v5 = if p3 >= 0 then leg.heelZ else leg.ballZ
	local vector3_2 = Vector3.new(0, 0, v5)
	return vector3 - v4 * CFrame.Angles(p3, 0, 0) * (Vector3.new(0, leg.ankleH, 0) - vector3_2) - v4 * vector3_2
end

local function ankleOf(object, i: number) -- 1 equivalent call inferred from this helper
	local leg = object.legs[i]
	local _, v4 = object:footPose(i, leg.curGround, leg.curYaw, leg.normal, leg.pitch)
	return v4
end

local function contactPose(object, p: number, ball: Vector3, vector3: Vector3, part: string, turnOut: number, p2: number, groundY: number, value: number?)
	local leg = object.m.legs[p]
	local v4 = v3[part] or v3.Laces
	local v5 = v[p]
	local vector3_2 = Vector3.new(v4.at.X * v5, v4.at.Y, v4.at.Z)
	local vector3_3 = Vector3.new(v4.n.X * v5, v4.n.Y, v4.n.Z)
	local v6 = yawOf(vector3) - v5 * turnOut -- inferred equivalent call
	local vector3_4 = Vector3.new(0, leg.ankleH, 0)
	local cframe = CFrame.Angles(0, 0, (value or 0) * v5)
	local function pose(p3: number)
		local v7 = footRot(v6, p3) * cframe -- inferred equivalent call
		local v8 = ball - v7 * vector3_3 * BALL_RADIUS - v7 * (vector3_2 - vector3_4)
		local minY = 1e999

		for _, v9 in { -0.24, 0.24 } do
			for _, v10 in { leg.toeZ, leg.heelZ } do
				minY = math.min(minY, (v8 + v7 * (Vector3.new(v9, 0, v10) - vector3_4)).Y)
			end
		end

		return v8, minY
	end

	local v7, v8 = pose(p2)

	if groundY + 0.04 <= v8 then
		return v7, v6, p2
	end

	for i = 1, 40 do
		for _, v9 in { -1, 1 } do
			local v10 = p2 + v9 * i * 0.05235987755982989

			if not (v10 >= -1.5533430342749532 and v10 <= 0.6108652381980153) then
				continue
			end

			local v11, v12 = pose(v10)

			if groundY + 0.04 <= v12 then
				return v11, v6, v10
			end
		end
	end

	return v7 + Vector3.new(0, groundY + 0.04 - v8, 0), v6, p2
end

local function heightIn(family, ball: Vector3, groundY: number) -- 1 equivalent call inferred from this helper
	if not family.reach then
		return 0
	end

	local v4 = ball.Y - (groundY + BALL_RADIUS)
	local v5 = family.ballHeight[1]
	local v6 = family.ballHeight[2]
	return (math.clamp((v4 - v5) / math.max(v6 - v5, 0.001), 0, 1))
end

local function contactPitch(family, p: number) -- 1 equivalent call inferred from this helper
	if not family.pitchHigh then
		return family.pitch
	end

	return lerp(family.pitch, family.pitchHigh, p) -- inferred equivalent call
end

local function pitchFromShin(object, p: number, vector3: Vector3, vector3_2: Vector3, p2: number, p3: number, vector3_3: Vector3, pitchK: number)
	local leg = object.m.legs[p]
	local vector = vector3_2 - IK.twoBone(vector3, vector3_2, leg.limb.upperLength, leg.limb.lowerLength, vector3_3)
	local vector3_4 = Vector3.new(-math.sin(p2), 0, -math.cos(p2))
	return pitchK + wrapAngle(math.atan2(vector.Y, (vector:Dot(vector3_4))) + 1.5707963267948966 - p3 - pitchK) -- inferred equivalent call
end

function KickLegs.kneePole(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, vector3_5: Vector3?)
	local vector = vector3_2 - vector3
	local v4 = not vector3_5 and Vector3.new(0, 1, 0) or -vector3_5
	local dot = vector:Dot(vector3_3)
	local dot2 = vector:Dot(v4)
	local v5 = math.sqrt(dot * dot + dot2 * dot2)

	if v5 < 0.001 then
		return vector3_3
	end

	local v6 = dot / v5
	return (vector3_3 * -(dot2 / v5) + v4 * v6 + vector3_4 * 0.12).Unit
end

function KickLegs:init()
	self.kick = nil
	self.kickS = nil
	self.kickTrack = { {}, {} }
	HeaderBody.init(self)
	BicycleBody.init(self)
	DiveBody.init(self)
end

local function holdLead(p) -- 4 equivalent calls inferred from this helper
	local family = p.family
	return math.max(p.plantAt - 0.03 + 0.04 * family.backLift, family.swing + 0.06) + 0.04
end

local function newState(_, kick, time: number)
	local state = {
		id = kick.id,
		spec = kick,
		K = kick.leg,
		P = 3 - kick.leg,
		start = time,
		tc = 0,
		stageP = "gait",
		stageK = "gait",
		committed = false,
		done = false,
		doneAt = nil,
		landSpot = nil,
		pitchK = nil,
		pitchP = nil
	}
	local v4

	if kick.hold then
		v4 = holdLead(kick) -- inferred equivalent call
	else
		v4 = kick.at
	end

	state.tc = time + v4
	return state
end

local function times(p, magnitude: number)
	local family = p.spec.family
	local tc = p.tc
	local v4 = tc - p.spec.plantAt
	local v5 = math.clamp((magnitude - 4) / 10, 0, 1)
	local v6 = math.min(v4 - (v5 * 0.13 + -0.03 + 0.04 * family.backLift), tc - family.swing - 0.06)
	local v7 = tc - family.swing

	local landAt = family.landAt
	return v4, v6, v7, tc, tc + (landAt + (math.max(family.landAt * 0.7, 0.2) - landAt) * v5), v5
end

local function bodyVel(p) -- 7 equivalent calls inferred from this helper
	return flat(p.vel) -- inferred equivalent call
end

local function plantSpot(object, state, p) -- 2 equivalent calls inferred from this helper
	local plant = state.spec.plant

	if state.plantFor ~= plant then
		local groundAt = object:groundAt(plant, p.groundY)
		state.plantFor = plant
		state.plantGround = Vector3.new(plant.X, groundAt, plant.Z)
	end

	return state.plantGround
end

local function hipAt(object, data, p: number, p2: number, p3: number)
	local leg = object.m.legs[p]
	local v4 = data.pos + bodyVel(data) * (p2 - p3) -- inferred equivalent call
	local v5 = data.yawRot * Vector3.new(leg.hipA0.X, 0, 0)
	local v6 = data.groundY + object.m.pelvisHeight + leg.hipA0.Y - 0.12 - (object.kickDrop or 0)
	return (Vector3.new(v4.X + v5.X, v6, v4.Z + v5.Z))
end

local function handBack(object, state, _)
	local k = state.K
	local p = state.P
	local beta = object.beta
	object.phase = (1 - v2[k] + 0.002) % 1

	for k2, leg in object.legs do
		local v4 = (object.phase + v2[k2]) % 1

		if k2 == p and state.stageP == "released" then
			if not leg.planted then
				local v5 = math.clamp(leg.swingS or 0, 0, 0.95)
				leg.liftBeta = math.min((v4 - v5) / (1 - v5), v4)
			end

			leg.lastP = v4
		else
			leg.lastP = v4
			leg.skip = false
			leg.aim = nil
			leg.swingTurn = nil
			leg.cross = 0
			leg.heelUp = 0
			leg.bow = 0
			leg.bend = nil
			leg.touchW = 0
			leg.landShift = nil
			leg.appliedShift = nil
			leg.planted = true
			leg.ground = leg.curGround
			leg.yaw = leg.curYaw
			leg.swingS = nil
			leg.remaining = 0

			if k2 == p and beta <= v4 and object.moving then
				leg.planted = false
				leg.liftBeta = v4
				leg.liftGround = leg.curGround
				leg.arcFrom = leg.curGround
				leg.liftYaw = leg.curYaw
				leg.liftPitch = leg.pitch
				leg.landGround = leg.curGround
				leg.landYaw = leg.curYaw
				leg.stanceT = nil
			else
				local stanceT

				if object.gaitActive then
					stanceT = math.min(v4 / math.max(beta, 0.05), 1)
				end

				leg.stanceT = stanceT
			end
		end
	end

	state.done = true
	state.doneAt = object.time
end

function KickLegs:gait(data, _: number)
	if self.kickTrack == nil then
		KickLegs.init(self)
	end

	local time = self.time
	local dt = data.dt

	for i = 1, 2 do
		local v4 = self.kickTrack[i]
		local at = ankleOf(self, i) -- inferred equivalent call
		v4.vel = not (v4.at and dt > 0) and Vector3.new(0, 0, 0) or (at - v4.at) / dt
		v4.at = at
	end

	HeaderBody.gait(self, data)
	BicycleBody.gait(self, data)
	DiveBody.gait(self, data)
	local kick = self.kick

	if kick and kick.family and kick.family.header then
		kick = nil
	end

	local ghost = self.kickS

	if ghost and ghost.done and time - ghost.doneAt > 0.32 then
		self.kickS = nil

		self:setLayer("Kick", 0)
		ghost = nil
	end

	if
		kick
		and kick.id ~= self.kickLastId
		and kick.at > 0.02
		and (not ghost or kick.id ~= ghost.id and (ghost.done or not ghost.committed))
	then
		self.kickLastId = nil

		local kickS = newState(self, kick, time)

		if ghost and ghost.spec.hold then
			local v4

			if ghost.spec.family.name == kick.family.name then
				v4 = true
			else
				local header = ghost.spec.family.header or kick.family.header
				v4 = not header
			end

			if ghost.done or ghost.P ~= kickS.P or ghost.stageP ~= "planted" or not v4 then
				if not ghost.done then
					ghost.done = true
					ghost.doneAt = time
					ghost.frozenT = time
				end

				kickS.ghost = ghost
			elseif flat(ghost.plantAt - kick.plant).Magnitude < (kick.family.keepPlant or 0.7) then -- inferred equivalent call
				kickS.fromHold = true
				kickS.start = ghost.start
				kickS.tc = ghost.tc
			else
				if not ghost.done then
					ghost.done = true
					ghost.doneAt = time
					ghost.frozenT = time
				end

				kickS.ghost = ghost
			end
		end

		self.kickS = kickS
		ghost = kickS
	end

	if ghost and ghost.ghost and time - ghost.ghost.doneAt > 0.32 then
		ghost.ghost = nil
	end

	if not ghost or ghost.done then
		return
	end

	if kick and kick.id == ghost.id then
		ghost.spec = kick

		if not kick.hold or ghost.stageP ~= "swing" then
			local v4

			if kick.hold then
				v4 = holdLead(kick) -- inferred equivalent call
			elseif ghost.fromHold then
				local at = kick.at
				v4 = math.min(at, holdLead(kick)) -- inferred equivalent call
			else
				v4 = kick.at
			end

			ghost.tc += math.clamp(time + v4 - ghost.tc, -0.02, 0.02)
		end
	elseif ghost.spec.hold and ghost.stageP ~= "swing" then
		ghost.done = true
		ghost.doneAt = time
		ghost.frozenT = time
		return
	elseif not ghost.committed then
		if ghost.stageP == "swing" then
			ghost.aborted = true
		else
			self.kickS = nil
			self:setLayer("Kick", 0)
			return
		end
	end

	if ghost.committed then
		self.kickLastId = ghost.id
	end

	self:setLayer("Kick", 1, frozen)

	self.touch = {}
	self.sole = nil

	if ghost.committed then
		self.ballAt = nil
	end

	local magnitude = bodyVel(data).Magnitude -- inferred equivalent call
	local v4, v5, _, v6, v7, run = times(ghost, magnitude)
	local p = ghost.P
	local k = ghost.K
	local leg = self.legs[p]
	local leg2 = self.legs[k]
	local spec = ghost.spec

	if ghost.stageP == "gait" and self.gaitActive and self.moving then
		local freq = self.freq
		local v8 = (self.phase + v2[p]) % 1
		local v9 = v4 - time

		if v9 > 0.02 then
			local v10 = freq
			local v11 = 1e999

			for i = 0, 2 do
				local v12 = (i + 1 - v8) / v9
				local v13 = math.abs((math.log(v12 / freq)))

				if not (v13 < v11) then
					continue
				end

				v10 = v12
				v11 = v13
			end

			local v12 = math.clamp(v10, freq * 0.8, freq * 1.25)
			self.phase = (self.phase + (v12 - freq) * dt) % 1
		end
	end

	if ghost.stageP == "gait" then
		local v8 = flat(leg.ground - spec.plant).Magnitude < (spec.family.keepPlant or 0.7) -- inferred equivalent call
		local v9 = math.clamp((1 - self.beta) / math.max(self.freq, 0.5), 0.16, 0.36)

		if leg.planted and v8 and (not self.moving or ghost.fromHold) then
			ghost.stageP = "planted"
			ghost.plantAt = leg.ground
			ghost.plantYaw = leg.yaw
		elseif
			spec.hold
			or not leg.planted and time + leg.remaining - v4 > -0.15 and time + leg.remaining - v4 < 0.18
			or leg.planted and v4 - v9 <= time
		then
			if spec.hold then
				v4 = time + (leg.planted and 0.22 or math.clamp(leg.remaining or 0, 0.08, 0.22))
				ghost.tc = v4 + spec.plantAt
			end

			ghost.stageP = "swing"
			ghost.p0 = self.kickTrack[p].at
			ghost.v0 = leg.planted and Vector3.new(0, 0, 0) or self.kickTrack[p].vel
			ghost.tp0 = time
			ghost.fromGround = leg.planted
			ghost.yaw0 = leg.curYaw
			ghost.pitch0 = leg.pitch
		end
	end

	if ghost.stageP == "swing" and v4 <= time then
		ghost.stageP = "planted"
		ghost.plantAt = plantSpot(self, ghost, data) -- inferred equivalent call
		ghost.plantYaw = spec.plantYaw

		if ghost.aborted then
			leg.planted = true
			leg.ground = leg.curGround
			leg.yaw = leg.curYaw

			if spec.hold then
				ghost.done = true
				ghost.doneAt = time
				ghost.frozenT = time
			else
				self.kickS = nil
				self:setLayer("Kick", 0)
			end

			return
		end
	end

	local v8 = spec.hold

	if not v8 then
		v8 = ghost.fromHold

		if v8 then
			local at = spec.at
			v8 = holdLead(spec) + 0.02 < at -- inferred equivalent call
		end
	end

	if ghost.stageK == "gait" and ghost.stageP ~= "gait" and not (ghost.aborted or v8) then
		local v9 = not leg2.planted

		if v9 then
			if (leg2.swingS or 0) < 0.5 then
				v9 = v4 - 0.3 <= time
			else
				v9 = false
			end
		end

		if v9 or v5 <= time then
			ghost.stageK = "swing"
			ghost.committed = true
			ghost.k0 = self.kickTrack[k].at
			ghost.kv0 = leg2.planted and Vector3.new(0, 0, 0) or self.kickTrack[k].vel
			ghost.tk0 = time
			ghost.kyaw0 = leg2.curYaw
			ghost.kpitch0 = leg2.pitch
			ghost.kGround0 = leg2.curGround
		end
	end

	if ghost.stageP == "planted" and v6 + 0.02 < time and ghost.plantAt and magnitude > 3 and self.gaitActive then
		local vector = flat(data.pos) + flat(data.yawRot * Vector3.new(self.m.legs[p].hipA0.X, 0, 0)) - flat(ghost.plantAt) -- inferred equivalent call
		local dot = vector:Dot(bodyVel(data).Unit) -- inferred equivalent call
		local v9 = math.max(self.freq, 0.5)

		if dot > 1.7 or v7 - (0.56 - self.beta) / v9 <= time then
			self.phase = (self.beta + 0.001 - v2[p]) % 1
			leg.lastP = self.beta + 0.001
			leg.planted = true
			leg.ground = leg.curGround
			leg.yaw = leg.curYaw
			leg.skip = false
			ghost.stageP = "released"
		end
	end

	if ghost.stageK == "swing" and v7 <= time then
		handBack(self, ghost, data)
	end

	ghost.run = run
end

local function drivePlant(object, kickS, p: number, p2, p3, _: number, time: number)
	local spec = kickS.spec
	local v4 = times(kickS, bodyVel(p3).Magnitude) -- inferred equivalent call
	local family = spec.family

	if kickS.stageP == "swing" then
		local plantYaw = spec.plantYaw
		local v5 = 0.18 * (kickS.run or 0)
		local landGround = plantSpot(object, kickS, p3) -- inferred equivalent call
		local _, v6 = object:footPose(p, landGround, plantYaw, p2.normal, v5)
		local v7 = bodyVel(p3) * 0.15 - Vector3.new(0, 3, 0) -- inferred equivalent call
		local v8, _ = hermite(kickS.p0, kickS.v0, kickS.tp0, v6, v7, v4, time)
		local swingS = math.clamp((time - kickS.tp0) / math.max(v4 - kickS.tp0, 0.001), 0, 1)

		if kickS.fromGround then
			v8 += Vector3.new(0, 1, 0) * (swingS * 1.8 * (1 - swingS))
		end

		local curYaw = kickS.yaw0 + wrapAngle(plantYaw - kickS.yaw0) * smoothstep(swingS) -- inferred equivalent call
		local pitch = lerp(kickS.pitch0, v5, smoothstep(swingS)) -- inferred equivalent call
		p2.planted = false
		p2.swingS = swingS
		p2.stanceT = nil
		p2.remaining = math.max(v4 - time, 0)
		p2.landGround = landGround
		p2.landYaw = plantYaw
		p2.curYaw = curYaw
		p2.pitch = pitch
		p2.curGround = groundFor(object, p, v8, curYaw, p2.normal, pitch)
	else
		local plantAt = kickS.plantAt
		p2.planted = true
		p2.ground = plantAt
		p2.yaw = kickS.plantYaw
		p2.curGround = plantAt
		p2.curYaw = kickS.plantYaw
		p2.stanceT = nil
		p2.swingS = nil
		p2.remaining = 0
		local v5 = time - v4
		local pitch = 0.18 * (kickS.run or 0) * (1 - smoothstep(v5 / 0.07)) -- inferred equivalent call
		local v6 = -0.45 * family.hop * smoothstep((time - kickS.tc - 0.04) / 0.16) -- inferred equivalent call

		if v6 < -0.001 then
			pitch = v6
		end

		p2.pitch = pitch
	end
end

local function mirrored(p: number, vector3: Vector3) -- 1 equivalent call inferred from this helper
	return (Vector3.new(vector3.X * v[p], vector3.Y, vector3.Z))
end

local function mirroredRot(p: number, cframe: CFrame) -- 1 equivalent call inferred from this helper
	if v[p] > 0 then
		return cframe
	end

	local xVector = cframe.XVector
	local yVector = cframe.YVector
	return CFrame.fromMatrix(
		Vector3.new(0, 0, 0),
		Vector3.new(xVector.X, -xVector.Y, -xVector.Z),
		(Vector3.new(-yVector.X, yVector.Y, yVector.Z))
	)
end

local function footAngles(cframe: CFrame) -- 1 equivalent call inferred from this helper
	local xVector = cframe.XVector
	local yVector = cframe.YVector
	local zVector = cframe.ZVector
	return
		math.asin((math.clamp(-zVector.Y, -1, 1))),
		math.atan2(zVector.X, zVector.Z),
		(math.atan2(xVector.Y, yVector.Y))
end

local function unitLerp(vector3: Vector3, vector3_2: Vector3, p: number) -- 4 equivalent calls inferred from this helper
	local lerped = vector3:Lerp(vector3_2, p)
	return if lerped.Magnitude > 0.001 then lerped.Unit else vector3_2
end

local function driveRunKick(object, state, p: number, state2, data, p2: number)
	local spec = state.spec
	local family = spec.family
	local poses = family.poses
	local v4 = math.clamp(spec.power, 0, 1)
	local vector = bodyVel(data) -- inferred equivalent call
	local _, _, v5, v6, v7, v8 = times(state, vector.Magnitude)
	local vector2 = data.yawRot * Vector3.new(0, 0, -1)
	local v9 = flat(spec.dir) -- inferred equivalent call
	local v10 = if v9.Magnitude > 0.001 then v9.Unit else vector2

	local v11 = vector2:Cross(Vector3.new(0, 1, 0)) * v[p]
	local groundY = data.groundY
	local leg = object.m.legs[p]
	local v12 = (leg.limb.upperLength + leg.limb.lowerLength) * 0.985
	local vector3 = Vector3.new(0, leg.ankleH, 0)
	state.hFrac = 0
	local function body(vector3_2: Vector3) -- 6 equivalent calls inferred from this helper
		return data.yawRot * mirrored(p, vector3_2) -- inferred equivalent call
	end

	local function bodyRot(foot: CFrame) -- 3 equivalent calls inferred from this helper
		local yawRot = data.yawRot
		foot = mirroredRot(p, foot) -- inferred equivalent call
		return yawRot * foot
	end

	local v13, v14, v15 = contactPose(object, p, spec.ball, v10, family.part, family.turnOut, family.pitch, groundY)
	local v16 = math.max(
		(family.speed[1] + (family.speed[2] - family.speed[1]) * v4) / family.ratio - vector:Dot(v10),
		25
	)

	local ankle = poses.lift.ankle
	local vector4 = body(ankle) -- inferred equivalent call

	local ankle2 = poses.contact.ankle
	local vector5 = body(ankle2) -- inferred equivalent call

	local ankle3 = poses.follow.ankle
	local vector6 = body(ankle3) -- inferred equivalent call

	local cross = vector4:Cross(vector6)
	local vector7

	if cross.Magnitude > 0.001 then
		vector7 = cross.Unit
	else
		vector7 = v11
	end

	local v17 = vector5 - vector7 * vector5:Dot(vector7)
	local v18 = not (v17.Magnitude > 0.001) and -Vector3.new(0, 1, 0) or v17.Unit
	local vector8 = vector7:Cross(v18)

	if vector8:Dot(vector6 - vector4) < 0 then
		vector8 = -vector8
	end

	local function polar(vector9: Vector3)
		local dot = vector9:Dot(vector8)
		local dot2 = vector9:Dot(v18)
		return math.atan2(dot, dot2), math.sqrt(dot * dot + dot2 * dot2), vector9:Dot(vector7)
	end

	local function unpolar(vector3_2: Vector3, p3: number, p4: number, p5: number) -- 2 equivalent calls inferred from this helper
		return vector3_2 + vector8 * (p4 * math.sin(p3)) + v18 * (p4 * math.cos(p3)) + vector7 * p5
	end

	local tk0 = state.tk0
	local tb = math.max(v5, tk0 + 0.04)
	local v19 = hipAt(object, data, p, tb, p2)
	local v20 = hipAt(object, data, p, v6, p2)
	local dot = vector4:Dot(vector8)
	local dot2 = vector4:Dot(v18)
	local v21 = math.atan2(dot, dot2)
	local v22 = math.sqrt(dot * dot + dot2 * dot2)
	local dot3 = vector4:Dot(vector7)

	local vector9 = v13 - v20
	local dot4 = vector9:Dot(vector8)
	local dot5 = vector9:Dot(v18)
	local v23 = math.atan2(dot4, dot5)
	local v24 = math.sqrt(dot4 * dot4 + dot5 * dot5)
	local dot6 = vector9:Dot(vector7)
	local dot7 = vector6:Dot(vector8)
	local dot8 = vector6:Dot(v18)
	local v25 = math.atan2(dot7, dot8)
	local v26 = math.sqrt(dot7 * dot7 + dot8 * dot8)
	local dot9 = vector6:Dot(vector7)

	local v27 = math.min(v22, v12)
	local v28 = math.min(v24, v12)
	local v29 = math.min(v26, v12)

	local v30 = math.min(v16 / math.max(v28, 1), math.max(v23 - v21, 0.05) * 2.5 / math.max(v6 - tb, 0.03))
	local tf = math.min(v6 + math.clamp(math.max(v25 - v23, 0.1) * 2 / v30, 0.07, 0.22), v6 + (v7 - v6) * 0.6)
	local v31 = (v28 - v27) / math.max(v6 - tb, 0.03) * 0.8
	local v32 = (dot6 - dot3) / math.max(v6 - tb, 0.03)

	local v35 = flat(hipAt(object, data, p, v7, p2)) + vector2 * 0.35 + vector * 0.06 + v11 * 0.05 -- inferred equivalent call
	local vector3_2 = Vector3.new(v35.X, groundY, v35.Z)

	if state.landSpot then
		vector3_2 = state.landSpot:Lerp(vector3_2, 1 - math.exp(-data.dt / 0.05))
	end

	state.landSpot = vector3_2
	local landYaw = yawOf(vector2) - v[p] * 0.1 -- inferred equivalent call
	local v37 = 0.12 * v8
	local _, v38 = object:footPose(p, vector3_2, landYaw, state2.normal, v37)

	local v39 = hipAt(object, data, p, p2, p2)
	local v40 = bodyRot(poses.lift.foot) -- inferred equivalent call
	local v41 = bodyRot(poses.contact.foot) -- inferred equivalent call
	local v42 = bodyRot(poses.follow.foot) -- inferred equivalent call
	local pole = poses.lift.pole
	local kPole = body(pole) -- inferred equivalent call

	local pole2 = poses.contact.pole
	local v44 = body(pole2) -- inferred equivalent call

	local pole3 = poses.follow.pole
	local v45 = body(pole3) -- inferred equivalent call
	local v46

	if p2 < tb then
		v46 = hermite(state.k0, state.kv0, tk0, v19 + vector4, vector, tb, p2)
		local v47 = smoothstep((p2 - tk0) / math.max(tb - tk0, 0.001)) -- inferred equivalent call
		kPole = unitLerp(KickLegs.kneePole(v39, v46, vector2, v11), kPole, v47) -- inferred equivalent call
	elseif p2 < tf then
		local v47, v48, v49

		if p2 < v6 then
			v47 = hermite1(v21, 0, tb, v23, v30, v6, p2)
			v48 = hermite1(v27, 0, tb, v28, v31, v6, p2)
			v49 = hermite1(dot3, 0, tb, dot6, v32, v6, p2)
			local v50 = smoothstep((p2 - tb) / math.max(v6 - tb, 0.001)) -- inferred equivalent call
			kPole = unitLerp(kPole, v44, v50) -- inferred equivalent call
			v40 = v40:Lerp(v41, v50)
		else
			v47 = hermite1(v23, v30, v6, v25, 0, tf, p2)
			v48 = hermite1(v28, v31, v6, v29, 0, tf, p2)
			v49 = hermite1(dot6, v32, v6, dot9, 0, tf, p2)
			local v50 = smoothstep((p2 - v6) / math.max(tf - v6, 0.001)) -- inferred equivalent call
			kPole = unitLerp(v44, v45, v50) -- inferred equivalent call
			v40 = v41:Lerp(v42, v50)
		end

		v46 = unpolar(v39, v47, math.min(v48, v12), v49) -- inferred equivalent call
	else
		v46 = hermite(
			unpolar(hipAt(object, data, p, tf, p2), v25, v29, dot9), -- inferred equivalent call
			vector - Vector3.new(0, 4, 0),
			tf,
			v38,
			vector * 0.15 - Vector3.new(0, 3.5, 0),
			v7,
			p2
		)
		local v47 = smoothstep((p2 - tf) / math.max(v7 - tf, 0.001)) -- inferred equivalent call
		kPole = KickLegs.kneePole(v39, v46, vector2, v11)
		kPole = unitLerp(v45, kPole, v47) -- inferred equivalent call
		v40 = v42:Lerp(footRot(landYaw, v37), v47) -- inferred equivalent call
	end

	local kLift = 1 - smoothstep((p2 - tk0) / math.max((tb - tk0) * 0.6, 0.03)) -- inferred equivalent call
	local kAtBall = 1 - smoothstep(math.abs(p2 - v6) / 0.05) -- inferred equivalent call
	local kLanding = smoothstep((p2 - (v7 - 0.08)) / 0.08) -- inferred equivalent call
	local kRot = state.kRot0 or footRot(state.kyaw0, state.kpitch0) -- inferred equivalent call
	local kContact = footRot(v14, v15) -- inferred equivalent call
	local kLandRot = footRot(landYaw, v37) -- inferred equivalent call
	local cframe = v40:Lerp(kRot, kLift):Lerp(kContact, kAtBall):Lerp(kLandRot, kLanding)
	local v53 = 1 - smoothstep((p2 - (v6 - 0.09)) / 0.06) -- inferred equivalent call

	if v53 > 0 then
		local v54 = spec.ball - vector * math.max(v6 - p2, 0)

		for _ = 1, 2 do
			local v55 = cframe:Inverse() * (v54 - v46) + vector3
			local v56 = v55 - Vector3.new(
				math.clamp(v55.X, -0.24, 0.24),
				math.clamp(v55.Y, 0, 0.77),
				(math.clamp(v55.Z, leg.toeZ, leg.heelZ))
			)
			local v57 = v56.Magnitude - (BALL_RADIUS + 0.05)

			if v57 >= 0 then
				break
			end

			v46 += ((not (v56.Magnitude > 0.001) and Vector3.new(0, 1, 0) or -(cframe * v56.Unit)) + Vector3.new(0, 0.3, 0)).Unit * (-v57 * v53)
		end
	end

	if tk0 + 0.02 < p2 and p2 < v7 - 0.05 then
		local minY = 1e999

		for _, v54 in { -0.24, 0.24 } do
			for _, v55 in { leg.toeZ, leg.heelZ } do
				minY = math.min(minY, (v46 + cframe * (Vector3.new(v54, 0, v55) - vector3)).Y)
			end
		end

		if minY < groundY + 0.03 then
			v46 += Vector3.new(0, groundY + 0.03 - minY, 0)
		end
	end

	local pitchK, v55, kRoll = footAngles(cframe) -- inferred equivalent call
	state.kPole = kPole
	state.kFoot = cframe
	state.kYaw = v55
	state.kPF = 0
	state.kRoll = kRoll
	state.kAtBall = kAtBall
	state.kContact = kContact
	state.kLanding = kLanding
	state.kLandRot = kLandRot
	state.kLift = kLift
	state.kRot0 = kRot
	state.pitchK = pitchK

	state2.planted = false
	state2.stanceT = nil
	state2.swingS = math.clamp((p2 - tk0) / math.max(v7 - tk0, 0.001), 0, 1)
	state2.remaining = math.max(v7 - p2, 0)
	state2.landGround = vector3_2
	state2.landYaw = landYaw
	state2.curYaw = v55
	state2.pitch = wrapAngle(pitchK) -- inferred equivalent call
	state2.curGround = groundFor(object, p, v46, v55, state2.normal, state2.pitch)
	state.tf = tf
	state.tb = tb
	state.tP = v6 - spec.plantAt
end

local function driveKick(object, kickS, p: number, state, data, _: number, time: number)
	local spec = kickS.spec
	local family = spec.family

	if family.poses then
		driveRunKick(object, kickS, p, state, data, time)
		return
	end

	local v4 = math.clamp(spec.power, 0, 1)
	local vector = bodyVel(data) -- inferred equivalent call
	local magnitude = vector.Magnitude
	local tP, _, v5, v6, v7, v8 = times(kickS, magnitude)
	local v9 = flat(spec.dir) -- inferred equivalent call
	local vector2

	if v9.Magnitude > 0.001 then
		vector2 = v9.Unit
	else
		vector2 = data.yawRot * Vector3.new(0, 0, -1)
	end

	local v10 = vector2:Cross(Vector3.new(0, 1, 0)) * v[p]
	local groundY = data.groundY
	local leg = object.m.legs[p]

	local hFrac = heightIn(family, spec.ball, groundY) -- inferred equivalent call
	kickS.hFrac = hFrac

	local v11 = (family.roll or 0) * v[p]

	local v12, v13, v14 = contactPose(
		object,
		p,
		spec.ball,
		vector2,
		family.part,
		family.turnOut,
		contactPitch(family, hFrac), -- inferred equivalent call
		groundY,
		family.roll
	)

	local v15 = math.max(
		(family.speed[1] + (family.speed[2] - family.speed[1]) * v4) / family.ratio - vector:Dot(vector2),
		25
	)

	local v16 = hipAt(object, data, p, v6, time)
	local v17, v18

	if family.abduct then
		local vector3 = v12 - v16
		local vector4 = vector3 - vector2 * vector3:Dot(vector2)
		local v19 = math.clamp(math.atan2(vector4:Dot(v10), -vector4.Y), 0, 1.9198621771937625)
		v17 = -Vector3.new(0, 1, 0) * math.cos(v19) + v10 * math.sin(v19)
		v18 = v10 * math.cos(v19) + Vector3.new(0, 1, 0) * math.sin(v19)
	else
		v18 = v10
		v17 = -Vector3.new(0, 1, 0)
	end

	local function polar(vector3: Vector3, vector3_2: Vector3)
		local vector4 = vector3_2 - vector3
		local dot = vector4:Dot(vector2)
		local dot2 = vector4:Dot(v17)
		return math.atan2(dot, dot2), math.sqrt(dot * dot + dot2 * dot2), vector4:Dot(v18)
	end

	local function unpolar(vector3: Vector3, p2: number, p3: number, p4: number) -- 2 equivalent calls inferred from this helper
		return vector3 + vector2 * (p3 * math.sin(p2)) + v17 * (p3 * math.cos(p2)) + v18 * p4
	end

	local vector3 = v12 - v16
	local dot = vector3:Dot(vector2)
	local dot2 = vector3:Dot(v17)
	local v19 = math.atan2(dot, dot2)
	local v20 = math.sqrt(dot * dot + dot2 * dot2)
	local dot3 = vector3:Dot(v18)

	local v21 = (leg.limb.upperLength + leg.limb.lowerLength) * 0.985
	local v22 = math.min(v20, v21)
	local v23 = v15 / math.max(v22, 1)

	local v24 = data.yawRot * Vector3.new(0, 0, -1)

	if magnitude > 0.001 then
		v24 = v24:Lerp(vector / magnitude, smoothstep((magnitude - 1) / 3)) -- inferred equivalent call
	end

	local tk0 = kickS.tk0
	local tb = math.max(v5, tk0 + 0.04)
	local v25 = flat(vector2 * 0.3 + v24 * 0.7) -- inferred equivalent call
	local v26 = v25 + vector2 * math.max(0.35 - v25.Magnitude, 0)
	local vector4 = if v26.Magnitude > 0.001 then v26.Unit else vector2

	if kickS.kB then
		local v27 = tb <= time and 0 or 4 * data.dt
		local v28 = yawOf(kickS.kB) + math.clamp(wrapAngle(yawOf(vector4) - yawOf(kickS.kB)), -v27, v27) -- inferred equivalent call
		vector4 = Vector3.new(-math.sin(v28), 0, -math.cos(v28))
	end

	kickS.kB = vector4
	local v27 = vector4:Cross(Vector3.new(0, 1, 0)) * v[p]
	local v28

	if family.abduct then
		vector4 = vector2
		v28 = v17
		v27 = v18
	else
		v28 = -Vector3.new(0, 1, 0)
	end

	local backTh = family.backTh or -math.rad(28 + 32 * family.backLift)
	local v29 = backTh - math.rad(windUpOf(family, v4)) -- inferred equivalent call

	local v30 = v21 * 0.86
	local v31 = v21 * 0.5
	local backLift = family.backLift
	local v32 = (v30 + (v31 - v30) * backLift) * (not family.flow and 1 or 1 - v4 * 0.06)
	local v37 = math.clamp(dot3, 0, 0.6) + (family.part == "Inside" and 0.1 or 0) + (family.name == "Finesse" and 0.1 or 0) - (family.part == "Outside" and 0.1 or 0)
	local v38

	if family.followDeg then
		local v39 = family.followDeg[1]
		v38 = math.rad(v39 + (family.followDeg[2] - v39) * v4)
	else
		v38 = math.rad(15 + 55 * family.follow * (v4 * 0.5 + 0.5))
	end

	local v39

	if family.followDeg then
		v39 = math.max(math.min(v19 + v38, 2.181661564992912), v19 + 0.3490658503988659)
	else
		v39 = v19 + v38
	end

	local v40 = v39 - v19
	local v41

	if family.flow then
		v41 = math.clamp(v40 * 2.6 / v23, 0.12, 0.3)
	else
		v41 = math.clamp(v40 * 2 / v23, 0.07, 0.22)
	end

	local tf = math.min(v6 + v41, v6 + (v7 - v6) * 0.6)

	local v43 = (family.followCross or 0) * (v4 * 0.4 + 0.6)
	local v44

	if family.followReach then
		v44 = math.max(v22, v21 * family.followReach)
	else
		v44 = v21 * (family.followCross and 0.9 or 0.97)
	end

	local v45 = dot3 - (family.name == "Finesse" and 0.9 or family.part == "Inside" and 0.45 or 0.15) + (family.part == "Outside" and 0.6 or 0) - v43
	local v46 = not family.followCross and 0 or math.clamp((dot3 - v45) / v44, 0, 0.7)
	local v47 = v13 + wrapAngle(yawOf(vector2 * math.cos(v46) - v10 * math.sin(v46)) - yawOf(vector2)) -- inferred equivalent call
	local v49 = flat(hipAt(object, data, p, v7, time)) + vector2 * (0.35 + 0.7 * family.hop * v4 + (family.landAhead or 0) * (1 - v8)) + vector * 0.06 + flat(data.yawRot * Vector3.new( -- inferred equivalent call
		v[p] * (family.followCross and -0.2 or 0.05),
		0,
		0
	))
	local vector3_2 = Vector3.new(v49.X, groundY, v49.Z)

	if kickS.landSpot then
		vector3_2 = kickS.landSpot:Lerp(vector3_2, 1 - math.exp(-data.dt / 0.05))
	end

	kickS.landSpot = vector3_2
	local landYaw = yawOf(vector2) - v[p] * 0.1 -- inferred equivalent call
	local v51 = 0.12 * v8
	local _, v52 = object:footPose(p, vector3_2, landYaw, state.normal, v51)

	local kRoll = v11
	local v54 = hipAt(object, data, p, tb, time)
	local v55 = v54 + vector4 * (v32 * math.sin(v29)) + v28 * (v32 * math.cos(v29)) + v27 * v37
	local vector5 = v55 - v54
	local dot4 = vector5:Dot(vector2)
	local dot5 = vector5:Dot(v17)
	local v56 = math.atan2(dot4, dot5)
	local v57 = math.sqrt(dot4 * dot4 + dot5 * dot5)
	local dot6 = vector5:Dot(v18)
	local v58 = family.backLift * 0.9 + 0.35
	local v59 = -v14
	local v60, v61, kPF

	if time < tb then
		v60 = hermite(kickS.k0, kickS.kv0, tk0, v55, vector, tb, time)
		local v63 = (time - tk0) / math.max(tb - tk0, 0.001)
		v61 = kickS.kyaw0 + wrapAngle(v13 - kickS.kyaw0) * smoothstep(v63 * 1.3) -- inferred equivalent call
		local v64 = smoothstep(v63) -- inferred equivalent call
		kPF = (v58 - 0.3) * v64 + 0.3
		kRoll = v11 * smoothstep(v63) -- inferred equivalent call
	elseif time < tf then
		local v63 = hipAt(object, data, p, time, time)
		local v64, v65, v66

		if time < v6 then
			v64 = hermite1(v56, 0, tb, v19, v23, v6, time)
			v65 = hermite1(v57, 0, tb, v22, (v22 - v57) / math.max(v6 - tb, 0.03) * 0.8, v6, time)
			v66 = hermite1(dot6, 0, tb, dot3, (dot3 - dot6) / math.max(v6 - tb, 0.03), v6, time)
			local v67 = smoothstep((time - tb) / math.max(v6 - tb, 0.001)) -- inferred equivalent call
			kPF = v58 + (v59 - v58) * v67
		else
			v64 = hermite1(v19, v23, v6, v39, 0, tf, time)
			v65 = hermite1(v22, (v22 - v57) / math.max(v6 - tb, 0.03) * 0.8, v6, v44, 0, tf, time)
			v66 = hermite1(dot3, (dot3 - dot6) / math.max(v6 - tb, 0.03), v6, v45, 0, tf, time)
			local v67 = v59 * 0.8 + 0.1
			local v68 = smoothstep((time - v6) / math.max(tf - v6, 0.001)) -- inferred equivalent call
			kPF = v59 + (v67 - v59) * v68
		end

		v60 = unpolar(v63, v64, math.min(v65, v21), v66) -- inferred equivalent call

		if time < v6 then
			v61 = v13
		else
			v61 = v13 + wrapAngle(v47 - v13) * smoothstep((time - v6) / math.max(tf - v6, 0.001)) -- inferred equivalent call
		end
	else
		v60 = hermite(
			unpolar(hipAt(object, data, p, tf, time), v39, v44, v45), -- inferred equivalent call
			vector - Vector3.new(0, 4, 0),
			tf,
			v52,
			vector * 0.15 - Vector3.new(0, 3.5, 0),
			v7,
			time
		)
		local v63 = (time - tf) / math.max(v7 - tf, 0.001)
		v61 = v47 + wrapAngle(landYaw - v47) * smoothstep(v63) -- inferred equivalent call
		local v64 = v59 * 0.8 + 0.1
		local v65 = smoothstep(v63) -- inferred equivalent call
		kPF = v64 + (0 - v64) * v65
		kRoll = v11 * (1 - smoothstep(v63 * 1.4)) -- inferred equivalent call
	end

	local v63 = hipAt(object, data, p, time, time)
	local kPole

	if family.abduct then
		kPole = KickLegs.kneePole(v63, v60, vector2, v18, v17)
	else
		kPole = KickLegs.kneePole(v63, v60, vector2, v10)
	end

	local v65 = v60 - v63

	if family.kneeOut and v65.Magnitude > 0.3 then
		kPole = CFrame.fromAxisAngle(v65.Unit, v[p] * family.kneeOut) * kPole
	elseif family.part == "Inside" or family.name == "Finesse" then
		kPole = CFrame.Angles(0, -v[p] * family.turnOut * 0.8, 0) * kPole
	end

	if family.abduct and tb <= time and time < tf then
		local v66 = flat(v60 - IK.twoBone(v63, v60, leg.limb.upperLength, leg.limb.lowerLength, kPole)) -- inferred equivalent call

		if v66.Magnitude > 0.3 then
			local v67 = 1 - smoothstep(math.abs(time - v6) / 0.06) -- inferred equivalent call
			v61 = yawOf(v66) + wrapAngle(v13 - yawOf(v66)) * v67 -- inferred equivalent call
		end
	end

	local v66 = v60
	local v68 = pitchFromShin(object, p, v63, v66, v61, kPF, kPole, kickS.pitchK or state.pitch)

	if tk0 < time and time < tb then
		local vector3_3 = Vector3.new(0, leg.ankleH, 0)
		local v69 = 1 - smoothstep((time - tk0) / math.max((tb - tk0) * 0.6, 0.03)) -- inferred equivalent call
		local v70 = kickS.kRot0 or footRot(kickS.kyaw0, kickS.kpitch0) -- inferred equivalent call
		local function lowest(p2: number)
			local lerped = (footRot(v61, p2) * CFrame.Angles(0, 0, kRoll)):Lerp(v70, v69) -- inferred equivalent call
			local minY = 1e999

			for _, v71 in { -0.24, 0.24 } do
				minY = math.min(minY, (v60 + lerped * (Vector3.new(v71, 0, leg.toeZ) - vector3_3)).Y)
			end

			return minY
		end

		if lowest(v68) < groundY then
			local v71 = 0
			local v72 = 1.2

			for _ = 1, 12 do
				local midpoint = (v71 + v72) / 2

				if lowest(v68 + midpoint) < groundY then
					v71 = midpoint
				else
					v72 = midpoint
				end
			end

			v68 += v72
			kPF -= v72
		end
	end

	local kAtBall = 1 - smoothstep(math.abs(time - v6) / 0.05) -- inferred equivalent call
	local v70 = v68 + (v14 - v68) * kAtBall

	local kLanding = smoothstep((time - (v7 - 0.08)) / 0.08) -- inferred equivalent call
	local pitchK = v70 + (v51 - v70) * kLanding

	kickS.pitchK = pitchK

	if v6 + 0.01 < time and time < v7 - 0.05 then
		local v73 = footRot(v61, pitchK) * CFrame.Angles(0, 0, kRoll) -- inferred equivalent call
		local vector3_3 = Vector3.new(0, leg.ankleH, 0)
		local minY = 1e999

		for _, v74 in { -0.24, 0.24 } do
			for _, v75 in { leg.toeZ, leg.heelZ } do
				minY = math.min(minY, (v60 + v73 * (Vector3.new(v74, 0, v75) - vector3_3)).Y)
			end
		end

		if minY < groundY + 0.03 then
			v60 += Vector3.new(0, groundY + 0.03 - minY, 0)
		end
	end

	kickS.kPole = kPole
	kickS.kYaw = v61
	kickS.kPF = kPF
	kickS.kRoll = kRoll
	kickS.kAtBall = kAtBall
	kickS.kContact = footRot(v13, v14) * CFrame.Angles(0, 0, v11) -- inferred equivalent call
	kickS.kLanding = kLanding
	kickS.kLandRot = footRot(landYaw, v51) -- inferred equivalent call
	kickS.kLift = 1 - smoothstep((time - tk0) / math.max((tb - tk0) * 0.6, 0.03)) -- inferred equivalent call
	kickS.kRot0 = kickS.kRot0 or footRot(kickS.kyaw0, kickS.kpitch0) -- inferred equivalent call

	state.planted = false
	state.stanceT = nil
	state.swingS = math.clamp((time - tk0) / math.max(v7 - tk0, 0.001), 0, 1)
	state.remaining = math.max(v7 - time, 0)
	state.landGround = vector3_2
	state.landYaw = landYaw
	state.curYaw = v61
	state.pitch = wrapAngle(pitchK) -- inferred equivalent call
	local v74 = v60
	state.curGround = groundFor(object, p, v74, v61, state.normal, state.pitch)
	kickS.tf = tf
	kickS.tb = tb
	kickS.tP = tP
end

function KickLegs.leg(p, p2: number, p3, p4, p5: number): boolean
	local kickS = p.kickS

	if not kickS or kickS.done then
		return false
	end

	local time = p.time

	if p2 == kickS.P and kickS.stageP ~= "gait" and kickS.stageP ~= "released" then
		drivePlant(p, kickS, p2, p3, p4, p5, time)
		return true
	end

	if p2 ~= kickS.K or kickS.stageK == "gait" then
		return false
	end

	driveKick(p, kickS, p2, p3, p4, p5, time)
	return true
end

local function weight(p, data)
	local time = p.time
	local tb = data.tb or data.tc - data.spec.family.swing
	local v4 = smoothstep((time - data.start) / math.clamp(tb - data.start, 0.06, 0.25)) -- inferred equivalent call
	local v5

	if data.done then
		v5 = 1 - smoothstep((time - data.doneAt) / 0.32) -- inferred equivalent call
	else
		v5 = 1
	end

	return v4 * v5
end

local function rel(p, data) -- 3 equivalent calls inferred from this helper
	local family = data.spec.family

	return
		(data.frozenT or p.time) - data.tc,
		-data.spec.plantAt,
		(data.tb or data.tc - family.swing) - data.tc,
		(data.tf or data.tc + 0.12) - data.tc,
		family.landAt
end

local function bodyOf(p, p2, data)
	local family = data.spec.family
	local v4 = weight(p, data)
	local v5, v6, v7, v8, v9 = rel(p, data) -- inferred equivalent call
	local v10 = v[data.K]
	local v11 = math.clamp(wrapAngle(yawOf(data.spec.dir) - p2.yaw), -0.8, 0.8) * 0.55 * (family.open or 1) -- inferred equivalent call
	local v12 = family.loft * -0.56 + 0.24 - (family.leanBack or 0) * (data.hFrac or 0)
	local v13 = (family.leanAway or 0.1 + 0.08 * family.loft + (family.name == "Finesse" and 0.14 or 0)) * (0.7 + 0.3 * data.spec.power)
	local v14, v15, v16

	if family.flow then
		local power = data.spec.power
		local v17 = windUpOf(family, power) / 45 + 1 -- inferred equivalent call

		local v18 = (family.overBall or 0) * (0.7 + 0.3 * power)
		local v19 = family.overBall and 0 or (family.followLean or 0) * (0.5 + 0.5 * power)
		local v20 = family.overBall and 0 or 0.05 + 0.05 * power
		local v21 = family.overBall and 2 or 1
		local v22 = family.overBall and 1.2 or 1
		v14 = curve(family, { -- inferred equivalent call
			{ v6 - 0.15, 0 },
			{ v7, -v10 * family.hipTurn * 0.8 * v17 },
			{ 0, v10 * family.hipTurn * 0.25 },
			{ v8, v10 * family.hipTurn * v22 },
			{ v9 + 0.1, v10 * family.hipTurn * 0.4 },
			{ v9 + 0.4, 0 }
		}, v5)
		v15 = curve(family, { -- inferred equivalent call
			{ v6 - 0.1, 0 },
			{ v7, v12 * 0.3 - v20 + v18 * 1.1 },
			{ 0, v12 + 0.12 + v18 * 0.8 },
			{ v8, v12 * 0.6 - v19 + v18 * 0.8 },
			{ v9, 0.15 + v18 * 0.5 },
			{ v9 + 0.4, 0 }
		}, v5)
		v16 = curve(family, { -- inferred equivalent call
			{ v6 - 0.1, 0 },
			{ v7, -v10 * v13 * v21 * (0.5 + 0.3 * power) },
			{ 0, -v10 * v13 * v21 },
			{ v8, -v10 * v13 * v21 * 0.8 },
			{ v9, -v10 * v13 * 0.2 },
			{ v9 + 0.35, 0 }
		}, v5)
	else
		v14 = keyed({
			{ v6 - 0.15, 0 },
			{ v7, -v10 * family.hipTurn * 0.8 },
			{ 0, v10 * family.hipTurn * 0.25 },
			{ v8, v10 * family.hipTurn },
			{ v9 + 0.1, v10 * family.hipTurn * 0.4 }
		}, v5)
		v15 = keyed({
			{ v6 - 0.1, 0 },
			{ v7, v12 * 0.4 + 0.04 },
			{ 0, v12 },
			{ v8, v12 * 0.8 - 0.06 },
			{ v9, 0.05 }
		}, v5)
		v16 = keyed({
			{ v6 - 0.1, 0 },
			{ v7, -v10 * v13 * 0.5 },
			{ 0, -v10 * v13 },
			{ v8, -v10 * v13 * 0.8 },
			{ v9, 0 }
		}, v5)
	end

	return (v14 + v11) * v4, v15 * v4, v16 * v4, v11 * v4
end

function KickLegs:body(p, p2: number, p3: number, p4: number)
	local body, v4, v5 = HeaderBody.body(self, p, p2, p3, p4)
	local body2, v6, v7 = BicycleBody.body(self, p, body, v4, v5)
	local body3, v8, v9 = DiveBody.body(self, p, body2, v6, v7)
	local kickS = self.kickS

	if not kickS then
		self.kickOpen = 0
		return body3, v8, v9
	end

	local v10, v11, v12, kickOpen = bodyOf(self, p, kickS)
	local ghost = kickS.ghost

	if ghost then
		local v13, v14, v15, v16 = bodyOf(self, p, ghost)
		v10 += v13
		v11 += v14
		v12 += v15
		kickOpen += v16
	end

	self.kickOpen = kickOpen
	return body3 + v10, v8 + v11, v9 + v12
end

local function heightOf(p, data)
	local family = data.spec.family
	local v4 = weight(p, data)
	local v5, v6, _, v7, v8 = rel(p, data) -- inferred equivalent call
	local v9 = (0.12 + 0.2 * data.spec.power) * (0.6 + 0.4 * family.backLift) * (family.crouch or 1)

	if family.sink then
		v9 += lerp(family.sink[1], family.sink[2], data.hFrac or 0) -- inferred equivalent call
	end

	local v10 = 0.32 * family.hop * data.spec.power
	local v11

	if family.crouch then
		v11 = curve(family, { -- inferred equivalent call
			{ v6 - 0.08, 0 },
			{ v6 + 0.04, -v9 * 0.6 },
			{ 0, -v9 },
			{ v7, v10 * 0.7 - v9 * 0.75 },
			{ v8, -v9 * 0.5 - 0.06 },
			{ v8 + 0.35, 0 }
		}, v5)
	elseif family.flow then
		v11 = curve(family, { -- inferred equivalent call
			{ v6 - 0.08, 0 },
			{ v6 + 0.04, -v9 * 0.6 },
			{ 0, -v9 },
			{ v7, v10 - v9 * 0.3 + 0.04 },
			{ v8, -0.12 },
			{ v8 + 0.3, 0 }
		}, v5)
	else
		v11 = keyed({
			{ v6 - 0.08, 0 },
			{ v6 + 0.04, -v9 * 0.6 },
			{ 0, -v9 },
			{ v7, v10 - v9 * 0.3 },
			{ v8, -0.05 },
			{ v8 + 0.15, 0 }
		}, v5)
	end

	return v11 * v4, -math.min(v11, 0) * v4
end

function KickLegs:height()
	local kickS = self.kickS

	if not kickS then
		self.kickDrop = 0
		return 0
	end

	local v4, kickDrop = heightOf(self, kickS)
	local ghost = kickS.ghost

	if ghost then
		local v5, v6 = heightOf(self, ghost)
		v4 += v5
		kickDrop += v6
	end

	self.kickDrop = kickDrop
	return v4
end

function KickLegs.leap(p, p2: number?)
	return HeaderBody.leap(p, p2) + BicycleBody.leap(p, p2) + DiveBody.leap(p, p2)
end

function KickLegs.tip(p, cframe: CFrame, cframe2: CFrame)
	return DiveBody.tip(p, BicycleBody.tip(p, cframe, cframe2), cframe2)
end

function KickLegs.spin(p)
	return BicycleBody.spin(p) or DiveBody.spin(p)
end

function KickLegs.fallAt(p)
	return BicycleBody.fallAt(p) or DiveBody.fallAt(p)
end

function KickLegs.diving(p)
	return DiveBody.diving(p)
end

function KickLegs:stop()
	local kick = self.kick
	local kickS = self.kickS
	local headS = self.headS

	if kickS or kick then
		local kickLastId = if kickS then kickS.id else kick.id
		self.kickLastId = kickLastId
	end

	if headS or kick then
		local headLastId = if headS then headS.id else kick.id
		self.headLastId = headLastId
	end

	BicycleBody.stop(self)
	DiveBody.stop(self)
	self.kick = nil
	self.kickS = nil
	self.headS = nil
	self:setLayer("Kick", 0)
	self:setLayer("Header", 0)
end

local function kickLeg(object, kickS, data)
	local k = kickS.K
	local leg = object.legs[k]
	local leg2 = object.m.legs[k]
	local _, v4 = object:footPose(k, leg.curGround, leg.curYaw, leg.normal, leg.pitch)
	local v5 = data.pelvisCF * leg2.hipA0
	local cframe, cframe2, v6 = IK.solveLimb(leg2.limb, v5, v4, kickS.kPole)
	local v7 = kickS.kFoot

	if not v7 then
		local vector = v4 - v6
		local kYaw = kickS.kYaw
		local vector3 = Vector3.new(-math.sin(kYaw), 0, -math.cos(kYaw))
		v7 = (footRot(kYaw, math.atan2(vector.Y, (vector:Dot(vector3))) + 1.5707963267948966 - kickS.kPF) * CFrame.Angles(0, 0, kickS.kRoll or 0)):Lerp( -- inferred equivalent call
			kickS.kRot0,
			kickS.kLift
		):Lerp(
			kickS.kContact,
			kickS.kAtBall
		):Lerp(
			kickS.kLandRot,
			kickS.kLanding
		)
	end

	local q = data.q
	local side = leg2.side
	q[side .. "Hip"] = data.pelvisBone:Inverse() * cframe
	q[side .. "Knee"] = cframe:Inverse() * cframe2
	q[side .. "Ankle"] = cframe2:Inverse() * v7
end

local function kickArms(data, data2, p)
	local v4 = weight(data, data2)

	if v4 < 0.001 then
		return
	end

	local family = data2.spec.family
	local v5, v6, v7, v8, v9 = rel(data, data2) -- inferred equivalent call
	local q = p.q
	local v10 = family.arms * (0.6 + 0.4 * data2.spec.power)
	local v11 = windUpOf(family, data2.spec.power) / 45 + 1 -- inferred equivalent call

	for k, arm in data.m.arms do
		local v12 = v[k]
		local v13 = k == data2.K
		local v14, v15, v16

		if family.flow then
			if v13 then
				v14 = curve(family, { -- inferred equivalent call
					{ v6 - 0.1, 0.2 },
					{ v7, 0.35 + 0.55 * v10 },
					{ 0, 0.4 + 0.55 * v10 },
					{ v8, 0.3 + 0.35 * v10 },
					{ v9, 0.3 + 0.1 * v10 },
					{ v9 + 0.4, 0.2 }
				}, v5)
				v15 = curve(family, { -- inferred equivalent call
					{ v6 - 0.1, 0 },
					{ v7, -0.6 * v10 * v11 },
					{ 0, -0.1 * v10 },
					{ v8, 0.5 * v10 },
					{ v9, 0.2 * v10 },
					{ v9 + 0.4, 0 }
				}, v5)
				v16 = curve(family, { -- inferred equivalent call
					{ v6 - 0.1, 0.4 },
					{ v7, 0.55 },
					{ 0, 0.45 },
					{ v8, 0.75 },
					{ v9, 0.6 },
					{ v9 + 0.4, 0.4 }
				}, v5)
			else
				v14 = curve(family, { -- inferred equivalent call
					{ v6 - 0.1, 0.2 },
					{ v7, 0.6 + 0.8 * v10 },
					{ 0, 0.75 + 0.75 * v10 },
					{ v8, 0.55 + 0.5 * v10 },
					{ v9, 0.35 + 0.15 * v10 },
					{ v9 + 0.4, 0.2 }
				}, v5)
				v15 = curve(family, { -- inferred equivalent call
					{ v6 - 0.1, 0 },
					{ v7, 0.5 * v10 * v11 },
					{ 0, 0.25 * v10 },
					{ v8, -0.6 * v10 },
					{ v9, -0.25 * v10 },
					{ v9 + 0.4, 0 }
				}, v5)
				v16 = curve(family, { -- inferred equivalent call
					{ v6 - 0.1, 0.4 },
					{ v7, 0.35 },
					{ 0, 0.3 },
					{ v8, 0.6 },
					{ v9, 0.5 },
					{ v9 + 0.4, 0.4 }
				}, v5)
			end
		elseif v13 then
			v14 = keyed({
				{ v6 - 0.1, 0.2 },
				{ v7, 0.35 + 0.5 * v10 },
				{ 0, 0.4 + 0.55 * v10 },
				{ v8, 0.3 + 0.3 * v10 },
				{ v9 + 0.1, 0.2 }
			}, v5)
			v15 = keyed({
				{ v6 - 0.1, 0 },
				{ v7, -0.55 * v10 },
				{ 0, -0.15 * v10 },
				{ v8, 0.35 * v10 },
				{ v9 + 0.1, 0.05 }
			}, v5)
			v16 = keyed({
				{ v6 - 0.1, 0.4 },
				{ v7, 0.55 },
				{ 0, 0.45 },
				{ v8, 0.7 },
				{ v9 + 0.1, 0.45 }
			}, v5)
		else
			v14 = keyed({
				{ v6 - 0.1, 0.2 },
				{ v7, 0.6 + 0.75 * v10 },
				{ 0, 0.75 + 0.75 * v10 },
				{ v8, 0.5 + 0.45 * v10 },
				{ v9 + 0.1, 0.25 }
			}, v5)
			v15 = keyed({
				{ v6 - 0.1, 0 },
				{ v7, 0.45 * v10 },
				{ 0, 0.3 * v10 },
				{ v8, -0.45 * v10 },
				{ v9 + 0.1, -0.05 }
			}, v5)
			v16 = keyed({
				{ v6 - 0.1, 0.4 },
				{ v7, 0.35 },
				{ 0, 0.3 },
				{ v8, 0.55 },
				{ v9 + 0.1, 0.4 }
			}, v5)
		end

		local v17 = CFrame.Angles(0, 0, v12 * v14) * CFrame.Angles(v15, 0, 0)
		local cframe = CFrame.fromAxisAngle(arm.hinge, v16)
		local side = arm.side
		q[side .. "Shoulder"] = (q[side .. "Shoulder"] or CFrame.identity):Lerp(v17, v4)
		q[side .. "Elbow"] = (q[side .. "Elbow"] or CFrame.identity):Lerp(cframe, v4)
	end
end

function Layers.kinds.Kick(data, p, _: number, _)
	local kickS = data.kickS

	if not kickS then
		return
	end

	if kickS.stageK == "swing" and not kickS.done and kickS.kPole then
		kickLeg(data, kickS, p)
	end

	if kickS.ghost then
		kickArms(data, kickS.ghost, p)
	end

	kickArms(data, kickS, p)
	local q = p.q

	local kickOpen = data.kickOpen or 0

	if math.abs(kickOpen) > 0.0001 then
		q.Waist = CFrame.Angles(0, kickOpen * (data.tune.ShoulderCounter - 0.15), 0) * q.Waist
	end
end

KickLegs.contactPose = contactPose
KickLegs.groundFor = groundFor

return KickLegs