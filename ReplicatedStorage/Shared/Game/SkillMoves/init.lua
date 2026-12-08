local SkillMoves = {}

SkillMoves.LIST = {
	"Chop",
	"KnockOn",
	"Croqueta",
	"Cruyff",
	"Elastico",
	"StepOver",
	"Roulette",
	"Rainbow"
}
SkillMoves.SPRINT_VERSIONS = {
	"Chop",
	"KnockOn",
	"Croqueta",
	"Cruyff",
	"Elastico",
	"StepOver",
	"Roulette",
	"Rainbow"
}
SkillMoves.LOCK_VERSIONS = { "Chop", "Cruyff", "Elastico", "StepOver" }
SkillMoves.LABEL = {
	Chop = "RONALDO CHOP",
	KnockOn = "KNOCK-ON",
	Croqueta = "LA CROQUETA",
	Cruyff = "CRUYFF TURN",
	Elastico = "ELASTICO",
	StepOver = "STEP OVER",
	Roulette = "ROULETTE",
	Rainbow = "RAINBOW FLICK"
}

for _, v in SkillMoves.SPRINT_VERSIONS do
	table.insert(SkillMoves.LIST, v .. "Sprint")
	SkillMoves.LABEL[v .. "Sprint"] = SkillMoves.LABEL[v]
end

SkillMoves.LOCKED = {}
local v = { Cruyff = "DRAG BACK" }

for _, v2 in SkillMoves.LOCK_VERSIONS do
	for _, v3 in { v2, v2 .. "Sprint" } do
		table.insert(SkillMoves.LIST, v3 .. "Lock")
		SkillMoves.LABEL[v3 .. "Lock"] = v[v2] or SkillMoves.LABEL[v2]
		SkillMoves.LOCKED[v3 .. "Lock"] = true
	end
end

SkillMoves.LABEL.Fake = "FAKE STEP OVER"
SkillMoves.LABEL.FakeSwap = SkillMoves.LABEL.Fake
SkillMoves.LABEL.FakeOn = SkillMoves.LABEL.Fake
SkillMoves.LABEL.FakeOnSwap = SkillMoves.LABEL.Fake
SkillMoves.STAND = { Fake = true, FakeSwap = true, FakeOn = true, FakeOnSwap = true }
SkillMoves.STAND_ON = { FakeOn = true, FakeOnSwap = true }

for _, v2 in { "Fake", "FakeSwap", "FakeOn", "FakeOnSwap" } do
	table.insert(SkillMoves.LIST, v2)
end

SkillMoves.FREE = { KnockOn = true, KnockOnSprint = true }

SkillMoves.OVERHEAD = { Rainbow = true, RainbowSprint = true }
SkillMoves.LAND_AHEAD = 5

SkillMoves.OVERHEAD_UP = { RainbowSprint = 46 }
SkillMoves.OVERHEAD_MAX = 45
SkillMoves.HEAD_CLEAR = 9.8
SkillMoves.BACK_AT = 1.1
SkillMoves.BACK_CLEAR = 5

SkillMoves.ATTRIBUTE = "SkillMove"
SkillMoves.PLAY = "SkillMovePlay"
SkillMoves.STOP = "SkillMoveStop"

SkillMoves.GAP = 0

SkillMoves.CHAIN_AFTER = 0.12
SkillMoves.MIN_SPEED = 10
SkillMoves.STAND_SPEED = 6
SkillMoves.STAND_BALL = 1.5
SkillMoves.SPRINT_SPEED = 23
SkillMoves.BLEND_IN = 0.12

SkillMoves.EARLY = 0.16
SkillMoves.LATE = 0.12
SkillMoves.LATE_TOUCH = 0.04
SkillMoves.QUICKEN = 1.45
SkillMoves.BLEND_OUT = 0.22
SkillMoves.MAX_SHIFT = 1.2

local Tracks = script:WaitForChild("Tracks")
local set = {}

for _, v2 in SkillMoves.LIST do
	set[v2] = true
end

function SkillMoves.isMove(value): boolean
	return type(value) == "string" and set[value] == true
end

