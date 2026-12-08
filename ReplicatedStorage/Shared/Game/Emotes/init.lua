local Emotes = {}

Emotes.LIST = {
	"TrophyLift",
	"Backflip",
	"BellyFlop",
	"Siuuu",
	"SkyPoint",
	"Yoga",
	"Meditate",
	"Knockout",
	"TheWave",
	"Cold",
	"Photo",
	"FistPump",
	"Swagger",
	"DefaultDance",
	"RideThePony",
	"Floss",
	"Sleep",
	"Shrug",
	"StirThePot",
	"Silencer",
	"Dab",
	"ChaCha",
	"Worm",
	"Sniper",
	"HeelClick",
	"AirGuitar"
}
Emotes.SLOTS = 8
Emotes.DEFAULT = "FistPump"
Emotes.DEFAULT_SLOTS = {
	"FistPump",
	"Siuuu",
	"TheWave",
	"Shrug",
	"Photo",
	"DefaultDance",
	"Floss",
	"Knockout"
}
Emotes.ATTRIBUTE = "Emote"
Emotes.CAN = "CanEmote"
Emotes.PLAY = "EmotePlay"
Emotes.STOP = "EmoteStop"
Emotes.LOAD = "EmoteSlotsLoad"
Emotes.SAVE = "EmoteSlotsSave"
Emotes.BLEND_IN = 0.2
Emotes.BLEND_OUT = 0.35
Emotes.LOCK = {
	Siuuu = { 0, 2.45 },
	SkyPoint = { 0.3, 4.35 },
	Meditate = { 0.7, 5.75 },
	Knockout = { 1.4, 5.8 },
	Worm = { 0.25, 3.73 },
	Sniper = { 0.3, 4.3 },
	HeelClick = { 0.42, 1.25 },
	Backflip = { 0.15, 2.05 },
	BellyFlop = { 0, 4.3 }
}

Emotes.AIR = {
	Backflip = {
		window = { 0.45, 1.45 },
		speed = 2
	}
}

Emotes.FALL = {
	BellyFlop = {
		at = 1.9,
		window = { 1.3, 3.4 }
	}
}
Emotes.COOLDOWN = 10
Emotes.COOLDOWN_OF = { Backflip = true, BellyFlop = true }
Emotes.READY_AT = "IconicEmoteReadyAt"
Emotes.EARNED = { TrophyLift = "LOCKED: WIN IT IN THE WEEKEND LEAGUE" }

Emotes.EARNED_WHILE = { TrophyLift = "WeekendLeague" }

Emotes.PROPS = {
	TrophyLift = {
		part = "Trophy",
		joint = "RightWrist",
		grip = CFrame.new(
			-1.45987,
			-0.00802,
			0.02444,
			0.99683,
			0.07946,
			-0.00477,
			0.0796,
			-0.99504,
			0.0597,
			0,
			-0.05989,
			-0.9982
		):Orthonormalize() * CFrame.new(0, 0.0002, 0),
		show = { 0.2, 0.42 },
		hide = { 4.62, 4.84 },
		lift = 1.3
	}
}

local Tracks = script:WaitForChild("Tracks")

local set = {}
local v = {}

for _, v2 in Emotes.LIST do
	set[v2] = true
end

function Emotes.isEmote(value): boolean
	return type(value) == "string" and set[value] == true
end

local function quat(list) -- 2 equivalent calls inferred from this helper
	return { list[1], list[2], list[3], list[4] }
end

local v2 = {}
local count = 0

for i = 35, 126 do
	if not (i ~= 92 and i ~= 93) then
		continue
	end

	v2[i] = count
	count += 1
end

