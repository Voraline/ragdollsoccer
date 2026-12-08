local Flight = {}

local Rules = require(script.Parent.Parent:WaitForChild("Dribble"):WaitForChild("Rules"))
local BALL_RADIUS = Rules.BALL_RADIUS

local vector3 = Vector3.new(0, -BALL_RADIUS, 0)

Flight.STEP = 1 / 120
Flight.RADIUS = BALL_RADIUS

local v = {
	Gravity = 46,
	AirDrag = 1,
	Curve = 1,
	Bounce = 0.7,
	Friction = 0.5,
	RollingResistance = 4.7
}

local function attr(instance, attributeName: string) -- 6 equivalent calls inferred from this helper
	local attribute

	if instance then
		attribute = instance:GetAttribute(attributeName)
	end

	if type(attribute) == "number" then
		return attribute
	end

	return v[attributeName]
end

function Flight.params(instance)
	local airDrag = math.max(attr(instance, "AirDrag"), 0) -- inferred equivalent call
	return {
		gravity = attr(instance, "Gravity"), -- inferred equivalent call
		airDrag = airDrag,
		curve = attr(instance, "Curve"), -- inferred equivalent call
		bounce = math.clamp(attr(instance, "Bounce"), 0, 1), -- inferred equivalent call
		friction = math.clamp(attr(instance, "Friction"), 0, 2), -- inferred equivalent call
		roll = math.max(attr(instance, "RollingResistance"), 0), -- inferred equivalent call
		rollDrag = 0.024366064765727467 * airDrag * 0.213
	}
end

Flight.DEFAULT_PARAMS = table.freeze(Flight.params(nil))

function Flight.rollParams(p)
	return { roll = p.roll, drag = p.rollDrag }
end

function Flight.airAccel(vector3_2: Vector3, vector: Vector3, p)
	local magnitude = vector3_2.Magnitude

	if magnitude <= 0.05 then
		return Vector3.new(0, 0, 0)
	end

	local v2 = magnitude * 0.213
	local v3 = math.clamp((v2 - 9) / 6, 0, 1)
	local v4 = 0.45 - v3 * 0.2 * v3 * (3 - v3 * 2)
	local v5 = -vector3_2 * (0.05414681059050548 * v4 * p.airDrag * v2)
	local vector2 = vector - vector3_2 * (vector:Dot(vector3_2) / (magnitude * magnitude))
	local magnitude2 = vector2.Magnitude

	if magnitude2 > 0.001 then
		local v6 = math.min(110 / 213 * magnitude2 / magnitude, 0.3) * p.curve
		return v5 + vector2:Cross(vector3_2) * (0.05414681059050548 * v6 * v2 / magnitude2)
	end

	return v5
end

local function flat(vector3_2: Vector3) -- 22 equivalent calls inferred from this helper
	return (Vector3.new(vector3_2.X, 0, vector3_2.Z))
end

function Flight.rollingSpin(vector3_2: Vector3)
	return (Vector3.new(0, 1, 0)):Cross(flat(vector3_2)) / BALL_RADIUS -- inferred equivalent call
end

local function slipOf(vector3_2: Vector3, vector: Vector3) -- 3 equivalent calls inferred from this helper
	return flat(flat(vector3_2) + vector:Cross(vector3)) -- inferred equivalent call
end

Flight.slip = slipOf

local function bounceOff(vector3_2: Vector3, total: Vector3, p)
	local v2 = -vector3_2.Y
	local v3 = v2 * p.bounce
	local v4 = slipOf(vector3_2, total) -- inferred equivalent call
	local magnitude = v4.Magnitude
	local v5 = flat(vector3_2) -- inferred equivalent call

	if magnitude > 0.0001 then
		local v6 = math.min(p.friction * (p.bounce + 1) * v2, magnitude * (2 / 3) / 1.6666666666666665)
		local v7 = v4 / magnitude
		v5 -= v7 * v6

		total += vector3:Cross(-v7 * v6) / (2 / 3 * BALL_RADIUS * BALL_RADIUS)
	end

	return Vector3.new(v5.X, v3, v5.Z), total
end

function Flight.toGround(vector3_2: Vector3, vector3_3: Vector3)
	return flat(vector3_2), vector3_3 -- inferred equivalent call
end

function Flight.atRest(vector3_2: Vector3, vector: Vector3): boolean
	return flat(vector3_2).Magnitude < 0.001 and slipOf(vector3_2, vector).Magnitude < 0.001 -- inferred equivalent call
end

