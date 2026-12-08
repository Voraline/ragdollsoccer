local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local KeeperRules = {}
KeeperRules.BOX_DEPTH = 0.1663938897981451
KeeperRules.BOX_WIDTH = 0.6100577081615829
KeeperRules.STAY_IN_BOX = false
KeeperRules.BOX_SLACK = 1
local v = nil

local matchLink = script.Parent and script.Parent:FindFirstChild("MatchLink")

if matchLink and matchLink:IsA("ModuleScript") then
	local module = require(matchLink)
	module.Changed:Connect(function()
		v = nil
	end)
end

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

local function getPitch()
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
	local v4

	if groundCollider and groundCollider:IsA("BasePart") then
		v4 = groundCollider.Position.Y + groundCollider.Size.Y / 2
	else
		v4 = fieldLines.Position.Y
	end

	local boxDepth = fieldLines:GetAttribute("BoxDepth")
	local boxWidth = fieldLines:GetAttribute("BoxWidth")
	local lineWidth = fieldLines:GetAttribute("LineWidth")
	local v5

	if type(boxDepth) == "number" and type(boxWidth) == "number" then
		v5 = type(lineWidth) == "number"
	else
		v5 = false
	end

	local v6 = {
		centre = Vector3.new((v2.X + v3.X) / 2, v4, (v2.Z + v3.Z) / 2),
		halfLength = (v3.X - v2.X) / 2,
		halfWidth = (v3.Z - v2.Z) / 2,
		boxDepth = 0,
		boxHalf = 0
	}
	local boxDepth2

	if v5 then
		boxDepth2 = boxDepth + lineWidth
	else
		boxDepth2 = (v3.X - v2.X) * KeeperRules.BOX_DEPTH
	end

	v6.boxDepth = boxDepth2
	local boxHalf

	if v5 then
		boxHalf = (boxWidth + lineWidth) / 2
	else
		boxHalf = (v3.Z - v2.Z) / 2 * KeeperRules.BOX_WIDTH
	end

	v6.boxHalf = boxHalf
	v = v6

	return v
end

function KeeperRules.ownSide(p)
	if p ~= "Blue" and p ~= "Red" then
		return nil
	end

	local selected = workspace:GetAttribute("BlueSide") == 1 and 1 or -1

	if p == "Blue" then
		return selected
	end

	return -selected
end

function KeeperRules.area(p)
	local ownSide = KeeperRules.ownSide(p)
	local pitch = getPitch()

	if ownSide and pitch then
		return {
			side = ownSide,
			centre = pitch.centre,
			front = pitch.halfLength - pitch.boxDepth,
			half = pitch.boxHalf,
			line = pitch.halfLength
		}
	end

	return nil
end

function KeeperRules.inGoal(model)
	local v2

	if model == nil then
		return false
	end

	v2 = model:IsA("Model")

	if v2 then
		if model:GetAttribute("Role") == "Goalkeeper" and Players:GetPlayerFromCharacter(model) ~= nil then
			return KeeperRules.ownSide(model:GetAttribute("Team")) ~= nil
		end

		return false
	end

	return v2
end

function KeeperRules.inside(data, vector3: Vector3)
	local v2 = (vector3.X - data.centre.X) * data.side
	local v3 = vector3.Z - data.centre.Z
	local v4 = v3 >= 0 and 1 or -1
	return v2 - data.front, Vector3.new(-data.side, 0, 0), data.half - math.abs(v3), (Vector3.new(0, 0, v4))
end

function KeeperRules.inBox(instance, value: number?): nil | boolean
	local area = KeeperRules.area(instance:GetAttribute("Team"))
	local root = instance:FindFirstChild("Root")

	if not (area and root and root:IsA("BasePart")) then
		return nil
	end

	local v2 = value or 0
	local inside, _, v3 = KeeperRules.inside(area, root.Position)
	return -v2 <= inside and -v2 <= v3
end

function KeeperRules.ball()
	local ball = workspace:FindFirstChild("Ball")

	if ball and ball:IsA("BasePart") and CollectionService:HasTag(ball, "SoccerBall") then
		return ball
	end

	for _, part in CollectionService:GetTagged("SoccerBall") do
		if part:IsA("BasePart") and part.Parent == workspace then
			return part
		end
	end

	return nil
end

function KeeperRules.atFeet(instance, p): boolean
	local v2 = p or KeeperRules.ball()

	if not v2 then
		return false
	end

	local dribbleId = instance:GetAttribute("DribbleId")
	local dribblePath = v2:GetAttribute("DribblePath")
	return type(dribbleId) == "number"
		and dribbleId ~= 0
		and v2:GetAttribute("Possessor") == dribbleId
		and type(dribblePath) == "string"
		and dribblePath ~= ""
end

return KeeperRules