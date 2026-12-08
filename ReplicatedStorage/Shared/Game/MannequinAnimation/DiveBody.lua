local Layers = require(script.Parent:WaitForChild("Layers"))
local DivePoses = require(script.Parent:WaitForChild("DivePoses"))
local Dive = require(script.Parent.Parent:WaitForChild("Kick"):WaitForChild("Dive"))

local Rules = require(script.Parent.Parent:WaitForChild("Kick"):WaitForChild("Rules"))
local FallAfter = Rules.DivingHeader.FallAfter
local v = {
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

local function smoothstep(value: number) -- 11 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - v2 * 2)
end

local function flat(n: Vector3) -- 1 equivalent call inferred from this helper
	return (Vector3.new(n.X, 0, n.Z))
end

local function quat(data) -- 2 equivalent calls inferred from this helper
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

local function mirrorQ(list) -- 1 equivalent call inferred from this helper
	return {
		list[1],
		-list[2],
		-list[3],
		list[4]
	}
end

local function dot(list, list2) -- 3 equivalent calls inferred from this helper
	return list[1] * list2[1] + list[2] * list2[2] + list[3] * list2[3] + list[4] * list2[4]
end

local function nlerp(list, list2, p: number)
	local v2 = dot(list, list2) < 0 and -1 or 1 -- inferred equivalent call
	local result = {}

	for i = 1, 4 do
		result[i] = list[i] + (v2 * list2[i] - list[i]) * p
	end

	return result
end

local function setTrack(p, flag: boolean)
	local v2 = { ball = p.ball, joints = {} }

	for _, v3 in v do
		v2.joints[v3] = {}
	end

	for k, key in p.keys do
		for k2, v3 in key.q do
			if flag then
				k2 = mirrorName(k2)
			end

			if not v2.joints[k2] then
				continue
			end

			local joint = v2.joints[k2]
			local v4

			if flag then
				v4 = mirrorQ(quat(v3)) -- inferred equivalent call
			else
				v4 = quat(v3) -- inferred equivalent call
			end

			joint[k] = v4
		end
	end

	return v2
end

local clone = table.clone(DivePoses.sets)
table.sort(clone, function(a, b): boolean
	return a.ball < b.ball
end)

local v2 = { {}, {} }
local DiveBody = {}

local v3 = { -0.04, 0.12 }

local v4 = { "Left", "Right" }

for k, v5 in clone do
	v2[1][k] = setTrack(v5, true)
	v2[2][k] = setTrack(v5, false)
end

local ts = {}
local names = {}
local v5 = 0
local v6 = -0.3

for k, key in clone[1].keys do
	ts[k] = key.t
	names[k] = key.name

	if key.name == "Contact" then
		v5 = key.t
	elseif key.name == "TakeOff" then
		v6 = key.t
	end
end

local v7 = ts[1]