local function rollStep(vector3_2: Vector3, vector3_3: Vector3, vector: Vector3, p: number, data)
	local v2 = flat(vector3_3) -- inferred equivalent call
	local v3 = slipOf(v2, vector) -- inferred equivalent call
	local magnitude = v3.Magnitude

	if magnitude >= 0.001 and p > 0 then
		local v4 = v3 / magnitude
		local v5 = data.friction * data.gravity
		local v6 = v5 * 2.5
		local v7

		if v6 > 0 then
			v7 = math.min(magnitude / v6, p)
		else
			v7 = p
		end

		local function acc(vector3_4: Vector3) -- 2 equivalent calls inferred from this helper
			local v8 = -v4 * v5
			local magnitude2 = vector3_4.Magnitude

			if magnitude2 >= 0.001 then
				return v8 + (flat(Flight.airAccel(vector3_4, vector, data)) - vector3_4 / magnitude2 * data.roll) -- inferred equivalent call
			end

			return v8
		end

		local v8 = v2 + acc(v2) * (v7 * 0.5) -- inferred equivalent call

		local v9 = v2 + acc(v8) * v7 -- inferred equivalent call
		local v10 = vector3_2 + v8 * v7

		local v11 = vector + vector3:Cross(-v4 * v5) * (v7 / (2 / 3 * BALL_RADIUS * BALL_RADIUS))
		local v12 = data.roll / BALL_RADIUS * v7
		local v13 = math.abs(v11.Y) <= v12 and 0 or v11.Y - math.sign(v11.Y) * v12
		local vector3_4 = Vector3.new(v11.X, v13, v11.Z)

		if p <= v7 then
			return v10, v9, vector3_4
		end

		return rollStep(v10, v9, Flight.rollingSpin(v9) + Vector3.new(0, v13, 0), p - v7, data)
	else
		local magnitude2 = v2.Magnitude

		if magnitude2 < 0.001 then
			return vector3_2, Vector3.new(0, 0, 0), Vector3.new(0, 0, 0)
		end

		local y = vector.Y
		local function acc(vector3_4: Vector3, y2: number) -- 2 equivalent calls inferred from this helper
			local magnitude3 = vector3_4.Magnitude

			if magnitude3 < 0.001 then
				return Vector3.new(0, 0, 0)
			end

			return flat(Flight.airAccel(vector3_4, Flight.rollingSpin(vector3_4) + Vector3.new(0, y2, 0), data)) - vector3_4 / magnitude3 * data.roll -- inferred equivalent call
		end

		local v4 = acc(flat(v2), y) -- inferred equivalent call
		local vector2 = flat(v2) + v4 * (p * 0.5) -- inferred equivalent call
		local v5 = acc(vector2, y) -- inferred equivalent call
		local vector4 = flat(v2) + v5 * p -- inferred equivalent call

		if vector2:Dot(flat(v2)) <= 0 or vector4:Dot(flat(v2)) <= 0 then -- inferred equivalent call
			local v6 = magnitude2 / math.max(v4.Magnitude, 0.001)
			return vector3_2 + flat(v2) * (math.min(v6, p) * 0.5), Vector3.new(0, 0, 0), Vector3.new(0, 0, 0) -- inferred equivalent call
		end

		local v6 = data.roll / BALL_RADIUS * p
		local v7 = math.abs(y) <= v6 and 0 or y - math.sign(y) * v6
		return vector3_2 + vector2 * p, vector4, Flight.rollingSpin(vector4) + Vector3.new(0, v7, 0)
	end
end

local function airStep(vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: number, p2)
	local vector3_5 = Vector3.new(0, -p2.gravity, 0)
	local v2 = vector3_3 + (vector3_5 + Flight.airAccel(vector3_3, vector3_4, p2)) * (p * 0.5)
	local v3 = vector3_4 * math.exp(p * -0.15 * 0.5)
	local v4 = vector3_5 + Flight.airAccel(v2, v3, p2)
	return vector3_2 + v2 * p, vector3_3 + v4 * p, vector3_4 * math.exp(p * -0.15)
end

Flight.airStep = airStep
Flight.rollStep = rollStep
Flight.bounce = bounceOff
Flight.BOUNCE_MIN = 2

