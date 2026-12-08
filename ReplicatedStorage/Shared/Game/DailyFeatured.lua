local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("Shop")))

local DailyFeatured = {}
DailyFeatured.BOUGHT = "DailyFeaturedBought"
DailyFeatured.BUY = "DailyFeaturedBuy"
DailyFeatured.ATTR = "ShopFeatured"
DailyFeatured.SWAP_ATTR = "ShopFeaturedSwap"
DailyFeatured.TOP = { Epic = true, Legendary = true, Mythic = true }

DailyFeatured.WAS = { Epic = 249, Legendary = 399, Mythic = 799 }

DailyFeatured.ORDER = { "Epic", "Legendary", "Mythic" }
DailyFeatured.ROTATE = { Hair = 0, Emote = 1, Face = 2 }

DailyFeatured.SLOTS = {
	{ key = "Hair", pack = "Hair", kind = "Hair", title = "FEATURED HAIR" },
	{ key = "Emote", pack = "Emote", kind = "Emote", title = "FEATURED EMOTE" },
	{ key = "Face", pack = "Face", kind = "Expression", title = "FEATURED FACE" },
	{
		key = "Accessory",
		pack = "Accessory",
		kind = "Hat",
		kinds = { Hat = true, Face = true },
		title = "FEATURED ACCESSORY",
		shop = true
	}
}

DailyFeatured.WEIGHT = {
	Common = 1,
	Rare = 1.5,
	Epic = 2,
	Legendary = 2,
	Mythic = 1.5,
	Iconic = 0
}
DailyFeatured.ICONIC_DAY = 2
DailyFeatured.ICONIC = {
	{ slot = "Accessory", kind = "Face", name = "CarbonMask" },
	{ slot = "Accessory", kind = "Hat", name = "ObsidianCrown" },
	{ slot = "Accessory", kind = "Hat", name = "NightfallHorns" },
	{ slot = "Emote", kind = "Emote", name = "Backflip" },
	{ slot = "Accessory", kind = "Hat", name = "FrostHorns" },
	{ slot = "Emote", kind = "Emote", name = "BellyFlop" },
	{ slot = "Accessory", kind = "Hat", name = "AmethystHorns" }
}

DailyFeatured.PRODUCTS = {
	Hair = {
		Common = 3724285833,
		Rare = 3724285895,
		Epic = 3724285926,
		Legendary = 3724285978,
		Mythic = 3724286018
	},
	Emote = {
		Common = 3724286076,
		Rare = 3724286131,
		Epic = 3724286174,
		Legendary = 3724286235,
		Mythic = 3724286286,
		Iconic = 3733845764
	},
	Expression = {
		Common = 3724286335,
		Rare = 3724286387,
		Epic = 3724286441,
		Legendary = 3724286488,
		Mythic = 3724286515
	},
	Hat = { Epic = 3733541579, Legendary = 3733541616, Mythic = 3733541660, Iconic = 3733845773 },
	Face = { Epic = 3733541698, Iconic = 3733845780 }
}

function DailyFeatured.topOnly(): boolean
	return workspace:GetAttribute(DailyFeatured.ATTR) == true
end

function DailyFeatured.swapOn()
	return DailyFeatured.topOnly() and workspace:GetAttribute(DailyFeatured.SWAP_ATTR) == true
end

local function weightOf(p, flag: boolean)
	if flag and not DailyFeatured.TOP[p.rarity] then
		return 0
	end

	return DailyFeatured.WEIGHT[p.rarity] or 1
end

function DailyFeatured.slotOf(p: string)
	for _, v in DailyFeatured.SLOTS do
		if v.key == p then
			return v
		end
	end

	return nil
end

local function saltOf(p): number -- 2 equivalent calls inferred from this helper
	if p.key == "Hair" then
		return 17
	end

	if p.key == "Emote" then
		return 29
	end

	return if p.key == "Accessory" then 61 else 43
end

function DailyFeatured.rarityOf(p: string, p2: number)
	local v = DailyFeatured.ROTATE[p]

	if v == nil or not DailyFeatured.topOnly() then
		return nil
	end

	return DailyFeatured.ORDER[(v + p2) % 3 + 1]
end

