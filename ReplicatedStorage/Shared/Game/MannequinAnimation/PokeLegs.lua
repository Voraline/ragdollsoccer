local IK = require(script.Parent:WaitForChild("IK"))
local Layers = require(script.Parent:WaitForChild("Layers"))
local Tuning = require(script.Parent:WaitForChild("Tuning"))

local KickLegs = require(script.Parent:WaitForChild("KickLegs"))

local PokeLegs = {}

local v = { -1, 1 }
local v2 = { 0, 0.5 }
local Rules = require(script.Parent.Parent:WaitForChild("Dribble"):WaitForChild("Rules"))
local BALL_RADIUS = Rules.BALL_RADIUS

PokeLegs.REACH = 0.13
PokeLegs.HOLD = 0.07
PokeLegs.BACK = 0.22

PokeLegs.CONTACT = 0.14

PokeLegs.MAX_REACH = 7.5
PokeLegs.MAX_TURN = 1.7453292519943295
PokeLegs.MAX_HEIGHT = 2.4
local v3 = PokeLegs.REACH + PokeLegs.HOLD + PokeLegs.BACK

local v4 = { 0.1, 1 }

local v5 = { -0.9, 1.8 }

local frozen = table.freeze({ kind = "Poke" })

local v6 = {
	REACH_MIN = 0.12,
	SET_EARLY = 0.05,
	HOLD_MAX = 0.14,
	FOLLOW = 0.15,
	FOLLOW_SHARE = 0.8,
	BACK = 0.2,
	STRAIGHT = 0.95,
	DIP = { 0.12, 0.55 },
	DIP_MAX = 1.4,
	LUNGE = { -0.6, 1.5 },
	END_SPEED = 1.2,
	ARC = 0.3,
	SOLE_ARC = 0.8,
	SLOW = 6,
	TOE_IN = 0.35,
	TOE_OUT = 1.5,
	TOE_SLACK = 0.5,
	INSIDE_PITCH = 0.12,
	SOLE_PITCH = 0.3,
	SOLE_AT = Vector3.new(0, 0, -0.55),
	DROP = 4,
	STEP_SHORT = 1.9
}

PokeLegs.SLOW = v6.SLOW
PokeLegs.DROP = v6.DROP

local v7 = {
	READY = 0.04,
	HOLD_MAX = 0.1,
	GIVE = 0.12,
	BACK = 0.36,
	TURN = 1,
	LEAN = 0.2,
	LEAN_DROP = 0.45,
	LEAN_DROP_MAX = 0.3,
	LEAN_LOW = 0.05,
	LEAN_LOW_MAX = 0.1,
	CENTRE = 5.6,
	DIP_LOW = 0.15,
	DIP_MAX = 0.3,
	DIP = 0.12,
	GIVE_LEAN = 0.12,
	GIVE_DIP = 0.15,
	SHIFT = 2
}

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()

local function smoothstep(value: number) -- 19 equivalent calls inferred from this helper
	local v8 = math.clamp(value, 0, 1)
	return v8 * v8 * (3 - v8 * 2)
end

local function lerp(p: number, p2: number, p3: number) -- 13 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local function wrapAngle(p: number) -- 11 equivalent calls inferred from this helper
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

local function flat(vector3: Vector3) -- 31 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function yawOf(vector3: Vector3) -- 5 equivalent calls inferred from this helper
	return (math.atan2(-vector3.X, -vector3.Z))
end

local function footRot(p: number, p2: number) -- 3 equivalent calls inferred from this helper
	return CFrame.Angles(0, p, 0) * CFrame.Angles(p2, 0, 0)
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

local function hermite(vector3: Vector3, vector3_2: Vector3, p: number, vector3_3: Vector3, vector3_4: Vector3, p2: number, p3: number)
	local v8 = math.max(p2 - p, 0.001)
	local v9 = math.clamp((p3 - p) / v8, 0, 1)
	local v10 = v9 * v9
	local v11 = v9 * v9 * v9
	return vector3 * (v11 * 2 - v10 * 3 + 1) + vector3_2 * ((v11 - v10 * 2 + v9) * v8) + vector3_3 * (v10 * 3 - v11 * 2) + vector3_4 * ((v11 - v10) * v8)
end

local function ankleOf(object, i: number) -- 1 equivalent call inferred from this helper
	local leg = object.legs[i]
	local _, v8 = object:footPose(i, leg.curGround, leg.curYaw, leg.normal, leg.pitch)
	return v8
end

function PokeLegs:init()
	self.poke = nil
	self.pokeS = nil
	self.pokeFade = nil
	self.pokeTrack = { {}, {} }
end

function PokeLegs.pickLeg(p, vector3: Vector3, cframe: CFrame): number
	local leg = p.legs[1]
	local leg2 = p.legs[2]
	local function away(leg3) -- 2 equivalent calls inferred from this helper
		local curGround = leg3.curGround

		if typeof(curGround) ~= "Vector3" then
			return 1e999
		end

		return flat(vector3 - curGround).Magnitude -- inferred equivalent call
	end

	local vector3_2 = away(leg) -- inferred equivalent call
	local vector3_3 = away(leg2) -- inferred equivalent call

	if math.abs(vector3_2 - vector3_3) > 0.3 then
		return if vector3_2 < vector3_3 then 1 else 2
	elseif leg.planted == leg2.planted then
		if cframe:PointToObjectSpace(vector3).X >= 0 then
			return 2
		end

		return 1
	else
		return if leg.planted then 2 else 1
	end
end

function PokeLegs.active(p): boolean
	local pokeS = p.pokeS
	return pokeS ~= nil and not pokeS.done
end

function PokeLegs.free(p)
	local pokeS = p.pokeS
	local v8

	if pokeS == nil then
		return true
	end

	v8 = pokeS.done

	if not v8 then
		if pokeS.style == "chest" and pokeS.tH ~= 1e999 then
			return p.time >= pokeS.tH + 0.12
		end

		return false
	end

	return v8
end

local function fadeK(p, pokeFade) -- 4 equivalent calls inferred from this helper
	if pokeFade.style == "chest" and pokeFade.tE < 1e999 then
		return 1
	end

	return 1 - smoothstep((p.time - pokeFade.fadeAt) / 0.16) -- inferred equivalent call
end

local function fadeEnd(pokeFade) -- 1 equivalent call inferred from this helper
	if pokeFade.style == "chest" and pokeFade.tE < 1e999 then
		return pokeFade.tE
	end

	return pokeFade.fadeAt + 0.16
end

function PokeLegs.reaching(p)
	local pokeS = p.pokeS
	local v8

	if pokeS == nil then
		return false
	end

	v8 = not pokeS.done

	if v8 then
		if pokeS.style == nil then
			return p.time < pokeS.tH + 0.05
		end

		return false
	end

	return v8
