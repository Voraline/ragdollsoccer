local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ShopButtonTest = {
	ON = false,
	TEST = "ShopButtonColor1",
	SHARE_A = 0.5,
	WINNER = "Ocean",
	LOG_AFTER = true,
	AFTER_LABEL = "After test: Ocean",
	GROUPS = {
		A = { style = "Gold", label = "A: Gold" },
		B = { style = "Ocean", label = "B: Ocean" }
	},
	REMOTE = "ShopButtonTest",
	STUDIO_SWITCH = "ShopButtonVariant",
	SIZE_TEST = "LobbyMenuUpdate1",
	SIZE_GROUPS = {
		A = { updated = false, label = "A: Current lobby menu" },
		B = { updated = true, label = "B: Updated lobby menu" }
	},
	SIZE_ATTR = "ShopButtonSize",
	SIZE_SHARE_ATTR = "ShopButtonSizeShare",
	SIZE_SWITCH = "ShopButtonSizeVariant",
	PACK_TEST = "RarityPacks1",
	PACK_GROUPS = {
		A = { rarity = false, label = "A: Old packs" },
		B = { rarity = true, label = "B: Rarity packs" }
	},
	PACK_ON_ATTR = "RarityPacksOn",
	PACK_SHARE_ATTR = "RarityPacksShare",
	PACK_SWITCH = "RarityPacksGroup"
}

local isStudio = RunService:IsStudio()

local function draw(userId: number, p: string?)
	local v = (p or ShopButtonTest.TEST) .. ":" .. tostring(userId)
	local v2 = 5381

	for i = 1, #v do
		v2 = bit32.band(v2 * 33 + string.byte(v, i), 4294967295)
	end

	return v2 % 10007 / 10007
end

local function mul32(p: number, p2: number)
	local v = bit32.band(p, 65535)
	local v2 = bit32.rshift(p, 16)
	local v3 = bit32.band(p2, 65535)
	local v4 = bit32.rshift(p2, 16)
	local v5 = bit32.band(v2 * v3 + v * v4, 65535)
	return (bit32.band(v * v3 + bit32.lshift(v5, 16), 4294967295))
end

local function mixedDraw(userId: number, PACK_TEST: string)
	local v = PACK_TEST .. ":" .. tostring(userId)
	local v2 = 5381

	for i = 1, #v do
		v2 = bit32.band(v2 * 33 + string.byte(v, i), 4294967295)
	end

	local v3 = bit32.bxor(v2, (bit32.rshift(v2, 16)))
	local v4 = bit32.band(v3, 65535)
	local v5 = bit32.band(bit32.rshift(v3, 16) * 51819 + v4 * 34283, 65535)
	local v6 = bit32.band(v4 * 51819 + bit32.lshift(v5, 16), 4294967295)

	local v7 = bit32.bxor(v6, (bit32.rshift(v6, 13)))
	local v8 = bit32.band(v7, 65535)
	local v9 = bit32.band(bit32.rshift(v7, 16) * 44597 + v8 * 49842, 65535)
	local v10 = bit32.band(v8 * 44597 + bit32.lshift(v9, 16), 4294967295)

	return bit32.bxor(v10, (bit32.rshift(v10, 16))) / 4294967296
end

function ShopButtonTest.groupOf(p)
	if not ShopButtonTest.ON then
		return nil
	end

	if isStudio then
		local attribute = workspace:GetAttribute(ShopButtonTest.STUDIO_SWITCH)

		for k, v in ShopButtonTest.GROUPS do
			if attribute == k or attribute == v.style then
				return k
			end
		end
	end

	return if draw(p.UserId) < ShopButtonTest.SHARE_A then "A" else "B"
end

function ShopButtonTest.styleFor(p)
	local group = ShopButtonTest.groupOf(p)

	if group then
		return ShopButtonTest.GROUPS[group].style
	end

	return ShopButtonTest.WINNER
end

function ShopButtonTest.labelOf(p)
	local sizeGroup = ShopButtonTest.sizeGroupOf(p)

	if sizeGroup then
		return ShopButtonTest.SIZE_GROUPS[sizeGroup].label
	end

	local group = ShopButtonTest.groupOf(p)

	if group then
		return ShopButtonTest.GROUPS[group].label
	end

	if ShopButtonTest.LOG_AFTER then
		return ShopButtonTest.AFTER_LABEL
	end

	return nil
end

function ShopButtonTest.sizeGroupOf(p)
	if workspace:GetAttribute(ShopButtonTest.SIZE_ATTR) ~= "test" then
		return nil
	end

	if isStudio then
		local attribute = workspace:GetAttribute(ShopButtonTest.SIZE_SWITCH)

		if attribute == "A" or attribute == "B" then
			return attribute
		end
	end

	local attribute = workspace:GetAttribute(ShopButtonTest.SIZE_SHARE_ATTR)

	if ((type(attribute) ~= "number" or attribute ~= attribute) and 0.5 or math.clamp(attribute, 0, 1)) > draw(p.UserId, ShopButtonTest.SIZE_TEST) then
		return "B"
	end

	return "A"
end

function ShopButtonTest.packShare()
	if ReplicatedStorage:GetAttribute(ShopButtonTest.PACK_ON_ATTR) ~= true then
		return nil
	end

	local attribute = ReplicatedStorage:GetAttribute(ShopButtonTest.PACK_SHARE_ATTR)

	if type(attribute) == "number" and attribute == attribute then
		return (math.clamp(attribute, 0, 1))
	end

	return 1
end

function ShopButtonTest.packGroupOf(p)
	local packShare = ShopButtonTest.packShare()

	if not packShare then
		return nil
	end

	if isStudio then
		local attribute = workspace:GetAttribute(ShopButtonTest.PACK_SWITCH)

		if attribute == "A" or attribute == "B" then
			return attribute
		end
	end

	if mixedDraw(p.UserId, ShopButtonTest.PACK_TEST) < packShare then
		return "B"
	end

	return "A"
end

function ShopButtonTest.packLabelOf(p)
	local packShare = ShopButtonTest.packShare()

	if not packShare or packShare >= 1 then
		return nil
	end

	local packGroup = ShopButtonTest.packGroupOf(p)

	if packGroup then
		return ShopButtonTest.PACK_GROUPS[packGroup].label
	end

	return nil
end

function ShopButtonTest.updatedMenu(p)
	if workspace:GetAttribute(ShopButtonTest.SIZE_ATTR) == "B" then
		return true
	end

	local sizeGroup = ShopButtonTest.sizeGroupOf(p)
	return sizeGroup ~= nil and ShopButtonTest.SIZE_GROUPS[sizeGroup].updated
end

return ShopButtonTest