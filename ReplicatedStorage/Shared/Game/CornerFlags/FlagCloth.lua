--!native
local FlagCloth = {}
FlagCloth.__index = FlagCloth

FlagCloth.COLS = 8
FlagCloth.ROWS = 6
FlagCloth.SUBSTEPS = 6
FlagCloth.STRETCH_PASSES = 1
FlagCloth.AREAL_DENSITY = 0.12
FlagCloth.AIR_DENSITY = 1.2
FlagCloth.PRESSURE_DRAG = 1.1
FlagCloth.SKIN_DRAG = 0.03

FlagCloth.SHEAR_COMPLIANCE = 2
FlagCloth.BEND_COMPLIANCE = 60
FlagCloth.DAMPING = 0.5
FlagCloth.GRAVITY = 9.81
FlagCloth.GROUND_GAP = 0.01
FlagCloth.POLE_GAP = 0.005

function FlagCloth.new(pole, vector: Vector3, width: number, bottom: number, top: number, poleRadius: number)
	local cols = FlagCloth.COLS
	local rows = FlagCloth.ROWS
	local object = setmetatable({}, FlagCloth)
	object.pole = pole
	object.poleRadius = poleRadius
	object.attach = table.create(rows)

	for i = 0, rows - 1 do
		object.attach[i + 1] = bottom + (top - bottom) * i / (rows - 1)
	end

	object.bottom = bottom
	object.top = top
	object.width = width
	local v = width / (cols - 1)
	local v2 = cols * rows
	local v3 = width * (top - bottom)
	local v4 = FlagCloth.AREAL_DENSITY * v3 / v2
	local pos = table.create(v2)
	local prev = table.create(v2)
	local vel = table.create(v2, Vector3.new(0, 0, 0))
	object.pos = pos
	object.prev = prev
	object.vel = vel
	object.invMass = table.create(v2)
	object.force = table.create(v2, Vector3.new(0, 0, 0))
	object.wind = table.create(v2, Vector3.new(0, 0, 0))

	local cross = vector:Cross(Vector3.new(0, 1, 0))
	local v5 = table.create(v2)

	for i = 0, rows - 1 do
		local pointAt = pole:pointAt(object.attach[i + 1])

		for j = 0, cols - 1 do
			local v6 = i * cols + j + 1
			v5[v6] = pointAt + vector * (j * v)
			object.pos[v6] = v5[v6] + cross * (j == 0 and 0 or math.sin(j * 1.7 + i * 2.3) * 0.004)
			object.prev[v6] = object.pos[v6]
			object.invMass[v6] = j == 0 and 0 or 1 / v4
		end
	end

	local la = {}
	local lb = {}
	local magnitudes = {}
	local comp = {}
	local function link(i, p, p2, p3, p4)
		if p2 < 0 or rows <= p2 or p3 < 0 or cols <= p3 then
			return
		end

		local v6 = i * cols + p + 1
		local v7 = p2 * cols + p3 + 1

		if object.invMass[v6] == 0 and object.invMass[v7] == 0 then
			return
		end

		table.insert(la, v6)
		table.insert(lb, v7)
		table.insert(magnitudes, (v5[v6] - v5[v7]).Magnitude)
		table.insert(comp, p4)
	end

	for i = 0, rows - 1 do
		for j = 0, cols - 1 do
			link(i, j, i, j + 1, 0)
			link(i, j, i + 1, j, 0)
		end
	end

	object.stretchLinks = #la

	for i = 0, rows - 1 do
		for j = 0, cols - 1 do
			link(i, j, i + 1, j + 1, FlagCloth.SHEAR_COMPLIANCE)
			link(i, j + 1, i + 1, j, FlagCloth.SHEAR_COMPLIANCE)
		end
	end

	for i = 0, rows - 1 do
		for j = 0, cols - 1 do
			link(i, j, i, j + 2, FlagCloth.BEND_COMPLIANCE)
			link(i, j, i + 2, j, FlagCloth.BEND_COMPLIANCE)
		end
	end

	object.la = la
	object.lb = lb
	object.rest = magnitudes
	object.comp = comp

	local tris = {}

	for i = 0, rows - 2 do
		for j = 0, cols - 2 do
			local v6 = i * cols + j + 1
			local v7 = i * cols + j + 2
			local v8 = v6 + cols
			local v9 = v7 + cols

			if (i + j) % 2 == 0 then
				table.insert(tris, { v6, v7, v9 })
				table.insert(tris, { v6, v9, v8 })
			else
				table.insert(tris, { v6, v7, v8 })
				table.insert(tris, { v7, v9, v8 })
			end
		end
	end

	object.tris = tris
	object.pinFrom = table.create(rows, Vector3.new(0, 0, 0))
	object.pinTo = table.create(rows, Vector3.new(0, 0, 0))
	return object
