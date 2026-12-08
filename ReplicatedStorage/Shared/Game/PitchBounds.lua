local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local matchLink = script.Parent and script.Parent:FindFirstChild("MatchLink")
local module

if matchLink and matchLink:IsA("ModuleScript") then
	module = require(matchLink)
else
	module = nil
end

local PitchBounds = {}
PitchBounds.PLAYER_OUT = 12
PitchBounds.ON_LINE = 0.12
PitchBounds.GOAL_BEHIND = 3
PitchBounds.BOUNCE = 0.55
PitchBounds.GRIP = 0.85
PitchBounds.SPIN = 0.5
PitchBounds.BOUNCE_MIN = 2
PitchBounds.SEPARATION = 0.01
PitchBounds.CREEP = 0.4
PitchBounds.CORNER = 6
PitchBounds.FAR_OUT = 40

local function worldBox(instance)
	local cframe = instance.CFrame
	local halfSize = instance.Size / 2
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

local function flat(vector3: Vector3) -- 4 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function along(vector3: Vector3, axis: string) -- 4 equivalent calls inferred from this helper
	return if axis == "X" then vector3.X else vector3.Z
end

local function across(vector3: Vector3, axis: string) -- 2 equivalent calls inferred from this helper
	return if axis == "X" then vector3.Z else vector3.X
end

local function setAlong(vector3: Vector3, axis: string, p: number) -- 1 equivalent call inferred from this helper
	if axis == "X" then
		return (Vector3.new(p, vector3.Y, vector3.Z))
	end

	return (Vector3.new(vector3.X, vector3.Y, p))
end

local function isPro()
	local proMode = script.Parent and script.Parent:FindFirstChild("ProMode")

	if proMode and proMode:IsA("ModuleScript") then
		local success, result = pcall(function()
			local module2 = require(proMode)
			return module2.isPro()
		end)

		return success and result == true
	end

	return false
end

local function ballRadius()
	for _, part in CollectionService:GetTagged("SoccerBall") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			return part.Size.X / 2
		end
	end

	local dribble = script.Parent and script.Parent:FindFirstChild("Dribble")
	local rules = dribble and dribble:FindFirstChild("Rules")

	if rules and rules:IsA("ModuleScript") then
		local success, result = pcall(function()
			local module2 = require(rules)
			return module2.BALL_RADIUS
		end)

		if success and type(result) == "number" then
			return result
		end
	end

	return 0.84
end

local function measure()
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local fieldLines = field_Roblox and field_Roblox:FindFirstChild("FieldLines")

	if not (field_Roblox and fieldLines and fieldLines:IsA("BasePart")) then
		return nil
	end

	local v, v2 = worldBox(fieldLines)
	local lo = flat(v) -- inferred equivalent call
	local hi = flat(v2) -- inferred equivalent call
	local midpoint = (lo + hi) / 2
	local v3 = nil
	local v4 = nil

	for _, part in field_Roblox:GetChildren() do
		if not (part:IsA("BasePart") and part.Name:sub(1, 5) == "Grass") then
			continue
		end

		local v5, v6 = worldBox(part)

		if v3 then
			v3 = v3:Min(v5)
		else
			v3 = v5
		end

		if v4 then
			v4 = v4:Max(v6)
		else
			v4 = v6
		end
	end

	if not (v3 and v4) then
		return nil
	end

	local lo2 = flat(v3) -- inferred equivalent call
	local hi2 = flat(v4) -- inferred equivalent call
	local goals = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		local lo3, hi3 = worldBox(part)
		local midpointX = (lo3.X + hi3.X) / 2

		if not (lo3.Z > lo.Z and hi3.Z < hi.Z and math.abs(midpointX - midpoint.X) > (hi.X - lo.X) * 0.4) then
			continue
		end

		if not (math.abs(midpointX - midpoint.X) < hi.X - lo.X) then
			continue
		end

		table.insert(goals, {
			side = midpoint.X < midpointX and 1 or -1,
			lo = lo3,
			hi = hi3
		})
	end

	if #goals ~= 2 or goals[1].side == goals[2].side then
		return nil
	end

	table.sort(goals, function(a, b): boolean
		return a.side < b.side
	end)

	local lines = not isPro()
	local player

	if lines then
		local PLAYER_OUT = PitchBounds.PLAYER_OUT

		local v5 = { [-1] = PLAYER_OUT, [1] = PLAYER_OUT }

		for _, v6 in goals do
			local v7

			if v6.side > 0 then
				v7 = v6.hi.X - hi.X
			else
				v7 = lo.X - v6.lo.X
			end

			v5[v6.side] = math.max(v5[v6.side], v7 + PitchBounds.GOAL_BEHIND)
		end

		player = {
			lo = Vector3.new(lo.X - v5[-1], 0, lo.Z - PLAYER_OUT):Max(lo2),
			hi = Vector3.new(hi.X + v5[1], 0, hi.Z + PLAYER_OUT):Min(hi2)
		}
	else
		player = { lo = lo2, hi = hi2 }
	end

	local v5 = ballRadius() * 2 - PitchBounds.ON_LINE
	local vector3 = Vector3.new(v5, 0, v5)
	return {
		lines = lines,
		edge = { lo = lo, hi = hi },
		ball = lines and {
			lo = lo - vector3,
			hi = hi + vector3
		} or { lo = lo2, hi = hi2 },
		player = player,
		goals = goals
	}