end

function PokeLegs.firstTouch(p)
	local pokeS = p.pokeS

	if pokeS == nil or pokeS.done or pokeS.style == nil then
		return nil, 0
	end

	local style = pokeS.style

	if pokeS.style == "control" then
		return style, pokeS.K
	end

	return style, 0
end

local function targetOf(p, p2, data, p3: number)
	local poke = p.poke

	if not poke or poke.id ~= p2.id then
		return nil
	end

	if type(poke.target) == "function" then
		local success, result = pcall(poke.target, p3)

		if success and typeof(result) == "Vector3" and result == result then
			return result
		end

		return nil
	else
		local at = poke.at

		if typeof(at) == "Vector3" then
			return at
		end

		local offset = poke.offset

		if typeof(offset) ~= "Vector3" then
			return nil
		end

		local v8 = data.pos + data.yawRot * Vector3.new(offset.X, 0, offset.Z)
		return (Vector3.new(v8.X, data.groundY + offset.Y, v8.Z))
	end
end

local function lead(p) -- 2 equivalent calls inferred from this helper
	return (math.clamp(2 * p.dt, 0.025, 0.07))
end

local function hipAt(p, data, data2, k: number, p2: number, p3: number, p4: number)
	local leg = p.m.legs[k]

	local v8 = data.pos + flat(data.vel) * (math.max(p2 - p3, 0) * 0.8) -- inferred equivalent call
	local v9 = data.yawRot * CFrame.Angles(0, data2.turn * p4, 0) * Vector3.new(leg.hipA0.X, 0, leg.hipA0.Z)
	local v10 = data.groundY + p.m.pelvisHeight + leg.hipA0.Y - data2.dip * p4
	return Vector3.new(v8.X + v9.X, v10, v8.Z + v9.Z) + data2.dir * (data2.lunge * p4)
end

local function aim(object, state, data, target: Vector3, p: number)
	local k = state.K
	local v8 = flat(target - data.pos) -- inferred equivalent call
	local magnitude = v8.Magnitude
	state.target = target
	local dir2

	if magnitude > 0.3 then
		dir2 = v8 / magnitude
	else
		dir2 = flat(data.yawRot.LookVector).Unit -- inferred equivalent call
	end

	state.dir = dir2
	local frac = math.clamp((magnitude - 2) / 5, 0, 1)
	state.frac = frac
	state.dip = lerp(v4[1], v4[2], frac) -- inferred equivalent call
	state.lunge = lerp(v5[1], v5[2], frac) -- inferred equivalent call

	local open = math.clamp(wrapAngle(yawOf(state.dir) - data.yaw), -1.2, 1.2) -- inferred equivalent call
	state.open = open
	state.turn = math.clamp(open * 0.4 + v[k] * 0.22 * (frac * 0.5 + 0.5), -0.7, 0.7)
	state.leanS = -v[k] * (frac * 0.08 + 0.08)

	local leg = object.m.legs[k]
	local v9 = (leg.limb.upperLength + leg.limb.lowerLength) * 0.996
	state.dip = 0
	state.lunge = 0
	local v10 = hipAt(object, data, state, k, state.tR, p, 1)
	local dir = state.dir
	local v11 = lerp(v4[1], v4[2], frac) -- inferred equivalent call
	local v12 = v10
	local v13 = target
	local v14 = dir
	local dip = v11
	local lunge = 0
	local v15 = -0.35
	local yaw = 0
	local pitch = -0.35

	for _ = 1, 3 do
		local v16 = flat(target - (v10 + dir * lunge - Vector3.new(0, 1, 0) * dip)) -- inferred equivalent call
		v14 = if v16.Magnitude > 0.3 then v16.Unit else dir

		v13 = target + v14 * (BALL_RADIUS * 0.7)
		local v17
		v17, yaw, pitch = KickLegs.contactPose(object, k, v13, v14, "Toe", 0, v15, data.groundY)
		v12 = v17

		local function fit(p2: number)
			local v18 = v10.Y - p2 - v12.Y

			if v9 <= math.abs(v18) then
				return nil
			end

			local v19 = math.sqrt(v9 * v9 - v18 * v18)
			local vector = flat(v12 - v10) -- inferred equivalent call
			local dot = vector:Dot(dir)
			local v20 = dot * dot - vector:Dot(vector) + v19 * v19

			if v20 >= 0 then
				return dot - math.sqrt(v20)
			end

			return dot
		end

		local function dipFor(p2: number) -- 2 equivalent calls inferred from this helper
			local magnitude2 = flat(v12 - (v10 + dir * p2)).Magnitude -- inferred equivalent call
			local v18 = math.sqrt((math.max(v9 * v9 - magnitude2 * magnitude2, 0)))
			return v10.Y - v12.Y - v18
		end

		lunge = fit(v11) or 0

		if v5[2] < lunge then
			lunge = v5[2]
			dip = math.clamp(dipFor(lunge), v11, 1.7) -- inferred equivalent call
		elseif lunge < v5[1] then
			lunge = v5[1]
			dip = math.clamp(dipFor(lunge), 0.04, v11) -- inferred equivalent call
		else
			dip = v11
		end

		local v18 = v12 - (v10 + dir * lunge - Vector3.new(0, 1, 0) * dip)
		v15 = math.clamp(0.5707963267948966 - math.atan2(-v18.Y, (math.max(flat(v18):Dot(v14), 0.05))), -1.2, 0.35) -- inferred equivalent call
	end

	state.dip = dip
	state.lunge = lunge

	state.leanF = 0.12 - lunge * 0.12
	local v16 = v10 + dir * lunge - Vector3.new(0, 1, 0) * dip
	state.k = v14
	local v17 = v13 - v12
	local v18 = v12 - v16

	if v9 < v18.Magnitude then
		v12 = v16 + v18.Unit * v9
	end

	state.A = v12
	state.yaw = yaw
	state.pitch = pitch

	local v19 = state.a0

	if not v19 then
		local leg2 = object.legs[k]
		local _
		_, v19 = object:footPose(k, leg2.curGround, leg2.curYaw, leg2.normal, leg2.pitch)
	end

	local v0 = state.v0 or Vector3.new(0, 0, 0)
	local yaw0 = state.yaw0 or object.legs[k].curYaw or yaw
	local pitch0 = state.pitch0 or object.legs[k].pitch or 0

	local v20 = footRot(yaw, pitch):Inverse() * v17 + Vector3.new(0, 0, BALL_RADIUS) -- inferred equivalent call
	local v21 = math.min(state.t0, state.tR - 0.02)
	local tc = state.tR

	for i = 1, 13 do
		local v22 = i / 13
		local v23 = v21 + (state.tR - v21) * v22
		local v24 = v12

		if (hermite(v19, v0, v21, v24, v14 * 4, state.tR, v23) + Vector3.new(0, 1, 0) * (v22 * 1 * (1 - v22)) + footRot( -- inferred equivalent call
			yaw0 + wrapAngle(yaw - yaw0) * smoothstep(v22 / 0.7), -- inferred equivalent call
			lerp(pitch0, pitch, smoothstep(v22 / 0.8)) -- inferred equivalent call
		) * v20 - target).Magnitude <= BALL_RADIUS + 0.05 then
			tc = v23
			break
		end
	end

	state.tc = tc

	if isStudio and state.own then
		object.model:SetAttribute(
			"PokeDebug",
			string.format(
				"%.2f leg%d target(%.2f,%.2f,%.2f) ankle(%.2f,%.2f,%.2f) hip(%.2f,%.2f,%.2f) dip%.2f lunge%.2f stretch%.3f pitch%.2f contact%.3f",
				object.time - state.t0,
				k,
				target.X,
				target.Y,
				target.Z,
				v12.X,
				v12.Y,
				v12.Z,
				v16.X,
				v16.Y,
				v16.Z,
				state.dip,
				state.lunge,
				(v12 - v16).Magnitude / (leg.limb.upperLength + leg.limb.lowerLength),
				pitch,
				tc - state.t0
			)
		)
	end
