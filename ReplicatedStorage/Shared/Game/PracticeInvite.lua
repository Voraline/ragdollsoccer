local PracticeInvite = {
	REMOTE = "PracticeInvite",
	MAX_PLAYERS = 4,
	INVITE_GAP = 20,
	SHOW_FOR = 30,
	HOME_PLACE = 106931373443671
}

local testPlace = script.Parent and script.Parent:FindFirstChild("TestPlace")

if testPlace and testPlace:IsA("ModuleScript") then
	local module = require(testPlace)
	PracticeInvite.HOME_PLACE = module.place(PracticeInvite.HOME_PLACE)
end

PracticeInvite.LAUNCH_KEY = "p"

return PracticeInvite