end

local function solveLinks(pos, invMass, la, lb, rest, comp, p: number, p2: number, p3: number)
	for i = p, p2 do
		local item = la[i]
		local item2 = lb[i]
		local v = invMass[item]
		local v2 = invMass[item2]
		local v3 = pos[item] - pos[item2]
		local magnitude = v3.Magnitude

		if not (magnitude > 1e-9) then
			continue
		end

		local v4 = v3 * ((magnitude - rest[i]) / (v + v2 + comp[i] / p3) / magnitude)
		pos[item] -= v4 * v
		pos[item2] += v4 * v2
	end
end

function FlagCloth:step(p: number, callback, items)
	local cols = FlagCloth.COLS
	local rows = FlagCloth.ROWS
	local pos = self.pos
	local prev = self.prev
	local vel = self.vel
	local invMass = self.invMass
	local force = self.force
	local wind = self.wind
	local la = self.la
	local lb = self.lb
	local rest = self.rest
	local comp = self.comp
	local tris = self.tris
	local count = #pos

	for i = 1, rows do
		self.pinFrom[i] = pos[(i - 1) * cols + 1]
		self.pinTo[i] = self.pole:pointAt(self.attach[i])
	end

	for i = 1, count do
		wind[i] = callback(pos[i])
	end

	local v = p / FlagCloth.SUBSTEPS
	local AIR_DENSITY = FlagCloth.AIR_DENSITY
	local v2 = 0.5 * AIR_DENSITY * FlagCloth.PRESSURE_DRAG
	local v3 = 0.5 * AIR_DENSITY * FlagCloth.SKIN_DRAG
	local vector3 = Vector3.new(0, -FlagCloth.GRAVITY, 0)
	local v4 = math.max(0, 1 - FlagCloth.DAMPING * v)
	local total = Vector3.new(0, 0, 0)

	for i = 1, FlagCloth.SUBSTEPS do
		for j = 1, count do
			force[j] = Vector3.new(0, 0, 0)
		end

		for _, v5 in tris do
			local v6 = v5[1]
			local v7 = v5[2]
			local v8 = v5[3]
			local po = pos[v6]
			local cross = (pos[v7] - po):Cross(pos[v8] - po)
			local magnitude = cross.Magnitude

			if not (magnitude > 1e-9) then
				continue
			end

			local v9 = cross / magnitude
			local v10 = 0.5 * magnitude
			local vector = (wind[v6] + wind[v7] + wind[v8] - vel[v6] - vel[v7] - vel[v8]) / 3
			local dot = vector:Dot(v9)
			local v11 = vector - v9 * dot
			local v12 = (v9 * (v2 * dot * math.abs(dot)) + v11 * (v3 * v11.Magnitude)) * (v10 / 3)
			force[v6] += v12
			force[v7] += v12
			force[v8] += v12
		end

		local v5 = i / FlagCloth.SUBSTEPS

		for j = 1, count do
			prev[j] = pos[j]
			local v6 = invMass[j]

			if not (v6 > 0) then
				continue
			end

			local v7 = vel[j] + (force[j] * v6 + vector3) * v
			vel[j] = v7
			pos[j] += v7 * v
		end

		for j = 1, rows do
			pos[(j - 1) * cols + 1] = self.pinFrom[j]:Lerp(self.pinTo[j], v5)
		end

		local v6 = v * v
		solveLinks(pos, invMass, la, lb, rest, comp, 1, #la, v6)

		for _ = 1, FlagCloth.STRETCH_PASSES do
			solveLinks(pos, invMass, la, lb, rest, comp, 1, self.stretchLinks, v6)
		end

		local GROUND_GAP = FlagCloth.GROUND_GAP

		for j = 1, count do
			if not (invMass[j] > 0) then
				continue
			end

			local v7 = pos[j]

			for _, item in items do
				if item.sphere then
					local v8 = v7 - item.center
					local magnitude = v8.Magnitude

					if magnitude < item.radius and magnitude > 1e-6 then
						v7 = item.center + v8 * (item.radius / magnitude)
					end
				else
					local cframe = item.cframe
					local half = item.half
					local pointToObjectSpace = cframe:PointToObjectSpace(v7)
					local min = pointToObjectSpace:Max(-half):Min(half)
					local v8 = pointToObjectSpace - min
					local magnitude = v8.Magnitude

					if magnitude < item.radius then
						if magnitude > 1e-6 then
							v7 = cframe:PointToWorldSpace(min + v8 * (item.radius / magnitude))
						else
							local v9 = half + Vector3.new(1, 1, 1) * item.radius - pointToObjectSpace:Abs()
							local vector3_2

							if v9.X <= v9.Y and v9.X <= v9.Z then
								vector3_2 = Vector3.new(math.sign(pointToObjectSpace.X) * v9.X, 0, 0)
							elseif v9.Y <= v9.Z then
								vector3_2 = Vector3.new(0, math.sign(pointToObjectSpace.Y) * v9.Y, 0)
							else
								vector3_2 = Vector3.new(0, 0, math.sign(pointToObjectSpace.Z) * v9.Z)
							end

							v7 = cframe:PointToWorldSpace(pointToObjectSpace + vector3_2)
						end
					end
				end
			end

			if v7.Y < GROUND_GAP then
				v7 = Vector3.new(v7.X, GROUND_GAP, v7.Z)
			end

			pos[j] = v7
		end

		if i == FlagCloth.SUBSTEPS then
			self:keepOffPole()
		end

		local v7 = 1 / v

		for j = 1, count do
			if invMass[j] > 0 then
				vel[j] = (pos[j] - prev[j]) * (v7 * v4)
			else
				vel[j] = (pos[j] - prev[j]) * v7
			end
		end

		for j = 1, count do
			total += force[j]
		end
	end

	return Vector3.new(total.X, 0, total.Z) / FlagCloth.SUBSTEPS
end

function FlagCloth:keepOffPole()
	local pole = self.pole
	local points = pole.points
	local ds = pole.ds
	local v = self.poleRadius + FlagCloth.POLE_GAP
	local v2 = math.max(1, math.floor((self.bottom - self.width) / ds) + 1)
	local v3 = #points - 1
	local pos = self.pos
	local invMass = self.invMass

	for i = 1, #pos do
		if not (invMass[i] > 0) then
			continue
		end

		local v4 = pos[i]

		for j = v2, v3 do
			local point = points[j]
			local vector = points[j + 1] - point
			local v5 = math.clamp((v4 - point):Dot(vector) / vector:Dot(vector), 0, 1)
			local v6 = v4 - (point + vector * v5)
			local magnitude = v6.Magnitude

			if magnitude < v and magnitude > 1e-6 then
				v4 = point + vector * v5 + v6 * (v / magnitude)
			end
		end

		pos[i] = v4
	end
end

return FlagCloth