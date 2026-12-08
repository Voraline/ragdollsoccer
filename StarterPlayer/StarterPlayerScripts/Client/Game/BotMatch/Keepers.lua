local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Authority = require((script.Parent:WaitForChild("Authority")))
local Bodies = require((script.Parent:WaitForChild("Bodies")))

local LocalPlayer = Players.LocalPlayer

local Keepers = {}
Keepers.FOLDER = "BotMatchKeeper"
Keepers.WEAKER = {
	Reaction = { 0.34, 0.46 },
	ReactionSet = { 0.24, 0.32 },
	SaveEasy = 0.55,
	SaveHard = 0.02,
	DistantBonus = 0.05,
	CatchChance = 0.7
}
Keepers.EASY_TEAM = "Red"
Keepers.EASIER = {
	Gap = 4,
	Reaction = { 0.5, 0.62 },
	ReactionSet = { 0.36, 0.46 },
	CatchChance = 0.35,
	CatchSure = 15,
	BlockKeep = { 0.15, 0.25 },
	BlockSpeed = { 6, 22 },
	GatherOwn = 1.5,
	ShuffleSpeed = 11,
	RushZone = 26,
	SlideRange = 6,
	SlideRest = 4,
	SmotherReach = 0.8,
	RunSpeed = 21
}

local v = nil
local v2 = nil
local v3 = {}
local heartbeatConnection = nil
local v4 = nil
local v5 = false

local function services()
	return {
		BallService = {
			free = Authority.free,
			sample = Authority.sample,
			running = Authority.running,
			current = Authority.current,
			spare = Authority.spare
		},
		PossessionService = {
			getPossessor = Authority.getPossessor,
			keeperTake = Authority.keeperTake,
			keeperRelease = Authority.keeperRelease,
			setFree = Authority.setFree
		},
		MannequinCharacters = Bodies.services,
		bodies = function()
			local result = {}
			local character = LocalPlayer.Character

			if character then
				table.insert(result, character)
			end

			for _, v6 in Bodies.all() do
				if v6.Parent and v6:GetAttribute("AIGoalie") ~= true then
					table.insert(result, v6)
				end
			end

			return result
		end,
		pings = function()
			return {}
		end
	}
end

local function goals()
	local parts = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(parts, part)
		end
	end

	if #parts < 2 then
		return {}
	end

	local total = 0

	for _, v6 in parts do
		total += v6.Position.X
	end

	local average = total / #parts
	local result = {}

	for _, v6 in parts do
		local side = average < v6.Position.X and 1 or -1
		local v7 = 0.21428571428571425 * (v6.Size.Y / (64 / 7))
		table.insert(result, {
			side = side,
			team = side == -1 and "Blue" or "Red",
			lineX = v6.Position.X - side * v6.Size.X / 2 + side * v7,
			z = v6.Position.Z,
			halfWidth = v6.Size.Z / 2 - 2 * v7,
			height = v6.Size.Y - 2 * v7
		})
	end

	return result
end

function Keepers.aim()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return nil
	end

	local lookVector = currentCamera.CFrame.LookVector
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	return if vector3.Magnitude > 0.001 then vector3.Unit else nil
end

local function wrapGap(state) -- 1 equivalent call inferred from this helper
	if state.__botKeeperGap then
		return
	end

	state.__botKeeperGap = true
	local spotFor = state._spotFor

	if type(spotFor) ~= "function" then
		return
	end

	function state:_spotFor(vector3: Vector3)
		local v6 = spotFor(self, vector3)
		local v7 = v2
		local gap = v7 and v7.Gap

		if type(gap) ~= "number" or gap <= 0 then
			return v6
		end

		local success, result = pcall(function()
			local goal = self.goal
			local aim = Keepers.aim()

			if not goal or not aim or math.abs(aim.X) < 0.001 then
				return nil
			end

			local v8 = (v6.X - vector3.X) / aim.X

			if v8 <= 0 then
				return nil
			end

			local v9 = vector3.Z + aim.Z * v8
			local v10 = v6.Z - v9

			if gap <= math.abs(v10) then
				self.botKeeperSide = v10 >= 0 and 1 or -1
				return nil
			end

			local v11 = goal.halfWidth - (v7.PostInset or 2.5)
			local botKeeperSide = self.botKeeperSide or v10 >= 0 and 1 or -1
			local v12 = v9 + botKeeperSide * gap

			if v11 < math.abs(v12 - goal.z) then
				botKeeperSide = -botKeeperSide
				v12 = v9 + botKeeperSide * gap

				if v11 < math.abs(v12 - goal.z) then
					return nil
				end
			end

			self.botKeeperSide = botKeeperSide
			return (Vector3.new(v6.X, v6.Y, v12))
		end)
		return if success and result then result else v6
	end
end

