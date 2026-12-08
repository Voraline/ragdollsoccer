local HttpService = game:GetService("HttpService")

local v = {}
v.ATTR = "Career"
v.RECENT = 15
v.MIN_RATED = 60
v.KEEP = 45
v.COUNTS = {
	"Matches",
	"Shots",
	"OnTarget",
	"Passes",
	"PassTries",
	"Dribbles",
	"Tackles",
	"OwnGoals",
	"Saves",
	"Conceded",
	"KeeperMatches",
	"CleanSheets",
	"Rated",
	"RatingSum",
	"Best",
	"Potm",
	"RatedDiscount"
}

v.FROM_ROW = {
	Shots = "shots",
	OnTarget = "onTarget",
	Passes = "passes",
	PassTries = "passTries",
	Dribbles = "dribbles",
	Tackles = "tackles",
	OwnGoals = "ownGoals",
	Saves = "saves",
	Conceded = "conceded"
}

v.ROLES = { "GK", "DEF", "MID", "FWD" }
v.DEPTH = { DEF = 0.36, MID = 0.5 }

function v.roleOf(flag: boolean, value: number?, value2: number?): string
	if flag then
		return "GK"
	end

	if type(value) ~= "number" or type(value2) ~= "number" or value2 <= 0 then
		return "MID"
	end

	local v2 = value / value2

	if v2 < v.DEPTH.DEF then
		return "DEF"
	end

	return if v2 < v.DEPTH.MID then "MID" else "FWD"
end

v.TIERS = {
	{ name = "Diamond", min = 95 },
	{ name = "Gold", min = 75 },
	{ name = "Silver", min = 50 },
	{ name = "Bronze", min = -1e999 }
}

function v.tierOf(value: number?)
	if type(value) ~= "number" then
		return "Bronze"
	end

	for _, v2 in v.TIERS do
		if v2.min <= value then
			return v2.name
		end
	end

	return "Bronze"
end

v.RADAR = {
	{ key = "Finishing", label = "FINISHING" },
	{ key = "Creating", label = "CREATING" },
	{ key = "Dribbling", label = "DRIBBLING" },
	{ key = "Defending", label = "DEFENDING" },
	{ key = "Keeping", label = "KEEPING" },
	{ key = "Winning", label = "WINNING" }
}

v.FULL = {
	GOALS = 1.5,
	ASSISTS = 1,
	PASSES = 12,
	DRIBBLES = 3,
	TACKLES = 4,
	SAVES = 5
}

local function num(p, p2: string) -- 29 equivalent calls inferred from this helper
	local selected

	if type(p) == "table" then
		selected = p[p2]
	end

	if type(selected) == "number" and selected == selected then
		return selected
	end

	return 0
end

local function share(p: number, p2: number) -- 4 equivalent calls inferred from this helper
	if p2 > 0 then
		return (math.clamp(p / p2, 0, 1))
	end

	return nil
end

local function corner(p: number) -- 6 equivalent calls inferred from this helper
	return (math.clamp(math.floor(p * 100 + 0.5), 0, 99))
end

function v.weightOf(p: number, value: number?, p2: number?)
	if p2 == nil or p2 <= p or type(value) ~= "number" or value ~= value then
		return 1
	end

	return (math.clamp(math.floor(value * 1000 + 0.5) / 1000, 0.001, 1))
end