function Flight.simulate(vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, t0: number, p, groundY: number, value: number?, data)
	local v2 = math.min(value or 12, 12)
	local pos = { vector3_2 }
	local vel = { vector3_3 }
	local spin = { vector3_4 }

	local landT = nil
	local rollAt = nil
	local restAt = nil
	local count = 0
	local total = 0
	local v3

	if vector3_2.Y <= groundY + 0.05 then
		v3 = vector3_3.Y <= 2
	else
		v3 = false
	end

	if v3 then
		vector3_2 = Vector3.new(vector3_2.X, groundY, vector3_2.Z)
		vector3_3, vector3_4 = Flight.toGround(vector3_3, vector3_4)
		rollAt = 0
	end

	local v4 = 1

	while total < v2 - 1e-9 do
		if v3 then
			if Flight.atRest(vector3_3, vector3_4) then
				vector3_3 = Vector3.new(0, 0, 0)
				vector3_4 = Vector3.new(0, 0, 0)
				restAt = restAt or total
			else
				vector3_2, vector3_3, vector3_4 = rollStep(vector3_2, vector3_3, vector3_4, 1 / 120, p)
			end
		else
			local vector3_5 = Vector3.new(0, -p.gravity, 0)
			local v5 = vector3_3 + (vector3_5 + Flight.airAccel(vector3_3, vector3_4, p)) * (1 / 240)
			local v6 = vector3_4 * 0.9993751952718163
			local v7 = vector3_5 + Flight.airAccel(v5, v6, p)
			local v8 = vector3_2 + v5 * (1 / 120)
			local v9 = vector3_3 + v7 * (1 / 120)
			local v10 = vector3_4 * 0.9987507809245809

			if v8.Y < groundY and v9.Y < 0 then
				local v11 = math.clamp((vector3_2.Y - groundY) / math.max(vector3_2.Y - v8.Y, 1e-6), 0, 1)
				local v12, v13, v14 = airStep(vector3_2, vector3_3, vector3_4, v11 * (1 / 120), p)
				landT = landT or total + v11 * (1 / 120)
				count += 1
				local v15, v16 = bounceOff(v13, v14, p)
				local vector3_6 = Vector3.new(v12.X, groundY, v12.Z)

				if v15.Y < 2 or count > 40 then
					rollAt = total + v11 * (1 / 120)
					v15, v16 = Flight.toGround(v15, v16)
					v3 = true
				end

				local v17 = (1 - v11) * (1 / 120)

				if v3 then
					v8, v9, v10 = rollStep(vector3_6, v15, v16, v17, p)
				else
					v8, v9, v10 = airStep(vector3_6, v15, v16, v17, p)
				end
			end

			vector3_4 = v10
			vector3_3 = v9
			vector3_2 = v8
		end

		total += 1 / 120
		v4 += 1
		pos[v4] = vector3_2
		vel[v4] = vector3_3
		spin[v4] = vector3_4

		if restAt or data and flat(vector3_2 - data.from):Dot(data.dir) >= data.dist then -- inferred equivalent call
			break
		end
	end

	return {
		t0 = t0,
		n = v4,
		pos = pos,
		vel = vel,
		spin = spin,
		landT = landT,
		rollAt = rollAt,
		restAt = restAt,
		groundY = groundY
	}
end

function Flight.sample(data, p: number)
	local v2 = (p - data.t0) / (1 / 120)

	if v2 <= 0 then
		return data.pos[1], data.vel[1], data.spin[1]
	end

	local n = data.n
	local v3 = math.floor(v2)

	if n <= v3 + 1 then
		local po = data.pos[n]
		local v4 = data.vel[n]
		return po + v4 * ((v2 - (n - 1)) * (1 / 120)), v4, data.spin[n]
	else
		local v4 = v2 - v3
		local po = data.pos[v3 + 1]
		local po2 = data.pos[v3 + 2]
		local v5 = data.vel[v3 + 1]
		local v6 = data.vel[v3 + 2]

		local v7 = v4 * v4
		local v8 = v4 * v4 * v4
		local v9 = v8 * 2 - v7 * 3 + 1
		local v10 = v8 - v7 * 2 + v4
		local v11 = v8 * -2 + v7 * 3
		local v12 = v8 - v7
		local v13 = po * v9 + v5 * (v10 * (1 / 120)) + po2 * v11 + v6 * (v12 * (1 / 120))

		if v13.Y < data.groundY then
			v13 = Vector3.new(v13.X, data.groundY, v13.Z)
		end

		return v13, v5:Lerp(v6, v4), data.spin[v3 + 1]:Lerp(data.spin[v3 + 2], v4)
	end
end

function Flight.advance(vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: number, p2, p3: number)
	if p <= 0 then
		return vector3_2, vector3_3, vector3_4
	end

	local simulate = Flight.simulate(vector3_2, vector3_3, vector3_4, 0, p2, p3, p + 1 / 120)
	return Flight.sample(simulate, p)
end

function Flight.spinFrom(vector3_2: Vector3, p: number, p2: number)
	local v2 = flat(vector3_2) -- inferred equivalent call
	local cross = (not (v2.Magnitude > 0.0001) and Vector3.new(0, 0, -1) or v2.Unit):Cross(Vector3.new(0, 1, 0))
	return Vector3.new(0, 1, 0) * p + cross * p2
end

