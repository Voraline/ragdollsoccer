local Shop = {}
Shop.LOAD = "ShopLoad"
Shop.OPEN_PACK = "ShopOpenPack"
Shop.BUY_DAILY = "ShopBuyDaily"
Shop.OWNED = "ShopOwned"
Shop.PACK_BOUGHT = "ShopPackBought"
Shop.RESTRICTED = "PaidRandomItemsRestricted"
Shop.KINDS = { "Hair", "Hat", "Face", "Emote", "Expression" }

Shop.RARITIES = {
	{
		name = "Common",
		chance = 55,
		color = Color3.fromRGB(168, 176, 186),
		refund = 40,
		daily = 375
	},
	{
		name = "Rare",
		chance = 28,
		color = Color3.fromRGB(30, 128, 255),
		refund = 80,
		daily = 750
	},
	{
		name = "Epic",
		chance = 12,
		color = Color3.fromRGB(168, 64, 255),
		refund = 160,
		daily = 1500
	},
	{
		name = "Legendary",
		chance = 4.5,
		color = Color3.fromRGB(255, 184, 28),
		refund = 400,
		daily = 3125
	},
	{
		name = "Mythic",
		chance = 0.5,
		color = Color3.fromRGB(255, 38, 64),
		refund = 1500,
		daily = 7500
	},
	{
		name = "Iconic",
		chance = 0.1,
		color = Color3.fromRGB(16, 16, 19),
		refund = 5000,
		daily = 15000,
		from = "Common",
		exclusive = true,
		text = Color3.fromRGB(255, 255, 255)
	}
}

local function list(kind: string, p)
	local result = {}

	for _, v in Shop.RARITIES do
		for _, name in p[v.name] or {} do
			table.insert(result, { kind = kind, name = name, rarity = v.name })
		end
	end

	return result
end

local function accessories()
	local v = list("Hat", {
		Common = { "Beanie", "Headband", "BaseballCap", "Bandana", "Glasses" },
		Rare = { "BucketHat", "Shades", "Mustache", "Headphones" },
		Epic = { "SportShades", "CowboyHat", "EyePatch", "TopHat" },
		Legendary = { "VikingHelmet", "Halo" },
		Mythic = { "Crown" },
		Iconic = { "ObsidianCrown", "NightfallHorns", "AmethystHorns", "FrostHorns", "CarbonMask" }
	})
	local v2 = {
		Glasses = true,
		Shades = true,
		Mustache = true,
		SportShades = true,
		EyePatch = true,
		CarbonMask = true
	}

	for _, v3 in v do
		if v2[v3.name] then
			v3.kind = "Face"
		end
	end

	return v
end

