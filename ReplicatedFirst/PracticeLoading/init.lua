local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local Screen = require((script:WaitForChild("Screen")))

local arrivingTeleportGui = TeleportService:GetArrivingTeleportGui()

if not arrivingTeleportGui or not arrivingTeleportGui:IsA("ScreenGui") or arrivingTeleportGui.Name ~= Screen.NAME then
	return
end

local v = ({ Pro = "[Pro]", Club = "[Clubs]", Lobby = "[Lobby]" })[arrivingTeleportGui:GetAttribute("For")]
	or "[Practice]"
local v2 = arrivingTeleportGui:GetAttribute("For") == "Lobby"
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
arrivingTeleportGui.Parent = PlayerGui
local success, result = pcall(Screen.adopt, arrivingTeleportGui)

if not success then
	warn(v .. " loading screen: " .. tostring(result))
end

ReplicatedFirst:RemoveDefaultLoadingScreen()

local function proServer() -- 1 equivalent call inferred from this helper
	return workspace:GetAttribute("ProServer") == true
		or RunService:IsStudio() and workspace:GetAttribute("ProMode") == true
end

local v3 = 1e999
local function ready(): boolean
	local character = LocalPlayer.Character
	local gameUI = PlayerGui:FindFirstChild("GameUI")

	if not (character and character:FindFirstChild("Root") and gameUI) then
		return false
	end

	if character:GetAttribute("Team") ~= nil or v2 then
		return true
	end

	if workspace:GetAttribute("ClubMatch") == true then
		return os.clock() - v3 > 8
	end

	if not proServer() then -- inferred equivalent call
		return false
	end

	local teamSelect = gameUI:FindFirstChild("TeamSelect")

	if teamSelect and teamSelect:IsA("GuiObject") and teamSelect.Visible then
		return true
	end

	return LocalPlayer:GetAttribute("InTutorial") == true
end

local success2, result2 = pcall(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local lastTime = os.clock()
	v3 = lastTime

	while os.clock() - lastTime < 20 do
		if ready() then
			return
		end

		if
			os.clock() - lastTime > 6
			and workspace:GetAttribute("PracticeServer") ~= true
			and workspace:GetAttribute("ProServer") ~= true
			and (not RunService:IsStudio() or workspace:GetAttribute("ProMode") ~= true)
			and workspace:GetAttribute("ClubMatch") ~= true
			and not (v2 and workspace:FindFirstChild("Lobby"))
		then
			warn(v .. " arrived with the loading screen, but this server isn't a practice, Pro or club match server, nor has a lobby")
			return
		end

		task.wait(0.1)
	end

	warn(v .. " loading screen: gave up waiting for your body and the game's UI")
end)

if not success2 then
	warn(v .. " loading screen: " .. tostring(result2))
end

task.wait(0.6)
local success3, result3 = pcall(Screen.open, arrivingTeleportGui)

if not success3 then
	warn(v .. " loading screen: " .. tostring(result3))
	arrivingTeleportGui:Destroy()
end