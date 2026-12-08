local RunService = game:GetService("RunService")

local ClubDivisions = {}
ClubDivisions.TOP = 1
ClubDivisions.BOTTOM = 10
ClubDivisions.SEASON = 10
ClubDivisions.WIN = 3
ClubDivisions.DRAW = 1
ClubDivisions.LOSS = 0
ClubDivisions.SHOWN = 50
ClubDivisions.SEASON_DAY = 19
ClubDivisions.SEASON_HOUR = 17
ClubDivisions.SEASON_FIRST = { year = 2026, month = 12 }
ClubDivisions.SEASONS_ATTR = "ClubSeasons"
ClubDivisions.LINES = {
	[10] = { up = 10 },
	[9] = { up = 12 },
	[8] = { up = 14, down = 5 },
	[7] = { up = 15, down = 7 },
	[6] = { up = 17, down = 8 },
	[5] = { up = 18, down = 10 },
	[4] = { up = 19, down = 11 },
	[3] = { up = 21, down = 13 },
	[2] = { up = 23, down = 15 },
	[1] = { down = 17 }
}

ClubDivisions.REWARDS = {
	[9] = { bank = 250, player = 100 },
	[8] = { bank = 400, player = 150 },
	[7] = { bank = 600, player = 200 },
	[6] = { bank = 800, player = 250 },
	[5] = { bank = 1000, player = 300 },
	[4] = { bank = 1250, player = 350 },
	[3] = { bank = 1500, player = 400 },
	[2] = { bank = 2000, player = 500 },
	[1] = { bank = 3000, player = 750 }
}
ClubDivisions.KIT = "division1"
ClubDivisions.ITEM_KINDS = { "Hair", "Hat", "Face", "Expression", "Emote", "Card" }
ClubDivisions.ITEMS_MAX = 6

function ClubDivisions.itemOf(value)
	if type(value) ~= "string" then
		return nil, nil
	end

	local v, v2 = string.match(value, "^(%a+):([%w_]+)$")

	if v and v2 and table.find(ClubDivisions.ITEM_KINDS, v) then
		return v, v2
	end

	return nil, nil
end

function ClubDivisions.counting(p: number, p2): boolean
	return p == ClubDivisions.TOP and type(p2) == "table" and p2.d1 == true
end

ClubDivisions.RESULTS_KEPT = 10

ClubDivisions.BADGES = {
	bronze = { Color3.fromHex("e9a77c"), Color3.fromHex("a8603a"), Color3.fromHex("2a160a") },
	silver = { Color3.fromHex("f4f6f8"), Color3.fromHex("aeb6c0"), Color3.fromHex("1b1f24") },
	gold = { Color3.fromHex("f8dc7c"), Color3.fromHex("d4a136"), Color3.fromHex("2b1d04") },
	top = { Color3.fromHex("2a2620"), Color3.fromHex("0c0b09"), Color3.fromHex("f2c95c") }
}

ClubDivisions.VIEW = "divisions"

ClubDivisions.POPUP = "ClubDivisionPopup"

ClubDivisions.PAID = "ClubDivisionPaid"

ClubDivisions.ATTR = "ClubDivisions"

ClubDivisions.RESULT = { Blue = "ClubDivisionBlueResult", Red = "ClubDivisionRedResult" }

function ClubDivisions.points(value: number?, value2: number?, value3: number?)
	return ClubDivisions.WIN * (value or 0) + ClubDivisions.DRAW * (value2 or 0) + ClubDivisions.LOSS * (value3 or 0)
end

function ClubDivisions.division(p)
	local v = tonumber(p)

	if not v or v ~= v then
		return ClubDivisions.BOTTOM
	end

	local v2 = math.floor(v)

	if v2 < ClubDivisions.TOP or ClubDivisions.BOTTOM < v2 then
		return ClubDivisions.BOTTOM
	end

	return v2
end

function ClubDivisions.badge(p: number)
	if p <= 1 then
		return ClubDivisions.BADGES.top
	end

	if p <= 4 then
		return ClubDivisions.BADGES.gold
	end

	if p <= 7 then
		return ClubDivisions.BADGES.silver
	end

	return ClubDivisions.BADGES.bronze