Shop.PACKS = {
	{
		key = "Accessory",
		title = "ACCESSORY PACK",
		desc = "One random hat or face accessory",
		skin = { "Echo", "Epic" },
		price1 = 500,
		price5 = 2250,
		items = accessories()
	},
	{
		key = "Hair",
		title = "HAIR PACK",
		desc = "One random hairstyle",
		skin = { "VelocityHair", "Mythic" },
		price1 = 500,
		price5 = 2250,
		items = list("Hair", {
			Common = { "BuzzCut", "FrenchCrop", "SlickBack", "Bob" },
			Rare = { "Quiff", "CurlyTop", "Spiky", "Ponytail", "CombOver", "MiddlePart" },
			Epic = { "ManBun", "LongWaves", "Afro", "Edgar", "LongBangs" },
			Legendary = { "Dreadlocks", "HighPonytail", "Wonderkid" },
			Mythic = { "Mohawk" }
		})
	},
	{
		key = "Emote",
		title = "EMOTE PACK",
		desc = "One random emote",
		skin = { "PitchEmote", "Rare" },
		price1 = 500,
		price5 = 2250,
		items = list("Emote", {
			Common = { "Shrug", "DefaultDance", "Sleep", "Dab" },
			Rare = { "Photo", "Floss", "RideThePony", "Cold", "TheWave", "ChaCha", "HeelClick" },
			Epic = { "StirThePot", "Swagger", "Yoga", "Meditate", "AirGuitar" },
			Legendary = { "Silencer", "Knockout", "Sniper", "Worm" },
			Mythic = { "Siuuu", "SkyPoint" },
			Iconic = { "Backflip", "BellyFlop" }
		})
	},
	{
		key = "Face",
		title = "FACE PACK",
		desc = "One random face",
		skin = { "Smiley", "Mint" },
		price1 = 500,
		price5 = 2250,
		items = list("Expression", {
			Common = {
				"Grin",
				"Wink",
				"Joyful",
				"Chill",
				"Surprised",
				"Focused",
				"Sleepy",
				"Cheeky",
				"Shy",
				"Grumpy",
				"Freckles",
				"Content"
			},
			Rare = {
				"Starstruck",
				"Lovestruck",
				"Sparkly",
				"Laughing",
				"Nervous",
				"Teary",
				"Furious",
				"Dizzy",
				"Kitty",
				"Goofy"
			},
			Epic = {
				"Rosy",
				"Scarred",
				"Vampire",
				"Jester",
				"Panda",
				"Tiger",
				"Zombie",
				"Overjoyed"
			},
			Legendary = { "Inferno", "Oni", "Cyborg", "Skull" },
			Mythic = { "Galaxy", "Storm" }
		})
	}
}

Shop.BUNDLES = {
	{ key = "Small", coins = 1000, productId = 3722840094 },
	{ key = "Medium", coins = 2750, productId = 3722840101, bonus = "+25% BONUS" },
	{ key = "Large", coins = 6000, productId = 3722840116, bonus = "+50% BONUS" },
	{ key = "BestValue", coins = 13000, productId = 3722840126, bonus = "+100% BONUS" }
}

Shop.OPEN_COUNTS = { 1, 5 }

Shop.PACK_PRODUCTS = {
	Accessory = {
		[1] = { productId = 3722840133 },
		[5] = { productId = 3722840146 }
	},
	Hair = {
		[1] = { productId = 3722840150 },
		[5] = { productId = 3722840154 }
	},
	Emote = {
		[1] = { productId = 3722840161 },
		[5] = { productId = 3722840165 }
	},
	Face = {
		[1] = { productId = 3722840171 },
		[5] = { productId = 3722840178 }
	}
}

Shop.RARITY_CONFIG = "rarityPacks"
Shop.RARITY_ON = "RarityPacksOn"
Shop.RARITY_SHARE = "RarityPacksShare"
Shop.RARITY_PLAYER = "RarityPacks"

Shop.RARITY_REFUNDS = {
	Common = 50,
	Rare = 120,
	Epic = 400,
	Legendary = 1000,
	Mythic = 2500,
	Iconic = 7500
}
Shop.CARD_KIND = "Card"

local function rarityItems(odds)
	local result = {}

	for _, v in Shop.RARITIES do
		if not ((odds[v.name] or 0) > 0) then
			continue
		end

		for _, v2 in Shop.PACKS do
			for _, item in v2.items do
				if item.rarity == v.name then
					table.insert(result, item)
				end
			end
		end
	end

	return result
end

Shop.RARITY_PACKS = {
	{
		key = "Regular",
		title = "REGULAR PACK",
		desc = "One random item or player card",
		skin = { "Volley", "Regular" },
		price1 = 500,
		price5 = 2250,
		odds = {
			Common = 55,
			Rare = 28,
			Epic = 12,
			Legendary = 4.5,
			Mythic = 0.5
		},
		items = {}
	},
	{
		key = "Premium",
		title = "PREMIUM PACK",
		desc = "Rare or better, boosted odds",
		skin = { "Crest", "Premium" },
		price1 = 1500,
		price5 = 6750,
		odds = {
			Rare = 55,
			Epic = 30,
			Legendary = 11,
			Mythic = 3.5,
			Iconic = 0.5
		},
		items = {}
	},
	{
		key = "Iconic",
		title = "ICONIC PACK",
		desc = "Epic or better, best Iconic odds",
		skin = { "Eclipse", "Iconic" },
		price1 = 4000,
		price5 = 18000,
		odds = { Epic = 50, Legendary = 30, Mythic = 15, Iconic = 5 },
		items = {}
	}
}

