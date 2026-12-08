local IK = require(script.Parent:WaitForChild("IK"))
local Layers = require(script.Parent:WaitForChild("Layers"))
local BicyclePoses = require(script.Parent:WaitForChild("BicyclePoses"))

local Rules = require(script.Parent.Parent:WaitForChild("Dribble"):WaitForChild("Rules"))
local BALL_RADIUS = Rules.BALL_RADIUS

local Rules2 = require(script.Parent.Parent:WaitForChild("Kick"):WaitForChild("Rules"))
local FallAfter = Rules2.Bicycle.FallAfter

local v = {
	"Waist",
	"Neck",
	"LeftShoulder",
	"LeftElbow",
	"LeftWrist",
	"RightShoulder",
	"RightElbow",
	"RightWrist",
	"LeftHip",
	"LeftKnee",
	"LeftAnkle",
	"RightHip",
	"RightKnee",
	"RightAnkle"
}

local function smoothstep(value: number) -- 9 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - v2 * 2)
end

local function quat(data) -- 4 equivalent calls inferred from this helper
	return { data.x, data.y, data.z, data.w }
end

local function mirrorName(value: string)
	if value:sub(1, 4) == "Left" then
		return "Right" .. value:sub(5)
	end

	if value:sub(1, 5) == "Right" then
		return "Left" .. value:sub(6)
	end

	return value
end

local function mirrorQ(list) -- 2 equivalent calls inferred from this helper
	return {
		list[1],
		-list[2],
		-list[3],
		list[4]
	}
end

local function track(flag: boolean)
	local v2 = { times = {}, pelvis = {}, joints = {} }

	for _, v3 in v do
		v2.joints[v3] = {}
	end

	for k, key in BicyclePoses.keys do
		v2.times[k] = key.t
		local pelvis = v2.pelvis
		local v3

		if flag then
			v3 = mirrorQ(quat(key.pelvis)) -- inferred equivalent call
		else
			v3 = quat(key.pelvis) -- inferred equivalent call
		end

		pelvis[k] = v3

		for k2, v4 in key.q do
			if flag then
				k2 = mirrorName(k2)
			end

			if not v2.joints[k2] then
				continue
			end

			local joint = v2.joints[k2]
			local v5

			if flag then
				v5 = mirrorQ(quat(v4)) -- inferred equivalent call
			else
				v5 = quat(v4) -- inferred equivalent call
			end

			joint[k] = v5
		end
	end

	for _, joint in v2.joints do
		for i = 1, #v2.times do
			joint[i] = joint[i] or joint[i - 1] or { 0, 0, 0, 1 }
		end
	end

	return v2
end

local v2 = { track(true), track(false) }
local BicycleBody = {}
local v3 = 0
local v4 = -0.25
local v5 = 0.15
local v6 = { "Left", "Right" }
local v7 = -0.11

for _, key in BicyclePoses.keys do
	if key.name == "Contact" then
		v3 = key.t
	elseif key.name == "Follow" then
		v5 = key.t
	elseif key.name == "Scissor" then
		v7 = key.t
	elseif key.name == "TakeOff" then
		v4 = key.t
	end
end

local t = BicyclePoses.keys[1].t

local function curveQ(list, list2, p: number)
	local count = #list
	local function toCF(list3)
		local v8 = math.sqrt(list3[1] * list3[1] + list3[2] * list3[2] + list3[3] * list3[3] + list3[4] * list3[4])

		if v8 < 1e-6 then
			return CFrame.identity
		end

		return CFrame.new(0, 0, 0, list3[1] / v8, list3[2] / v8, list3[3] / v8, list3[4] / v8)
	end

	if p <= list[1] then
		return toCF(list2[1])
	end

	if list[count] <= p then
		return toCF(list2[count])
	end

	local v8 = 2

	while list[v8] < p do
		v8 += 1
	end

	local function near(list3, list4)
		if list3[1] * list4[1] + list3[2] * list4[2] + list3[3] * list4[3] + list3[4] * list4[4] < 0 then
			return {
				-list3[1],
				-list3[2],
				-list3[3],
				-list3[4]
			}
		end

		return list3
	end

	local item = list2[v8 - 1]
	local v9 = near(list2[v8], list2[v8 - 1])
	local v10

	if v8 > 2 then
		v10 = near(list2[v8 - 2], item)
	end

	local v11

	if v8 < count then
		v11 = near(list2[v8 + 1], v9)
	end

	local item2 = list[v8 - 1]
	local item3 = list[v8]
	local v12 = item3 - item2
	local v13 = (p - item2) / v12
	local v14 = v13 * v13
	local v15 = v13 * v13 * v13
	local v16 = {}

	for i = 1, 4 do
		local v17 = not v10 and 0 or (v9[i] - v10[i]) / (item3 - list[v8 - 2]) * v12
		local v18 = not v11 and 0 or (v11[i] - item[i]) / (list[v8 + 1] - item2) * v12
		v16[i] = (v15 * 2 - v14 * 3 + 1) * item[i] + (v15 - v14 * 2 + v13) * v17 + (v15 * -2 + v14 * 3) * v9[i] + (v15 - v14) * v18
	end

	return toCF(v16)
