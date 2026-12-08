local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local FrameShake = {}
FrameShake.__index = FrameShake

FrameShake.FULL_HIT = 160
FrameShake.MIN_HIT = 10
FrameShake.MAX_SCALE = 1.6
FrameShake.MODES = {
	bar = { hz = 7, decay = 0.32, amount = 0.65 },
	post = { hz = 8, decay = 0.28, amount = 0.45 },
	sway = { hz = 3.5, decay = 0.45, amount = 0.16 },
	twist = { hz = 4.5, decay = 0.4, amount = 0.14 },
	hit = { hz = 16, decay = 0.08, amount = 0.14, width = 0.45 }
}

FrameShake.NET_REACH = 0.3
FrameShake.NET_EDGE = 0.6
FrameShake.NET_WAVE = 12
FrameShake.SETTLE = 0.02
FrameShake.RING_SPACING = 0.2
FrameShake.DRAW_HZ = 60
FrameShake.FAR = 100
FrameShake.FAR_HZ = 20
FrameShake.LOW_HZ = 30

local function mainPath(p: number)
	local result = {}
	local function straight(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number)
		local magnitude = (vector3_2 - vector3).Magnitude
		local v = math.max(1, (math.round(magnitude / p)))

		for i = 1, v - 1 do
			table.insert(result, { vector3:Lerp(vector3_2, i / v), vector3_3, p2 + magnitude * i / v })
		end
	end
	table.insert(result, { Vector3.new(0, 3.72, 0), Vector3.new(0, 0, 1), 0 })
	straight(Vector3.new(0, 3.72, 0), Vector3.new(0, 3.72, 2.42), Vector3.new(0, 0, 1), 0)

	for _, v in { 1, -1 } do
		local v2 = v * 3.64

		local v3 = v == 1 and 2.42 or 9.825663706143592

		if v == -1 then
			straight(Vector3.new(0, 3.64, 2.5), Vector3.new(0, -3.64, 2.5), -Vector3.new(0, 1, 0), 2.545663706143592)
		end

		for i = 0, 12 do
			local v4 = i / 12 * 1.5707963267948966

			if v ~= 1 then
				v4 = 1.5707963267948966 + v4
			end

			table.insert(result, {
				Vector3.new(0, v2 + math.cos(v4) * 0.08, math.sin(v4) * 0.08 + 2.42),
				Vector3.new(0, -math.sin(v4), (math.cos(v4))),
				v3 + 0.12566370614359174 * i / 12
			})
		end
	end

	straight(Vector3.new(0, -3.72, 2.42), Vector3.new(0, -3.72, 0), -Vector3.new(0, 0, 1), 9.951327412287183)
	table.insert(result, { Vector3.new(0, -3.72, 0), -Vector3.new(0, 0, 1), 12.371327412287183 })
	return result
end