local function limbsFor(p: number, p2: number)
	local v8 = v2[p2]
	local v9 = v8[1]
	local v10 = v8[1]
	local v11 = 0

	if v8[#v8].ball <= p then
		v9 = v8[#v8]
		v10 = v8[#v8]
	elseif v8[1].ball < p then
		for i = 2, #v8 do
			if p <= v8[i].ball then
				v9 = v8[i - 1]
				v10 = v8[i]
				v11 = (p - v9.ball) / (v10.ball - v9.ball)
				break
			end
		end
	end

	local result = {}

	for k, joint in v9.joints do
		local joint2 = v10.joints[k]
		local v12 = {}

		for k2, v13 in joint do
			v12[k2] = nlerp(v13, joint2[k2], v11)
		end

		result[k] = v12
	end

	return result
end

local function trunkFor(p: number)
	local trunk, v8, v9 = Dive.trunk(p)
	local result = {}
	local result2 = {}
	local result3 = {}

	for k, v10 in names do
		local v11 = DivePoses.schedule[v10]
		result[k] = math.rad(v11.tip[1]) + v11.tip[2] * trunk
		result2[k] = math.rad(v11.arch[1]) + v11.arch[2] * v8
		result3[k] = math.rad(v11.neck[1]) + v11.neck[2] * v9
	end

	return result, result2, result3
end

local function hermite(list, p: number)
	local v8 = #list
	local v9 = 2

	while v9 < v8 and list[v9] < p do
		v9 += 1
	end

	local item = list[v9 - 1]
	local v10 = list[v9] - item
	local v11 = math.clamp((p - item) / v10, 0, 1)
	local v12 = v11 * v11
	local v13 = v11 * v11 * v11
	return v9, v13 * 2 - v12 * 3 + 1, v13 - v12 * 2 + v11, v13 * -2 + v12 * 3, v13 - v12
end

local function curveS(list, list2, p: number)
	local count = #list

	if p <= list[1] then
		return list2[1]
	end

	if list[count] <= p then
		return list2[count]
	end

	local v8, v9, v10, v11, v12 = hermite(list, p)
	local item = list[v8 - 1]
	local item2 = list[v8]
	local v13 = item2 - item
	local item3 = list2[v8 - 1]
	local item4 = list2[v8]
	local v14 = not (v8 > 2) and 0 or (item4 - list2[v8 - 2]) / (item2 - list[v8 - 2]) * v13
	local v15 = not (v8 < count) and 0 or (list2[v8 + 1] - item3) / (list[v8 + 1] - item) * v13
	return v9 * item3 + v10 * v14 + v11 * item4 + v12 * v15
end

local function curveQ(list, list2, p: number)
	local count = #list
	local function toCF(list3)
		local v8 = math.sqrt(dot(list3, list3)) -- inferred equivalent call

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

	local function near(list3, list4)
		if dot(list3, list4) < 0 then -- inferred equivalent call
			return {
				-list3[1],
				-list3[2],
				-list3[3],
				-list3[4]
			}
		end

		return list3
	end

	local v8, v9, v10, v11, v12 = hermite(list, p)
	local item = list[v8 - 1]
	local item2 = list[v8]
	local v13 = item2 - item
	local item3 = list2[v8 - 1]
	local v14 = near(list2[v8], list2[v8 - 1])
	local v15

	if v8 > 2 then
		v15 = near(list2[v8 - 2], item3)
	end

	local v16

	if v8 < count then
		v16 = near(list2[v8 + 1], v14)
	end

	local v17 = {}

	for i = 1, 4 do
		local v18 = not v15 and 0 or (v14[i] - v15[i]) / (item2 - list[v8 - 2]) * v13
		local v19 = not v16 and 0 or (v16[i] - item3[i]) / (list[v8 + 1] - item) * v13
		v17[i] = v9 * item3[i] + v10 * v18 + v11 * v14[i] + v12 * v19
	end

	return toCF(v17)
end

function DiveBody:init()
	self.diveS = nil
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

local function ballHeight(spec, p: number) -- 1 equivalent call inferred from this helper
	local ball = spec.ball

	if typeof(ball) ~= "Vector3" then
		return 3.5
	end

	if typeof(spec.plant) == "Vector3" then
		p = spec.plant.Y
	end

	return ball.Y - p
end

local function refresh(state, groundY: number)
	local v8 = ballHeight(state.spec, groundY) -- inferred equivalent call
	local limbsP = state.P or 2

	if state.h and math.abs(v8 - state.h) < 0.03 and state.limbsP == limbsP then
		return
	end

	state.h = v8
	local tips, arches, necks = trunkFor(v8)
	state.tips = tips
	state.arches = arches
	state.necks = necks
	state.limbs = limbsFor(v8, limbsP)
	state.limbsP = limbsP
end

local function pushFoot(object, p)
	local leg = object.legs[1]
	local leg2 = object.legs[2]

	if leg.planted == leg2.planted then
		local lookVector = p.yawRot.LookVector
		local selected = (leg.curGround - leg2.curGround):Dot(lookVector) < 0 and 1 or 2

		if leg.planted then
			return selected
		end

		return 3 - selected
	else
		return if leg.planted then 1 else 2
	end
end

local function finish(object, p, time: number) -- 2 equivalent calls inferred from this helper
	p.done = true
	p.doneAt = time
	p.frozenT = time
	object.diveLastId = p.id
end

function DiveBody:gait(p)
	local time = self.time
	local kick = self.kick

	if kick and not (kick.family and kick.family.dive) then
		kick = nil
	end

	local diveS = self.diveS

	if diveS and diveS.done and time - diveS.doneAt > 0.3 then
		self.diveS = nil
		self:setLayer("Dive", 0)
		diveS = nil
	end

	if
		kick
		and kick.id ~= (diveS and diveS.id)
		and kick.id ~= self.diveLastId
		and kick.at > 0.02
		and (not diveS or not diveS.flying or diveS.done)
	then
		diveS = newState(kick, time) -- inferred equivalent call
		self.diveS = diveS
		self:setLayer("Dive", 1, { kind = "Dive" })
	end

	if not diveS or diveS.done then
		return
	end

	if kick and kick.id == diveS.id and not diveS.flying then
		diveS.spec = kick

		diveS.tc += math.clamp(time + kick.at - diveS.tc, -0.02, 0.02)
	end

	if not diveS.flying then
		diveS.rise = math.max(diveS.spec.plantAt or 0.3, 0.12)
		diveS.tTake = diveS.tc - diveS.rise

		if diveS.tTake - 0.06 <= time and not diveS.P then
			diveS.P = pushFoot(self, p)
		end

		if diveS.tTake <= time then
			diveS.flying = true
			diveS.P = diveS.P or pushFoot(self, p)
		elseif (not kick or kick.id ~= diveS.id) and time < diveS.tc - 0.02 then
			finish(self, diveS, time) -- inferred equivalent call
			return
		end
	end

	if diveS.flying and diveS.tc + 1 < time then
		finish(self, diveS, time) -- inferred equivalent call
	end

	refresh(diveS, p.groundY or 0)
end

local function weight(p, diveS) -- 5 equivalent calls inferred from this helper
	local time = p.time
	local v8 = smoothstep((time - diveS.start) / 0.15) -- inferred equivalent call
	local v9

	if diveS.done then
		v9 = 1 - smoothstep((time - diveS.doneAt) / 0.3) -- inferred equivalent call
	else
		v9 = 1
	end

	return v8 * v9
end

local function rel(p, diveS) -- 4 equivalent calls inferred from this helper
	return (diveS.frozenT or p.time) - diveS.tc
end

local function warp(data, p: number) -- 1 equivalent call inferred from this helper
	local v8 = data.tTake - data.tc

	if v5 <= p then
		return p - v5
	end

	if v6 <= p then
		return v8 * (p - v5) / (v6 - v5)
	end

	local v9 = math.clamp((data.tTake - data.start) / (v6 - v7), 0.35, 1)
	return v8 + (p - v6) * v9
end

local function warped(data)
	local result = {}

	for k, v8 in ts do
		result[k] = warp(data, v8) -- inferred equivalent call
	end

	return result
end

local function trunkAt(data, p: number)
	local v8 = warped(data)
	return curveS(v8, data.tips, p), curveS(v8, data.arches, p), curveS(v8, data.necks, p)
end

local function faceOf(p, unit: Vector3) -- 2 equivalent calls inferred from this helper
	local plantYaw = p.spec.plantYaw

	if type(plantYaw) == "number" then
		return (Vector3.new(-math.sin(plantYaw), 0, -math.cos(plantYaw)))
	end

	return unit
end

function DiveBody.body(p, _, p2: number, p3: number, p4: number)
	local diveS = p.diveS

	if not diveS then
		return p2, p3, p4
	end

	local v8 = 1 - weight(p, diveS) -- inferred equivalent call

	return p2 * v8, p3 * v8, p4 * v8
end

function DiveBody.leap(p, p2: number?)
	local diveS = p.diveS

	if not (diveS and diveS.tTake) then
		return 0
	end

	local v8 = rel(p, diveS) -- inferred equivalent call
	local v9 = diveS.tTake - diveS.tc
	local lift = diveS.spec.lift or 0
	local g = diveS.spec.g or 46
	local lunge = Dive.lunge(lift)
	local v10

	if v8 < v9 then
		local v11 = math.clamp(diveS.tTake - diveS.start, 0.08, 0.2)
		v10 = lunge * smoothstep((v8 - (v9 - v11)) / v11) -- inferred equivalent call
	else
		local v11 = v8 - v9
		local height = Dive.height(lift, diveS.rise, g, v11)
		local pelvisHeight = p.m.pelvisHeight

		if p2 then
			height += (pelvisHeight - p2) * smoothstep(v11 / 0.1) -- inferred equivalent call
		end

		v10 = math.max(height, 1.3 - pelvisHeight)
	end

	return v10 * weight(p, diveS) -- inferred equivalent call
end

function DiveBody.tip(p, cframe: CFrame, cframe2: CFrame)
	local diveS = p.diveS

	if not (diveS and diveS.tTake and diveS.tips) then
		return cframe
	end

	local v8 = weight(p, diveS) -- inferred equivalent call

	if v8 < 0.001 then
		return cframe
	end

	local v9 = rel(p, diveS) -- inferred equivalent call
	local v10 = warped(diveS)
	local v11 = curveS(v10, diveS.tips, v9)
	curveS(v10, diveS.arches, v9)
	curveS(v10, diveS.necks, v9)

	if type(diveS.spec.plantYaw) == "number" then
		cframe2 = CFrame.Angles(0, diveS.spec.plantYaw, 0)
	end

	return cframe:Lerp(cframe2 * CFrame.Angles(-v11, 0, 0), v8)
end

function DiveBody.spin(p)
	local diveS = p.diveS

	if not diveS or not diveS.tTake or not diveS.tips or diveS.done then
		return nil
	end

	local v8 = rel(p, diveS) -- inferred equivalent call
	local v9 = warped(diveS)
	local v10 = (curveS(v9, diveS.tips, v8 + 0.02) - curveS(v9, diveS.tips, v8 - 0.02)) / 0.04 * weight(p, diveS) -- inferred equivalent call

	return -faceOf(diveS, Vector3.new(0, 0, -1)):Cross(Vector3.new(0, 1, 0)) * v10 -- inferred equivalent call
end

function DiveBody.fallAt(p)
	local diveS = p.diveS

	if diveS and diveS.flying and not diveS.done then
		return diveS.tc + FallAfter
	end

	return nil
end

function DiveBody.diving(p)
	local diveS = p.diveS
	return diveS ~= nil and diveS.flying and not diveS.done and p.time <= diveS.tc + FallAfter
end

function DiveBody:stop()
	local diveS = self.diveS
	local kick = self.kick

	if diveS or kick and kick.family and kick.family.dive then
		local diveLastId = if diveS then diveS.id else kick.id
		self.diveLastId = diveLastId
	end

	self.diveS = nil
	self:setLayer("Dive", 0)
end

local function headYaw(diveS)
	local n = diveS.spec.n

	if typeof(n) ~= "Vector3" then
		return 0
	end

	local v8 = flat(n) -- inferred equivalent call

	if v8.Magnitude < 0.2 then
		return 0
	end

	local unit = v8.Unit
	local vector = faceOf(diveS, unit) -- inferred equivalent call
	return (math.clamp(math.atan2(vector:Cross(unit).Y, (vector:Dot(unit))), -0.8726646259971648, 0.8726646259971648))
end

local function legAt(p, p2: number, p3, cframe: CFrame, cframe2: CFrame, cframe3: CFrame)
	local leg = p.m.legs[p2]
	local limb = leg.limb
	local v8 = p3.pelvisBone * cframe
	local v9 = v8 * cframe2
	local v10 = p3.pelvisCF * leg.hipA0 - (v8 * limb.upperRestInv:Inverse()).UpVector * limb.upperLength
	return v10 - (v9 * limb.lowerRestInv:Inverse()).UpVector * limb.lowerLength, v9 * cframe3, v10
end

local function soleDrop(state, p: number, cframe: CFrame)
	state.diveBoots = state.diveBoots or {}
	local v8 = state.diveBoots[p]

	if not v8 then
		local leg = state.m.legs[p]
		local part = state.skeleton.parts[leg.side .. "Foot"]
		local v9 = state.skeleton.rest[part.Name]
		local halfSize = part.Size / 2
		v8 = {}

		for _, v10 in { -1, 1 } do
			for _, v11 in { -1, 1 } do
				for _, v12 in { -1, 1 } do
					table.insert(
						v8,
						v9 * Vector3.new(halfSize.X * v10, halfSize.Y * v11, halfSize.Z * v12) - leg.restAnkle
					)
				end
			end
		end

		state.diveBoots[p] = v8
	end

	local minY = 1e999

	for _, v9 in v8 do
		minY = math.min(minY, (cframe * v9).Y)
	end

	return -minY
end

local function legBetween(p, p2: number, data, list, list2, p3: number)
	local v8, v9, v10 = legAt(p, p2, data, list2[1], list2[2], list2[3])
	local groundY = data.ctx.groundY or 0

	if p3 >= 1 or not list then
		if v8.Y >= groundY + soleDrop(p, p2, v9) + 0.05 then
			return list2[1], list2[2], list2[3]
		end

		list = { v8, v9, v10 }
		p3 = 1
	end

	local v11 = list[1]:Lerp(v8, p3)
	local lerped = list[2]:Lerp(v9, p3)
	local v12 = data.pelvisCF * p.m.legs[p2].hipA0
	local lerped2 = (list[3] - v12):Lerp(v10 - v12, p3)
	local v13 = groundY + soleDrop(p, p2, lerped) + 0.05
	local v14 = v11.Y < v13

	if v14 then
		v11 = Vector3.new(v11.X, v13, v11.Z)
	end

	local legTo, v15, v16 = Layers.legTo(p, p2, data.pelvisCF, data.pelvisBone, v11, lerped, lerped2)
	local rotation = v16.Rotation

	if v14 then
		return legTo, v15, rotation
	end

	local v17 = smoothstep((p3 - 0.75) / 0.25) -- inferred equivalent call
	return legTo:Lerp(list2[1], v17), v15:Lerp(list2[2], v17), rotation:Lerp(list2[3], v17)
end

local function pushLeg(object, diveS, data, off: number, p: number, p2)
	local p3 = diveS.P
	local leg = object.m.legs[p3]
	local leg2 = object.legs[p3]
	local side = leg.side
	local q = data.q
	local pin = diveS.pin

	if not pin then
		if leg2.planted then
			pin = {
				ground = leg2.curGround,
				yaw = leg2.curYaw,
				n = leg2.normal,
				roll = math.max(0, -(leg2.pitch or 0)),
				at = off
			}
			diveS.pin = pin
		elseif p + 0.05 <= off then
			local v8, v9, v10 = legAt(
				object,
				p3,
				data,
				q[side .. "Hip"] or CFrame.identity,
				q[side .. "Knee"] or CFrame.identity,
				q[side .. "Ankle"] or CFrame.identity
			)
			pin = {
				at = off,
				off = off,
				from = { v8, v9, v10 }
			}
			diveS.pin = pin
		else
			return nil, nil, nil
		end
	end

	if pin.off then
		return legBetween(object, p3, data, pin.from, p2, smoothstep((off - pin.off) / 0.16)) -- inferred equivalent call
	else
		local pelvisCF = data.pelvisCF
		local pelvisBone = data.pelvisBone
		local v8 = pelvisCF * leg.hipA0
		local v9 = (leg.limb.upperLength + leg.limb.lowerLength) * 0.995
		local function at(p4: number) -- 3 equivalent calls inferred from this helper
			return object:footPose(p3, pin.ground, pin.yaw, pin.n, -p4)
		end

		local v10 = math.max(pin.at, p + v3[1])
		local roll = pin.roll
		pin.roll = math.max(roll, smoothstep((off - v10) / v3[2]) * 1.1344640137963142) -- inferred equivalent call
		local v11, v12 = at(pin.roll) -- inferred equivalent call

		if v9 < (v12 - v8).Magnitude then
			local v13 = pin.roll
			local roll2 = 1.1344640137963142
			v11, v12 = at(roll2) -- inferred equivalent call

			for _ = 1, 10 do
				local midpoint = (v13 + roll2) / 2
				local v14, v15 = at(midpoint) -- inferred equivalent call

				if (v15 - v8).Magnitude <= v9 then
					v12 = v15
					v11 = v14
					roll2 = midpoint
				else
					v13 = midpoint
				end
			end

			pin.roll = roll2
		end

		local v13 = pelvisBone * Vector3.new(0, 0, -1)
		local v14 = v11 * Vector3.new(0, 0, -1)
		local v15 = v13 + Vector3.new(v14.X, 0, v14.Z) + pelvisBone * Vector3.new(1, 0, 0) * (p3 == 1 and -0.15 or 0.15)

		local v16 = smoothstep((off - pin.at) / 0.05) -- inferred equivalent call

		if v16 < 1 then
			local _, _, v17 = legAt(
				object,
				p3,
				data,
				q[side .. "Hip"] or CFrame.identity,
				q[side .. "Knee"] or CFrame.identity,
				q[side .. "Ankle"] or CFrame.identity
			)
			v15 = (v17 - v8):Lerp(v15.Unit * (v17 - v8).Magnitude, v16)
		end

		local legTo, v17, v18 = Layers.legTo(object, p3, pelvisCF, pelvisBone, v12, v11, v15)
		local rotation = v18.Rotation

		local v19 = v10 + v3[2] <= off

		if p <= off and (v9 < (v12 - v8).Magnitude or v19 and p + 0.15 < off) then
			pin.off = off
			pin.from = { legAt(object, p3, data, legTo, v17, rotation) }
		end

		return legTo, v17, rotation
	end
end

function Layers.kinds.Dive(p, p2, _: number, _)
	local diveS = p.diveS

	if not (diveS and diveS.tTake and diveS.tips) then
		return
	end

	local v8 = weight(p, diveS) -- inferred equivalent call

	if v8 < 0.001 then
		return
	end

	local v9 = rel(p, diveS) -- inferred equivalent call
	local v10 = diveS.tTake - diveS.tc
	local q = p2.q
	local v11 = warped(diveS)
	curveS(v11, diveS.tips, v9)
	local v12 = curveS(v11, diveS.arches, v9)
	local v13 = curveS(v11, diveS.necks, v9)
	local v14 = headYaw(diveS) * smoothstep((v9 - v10) / math.max(-v10 * 0.7, 0.05)) -- inferred equivalent call
	q.Waist = (q.Waist or CFrame.identity):Lerp(CFrame.Angles(v12, 0, 0), v8)
	q.Neck = (q.Neck or CFrame.identity):Lerp(CFrame.Angles(v13, 0, 0) * CFrame.Angles(0, v14, 0), v8)

	local p3 = diveS.P

	if not (p3 and diveS.limbs) then
		return
	end

	local v15 = warped(diveS)
	local v16 = v8 * smoothstep((v9 - v10 + 0.06) / 0.14) -- inferred equivalent call

	if v16 > 0.001 then
		for _, v17 in v4 do
			for _, v18 in { "Shoulder", "Elbow", "Wrist" } do
				local v19 = v17 .. v18
				q[v19] = (q[v19] or CFrame.identity):Lerp(curveQ(v15, diveS.limbs[v19], v9), v16)
			end
		end
	end

	for k, v17 in v4 do
		local v18 = {
			curveQ(v15, diveS.limbs[v17 .. "Hip"], v9),
			curveQ(v15, diveS.limbs[v17 .. "Knee"], v9),
			curveQ(v15, diveS.limbs[v17 .. "Ankle"], v9)
		}
		local v19 = nil
		local v20 = nil
		local v21 = nil

		if k == p3 then
			v19, v20, v21 = pushLeg(p, diveS, p2, v9, v10, v18)
		else
			local v22 = smoothstep((v9 - v10 + 0.06) / 0.12) -- inferred equivalent call

			if v22 >= 1 then
				v19, v20, v21 = legBetween(p, k, p2, nil, v18, 1)
			elseif v22 > 0.001 then
				v19, v20, v21 = legBetween(
					p,
					k,
					p2,
					{ legAt(
							p,
							k,
							p2,
							q[v17 .. "Hip"] or CFrame.identity,
							q[v17 .. "Knee"] or CFrame.identity,
							q[v17 .. "Ankle"] or CFrame.identity
						) },
					v18,
					v22
				)
			end
		end

		if not v19 then
			continue
		end

		q[v17 .. "Hip"] = (q[v17 .. "Hip"] or CFrame.identity):Lerp(v19, v8)
		q[v17 .. "Knee"] = (q[v17 .. "Knee"] or CFrame.identity):Lerp(v20, v8)
		q[v17 .. "Ankle"] = (q[v17 .. "Ankle"] or CFrame.identity):Lerp(v21, v8)
	end
end

return DiveBody