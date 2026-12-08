local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Clubs = require((Game:WaitForChild("Clubs")))

local ClubKits = {}
ClubKits.KIT_SAVE = "kitSave"
ClubKits.CREST_SAVE = "crestSave"
ClubKits.ARM_SAVE = "armSave"
ClubKits.BANK_OPEN = "bankOpen"
ClubKits.BANK_DONATE = "bankDonate"
ClubKits.BANK_BUY = "bankBuy"
ClubKits.BANK_GOAL = "bankGoal"
ClubKits.BANK_UNLOCK = "bankUnlock"
ClubKits.BANK_SLOTS = "bankSlots"
ClubKits.DROP_SEEN = "dropSeen"
ClubKits.BANK_DONE = "ClubBankDone"
ClubKits.BANK_TOAST = "ClubBankToast"
ClubKits.FREE = 0
ClubKits.TIER_NAMES = {
	[0] = "Free",
	[1] = "Tier 1",
	[2] = "Tier 2",
	[3] = "Tier 3",
	[4] = "Tier 4",
	[5] = "Kit Drop",
	[6] = "Champions",
	[7] = "Division 1"
}
ClubKits.DROP_TIER = 5
ClubKits.CHAMP_TIER = 6
ClubKits.DIV_TIER = 7
ClubKits.TIER_PRICE = { 1500, 3500, 7500, 50000, 5000 }

ClubKits.PATTERNS = {
	{ id = "plain", n = 0, tier = 0, name = "Plain" },
	{ id = "hoops", n = 1, tier = 0, name = "Hoops" },
	{
		id = "stripes",
		n = 2,
		tier = 0,
		name = "Stripes",
		mix = true
	},
	{
		id = "halves",
		n = 4,
		tier = 0,
		name = "Halves",
		mix = true
	},
	{ id = "sleeves", n = 7, tier = 1, name = "Sleeves" },
	{ id = "sides", n = 8, tier = 1, name = "Side stripes" },
	{ id = "band", n = 12, tier = 1, name = "Band" },
	{
		id = "harlequin",
		n = 11,
		tier = 1,
		name = "Harlequin",
		mix = true
	},
	{ id = "yoke", n = 13, tier = 1, name = "Yoke" },
	{ id = "centre", n = 14, tier = 1, name = "Centre stripe" },
	{ id = "sash", n = 5, tier = 2, name = "Sash" },
	{ id = "chevron", n = 6, tier = 2, name = "Chevron" },
	{ id = "fade", n = 9, tier = 2, name = "Fade" },
	{
		id = "checks",
		n = 10,
		tier = 2,
		name = "Checks",
		mix = true
	},
	{ id = "diagonals", n = 15, tier = 2, name = "Diagonals" },
	{ id = "waves", n = 16, tier = 2, name = "Waves" },
	{ id = "diamonds", n = 17, tier = 2, name = "Diamonds" },
	{ id = "camo", n = 18, tier = 3, name = "Camo" },
	{ id = "lightning", n = 19, tier = 3, name = "Lightning" },
	{ id = "flames", n = 20, tier = 3, name = "Flames" },
	{
		id = "inferno",
		n = 21,
		tier = 4,
		name = "Inferno",
		moving = true
	},
	{
		id = "storm",
		n = 22,
		tier = 4,
		name = "Storm",
		moving = true
	}
}

ClubKits.TRIMS = {
	[0] = { id = "none", tier = 0, name = "None" },
	[1] = { id = "detail", tier = 0, name = "Detail" },
	[2] = { id = "silver", tier = 2, name = "Silver", color = Color3.fromRGB(201, 206, 214) },
	[3] = { id = "gold", tier = 3, name = "Gold", color = Color3.fromRGB(217, 169, 59) }
}

