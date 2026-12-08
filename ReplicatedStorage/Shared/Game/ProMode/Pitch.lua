local CollectionService = game:GetService("CollectionService")

local Pitch = {}
Pitch.BOX_DEPTH = 0.1663938897981451
Pitch.BOX_WIDTH = 0.6100577081615829
Pitch.AREA_DEPTH = 0.05482815057283143
Pitch.AREA_WIDTH = 0.2769991755976917
Pitch.SPOT = 0.11020185488270594
Pitch.LINE = 0.0026793075020610057
Pitch.CIRCLE = 31 / 225
Pitch.CORNER = 1 / 45
local v = nil

local function worldBox(fieldLines)
	local cframe = fieldLines.CFrame
	local halfSize = fieldLines.Size / 2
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

function Pitch.get()
	if v then
		return v
	end

	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local fieldLines = field_Roblox and field_Roblox:FindFirstChild("FieldLines")

	if not (field_Roblox and fieldLines and fieldLines:IsA("BasePart")) then
		return nil
	end

	local v2, v3 = worldBox(fieldLines)
	local groundCollider = field_Roblox:FindFirstChild("GroundCollider")
	local groundY

	if groundCollider and groundCollider:IsA("BasePart") then
		groundY = groundCollider.Position.Y + groundCollider.Size.Y / 2
	else
		groundY = fieldLines.Position.Y
	end

	local vector3 = Vector3.new((v2.X + v3.X) / 2, groundY, (v2.Z + v3.Z) / 2)
	local v4 = v3.X - v2.X
	local v5 = v3.Z - v2.Z

	local attributes = fieldLines:GetAttributes()
	local function got(p: string) -- 9 equivalent calls inferred from this helper
		local attribute = attributes[p]
		return if type(attribute) == "number" then attribute else nil
	end

	local lineWidth = got("LineWidth") -- inferred equivalent call
	local boxDepth = got("BoxDepth") -- inferred equivalent call
	local boxWidth = got("BoxWidth") -- inferred equivalent call
	local areaDepth = got("AreaDepth") -- inferred equivalent call
	local areaWidth = got("AreaWidth") -- inferred equivalent call
	local goals = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		local side = part.Position.X > vector3.X and 1 or -1
		local v6 = 0.21428571428571425 * (part.Size.Y / (64 / 7))
		goals[side] = {
			side = side,
			lineX = part.Position.X - side * part.Size.X / 2 + side * v6,
			z = part.Position.Z,
			halfWidth = part.Size.Z / 2 - 2 * v6,
			bottom = part.Position.Y - part.Size.Y / 2,
			height = part.Size.Y - 2 * v6
		}
	end

	if not (goals[1] and goals[-1]) then
		return nil
	end

	local v6 = {
		centre = vector3,
		groundY = groundY,
		halfLength = v4 / 2,
		halfWidth = v5 / 2,
		line = lineWidth or v5 * Pitch.LINE,
		circle = got("Circle") or v5 * Pitch.CIRCLE, -- inferred equivalent call
		arc = got("Arc") or v5 * Pitch.CIRCLE, -- inferred equivalent call
		boxDepth = 0,
		boxHalf = 0,
		areaDepth = 0,
		areaHalf = 0,
		spot = 0,
		corner = 0,
		goals = 0
	}
	local boxDepth2

	if boxDepth and lineWidth then
		boxDepth2 = boxDepth + lineWidth
	else
		boxDepth2 = v4 * Pitch.BOX_DEPTH
	end

	v6.boxDepth = boxDepth2
	local boxHalf

	if boxWidth and lineWidth then
		boxHalf = (boxWidth + lineWidth) / 2
	else
		boxHalf = v5 * Pitch.BOX_WIDTH / 2
	end

	v6.boxHalf = boxHalf
	local areaDepth2

	if areaDepth and lineWidth then
		areaDepth2 = areaDepth + lineWidth
	else
		areaDepth2 = v4 * Pitch.AREA_DEPTH
	end

	v6.areaDepth = areaDepth2
	local areaHalf

	if areaWidth and lineWidth then
		areaHalf = (areaWidth + lineWidth) / 2
	else
		areaHalf = v5 * Pitch.AREA_WIDTH / 2
	end

	v6.areaHalf = areaHalf
	v6.spot = got("Spot") or v4 * Pitch.SPOT -- inferred equivalent call
	v6.corner = got("Corner") or v5 * Pitch.CORNER -- inferred equivalent call
	v6.goals = goals
	v = v6

	return v
end

function Pitch.reset()
	v = nil
end

function Pitch.local_(vector3: Vector3)
	local v2 = Pitch.get()
	return vector3.X - v2.centre.X, vector3.Z - v2.centre.Z
end

function Pitch.at(p: number, p2: number, value: number?)
	local v2 = Pitch.get()
	return (Vector3.new(v2.centre.X + p, v2.groundY + (value or 0), v2.centre.Z + p2))
end

function Pitch.inBox(p: number, vector3: Vector3, value: number?): boolean
	local v2 = Pitch.get()

	if not v2 then
		return false
	end

	local local_, v3 = Pitch.local_(vector3)
	local v4 = value or 0
	local v5 = v2.halfLength - local_ * p
	return local_ * p > 0 and -v4 <= v5 and v5 <= v2.boxDepth + v4 and math.abs(v3) <= v2.boxHalf + v4
end

function Pitch.penaltySpot(p: number)
	local v2 = Pitch.get()
	return Pitch.at(p * (v2.halfLength - v2.spot), 0)
end

function Pitch.cornerSpot(p: number, p2: number, p3: number)
	local v2 = Pitch.get()
	local v3 = v2.line / 2 + p3 * 0.8
	return Pitch.at(p * (v2.halfLength - v3), p2 * (v2.halfWidth - v3), p3)
end

function Pitch.goalKickSpot(p: number, p2: number, p3: number)
	local v2 = Pitch.get()
	local v3 = p2 >= 0 and 1 or -1
	return Pitch.at(p * (v2.halfLength - v2.areaDepth + 1.5), v3 * v2.areaHalf * 0.55, p3)
end

function Pitch.out(vector3: Vector3, p: number): nil | string
	local v2 = Pitch.get()

	if not v2 then
		return nil
	end

	local local_, v3 = Pitch.local_(vector3)

	if math.abs(local_) > v2.halfLength + p then
		return "goal"
	end

	return if math.abs(v3) > v2.halfWidth + p then "touch" else nil
end

function Pitch.clampIn(vector3: Vector3, p: number)
	local v2 = Pitch.get()
	local local_, v3 = Pitch.local_(vector3)
	local v4 = math.clamp(local_, -v2.halfLength + p, v2.halfLength - p)
	local v5 = math.clamp(v3, -v2.halfWidth + p, v2.halfWidth - p)
	return Pitch.at(v4, v5, vector3.Y - v2.groundY)
end

return Pitch