end

local function controlPose(p, k: number, target: Vector3, p2: string, p3: number, p4: number, groundY: number)
	if p2 == "Inside" then
		return KickLegs.contactPose(
			p,
			k,
			target,
			Vector3.new(-math.sin(p3), 0, -math.cos(p3)),
			"Inside",
			0,
			p4,
			groundY
		)
	end

	local leg = p.m.legs[k]
	local v8 = footRot(p3, p4) -- inferred equivalent call
	return target + v8 * Vector3.new(0, BALL_RADIUS, 0) - v8 * (v6.SOLE_AT - Vector3.new(0, leg.ankleH, 0)), p3, p4
end

local function fitHips(vector3: Vector3, vector3_2: Vector3, dir: Vector3, p: number, p2: number, DIP_MAX: number, lunge)
	local function fit(p3: number)
		local v8 = vector3.Y - p3 - vector3_2.Y

		if p <= math.abs(v8) then
			return nil
		end

		local v9 = math.sqrt(p * p - v8 * v8)
		local vector = flat(vector3_2 - vector3) -- inferred equivalent call
		local dot = vector:Dot(dir)
		local v10 = dot * dot - vector:Dot(vector) + v9 * v9

		if v10 >= 0 then
			return dot - math.sqrt(v10)
		end

		return dot
	end

	local function dipFor(p3: number) -- 2 equivalent calls inferred from this helper
		local magnitude = flat(vector3_2 - (vector3 + dir * p3)).Magnitude -- inferred equivalent call
		local v8 = math.sqrt((math.max(p * p - magnitude * magnitude, 0)))
		return vector3.Y - vector3_2.Y - v8
	end

	local v8 = fit(p2) or 0

	if lunge[2] < v8 then
		local item = lunge[2]
		return math.clamp(dipFor(item), p2, DIP_MAX), item -- inferred equivalent call
	end

	if v8 < lunge[1] then
		v8 = lunge[1]
		p2 = math.clamp(dipFor(v8), 0.04, p2) -- inferred equivalent call
	end

	return p2, v8
end

local function aimControl(p, state, data, target: Vector3, vector3: Vector3, p2: number)
	local k = state.K
	local v8 = flat(target - data.pos) -- inferred equivalent call
	local magnitude = v8.Magnitude
	state.target = target
	local dir

	if magnitude > 0.3 then
		dir = v8 / magnitude
	else
		dir = flat(data.yawRot.LookVector).Unit -- inferred equivalent call
	end

	state.dir = dir
	local frac = math.clamp((magnitude - 2) / 3, 0, 1)
	state.frac = frac
	local open = math.clamp(wrapAngle(yawOf(state.dir) - data.yaw), -1.2, 1.2) -- inferred equivalent call
	state.open = open
	state.turn = math.clamp(open * 0.3 + v[k] * 0.12 * frac, -0.5, 0.5)
	state.leanS = -v[k] * (frac * 0.06 + 0.05)
	local v9 = flat(vector3) -- inferred equivalent call
	local v10 = "Sole"
	local yaw = nil

	if v9.Magnitude >= v6.SLOW then
		local v11 = yawOf((Vector3.new(0, 1, 0)):Cross(v9.Unit) * v[k]) -- inferred equivalent call
		local v12 = -v[k] * wrapAngle(v11 - data.yaw) -- inferred equivalent call
		local v13 = math.clamp(v12, -v6.TOE_IN, v6.TOE_OUT)

		if math.abs(v12 - v13) <= v6.TOE_SLACK then
			yaw = data.yaw - v[k] * v13
			v10 = "Inside"
		end
	end

	local part = v10 == "Sole" and math.abs(vector3.Y) > v6.DROP and "Step" or v10

	if part ~= "Inside" then
		local v11 = yawOf(state.dir) -- inferred equivalent call
		yaw = data.yaw + math.clamp(wrapAngle(v11 - data.yaw), -0.9, 0.9) - v[k] * Tuning.ToeOut -- inferred equivalent call
	end

	state.part = part
	local v11, pitch

	if part == "Step" then
		v11 = Vector3.new(target.X, data.groundY + p.m.legs[k].ankleH, target.Z) - state.dir * v6.STEP_SHORT
		pitch = 0
	else
		local v12

		if part == "Inside" then
			v12 = v6.INSIDE_PITCH
		else
			v12 = v6.SOLE_PITCH
		end

		v11, yaw, pitch = controlPose(p, k, target, part, yaw, v12, data.groundY)
	end

	local leg = p.m.legs[k]
	local v12 = (leg.limb.upperLength + leg.limb.lowerLength) * v6.STRAIGHT
	state.dip = 0
	state.lunge = 0
	local v13 = hipAt(p, data, state, k, state.tR, p2, 1)
	local v14 = lerp(v6.DIP[1], v6.DIP[2], frac) -- inferred equivalent call
	local dip, lunge = fitHips(v13, v11, state.dir, v12, v14, v6.DIP_MAX, v6.LUNGE)
	state.dip = dip
	state.lunge = lunge
	state.leanF = 0.06 - 0.06 * lunge
	local v15 = v13 + state.dir * lunge - Vector3.new(0, 1, 0) * dip
	local v16 = v11 - v15

	if v12 < v16.Magnitude then
		v11 = v15 + v16.Unit * v12
	end

	local v17 = flat(v11 - v15) -- inferred equivalent call
	local v18 = if v17.Magnitude > 0.2 then v17.Unit else state.dir
	state.k = v18
	state.A = v11
	state.yaw = yaw
	state.pitch = pitch
	local inDir

	if v9.Magnitude > 0.5 then
		inDir = v9.Unit
	else
		inDir = -state.dir
	end

	state.inDir = inDir

	if isStudio and state.own then
		p.model:SetAttribute(
			"PokeDebug",
			string.format(
				"%.2f control leg%d %s target(%.2f,%.2f,%.2f) ankle(%.2f,%.2f,%.2f) dip%.2f lunge%.2f stretch%.3f meet%.3f",
				p2 - state.t0,
				k,
				part,
				target.X,
				target.Y,
				target.Z,
				v11.X,
				v11.Y,
				v11.Z,
				dip,
				lunge,
				(v11 - v15).Magnitude / (leg.limb.upperLength + leg.limb.lowerLength),
				state.tMeet - p2
			)
		)
	end
