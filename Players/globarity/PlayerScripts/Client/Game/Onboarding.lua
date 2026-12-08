local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Onboarding = require((Shared:WaitForChild("Game"):WaitForChild("Onboarding")))

local LocalPlayer = Players.LocalPlayer

local Onboarding2 = {}

local v = nil

function Onboarding2.straightIn(): boolean
	return Onboarding.ON == true and LocalPlayer:GetAttribute(Onboarding.ATTRIBUTE) == "B"
end

function Onboarding2.botSpec()
	local attribute = LocalPlayer:GetAttribute(Onboarding.ATTRIBUTE)

	if Onboarding.ON ~= true or type(attribute) ~= "string" or type(Onboarding.BOT_MATCH) ~= "table" then
		return nil
	end

	local v2 = Onboarding.BOT_MATCH[attribute]

	if
		type(v2) ~= "table"
		or not v2.skipped
		or not RunService:IsStudio()
		or workspace:GetAttribute(Onboarding.STUDIO_SKIP_INTO_BOTS) ~= true
	then
		return v2
	end

	local clone = table.clone(v2)
	clone.skipped = nil
	return clone
end

function Onboarding2.botMatch(): boolean
	return Onboarding2.botSpec() ~= nil
end

function Onboarding2.playNow()
	local result = v

	if not result then
		local success
		success, result = pcall(function()
			return Net:RemoteEvent(Onboarding.REMOTE_PLAY)
		end)

		if success and result then
			v = result
		else
			return nil
		end
	end

	local v2 = false
	local v3 = nil
	local v4 = nil
	local onClientEventConnection = result.OnClientEvent:Connect(function(value, value2)
		v2 = true

		if type(value) ~= "string" then
			value = nil
		end

		v3 = value

		if type(value2) ~= "string" then
			value2 = nil
		end

		v4 = value2
	end)
	result:FireServer()
	local v5 = os.clock() + 4

	while not v2 and os.clock() < v5 do
		task.wait()
	end

	onClientEventConnection:Disconnect()

	if not v3 then
		warn("[Onboarding] not put on a team: " .. (v4 or "no answer"))
		return nil
	end

	local v6 = os.clock() + 6

	while os.clock() < v6 do
		local character = LocalPlayer.Character

		if
			character
			and character.Parent
			and character:GetAttribute("Team") == v3
			and character:FindFirstChild("Root")
		then
			return v3
		end

		task.wait()
	end

	return nil
end

local function screenNow()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local function up(p: string)
		if p == "Dark" then
			local tutorialFade = playerGui and playerGui:FindFirstChild("TutorialFade")
			local dark = tutorialFade and tutorialFade:FindFirstChild("Dark")
			return dark ~= nil and dark:IsA("GuiObject") and dark.BackgroundTransparency < 0.5
		elseif p == "PackScene" then
			local packOpening = script.Parent:FindFirstChild("PackOpening")
			local success, result = pcall(function()
				if packOpening and packOpening:IsA("ModuleScript") then
					local module = require(packOpening)
					return (module.isOpen())
				end

				return false
			end)

			return success and result == true
		else
			local v2 = p == "Summary" and "MatchSummary" or p == "Pack" and "MatchPack" or p

			local guiObject = gameUI and gameUI:FindFirstChild(v2)
			return guiObject ~= nil and guiObject:IsA("GuiObject") and guiObject.Visible
		end
	end

	for _, v2 in Onboarding.SCREEN_ORDER do
		if up(v2) then
			return v2
		end
	end

	return "Nothing"
end

local function watchScreen()
	local v2 = nil
	local result = nil

	while true do
		task.wait(0.5)
		local character = LocalPlayer.Character
		local v3

		if
			LocalPlayer:GetAttribute(Onboarding.ATTRIBUTE) == nil
			or LocalPlayer:GetAttribute("InTutorial") == true
			or LocalPlayer:GetAttribute("InBotMatch") == true
		then
			v3 = false
		else
			v3 = not character or character:GetAttribute("Team") == nil
		end

		if not v3 then
			continue
		end

		local success, result2 = pcall(screenNow)

		if not (success and result2 ~= v2) then
			continue
		end

		if not result then
			local success2
			success2, result = pcall(function()
				return Net:RemoteEvent("BotMatch")
			end)

			if not success2 then
				result = nil
			end
		end

		if not result then
			continue
		end

		result:FireServer("Screen", result2)
		v2 = result2
	end
end

function Onboarding2.OnStart()
	task.spawn(watchScreen)
end

function Onboarding2.arrived(p: string)
	local v2 = Onboarding.ARRIVED[p]
	local ui = script.Parent:FindFirstChild("UI")
	local alert = ui and ui:FindFirstChild("Alert")

	if not (v2 and alert and alert:IsA("ModuleScript")) then
		return
	end

	local success, result = pcall(function()
		local module = require(alert)
		module.show(v2, 4)
	end)

	if not success then
		warn("[Onboarding] " .. tostring(result))
	end
end

return Onboarding2