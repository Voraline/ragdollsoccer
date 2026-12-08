local CollectionService = game:GetService("CollectionService")

local GoalLine = {}
GoalLine.NEAR = 20
GoalLine.SLACK = 0.1
GoalLine.WAIT = { 0.15, 0.3 }
GoalLine.DRAWN = false
GoalLine.DRAWN_LATE = 0.4
GoalLine.DRAWN_CATCHUP = 0.3
GoalLine.DRAWN_EASE = 0.15
GoalLine.KEEPER = true
GoalLine.KEEPER_LATE = 0.25
GoalLine.KEEPER_WAIT = 0.7
GoalLine.KEEPER_TOLD = 0.6
GoalLine.KEEPER_TELL_EVERY = 0.1
GoalLine.KEEPER_TELL_STEP = 0.02
GoalLine.KEEPER_TELL_NEAR = 70
GoalLine.ATTR = "GoalLineJudged"

function GoalLine.drawnLate(p: number, p2: number?, p3: number, flag: boolean, flag2: boolean?)
	local v

	if flag2 and GoalLine.KEEPER then
		v = GoalLine.KEEPER_LATE
	else
		v = not GoalLine.DRAWN and 0 or GoalLine.DRAWN_LATE
	end

	if flag or v <= 0 then
		return 0
	end

	local v2 = not p2 and 0 or math.max(p - p2 - p3 - GoalLine.DRAWN_EASE, 0)
	return (math.clamp(v - GoalLine.DRAWN_CATCHUP * v2, 0, v))
end

function GoalLine.toldLate(value: number, p: number, p2: number)
	return (math.clamp(value, 0, (math.max(math.min(GoalLine.KEEPER_TOLD, p2 - p), 0))))
end

function GoalLine.waitFor(p: number, value: number?, flag: boolean?)
	local v

	if flag and GoalLine.KEEPER then
		v = math.max(GoalLine.KEEPER_WAIT, GoalLine.WAIT[2])
	else
		v = GoalLine.WAIT[2]
	end

	return (math.clamp(math.max(p, 0) + GoalLine.SLACK + (value or 0), GoalLine.WAIT[1], v))
end

function GoalLine.goals()
	local parts = {}
	local total = 0

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		table.insert(parts, part)
		total += part.Position.X
	end

	if #parts < 2 then
		return {}
	end

	local average = total / #parts
	local result = {}

	for _, v in parts do
		local side = average < v.Position.X and 1 or -1
		local v2 = 0.21428571428571425 * (v.Size.Y / (64 / 7))
		table.insert(result, {
			side = side,
			lineX = v.Position.X - side * v.Size.X / 2 + side * v2,
			z = v.Position.Z,
			halfWidth = v.Size.Z / 2 - 2 * v2,
			height = v.Size.Y - 2 * v2
		})
	end

	return result
end

function GoalLine.over(items, vector3: Vector3, vector3_2: Vector3, p: number, p2: number)
	for _, item in items do
		local v = (vector3.X - item.lineX) * item.side - p
		local v2 = (vector3_2.X - item.lineX) * item.side - p

		if not (v <= 0 and v2 > 0) then
			continue
		end

		local v3 = v / (v - v2)
		local lerped = vector3:Lerp(vector3_2, v3)

		if math.abs(lerped.Z - item.z) < item.halfWidth and lerped.Y - p2 < item.height then
			return v3, item
		end
	end

	return nil, nil
end

function GoalLine.inside(items, vector3: Vector3, p: number, p2: number)
	for _, item in items do
		if
			p < (vector3.X - item.lineX) * item.side
			and math.abs(vector3.Z - item.z) < item.halfWidth
			and vector3.Y - p2 < item.height
		then
			return item
		end
	end

	return nil
end

return GoalLine