ClubKits.SLEEVES = {
	[0] = { id = "short", tier = 0, name = "Short" },
	[1] = { id = "long", tier = 1, name = "Long" }
}
ClubKits.SLEEVES_CONFIG = "clubSleeves"
ClubKits.LONG_SLEEVES = 1
ClubKits.STYLES = {
	{ bit = 2, id = "shorts:long", tier = 1, name = "Longer shorts" },
	{ bit = 4, id = "socks:low", tier = 1, name = "Lower socks" },
	{ bit = 8, id = "socks:pattern", tier = 1, name = "Pattern socks" }
}
ClubKits.LONG_SHORTS = 2
ClubKits.LOW_SOCKS = 4
ClubKits.PATTERN_SOCKS = 8
ClubKits.STYLE_FLAGS = 15
ClubKits.STYLES_CONFIG = "clubKitStyles"

function ClubKits.has(p, p2: number)
	local l

	if type(p) == "table" then
		l = p.l
	end

	return type(l) == "number" and bit32.btest(l, p2)
end

function ClubKits.withStyle(p, p2: number, flag: boolean)
	local v = (type(p) ~= "table" or type(p.l) ~= "number") and 0 or p.l
	local selected

	if flag then
		selected = bit32.bor(v, p2)
	else
		selected = bit32.band(v, (bit32.bnot(p2)))
	end

	return if selected ~= 0 then selected else nil
end

function ClubKits.styleOf(p)
	for _, v in ClubKits.STYLES do
		if v.id == p then
			return v
		end
	end

	return nil
end

ClubKits.KEEPER_ITEM = "keeper:kit"
ClubKits.KEEPER_TIER = 1
ClubKits.KEEPER_CONFIG = "clubKeeperKits"

ClubKits.KEEPER_CLASSIC = { 13, 11, 4, 21, 3, 10, 5, 23 }

ClubKits.SHAPES = {
	{ id = "shield", tier = 0, name = "Shield" },
	{ id = "round", tier = 0, name = "Round" },
	{ id = "diamond", tier = 1, name = "Diamond" },
	{ id = "badge", tier = 1, name = "Badge" }
}

ClubKits.FILLS = {
	{ id = "plain", tier = 0, name = "Plain" },
	{ id = "stripes", tier = 0, name = "Stripes" },
	{ id = "hoops", tier = 0, name = "Hoops" },
	{ id = "halves", tier = 1, name = "Halves" },
	{ id = "chevron", tier = 1, name = "Chevron" },
	{ id = "sash", tier = 1, name = "Sash" }
}

ClubKits.FRAMES = {
	[0] = { id = "none", tier = 0, name = "None" },
	[1] = { id = "silver", tier = 2, name = "Silver" },
	[2] = { id = "gold", tier = 3, name = "Gold" }
}

ClubKits.LETTERS_MAX = 3

ClubKits.ARMBANDS = {
	{ id = "classic", tier = 0, name = "Classic" },
	{ id = "club", tier = 1, name = "Club colours" },
	{ id = "silver", tier = 2, name = "Silver" },
	{ id = "gold", tier = 3, name = "Gold" }
}

ClubKits.DROPS = {
	{
		id = "panels",
		n = 23,
		name = "Panels",
		text = "A ball's panels, in the club's own colours.",
		mix = true
	}
}

ClubKits.CHAMP_GOLD = Color3.fromRGB(232, 184, 74)
ClubKits.CHAMPIONS = {
	{ id = "royal", n = 27, name = "Royal" },
	{ id = "victory", n = 28, name = "Victory" },
	{ id = "glory", n = 24, name = "Glory" },
	{ id = "elite", n = 29, name = "Elite" },
	{ id = "empire", n = 26, name = "Empire" }
}

ClubKits.DIVISION_KITS = {
	{ id = "division1", n = 30, name = "Division 1" }
}

ClubKits.DONATE = { 100, 500, 1000 }
ClubKits.DONATE_GAP = 5