end

function ClubDivisions.lines(p: number, p2)
	local v

	if p2 and type(p2.lines) == "table" then
		v = p2.lines
	else
		v = ClubDivisions.LINES
	end

	local v2 = v[p] or ClubDivisions.LINES[p] or {}
	return v2.up, v2.down
end

ClubDivisions.PLAYED_KEPT = 60
ClubDivisions.MATCH_IDS = 5
ClubDivisions.OWE_KEPT = 6
ClubDivisions.OWE_FOR = 1209600

local function whole(p, min: number, max: number, season: number) -- 8 equivalent calls inferred from this helper
	local v = tonumber(p)

	if v and v == v then
		return (math.clamp(math.floor(v), min, max))
	end

	return season
end

function ClubDivisions.tidy(p)
	local v = type(p) ~= "table" and {} or p
	v.d = ClubDivisions.division(v.d)
	v.w = whole(v.w, 0, 1000000, 0) -- inferred equivalent call
	v.dr = whole(v.dr, 0, 1000000, 0) -- inferred equivalent call
	v.l = whole(v.l, 0, 1000000, 0) -- inferred equivalent call
	v.r = type(v.r) ~= "string" and "" or string.sub(v.r, 1, 40)
	v.s = whole(v.s, 1, 1000000000, 1) -- inferred equivalent call
	v.k = whole(v.k, 0, 1000000000, 0) -- inferred equivalent call
	v.e = whole(v.e, 0, 1000000000, 0) -- inferred equivalent call
	v.b = math.min(ClubDivisions.division(v.b or v.d), v.d)
	v.ms = whole(v.ms, 1, 1000000, 1) -- inferred equivalent call
	v.sb = math.min(ClubDivisions.division(v.sb or v.b), v.d)
	v.pl = type(v.pl) ~= "table" and {} or v.pl
	v.m = type(v.m) ~= "table" and {} or v.m
	v.owe = type(v.owe) ~= "table" and {} or v.owe
	return v
end

function ClubDivisions.seasonTime(p: number?)
	local v = p or os.time()

	if RunService:IsStudio() then
		return v + (tonumber(workspace:GetAttribute("ClubSeasonsTestShift")) or 0)
	end

	return v
end

