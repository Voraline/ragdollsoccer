local Onboarding = {}
Onboarding.ON = true
Onboarding.TEST = "BotMatchSplit3"
Onboarding.VARIANTS = { "C2B", "Q", "QG", "QGN", "S" }

Onboarding.SHARES = {
	C2B = 1,
	Q = 0,
	QG = 0,
	QGN = 0,
	S = 0
}
Onboarding.ATTRIBUTE = "OnboardingVariant"
Onboarding.REMOTE_PLAY = "OnboardingPlay"
Onboarding.STUDIO_ATTRIBUTE = "OnboardingVariant"
Onboarding.STUDIO_ALIAS = {
	C = "C2B",
	Control = "C2B",
	Quick = "Q",
	Guided = "QG",
	NoChip = "QGN",
	Start = "S"
}
Onboarding.STUDIO_SKIP_INTO_BOTS = "OnboardingSkipIntoBotMatch"
Onboarding.LABEL = {
	C2B = "Control: C2B (test 5)",
	Q = "Q: Quick bot match then straight in",
	QG = "QG: Quick bot match, goals and pack chip",
	QGN = "QGN: Quick bot match, goals, no pack chip",
	S = "S: Bot match starts on the ball facing goal"
}

Onboarding.FUNNEL = {
	C2B = "First match C2B: Bot match fixes then a team",
	Q = "First match C3A: Short bot match then a team",
	QG = "First match C3B: Short bot match then kick-off",
	QGN = "First match C2A: Bot match then a team",
	S = "First match C2A: Bot match then a team"
}

Onboarding.QUICK = {
	replays = false,
	goalPause = 3.5,
	hold = 1,
	overrun = 0,
	finishInGoal = true
}

Onboarding.BOT_MATCH = {
	C2B = {
		start = 86.5,
		after = "Team",
		pack = true,
		onClock = { urgency = 60, letIn = 35 },
		skipped = "Team",
		returned = "Team"
	},
	Q = {
		start = 86.5,
		after = "Team",
		pack = true,
		onClock = { urgency = 60, letIn = 35 },
		skipped = "Team",
		returned = "Team"
	},
	QG = {
		start = 88,
		after = "Team",
		pack = false,
		onClock = { urgency = 40, letIn = 25 },
		skipped = "Team",
		returned = "Team",
		quick = Onboarding.QUICK,
		straightOn = 3,
		guide = true,
		promise = true
	},
	QGN = {
		start = 88,
		after = "Team",
		pack = false,
		onClock = { urgency = 40, letIn = 25 },
		skipped = "Team",
		returned = "Team",
		quick = Onboarding.QUICK,
		straightOn = 3,
		guide = true
	},
	S = {
		start = 86.5,
		after = "Team",
		pack = true,
		onClock = { urgency = 60, letIn = 35 },
		skipped = "Team",
		returned = "Team",
		opening = true
	}
}

Onboarding.START = {
	VARIANT = "S",
	KEY = "botMatchStart",
	ATTR_ON = "BotMatchStartOn",
	ATTR_SHARE = "BotMatchStartShare",
	ATTR_CALM = "BotMatchStartCalm",
	SHARE = 0.5,
	STUDIO_ATTRIBUTE = "BotMatchStartTest"
}

function Onboarding.sharesNow()
	local clone = table.clone(Onboarding.SHARES)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local attribute = ReplicatedStorage:GetAttribute(Onboarding.START.ATTR_SHARE)

	if type(attribute) == "number" and attribute == attribute and attribute > 0 then
		local v = math.min(attribute, clone.C2B or 0)
		clone.C2B = (clone.C2B or 0) - v
		clone[Onboarding.START.VARIANT] = (clone[Onboarding.START.VARIANT] or 0) + v
	end

	return clone
end

