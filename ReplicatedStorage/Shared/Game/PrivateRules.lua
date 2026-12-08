local PrivateRules = {
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	["STATE"] = nil,
	STATE = "PrivateRules",
	REMOTE = "Ask",
	CONFIG_KEY = "privateControls",
	MAX_COHOSTS = 3,
	ASK_GAP = 0.2,
	START_COUNT = 10,
	RESUME_COUNT = 3,
	PUBLIC_MINUTES = 15,
	PAY_SHARE = 0.5,
	PACK_MINUTES = 15,
	MAX_SIDE = 8,
	MAX_SIDE_BIG = 11,
	SPOTS = 4,
	SIDE_NAME_FOR = 1800,
	EXTRAS_KEY = "privateExtras",
	EXTRAS_ATTR = "Extras",
	EXTRAS = { "announce", "teams", "hideUi" },
	ANNOUNCE_CHANNEL = "PrivateAnnouncements",
	ANNOUNCE_MAX = 150,
	ANNOUNCE_GAP = 10,
	ANNOUNCE_SHOW = 6,
	ANNOUNCE_SHOW_MAX = 12,
	ANNOUNCE_PER_CHAR = 0.05,
	TEAM_CHECK_EVERY = 1800,
	TEAM_RETRY = 60,
	TEAM_NAME_GAP = 2,
	HOSTS_ATTR = "Hosts",
	STAGE_ATTR = "Stage",
	COUNT_ATTR = "CountEnd",
	MAX_SIDE_ATTR = "MaxSide",
	SPOTS_ATTR = "Spots",
	WATCHING_ATTR = "Watching",
	SIDE_ATTR = "Side%s",
	SIDE_NAME_ATTR = "Side%sName",
	SIDE_KIND_ATTR = "Side%sKind",
	SIDE_KIT_ATTR = "Side%sKit",
	SPECTATING_ATTR = "PrivateSpectating",
	STAGES = {
		Warmup = "Warmup",
		Locked = "Locked",
		Countdown = "Countdown",
		Live = "Live",
		Paused = "Paused",
		Resuming = "Resuming"
	},
	SETTINGS = {
		{
			key = "Minutes",
			kind = "list",
			default = 15,
			values = {
				10,
				15,
				20,
				25,
				30,
				35,
				40,
				45,
				50,
				55,
				60,
				65,
				70,
				75,
				80,
				85,
				90
			},
			live = false
		},
		{ key = "HalfTime", kind = "bool", default = true, live = false },
		{
			key = "TeamSize",
			kind = "list",
			default = 8,
			values = {
				1,
				2,
				3,
				4,
				5,
				6,
				7,
				8,
				9,
				10,
				11
			},
			live = true
		},
		{
			key = "BigField",
			kind = "list",
			default = "Normal",
			values = { "Normal", "Smaller" },
			live = false
		},
		{
			key = "DrawRule",
			kind = "list",
			default = "Shootout",
			values = { "Shootout", "Golden", "GoldenShootout", "Draw" },
			live = true
		},
		{ key = "AutoStart", kind = "bool", default = true, live = true },
		{ key = "ServerLock", kind = "bool", default = false, live = true },
		{
			key = "Fouls",
			kind = "list",
			default = "Cards",
			values = { "Cards", "FreeKicks", "Off" },
			live = true
		},
		{ key = "TackleTeammates", kind = "bool", default = true, live = true },
		{
			key = "RedCard",
			kind = "list",
			default = 45,
			values = { 15, 30, 45, 60, 120, 300, 0 },
			live = true
		},
		{ key = "Offside", kind = "bool", default = false, live = true },
		{ key = "VAR", kind = "bool", default = true, live = true },
		{ key = "ShotFlash", kind = "bool", default = true, live = true }
	},
	BY_KEY = {}
}

for _, v in PrivateRules.SETTINGS do
	PrivateRules.BY_KEY[v.key] = v
end

PrivateRules.GOLDEN_THEN_SHOOTOUT = 30
PrivateRules.GOLDEN_MAX = 90

function PrivateRules.valid(p, p2): boolean
	if p.kind == "bool" then
		return type(p2) == "boolean"
	end

	for _, value in p.values do
		if value == p2 then
			return true
		end
	end

	return false
