local TutorialTimer = {
	["KEY"] = nil,
	["KEY"] = nil,
	["KEY"] = nil,
	["KEY"] = nil,
	KEY = "tutorialTimer",
	ATTR_ON = "TutorialTimerOn",
	ATTR_SHARE = "TutorialTimerShare",
	TEST_ATTR = "TutorialTimerTest",
	REMOTE = "TutorialTimer",
	EVENT = { WAIT = "TutorialWait", NOT_SHOWN = "TutorialNotShown" },
	STEPS = {
		{ key = "Boot", name = "01 Game scripts started on the device", from = "client" },
		{ key = "GameLoaded", name = "02 Roblox loading screen done", from = "client" },
		{ key = "Modules", name = "03 Game code loaded on the device", from = "client" },
		{ key = "Data", name = "04 Player data loaded on the server", from = "server" },
		{ key = "Spawned", name = "05 Body made on the server", from = "server" },
		{ key = "Needed", name = "06 Device told the tutorial is needed", from = "client" },
		{ key = "Body", name = "07 Body ready in the lobby", from = "client" },
		{ key = "Confirmed", name = "08 Server put them in the tutorial", from = "client" },
		{ key = "World", name = "09 Tutorial pitch built", from = "client" },
		{ key = "Shown", name = "10 Tutorial on screen", from = "client" }
	},
	FLAGS = { LobbyFirst = "Flag: lobby shown while their data loaded" },
	STATS = {
		frozen = "Stat: device frozen (s in frames over 0.1 s)",
		longest = "Stat: longest device freeze (s)"
	},
	LEFT = {
		{ key = "Boot", name = "Left: before the device reported in" },
		{ key = "GameLoaded", name = "Left: on the Roblox loading screen" },
		{ key = "Modules", name = "Left: while the game code loaded" },
		{ key = "Data", name = "Left: waiting for their player data" },
		{ key = "Needed", name = "Left: waiting for the tutorial check" },
		{ key = "Body", name = "Left: waiting for the body in the lobby" },
		{ key = "Confirmed", name = "Left: while the tutorial started", optional = true },
		{ key = "World", name = "Left: while the tutorial pitch was built" },
		{ key = "Shown", name = "Left: during the fade in" }
	},
	GIVE_UP = {
		Body = "Not started: body not ready in 15 s",
		Lobby = "Not started: not in the lobby",
		Controller = "Not started: body had no controller",
		Error = "Not started: tutorial error"
	},
	DATA = { LOADED = "Data loaded", NOT_LOADED = "Data not loaded yet" },
	CLIENT_KEYS = {}
}

for _, v in TutorialTimer.STEPS do
	if v.from == "client" then
		TutorialTimer.CLIENT_KEYS[v.key] = true
	end
end

for k in TutorialTimer.FLAGS do
	TutorialTimer.CLIENT_KEYS[k] = true
end

TutorialTimer.CLIENT_KEYS.GiveUp = true

local v = {
	1,
	2,
	3,
	5,
	8,
	12,
	20,
	30,
	60
}
local function two(p: number) -- 2 equivalent calls inferred from this helper
	if p < 10 then
		return "0" .. p
	end

	return (tostring(p))
end

function TutorialTimer.bucket(p: number)
	local v2 = 0

	for _, v3 in v do
		if p < v3 then
			return `{two(v2)}-{two(v3)} s` -- inferred equivalent call
		end

		v2 = v3
	end

	return "60 s or more"
end

function TutorialTimer.leftWhy(p)
	local left = TutorialTimer.LEFT

	for k, v2 in left do
		if p[v2.key] ~= nil then
			continue
		end

		local v3 = false

		if v2.optional then
			for i = k + 1, #left do
				if p[left[i].key] ~= nil then
					v3 = true
					break
				end
			end
		end

		if not v3 then
			return v2.name
		end
	end

	return left[#left].name
end

function TutorialTimer.sampled(p: number, value): boolean
	if type(value) ~= "number" or value ~= value or value <= 0 then
		return false
	end

	return value >= 1 or (math.abs(p) % 100003 * 7919 + 4111) % 100003 / 100003 < value
end

function TutorialTimer.safe(value: string)
	return (string.sub(string.gsub(value, "[,\"'\r\n]", ""), 1, 50))
end

return TutorialTimer