local function load()
	if v then
		return v
	end

	local child = ReplicatedStorage:WaitForChild(Keepers.FOLDER, 10)
	local services2 = child and child:FindFirstChild("Services")
	local keeper = child and child:FindFirstChild("Keeper")

	if not (services2 and services2:IsA("ModuleScript") and keeper and keeper:IsA("ModuleScript")) then
		warn("[BotMatch] no keeper's code to run (ReplicatedStorage." .. Keepers.FOLDER .. ")")
		return nil
	end

	local module = require(services2)
	module.use(services())
	local config = child:FindFirstChild("Config")

	if config and config:IsA("ModuleScript") then
		local success, result = pcall(function()
			local module2 = require(config)

			for k, v6 in Keepers.WEAKER do
				module2[k] = v6
			end

			v2 = module2
		end)

		if not success then
			warn("[BotMatch] keeper's numbers: " .. tostring(result))
		end
	end

	local module2 = require(keeper)
	v = module2
	wrapGap(v) -- inferred equivalent call
	local kickPreview = script.Parent.Parent:FindFirstChild("KickPreview")
	local distribute = child:FindFirstChild("Distribute")

	if
		kickPreview
		and kickPreview:IsA("ModuleScript")
		and distribute
		and distribute:IsA("ModuleScript")
		and config
		and config:IsA("ModuleScript")
	then
		local success, result = pcall(function()
			local module3 = require(kickPreview)
			local watchKeepers = module3.watchKeepers
			local v6 = v
			local module4 = require(distribute)
			local module5 = require(config)
			watchKeepers(v6, module4, module5)
		end)

		if not success then
			warn("[BotMatch] keeper's preview line: " .. tostring(result))
		end
	end

	return v
end

local function easier()
	local v6 = ReplicatedStorage:GetAttribute("BotKeeperOn") == true

	if RunService:IsStudio() then
		local botKeeperTest = workspace:GetAttribute("BotKeeperTest")

		if type(botKeeperTest) == "boolean" then
			v6 = botKeeperTest
		end
	end

	if not v6 then
		return nil, false
	end

	local clone = table.clone(Keepers.EASIER)
	local v7 = false
	local botKeeperTune = ReplicatedStorage:GetAttribute("BotKeeperTune")

	if type(botKeeperTune) ~= "string" then
		return clone, false
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, botKeeperTune)

	if not (success and type(result) == "table") then
		return clone, v7
	end

	v7 = result.bots == true

	for k, v8 in Keepers.EASIER do
		local v9 = result[k]

		if type(v8) == "number" and type(v9) == "number" and v9 == v9 and math.abs(v9) < 10000 then
			clone[k] = v9
		elseif
			type(v8) == "table"
			and type(v9) == "table"
			and type(v9[1]) == "number"
			and type(v9[2]) == "number"
			and v9[1] == v9[1]
			and v9[1] >= 0
			and v9[2] >= v9[1]
			and v9[2] < 10
		then
			clone[k] = { v9[1], v9[2] }
		end
	end

	return clone, v7
end

local function ballOwner()
	local possessor = Authority.getPossessor()

	if possessor then
		return possessor
	end

	local v6

	if Authority.running() then
		v6 = Authority.current()
	end

	if not v6 or not v6.by or v6.by == 0 then
		return nil
	end

	local character = LocalPlayer.Character

	if character and character:GetAttribute("DribbleId") == v6.by then
		return character
	end

	for _, v7 in Bodies.all() do
		if v7:GetAttribute("DribbleId") == v6.by then
			return v7
		end
	end

	return nil
end

local function stepOne(p, dt: number)
	local v6 = v4
	local v7 = v2
	local v8 = nil

	if v6 and v7 and p.goal and p.goal.team == Keepers.EASY_TEAM then
		local v9 = ballOwner()
		local v10

		if v9 == nil then
			v10 = false
		else
			v10 = v9 == LocalPlayer.Character
		end

		if
			v9
			and (v10 or v5 and v9:GetAttribute("Team") ~= Keepers.EASY_TEAM and v9:GetAttribute("AIGoalie") ~= true)
		then
			v8 = {}

			for k, v11 in v6 do
				if not (k ~= "Gap" or v10) then
					continue
				end

				v8[k] = v7[k]
				v7[k] = v11
			end
		end
	end

	local success, result = pcall(p.step, p, dt)

	if v8 and v7 then
		for k in v6 do
			v7[k] = v8[k]
		end
	end

	if not success then
		warn("[BotMatch] keeper: " .. tostring(result))
	end
end

function Keepers.preload()
	load()
end

function Keepers.start()
	Keepers.stop()
	local v6 = load()
	local modelsByTeam = {}

	if not v6 then
		return modelsByTeam
	end

	local v7 = 0

	for _, v8 in goals() do
		v7 += 1
		task.spawn(function()
			local success, result = pcall(v6.new, v8)

			if success and result then
				table.insert(v3, result)
				modelsByTeam[v8.team] = result.model
			else
				warn("[BotMatch] keeper: " .. tostring(result))
			end

			v7 -= 1
		end)
	end

	local v8 = os.clock() + 3

	while v7 > 0 and os.clock() < v8 do
		task.wait()
	end

	v4, v5 = easier()

	if v4 and RunService:IsStudio() then
		print("[BotMatch] easier keeper on (" .. Keepers.EASY_TEAM .. ", " .. (v5 and "every Blue shot" or "your shots") .. ")")
	end

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
		for i = #v3, 1, -1 do
			local v9 = v3[i]

			if v9:alive() then
				stepOne(v9, dt)
			else
				table.remove(v3, i)
			end
		end
	end)
	return modelsByTeam
end

function Keepers.stop()
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	v4 = nil
	v5 = false

	for _, v6 in v3 do
		pcall(v6.destroy, v6)
	end

	table.clear(v3)
end

return Keepers