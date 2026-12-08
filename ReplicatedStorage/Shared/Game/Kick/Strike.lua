require(script.Parent:WaitForChild("Families"))
local Flight = require(script.Parent:WaitForChild("Flight"))
local Rules = require(script.Parent:WaitForChild("Rules"))

local v = {}

local function flat(vector3: Vector3) -- 5 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function gauss(rng) -- 2 equivalent calls inferred from this helper
	local v2 = math.max(rng:NextNumber(), 1e-9)
	local number = rng:NextNumber()
	return math.sqrt(math.log(v2) * -2) * math.cos(6.283185307179586 * number)
end

function v.speedFor(data, value: number, flag: boolean?)
	local v2 = math.clamp(value, 0, 1)
	local v3

	if flag and data.shotSpeed then
		v3 = data.shotSpeed
	else
		v3 = data.speed
	end

	local v4 = flag and not data.header
	local v5

	if v4 then
		v5 = math.min(v3[1] + Rules.KickButton.BaseLift, v3[2])
	else
		v5 = v3[1]
	end

	local v6

	if v4 then
		v6 = v3[2] * Rules.KickButton.FullPower
	else
		v6 = v3[2]
	end

	return v5 + (v6 - v5) * v2
end

function v.spinFor(p, value: number, p2: number, vector3: Vector3)
	local v2 = math.clamp(value, 0, 1) * 0.55 + 0.45
	local v3 = p.side * v2 * (p2 == 1 and -1 or 1)
	local v4 = p.back * v2
	return Flight.spinFrom(vector3, v3, v4), v3, v4
end

local function within(value: number, p: number) -- 2 equivalent calls inferred from this helper
	local v2 = math.sqrt((math.max((Rules.Server.MaxSpin - 1) ^ 2 - p * p, 0)))
	return (math.clamp(value, -v2, v2))
end

local function groundLaunch(family, charge: number) -- 2 equivalent calls inferred from this helper
	local v2 = math.clamp(charge, 0, 1)
	return family.launch[1] + (family.launch[2] - family.launch[1]) * v2 * v2
end

function v.perfect(data)
	local family = data.family

	local speedFor = v.speedFor(family, data.charge, data.exact)
	local aim = data.aim
	local v2 = flat(aim.dir) -- inferred equivalent call
	local v3 = not (v2.Magnitude > 0.0001) and Vector3.new(0, 0, -1) or v2.Unit
	local _, v4, v5 = v.spinFor(family, data.charge, data.foot, v3)

	local v6 = within(((data.straight or data.exact) and 0 or v4) + (data.curve or 0), v5) -- inferred equivalent call

	if aim.kind == "Point" and aim.point then
		local solve, v7, v8, v9 = Flight.solve(
			data.from,
			aim.point,
			speedFor,
			v6,
			v5,
			data.P,
			data.groundY,
			math.max(family.launch[2] * 2.2, 0.5235987755982988),
			family.minLaunch
		)
		local v10 = math.asin((math.clamp(solve.Unit.Y, -1, 1)))

		local v11 = groundLaunch(family, data.charge) -- inferred equivalent call

		if not data.exact or family.header or not (v9 > 2 or v11 + 0.13962634015954636 < v10) then
			return solve, v7, v10, v8, v9
		end

		local solve2, v12, v13, v14 = Flight.solve(
			data.from,
			aim.point,
			speedFor,
			v6,
			v5,
			data.P,
			data.groundY,
			v11,
			v11
		)

		if not (v9 > 2) and v13 ~= 1e999 and not (v14 <= 1.5) then
			return solve, v7, v10, v8, v9
		end

		if v13 == 1e999 then
			v13 = nil
		end

		return solve2, v12, v11, v13, v14
	else
		local v7

		if aim.kind == "Loft" and aim.launch then
			v7 = aim.launch
		elseif aim.kind == "Loft" then
			local loftLaunch = family.loftLaunch or family.launch
			local v8 = loftLaunch[1]
			v7 = v8 + (loftLaunch[2] - v8) * math.clamp(aim.loft or 0.5, 0, 1)

			if aim.rise then
				v7 = math.max(v7, aim.rise)
			end
		else
			v7 = groundLaunch(family, data.charge) -- inferred equivalent call
		end

		return
			(v3 * math.cos(v7) + Vector3.new(0, 1, 0) * math.sin(v7)) * speedFor,
			Flight.spinFrom(v3, v6, v5),
			v7,
			nil,
			0
	end
