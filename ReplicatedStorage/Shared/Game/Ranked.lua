local Ranked = {}

Ranked.TIERS = { "BRONZE", "SILVER", "GOLD", "DIAMOND" }
Ranked.LEVELS = 3
Ranked.LEGEND = #Ranked.TIERS * Ranked.LEVELS + 1
Ranked.START = 1
Ranked.RUN = 6
Ranked.UP_WINS = 4
Ranked.HOLD_WINS = 3
Ranked.UNLOCK = 10
Ranked.UNLOCK_GOALS = 10
Ranked.UNLOCK_ASSISTS = 5
Ranked.SEASON1_END = 1800378000
Ranked.SEASON_DAY = 19
Ranked.SEASON_HOUR = 17
Ranked.BOARD_SIZE = 100
Ranked.KEEPER_LINE = "You may play with a bot goalkeeper if there are not enough goalkeepers in the queue."

Ranked.REWARDS = {
	[2] = { coins = 250 },
	[3] = { coins = 500, card = "Spotlight" },
	[4] = { coins = 1000, card = "Prism" }
}

Ranked.REWARDS_EACH_SEASON = true
Ranked.SHOW_MAX = 4

Ranked.MODES = { "4v4", "8v8" }
Ranked.SIZE = { ["4v4"] = 4, ["8v8"] = 8 }
Ranked.PARTY_SIZE = { ["4v4"] = 4, ["8v8"] = 8 }
Ranked.PARTY_MAX = 8

function Ranked.partyCap(value: string?)
	return Ranked.PARTY_SIZE[value or "4v4"] or 4
end

Ranked.POSITIONS = { "Outfield", "Keeper", "Either" }

Ranked.ASK = "RankedAsk"
Ranked.STATE = "RankedState"
Ranked.INVITE = "RankedInvite"
Ranked.RESULT = "RankedResult"

Ranked.ON_ATTR = "RankedOn"
Ranked.NEW_ATTR = "RankedNewUntil"
Ranked.SEASON_ATTR = "RankedSeason"
Ranked.SEASON_END_ATTR = "RankedSeasonEnd"

Ranked.MATCH_ATTR = "RankedMatch"

Ranked.TEST_ON = "RankedTest"
Ranked.TEST_RIVALS = "RankedTestRivals"
Ranked.TEST_UNLOCK = "RankedTestUnlock"

function Ranked.name(p: number?)
	local v = math.clamp(math.floor(tonumber(p) or Ranked.START), 1, Ranked.LEGEND)

	if Ranked.LEGEND <= v then
		return "LEGEND"
	end

	local v2 = (v - 1) // Ranked.LEVELS + 1
	local v3 = Ranked.LEVELS - (v - 1) % Ranked.LEVELS
	return Ranked.TIERS[v2] .. " " .. v3
end

function Ranked.tierOf(p: number?)
	local v = math.clamp(math.floor(tonumber(p) or Ranked.START), 1, Ranked.LEGEND)

	if Ranked.LEGEND <= v then
		return #Ranked.TIERS + 1, 0
	end

	return (v - 1) // Ranked.LEVELS + 1, Ranked.LEVELS - (v - 1) % Ranked.LEVELS
end

function Ranked.tierStart(p: number)
	return (math.clamp(math.floor(p), 1, #Ranked.TIERS + 1) - 1) * Ranked.LEVELS + 1
end

function Ranked.clean(data)
	local v = Ranked.START
	local v2, v3

	if type(data) == "table" then
		v = math.clamp(math.floor(tonumber(data.r) or Ranked.START), 1, Ranked.LEGEND)
		v2 = math.clamp(math.floor(tonumber(data.n) or 0), 0, Ranked.RUN - 1)
		v3 = math.clamp(math.floor(tonumber(data.w) or 0), 0, v2)
	else
		v3 = 0
		v2 = 0
	end

	return { r = v, w = v3, n = v2 }
end

function Ranked.after(p, flag: boolean)
	local v = Ranked.clean(p)
	local v2 = v.w + (flag and 1 or 0)
	local v3 = v.n + 1
	local v4 = v3 - v2

	if Ranked.UP_WINS <= v2 and v.r < Ranked.LEGEND then
		return {
			r = v.r + 1,
			w = 0,
			n = 0
		}, "up"
	end

	if Ranked.RUN - Ranked.HOLD_WINS + 1 <= v4 then
		if v.r > 1 then
			return {
				r = v.r - 1,
				w = 0,
				n = 0
			}, "down"
		end

		return { r = v.r, w = 0, n = 0 }, "hold"
	elseif Ranked.RUN <= v3 then
		return { r = v.r, w = 0, n = 0 }, "hold"
	else
		return { r = v.r, w = v2, n = v3 }, nil
	end
end

local function daysFromCivil(p: number, p2: number, SEASON_DAY: number) -- 1 equivalent call inferred from this helper
	local v = p - (p2 <= 2 and 1 or 0)
	local v2

	if v >= 0 then
		v2 = v
	else
		v2 = v - 399
	end

	local v3 = v2 // 400
	local v4 = v - v3 * 400
	local v5 = ((p2 + 9) % 12 * 153 + 2) // 5 + SEASON_DAY - 1
	local v6 = v4 * 365 + v4 // 4 - v4 // 100 + v5
	return v3 * 146097 + v6 - 719468
end

function Ranked.seasonEnd(p: number)
	if p <= 1 then
		return Ranked.SEASON1_END
	end

	local v = p - 1
	return daysFromCivil(v // 12 + 2027, v % 12 + 1, Ranked.SEASON_DAY) * 86400 + Ranked.SEASON_HOUR * 3600 -- inferred equivalent call
end

function Ranked.seasonAt(p: number?)
	local v = p or os.time()

	local v2 = Ranked.seasonEnd(1)
	local v3 = 1

	while v2 <= v and v3 < 10000 do
		v3 += 1
		v2 = Ranked.seasonEnd(v3)
	end

	return v3, v2
end

function Ranked.boardScore(p: number, p2: number)
	return math.clamp(math.floor(p), 1, Ranked.LEGEND) * 10000 + math.clamp(math.floor(p2), 0, 9999)
end

function Ranked.fromScore(p: number)
	return math.clamp(math.floor(p / 10000), 1, Ranked.LEGEND), math.floor(p) % 10000
end

function Ranked.isOn(): boolean
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	return ReplicatedStorage:GetAttribute(Ranked.ON_ATTR) == true
end

function Ranked.headshot(p: number)
	return string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", p)
end

return Ranked