local function roundOrder(list, p, value: string?, p2: number)
	local clone = table.clone(list)
	local random = Random.new(p2 * 7919 + saltOf(p) * 131 + #(value or "") * 17 + 3) -- inferred equivalent call

	for i = #clone, 2, -1 do
		local integer = random:NextInteger(1, i)
		local v = clone[integer]
		local v2 = clone[i]
		clone[i] = v
		clone[integer] = v2
	end

	return clone
end

local function turnList(p, p2: string?)
	local pack = Shop.pack(p.pack)
	local result = {}

	for _, v in pack and pack.items or {} do
		if p2 and v.rarity == p2 or not p2 and DailyFeatured.TOP[v.rarity] then
			table.insert(result, v)
		end
	end

	return result
end

local function turnOf(p: string?, p2: number) -- 4 equivalent calls inferred from this helper
	if p then
		return p2 // 3
	end

	return p2
end

local function turnItem(list, p, p2: string?, p3: number)
	local count = #list

	if count == 0 then
		return nil
	end

	local v = p3 // count
	local v2 = roundOrder(list, p, p2, v)

	if not (count > 1) or v2[1] ~= roundOrder(list, p, p2, v - 1)[count] then
		return v2[p3 % count + 1]
	end

	local v3 = v2[2]
	local v4 = v2[1]
	v2[1] = v3
	v2[2] = v4

	return v2[p3 % count + 1]
end

local function inTurn(p, p2: string?, p3: number)
	local v = turnList(p, p2)
	p3 = turnOf(p2, p3) -- inferred equivalent call
	return turnItem(v, p, p2, p3)
end

local function draws(slot, p: number)
	local pack = Shop.pack(slot.pack)
	local items = pack and pack.items or {}
	local topOnly = DailyFeatured.topOnly()
	local total = 0

	for _, item in items do
		total += topOnly and not DailyFeatured.TOP[item.rarity] and 0 or DailyFeatured.WEIGHT[item.rarity] or 1
	end

	if total <= 0 then
		return {}
	end

	local random = Random.new(p * 6271 + saltOf(slot) * 1009 + 7) -- inferred equivalent call
	local function one()
		local v = random:NextNumber() * total
		local v2 = nil

		for _, item in items do
			local v3 = topOnly and not DailyFeatured.TOP[item.rarity] and 0 or DailyFeatured.WEIGHT[item.rarity] or 1

			if not (v3 > 0) then
				continue
			end

			v -= v3

			if v < 0 then
				return item
			end

			v2 = item
		end

		return v2
	end

	local v = one()
	local v2 = one()

	for _ = 1, 8 do
		if v2 ~= v then
			break
		end

		v2 = one()
	end

	local result = { v, v2 }

	if not topOnly then
		return result
	end

	for _ = 3, 4 do
		local v3 = one()

		for _ = 1, 12 do
			if not table.find(result, v3) then
				break
			end

			v3 = one()
		end

		table.insert(result, v3)
	end

	return result
end

function DailyFeatured.productId(p)
	local v = p and DailyFeatured.PRODUCTS[p.kind]
	return v and v[p.rarity] or 0
end

function DailyFeatured.iconicOn(p: number)
	if p % 7 ~= DailyFeatured.ICONIC_DAY or not DailyFeatured.topOnly() then
		return nil, nil
	end

	local v = DailyFeatured.ICONIC[p // 7 % #DailyFeatured.ICONIC + 1]
	local item = Shop.item(v.kind, v.name)

	if item and DailyFeatured.productId(item) ~= 0 then
		return item, v.slot
	end

	return nil, nil
end

function DailyFeatured.pick(p: string, p2: number)
	local slot = DailyFeatured.slotOf(p)

	if not slot then
		return nil
	end

	local iconicOn, v = DailyFeatured.iconicOn(p2)

	if iconicOn and v == p then
		return iconicOn
	end

	if DailyFeatured.topOnly() then
		local rarity = DailyFeatured.rarityOf(p, p2)
		local v2 = turnItem(turnList(slot, rarity), slot, rarity, turnOf(rarity, p2)) -- inferred equivalent call

		if v2 then
			return v2
		end
	end

	local v2 = draws(slot, p2)

	if DailyFeatured.topOnly() then
		local v3 = draws(slot, p2 - 1)

		for _, v4 in v2 do
			if v4 ~= v3[1] and v4 ~= v3[2] and v4 ~= v3[3] then
				return v4
			end
		end

		return v2[1]
	else
		local v3 = draws(slot, p2 - 1)[1]
		return if v2[1] == v3 then v2[2] else v2[1]
	end
end

local function firstFree(list, slot, p: string?, p2: number, p3: number, p4: string?, callback)
	for i = p3, #list * 2 do
		local v = turnItem(list, slot, p, p2 + i)

		if v and (p4 == nil or v.rarity == p4) and not callback(v) then
			return v
		end
	end

	return nil
end

function DailyFeatured.pickFor(p: string, p2: number, callback)
	local v = DailyFeatured.pick(p, p2)

	if not (v and callback and DailyFeatured.swapOn() and callback(v)) then
		return v
	end

	local slot = DailyFeatured.slotOf(p)
	local rarity = DailyFeatured.rarityOf(p, p2)
	local v2 = turnList(slot, rarity)
	local v3 = not DailyFeatured.TOP[v.rarity]
	local v4 = if v3 then rarity else v.rarity
	local v5 = firstFree(v2, slot, rarity, turnOf(rarity, p2), v3 and 0 or 1, v4, callback) -- inferred equivalent call

	if v5 then
		return v5
	end

	for i = #DailyFeatured.ORDER, 1, -1 do
		local v6 = DailyFeatured.ORDER[i]

		if v6 == v4 then
			continue
		end

		local v7

		if rarity then
			v7 = firstFree(turnList(slot, v6), slot, v6, turnOf(v6, p2), 0, nil, callback) -- inferred equivalent call
		else
			v7 = firstFree(v2, slot, nil, p2, 1, v6, callback)
		end

		if v7 then
			return v7
		end
	end

	return v
end

function DailyFeatured.offers(p: number, callback)
	local result = {}

	for _, v in DailyFeatured.SLOTS do
		local v2 = DailyFeatured.pickFor(v.key, p, callback)

		if v2 then
			table.insert(result, {
				slot = v.key,
				title = v.title,
				item = v2,
				productId = DailyFeatured.productId(v2)
			})
		end
	end

	return result
end

function DailyFeatured.productOf(p: number)
	if p == 0 then
		return nil, nil
	end

	for k, v in DailyFeatured.PRODUCTS do
		for k2, v2 in v do
			if v2 == p then
				return k, k2
			end
		end
	end

	return nil, nil
end

function DailyFeatured.slotFor(p: string)
	for _, v in DailyFeatured.SLOTS do
		if v.kind == p or v.kinds and v.kinds[p] then
			return v
		end
	end

	return nil
end

function DailyFeatured.today(p: number)
	return Shop.today(p)
end

return DailyFeatured