function SkillMoves.forSpeed(p: string, p2: number)
	local v2 = p .. "Sprint"

	if SkillMoves.SPRINT_SPEED < p2 and set[v2] and Tracks:FindFirstChild(v2) then
		return v2
	end

	return p
end

function SkillMoves.forLock(p: string)
	local v2 = p .. "Lock"
	return if set[v2] and Tracks:FindFirstChild(v2) then v2 else p
end

function SkillMoves.forGesture(data, _: boolean)
	if type(data) ~= "table" then
		return nil, nil
	end

	local selected = data.dir == "Left"

	if data.kind == "Flick" then
		if data.dir == "Right" or data.dir == "Left" then
			return "Chop", selected
		end

		if data.dir == "Down" then
			return "Cruyff", nil
		end

		if data.dir == "Up" then
			return "KnockOn", nil
		end
	else
		if data.kind == "Elastico" then
			return "Elastico", selected
		end

		if data.kind == "Rainbow" then
			return "Rainbow", nil
		end

		if data.kind == "Roll" then
			return data.half == "Top" and "StepOver" or "Roulette", selected
		end

		if data.kind == "Hold" then
			return "Croqueta", selected
		end
	end

	return nil, nil
end

function SkillMoves.forStand(p, p2: number?, flag: boolean?)
	if type(p) ~= "table" or p.kind ~= "Flick" or p.dir ~= "Right" and p.dir ~= "Left" then
		return nil, nil
	end

	local v2 = p.dir == "Left"

	local v3 = p2 ~= nil and p2 ~= (v2 and 1 or 2)

	if flag == nil or flag == v2 then
		return v3 and "FakeSwap" or "Fake", v2
	end

	return v3 and "FakeOnSwap" or "FakeOn", v2
end

local v2 = {}
local count = 0
local v3 = {}

for i = 35, 126 do
	if not (i ~= 92 and i ~= 93) then
		continue
	end

	v2[i] = count
	count += 1
end

