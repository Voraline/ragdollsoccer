local BallPath = {}
BallPath.MAX_SPEED = 14929 / 355
BallPath.DEFAULT_PARAMS = table.freeze({ roll = 4.7, drag = 0.00518997179509995 })
BallPath.EDGE_BOUNCE = 0.15
BallPath.EDGE_GRIP = 0.85
BallPath.NET_BOUNCE = 0.15
BallPath.NET_GRIP = 0.6
BallPath.BOUNCE_BACK = 0.6

local function worldBox(part)
	local cframe = part.CFrame
	local halfSize = part.Size / 2
	local rightVector = cframe.RightVector
	local upVector = cframe.UpVector
	local lookVector = cframe.LookVector
	local vector3 = Vector3.new(
		math.abs(rightVector.X) * halfSize.X + math.abs(upVector.X) * halfSize.Y + math.abs(lookVector.X) * halfSize.Z,
		math.abs(rightVector.Y) * halfSize.X + math.abs(upVector.Y) * halfSize.Y + math.abs(lookVector.Y) * halfSize.Z,
		math.abs(rightVector.Z) * halfSize.X + math.abs(upVector.Z) * halfSize.Y + math.abs(lookVector.Z) * halfSize.Z
	)

	return cframe.Position - vector3, cframe.Position + vector3
end

local v = {}

local parent = script and script.Parent and script.Parent.Parent
local matchLink = parent and parent:FindFirstChild("MatchLink")

if matchLink and matchLink:IsA("ModuleScript") then
	local module = require(matchLink)
	module.Changed:Connect(function()
		table.clear(v)
	end)
end

local v2 = false
local function pitchWalls()
	local parent2 = script and script.Parent and script.Parent.Parent
	local pitchBounds = parent2 and parent2:FindFirstChild("PitchBounds")

	if v2 or not (pitchBounds and pitchBounds:IsA("ModuleScript")) then
		return nil, true
	end

	local success, result = pcall(function()
		local module = require(pitchBounds)
		return module.dribbleWalls()
	end)

	if success then
		return result, result ~= nil
	end

	v2 = true
	warn("[BallPath] PitchBounds failed, so the dribbled ball's walls stay on the edge of the grass:", result)
	return nil, true
end

local function placeWalls(p: number)
	local v3 = v[p]

	if v3 then
		return v3
	end

	local field_Roblox = workspace:FindFirstChild("Field_Roblox")

	if not field_Roblox then
		return nil
	end

	local v4 = nil
	local v5 = nil

	for _, part in field_Roblox:GetChildren() do
		if not (part:IsA("BasePart") and part.Name:sub(1, 5) == "Grass") then
			continue
		end

		local v6, v7 = worldBox(part)

		if v4 then
			v4 = v4:Min(v6)
		else
			v4 = v6
		end

		if v5 then
			v5 = v5:Max(v7)
		else
			v5 = v7
		end
	end

	if not (v4 and v5) then
		return nil
	end

	local midpointX = (v4.X + v5.X) / 2

	local CollectionService = game:GetService("CollectionService")
	local nets = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		local v6, v7 = worldBox(part)

		local v8 = part.Size.Y * 0.06 / 2.56
		table.insert(nets, {
			lo = Vector3.new(v6.X - p, 0, v6.Z - p),
			hi = Vector3.new(v7.X + p, 0, v7.Z + p),
			open = part.Position.X < midpointX and 1 or -1,
			inLo = Vector3.new(v6.X + v8, 0, v6.Z + v8),
			inHi = Vector3.new(v7.X - v8, 0, v7.Z - v8)
		})
	end

	table.sort(nets, function(a, b): boolean
		return a.lo.X < b.lo.X
	end)

	local v6, v7 = pitchWalls()
	local mouths = {}
	local v8, v9

	if v6 then
		v8 = v6.lo
		v9 = v6.hi

		for _, mouth in v6.mouths do
			local out

			if mouth.side > 0 then
				out = v5.X - p
			else
				out = v4.X + p
			end

			for _, v10 in nets do
				if v10.open ~= -mouth.side then
					continue
				end

				if mouth.side > 0 then
					out = (v10.inHi or v10.hi).X - p
				else
					out = (v10.inLo or v10.lo).X + p
				end
			end

			table.insert(mouths, { side = mouth.side, zLo = mouth.zLo, zHi = mouth.zHi, out = out })
		end

		table.sort(mouths, function(a, b): boolean
			return a.side < b.side
		end)
	else
		v9 = v5
		v8 = v4
	end

	local v10 = {
		lo = Vector3.new(v8.X + p, 0, v8.Z + p),
		hi = Vector3.new(v9.X - p, 0, v9.Z - p),
		nets = nets,
		mouths = mouths
	}

	if #nets >= 2 and v7 then
		v[p] = v10
	end

	return v10