end

function PrivateRules.get(instance, attributeName: string)
	local v = PrivateRules.BY_KEY[attributeName]
	local attribute

	if instance then
		attribute = instance:GetAttribute(attributeName)
	end

	if v and attribute ~= nil and PrivateRules.valid(v, attribute) then
		return attribute
	end

	return if v then v.default else nil
end

function PrivateRules.maxSide(instance)
	local attribute

	if instance then
		attribute = instance:GetAttribute(PrivateRules.MAX_SIDE_ATTR)
	end

	if type(attribute) == "number" and attribute >= 1 then
		return attribute
	end

	return PrivateRules.MAX_SIDE
end

function PrivateRules.values(p, p2: string)
	local v = PrivateRules.BY_KEY[p2]
	local v2 = not (v and v.values) and {} or v.values

	if p2 ~= "TeamSize" then
		return v2
	end

	local maxSide = PrivateRules.maxSide(p)
	local result = {}

	for _, v3 in v2 do
		if v3 <= maxSide then
			table.insert(result, v3)
		end
	end

	return result
end

function PrivateRules.allowed(p, p2: string, p3): boolean
	local v = PrivateRules.BY_KEY[p2]

	if v and PrivateRules.valid(v, p3) then
		return p2 ~= "TeamSize" or p3 <= PrivateRules.maxSide(p)
	end

	return false
end

function PrivateRules.cohosts(instance)
	local attribute

	if instance then
		attribute = instance:GetAttribute(PrivateRules.HOSTS_ATTR)
	end

	local result = {}

	if type(attribute) ~= "string" or attribute == "" then
		return result
	end

	for k in string.gmatch(attribute, "-?%d+") do
		local v = tonumber(k)

		if v and #result < PrivateRules.MAX_COHOSTS then
			table.insert(result, v)
		end
	end

	return result
end

function PrivateRules.hostsText(items)
	local v = {}

	for _, item in items do
		table.insert(v, string.format("%d", item))
	end

	return "[" .. table.concat(v, ",") .. "]"
end

function PrivateRules.extrasFrom(value)
	local v

	if value == true then
		v = true
	elseif type(value) == "table" then
		v = value.on == true
	else
		v = false
	end

	local v2 = type(value) ~= "string" and {} or string.split(value, ",")
	local result = {}

	for _, v3 in PrivateRules.EXTRAS do
		result[v3] = v or type(value) == "table" and value[v3] == true or table.find(v2, v3) ~= nil
	end

	return result
end

function PrivateRules.extrasText(p)
	local v = {}

	for _, v2 in PrivateRules.EXTRAS do
		if p[v2] then
			table.insert(v, v2)
		end
	end

	if #v > 0 then
		return (table.concat(v, ","))
	end

	return nil
end

function PrivateRules.extras(instance)
	local attribute

	if instance then
		attribute = instance:GetAttribute(PrivateRules.EXTRAS_ATTR)
	end

	local extrasFrom = PrivateRules.extrasFrom

	if type(attribute) ~= "string" then
		attribute = nil
	end

	return extrasFrom(attribute)
end

PrivateRules.NAMES = {
	Minutes = "Match length",
	HalfTime = "Half-time",
	TeamSize = "Team size",
	BigField = "Field size",
	DrawRule = "Draw at full time",
	AutoStart = "Auto start",
	ServerLock = "Lock server",
	Fouls = "Fouls",
	TackleTeammates = "Tackle teammates",
	RedCard = "Red card length",
	Offside = "Offside",
	VAR = "VAR reviews",
	ShotFlash = "Keeper shot flash"
}

