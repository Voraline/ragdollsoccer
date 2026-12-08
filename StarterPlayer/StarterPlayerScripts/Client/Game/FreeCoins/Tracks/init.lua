local v = {}
local count = 0
local Tracks = {}

for i = 35, 126 do
	if not (i ~= 92 and i ~= 93) then
		continue
	end

	v[i] = count
	count += 1
end

local function unpack(result)
	local v2 = string.gsub(result.keys, "%s", "")
	local v3 = 1
	local function letter() -- 5 equivalent calls inferred from this helper
		local v4 = v[string.byte(v2, v3)]
		v3 += 1
		return v4
	end

	local function residual()
		local v4 = letter() -- inferred equivalent call

		if v4 <= 80 then
			return v4 - 40
		end

		if v4 <= 88 then
			local v5 = (v4 - 81) * 90 + letter() -- inferred equivalent call

			if v5 < 360 then
				return -(v5 + 41)
			end

			return v5 - 360 + 41
		else
			local v5 = letter() -- inferred equivalent call
			local v6 = letter() -- inferred equivalent call
			return (v5 * 90 + v6) * 90 + letter() - 364500 -- inferred equivalent call
		end
	end

	local v4 = (#result.joints + 1) * 3 + 4
	local v5 = table.create(result.count)

	for i = 1, result.count do
		local v6 = table.create(v4, 0)
		local v7 = v5[i - 1]
		local v8 = v5[i - 2]

		for j = 1, v4 do
			local v9 = 0

			if v7 and not v8 then
				v9 = v7[j]
			elseif v7 and v8 then
				local v10 = v7[j]
				local v11 = v8[j]

				if j == 1 then
					v9 = v10 + (v10 - v11)
				else
					v9 = v10 + math.floor((v10 - v11) * (v6[1] - v7[1]) / (v7[1] - v8[1]) + 0.5)
				end
			end

			v6[j] = v9 + residual()
		end

		v5[i] = v6
	end

	local function rot(p, p2: number)
		local v6 = p[p2] / 500
		local v7 = p[p2 + 1] / 500
		local v8 = p[p2 + 2] / 500
		local v9 = math.sqrt(v6 * v6 + v7 * v7 + v8 * v8)

		if v9 < 1e-9 then
			return { 0, 0, 0, 1 }
		end

		local v10 = math.sin(v9 / 2) / v9
		return {
			v6 * v10,
			v7 * v10,
			v8 * v10,
			(math.cos(v9 / 2))
		}
	end

	local result2 = table.create(result.count)

	for k, v6 in v5 do
		local v7 = {
			t = v6[1] / 60,
			p = Vector3.new(v6[2], v6[3], v6[4]) / 200,
			pelvis = rot(v6, 5),
			q = {}
		}

		for k2, joint in result.joints do
			v7.q[joint] = rot(v6, 5 + 3 * k2)
		end

		result2[k] = v7
	end

	return result2
end

local v2 = {}

function Tracks.get(childName: string)
	local v3 = v2[childName]

	if v3 then
		return v3[1], v3[2]
	end

	local moduleScript = script:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil, nil
	end

	local success, result = pcall(require, moduleScript)

	if not success or type(result) ~= "table" or type(result.keys) ~= "string" then
		return nil, nil
	end

	local ts = {}
	local v4 = {}
	local pelvises = {}
	local v5 = {}

	for k, v6 in unpack(result) do
		ts[k] = v6.t
		v4[k] = v6.p
		pelvises[k] = v6.pelvis

		for k2, v7 in v6.q do
			v5[k2] = v5[k2] or {}
			v5[k2][k] = v7
		end
	end

	local v6 = {
		times = ts,
		p = v4,
		pelvis = pelvises,
		q = v5,
		duration = ts[#ts]
	}
	v2[childName] = { v6, result }
	return v6, result
end

return Tracks