ClubKits.HELD_ATTR = "CoinsHeld"
ClubKits.HELD_MIN_ATTR = "CoinsHeldMin"
ClubKits.HELD_NEED_ATTR = "CoinsHeldNeed"
ClubKits.HELD_SHOW = 6
ClubKits.BACKERS_SHOWN = 10
ClubKits.STARS = 3

ClubKits.FUNDS = {
	{ coins = 1200, robux = 99, id = 3731021380 },
	{ coins = 3300, robux = 215, id = 3731021387 },
	{ coins = 7200, robux = 395, id = 3731021393 },
	{ coins = 15600, robux = 639, id = 3731021398 }
}

ClubKits.UNLOCK = {
	{ robux = 129, id = 3731021403 },
	{ robux = 279, id = 3731021410 },
	{ robux = 449, id = 3731021414 },
	{ robux = 1999, id = 3730931896 },
	{ robux = 349, id = 3731021416 }
}

ClubKits.FINISH = {
	{ robux = 49, id = 3730882169 },
	{ robux = 99, id = 3730882171 },
	{ robux = 149, id = 3730882174 },
	{ robux = 199, id = 3730882176 },
	{ robux = 249, id = 3730882178 },
	{ robux = 299, id = 3730882182 },
	{ robux = 349, id = 3730882185 },
	{ robux = 399, id = 3730882188 },
	{ robux = 449, id = 3730882190 }
}

ClubKits.SLOTS = {
	{ robux = 79, coins = 1000, id = 3736278985 },
	{ robux = 99, coins = 1500, id = 3736279045 },
	{ robux = 129, coins = 2000, id = 3736279062 },
	{ robux = 149, coins = 2500, id = 3736279075 }
}

ClubKits.SLOTS_GOAL = "slots"

local RunService = game:GetService("RunService")

if RunService:IsStudio() then
	local memberSlotsTestIds = workspace:GetAttribute("MemberSlotsTestIds")

	if type(memberSlotsTestIds) == "string" then
		local count = 0

		for k in string.gmatch(memberSlotsTestIds, "%d+") do
			count += 1
			local v = ClubKits.SLOTS[count]

			if v and v.id == 0 then
				v.id = tonumber(k)
			end
		end
	end
end

ClubKits.CLASH = 160

function ClubKits.attr(p: string, p2: string)
	return Clubs.sideAttr(p, p2)
end

function ClubKits.week(p: number?)
	return ((p or os.time()) + 259200) // 604800
end

function ClubKits.weekLeft(p: number?)
	local v = p or os.time()
	return (ClubKits.week(v) + 1) * 604800 - 259200 - v
end

function ClubKits.day(p: number?)
	return (p or os.time()) // 86400
end

local v = {}
local v2 = {}

for _, v3 in ClubKits.PATTERNS do
	v[v3.n] = v3
	v2[v3.id] = v3
end

for _, v3 in ClubKits.DROPS do
	v[v3.n] = {
		id = v3.id,
		n = v3.n,
		tier = ClubKits.DROP_TIER,
		name = v3.name,
		mix = v3.mix,
		drop = v3.id
	}
end

for _, v3 in ClubKits.CHAMPIONS do
	v[v3.n] = {
		id = v3.id,
		n = v3.n,
		tier = ClubKits.CHAMP_TIER,
		name = v3.name,
		champ = v3.id
	}
end

for _, v3 in ClubKits.DIVISION_KITS do
	v[v3.n] = {
		id = v3.id,
		n = v3.n,
		tier = ClubKits.DIV_TIER,
		name = v3.name,
		div = v3.id
	}
end

function ClubKits.pattern(value)
	if type(value) == "number" then
		return v[value]
	end

	return nil
end

function ClubKits.patternItem(data)
	if data.drop then
		return "drop:" .. data.drop
	end

	if data.champ then
		return "champ:" .. data.champ
	end

	if data.div then
		return "div:" .. data.div
	end

	return "pat:" .. data.id
end

function ClubKits.isChamp(value)
	return type(value) == "string" and string.sub(value, 1, 6) == "champ:" and ClubKits.isItem(value)