Onboarding.GUIDE = {
	REMOTE = "OnboardingGuide",
	DELAY = 4.5,
	MAX = 240,
	COINS = 10,
	GOALS = {
		{ key = "Touch", name = "First touch", text = "Get on the ball" },
		{ key = "Pass", name = "Completed a pass", text = "Pass to a teammate" },
		{
			key = "WinOrShoot",
			name = "Won the ball or took a shot",
			text = "Win the ball or take a shot"
		}
	},
	COUNTS = { passes = "Pass", tackles = "WinOrShoot", shots = "WinOrShoot" }
}

Onboarding.PROMISE = "FREE PACK AT FULL TIME"

function Onboarding.goal(p: string)
	for k, v in Onboarding.GUIDE.GOALS do
		if v.key == p then
			return v, k
		end
	end

	return nil, nil
end

Onboarding.PAST = {
	BotMatchSplit2 = {
		C2A = "C2A: Bot match then a team",
		C2B = "C2B: Bot match fixes then a team",
		C3A = "C3A: Short bot match then a team",
		C3B = "C3B: Short bot match then first kick-off"
	},
	LobbyMatchBots1 = { A = "A: Lobby walk", B = "B: Straight in", C = "C: Bot match" },
	BotMatchSplit1 = {
		A = "A: Lobby walk (test 2)",
		C1 = "C1: Bot match then lobby",
		C2 = "C2: Bot match then a team",
		C3 = "C3: Short bot match then a team"
	}
}

function Onboarding.labelOf(value, value2)
	if type(value) ~= "string" or type(value2) ~= "string" then
		return nil
	end

	local v

	if value == Onboarding.TEST then
		v = Onboarding.LABEL
	else
		v = Onboarding.PAST[value]
	end

	if v then
		return v[value2]
	end

	return nil
end

Onboarding.STEPS = {
	{ key = "Over", name = "Tutorial over (finished or skipped)" },
	{ key = "Team", name = "On a team in a match" },
	{ key = "Touch", name = "First time on the ball" },
	{ key = "Played1", name = "Played 1 minute of a match" },
	{ key = "Played5", name = "Played 5 minutes of a match" },
	{ key = "FullTime", name = "Stayed to full time" },
	{ key = "Again", name = "On a team again after the first match" }
}

Onboarding.PLAYED = {
	{ key = "Played1", minutes = 1 },
	{ key = "Played5", minutes = 5 }
}

Onboarding.EVENTS = {
	Assigned = "OnboardingAssigned",
	ToTeam = "OnboardingSecondsToTeam",
	ToBall = "OnboardingSecondsToBall",
	FirstMatch = "OnboardingFirstMatch",
	Minutes = "OnboardingMinutesPlayed",
	Left = "OnboardingLeft",
	Returned = "OnboardingReturned",
	NoTeam = "OnboardingNoTeam",
	Session = "OnboardingSession",
	ServerVisit = "OnboardingServerVisit",
	BotStart = "OnboardingBotStart",
	BotMatch = "OnboardingBotMatch",
	BotTouches = "OnboardingBotTouches",
	BotResult = "OnboardingBotResult",
	BotFallback = "OnboardingBotFallback",
	Goal = "OnboardingGoal"
}

Onboarding.BOT_PHASE = {
	Hold = "Kick-off hold",
	Playing = "Playing",
	Goal = "Goal pause",
	Replay = "Goal replay",
	Over = "Full time",
	Off = "Not playing"
}

function Onboarding.botMoment(value, p: number, p2: number)
	local v

	if type(value) == "string" then
		v = Onboarding.BOT_PHASE[value]
	end

	local v2 = p2 < p and "Blue ahead" or p < p2 and "Red ahead" or "Level"
	return (v or Onboarding.BOT_PHASE.Off) .. " - " .. v2
end

