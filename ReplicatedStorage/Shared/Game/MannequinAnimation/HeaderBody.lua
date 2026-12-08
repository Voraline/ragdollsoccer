local IK = require(script.Parent:WaitForChild("IK"))
local Layers = require(script.Parent:WaitForChild("Layers"))

local v = { -1, 1 }

local v2 = { two = 0.22, one = 0.16 }
local v3 = { two = 0.24, one = 0.2 }

local function smoothstep(value: number) -- 9 equivalent calls inferred from this helper
	local v4 = math.clamp(value, 0, 1)
	return v4 * v4 * (3 - v4 * 2)
end

local function airBlend(data, p: number, p2: number) -- 2 equivalent calls inferred from this helper
	local jump = data.spec.family.jump
	local v4 = math.min(v2[jump] or 0.16, p2 * 0.4)
	local v5 = math.min(v3[jump] or 0.2, p2 * 0.45)
	return smoothstep(p / v4) * (1 - smoothstep((p - (p2 - v5)) / v5)) -- inferred equivalent call
end

local function lerp(p: number, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local function flat(n: Vector3) -- 1 equivalent call inferred from this helper
	return (Vector3.new(n.X, 0, n.Z))
end

local function keyed(list, p: number)
	if p <= list[1][1] then
		return list[1][2]
	end

	for i = 2, #list do
		local item = list[i - 1]
		local item2 = list[i]

		if p <= item2[1] then
			return lerp(item[2], item2[2], smoothstep((p - item[1]) / math.max(item2[1] - item[1], 0.0001))) -- inferred equivalent call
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

local function signedAngle(vector3: Vector3, unit: Vector3) -- 1 equivalent call inferred from this helper
	return (math.atan2(vector3:Cross(unit).Y, (vector3:Dot(unit))))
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

local function times(data)
	local spec = data.spec

	if spec.family.jump == "none" then
		return data.tc, data.tc, data.tc, data.tc + 0.45
	end

	if data.flying then
		return data.tTake, data.tc, data.tTake + data.air, data.tTake + data.air + 0.32
	end

	local plantAt = spec.plantAt or 0
	local airFor = data.airFor or 0
	local v4 = data.tc - plantAt
	return v4, data.tc, v4 + airFor, v4 + airFor + 0.32
end

local function jumpOf(kick) -- 1 equivalent call inferred from this helper
	local g = kick.g or 80
	local v4 = math.sqrt(2 * g * math.max(kick.apex or 0, 0))
	return v4, v4 * 2 / g
end

local HeaderBody = {}

function HeaderBody:init()
	self.headS = nil
end

function HeaderBody:gait(p)
	local time = self.time
	local kick = self.kick

	if kick and (not kick.family or not kick.family.header or kick.family.bicycle or kick.family.dive) then
		kick = nil
	end

	local headS = self.headS

	if headS and headS.done and time - headS.doneAt > 0.3 then
		self.headS = nil
		self:setLayer("Header", 0)
		headS = nil
	end

	if
		kick
		and kick.id ~= (headS and headS.id)
		and kick.id ~= self.headLastId
		and kick.at > 0.02
		and (not headS or not headS.flying or headS.done)
	then
		headS = newState(kick, time) -- inferred equivalent call
		self.headS = headS
		self:setLayer("Header", 1, { kind = "Header" })
	end

	if not headS or headS.done then
		return
	end

	local family = headS.spec.family

	if kick and kick.id == headS.id and not headS.flying then
		headS.spec = kick

		headS.tc += math.clamp(time + kick.at - headS.tc, -0.02, 0.02)
		local v4, airFor = jumpOf(kick) -- inferred equivalent call
		headS.v0 = v4
		headS.airFor = airFor
	end

	local tTake, v4, _, v5 = times(headS)

	if family.jump ~= "none" and not headS.flying and tTake <= time then
		headS.flying = true
		headS.tTake = tTake
		headS.air = headS.airFor or 0
		headS.v0 = headS.v0 or 0
		headS.g = headS.spec.g or 80

		local leg = self.legs[1]
		local leg2 = self.legs[2]
		local v6

		if leg.planted == leg2.planted then
			local lookVector = p.yawRot.LookVector
			v6 = (leg.curGround - leg2.curGround):Dot(lookVector) < 0 and 1 or 2
		else
			v6 = leg.planted and 1 or 2
		end

		headS.P = v6
		local v7, v8
		v7, v4, v8, v5 = times(headS)
	end

	if kick and kick.id == headS.id or headS.flying or not (time < v4 - 0.02) then
		if v5 <= time then
			headS.done = true
			headS.doneAt = time
			self.headLastId = headS.id
		end
	else
		headS.done = true
		headS.doneAt = time
		headS.frozenT = time
		self.headLastId = headS.id
	end
end

local function weight(p, data) -- 4 equivalent calls inferred from this helper
	local time = p.time
	local v4 = smoothstep((time - data.start) / 0.15) -- inferred equivalent call
	local v5

	if data.done then
		v5 = 1 - smoothstep((time - data.doneAt) / 0.3) -- inferred equivalent call
	else
		v5 = 1
	end

	return v4 * v5
end

local function clock(p, p2) -- 5 equivalent calls inferred from this helper
	return p2.frozenT or p.time
end

local function prepOf(data)
	local v4, v5

	if data.spec.family.jump == "two" then
		v4 = 0.6 + 0.25 * (data.spec.power or 0.5)
		v5 = 0.11
	else
		v4 = 0.25
		v5 = 0.09
	end

	local v6 = math.clamp(2.6 * v4 / math.max(data.v0 or 0, 1), 0.05, 0.14)
	local v7 = times(data)
	local v8 = v5 + v6
	local v9 = math.clamp((v7 - data.start) / v8, 0.45, 1)
	return v4 * (v9 * 0.45 + 0.55), v5 * v9, v6 * v9
end

local function leapOf(p, headS, p2: number?)
	local spec = headS.spec
	local family = spec.family
	local v4 = clock(p, headS) -- inferred equivalent call

	if family.jump == "none" then
		local v5 = math.clamp(spec.lift or 0, -0.6, 0.05)
		local prep = family.prep or 0.2
		return weight(p, headS) * spline({ -- inferred equivalent call
			{ -prep - 0.08, 0 },
			{ -0.1, -0.16 },
			{ 0, v5 },
			{ 0.22, v5 * 0.3 },
			{ 0.45, 0 }
		}, v4 - headS.tc)
	else
		local v5, _, v6 = times(headS)
		local v0 = headS.v0 or 0
		local v7, v8, v9 = prepOf(headS)
		local v10

		if v4 < v5 - v9 then
			v10 = -v7 * smoothstep((v4 - (v5 - v9 - v8)) / v8) -- inferred equivalent call
		elseif v4 < v5 then
			local v11 = (v4 - (v5 - v9)) / v9
			v10 = -v7 * (2 * v11 * v11 * v11 - 3 * v11 * v11 + 1) + (v11 * v11 * v11 - v11 * v11) * v0 * v9
		elseif v4 < v6 then
			local v11 = v4 - v5
			v10 = v0 * v11 - 0.5 * (headS.g or spec.g or 80) * v11 * v11

			if p2 then
				v10 += (p.m.pelvisHeight - p2) * airBlend(headS, v11, math.max(v6 - v5, 0.05)) -- inferred equivalent call
			end
		else
			local apex = spec.apex or 0
			local v11

			if family.jump == "two" then
				v11 = math.min(apex, 3) * 0.12 + 0.3
			else
				v11 = 0.2 + 0.08 * apex
			end

			v10 = -v11 * spline({
				{ 0, 0 },
				{ 0.1, 1 },
				{ 0.32, 0 }
			}, v4 - v6)
		end

		return v10 * weight(p, headS) -- inferred equivalent call
	end
end

function HeaderBody.leap(p, p2: number?)
	local headS = p.headS

	if headS then
		return leapOf(p, headS, p2)
	end

	return 0
end

local function moments(p) -- 2 equivalent calls inferred from this helper
	local family = p.spec.family
	local v4, v5, v6 = times(p)
	local v7 = v4 - v5
	local v8 = v6 - v5
	local v9

	if family.jump == "none" then
		v9 = v7
	else
		local _, v10, v11 = prepOf(p)
		v9 = v7 - v10 - v11
	end

	return v7, v9, v8, (math.max(v8 + 0.32, 0.6))
end

local function leanOf(p, headS)
	local spec = headS.spec
	local family = spec.family
	local power = spec.power or 0.5
	local v4 = clock(p, headS) - headS.tc -- inferred equivalent call
	local v5, v6, v7, v8 = moments(headS) -- inferred equivalent call
	local v9 = (family.arch or 0.3) * (0.8 + 0.4 * power)
	local v10 = (family.snap or 0.25) * (0.8 + 0.4 * power)
	local v11 = {
		{ math.min(-0.42, v6), 0 }
	}

	if family.jump == "two" then
		local _, _, v12 = prepOf(headS)
		table.insert(v11, { v5 - v12, 0.15 })
	end

	table.insert(v11, { -0.07, -v9 })
	table.insert(v11, { 0, 0.5 * (v10 - v9) + 0.25 * v10 })
	table.insert(v11, { 0.06, v10 })
	table.insert(v11, { math.max(0.3, v7), v10 * 0.35 })
	table.insert(v11, { v8, 0 })
	return spline(v11, v4)
end

function HeaderBody:body(_, p: number, p2: number, p3: number)
	local headS = self.headS

	if not headS then
		self.headLean = 0
		return p, p2, p3
	end

	local headLean = leanOf(self, headS) * weight(self, headS) -- inferred equivalent call
	self.headLean = headLean
	return p, p2 + headLean, p3
end

local function twistOf(_, p)
	local spec = p.spec

	if not spec.n then
		return 0
	end

	local vector3 = Vector3.new(-math.sin(spec.plantYaw or 0), 0, -math.cos(spec.plantYaw or 0))
	local v4 = flat(spec.n) -- inferred equivalent call

	if v4.Magnitude < 0.001 then
		return 0
	end

	return (math.clamp(signedAngle(vector3, v4.Unit), -1.1, 1.1)) -- inferred equivalent call
end

local v4 = {
	drive = { ankle = Vector3.new(0, -2.4, -1.4), pole = Vector3.new(0, -0.6, -3), foot = -0.35 },
	trail = { ankle = Vector3.new(0, -1.27, 2.37), pole = Vector3.new(0, -2.5, -2), foot = -0.7 },
	hang = { ankle = Vector3.new(0, -0.95, 0.06), pole = Vector3.new(0, -0.3, -3), foot = -0.65 },
	through = { ankle = Vector3.new(0, -0.89, -0.3), pole = Vector3.new(0, -0.3, -3), foot = -0.45 }
}

local function airLegs(object, headS, data, p: number)
	local v5 = clock(object, headS) -- inferred equivalent call
	local v6, _, v7 = times(headS)

	if v5 < v6 or v7 < v5 then
		return
	end

	local v8 = v5 - v6
	local v9 = math.max(v7 - v6, 0.05)
	local v10 = airBlend(headS, v8, v9) * smoothstep(((headS.spec.apex or 0) - 0.25) / 0.9) -- inferred equivalent call

	if v10 < 0.001 then
		return
	end

	local yawRot = data.ctx.yawRot
	local q = data.q
	local pelvisCF = data.pelvisCF
	local pelvisBone = data.pelvisBone
	local v11 = pelvisBone * Vector3.new(0, 0, -1)
	local v12 = headS.spec.family.jump == "two"

	local v13 = smoothstep(v8 / math.max(v9 * 0.4, 0.08)) -- inferred equivalent call
	local v14 = smoothstep((v5 - headS.tc + 0.06) / 0.14) -- inferred equivalent call

	for k, leg in object.m.legs do
		local leg2 = object.legs[k]
		local footPose, v15 = object:footPose(k, leg2.curGround, leg2.curYaw, leg2.normal, leg2.pitch)
		local v16 = pelvisCF * leg.hipA0
		local v17, pole, v18, v19

		if v12 then
			local v20 = leg.limb.upperLength + leg.limb.lowerLength
			v17 = v4.hang.ankle:Lerp(v4.through.ankle, v14) * v20 + Vector3.new(v[k] * 0.18, 0, 0)
			pole = v4.hang.pole
			v18 = lerp(v4.hang.foot, v4.through.foot, v14) -- inferred equivalent call
			v19 = v10
		else
			local v20 = if k == headS.P then v4.trail else v4.drive
			v17 = v20.ankle + Vector3.new(v[k] * 0.05, 0, 0)
			pole = v20.pole
			v18 = v20.foot
			v19 = v10 * (v20 ~= v4.drive and 1 or v13)
		end

		local lerped = v15:Lerp(v16 + yawRot * v17, v19)

		local v20 = footPose * Vector3.new(0, 0, -1)
		local lerped2 = (v11 + Vector3.new(v20.X, 0, v20.Z) + pelvisBone * Vector3.new(1, 0, 0) * (v[k] * 0.15)):Lerp(
			yawRot * pole,
			v19
		)
		local cframe, cframe2 = IK.solveLimb(leg.limb, v16, lerped, lerped2)
		local v21 = pelvisBone:Inverse() * cframe
		local v22 = cframe:Inverse() * cframe2
		local lerped3 = (cframe2:Inverse() * footPose).Rotation:Lerp(CFrame.Angles(v18, 0, 0), v19)
		local side = leg.side
		q[side .. "Hip"] = (q[side .. "Hip"] or CFrame.identity):Lerp(v21, p)
		q[side .. "Knee"] = (q[side .. "Knee"] or CFrame.identity):Lerp(v22, p)
		q[side .. "Ankle"] = (q[side .. "Ankle"] or CFrame.identity):Lerp(lerped3, p)
	end
end

local function arms(p, headS, p2, p3: number)
	local spec = headS.spec
	local family = spec.family
	local v5 = clock(p, headS) - headS.tc -- inferred equivalent call
	local v6, v7, v8, v9 = moments(headS) -- inferred equivalent call
	local v10 = (family.arms or 0.6) * (0.7 + 0.3 * (spec.power or 0.5))
	local v11, v12, v13

	if family.jump == "two" then
		local _, _, v14 = prepOf(headS)
		local v15 = v6 + 0.06
		local v16 = math.min(-0.42, v7)
		v11 = spline({
			{ v16, 0.25 },
			{ v6 - v14, 0.35 },
			{ v15, 0.6 + 0.4 * v10 },
			{ -0.08, 0.7 + 0.6 * v10 },
			{ 0, 0.75 + 0.6 * v10 },
			{ 0.08, 0.55 + 0.4 * v10 },
			{ v8 + 0.1, 0.4 },
			{ v9, 0.25 }
		}, v5)
		v12 = spline({
			{ v16, 0 },
			{ v6 - v14, -0.7 * v10 },
			{ v15, 0.9 * v10 },
			{ -0.07, 0.5 * v10 },
			{ 0, 0.2 * v10 },
			{ 0.07, -0.35 * v10 },
			{ v8, 0.1 * v10 },
			{ v9, 0 }
		}, v5)
		v13 = spline({
			{ v16, 0.4 },
			{ v6 - v14, 0.5 },
			{ v15, 1 },
			{ 0, 1.4 },
			{ 0.1, 1.1 },
			{ v9, 0.45 }
		}, v5)
	elseif family.jump == "one" then
		local v14 = math.min(-0.42, v6 - 0.15)
		v11 = spline({
			{ v14, 0.25 },
			{ v6, 0.5 + 0.4 * v10 },
			{ -0.07, 0.7 + 0.6 * v10 },
			{ 0, 0.75 + 0.6 * v10 },
			{ 0.09, 0.55 + 0.4 * v10 },
			{ v8 + 0.1, 0.35 },
			{ v9, 0.25 }
		}, v5)
		v12 = spline({
			{ v14, 0 },
			{ v6, 0.35 * v10 },
			{ 0, 0.15 * v10 },
			{ 0.07, -0.3 * v10 },
			{ v8, 0 },
			{ v9, 0 }
		}, v5)
		v13 = spline({
			{ v14, 0.5 },
			{ v6, 1.1 },
			{ 0, 1.4 },
			{ 0.1, 1.15 },
			{ v9, 0.5 }
		}, v5)
	else
		v11 = spline({
			{ -0.42, 0.25 },
			{ -0.08, 0.55 + 0.6 * v10 },
			{ 0, 0.6 + 0.6 * v10 },
			{ 0.08, 0.45 + 0.4 * v10 },
			{ v9, 0.25 }
		}, v5)
		v12 = spline({
			{ -0.42, 0 },
			{ -0.08, 0.45 * v10 },
			{ 0, 0.15 * v10 },
			{ 0.07, -0.35 * v10 },
			{ 0.3, -0.1 * v10 },
			{ v9, 0 }
		}, v5)
		v13 = spline({
			{ -0.42, 0.4 },
			{ -0.08, 1.2 },
			{ 0, 1.35 },
			{ 0.1, 1.1 },
			{ v9, 0.45 }
		}, v5)
	end

	local v14 = (family.jump ~= "one" or not headS.P) and 0 or 0.35 * v10 * spline({
		{ v6, 0 },
		{ v6 + 0.12, 1 },
		{ 0.05, 1 },
		{ v8, 0 }
	}, v5)

	local q = p2.q

	for k, arm in p.m.arms do
		local v15 = v[k]
		local v16

		if k == headS.P then
			v16 = v14
		else
			v16 = -v14
		end

		local v17 = v12 + v16
		local v18 = CFrame.Angles(0, 0, v15 * v11) * CFrame.Angles(v17, 0, 0)
		local cframe = CFrame.fromAxisAngle(arm.hinge, v13)
		local side = arm.side
		q[side .. "Shoulder"] = (q[side .. "Shoulder"] or CFrame.identity):Lerp(v18, p3)
		q[side .. "Elbow"] = (q[side .. "Elbow"] or CFrame.identity):Lerp(cframe, p3)
	end
end

local function neck(p, headS, p2, p3: number)
	local spec = headS.spec
	local v5 = clock(p, headS) - headS.tc -- inferred equivalent call
	local v6 = 0.7 + 0.3 * (spec.power or 0.5)

	local v7 = spline({
		{ -0.42, 0 },
		{ -0.07, 0.2 },
		{ 0, -0.1 * v6 },
		{ 0.05, -0.45 * v6 },
		{ 0.25, -0.2 * v6 },
		{ 0.55, 0 }
	}, v5) - (p.headLean or 0)
	local v8 = twistOf(p, headS)
	local family = headS.spec.family
	local v9, v10, v11 = times(headS)
	local v12 = v9 - v10
	local v13 = v11 - v10

	if family.jump ~= "none" then
		local _, v14, v15 = prepOf(headS)
		v12 = v12 - v14 - v15
	end

	local v14 = spline({
		{ -0.42, 0 },
		{ -0.12, 0.35 },
		{ 0, 0.9 },
		{ 0.1, 1 },
		{ 0.4, 0.6 },
		{ math.max(v13 + 0.32, 0.6), 0 }
	}, v5) * v8
	local q = p2.q
	q.Neck = CFrame.Angles(0, v14 * 0.6 * p3, 0) * (q.Neck or CFrame.identity) * CFrame.Angles(v7 * p3, 0, 0)
	q.Waist = CFrame.Angles(0, v14 * 0.4 * p3, 0) * (q.Waist or CFrame.identity)
end

function Layers.kinds.Header(p, p2, _: number, _)
	local headS = p.headS

	if not headS then
		return
	end

	local v5 = weight(p, headS) -- inferred equivalent call

	if v5 < 0.001 then
		return
	end

	if headS.spec.family.jump ~= "none" then
		airLegs(p, headS, p2, v5)
	end

	arms(p, headS, p2, v5)
	neck(p, headS, p2, v5)
end

return HeaderBody