PrivateRules.HINTS = {
	Minutes = "10 to 90 real minutes, the clock still shows 0' to 90'",
	HalfTime = "Off: one straight 90 minutes, no break at 45'",
	TeamSize = "Players a side. Fewer counts from the next match",
	BigField = "Smaller: shorter and narrower, the same goals",
	DrawRule = "Shootout, golden goal, golden goal then shootout, or draw stands",
	AutoStart = "Off: nothing kicks off until you press START MATCH",
	ServerLock = "On: only the owner and co-hosts can join.",
	Fouls = "Free kicks and cards, free kicks only, or off (play on)",
	TackleTeammates = "Off: a slide tackle never takes down a teammate.",
	RedCard = "15 sec to 5 min, or the rest of the match",
	Offside = "Line judges flag it, VAR checks the tight ones",
	VAR = "Replays check offsides and close goal-line calls",
	ShotFlash = "Keepers see a quick flash of a shot's path"
}

PrivateRules.HEADINGS = { Minutes = "MATCH", Fouls = "FOULS AND CARDS", ShotFlash = "KEEPERS" }

PrivateRules.ON = "ON"
PrivateRules.OFF = "OFF"
PrivateRules.MIN_FORMAT = "%d MIN"
PrivateRules.SIDE_FORMAT = "%d A SIDE"

PrivateRules.VALUE_WORDS = {
	DrawRule = {
		Shootout = "SHOOTOUT",
		Golden = "GOLDEN GOAL",
		GoldenShootout = "GOLDEN GOAL, THEN SHOOTOUT",
		Draw = "DRAW STANDS"
	},
	Fouls = { Cards = "FREE KICKS AND CARDS", FreeKicks = "FREE KICKS ONLY", Off = "OFF (PLAY ON)" },
	RedCard = {
		[15] = "15 SEC",
		[30] = "30 SEC",
		[45] = "45 SEC",
		[60] = "1 MIN",
		[120] = "2 MIN",
		[300] = "5 MIN",
		[0] = "REST OF THE MATCH"
	},
	BigField = { Normal = "NORMAL", Smaller = "SMALLER" }
}

function PrivateRules.words(p: string, p2)
	local v = PrivateRules.BY_KEY[p]

	if v and v.kind == "bool" then
		return if p2 then PrivateRules.ON else PrivateRules.OFF
	else
		if p == "Minutes" then
			return string.format(PrivateRules.MIN_FORMAT, tonumber(p2) or 0)
		elseif p == "TeamSize" then
			return string.format(PrivateRules.SIDE_FORMAT, tonumber(p2) or 0)
		end

		local v2 = PrivateRules.VALUE_WORDS[p]

		if v2 and v2[p2] then
			return v2[p2]
		end

		return (tostring(p2))
	end
end

PrivateRules.CHANGED = {
	AutoStart = {
		[true] = "The host turned auto start on.",
		[false] = "The host turned auto start off: the match starts when they press START."
	},
	ServerLock = {
		[true] = "The host locked the server: nobody new can join.",
		[false] = "The host unlocked the server."
	},
	HalfTime = {
		[true] = "The host turned half-time on.",
		[false] = "The host turned half-time off."
	},
	Offside = { [true] = "The host turned offside on.", [false] = "The host turned offside off." },
	TackleTeammates = {
		[true] = "The host turned teammate tackles on.",
		[false] = "The host turned teammate tackles off: slides no longer take down teammates."
	},
	VAR = {
		[true] = "The host turned VAR reviews on.",
		[false] = "The host turned VAR reviews off."
	},
	BigField = {
		Normal = "The field is back to its normal size.",
		Smaller = "The field is now smaller."
	},
	ShotFlash = {
		[true] = "The host turned the keeper shot flash on.",
		[false] = "The host turned the keeper shot flash off."
	},
	DrawRule = {
		Shootout = "A draw at full time now goes to a penalty shootout.",
		Golden = "A draw at full time now goes to golden goal: the next goal wins.",
		GoldenShootout = "A draw at full time now goes to golden goal, then a shootout.",
		Draw = "A draw at full time now stands."
	},
	Fouls = {
		Cards = "Fouls now give free kicks and cards.",
		FreeKicks = "Fouls now give free kicks only, no cards.",
		Off = "The host turned fouls off: play on."
	},
	RedCard = {
		[15] = "A red card now keeps a player off for 15 seconds.",
		[30] = "A red card now keeps a player off for 30 seconds.",
		[45] = "A red card now keeps a player off for 45 seconds.",
		[60] = "A red card now keeps a player off for 1 minute.",
		[120] = "A red card now keeps a player off for 2 minutes.",
		[300] = "A red card now keeps a player off for 5 minutes.",
		[0] = "A red card now keeps a player off for the rest of the match."
	},
	Minutes = "The host set the match length to %d minutes.",
	TeamSize = "The host set the team size to %d a side."
}