end

local function publish(data)
	local script = script
	script:SetAttribute("EdgeLo", data.edge.lo)
	script:SetAttribute("EdgeHi", data.edge.hi)
	script:SetAttribute("BallLo", data.ball.lo)
	script:SetAttribute("BallHi", data.ball.hi)
	script:SetAttribute("PlayerLo", data.player.lo)
	script:SetAttribute("PlayerHi", data.player.hi)

	for k, goal in data.goals do
		script:SetAttribute("Goal" .. k .. "Lo", goal.lo)
		script:SetAttribute("Goal" .. k .. "Hi", goal.hi)
	end

	script:SetAttribute("Lines", data.lines)
end

local function read()
	local script = script
	local lines = script:GetAttribute("Lines")

	if type(lines) ~= "boolean" then
		return nil
	end

	local function v(attributeName: string) -- 10 equivalent calls inferred from this helper
		local attribute = script:GetAttribute(attributeName)

		if typeof(attribute) == "Vector3" then
			return attribute
		end

		return Vector3.new(0, 0, 0)
	end

	return {
		lines = lines,
		edge = { lo = v("EdgeLo"), hi = v("EdgeHi") }, -- inferred equivalent call
		ball = { lo = v("BallLo"), hi = v("BallHi") }, -- inferred equivalent call
		player = { lo = v("PlayerLo"), hi = v("PlayerHi") }, -- inferred equivalent call
		goals = {
			{ side = -1, lo = v("Goal1Lo"), hi = v("Goal1Hi") }, -- inferred equivalent call
			{ side = 1, lo = v("Goal2Lo"), hi = v("Goal2Hi") } -- inferred equivalent call
		}
	}
end

local function build(data)
	local ball = data.ball

	local corner = PitchBounds.CORNER
	local walls = {}

	for _, sign in { -1, 1 } do
		local openings = {}

		if data.lines then
			for _, goal in data.goals do
				if goal.side == sign then
					table.insert(openings, { zLo = goal.lo.Z, zHi = goal.hi.Z, top = goal.hi.Y })
				end
			end
		end

		local at = if sign > 0 then ball.hi.X else ball.lo.X
		local line = if sign > 0 then data.edge.hi.X else data.edge.lo.X
		local v = {
			axis = "X",
			sign = sign,
			at = at,
			line = line,
			lo = ball.lo.Z - corner,
			hi = ball.hi.Z + corner,
			openings = openings,
			normal = Vector3.new(-sign, 0, 0)
		}
		table.insert(walls, v)

		for _, v2 in openings do
			local x

			if sign > 0 then
				x = data.edge.hi.X
			else
				x = data.edge.lo.X
			end

			table.insert(walls, {
				axis = "X",
				sign = sign,
				at = x,
				line = x,
				lo = v2.zLo,
				hi = v2.zHi,
				openings = {},
				above = v2.top,
				normal = Vector3.new(-sign, 0, 0)
			})
		end
	end

	for _, sign in { -1, 1 } do
		local at = if sign > 0 then ball.hi.Z else ball.lo.Z
		local line = if sign > 0 then data.edge.hi.Z else data.edge.lo.Z
		local v = {
			axis = "Z",
			sign = sign,
			at = at,
			line = line,
			lo = ball.lo.X - corner,
			hi = ball.hi.X + corner,
			openings = {},
			normal = Vector3.new(0, 0, -sign)
		}
		table.insert(walls, v)
	end

	local minY = 1e999

	for _, goal in data.goals do
		minY = math.min(minY, goal.lo.Y)
	end

	return {
		lines = data.lines,
		edge = data.edge,
		ground = minY,
		ball = ball,
		player = data.player,
		walls = walls,
		goals = data.goals
	}