end

function ClubKits.isDiv(value)
	return type(value) == "string" and string.sub(value, 1, 4) == "div:" and ClubKits.isItem(value)
end

function ClubKits.champGold(value)
	local v3

	if type(value) == "number" then
		v3 = v[value]
	end

	return if v3 and v3.champ then ClubKits.CHAMP_GOLD else nil
end

function ClubKits.patternById(p: string)
	return v2[p]
end

local v3 = {}

for _, v4 in ClubKits.PATTERNS do
	v3["pat:" .. v4.id] = v4.tier
end

for _, v4 in ClubKits.SHAPES do
	v3["shape:" .. v4.id] = v4.tier
end

for _, v4 in ClubKits.FILLS do
	v3["fill:" .. v4.id] = v4.tier
end

for _, v4 in ClubKits.FRAMES do
	v3["frame:" .. v4.id] = v4.tier
end

for _, v4 in ClubKits.ARMBANDS do
	v3["arm:" .. v4.id] = v4.tier
end

v3["sleeve:long"] = ClubKits.SLEEVES[1].tier

for _, v4 in ClubKits.STYLES do
	v3[v4.id] = v4.tier
end

v3[ClubKits.KEEPER_ITEM] = ClubKits.KEEPER_TIER
local v4 = {}

for k, v5 in ClubKits.DROPS do
	v3["drop:" .. v5.id] = ClubKits.DROP_TIER
	v4["drop:" .. v5.id] = k
end

for _, v5 in ClubKits.CHAMPIONS do
	v3["champ:" .. v5.id] = ClubKits.CHAMP_TIER
end

for _, v5 in ClubKits.DIVISION_KITS do
	v3["div:" .. v5.id] = ClubKits.DIV_TIER
end

ClubKits.WON_KITS = {}

for _, v5 in ClubKits.CHAMPIONS do
	table.insert(ClubKits.WON_KITS, {
		id = v5.id,
		n = v5.n,
		name = v5.name,
		item = "champ:" .. v5.id,
		tier = ClubKits.CHAMP_TIER
	})
end

for _, v5 in ClubKits.DIVISION_KITS do
	table.insert(ClubKits.WON_KITS, {
		id = v5.id,
		n = v5.n,
		name = v5.name,
		item = "div:" .. v5.id,
		tier = ClubKits.DIV_TIER
	})
end

function ClubKits.tierOf(p: string)
	return v3[p]
end

function ClubKits.isItem(value): boolean
	return type(value) == "string" and v3[value] ~= nil
end

function ClubKits.isFree(p: string): boolean
	return v3[p] == ClubKits.FREE
end

function ClubKits.dropOf(p: string)
	return v4[p]
end

function ClubKits.itemName(value: string)
	local v5, v6 = string.match(value, "^(%a+):(.+)$")
	local v7 = {
		pat = ClubKits.PATTERNS,
		shape = ClubKits.SHAPES,
		fill = ClubKits.FILLS,
		arm = ClubKits.ARMBANDS,
		drop = ClubKits.DROPS,
		champ = ClubKits.CHAMPIONS,
		div = ClubKits.DIVISION_KITS
	}
	local style = ClubKits.styleOf(value)

	if value == ClubKits.KEEPER_ITEM then
		return "Goalkeeper kit"
	end

	if style then
		return style.name
	end

	if v5 == "sleeve" then
		for _, v8 in ClubKits.SLEEVES do
			if v8.id == v6 then
				return v8.name .. " sleeves"
			end
		end

		return value
	elseif v5 == "trim" or v5 == "frame" then
		local v8

		if v5 == "trim" then
			v8 = ClubKits.TRIMS
		else
			v8 = ClubKits.FRAMES
		end

		for _, v9 in v8 do
			if v9.id == v6 then
				return v9.name .. (v5 == "trim" and " trim" or " frame")
			end
		end

		return value
	else
		if not (v5 and v7[v5]) then
			return value
		end

		for _, v8 in v7[v5] do
			if v8.id == v6 then
				if v5 == "fill" then
					return v8.name .. " fill"
				elseif v5 == "shape" then
					return v8.name .. " crest"
				elseif v5 == "arm" then
					return v8.name .. " armband"
				end

				return v8.name
			end
		end

		return value
	end