local function unpackKeys(module)
	local v4 = string.gsub(module.keys, "%s", "")
	local v5 = 1
	local function letter() -- 5 equivalent calls inferred from this helper
		local v6 = v2[string.byte(v4, v5)]
		v5 += 1
		return v6
	end

	local function residual()
		local v6 = letter() -- inferred equivalent call

		if v6 <= 80 then
			return v6 - 40
		end

		if v6 <= 88 then
			local v7 = (v6 - 81) * 90 + letter() -- inferred equivalent call

			if v7 < 360 then
				return -(v7 + 41)
			end

			return v7 - 360 + 41
		else
			local v7 = letter() -- inferred equivalent call
			local v8 = letter() -- inferred equivalent call
			return (v7 * 90 + v8) * 90 + letter() - 364500 -- inferred equivalent call
		end
	end

	local v6 = (#module.joints + 1) * 3 + 4
	local v7 = table.create(module.count)

	for i = 1, module.count do
		local v8 = table.create(v6, 0)
		local v9 = v7[i - 1]
		local v10 = v7[i - 2]

		for j = 1, v6 do
			local v11 = 0

			if v9 and not v10 then
				v11 = v9[j]
			elseif v9 and v10 then
				local v12 = v9[j]
				local v13 = v10[j]

				if j == 1 then
					v11 = v12 + (v12 - v13)
				else
					v11 = v12 + math.floor((v12 - v13) * (v8[1] - v9[1]) / (v9[1] - v10[1]) + 0.5)
				end
			end

			v8[j] = v11 + residual()
		end

		v7[i] = v8
	end

	local function rot(p, p2: number)
		local v8 = p[p2] / 500
		local v9 = p[p2 + 1] / 500
		local v10 = p[p2 + 2] / 500
		local v11 = math.sqrt(v8 * v8 + v9 * v9 + v10 * v10)

		if v11 < 1e-9 then
			return { 0, 0, 0, 1 }
		end

		local v12 = math.sin(v11 / 2) / v11
		return {
			v8 * v12,
			v9 * v12,
			v10 * v12,
			(math.cos(v11 / 2))
		}
	end

	local result = table.create(module.count)

	for k, v8 in v7 do
		local v9 = {
			t = v8[1] / 60,
			p = Vector3.new(v8[2], v8[3], v8[4]) / 200,
			pelvis = rot(v8, 5),
			q = {}
		}

		for k2, joint in module.joints do
			v9.q[joint] = rot(v8, 5 + 3 * k2)
		end

		result[k] = v9
	end

	return result
end

local function mirrorV(vector3: Vector3) -- 8 equivalent calls inferred from this helper
	return (Vector3.new(-vector3.X, vector3.Y, vector3.Z))
end

local function mirrorQ(list) -- 2 equivalent calls inferred from this helper
	return {
		list[1],
		-list[2],
		-list[3],
		list[4]
	}
end

local function otherSide(value: string) -- 1 equivalent call inferred from this helper
	if string.sub(value, 1, 4) == "Left" then
		return "Right" .. string.sub(value, 5)
	end

	if string.sub(value, 1, 5) == "Right" then
		return "Left" .. string.sub(value, 6)
	end

	return value
end

local function mirrorSide(data)
	local v4 = {}

	for k, v5 in data.q do
		local v6 = table.create(#v5)

		for k2, v7 in v5 do
			v6[k2] = mirrorQ(v7) -- inferred equivalent call
		end

		k = otherSide(k) -- inferred equivalent call
		v4[k] = v6
	end

	local v5 = {}
	local pelvis = {}
	local vector3s = {}
	local phase = {}

	for k, v6 in data.p do
		v5[k] = mirrorV(v6) -- inferred equivalent call
		pelvis[k] = mirrorQ(data.pelvis[k]) -- inferred equivalent call
	end

	for k, v6 in data.root do
		vector3s[k] = Vector3.new(-v6.X, -v6.Y, v6.Z)
		phase[k] = data.phase[k] + 0.5
	end

	local touches = {}

	for k, touch in data.touches do
		local v6 = {
			t = touch.t,
			leg = 3 - touch.leg,
			part = touch.part,
			kind = touch.kind,
			at = mirrorV(touch.at), -- inferred equivalent call
			v = mirrorV(touch.v), -- inferred equivalent call
			t1 = touch.t1,
			p1 = 0,
			v1 = 0
		}
		local v7

		if touch.p1 then
			v7 = mirrorV(touch.p1) -- inferred equivalent call
		end

		v6.p1 = v7
		local v8

		if touch.v1 then
			v8 = mirrorV(touch.v1) -- inferred equivalent call
		end

		v6.v1 = v8
		touches[k] = v6
	end

	local release = data.release
	local v6 = {
		times = data.times,
		p = v5,
		pelvis = pelvis,
		q = v4,
		root = vector3s,
		phase = phase,
		touches = touches,
		release = 0,
		ballIn = 0
	}
	local release2

	if release then
		release2 = {
			t = release.t,
			leg = 3 - release.leg,
			part = release.part,
			at = 0,
			v = 0
		}
		release2.at = mirrorV(release.at) -- inferred equivalent call
		release2.v = mirrorV(release.v) -- inferred equivalent call
	end

	v6.release = release2
	local ballIn

	if data.ballIn then
		ballIn = mirrorV(data.ballIn) -- inferred equivalent call
	end

	v6.ballIn = ballIn
	return v6
end

function SkillMoves.track(childName: string)
	local v4 = v3[childName]

	if v4 then
		return v4
	end

	if not set[childName] then
		return nil
	end

	local moduleScript = Tracks:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local module = require(moduleScript)
	local ts = {}
	local v5 = {}
	local pelvises = {}
	local v6 = {}

	for k, v7 in unpackKeys(module) do
		ts[k] = v7.t
		v5[k] = v7.p
		pelvises[k] = v7.pelvis

		for k2, v8 in v7.q do
			v6[k2] = v6[k2] or {}
			v6[k2][k] = v8
		end
	end

	local vector3s = {}
	local phase = {}

	for i = 1, #module.root // 4 do
		local v7 = (i - 1) * 4
		vector3s[i] = Vector3.new(module.root[v7 + 1], module.root[v7 + 3], module.root[v7 + 2])
		phase[i] = module.root[v7 + 4]
	end

	local touches = {}

	for k, touch in module.touches do
		touches[k] = {
			t = touch.t,
			leg = touch.leg,
			part = touch.part,
			kind = touch.kind,
			at = touch.at,
			v = touch.v,
			t1 = touch.t1,
			p1 = touch.p1,
			v1 = touch.v1
		}
	end

	local right = {
		times = ts,
		p = v5,
		pelvis = pelvises,
		q = v6,
		root = vector3s,
		phase = phase,
		touches = touches,
		release = module.release,
		ballIn = module.ballIn
	}

	local v7 = {
		name = childName,
		duration = module.duration,
		phaseIn = module.phaseIn,
		speedIn = module.speedIn,
		rootHz = module.rootHz,
		chainAt = module.chainAt,
		right = right,
		left = mirrorSide(right)
	}

	v3[childName] = v7
	return v7
end

function SkillMoves.side(p, flag: boolean)
	return if flag then p.left else p.right
end

local function segment(times, p: number)
	local v4 = #times

	if p <= times[1] then
		return 2, 0
	end

	if times[v4] <= p then
		return v4, 1
	end

	local v5 = 1

	while v4 - v5 > 1 do
		local v6 = (v5 + v4) // 2

		if times[v6] < p then
			v5 = v6
		else
			v4 = v6
		end
	end

	return v4, (p - times[v4 - 1]) / (times[v4] - times[v4 - 1])
end

local function dot(list, list2) -- 1 equivalent call inferred from this helper
	return list[1] * list2[1] + list[2] * list2[2] + list[3] * list2[3] + list[4] * list2[4]
end

local function near(list, list2)
	if dot(list, list2) < 0 then -- inferred equivalent call
		return {
			-list[1],
			-list[2],
			-list[3],
			-list[4]
		}
	end

	return list
end

local function weights(p: number) -- 2 equivalent calls inferred from this helper
	local v4 = p * p
	local v5 = p * p * p
	return v5 * 2 - v4 * 3 + 1, v5 - v4 * 2 + p, v5 * -2 + v4 * 3, v5 - v4
end

local function curveV(times, list, p: number, p2: number)
	local v4 = #list
	local item = list[p - 1]
	local item2 = list[p]
	local v5 = times[p] - times[p - 1]
	local v6 = not (p > 2) and Vector3.new(0, 0, 0) or (item2 - list[p - 2]) / (times[p] - times[p - 2]) * v5
	local v7 = not (p < v4) and Vector3.new(0, 0, 0) or (list[p + 1] - item) / (times[p + 1] - times[p - 1]) * v5
	local v8, v9, v10, v11 = weights(p2) -- inferred equivalent call
	return item * v8 + v6 * v9 + item2 * v10 + v7 * v11
end

local function curveQ(times, list, p: number, p2: number)
	local v4 = #list
	local item = list[p - 1]
	local v5 = near(list[p], item)
	local v6 = times[p] - times[p - 1]
	local v7

	if p > 2 then
		v7 = near(list[p - 2], item)
	end

	local v8

	if p < v4 then
		v8 = near(list[p + 1], v5)
	end

	local v9, v10, v11, v12 = weights(p2) -- inferred equivalent call
	local v13 = table.create(4, 0)

	for i = 1, 4 do
		local v14 = not v7 and 0 or (v5[i] - v7[i]) / (times[p] - times[p - 2]) * v6
		local v15 = not v8 and 0 or (v8[i] - item[i]) / (times[p + 1] - times[p - 1]) * v6
		v13[i] = v9 * item[i] + v10 * v14 + v11 * v5[i] + v12 * v15
	end

	local v14 = math.sqrt(v13[1] * v13[1] + v13[2] * v13[2] + v13[3] * v13[3] + v13[4] * v13[4])
	local v15 = v14 < 1e-6 and 1 or v14

	return CFrame.new(0, 0, 0, v13[1] / v15, v13[2] / v15, v13[3] / v15, v13[4] / v15)
end

function SkillMoves.sample(data, p: number)
	local v4, v5 = segment(data.times, p)
	local result = {}

	for k, v6 in data.q do
		result[k] = curveQ(data.times, v6, v4, v5)
	end

	return curveV(data.times, data.p, v4, v5), curveQ(data.times, data.pelvis, v4, v5), result
end

function SkillMoves.pose(object, p, p2: number, cframe: CFrame)
	local sample, v4, v5 = SkillMoves.sample(p, p2)
	return {
		pelvis = object:pelvisFrom(cframe * sample, cframe.Rotation * v4),
		q = v5
	}
end

local function spline(list, rootHz: number, p: number)
	local count2 = #list
	local v4 = math.clamp(p * rootHz, 0, count2 - 1)
	local v5 = math.min(math.floor(v4), count2 - 2)
	local v6 = v4 - v5

	local item = list[v5 + 1]
	local item2 = list[v5 + 2]
	local v7

	if v5 > 0 then
		v7 = list[v5]
	else
		v7 = item + (item - item2)
	end

	local v8

	if v5 + 3 <= count2 then
		v8 = list[v5 + 3]
	else
		v8 = item2 + (item2 - item)
	end

	local v9 = (item2 - v7) * 0.5
	local v10 = (v8 - item) * 0.5
	local v11 = v6 * v6
	local v12 = v6 * v6 * v6
	return
		item * (v12 * 2 - v11 * 3 + 1) + v9 * (v12 - v11 * 2 + v6) + item2 * (v12 * -2 + v11 * 3) + v10 * (v12 - v11),
		(item * (v11 * 6 - v6 * 6) + v9 * (v11 * 3 - v6 * 4 + 1) + item2 * (v11 * -6 + v6 * 6) + v10 * (v11 * 3 - v6 * 2)) * rootHz
end

function SkillMoves.chainAt(data)
	local right = data.right

	if data.chainAt then
		return (math.min(data.chainAt, data.duration))
	end

	if SkillMoves.FREE[data.name] or right.release or #right.touches == 0 then
		return data.duration
	end

	local maxT1 = 0

	for _, touch in right.touches do
		maxT1 = math.max(maxT1, touch.t1 or touch.t)
	end

	return (math.min(maxT1 + SkillMoves.CHAIN_AFTER, data.duration))
end

function SkillMoves.rootAt(p, p2, p3: number)
	local v4, v5 = spline(p2.root, p.rootHz, p3)
	local v6 = spline(p2.phase, p.rootHz, p3)
	return Vector3.new(v4.X, 0, v4.Z), v4.Y, Vector3.new(v5.X, 0, v5.Z), v6 % 1
end

function SkillMoves.anchorOf(position: Vector3, p: number)
	return CFrame.new(position) * CFrame.Angles(0, p, 0)
end

function SkillMoves.yawOf(cframe: CFrame)
	local lookVector = cframe.LookVector
	return (math.atan2(-lookVector.X, -lookVector.Z))
end

function SkillMoves.shiftAt(p, p2: number, p3: number)
	local v4 = math.clamp(p2 / p3, 0, 1)
	local v5 = v4 * v4 * (3 - v4 * 2)
	return p.shift * v5 + p.drift * (math.max(p2, 0) * (1 - v5))
end

function SkillMoves.encode(data)
	local position = data.anchor.Position
	return string.format(
		"%s;%d;%.3f;%.3f;%.3f;%.3f;%.4f;%.3f;%.3f;%.3f;%.3f",
		data.name,
		data.mirror and 1 or 0,
		data.t0,
		position.X,
		position.Y,
		position.Z,
		SkillMoves.yawOf(data.anchor),
		data.shift.X,
		data.shift.Z,
		data.drift.X,
		data.drift.Z
	)
end

function SkillMoves.decode(value)
	if type(value) ~= "string" or #value > 200 then
		return nil
	end

	local v4 = string.split(value, ";")

	if #v4 ~= 11 or not set[v4[1]] then
		return nil
	end

	local v5 = {}

	for i = 2, 11 do
		local v6 = tonumber(v4[i])

		if v6 == nil or v6 ~= v6 or v6 == 1e999 or v6 == -1e999 then
			return nil
		end

		v5[i] = v6
	end

	return {
		name = v4[1],
		mirror = v5[2] == 1,
		t0 = v5[3],
		anchor = SkillMoves.anchorOf(Vector3.new(v5[4], v5[5], v5[6]), v5[7]),
		shift = Vector3.new(v5[8], 0, v5[9]),
		drift = Vector3.new(v5[10], 0, v5[11])
	}
end

return SkillMoves