end

local v = nil

function PitchBounds.get()
	if v then
		return v
	end

	local v2

	if RunService:IsClient() then
		if module and module.isLocal() then
			v2 = measure()
		else
			v2 = read()
		end
	else
		v2 = measure()

		if v2 and RunService:IsRunning() then
			publish(v2)

			v2 = read() or v2
		end
	end

	if not v2 then
		return nil
	end

	v = build(v2)
	return v
end

function PitchBounds.onWall(data, vector3: Vector3): boolean
	local v2 = across(vector3, data.axis) -- inferred equivalent call

	if v2 < data.lo or data.hi < v2 or data.above and vector3.Y < data.above then
		return false
	end

	for _, opening in data.openings do
		if vector3.Z > opening.zLo and vector3.Z < opening.zHi and vector3.Y < opening.top then
			return false
		end
	end

	return true
end

function PitchBounds.gap(data, vector3: Vector3, p: number)
	return (data.at - along(vector3, data.axis)) * data.sign - p -- inferred equivalent call
end

local v2 = {
	sweep = function(_, vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number)
		local v2 = PitchBounds.get()

		if not v2 then
			return nil, nil, nil
		end

		local v3 = nil
		local v4 = nil
		local normal = nil

		for _, wall in v2.walls do
			local v5 = wall.at - wall.sign * p3
			local v6 = (along(vector3, wall.axis) - v5) * wall.sign -- inferred equivalent call
			local v7 = along(vector3_2, wall.axis) * wall.sign -- inferred equivalent call

			if v7 <= 0 then
				continue
			end

			local v8

			if v6 >= 0 then
				if PitchBounds.CREEP < v6 then
					continue
				end

				v8 = 0
			else
				v8 = -v6 / v7

				if p2 < v8 then
					continue
				end
			end

			if v3 and v3 <= v8 then
				continue
			end

			local v9 = vector3 + vector3_2 * v8 - Vector3.new(0, 1, 0) * (p * 0.5 * v8 * v8)

			if not PitchBounds.onWall(wall, v9) then
				continue
			end

			v4 = setAlong(v9, wall.axis, v5) -- inferred equivalent call
			normal = wall.normal
			v3 = v8
		end

		return v3, v4, normal
	end,
	bounce = function(_, vector3: Vector3, vector: Vector3, vector3_2: Vector3, vector3_3: Vector3, _)
		local v2 = vector3 + vector3_3 * PitchBounds.SEPARATION
		local dot = vector:Dot(vector3_3)

		if dot >= 0 then
			return v2, vector, vector3_2
		end

		local v3 = vector - vector3_3 * dot

		if -dot <= PitchBounds.BOUNCE_MIN then
			return v2, v3, vector3_2
		end

		return v2, v3 * PitchBounds.GRIP - vector3_3 * (dot * PitchBounds.BOUNCE), vector3_2 * PitchBounds.SPIN
	end
}

local frozen = table.freeze({ sweep = v2.sweep, bounce = v2.bounce })

function PitchBounds.frame()
	return frozen
end

local frozen2 = nil

if module then
	module.Changed:Connect(function()
		v = nil
		frozen2 = nil
	end)
end

