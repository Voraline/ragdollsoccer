local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("Shop")))

local Gifting = {
	PRODUCTS = {
		Small = 3724763465,
		Medium = 3724763499,
		Large = 3724763520,
		BestValue = 3724763542
	},
	FEATURED_PRODUCTS = {
		Hair = { Epic = 3733541734, Legendary = 3733541775, Mythic = 3733541816 },
		Hat = {
			Epic = 3733541854,
			Legendary = 3733541895,
			Mythic = 3733541920,
			Iconic = 3733845801
		},
		Face = { Epic = 3733542091, Iconic = 3733845816 },
		Emote = {
			Epic = 3733541951,
			Legendary = 3733541978,
			Mythic = 3733542008,
			Iconic = 3733845789
		},
		Expression = { Epic = 3733542023, Legendary = 3733542038, Mythic = 3733542062 }
	},
	FEATURED_PREFIX = "Featured",
	START = "GiftStart",
	SENT = "GiftSent",
	RECEIVED = "GiftReceived",
	CLOSED = "GiftPromptClosed",
	MESSAGE = "CoinGift",
	RESTRICTED = "GiftsRestricted"
}

local function commas(coins: number) -- 1 equivalent call inferred from this helper
	return (tostring((math.floor(coins))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

Gifting.commas = commas

local result = {}
local v = { "Epic", "Legendary", "Mythic", "Iconic" }
local v2 = {
	Hair = "Hairstyle",
	Hat = "Accessory",
	Face = "Face Accessory",
	Emote = "Emote",
	Expression = "Face"
}

for _, v3 in Shop.BUNDLES do
	local productId = Gifting.PRODUCTS[v3.key]

	if productId then
		table.insert(result, {
			key = v3.key,
			coins = v3.coins,
			bonus = v3.bonus,
			productId = productId,
			name = "Gift " .. commas(v3.coins) .. " Coins" -- inferred equivalent call
		})
	end
end

local Passes = ReplicatedStorage.Shared.Game:WaitForChild("Passes", 10)

if Passes and Passes:IsA("ModuleScript") then
	local success, result2 = pcall(require, Passes)

	if success and type(result2) == "table" and type(result2.list) == "function" then
		for _, v3 in result2.list() do
			table.insert(result, {
				key = v3.key,
				pass = v3.key,
				coins = 0,
				productId = v3.giftId,
				name = "Gift " .. v3.name
			})
		end
	end
end

local PrivatePro = ReplicatedStorage.Shared.Game:WaitForChild("PrivatePro", 10)

if PrivatePro and PrivatePro:IsA("ModuleScript") then
	local success, result2 = pcall(require, PrivatePro)

	if success and type(result2) == "table" and type(result2.GIFT_KEY) == "string" then
		table.insert(result, {
			key = result2.GIFT_KEY,
			pass = result2.GIFT_KEY,
			coins = 0,
			productId = tonumber(result2.GIFT_ID) or 0,
			name = "Gift " .. tostring(result2.PASS_NAME),
			card = true,
			title = result2.GIFT_TITLE
		})
	end
end

for _, kind in { "Hair", "Hat", "Face", "Emote", "Expression" } do
	local v3 = Gifting.FEATURED_PRODUCTS[kind]

	for _, rarity in v do
		local productId = v3 and v3[rarity]

		if productId then
			table.insert(result, {
				key = Gifting.FEATURED_PREFIX .. kind .. rarity,
				item = { kind = kind, rarity = rarity },
				coins = 0,
				productId = productId,
				name = "Gift Featured " .. rarity .. " " .. v2[kind]
			})
		end
	end
end

function Gifting.featuredKey(p: string, p2: string)
	local v3 = Gifting.FEATURED_PRODUCTS[p]

	if v3 and v3[p2] then
		return Gifting.FEATURED_PREFIX .. p .. p2
	end

	return nil
end

function Gifting.gifts()
	return result
end

function Gifting.gift(p)
	for _, v3 in result do
		if v3.key == p then
			return v3
		end
	end

	return nil
end

function Gifting.giftOf(value)
	if type(value) ~= "number" or value == 0 then
		return nil
	end

	for _, v3 in result do
		if v3.productId == value then
			return v3
		end
	end

	return nil
end

return Gifting