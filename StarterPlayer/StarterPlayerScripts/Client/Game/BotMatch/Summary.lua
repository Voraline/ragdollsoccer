local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local BallSim = require((Game:WaitForChild("BallSim")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local parent = script.Parent.Parent
local Authority = require((script.Parent:WaitForChild("Authority")))
local Round = require((script.Parent:WaitForChild("Round")))
local Bodies = require((script.Parent:WaitForChild("Bodies")))

local LocalPlayer = Players.LocalPlayer

local Summary = {}

Summary.RATING = {
	start = 6,
	goals = 0.7,
	assists = 0.4,
	onTarget = 0.15,
	passes = 0.04,
	dribbles = 0.2,
	tackles = 0.2,
	win = 0.2,
	turnovers = -0.15,
	missedSlides = -0.2,
	teamSlides = -0.4,
	ownGoals = -1.5
}
Summary.GOAL_PAR = 4
Summary.GOAL_POWER = 0.75
Summary.GOAL_SCALE_MAX = 1.5
Summary.GOAL_STATS = { goals = true, assists = true, onTarget = true, ownGoals = true }
Summary.RATING_KNEE = 9
Summary.RATING_TOP_SHARE = 0.5
Summary.SHOT_RANGE = 165
Summary.SHOT_WIDE = 14
Summary.SHOT_HIGH = 12
Summary.SHOT_LOOK = 5
Summary.PASS_FOR = 12
Summary.TAKEN_FOR = 1
Summary.SAMPLE_EVERY = 1
local v = { kick = true, pass = true }
local v2 = {
	"seconds",
	"goals",
	"assists",
	"shots",
	"onTarget",
	"passes",
	"passTries",
	"dribbles",
	"tackles",
	"turnovers",
	"missedSlides",
	"teamSlides",
	"ownGoals",
	"keeperSeconds"
}

local v3 = {
	Head = true,
	Chest = true,
	LeftUpperArm = true,
	RightUpperArm = true,
	LeftForearm = true,
	RightForearm = true
}

local v4 = {}
local v5 = {}
local v6 = { Blue = 0, Red = 0 }
local v7 = nil
local v8 = -1
local v9 = nil
local v10 = nil
local v11 = nil
local v12 = 0
local v13 = nil
local v14 = nil
local v15 = false
local v16 = {}
local connections = {}
local v17 = nil
local onClientEventConnection = nil

local function now() -- 2 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function piece(childName: string)
	local moduleScript = parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success then result else nil
end

local function teamOf(instance) -- 5 equivalent calls inferred from this helper
	local team = instance and instance:GetAttribute("Team")
	return if type(team) == "string" then team else nil
end

local function isKeeper(instance): boolean -- 3 equivalent calls inferred from this helper
	return instance:GetAttribute("Role") == "Goalkeeper"
end

local function attackSign(p: string) -- 2 equivalent calls inferred from this helper
	return -Round.sideOf(p)
end

local function modelById(by: number)
	if by == 0 then
		return nil
	end

	local character = LocalPlayer.Character

	if character and character:GetAttribute("DribbleId") == by then
		return character
	end

	for _, v18 in Bodies.all() do
		if v18:GetAttribute("DribbleId") == by then
			return v18
		end
	end

	return nil
end

local function entryOf(instance) -- 3 equivalent calls inferred from this helper
	if not instance then
		return nil
	end

	if not isKeeper(instance) then -- inferred equivalent call
		return v4[instance]
	end

	local team = teamOf(instance) -- inferred equivalent call

	if team then
		return v5[team]
	end

	return nil
end

local function add(p, p2: string, value: number?) -- 12 equivalent calls inferred from this helper
	if p then
		p[p2] = (p[p2] or 0) + (value or 1)
	end
end

local function newEntry(userId: number, name: string, display: string, team: string) -- 4 equivalent calls inferred from this helper
	local entry = {
		userId = userId,
		name = name,
		display = display,
		team = team,
		depthSum = 0,
		sideSum = 0,
		samples = 0
	}

	for _, v18 in v2 do
		entry[v18] = 0
	end

	return entry
end

local function judgeShot(data, p: string): (boolean, boolean)
	local v18 = attackSign(p) -- inferred equivalent call
	local goal = Round.goal(v18)

	if not goal then
		return false, false
	end

	local lineX = goal.lineX

	if (lineX - data.pos.X) * v18 > Summary.SHOT_RANGE or (lineX - data.pos.X) * v18 < -2 or data.vel.X * v18 <= 1 then
		return false, false
	end

	local v19 = World.get()
	local v20 = { groundY = v19.groundY, frames = {}, bodies = {} }
	local flight = World.FLIGHT
	local params = World.params()
	local success, result = pcall(BallSim.fromEvent, flight, {
		seq = 0,
		t = 0,
		pos = data.pos,
		vel = data.vel,
		spin = data.spin,
		kind = "kick",
		by = 0,
		pid = 0,
		n = 0
	}, v19.groundY)

	if not success then
		return false, false
	end

	local v21 = 2 * BallSim.STEP
	local v22 = result.pos
	local v23 = goal.bottom + goal.height

	for _ = 1, math.ceil(Summary.SHOT_LOOK / v21) do
		if BallSim.resting(result, flight) then
			return false, false
		end

		result = BallSim.step(flight, result, v21, params, v20, false, 0, nil)
		local pos = result.pos

		if (pos.X - lineX) * v18 >= 0 then
			local lerped = v22:Lerp(pos, (math.clamp((lineX - v22.X) / (pos.X - v22.X), 0, 1)))
			local v24 = math.abs(lerped.Z - goal.z)

			if goal.halfWidth + Summary.SHOT_WIDE < v24 or lerped.Y > v23 + Summary.SHOT_HIGH then
				return false, false
			end

			local radius = params.radius or 0.84
			return true, v24 <= goal.halfWidth - 0.3 and lerped.Y <= v23 - 0.6 + radius * 0.5
		end

		v22 = pos
	end

	return false, false
end

local function touched(instance, p: string)
	if not instance or Round.getState() ~= "Playing" then
		return
	end

	local team = teamOf(instance) -- inferred equivalent call

	if not team then
		return
	end

	local v18 = now() -- inferred equivalent call
	local v19 = v9

	if v19 and v19.model ~= instance then
		v9 = nil

		if v18 - v19.t <= Summary.PASS_FOR then
			if team == v19.team then
				add(v19.entry, "passes") -- inferred equivalent call
			else
				add(v19.entry, "turnovers") -- inferred equivalent call
			end
		end
	end

	local v20 = v10

	if v20 and v20.model ~= instance then
		v10 = nil

		if v20.team ~= team and v18 - v20.t <= Summary.TAKEN_FOR then
			if not isKeeper(instance) then -- inferred equivalent call
				add(entryOf(instance), "tackles") -- inferred equivalent call
			end

			add(entryOf(v20.model), "turnovers") -- inferred equivalent call
		end
	end

	v7 = team

	if p == "pickup" then
		v11 = instance
	end
end

local function watchBall()
	local dribble = Authority.dribble()
	local current = Authority.current()

	if current and current.seq ~= v8 then
		v8 = current.seq
		local model

		if v[current.kind] then
			model = modelById(current.by)
		end

		if model and Round.getState() == "Playing" then
			local team = teamOf(model) -- inferred equivalent call
			local entry = entryOf(model) -- inferred equivalent call

			if team and entry then
				local v18, on = judgeShot(current, team)

				if v18 then
					add(entry, "shots") -- inferred equivalent call

					if on then
						add(entry, "onTarget") -- inferred equivalent call
					end

					entry.lastShot = { t = current.t, on = on }
				else
					add(entry, "passTries") -- inferred equivalent call
					v9 = { entry = entry, team = team, model = model, t = current.t }
				end
			end
		end

		local model2 = v11

		if model2 and dribble ~= model2 and model ~= model2 then
			local team = teamOf(model2) -- inferred equivalent call

			if team then
				v10 = { model = model2, team = team, t = current.t }
			end
		end
	end

	if dribble ~= v11 then
		v11 = dribble
	end
end

local function sample(dt: number)
	if Round.getState() ~= "Playing" then
		return
	end

	if v7 then
		v6[v7] += dt
	end

	local now2 = os.clock()
	local v18 = v12 <= now2

	if v18 then
		v12 = now2 + Summary.SAMPLE_EVERY
	end

	local pitch = Round.pitch()

	for k, v19 in v4 do
		v19.seconds += dt

		if not (v18 and pitch and k.Parent) then
			continue
		end

		local root = k:FindFirstChild("Root")
		local goal = Round.goal(Round.sideOf(v19.team))

		if not (root and root:IsA("BasePart") and goal) then
			continue
		end

		local v20 = attackSign(v19.team) -- inferred equivalent call
		v19.depthSum += (root.Position.X - goal.lineX) * v20
		v19.sideSum += (root.Position.Z - pitch.centre.Z) * v20
		v19.samples += 1
	end
end

local function onGoal()
	local Screens = require((script.Parent:WaitForChild("Screens")))
	local v18 = Screens.goals and Screens.goals()
	local v19 = v18 and v18[#v18]

	if not v19 then
		return
	end

	local v20 = v19.scorer and v4[v19.scorer]

	if v20 then
		add(v20, "goals") -- inferred equivalent call
		local lastShot = v20.lastShot
		local v21

		if lastShot == nil then
			v21 = false
		else
			v21 = now() - lastShot.t < 6 -- inferred equivalent call
		end

		if not v21 then
			add(v20, "shots") -- inferred equivalent call
		end

		if not (v21 and lastShot.on) then
			add(v20, "onTarget") -- inferred equivalent call
		end

		v20.lastShot = nil
	end

	add(v19.assist and v4[v19.assist], "assists") -- inferred equivalent call
	add(v19.ownGoal and v4[v19.ownGoal], "ownGoals") -- inferred equivalent call
	v9 = nil
	v10 = nil
end

local v18 = nil
local function bustPose()
	if v18 then
		return v18
	end

	local result = {}
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")
	local chest = mannequin and mannequin:FindFirstChild("Chest")

	if mannequin and chest and chest:IsA("BasePart") then
		for childName in v3 do
			local part = mannequin:FindFirstChild(childName)

			if part and part:IsA("BasePart") then
				result[childName] = chest.CFrame:ToObjectSpace(part.CFrame)
			end
		end
	end

	v18 = result
	return result
end

local function wornOn(part, folder)
	for _, instance in part:GetJoints() do
		local part2 = nil
		local v19 = nil

		if instance:IsA("JointInstance") or instance:IsA("WeldConstraint") then
			part2 = instance.Part0
			v19 = instance.Part1
		elseif instance:IsA("Constraint") then
			local attachment0 = instance.Attachment0
			local attachment1 = instance.Attachment1
			part2 = attachment0 and attachment0.Parent
			v19 = attachment1 and attachment1.Parent
		end

		if part2 == part then
			part2 = v19
		end

		if part2 and part2:IsA("BasePart") and part2.Parent == folder and v3[part2.Name] then
			return part2
		end
	end

	local v19 = 1e999
	local v20 = nil

	for childName in v3 do
		local part2 = folder:FindFirstChild(childName)

		if not (part2 and part2:IsA("BasePart") and (part2.Position - part.Position).Magnitude < v19) then
			continue
		end

		v19 = (part2.Position - part.Position).Magnitude
		v20 = part2
	end

	return v20
end

local function snapshotBody(folder, name: string, heads)
	local head = folder and folder:FindFirstChild("Head")
	local chest = folder and folder:FindFirstChild("Chest")

	if not (folder and head and head:IsA("BasePart") and chest and chest:IsA("BasePart")) then
		return
	end

	local v19 = bustPose()
	local v20 = {}

	for childName in v3 do
		local part = folder:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local v21

		if v19[childName] then
			v21 = chest.CFrame * v19[childName]
		else
			v21 = part.CFrame
		end

		v20[part] = v21
	end

	local model = Instance.new("Model")

	model.Name = name
	local v21 = {}

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		local cframe

		if v20[part] and part.Parent == folder then
			cframe = v20[part]
		elseif part.Name:sub(1, 6) == "Locker" and not part.Name:find("Boot") then
			local v22 = wornOn(part, folder)

			if v22 and v20[v22] then
				cframe = v20[v22] * v22.CFrame:ToObjectSpace(part.CFrame)
			else
				continue
			end
		elseif BodyLook.isLook(part) and v20[part.Parent] then
			local parent2 = part.Parent
			cframe = v20[parent2] * BodyLook.offset(parent2, part)
		else
			continue
		end

		local success, result = pcall(function()
			return part:Clone()
		end)

		if not (success and result) then
			continue
		end

		for _, descendant in result:GetDescendants() do
			if descendant:IsA("SurfaceAppearance") or (descendant:IsA("Decal") or descendant:IsA("DataModelMesh")) then
				continue
			end

			if not (not descendant:IsA("Attachment") or descendant.Name ~= "FaceFrontAttachment") then
				continue
			end

			descendant:Destroy()
		end

		result.Anchored = true
		result.CanCollide = false
		result.CanQuery = false
		result.CanTouch = false
		result.CFrame = cframe
		local parent2

		if BodyLook.isLook(part) then
			parent2 = v21[part.Parent] or model
		else
			parent2 = model
		end

		result.Parent = parent2
		v21[part] = result

		if part == head then
			model.PrimaryPart = result
		end
	end

	if not model.PrimaryPart then
		model:Destroy()
		return
	end

	model.Parent = heads
	table.insert(v16, model)
end

local function dropHeads() -- 4 equivalent calls inferred from this helper
	for _, v19 in v16 do
		v19:Destroy()
	end

	table.clear(v16)
end

local function rating(p, flag: boolean, p2: number)
	local rating2 = Summary.RATING
	local v19 = math.min(Summary.GOAL_SCALE_MAX, (Summary.GOAL_PAR / math.max(p2, 0.01)) ^ Summary.GOAL_POWER)
	local v20 = rating2.start

	for k, v21 in rating2 do
		if k ~= "start" and k ~= "win" and type(p[k]) == "number" then
			v20 += p[k] * v21 * (not Summary.GOAL_STATS[k] and 1 or v19)
		end
	end

	if flag then
		v20 += rating2.win
	end

	local RATING_KNEE = Summary.RATING_KNEE

	if RATING_KNEE < v20 then
		v20 = RATING_KNEE + (v20 - RATING_KNEE) * Summary.RATING_TOP_SHARE
	end

	return math.floor(math.clamp(v20, 0, 10) * 10 + 0.5) / 10
end

local function finish(p)
	local matchSummary = ReplicatedStorage:FindFirstChild("MatchSummary")
	local heads = matchSummary and matchSummary:FindFirstChild("Heads")

	if heads then
		dropHeads() -- inferred equivalent call

		for k, v19 in v4 do
			if k.Parent then
				snapshotBody(k, tostring(v19.userId), heads)
			end
		end

		for k, childName in { Blue = "AI_Blue", Red = "AI_Red" } do
			local v19 = nil

			for _, v20 in Bodies.all() do
				if isKeeper(v20) and teamOf(v20) == k then -- inferred equivalent call
					v19 = v20
				end
			end

			if not v19 or heads:FindFirstChild(childName) then
				continue
			end

			snapshotBody(v19, childName, heads)
		end
	end

	local midpoint = ((p.Blue or 0) + (p.Red or 0)) / 2
	local v19 = nil
	local players = {}

	for _, v20 in v4 do
		local v21 = p[v20.team] or 0
		v20.rating = rating(v20, (p[v20.team == "Blue" and "Red" or "Blue"] or 0) < v21, midpoint)
		v20.minutes = math.floor((v20.seconds or 0) / Round.MINUTE)

		if not v19 or v20.rating > v19.rating or v20.rating == v19.rating and (v20.goals or 0) > (v19.goals or 0) then
			v19 = v20
		end

		local v22 = {}

		for _, v23 in v2 do
			v22[v23] = v20[v23] or 0
		end

		local userId = v20.userId
		local name = v20.name
		local display = v20.display
		local team = v20.team
		v22.userId = userId
		v22.name = name
		v22.display = display
		v22.team = team
		local rating2 = v20.rating
		local minutes = v20.minutes
		v22.rating = rating2
		v22.minutes = minutes
		v22.left = false
		v22.keeper = false

		if (v20.samples or 0) > 0 then
			v22.depth = math.floor(v20.depthSum / v20.samples * 10 + 0.5) / 10
			v22.side = math.floor(v20.sideSum / v20.samples * 10 + 0.5) / 10
		end

		table.insert(players, v22)
	end

	table.sort(players, function(a, b): boolean
		if a.rating == b.rating then
			return a.userId < b.userId
		end

		return a.rating > b.rating
	end)

	local teams = {}

	for _, v20 in { "Blue", "Red" } do
		local v21 = { shots = 0, onTarget = 0, passes = 0, passTries = 0 }
		local function sum(p2)
			if p2 then
				for k in v21 do
					v21[k] += p2[k] or 0
				end
			end
		end

		for _, v22 in v4 do
			if not (v22.team == v20 and v22) then
				continue
			end

			for k in v21 do
				v21[k] += v22[k] or 0
			end
		end

		local v22 = v5[v20]

		if v22 then
			for k in v21 do
				v21[k] += v22[k] or 0
			end
		end

		v21.possession = math.floor((v6[v20] or 0) * 10 + 0.5) / 10
		v21.aiKeeper = true
		teams[v20] = v21
	end

	v13 = {
		blue = p.Blue or 0,
		red = p.Red or 0,
		finished = true,
		best = not v19 and 0 or v19.userId,
		players = players,
		teams = teams
	}
end

function Summary.start(p)
	Summary.stop()
	table.clear(v4)
	v5 = {
		Blue = newEntry(0, "AI", "AI Keeper", "Blue"), -- inferred equivalent call
		Red = newEntry(0, "AI", "AI Keeper", "Red") -- inferred equivalent call
	}

	v6 = { Blue = 0, Red = 0 }
	v7 = nil
	v8 = -1
	v9 = nil
	v10 = nil
	v11 = nil
	v13 = nil
	v14 = nil
	v15 = false
	local character = LocalPlayer.Character
	local count = 0

	for _, v19 in { "Blue", "Red" } do
		for _, v20 in p[v19] do
			if v20 == character then
				v4[v20] = newEntry(LocalPlayer.UserId, LocalPlayer.Name, LocalPlayer.DisplayName, v19) -- inferred equivalent call
			else
				count += 1
				local v21 = v20:GetAttribute("DisplayName")

				if type(v21) ~= "string" then
					v21 = v20.Name
				end

				v4[v20] = newEntry(-count, v21, v21, v19) -- inferred equivalent call
			end
		end
	end

	local v19 = {
		onTouch = Authority.onTouch,
		scored = Round.scored,
		fullTime = Round.fullTime,
		kickedOff = Round.kickedOff
	}

	v17 = v19
	function Authority.onTouch(p2, p3: string)
		if v19.onTouch then
			v19.onTouch(p2, p3)
		end

		local success, result = pcall(touched, p2, p3)

		if not success then
			warn("[BotMatch] summary: " .. tostring(result))
		end
	end
	function Round.scored(p2: string)
		if v19.scored then
			v19.scored(p2)
		end

		local success, result = pcall(onGoal)

		if not success then
			warn("[BotMatch] summary: " .. tostring(result))
		end
	end
	function Round.kickedOff(p2: string)
		v7 = nil
		v11 = nil

		if v19.kickedOff then
			v19.kickedOff(p2)
		end
	end
	function Round.fullTime(p2)
		local success, result = pcall(finish, p2)

		if not success then
			warn("[BotMatch] summary: " .. tostring(result))
		end

		if v19.fullTime then
			v19.fullTime(p2)
		end
	end
	table.insert(connections, RunService.Heartbeat:Connect(function(dt: number)
		local success, result = pcall(function()
			watchBall()
			sample(dt)
		end)

		if not success then
			warn("[BotMatch] summary: " .. tostring(result))
		end
	end))

	if not onClientEventConnection then
		local success, result = pcall(function()
			return Net:RemoteEvent("BotMatch")
		end)

		if success and result then
			onClientEventConnection = result.OnClientEvent:Connect(function(p2, value)
				if p2 == "Paid" and type(value) == "number" and value > 0 and not v15 then
					v14 = value
					local coins = parent:FindFirstChild("Coins")
					local result2

					if coins and coins:IsA("ModuleScript") then
						local success2
						success2, result2 = pcall(require, coins)

						if not success2 then
							result2 = nil
						end
					end

					if result2 and result2.hold then
						pcall(result2.hold, "MatchSummary", 60)
					end
				end
			end)
		end
	end
end

function Summary.stop()
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
	local v19 = v17

	if v19 then
		v17 = nil
		Authority.onTouch = v19.onTouch
		Round.scored = v19.scored
		Round.fullTime = v19.fullTime
		Round.kickedOff = v19.kickedOff
	end
end

function Summary.discard()
	v13 = nil
	v14 = nil
	v15 = true
	dropHeads() -- inferred equivalent call
	local coins = parent:FindFirstChild("Coins")
	local result

	if coins and coins:IsA("ModuleScript") then
		local success
		success, result = pcall(require, coins)

		if not success then
			result = nil
		end
	end

	if result and result.release then
		pcall(result.release, "MatchSummary")
	end
end

function Summary.show()
	local v19 = v13
	v13 = nil

	if not v19 then
		return
	end

	local matchSummary = parent:FindFirstChild("MatchSummary")
	local result

	if matchSummary and matchSummary:IsA("ModuleScript") then
		local success
		success, result = pcall(require, matchSummary)

		if not success then
			result = nil
		end
	end

	if result and result.showLocal then
		local success, result2 = pcall(result.showLocal, v19, v14)
		v14 = nil

		if success then
			local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
			local matchSummary2 = gameUI and gameUI:FindFirstChild("MatchSummary")

			if matchSummary2 and matchSummary2:IsA("GuiObject") then
				local visibleChangedConnection = nil
				visibleChangedConnection = matchSummary2:GetPropertyChangedSignal("Visible"):Connect(function()
					if not matchSummary2.Visible then
						dropHeads() -- inferred equivalent call

						if visibleChangedConnection then
							visibleChangedConnection:Disconnect()
						end
					end
				end)
			end

			return
		end

		warn("[BotMatch] summary: " .. tostring(result2))
	end

	dropHeads() -- inferred equivalent call
end

return Summary