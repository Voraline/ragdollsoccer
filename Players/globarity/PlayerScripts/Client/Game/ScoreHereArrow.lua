local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local KeeperRules = require((Game:WaitForChild("KeeperRules")))
local MatchLink = require((Game:WaitForChild("MatchLink")))
local parent = script.Parent

local ScoreHereArrow = {
	SHOW_FOR = 10,
	GIVE_UP = 45,
	KEEPERS = false,
	TEXT = "SCORE HERE",
	RETRIES = 2
}

local isStudio = RunService:IsStudio()

local function optional(instance, childName: string)
	local moduleScript = instance and instance:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)

	if success then
		return result
	end

	warn("[ScoreHereArrow] " .. childName .. ": " .. tostring(result))
	return nil
end

local function say(p: string) -- 7 equivalent calls inferred from this helper
	if isStudio then
		print("[ScoreHereArrow] " .. p)
	end
end

local v = nil
local v2 = nil
local v3 = nil

local function otherServer(): nil | boolean -- 1 equivalent call inferred from this helper
	if v == nil then
		return nil
	end

	if v or v2 and v2.isPractice() or v3 and v3.isMatch() then
		return true
	end

	return false
end

local function where()
	local character = LocalPlayer.Character
	local v4 = otherServer() -- inferred equivalent call

	if character == nil or v4 == nil then
		return "unknown", nil, nil
	end

	if
		v4
		or LocalPlayer:GetAttribute("InTutorial") == true
		or LocalPlayer:GetAttribute("InBotMatch") == true
		or MatchLink.isLocal()
	then
		return "away", nil, nil
	end

	local team = character:GetAttribute("Team")

	if team == "Blue" or team == "Red" then
		return "team", team, character
	end

	return "away", nil, nil
end

local function attackedGoal(team: string)
	local ownSide = KeeperRules.ownSide(team)
	local area = KeeperRules.area(team)

	if not (ownSide and area) then
		return nil
	end

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if
			part:IsA("BasePart")
			and part:IsDescendantOf(workspace)
			and (part.Position.X - area.centre.X) * -ownSide > 0
		then
			return part
		end
	end

	return nil
end

local v4 = nil

local function replaying() -- 1 equivalent call inferred from this helper
	local v5 = v4

	if not v5 or type(v5.playing) ~= "function" then
		return false
	end

	local success, result = pcall(v5.playing)
	return success and result == true
end

local v5 = nil
local v6 = ScoreHereArrow.TEXT
local v7 = nil
local v8 = nil
local flag = false

local function arrowModule() -- 6 equivalent calls inferred from this helper
	if v5 == nil then
		v5 = optional(parent:FindFirstChild("Tutorial"), "Arrow") or false
	end

	return v5 or nil
end

local function ours(): boolean -- 4 equivalent calls inferred from this helper
	if v8 == nil then
		return false
	end

	local v9 = arrowModule() -- inferred equivalent call
	return not v9 or type(v9.token) ~= "function" or v9.token() == v8
end

local function from()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if characterRoot and characterRoot:IsA("BasePart") then
		return characterRoot.Position
	end

	return nil
end

