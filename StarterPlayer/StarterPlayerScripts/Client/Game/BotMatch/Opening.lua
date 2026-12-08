local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Onboarding = require((Game:WaitForChild("Onboarding")))
local Authority = require((script.Parent:WaitForChild("Authority")))
local Round = require((script.Parent:WaitForChild("Round")))

local LocalPlayer = Players.LocalPlayer

local Opening = {}
Opening.CALM = 12
Opening.STAND = 1
Opening.YOU = 1.6
Opening.LAYOUT = {
	Blue = { Vector2.new(-0.05, -0.45), Vector2.new(-0.05, 0.45) },
	Red = { Vector2.new(0.6, -0.3), Vector2.new(0.6, 0.3), Vector2.new(-0.3, 0.6) }
}

Opening.ROLES = {
	{ lateral = 5, ahead = 2, sprint = true },
	{ lateral = 5, ahead = 2, sprint = true },
	{ lateral = 4, ahead = -8, sprint = false }
}

local start = Onboarding.START
local v = nil
local v2 = nil
local heartbeatConnection = nil

local function now() -- 2 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function frame()
	local vector3 = Vector3.new(-Round.sideOf("Blue"), 0, 0)
	return vector3, vector3:Cross(Vector3.new(0, 1, 0))
end

function Opening.wanted(p)
	if RunService:IsStudio() then
		local attribute = workspace:GetAttribute(start.STUDIO_ATTRIBUTE)

		if type(attribute) == "boolean" then
			return attribute
		end
	end

	return type(p) == "table" and p.opening == true and ReplicatedStorage:GetAttribute(start.ATTR_ON) == true
end

function Opening.place(p, data, callback): boolean
	local character = LocalPlayer.Character

	if not (character and table.find(p.Blue, character)) then
		return false
	end

	local vector3 = Vector3.new(-Round.sideOf("Blue"), 0, 0)
	local cross = vector3:Cross(Vector3.new(0, 1, 0))

	local function at(vector2: Vector2) -- 2 equivalent calls inferred from this helper
		return data.centre + vector3 * (vector2.X * data.halfLength) + cross * (vector2.Y * data.halfWidth)
	end

	callback(character, data.centre - vector3 * Opening.YOU, vector3)
	local count = 0

	for _, v3 in p.Blue do
		if v3 == character then
			continue
		end

		count += 1
		callback(v3, at(Opening.LAYOUT.Blue[count] or Vector2.new(-0.1, count % 2 == 0 and 0.6 or -0.6)), vector3) -- inferred equivalent call
	end

	for k, v3 in p.Red do
		local v4 = at(Opening.LAYOUT.Red[k] or Vector2.new(0.5, k % 2 == 0 and 0.6 or -0.6)) -- inferred equivalent call
		local vector3_2 = Vector3.new(data.centre.X - v4.X, 0, data.centre.Z - v4.Z)
		local v5

		if vector3_2.Magnitude > 1 then
			v5 = vector3_2.Unit
		else
			v5 = -vector3
		end

		callback(v3, v4, v5)
	end

	return true
end

function Opening.start(p, p2)
	Opening.stop()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if not character or not characterRoot or not characterRoot:IsA("BasePart") or type(p2) ~= "table" then
		return
	end

	local cross = Vector3.new(-Round.sideOf("Blue"), 0, 0):Cross(Vector3.new(0, 1, 0))

	local roles = {}

	for k, v3 in p.Red do
		local v4 = Opening.ROLES[k] or Opening.ROLES[1]
		local root = v3:FindFirstChild("Root")

		roles[v3] = {
			side = root and root:IsA("BasePart") and (root.Position - characterRoot.Position):Dot(cross) < 0 and -1 or 1,
			lateral = v4.lateral,
			ahead = v4.ahead,
			sprint = v4.sprint
		}
	end

	local v3 = ReplicatedStorage:GetAttribute(start.ATTR_CALM)

	if type(v3) ~= "number" or v3 ~= v3 then
		v3 = Opening.CALM
	end

	local v4 = math.clamp(v3, 0, 60)
	local v5 = now() -- inferred equivalent call
	local calm = {
		untilT = v5 + v4,
		standUntil = v5 + Opening.STAND,
		roles = roles
	}
	v = calm
	v2 = p2
	p2.calm = calm
	local dribbleId = character:GetAttribute("DribbleId")
	local flag = false
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		if p2.calm ~= calm then
			Opening.stop()
			return
		end

		local v6 = now() >= calm.untilT or Round.getState() ~= "Playing" or LocalPlayer.Character ~= character -- inferred equivalent call
		local possessor = Authority.getPossessor()

		if possessor == character then
			flag = true
		elseif possessor == nil then
			if flag then
				local current = Authority.current()
				v6 = not current or current.kind ~= "lost" or current.by ~= dribbleId or v6
			end
		else
			v6 = true
		end

		if v6 then
			Opening.stop()
		end
	end)
end

function Opening.stop()
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	if v2 and v2.calm == v then
		v2.calm = nil
	end

	v = nil
	v2 = nil
end

function Opening.active(): boolean
	return v ~= nil
end

return Opening