local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local Locker = require((Game:WaitForChild("Locker")))
local ClubKits = require((Game:WaitForChild("ClubKits")))
local Clubs = require((Game:WaitForChild("Clubs")))

local Portraits = {
	LOBBY = "Lobby",
	BOARDS = "Leaderboards",
	FRAME = "Player Frame",
	BODY = "Mannequin",
	KIT_PARTS = { "Chest", "LeftUpperArm", "RightUpperArm" },
	WAIT = 300,
	PART_WAIT = 20,
	DETAIL_APART = 140,
	SHIRTS_APART = 120,
	PICKS = 5
}

local function shuffled(p, object)
	local clone = table.clone(p)

	for i = #clone, 2, -1 do
		local integer = object:NextInteger(1, i)
		local v = clone[integer]
		local v2 = clone[i]
		clone[i] = v
		clone[integer] = v2
	end

	return clone
end

local function pickKits(picks: number, random)
	local v = {}

	for _, v2 in ClubKits.PATTERNS do
		if not v2.moving then
			table.insert(v, v2.n)
		end
	end

	local v2 = shuffled(v, random)
	local v3 = {}

	for i = 1, Clubs.pickable() do
		table.insert(v3, i)
	end

	local v4 = shuffled(v3, random)

	local v5 = {}

	for _, v6 in v4 do
		if picks <= #v5 then
			break
		end

		local flag = true

		for _, v7 in v5 do
			if ClubKits.distance(Clubs.color(v6), Clubs.color(v7)) < Portraits.SHIRTS_APART then
				flag = false
				break
			end
		end

		if flag then
			table.insert(v5, v6)
		end
	end

	for _, v6 in v4 do
		if picks <= #v5 then
			break
		end

		if not table.find(v5, v6) then
			table.insert(v5, v6)
		end
	end

	local kits = {}

	for i = 1, picks do
		local v6 = v5[(i - 1) % #v5 + 1]
		local v7 = {}

		for _, v8 in v4 do
			if not (v8 ~= v6 and ClubKits.distance(Clubs.color(v6), Clubs.color(v8)) >= Portraits.DETAIL_APART) then
				continue
			end

			table.insert(v7, v8)
		end

		local v8

		if #v7 > 0 then
			v8 = v7[random:NextInteger(1, #v7)]
		else
			v8 = ClubKits.contrast(v6)
		end

		table.insert(kits, {
			p = v2[(i - 1) % #v2 + 1],
			s = v6,
			a = v8,
			h = v6,
			k = v6,
			t = 0
		})
	end

	return kits
end

local v = nil
local function lookFor(count: number)
	if not v then
		local random = Random.new()
		local v2 = shuffled(Locker.SKIN_TONES, random)
		local names = {}

		for _, v3 in Locker.faces() do
			table.insert(names, v3.name)
		end

		local v3 = shuffled(names, random)
		local v4 = pickKits(Portraits.PICKS, random)
		local v5 = {}

		for i = 1, Portraits.PICKS do
			local v6 = {
				tone = v2[(i - 1) % #v2 + 1],
				face = 0,
				kit = 0
			}
			local face

			if #v3 > 0 then
				face = v3[(i - 1) % #v3 + 1]
			end

			v6.face = face
			v6.kit = v4[i]
			v5[i] = v6
		end

		v = v5
	end

	local v2 = v
	return v2[(count - 1) % #v2 + 1]
end

local v2 = nil
local function painterOf()
	if v2 ~= nil then
		return v2 or nil
	end

	local parent = script.Parent and script.Parent.Parent
	local clubKits = parent and parent:FindFirstChild("ClubKits")
	local painter = clubKits and clubKits:FindFirstChild("Painter")
	local success, result = pcall(function()
		local module = require(painter)
		return module
	end)

	if not success or type(result) ~= "table" or type(result.wear) ~= "function" then
		result = false
	end

	v2 = result
	return v2 or nil
end

local function dress(instance, data)
	if data.tone then
		MannequinRig.applyColors(instance, { Skin = Color3.fromHex(data.tone) })
		Locker.dressSkin(instance, { Skin = data.tone })
	end

	if data.face then
		Locker.dress(instance, { Expression = data.face })
	end

	local kit = data.kit

	if not kit then
		return
	end

	local color = Clubs.color(kit.s)
	local partsByChildName = {}

	for _, childName in Portraits.KIT_PARTS do
		local part = instance:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		BodyLook.setColor(part, color)
		partsByChildName[childName] = part
	end

	local v3 = painterOf()

	if v3 and next(partsByChildName) ~= nil then
		v3.wear(instance, partsByChildName, ClubKits.packKit(kit))
	end
end

local v3 = {}
local count = 0

local function onFrame(model)
	if model.Name ~= Portraits.FRAME or not model:IsA("Model") then
		return
	end

	task.spawn(function()
		local model2 = model:WaitForChild(Portraits.BODY, Portraits.PART_WAIT)

		if not model2 or not model2:IsA("Model") or v3[model2] then
			return
		end

		for _, childName in { "Head", table.unpack(Portraits.KIT_PARTS) } do
			if not model2:WaitForChild(childName, Portraits.PART_WAIT) then
				return
			end
		end

		if v3[model2] then
			return
		end

		v3[model2] = true
		model2.Destroying:Once(function()
			v3[model2] = nil
		end)
		count += 1
		local success, result = pcall(dress, model2, lookFor(count))

		if not success then
			warn("[Leaderboards] portrait: " .. tostring(result))
		end
	end)
end

local flag = false

function Portraits.start()
	if flag then
		return
	end

	flag = true
	local child = workspace:WaitForChild(Portraits.LOBBY, Portraits.WAIT)
	local child2 = child and child:WaitForChild(Portraits.BOARDS, Portraits.WAIT)

	if not child2 then
		return
	end

	local assets = Locker.assets()

	if assets then
		assets:WaitForChild("Faces", Portraits.PART_WAIT)
	end

	child2.ChildAdded:Connect(onFrame)

	for _, model in child2:GetChildren() do
		if model.Name == Portraits.FRAME and model:IsA("Model") then
			task.spawn(function()
				local model2 = model:WaitForChild(Portraits.BODY, Portraits.PART_WAIT)

				if not model2 or not model2:IsA("Model") or v3[model2] then
					return
				end

				for _, childName in { "Head", table.unpack(Portraits.KIT_PARTS) } do
					if not model2:WaitForChild(childName, Portraits.PART_WAIT) then
						return
					end
				end

				if v3[model2] then
					return
				end

				v3[model2] = true
				model2.Destroying:Once(function()
					v3[model2] = nil
				end)
				count += 1
				local success, result = pcall(dress, model2, lookFor(count))

				if not success then
					warn("[Leaderboards] portrait: " .. tostring(result))
				end
			end)
		end
	end
end

return Portraits