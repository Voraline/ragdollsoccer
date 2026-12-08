--!native
local PoleSim = {}
PoleSim.__index = PoleSim

PoleSim.SAMPLES = 16
PoleSim.MAX_BEND = 1.45
PoleSim.BEND_KNEE = 0.9
PoleSim.MAX_PUSH_SPEED = 12
PoleSim.SLEEP_TIP = 0.0004
PoleSim.MAX_PUSH_BEND = 1.2

local v = { 1.8751041, 4.6940911, 7.8547574 }
local v2 = { 0.7340955, 1.0184664, 0.9992245 }

local function shape(i: number, p: number) -- 5 equivalent calls inferred from this helper
	local v3 = v[i]
	local v4 = v2[i]
	local v5 = v3 * p
	local v6 = math.cosh(v5)
	local v7 = math.sinh(v5)
	local v8 = math.cos(v5)
	local v9 = math.sin(v5)
	return v6 - v8 - v4 * (v7 - v9), v3 * (v7 + v9 - v4 * (v6 - v8))
end

function PoleSim.new(data)
	local length = data.length
	local samples = PoleSim.SAMPLES
	local object = setmetatable({}, PoleSim)
	object.length = length
	object.ds = length / samples
	object.mass = {}
	object.omega = {}
	object.compliance = {}
	object.zeta = {}
	object.phi = {}
	object.dphi = {}
	local v3 = 6.283185307179586 * data.frequency

	for i = 1, 3 do
		local total = 0

		for j = 0, 256 do
			local v4 = shape(i, j / 256) -- inferred equivalent call
			total += ((j == 0 or j == 256) and 1 or j % 2 == 1 and 4 or 2) * v4 * v4
		end

		local v4 = data.massPerLength * length * total / 768
		local v5 = v3 * (v[i] / v[1]) ^ 2
		local mass = object.mass
		local omega = object.omega
		local zeta = object.zeta
		local damping = data.damping
		mass[i] = v4
		omega[i] = v5
		zeta[i] = damping
		object.compliance[i] = 1 / (v4 * v5 * v5)
		local v6 = table.create(samples + 1)
		local v7 = table.create(samples + 1)

		for j = 0, samples do
			local v8, v9 = shape(i, j / samples) -- inferred equivalent call
			local v10 = j + 1
			local v11 = j + 1
			local v12 = v9 / length
			v6[v10] = v8
			v7[v11] = v12
		end

		local phi = object.phi
		local dphi = object.dphi
		phi[i] = v6
		dphi[i] = v7
	end

	object.qx = { 0, 0, 0 }
	object.vx = { 0, 0, 0 }
	object.qz = { 0, 0, 0 }
	object.vz = { 0, 0, 0 }
	object.fx = { 0, 0, 0 }
	object.fz = { 0, 0, 0 }
	object.q0x = { 0, 0, 0 }
	object.q0z = { 0, 0, 0 }
	object.pushed = false
	object.points = table.create(samples + 1, Vector3.new(0, 0, 0))
	object.tangents = table.create(samples + 1, Vector3.new(0, 1, 0))
	object.asleep = true
	object:updateShape()
	return object
end

function PoleSim:shapesAt(p: number)
	local v3 = math.clamp(p / self.length, 0, 1)
	local v4 = shape(1, v3) -- inferred equivalent call
	local v5 = shape(2, v3) -- inferred equivalent call
	local v6 = shape(3, v3) -- inferred equivalent call
	return v4, v5, v6
end

function PoleSim:velocityAt(p: number)
	local shapesAt, v3, v4 = self:shapesAt(p)
	local vx = self.vx
	local vz = self.vz
	return (Vector3.new(vx[1] * shapesAt + vx[2] * v3 + vx[3] * v4, 0, vz[1] * shapesAt + vz[2] * v3 + vz[3] * v4))
end

function PoleSim:inverseMassAt(p: number)
	local shapesAt, v3, v4 = self:shapesAt(p)
	local mass = self.mass
	return shapesAt * shapesAt / mass[1] + v3 * v3 / mass[2] + v4 * v4 / mass[3]
end

function PoleSim:displacementAt(p: number)
	local shapesAt, v3, v4 = self:shapesAt(p)
	local qx = self.qx
	local qz = self.qz
	return (Vector3.new(qx[1] * shapesAt + qx[2] * v3 + qx[3] * v4, 0, qz[1] * shapesAt + qz[2] * v3 + qz[3] * v4))
end

function PoleSim:stiffnessAt(p: number)
	local shapesAt, v3, v4 = self:shapesAt(p)
	local compliance = self.compliance
	local v5 = shapesAt * shapesAt * compliance[1] + v3 * v3 * compliance[2] + v4 * v4 * compliance[3]

	if v5 < 1e-12 then
		return 1000000000000
	end

	return 1 / v5