end

function ClubKits.itemKind(value: string)
	return ({
		pat = "A new kit pattern",
		trim = "A new kit trim",
		shape = "A new crest shape",
		fill = "A new crest fill",
		frame = "A new crest frame",
		arm = "A new captain's armband",
		drop = "A limited Kit Drop",
		sleeve = "A new sleeve style",
		shorts = "A new shorts style",
		socks = "A new socks style",
		keeper = "A goalkeeper kit",
		champ = "A Weekend League champions kit",
		div = "The Division 1 club kit"
	})[string.match(value, "^(%a+):") or ""] or ""
end

function ClubKits.finishPrice(p: number, p2: number, p3: number)
	local v5 = ClubKits.UNLOCK[p]

	if not v5 or p2 <= 0 then
		return nil, nil, nil
	end

	local v6 = p2 - math.max(0, p3)

	if v6 <= 0 then
		return nil, nil, nil
	end

	local v7 = v5.robux * v6 / p2

	for _, v8 in ClubKits.FINISH do
		local robux = v8.robux

		if v7 - 1e-9 <= robux then
			if v8.robux >= v5.robux then
				return v5.id, v5.robux, true
			end

			return v8.id, v8.robux, false
		end
	end

	return nil, nil, nil
end

function ClubKits.finishCovers(p: number, p2: number, p3: number)
	if p2 <= 0 then
		return p3
	end

	return (math.min(p3, (math.ceil(p3 * p / p2))))
end

local function whole(value) -- 14 equivalent calls inferred from this helper
	if type(value) == "number" and value == value and value % 1 == 0 then
		return value
	end

	return nil
end

local function colour(p)
	p = whole(p) -- inferred equivalent call
	return if p and Clubs.validColor(p) then p else nil
end

function ClubKits.cleanKit(data)
	if type(data) ~= "table" then
		return nil, "That kit isn't one."
	end

	local v5 = whole(data.p) -- inferred equivalent call

	if not (v5 and v[v5]) then
		return nil, "Pick one of the patterns."
	end

	local v6 = whole(data.s) -- inferred equivalent call

	if not (v6 and Clubs.validColor(v6)) then
		v6 = nil
	end

	local v7 = whole(data.a) -- inferred equivalent call

	if not (v7 and Clubs.validColor(v7)) then
		v7 = nil
	end

	local v8 = whole(data.h) -- inferred equivalent call

	if not (v8 and Clubs.validColor(v8)) then
		v8 = nil
	end

	local v9 = whole(data.k) -- inferred equivalent call

	if not (v9 and Clubs.validColor(v9)) then
		v9 = nil
	end

	if not (v6 and v7 and v8 and v9) then
		return nil, "Pick one of the club colours."
	end

	local v10 = whole(data.l) -- inferred equivalent call
	local v11

	if v10 and v10 > 0 then
		v11 = bit32.band(v10, ClubKits.STYLE_FLAGS)
	end

	if v11 == 0 then
		v11 = nil
	end

	return {
		p = v5,
		s = v6,
		a = v7,
		h = v8,
		k = v9,
		t = 0,
		l = v11
	}, nil
end

function ClubKits.kitItems(p)
	local result = { ClubKits.patternItem(v[p.p]) }

	if ClubKits.has(p, ClubKits.LONG_SLEEVES) then
		table.insert(result, "sleeve:long")
	end

	for _, v5 in ClubKits.STYLES do
		if ClubKits.has(p, v5.bit) then
			table.insert(result, v5.id)
		end
	end

	return result
end

