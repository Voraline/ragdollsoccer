local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local parent = script.Parent
local Practice = require((parent:WaitForChild("Practice")))
local Bodies = require((parent:WaitForChild("BallSim"):WaitForChild("Bodies")))
local PoleSim = require((parent:WaitForChild("CornerFlags"):WaitForChild("PoleSim")))

local isClient = RunService:IsClient()

local PracticeGear = {}
PracticeGear.FOLDER = "Gear"
PracticeGear.KINDS = { "Pole", "Mannequin", "Ladder" }
PracticeGear.MAX = { Pole = Practice.MAX_CONES, Mannequin = 3, Ladder = 1 }
PracticeGear.MAX_OUT = 8
PracticeGear.LABEL = { Pole = "POLE", Mannequin = "MANNEQUIN", Ladder = "LADDER" }
PracticeGear.PLURAL = { Pole = "poles", Mannequin = "mannequins", Ladder = "ladders" }
PracticeGear.ASSET = {
	Pole = "GearPole",
	Mannequin = "GearMannequin",
	Ladder = "GearLadder",
	Wall = "GearWall"
}
PracticeGear.KIND = "Gear"
PracticeGear.ID = "GearId"
PracticeGear.AT = "At"
PracticeGear.SIDE = "Side"
PracticeGear.COUNT = { Pole = "GearPoles", Mannequin = "GearMannequins", Ladder = "GearLadders" }

function PracticeGear.outCount(instance)
	local attribute = instance:GetAttribute(Practice.ATTR.Cones)
	local v = type(attribute) ~= "number" and 0 or attribute

	for _, attributeName in PracticeGear.COUNT do
		local attribute2 = instance:GetAttribute(attributeName)
		v += type(attribute2) ~= "number" and 0 or attribute2
	end

	return v
end

PracticeGear.WALL = "TargetWall"
PracticeGear.PICK_GROUP = "PracticePick"
PracticeGear.TURN_STEP = 0.2617993877991494
PracticeGear.TURN_SPEED = 2.0943951023931953
PracticeGear.TURNS = { Mannequin = true, Ladder = true }

local v = {
	0.948,
	5.61,
	0.988,
	5.663,
	0.932,
	6.35,
	0.807,
	6.494,
	0.522,
	6.521,
	0.15,
	6.616,
	0.109,
	6.789,
	-0.001,
	6.858,
	-0.11,
	6.789,
	-0.151,
	6.617,
	-0.522,
	6.521,
	-0.764,
	6.512,
	-0.913,
	6.395,
	-0.975,
	5.628,
	-0.7,
	5.567,
	-0.585,
	5.586,
	-0.492,
	6.032,
	-0.296,
	5.572,
	-0.251,
	5.327,
	-0.251,
	4.947,
	-0.481,
	4.665,
	-0.688,
	4.554,
	-0.756,
	4.425,
	-0.73,
	3.278,
	-0.666,
	3.172,
	-0.32,
	3.164,
	-0.243,
	3.2,
	-0.201,
	4.033,
	-0.096,
	4.077,
	0.151,
	4.074,
	0.203,
	4.027,
	0.247,
	3.194,
	0.579,
	3.163,
	0.707,
	3.199,
	0.758,
	4.433,
	0.645,
	4.589,
	0.476,
	4.664,
	0.238,
	4.988,
	0.266,
	5.482,
	0.491,
	6.031,
	0.568,
	5.62,
	0.614,
	5.566
}

local v2 = {
	0.74,
	7.055,
	0.772,
	7.159,
	0.776,
	7.697,
	0.69,
	7.91,
	0.549,
	8.028,
	0.257,
	8.098,
	-0.299,
	8.094,
	-0.543,
	8.03,
	-0.707,
	7.886,
	-0.78,
	7.673,
	-0.785,
	7.249,
	-0.737,
	7.051,
	-0.579,
	6.919,
	-0.16,
	6.71,
	0.003,
	6.681,
	0.274,
	6.757,
	0.682,
	6.987
}

local v3 = { -0.988, 3.162, 0.988, 6.858 }
local v4 = { -0.785, 6.681, 0.776, 8.098 }

PracticeGear.WALL_SIZE = Vector2.new(40.106, 13.476)

local v5 = {
	{ 11, 6, 1.7 },
	{ 0.4, 7.6, 2.3 },
	{ -11.1, 6.3, 1.9 }
}

Vector3.new(0, PracticeGear.WALL_SIZE.Y / 2, 0)
local vector3 = Vector3.new(PracticeGear.WALL_SIZE.X / 2, PracticeGear.WALL_SIZE.Y / 2, 0.1)
local vector3_2 = Vector3.new(-vector3.X, 0, -0.1)
local vector3_3 = Vector3.new(vector3.X, PracticeGear.WALL_SIZE.Y, 0.1)