end

local function aimChest(_, state, data, target: Vector3, vector3: Vector3, p: number)
	state.target = target
	local v8 = flat(vector3) -- inferred equivalent call
	local dir = flat(data.yawRot.LookVector).Unit -- inferred equivalent call

	local v9 = flat(data.pos + data.vel * math.max(state.tMeet - p, 0)) -- inferred equivalent call
	local vector = flat(target) - v9 -- inferred equivalent call

	if v8.Magnitude > 2 then
		dir = -v8.Unit
	elseif vector.Magnitude > 0.3 then
		dir = vector.Unit
	end

	state.dir = dir
	state.open = math.clamp(wrapAngle(yawOf(dir) - data.yaw), -1, 1) -- inferred equivalent call
	state.turn = state.open * 0.6
	state.frac = 0
	local v10 = math.atan2(-vector3.Y, (math.max(v8.Magnitude, 1)))
	local v11 = math.max(5.6 - (target.Y - data.groundY), 0)
	state.lean = 0.2 + math.clamp(v10 * 0.45, 0, 0.3) + math.min(v11 * 0.05, 0.1)
	state.chestDip = 0.12 + math.min(v11 * 0.15, 0.3)

	local across = vector - dir * vector:Dot(dir)

	if across.Magnitude > 2 then
		across = across.Unit * 2
	end

	state.across = across
	state.leanS = 0
	state.leanF = 0
	local inDir

	if v8.Magnitude > 0.5 then
		inDir = v8.Unit
	else
		inDir = -dir
	end

	state.inDir = inDir
end

local function chestW(p, data)
	local time = p.time
	local v8 = math.max(data.tMeet - 0.04, data.t0 + 0.08)
	local v9

	if data.done then
		v9 = 0
	elseif time < v8 then
		v9 = smoothstep((time - data.t0) / math.max(v8 - data.t0, 0.001)) -- inferred equivalent call
	elseif time < data.tH + 0.12 then
		v9 = 1
	else
		v9 = 1 - smoothstep((time - data.tH - 0.12) / 0.36) -- inferred equivalent call
	end

	local v10

	if data.tH <= time and not data.noGive then
		local v11 = time - data.tH

		if v11 < 0.12 then
			v10 = smoothstep(v11 / 0.12) -- inferred equivalent call
		else
			v10 = 1 - smoothstep((v11 - 0.12) / 0.36) -- inferred equivalent call
		end
	else
		v10 = 0
	end

	return v9, v10
end

local function trackOf(p)
	if type(p.track) ~= "function" then
		return nil, nil, nil
	end

	local success, result, v8, v9 = pcall(p.track)

	if not success or typeof(result) ~= "Vector3" or result ~= result or type(v8) ~= "number" or v8 ~= v8 then
		return nil, nil, nil
	end

	if typeof(v9) == "Vector3" and v9 == v9 then
		return result, v8, v9
	end

	return result, v8, nil
end

local function statusOf(poke) -- 2 equivalent calls inferred from this helper
	if type(poke.status) ~= "function" then
		return "wait"
	end

	local success, result = pcall(poke.status)

	if success and type(result) == "string" then
		return result
	end

	return "wait"
end

local function ballOf(p)
	if type(p.ball) ~= "function" then
		return nil
	end

	local success, result = pcall(p.ball)

	if success and typeof(result) == "Vector3" and result == result then
		return result
	end

	return nil
end

local function landing(object, state, p, p2: number)
	local k = state.K
	local v8 = flat(hipAt(object, p, state, k, state.tE, p2, 0.25)) -- inferred equivalent call
	local v9 = flat((state.aLast or state.A) - v8) -- inferred equivalent call

	if v9.Magnitude > 1.2 then
		v9 = v9.Unit * 1.2
	end

	local v10 = v8 + v9
	local groundAt, ln = object:groundAt(v10, p.groundY)
	state.L = Vector3.new(v10.X, groundAt, v10.Z)
	state.Ln = ln
	state.Lyaw = state.yaw + wrapAngle(p.yaw - v[k] * Tuning.ToeOut - state.yaw) -- inferred equivalent call
end

local function newState(object, poke, data, time: number)
	local v8 = poke.leg == 1 and 1 or 2
	local v9 = 3 - v8
	local leg = object.legs[v8]
	local leg2 = object.legs[v9]

	local t0 = time + ((leg2.planted or not leg.planted) and 0 or math.clamp(leg2.remaining or 0, 0, 0.1))
	local state = {
		id = poke.id,
		K = v8,
		P = v9,
		start = time,
		t0 = t0,
		tR = t0 + PokeLegs.REACH,
		tH = t0 + PokeLegs.REACH + PokeLegs.HOLD,
		tE = t0 + v3,
		tc = t0 + PokeLegs.CONTACT - 1 / 30,
		own = poke.own == true,
		pHeld = false,
		pReleased = false,
		taken = false,
		turn = 0,
		dip = 0,
		lunge = 0,
		frac = 0,
		open = 0,
		leanF = 0,
		leanS = 0,
		dir = flat(data.yawRot.LookVector).Unit -- inferred equivalent call
	}

	local style = poke.style

	if style == "control" or style == "chest" then
		state.style = style
		local v10 = (type(poke.meetIn) ~= "number" or poke.meetIn ~= poke.meetIn) and 0.2
			or math.clamp(poke.meetIn, 0, 1)
		local v11

		if typeof(poke.at) == "Vector3" then
			v11 = poke.at
		else
			v11 = data.pos + state.dir * 3
		end

		local v12

		if typeof(poke.dir) == "Vector3" then
			v12 = poke.dir
		else
			v12 = -state.dir * 20
		end

		local v13, v14, v15 = trackOf(poke)

		if v13 then
			v11 = v13
			v10 = v14
			v12 = v15 or v12
		end

		state.tMeet = time + v10
		state.tH = 1e999
		state.tE = 1e999
		local holdMax

		if type(poke.holdMax) == "number" then
			holdMax = poke.holdMax
		else
			holdMax = style == "chest" and 0.1 or v6.HOLD_MAX
		end

		state.holdMax = holdMax

		if style == "chest" then
			state.t0 = time
			state.tR = state.tMeet
			aimChest(object, state, data, v11, v12, time)
		else
			state.tR = math.max(t0 + v6.REACH_MIN, state.tMeet - v6.SET_EARLY)
			aimControl(object, state, data, v11, v12, time)
		end

		return state
	else
		local v10 = targetOf(object, state, data, state.tc - time + lead(data)) -- inferred equivalent call

		if not v10 then
			local v11 = data.pos + state.dir * 3.6
			v10 = Vector3.new(v11.X, data.groundY + BALL_RADIUS, v11.Z)
		end

		aim(object, state, data, v10, time)
		return state
	end
