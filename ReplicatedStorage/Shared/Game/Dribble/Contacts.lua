local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Rules = require(script.Parent:WaitForChild("Rules"))
local MatchLink = require((script.Parent.Parent:WaitForChild("MatchLink")))

local BALL_RADIUS = Rules.BALL_RADIUS

local Contacts = {}

function Contacts.closestOnBox(cframe: CFrame, vector3: Vector3, vector3_2: Vector3)
	local pointToObjectSpace = cframe:PointToObjectSpace(vector3_2)
	local v = vector3 / 2
	return cframe:PointToWorldSpace((Vector3.new(
		math.clamp(pointToObjectSpace.X, -v.X, v.X),
		math.clamp(pointToObjectSpace.Y, -v.Y, v.Y),
		(math.clamp(pointToObjectSpace.Z, -v.Z, v.Z))
	)))
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

function Contacts.obstacle(vector3: Vector3, vector3_2: Vector3, vector: Vector3, p)
	local v = vector3_2 - vector3

	if v.Magnitude < 0.001 then
		return nil, vector
	end

	local clone = table.clone(p)

	for _, v2 in CollectionService:GetTagged("MannequinCharacter") do
		table.insert(clone, v2)
	end

	raycastParams.FilterDescendantsInstances = clone
	local spherecast = workspace:Spherecast(vector3, BALL_RADIUS * 0.9, v, raycastParams)

	if spherecast and spherecast.Normal.Y < 0.7 then
		local normal = spherecast.Normal
		return vector3 + v.Unit * math.max(spherecast.Distance - 0.02, 0), vector - normal * (1.7 * vector:Dot(normal))
	end

	return nil, vector
end

local v = nil
local v2 = {}