PracticeGear.POLE = {
	baseTop = 0.4,
	lengthM = 1.7,
	radius = 0.085,
	studsPerM = 1000 / 213,
	bands = {
		{ 0, 0.3 },
		{ 0.3, 0.5 },
		{ 0.5, 0.8 },
		{ 0.8, 1 },
		{ 1, 1.3 },
		{ 1.3, 1.5 },
		{ 1.5, 1.7 }
	}
}

local pole = PracticeGear.POLE

local v6 = { length = pole.lengthM, massPerLength = 0.35, frequency = 1.6, damping = 0.06 }

local v7 = { MannequinBody = true, MannequinRagdoll = true }

local function sdBox(vector3_4: Vector3, vector3_5: Vector3) -- 4 equivalent calls inferred from this helper
	local v8 = vector3_4:Abs() - vector3_5
	return v8:Max(Vector3.new(0, 0, 0)).Magnitude + math.min(math.max(v8.X, v8.Y, v8.Z), 0)
end

local function sdOutline(x: number, y: number, list)
	local v8 = #list // 2
	local v9 = (x - list[1]) ^ 2 + (y - list[2]) ^ 2
	local v10 = 1

	for i = 1, v8 do
		local item = list[i * 2 - 1]
		local item2 = list[i * 2]
		local item3 = list[v8 * 2 - 1]
		local item4 = list[v8 * 2]
		local v11 = item3 - item
		local v12 = item4 - item2
		local v13 = x - item
		local v14 = y - item2
		local v15 = math.clamp((v13 * v11 + v14 * v12) / (v11 * v11 + v12 * v12), 0, 1)
		local v16 = v13 - v11 * v15
		local v17 = v14 - v12 * v15
		v9 = math.min(v9, v16 * v16 + v17 * v17)
		local v18 = item2 <= y
		local v19 = y < item4
		local v20 = v11 * v14
		local v21 = v12 * v13 < v20

		if v18 and v19 and v21 or not (v18 or v19 or v21) then
			v10 = -v10
		end

		v8 = i
	end

	return v10 * math.sqrt(v9)
end

local function sdSlab(vector3_4: Vector3, p, list, p2: number)
	local v8 = sdBox( -- inferred equivalent call
		vector3_4 - Vector3.new((list[1] + list[3]) / 2, (list[2] + list[4]) / 2, 0),
		Vector3.new((list[3] - list[1]) / 2, (list[4] - list[2]) / 2, p2)
	)

	if v8 > 3 then
		return v8
	end

	local v9 = sdOutline(vector3_4.X, vector3_4.Y, p)
	local v10 = math.abs(vector3_4.Z) - p2
	return math.min(math.max(v9, v10), 0) + math.sqrt(math.max(v9, 0) ^ 2 + math.max(v10, 0) ^ 2)
end

local function sdMannequin(vector3_4: Vector3)
	local v8 = math.min(
		sdBox(vector3_4 - Vector3.new(0, 0.11, 0), Vector3.new(1.45, 0.11, 0.45)), -- inferred equivalent call
		sdBox(vector3_4 - Vector3.new(0, 0.295, 0), Vector3.new(1.275, 0.075, 0.17)) -- inferred equivalent call
	)
	return (math.min(
		math.min(
			math.min(v8, sdBox(vector3_4 - Vector3.new(0, 1.79, 0), Vector3.new(0.6, 1.43, 0)) - 0.065), -- inferred equivalent call
			sdSlab(vector3_4, v, v3, 0.07)
		),
		sdSlab(vector3_4, v2, v4, 0.085)
	))
end

local function sdEllipse(p: number, p2: number, p3: number, p4: number)
	local v8 = math.abs(p)
	local v9 = math.abs(p2)

	local v10 = p3 * p3 - p4 * p4
	local v11 = 0.70710678
	local v12 = 0.70710678

	for _ = 1, 3 do
		local v13 = v10 * v11 * v11 * v11 / p3
		local v14 = -v10 * v12 * v12 * v12 / p4
		local v15 = p3 * v11 - v13
		local v16 = p4 * v12 - v14
		local v17 = v8 - v13
		local v18 = v9 - v14
		local v19 = math.sqrt(v15 * v15 + v16 * v16)
		local v20 = math.max(math.sqrt(v17 * v17 + v18 * v18), 1e-9)
		local v21 = math.clamp((v17 * v19 / v20 + v13) / p3, 0, 1)
		local v22 = math.clamp((v18 * v19 / v20 + v14) / p4, 0, 1)
		local v23 = math.sqrt(v21 * v21 + v22 * v22)
		v11 = v21 / v23
		v12 = v22 / v23
	end

	local v13 = math.sqrt((p3 * v11 - v8) ^ 2 + (p4 * v12 - v9) ^ 2)

	if (v8 / p3) ^ 2 + (v9 / p4) ^ 2 < 1 then
		return -v13
	end

	return v13
