local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local InstantReplay = require((Game:WaitForChild("InstantReplay")))
local MatchLink = require((Game:WaitForChild("MatchLink")))

local LocalPlayer = Players.LocalPlayer

local ReplayWaitAlert = {
	TEXT = "Goal replay in progress, please wait.",
	SHOW_FOR = 4,
	SETTLE = 1,
	MIN_LEFT = 1.5,
	WAIT_OTHER = 5
}

local function v(): boolean
	return false
end

local function v2(): boolean
	return false
end

local v3 = nil

local function now() -- 1 equivalent call inferred from this helper
	return workspace:GetServerTimeNow()
end

local function sibling(items)
	local moduleScript = script.Parent

	for _, childName in items do
		moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
	end

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function onPitch(): boolean
	local character = LocalPlayer.Character

	if not character or not character.Parent or character:GetAttribute("Team") == nil then
		return false
	end

	if
		LocalPlayer:GetAttribute("InTutorial") == true
		or LocalPlayer:GetAttribute("InBotMatch") == true
		or MatchLink.isLocal()
	then
		return false
	end

	return not v()
end

local function otherUp(): boolean
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local alert = gameUI and gameUI:FindFirstChild("Alert")

	if alert and alert:IsA("GuiObject") and alert.Visible then
		local label = alert:FindFirstChild("Label", true)
		return not (label and label:IsA("TextLabel")) or label.Text ~= ReplayWaitAlert.TEXT
	end

	return false
end

function ReplayWaitAlert.OnStart()
	local v4 = sibling({ "Lobby" })

	if v4 and type(v4.isIn) == "function" then
		v = v4.isIn
	end

	local v5 = sibling({ "InstantReplay" })

	if v5 and type(v5.playing) == "function" then
		v2 = v5.playing
	end

	v3 = sibling({ "UI", "Alert" })

	if v3 and type(v3.show) == "function" then
		task.spawn(function()
			local child = ReplicatedStorage:WaitForChild(InstantReplay.REMOTE, 60)

			if not child then
				return
			end

			local replayIdSet = {}
			local v6 = nil
			local v7 = nil
			local v8 = nil

			local function look()
				local now2 = os.clock()

				if onPitch() then
					v7 = v7 or now2

					local replayId = child:GetAttribute("ReplayId")
					local replayStart = child:GetAttribute("ReplayStart")
					local replayEnd = child:GetAttribute("ReplayEnd")

					if type(replayId) ~= "number" or type(replayStart) ~= "number" or type(replayEnd) ~= "number" then
						return
					end

					if v2() then
						replayIdSet[replayId] = true
					end

					local v9 = now() -- inferred equivalent call

					if
						v6 == replayId
						or replayIdSet[replayId]
						or v9 < replayStart
						or replayEnd - v9 < ReplayWaitAlert.MIN_LEFT
					then
						v8 = nil
						return
					end

					if now2 - v7 < ReplayWaitAlert.SETTLE then
						return
					end

					if otherUp() then
						v8 = v8 or now2

						if now2 - v8 < ReplayWaitAlert.WAIT_OTHER then
							return
						end
					end

					v6 = replayId
					v8 = nil
					local v10 = math.min(ReplayWaitAlert.SHOW_FOR, replayEnd - v9 + InstantReplay.KICKOFF_GAP)

					if RunService:IsStudio() then
						print(string.format(
							"[ReplayWaitAlert] replay %d on, %.1f s left: line up %.1f s",
							replayId,
							replayEnd - v9,
							v10
						))
					end

					v3.show(ReplayWaitAlert.TEXT, v10)
				else
					v7 = nil
					v6 = nil
					v8 = nil
				end
			end

			while true do
				task.wait(0.2)
				local success, result = pcall(look)

				if success then
					continue
				end

				warn("[ReplayWaitAlert] " .. tostring(result))
				task.wait(5)
			end
		end)
	else
		warn("[ReplayWaitAlert] no Client.Game.UI.Alert")
	end
end

return ReplayWaitAlert