end

local function handBack(state, state2)
	local k = state2.K
	local p = state2.P
	local beta = state.beta
	state.phase = (1 - v2[k] + 0.002) % 1

	for k2, leg in state.legs do
		local v8 = (state.phase + v2[k2]) % 1

		if k2 == p and not state2.pHeld then
			if not leg.planted then
				local v9 = math.clamp(leg.swingS or 0, 0, 0.95)
				leg.liftBeta = math.clamp((v8 - v9) / (1 - v9), 0, v8)
			end

			leg.lastP = v8
		else
			leg.lastP = v8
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

			if k2 == p and beta <= v8 and state.moving then
				leg.planted = false
				leg.liftBeta = v8
				leg.liftGround = leg.curGround
				leg.arcFrom = leg.curGround
				leg.liftYaw = leg.curYaw
				leg.liftPitch = leg.pitch
				leg.landGround = leg.curGround
				leg.landYaw = leg.curYaw
				leg.stanceT = nil
			else
				local stanceT

				if state.gaitActive then
					stanceT = math.min(v8 / math.max(beta, 0.05), 1)
				end

				leg.stanceT = stanceT
			end
		end
	end

	state2.done = true
	state2.doneAt = state.time
end

local function letGo(data, state)
	local leg = data.legs[state.K]

	if state.taken and not leg.planted then
		local lastP = (data.phase + v2[state.K]) % 1
		leg.liftBeta = math.min(lastP, 0.95)
		leg.lastP = lastP
		leg.liftGround = leg.curGround
		leg.arcFrom = leg.curGround
		leg.liftYaw = leg.curYaw
		leg.liftPitch = leg.pitch
		leg.landGround = state.L or flat(leg.curGround) -- inferred equivalent call
		leg.landYaw = state.Lyaw or leg.curYaw
		leg.swingS = 0
		leg.skip = false
	end

	state.done = true
	state.doneAt = data.time
end

local function holdStanding(state, state2, data)
	local leg = state.legs[state2.P]

	if not state2.pHeld and not state2.pReleased and leg.planted then
		state2.pHeld = true
		state2.pGround = leg.ground
		state2.pYaw = leg.yaw
	end

	if state2.pHeld and state.moving and data.speed > 3 and state.gaitActive then
		local leg2 = state.m.legs[state2.P]
		local vector = flat(data.pos) + flat(data.yawRot * Vector3.new(leg2.hipA0.X, 0, 0)) - flat(state2.pGround) -- inferred equivalent call

		if vector:Dot(flat(data.vel).Unit) > 1.9 then -- inferred equivalent call
			state.phase = (state.beta + 0.001 - v2[state2.P]) % 1
			leg.lastP = state.beta + 0.001
			leg.planted = true
			leg.ground = leg.curGround
			leg.yaw = leg.curYaw
			leg.skip = false
			state2.pHeld = false
			state2.pReleased = true
		end
	end
end

local function firstTouchGait(object, state, p, time: number)
	local poke = object.poke
	local v8 = poke and poke.id == state.id

	if state.style == "chest" then
		if time < state.tMeet - 0.04 and v8 then
			local target, v9, v10 = trackOf(poke)

			if target then
				state.tMeet = time + v9
				state.tR = state.tMeet
				aimChest(object, state, p, target, v10 or state.inDir * 20, time)
			end
		end

		if state.tH == 1e999 then
			local v9

			if v8 then
				v9 = statusOf(poke) -- inferred equivalent call
			else
				v9 = "gone"
			end

			if v9 == "taken" then
				state.tH = time
			elseif v9 == "gone" or state.tMeet + state.holdMax < time then
				state.tH = time - 0.12
				state.noGive = true
			end

			if state.tH ~= 1e999 then
				state.tE = state.tH + 0.12 + 0.36
			end
		end

		if state.tE <= time then
			state.done = true
			state.doneAt = time
		end
	else
		object.touch = {}
		object.sole = nil

		if time < state.tR and v8 then
			local target, v9, v10 = trackOf(poke)

			if target then
				state.tMeet = time + v9

				if state.taken then
					state.tR = math.max(state.tMeet - v6.SET_EARLY, time + 0.04)
				else
					state.tR = math.max(state.t0 + v6.REACH_MIN, state.tMeet - v6.SET_EARLY)
				end

				aimControl(object, state, p, target, v10 or state.inDir * 20, time)
			end
		end

		if state.tH == 1e999 then
			local v9

			if v8 then
				v9 = statusOf(poke) -- inferred equivalent call
			else
				v9 = "gone"
			end

			if v9 == "taken" then
				state.tH = time
				state.follow = true
				local result

				if v8 and type(poke.ball) == "function" then
					local success
					success, result = pcall(poke.ball)

					if not success or typeof(result) ~= "Vector3" or result ~= result then
						result = nil
					end
				end

				state.ball0 = result
				state.tE = time + v6.FOLLOW + v6.BACK
			elseif v9 == "gone" or state.tMeet + state.holdMax < time then
				state.tH = time
				state.tE = time + v6.BACK + 0.05
			end
		end

		if state.tH ~= 1e999 and not state.L and state.tH + (not state.follow and 0 or v6.FOLLOW) <= time then
			landing(object, state, p, time)
		end

		holdStanding(object, state, p)

		if state.tE <= time then
			if state.taken then
				handBack(object, state)
			else
				state.done = true
				state.doneAt = time
			end
		end
	end
end

