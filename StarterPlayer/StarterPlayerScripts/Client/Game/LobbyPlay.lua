local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))

local LocalPlayer = Players.LocalPlayer

local v = {
	"TeamSelect",
	"Settings",
	"Shop",
	"EmoteWheel",
	"MatchSummary",
	"Locker",
	"PlayMenu",
	"Clubs",
	"Clips",
	"MatchPack",
	"EventSignup",
	"Ranked"
}

local v2 = nil
local function benched(): boolean
	if v2 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v2 = result
	end

	local benched2

	if v2 then
		benched2 = v2.benched
	end

	return benched2 ~= nil and benched2() == true
end

local function inLobby()
	local character = LocalPlayer.Character
	local v3

	if character == nil then
		return false
	end

	v3 = character:GetAttribute("Team") == nil or benched()

	if v3 then
		if LocalPlayer:GetAttribute("InTutorial") == true or workspace:GetAttribute("ClubMatch") == true then
			return false
		end

		return LocalPlayer:GetAttribute("QuietLobby") ~= true
	end

	return v3
end

return {
	OnStart = function()
		local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
		local play = gameUI:WaitForChild("Play", 30)
		local button = play and play:FindFirstChild("Button")

		if not (button and button:IsA("GuiButton")) then
			warn("[LobbyPlay] no GameUI.Play.Button: the PLAY button can't show")
			return
		end

		button.Visible = false
		Button.bind(button, {
			onActivated = function()
				local playMenu = script.Parent:FindFirstChild("PlayMenu")
				local success, result = pcall(require, playMenu)

				if success and type(result) == "table" and type(result.open) == "function" then
					result.open()
				end
			end
		})

		RunService.Heartbeat:Connect(function()
			local visible = inLobby()

			if visible then
				for _, childName in v do
					local guiObject = gameUI:FindFirstChild(childName)

					if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
						visible = false
						break
					end
				end
			end

			if button.Visible ~= visible then
				button.Visible = visible
			end
		end)
	end
}