local function changeover(p: number) -- 4 equivalent calls inferred from this helper
	return DateTime.fromUniversalTime(p // 12, p % 12 + 1, ClubDivisions.SEASON_DAY, ClubDivisions.SEASON_HOUR, 0, 0).UnixTimestamp
end

function ClubDivisions.monthSeason(p: number)
	local universalTime = DateTime.fromUnixTimestamp((math.floor(p))):ToUniversalTime()
	local v = universalTime.Year * 12 + universalTime.Month - 1

	if changeover(v) <= p then -- inferred equivalent call
		v += 1
	end

	local v2 = ClubDivisions.SEASON_FIRST.year * 12 + ClubDivisions.SEASON_FIRST.month - 1

	if v <= v2 then
		return 1, changeover(v2), nil -- inferred equivalent call
	end

	return v - v2 + 1, changeover(v), changeover(v - 1) -- inferred equivalent call
end

function ClubDivisions:toSeason(ms: number): boolean
	if ms <= self.ms then
		return false
	end

	self.ms = ms
	self.d = ClubDivisions.BOTTOM
	self.sb = ClubDivisions.BOTTOM
	self.s += 1
	self.w = 0
	self.dr = 0
	self.l = 0
	self.r = ""
	self.pl = {}
	return true
end

function ClubDivisions.summary(p, p2, p3: number?)
	local tidy = ClubDivisions.tidy
	local v

	if type(p) == "table" then
		v = table.clone(p)
	end

	local v2 = tidy(v)

	if p3 then
		ClubDivisions.toSeason(v2, p3)
	end

	local lines, down = ClubDivisions.lines(v2.d, p2)
	local season

	if p2 and tonumber(p2.season) then
		season = p2.season
	else
		season = ClubDivisions.SEASON
	end

	local v3 = v2.w + v2.dr + v2.l

	local counting = ClubDivisions.counting(v2.d, p2)
	local v4 = {
		d = v2.d,
		w = v2.w,
		dr = v2.dr,
		l = v2.l,
		r = v2.r,
		pts = ClubDivisions.points(v2.w, v2.dr, v2.l),
		n = v3,
		left = counting and 0 or math.max(0, season - v3),
		season = season,
		up = lines,
		down = 0,
		b = 0,
		tot = 0
	}

	if counting then
		down = nil
	end

	v4.down = down
	v4.b = v2.b
	v4.tot = counting and true or nil
	return v4
end

function ClubDivisions:apply(p: string, p2, at: number, p3: string, items, p4)
	if table.find(self.m, p3) then
		return "dup"
	end

	local counting = ClubDivisions.counting(self.d, p2)
	table.insert(self.m, p3)

	while #self.m > ClubDivisions.MATCH_IDS do
		table.remove(self.m, 1)
	end

	if p == "W" then
		self.w += 1
	elseif p == "L" then
		self.l += 1
	else
		self.dr += 1
		p = "D"
	end

	self.r ..= p

	if counting and #self.r > ClubDivisions.RESULTS_KEPT then
		self.r = string.sub(self.r, -ClubDivisions.RESULTS_KEPT)
	end

	self.at = at

	for _, item in items do
		if type(item) ~= "number" or table.find(self.pl, item) or not (#self.pl < ClubDivisions.PLAYED_KEPT) then
			continue
		end

		table.insert(self.pl, item)
	end

	for i = #self.owe, 1, -1 do
		local v = self.owe[i]

		if not (type(v) ~= "table" or at - (tonumber(v.at) or 0) > ClubDivisions.OWE_FOR) then
			continue
		end

		table.remove(self.owe, i)
	end

	local season = p2 and p2.season
	local v = whole(season, 1, 100, ClubDivisions.SEASON) -- inferred equivalent call
	local points = ClubDivisions.points(self.w, self.dr, self.l)
	local v2 = self.w + self.dr + self.l
	local lines, v3 = ClubDivisions.lines(self.d, p2)
	local ev = nil

	if lines and self.d > ClubDivisions.TOP and lines <= points then
		local to = self.d - 1
		local v4

		if p2 and type(p2.rewards) == "table" then
			v4 = p2.rewards
		else
			v4 = ClubDivisions.REWARDS
		end

		local v5 = v4[to] or ClubDivisions.REWARDS[to] or { bank = 0, player = 0 }
		self.k += 1
		ev = {
			t = "up",
			from = self.d,
			to = to,
			k = self.k,
			b = v5.bank or 0,
			c = v5.player or 0
		}
		local clone

		if type(v5.items) == "table" and #v5.items > 0 then
			clone = table.clone(v5.items)
		end

		if clone then
			ev.i = clone
		end

		if type(v5.club) == "table" and #v5.club > 0 then
			ev.ci = table.clone(v5.club)
		end

		if (v5.player or 0) > 0 or clone then
			local us = {}

			for _, v6 in type(p4) ~= "table" and {} or p4 do
				if not (type(v6) == "table" and type(v6.u) == "number" and table.find(self.pl, v6.u)) then
					continue
				end

				table.insert(us, v6.u)
			end

			if #us > 0 then
				local v6 = {
					k = self.k,
					d = to,
					at = at,
					c = v5.player or 0,
					u = us
				}

				if clone then
					v6.i = clone
					v6.ms = self.ms
				end

				table.insert(self.owe, v6)

				while #self.owe > ClubDivisions.OWE_KEPT do
					table.remove(self.owe, 1)
				end
			end
		end

		self.b = math.min(self.b, to)
		self.sb = math.min(self.sb, to)
	elseif v <= v2 and not counting then
		if v3 and points < v3 and self.d < ClubDivisions.BOTTOM then
			ev = {
				t = "down",
				from = self.d,
				to = self.d + 1
			}
		else
			ev = { t = "end", from = self.d, to = self.d }
		end
	end

	if not ev then
		return ev
	end

	ev.at = at
	local w = self.w
	local dr = self.dr
	local l = self.l
	local r = self.r
	ev.w = w
	ev.dr = dr
	ev.l = l
	ev.pts = points
	ev.r = r
	self.e += 1
	ev.n = self.e
	self.ev = ev

	self.d = ev.to
	self.s += 1
	self.w = 0
	self.dr = 0
	self.l = 0
	self.r = ""
	self.pl = {}

	return ev
end

function ClubDivisions.pack(value: number, value2: number, p: number, p2: number?)
	local v = p2 or ClubDivisions.SEASON
	local points = ClubDivisions.points(value, value2, p)
	local v2 = math.clamp(v - (value + value2 + p), 0, 63)
	return ((math.clamp(points, 0, 511) * 64 + v2) * 64 + math.clamp(value, 0, 63)) * 64 + math.clamp(value2, 0, 63)
end

ClubDivisions.TOTAL_MARK = 281474976710656
function ClubDivisions.packTotal(value: number, value2: number, p: number)
	local v = math.clamp(value + value2 + p, 0, 4095)
	local v2 = math.clamp(ClubDivisions.points(value, value2, p), 0, 4095)
	return ClubDivisions.TOTAL_MARK + ((v2 * 4096 + (4095 - v)) * 4096 + math.clamp(value, 0, 4095)) * 4096 + math.clamp(value2, 0, 4095)
end

function ClubDivisions.packFor(data, p)
	if ClubDivisions.counting(ClubDivisions.division(data.d), p) then
		return ClubDivisions.packTotal(data.w or 0, data.dr or 0, data.l or 0)
	end

	local pack = ClubDivisions.pack
	local w = data.w or 0
	local dr = data.dr or 0
	local l = data.l or 0
	local v

	if p then
		v = p.season
	end

	return pack(w, dr, l, v)
end

function ClubDivisions.unpack(p: number, p2: number?)
	local v = p2 or ClubDivisions.SEASON
	local v2 = math.max(0, (math.floor(p)))

	if ClubDivisions.TOTAL_MARK <= v2 then
		local v3 = v2 - ClubDivisions.TOTAL_MARK
		local v4 = v3 % 4096
		v3 //= 4096
		local v5 = v3 % 4096
		v3 //= 4096
		local v6 = 4095 - v3 % 4096
		local v7 = v3 // 4096
		return v5, v4, math.max(0, v6 - v5 - v4), v7, 0, v6, true
	else
		local v3 = v2 % 64
		local v4 = v2 // 64
		local v5 = v4 % 64
		v4 //= 64
		local v6 = v4 % 64
		local v7 = v4 // 64
		local v8 = math.max(0, v - v6 - v5 - v3)
		return v5, v3, v8, v7, v6, v5 + v3 + v8, false
	end
end

function ClubDivisions.above(p: number, p2: number, p3: number?): boolean
	local Unpack, v, _, v2, _, v3 = ClubDivisions.unpack(p, p3)
	local Unpack2, v4, _, v5, _, v6 = ClubDivisions.unpack(p2, p3)

	if v2 ~= v5 then
		return v5 < v2
	end

	if v3 ~= v6 then
		return v3 < v6
	end

	if Unpack ~= Unpack2 then
		return Unpack2 < Unpack
	end

	if v == v4 then
		return p2 < p
	end

	return v4 < v
end

function ClubDivisions.week(p: number?)
	return ((p or os.time()) + 259200) // 604800
end

function ClubDivisions.comma(p: number)
	local v = tostring((math.floor(p)))
	local v2

	if string.sub(v, 1, 1) == "-" then
		v = string.sub(v, 2)
		v2 = "-"
	else
		v2 = ""
	end

	repeat
		local v3
		v, v3 = string.gsub(v, "^(%d+)(%d%d%d)", "%1,%2")
	until v3 == 0

	return v2 .. v
end

return ClubDivisions