end

local function sdWall(vector3_4: Vector3)
	local v8 = PracticeGear.WALL_SIZE.X / 2
	local y = PracticeGear.WALL_SIZE.Y
	local v9 = math.abs(vector3_4.X) - v8
	local v10 = math.abs(vector3_4.Y - y / 2) - y / 2
	local v11 = math.min(math.max(v9, v10), 0) + math.sqrt(math.max(v9, 0) ^ 2 + math.max(v10, 0) ^ 2)

	for _, v12 in v5 do
		local v13 = vector3_4.X - v12[1]
		local v14 = vector3_4.Y - v12[2]
		v11 = math.max(v11, v12[3] - math.sqrt(v13 * v13 + v14 * v14))
	end

	local y2 = vector3_4.Y
	local v12 = not (y / 2 < y2) and 0 or y
	local v13 = math.max(v11, -sdEllipse(math.abs(vector3_4.X) - v8, vector3_4.Y - v12, 7.8, 5))
	local v14 = math.abs(vector3_4.Z) - 0.1
	return math.min(math.max(v13, v14), 0) + math.sqrt(math.max(v13, 0) ^ 2 + math.max(v14, 0) ^ 2)
end

local function sdPoleBase(vector3_4: Vector3)
	local v8 = math.sqrt(vector3_4.X * vector3_4.X + vector3_4.Z * vector3_4.Z) - 0.5499999999999999
	local v9 = math.abs(vector3_4.Y - 0.19) - 0.04000000000000001
	return math.min(math.max(v8, v9), 0) + math.sqrt(math.max(v8, 0) ^ 2 + math.max(v9, 0) ^ 2) - 0.15
end

local function worldBox(at: CFrame, vector3_4: Vector3, vector3_5: Vector3)
	local pointToWorldSpace = at:PointToWorldSpace((vector3_4 + vector3_5) / 2)
	local v8 = (vector3_5 - vector3_4) / 2
	local rightVector = at.RightVector
	local upVector = at.UpVector
	local lookVector = at.LookVector
	local vector3_6 = Vector3.new(
		math.abs(rightVector.X) * v8.X + math.abs(upVector.X) * v8.Y + math.abs(lookVector.X) * v8.Z,
		math.abs(rightVector.Y) * v8.X + math.abs(upVector.Y) * v8.Y + math.abs(lookVector.Y) * v8.Z,
		math.abs(rightVector.Z) * v8.X + math.abs(upVector.Z) * v8.Y + math.abs(lookVector.Z) * v8.Z
	)

	return pointToWorldSpace - vector3_6, pointToWorldSpace + vector3_6
end

local v8 = {}
local v9 = {}
local v10 = {}
local result = {}
local attributeSet = {}
local count = 0
local flag = true
local v11 = nil
local v12 = -1e999
local v13 = {}

local v14 = PoleSim.new(v6)

local v15 = {}

local function watch(child) -- 2 equivalent calls inferred from this helper
	if v13[child] then
		return
	end

	v13[child] = child.AttributeChanged:Connect(function(p: string)
		if p == PracticeGear.AT or p == PracticeGear.KIND or p == PracticeGear.ID then
			flag = true
		end
	end)
end

local function gearFolder()
	local v16 = v11

	if v16 and v16.Parent then
		return v16
	end

	v11 = nil
	local now = os.clock()

	if now - v12 < 1 then
		return nil
	end

	v12 = now
	local child = workspace:FindFirstChild(Practice.FOLDER)
	local folder = child and child:FindFirstChild(PracticeGear.FOLDER)

	if not (folder and folder:IsA("Folder")) then
		return nil
	end

	v11 = folder
	folder.ChildAdded:Connect(function(child2)
		watch(child2) -- inferred equivalent call
		flag = true
	end)
	folder.ChildRemoved:Connect(function(child2)
		local connection = v13[child2]

		if connection then
			connection:Disconnect()
			v13[child2] = nil
		end

		flag = true
	end)

	for _, child2 in folder:GetChildren() do
		watch(child2) -- inferred equivalent call
	end

	flag = true
	return folder
end

PracticeGear.gearFolder = gearFolder