end

local v3 = nil
local flag = false
local function practiceGear()
	if flag then
		return v3
	end

	flag = true
	local parent2 = script and script.Parent and script.Parent.Parent
	local practiceGear2 = parent2 and parent2:FindFirstChild("PracticeGear")

	if practiceGear2 and practiceGear2:IsA("ModuleScript") then
		local success, result = pcall(require, practiceGear2)

		if success then
			v3 = result
		else
			warn("[BallPath] PracticeGear failed, so the dribbled ball doesn't meet the practice gear:", result)
		end
	end

	return v3
end

local v4 = {}
local function withGear(base, p: number)
	if not base then
		return nil
	end

	local v5 = practiceGear()

	if not v5 then
		return base
	end

	local dribble, v6, version = v5.dribble()

	if not dribble then
		return base
	end

	local v7 = v4[p]

	if v7 and v7.base == base and v7.version == version then
		return v7.w
	end

	local clone = table.clone(base)

	if base.mouths and v6 and next(v6) ~= nil then
		local mouths = {}

		for _, mouth in base.mouths do
			if not v6[mouth.side] then
				table.insert(mouths, mouth)
			end
		end

		clone.mouths = mouths
	end

	local blocks = {}

	for _, v8 in dribble do
		table.insert(blocks, {
			c = v8.c,
			ax = v8.ax,
			az = v8.az,
			hx = v8.hx + p,
			hz = v8.hz + p
		})
	end

	clone.blocks = blocks
	v4[p] = { base = base, version = version, w = clone }
	return clone
end

function BallPath.walls(p: number)
	return withGear(placeWalls(p), p)
end

function BallPath.params(part)
	local roll = 4.7
	local v5 = 1

	if part then
		local rollingResistance = part:GetAttribute("RollingResistance")
		local airDrag = part:GetAttribute("AirDrag")

		if type(rollingResistance) == "number" then
			roll = math.max(rollingResistance, 0)
		end

		if type(airDrag) == "number" then
			v5 = math.max(airDrag, 0)
		end
	end

	local walls

	if part and part:IsA("BasePart") then
		walls = BallPath.walls(part.Size.X / 2)
	end

	return {
		roll = roll,
		drag = 0.024366064765727467 * v5 * 0.213,
		walls = walls
	}
end

function BallPath.roll(p: number, p2: number, p3)
	if p <= 0 or p2 <= 0 then
		return 0, (math.max(p, 0))
	end

	local roll = p3.roll
	local drag = p3.drag

	if drag < 1e-9 then
		if roll < 1e-9 then
			return p * p2, p
		end

		local v5 = math.min(p2, p / roll)
		return p * v5 - roll * 0.5 * v5 * v5, (math.max(p - roll * p2, 0))
	else
		if roll < 1e-9 then
			local v5 = drag * p * p2 + 1
			return math.log(v5) / drag, p / v5
		end

		local v5 = math.sqrt(roll / drag)
		local v6 = math.sqrt(roll * drag)
		local v7 = math.atan(p / v5)
		local v8 = v7 - v6 * p2

		if v8 <= 0 then
			return -math.log((math.cos(v7))) / drag, 0
		end

		return math.log(math.cos(v8) / math.cos(v7)) / drag, v5 * math.tan(v8)
	end
end

function BallPath.stopTime(p: number, p2)
	if p <= 0 then
		return 0
	end

	local roll = p2.roll
	local drag = p2.drag

	if roll < 1e-9 then
		return 1e999
	end

	if drag < 1e-9 then
		return p / roll
	end

	return math.atan(p / math.sqrt(roll / drag)) / math.sqrt(roll * drag)
end

function BallPath.stopDistance(p: number, p2)
	return (BallPath.roll(p, 1e999, p2))
end

