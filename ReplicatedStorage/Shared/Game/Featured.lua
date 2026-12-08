local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("Shop")))
local Featured = {}
Featured.LOAD = "FeaturedLoad"
Featured.BUY = "FeaturedBuy"

function Featured.price(p)
	local rarity = Shop.rarity(p.rarity)
	return if rarity then rarity.daily else 0
end

function Featured.pick(p, p2, object, p3: string?)
	local v = {}
	local v2 = 0

	for _, v3 in Shop.odds(p) do
		if Shop.has(p2, v3.item.kind, v3.item.name) or Shop.exclusive(v3.item.rarity) then
			continue
		end

		table.insert(v, v3)
		v2 += v3.chance
	end

	if #v > 1 and p3 then
		for k, v3 in v do
			if v3.item.name == p3 then
				v2 -= v3.chance
				table.remove(v, k)
				break
			end
		end
	end

	if #v == 0 then
		return nil
	end

	local v3 = object:NextNumber() * v2

	for _, v4 in v do
		v3 -= v4.chance

		if v3 < 0 then
			return v4.item
		end
	end

	return v[#v].item
end

return Featured