local function rebuild()
	flag = false
	count += 1
	table.clear(v8)
	table.clear(v9)
	table.clear(v10)
	table.clear(result)
	table.clear(attributeSet)
	local v16 = gearFolder()

	if not v16 then
		return
	end

	local v17 = {}

	for _, model in v16:GetChildren() do
		local attribute = model:GetAttribute(PracticeGear.KIND)
		local attribute2 = model:GetAttribute(PracticeGear.AT)
		local attribute3 = model:GetAttribute(PracticeGear.ID)

		if not (model:IsA("Model") and type(attribute) == "string" and typeof(attribute2) == "CFrame") then
			continue
		end

		if type(attribute3) ~= "number" then
			continue
		end

		table.insert(v17, { model = model, kind = attribute, at = attribute2, id = attribute3 })
	end

	table.sort(v17, function(a, b): boolean
		return a.id < b.id
	end)

	for _, v18 in v17 do
		local at = v18.at

		if v18.kind == "Mannequin" then
			local lo, hi = worldBox(at, Vector3.new(-1.45, 0, -0.45), Vector3.new(1.45, 8.11, 0.45))
			table.insert(v8, {
				cf = at,
				lo = lo,
				hi = hi,
				sd = sdMannequin,
				rings = true
			})
			local vector3_4 = Vector3.new(at.LookVector.X, 0, at.LookVector.Z)
			local az = not (vector3_4.Magnitude > 1e-6) and Vector3.new(0, 0, 1) or -vector3_4.Unit
			table.insert(result, {
				c = Vector3.new(at.Position.X, 0, at.Position.Z),
				ax = Vector3.new(-az.Z, 0, az.X),
				az = az,
				hx = 1.4500000476837158,
				hz = 0.44999998807907104
			})
		elseif v18.kind == "Wall" then
			local lo, hi = worldBox(at, vector3_2, vector3_3)
			table.insert(v8, {
				cf = at,
				lo = lo,
				hi = hi,
				sd = sdWall,
				wall = true
			})
			local attribute = v18.model:GetAttribute(PracticeGear.SIDE)

			if attribute == 1 or attribute == -1 then
				attributeSet[attribute] = true
			end

			local vector3_4 = Vector3.new(at.LookVector.X, 0, at.LookVector.Z)
			local az = not (vector3_4.Magnitude > 1e-6) and Vector3.new(0, 0, 1) or -vector3_4.Unit
			table.insert(result, {
				c = Vector3.new(at.Position.X, 0, at.Position.Z),
				ax = Vector3.new(-az.Z, 0, az.X),
				az = az,
				hx = PracticeGear.WALL_SIZE.X / 2 + 0.33,
				hz = 0.1
			})
		elseif v18.kind == "Pole" then
			local lo, hi = worldBox(at, -Vector3.new(0.7, 0, 0.7), Vector3.new(0.7, 0.38, 0.7))
			table.insert(v9, {
				cf = at,
				lo = lo,
				hi = hi,
				sd = sdPoleBase,
				flat = true
			})
			local model = v18.model
			local foot = at.Position + Vector3.new(0, pole.baseTop, 0)
			local height = pole.lengthM * (1000 / 213)
			local radius = pole.radius
			table.insert(v10, {
				model = model,
				foot = foot,
				height = height,
				r = radius,
				lo = foot - Vector3.new(radius, 0, radius),
				hi = foot + Vector3.new(radius, height + radius, radius),
				frame = Bodies.pole({
					foot = foot,
					height = height,
					radius = radius,
					studsPerM = 1000 / 213,
					restitution = 0.45,
					friction = 0.2,
					poleHeightM = pole.lengthM,
					inverseMassAt = function(self: number)
						return v14:inverseMassAt(self)
					end,
					hit = function(p: number, vector3_4: Vector3)
						local v19 = v15[model]

						if v19 then
							v19:applyImpulse(p, vector3_4)
						end
					end
				})
			})
		end
	end
end

local function current() -- 5 equivalent calls inferred from this helper
	if flag or v11 == nil and os.clock() - v12 >= 1 then
		if v11 == nil then
			gearFolder()
		end

		if flag then
			rebuild()
		end
	end
end

local function pathBox(vector3_4: Vector3, vector3_5: Vector3, p: number, p2: number, p3: number)
	local v16 = vector3_4 + vector3_5 * p2 - Vector3.new(0, 1, 0) * (p * 0.5 * p2 * p2)
	local min = vector3_4:Min(v16)
	local max = vector3_4:Max(v16)

	if p > 0 and vector3_5.Y > 0 and vector3_5.Y / p < p2 then
		local v17 = vector3_5.Y / p
		local v18 = vector3_4 + vector3_5 * v17 - Vector3.new(0, 1, 0) * (p * 0.5 * v17 * v17)
		min = min:Min(v18)
		max = max:Max(v18)
	end

	local v17 = Vector3.new(1, 1, 1) * (p3 + 0.05)
	return min - v17, max + v17
end