end

function PoleSim:applyImpulse(p: number, vector3: Vector3)
	local v3 = { self:shapesAt(p) }

	for i = 1, 3 do
		local v4 = v3[i] / self.mass[i]
		self.vx[i] += vector3.X * v4
		self.vz[i] += vector3.Z * v4
	end

	self.asleep = false
end

function PoleSim:addForce(p: number, vector3: Vector3)
	local v3 = { self:shapesAt(p) }

	for i = 1, 3 do
		self.fx[i] += vector3.X * v3[i]
		self.fz[i] += vector3.Z * v3[i]
	end
end

function PoleSim:push(p: number, vector3: Vector3, p2: number?)
	local v3 = { self:shapesAt(p) }
	local compliance = self.compliance
	local v4 = v3[1] * v3[1] * compliance[1] + v3[2] * v3[2] * compliance[2] + v3[3] * v3[3] * compliance[3]

	if v4 < 1e-12 then
		return
	end

	if p2 then
		local displacementAt = self:displacementAt(p)
		local v5 = math.max(p2 * v4, displacementAt.Magnitude)
		local v6 = displacementAt + Vector3.new(vector3.X, 0, vector3.Z)

		if v5 < v6.Magnitude then
			v6 = v6.Unit * v5
		end

		vector3 = v6 - displacementAt
	end

	local qx = self.qx
	local qz = self.qz

	for i = 1, 3 do
		local v5 = v3[i] * compliance[i] / v4
		qx[i] += vector3.X * v5
		qz[i] += vector3.Z * v5
	end

	local shapesAt, v5, v6 = self:shapesAt(self.length)
	local magnitude = Vector3.new(
		qx[1] * shapesAt + qx[2] * v5 + qx[3] * v6,
		0,
		qz[1] * shapesAt + qz[2] * v5 + qz[3] * v6
	).Magnitude
	local v7 = PoleSim.MAX_PUSH_BEND * self.length

	if v7 < magnitude then
		local v8 = v7 / magnitude

		qx[1] *= v8
		qz[1] *= v8
		qx[2] *= v8
		qz[2] *= v8
		qx[3] *= v8
		qz[3] *= v8
	end

	self.pushed = true
	self.asleep = false
	self:updateShape()
end

function PoleSim:finishPushes(p: number)
	if not self.pushed then
		return
	end

	self.pushed = false

	if p <= 0 then
		return
	end

	local qx = self.qx
	local qz = self.qz
	local q0x = self.q0x
	local q0z = self.q0z
	local vx = self.vx
	local vz = self.vz

	for i = 1, 3 do
		vx[i] = (qx[i] - q0x[i]) / p
		vz[i] = (qz[i] - q0z[i]) / p
	end

	local magnitude = self:velocityAt(self.length).Magnitude

	if PoleSim.MAX_PUSH_SPEED < magnitude then
		local v3 = PoleSim.MAX_PUSH_SPEED / magnitude

		vx[1] *= v3
		vz[1] *= v3
		vx[2] *= v3
		vz[2] *= v3
		vx[3] *= v3
		vz[3] *= v3
	end

	self:updateShape()
end

local function sane(list): boolean -- 4 equivalent calls inferred from this helper
	for i = 1, 2 do
		local item = list[i]

		if item ~= item or math.abs(item) > 1000 then
			return false
		end
	end

	local item = list[3]
	return item == item and not (math.abs(item) > 1000)
end

