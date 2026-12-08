local RunService = game:GetService("RunService")

local Clubs = {}
Clubs.MAX_MEMBERS = 10
Clubs.SLOT_PACK = 5
Clubs.SLOT_PACKS = 4

function Clubs.maxFor(value)
	local v = (type(value) ~= "number" or value ~= value) and 0 or math.clamp(math.floor(value), 0, Clubs.SLOT_PACKS)
	return Clubs.MAX_MEMBERS + v * Clubs.SLOT_PACK
end

Clubs.SQUAD = 4

Clubs.NAME_MIN = 3
Clubs.NAME_MAX = 20

Clubs.CENSORED = "Name censored, please try another"

Clubs.ASK = "ClubsAsk"
Clubs.STATE = "ClubsState"
Clubs.INVITE = "ClubsInvite"
Clubs.NOTICE = "ClubsNotice"

Clubs.CLUB_ID = "ClubId"
Clubs.CLUB_NAME = "ClubName"

Clubs.MATCH = "ClubMatch"
Clubs.MATCH_STATE = "ClubMatchState"

Clubs.MATCH_RETURN = "ClubMatchReturnAt"
Clubs.MATCH_EXPECTED = "ClubMatchExpected"
Clubs.MATCH_HERE = "ClubMatchHere"
Clubs.MATCH_READY = "ClubMatchReady"
Clubs.MATCH_GO = "ClubMatchGo"
Clubs.MATCH_FORFEIT = "ClubMatchForfeit"

Clubs.COUNTDOWN = 5

Clubs.MATCH_INTRO = "ClubMatchIntro"
Clubs.INTRO_TEAM = 4.5
Clubs.INTRO_DEPTH = 24
Clubs.INTRO_GAP = 7

function Clubs.sideAttr(p: string, p2: string)
	return "Club" .. p .. p2
end

Clubs.TEST_MATCH = "ClubMatchTest"
Clubs.TEST_SQUAD = "ClubSquadSize"
Clubs.TEST_RIVAL = "ClubQueueRival"
Clubs.TEST_DATA = "ClubTestData"

Clubs.COLORS = {
	{ name = "Red", color = Color3.fromRGB(212, 46, 52) },
	{ name = "Maroon", color = Color3.fromRGB(122, 26, 44) },
	{ name = "Orange", color = Color3.fromRGB(238, 112, 30) },
	{ name = "Pink", color = Color3.fromRGB(236, 92, 160) },
	{ name = "Purple", color = Color3.fromRGB(118, 60, 196) },
	{ name = "Navy", color = Color3.fromRGB(28, 38, 96) },
	{ name = "Blue", color = Color3.fromRGB(52, 84, 218) },
	{ name = "Sky", color = Color3.fromRGB(84, 176, 240) },
	{ name = "Teal", color = Color3.fromRGB(20, 158, 150) },
	{ name = "Green", color = Color3.fromRGB(30, 140, 64) },
	{ name = "Lime", color = Color3.fromRGB(150, 212, 44) },
	{ name = "White", color = Color3.fromRGB(238, 238, 236) },
	{ name = "Yellow", color = Color3.fromRGB(252, 222, 20) },
	{ name = "Gold", color = Color3.fromRGB(196, 150, 26) },
	{ name = "Brown", color = Color3.fromRGB(124, 80, 36) },
	{ name = "Rose", color = Color3.fromRGB(250, 178, 206) },
	{ name = "Magenta", color = Color3.fromRGB(212, 20, 212) },
	{ name = "Lilac", color = Color3.fromRGB(176, 146, 250) },
	{ name = "Forest", color = Color3.fromRGB(16, 76, 40) },
	{ name = "Mint", color = Color3.fromRGB(160, 242, 176) },
	{ name = "Aqua", color = Color3.fromRGB(24, 224, 236) },
	{ name = "Sand", color = Color3.fromRGB(214, 192, 138) },
	{ name = "Grey", color = Color3.fromRGB(146, 148, 152) },
	{ name = "Black", color = Color3.fromRGB(22, 22, 24) }
}

Clubs.BASE_COLORS = 12

Clubs.COLORS_ATTR = "ClubColors"

function Clubs.pickable()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local attribute = ReplicatedStorage:GetAttribute(Clubs.COLORS_ATTR)

	if type(attribute) == "number" and attribute == attribute then
		return (math.clamp(math.floor(attribute), Clubs.BASE_COLORS, #Clubs.COLORS))
	end

	return Clubs.BASE_COLORS
end

function Clubs.validColor(value): boolean
	return type(value) == "number" and Clubs.COLORS[value] ~= nil
end

function Clubs.canPick(p)
	return Clubs.validColor(p) and p <= Clubs.pickable()
end

function Clubs.color(value: number?)
	return (Clubs.COLORS[value or 1] or Clubs.COLORS[1]).color
end

local function distance(color: Color3, color2: Color3)
	local v = color.R * 255
	local v2 = color.G * 255
	local v3 = color.B * 255
	local v4 = color2.R * 255
	local v5 = color2.G * 255
	local v6 = color2.B * 255
	local midpoint = (v + v4) / 2
	local v7 = v - v4
	local v8 = v2 - v5
	local v9 = v3 - v6
	return (math.sqrt((2 + midpoint / 256) * v7 * v7 + 4 * v8 * v8 + (2 + (255 - midpoint) / 256) * v9 * v9))
end

function Clubs.closest(p: number, p2: number)
	local color = Clubs.color(p)
	local v = 1e999

	for i = 1, Clubs.pickable() do
		local v2 = Clubs.COLORS[i]

		if i == p2 then
			continue
		end

		local v3 = distance(color, v2.color)

		if not (v3 < v) then
			continue
		end

		p = i
		v = v3
	end

	return p
end

function Clubs.isLight(color: Color3): boolean
	return 0.299 * color.R + 0.587 * color.G + 0.114 * color.B > 0.62
end

function Clubs.cleanName(value)
	if type(value) ~= "string" then
		return nil, "Type a name for your club."
	end

	local v = value:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")

	if #v == 0 then
		return nil, "Type a name for your club."
	end

	if #v > Clubs.NAME_MAX then
		return nil, string.format("Club names are at most %d characters.", Clubs.NAME_MAX)
	end

	if v:find("[^%w %-']") then
		return nil, "Use letters, numbers, spaces, hyphens or apostrophes."
	end

	local _, v2 = v:gsub("%w", "")

	if v2 < Clubs.NAME_MIN then
		return nil, string.format("Club names need at least %d letters or numbers.", Clubs.NAME_MIN)
	end

	return v, nil
end

function Clubs.key(value: string)
	return (value:lower():gsub("[^%w]", ""))
end

function Clubs.squadSize()
	if RunService:IsStudio() then
		local attribute = workspace:GetAttribute(Clubs.TEST_SQUAD)

		if type(attribute) == "number" and attribute >= 1 and attribute <= Clubs.SQUAD then
			return (math.floor(attribute))
		end
	end

	return Clubs.SQUAD
end

function Clubs.squadReady(p: number, flag: boolean, p2: number?): boolean
	local v = p2 or Clubs.squadSize()

	if flag then
		return v <= p
	end

	return v > 1 and v - 1 <= p
end

function Clubs.testData()
	return RunService:IsStudio() and workspace:GetAttribute(Clubs.TEST_DATA) == true
end

function Clubs.isMatch(): boolean
	return workspace:GetAttribute(Clubs.MATCH) == true
end

function Clubs.headshot(p: number)
	return string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", p)
end

return Clubs