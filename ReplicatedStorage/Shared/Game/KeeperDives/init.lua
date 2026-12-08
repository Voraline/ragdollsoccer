local CollectionService = game:GetService("CollectionService")

local KeeperDives = {}

KeeperDives.KINDS = { "Low", "Mid", "High", "Smother", "Block" }

local v = {
	Low = "LowDive",
	Mid = "MidDive",
	High = "HighDive",
	Smother = "Smother",
	Block = "LowBlock"
}

local v2 = { Smother = true, Block = true }

KeeperDives.ANIMATED = { Smother = true }
KeeperDives.ATTRIBUTE = "KeeperMove"

KeeperDives.Tuning = {
	BlendIn = 0.1,
	JumpBlend = 0.25,
	Strength = 10,
	Force = 30,
	Torque = 30,
	Responsiveness = 200,
	CarryMax = 24,
	FallStrength = 2.4,
	LandStrength = 0.14,
	HoldStrength = 1.5,
	LooseTime = 0.3,
	ArmHold = 0.35,
	SettleSpeed = 4,
	SettleTime = 0.08,
	MinDown = 0.3,
	MaxDown = 1,
	GetUpRate = 1.4,
	GetUpEarly = 0.7,
	HandBack = { Low = 0.9, Smother = 0.9 },
	DriveRise = 0.7,
	HandBackBlend = 0.25,
	HandBackPace = 1,
	Retime = {
		Smother = { cut = 0.2, toGround = 0.2, slide = 2.5 }
	},
	Quick = {
		Mid = { pace = 1.15, reach = 1.2, carry = 0.87 },
		High = { pace = 1.15, reach = 1.2, carry = 0.87 }
	},
	RiseQuick = {
		Low = { from = 0.65, pace = 1.5 },
		Smother = { from = 0.85, pace = 1.5 }
	},
	KeyedArms = {
		Low = { from = 0.62, smooth = 0.04 }
	},
	ArmsBlend = 0.25,
	Despin = { span = 0.3, winding = 100 },
	HighAbove = 22,
	JumpAbove = 62,
	LowBelow = 22,
	SmotherBelow = 62,
	CatchWindow = {
		Smother = { 0.12, 1.05 },
		Block = { 0.08, 0.95 },
		Low = { 0.2, 1.45 }
	},
	KnockLoose = { Smother = true, Block = true },
	CatchRadius = 0.45,
	BumpRadius = 0.3,
	CatchSpeed = 5,
	KnockShare = 0.4,
	KnockMax = 12,
	KnockLift = 3
}

local v3 = {}

local getUp = nil
local function getUpTuning() -- 1 equivalent call inferred from this helper
	if not getUp then
		local mannequinAnimation = script.Parent:WaitForChild("MannequinAnimation")
		local Tuning = require((mannequinAnimation:WaitForChild("Tuning")))
		getUp = Tuning.GetUp
	end

	return getUp
end

local function yawOf(anchor: CFrame) -- 1 equivalent call inferred from this helper
	local lookVector = anchor.LookVector
	return (math.atan2(-lookVector.X, -lookVector.Z))
end

local v4 = {}
local count = 0

for i = 35, 126 do
	if not (i ~= 92 and i ~= 93) then
		continue
	end

	v4[i] = count
	count += 1
end

