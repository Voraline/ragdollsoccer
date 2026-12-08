return {
	Name = "practice",
	Aliases = { "practise" },
	Description = "Sends you to a practice server of your own (as the Play menu's Practice tile does).",
	Group = "Game",
	Args = {},
	ClientRun = function(p): string
		local Players = game:GetService("Players")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local RunService = game:GetService("RunService")
		local localPlayer = Players.LocalPlayer

		if localPlayer:GetAttribute("CanUseCmdr") ~= true and localPlayer:GetAttribute("CmdrTester") ~= true then
			return "This console is restricted to developers."
		end

		local Shared = ReplicatedStorage:FindFirstChild("Shared")
		local Game = Shared and Shared:FindFirstChild("Game")
		local practice = Game and Game:FindFirstChild("Practice")
		local playerScripts = localPlayer:FindFirstChild("PlayerScripts")
		local playerScriptsClient = playerScripts and playerScripts:FindFirstChild("Client")
		local Game2 = playerScriptsClient and playerScriptsClient:FindFirstChild("Game")
		local practice2 = Game2 and Game2:FindFirstChild("Practice")

		if not (practice and practice:IsA("ModuleScript") and practice2 and practice2:IsA("ModuleScript")) then
			return "Practice isn't in this game."
		end

		local module = require(practice)

		if module.isPractice() then
			return "You're already in a practice server."
		end

		pcall(function()
			p.Cmdr:Hide()
		end)
		local module2 = require(practice2)
		module2.enter()

		if RunService:IsStudio() then
			return "Studio can't teleport, so the screen opens again. To try practice here, set the Workspace attribute PracticeTest = true and press Play."
		end

		return "Opening a practice server for you..."
	end
}