local function missAt(simulate, vector3_2: Vector3, vector3_3: Vector3)
	local v2 = flat(vector3_3 - vector3_2) -- inferred equivalent call
	local magnitude = v2.Magnitude

	if magnitude < 0.001 then
		return 0, vector3_3.Y - vector3_2.Y, 0
	end

	local vector = v2 / magnitude
	local cross = vector:Cross(Vector3.new(0, 1, 0))

	for i = 2, simulate.n do
		local dot = flat(simulate.pos[i] - vector3_2):Dot(vector) -- inferred equivalent call

		if magnitude <= dot then
			local dot2 = flat(simulate.pos[i - 1] - vector3_2):Dot(vector) -- inferred equivalent call
			local v3 = math.clamp((magnitude - dot2) / math.max(dot - dot2, 1e-6), 0, 1)
			local lerped = simulate.pos[i - 1]:Lerp(simulate.pos[i], v3)
			return (i - 2 + v3) * (1 / 120), vector3_3.Y - lerped.Y, flat(vector3_3 - lerped):Dot(cross) -- inferred equivalent call
		end
	end

	return nil, 0, 0
end

Flight.missAt = missAt

function Flight.solve(from: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number, p4, p5: number, value: number?, value2: number?)
	local v2 = flat(vector3_2 - from) -- inferred equivalent call
	local magnitude = v2.Magnitude
	local dir = not (magnitude > 0.001) and Vector3.new(0, 0, -1) or v2 / magnitude

	local v3 = { from = from, dir = dir, dist = magnitude }

	local v4 = magnitude / math.max(p, 1)
	local v5 = math.atan2(vector3_2.Y - from.Y + p4.gravity * 0.5 * v4 * v4, (math.max(magnitude, 1)))

	local function fly(p6: number, p7: number)
		local v6 = CFrame.Angles(0, p7, 0) * dir
		local v7 = (v6 * math.cos(p6) + Vector3.new(0, 1, 0) * math.sin(p6)) * p
		local spinFrom = Flight.spinFrom(v6, p2, p3)
		local v8, v9, v10 = missAt(
			Flight.simulate(from, v7, spinFrom, 0, p4, p5, math.min(v4 * 3 + 0.5, 12), v3),
			from,
			vector3_2
		)
		return v8, v9, v10, v7, spinFrom
	end

	local v6 = value or 1.2217304763960306
	local v7 = 0
	local v8 = nil

	for _ = 1, 8 do
		local v9 = math.clamp(v5, value2 or -0.17453292519943295, v6)
		local v10, v11, v12, vel, spin = fly(v9, v7)

		if v10 then
			local miss = math.sqrt(v11 * v11 + v12 * v12)
			v8 = (not v8 or miss < v8.miss) and { vel = vel, spin = spin, t = v10, miss = miss } or v8

			if miss < 0.05 then
				break
			end

			local v13 = math.max(magnitude, 1)
			v5 = v9 + v11 / v13 * 0.9
			v7 -= v12 / v13 * 0.9
		else
			v8 = (v8 == nil or v8.t ~= v8.t) and { vel = vel, spin = spin, t = 1e999, miss = 1e999 } or v8

			v5 = math.min(v9 + 0.13962634015954636, v6)
		end
	end

	return v8.vel, v8.spin, v8.t, v8.miss
end

local function n3(p: number) -- 9 equivalent calls inferred from this helper
	return string.format("%.3f", p)
end

function Flight.encode(data)
	local pid = tostring(data.pid)
	local v2 = string.format("%.4f", data.t)
	local v3 = n3(data.pos.X) -- inferred equivalent call
	local v4 = n3(data.pos.Y) -- inferred equivalent call
	local v5 = n3(data.pos.Z) -- inferred equivalent call
	local v6 = n3(data.vel.X) -- inferred equivalent call
	local v7 = n3(data.vel.Y) -- inferred equivalent call
	local v8 = n3(data.vel.Z) -- inferred equivalent call
	local v9 = n3(data.spin.X) -- inferred equivalent call
	local v10 = n3(data.spin.Y) -- inferred equivalent call
	return table.concat({
		"1",
		pid,
		v2,
		v3,
		v4,
		v5,
		v6,
		v7,
		v8,
		v9,
		v10,
		n3(data.spin.Z), -- inferred equivalent call
		tostring(data.by),
		data.family
	}, "|")
end

function Flight.decode(value)
	if type(value) ~= "string" or #value > 300 then
		return nil
	end

	local v2 = string.split(value, "|")

	if #v2 ~= 14 or v2[1] ~= "1" then
		return nil
	end

	local v3 = {}

	for i = 2, 13 do
		local v4 = tonumber(v2[i])

		if v4 == nil or v4 ~= v4 or v4 == 1e999 or v4 == -1e999 then
			return nil
		end

		v3[i] = v4
	end

	return {
		pid = v3[2],
		t = v3[3],
		pos = Vector3.new(v3[4], v3[5], v3[6]),
		vel = Vector3.new(v3[7], v3[8], v3[9]),
		spin = Vector3.new(v3[10], v3[11], v3[12]),
		by = v3[13],
		family = v2[14]
	}
end

return Flight