for _, v in Shop.RARITY_PACKS do
	v.items = rarityItems(v.odds)
end

Shop.RARITY_PRODUCTS = {
	Regular = {
		[1] = { productId = 3736179133 },
		[5] = { productId = 3736179376 }
	},
	Premium = {
		[1] = { productId = 3736179515 },
		[5] = { productId = 3736179533 }
	},
	Iconic = {
		[1] = { productId = 3736179552 },
		[5] = { productId = 3736179570 }
	}
}

function Shop.rarityPack(p)
	for _, v in Shop.RARITY_PACKS do
		if v.key == p then
			return v
		end
	end

	return nil
end

function Shop.anyPack(p)
	return Shop.rarityPack(p) or Shop.pack(p)
end

function Shop.rarityProduct(p: number)
	if p == 0 then
		return nil, nil
	end

	for k, v in Shop.RARITY_PRODUCTS do
		for k2, v2 in v do
			if v2.productId == p then
				return Shop.rarityPack(k), k2
			end
		end
	end

	return nil, nil
end

function Shop.rarityOn(p): boolean
	local Players = game:GetService("Players")
	local v = p or Players.LocalPlayer

	if v then
		return v:GetAttribute(Shop.RARITY_PLAYER) == true
	end

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	return ReplicatedStorage:GetAttribute(Shop.RARITY_ON) == true
end

function Shop.rarityRefund(p: string)
	return Shop.RARITY_REFUNDS[p] or 0
end

Shop.ART_CONFIG = "packArtLanguage"
Shop.ART_ON = "PackArtLanguageOn"
Shop.ART_LANGUAGES = {
	"en",
	"es",
	"pt",
	"fr",
	"de",
	"it",
	"pl",
	"ru",
	"tr",
	"id",
	"vi",
	"th",
	"ja",
	"ko",
	"zh-hans",
	"zh-hant",
	"ar",
	"hi"
}

local v = nil
local v2 = false
local v3 = nil

function Shop.artOn(): boolean
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	return ReplicatedStorage:GetAttribute(Shop.ART_ON) == true
end

local function artCode(value: string)
	local v4 = string.lower(value)
	local v5 = string.split(v4, "-")[1]
	local v6 = v5 == "zh"
		and ((v4 == "zh-tw" or v4 == "zh-hk" or v4 == "zh-mo" or v4 == "zh-hant") and "zh-hant" or "zh-hans")
		or v5

	return if table.find(Shop.ART_LANGUAGES, v6) then v6 else nil
end

function Shop.artLanguage()
	local RunService = game:GetService("RunService")

	if not RunService:IsClient() then
		return "en"
	end

	local LocalizationService = game:GetService("LocalizationService")
	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer

	if RunService:IsStudio() then
		local packArtLanguageAs = workspace:GetAttribute("PackArtLanguageAs")

		if type(packArtLanguageAs) == "string" and packArtLanguageAs ~= "" then
			return artCode(packArtLanguageAs) or "en"
		end
	end

	if not v2 and localPlayer then
		v2 = true
		task.spawn(function()
			local success, result = pcall(function()
				return LocalizationService:GetTranslatorForPlayerAsync(localPlayer)
			end)

			if not (success and result) then
				return
			end

			v = result
			local function changed() -- 1 equivalent call inferred from this helper
				if v3 then
					v3:Fire()
				end
			end
			pcall(function()
				result:GetPropertyChangedSignal("LocaleId"):Connect(changed)
			end)
			changed() -- inferred equivalent call
		end)
	end

	local v4

	if v then
		v4 = v.LocaleId
	elseif localPlayer then
		v4 = localPlayer.LocaleId
	else
		v4 = LocalizationService.RobloxLocaleId
	end

	return artCode(tostring(v4)) or "en"
