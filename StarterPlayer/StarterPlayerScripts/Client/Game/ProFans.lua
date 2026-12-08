local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local config = {
	IdleRate = 3.5,
	IdleRateTense = 7,
	GoalRate = 8,
	GoalTime = 11,
	ShootoutTime = 5,
	Stagger = 0.45,
	TensionNear = 30,
	TensionFar = 150,
	TensionRise = 1.5,
	TensionFall = 0.4,
	GoalConfirm = 1.8
}
local ProFans = {}
ProFans.Config = config
local v = nil
local v2 = nil
local v3 = nil

local v4 = {}
local v5 = {}
local v6 = { Red = {}, Blue = {} }
local v7 = {}

local total = 0
local total2 = 0
local v8 = nil
local lastTime = -1e999
local v9 = nil
local v10 = 1

local function phase() -- 5 equivalent calls inferred from this helper
	local phase2 = v3:GetAttribute("Phase")
	return if type(phase2) == "string" then phase2 else "Off"
end

local function inPlay(): boolean -- 1 equivalent call inferred from this helper
	local v11 = phase() -- inferred equivalent call
	return v11 == "Play" or v11 == "Restart"
end

local function scorers(p: number): string -- 1 equivalent call inferred from this helper
	return if ProMode.ownSide("Blue") == p then "Red" else "Blue"
end

local function nearestGoal(): number
	local v11 = v2 and v2.get()
	local v12 = v and v.getPosition()

	if v11 and v12 then
		if math.abs(v12.X - v11.goals[1].lineX) <= math.abs(v12.X - v11.goals[-1].lineX) then
			return 1
		end

		return -1
	end

	return 1
end

local function rise(team: string, p: number)
	local now = os.clock()

	for _, v11 in v4 do
		local v12 = math.random() * config.Stagger

		if v11.team == team and v11.from <= now and now < v11.till then
			v11.till = math.max(v11.till, now + p + v12)
		else
			v11.team = team
			v11.from = now + v12
			v11.till = now + p + v12
		end
	end
end

local function goal(p: number) -- 3 equivalent calls inferred from this helper
	lastTime = os.clock()
	v10 = p
	rise(scorers(p), config.GoalTime) -- inferred equivalent call
end

local function sit()
	local now = os.clock()

	for _, v11 in v4 do
		if v11.team and now < v11.till then
			v11.till = now + math.random() * config.Stagger
		end
	end
end

local function watchBall()
	local v11 = v2.get()
	local position = v.getPosition()
	local v12 = v8
	v8 = position

	if not (v11 and position) then
		return 0
	end

	local maxValue = 0

	for k, goal2 in v11.goals do
		local magnitude = Vector2.new(goal2.lineX - position.X, goal2.z - position.Z).Magnitude
		maxValue = math.max(maxValue, (config.TensionFar - magnitude) / (config.TensionFar - config.TensionNear))

		if not (v12 and (position - v12).Magnitude < 60) then
			continue
		end

		local v13 = (position.X - goal2.lineX) * k
		local v14 = (v12.X - goal2.lineX) * k

		if not (v13 > 0 and v14 <= 0 and math.abs(position.Z - goal2.z) < goal2.halfWidth and position.Y < goal2.bottom + goal2.height) then
			continue
		end

		if not (inPlay() and os.clock() - lastTime > 6) then -- inferred equivalent call
			continue
		end

		v9 = { at = os.clock() }
		goal(k) -- inferred equivalent call
	end

	if phase() == "Play" then -- inferred equivalent call
		return (math.clamp(maxValue, 0, 1))
	end

	return 0
end