function v.weightsOf(p)
	local v2 = (type(p) ~= "table" or type(p.Ratings) ~= "table") and {} or p.Ratings
	local v3 = (type(p) ~= "table" or type(p.Weights) ~= "table") and {} or p.Weights
	local v4 = num(p, "Rated") - #v2 -- inferred equivalent call
	local result = table.create(#v2)

	for i = 1, #v2 do
		local v5 = v3[tostring(v4 + i)]
		result[i] = (type(v5) ~= "number" or not (v5 > 0 and v5 <= 1)) and 1 or v5
	end

	return result
end

function v.recent(p)
	local v2 = (type(p) ~= "table" or type(p.Ratings) ~= "table") and {} or p.Ratings
	local weights = v.weightsOf(p)
	local total = 0
	local total2 = 0

	for i = #v2, 1, -1 do
		local v3 = v2[i]

		if not (type(v3) == "number" and v3 == v3) then
			continue
		end

		local v4 = math.min(weights[i], v.RECENT - total)
		total2 += v3 * v4
		total += v4

		if v.RECENT - 1e-6 <= total then
			break
		end
	end

	if total > 0 then
		return total2 / total
	end

	return nil
end

function v.read(value)
	local v2 = {}

	if type(value) == "string" and value ~= "" then
		local success, result = pcall(HttpService.JSONDecode, HttpService, value)

		if success and type(result) == "table" then
			v2 = result
		end
	end

	local full = v.FULL
	local matches = num(v2, "Rounds") -- inferred equivalent call
	local v3 = num(v2, "Matches") -- inferred equivalent call
	local v4 = num(v2, "Rated") -- inferred equivalent call
	local v5 = v4 - num(v2, "RatedDiscount") -- inferred equivalent call
	local avg

	if v4 > 0 and v5 > 0 then
		avg = math.floor(num(v2, "RatingSum") / v5 * 10 + 0.5) / 10 -- inferred equivalent call
	end

	local ratings = {}

	if type(v2.Ratings) == "table" then
		for _, rating in v2.Ratings do
			if type(rating) == "number" then
				table.insert(ratings, rating)
			end
		end
	end

	local recent = v.recent(v2)
	local overall

	if recent then
		overall = math.floor(recent * 10 + 0.5)
	end

	local position = nil
	local v6 = 0

	if type(v2.Roles) == "table" then
		for _, v7 in v.ROLES do
			local v8 = num(v2.Roles, v7) -- inferred equivalent call

			if not (v8 > 0 and v6 <= v8) then
				continue
			end

			position = v7
			v6 = v8
		end
	end

	local goals = num(v2, "Goals") -- inferred equivalent call
	local assists = num(v2, "Assists") -- inferred equivalent call
	local wins = num(v2, "Wins") -- inferred equivalent call
	local saves = num(v2, "Saves") -- inferred equivalent call
	local v7 = num(v2, "Conceded") -- inferred equivalent call
	local keeperMatches = num(v2, "KeeperMatches") -- inferred equivalent call
	local onTargetRate = share(num(v2, "OnTarget"), num(v2, "Shots")) -- inferred equivalent call
	local passAccuracy = share(num(v2, "Passes"), num(v2, "PassTries")) -- inferred equivalent call
	local savePct = share(saves, saves + v7) -- inferred equivalent call
	local winRate = share(wins, matches) -- inferred equivalent call

	local function fn(p: number, p2: number, p3: number) -- 6 equivalent calls inferred from this helper
		if p2 > 0 then
			return (math.clamp(p / p2 / p3, 0, 1))
		end

		return 0
	end
	local v8 = corner(0.6 * fn(goals, matches, full.GOALS) + 0.4 * (onTargetRate or 0)) -- inferred equivalent call
	local v9 = corner(0.5 * fn(assists, matches, full.ASSISTS) + 0.3 * (passAccuracy or 0) + 0.2 * fn(num(v2, "Passes"), v3, full.PASSES)) -- inferred equivalent call
	local v10 = corner(fn(num(v2, "Dribbles"), v3, full.DRIBBLES)) -- inferred equivalent call
	local v11 = corner(fn(num(v2, "Tackles"), v3, full.TACKLES)) -- inferred equivalent call
	local v12

	if keeperMatches > 0 then
		v12 = corner(0.7 * (savePct or 0) + 0.3 * fn(saves, keeperMatches, full.SAVES)) -- inferred equivalent call
	else
		v12 = 0
	end

	local radar = {
		v8,
		v9,
		v10,
		v11,
		v12,
		corner(winRate or 0) -- inferred equivalent call
	}

	local v13 = {
		matches = matches,
		goals = goals,
		assists = assists,
		wins = wins,
		winRate = winRate,
		timePlayed = num(v2, "TimePlayed"), -- inferred equivalent call
		avg = avg,
		overall = overall,
		recentAvg = 0,
		tier = 0,
		best = 0,
		potm = 0,
		ratings = 0,
		position = 0,
		shots = 0,
		onTargetRate = 0,
		dribbles = 0,
		passes = 0,
		passAccuracy = 0,
		tackles = 0,
		ownGoals = 0,
		saves = 0,
		savePct = 0,
		cleanSheets = 0,
		keeperMatches = 0,
		radar = 0
	}
	local recentAvg

	if overall then
		recentAvg = overall / 10
	end

	v13.recentAvg = recentAvg
	v13.tier = v.tierOf(overall)
	local best

	if v4 > 0 then
		best = num(v2, "Best") -- inferred equivalent call
	end

	v13.best = best
	v13.potm = num(v2, "Potm") -- inferred equivalent call
	v13.ratings = ratings
	v13.position = position
	v13.shots = num(v2, "Shots") -- inferred equivalent call
	v13.onTargetRate = onTargetRate
	v13.dribbles = num(v2, "Dribbles") -- inferred equivalent call
	v13.passes = num(v2, "Passes") -- inferred equivalent call
	v13.passAccuracy = passAccuracy
	v13.tackles = num(v2, "Tackles") -- inferred equivalent call
	v13.ownGoals = num(v2, "OwnGoals") -- inferred equivalent call
	v13.saves = saves
	v13.savePct = savePct
	v13.cleanSheets = num(v2, "CleanSheets") -- inferred equivalent call
	v13.keeperMatches = keeperMatches
	v13.radar = radar
	return v13
end

return table.freeze(v)