local function unpackV1(data)
	local v3 = string.gsub(data.keys, "%s", "")
	local total = 1
	local function num(p: number, p2: number)
		local v4, v5 = string.byte(v3, total, total + 1)
		total += 2
		return p + (v2[v4] * 90 + v2[v5]) / 8099 * (p2 - p)
	end

	local function rot()
		local v4, v5 = string.byte(v3, total, total + 1)
		total += 2
		local v6 = (v2[v4] * 90 + v2[v5]) / 8099 * 2 + -1
		local v7, v8 = string.byte(v3, total, total + 1)
		total += 2
		local v9 = (v2[v7] * 90 + v2[v8]) / 8099 * 2 + -1
		local v10, v11 = string.byte(v3, total, total + 1)
		total += 2
		local v12 = (v2[v10] * 90 + v2[v11]) / 8099 * 2 + -1

		return {
			v6,
			v9,
			v12,
			(math.sqrt((math.max(0, 1 - v6 * v6 - v9 * v9 - v12 * v12))))
		}
	end

	local prange = data.prange or 10
	local result = table.create(data.count)

	for i = 1, data.count do
		local v4 = total + 1
		local v5, v6 = string.byte(v3, total, v4)
		total += 2
		local v7 = (v2[v5] * 90 + v2[v6]) / 8099 * 10 + 0

		local v8 = -prange
		local v9 = total + 1
		local v10, v11 = string.byte(v3, total, v9)
		total += 2
		local v12 = v8 + (v2[v10] * 90 + v2[v11]) / 8099 * (prange - v8)

		local v13 = -prange
		local v14 = total + 1
		local v15, v16 = string.byte(v3, total, v14)
		total += 2
		local v17 = v13 + (v2[v15] * 90 + v2[v16]) / 8099 * (prange - v13)

		local v18 = -prange
		local v19 = total + 1
		local v20, v21 = string.byte(v3, total, v19)
		total += 2
		local v22 = {
			t = v7,
			p = Vector3.new(v12, v17, v18 + (v2[v20] * 90 + v2[v21]) / 8099 * (prange - v18)),
			pelvis = rot(),
			q = {}
		}

		for _, joint in data.joints do
			v22.q[joint] = rot()
		end

		result[i] = v22
	end

	return result
end