local function unpackKeys(module)
	local v5 = string.gsub(module.keys, "%s", "")
	local v6 = 1
	local function letter() -- 5 equivalent calls inferred from this helper
		local v7 = v4[string.byte(v5, v6)]
		v6 += 1
		return v7
	end

	local function residual()
		local v7 = letter() -- inferred equivalent call

		if v7 <= 80 then
			return v7 - 40
		end

		if v7 <= 88 then
			local v8 = (v7 - 81) * 90 + letter() -- inferred equivalent call

			if v8 < 360 then
				return -(v8 + 41)
			end

			return v8 - 360 + 41
		else
			local v8 = letter() -- inferred equivalent call
			local v9 = letter() -- inferred equivalent call
			return (v8 * 90 + v9) * 90 + letter() - 364500 -- inferred equivalent call
		end
	end

	local v7 = (#module.joints + 1) * 3 + 4
	local v8 = table.create(module.count)

	for i = 1, module.count do
		local v9 = table.create(v7, 0)
		local v10 = v8[i - 1]
		local v11 = v8[i - 2]

		for j = 1, v7 do
			local v12 = 0

			if v10 and not v11 then
				v12 = v10[j]
			elseif v10 and v11 then
				local v13 = v10[j]
				local v14 = v11[j]

				if j == 1 then
					v12 = v13 + (v13 - v14)
				else
					v12 = v13 + math.floor((v13 - v14) * (v9[1] - v10[1]) / (v10[1] - v11[1]) + 0.5)
				end
			end

			v9[j] = v12 + residual()
		end

		v8[i] = v9
	end

	local function rot(p, p2: number)
		local v9 = p[p2] / 500
		local v10 = p[p2 + 1] / 500
		local v11 = p[p2 + 2] / 500
		local v12 = math.sqrt(v9 * v9 + v10 * v10 + v11 * v11)

		if v12 < 1e-9 then
			return { 0, 0, 0, 1 }
		end

		local v13 = math.sin(v12 / 2) / v12
		return {
			v9 * v13,
			v10 * v13,
			v11 * v13,
			(math.cos(v12 / 2))
		}
	end

	local result = table.create(module.count)

	for k, v9 in v8 do
		local v10 = {
			t = v9[1] / 60,
			p = Vector3.new(v9[2], v9[3], v9[4]) / 200,
			pelvis = rot(v9, 5),
			q = {}
		}

		for k2, joint in module.joints do
			v10.q[joint] = rot(v9, 5 + 3 * k2)
		end

		result[k] = v10
	end

	return result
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
	local v5 = {}

	for k, v6 in data.q do
		local v7 = table.create(#v6)

		for k2, v8 in v6 do
			v7[k2] = mirrorQ(v8) -- inferred equivalent call
		end

		k = otherSide(k) -- inferred equivalent call
		v5[k] = v7
	end

	local vector3s = {}
	local pelvis = {}

	for k, v6 in data.p do
		vector3s[k] = Vector3.new(-v6.X, v6.Y, v6.Z)
		pelvis[k] = mirrorQ(data.pelvis[k]) -- inferred equivalent call
	end

	return { times = data.times, p = vector3s, pelvis = pelvis, q = v5 }
end

local v5 = { "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist" }
local function smoothArms(p: string, ts, clones)
	local keyedArm = KeeperDives.Tuning.KeyedArms[p]
	local smooth = keyedArm and keyedArm.smooth

	if not (keyedArm and smooth and smooth > 0) then
		return
	end

	local from = keyedArm.from or 0
	local count2 = #ts

	for _, v6 in v5 do
		local v7 = clones[v6]

		if not v7 then
			continue
		end

		local clone = table.clone(v7)

		for i = 1, count2 do
			local item = ts[i]

			local v8 = math.clamp((item - (from - 3 * smooth)) / (3 * smooth), 0, 1)

			if v8 <= 0 then
				continue
			end

			local v9 = v7[i]
			local total = 0
			local total2 = 0
			local total3 = 0
			local total4 = 0
			local total5 = 0

			for j = 1, count2 do
				local v10 = ts[j] - item

				if not (math.abs(v10) <= 3 * smooth) then
					continue
				end

				local v11 = v7[j]
				local v12 = math.exp(-v10 * v10 / (2 * smooth * smooth))
				local v13

				if v11[1] * v9[1] + v11[2] * v9[2] + v11[3] * v9[3] + v11[4] * v9[4] < 0 then
					v13 = -v12
				else
					v13 = v12
				end

				total += v11[1] * v13
				total2 += v11[2] * v13
				total3 += v11[3] * v13
				total4 += v11[4] * v13
				total5 += v12
			end

			local v10 = v9[1] + (total / total5 - v9[1]) * v8
			local v11 = v9[2] + (total2 / total5 - v9[2]) * v8
			local v12 = v9[3] + (total3 / total5 - v9[3]) * v8
			local v13 = v9[4] + (total4 / total5 - v9[4]) * v8
			local v14 = math.sqrt(v10 * v10 + v11 * v11 + v12 * v12 + v13 * v13)
			clone[i] = v14 > 1e-6 and {
				v10 / v14,
				v11 / v14,
				v12 / v14,
				v13 / v14
			} or v9
		end

		clones[v6] = clone
	end
end

local function retime(p: string, module, ts, list)
	local v6 = KeeperDives.Tuning.Retime[p]

	if not v6 then
		return nil
	end

	local touch = module.touch
	local v7 = math.clamp(v6.cut or 0, 0, touch - 0.05)
	local v8 = touch - v7
	local v9 = math.clamp(v6.toGround or v8, v8 * 0.55, v8)
	local v10 = (v8 - v9) / (v8 * v8)
	local v11 = 1 - v10 * 2 * v8
	local function map(item: number) -- 1 equivalent call inferred from this helper
		if touch <= item then
			return v9 + (item - touch)
		end

		local v12 = item - v7

		if v12 <= 0 then
			return v11 * v12
		end

		return v11 * v12 + v10 * v12 * v12
	end

	local v12 = list[1]

	for i = 2, #ts do
		if touch <= ts[i] then
			local v13 = (touch - ts[i - 1]) / math.max(ts[i] - ts[i - 1], 1e-6)
			v12 = list[i - 1]:Lerp(list[i], (math.clamp(v13, 0, 1)))
			break
		end
	end

	local v13 = (v6.slide or 1) - 1

	for k, item in ts do
		if touch < item and v13 ~= 0 then
			local v14 = list[k] - v12
			list[k] += Vector3.new(v14.X, 0, v14.Z) * v13
		end

		ts[k] = map(item) -- inferred equivalent call
	end

	return map
end

local function quicken(p: string, module, ts, list, callback)
	local tuning = KeeperDives.Tuning
	local v6 = tuning.Quick[p]
	local v7 = tuning.RiseQuick[p]
	local function at(p2: number) -- 3 equivalent calls inferred from this helper
		if callback then
			return (callback(p2))
		end

		return p2
	end

	if v6 then
		local reach = v6.reach or 1

		if reach ~= 1 then
			local function xAt(p2: number)
				for i = 2, #ts do
					if p2 <= ts[i] then
						local v8 = (p2 - ts[i - 1]) / math.max(ts[i] - ts[i - 1], 1e-6)
						return list[i - 1].X + (list[i].X - list[i - 1].X) * math.clamp(v8, 0, 1)
					end
				end

				return list[#list].X
			end

			local v8 = at(module.takeoff) -- inferred equivalent call
			local v9 = math.max(at(module.ragAt or module.touch), v8 + 0.001) -- inferred equivalent call
			local v10 = (reach - 1) * (xAt(v9) - xAt(v8))

			for k, item in ts do
				if not (v8 < item) then
					continue
				end

				local v11 = math.clamp((item - v8) / (v9 - v8), 0, 1)
				list[k] += Vector3.new(v10 * v11 * v11 * (3 - v11 * 2), 0, 0)
			end
		end

		local v8 = math.max(v6.pace or 1, 0.1)

		for k, item in ts do
			ts[k] = item / v8
		end

		return function(p2: number)
			return p2 / v8
		end
	else
		if not v7 then
			return nil
		end

		local v8 = at(v7.from or 0) -- inferred equivalent call
		local v9 = math.max(v7.pace or 1, 0.1)

		for k, item in ts do
			if v8 < item then
				ts[k] = v8 + (item - v8) / v9
			end
		end

		return function(p2: number)
			if v8 < p2 then
				return v8 + (p2 - v8) / v9
			end

			return p2
		end
	end
end

local function qmul(list, list2)
	local item = list[1]
	local item2 = list[2]
	local item3 = list[3]
	local item4 = list[4]
	local item5 = list2[1]
	local item6 = list2[2]
	local item7 = list2[3]
	local item8 = list2[4]
	return {
		item4 * item5 + item * item8 + item2 * item7 - item3 * item6,
		item4 * item6 - item * item7 + item2 * item8 + item3 * item5,
		item4 * item7 + item * item6 - item2 * item5 + item3 * item8,
		item4 * item8 - item * item5 - item2 * item6 - item3 * item7
	}
end

local function qdot(list, list2) -- 3 equivalent calls inferred from this helper
	return list[1] * list2[1] + list[2] * list2[2] + list[3] * list2[3] + list[4] * list2[4]
end

local function turnQ(list, p)
	local v6 = qmul({
		-list[1],
		-list[2],
		-list[3],
		list[4]
	}, p)
	local v7 = v6[4] < 0 and -1 or 1
	local v8 = math.sqrt(v6[1] * v6[1] + v6[2] * v6[2] + v6[3] * v6[3])

	if v8 < 1e-9 then
		return Vector3.new(0, 0, 0)
	end

	return Vector3.new(v6[1], v6[2], v6[3]) * (v7 * 2 * math.atan2(v8, (math.abs(v6[4]))) / v8)
end

local function acrossQ(list, list2) -- 2 equivalent calls inferred from this helper
	return math.acos((math.min(math.abs(qdot(list, list2)), 1))) * 2 -- inferred equivalent call
end

local function slerpQ(list, list2, p: number)
	local v6 = qdot(list, list2) -- inferred equivalent call
	local v7 = v6 < 0 and -1 or 1
	local v8 = v6 * v7
	local v9 = 1 - p

	if v8 < 0.9995 then
		local v10 = math.acos(v8)
		local v11 = math.sin(v10)
		v9 = math.sin((1 - p) * v10) / v11
		p = math.sin(p * v10) / v11
	end

	local v10 = p * v7
	local v11 = {
		list[1] * v9 + list2[1] * v10,
		list[2] * v9 + list2[2] * v10,
		list[3] * v9 + list2[3] * v10,
		list[4] * v9 + list2[4] * v10
	}
	local v12 = math.sqrt(qdot(v11, v11)) -- inferred equivalent call
	return {
		v11[1] / v12,
		v11[2] / v12,
		v11[3] / v12,
		v11[4] / v12
	}
end

local function despin(ts, list)
	local despin2 = KeeperDives.Tuning.Despin

	if not despin2 then
		return
	end

	local count2 = #list

	for _ = 1, 8 do
		local v6 = table.create(count2, Vector3.new(0, 0, 0))

		for i = 2, count2 do
			v6[i] = turnQ(list[i - 1], list[i])
		end

		local function excess(p: number, p2: number) -- 2 equivalent calls inferred from this helper
			local total = Vector3.new(0, 0, 0)

			for i = p + 1, p2 do
				total += v6[i]
			end

			return total.Magnitude - acrossQ(list[p], list[p2]) -- inferred equivalent call
		end

		local v7 = math.rad(despin2.winding)
		local v8 = nil
		local v9 = nil

		for i = 1, count2 - 2 do
			local total = Vector3.new(0, 0, 0)

			for j = i + 1, count2 do
				if ts[j] - ts[i] > despin2.span then
					break
				end

				total += v6[j]
				local v10 = total.Magnitude - acrossQ(list[i], list[j]) -- inferred equivalent call

				if not (v7 < v10) then
					continue
				end

				v9 = j
				v8 = i
				v7 = v10
			end
		end

		if not (v8 and v9) then
			break
		end

		while v8 + 2 <= v9 do
			local v10 = excess(v8 + 1, v9) -- inferred equivalent call

			if v7 * 0.9 <= v10 then
				v8 += 1
			else
				break
			end
		end

		while v8 <= v9 - 2 do
			local v10 = excess(v8, v9 - 1) -- inferred equivalent call

			if v7 * 0.9 <= v10 then
				v9 -= 1
			else
				break
			end
		end

		local item = list[v8]
		local item2 = list[v9]

		for i = v8 + 1, v9 - 1 do
			list[i] = slerpQ(item, item2, (ts[i] - ts[v8]) / (ts[v9] - ts[v8]))
		end
	end
end

function KeeperDives.track(kind: string)
	local v6 = v3[kind]

	if v6 then
		return v6
	end

	local name = v[kind]
	local tracks = script:FindFirstChild("Tracks") or script:WaitForChild("Tracks", 5)
	local moduleScript = name and tracks and tracks:FindFirstChild(name)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local module = require(moduleScript)
	local ts = {}
	local v7 = {}
	local pelvises = {}
	local v8 = {}

	for k, v9 in unpackKeys(module) do
		ts[k] = v9.t
		v7[k] = v9.p
		pelvises[k] = v9.pelvis

		for k2, v10 in v9.q do
			v8[k2] = v8[k2] or {}
			v8[k2][k] = v10
		end
	end

	for _, v9 in v8 do
		despin(ts, v9)
	end

	smoothArms(kind, ts, v8)
	local v9 = retime(kind, module, ts, v7)
	local v10 = quicken(kind, module, ts, v7, v9)
	local function at(p: number)
		if v9 then
			p = v9(p)
		end

		if v10 then
			return (v10(p))
		end

		return p
	end

	local tuning = KeeperDives.Tuning
	local v11 = tuning.CatchWindow[kind]
	local keyedArm = tuning.KeyedArms[kind]
	local right = { times = ts, p = v7, pelvis = pelvises, q = v8 }

	local duration = module.duration

	if v9 then
		duration = v9(duration)
	end

	if v10 then
		duration = v10(duration)
	end

	local takeoff = module.takeoff

	if v9 then
		takeoff = v9(takeoff)
	end

	if v10 then
		takeoff = v10(takeoff)
	end

	local touch = module.touch

	if v9 then
		touch = v9(touch)
	end

	if v10 then
		touch = v10(touch)
	end

	local ragAt

	if module.ragAt then
		ragAt = module.ragAt

		if v9 then
			ragAt = v9(ragAt)
		end

		if v10 then
			ragAt = v10(ragAt)
		end
	end

	local v12 = {
		name = name,
		kind = kind,
		duration = duration,
		takeoff = takeoff,
		touch = touch,
		ragAt = ragAt,
		window = 0,
		armsFrom = 0,
		right = 0,
		left = 0
	}
	local window

	if v11 then
		window = { nil, nil }
		local v13 = v11[1]

		if v9 then
			v13 = v9(v13)
		end

		if v10 then
			v13 = v10(v13)
		end

		local v14 = math.max(v13, 0)
		local v15 = v11[2]

		if v9 then
			v15 = v9(v15)
		end

		if v10 then
			v15 = v10(v15)
		end

		window[1], window[2] = v14, v15
	end

	v12.window = window
	local from

	if keyedArm and keyedArm.from then
		from = keyedArm.from

		if v9 then
			from = v9(from)
		end

		if v10 then
			from = v10(from)
		end
	end

	v12.armsFrom = from
	v12.right = right
	v12.left = mirrorSide(right)

	v3[kind] = v12
	return v12
end

local function segment(times, p: number)
	local v6 = #times

	if p <= times[1] then
		return 2, 0
	end

	if times[v6] <= p then
		return v6, 1
	end

	local v7 = 1

	while v6 - v7 > 1 do
		local v8 = (v7 + v6) // 2

		if times[v8] < p then
			v7 = v8
		else
			v6 = v8
		end
	end

	return v6, (p - times[v6 - 1]) / (times[v6] - times[v6 - 1])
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
	local v6 = p * p
	local v7 = p * p * p
	return v7 * 2 - v6 * 3 + 1, v7 - v6 * 2 + p, v7 * -2 + v6 * 3, v7 - v6
end

local function curveV(times, list, p: number, p2: number)
	local v6 = #list
	local item = list[p - 1]
	local item2 = list[p]
	local v7 = times[p] - times[p - 1]
	local v8 = not (p > 2) and Vector3.new(0, 0, 0) or (item2 - list[p - 2]) / (times[p] - times[p - 2]) * v7
	local v9 = not (p < v6) and Vector3.new(0, 0, 0) or (list[p + 1] - item) / (times[p + 1] - times[p - 1]) * v7
	local v10, v11, v12, v13 = weights(p2) -- inferred equivalent call
	return item * v10 + v8 * v11 + item2 * v12 + v9 * v13
end

local function curveQ(times, list, p: number, p2: number)
	local v6 = #list
	local item = list[p - 1]
	local v7 = near(list[p], item)
	local v8 = times[p] - times[p - 1]
	local v9

	if p > 2 then
		v9 = near(list[p - 2], item)
	end

	local v10

	if p < v6 then
		v10 = near(list[p + 1], v7)
	end

	local v11, v12, v13, v14 = weights(p2) -- inferred equivalent call
	local v15 = table.create(4, 0)

	for i = 1, 4 do
		local v16 = not v9 and 0 or (v7[i] - v9[i]) / (times[p] - times[p - 2]) * v8
		local v17 = not v10 and 0 or (v10[i] - item[i]) / (times[p + 1] - times[p - 1]) * v8
		v15[i] = v11 * item[i] + v12 * v16 + v13 * v7[i] + v14 * v17
	end

	local v16 = math.sqrt(v15[1] * v15[1] + v15[2] * v15[2] + v15[3] * v15[3] + v15[4] * v15[4])
	local v17 = v16 < 1e-6 and 1 or v16

	return CFrame.new(0, 0, 0, v15[1] / v17, v15[2] / v17, v15[3] / v17, v15[4] / v17)
end

function KeeperDives.sample(data, p: number)
	local v6, v7 = segment(data.times, p)
	local result = {}

	for k, v8 in data.q do
		result[k] = curveQ(data.times, v8, v6, v7)
	end

	return curveV(data.times, data.p, v6, v7), curveQ(data.times, data.pelvis, v6, v7), result
end

function KeeperDives.pose(object, p, p2: number, cframe: CFrame)
	local sample, v6, v7 = KeeperDives.sample(p, p2)
	return {
		pelvis = object:pelvisFrom(cframe * sample, cframe.Rotation * v6),
		q = v7
	}
end

function KeeperDives.hips(p, p2: number)
	local v6, v7 = segment(p.times, p2)
	return curveV(p.times, p.p, v6, v7)
end

local function getUpTimes(state)
	local tuning = KeeperDives.Tuning
	local v6 = tuning.HandBack[state.kind]

	if not v6 then
		return nil, nil
	end

	if state.handBack ~= nil then
		return state.handBack, state.driveAt
	end

	local right = state.right

	local v7 = math.floor(state.duration / (1 / 120))
	local v8 = table.create(v7 + 1, 0)
	local v9 = 1e999
	local v10 = 0

	for i = 0, v7 do
		local y = KeeperDives.hips(right, i * (1 / 120)).Y
		v8[i + 1] = y

		if not (y < v9) then
			continue
		end

		v10 = i
		v9 = y
	end

	local v11 = v8[v7 + 1]
	local function upTo(p: number)
		for i = v10, v7 do
			local v12 = v8[i + 1]

			if v9 + (v11 - v9) * p <= v12 then
				return i * (1 / 120)
			end
		end

		return state.duration
	end

	state.handBack = upTo(v6)
	state.driveAt = upTo(tuning.DriveRise)

	return state.handBack, state.driveAt
end

local function carryShift(data, value: number) -- 2 equivalent calls inferred from this helper
	local carryTime = data.carryTime
	local v6 = math.clamp(value, 0, carryTime)
	return data.carry * (v6 - v6 * v6 / (2 * carryTime))
end

function KeeperDives.newMove(kind: string, tr, mirror: boolean, t0: number, anchor: CFrame, carry: Vector3)
	local upTimes, driveAt = getUpTimes(tr)

	local side = if mirror then tr.left else tr.right
	return {
		kind = kind,
		tr = tr,
		mirror = mirror,
		side = side,
		t0 = t0,
		anchor = anchor,
		yaw = yawOf(anchor), -- inferred equivalent call
		carry = carry,
		carryTime = math.max(tr.takeoff, 0.15),
		handAt = upTimes or tr.duration,
		driveAt = driveAt,
		t = 0,
		ended = false,
		own = false,
		rootOff = Vector3.new(0, 0, 0)
	}
end

function KeeperDives.encode(data)
	local position = data.anchor.Position
	return string.format(
		"%s;%d;%.3f;%.2f;%.2f;%.2f;%.4f;%.2f;%.2f",
		data.kind,
		data.mirror and 1 or 0,
		data.t0,
		position.X,
		position.Y,
		position.Z,
		data.yaw,
		data.carry.X,
		data.carry.Z
	)
end

function KeeperDives.decode(value)
	if type(value) ~= "string" or #value > 200 then
		return nil
	end

	local v6 = string.split(value, ";")

	if #v6 ~= 9 or not KeeperDives.ANIMATED[v6[1]] then
		return nil
	end

	local v7 = {}

	for i = 2, 9 do
		local v8 = tonumber(v6[i])

		if v8 == nil or v8 ~= v8 or v8 == 1e999 or v8 == -1e999 then
			return nil
		end

		v7[i] = v8
	end

	local track = KeeperDives.track(v6[1])

	if not track then
		return nil
	end

	local v8 = CFrame.new(v7[4], v7[5], v7[6]) * CFrame.Angles(0, v7[7], 0)
	return KeeperDives.newMove(v6[1], track, v7[2] == 1, v7[3], v8, (Vector3.new(v7[8], 0, v7[9])))
end

function KeeperDives.movePose(p, data, value: number)
	local pose = KeeperDives.pose(p, data.side, math.clamp(value, 0, data.tr.duration), data.anchor)
	pose.pelvis += carryShift(data, value) -- inferred equivalent call
	return pose
end

function KeeperDives.fromStick(vector2: Vector2)
	local tuning = KeeperDives.Tuning

	if vector2.Magnitude < 0.001 then
		return nil, true
	end

	local v6 = math.deg((math.atan2(vector2.Y, (math.abs(vector2.X)))))
	local selected = vector2.X >= 0

	if tuning.JumpAbove < v6 then
		return "Jump", selected
	end

	if tuning.HighAbove < v6 then
		return "High", selected
	end

	if -tuning.LowBelow <= v6 then
		return "Mid", selected
	end

	if -tuning.SmotherBelow <= v6 then
		return "Low", selected
	end

	return "Smother", selected
end

local function flat(vector3: Vector3) -- 16 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function smoothstep(value: number) -- 6 equivalent calls inferred from this helper
	local v6 = math.clamp(value, 0, 1)
	return v6 * v6 * (3 - v6 * 2)
end

local function lerp(p: number, p2: number, p3: number) -- 3 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

function KeeperDives.release(p)
	local kdive = p.kdive

	if not kdive then
		return
	end

	local assist = p.assist
	assist.position.Responsiveness = kdive.was.position
	assist.orientation.Responsiveness = kdive.was.orientation

	if not kdive.landing then
		assist.position.MaxForce = 0
		assist.position.Enabled = false
		assist.orientation.MaxTorque = 0
		assist.orientation.Enabled = false
	end

	kdive.released = true
end

local v6 = { "LeftThigh", "LeftShin", "LeftFoot", "RightThigh", "RightShin", "RightFoot" }
local set = {}
local v7 = { "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist" }
local v8 = {
	"Waist",
	"Neck",
	"LeftHip",
	"LeftKnee",
	"LeftAnkle",
	"RightHip",
	"RightKnee",
	"RightAnkle"
}
local v9 = {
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

for _, v10 in v6 do
	set[v10] = true
end

local v10 = {
	"Pelvis",
	"Chest",
	"LeftUpperArm",
	"LeftForearm",
	"LeftHand",
	"RightUpperArm",
	"RightForearm",
	"RightHand",
	"LeftThigh",
	"LeftShin",
	"LeftFoot",
	"RightThigh",
	"RightShin",
	"RightFoot"
}

local function catchSetup(model)
	local team = model:GetAttribute("Team")
	local parts = {}
	local colliders = {}

	for _, model2 in CollectionService:GetTagged("MannequinCharacter") do
		if not (model2 ~= model and model2:IsA("Model") and model2:GetAttribute("BodyState") == "Animated" and (team == nil or model2:GetAttribute("Team") ~= team)) then
			continue
		end

		for _, childName in v6 do
			local part = model2:FindFirstChild(childName)

			if part and part:IsA("BasePart") then
				table.insert(parts, part)
			end
		end

		local collider = model2:FindFirstChild("Collider")

		if collider and collider:IsA("BasePart") then
			table.insert(colliders, collider)
		end
	end

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.FilterDescendantsInstances = parts
	overlapParams.CollisionGroup = "Ball"
	local overlapParams2 = OverlapParams.new()
	overlapParams2.FilterType = Enum.RaycastFilterType.Include
	overlapParams2.FilterDescendantsInstances = colliders
	overlapParams2.CollisionGroup = "MannequinRagdoll"
	return {
		legs = overlapParams,
		bodies = overlapParams2,
		last = {},
		taken = {},
		any = #parts + #colliders > 0
	}
end

local function setCollider(p, canCollide: boolean) -- 3 equivalent calls inferred from this helper
	local collider = p.model:FindFirstChild("Collider")

	if collider and collider:IsA("BasePart") then
		collider.CanCollide = canCollide
	end
end

local function rootAt(data, value: number)
	local v11 = data.anchor * KeeperDives.hips(data.side, (math.clamp(value, 0, data.tr.duration))) + carryShift(data, value) -- inferred equivalent call
	return Vector3.new(v11.X, 0, v11.Z) + data.rootOff * (1 - smoothstep(value / KeeperDives.Tuning.BlendIn)) -- inferred equivalent call
end

local function carryRoot(state, move, t: number)
	local root = state.root
	local v11 = rootAt(move, t)
	local movingDirection = (rootAt(move, t + 1 / 60) - v11) * 60
	root.CFrame = CFrame.new(v11.X, root.Position.Y, v11.Z) * move.anchor.Rotation
	root.AssemblyLinearVelocity = Vector3.new(movingDirection.X, root.AssemblyLinearVelocity.Y, movingDirection.Z)
	root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	local cm = state.cm
	local groundController = cm and cm:FindFirstChild("GroundController")

	if cm and groundController and groundController:IsA("ControllerBase") then
		local magnitude = movingDirection.Magnitude

		if magnitude > 1 then
			movingDirection /= magnitude
		end

		cm.MovingDirection = movingDirection
		cm.BaseMoveSpeed = math.max(magnitude, 1)
		cm.FacingDirection = move.anchor.LookVector

		cm.ActiveController = nil
		cm.ActiveController = groundController
	end
end

local function beginMove(object, kind: string, track, side, cframe: CFrame, yaw: number, vector3: Vector3): boolean
	local tuning = KeeperDives.Tuning
	local v11 = vector3 - flat(cframe:VectorToWorldSpace((KeeperDives.hips(side, 1 / 60) - KeeperDives.hips(side, 0)) / (1 / 60))) -- inferred equivalent call

	if v11.Magnitude > tuning.CarryMax then
		v11 = v11.Unit * tuning.CarryMax
	end

	local move = KeeperDives.newMove(kind, track, side == track.left, workspace:GetServerTimeNow(), cframe, v11)
	move.own = true
	move.rootOff = flat(object.root.Position) - rootAt(move, 0) -- inferred equivalent call
	local assist = object.assist
	local kdive = {
		kind = kind,
		track = track,
		side = side,
		anchor = cframe,
		startAt = 0,
		blend = tuning.BlendIn,
		animated = true,
		move = move,
		was = {
			position = assist.position.Responsiveness,
			orientation = assist.orientation.Responsiveness
		},
		landing = nil,
		released = false,
		catch = 0
	}
	local catch

	if tuning.CatchWindow[kind] then
		catch = catchSetup(object.model)
	end

	kdive.catch = catch
	object.kdive = kdive

	object.t = 0
	object.still = 0
	object.physicalAt = os.clock()
	object.yaw = yaw
	object.landed = nil
	object.aim = nil
	object.driveOff = nil
	setCollider(object, false) -- inferred equivalent call
	object.model:SetAttribute("BodyState", "Diving")
	return true
end

function KeeperDives:begin(kind: string, vector3: Vector3, vector3_2: Vector3?)
	local v11 = flat(vector3) -- inferred equivalent call
	local v12 = v2[kind] == true

	if v11.Magnitude < 0.001 and not v12 then
		return false
	end

	local v13 = self.active

	if v13 then
		if self.mode == "Block" then
			v13 = not self.landed
		else
			v13 = false
		end
	end

	if self.active and (not v13 or kind ~= "High") then
		return false
	end

	local track = KeeperDives.track(kind)

	if not track then
		return false
	end

	local tuning = KeeperDives.Tuning
	local sk = self.sk
	local part = self.parts[sk.pelvisName]
	local v14 = flat(self.root.CFrame.LookVector) -- inferred equivalent call
	local v15 = not vector3_2 and Vector3.new(0, 0, 0) or flat(vector3_2) -- inferred equivalent call

	if v15.Magnitude < 0.001 then
		v15 = v14
	end

	local yaw = not (v15.Magnitude > 0.001) and 0 or math.atan2(-v15.X, -v15.Z)
	local cframe = CFrame.Angles(0, yaw, 0)
	local v16 = not (v11.Magnitude > 0.001) and 0 or v11.Unit:Dot(cframe.RightVector)
	local side = if v16 < 0 then track.left else track.right

	if kind == "Smother" then
		side = if v16 < -0.1 then track.left else track.right
	elseif kind == "Block" then
		side = if v16 > 0.1 then track.left else track.right
	end

	local startAt = not v13 and 0 or track.takeoff

	local position = part.Position
	local groundY = self:_groundY(position)
	local sample = KeeperDives.sample(side, startAt)
	local v17 = Vector3.new(position.X, groundY, position.Z) - cframe:VectorToWorldSpace((Vector3.new(sample.X, 0, sample.Z)))
	local anchor = CFrame.new(v17) * cframe
	local cframe2 = part.CFrame
	local q = sk:read().q
	local carry

	if v13 then
		carry = Vector3.new(0, 0, 0)
	else
		carry = flat(part.AssemblyLinearVelocity) -- inferred equivalent call
	end

	if carry.Magnitude > tuning.CarryMax then
		carry = carry.Unit * tuning.CarryMax
	end

	if KeeperDives.ANIMATED[kind] and not v13 then
		return beginMove(self, kind, track, side, anchor, yaw, carry)
	end

	if v13 then
		self.launch = nil
		self.t = 0
		self.still = 0
	else
		self:_goPhysical()
	end

	local assist = self.assist
	local pose = KeeperDives.pose(sk, side, startAt, anchor)

	local blend = if v13 then tuning.JumpBlend else tuning.BlendIn
	local kdive = {
		kind = kind,
		track = track,
		side = side,
		anchor = anchor,
		startAt = startAt,
		blend = blend,
		from = cframe2,
		fromQ = q,
		offset = cframe2.Position - pose.pelvis.Position,
		carry = carry,
		carryTime = math.max(track.takeoff - startAt, 0.15),
		was = {
			position = assist.position.Responsiveness,
			orientation = assist.orientation.Responsiveness
		},
		landing = nil,
		released = false,
		catch = 0
	}
	local catch

	if tuning.CatchWindow[kind] then
		catch = catchSetup(self.model)
	end

	kdive.catch = catch
	self.kdive = kdive

	self.mode = "KeyDive"
	self.yaw = yaw
	self.landed = nil
	self.aim = nil
	self:_widenShoulders()
	local v18 = self.mass * workspace.Gravity
	assist.position.Position = cframe2.Position
	assist.position.Responsiveness = tuning.Responsiveness
	assist.position.MaxForce = v18 * tuning.Force
	assist.position.Enabled = true
	assist.orientation.CFrame = cframe2.Rotation
	assist.orientation.Responsiveness = tuning.Responsiveness
	assist.orientation.MaxTorque = v18 * tuning.Torque
	assist.orientation.Enabled = true
	assist.velocity.Enabled = false
	self.model:SetAttribute("BodyState", "Diving")
	return true
end

local v11 = {
	"LeftUpperArm",
	"LeftForearm",
	"LeftHand",
	"RightUpperArm",
	"RightForearm",
	"RightHand"
}
local function keyArms(object, kdive, p, at: number)
	local arms = kdive.arms

	if not arms then
		local q = object.sk:read().q
		arms = { at = at, off = {} }

		for _, v12 in v7 do
			local v13 = q[v12]
			local v14 = p[v12]

			if not (v13 and v14) then
				continue
			end

			local axisAngle, angle = (v14.Rotation:Inverse() * v13.Rotation):ToAxisAngle()

			if angle > 3.141592653589793 then
				axisAngle = -axisAngle
				angle = 6.283185307179586 - angle
			end

			if angle > 0.001 then
				arms.off[v12] = { axis = axisAngle, angle = angle }
			end
		end

		kdive.arms = arms

		local RunService = game:GetService("RunService")
		RunService.PreSimulation:Once(function()
			if object.kdive ~= kdive or kdive.arms ~= arms then
				return
			end

			for _, v12 in v7 do
				local v13 = object.sk.byName[v12]

				if v13 then
					v13.constraint.IsKinematic = true
				end
			end

			for _, v12 in v11 do
				local part = object.parts[v12]

				if part then
					part.CollisionGroup = object.BodyGroup
				end
			end
		end)
	end

	local v12 = smoothstep((at - arms.at) / KeeperDives.Tuning.ArmsBlend) -- inferred equivalent call

	if v12 >= 1 then
		return p
	end

	local clone = table.clone(p)

	for k, v13 in arms.off do
		local v14 = p[k]

		if v14 then
			clone[k] = v14 * CFrame.fromAxisAngle(v13.axis, v13.angle * (1 - v12))
		end
	end

	return clone
end

local function freeArms(data, p)
	if not p.arms then
		return
	end

	p.arms = nil

	for _, v12 in v7 do
		local v13 = data.sk.byName[v12]

		if v13 then
			v13.constraint.IsKinematic = false
		end
	end

	for _, v12 in v11 do
		local part = data.parts[v12]

		if part then
			part.CollisionGroup = data.RagdollGroup
		end
	end
end

local function letGo(state, p, p2)
	freeArms(state, p)
	KeeperDives.release(state)
	local assist = state.assist
	assist.position.MaxForce = 0
	assist.position.Enabled = false
	assist.orientation.MaxTorque = 0
	assist.orientation.Enabled = false

	local v12 = KeeperDives.Tuning.Quick[p.kind]
	local carry = v12 and v12.carry

	if carry and carry ~= 1 then
		local assemblyRootPartSet = {}

		for _, part in state.parts do
			local assemblyRootPart = part.AssemblyRootPart

			if not assemblyRootPart or assemblyRootPartSet[assemblyRootPart] then
				continue
			end

			assemblyRootPartSet[assemblyRootPart] = true
			local assemblyLinearVelocity = assemblyRootPart.AssemblyLinearVelocity
			assemblyRootPart.AssemblyLinearVelocity = Vector3.new(
				assemblyLinearVelocity.X * carry,
				assemblyLinearVelocity.Y,
				assemblyLinearVelocity.Z * carry
			)
		end
	end

	p.landing = { at = state.t, q = p2 }
	state.still = 0
end

local function stepLanding(object, kdive, p: number)
	local tuning = KeeperDives.Tuning
	local v12 = object.t - kdive.landing.at
	object:_targets(kdive.landing.q)
	local v13 = smoothstep(v12 / tuning.LooseTime) -- inferred equivalent call
	object:_strength(v8, lerp(tuning.FallStrength, tuning.LandStrength, v13)) -- inferred equivalent call
	local v14

	if v12 < tuning.ArmHold then
		v14 = lerp(tuning.FallStrength, tuning.HoldStrength, smoothstep(v12 / 0.1)) -- inferred equivalent call
	else
		v14 = lerp(tuning.HoldStrength, tuning.LandStrength, smoothstep((v12 - tuning.ArmHold) / tuning.LooseTime)) -- inferred equivalent call
	end

	object:_strength(v7, v14)

	if tuning.ArmHold < v12 then
		object.reaching = false
	end

	if math.max(
		object.parts[object.sk.pelvisName].AssemblyLinearVelocity.Magnitude,
		object.parts.Chest.AssemblyLinearVelocity.Magnitude
	) < tuning.SettleSpeed then
		object.still += p
	else
		object.still = 0
	end

	if tuning.MinDown < v12 and object.still > tuning.SettleTime or tuning.MaxDown < v12 and not object:_aloft() then
		object.kdive = nil
		object:_beginGetUp()
		object.getUpRate = tuning.GetUpRate
		object.getUpEarly = {
			height = tuning.GetUpEarly,
			blend = tuning.HandBackBlend,
			pace = tuning.HandBackPace
		}
	end
end

local function catchStep(p, kdive, p2: number)
	local catch = kdive.catch
	local tuning = KeeperDives.Tuning
	local v12

	if kdive.track and kdive.track.window then
		v12 = kdive.track.window
	else
		v12 = tuning.CatchWindow[kdive.kind]
	end

	if catch and catch.any and v12 and not (p2 < v12[1] or v12[2] < p2) then
		local v13 = flat(p.parts[p.sk.pelvisName].AssemblyLinearVelocity) -- inferred equivalent call

		for _, v14 in v10 do
			local part = p.parts[v14]

			if not part then
				continue
			end

			local position = part.Position
			local v15 = catch.last[v14] or position
			catch.last[v14] = position
			local v16 = (position + v15) * 0.5
			local size = part.Size
			local v17 = math.max(size.X, size.Y, size.Z) * 0.5 + (position - v15).Magnitude * 0.5

			for i = 1, 2 do
				local v18 = if i == 1 then catch.legs else catch.bodies
				local v19

				if i == 1 then
					v19 = tuning.CatchRadius
				else
					v19 = tuning.BumpRadius
				end

				local v20 = v17 + v19

				for _, v21 in workspace:GetPartBoundsInRadius(v16, v20, v18) do
					local model = v21:FindFirstAncestorOfClass("Model")

					if not model or catch.taken[model] or model:GetAttribute("BodyState") ~= "Animated" then
						continue
					end

					local root = model:FindFirstChild("Root")
					local v22

					if root and root:IsA("BasePart") then
						v22 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
					else
						v22 = Vector3.new(0, 0, 0)
					end

					local v23 = flat(v21.Position - position) -- inferred equivalent call
					local v24

					if v23.Magnitude > 0.001 then
						v24 = (v13 - v22):Dot(v23.Unit)
					else
						v24 = (v13 - v22).Magnitude
					end

					if not (v24 < tuning.CatchSpeed) then
						catch.taken[model] = true
						return model, v21, part
					end
				end
			end
		end

		return nil, nil, nil
	end

	if catch then
		catch.last = {}
	end

	return nil, nil, nil
end

local function tripThem(data, instance, p, p2, flag: boolean?)
	local part = data.parts[data.sk.pelvisName]

	if not set[p.Name] then
		p = nil
	end

	if not p then
		local v12 = 1e999

		for _, childName in v6 do
			local part2 = instance:FindFirstChild(childName)

			if not (part2 and part2:IsA("BasePart") and (part2.Position - p2.Position).Magnitude < v12) then
				continue
			end

			v12 = (part2.Position - p2.Position).Magnitude
			p = part2
		end
	end

	local onTackle = data.onTackle

	if onTackle and p then
		local v12 = part.AssemblyLinearVelocity

		if flag then
			local root = instance:FindFirstChild("Root")
			local v13 = flat(v12) -- inferred equivalent call
			local v14

			if root and root:IsA("BasePart") then
				v14 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
			else
				v14 = Vector3.new(0, 0, 0)
			end

			v12 = v13 - v14
		end

		onTackle(instance, p.Name, p.Position, v12)
	end
end

local function takeDown(object, p, p2, takenDown, p3, p4)
	local tuning = KeeperDives.Tuning
	local part = object.parts[object.sk.pelvisName]
	tripThem(object, takenDown, p3, p4)
	local root = takenDown:FindFirstChild("Root")
	local v12

	if root and root:IsA("BasePart") then
		v12 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	else
		v12 = Vector3.new(0, 0, 0)
	end

	local v13 = (v12 - flat(part.AssemblyLinearVelocity)) * tuning.KnockShare -- inferred equivalent call

	if v13.Magnitude > tuning.KnockMax then
		v13 = v13.Unit * tuning.KnockMax
	end

	letGo(object, p, p2)
	p.takenDown = takenDown
	local v14 = v13 + Vector3.new(0, 1, 0) * tuning.KnockLift

	for _, part2 in object.parts do
		part2.AssemblyLinearVelocity += v14
	end
end

function KeeperDives:step(p: number)
	local kdive = self.kdive

	if not kdive then
		return
	end

	if kdive.landing then
		stepLanding(self, kdive, p)
		return
	end

	local tuning = KeeperDives.Tuning
	local track = kdive.track
	local t = self.t
	local at = kdive.startAt + t
	local sk = self.sk
	local upTimes, v12 = getUpTimes(track)
	local v13

	if self.wish then
		v13 = flat(self.wish) -- inferred equivalent call
	else
		v13 = Vector3.new(0, 0, 0)
	end

	local unit

	if v13.Magnitude > 0.5 and v12 and v12 <= at then
		unit = v13.Unit
	end

	if (upTimes or track.duration) <= at or unit then
		KeeperDives.release(self)
		self.kdive = nil
		self.reaching = false
		self.driveOff = unit

		if upTimes then
			self.handBackBlend = { duration = tuning.HandBackBlend, pace = tuning.HandBackPace }
		end

		self:_handBack()
	else
		local v14 = smoothstep(t / kdive.blend) -- inferred equivalent call

		local pose = KeeperDives.pose(sk, kdive.side, math.min(at + p, track.duration), kdive.anchor)
		local v15 = pose.q

		if v14 < 1 then
			local v16 = {}

			for k, v17 in v15 do
				local v18 = kdive.fromQ[k]

				if v18 then
					v17 = v18:Lerp(v17, v14)
				end

				v16[k] = v17
			end

			v15 = v16
		end

		if track.armsFrom and track.armsFrom <= at then
			v15 = keyArms(self, kdive, v15, at)
		end

		if track.ragAt and track.ragAt <= at then
			letGo(self, kdive, v15)
			stepLanding(self, kdive, p)
		else
			if kdive.catch then
				local takenDown, v16, v17 = catchStep(self, kdive, at)

				if takenDown and v16 and v17 then
					if tuning.KnockLoose[kdive.kind] then
						takeDown(self, kdive, v15, takenDown, v16, v17)
						stepLanding(self, kdive, p)
						return
					end

					tripThem(self, takenDown, v16, v17, true)
				end
			end

			self:_targets(v15)
			self:_strength(v9, tuning.Strength)
			local assist = self.assist
			local carryTime = kdive.carryTime
			local v16 = math.min(t + p, carryTime)
			assist.position.Position = pose.pelvis.Position + kdive.offset * (1 - v14) + kdive.carry * (v16 - v16 * v16 / (2 * carryTime))
			local orientation = assist.orientation
			local cframe

			if v14 < 1 then
				cframe = kdive.from.Rotation:Lerp(pose.pelvis.Rotation, v14)
			else
				cframe = pose.pelvis.Rotation
			end

			orientation.CFrame = cframe
		end
	end
end

local function endMove(state, move, unit: Vector3?)
	state.kdive = nil
	state.reaching = false
	setCollider(state, true) -- inferred equivalent call

	if unit then
		local upTuning = getUpTuning() -- inferred equivalent call
		local root = state.root
		local assemblyLinearVelocity = root.AssemblyLinearVelocity
		local baseMoveSpeed = math.max(flat(assemblyLinearVelocity):Dot(unit), upTuning.DriveSpeed) -- inferred equivalent call
		root.AssemblyLinearVelocity = unit * baseMoveSpeed + Vector3.new(0, assemblyLinearVelocity.Y, 0)
		move.lunge = upTuning.DriveLunge
		local cm = state.cm
		local groundController = cm and cm:FindFirstChild("GroundController")

		if cm and groundController and groundController:IsA("ControllerBase") then
			cm.MovingDirection = unit
			cm.BaseMoveSpeed = baseMoveSpeed
			cm.ActiveController = nil
			cm.ActiveController = groundController
		end
	end

	state.model:SetAttribute("BodyState", "Animated")

	if state.onRecovered then
		state.onRecovered()
	end
end

local function goDown(object, kdive, takenDown, p, p2)
	local q = object.sk:read().q
	kdive.animated = false
	kdive.move.ended = true
	object:_goPhysical()
	object.mode = "KeyDive"
	object:_widenShoulders()
	takeDown(object, kdive, q, takenDown, p, p2)

	if object.onMoveDown then
		object.onMoveDown()
	end
end

function KeeperDives:stepMove(p: number): nil | string
	local kdive = self.kdive

	if not (kdive and kdive.animated) then
		return nil
	end

	local tuning = KeeperDives.Tuning
	local move = kdive.move
	self.t += p
	local t = self.t
	move.t = t
	local v12

	if self.wish then
		v12 = flat(self.wish) -- inferred equivalent call
	else
		v12 = Vector3.new(0, 0, 0)
	end

	local unit

	if v12.Magnitude > 0.5 and move.driveAt and move.driveAt <= t then
		unit = v12.Unit
	end

	if move.handAt <= t or unit then
		endMove(self, move, unit)
		return "end"
	end

	if kdive.catch then
		local takenDown, v13, v14 = catchStep(self, kdive, t)

		if takenDown and v13 and v14 then
			if tuning.KnockLoose[kdive.kind] then
				goDown(self, kdive, takenDown, v13, v14)
				return "down"
			end

			tripThem(self, takenDown, v13, v14, true)
		end
	end

	carryRoot(self, move, t)
	return nil
end

function KeeperDives:cutMove()
	local kdive = self.kdive

	if not (kdive and kdive.animated) then
		return
	end

	self.kdive = nil
	self.reaching = false
	kdive.move.ended = true
	setCollider(self, true) -- inferred equivalent call
end

local RunService = game:GetService("RunService")

if RunService:IsRunning() then
	task.defer(function()
		for k in v do
			task.wait()
			KeeperDives.track(k)
		end
	end)
end

return KeeperDives