local function overlaps(vector3_4: Vector3, vector3_5: Vector3, lo: Vector3, hi: Vector3): boolean -- 2 equivalent calls inferred from this helper
	return vector3_4.X <= hi.X
		and vector3_5.X >= lo.X
		and vector3_4.Y <= hi.Y
		and vector3_5.Y >= lo.Y
		and vector3_4.Z <= hi.Z
		and vector3_5.Z >= lo.Z
end

local function distance(p, vector3_4: Vector3) -- 9 equivalent calls inferred from this helper
	return p.sd(p.cf:PointToObjectSpace(vector3_4))
end

local function normal(p, vector3_4: Vector3, vector: Vector3?)
	local v16 = distance(p, vector3_4 + Vector3.new(0.001, 0, 0)) - distance(p, vector3_4 - Vector3.new(0.001, 0, 0)) -- inferred equivalent call
	local v17 = distance(p, vector3_4 + Vector3.new(0, 0.001, 0)) - distance(p, vector3_4 - Vector3.new(0, 0.001, 0)) -- inferred equivalent call
	local vector3_5 = Vector3.new(
		v16,
		v17,
		distance(p, vector3_4 + Vector3.new(0, 0, 0.001)) - distance(p, vector3_4 - Vector3.new(0, 0, 0.001)) -- inferred equivalent call
	)

	if vector3_5.Magnitude > 1e-9 then
		local unit = vector3_5.Unit

		if not (p.flat and vector) then
			return unit
		end

		local vector3_6 = Vector3.new(unit.X, 0, unit.Z)
		local magnitude = Vector3.new(vector.X, 0, vector.Z).Magnitude

		if vector3_6.Magnitude > 0.3 and not (vector.Y < 0 and magnitude < -vector.Y) then
			return vector3_6.Unit
		end

		return unit
	else
		local v18 = vector3_4 - p.cf.Position
		local vector3_6 = Vector3.new(v18.X, 0, v18.Z)

		if vector3_6.Magnitude > 1e-6 then
			return vector3_6.Unit
		end

		return Vector3.new(0, 1, 0)
	end
end

local function sweepSolid(item, vector3_4: Vector3, vector: Vector3, p: number, p2: number, p3: number)
	local function at(p4: number) -- 3 equivalent calls inferred from this helper
		return vector3_4 + vector * p4 - Vector3.new(0, 1, 0) * (p * 0.5 * p4 * p4)
	end

	local v16 = distance(item, vector3_4) - p3 -- inferred equivalent call

	if v16 <= 0 then
		if v16 < -0.4 then
			return nil, nil, nil
		end

		local v17 = normal(item, vector3_4, vector)

		if vector:Dot(v17) >= 0 then
			return nil, nil, nil
		end

		return 0, vector3_4 - v17 * v16, v17
	else
		local v17 = vector.Magnitude + p * p2 + 1e-6
		local v18 = p2 / 48
		local v19 = 0

		for _ = 1, 192 do
			local v20 = math.min(v19 + math.max(v16 / v17, v18), p2)
			v16 = distance(item, at(v20)) - p3 -- inferred equivalent call

			if v16 <= 0 then
				for _ = 1, 12 do
					local midpoint = (v19 + v20) / 2

					if distance(item, at(midpoint)) - p3 <= 0 then -- inferred equivalent call
						v20 = midpoint
					else
						v19 = midpoint
					end
				end

				local v21 = at(v19) -- inferred equivalent call
				local vector2 = vector - Vector3.new(0, 1, 0) * (p * v19)
				local v22 = normal(item, v21, vector2)

				if vector2:Dot(v22) >= 0 then
					return nil, nil, nil
				end

				return v19, v21, v22
			elseif p2 <= v20 then
				return nil, nil, nil
			else
				v19 = v20
			end
		end

		return nil, nil, nil
	end
end

local function sweepList(list, vector3_4: Vector3, vector3_5: Vector3, p: number, p2: number, p3: number)
	current() -- inferred equivalent call

	if #list == 0 then
		return nil, nil, nil
	end

	local v16, v17 = pathBox(vector3_4, vector3_5, p, p2, p3)
	local v18 = nil
	local v19 = nil
	local v20 = nil

	for _, item in list do
		if not overlaps(v16, v17, item.lo, item.hi) then -- inferred equivalent call
			continue
		end

		local v21, v22, v23 = sweepSolid(item, vector3_4, vector3_5, p, p2, p3)

		if not (v21 and (v18 == nil or v21 < v18)) then
			continue
		end

		v20 = v23
		v19 = v22
		v18 = v21
	end

	return v18, v19, v20
end