end

function BicycleBody:init()
	self.bikeS = nil
end

local function newState(kick, time: number) -- 1 equivalent call inferred from this helper
	return {
		id = kick.id,
		spec = kick,
		start = time,
		tc = time + kick.at,
		flying = false,
		done = false,
		doneAt = nil
	}
end

local function jumpOf(spec) -- 1 equivalent call inferred from this helper
	local g = spec.g or 64
	return math.sqrt(2 * g * math.max(spec.apex or 0, 0)), math.max(spec.plantAt or 0.3, 0.12), g
end

function BicycleBody:gait(_)
	local time = self.time
	local kick = self.kick

	if kick and not (kick.family and kick.family.bicycle) then
		kick = nil
	end

	local bikeS = self.bikeS

	if bikeS and bikeS.done and time - bikeS.doneAt > 0.3 then
		self.bikeS = nil
		self:setLayer("Bicycle", 0)
		bikeS = nil
	end

	if
		kick
		and kick.id ~= (bikeS and bikeS.id)
		and kick.id ~= self.bikeLastId
		and kick.at > 0.02
		and (not bikeS or not bikeS.flying or bikeS.done)
	then
		bikeS = newState(kick, time) -- inferred equivalent call
		self.bikeS = bikeS
		self:setLayer("Bicycle", 1, { kind = "Bicycle" })
	end

	if not bikeS or bikeS.done then
		return
	end

	if kick and kick.id == bikeS.id and not bikeS.flying then
		bikeS.spec = kick

		bikeS.tc += math.clamp(time + kick.at - bikeS.tc, -0.02, 0.02)
	end

	if not bikeS.flying then
		local v8, rise, g = jumpOf(bikeS.spec) -- inferred equivalent call
		bikeS.v0 = v8
		bikeS.rise = rise
		bikeS.g = g
		bikeS.tTake = bikeS.tc - rise

		if bikeS.tTake <= time then
			bikeS.flying = true
		elseif (not kick or kick.id ~= bikeS.id) and time < bikeS.tc - 0.02 then
			bikeS.done = true
			bikeS.doneAt = time
			bikeS.frozenT = time
			self.bikeLastId = bikeS.id
			return
		end
	end

	if bikeS.flying and bikeS.tc + 1.2 < time then
		bikeS.done = true
		bikeS.doneAt = time
		bikeS.frozenT = time
		self.bikeLastId = bikeS.id
	end
end

local function weight(p, bikeS) -- 5 equivalent calls inferred from this helper
	local time = p.time
	local v8 = smoothstep((time - bikeS.start) / 0.15) -- inferred equivalent call
	local v9

	if bikeS.done then
		v9 = 1 - smoothstep((time - bikeS.doneAt) / 0.3) -- inferred equivalent call
	else
		v9 = 1
	end

	return v8 * v9
end

local function rel(p, bikeS) -- 4 equivalent calls inferred from this helper
	return (bikeS.frozenT or p.time) - bikeS.tc
end

local function warp(data, p: number) -- 2 equivalent calls inferred from this helper
	local v8 = data.tTake - data.tc

	if v3 <= p then
		return p - v3
	end

	if v4 <= p then
		return v8 * (p - v3) / (v4 - v3)
	end

	local v9 = math.clamp((data.tTake - data.start) / (v4 - t), 0.35, 1)
	return v8 + (p - v4) * v9
end