function BallPath.solve(p: number, p2: number, p3, p4: number?)
	local v5 = math.min(p4 or BallPath.MAX_SPEED, BallPath.MAX_SPEED)

	if p <= 0 then
		return 0, true
	end

	local v6 = math.max(p2, 0.001)

	if BallPath.roll(v5, v6, p3) < p then
		return v5, false
	end

	local v7 = 0

	for _ = 1, 40 do
		local v8 = (v7 + v5) * 0.5

		if BallPath.roll(v8, v6, p3) < p then
			v7 = v8
		else
			v5 = v8
		end
	end

	return (v7 + v5) * 0.5, true
end

local function flat(vector3: Vector3) -- 4 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

BallPath.flat = flat

local function mouthAt(mouths, lo: Vector3, hi: Vector3, vector3: Vector3)
	for _, item in mouths do
		if not (vector3.Z > item.zLo and vector3.Z < item.zHi) then
			continue
		end

		local v5

		if item.side > 0 then
			if vector3.X > hi.X then
				v5 = vector3.X <= item.out
			else
				v5 = false
			end
		elseif vector3.X < lo.X then
			v5 = vector3.X >= item.out
		else
			v5 = false
		end

		if v5 then
			return item
		end
	end

	return nil
end

local function edgeFrom(data, vector3: Vector3)
	if data.mouths and mouthAt(data.mouths, data.lo, data.hi, vector3) then
		return data.lo, data.hi
	end

	return
		Vector3.new(math.min(data.lo.X, vector3.X), 0, (math.min(data.lo.Z, vector3.Z))),
		(Vector3.new(math.max(data.hi.X, vector3.X), 0, (math.max(data.hi.Z, vector3.Z))))
end

local function mouthSpan(item, vector3: Vector3, vector3_2: Vector3) -- 3 equivalent calls inferred from this helper
	if item.side > 0 then
		return vector3_2.X, item.out
	end

	return item.out, vector3.X
end

local function inside(p, vector3: Vector3): boolean -- 4 equivalent calls inferred from this helper
	return vector3.X > p.lo.X and vector3.X < p.hi.X and vector3.Z > p.lo.Z and vector3.Z < p.hi.Z
end

local frozen = table.freeze({})

local function slab(p: number, p2: number, p3: number, p4: number)
	if math.abs(p2) < 1e-9 then
		if p3 < p and p < p4 then
			return -1e999, 1e999
		end

		return nil, nil
	else
		local v5 = (p3 - p) / p2
		local v6 = (p4 - p) / p2

		if v6 < v5 then
			return v6, v5
		end

		return v5, v6
	end
end

local function inBlock(data, vector3: Vector3): boolean -- 2 equivalent calls inferred from this helper
	local vector = vector3 - data.c
	return math.abs((vector:Dot(data.ax))) < data.hx - 1e-6 and math.abs((vector:Dot(data.az))) < data.hz - 1e-6
end

local function mouthSide(data, vector3: Vector3): boolean -- 2 equivalent calls inferred from this helper
	local inLo = data.inLo or data.lo
	local inHi = data.inHi or data.hi

	if vector3.Z <= inLo.Z or vector3.Z >= inHi.Z then
		return false
	end

	if data.open > 0 then
		return vector3.X > inLo.X
	end

	return vector3.X < inHi.X
end

local function nearestSide(data, vector3: Vector3)
	local v5 = {
		vector3.X - data.lo.X,
		data.hi.X - vector3.X,
		vector3.Z - data.lo.Z,
		data.hi.Z - vector3.Z
	}
	v5[data.open > 0 and 2 or 1] = 1e999
	local v6 = 1

	local v7 = v5[2] < v5[v6] and 2 or v6
	local v8 = v5[3] < v5[v7] and 3 or v7
	return v5[4] < v5[v8] and 4 or v8
end

local function netsFrom(p, vector3: Vector3)
	local nets = p.nets
	local v5 = nil

	for k, net in nets do
		if not inside(net, vector3) or mouthSide(net, vector3) then -- inferred equivalent call
			continue
		end

		local lo = net.lo
		local hi = net.hi
		local v6 = nearestSide(net, vector3)

		if v6 == 1 then
			lo = Vector3.new(vector3.X, 0, lo.Z)
		elseif v6 == 2 then
			hi = Vector3.new(vector3.X, 0, hi.Z)
		elseif v6 == 3 then
			lo = Vector3.new(lo.X, 0, vector3.Z)
		else
			hi = Vector3.new(hi.X, 0, vector3.Z)
		end

		v5 = v5 or table.clone(nets)
		v5[k] = {
			lo = lo,
			hi = hi,
			open = net.open,
			inLo = net.inLo,
			inHi = net.inHi
		}
	end

	return v5 or nets