function PokeLegs:gait(p, _: number)
	if self.pokeTrack == nil then
		PokeLegs.init(self)
	end

	local time = self.time
	local dt = p.dt

	for i = 1, 2 do
		local v8 = self.pokeTrack[i]
		local at = ankleOf(self, i) -- inferred equivalent call
		v8.vel = not (v8.at and dt > 0) and Vector3.new(0, 0, 0) or (at - v8.at) / dt
		v8.at = at
	end

	local v8 = self.pokeS
	local pokeFade = self.pokeFade

	if pokeFade and fadeEnd(pokeFade) <= time then -- inferred equivalent call
		self.pokeFade = nil
		pokeFade = nil
	end

	if v8 and v8.done and time - v8.doneAt > 0.16 then
		self.pokeS = nil
		v8 = nil
	end

	if not (v8 or pokeFade) then
		self:setLayer("Poke", 0)
	end

	local kickS = self.kickS

	if kickS and not kickS.done then
		if v8 and not v8.done then
			letGo(self, v8)
		end
	else
		local poke = self.poke

		if poke and poke.id ~= self.pokeLastId and v8 and not v8.done and v8.style and not poke.style then
			letGo(self, v8)
		end

		if
			poke
			and poke.id ~= self.pokeLastId
			and v8
			and (v8.done or poke.style == "control" and PokeLegs.free(self))
		then
			self.pokeFade = v8
			v8.fadeAt = time
			v8 = nil
		end

		if poke and poke.id ~= self.pokeLastId and (not v8 or v8.done) then
			self.pokeLastId = poke.id
			v8 = newState(self, poke, p, time)
			self.pokeS = v8
		end

		if not v8 or v8.done then
			return
		end

		self:setLayer("Poke", 1, frozen)

		if v8.style then
			firstTouchGait(self, v8, p, time)
			return
		end

		self.touch = {}
		self.sole = nil

		if v8.own and time < v8.tH then
			self.ballAt = nil
		end

		local target = time < v8.tR and targetOf(self, v8, p, math.max(v8.tc - time, 0) + lead(p)) -- inferred equivalent call

		if target then
			aim(self, v8, p, target, time)
		end

		if v8.tH <= time and not v8.L then
			landing(self, v8, p, time)
		end

		holdStanding(self, v8, p)

		if v8.tE <= time then
			if v8.taken then
				handBack(self, v8)
			else
				v8.done = true
				v8.doneAt = time
			end
		end
	end
end

local function controlFoot(object, pokeS, p: number, p2, time: number)
	local poke = object.poke
	local v8 = poke and poke.id == pokeS.id
	local aLast, yawLast, pitchLast

	if pokeS.tH == 1e999 or not (pokeS.tH <= time) then
		if time < pokeS.tR then
			local v9 = math.clamp((time - pokeS.t0) / math.max(pokeS.tR - pokeS.t0, 0.001), 0, 1)
			local v10

			if pokeS.part == "Sole" then
				v10 = v6.SOLE_ARC
			else
				v10 = v6.ARC
			end

			aLast = hermite(pokeS.a0, pokeS.v0, pokeS.t0, pokeS.A, pokeS.k * v6.END_SPEED, pokeS.tR, time) + Vector3.new(0, 1, 0) * (v10 * 4 * v9 * (1 - v9))
			yawLast = pokeS.yaw0 + wrapAngle(pokeS.yaw - pokeS.yaw0) * smoothstep(v9 / 0.7) -- inferred equivalent call
			pitchLast = lerp(pokeS.pitch0, pokeS.pitch, smoothstep(v9 / 0.8)) -- inferred equivalent call
		else
			aLast = pokeS.A
			yawLast = pokeS.yaw
			pitchLast = pokeS.pitch
		end
	else
		if not pokeS.Aset then
			pokeS.Aset = pokeS.aLast or pokeS.a0 or pokeS.A
			pokeS.yawSet = pokeS.yawLast or pokeS.yaw
			pokeS.pitchSet = pokeS.pitchLast or pokeS.pitch
		end

		local v9 = pokeS.tH + (not pokeS.follow and 0 or v6.FOLLOW)

		if time < v9 then
			local result

			if v8 and type(poke.ball) == "function" then
				local success
				success, result = pcall(poke.ball)

				if not success or typeof(result) ~= "Vector3" or result ~= result then
					result = nil
				end
			end

			local v10

			if result and pokeS.ball0 then
				v10 = flat(result - pokeS.ball0) * v6.FOLLOW_SHARE -- inferred equivalent call
			else
				v10 = Vector3.new(0, 0, 0)
			end

			if v10.Magnitude > 2.5 then
				v10 = v10.Unit * 2.5
			end

			aLast = pokeS.Aset + v10
			yawLast = pokeS.yawSet
			pitchLast = pokeS.pitchSet
		else
			if not pokeS.Aback then
				pokeS.Aback = pokeS.aLast or pokeS.Aset
				local backVel = not (pokeS.aPrev and pokeS.aLast and p2.dt > 0) and Vector3.new(0, 0, 0)
					or (pokeS.aLast - pokeS.aPrev) / p2.dt

				if backVel.Magnitude > 15 then
					backVel = backVel.Unit * 15
				end

				pokeS.backVel = backVel
			end

			local v10 = math.clamp((time - v9) / math.max(pokeS.tE - v9, 0.001), 0, 1)
			local lyaw = pokeS.Lyaw
			local _, v11 = object:footPose(p, pokeS.L, lyaw, pokeS.Ln, 0)
			local v12 = flat(p2.vel) * 0.2 - Vector3.new(0, 2, 0) -- inferred equivalent call
			aLast = hermite(pokeS.Aback, pokeS.backVel, v9, v11, v12, pokeS.tE, time) + Vector3.new(0, 1, 0) * (v10 * 1 * (1 - v10))
			yawLast = pokeS.yawSet + wrapAngle(lyaw - pokeS.yawSet) * smoothstep(v10) -- inferred equivalent call
			pitchLast = lerp(pokeS.pitchSet, 0, smoothstep(v10 / 0.85)) -- inferred equivalent call
		end
	end

	pokeS.aPrev = pokeS.aLast
	pokeS.aLast = aLast
	pokeS.yawLast = yawLast
	pokeS.pitchLast = pitchLast
	return aLast, yawLast, pitchLast
end