Onboarding.SCREEN = {
	Dark = "Dark screen",
	PackScene = "Pack opening",
	Summary = "Match summary",
	Pack = "Match Pack card",
	TeamSelect = "Team picker",
	PlayMenu = "Play menu",
	ServerBrowser = "Server list",
	Shop = "Shop",
	Locker = "Locker room",
	Settings = "Settings",
	Clubs = "Clubs",
	Clips = "Clips",
	Nothing = "Lobby - nothing open"
}

Onboarding.SCREEN_ORDER = {
	"Dark",
	"PackScene",
	"Summary",
	"Pack",
	"TeamSelect",
	"PlayMenu",
	"ServerBrowser",
	"Shop",
	"Locker",
	"Settings",
	"Clubs",
	"Clips"
}

function Onboarding.landed(p: number?): string
	if not p then
		return "Between matches"
	end

	if p <= 0 then
		return "In added time"
	end

	if p < 120 then
		return "Under 2 min left"
	end

	if p < 300 then
		return "2 to 5 min left"
	end

	if p < 600 then
		return "5 to 10 min left"
	end

	return if p < 1200 then "10 to 20 min left" else "Over 20 min left"
end

Onboarding.BOT_END = {
	FullTime = "Played to full time",
	ReturnLobby = "Went back to the lobby",
	Body = "Their body went (a respawn)",
	Error = "Something went wrong",
	Left = "Left the game during it"
}

Onboarding.BOT_PART = {
	Scored = "Scored",
	Assisted = "Assisted - no goal",
	Neither = "No goal or assist"
}

Onboarding.BOT_WIN_COINS = 100
Onboarding.BOT_MIN_SECONDS = 30

Onboarding.VISIT = {
	First = "First visit",
	Later = "Later visit",
	Teleported = "Teleported in from another server"
}

Onboarding.SERVER = {
	Main = "Main game",
	FromPro = "Main game from 8v8 Pro",
	Pro = "8v8 Pro",
	ProTest = "8v8 Pro test server",
	Club = "Club match",
	Practice = "Practice"
}

Onboarding.PRO_PLAYED = { Yes = "Played 8v8 Pro before", No = "Never played 8v8 Pro" }

Onboarding.HOW = { Finished = "Finished the tutorial", Skipped = "Skipped the tutorial" }

Onboarding.MATCH_END = {
	FullTime = "Stayed to full time",
	Lobby = "Went back to the lobby before full time",
	Quit = "Left the game before full time"
}

Onboarding.WHERE = {
	NeverOnTeam = "In the lobby - never on a team",
	InMatch = "In a match",
	AfterFullTime = "In the lobby after full time",
	AfterLeaving = "In the lobby after leaving a match",
	InBotMatch = "In the bot match"
}

Onboarding.RETURN_DAYS = {
	{ from = 1, name = "Day 1" },
	{ from = 2, name = "Day 2" },
	{ from = 3, name = "Day 3" },
	{ from = 4, name = "Day 4-6" },
	{ from = 7, name = "Day 7" },
	{ from = 8, name = "Day 8-13" },
	{ from = 14, name = "Day 14-30" }
}

Onboarding.RETURN_MAX = 30
Onboarding.DAY_ZERO = "Day 0"

function Onboarding.bucket(p: number)
	if p < 0 or Onboarding.RETURN_MAX < p then
		return nil
	end

	if p < 1 then
		return Onboarding.DAY_ZERO
	end

	local name = nil

	for _, v in Onboarding.RETURN_DAYS do
		if v.from <= p then
			name = v.name
		end
	end

	return name
end

Onboarding.ARRIVED = {
	Blue = "You're on the Blue team! Win the ball and score.",
	Red = "You're on the Red team! Win the ball and score."
}

Onboarding.BOT_ARRIVED = "You're in a match on the Blue team! Score a goal."
Onboarding.BOT_SCORE = "SCORE HERE"

function Onboarding.number(p: string)
	for k, v in Onboarding.STEPS do
		if v.key == p then
			return k
		end
	end

	return nil
end

return Onboarding