local v16 = {
	sweep = function(self, vector3_4: Vector3, vector3_5: Vector3, p: number, p2: number, p3: number)
		return sweepList(v8, vector3_4, vector3_5, p, p2, p3)
	end,
	IS_GOAL_FRAME = true,
	gap = function(_, vector3_4: Vector3)
		current() -- inferred equivalent call
		local minValue = 1e999

		for _, v16 in v8 do
			if not (v16.rings and vector3_4.X > v16.lo.X - 2 and vector3_4.X < v16.hi.X + 2 and vector3_4.Z > v16.lo.Z - 2) then
				continue
			end

			if not (vector3_4.Z < v16.hi.Z + 2 and vector3_4.Y < v16.hi.Y + 2) then
				continue
			end

			minValue = math.min(minValue, distance(v16, vector3_4))
		end

		return minValue
	end,
	wallGap = function(_, vector3_4: Vector3)
		current() -- inferred equivalent call
		local minValue = 1e999

		for _, v16 in v8 do
			if not (v16.wall and vector3_4.X > v16.lo.X - 2 and vector3_4.X < v16.hi.X + 2 and vector3_4.Z > v16.lo.Z - 2) then
				continue
			end

			if not (vector3_4.Z < v16.hi.Z + 2 and vector3_4.Y < v16.hi.Y + 2) then
				continue
			end

			minValue = math.min(minValue, distance(v16, vector3_4))
		end

		return minValue
	end
}

local v17 = {
	sweep = function(self, vector3_4: Vector3, vector3_5: Vector3, p: number, p2: number, p3: number)
		return sweepList(v9, vector3_4, vector3_5, p, p2, p3)
	end,
	bounce = function(self, vector3_4: Vector3, vector: Vector3, vector2: Vector3, vector3_5: Vector3, p)
		local radius = p.radius
		local dot = vector:Dot(vector3_5)

		if dot >= 0 then
			return vector3_4 + vector3_5 * 0.01, vector, vector2
		end

		local v17 = -((-dot > 1000 / 213 and 0.3 or 0) + 1) * dot
		local v18 = -(vector - vector3_5 * dot + vector2:Cross(-vector3_5 * radius)) / 3.5
		local v19 = 0.25 * v17

		if v19 < v18.Magnitude then
			v18 = not (v18.Magnitude > 1e-9) and Vector3.new(0, 0, 0) or v18.Unit * v19
		end

		return
			vector3_4 + vector3_5 * 0.01,
			vector + vector3_5 * v17 + v18,
			vector2 + (-vector3_5 * radius):Cross(v18) / (0.4 * radius * radius)
	end
}

local function poleGap(data, vector3_4: Vector3, p: number) -- 1 equivalent call inferred from this helper
	local foot = data.foot
	local v18 = math.clamp((vector3_4.Y - foot.Y) / data.height, 0, 1)
	return (vector3_4 - (foot + Vector3.new(0, 1, 0) * (data.height * v18))).Magnitude - data.r - p
end

local v18 = {}
local frame = nil
function v18:sweep(vector3_4: Vector3, vector3_5: Vector3, p: number, p2: number, p3: number)
	frame = nil
	current() -- inferred equivalent call

	if #v10 == 0 then
		return nil, nil, nil
	end

	local v19, v20 = pathBox(vector3_4, vector3_5, p, p2, p3)
	local v21 = nil
	local v22 = nil
	local v23 = nil

	for _, v24 in v10 do
		if not overlaps(v19, v20, v24.lo, v24.hi) or poleGap(v24, vector3_4, p3) < 0 then -- inferred equivalent call
			continue
		end

		local sweep, v25, v26 = v24.frame:sweep(vector3_4, vector3_5, p, p2, p3)

		if not (sweep and (v21 == nil or sweep < v21)) then
			continue
		end

		frame = v24.frame
		v23 = v26
		v22 = v25
		v21 = sweep
	end

	return v21, v22, v23
end

function v18:bounce(vector3_4: Vector3, vector: Vector3, vector2: Vector3, vector3_5: Vector3, p)
	local v19 = frame

	if not v19 then
		return vector3_4 + vector3_5 * 0.01, vector, vector2
	end

	local bounce, vector4, v20 = v19:bounce(vector3_4, vector, vector2, vector3_5, p)
	local dot = vector4:Dot(vector3_5)

	if dot >= 0 then
		return bounce, vector4, v20
	end

	if dot < -1300 / 213 then
		return vector3_4 - vector3_5 * 0.005, vector4, v20
	end

	local radius = p.radius
	local dot2 = vector:Dot(vector3_5)
	local v21 = -((-dot2 > 1000 / 213 and 0.45 or 0) + 1) * dot2
	local v22 = -(vector - vector3_5 * dot2 + vector2:Cross(-vector3_5 * radius)) / 3.5
	local v23 = 0.2 * v21

	if v23 < v22.Magnitude then
		v22 = not (v22.Magnitude > 1e-9) and Vector3.new(0, 0, 0) or v22.Unit * v23
	end

	v19.lastJ = v21 / (1000 / 213) * p.mass
	return
		vector3_4 + vector3_5 * 0.01,
		vector + vector3_5 * v21 + v22,
		vector2 + (-vector3_5 * radius):Cross(v22) / (0.4 * radius * radius)
