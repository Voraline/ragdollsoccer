local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Emotes = require((Game:WaitForChild("Emotes")))

local Tracks = script.Parent:WaitForChild("Tracks")

local v = {}
local count = 0
local v2 = {}
local Track = {}

for i = 35, 126 do
	if not (i ~= 92 and i ~= 93) then
		continue
	end

	v[i] = count
	count += 1
end

local function unpack(module)
	local v3 = string.gsub(module.keys, "%s", "")
	local v4 = 1
	local function letter() -- 5 equivalent calls inferred from this helper
		local v5 = v[string.byte(v3, v4)]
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

	local v5 = (#module.joints + 1) * 3 + 4
	local v6 = table.create(module.count)

	for i = 1, module.count do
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

	local result = table.create(module.count)

	for k, v7 in v6 do
		local v8 = {
			t = v7[1] / 60,
			p = Vector3.new(v7[2], v7[3], v7[4]) / 200,
			pelvis = rot(v7, 5),
			q = {}
		}

		for k2, joint in module.joints do
			v8.q[joint] = rot(v7, 5 + 3 * k2)
		end

		result[k] = v8
	end

	return result
end

function Track.get(childName: string)
	local v3 = v2[childName]

	if v3 then
		return v3
	end

	local moduleScript = Tracks:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local module = require(moduleScript)
	local ts = {}
	local v4 = {}
	local pelvises = {}
	local v5 = {}

	for k, v6 in unpack(module) do
		ts[k] = v6.t
		v4[k] = v6.p
		pelvises[k] = v6.pelvis

		for k2, v7 in v6.q do
			v5[k2] = v5[k2] or {}
			v5[k2][k] = v7
		end
	end

	local v6 = {
		name = childName,
		label = module.name,
		duration = module.duration,
		turn = 0,
		move = Vector3.new(0, 0, 0),
		moveAt = module.duration,
		travel = false,
		peak = module.peak or module.duration / 2,
		times = ts,
		p = v4,
		pelvis = pelvises,
		q = v5,
		upper = module.upper,
		hold = module.hold
	}

	v2[childName] = v6
	return v6
end

function Track.pose(p, p2, p3: number, cframe: CFrame)
	return Emotes.pose(p, p2, p3, cframe)
end

function Track.joints(p, p2: number)
	local _, _, v3 = Emotes.sample(p, p2)
	return v3
end

return Track