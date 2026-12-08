local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local BallView = require((script.Parent:WaitForChild("BallView")))

local Rules = Dribble.Rules
local Contacts = Dribble.Contacts
local closePass = Rules.ClosePass

local function flat(position: Vector3) -- 1 equivalent call inferred from this helper
	return (Vector3.new(position.X, 0, position.Z))
end

local serverTimeNows = {}
local v = {}

local function note()
	local character = Players.LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if not (characterRoot and characterRoot:IsA("BasePart")) then
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()
	local v2 = flat(characterRoot.Position) -- inferred equivalent call
	local count = #serverTimeNows

	if count > 0 and ((v2 - v[count]).Magnitude > 20 or serverTimeNow < serverTimeNows[count]) then
		table.clear(serverTimeNows)
		table.clear(v)
	end

	table.insert(serverTimeNows, serverTimeNow)
	table.insert(v, v2)

	while #serverTimeNows > 2 and serverTimeNows[2] < serverTimeNow - 1 do
		table.remove(serverTimeNows, 1)
		table.remove(v, 1)
	end
end

local ClosePass = {}

function ClosePass.bodyAt(p: number)
	local count = #serverTimeNows

	if count == 0 or p < serverTimeNows[1] then
		return nil
	end

	if serverTimeNows[count] <= p then
		return v[count]
	end

	for i = count - 1, 1, -1 do
		local v2 = serverTimeNows[i]

		if v2 <= p then
			local v3 = serverTimeNows[i + 1]
			local v4 = not (v2 < v3) and 0 or (p - v2) / (v3 - v2)
			return v[i]:Lerp(v[i + 1], v4)
		end
	end

	return v[1]
end

local v2 = nil
local v3 = nil
local v4 = {}
local function shareFor(parent)
	local _, _, v5 = BallView.freeSim()
	local drawnTime = BallView.drawnTime()

	if v5 ~= v2 or drawnTime ~= v3 then
		v2 = v5
		v3 = drawnTime
		table.clear(v4)
	end

	local v6 = v4[parent]

	if v6 ~= nil then
		return v6
	end

	local v7

	if v5 then
		v7 = BallView.getPosition()
	end

	v6 = (not v5 or typeof(v7) ~= "Vector3") and 0 or Contacts.closePass(parent, v5, drawnTime, v7)
	v4[parent] = v6

	return v6
end

ClosePass.shareFor = shareFor

local function hitScale(instance)
	local v5 = closePass.Thin[instance.Name]

	if not v5 then
		return Vector3.new(1, 1, 1)
	end

	local parent = instance.Parent

	if not parent then
		return Vector3.new(1, 1, 1)
	end

	local v6 = shareFor(parent)

	if v6 <= 0 then
		return Vector3.new(1, 1, 1)
	end

	local v7 = (math.min(closePass[v5] / Rules.Body.HitScale, 1) - 1) * v6 + 1
	local size = instance.Size

	if size.X >= size.Y and size.X >= size.Z then
		return (Vector3.new(1, v7, v7))
	end

	if size.Y >= size.Z then
		return (Vector3.new(v7, 1, v7))
	end

	return (Vector3.new(v7, v7, 1))
end

ClosePass.hitScale = hitScale

function ClosePass.OnStart()
	Contacts.hitScale = hitScale
	RunService.Heartbeat:Connect(note)
end

return ClosePass