local function build(RING_SPACING: number)
	local result = {}
	local result2 = {}
	local result3 = {}
	local result4 = {}
	local function ring(vector3: Vector3, vector: Vector3, p: number, p2: number, vector3_2: Vector3, p3: number, p4: number)
		local unit = vector:Cross(vector3_2).Unit
		local unit2 = unit:Cross(vector).Unit
		local v = #result + 1

		for i = 0, p2 - 1 do
			local v2 = 6.283185307179586 * i / p2
			local v3 = unit2 * math.cos(v2) + unit * math.sin(v2)
			table.insert(result, vector3 + v3 * p)
			table.insert(result2, v3)
			table.insert(result4, { p3, p4 })
		end

		return v
	end

	local function bridge(p: number, p2: number, p3: number)
		for i = 0, p3 - 1 do
			local v = (i + 1) % p3
			table.insert(result3, { p + i, p2 + i, p2 + v })
			table.insert(result3, { p + i, p2 + v, p + v })
		end
	end
	local function cap(vector3: Vector3, p: number, p2: number, vector3_2: Vector3, p3: number)
		local v = #result + 1
		table.insert(result, vector3)
		table.insert(result2, vector3_2)
		table.insert(result4, { p3, 1 })
		local v2 = #result + 1

		for i = 0, p2 - 1 do
			table.insert(result, result[p + i])
			table.insert(result2, vector3_2)
			table.insert(result4, { p3, 1 })
		end

		for i = 0, p2 - 1 do
			table.insert(result3, { v, v2 + i, v2 + (i + 1) % p2 })
		end
	end

	local v = mainPath(RING_SPACING)
	local v2 = {}

	for k, v3 in v do
		v2[k] = ring(v3[1], v3[2], 0.06, 24, Vector3.new(1, 0, 0), v3[3], 1)
	end

	for i = 1, #v2 - 1 do
		bridge(v2[i], v2[i + 1], 24)
	end

	cap(v[1][1], v2[1], 24, -Vector3.new(0, 0, 1), 0)
	cap(v[#v][1], v2[#v2], 24, -Vector3.new(0, 0, 1), 12.371327412287183)

	local function bar(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number)
		local unit = (vector3_2 - vector3).Unit
		local v3 = math.abs(unit.Z) < 0.9 and Vector3.new(0, 0, 1) or Vector3.new(1, 0, 0)
		bridge(ring(vector3, unit, 0.025, 10, v3, p, p2), ring(vector3_2, unit, 0.025, 10, v3, p, p3), 10)
	end

	for _, v3 in { 3.72, -3.72 } do
		local v4 = v3 > 0 and 2.482831853071796 or 9.888495559215388
		bar(Vector3.new(0, v3, 2.5), Vector3.new(1.6, v3, 2.5), v4, 1, 0)
		bar(Vector3.new(1.6, v3, 2.5), Vector3.new(2, v3, 0.025), 0, 0, 0)
		bar(Vector3.new(0, v3, 0.025), Vector3.new(2, v3, 0.025), 0, 0, 0)
	end

	bar(Vector3.new(2, -3.72, 0.025), Vector3.new(2, 3.72, 0.025), 0, 0, 0)
	bar(Vector3.new(1.6, -3.72, 2.5), Vector3.new(1.6, 3.72, 2.5), 0, 0, 0)

	local function sphere(vector3: Vector3, p: number)
		local v3 = #result + 1
		local function add(vector3_2: Vector3) -- 3 equivalent calls inferred from this helper
			table.insert(result, vector3 + vector3_2 * p)
			table.insert(result2, vector3_2)
			table.insert(result4, { 0, 0 })
		end

		add(Vector3.new(0, 0, 1)) -- inferred equivalent call

		for i = 1, 5 do
			local v4 = 3.141592653589793 * i / 6

			for j = 0, 9 do
				local v5 = 6.283185307179586 * j / 10
				add(Vector3.new(math.sin(v4) * math.cos(v5), math.sin(v4) * math.sin(v5), (math.cos(v4)))) -- inferred equivalent call
			end
		end

		local v4 = #result + 1
		add(-Vector3.new(0, 0, 1)) -- inferred equivalent call

		for i = 0, 9 do
			table.insert(result3, { v3, v3 + 1 + i, v3 + 1 + (i + 1) % 10 })
		end

		for i = 0, 3 do
			local v5 = v3 + 1 + i * 10
			local v6 = v5 + 10

			for j = 0, 9 do
				local v7 = (j + 1) % 10
				table.insert(result3, { v5 + j, v6 + j, v6 + v7 })
				table.insert(result3, { v5 + j, v6 + v7, v5 + v7 })
			end
		end

		local v5 = v3 + 1 + 40

		for i = 0, 9 do
			table.insert(result3, { v4, v5 + (i + 1) % 10, v5 + i })
		end
	end

	for _, v3 in { 3.72, -3.72 } do
		sphere(Vector3.new(1.6, v3, 2.5), 0.03)
		sphere(Vector3.new(2, v3, 0.025), 0.025)
	end

	for k, v3 in result3 do
		local v4 = v3[1]
		local v5 = v3[2]
		local v6 = v3[3]

		if not ((result[v5] - result[v4]):Cross(result[v6] - result[v4]):Dot(result2[v4] + result2[v5] + result2[v6]) < 0) then
			continue
		end

		result3[k] = { v4, v6, v5 }
	end

	return result, result2, result3, result4
end

FrameShake.build = build

function FrameShake.checksum(items)
	local total = 0

	for k, item in items do
		total += ((k - 1) % 7 + 1) * (item.X * 1.1 + item.Y * 2.3 + item.Z * 3.7)
	end

	return math.round(total * 1000) / 1000
end

local v = nil
local function nearest(vector3: Vector3)
	if not v then
		v = mainPath(0.05)
	end

	local v2 = 1e999
	local v3 = 0

	for i = 1, #v - 1 do
		local v4 = v[i]
		local v5 = v[i + 1]
		local vector = v5[1] - v4[1]
		local dot = vector:Dot(vector)
		local v6 = not (dot > 0) and 0 or math.clamp((vector3 - v4[1]):Dot(vector) / dot, 0, 1)
		local magnitude = (vector3 - (v4[1] + vector * v6)).Magnitude

		if not (magnitude < v2) then
			continue
		end

		v3 = v4[3] + (v5[3] - v4[3]) * v6
		v2 = magnitude
	end

	return v3, v2
end

local function tangentAt(p: number) -- 1 equivalent call inferred from this helper
	if p <= 2.42 then
		return Vector3.new(0, 0, 1)
	end

	if p < 2.545663706143592 then
		local v2 = (p - 2.42) / 0.08
		return (Vector3.new(0, -math.sin(v2), (math.cos(v2))))
	end

	if p <= 9.825663706143592 then
		return -Vector3.new(0, 1, 0)
	end

	if p < 9.951327412287183 then
		local v2 = 1.5707963267948966 + (p - 9.825663706143592) / 0.08
		return (Vector3.new(0, -math.sin(v2), (math.cos(v2))))
	end

	return -Vector3.new(0, 0, 1)
end

local function swayShape(p: number) -- 1 equivalent call inferred from this helper
	if p < 2.482831853071796 then
		return (p / 2.482831853071796) ^ 2
	end

	if p > 9.888495559215388 then
		return ((12.371327412287183 - p) / 2.4828318530717954) ^ 2
	end

	return 1
end

local function sideOf(p: number) -- 1 equivalent call inferred from this helper
	return (math.clamp(1 - 2 * (p - 2.482831853071796) / 7.405663706143592, -1, 1))
end

local v2 = {
	bar = function(p: number)
		if p > 2.482831853071796 and p < 9.888495559215388 then
			return (math.sin(3.141592653589793 * (p - 2.482831853071796) / 7.405663706143592))
		end

		return 0
	end,
	postA = function(p: number)
		if p < 2.482831853071796 then
			return (math.sin(3.141592653589793 * p / 2.482831853071796))
		end

		return 0
	end,
	postB = function(p: number)
		if p > 9.888495559215388 then
			return (math.sin(3.141592653589793 * (12.371327412287183 - p) / 2.4828318530717954))
		end

		return 0
	end,
	sway = swayShape,
	twist = function(p: number)
		return swayShape(p) * sideOf(p) -- inferred equivalent call
	end
}

local function placement(frame, vector3: Vector3)
	local v3 = frame.Size.Y / 2.56
	local v4 = frame.Position.X > vector3.X and 1 or -1
	local vector3_2 = Vector3.new(
		frame.Position.X - v4 * frame.Size.X / 2 + v4 * 0.06 * v3,
		frame.Position.Y - frame.Size.Y / 2,
		frame.Position.Z
	)
	local function toWorld(vector3_3: Vector3)
		return vector3_2 + Vector3.new(v4 * vector3_3.X, vector3_3.Z, vector3_3.Y) * v3
	end

	local function dirToWorld(vector3_3: Vector3)
		return (Vector3.new(v4 * vector3_3.X, vector3_3.Z, vector3_3.Y))
	end

	local function fromWorld(vector3_3: Vector3)
		local v5 = (vector3_3 - vector3_2) / v3
		return (Vector3.new(v4 * v5.X, v5.Z, v5.Y))
	end

	local function dirFromWorld(vector3_3: Vector3)
		return (Vector3.new(v4 * vector3_3.X, vector3_3.Z, vector3_3.Y))
	end

	return toWorld, dirToWorld, fromWorld, dirFromWorld, v3
end

function FrameShake.new(frame, vector3: Vector3, sim)
	local v3, v4, fromWorld, dirFromWorld = placement(frame, vector3)
	local v5, v6, v7, v8 = build(FrameShake.RING_SPACING)
	local cframe = frame.CFrame
	local success, result = pcall(function()
		return AssetService:CreateEditableMesh()
	end)

	if not (success and result) then
		return nil
	end

	local v9 = table.create(#v5)
	local v10 = Vector3.new(1, 1, 1) * 1e999
	local v11 = Vector3.new(-1, -1, -1) * 1e999

	for k, v12 in v5 do
		v9[k] = cframe:PointToObjectSpace(v3(v12))
		v10 = v10:Min(v9[k])
		v11 = v11:Max(v9[k])
	end

	local midpoint = (v10 + v11) / 2
	local v12 = table.create(#v5)
	local v13 = table.create(#v5)
	local units = table.create(#v5)

	for k in v5 do
		v9[k] -= midpoint
		units[k] = cframe:VectorToObjectSpace(v4(v6[k])).Unit
		v12[k] = result:AddVertex(v9[k])
		v13[k] = result:AddNormal(units[k])
	end

	for _, v14 in v7 do
		local v15 = v14[1]
		local v16 = v14[2]
		local v17 = v14[3]

		if (v9[v16] - v9[v15]):Cross(v9[v17] - v9[v15]):Dot(units[v15] + units[v16] + units[v17]) < 0 then
			v17, v16 = v16, v17
		end

		result:SetFaceNormals(result:AddTriangle(v12[v15], v12[v16], v12[v17]), { v13[v15], v13[v16], v13[v17] })
	end

	local v14 = {}
	local moving = {}
	local carriers = {}

	for k in v5 do
		local v15 = v8[k][1]
		local v16 = v8[k][2]

		if not (v16 > 0) then
			continue
		end

		local v17 = v14[v15]

		if not v17 then
			table.insert(carriers, v15)
			v17 = #carriers
			v14[v15] = v17
		end

		table.insert(moving, { v12[k], v9[k], v17, v16 })
	end

	local success2, result2 = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromObject(result), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		})
	end)

	if not (success2 and result2) then
		result:Destroy()
		return nil
	end

	result2.Name = frame.Name .. "Live"

	result2.Archivable = false
	result2.Anchored = true
	result2.CanCollide = false
	result2.CanQuery = false
	result2.CanTouch = false
	result2.CastShadow = frame.CastShadow
	result2.Color = frame.Color
	result2.Material = frame.Material
	result2.MaterialVariant = frame.MaterialVariant
	result2.Reflectance = frame.Reflectance
	result2.Transparency = 1
	result2.CFrame = cframe * CFrame.new(midpoint)
	result2.Parent = workspace

	local object = setmetatable({}, FrameShake)
	object.frame = frame
	object.part = result2
	object.em = result
	object.fromWorld = fromWorld
	object.dirFromWorld = dirFromWorld
	object.carriers = carriers
	object.moving = moving

	object.radius = (v11 - v10).Magnitude / 2 + 2
	object.shown = false
	object.drawnAt = -1e999

	local v15 = v4(Vector3.new(1, 0, 0))
	local v16 = v4(Vector3.new(0, 1, 0))
	local v17 = v4(Vector3.new(0, 0, 1))
	object.toLocal = {
		cframe:VectorToObjectSpace(v15),
		cframe:VectorToObjectSpace(v16),
		cframe:VectorToObjectSpace(v17)
	}

	if sim and sim.ems and sim.setDrawOffsets then
		local NET_REACH = FrameShake.NET_REACH
		local NET_EDGE = FrameShake.NET_EDGE
		local rimOnly = sim.rimOnly
		local knots = {}

		for k, v18 in sim.g.rest do
			local v19, v20 = nearest(fromWorld(sim.cf:PointToWorldSpace(v18 * sim.scale)))
			local v21 = v20 < 0.001 and 0 or v20

			local v22 = not (v21 < NET_EDGE) and 0 or math.exp(-v21 / NET_REACH) * (1 - (v21 / NET_EDGE) ^ 2) ^ 2

			if v22 > 0.01 and v19 > 0.05 and v19 < 12.321327412287182 and (rimOnly == nil or rimOnly[k]) then
				table.insert(knots, {
					k,
					v19,
					v22,
					v21 / FrameShake.NET_WAVE
				})
			end
		end

		object.sim = sim
		object.knots = knots
		local cf = sim.cf

		object.toNet = {
			cf:VectorToObjectSpace(v15) / sim.scale,
			cf:VectorToObjectSpace(v16) / sim.scale,
			cf:VectorToObjectSpace(v17) / sim.scale
		}
	end

	object.events = {}
	object.lastKey = -1e999
	object.bound = nil
	return object
end

local function ringTime() -- 1 equivalent call inferred from this helper
	local maxDecay = 0

	for _, v3 in FrameShake.MODES do
		maxDecay = math.max(maxDecay, v3.decay)
	end

	return maxDecay * 4 + 1 / FrameShake.NET_WAVE
end

local function swing(mode, p: number) -- 2 equivalent calls inferred from this helper
	if p <= 0 then
		return 0
	end

	return math.exp(-p / mode.decay) * math.sin(6.283185307179586 * mode.hz * p)
end

function FrameShake:hit(vector3: Vector3, vector: Vector3, vector3_2: Vector3, vector3_3: Vector3, _, p: string)
	local lastKey = tonumber(p) or 0

	if math.abs(lastKey - self.lastKey) < 0.05 then
		return
	end

	local magnitude = (vector3_2 - vector).Magnitude

	if magnitude < FrameShake.MIN_HIT or vector:Dot(vector3_3) >= 0 then
		return
	end

	self.lastKey = lastKey
	local shakeScale = self.frame:GetAttribute("ShakeScale")
	local v3 = math.min(
		(magnitude - FrameShake.MIN_HIT) / (FrameShake.FULL_HIT - FrameShake.MIN_HIT),
		FrameShake.MAX_SCALE
	) * (type(shakeScale) ~= "number" and 1 or math.max(shakeScale, 0))

	if v3 <= 0 then
		return
	end

	local v4 = nearest(self.fromWorld(vector3))

	local vector2 = self.dirFromWorld(-vector3_3)
	local vector3_4 = Vector3.new(vector2.X, 0.5 * vector2.Y, 0)
	local v5 = tangentAt(v4) -- inferred equivalent call
	local modes = FrameShake.MODES
	local v6 = {
		{ modes.bar, v2.bar, (Vector3.new(vector2.X, 0, vector2.Z)) },
		{ modes.post, v2.postA, (Vector3.new(vector2.X, vector2.Y, 0)) },
		{ modes.post, v2.postB, (Vector3.new(vector2.X, vector2.Y, 0)) },
		{ modes.sway, v2.sway, vector3_4 },
		{ modes.twist, v2.twist, vector3_4 }
	}

	local width = modes.hit.width
	local function bump(p2: number)
		local v7 = (p2 - v4) / width
		return math.exp(-v7 * v7) * math.min(1, p2 / 0.4, (12.371327412287183 - p2) / 0.4)
	end

	table.insert(v6, { modes.hit, bump, vector2 - v5 * vector2:Dot(v5) })

	local toLocal = self.toLocal
	local v7 = {
		start = os.clock(),
		modes = {},
		along = {},
		net = {},
		size = {}
	}

	for _, v8 in v6 do
		local v9 = v8[1]
		local v10 = v8[2]
		local v11 = v8[3]
		local v12 = v9.amount * v3 * v10(v4)

		if not (math.abs(v12) > 0.0001 and v11.Magnitude > 0.0001) then
			continue
		end

		local v13 = toLocal[1] * v11.X + toLocal[2] * v11.Y + toLocal[3] * v11.Z
		local v14 = table.create(#self.carriers)
		local maxMagnitude = 0

		for k, carrier in self.carriers do
			v14[k] = v13 * (v12 * v10(carrier))
			maxMagnitude = math.max(maxMagnitude, v14[k].Magnitude)
		end

		table.insert(v7.modes, v9)
		table.insert(v7.along, v14)
		table.insert(v7.size, maxMagnitude)

		if not self.knots then
			continue
		end

		local toNet = self.toNet
		local v15 = toNet[1] * v11.X + toNet[2] * v11.Y + toNet[3] * v11.Z
		local v16 = table.create(#self.knots)

		for k, knot in self.knots do
			v16[k] = v15 * (v12 * v10(knot[2]) * knot[3])
		end

		table.insert(v7.net, v16)
	end

	if #v7.modes == 0 then
		return
	end

	local total = 0
	local v8 = ringTime() -- inferred equivalent call

	while total < v8 do
		local total2 = 0

		for k, mode in v7.modes do
			total2 += v7.size[k] * math.exp(-total / mode.decay)
		end

		if total2 < FrameShake.SETTLE then
			break
		end

		total += 0.02
	end

	v7.done = math.min(total + FrameShake.NET_EDGE / FrameShake.NET_WAVE, v8)
	table.insert(self.events, v7)

	if not self.bound then
		self.bound = "GoalFrameShake_" .. self.frame:GetFullName()
		RunService:BindToRenderStep(self.bound, Enum.RenderPriority.Camera.Value - 2, function()
			self:update()
		end)
	end
end

local function show(state, shown: boolean) -- 2 equivalent calls inferred from this helper
	if state.shown ~= shown then
		state.shown = shown
		state.part.Transparency = not shown and 1 or state.frame.Transparency
		state.frame.LocalTransparencyModifier = shown and 1 or 0
	end
end

local function drawNow(state, now: number): boolean
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		local v3 = state.part.Position - currentCamera.CFrame.Position
		local magnitude = v3.Magnitude

		if state.radius < magnitude then
			local viewportSize = currentCamera.ViewportSize
			local v4 = math.tan(math.rad(currentCamera.FieldOfView) / 2)
			local v5 = v4 * viewportSize.X / math.max(viewportSize.Y, 1)

			if math.atan((math.sqrt(v5 * v5 + v4 * v4))) < math.acos((math.clamp(
				currentCamera.CFrame.LookVector:Dot(v3) / magnitude,
				-1,
				1
			))) - math.asin(state.radius / magnitude) then
				return false
			end
		end

		local v4

		if FrameShake.FAR < magnitude then
			v4 = FrameShake.FAR_HZ
		else
			v4 = FrameShake.DRAW_HZ
		end

		local localPlayer = Players.LocalPlayer

		if localPlayer and localPlayer:GetAttribute("LowPerf") == true then
			v4 = math.min(v4, FrameShake.LOW_HZ)
		end

		if now - state.drawnAt < 0.8 / v4 then
			return false
		end
	end

	state.drawnAt = now
	return true
end

function FrameShake:update()
	local now = os.clock()
	local events = self.events

	for i = #events, 1, -1 do
		if now - events[i].start > events[i].done then
			table.remove(events, i)
		end
	end

	if #events == 0 then
		show(self, false) -- inferred equivalent call

		if self.sim then
			self.sim:setDrawOffsets(nil)
		end

		if self.bound then
			RunService:UnbindFromRenderStep(self.bound)
			self.bound = nil
		end
	else
		if not drawNow(self, now) then
			return
		end

		local v3 = table.create(#self.carriers, Vector3.new(0, 0, 0))

		for _, event in events do
			local v4 = now - event.start

			for k, mode in event.modes do
				local v5 = swing(mode, v4) -- inferred equivalent call

				if v5 == 0 then
					continue
				end

				local v6 = event.along[k]

				for i = 1, #v3 do
					v3[i] += v6[i] * v5
				end
			end
		end

		local em = self.em

		for _, v4 in self.moving do
			em:SetPosition(v4[1], v4[2] + v3[v4[3]] * v4[4])
		end

		show(self, true) -- inferred equivalent call
		local knots = self.knots

		if knots then
			local v4 = {}

			for k, knot in knots do
				local total = Vector3.new(0, 0, 0)

				for _, event in events do
					local v5 = now - event.start - knot[4]

					if not (v5 > 0) then
						continue
					end

					for k2, mode in event.modes do
						total += event.net[k2][k] * swing(mode, v5) -- inferred equivalent call
					end
				end

				v4[knot[1]] = total
			end

			self.sim:setDrawOffsets(v4)
		end
	end
end

function FrameShake:destroy()
	if self.bound then
		RunService:UnbindFromRenderStep(self.bound)
		self.bound = nil
	end

	if self.sim and self.sim.setDrawOffsets then
		self.sim:setDrawOffsets(nil)
	end

	self.frame.LocalTransparencyModifier = 0
	self.part:Destroy()
	self.em:Destroy()
end

return FrameShake