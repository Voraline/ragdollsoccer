local RunService = game:GetService("RunService")

local FullTime = {
	["REMOTE"] = nil,
	["REMOTE"] = nil,
	["REMOTE"] = nil,
	["REMOTE"] = nil,
	REMOTE = "FullTime",
	OFF_ATTR = "FullTimeOff",
	SCREEN = "FullTimeLoading",
	LEAD = 0.35,
	WHISTLE = "rbxassetid://9117259669",
	WHISTLE_FROM = 0.05,
	WHISTLE_END = 1.8,
	CUT_FADE = 0.05,
	BLASTS = {
		{ at = 0, hold = 0.32 },
		{ at = 0.62, hold = 0.32 },
		{ at = 1.24 }
	},
	PAUSE = 0.25,
	FADE_IN = 0.6,
	FADE_OUT = 0.7,
	SEND_MAX = 3
}

function FullTime.whistleLength()
	local v = FullTime.BLASTS[#FullTime.BLASTS]
	local hold = v.hold
	local at = v.at
	local v2

	if hold then
		v2 = hold + FullTime.CUT_FADE
	else
		v2 = FullTime.WHISTLE_END - FullTime.WHISTLE_FROM
	end

	return at + v2
end

function FullTime.coverTime()
	return FullTime.LEAD + FullTime.whistleLength() + FullTime.PAUSE + FullTime.FADE_IN
end

function FullTime.gestureHold()
	return FullTime.LEAD + FullTime.whistleLength() + 0.15
end

function FullTime.on(): boolean
	if RunService:IsServer() and not workspace:FindFirstChild("Lobby") then
		return false
	end

	return workspace:GetAttribute(FullTime.OFF_ATTR) ~= true
		and workspace:GetAttribute("ClubMatch") ~= true
		and workspace:GetAttribute("PracticeServer") ~= true
end

return FullTime