local function unpackV2(data)
	local v3 = string.gsub(data.keys, "%s", "")
	local v4 = 1
	local function letter() -- 5 equivalent calls inferred from this helper
		local v5 = v2[string.byte(v3, v4)]
		v4 += 1
		return v5
	end

	local function residual()
		local v5 = letter() -- inferred equivalent call

		if v5 <= 80 then
			return v5 - 40
		end

		if v5 <= 88 then
			local v6 = (v5 - 81) * 90 + letter() -- inferred equivalent call

			if v6 < 360 then
				return -(v6 + 41)
			end

			return v6 - 360 + 41
		else
			local v6 = letter() -- inferred equivalent call
			local v7 = letter() -- inferred equivalent call
			return (v6 * 90 + v7) * 90 + letter() - 364500 -- inferred equivalent call
		end
	end

	local v5 = (#data.joints + 1) * 3 + 4
	local v6 = table.create(data.count)

	for i = 1, data.count do
		local v7 = table.create(v5, 0)
		local v8 = v6[i - 1]
		local v9 = v6[i - 2]

		for j = 1, v5 do
			local v10 = 0

			if v8 and not v9 then
				v10 = v8[j]
			elseif v8 and v9 then
				local v11 = v8[j]
				local v12 = v9[j]

				if j == 1 then
					v10 = v11 + (v11 - v12)
				else
					v10 = v11 + math.floor((v11 - v12) * (v7[1] - v8[1]) / (v8[1] - v9[1]) + 0.5)
				end
			end

			v7[j] = v10 + residual()
		end

		v6[i] = v7
	end

	local function rot(p, p2: number)
		local v7 = p[p2] / 500
		local v8 = p[p2 + 1] / 500
		local v9 = p[p2 + 2] / 500
		local v10 = math.sqrt(v7 * v7 + v8 * v8 + v9 * v9)

		if v10 < 1e-9 then
			return { 0, 0, 0, 1 }
		end

		local v11 = math.sin(v10 / 2) / v10
		return {
			v7 * v11,
			v8 * v11,
			v9 * v11,
			(math.cos(v10 / 2))
		}
	end

	local result = table.create(data.count)

	for k, v7 in v6 do
		local v8 = {
			t = v7[1] / 60,
			p = Vector3.new(v7[2], v7[3], v7[4]) / 200,
			pelvis = rot(v7, 5),
			q = {}
		}

		for k2, joint in data.joints do
			v8.q[joint] = rot(v7, 5 + 3 * k2)
		end

		result[k] = v8
	end

	return result
end

local function unpackKeys(module) -- 1 equivalent call inferred from this helper
	if module.pack == 2 then
		return unpackV2(module)
	end

	return unpackV1(module)
end

function Emotes.track(childName: string)
	local v3 = v[childName]

	if v3 then
		return v3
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
	local v4 = {}
	local pelvis = {}
	local v5 = {}
	local v6

	if type(module.keys) == "string" then
		v6 = unpackKeys(module) -- inferred equivalent call
	else
		v6 = module.keys
	end

	for k, v7 in v6 do
		ts[k] = v7.t
		v4[k] = v7.p
		pelvis[k] = quat(v7.pelvis) -- inferred equivalent call

		for k2, v8 in v7.q do
			v5[k2] = v5[k2] or {}
			v5[k2][k] = quat(v8) -- inferred equivalent call
		end
	end

	local v7 = {
		name = childName,
		label = module.name,
		duration = module.duration,
		turn = math.rad(module.turn or 0),
		move = module.move or Vector3.new(0, 0, 0),
		moveAt = module.moveAt or module.duration,
		travel = module.travel == true,
		peak = module.peak or module.duration / 2,
		times = ts,
		p = v4,
		pelvis = pelvis,
		q = v5
	}

	v[childName] = v7
	return v7
end

function Emotes.label(p: string)
	local track = Emotes.track(p)
	return if track then track.label else p
end

local function smooth(value: number) -- 2 equivalent calls inferred from this helper
	local v3 = math.clamp(value, 0, 1)
	return v3 * v3 * (3 - v3 * 2)
end

function Emotes.propScale(p: string, p2: number)
	local v3 = Emotes.PROPS[p]

	if not v3 then
		return 0
	end

	local v4 = v3.show[1]
	local v5 = v3.show[2]
	local v6 = v3.hide[1]
	local v7 = v3.hide[2]

	if p2 <= v4 or v7 <= p2 then
		return 0
	end

	if p2 < v5 then
		local v8 = (p2 - v4) / (v5 - v4)
		return smooth(v8) * (math.sin(3.141592653589793 * v8) * 0.12 + 1) -- inferred equivalent call
	elseif v6 < p2 then
		local v8 = (p2 - v6) / (v7 - v6)
		return (1 - smooth(v8)) * (math.sin(3.141592653589793 * v8) * 0.1 + 1) -- inferred equivalent call
	else
		return 1
	end
end

function Emotes.propTemplate(p: string)
	local v3 = Emotes.PROPS[p]
	local props = script:FindFirstChild("Props")
	local part

	if v3 and props then
		part = props:FindFirstChild(v3.part)
	end

	return if part and part:IsA("BasePart") then part else nil
end

function Emotes.propHold(object, p: string)
	local v3 = Emotes.PROPS[p]
	local v4

	if v3 and object then
		v4 = object.byName[v3.joint]
	end

	if v4 then
		return v4.child, object.rest[v4.childName]:Inverse() * CFrame.new(object:restPivot(v3.joint)) * v3.grip
	end

	return nil, CFrame.identity
end

local function segment(times, p: number)
	local v3 = #times

	if p <= times[1] then
		return 2, 0
	end

	if times[v3] <= p then
		return v3, 1
	end

	local v4 = 1

	while v3 - v4 > 1 do
		local v5 = (v4 + v3) // 2

		if times[v5] < p then
			v4 = v5
		else
			v3 = v5
		end
	end

	return v3, (p - times[v3 - 1]) / (times[v3] - times[v3 - 1])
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
	local v3 = p * p
	local v4 = p * p * p
	return v4 * 2 - v3 * 3 + 1, v4 - v3 * 2 + p, v4 * -2 + v3 * 3, v4 - v3
end

local function curveV(times, list, p: number, p2: number)
	local v3 = #list
	local item = list[p - 1]
	local item2 = list[p]
	local v4 = times[p] - times[p - 1]
	local v5 = not (p > 2) and Vector3.new(0, 0, 0) or (item2 - list[p - 2]) / (times[p] - times[p - 2]) * v4
	local v6 = not (p < v3) and Vector3.new(0, 0, 0) or (list[p + 1] - item) / (times[p + 1] - times[p - 1]) * v4
	local v7, v8, v9, v10 = weights(p2) -- inferred equivalent call
	return item * v7 + v5 * v8 + item2 * v9 + v6 * v10
end

local function curveQ(times, list, p: number, p2: number)
	local v3 = #list
	local item = list[p - 1]
	local v4 = near(list[p], item)
	local v5 = times[p] - times[p - 1]
	local v6

	if p > 2 then
		v6 = near(list[p - 2], item)
	end

	local v7

	if p < v3 then
		v7 = near(list[p + 1], v4)
	end

	local v8, v9, v10, v11 = weights(p2) -- inferred equivalent call
	local v12 = table.create(4, 0)

	for i = 1, 4 do
		local v13 = not v6 and 0 or (v4[i] - v6[i]) / (times[p] - times[p - 2]) * v5
		local v14 = not v7 and 0 or (v7[i] - item[i]) / (times[p + 1] - times[p - 1]) * v5
		v12[i] = v8 * item[i] + v9 * v13 + v10 * v4[i] + v11 * v14
	end

	local v13 = math.sqrt(v12[1] * v12[1] + v12[2] * v12[2] + v12[3] * v12[3] + v12[4] * v12[4])
	local v14 = v13 < 1e-6 and 1 or v13

	return CFrame.new(0, 0, 0, v12[1] / v14, v12[2] / v14, v12[3] / v14, v12[4] / v14)
end

function Emotes.sample(data, p: number)
	local v3, v4 = segment(data.times, p)
	local result = {}

	for k, v5 in data.q do
		result[k] = curveQ(data.times, v5, v3, v4)
	end

	return curveV(data.times, data.p, v3, v4), curveQ(data.times, data.pelvis, v3, v4), result
end

function Emotes.pose(object, p, p2: number, cframe: CFrame)
	local sample, v3, v4 = Emotes.sample(p, p2)
	return {
		pelvis = object:pelvisFrom(cframe * sample, cframe.Rotation * v3),
		q = v4
	}
end

function Emotes.travelAt(p, value: number, cframe: CFrame)
	local sample, v3 = Emotes.sample(p, (math.clamp(value, 0, p.duration)))
	local lookVector = v3.LookVector
	local v4 = not (Vector2.new(lookVector.X, lookVector.Z).Magnitude > 0.2) and 0
		or math.atan2(-lookVector.X, -lookVector.Z)
	return cframe * CFrame.new(sample.X, 0, sample.Z) * CFrame.Angles(0, v4, 0)
end

function Emotes.endCFrame(p, cframe: CFrame)
	return cframe * CFrame.new(p.move) * CFrame.Angles(0, p.turn, 0)
end

function Emotes.locked(p: string, p2: number): boolean
	local v3 = Emotes.LOCK[p]
	return v3 ~= nil and v3[1] <= p2 and p2 < v3[2]
end

function Emotes.liftAt(p, value: number)
	local sample = Emotes.sample(p, (math.clamp(value, 0, p.duration)))
	local sample2 = Emotes.sample(p, 0)
	return sample.Y - sample2.Y
end

function Emotes.velocityAt(p, p2: number, cframe: CFrame)
	local sample = Emotes.sample(p, (math.clamp(p2 - 1 / 60, 0, p.duration)))
	local sample2 = Emotes.sample(p, (math.clamp(p2 + 1 / 60, 0, p.duration)))
	return cframe.Rotation * ((sample2 - sample) / (1 / 30))
end

function Emotes.spinAt(p, p2: number, cframe: CFrame)
	local _, cframe2 = Emotes.sample(p, (math.clamp(p2 - 1 / 60, 0, p.duration)))
	local _, v3 = Emotes.sample(p, (math.clamp(p2 + 1 / 60, 0, p.duration)))
	local axisAngle, v4 = (v3 * cframe2:Inverse()):ToAxisAngle()

	if v4 == v4 and axisAngle.Magnitude == axisAngle.Magnitude then
		return cframe.Rotation * (axisAngle * (v4 / (1 / 30)))
	end

	return Vector3.new(0, 0, 0)
end

function Emotes.readyAfter(p: string, p2: number)
	local track = Emotes.track(p)
	return p2 + (not track and 0 or track.duration) + Emotes.COOLDOWN
end

function Emotes.anchorOf(position: Vector3, p: number)
	return CFrame.new(position) * CFrame.Angles(0, p, 0)
end

function Emotes.yawOf(cframe: CFrame)
	local lookVector = cframe.LookVector
	return (math.atan2(-lookVector.X, -lookVector.Z))
end

function Emotes.encode(p: string, p2: number, cframe: CFrame)
	local position = cframe.Position
	return string.format("%s;%.3f;%.3f;%.3f;%.3f;%.4f", p, p2, position.X, position.Y, position.Z, Emotes.yawOf(cframe))
end

function Emotes.decode(value)
	if type(value) ~= "string" then
		return nil, 0, CFrame.identity
	end

	local v3, v4, v5, v6, v7, v8 = string.match(
		value,
		"^(%w+);([%-%d%.]+);([%-%d%.]+);([%-%d%.]+);([%-%d%.]+);([%-%d%.]+)$"
	)

	if not (v3 and set[v3]) then
		return nil, 0, CFrame.identity
	end

	local v9 = { tonumber(v4), tonumber(v5), tonumber(v6), tonumber(v7), (tonumber(v8)) }

	for i = 1, 5 do
		if v9[i] == nil or v9[i] ~= v9[i] then
			return nil, 0, CFrame.identity
		end
	end

	return v3, v9[1], Emotes.anchorOf(Vector3.new(v9[2], v9[3], v9[4]), v9[5])
end

function Emotes.clean(list)
	if type(list) ~= "table" then
		return table.clone(Emotes.DEFAULT_SLOTS)
	end

	local set2 = {}
	local result = {}

	for i = 1, Emotes.SLOTS do
		local item = list[i]

		if Emotes.isEmote(item) and not set2[item] then
			set2[item] = true
			result[i] = item
		else
			result[i] = ""
		end
	end

	return result
end

return Emotes