local CardSkins = {
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	CONFIG = "cardSkins",
	GOAL_CONFIG = "goalCard",
	ON = "CardSkinsOn",
	GOAL_ON = "GoalCardOn",
	PACKS = "CardSkinsPacks",
	EQUIPPED = "CardSkin",
	MINE = "CardSkinsMine",
	REMOTE = "CardSkins",
	KIND = "Card",
	COUNTRY_GOAL = 50,
	COUNTRY_MATCH = 1,
	COUNTRY_WIN = 2,
	COUNTRY_SHARE = 0.5,
	SKINS = {
		{
			id = "Prism",
			name = "PRISM",
			template = "Card_PRISM",
			rarity = "Mythic",
			source = "pack"
		},
		{
			id = "AllStar",
			name = "ALL-STAR",
			template = "Card_ALLSTAR",
			rarity = "Legendary",
			source = "pack"
		},
		{
			id = "Magma",
			name = "MAGMA",
			template = "Card_MAGMA",
			rarity = "Legendary",
			source = "pack"
		},
		{
			id = "Heatwave",
			name = "HEATWAVE",
			template = "Card_HEATWAVE",
			rarity = "Legendary",
			source = "pack"
		},
		{
			id = "Blossom",
			name = "BLOSSOM",
			template = "Card_BLOSSOM",
			rarity = "Legendary",
			source = "pack"
		},
		{
			id = "Spotlight",
			name = "SPOTLIGHT",
			template = "Card_SPOTLIGHT",
			rarity = "Epic",
			source = "pack"
		},
		{
			id = "GoalMachine",
			name = "GOAL MACHINE",
			template = "Card_GOALMACHINE",
			rarity = "Legendary",
			source = "earned",
			stat = "Goals",
			goal = 500
		},
		{
			id = "Playmaker",
			name = "PLAYMAKER",
			template = "Card_PLAYMAKER",
			rarity = "Legendary",
			source = "earned",
			stat = "Assists",
			goal = 1000
		},
		{
			id = "SafeHands",
			name = "SAFE HANDS",
			template = "Card_SAFEHANDS",
			rarity = "Legendary",
			source = "earned",
			stat = "CleanSheets",
			goal = 100
		},
		{
			id = "Veteran",
			name = "VETERAN",
			template = "Card_VETERAN",
			rarity = "Legendary",
			source = "earned",
			stat = "Matches",
			goal = 1000
		},
		{
			id = "Division1",
			name = "DIVISION 1",
			template = "Card_DIVISION1",
			rarity = "Mythic",
			source = "club"
		},
		{
			id = "Frostbite",
			name = "FROSTBITE",
			template = "Card_FROSTBITE",
			rarity = "Legendary",
			source = "event"
		}
	},
	COUNTRIES = {
		{ "BR", "BRAZIL" },
		{ "US", "USA" },
		{ "MX", "MEXICO" },
		{ "GB", "UNITED KINGDOM" },
		{ "ENG", "ENGLAND" },
		{ "SCO", "SCOTLAND" },
		{ "WAL", "WALES" },
		{ "NIR", "NORTHERN IRELAND" },
		{ "ID", "INDONESIA" },
		{ "AR", "ARGENTINA" },
		{ "FR", "FRANCE" },
		{ "DE", "GERMANY" },
		{ "TH", "THAILAND" },
		{ "RU", "RUSSIA" },
		{ "IT", "ITALY" },
		{ "ES", "SPAIN" },
		{ "CO", "COLOMBIA" },
		{ "VN", "VIETNAM" },
		{ "MY", "MALAYSIA" },
		{ "CA", "CANADA" },
		{ "PL", "POLAND" },
		{ "KZ", "KAZAKHSTAN" },
		{ "NL", "NETHERLANDS" },
		{ "CL", "CHILE" },
		{ "PH", "PHILIPPINES" },
		{ "IN", "INDIA" },
		{ "AU", "AUSTRALIA" },
		{ "JP", "JAPAN" },
		{ "RO", "ROMANIA" },
		{ "ZA", "SOUTH AFRICA" },
		{ "PT", "PORTUGAL" },
		{ "KR", "SOUTH KOREA" },
		{ "MA", "MOROCCO" },
		{ "CH", "SWITZERLAND" },
		{ "IE", "IRELAND" },
		{ "HU", "HUNGARY" },
		{ "AT", "AUSTRIA" },
		{ "GR", "GREECE" },
		{ "BG", "BULGARIA" },
		{ "KE", "KENYA" },
		{ "BO", "BOLIVIA" },
		{ "NZ", "NEW ZEALAND" },
		{ "DZ", "ALGERIA" },
		{ "EG", "EGYPT" },
		{ "NG", "NIGERIA" },
		{ "GH", "GHANA" },
		{ "IS", "ICELAND" },
		{ "ET", "ETHIOPIA" }
	}
}

for _, v in CardSkins.COUNTRIES do
	table.insert(CardSkins.SKINS, {
		id = "Country" .. v[1],
		name = v[2],
		template = "Country_" .. v[1],
		rarity = "Legendary",
		source = "country",
		country = v[1]
	})
end

CardSkins.ODDS = {
	daily = {
		Spotlight = 3,
		Heatwave = 1,
		Blossom = 1,
		AllStar = 0.5,
		Magma = 0.5,
		Prism = 0.2
	},
	match = {
		Spotlight = 1,
		Heatwave = 0.1,
		Blossom = 0.1,
		AllStar = 0.05,
		Magma = 0.05,
		Prism = 0.01
	}
}

CardSkins.EVENTS = {
	{
		id = "Frostbite",
		from = "12-01",
		to = "01-01",
		yearly = true,
		daily = 1,
		match = 0.1
	}
}

