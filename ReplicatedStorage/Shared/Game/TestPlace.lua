local RunService = game:GetService("RunService")

local v = {}

v.UNIVERSES = {
	[10776073480] = { main = 70593266696746, pro = 72650430465932, private = 117282521899372 }
}
v.LIVE_MAIN = 106931373443671
v.LIVE_PRO = 76989843787467
v.LIVE_PRIVATE = 134415766792804
local univers = v.UNIVERSES[game.GameId]
v.ON = univers ~= nil

v.STUDIO = RunService:IsStudio()

v.CONFIGS_ON = v.ON or v.STUDIO

v.LIVE_ATTR = "LiveConfigs"

v.CONFIGS = {
	clubKits = true,
	clubBank = true,
	clubOwnerHandover = true,
	clubKitDrop = function()
		return {
			id = "panels",
			starts = 0,
			ends = (os.time() // 604800 + 1) * 604800
		}
	end,
	clubRegion = { mode = "on" },
	serverBrowser = { mode = "new" },
	weekendLeague = { mode = "off" },
	quickPlayLength = { mode = "all", cell = "L15" },
	privatePlace = true,
	clubDivisions = { mode = "on" },
	clubSeasons = { mode = "on" },
	privateControls = { on = true },
	exploitAdmins = { on = true },
	exploitKick = { mode = "on" },
	modWarn = { on = true },
	modBan = { on = true },
	modUnban = { on = true },
	clubForfeitRating = { on = true },
	teamBalance = { on = true, log = true },
	shopFeatured = { on = true, swap = true },
	lobbyMenuUpdate = { on = true, share = 0.5 },
	eventSignup = { on = true, event = "3823052336522199601" },
	clubQueueSplit = true,
	clubMatchmaker = { mode = "on", shards = 1, shards8 = 1 },
	clubDivisionWeight = {
		mode = "on",
		skill = 35,
		hold = 20,
		maxExtraMs = 40,
		maxPingMs = 150
	},
	clubColors = { on = true },
	invertCurve = { on = true },
	overheadSizes = { on = true },
	lowPerfMode = { on = true },
	botKeeper = { on = true, Gap = 1 },
	fallGuard = { mode = "on" },
	botMatchStart = { on = true, share = 0.5, calm = 12 },
	moveWatch = { on = true },
	privateExtras = { on = true },
	clubSafety = { log = true, links = true },
	tutorialTimer = { on = true },
	cardSkins = { on = true },
	goalCard = { on = true },
	mobileHeaders = { on = true },
	kickCheck = { mode = "on" },
	kitHeal = { on = true, refresh = true },
	shotFlash = { on = true },
	keeperDeflect = { on = true },
	keeperDiveBox = { on = true, pad = 0.5, glove = 0.75 },
	keeperDiveLead = { on = true },
	rarityPacks = { on = true, share = 0.5 },
	packArtLanguage = { on = true },
	ranked = { on = true },
	penaltyRunUp = { on = true },
	memberSlots = { mode = "on" },
	d1KeepCounting = { on = true },
	ballReturn = { mode = "on" },
	bodyRelay = { mode = "on" },
	kitLook = { on = true },
	teamColors = { on = true },
	classicBall = { on = false },
	clubSleeves = { mode = "on" },
	clubKitStyles = { mode = "on" }
}

v.DEFAULTS = {
	d1KeepCounting = { on = true },
	kitHeal = { refresh = true },
	mobileHeaders = { on = true },
	modUnban = { on = true },
	tutorialTimer = { on = true },
	kickCheck = { mode = "log" },
	fallGuard = { mode = "watch" },
	ballReturn = { mode = "on" },
	kitLook = { on = true },
	classicBall = { on = false }
}

v.LIVE_KEYS = {
	weekendLeague = true,
	quickPlayLength = true,
	boardsOldWay = true,
	clubsOldWay = true,
	bodyOldLook = true,
	codes = true,
	approvedServers = true,
	clubKitPrices = true,
	clubCrestBlock = true,
	clubBankInboxes = true,
	rankedTune = true,
	matchLength = true,
	coinMultiplier = true
}

v.FREE = { PrivatePro = true }

function v.free(p: string)
	return v.ON and v.FREE[p] == true
end

v.approval = nil

local function configOf(p: string) -- 1 equivalent call inferred from this helper
	local v2 = v.CONFIGS[p]

	if type(v2) == "function" then
		return v2()
	end

	if type(v2) == "table" then
		return table.clone(v2)
	end

	return v2
end

local function liveInStudio(p: string): boolean
	local attribute = workspace:GetAttribute(v.LIVE_ATTR)

	if attribute == true or attribute == "all" or attribute == "*" then
		return true
	end

	if type(attribute) == "string" then
		for k in string.gmatch(attribute, "[^,%s]+") do
			if k == p then
				return true
			end
		end
	end

	return false
end

local set = {}

local function studioValue(p: string, p2)
	local v2 = configOf(p) -- inferred equivalent call

	if v2 == nil then
		if type(p2) ~= "table" or p2.on ~= false and p2.mode ~= "off" then
			return p2
		end

		local clone = table.clone(p2)

		if clone.on == false then
			clone.on = true
		end

		if clone.mode == "off" then
			clone.mode = "on"
		end

		if not set[p] then
			set[p] = true
			warn("[TestPlace] Studio: config " .. p .. " reads as on here, but it isn't in Shared.Game.TestPlace.CONFIGS, so the QA place has it off: add it there (on), or to LIVE_KEYS if it shouldn't be on")
		end

		return clone
	else
		if type(v2) ~= "table" or type(p2) ~= "table" then
			return v2
		end

		local clone = table.clone(p2)

		for k, v3 in v2 do
			if clone[k] == nil or type(v3) == "boolean" or k == "mode" then
				clone[k] = v3
			end
		end

		return clone
	end
end

function v.value(p: string, p2)
	local approval = v.approval

	if approval then
		local success, result = pcall(approval.value, p, p2)

		if success then
			p2 = result
		end
	end

	if v.ON then
		if p2 == nil then
			return configOf(p)
		end
	else
		if p2 == nil then
			local v2 = v.DEFAULTS[p]

			if type(v2) == "table" then
				p2 = table.clone(v2)
			end
		end

		if v.STUDIO and not (v.LIVE_KEYS[p] or liveInStudio(p)) then
			return studioValue(p, p2)
		end
	end

	return p2
end

v.MISSING_AGAIN = 1800
local v2 = {}
local object = setmetatable({}, { __mode = "k" })

function v.read(object2, p: string)
	if not v.CONFIGS_ON then
		return object2:GetValue(p)
	end

	local v3 = v2[p]

	if v3 and os.clock() - v3 < v.MISSING_AGAIN then
		return nil
	end

	if object2 ~= nil and not object[object2] then
		object[object2] = true
		pcall(function()
			object2.UpdateAvailable:Connect(function()
				table.clear(v2)
			end)
		end)
	end

	local value = object2:GetValue(p)
	local v4

	if value == nil then
		v4 = os.clock()
	end

	v2[p] = v4
	return value
end

function v.settle(p: number?)
	local approval = v.approval

	if approval and type(approval.settle) == "function" then
		pcall(approval.settle, p)
	end
end

function v.place(p: number)
	if not univers then
		return p
	end

	if p == v.LIVE_MAIN then
		return univers.main
	end

	if p == v.LIVE_PRO then
		return univers.pro
	end

	return if p == v.LIVE_PRIVATE then univers.private else p
end

if v.ON and RunService:IsServer() then
	local v3 = {}

	for k in v.CONFIGS do
		table.insert(v3, k)
	end

	table.sort(v3)
	local v4 = {}

	for k in v.FREE do
		table.insert(v4, k)
	end

	table.sort(v4)
	print("[TestPlace] QA test experience: these configs come from Shared.Game.TestPlace (all on but weekendLeague)" .. " unless its Configs page has them: " .. table.concat(v3, ", ") .. ". Main place " .. univers.main .. ", Pro place " .. (univers.pro == 0 and "none (Pro closed here)" or tostring(univers.pro)) .. ", private servers' place " .. (univers.private == 0 and "none (private servers in the Pro place)" or tostring(univers.private)) .. ". Passes everyone has free: " .. table.concat(v4, ", "))
	return v
end

if v.STUDIO and RunService:IsServer() and RunService:IsRunning() then
	local v3 = {}

	for k in v.LIVE_KEYS do
		table.insert(v3, k)
	end

	table.sort(v3)
	print("[TestPlace] Studio: every config reads on, as in the QA place (Shared.Game.TestPlace.CONFIGS over live's)," .. " but these, which go by live: " .. table.concat(v3, ", ") .. ". Workspace attribute " .. v.LIVE_ATTR .. " = true puts every live config back (or name the keys).")
end

return v