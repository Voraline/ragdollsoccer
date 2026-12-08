local MatchPack = {
	["READY"] = nil,
	READY = "MatchPackReady",
	OPEN = "MatchPackOpen",
	OPENED = "MatchPackOpened",
	OFFERED = "MatchPackOffered",
	FRAME = "MatchPack",
	PACK = "Match",
	SKIN = { design = "Match", rarity = "Turf" },
	ODDS = {
		{ key = "Coins5", chance = 50, coins = 5, rarity = "Common" },
		{ key = "Coins10", chance = 30, coins = 10, rarity = "Rare" },
		{ key = "Coins25", chance = 14, coins = 25, rarity = "Epic" },
		{ key = "Coins50", chance = 4, coins = 50, rarity = "Legendary" },
		{ key = "Face", chance = 0.5, pack = "Face" },
		{ key = "Hair", chance = 0.5, pack = "Hair" },
		{ key = "Accessory", chance = 0.5, pack = "Accessory" },
		{ key = "Emote", chance = 0.5, pack = "Emote" }
	}
}

function MatchPack.sides()
	local total = 0
	local total2 = 0

	for _, v in MatchPack.ODDS do
		if v.coins then
			total += v.chance
		else
			total2 += v.chance
		end
	end

	return total, total2
end

function MatchPack.coinRange()
	local minCoins = 1e999
	local maxCoins = 0

	for _, v in MatchPack.ODDS do
		if not v.coins then
			continue
		end

		minCoins = math.min(minCoins, v.coins)
		maxCoins = math.max(maxCoins, v.coins)
	end

	return not (maxCoins > 0) and 0 or minCoins, maxCoins
end

return MatchPack