function ClubKits.cleanLetters(value)
	if value == nil then
		return "", nil
	end

	if type(value) ~= "string" then
		return nil, "Letters only, A to Z."
	end

	local v5 = value:gsub("%s", "")
	local v6 = string.upper(v5)

	if #v6 > ClubKits.LETTERS_MAX then
		return nil, string.format("Up to %d letters.", ClubKits.LETTERS_MAX)
	end

	if v6:find("[^A-Z]") then
		return nil, "Letters only, A to Z."
	end

	return v6, nil
end

function ClubKits.cleanCrest(data)
	if type(data) ~= "table" then
		return nil, "That crest isn't one."
	end

	local sh = whole(data.sh) -- inferred equivalent call
	local fi = whole(data.fi) -- inferred equivalent call

	if not (sh and ClubKits.SHAPES[sh]) then
		return nil, "Pick one of the crest shapes."
	end

	if not (fi and ClubKits.FILLS[fi]) then
		return nil, "Pick one of the crest fills."
	end

	local c1 = whole(data.c1) -- inferred equivalent call

	if not (c1 and Clubs.validColor(c1)) then
		c1 = nil
	end

	local c2 = whole(data.c2) -- inferred equivalent call

	if not (c2 and Clubs.validColor(c2)) then
		c2 = nil
	end

	if not (c1 and c2) then
		return nil, "Pick one of the club colours."
	end

	local fr = whole(data.fr) or 0 -- inferred equivalent call

	if not ClubKits.FRAMES[fr] then
		return nil, "Pick one of the frames."
	end

	local tx, v5 = ClubKits.cleanLetters(data.tx)

	if tx then
		return {
			sh = sh,
			fi = fi,
			c1 = c1,
			c2 = c2,
			fr = fr,
			tx = tx
		}, nil
	end

	return nil, v5
end

function ClubKits.crestItems(data)
	return {
		"shape:" .. ClubKits.SHAPES[data.sh].id,
		"fill:" .. ClubKits.FILLS[data.fi].id,
		"frame:" .. ClubKits.FRAMES[data.fr].id
	}
end

function ClubKits.cleanArm(p)
	p = whole(p) -- inferred equivalent call
	return if p and ClubKits.ARMBANDS[p] then p else nil
end

function ClubKits.armItems(p: number)
	return { "arm:" .. ClubKits.ARMBANDS[p].id }
end

ClubKits.WHITE = 12

function ClubKits.contrast(p: number): number
	return if Clubs.isLight(Clubs.color(p)) then 6 else 12
end

function ClubKits.defaultKit(p: number?)
	local v5 = not Clubs.validColor(p) and 1 or p
	local contrast = ClubKits.contrast(v5)
	return {
		home = {
			p = 0,
			s = v5,
			a = contrast,
			h = v5,
			k = v5,
			t = 0
		},
		away = {
			p = 0,
			s = contrast,
			a = v5,
			h = contrast,
			k = contrast,
			t = 0
		}
	}
end

function ClubKits.hash(value: string)
	local v5 = 2166136261

	for i = 1, #value do
		v5 = bit32.bxor(v5, string.byte(value, i)) * 16777619 % 4294967296
	end

	return v5
end

