local Quests = {
	["ATTR"] = nil,
	ATTR = "Quests",
	CLAIM = "QuestClaim",
	PER_DAY = 3,
	DAY = 86400,
	REWARDS = { Onboarding = 75, Easy = 15, Medium = 35, Hard = 60 },
	LIST = {
		Club = {
			text = "Join or create a club",
			count = "club",
			goal = 1,
			tier = "Onboarding",
			reward = 110
		},
		Pack = { text = "Open a pack", count = "packs", goal = 1, tier = "Onboarding" },
		Boots = {
			text = "Change the color of your boots",
			count = "boots",
			goal = 1,
			tier = "Onboarding"
		},
		FirstGoals = { text = "Score 3 goals", count = "goals", goal = 3, tier = "Onboarding" },
		FirstPasses = {
			text = "Complete 5 passes",
			count = "passes",
			goal = 5,
			tier = "Onboarding"
		},
		FirstMatch = { text = "Finish a match", count = "matches", goal = 1, tier = "Onboarding" },
		FirstWin = { text = "Win a match", count = "wins", goal = 1, tier = "Onboarding" },
		FirstTackles = { text = "Make 3 tackles", count = "tackles", goal = 3, tier = "Onboarding" },
		FirstPro = {
			text = "Play a match in a Pro server",
			count = "proMatches",
			goal = 1,
			tier = "Onboarding"
		},
		Goals2 = { text = "Score 2 goals", count = "goals", goal = 2, tier = "Easy" },
		Passes8 = { text = "Complete 8 passes", count = "passes", goal = 8, tier = "Easy" },
		Tackles3 = { text = "Make 3 tackles", count = "tackles", goal = 3, tier = "Easy" },
		Assist1 = { text = "Get an assist", count = "assists", goal = 1, tier = "Easy" },
		OnTarget4 = {
			text = "Hit the target with 4 shots",
			count = "onTarget",
			goal = 4,
			tier = "Easy"
		},
		Dribbles2 = { text = "Dribble past 2 players", count = "dribbles", goal = 2, tier = "Easy" },
		Match1 = { text = "Finish a match", count = "matches", goal = 1, tier = "Easy" },
		Goals5 = { text = "Score 5 goals", count = "goals", goal = 5, tier = "Medium" },
		Assists3 = { text = "Get 3 assists", count = "assists", goal = 3, tier = "Medium" },
		Tackles8 = { text = "Make 8 tackles", count = "tackles", goal = 8, tier = "Medium" },
		Passes20 = { text = "Complete 20 passes", count = "passes", goal = 20, tier = "Medium" },
		Win1 = { text = "Win a match", count = "wins", goal = 1, tier = "Medium" },
		Dribbles5 = {
			text = "Dribble past 5 players",
			count = "dribbles",
			goal = 5,
			tier = "Medium"
		},
		Rating8 = {
			text = "Get a match rating of 8 or more",
			count = "rating8",
			goal = 1,
			tier = "Medium"
		},
		ProGoals3 = {
			text = "Score 3 goals in a Pro server",
			count = "proGoals",
			goal = 3,
			tier = "Hard"
		},
		ClubWin = {
			text = "Win a club match",
			count = "clubWins",
			goal = 1,
			tier = "Hard",
			club = true
		},
		HeaderGoal = {
			text = "Score a header goal",
			count = "headerGoals",
			goal = 1,
			tier = "Hard"
		},
		VolleyGoal = { text = "Score a volley", count = "volleyGoals", goal = 1, tier = "Hard" },
		LongGoal = {
			text = "Score from outside the box",
			count = "longGoals",
			goal = 1,
			tier = "Hard"
		},
		HatTrick = {
			text = "Score a hat-trick in one match",
			count = "hatTricks",
			goal = 1,
			tier = "Hard"
		},
		Wins2 = { text = "Win 2 matches", count = "wins", goal = 2, tier = "Hard" },
		CleanSheet = {
			text = "Keep a clean sheet in goal",
			count = "cleanSheets",
			goal = 1,
			tier = "Hard"
		}
	},
	ONBOARDING = {
		"Club",
		"Pack",
		"Boots",
		"FirstGoals",
		"FirstPasses",
		"FirstMatch",
		"FirstWin",
		"FirstTackles",
		"FirstPro"
	},
	TIERS = { "Easy", "Medium", "Hard" }
}

function Quests.day(p: number)
	local v = math.floor(p / Quests.DAY)
	return v, (v + 1) * Quests.DAY
end

function Quests.rewardOf(p)
	return p.reward or Quests.REWARDS[p.tier] or 0
end

function Quests.ofTier(p: string)
	local result = {}

	for k, v in Quests.LIST do
		if v.tier == p then
			table.insert(result, k)
		end
	end

	table.sort(result)
	return result
end

return Quests