PrivateRules.LINES = {
	Paused = "The host paused the match.",
	Resuming = "Play resumes in %d",
	Countdown = "Kick-off in %d",
	Locked = "The host reset the match. Teams stay locked until the match starts.",
	Opened = "The teams are open: pick a team.",
	FieldNext = "The field changes size after this match.",
	FieldKept = "The field stays the size it is.",
	CohostOn = "%s is now a co-host.",
	CohostOff = "%s is no longer a co-host.",
	YouCohost = "You're a co-host now: press CONTROLS.",
	ScoreSet = "The host set the score: Blue %d, Red %d.",
	ClockSet = "The host set the clock to %d'.",
	EditedNoPay = "The scoreboard was changed by hand: this match won't pay coins.",
	EditNotNow = "Not now: the score and clock can only be set during play, a set piece or a pause.",
	SideBlue = "The host put %s on the Blue side.",
	SideRed = "The host put %s on the Red side.",
	SideBlueOff = "The host set the Blue side back to BLUE.",
	SideRedOff = "The host set the Red side back to RED.",
	SidesBetween = "Pick the clubs between matches.",
	SideNameNo = "That club's name can't be shown here right now.",
	SideTaken = "That club is already on the other side.",
	CustomBlue = "The Blue side is now %s.",
	CustomRed = "The Red side is now %s.",
	CustomBlueGone = "The Blue side's name can't be shown any more, so it's back to BLUE.",
	CustomRedGone = "The Red side's name can't be shown any more, so it's back to RED.",
	TeamsBetween = "Set the teams between matches.",
	TeamNameNo = "That name can't be used. Try another one.",
	TeamNameRule = "Use 3 to 20 letters, numbers, spaces, hyphens or apostrophes.",
	TeamNameSame = "The other side already has that name.",
	TeamNameRetry = "Roblox's text filter didn't answer. Try again in a moment.",
	ShirtClash = "That shirt is too close to the other side's.",
	NotHost = "Only the host and co-hosts can do that.",
	NotNow = "Not now: wait for play to restart, then pause.",
	MatchOn = "A match is already on.",
	NoMatch = "No match is on.",
	NoTeams = "Nobody is on a team yet, so the match didn't start.",
	CohostFull = "You can have up to 3 co-hosts.",
	OwnerOnly = "Only the owner can pick co-hosts.",
	NotThem = "You can't send away a host.",
	Gone = "That player has left the server.",
	Kicked = "%s was sent away.",
	Busy = "Wait a moment and try again.",
	TeamCut = "The team size is now %d a side, so you're back in the lobby.",
	SpotsFull = "All the spectator spots are taken.",
	LeaveTeam = "Leave your team first, then spectate."
}

PrivateRules.WATCH = {
	SPECTATE = "SPECTATE",
	SPOTS = "%d OF %d",
	SPECTATING = "SPECTATING",
	SPOTS_LINE = "%d OF %d SPOTS",
	BROADCAST = "BROADCAST CAM",
	BALL = "BALL CAM",
	FREE = "FREE CAM",
	SWITCH = "SWITCH CAM",
	BACK = "BACK TO LOBBY",
	MOVE = "MOVE",
	LOOK = "LOOK",
	UP_DOWN = "DOWN AND UP",
	FASTER = "FASTER",
	HIDE = "HIDE UI",
	SHOW = "SHOW UI"
}