end

function v18:touched(vector3_4: Vector3, vector3_5: Vector3, vector3_6: Vector3, vector3_7: Vector3, p, p2: string)
	local v19 = frame

	if v19 then
		v19:touched(vector3_4, vector3_5, vector3_6, vector3_7, p, p2)
	end
end

function PracticeGear.frames()
	return { v16, v17, v18 }
end

function PracticeGear.dribble()
	current() -- inferred equivalent call

	if #result == 0 and next(attributeSet) == nil then
		return nil, nil, count
	end

	return result, attributeSet, count
end

local v19 = {}

local function limbsOf(p, folder)
	local limb = p.limbs[folder]

	if limb and limb.at > os.clock() - 2 then
		return limb.parts
	end

	local parts = {}

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") and v7[part.CollisionGroup] then
			table.insert(parts, part)
		end
	end

	p.limbs[folder] = { at = os.clock(), parts = parts }
	return parts
end

local function simulates(part): boolean -- 1 equivalent call inferred from this helper
	if part.Anchored or part.AssemblyRootPart ~= nil and part.AssemblyRootPart.Anchored then
		return false
	end

	return part.ReceiveAge == 0
end

local function limbDistance(instance, vector3_4: Vector3)
	local halfSize = instance.Size / 2
	local v20 = math.min(halfSize.X, halfSize.Y, halfSize.Z) * 0.9
	local v21 = halfSize - Vector3.new(1, 1, 1) * v20
	local cframe = instance.CFrame
	local pointToObjectSpace = cframe:PointToObjectSpace(vector3_4)
	local v22 = pointToObjectSpace - pointToObjectSpace:Max(-v21):Min(v21)
	local magnitude = v22.Magnitude

	if magnitude > 1e-6 then
		return magnitude - v20, cframe:VectorToWorldSpace(v22 / magnitude)
	end

	local v23 = vector3_4 - cframe.Position
	local vector3_5 = Vector3.new(v23.X, 0, v23.Z)
	local v24 = -v20

	if vector3_5.Magnitude > 1e-6 then
		return v24, vector3_5.Unit
	end

	return v24, Vector3.new(1, 0, 0)
end

local function makeView(model)
	local parts = {}
	local cy = {}

	for i = 1, #pole.bands do
		local part = model:FindFirstChild("Band" .. i)

		if not (part and part:IsA("BasePart")) then
			return nil
		end

		parts[i] = part
		local v20 = part:GetAttribute("CenterY")

		if type(v20) ~= "number" then
			v20 = part.Size.Y / 2 - pole.radius
		end

		cy[i] = v20
	end

	local sim = PoleSim.new(v6)
	v15[model] = sim
	return {
		sim = sim,
		bands = parts,
		cy = cy,
		drawn = false,
		limbs = setmetatable({}, { __mode = "k" })
	}
end

local v20 = {}
local cframes = {}
local function draw(data, vector3_4: Vector3)
	local sim = data.sim

	for k, band in pole.bands do
		local pointAt = sim:pointAt(band[1])
		local v21 = sim:pointAt(band[2]) - pointAt
		local vector = not (v21.Magnitude > 1e-6) and Vector3.new(0, 1, 0) or v21.Unit
		local cross = vector:Cross(Vector3.new(0, 0, 1))
		local v22 = not (cross.Magnitude > 1e-6) and Vector3.new(1, 0, 0) or cross.Unit
		local v23 = vector3_4 + pointAt * (1000 / 213) + vector * data.cy[k]
		table.insert(v20, data.bands[k])
		table.insert(cframes, CFrame.fromMatrix(v23, v22, vector))
	end
end

local v21 = false
local v22 = nil