end

function v.solve(data)
	local family = data.family
	local perfect, vector, v2, flightTime, miss = v.perfect(data)
	local magnitude = perfect.Magnitude
	local v3 = flat(perfect) -- inferred equivalent call
	local unit

	if v3.Magnitude > 0.0001 then
		unit = v3.Unit
	else
		unit = flat(data.aim.dir).Unit -- inferred equivalent call
	end

	local v4 = math.clamp(data.charge, 0, 1)
	local maxBand = Rules.Charge.MaxBand
	local v5 = math.max(v4 - maxBand, 0) / (1 - maxBand)
	local v6 = family.error * (v4 * 0.6 + 0.55 + 1 * v5 * v5) * Rules.Miss.Scale * (data.errorScale or 1)
	local rng = data.rng or Random.new()
	local v7 = gauss(rng) * v6 * 2.2 -- inferred equivalent call
	local v8 = gauss(rng) * v6 * 2.6 -- inferred equivalent call

	local v9 = (data.straight or data.exact) and 0 or v7

	local v10 = data.exact and 0 or v8

	local speed = magnitude * math.max(1 - 0.5 * (v9 * v9 + v10 * v10), 0.55)

	local launch = v2 - v10 * 0.42

	if data.maxLaunch then
		launch = math.clamp(launch, 0, data.maxLaunch)
	end

	local v11 = v9 * 0.3
	local v12

	if data.straight or data.exact then
		v12 = vector.Y
	else
		v12 = vector.Y + v9 * 60 * (v4 * 0.5 + 0.5)
	end

	local v13 = vector:Dot((unit:Cross(Vector3.new(0, 1, 0)))) - v10 * 45
	local v14 = within(v12, v13) -- inferred equivalent call
	local v15 = CFrame.Angles(0, v11, 0) * unit
	local vel = (v15 * math.cos(launch) + Vector3.new(0, 1, 0) * math.sin(launch)) * speed
	local spinFrom = Flight.spinFrom(v15, v14, v13)

	local pace = data.pace

	if pace and pace > 0 and pace < 1 then
		vel *= pace
		spinFrom *= pace
		speed *= pace

		if flightTime then
			flightTime /= pace
		end
	end

	return {
		vel = vel,
		spin = spinFrom,
		speed = speed,
		launch = launch,
		contact = Vector2.new(v9, v10),
		bootSpeed = magnitude / family.ratio,
		flightTime = flightTime,
		miss = miss
	}
end

function v.paceFor(p: string?, data, p2, data2, vector3: Vector3, p3: number?)
	local selected = p3 or Rules.Pace.Scale

	if p ~= "Shoot" or type(data) ~= "table" or data.header or data.bicycle or data.dive then
		return nil
	end

	if type(selected) ~= "number" or not (selected > 0 and selected < 1) then
		return nil
	end

	if
		type(p2) ~= "table"
		or not p2.exact
		or type(data2) ~= "table"
		or data2.kind ~= "Point"
		or type(data2.lineX) ~= "number"
		or data2.lob
		or typeof(data2.dir) ~= "Vector3"
	then
		return nil
	end

	local v2 = flat(vector3) -- inferred equivalent call
	local v3 = flat(data2.dir) -- inferred equivalent call

	if
		v2.Magnitude < Rules.Pace.MinSpeed
		or v3.Magnitude < 0.0001
		or v2.Unit:Dot(v3.Unit) < math.cos(Rules.Pace.MaxAngle)
	then
		return nil
	end

	return selected
end

return table.freeze(v)