local function warped(bikeS, p)
	local result = {}

	for k, time in p.times do
		result[k] = warp(bikeS, time) -- inferred equivalent call
	end

	return result
end

function BicycleBody.body(p, _, p2: number, p3: number, p4: number)
	local bikeS = p.bikeS

	if not bikeS then
		return p2, p3, p4
	end

	local v8 = 1 - weight(p, bikeS) -- inferred equivalent call

	return p2 * v8, p3 * v8, p4 * v8
end

function BicycleBody.leap(p, p2: number?)
	local bikeS = p.bikeS

	if not (bikeS and bikeS.tTake) then
		return 0
	end

	local v8 = rel(p, bikeS) -- inferred equivalent call
	local v9 = bikeS.tTake - bikeS.tc
	local v0 = bikeS.v0 or 0
	local g = bikeS.g or 64
	local v10 = math.clamp(0.9099999999999999 / math.max(v0, 1), 0.05, 0.14)

	local v11 = math.clamp((bikeS.tTake - bikeS.start) / (v10 + 0.1), 0.45, 1)
	local v12 = (v11 * 0.45 + 0.55) * 0.35
	local v13 = v11 * 0.1
	local v14 = v10 * v11
	local v15

	if v8 < v9 - v14 then
		v15 = -v12 * smoothstep((v8 - (v9 - v14 - v13)) / v13) -- inferred equivalent call
	elseif v8 < v9 then
		local v16 = (v8 - (v9 - v14)) / v14
		v15 = -v12 * (2 * v16 * v16 * v16 - 3 * v16 * v16 + 1) + (v16 * v16 * v16 - v16 * v16) * v0 * v14
	else
		local v16 = v8 - v9
		local v17 = v0 * v16 - 0.5 * g * v16 * v16
		local pelvisHeight = p.m.pelvisHeight

		if p2 then
			v17 += (pelvisHeight - p2) * smoothstep(v16 / 0.1) -- inferred equivalent call
		end

		v15 = math.max(v17, 1 - pelvisHeight)
	end

	return v15 * weight(p, bikeS) -- inferred equivalent call
end

function BicycleBody.tip(p, cframe: CFrame, cframe2: CFrame)
	local bikeS = p.bikeS

	if not (bikeS and bikeS.tTake) then
		return cframe
	end

	local v8 = weight(p, bikeS) -- inferred equivalent call

	if v8 < 0.001 then
		return cframe
	end

	local v9 = v2[bikeS.spec.leg or 2]
	local v10 = rel(p, bikeS) -- inferred equivalent call
	local v11 = curveQ(warped(bikeS, v9), v9.pelvis, v10)
	local v12 = v10 - (v5 - v3)

	if v12 > 0 then
		local v13 = math.acos((math.clamp(v11.UpVector.Y, -1, 1)))
		v11 = v11:Lerp(CFrame.Angles(1.6580627893946132 - v13, 0, 0) * v11, smoothstep(v12 / 0.35)) -- inferred equivalent call
	end

	return cframe:Lerp(cframe2 * v11, v8)
end

function BicycleBody.spin(p)
	local bikeS = p.bikeS

	if not bikeS or not bikeS.tTake or bikeS.done then
		return nil
	end

	local v8 = v2[bikeS.spec.leg or 2]
	local v9 = warped(bikeS, v8)
	local v10 = rel(p, bikeS) -- inferred equivalent call

	local function tip(p2: number) -- 2 equivalent calls inferred from this helper
		return (math.acos((math.clamp(curveQ(v9, v8.pelvis, p2).UpVector.Y, -1, 1))))
	end

	local v11 = (tip(v10 + 0.02) - tip(v10 - 0.02)) / 0.04 * weight(p, bikeS) -- inferred equivalent call
	local plantYaw = bikeS.spec.plantYaw or 0
	return Vector3.new(-math.sin(plantYaw), 0, -math.cos(plantYaw)):Cross(Vector3.new(0, 1, 0)) * v11
end

function BicycleBody.fallAt(p)
	local bikeS = p.bikeS

	if bikeS and bikeS.flying and not bikeS.done then
		return bikeS.tc + FallAfter
	end

	return nil
end

