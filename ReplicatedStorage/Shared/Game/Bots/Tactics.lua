local Tactics = {}

local function flat(vector3: Vector3) -- 11 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

function Tactics.reachTime(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, max: number, p: number, value: number?)
	local v = flat(vector3_3 - vector3) -- inferred equivalent call
	local v2 = v.Magnitude - (value or 0)

	if v2 <= 0 then
		return 0
	end

	local vector = flat(vector3_2) -- inferred equivalent call
	local magnitude = vector.Magnitude
	local v3 = not (v.Magnitude > 0.0001) and 0 or vector:Dot(v.Unit)
	local v4 = math.clamp(v3, 0, max)
	local v5 = max / math.max(p, 0.001)
	local v6 = (max * max - v4 * v4) / (v5 * 2)
	local v7

	if v2 <= v6 then
		v7 = (-v4 + math.sqrt(v4 * v4 + v5 * 2 * v2)) / v5
	else
		v7 = (max - v4) / v5 + (v2 - v6) / max
	end

	if magnitude > 2 then
		return v7 + (1 - v3 / magnitude) * 0.13
	end

	return v7
end

function Tactics.intercept(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, callback, p3: number, p4: number, p5: number)
	local total = 0

	while total <= p4 + 1e-6 do
		local v = callback(total)

		if v and Tactics.reachTime(vector3, vector3_2, v, p, p2, p5) <= total then
			return total, v
		end

		total += p3
	end

	return nil, nil
end

function Tactics.passMargin(vector3: Vector3, vector3_2: Vector3, p: number, items, p2: number)
	local v = flat(vector3_2 - vector3) -- inferred equivalent call
	local magnitude = v.Magnitude

	if magnitude < 0.001 then
		return 1e999
	end

	local v2 = math.max(2, (math.ceil(magnitude / 5)))
	local minValue = 1e999

	for i = 1, v2 do
		local v3 = i / v2
		local v4 = flat(vector3) + v * v3 -- inferred equivalent call
		local v5 = magnitude * v3 / p

		for _, item in items do
			minValue = math.min(
				minValue,
				Tactics.reachTime(item.pos, item.vel, v4, item.top, item.accel, p2) + item.late - v5
			)
		end
	end

	return minValue
end

function Tactics.shotQuality(vector3: Vector3, data, vector3_2: Vector3?, items)
	local v = flat(vector3) -- inferred equivalent call
	local v2 = Vector3.new(data.lineX, 0, data.z - data.halfWidth) - v
	local v3 = Vector3.new(data.lineX, 0, data.z + data.halfWidth) - v

	if v2.Magnitude < 0.001 or v3.Magnitude < 0.001 then
		return 0
	end

	local v4 = math.acos((math.clamp(v2.Unit:Dot(v3.Unit), -1, 1)))
	local magnitude = flat(Vector3.new(data.lineX, 0, data.z) - v).Magnitude -- inferred equivalent call
	local v5 = math.clamp(v4 / 0.55, 0, 1) * math.clamp(1 - (magnitude - 25) / 70, 0, 1)

	if vector3_2 then
		local magnitude2 = (flat(vector3_2) - v).Magnitude -- inferred equivalent call

		if magnitude2 > 0.001 then
			v5 *= 1 - math.min(math.atan(9 / magnitude2) * 2 / math.max(v4, 0.001), 1) * 0.55
		end
	end

	local unit = (v2.Unit + v3.Unit).Unit

	for _, item in items do
		local vector = flat(item) - v -- inferred equivalent call

		local dot = vector:Dot(unit)

		if not (dot > 1 and dot < magnitude and (vector - unit * dot).Magnitude < 3 + dot * math.tan(v4 / 2)) then
			continue
		end

		v5 *= 0.55
	end

	return v5
end

function Tactics.shotTarget(vector3: Vector3, data, vector3_2: Vector3?, p: number)
	local v

	if vector3_2 then
		v = vector3_2.Z > data.z and -1 or 1
	else
		v = vector3.Z > data.z and -1 or 1
	end

	return (Vector3.new(data.lineX, 0, data.z + v * (data.halfWidth - p)))
end

function Tactics.passTime(p: number, data)
	local passPace = data.PassPace or { 44, 62 }
	local passPaceAt = data.PassPaceAt or 120
	local passTime = data.PassTime or { 0.3, 2.2 }
	return (math.clamp(
		p / (passPace[1] + (passPace[2] - passPace[1]) * math.clamp(p / passPaceAt, 0, 1)),
		passTime[1],
		passTime[2]
	))
end

function Tactics.passLead(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p)
	local v = flat(vector3_2) -- inferred equivalent call
	local passTime = Tactics.passTime((v - flat(vector3)).Magnitude, p) -- inferred equivalent call
	return v + flat(vector3_3) * math.min(passTime, p.PassLeadMax or 1.2) * (p.PassLeadShare or 0.85) -- inferred equivalent call
end

function Tactics.passLaunch(p: number, callback, p2)
	local passLaunch = p2.PassLaunch or { 36, 105 }
	local v = passLaunch[1]
	local v2 = passLaunch[2]
	local passTime = Tactics.passTime(p, p2)

	if callback(v2, passTime) < p then
		return v2
	end

	if p <= callback(v, passTime) then
		return v
	end

	for _ = 1, 30 do
		local midpoint = (v + v2) / 2

		if callback(midpoint, passTime) < p then
			v = midpoint
		else
			v2 = midpoint
		end
	end

	return (v + v2) / 2
end

return Tactics