function PracticeGear.startClient()
	if v21 or not isClient then
		return
	end

	v21 = true

	local World = require((parent:WaitForChild("BallSim"):WaitForChild("World")))
	v22 = World
	RunService.Heartbeat:Connect(function(dt: number)
		local v23 = math.min(dt, 0.05)
		local v24 = gearFolder()

		if not v24 then
			return
		end

		local v25 = {}

		for _, model in CollectionService:GetTagged("MannequinCharacter") do
			local primaryPart = model:IsA("Model")
				and model:IsDescendantOf(workspace)
				and (model.PrimaryPart or model:FindFirstChild("Pelvis"))

			if primaryPart and primaryPart:IsA("BasePart") then
				table.insert(v25, { model = model, at = primaryPart.Position })
			end
		end

		local part = CollectionService:GetTagged("SoccerBall")[1]
		local v26, v27

		if part and part:IsA("BasePart") then
			v26 = part.Size.X / 2
			v27 = v22.ballPosition() or part.Position
		else
			v26 = 0.84
		end

		table.clear(v20)
		table.clear(cframes)

		local v28 = pole.lengthM * (1000 / 213)
		local modelSet = {}

		for _, model in v24:GetChildren() do
			if not (model:IsA("Model") and model:GetAttribute(PracticeGear.KIND) == "Pole") then
				continue
			end

			modelSet[model] = true
			local v29 = v19[model]

			if not v29 then
				v29 = makeView(model)

				if not v29 then
					continue
				end

				v19[model] = v29
			end

			local sim = v29.sim

			local v30 = model:GetPivot().Position + Vector3.new(0, pole.baseTop, 0)
			sim:step(v23)

			local points = sim.points
			local v31 = {}

			for _, v32 in v25 do
				local v33 = v32.at - v30

				if Vector3.new(v33.X, 0, v33.Z).Magnitude > 10 then
					continue
				end

				local y = v33.Y

				if v28 + 6 < y then
					continue
				end

				for _, part2 in limbsOf(v29, v32.model) do
					local v35 = part2.Position - v30
					local halfMagnitude = part2.Size.Magnitude / 2
					local y2 = v35.Y

					if v28 + halfMagnitude < y2 or v35.Y < -halfMagnitude then
						continue
					end

					local magnitude = Vector3.new(v35.X, 0, v35.Z).Magnitude

					if halfMagnitude + 3 < magnitude then
						continue
					end

					for i = 2, #points do
						local v37 = v30 + points[i] * (1000 / 213)

						if not (limbDistance(part2, v37) < pole.radius) then
							continue
						end

						local vel = part2:GetVelocityAtPosition(v37) / (1000 / 213) - sim:velocityAt((i - 1) * sim.ds)
						table.insert(v31, { i = i, part = part2, model = v32.model, vel = vel })
					end
				end
			end

			if #v31 > 0 then
				for _ = 1, 3 do
					for _, v32 in v31 do
						local v33, v34 = limbDistance(v32.part, v30 + sim.points[v32.i] * (1000 / 213))
						local vector3_4 = Vector3.new(v34.X, 0, v34.Z)

						if not (v33 < pole.radius and vector3_4.Magnitude >= 0.3) then
							continue
						end

						local unit = vector3_4.Unit
						local v35 = math.min((pole.radius - v33) / vector3_4.Magnitude, pole.radius * 4 + 1)
						local v36 = math.max(v32.vel:Dot(unit), 0) * 1000 + 300
						sim:push((v32.i - 1) * sim.ds, unit * (v35 / (1000 / 213)), v36)
					end
				end

				local v32 = v31[1]

				for _, v33 in v31 do
					if v33.i > v32.i then
						v32 = v33
					end
				end

				if simulates(v32.part) then -- inferred equivalent call
					local v33 = (v32.i - 1) * sim.ds
					local v34 = sim:displacementAt(v33) * -sim:stiffnessAt(v33)

					if v34.Magnitude > 120 then
						v34 = v34.Unit * 120
					end

					v32.part:ApplyImpulseAtPosition(v34 * (v23 * (1000 / 213)), v30 + sim.points[v32.i] * (1000 / 213))
				end
			end

			if v27 then
				local v32 = v27 - v30

				if Vector3.new(v32.X, 0, v32.Z).Magnitude < v26 + 2 and v32.Y < v28 + v26 then
					for i = 2, #points do
						local v33 = v30 + points[i] * (1000 / 213) - v27
						local vector3_4 = Vector3.new(v33.X, 0, v33.Z)
						local v34 = v33.Magnitude - v26 - pole.radius

						if v34 < 0 and vector3_4.Magnitude > 0.0001 then
							sim:push((i - 1) * sim.ds, vector3_4.Unit * (-v34 / (1000 / 213)), 400)
						end
					end
				end
			end

			sim:finishPushes(v23)

			if sim.asleep then
				if v29.drawn then
					draw(v29, v30)
					v29.drawn = false
				end
			else
				draw(v29, v30)
				v29.drawn = true
			end
		end

		for k in v19 do
			if modelSet[k] then
				continue
			end

			v19[k] = nil
			v15[k] = nil
		end

		if #v20 > 0 then
			workspace:BulkMoveTo(v20, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

function PracticeGear.kindOf(model)
	if not model or not model:IsA("Model") or not model.Parent or model.Parent.Name ~= PracticeGear.FOLDER then
		return nil
	end

	local attribute = model:GetAttribute(PracticeGear.KIND)

	if type(attribute) == "string" and PracticeGear.MAX[attribute] then
		return attribute
	end

	return nil
end

return PracticeGear