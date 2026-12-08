local function flat(vector3: Vector3) -- 1 equivalent call inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local Bodies = {}

function Bodies.net(sim2, p)
	local v = sim2.wakeMin + Vector3.new(1, 1, 1) * p.WAKE_MARGIN
	local v2 = sim2.wakeMax - Vector3.new(1, 1, 1) * p.WAKE_MARGIN
	return {
		sim = sim2,
		near = function(p2, vector3: Vector3): boolean
			local sim = p2.sim
			local v3 = sim.cf:PointToObjectSpace(vector3) / sim.scale
			local v4 = 3 / sim.scale + 1
			return v3.X > v.X - v4
				and v3.X < v2.X + v4
				and v3.Y > v.Y - v4
				and v3.Y < v2.Y + v4
				and v3.Z > v.Z - v4
				and v3.Z < v2.Z + v4
		end,
		step = function(self, p2: number, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, data, flag: boolean)
			local sim = self.sim
			local v3 = sim:step(p2, vector3, data.radius, vector3_2, data.mass, data.gravity, true)

			if not flag or v3 == Vector3.new(0, 0, 0) then
				return nil, nil, nil
			end

			local sleptBall = sim.sleptBall
			local sleepHold = sim.sleepHold

			if
				sim.asleep
				and sleptBall
				and sleepHold
				and sleepHold.Y * sim.scale > 0.5 * data.mass * data.gravity
				and vector3_2.Magnitude < 1
			then
				return -vector3_2, -vector3_3, sim.cf:PointToWorldSpace(sleptBall * sim.scale) - vector3
			end

			return v3 / data.mass, nil, nil
		end
	}
end

function Bodies.pole(data)
	local foot = data.foot
	local vector3 = Vector3.new(0, data.height, 0)
	local radius = data.radius
	local v = foot - Vector3.new(radius, 0, radius)
	local v2 = foot + vector3 + Vector3.new(radius, radius, radius)
	local v3 = 1 / data.studsPerM
	local v4 = { lastKey = nil, lastJ = 0, lastS = 0, lastN = Vector3.new(1, 0, 0) }

	local function gap(vector3_2: Vector3, p: number) -- 1 equivalent call inferred from this helper
		local v5 = math.clamp((vector3_2.Y - foot.Y) / data.height, 0, 1)
		local v6 = vector3_2 - (foot + vector3 * v5)
		local magnitude = v6.Magnitude
		return
			magnitude - radius - p,
			not (magnitude > 1e-6) and Vector3.new(1, 0, 0) or v6 / magnitude,
			v5 * data.poleHeightM
	end

	function v4.sweep(_, vector3_2: Vector3, vector3_3: Vector3, p: number, p2: number, p3: number)
		local function at(p4: number) -- 4 equivalent calls inferred from this helper
			return vector3_2 + vector3_3 * p4 - Vector3.new(0, 1, 0) * (p * 0.5 * p4 * p4)
		end

		local v5 = at(p2) -- inferred equivalent call
		local v6 = p3 + 0.05
		local min = vector3_2:Min(v5)
		local max = vector3_2:Max(v5)

		if
			min.X > v2.X + v6
			or max.X < v.X - v6
			or min.Y > v2.Y + v6
			or max.Y < v.Y - v6
			or min.Z > v2.Z + v6
			or max.Z < v.Z - v6
		then
			return nil, nil, nil
		end

		local v7 = math.clamp((vector3_2.Y - foot.Y) / data.height, 0, 1)
		local v8 = vector3_2 - (foot + vector3 * v7)
		local magnitude = v8.Magnitude
		local v9 = magnitude - radius - p3
		local v10 = not (magnitude > 1e-6) and Vector3.new(1, 0, 0) or v8 / magnitude
		v7 *= data.poleHeightM

		if v9 <= 0 then
			return 0, vector3_2 - v10 * v9, v10
		end

		local v11 = math.clamp(math.ceil((v5 - vector3_2).Magnitude / 0.08), 1, 200)
		local v12 = 0

		for i = 1, v11 do
			local v13 = p2 * i / v11
			local v14 = at(v13) -- inferred equivalent call
			local v15 = math.clamp((v14.Y - foot.Y) / data.height, 0, 1)
			local v16 = v14 - (foot + vector3 * v15)
			local magnitude2 = v16.Magnitude
			local v17 = magnitude2 - radius - p3

			if magnitude2 > 1e-6 then
				local _ = v16 / magnitude2
			end

			local _ = v15 * data.poleHeightM

			if v17 <= 0 then
				for _ = 1, 10 do
					local midpoint = (v12 + v13) / 2
					local v18 = at(midpoint) -- inferred equivalent call
					local v19 = math.clamp((v18.Y - foot.Y) / data.height, 0, 1)
					local v20 = v18 - (foot + vector3 * v19)
					local magnitude3 = v20.Magnitude
					local v21 = magnitude3 - radius - p3

					if magnitude3 > 1e-6 then
						local _ = v20 / magnitude3
					end

					local _ = v19 * data.poleHeightM

					if v21 <= 0 then
						v13 = midpoint
					else
						v12 = midpoint
					end
				end

				local v18 = at(v12) -- inferred equivalent call
				local _, v19 = gap(v18, p3) -- inferred equivalent call
				return v12, v18, v19
			end

			v12 = v13
		end

		return nil, nil, nil
	end

	function v4.bounce(_, vector3_2: Vector3, vector: Vector3, vector2: Vector3, vector3_3: Vector3, p)
		local radius2 = p.radius
		local v5 = math.clamp((vector3_2.Y - foot.Y) / data.height, 0, 1)
		local v6 = vector3_2 - (foot + vector3 * v5)
		local magnitude = v6.Magnitude
		local _ = magnitude - radius - radius2

		if magnitude > 1e-6 then
			local _ = v6 / magnitude
		end

		local lastS = v5 * data.poleHeightM
		local vector4 = flat(vector3_3) -- inferred equivalent call
		local v7 = vector:Dot(vector3_3) * v3

		if v7 >= 0 then
			v4.lastJ = 0
			return vector3_2 + vector3_3 * 0.01, vector, vector2
		end

		local v8 = 1 / math.max(p.mass, 0.05)
		local v9 = data.inverseMassAt(lastS) * vector4:Dot(vector4)
		local lastJ = -((not (-v7 > 1) and 0 or data.restitution) + 1) * v7 / (v8 + v9)
		v4.lastJ = lastJ
		v4.lastS = lastS
		v4.lastN = vector4
		local v10 = vector3_3 * (lastJ * v8 / v3)
		local v11 = -(vector - vector3_3 * vector:Dot(vector3_3) + vector2:Cross(-vector3_3 * radius2)) / 3.5
		local v12 = data.friction * v10.Magnitude

		if v12 < v11.Magnitude then
			v11 = not (v11.Magnitude > 1e-9) and Vector3.new(0, 0, 0) or v11.Unit * v12
		end

		return
			vector3_2 + vector3_3 * 0.01,
			vector + v10 + v11,
			vector2 + (-vector3_3 * radius2):Cross(v11) / (0.4 * radius2 * radius2)
	end

	function v4.touched(_, _: Vector3, _: Vector3, _: Vector3, _: Vector3, _, lastKey: string)
		if lastKey == v4.lastKey or v4.lastJ <= 0 then
			return
		end

		v4.lastKey = lastKey
		data.hit(v4.lastS, -v4.lastN * v4.lastJ)
	end

	return v4
end

return Bodies