end

local function clampIn(vector3: Vector3, vector3_2: Vector3, mouths, vector3_3: Vector3, vector3_4: Vector3)
	local v5 = math.clamp(vector3_4.X, vector3.X, vector3_2.X)
	local v6 = math.clamp(vector3_4.Z, vector3.Z, vector3_2.Z)

	if not mouths or v5 == vector3_4.X then
		return v5, v6
	end

	for _, item in mouths do
		local v7, v8 = mouthSpan(item, vector3, vector3_2) -- inferred equivalent call

		if (item.side > 0) ~= (vector3_4.X > vector3_2.X) or v8 <= v7 then
			continue
		end

		local v9 = if item.side > 0 then v7 else v8
		local v10

		if (vector3_3.X - v9) * item.side >= 0 then
			v10 = vector3_3.Z
		else
			v10 = vector3_3.Z + (vector3_4.Z - vector3_3.Z) * (v9 - vector3_3.X) / (vector3_4.X - vector3_3.X)
		end

		if not (item.zLo < v10 and v10 < item.zHi) then
			continue
		end

		v5 = math.clamp(vector3_4.X, v7, v8)
		v6 = math.clamp(vector3_4.Z, item.zLo, item.zHi)
	end

	return v5, v6
end

local function inThroughMouth(data, vector3: Vector3, vector3_2: Vector3): boolean -- 1 equivalent call inferred from this helper
	if not mouthSide(data, vector3_2) then -- inferred equivalent call
		return false
	end

	if data.open > 0 then
		return vector3.X >= data.hi.X
	end

	return vector3.X <= data.lo.X
end