local function oscillate(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local v3 = p3 / (p4 * p4)
	local v4 = p - v3
	local v5 = p4 * math.sqrt(1 - p5 * p5)
	local v6 = math.exp(-p5 * p4 * p6)
	local v7 = math.cos(v5 * p6)
	local v8 = math.sin(v5 * p6)
	local v9 = v6 * (v4 * v7 + (p2 + p5 * p4 * v4) / v5 * v8)
	local v10 = v6 * (p2 * v7 - (p4 * p4 * v4 + p5 * p4 * p2) / v5 * v8)
	return v3 + v9, v10
end

function PoleSim:step(p: number): boolean
	local qx = self.qx
	local vx = self.vx
	local qz = self.qz
	local vz = self.vz
	local fx = self.fx
	local fz = self.fz

	local v3 = fx[1] ~= 0 or fz[1] ~= 0 or fx[2] ~= 0 or fz[2] ~= 0 or (fx[3] ~= 0 or fz[3] ~= 0 or false)

	if self.asleep and not v3 then
		return false
	end

	local point = self.points[#self.points]
	table.move(qx, 1, 3, 1, self.q0x)
	table.move(qz, 1, 3, 1, self.q0z)

	for i = 1, 3 do
		local v4 = self.mass[i]
		local v5 = self.omega[i]
		local v6 = self.zeta[i]
		local v7, v8 = oscillate(qx[i], vx[i], fx[i] / v4, v5, v6, p)
		qx[i] = v7
		vx[i] = v8
		local v9, v10 = oscillate(qz[i], vz[i], fz[i] / v4, v5, v6, p)
		qz[i] = v9
		vz[i] = v10
		fx[i] = 0
		fz[i] = 0
	end

	if sane(qx) then -- inferred equivalent call
		if sane(vx) then -- inferred equivalent call
			if sane(qz) then -- inferred equivalent call
				if not sane(vz) then -- inferred equivalent call
					qx[1] = 0
					vx[1] = 0
					qz[1] = 0
					vz[1] = 0
					qx[2] = 0
					vx[2] = 0
					qz[2] = 0
					vz[2] = 0
					qx[3] = 0
					vx[3] = 0
					qz[3] = 0
					vz[3] = 0
				end
			else
				qx[1] = 0
				vx[1] = 0
				qz[1] = 0
				vz[1] = 0
				qx[2] = 0
				vx[2] = 0
				qz[2] = 0
				vz[2] = 0
				qx[3] = 0
				vx[3] = 0
				qz[3] = 0
				vz[3] = 0
			end
		else
			qx[1] = 0
			vx[1] = 0
			qz[1] = 0
			vz[1] = 0
			qx[2] = 0
			vx[2] = 0
			qz[2] = 0
			vz[2] = 0
			qx[3] = 0
			vx[3] = 0
			qz[3] = 0
			vz[3] = 0
		end
	else
		qx[1] = 0
		vx[1] = 0
		qz[1] = 0
		vz[1] = 0
		qx[2] = 0
		vx[2] = 0
		qz[2] = 0
		vz[2] = 0
		qx[3] = 0
		vx[3] = 0
		qz[3] = 0
		vz[3] = 0
	end

	self:updateShape()
	local magnitude = (self.points[#self.points] - point).Magnitude

	if v3 or not (magnitude < PoleSim.SLEEP_TIP) then
		self.asleep = false
	else
		local point2 = self.points[#self.points]

		if Vector3.new(point2.X, 0, point2.Z).Magnitude < 0.002 then
			qx[1] = 0
			vx[1] = 0
			qz[1] = 0
			vz[1] = 0
			qx[2] = 0
			vx[2] = 0
			qz[2] = 0
			vz[2] = 0
			qx[3] = 0
			vx[3] = 0
			qz[3] = 0
			vz[3] = 0

			self:updateShape()
			self.asleep = true
		end
	end

	return true
end

function PoleSim:updateShape()
	local samples = PoleSim.SAMPLES
	local qx = self.qx
	local qz = self.qz
	local dphi = self.dphi
	local points = self.points
	local tangents = self.tangents
	local MAX_BEND = PoleSim.MAX_BEND
	local BEND_KNEE = PoleSim.BEND_KNEE
	local ds = self.ds

	points[1] = Vector3.new(0, 0, 0)
	local v3 = Vector3.new(0, 1, 0)

	for i = 1, samples + 1 do
		local v4 = qx[1] * dphi[1][i] + qx[2] * dphi[2][i] + qx[3] * dphi[3][i]
		local v5 = qz[1] * dphi[1][i] + qz[2] * dphi[2][i] + qz[3] * dphi[3][i]
		local v6 = math.sqrt(v4 * v4 + v5 * v5)
		local v7

		if v6 < 1e-7 then
			v7 = Vector3.new(0, 1, 0)
		else
			local v8

			if v6 < BEND_KNEE then
				v8 = v6
			else
				v8 = BEND_KNEE + (MAX_BEND - BEND_KNEE) * math.tanh((v6 - BEND_KNEE) / (MAX_BEND - BEND_KNEE))
			end

			local v9 = math.sin(v8) / v6
			v7 = Vector3.new(v4 * v9, math.cos(v8), v5 * v9)
		end

		tangents[i] = v7

		if i > 1 then
			points[i] = points[i - 1] + (v3 + v7).Unit * ds
		end

		v3 = v7
	end
end

function PoleSim.pointAt(data, p: number)
	local samples = PoleSim.SAMPLES
	local v3 = math.clamp(p / data.ds, 0, samples)
	local v4 = math.min(math.floor(v3), samples - 1)
	local v5 = v3 - v4
	local points = data.points
	local tangents = data.tangents
	return points[v4 + 1]:Lerp(points[v4 + 2], v5), tangents[v4 + 1]:Lerp(tangents[v4 + 2], v5).Unit
end

return PoleSim