CardSkins.MAX_SHARE = 0.5

local v = {}
local v2 = {}

for _, v3 in CardSkins.SKINS do
	v[v3.id] = v3
	v2[string.lower(v3.id)] = v3
end

function CardSkins.get(value)
	if type(value) == "string" then
		return v[value] or v2[string.lower(value)]
	end

	return nil
end

function CardSkins.isSkin(p): boolean
	return CardSkins.get(p) ~= nil
end

function CardSkins.canon(p)
	local v3 = CardSkins.get(p)
	return if v3 then v3.id else nil
end

function CardSkins.countryIds()
	local result = {}

	for _, v3 in CardSkins.COUNTRIES do
		table.insert(result, "Country" .. v3[1])
	end

	return result
end

function CardSkins.isOn(): boolean
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	return ReplicatedStorage:GetAttribute(CardSkins.ON) == true
end

function CardSkins.packCards(p: string)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local attribute = ReplicatedStorage:GetAttribute(CardSkins.PACKS)

	if type(attribute) ~= "string" or not CardSkins.isOn() then
		return {}
	end

	local success, result = pcall(function()
		local HttpService = game:GetService("HttpService")
		return HttpService:JSONDecode(attribute)
	end)
	local v3

	if success and type(result) == "table" then
		v3 = result[p]
	end

	local result2 = {}

	if type(v3) ~= "table" then
		return result2
	end

	for _, v4 in v3 do
		local v5

		if type(v4) == "table" then
			v5 = CardSkins.get(v4[1])
		end

		local chance

		if type(v4) == "table" then
			chance = tonumber(v4[2])
		end

		if v5 and chance and chance > 0 then
			table.insert(result2, { id = v5.id, chance = chance })
		end
	end

	return result2
end

function CardSkins.packOdds(items, p: string)
	local packCards = CardSkins.packCards(p)

	if #packCards == 0 then
		return items
	end

	local v3 = nil

	for k, item in items do
		if item.coins and (v3 == nil or item.chance > items[v3].chance) then
			v3 = k
		end
	end

	if not v3 then
		return items
	end

	local v4 = items[v3].chance * CardSkins.MAX_SHARE
	local total = 0

	for _, packCard in packCards do
		total += packCard.chance
	end

	local v5 = not (v4 < total) and 1 or v4 / total
	local result = {}

	for k, item in items do
		local clone = table.clone(item)

		if k == v3 then
			clone.chance = math.floor((item.chance - total * v5) * 10000 + 0.5) / 10000
		end

		table.insert(result, clone)
	end

	for _, packCard in packCards do
		local v6 = CardSkins.get(packCard.id)
		table.insert(result, {
			key = "Card:" .. v6.id,
			chance = packCard.chance * v5,
			card = v6.id,
			rarity = v6.rarity
		})
	end

	return result
end

function CardSkins.dates(p: number)
	local v3 = os.date("!*t", (math.floor(p)))
	return string.format("%04d-%02d-%02d", v3.year, v3.month, v3.day), string.format("%02d-%02d", v3.month, v3.day)
end

function CardSkins.eventOn(data, p: number): boolean
	if type(data) ~= "table" or type(data.from) ~= "string" or type(data.to) ~= "string" then
		return false
	end

	local dates, v3 = CardSkins.dates(p)

	if data.yearly == true or #data.from == 5 then
		if not (data.from <= data.to) then
			return data.from <= v3 or v3 < data.to
		end

		return data.from <= v3 and v3 < data.to
	end

	return data.from <= dates and dates < data.to
end

function CardSkins.count(p, p2: string?)
	local v3

	if type(p) == "table" and type(p.n) == "table" and p2 then
		v3 = p.n[p2]
	end

	return if type(v3) == "number" then v3 else 0
end

CardSkins.localWorn = nil

function CardSkins.wornBy(instance)
	if not CardSkins.isOn() then
		return ""
	end

	local localWorn = CardSkins.localWorn
	local selected

	if localWorn then
		selected = localWorn(instance)
	end

	if selected == nil then
		return CardSkins.canon(instance:GetAttribute(CardSkins.EQUIPPED)) or ""
	end

	return selected
end

CardSkins.CLASSIC = "CLASSIC"
CardSkins.CARD_NAME = "%s CARD"
CardSkins.LINES = {
	classic = "Follows your overall",
	pack = "Daily Pack %s, match pack %s",
	event = "December packs: Daily Pack %s, match pack %s",
	eventOff = "In packs every December",
	Goals = "Score %s career goals",
	Assists = "Make %s career assists",
	CleanSheets = "Keep %s clean sheets in goal",
	Matches = "Play %s matches",
	progress = {
		Goals = "%s / %s GOALS",
		Assists = "%s / %s ASSISTS",
		CleanSheets = "%s / %s CLEAN SHEETS",
		Matches = "%s / %s MATCHES"
	},
	club = "Promotion to Division 1",
	country = "Fill the COUNTRY CARDS bar",
	countryOwned = "From the COUNTRY CARDS bar",
	countryAll = "All %s are in your locker room",
	countryBar = "%s / %s",
	countryHow = "Each finished match +1, each win +2",
	equip = "EQUIP",
	unequip = "UNEQUIP",
	equipped = "EQUIPPED",
	locked = "LOCKED",
	newCard = "YOU UNLOCKED A PLAYER CARD",
	newCards = "YOU UNLOCKED %s PLAYER CARDS",
	newCountries = "COUNTRY CARDS UNLOCKED",
	countryPoints = "+%s COUNTRY CARDS",
	close = "CLOSE",
	title = "PLAYER CARDS",
	countryTitle = "COUNTRY CARDS"
}

return CardSkins