function PokeLegs.leg(object, p: number, state, p2, _: number): boolean
	local pokeS = object.pokeS

	if not pokeS or pokeS.done or pokeS.style == "chest" then
		return false
	end

	local time = object.time

	if p == pokeS.P then
		if not pokeS.pHeld then
			return false
		end

		state.planted = true
		state.ground = pokeS.pGround
		state.yaw = pokeS.pYaw
		state.curGround = pokeS.pGround
		state.curYaw = pokeS.pYaw
		state.pitch *= math.exp(-p2.dt * 14)
		state.stanceT = nil
		state.swingS = nil
		state.remaining = 0
		return true
	else
		if time < pokeS.t0 then
			return false
		end

		if not pokeS.taken then
			pokeS.taken = true
			local v8 = object.pokeTrack[p]
			local a0 = v8.at

			if not a0 then
				local leg = object.legs[p]
				local v9
				v9, a0 = object:footPose(p, leg.curGround, leg.curYaw, leg.normal, leg.pitch)
			end

			pokeS.a0 = a0
			local v9 = state.planted and Vector3.new(0, 0, 0) or v8.vel or Vector3.new(0, 0, 0)

			if v9.Magnitude > 40 then
				v9 = v9.Unit * 40
			end

			pokeS.v0 = v9
			pokeS.yaw0 = state.curYaw
			pokeS.pitch0 = state.pitch
			pokeS.t0 = time
		end

		local v8, curYaw, pitch

		if pokeS.style == "control" then
			v8, curYaw, pitch = controlFoot(object, pokeS, p, p2, time)
		elseif time < pokeS.tR then
			local v9 = math.clamp((time - pokeS.t0) / math.max(pokeS.tR - pokeS.t0, 0.001), 0, 1)
			v8 = hermite(pokeS.a0, pokeS.v0, pokeS.t0, pokeS.A, pokeS.k * 4, pokeS.tR, time) + Vector3.new(0, 1, 0) * (v9 * 1 * (1 - v9))
			curYaw = pokeS.yaw0 + wrapAngle(pokeS.yaw - pokeS.yaw0) * smoothstep(v9 / 0.7) -- inferred equivalent call
			pitch = lerp(pokeS.pitch0, pokeS.pitch, smoothstep(v9 / 0.8)) -- inferred equivalent call
		elseif time < pokeS.tH then
			local v9 = (time - pokeS.tR) / PokeLegs.HOLD
			v8 = pokeS.A + pokeS.k * (smoothstep(v9) * 0.04) -- inferred equivalent call
			curYaw = pokeS.yaw
			pitch = pokeS.pitch
		else
			local v9 = math.clamp((time - pokeS.tH) / PokeLegs.BACK, 0, 1)
			local lyaw = pokeS.Lyaw
			local _, v10 = object:footPose(p, pokeS.L, lyaw, pokeS.Ln, 0)
			local v11 = flat(p2.vel) * 0.2 - Vector3.new(0, 2, 0) -- inferred equivalent call
			v8 = hermite(pokeS.A + pokeS.k * 0.04, pokeS.k * 1.5, pokeS.tH, v10, v11, pokeS.tE, time) + Vector3.new(0, 1, 0) * (v9 * 1.2 * (1 - v9))
			curYaw = pokeS.yaw + wrapAngle(lyaw - pokeS.yaw) * smoothstep(v9) -- inferred equivalent call
			pitch = lerp(pokeS.pitch, 0, smoothstep(v9 / 0.85)) -- inferred equivalent call
		end

		state.planted = false
		state.swingS = nil
		state.stanceT = nil
		state.remaining = math.clamp(pokeS.tE - time, 0, 1)
		state.landGround = pokeS.L or flat(v8) -- inferred equivalent call
		state.landYaw = pokeS.Lyaw or curYaw
		state.curYaw = curYaw
		state.pitch = pitch
		local groundFor = KickLegs.groundFor
		local v9

		if pokeS.tH <= time and pokeS.Ln then
			v9 = pokeS.Ln
		else
			v9 = state.normal
		end

		state.curGround = groundFor(object, p, v8, curYaw, v9, pitch)
		return true
	end
end

local function lungeW(p, data)
	local v8 = p.time - data.t0

	if data.done and not data.taken then
		return 0
	end

	if data.style ~= "control" then
		return keyed({
			{ 0, 0 },
			{ PokeLegs.REACH, 1 },
			{ PokeLegs.REACH + PokeLegs.HOLD, 1 },
			{ v3, 0.3 },
			{ v3 + 0.16, 0 }
		}, v8)
	end

	local v9 = data.tR - data.t0

	if data.tH == 1e999 then
		return keyed({
			{ 0, 0 },
			{ v9, 1 }
		}, v8)
	end

	local v10 = data.tH - data.t0
	local v11 = data.tE - data.t0
	return keyed({
		{ 0, 0 },
		{ v9, 1 },
		{ math.max(v10, v9), 1 },
		{ v11, 0.25 },
		{ v11 + 0.16, 0 }
	}, v8)
end

local function bodyW(p, data)
	local v8 = p.time - data.t0

	if data.done and not data.taken then
		return 0
	end

	if data.style ~= "control" then
		return keyed({
			{ -0.03, 0 },
			{ PokeLegs.REACH * 0.8, 1 },
			{ PokeLegs.REACH + PokeLegs.HOLD, 1 },
			{ v3 + 0.16, 0 }
		}, v8)
	end

	local v9 = data.tR - data.t0

	if data.tH == 1e999 then
		return keyed({
			{ -0.03, 0 },
			{ v9 * 0.8, 1 }
		}, v8)
	end

	local v10 = data.tH - data.t0
	local v11 = data.tE - data.t0
	return keyed({
		{ -0.03, 0 },
		{ v9 * 0.8, 1 },
		{ math.max(v10, v9 * 0.8), 1 },
		{ v11 + 0.16, 0 }
	}, v8)
end

local function chestBody(p, p2, p3: number, p4: number)
	local v8, v9 = chestW(p, p2)
	return p3 + p2.turn * v8, lerp(p4, -p2.lean, v8) - 0.12 * v9 -- inferred equivalent call
end

local function chestHeight(p, p2)
	local v8, v9 = chestW(p, p2)
	return -p2.chestDip * v8 - 0.15 * v9
end

local function bodyOf(p, data, p2: number, p3: number, p4: number, p5: number)
	if data.style == "chest" then
		local v8, v9 = chestW(p, data)
		return p3 + data.turn * v8, lerp(p4, -data.lean, v8) - v7.GIVE_LEAN * v9, p5 -- inferred equivalent call
	end

	local v8 = bodyW(p, data) * p2
	return p3 + data.turn * v8, p4 + data.leanF * v8, p5 + data.leanS * v8
end

local function heightOf(p, data, p2: number) -- 2 equivalent calls inferred from this helper
	if data.style ~= "chest" then
		return -data.dip * lungeW(p, data) * p2
	end

	local v8, v9 = chestW(p, data)
	return -data.chestDip * v8 - v7.GIVE_DIP * v9
end

