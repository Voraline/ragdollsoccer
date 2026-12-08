local DailyPack = {
	PRODUCT_ID = 3727797402,
	OPENED = "DailyPackOpened",
	BUY = "DailyPackBuy",
	DAY = "DailyPackDay",
	ZONE = "DailyPackZone",
	PACK = "Daily",
	SKIN = { design = "Daily", rarity = "SkyGold" },
	RESTRICTED_COINS = 50,
	COIN_PRICE = 125,
	SPENT_COINS = 50,
	ODDS = {
		{ key = "Coins50", chance = 60, coins = 50, rarity = "Common" },
		{ key = "Coins100", chance = 20, coins = 100, rarity = "Rare" },
		{ key = "Coins250", chance = 6, coins = 250, rarity = "Epic" },
		{ key = "Coins1000", chance = 2, coins = 1000, rarity = "Legendary" },
		{ key = "Face", chance = 3, pack = "Face" },
		{ key = "Hair", chance = 3, pack = "Hair" },
		{ key = "Accessory", chance = 3, pack = "Accessory" },
		{ key = "Emote", chance = 3, pack = "Emote" }
	}
}

function DailyPack.sides()
	local total = 0
	local total2 = 0

	for _, v in DailyPack.ODDS do
		if v.coins then
			total += v.chance
		else
			total2 += v.chance
		end
	end

	return total, total2
end

function DailyPack.today(p: number)
	local v = math.floor(p / 86400)
	return v, (v + 1) * 86400
end

function DailyPack.countdown(p: number)
	local v = math.max(0, (math.floor(p)))
	local v2 = v // 3600
	local v3 = v % 3600 // 60

	if v2 > 0 then
		return string.format("%dH %dM", v2, v3)
	end

	if v3 > 0 then
		return string.format("%dM", v3)
	end

	return string.format("%dS", v)
end

local v = {
	[50] = { 3 },
	[100] = { 4, 2 },
	[250] = { 5, 3, 2 },
	[1000] = { 7, 5, 4, 3 }
}

local function coinPart(childName: string) -- 2 equivalent calls inferred from this helper
	local part = script:FindFirstChild(childName)

	if not (part and part:IsA("BasePart")) then
		return nil
	end

	local clone = part:Clone()
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = true
	return clone
end

function DailyPack.coinPile(p: number)
	local coin = coinPart("Coin") -- inferred equivalent call

	if not coin then
		return nil
	end

	local coinPile = Instance.new("Model")
	coinPile.Name = "CoinPile"
	local v2 = v[p]

	if not v2 then
		local v3 = 0

		for k in v do
			if k <= p and v3 < k then
				v3 = k
			end
		end

		v2 = v[v3] or v[50]
	end

	local random = Random.new(p)

	local v3 = {
		Vector2.new(-1.1, 0.5),
		Vector2.new(1.1, 0.55),
		Vector2.new(-0.55, 1.5),
		Vector2.new(0.6, 1.55)
	}

	for k, v4 in v2 do
		local v5 = v3[k] or v3[#v3]

		for i = 1, v4 do
			local clone = coinPart("CoinLow") -- inferred equivalent call

			if not clone then
				local coin2 = script:FindFirstChild("Coin")

				if coin2 and coin2:IsA("BasePart") then
					clone = coin2:Clone()
					clone.Anchored = true
					clone.CanCollide = false
					clone.CanQuery = false
					clone.CanTouch = false
					clone.CastShadow = true
				else
					clone = nil
				end
			end

			if not clone then
				break
			end

			local vector3 = Vector3.new(random:NextNumber(-0.05, 0.05), 0, random:NextNumber(-0.05, 0.05))
			clone.CFrame = CFrame.new(Vector3.new(v5.X, (i - 1) * 0.27 * 1.02 + 0.135, v5.Y) + vector3) * CFrame.Angles(
				math.rad(90 + random:NextNumber(-3, 3)),
				math.rad((random:NextNumber(-3, 3))),
				random:NextNumber(0, 6.283185307179586)
			)
			clone.Name = "Stack" .. k .. "_" .. i
			clone.Parent = coinPile
		end
	end

	coin.CFrame = CFrame.new(0, 1.02, -0.35) * CFrame.Angles(0.08726646259971647, 0, 0)
	coin.Name = "Coin"
	coin.Parent = coinPile
	local boundingBox, _ = coinPile:GetBoundingBox()
	coinPile.WorldPivot = CFrame.new(boundingBox.Position)
	return coinPile
end

return DailyPack