local function step(p: number)
	local now = os.clock()
	local v11 = not (v and v2) and 0 or watchBall()
	total2 += math.clamp(v11 - total2, -config.TensionFall * p, config.TensionRise * p)
	total += p * (config.IdleRate + (config.IdleRateTense - config.IdleRate) * total2)

	local v12 = v9

	if v12 and now - v12.at > config.GoalConfirm then
		v9 = nil

		if phase() ~= "Review" then -- inferred equivalent call
			sit()
		end
	end

	if module and module.on() then
		return
	end

	local v13 = #v5

	for _, v14 in v4 do
		local v15

		if v14.team and v14.from <= now and now < v14.till then
			local v16 = v6[v14.team]
			v15 = v16[math.floor((now - v14.from) * config.GoalRate) % #v16 + 1]
		else
			v15 = v5[(math.floor(total) + v14.shift) % v13 + 1]
		end

		if v15 == v14.shown then
			continue
		end

		v14.shown = v15
		v14.part.TextureID = v15
	end
end

local function onEvent(value: string, p)
	local v11 = type(p) ~= "table" and {} or p

	if value == "Whistle" and v11.kind == "goal" then
		if v9 then
			v9 = nil
		elseif os.clock() - lastTime > 4 then
			goal(nearestGoal()) -- inferred equivalent call
		end
	elseif value == "ShootoutKick" then
		local team = v11.team

		if v11.scored and (team == "Red" or team == "Blue") then
			lastTime = os.clock()
			rise(team, config.ShootoutTime)
		end
	elseif value == "VarVerdict" and v11.verdict == "GOAL" then
		goal(v10) -- inferred equivalent call
	end
end

local function sheetIds(proFans, p: string, p2: number)
	local result = {}

	for i = 0, p2 - 1 do
		local attribute = proFans:GetAttribute("Image_" .. p .. "_" .. i)

		if type(attribute) == "number" then
			table.insert(result, "rbxassetid://" .. attribute)
		end
	end

	return result
end

local v11 = nil
local v12 = false

local function sourceFor(proStadium)
	local extentsSize = proStadium:GetExtentsSize()

	for _, childName in { "ProFans", "ProFansBig" } do
		local model = ReplicatedStorage:FindFirstChild(childName)
		local stadiumSize = model and model:GetAttribute("StadiumSize")

		if
			model
			and model:IsA("Model")
			and (typeof(stadiumSize) ~= "Vector3" or math.abs(extentsSize.X - stadiumSize.X) <= 5 and math.abs(extentsSize.Z - stadiumSize.Z) <= 5)
		then
			return model
		end
	end

	return nil
end

local function stage(instance)
	local proFans = instance:Clone()
	proFans.Name = "ProFans"
	proFans.Archivable = false

	for i, part in proFans:GetChildren() do
		if not part:IsA("MeshPart") then
			continue
		end

		local shift = i * 3 % #v5
		part.TextureID = v5[shift + 1]
		table.insert(v4, {
			part = part,
			shift = shift,
			shown = part.TextureID,
			team = nil,
			from = 0,
			till = 0
		})
	end

	proFans.Parent = workspace
	v11 = proFans
end

function ProFans.restage()
	if not v12 then
		return
	end

	if v11 then
		v11:Destroy()
		v11 = nil
	end

	table.clear(v4)
	local proStadium = workspace:FindFirstChild("ProStadium")
	local v13

	if proStadium and proStadium:IsA("Model") then
		v13 = sourceFor(proStadium)
	end

	if v13 then
		stage(v13)
	end
end

function ProFans.OnStart()
	task.spawn(function()
		if not ProMode.isPro() then
			return
		end

		local proFans = ReplicatedStorage:WaitForChild("ProFans", 60)
		local folder = ReplicatedStorage:WaitForChild(ProMode.STATE, 60)
		local remoteEvent = ReplicatedStorage:WaitForChild(ProMode.REMOTE, 60)

		if not (proFans and proFans:IsA("Model")) then
			warn("[ProFans] no ReplicatedStorage.ProFans: the Pro stadium's seats stay empty")
			return
		end

		if not (folder and folder:IsA("Folder") and remoteEvent and remoteEvent:IsA("RemoteEvent")) then
			warn("[ProFans] no " .. ProMode.STATE .. " or " .. ProMode.REMOTE .. ": the server's Pro rules aren't on")
			return
		end

		local proStadium = workspace:WaitForChild("ProStadium", 60)

		if not (proStadium and proStadium:IsA("Model")) then
			warn("[ProFans] no Workspace.ProStadium: the crowd stays away")
			return
		end

		local v13 = sourceFor(proStadium)

		if not v13 then
			warn("[ProFans] Workspace.ProStadium isn't the stadium the crowd was laid out for: the crowd stays away")
		end

		v3 = folder
		local Pitch = require((Game.ProMode:WaitForChild("Pitch")))
		v2 = Pitch
		local ballView = script.Parent:FindFirstChild("BallView")

		if ballView and ballView:IsA("ModuleScript") then
			local module2 = require(ballView)
			v = module2
		end

		v5 = sheetIds(proFans, "idle", proFans:GetAttribute("IdleFrames") or 8)
		v6.Red = sheetIds(proFans, "red", proFans:GetAttribute("GoalFrames") or 6)
		v6.Blue = sheetIds(proFans, "blue", proFans:GetAttribute("GoalFrames") or 6)

		if #v5 == 0 or #v6.Red == 0 or #v6.Blue == 0 then
			warn("[ProFans] ReplicatedStorage.ProFans has no sheets")
			return
		end

		for _, v14 in { v5, v6.Red, v6.Blue } do
			for _, texture in v14 do
				local decal = Instance.new("Decal")
				decal.Texture = texture
				table.insert(v7, decal)
			end
		end

		pcall(function()
			ContentProvider:PreloadAsync(v7)
		end)

		v12 = true

		if v13 then
			stage(v13)
		end

		v3:GetAttributeChangedSignal("Phase"):Connect(function()
			if phase() == "Review" then -- inferred equivalent call
				if os.clock() - lastTime > 15 then
					v10 = nearestGoal()
				end

				sit()
			end
		end)
		v3:GetAttributeChangedSignal("BannerAt"):Connect(function()
			if v3:GetAttribute("Banner") == "NO GOAL" and phase() ~= "Review" then -- inferred equivalent call
				v9 = nil
				sit()
			end
		end)
		remoteEvent.OnClientEvent:Connect(function(value, p)
			if type(value) == "string" then
				onEvent(value, p)
			end
		end)
		RunService.Heartbeat:Connect(step)

		if RunService:IsStudio() then
			workspace:GetAttributeChangedSignal("FansTest"):Connect(function()
				local fansTest = workspace:GetAttribute("FansTest")

				if fansTest == "Red" or fansTest == "Blue" then
					rise(fansTest, config.GoalTime)
				end
			end)
		end
	end)
end

return ProFans