local function put(p, p2)
	local v9 = arrowModule() -- inferred equivalent call

	if not v9 or flag then
		return
	end

	local v10, v11

	if p == v7 then
		if p ~= nil and not ours() then -- inferred equivalent call
			if p == nil then
				if v8 == nil then
					v10 = false
				else
					v11 = arrowModule() -- inferred equivalent call

					v10 = not v11 or type(v11.token) ~= "function" or v11.token() == v8
				end

				if v10 then
					pcall(v9.hide)

					if isStudio then
						print("[ScoreHereArrow] down")
					end
				end

				v7 = nil
				v8 = nil
			else
				if p == v7 and p2 then
					if p2.retries >= ScoreHereArrow.RETRIES then
						return
					end

					p2.retries += 1
				end

				flag = true
				v7 = p
				v8 = nil
				task.spawn(function()
					local success, result = pcall(v9.show, p, from, v6)
					flag = false

					if not success then
						warn("[ScoreHereArrow] the arrow: " .. tostring(result))
						return
					end

					if result == false then
						return
					end

					v8 = type(v9.token) ~= "function" and 0 or v9.token()
					say(string.format("%s over the goal at %s X", v6, p.Position.X > 0 and "+" or "-")) -- inferred equivalent call
				end)
			end
		end
	elseif p == nil then
		if v8 == nil then
			v10 = false
		else
			v11 = arrowModule() -- inferred equivalent call

			v10 = not v11 or type(v11.token) ~= "function" or v11.token() == v8
		end

		if v10 then
			pcall(v9.hide)

			if isStudio then
				print("[ScoreHereArrow] down")
			end
		end

		v7 = nil
		v8 = nil
	else
		if p == v7 and p2 then
			if p2.retries >= ScoreHereArrow.RETRIES then
				return
			end

			p2.retries += 1
		end

		flag = true
		v7 = p
		v8 = nil
		task.spawn(function()
			local success, result = pcall(v9.show, p, from, v6)
			flag = false

			if not success then
				warn("[ScoreHereArrow] the arrow: " .. tostring(result))
				return
			end

			if result == false then
				return
			end

			v8 = type(v9.token) ~= "function" and 0 or v9.token()
			say(string.format("%s over the goal at %s X", v6, p.Position.X > 0 and "+" or "-")) -- inferred equivalent call
		end)
	end
end

local v9 = "away"
local v10 = nil
local v11 = nil

local function step(p: number)
	local v12, team, v13 = where()

	if v12 == "unknown" then
		local v14 = arrowModule() -- inferred equivalent call

		if v14 then
			if flag or v7 == nil then
				return
			end

			if ours() then -- inferred equivalent call
				pcall(v14.hide)
				say("down") -- inferred equivalent call
			end

			v7 = nil
			v8 = nil
		end
	else
		if v12 == "team" then
			if v9 ~= "team" or team ~= v10 then
				v11 = { team = team, at = os.clock(), left = ScoreHereArrow.SHOW_FOR, retries = 0 }
				say("joined " .. tostring(team)) -- inferred equivalent call
			end
		elseif v11 then
			v11 = nil
			say("off the team") -- inferred equivalent call
		end

		v9 = v12
		v10 = team
		local v14 = v11

		if v14 then
			local v15

			if v13 == nil then
				v15 = false
			else
				v15 = v13:GetAttribute("Role") == "Goalkeeper"
			end

			if v14.left <= 0 or os.clock() - v14.at > ScoreHereArrow.GIVE_UP or v15 and not ScoreHereArrow.KEEPERS then
				say(v15 and "in goal: none" or "done") -- inferred equivalent call
				v11 = nil
				v14 = nil
			end
		end

		if v14 then
			local v15 = replaying() -- inferred equivalent call
			local v16

			if not v15 then
				v16 = attackedGoal(v14.team)
			end

			put(v16, v14)

			if v16 and v16 == v7 and ours() then -- inferred equivalent call
				v14.left -= p
			end
		else
			local v15 = arrowModule() -- inferred equivalent call

			if v15 then
				if flag or v7 == nil then
					return
				end

				if ours() then -- inferred equivalent call
					pcall(v15.hide)
					say("down") -- inferred equivalent call
				end

				v7 = nil
				v8 = nil
			end
		end
	end
end

function ScoreHereArrow.OnStart()
	local v12 = optional(Game, "Onboarding")

	if v12 and type(v12.BOT_SCORE) == "string" then
		v6 = v12.BOT_SCORE
	end

	v4 = optional(parent, "InstantReplay")
	v2 = optional(Game, "Practice")
	v3 = optional(Game, "Clubs")

	task.spawn(function()
		local v13 = optional(Game, "ProMode")
		local v14

		if v13 and type(v13.isPro) == "function" then
			local success, result = pcall(v13.isPro)
			v14 = success and result == true
		else
			v14 = false
		end

		v = v14
	end)
	local v13 = false
	RunService.Heartbeat:Connect(function(dt: number)
		local success, result = pcall(step, dt)

		if not (success or v13) then
			v13 = true
			warn("[ScoreHereArrow] " .. tostring(result))
		end
	end)
end

return ScoreHereArrow