local function shiftOf(p, data, p2: number) -- 2 equivalent calls inferred from this helper
	if data.style == "chest" then
		return data.across * chestW(p, data)
	end

	return data.dir * (data.lunge * lungeW(p, data) * p2)
end

function PokeLegs.body(p, _, total: number, p2: number, total2: number)
	local pokeFade = p.pokeFade
	local pokeS = p.pokeS

	if pokeFade then
		local v8 = fadeK(p, pokeFade) -- inferred equivalent call

		if pokeFade.style == "chest" then
			local v9, v10 = chestW(p, pokeFade)
			total += pokeFade.turn * v9
			p2 = lerp(p2, -pokeFade.lean, v9) - v7.GIVE_LEAN * v10 -- inferred equivalent call
		else
			local v9 = bodyW(p, pokeFade) * v8
			total += pokeFade.turn * v9
			p2 += pokeFade.leanF * v9
			total2 += pokeFade.leanS * v9
		end
	end

	if not pokeS then
		return total, p2, total2
	end

	if pokeS.style == "chest" then
		local v8, v9 = chestW(p, pokeS)
		total += pokeS.turn * v8
		p2 = lerp(p2, -pokeS.lean, v8) - v7.GIVE_LEAN * v9 -- inferred equivalent call
	else
		local v8 = bodyW(p, pokeS) * 1
		total += pokeS.turn * v8
		p2 += pokeS.leanF * v8
		total2 += pokeS.leanS * v8
	end

	return total, p2, total2
end

function PokeLegs.height(p)
	local pokeFade = p.pokeFade
	local pokeS = p.pokeS
	local v8

	if pokeFade then
		v8 = heightOf(p, pokeFade, fadeK(p, pokeFade)) -- inferred equivalent call
	else
		v8 = 0
	end

	local v9

	if pokeS then
		v9 = heightOf(p, pokeS, 1) -- inferred equivalent call
	else
		v9 = 0
	end

	return v8 + v9
end

function PokeLegs.shift(p)
	local pokeFade = p.pokeFade
	local pokeS = p.pokeS
	local v8

	if pokeFade then
		v8 = shiftOf(p, pokeFade, fadeK(p, pokeFade)) -- inferred equivalent call
	else
		v8 = Vector3.new(0, 0, 0)
	end

	local v9

	if pokeS then
		v9 = shiftOf(p, pokeS, 1) -- inferred equivalent call
	else
		v9 = Vector3.new(0, 0, 0)
	end

	return v8 + v9
end

function PokeLegs:stop()
	local poke = self.poke
	local pokeS = self.pokeS

	if pokeS or poke then
		local pokeLastId = if pokeS then pokeS.id else poke.id
		self.pokeLastId = pokeLastId
	end

	self.poke = nil
	self.pokeS = nil
	self.pokeFade = nil
	self:setLayer("Poke", 0)
end

function PokeLegs:handOver()
	local pokeS = self.pokeS

	if not pokeS or pokeS.done or pokeS.style ~= "control" then
		return
	end

	letGo(self, pokeS)
	pokeS.fadeAt = self.time
	self.pokeFade = pokeS
	self.pokeS = nil
end

local function arms(object, data, q, p: number)
	local v8 = data.style == "chest"
	local v9

	if v8 then
		v9 = chestW(object, data)
	else
		v9 = bodyW(object, data)
	end

	local v10 = v9 * p

	if v10 < 0.001 then
		return
	end

	local v11 = data.style == "control" and 0.6 or 1

	for k, arm in object.m.arms do
		local v12 = v[k]
		local v13 = k == data.K
		local v14 = (0.45 + 0.35 * data.frac) * v11
		local v15

		if v13 then
			v15 = -0.3 - 0.15 * data.frac
		else
			v15 = 0.3 + 0.15 * data.frac
		end

		local v16 = v15 * v11
		local v17

		if v8 then
			v14 = 1.05
			v16 = -0.2
			v17 = 0.55
		else
			v17 = v13 and 0.45 or 0.65
		end

		local v18 = CFrame.Angles(0, 0, v12 * v14) * CFrame.Angles(v16, 0, 0)
		local cframe = CFrame.fromAxisAngle(arm.hinge, v17)
		local side = arm.side
		q[side .. "Shoulder"] = (q[side .. "Shoulder"] or CFrame.identity):Lerp(v18, v10)
		q[side .. "Elbow"] = (q[side .. "Elbow"] or CFrame.identity):Lerp(cframe, v10)
	end

	local v12 = data.open * (v8 and 0.6 or 0.4) * v10

	if math.abs(v12) > 0.0001 then
		q.Waist = CFrame.Angles(0, v12 * (object.tune.ShoulderCounter - 0.15), 0) * q.Waist
	end
end

function Layers.kinds.Poke(object, data, _: number, _)
	local pokeFade = object.pokeFade

	if pokeFade then
		arms(object, pokeFade, data.q, fadeK(object, pokeFade)) -- inferred equivalent call
	end

	local pokeS = object.pokeS

	if not pokeS then
		return
	end

	local q = data.q
	local time = object.time

	if pokeS.taken and not pokeS.done then
		local k = pokeS.K
		local leg = object.legs[k]
		local leg2 = object.m.legs[k]
		local v8 = 1 - smoothstep((time - pokeS.tH) / PokeLegs.BACK) -- inferred equivalent call

		if pokeS.style == "control" then
			if pokeS.tH == 1e999 then
				v8 = 1
			else
				v8 = 1 - smoothstep((time - pokeS.tH - (not pokeS.follow and 0 or v6.FOLLOW)) / v6.BACK) -- inferred equivalent call
			end
		end

		if v8 > 0.001 then
			local footPose, v9 = object:footPose(k, leg.curGround, leg.curYaw, leg.normal, leg.pitch)
			local v10 = data.pelvisCF * leg2.hipA0
			local v11 = data.pelvisBone * Vector3.new(1, 0, 0) * v[k]
			local kneePole = KickLegs.kneePole(v10, v9, pokeS.k, flat(v11).Unit) -- inferred equivalent call
			local cframe, cframe2 = IK.solveLimb(leg2.limb, v10, v9, kneePole)
			local side = leg2.side
			local v12 = data.pelvisBone:Inverse() * cframe
			local v13 = cframe:Inverse() * cframe2
			local v14 = cframe2:Inverse() * footPose
			q[side .. "Hip"] = (q[side .. "Hip"] or CFrame.identity):Lerp(v12, v8)
			q[side .. "Knee"] = (q[side .. "Knee"] or CFrame.identity):Lerp(v13, v8)
			q[side .. "Ankle"] = (q[side .. "Ankle"] or CFrame.identity):Lerp(v14, v8)
		end
	end

	arms(object, pokeS, q, 1)
end

return PokeLegs