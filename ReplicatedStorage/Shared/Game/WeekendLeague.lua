local WeekendLeague = {}
WeekendLeague.FIRST_START = 1795798800
WeekendLeague.LENGTH = 198000
WeekendLeague.EVERY = 604800
WeekendLeague.FINAL_AFTER = 7200
WeekendLeague.MATCHES = 15
WeekendLeague.WIN = 3
WeekendLeague.DRAW = 1
WeekendLeague.LOSS = 0
WeekendLeague.SHOWN = 50
WeekendLeague.TIERS = {
	{ top = 1, bank = 5000, player = 2500 },
	{ top = 5, bank = 2500, player = 1500 },
	{ top = 10, bank = 1000, player = 1000 },
	{ top = 50, bank = 500, player = 500 }
}
WeekendLeague.KIT_TOP = 1
WeekendLeague.EMOTE_TOP = 5
WeekendLeague.EMOTE = "TrophyLift"
WeekendLeague.KITS = { "royal", "victory", "glory", "elite", "empire" }
WeekendLeague.KIT = "royal"

function WeekendLeague.kitFor(p)
	local v = math.max(1, (math.floor(tonumber(p) or 1)))
	return WeekendLeague.KITS[(v - 1) % #WeekendLeague.KITS + 1]
end

WeekendLeague.ATTR = "WeekendLeague"

WeekendLeague.VIEW = "league"
WeekendLeague.WINNERS = "leagueWinners"

WeekendLeague.REWARD = "WeekendLeagueReward"

WeekendLeague.ATTR = "WeekendLeague"
WeekendLeague.SIDE = { Blue = "WeekendLeagueBlue", Red = "WeekendLeagueRed" }

WeekendLeague.RESULT = { Blue = "WeekendLeagueBlueResult", Red = "WeekendLeagueRedResult" }

function WeekendLeague.points(value: number?, value2: number?, value3: number?)
	return WeekendLeague.WIN * (value or 0) + WeekendLeague.DRAW * (value2 or 0) + WeekendLeague.LOSS * (value3 or 0)
end

function WeekendLeague.counts(data, p: number?): boolean
	local v = p or WeekendLeague.MATCHES

	if type(data) ~= "table" then
		return true
	end

	if (tonumber(data.p) or 0) < v then
		return true
	elseif (tonumber(data.d) or 0) == 0 then
		return (tonumber(data.l) or 0) == 0
	else
		return false
	end
end

function WeekendLeague.state(p, p2: number?): string
	local v = p2 or WeekendLeague.MATCHES

	if (type(p) == "table" and tonumber(p.p) or 0) < v then
		return "on"
	end

	return if WeekendLeague.counts(p, v) then "run" else "done"
end

function WeekendLeague.weekend(data, p: number)
	local starts = data.starts + (p - 1) * data.every
	local ends = starts + data.length
	local v = {
		n = p,
		no = (data.no or 1) + p - 1,
		wk = tostring(starts),
		starts = starts,
		ends = ends,
		finalAt = ends + data.final,
		nextStarts = 0
	}
	local nextStarts

	if data.every > 0 then
		nextStarts = starts + data.every
	end

	v.nextStarts = nextStarts
	return v
end

function WeekendLeague.schedule(p, p2: number)
	local v = not (p.starts <= p2 and p.every > 0) and 1 or math.floor((p2 - p.starts) / p.every) + 1

	local weekend = WeekendLeague.weekend(p, v)
	weekend.phase = p2 < weekend.starts and "soon"
		or p2 < weekend.ends and "live"
		or p2 < weekend.finalAt and "closing"
		or "final"
	return weekend
end

function WeekendLeague.liveAt(p, p2: number)
	local v = WeekendLeague.schedule(p, p2)
	return if v.phase == "live" then v else nil
end

function WeekendLeague.pack(p: number, p2: number, p3: number, p4: number?, p5: number)
	local v = math.clamp(math.floor(p2 - p3) + 500000, 0, 999999)
	local v2 = math.clamp(math.floor((p4 or p5) - p5), 0, 999999)
	return math.max(0, (math.floor(p))) * 1000000000000 + v * 1000000 + (999999 - v2)
end

function WeekendLeague.sort(list)
	table.sort(list, function(a, b): boolean
		local pts = tonumber(a.pts) or 0
		local pts2 = tonumber(b.pts) or 0

		if pts ~= pts2 then
			return pts2 < pts
		end

		local v = (tonumber(a.gf) or 0) - (tonumber(a.ga) or 0)
		local v2 = (tonumber(b.gf) or 0) - (tonumber(b.ga) or 0)

		if v ~= v2 then
			return v2 < v
		end

		local at = tonumber(a.at) or 1e999
		local at2 = tonumber(b.at) or 1e999

		if at == at2 then
			return tostring(a.id) < tostring(b.id)
		end

		return at < at2
	end)
end

function WeekendLeague.tierOf(p: number, p2)
	for k, v in p2 or WeekendLeague.TIERS do
		if p <= v.top then
			return k
		end
	end

	return nil
end

function WeekendLeague.ordinal(p: number)
	local v = p % 100
	local v2

	if v < 11 or v > 13 then
		local v3 = p % 10

		if v3 == 1 then
			v2 = "ST"
		elseif v3 == 2 then
			v2 = "ND"
		else
			v2 = if v3 == 3 then "RD" else "TH"
		end
	else
		v2 = "TH"
	end

	return tostring(p) .. v2
end

function WeekendLeague.comma(p: number)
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

return WeekendLeague