end

function Shop.onArtChanged(onEvent)
	local v4 = v3

	if not v4 then
		v4 = Instance.new("BindableEvent")

		v3 = v4
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		ReplicatedStorage:GetAttributeChangedSignal(Shop.ART_ON):Connect(function()
			v4:Fire()
		end)
		local RunService = game:GetService("RunService")

		if RunService:IsStudio() then
			workspace:GetAttributeChangedSignal("PackArtLanguageAs"):Connect(function()
				v4:Fire()
			end)
		end
	end

	Shop.artLanguage()
	return v4.Event:Connect(onEvent)
end

function Shop.packLook(p, p2)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local packAssets = ReplicatedStorage:FindFirstChild("PackAssets")
	local skins = packAssets and packAssets:FindFirstChild("Skins")

	if not skins or p == nil or p2 == nil then
		return nil
	end

	local function get(childName: string) -- 2 equivalent calls inferred from this helper
		local child = skins:FindFirstChild(childName)
		local surfaceAppearance = child and child:FindFirstChild((tostring(p2)))

		if surfaceAppearance and surfaceAppearance:IsA("SurfaceAppearance") then
			return surfaceAppearance
		end

		return nil
	end

	local v4 = tostring(p)

	if Shop.artOn() then
		local surfaceAppearance = get(`{v4}_{Shop.artLanguage()}`) -- inferred equivalent call

		if surfaceAppearance then
			return surfaceAppearance
		end

		local child = skins:FindFirstChild(`{v4}_en`)
		surfaceAppearance = child and child:FindFirstChild((tostring(p2)))

		if not (surfaceAppearance and surfaceAppearance:IsA("SurfaceAppearance")) then
			surfaceAppearance = nil
		end

		if surfaceAppearance then
			return surfaceAppearance
		end

		local child2 = skins:FindFirstChild(v4)
		local surfaceAppearance2 = child2 and child2:FindFirstChild((tostring(p2)))

		if surfaceAppearance2 and surfaceAppearance2:IsA("SurfaceAppearance") then
			return surfaceAppearance2
		end

		surfaceAppearance = nil
		return surfaceAppearance
	end

	return get(v4) -- inferred equivalent call
end

local v4 = nil

function Shop.rarityCards()
	if v4 == nil then
		local parent = script.Parent
		local cardSkins

		if parent then
			cardSkins = parent:FindFirstChild("CardSkins")
		end

		local success, result

		if cardSkins and cardSkins:IsA("ModuleScript") then
			success, result = pcall(require, cardSkins)
		else
			success = false
		end

		if not success or type(result) ~= "table" then
			result = false
		end

		v4 = result
	end

	local result = {}

	if not v4 then
		return result
	end

	local success, result2 = pcall(v4.packCards, "rarity")

	if not success or type(result2) ~= "table" then
		return result
	end

	for _, v5 in result2 do
		local v6 = v4.get(v5.id)

		if v6 and Shop.rarity(v6.rarity) then
			table.insert(result, { id = v6.id, rarity = v6.rarity })
		end
	end

	return result
end

function Shop.rarityPool(p, p2)
	local odds = p.odds or {}
	local v5 = p2 or Shop.rarityCards()
	local result = {}

	for _, v6 in Shop.RARITIES do
		if (odds[v6.name] or 0) <= 0 then
			continue
		end

		for _, item in p.items do
			if item.rarity == v6.name then
				table.insert(result, item)
			end
		end

		for _, v7 in v5 do
			if v7.rarity == v6.name then
				table.insert(result, { kind = Shop.CARD_KIND, name = v7.id, rarity = v7.rarity })
			end
		end
	end

	return result
end