local function meetBall(p, bikeS, data, leg: number, p2: number, p3: number)
	local leg2 = p.m.legs[leg]
	local side = leg2.side
	local q = data.q
	local pelvisCF = data.pelvisCF
	local pelvisBone = data.pelvisBone
	local v8 = q[side .. "Hip"] or CFrame.identity
	local v9 = q[side .. "Knee"] or CFrame.identity
	local v10 = q[side .. "Ankle"] or CFrame.identity
	local v11 = pelvisBone * v8
	local v12 = v11 * v9
	local v13 = v12 * v10
	local limb = leg2.limb
	local v14 = -limb.upperRestInv:Inverse().UpVector * limb.upperLength
	local v15 = -limb.lowerRestInv:Inverse().UpVector * limb.lowerLength
	local v16 = pelvisCF * leg2.hipA0
	local v17 = v16 + v11 * v14
	local v18 = v17 + v12 * v15
	local v19 = v18 + v13 * (Vector3.new(0, -leg2.ankleH, 0) + Vector3.new(0, 0.5, -0.42))
	local v20 = v13 * Vector3.new(0, 1, 0)
	local v21 = v18 + (bikeS.spec.ball - (v19 + v20 * BALL_RADIUS))

	local vector = v21 - v16
	local dir = bikeS.spec.dir

	if typeof(dir) == "Vector3" and vector.Magnitude > 1 then
		local v22 = dir - vector.Unit * dir:Dot(vector.Unit)

		if v22.Magnitude > 0.1 then
			local unit = v22.Unit

			local ballVel = bikeS.spec.ballVel
			local v23 = typeof(ballVel) ~= "Vector3" and 16
				or math.clamp(1.3 * ballVel:Dot(unit) / vector.Magnitude, 16, 26)
			local v24

			if p3 < 0 then
				v24 = v23 * p3
			else
				v24 = v23 * p3 * (1 - math.min(p3, 0.12) * 0.5 / 0.12)
			end

			v21 = v16 + CFrame.fromAxisAngle(vector:Cross(unit).Unit, v24) * vector
		end
	end

	local cframe, cframe2 = IK.solveLimb(limb, v16, v21, v17 - v16)
	q[side .. "Hip"] = v8:Lerp(pelvisBone:Inverse() * cframe, p2)
	q[side .. "Knee"] = v9:Lerp(cframe:Inverse() * cframe2, p2)
	q[side .. "Ankle"] = v10:Lerp(cframe2:Inverse() * v13, p2)
end

function Layers.kinds.Bicycle(p, p2, _: number, _)
	local bikeS = p.bikeS

	if not (bikeS and bikeS.tTake) then
		return
	end

	local v8 = weight(p, bikeS) -- inferred equivalent call

	if v8 < 0.001 then
		return
	end

	local leg = bikeS.spec.leg or 2
	local v9 = v2[leg]
	local v10 = warped(bikeS, v9)
	local v11 = rel(p, bikeS) -- inferred equivalent call
	local v12 = bikeS.tTake - bikeS.tc
	local q = p2.q

	for k, joint in v9.joints do
		local v13

		if k:find("Hip") or k:find("Knee") or k:find("Ankle") then
			local v14

			if k:sub(1, #v6[leg]) == v6[leg] then
				v14 = smoothstep((v11 - v12 + 0.01) / 0.09) -- inferred equivalent call
			else
				v14 = smoothstep((v11 - v12 + 0.12) / 0.12) -- inferred equivalent call
			end

			v13 = v8 * v14
		else
			v13 = v8
		end

		if v13 > 0.001 then
			q[k] = (q[k] or CFrame.identity):Lerp(curveQ(v10, joint, v11), v13)
		end
	end

	local v13 = math.min(warp(bikeS, v7), -0.05) -- inferred equivalent call
	local v14 = smoothstep((v11 - v13) / math.max(-v13, 0.05)) * (1 - smoothstep(v11 / 0.12)) -- inferred equivalent call

	if v14 > 0.001 and bikeS.spec.ball then
		meetBall(p, bikeS, p2, leg, v14 * v8, v11)
	end
end

function BicycleBody:stop()
	local bikeS = self.bikeS
	local kick = self.kick

	if bikeS or kick and kick.family and kick.family.bicycle then
		local bikeLastId = if bikeS then bikeS.id else kick.id
		self.bikeLastId = bikeLastId
	end

	self.bikeS = nil
	self:setLayer("Bicycle", 0)
end

return BicycleBody