function ClubKits.defaultCrest(p: string, p2: number?)
	local c1 = not Clubs.validColor(p2) and 1 or p2
	local hash = ClubKits.hash(p)
	local v5 = {}
	local v6 = {}

	for k, v7 in ClubKits.SHAPES do
		if v7.tier == 0 then
			table.insert(v5, k)
		end
	end

	for k, v7 in ClubKits.FILLS do
		if v7.tier == 0 then
			table.insert(v6, k)
		end
	end

	return {
		sh = v5[hash % #v5 + 1],
		fi = v6[hash // 7 % #v6 + 1],
		c1 = c1,
		c2 = ClubKits.contrast(c1),
		fr = 0,
		tx = ""
	}
end

function ClubKits.lookOf(data)
	local defaultKit = ClubKits.defaultKit(data.color)
	local v5 = type(data.kit) ~= "table" and {} or data.kit
	local v6

	if type(v5.home) == "table" then
		v6 = ClubKits.cleanKit(v5.home)
	end

	local v7

	if type(v5.away) == "table" then
		v7 = ClubKits.cleanKit(v5.away)
	end

	local gk

	if type(v5.gk) == "table" then
		gk = ClubKits.cleanKit(v5.gk)
	end

	local gg = whole(v5.gg) -- inferred equivalent call

	if not (gg and Clubs.validColor(gg)) then
		gg = nil
	end

	local v8

	if type(data.crest) == "table" then
		v8 = ClubKits.cleanCrest(data.crest)
	end

	if v8 then
		local by

		if type(data.crest.by) == "number" then
			by = data.crest.by
		end

		v8.by = by
	end

	return {
		home = v6 or defaultKit.home,
		away = v7 or defaultKit.away,
		gk = gk,
		gg = gg
	}, v8 or ClubKits.defaultCrest(tostring(data.id), data.color), ClubKits.cleanArm(data.arm) or 1
end

function ClubKits.distance(color: Color3, color2: Color3)
	local v5 = color.R * 255
	local v6 = color.G * 255
	local v7 = color.B * 255
	local v8 = color2.R * 255
	local v9 = color2.G * 255
	local v10 = color2.B * 255
	local midpoint = (v5 + v8) / 2
	local v11 = v5 - v8
	local v12 = v6 - v9
	local v13 = v7 - v10
	return (math.sqrt((2 + midpoint / 256) * v11 * v11 + 4 * v12 * v12 + (2 + (255 - midpoint) / 256) * v13 * v13))
end

function ClubKits.rgb(p, p2: string)
	return Clubs.color(p[p2])
end

function ClubKits.mainColor(p)
	local rgb = ClubKits.rgb(p, "s")
	local v5 = v[p.p]

	if v5 and v5.mix then
		return rgb:Lerp(ClubKits.rgb(p, "a"), 0.5)
	end

	return rgb
end

function ClubKits.clashes(p, p2): boolean
	return ClubKits.distance(ClubKits.mainColor(p), ClubKits.mainColor(p2)) < ClubKits.CLASH
end

function ClubKits.plain(p: number)
	return {
		p = 0,
		s = p,
		a = ClubKits.contrast(p),
		h = p,
		k = p,
		t = 0
	}
end

function ClubKits.changeKit(data)
	return {
		p = data.p,
		s = data.a,
		a = data.s,
		h = data.h,
		k = data.k,
		t = data.t,
		l = data.l
	}
end

function ClubKits.clash(p, p2)
	if not ClubKits.clashes(p, p2) then
		return p, p2, "kit"
	end

	local v5 = ClubKits.changeKit(p2)

	if not ClubKits.clashes(p, v5) then
		return p, v5, "change"
	end

	local mainColor = ClubKits.mainColor(p2)
	local v6 = nil
	local v7 = 1e999
	local mainColor2 = ClubKits.mainColor(p)
	local v8

	if Clubs.pickable then
		v8 = Clubs.pickable()
	else
		v8 = #Clubs.COLORS
	end

	for i = 1, v8 do
		local v9 = Clubs.COLORS[i]

		if not (ClubKits.distance(v9.color, mainColor2) >= ClubKits.CLASH) then
			continue
		end

		local distance = ClubKits.distance(v9.color, mainColor)

		if not (distance < v7) then
			continue
		end

		v6 = i
		v7 = distance
	end

	local plain = ClubKits.plain(v6 or ClubKits.contrast(p.s))
	plain.l = p2.l
	return p, plain, "plain"
end

function ClubKits.keeperOk(p, p2): boolean
	return not ClubKits.clashes(p, p2)
end

local function clearsAll(color: Color3, items): boolean
	for _, item in items do
		if ClubKits.distance(color, item) < ClubKits.CLASH then
			return false
		end
	end

	return true
end

function ClubKits.keeperFor(p, p2, p3, options, color: Color3)
	local v5 = { ClubKits.mainColor(p2), ClubKits.mainColor(p3) }

	for _, v6 in options or {} do
		table.insert(v5, v6)
	end

	if p then
		if clearsAll(ClubKits.mainColor(p), v5) then
			return p, ClubKits.rgb(p, "s"), "kit"
		end

		local v6 = ClubKits.changeKit(p)

		if clearsAll(ClubKits.mainColor(v6), v5) then
			return v6, ClubKits.rgb(v6, "s"), "change"
		end
	end

	if clearsAll(color, v5) then
		return nil, color, "auto"
	end

	for _, v6 in ClubKits.KEEPER_CLASSIC do
		local color2 = Clubs.color(v6)

		if clearsAll(color2, v5) then
			return nil, color2, "plain"
		end
	end

	local v6 = -1

	for i = 1, #Clubs.COLORS do
		local color2 = Clubs.color(i)
		local minValue = 1e999

		for _, v7 in v5 do
			minValue = math.min(minValue, ClubKits.distance(color2, v7))
		end

		if not (v6 < minValue) then
			continue
		end

		color = color2
		v6 = minValue
	end

	return nil, color, "plain"
end

function ClubKits.keeperStart(p)
	local mainColor = ClubKits.mainColor(p)

	for _, v5 in ClubKits.KEEPER_CLASSIC do
		if ClubKits.distance(Clubs.color(v5), mainColor) >= ClubKits.CLASH then
			return ClubKits.plain(v5)
		end
	end

	return ClubKits.plain(ClubKits.contrast(p.s))
end

function ClubKits.packKit(data)
	local v5 = string.format("%d.%d.%d.%d.%d.%d", data.p, data.s, data.a, data.h, data.k, data.t)

	if type(data.l) == "number" and data.l > 0 then
		return v5 .. "." .. string.format("%d", data.l)
	end

	return v5
end

function ClubKits.unpackKit(value)
	if type(value) ~= "string" then
		return nil
	end

	local v5, v6, v7, v8, v9, v10, v11 = string.match(value, "^(%d+)%.(%d+)%.(%d+)%.(%d+)%.(%d+)%.(%d+)%.?(%d*)$")

	if v5 then
		return (ClubKits.cleanKit({
			p = tonumber(v5),
			s = tonumber(v6),
			a = tonumber(v7),
			h = tonumber(v8),
			k = tonumber(v9),
			t = tonumber(v10),
			l = tonumber(v11)
		}))
	end

	return nil
end

function ClubKits.packCrest(data, value: string?)
	return string.format("%d.%d.%d.%d.%d.%s", data.sh, data.fi, data.c1, data.c2, data.fr, value or "")
end

function ClubKits.unpackCrest(value)
	if type(value) ~= "string" then
		return nil
	end

	local v5, v6, v7, v8, v9, tx = string.match(value, "^(%d+)%.(%d+)%.(%d+)%.(%d+)%.(%d+)%.([A-Z]*)$")

	if v5 then
		return (ClubKits.cleanCrest({
			sh = tonumber(v5),
			fi = tonumber(v6),
			c1 = tonumber(v7),
			c2 = tonumber(v8),
			fr = tonumber(v9),
			tx = tx
		}))
	end

	return nil
end

function ClubKits.heldLine(p: number, p2: number, max: number)
	local v5 = math.clamp(math.floor(p2), 0, max)

	if ClubKits.DONATE[1] <= p then
		local v6 = tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return string.format(
			"Only %s of your coins can go to a club now. Starter and code coins can go after %d min of playing (%d/%d).",
			v6,
			max,
			v5,
			max
		)
	end

	return string.format("Starter and code coins can go to a club after %d min of playing (%d/%d).", max, v5, max)
end

return ClubKits