function Shop.rarityOdds(p, p2, p3)
	local rarityPool = Shop.rarityPool(p, p3)
	local v5 = {}
	local v6 = {}

	for _, v7 in rarityPool do
		v5[v7.rarity] = (v5[v7.rarity] or 0) + 1

		if not Shop.has(p2, v7.kind, v7.name) then
			v6[v7.rarity] = (v6[v7.rarity] or 0) + 1
		end
	end

	local result = {}

	for _, v7 in rarityPool do
		local has = Shop.has(p2, v7.kind, v7.name)
		local chance = Shop.chance(p, v7.rarity)
		local chance2

		if p.fresh and (v6[v7.rarity] or 0) > 0 then
			chance2 = has and 0 or chance / v6[v7.rarity]
		else
			chance2 = chance / v5[v7.rarity]
		end

		table.insert(result, { item = v7, chance = chance2, owned = has })
	end

	return result
end

function Shop.packProduct(p: number)
	if p == 0 then
		return nil, nil
	end

	for k, v5 in Shop.PACK_PRODUCTS do
		for k2, v6 in v5 do
			if v6.productId == p then
				return Shop.pack(k), k2
			end
		end
	end

	return nil, nil
end

function Shop.rarity(p: string)
	for _, v5 in Shop.RARITIES do
		if v5.name == p then
			return v5
		end
	end

	return nil
end

function Shop.pack(p)
	for _, v5 in Shop.PACKS do
		if v5.key == p then
			return v5
		end
	end

	return nil
end

function Shop.price(p, p2: number)
	if p2 == 1 then
		return p.price1
	elseif p2 == 5 then
		return p.price5
	end

	return nil
end

function Shop.chance(p, p2: string)
	if p.odds then
		return p.odds[p2] or 0
	end

	local rarity = Shop.rarity(p2)

	if not rarity then
		return 0
	end

	local raritySet = {}

	for _, item in p.items do
		raritySet[item.rarity] = true
	end

	if not raritySet[p2] then
		return 0
	end

	local chance = rarity.chance

	for _, v5 in Shop.RARITIES do
		if v5.from == p2 and raritySet[v5.name] then
			chance -= v5.chance
		end
	end

	return chance
end

function Shop.exclusive(value): boolean
	local v5

	if type(value) == "string" then
		v5 = Shop.rarity(value)
	end

	return v5 ~= nil and v5.exclusive == true
end

function Shop.odds(p)
	local v5 = {}

	for _, item in p.items do
		v5[item.rarity] = (v5[item.rarity] or 0) + 1
	end

	local result = {}

	for _, item in p.items do
		table.insert(result, {
			item = item,
			chance = Shop.chance(p, item.rarity) / v5[item.rarity]
		})
	end

	return result
end

function Shop.item(p, p2)
	for _, v5 in Shop.PACKS do
		for _, item in v5.items do
			if item.kind == p and item.name == p2 then
				return item
			end
		end
	end

	return nil
end

function Shop.label(p)
	return (string.upper((p.name:gsub("(%l)(%u)", "%1 %2"))))
end

function Shop.today(p: number)
	local v5 = math.floor(p / 86400)
	return v5, (v5 + 1) * 86400
end

function Shop.daily(p: number)
	local random = Random.new(p * 7919 + 104729)
	local result = {}

	for _, v5 in Shop.PACKS do
		local v6 = {}

		for _, item in v5.items do
			if not Shop.exclusive(item.rarity) then
				table.insert(v6, item)
			end
		end

		local v7 = v6[random:NextInteger(1, #v6)]
		local rarity = Shop.rarity(v7.rarity)
		table.insert(result, { slot = v5.key, item = v7, price = rarity.daily })
	end

	return result
end

function Shop.has(p, p2: string, value: string?): boolean
	if type(p) ~= "table" or type(value) ~= "string" then
		return false
	end

	local v5 = p[p2]
	return type(v5) == "table" and v5[value] == true
end

return Shop