local function keepOff(p, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	local v5, v6 = edgeFrom(p, vector3)
	local v7, v8 = clampIn(v5, v6, p.mouths, vector3, vector3_2)
	local v9 = vector3_3.X
	local v10 = vector3_3.Z
	local function stop()
		if v7 > vector3_2.X and v9 < 0 or v7 < vector3_2.X and v9 > 0 then
			v9 = 0
		end

		if v8 > vector3_2.Z and v10 < 0 or v8 < vector3_2.Z and v10 > 0 then
			v10 = 0
		end
	end

	if vector3_2.X < v7 and v9 < 0 or v7 < vector3_2.X and v9 > 0 then
		v9 = 0
	end

	if vector3_2.Z < v8 and v10 < 0 or v8 < vector3_2.Z and v10 > 0 then
		v10 = 0
	end

	local y = vector3_2.Y
	local vector3_4 = Vector3.new(v7, y, v8)
	local v11 = false

	for _, v12 in netsFrom(p, vector3) do
		if not inside(v12, vector3_4) or (inside(v12, vector3) or inThroughMouth(v12, vector3, vector3_4)) then -- inferred equivalent call
			continue
		end

		local v13 = nearestSide(v12, vector3_4)

		if v13 == 1 then
			v7 = v12.lo.X
			v9 = math.min(v9, 0)
		elseif v13 == 2 then
			v7 = v12.hi.X
			v9 = math.max(v9, 0)
		elseif v13 == 3 then
			v8 = v12.lo.Z
			v10 = math.min(v10, 0)
		else
			v8 = v12.hi.Z
			v10 = math.max(v10, 0)
		end

		local y2 = vector3_2.Y
		vector3_4 = Vector3.new(v7, y2, v8)
		v11 = true
	end

	for _, v12 in p.blocks or frozen do
		if inBlock(v12, vector3) then -- inferred equivalent call
			continue
		end

		local vector = vector3 - v12.c
		local vector3_5 = Vector3.new(vector3_4.X - vector3.X, 0, vector3_4.Z - vector3.Z)
		local dot = vector3_5:Dot(v12.ax)
		local dot2 = vector3_5:Dot(v12.az)
		local dot3 = vector:Dot(v12.ax)
		local v13 = -v12.hx
		local hx = v12.hx
		local v14, v15

		if math.abs(dot) < 1e-9 then
			if v13 < dot3 and dot3 < hx then
				v14 = -1e999
				v15 = 1e999
			end
		else
			v14 = (v13 - dot3) / dot
			v15 = (hx - dot3) / dot

			if v15 < v14 then
				v15, v14 = v14, v15
			end
		end

		local dot4 = vector:Dot(v12.az)
		local v16 = -v12.hz
		local hz = v12.hz
		local v17, v18

		if math.abs(dot2) < 1e-9 then
			if v16 < dot4 and dot4 < hz then
				v17 = -1e999
				v18 = 1e999
			end
		else
			v17 = (v16 - dot4) / dot2
			v18 = (hz - dot4) / dot2

			if v18 < v17 then
				v18, v17 = v17, v18
			end
		end

		if not (v14 and v17 and v15 and v18) then
			continue
		end

		local v19 = math.max(v14, v17)
		local v20 = math.min(v15, v18)

		if not (v19 >= 0 and v19 < 1 and v19 < v20) then
			continue
		end

		local v21

		if v17 <= v14 then
			v21 = v12.ax * (dot > 0 and -1 or 1)
		else
			v21 = v12.az * (dot2 > 0 and -1 or 1)
		end

		vector3_4 = Vector3.new(vector3.X + vector3_5.X * v19, vector3_2.Y, vector3.Z + vector3_5.Z * v19)
		local vector3_6 = Vector3.new(v9, 0, v10)
		local dot5 = vector3_6:Dot(v21)

		if dot5 < 0 then
			local v22 = vector3_6 - v21 * dot5
			v9 = v22.X
			v10 = v22.Z
		end

		v7 = vector3_4.X
		v8 = vector3_4.Z
		v11 = true
	end

	if v11 and p.mouths then
		v7, v8 = clampIn(v5, v6, p.mouths, vector3, vector3_4)

		if vector3_2.X < v7 and v9 < 0 or v7 < vector3_2.X and v9 > 0 then
			v9 = 0
		end

		if vector3_2.Z < v8 and v10 < 0 or v8 < vector3_2.Z and v10 > 0 then
			v10 = 0
		end

		local y2 = vector3_2.Y
		vector3_4 = Vector3.new(v7, y2, v8)
	end

	local y2 = vector3_3.Y
	return vector3_4, (Vector3.new(v9, y2, v10))
end

function BallPath.offWalls(p, vector3: Vector3, vector3_2: Vector3)
	return (keepOff(p, vector3, vector3_2, Vector3.new(0, 0, 0)))
end

local frozen2 = table.freeze({})

local function openAt(items, vector3: Vector3, vector3_2: Vector3, p: number, p2: number): boolean
	for _, item in items do
		if item.side == p and item.zLo < p2 and p2 < item.zHi then
			local v5, v6 = mouthSpan(item, vector3, vector3_2) -- inferred equivalent call
			return v5 < v6
		end
	end

	return false
end

local function trace(items, vector3: Vector3, vector3_2: Vector3, mouths, vector3_3: Vector3, vector: Vector3, roll: number, blocks)
	local v5 = nil
	local v6

	if blocks then
		v6 = vector3_3

		for _, item in blocks do
			if not inBlock(item, vector3_3) then -- inferred equivalent call
				continue
			end

			v5 = v5 or {}
			v5[item] = true
		end
	else
		v6 = vector3_3
	end

	for _ = 1, 6 do
		local v7 = nil
		local v8 = 0
		local v9 = 0
		local v10

		if vector.X < -1e-9 and v6.X >= vector3.X - 1e-6 then
			v10 = math.max((vector3.X - v6.X) / vector.X, 0)

			if v10 < roll and not openAt(mouths, vector3, vector3_2, -1, v6.Z + vector.Z * v10) then
				v8 = BallPath.EDGE_BOUNCE
				v9 = BallPath.EDGE_GRIP
				v7 = Vector3.new(1, 0, 0)
			else
				v10 = roll
			end
		elseif vector.X > 1e-9 and v6.X <= vector3_2.X + 1e-6 then
			v10 = math.max((vector3_2.X - v6.X) / vector.X, 0)

			if v10 < roll and not openAt(mouths, vector3, vector3_2, 1, v6.Z + vector.Z * v10) then
				v8 = BallPath.EDGE_BOUNCE
				v9 = BallPath.EDGE_GRIP
				v7 = -Vector3.new(1, 0, 0)
			else
				v10 = roll
			end
		else
			v10 = roll
		end

		for _, item in mouths do
			local v11, v12 = mouthSpan(item, vector3, vector3_2) -- inferred equivalent call

			if v12 <= v11 then
				continue
			end

			local v13

			if vector.Z < -1e-9 then
				v13 = item.zLo
			elseif vector.Z > 1e-9 then
				v13 = item.zHi
			end

			if v13 and (v13 - v6.Z) * vector.Z >= -1e-6 then
				local v14 = math.max((v13 - v6.Z) / vector.Z, 0)
				local v15 = v6.X + vector.X * v14

				if v14 < v10 and v11 + 1e-6 < v15 and v15 < v12 - 1e-6 then
					v7 = vector.Z < 0 and Vector3.new(0, 0, 1) or -Vector3.new(0, 0, 1)
					v8 = BallPath.NET_BOUNCE
					v9 = BallPath.NET_GRIP
					v10 = v14
				end
			end

			if item.side > 0 then
				v11 = v12
			end

			if not (vector.X * item.side > 1e-9 and (v11 - v6.X) * item.side >= -1e-6) then
				continue
			end

			local v14 = math.max((v11 - v6.X) / vector.X, 0)
			local v15 = v6.Z + vector.Z * v14

			if not (v14 < v10 and item.zLo - 1e-6 < v15 and v15 < item.zHi + 1e-6) then
				continue
			end

			v7 = Vector3.new(1, 0, 0) * -item.side
			v8 = BallPath.EDGE_BOUNCE
			v9 = BallPath.EDGE_GRIP
			v10 = v14
		end

		if vector.Z < -1e-9 then
			local v11 = (vector3.Z - v6.Z) / vector.Z

			if v11 < v10 then
				v8 = BallPath.EDGE_BOUNCE
				v9 = BallPath.EDGE_GRIP
				v10 = v11
				v7 = Vector3.new(0, 0, 1)
			end
		elseif vector.Z > 1e-9 then
			local v11 = (vector3_2.Z - v6.Z) / vector.Z

			if v11 < v10 then
				v8 = BallPath.EDGE_BOUNCE
				v9 = BallPath.EDGE_GRIP
				v10 = v11
				v7 = -Vector3.new(0, 0, 1)
			end
		end

		local v11 = v6.X + vector.X * v10
		local v12 = v6.Z + vector.Z * v10

		for _, item in items do
			if
				math.max(v6.X, v11) <= item.lo.X
				or math.min(v6.X, v11) >= item.hi.X
				or math.max(v6.Z, v12) <= item.lo.Z
				or math.min(v6.Z, v12) >= item.hi.Z
				or inside(item, v6) -- inferred equivalent call
			then
				continue
			end

			local x = v6.X
			local x2 = vector.X
			local x3 = item.lo.X
			local x4 = item.hi.X
			local v13, v14

			if math.abs(x2) < 1e-9 then
				if x3 < x and x < x4 then
					v13 = -1e999
					v14 = 1e999
				end
			else
				v13 = (x3 - x) / x2
				v14 = (x4 - x) / x2

				if v14 < v13 then
					v14, v13 = v13, v14
				end
			end

			local z = v6.Z
			local z2 = vector.Z
			local z3 = item.lo.Z
			local z4 = item.hi.Z
			local v15, v16

			if math.abs(z2) < 1e-9 then
				if z3 < z and z < z4 then
					v15 = -1e999
					v16 = 1e999
				end
			else
				v15 = (z3 - z) / z2
				v16 = (z4 - z) / z2

				if v16 < v15 then
					v16, v15 = v15, v16
				end
			end

			if not (v13 and v15 and v14 and v16) then
				continue
			end

			local v17 = math.max(v13, v15)
			local v18 = math.min(v14, v16)
			local v19

			if v15 <= v13 then
				v19 = vector.X > 0 and -Vector3.new(1, 0, 0) or Vector3.new(1, 0, 0)
			else
				v19 = vector.Z > 0 and -Vector3.new(0, 0, 1) or Vector3.new(0, 0, 1)
			end

			if not (v17 >= 0 and v17 < v18 and v17 < v10 and (v19.X == 0 or v19.X ~= item.open)) then
				continue
			end

			v8 = BallPath.NET_BOUNCE
			v9 = BallPath.NET_GRIP
			v7 = v19
			v10 = v17
		end

		if blocks then
			for _, item in blocks do
				if v5 and v5[item] then
					continue
				end

				local vector2 = v6 - item.c
				local dot = vector:Dot(item.ax)
				local dot2 = vector:Dot(item.az)
				local dot3 = vector2:Dot(item.ax)
				local v13 = -item.hx
				local hx = item.hx
				local v14, v15

				if math.abs(dot) < 1e-9 then
					if v13 < dot3 and dot3 < hx then
						v14 = -1e999
						v15 = 1e999
					end
				else
					v14 = (v13 - dot3) / dot
					v15 = (hx - dot3) / dot

					if v15 < v14 then
						v15, v14 = v14, v15
					end
				end

				local dot4 = vector2:Dot(item.az)
				local v16 = -item.hz
				local hz = item.hz
				local v17, v18

				if math.abs(dot2) < 1e-9 then
					if v16 < dot4 and dot4 < hz then
						v17 = -1e999
						v18 = 1e999
					end
				else
					v17 = (v16 - dot4) / dot2
					v18 = (hz - dot4) / dot2

					if v18 < v17 then
						v18, v17 = v17, v18
					end
				end

				if not (v14 and v17 and v15 and v18) then
					continue
				end

				local v19 = math.max(v14, v17)
				local v20 = math.min(v15, v18)

				if not (v19 >= 0 and v19 < v20 and v19 < v10) then
					continue
				end

				if v17 <= v14 then
					v7 = item.ax * (dot > 0 and -1 or 1)
				else
					v7 = item.az * (dot2 > 0 and -1 or 1)
				end

				v8 = BallPath.EDGE_BOUNCE
				v9 = BallPath.EDGE_GRIP
				v10 = v19
			end
		end

		if not v7 then
			break
		end

		v6 += vector * v10
		roll -= v10
		local dot = vector:Dot(v7)
		local v13 = math.min(v8, BallPath.BOUNCE_BACK / math.max(-dot * roll, 1e-9))
		vector = (vector - v7 * dot) * v9 - v7 * (dot * v13)
	end

	return v6 + vector * roll, vector
end

function BallPath.sample(data, p: number, p2)
	if p <= data.t0 then
		return data.p0, data.v0
	end

	local walls = p2.walls

	if p < data.t1 then
		local v5 = data.t1 - data.t0
		local v6 = (p - data.t0) / v5
		local v7 = v6 * v6
		local v8 = v6 * v6 * v6
		local v9 = v8 * 2 - v7 * 3 + 1
		local v10 = v8 - v7 * 2 + v6
		local v11 = v8 * -2 + v7 * 3
		local v12 = v8 - v7
		local v13 = data.p0 * v9 + data.v0 * (v10 * v5) + data.p1 * v11 + data.v1 * (v12 * v5)
		local v14 = v7 * 6 - v6 * 6
		local v15 = v7 * 3 - v6 * 4 + 1
		local v16 = v7 * -6 + v6 * 6
		local v17 = v7 * 3 - v6 * 2
		local v18 = (data.p0 * v14 + data.p1 * v16) / v5 + data.v0 * v15 + data.v1 * v17

		if walls then
			return keepOff(walls, data.p0, v13, v18)
		end

		return v13, v18
	else
		local v5

		if walls then
			v5 = keepOff(walls, data.p0, data.p1, Vector3.new(0, 0, 0))
		else
			v5 = data.p1
		end

		local magnitude = data.v1.Magnitude

		if magnitude < 0.0001 then
			return v5, Vector3.new(0, 0, 0)
		end

		local v6 = data.v1 / magnitude
		local roll, v7 = BallPath.roll(magnitude, p - data.t1, p2)

		if not walls then
			return data.p1 + v6 * roll, v6 * v7
		end

		local v8, v9 = edgeFrom(walls, data.p0)
		local v10, v11 = trace(netsFrom(walls, data.p0), v8, v9, walls.mouths or frozen2, v5, v6, roll, walls.blocks)
		return v10, v11 * v7
	end
end

function BallPath.restTime(p, p2)
	return p.t1 + BallPath.stopTime(p.v1.Magnitude, p2)
end

function BallPath.kick(p, p2: number, vector3: Vector3, vector3_2: Vector3)
	local clone = table.clone(p)
	local v5 = flat(vector3_2) -- inferred equivalent call
	clone.t0 = p2
	clone.p0 = vector3
	clone.v0 = v5
	local v6 = flat(vector3_2) -- inferred equivalent call
	clone.t1 = p2
	clone.p1 = vector3
	clone.v1 = v6
	return clone
end

function BallPath.carry(p, t0: number, p0: Vector3, vector3: Vector3, p2: number, vector3_2: Vector3, vector3_3: Vector3)
	local clone = table.clone(p)
	local v5 = flat(vector3) -- inferred equivalent call
	clone.t0 = t0
	clone.p0 = p0
	clone.v0 = v5
	local t1 = math.max(p2, t0 + 0.001)
	local vector3_4 = Vector3.new(vector3_2.X, p0.Y, vector3_2.Z)
	local v6 = flat(vector3_3) -- inferred equivalent call
	clone.t1 = t1
	clone.p1 = vector3_4
	clone.v1 = v6
	return clone
end

local v5 = { "Inside", "Outside", "Laces", "Sole", "None" }

local v6 = {}
local v7 = {
	"Tap",
	"Push",
	"Cut",
	"Stop",
	"Drag",
	"Roll",
	"Start",
	"Hold",
	"Glue",
	"Turn"
}
local v8 = {}

for k, v9 in v5 do
	v6[v9] = k
end

for k, v9 in v7 do
	v8[v9] = k
end

local function n3(p: number) -- 11 equivalent calls inferred from this helper
	return string.format("%.3f", p)
end

function BallPath.encode(data)
	local pid = tostring(data.pid)
	local seq = tostring(data.seq)
	local v9 = string.format("%.4f", data.t0)
	local v10 = n3(data.p0.X) -- inferred equivalent call
	local v11 = n3(data.p0.Y) -- inferred equivalent call
	local v12 = n3(data.p0.Z) -- inferred equivalent call
	local v13 = n3(data.v0.X) -- inferred equivalent call
	local v14 = n3(data.v0.Z) -- inferred equivalent call
	local v15 = string.format("%.4f", data.t1 - data.t0)
	local v16 = n3(data.p1.X) -- inferred equivalent call
	local v17 = n3(data.p1.Z) -- inferred equivalent call
	local v18 = n3(data.v1.X) -- inferred equivalent call
	local constructorValue = pid
	local constructorValue_2 = seq
	local constructorValue_3 = v9
	local constructorValue_4 = v10
	local constructorValue_5 = v11
	local constructorValue_6 = v12
	local constructorValue_7 = v13
	local constructorValue_8 = v14
	local constructorValue_9 = v15
	local constructorValue_10 = v16
	local constructorValue_11 = v17
	local constructorValue_12 = v18
	local constructorValue_13 = n3(data.v1.Z) -- inferred equivalent call
	local constructorValue_14 = tostring(data.leg)
	local constructorValue_15 = tostring(v6[data.part] or 5)
	local v20 = tostring(v8[data.kind] or 1)
	local v21 = n3(data.stride) -- inferred equivalent call
	local v22 = n3(data.root.X) -- inferred equivalent call
	local z = data.root.Z
	local v19 = {
		"1",
		constructorValue,
		constructorValue_2,
		constructorValue_3,
		constructorValue_4,
		constructorValue_5,
		constructorValue_6,
		constructorValue_7,
		constructorValue_8,
		constructorValue_9,
		constructorValue_10,
		constructorValue_11,
		constructorValue_12,
		constructorValue_13,
		constructorValue_14,
		constructorValue_15,
		v20,
		v21,
		v22,
		string.format("%.3f", z),
		tostring(data.nleg or 0),
		string.format("%.4f", (data.nt or data.t0) - data.t0)
	}
	return table.concat(v19, "|")
end

function BallPath.decode(value)
	if type(value) ~= "string" or #value > 400 then
		return nil
	end

	local v9 = string.split(value, "|")

	if #v9 ~= 22 or v9[1] ~= "1" then
		return nil
	end

	local v10 = {}

	for i = 2, 22 do
		local v11 = tonumber(v9[i])

		if v11 == nil or v11 ~= v11 or v11 == 1e999 or v11 == -1e999 then
			return nil
		end

		v10[i] = v11
	end

	local t0 = v10[4]
	local v11 = v10[6]
	return {
		pid = v10[2],
		seq = v10[3],
		t0 = t0,
		p0 = Vector3.new(v10[5], v11, v10[7]),
		v0 = Vector3.new(v10[8], 0, v10[9]),
		t1 = t0 + math.max(v10[10], 0),
		p1 = Vector3.new(v10[11], v11, v10[12]),
		v1 = Vector3.new(v10[13], 0, v10[14]),
		leg = math.clamp(math.floor(v10[15]), 0, 2),
		part = v5[v10[16]] or "None",
		kind = v7[v10[17]] or "Tap",
		stride = v10[18],
		root = Vector3.new(v10[19], 0, v10[20]),
		nleg = math.clamp(math.floor(v10[21]), 0, 2),
		nt = t0 + v10[22]
	}
end

return BallPath