MatchLink.Changed:Connect(function()
	v = nil
	v2 = {}
end)
function Contacts.goalLines()
	if v then
		return v
	end

	local parts = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(parts, part)
		end
	end

	if #parts < 2 then
		return nil
	end

	table.sort(parts, function(a, b): boolean
		return a.Position.X < b.Position.X
	end)

	local v3 = parts[1]
	local v4 = parts[#parts]

	local function postX(p, p2: number) -- 1 equivalent call inferred from this helper
		local v5 = 0.21428571428571425 * (p.Size.Y / (64 / 7))
		return p.Position.X - p2 * p.Size.X / 2 + p2 * v5
	end

	local v5 = postX(v3, -1) -- inferred equivalent call
	local v6 = 0.21428571428571425 * (v4.Size.Y / (64 / 7))
	v = { v5, v4.Position.X - 1 * v4.Size.X / 2 + 1 * v6 }
	v2 = { v3, v4 }
	return v
end

function Contacts.overGoalLine(p: number): boolean
	local goalLines = Contacts.goalLines()
	return goalLines ~= nil and (p < goalLines[1] or goalLines[2] < p)
end

function Contacts.crossedGoalLine(p: number, p2: number)
	return Contacts.overGoalLine(p2) and not Contacts.overGoalLine(p)
end

function Contacts.crossedGoalMouth(vector3: Vector3, vector3_2: Vector3): boolean
	if not Contacts.crossedGoalLine(vector3.X, vector3_2.X) then
		return false
	end

	local goalLines = Contacts.goalLines()
	local v3 = vector3_2.X < goalLines[1]
	local v4 = if v3 then goalLines[1] else goalLines[2]
	local v5

	if v3 then
		v5 = v2[1]
	else
		v5 = v2[#v2]
	end

	return math.abs(vector3.Z + (vector3_2.Z - vector3.Z) * (v4 - vector3.X) / (vector3_2.X - vector3.X) - v5.Position.Z) <= v5.Size.Z / 2
end

local function inGoal(vector3: Vector3): boolean
	for _, v3 in v2 do
		local pointToObjectSpace = v3.CFrame:PointToObjectSpace(vector3)
		local v4 = v3.Size.Y * 0.06 / 2.56

		if
			math.abs(pointToObjectSpace.X) <= v3.Size.X / 2 - v4
			and math.abs(pointToObjectSpace.Z) <= v3.Size.Z / 2 - v4
		then
			return true
		end
	end

	return false
end

function Contacts.outThroughNet(vector3: Vector3, vector3_2: Vector3)
	return Contacts.goalLines() ~= nil
		and inGoal(vector3)
		and not inGoal(vector3_2)
		and Contacts.overGoalLine(vector3_2.X)
end

function Contacts.limbNames(flag: boolean)
	return if flag then Rules.Poke.DownLimbs else Rules.Poke.Limbs
end

function Contacts.limb(cframe: CFrame, cframe2: CFrame, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: number, vector3_5: Vector3, p2: number)
	local moved = Contacts.moved(cframe, cframe2)

	for i = 1, 4 do
		local v3 = i / 4
		local lerped = vector3_2:Lerp(vector3_3, v3)
		local lerped2 = moved:Lerp(cframe2, v3)
		local v4 = lerped - Contacts.closestOnBox(lerped2, vector3, lerped)

		if v4.Magnitude < BALL_RADIUS then
			if v4.Magnitude > 0.001 then
				vector3_5 = v4.Unit
			end

			return Contacts.knock(moved, cframe2, p, vector3_5, vector3_4, p2), lerped
		end
	end

	return nil, nil
end

function Contacts.moved(cframe: CFrame, cframe2: CFrame)
	if (cframe2.Position - cframe.Position).Magnitude > Rules.Pickup.MaxSweep then
		return cframe2
	end

	return cframe
end

function Contacts.knock(cframe: CFrame, cframe2: CFrame, p: number, vector: Vector3, vector3: Vector3, p2: number)
	local moved = Contacts.moved(cframe, cframe2)
	local poke = Rules.Poke
	local v3 = (cframe2.Position - moved.Position) / math.max(p, 1 / 240)

	if v3.Magnitude > poke.LimbMaxSpeed then
		v3 = v3.Unit * poke.LimbMaxSpeed
	end

	local v4 = v3 * poke.LimbShare
	local dot = (vector3 - v4):Dot(vector)
	local v5

	if dot < 0 then
		v5 = vector3 - vector * ((1 + poke.Restitution) * poke.Transfer * dot)
	else
		v5 = vector3
	end

	local dot2 = (v5 - v4):Dot(vector)

	if dot2 < poke.MinSpeed then
		v5 += vector * (poke.MinSpeed - dot2)
	end

	local vector3_2 = Vector3.new(vector.X, 0, vector.Z)

	if vector3_2.Magnitude > 0.3 then
		local unit = vector3_2.Unit
		local v6 = -(vector3 - v4):Dot(unit)
		local dot3 = (v5 - v4):Dot(unit)

		if v6 > 0 and dot3 < poke.Rebound * v6 then
			v5 += unit * (poke.Rebound * v6 - dot3)
		end
	end

	local v6 = v5 + vector:Cross(Vector3.new(0, 1, 0)) * (p2 * poke.Scatter * v5.Magnitude)
	local v7 = Vector3.new(v6.X, math.max(v6.Y, 0), v6.Z)
	local v8 = math.max(poke.MaxSpeed, vector3.Magnitude)

	if v8 < v7.Magnitude then
		return v7.Unit * v8
	end

	return v7
end

local function flat(vector3: Vector3) -- 9 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local v3 = {}
function Contacts.bodyNames(flag: boolean)
	local result = v3[flag]

	if result then
		return result
	end

	result = table.clone(Contacts.limbNames(flag))
	local v4 = if flag then Rules.Body.DownParts else Rules.Body.Parts

	for _, v5 in v4 do
		table.insert(result, v5)
	end

	v3[flag] = result

	return result
end

function Contacts.armGivesAs(instance, vector3: Vector3)
	local v4 = 1e999
	local v5 = nil

	for childName in Rules.Body.Control do
		local part = instance:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local magnitude = (vector3 - Contacts.closestOnBox(part.CFrame, Contacts.hitSize(part.Size, part), vector3)).Magnitude

		if not (magnitude < v4) then
			continue
		end

		v5 = childName
		v4 = magnitude
	end

	return v5
end

Contacts.hitPad = nil

Contacts.hitScale = nil

function Contacts.closeFoe(model, p): boolean
	if Rules.classic() then
		return false
	end

	if type(p) ~= "table" or type(p.by) ~= "number" or p.by == 0 or not (model and model:IsA("Model")) then
		return false
	end

	if
		RunService:IsStudio() and workspace:GetAttribute("ClosePassOff") == true
		or model:GetAttribute("Role") == "Goalkeeper"
	then
		return false
	end

	local team = model:GetAttribute("Team")

	if team == nil or model:GetAttribute(Rules.ATTR_CHARACTER_ID) == p.by then
		return false
	end

	for _, v4 in CollectionService:GetTagged("MannequinCharacter") do
		if v4:GetAttribute(Rules.ATTR_CHARACTER_ID) == p.by then
			local team2 = v4:GetAttribute("Team")
			return team2 ~= nil and team2 ~= team
		end
	end

	return false
end

function Contacts.closePass(p, p2, p3: number, vector3: Vector3)
	local v4 = Rules.closeShare(p2, p3, vector3)
	return if v4 <= 0 or not Contacts.closeFoe(p, p2) then 0 else v4
end

Contacts.hitLead = nil
function Contacts.lead(p, cframe: CFrame, cframe2: CFrame, p2: number)
	local hitLead = Contacts.hitLead

	if not hitLead then
		return Vector3.new(0, 0, 0)
	end

	local v4, v5 = hitLead(p)

	if v4 <= 0 or v5 <= 0 then
		return Vector3.new(0, 0, 0)
	end

	local v6 = (cframe2.Position - Contacts.moved(cframe, cframe2).Position) * (v4 / math.max(p2, 1 / 240))
	local magnitude = v6.Magnitude

	if v5 < magnitude then
		return v6 * (v5 / magnitude)
	end

	return v6
end

function Contacts.hitSize(vector3: Vector3, p)
	local v4 = vector3 * Rules.Body.HitScale

	local hitScale = Contacts.hitScale

	if p and hitScale then
		v4 *= hitScale(p)
	end

	local hitPad = Contacts.hitPad

	if p and hitPad then
		local v5 = hitPad(p)

		if v5 > 0 then
			return v4 + Vector3.new(1, 1, 1) * (2 * v5)
		end
	end

	return v4
end

Contacts.HIT_LIFT = 0.5
function Contacts.hitLift(p)
	local hitPad = Contacts.hitPad

	if p and hitPad and hitPad(p) > 0 then
		return Contacts.HIT_LIFT
	end

	return 0
end

function Contacts.raise(cframe: CFrame, vector3: Vector3, p: number)
	if p <= 0 then
		return cframe, vector3
	end

	local v4 = Vector3.new(math.abs(cframe.RightVector.Y), math.abs(cframe.UpVector.Y), (math.abs(cframe.LookVector.Y))) * p
	return cframe + Vector3.new(0, 1, 0) * (p / 2), vector3 + v4
end

Contacts.HULL_PAIRS = {
	{ "LeftHand", "RightHand" },
	{ "LeftForearm", "RightForearm" },
	{ "Head", "LeftUpperArm" },
	{ "Head", "RightUpperArm" },
	{ "LeftThigh", "RightThigh" },
	{ "LeftShin", "RightShin" },
	{ "LeftFoot", "RightFoot" }
}

Contacts.HULL_REACH = 4

function Contacts.hulls(instance, callback)
	local hitPad = Contacts.hitPad
	local chest = instance:FindFirstChild("Chest")

	if not (hitPad and chest and chest:IsA("BasePart")) then
		return nil
	end

	local v4 = hitPad(chest)

	if v4 <= 0 then
		return nil
	end

	local result = {}

	for _, v5 in Contacts.HULL_PAIRS do
		local part = instance:FindFirstChild(v5[1])
		local part2 = instance:FindFirstChild(v5[2])

		if not (part and part2 and part:IsA("BasePart") and part2:IsA("BasePart")) then
			continue
		end

		local v6

		if callback then
			v6 = callback(part)
		else
			v6 = part.CFrame
		end

		local position = v6.Position
		local v7

		if callback then
			v7 = callback(part2)
		else
			v7 = part2.CFrame
		end

		local position2 = v7.Position
		local magnitude = (position2 - position).Magnitude

		if not (magnitude > 0.1 and magnitude <= Contacts.HULL_REACH) then
			continue
		end

		local v8 = math.min(part.Size.X, part.Size.Y, part.Size.Z, part2.Size.X, part2.Size.Y, part2.Size.Z) * Rules.Body.HitScale + 2 * v4

		local cf, size = Contacts.raise(
			CFrame.lookAt((position + position2) / 2, position2),
			Vector3.new(v8, v8, magnitude),
			Contacts.HIT_LIFT
		)
		table.insert(result, {
			key = v5[1] .. "-" .. v5[2],
			cf = cf,
			size = size
		})
	end

	return result
end

function Contacts.nearestPart(instance, items, vector3: Vector3, callback)
	local v4 = 1e999
	local v5 = nil

	for _, childName in items do
		local part = instance:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local raise = Contacts.raise
		local v6

		if callback then
			v6 = callback(part)
		else
			v6 = part.CFrame
		end

		local v7, v8 = raise(v6, Contacts.hitSize(part.Size, part), Contacts.hitLift(part))
		local magnitude = (vector3 - Contacts.closestOnBox(v7, v8, vector3)).Magnitude

		if not (magnitude < v4) then
			continue
		end

		v5 = part
		v4 = magnitude
	end

	return v5
end

function Contacts.sweep(cframe: CFrame, cframe2: CFrame, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number, p2: number, vector3_4: Vector3)
	local cframe3 = Contacts.moved(cframe, cframe2)

	for i = 1, p2 do
		local v4 = i / p2
		local lerped = vector3_2:Lerp(vector3_3, v4)
		local cframe4 = cframe3:Lerp(cframe2, v4)
		local closestOnBox = Contacts.closestOnBox(cframe4, vector3, lerped)
		local v5 = lerped - closestOnBox

		if v5.Magnitude < BALL_RADIUS then
			if v5.Magnitude > 0.001 then
				vector3_4 = v5.Unit
			end

			local pointToObjectSpace = cframe4:PointToObjectSpace(closestOnBox)
			local v6 = (cframe2:PointToWorldSpace(pointToObjectSpace) - cframe3:PointToWorldSpace(pointToObjectSpace)) / math.max(p, 1 / 240)
			return v4, closestOnBox + vector3_4 * (BALL_RADIUS + 0.02), vector3_4, v6
		end
	end

	return nil, nil, nil, nil
end

function Contacts.bounce(vector3: Vector3, vector: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	local body = Rules.Body
	local vector2 = vector3 - vector3_3
	local dot = vector2:Dot(vector3_2)

	if -body.MinSpeed < dot then
		return nil, nil
	end

	local v4 = -(1 + body.Restitution) * dot
	local v5 = -(vector2 - vector3_2 * dot + vector:Cross(-vector3_2 * BALL_RADIUS)) / 3.5
	local v6 = body.Friction * v4

	if v6 < v5.Magnitude then
		v5 = not (v5.Magnitude > 1e-9) and Vector3.new(0, 0, 0) or v5.Unit * v6
	end

	return
		vector3 + vector3_2 * v4 + v5,
		vector + (-vector3_2 * BALL_RADIUS):Cross(v5) / (0.4 * BALL_RADIUS * BALL_RADIUS)
end

function Contacts.cushion(vector3: Vector3, vector3_2: Vector3, vector: Vector3, vector3_3: Vector3, vector3_4: Vector3, callback, p: number, p2: number, value: number)
	local body = Rules.Body
	local v4 = math.max(vector3.Y - p, 0)
	local v5 = body.ControlDrop[1] + body.ControlDrop[2] * flat(vector3_3).Magnitude -- inferred equivalent call

	local v6 = math.clamp((v4 - body.ControlHighFrom) / body.ControlHighSpan, 0, 1)
	local v7 = math.clamp(vector3_2.Y * body.ControlKeep, body.ControlRise[1], body.ControlRise[2]) - v5 * (1 - v6) - body.ControlHighDrop * v6
	local v8 = math.max((v7 + math.sqrt(v7 * v7 + p2 * 2 * v4)) / p2, body.ControlMinTime)
	local v9, v10 = callback(v8)
	local v11 = (flat(v9) - flat(vector3_4)) / v8 -- inferred equivalent call
	local v12 = flat(vector) -- inferred equivalent call

	if v12.Magnitude < 0.3 then
		v12 = flat(vector3 - vector3_4) -- inferred equivalent call
	end

	if v12.Magnitude < 0.001 then
		v12 = v11
	end

	local vector2 = not (v12.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v12.Unit
	local v13 = math.clamp(value, 0, 1)
	local vector4 = vector2 * ((body.ControlAhead + body.ControlAheadPerSpeed * flat(v10).Magnitude + body.ControlAheadHigh * math.max(v4 - body.ControlHighFrom, 0)) * (1 + body.ControlHeavy * v13 * v13)) -- inferred equivalent call
	local v14 = flat(v10) -- inferred equivalent call
	local v15 = math.clamp((v14.Magnitude - body.ControlRunFrom) / body.ControlRunSpan, 0, 1)
	local v16

	if v15 > 0 then
		local unit = v14.Unit
		v15 *= math.clamp((vector2:Dot(unit) + body.ControlRunBehind) / body.ControlRunBehind, 0, 1)
		v16 = unit:Cross(Vector3.new(0, 1, 0))
		local v17 = v16 * math.clamp(vector4:Dot(v16), -body.ControlRunSide, body.ControlRunSide)
		vector4 = vector4:Lerp(unit * (body.ControlRunAhead * (1 + body.ControlHeavy * v13 * v13)) + v17, v15)
	else
		v16 = Vector3.new(0, 0, 0)
	end

	local v17 = (flat(v9) + vector4 - flat(vector3)) / v8 - v11 -- inferred equivalent call

	if v17.Magnitude > body.ControlMaxSlide then
		v17 = v17.Unit * body.ControlMaxSlide
	end

	local vector3_5 = Vector3.new(v11.X + v17.X, v7, v11.Z + v17.Z)

	local v18 = vector - v16 * (vector:Dot(v16) * v15)

	if v18.Magnitude > 0.001 then
		local v19 = body.ControlOut * v18.Magnitude
		local unit = v18.Unit
		local dot = (vector3_5 - vector3_3):Dot(unit)

		if dot < v19 then
			vector3_5 += unit * (v19 - dot)
		end
	end

	return vector3_5
end

return Contacts