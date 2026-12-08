local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("Shop")))

local clones = {}
local Passes = {}
Passes.LOAD = "PassesLoad"
Passes.OWNED = "PassesOwned"
Passes.GRANTED = "PassGranted"
Passes.OFFERS_LOAD = "PassOffersLoad"
Passes.OFFER_CLOSED = "PassOfferClosed"
Passes.COINS_RARITY = "Legendary"
Passes.RESTRICTED = "PaidRandomItemsRestricted"

for _, v in {
	{
		key = "Starter",
		title = "STARTER PACK",
		name = "Starter Pack",
		style = "Ocean",
		passId = 2071848284,
		giftId = 3728318103,
		coins = 500,
		items = {
			{ kind = "Expression", name = "Rosy" },
			{ kind = "Face", name = "Shades" },
			{ kind = "Emote", name = "Swagger" }
		},
		badge = "BEST VALUE",
		tag = "ONE TIME ONLY",
		skin = { "Pitch", "Rare" }
	},
	{
		key = "Legendary",
		title = "LEGENDARY BUNDLE",
		name = "Legendary Bundle",
		style = "Gold",
		passId = 2071416621,
		giftId = 3728318147,
		coins = 0,
		items = {
			{ kind = "Expression", name = "Cyborg" },
			{ kind = "Hat", name = "VikingHelmet" },
			{ kind = "Emote", name = "Sniper" }
		},
		badge = "SAVE 75%",
		skin = { "Echo", "Legendary" }
	},
	{
		key = "Siuuu",
		title = "SUPERSTAR BUNDLE",
		name = "Superstar Bundle",
		style = "Ruby",
		passId = 2071086666,
		giftId = 3728318218,
		coins = 0,
		items = {
			{ kind = "Emote", name = "Siuuu" },
			{ kind = "Expression", name = "Furious" },
			{ kind = "Hair", name = "CombOver" }
		},
		badge = "SAVE 45%",
		skin = { "Velocity", "Mythic" }
	},
	{
		key = "Leo",
		title = "LEO BUNDLE",
		name = "Leo Bundle",
		style = "Celeste",
		passId = 2074089069,
		giftId = 3729071187,
		coins = 0,
		items = {
			{ kind = "Emote", name = "SkyPoint" },
			{ kind = "Expression", name = "Overjoyed" },
			{ kind = "Hair", name = "Wonderkid" }
		},
		badge = "SAVE 45%",
		skin = { "Velocity", "Rare" }
	}
} do
	local items = {}

	for _, item in v.items do
		local item2 = Shop.item(item.kind, item.name)

		if item2 then
			table.insert(items, { kind = item.kind, name = item.name, rarity = item2.rarity })
		else
			warn("[Passes] " .. v.key .. ": no " .. item.kind .. " " .. item.name .. " in the shop's packs")
		end
	end

	local clone = table.clone(v)
	clone.items = items
	table.insert(clones, clone)
end

function Passes.list()
	return clones
end

function Passes.pass(p)
	for _, v in clones do
		if v.key == p then
			return v
		end
	end

	return nil
end

function Passes.byPassId(value)
	if type(value) ~= "number" or value == 0 then
		return nil
	end

	for _, v in clones do
		if v.passId == value then
			return v
		end
	end

	return nil
end

function Passes.coinsFor(p, instance)
	if instance:GetAttribute(Passes.RESTRICTED) == false then
		return p.coins
	end

	return 0
end

return Passes