function PitchBounds.remeasure()
	v = nil
	frozen2 = nil
	return PitchBounds.get()
end

function PitchBounds.dribbleWalls()
	if frozen2 then
		return frozen2
	end

	local v3 = PitchBounds.get()

	if not v3 then
		return nil
	end

	local v4 = {}

	for _, wall in v3.walls do
		if wall.axis ~= "X" then
			continue
		end

		for _, opening in wall.openings do
			local v5

			if wall.sign > 0 then
				v5 = v3.edge.hi.X
			else
				v5 = v3.edge.lo.X
			end

			table.insert(v4, { side = wall.sign, x = v5, zLo = opening.zLo, zHi = opening.zHi })
		end
	end

	frozen2 = table.freeze({ lo = v3.ball.lo, hi = v3.ball.hi, mouths = table.freeze(v4) })
	return frozen2
end

function PitchBounds.outside(vector3: Vector3, p: number)
	local v3 = PitchBounds.get()

	if not v3 then
		return nil, 0, nil
	end

	for _, wall in v3.walls do
		local v4 = (along(vector3, wall.axis) - (wall.at - wall.sign * p)) * wall.sign -- inferred equivalent call

		if v4 <= 0 or PitchBounds.FAR_OUT < v4 then
			continue
		end

		local v5 = across(vector3, wall.axis) -- inferred equivalent call

		if v5 < wall.lo or wall.hi < v5 or wall.above and vector3.Y + p < wall.above then
			continue
		end

		local v6 = false

		for _, opening in wall.openings do
			if vector3.Z > opening.zLo and vector3.Z < opening.zHi then
				v6 = true
				break
			end
		end

		if not v6 then
			return wall.normal, v4, wall.above
		end
	end

	return nil, 0, nil
end

function PitchBounds.clampIn(vector3: Vector3, p: number)
	local v3 = PitchBounds.get()

	if not v3 then
		return vector3
	end

	local lo = v3.ball.lo
	local hi = v3.ball.hi
	local x = vector3.X
	local v4 = math.clamp(vector3.Z, lo.Z + p, hi.Z - p)
	local v5 = false

	for _, goal in v3.goals do
		if vector3.Z > goal.lo.Z and vector3.Z < goal.hi.Z then
			v5 = true
		end
	end

	if not v5 then
		x = math.clamp(x, lo.X + p, hi.X - p)
	end

	return (Vector3.new(x, vector3.Y, v4))
end

function PitchBounds.room(vector3: Vector3, vector3_2: Vector3, p: number)
	local v3 = PitchBounds.get()

	if not v3 or v3.lines then
		return nil, nil
	end

	local lo = v3.edge.lo
	local hi = v3.edge.hi
	local function on(x: number, x2: number, x3: number, x4: number) -- 1 equivalent call inferred from this helper
		if math.abs(x2) < 1e-6 then
			return 1e999
		end

		local v4

		if x2 > 0 then
			v4 = x4 - p - x
		else
			v4 = x - x3 - p
		end

		return math.max(v4, 0) / math.abs(x2)
	end

	local v4 = on(vector3.X, vector3_2.X, lo.X, hi.X) -- inferred equivalent call
	local z = vector3.Z
	local z2 = vector3_2.Z
	local z3 = lo.Z
	local z4 = hi.Z

	if math.abs(z2) < 1e-6 then
		return v4, 1e999
	end

	local v5

	if z2 > 0 then
		v5 = z4 - p - z
	else
		v5 = z - z3 - p
	end

	return v4, math.max(v5, 0) / math.abs(z2)
end

function PitchBounds.inLines(vector3: Vector3)
	local v3 = PitchBounds.get()

	if v3 and not v3.lines then
		local lo = v3.edge.lo
		local hi = v3.edge.hi
		return (Vector3.new(math.clamp(vector3.X, lo.X, hi.X), vector3.Y, (math.clamp(vector3.Z, lo.Z, hi.Z))))
	end

	return vector3
end

if RunService:IsServer() and RunService:IsRunning() then
	task.spawn(function()
		while not PitchBounds.get() do
			task.wait(0.5)
		end
	end)
end

return PitchBounds