PrivateRules.UI = {
	CONTROLS = "CONTROLS",
	RULES = "RULES",
	TITLE = "SERVER CONTROLS",
	RULES_TITLE = "MATCH RULES",
	SET_BY = "SET BY THE HOST",
	RULES_FOOT = "Only the host and co-hosts can change these.",
	YOU_OWN = "YOU OWN THIS SERVER",
	YOU_COHOST = "YOU'RE A CO-HOST",
	TAB_MATCH = "MATCH",
	TAB_RULES = "RULES",
	TAB_PLAYERS = "PLAYERS",
	LIVE = "LIVE MATCH",
	PAUSED = "PAUSED",
	WARMUP = "WARM-UP",
	LOCKED = "TEAMS LOCKED",
	COUNTDOWN = "KICK-OFF IN %d",
	RESUMING = "RESUMES IN %d",
	SCORE = "BLUE %d - %d RED",
	ON_TEAMS = "%d on teams",
	IN_LOBBY = "Everyone is in the lobby",
	PAUSE = "PAUSE",
	RESUME = "RESUME",
	START = "START MATCH",
	PAUSE_HINT = "Stops the clock and takes the ball out of play. Nobody freezes.",
	RESUME_HINT = "Counts down 3, 2, 1, then a dropped ball for the team that had it.",
	START_HINT = "KICK-OFF IN 10, then everyone on a team kicks off.",
	START_LOCKED_HINT = "Opens the teams, KICK-OFF IN 10, then the kick-off.",
	WAIT_HINT = "Wait for the countdown.",
	RESET = "RESET",
	RESET_HINT = "Everyone to the lobby, 0-0, teams locked",
	RULES_NOW = "RULES NOW",
	EDIT_RULES = "EDIT RULES",
	COHOSTS_LINE = "Every change shows to everyone in the server. Co-hosts: %d of 3.",
	RESET_TITLE = "RESET MATCH",
	RESET_1 = "Everyone goes back to the lobby.",
	RESET_2 = "The score goes to 0-0 and the clock to 0'.",
	RESET_3 = "Teams stay locked until you press START MATCH.",
	RESET_4 = "This match pays no coins.",
	YES_RESET = "YES, RESET",
	NO = "NO",
	TEAM = "TEAM",
	PLAYER = "PLAYER",
	COHOST = "CO-HOST",
	KICK = "KICK OUT",
	SURE = "SURE?",
	BLUE = "BLUE",
	RED = "RED",
	LOBBY = "LOBBY",
	OWNER = "HOST",
	IN_GOAL = "IN GOAL",
	SENT_OFF = "SENT OFF",
	MAKE_COHOST = "MAKE CO-HOST",
	REMOVE_COHOST = "REMOVE CO-HOST",
	KICK_FOOT = "A kicked player goes back to the main game and can't come back to this server.",
	CHANGES_NEXT = "Changes from the next match",
	SCOREBOARD = "SCOREBOARD",
	CLOCK = "CLOCK",
	SIDES = "SIDES",
	NO_CLUB = "NO CLUB",
	CLUB_SIDES = "Club sides",
	SIDES_VS = "%s v %s",
	TAB_TEAMS = "TEAMS",
	TEAMS_ROW = "Teams",
	BLUE_SIDE = "BLUE SIDE",
	RED_SIDE = "RED SIDE",
	CLUB = "CLUB",
	CUSTOM = "CUSTOM",
	OWN_BLUE = "Plays as BLUE in its own kit.",
	OWN_RED = "Plays as RED in its own kit.",
	CLUB_LINE = "A club a player here is in, with its kit and crest.",
	TEAM_NAME = "TEAM NAME",
	NAME_HINT = "Type a team name",
	SAVE = "SAVE",
	CHECKING = "Checking the name with Roblox's filter...",
	SHIRT = "SHIRT",
	SHORTS = "SHORTS",
	TEAMS_FOOT = "Team names pass Roblox's text filter before anyone sees them.",
	EDIT_TEAMS = "EDIT TEAMS",
	ANNOUNCE = "ANNOUNCE",
	ANNOUNCE_HINT = "Type a message for everyone in the server",
	SEND = "SEND",
	WAIT_SEND = "WAIT %d",
	NO_HASH = "Announcements can't use the # character.",
	CHAT_OFF = "Your Roblox chat settings don't allow announcements.",
	ANNOUNCE_FAIL = "Roblox's chat didn't send that announcement.",
	ANNOUNCEMENT = "ANNOUNCEMENT"
}

PrivateRules.REST_OF_MATCH = "REST OF MATCH"
PrivateRules.REST_FROM = 86400

return PrivateRules