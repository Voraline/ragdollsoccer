local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local Kick = require(Game:WaitForChild("Kick"))
local KeeperRules = require((Game:WaitForChild("KeeperRules")))
local Practice = require(Game:WaitForChild("Practice"))
local DribbleClient = require((script.Parent:WaitForChild("DribbleClient")))
local Alert = require((script.Parent:WaitForChild("UI"):WaitForChild("Alert")))

local OwnGoalWarning = {}
OwnGoalWarning.TEXT = "You are shooting at your own goal!"
local v = 2 * BallSim.STEP

local v2 = { SideFoot = true, PushPass = true, VolleyPush = true, VolleyPass = true }
local isStudio = RunService:IsStudio()

local lastTime = -1e999

local function flat(vector3: Vector3) -- 3 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function mouthAt(ownSide: number)
	local parts = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(parts, part)
		end
	end

	if #parts ~= 2 then
		return nil
	end

	table.sort(parts, function(a, b): boolean
		return a.Position.X < b.Position.X
	end)

	local out = ownSide < 0 and -1 or 1
	local v3 = if out < 0 then parts[1] else parts[2]

	local v4 = v3.Size.Y / (64 / 7)
	local v5 = v3.Position.Y - v3.Size.Y / 2
	return {
		x = v3.Position.X + out * (0.21428571428571425 * v4 - v3.Size.X / 2),
		z = v3.Position.Z,
		halfWidth = 183 / 14 * v4,
		top = v5 + 61 / 7 * v4,
		out = out
	}
end

local function playing()
	local character = LocalPlayer.Character

	if not character then
		return nil, nil
	end

	local team = character:GetAttribute("Team")

	if
		team ~= "Blue" and team ~= "Red"
		or Practice.isPractice()
		or LocalPlayer:GetAttribute("InTutorial") == true and LocalPlayer:GetAttribute("InBotMatch") ~= true
	then
		return nil, nil
	end

	local proState = ReplicatedStorage:FindFirstChild("ProState")

	if proState and proState:GetAttribute("Phase") == "Shootout" then
		return nil, nil
	end

	return character, team
end

local function teammates(p, p2: string)
	local result = {}

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model ~= p and model:IsA("Model") and model:IsDescendantOf(workspace) and model:GetAttribute("Team") == p2) then
			continue
		end

		local root = model:FindFirstChild("Root")

		if not (root and root:IsA("BasePart")) then
			continue
		end

		local v3 = {
			pos = root.Position,
			run = flat(root.AssemblyLinearVelocity), -- inferred equivalent call
			name = model.Name
		}
		table.insert(result, v3)
	end

	return result
end

function OwnGoalWarning.judge(pos2: Vector3, vel: Vector3, vector3: Vector3?, p, p2: string, p3)
	local ownSide = KeeperRules.ownSide(p2)
	local v3

	if ownSide then
		v3 = mouthAt(ownSide)
	end

	if not v3 then
		return nil, "no goal found"
	end

	if (pos2.X - v3.x) * v3.out >= 0 then
		return nil, "struck behind the goal line"
	end

	local flight = World.FLIGHT
	local params = World.params()
	local groundY = World.get().groundY

	local v4 = BallSim.fromEvent(flight, {
		seq = 0,
		t = 0,
		pos = pos2,
		vel = vel,
		spin = vector3 or Vector3.new(0, 0, 0),
		kind = "kick",
		by = 0,
		pid = 0,
		n = 0
	}, groundY)

	local v5 = { v4.pos }

	local v6 = v4.pos
	local v7 = { groundY = groundY, frames = {}, bodies = {} }
	local v8 = nil
	local v9 = { 0 }
	local total = 0

	for _ = 1, math.ceil(3 / v) do
		if BallSim.resting(v4, flight) then
			break
		end

		v4 = BallSim.step(flight, v4, v, params, v7, false, 0, nil)
		local pos = v4.pos

		if (pos.X - v3.x) * v3.out >= 0 then
			local v10 = math.clamp((v3.x - v6.X) / (pos.X - v6.X), 0, 1)
			v8 = v6:Lerp(pos, v10)
			table.insert(v5, v8)
			table.insert(v9, total + v * v10)
			break
		end

		total += v
		table.insert(v5, pos)
		table.insert(v9, total)
		v6 = pos
	end

	if not v8 then
		return nil, "doesn't get to the goal line"
	end

	local wide = math.abs(v8.Z - v3.z) - v3.halfWidth
	local over = v8.Y - v3.top

	if wide > 5 or over > 4 then
		return nil, string.format("crosses the goal line %.1f studs wide, %.1f over", wide, over)
	end

	local v10 = vel.Magnitude >= 90

	for _, v11 in p3 or teammates(p, p2) do
		local pos = v11.pos
		local v12 = (v3.x - pos.X) * v3.out
		local v13

		if v12 > -3 and v12 <= 15 then
			v13 = math.abs(pos.Z - v3.z) <= v3.halfWidth + 5
		else
			v13 = false
		end

		if v13 and v10 or not (flat(pos - pos2).Magnitude >= 4) then -- inferred equivalent call
			continue
		end

		for k, v14 in v5 do
			if v14.Y - groundY <= 9 and flat(v14 - (pos + v11.run * math.min(v9[k], 0.6))).Magnitude <= 7 then -- inferred equivalent call
				return "pass", v11.name
			end
		end
	end

	return "own", {
		wide = wide,
		over = over,
		speed = vel.Magnitude,
		time = v9[#v9]
	}
end

local function struck(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?, value: string?)
	if type(value) ~= "string" or v2[value] then
		return
	end

	local family = Kick.Families[value]

	if type(family) == "table" and family.header then
		return
	end

	local v3, v4 = playing()

	if not (v3 and v4) then
		return
	end

	local judge, v5 = OwnGoalWarning.judge(vector3, vector3_2, vector3_3, v3, v4)

	if isStudio and judge then
		if judge == "own" then
			print(string.format(
				"[OwnGoalWarning] %s at your own goal: %.0f studs/s, %.1f wide, %.1f over, %.2f s to the line",
				value,
				v5.speed,
				v5.wide,
				v5.over,
				v5.time
			))
		else
			print(string.format("[OwnGoalWarning] %s at your own goal, a pass to %s", value, (tostring(v5))))
		end
	end

	if judge == "own" and os.clock() - lastTime >= 6 then
		lastTime = os.clock()
		Alert.show(OwnGoalWarning.TEXT, 3.5)
	end
end

local function later(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?, p: string?) -- 2 equivalent calls inferred from this helper
	task.defer(function()
		local success, result = pcall(struck, vector3, vector3_2, vector3_3, p)

		if not success then
			warn("[OwnGoalWarning] " .. tostring(result))
		end
	end)
end

function OwnGoalWarning.OnStart()
	local strike = DribbleClient.strike
	local strikeFree = DribbleClient.strikeFree
	function DribbleClient.strike(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?, p: string?, p2: number)
		local v3 = strike(vector3, vector3_2, vector3_3, p, p2)

		if v3 then
			later(vector3, vector3_2, vector3_3, p) -- inferred equivalent call
		end

		return v3
	end

	function DribbleClient.strikeFree(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: string, p2: number)
		local v3 = strikeFree(vector3, vector3_2, vector3_3, p, p2)

		if v3 then
			later(vector3, vector3_2, vector3_3, p) -- inferred equivalent call
		end

		return v3
	end
end

return OwnGoalWarning