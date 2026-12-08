local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local parent = script.Parent
local BodyLook = require((parent:WaitForChild("BodyLook")))

local KitNumber = {
	["NAME"] = nil,
	["NAME"] = nil,
	["NAME"] = nil,
	["NAME"] = nil,
	["NAME"] = nil,
	["NAME"] = nil,
	["NAME"] = nil,
	["NAME"] = nil,
	NAME = "KitNumber",
	ATTR = "KitNumber",
	WELD = "KitNumberWeld",
	RING = "KitNumberRing",
	TAG = "KitNumberPiece",
	ASSETS = "KitNumberAssets",
	ON = "Chest",
	KIT_SHIFT = Vector3.new(-0.00026, 0.20586, 0.00887),
	ORDER = { "00", "0" }
}

for i = 1, 99 do
	table.insert(KitNumber.ORDER, (tostring(i)))
end

local color = Color3.fromHex("F4F4F2")
local color2 = Color3.fromHex("1C2660")

local v = nil
local v2 = nil
local function clubModules(): boolean
	if v ~= nil then
		return v ~= false and v2 ~= false
	end

	local success, result = pcall(function()
		return require((parent:FindFirstChild("ClubKits")))
	end)

	local success2, result2 = pcall(function()
		return require((parent:FindFirstChild("Clubs")))
	end)

	if not success or type(result) ~= "table" then
		result = false
	end

	v = result

	if not success2 or type(result2) ~= "table" then
		result2 = false
	end

	v2 = result2

	return v ~= false and v2 ~= false
end

function KitNumber.valid(value)
	if type(value) ~= "string" then
		return nil
	end

	if value == "00" then
		return "00"
	end

	if string.match(value, "^%d$") or string.match(value, "^[1-9]%d$") then
		return value
	end

	return nil
end

function KitNumber.layout(value: string)
	if #value == 1 then
		return {
			{ value, "C" }
		}
	end

	local v3 = string.sub(value, 1, 1)
	local v4 = string.sub(value, 2, 2)
	return {
		{ v3, v4 == "1" and "L1" or "L" },
		{ v4, v3 == "1" and "R1" or "R" }
	}
end

function KitNumber.step(p: string?, p2: number)
	local index

	if p then
		index = table.find(KitNumber.ORDER, p)
	end

	if index then
		local v3 = #KitNumber.ORDER
		return KitNumber.ORDER[(index - 1 + p2) % v3 + 1]
	end

	return if p2 > 0 then "1" else "99"
end

local function isLight(color3: Color3): boolean -- 1 equivalent call inferred from this helper
	if clubModules() and type(v2.isLight) == "function" then
		local success, result = pcall(v2.isLight, color3)

		if success then
			return result == true
		end
	end

	return 0.299 * color3.R + 0.587 * color3.G + 0.114 * color3.B > 0.62
end

function KitNumber.colors(instance, value: string?, color3: Color3?)
	if value == nil and instance then
		value = instance:GetAttribute("ClubKit")

		if type(value) ~= "string" or value == "" then
			value = nil
		end
	end

	if value and clubModules() then
		local success, result = pcall(v.unpackKit, value)

		if success and result then
			local rgb = v.rgb(result, "s")
			local rgb2 = v.rgb(result, "a")

			if v.distance(rgb2, rgb) >= (v.CLASH or 160) then
				return rgb2, rgb
			end

			return v2.color(v.contrast(result.s)), rgb
		end
	end

	if color3 == nil and instance then
		color3 = instance:GetAttribute("KitColor")

		if typeof(color3) ~= "Color3" then
			local part = instance:FindFirstChild(KitNumber.ON)

			if part and part:IsA("BasePart") then
				color3 = part.Color
			else
				color3 = nil
			end
		end
	end

	local v3 = color3 or Color3.fromRGB(52, 84, 218)
	local light = isLight(v3) -- inferred equivalent call
	local v4 = if light then color2 else color
	return v4, v3
end

local function assets() -- 1 equivalent call inferred from this helper
	return ReplicatedStorage:FindFirstChild(KitNumber.ASSETS)
end

function KitNumber.on(instance)
	return KitNumber.valid(instance:GetAttribute(KitNumber.ATTR))
end

function KitNumber.off(instance)
	for _, part in instance:GetChildren() do
		if part.Name == KitNumber.NAME and part:IsA("BasePart") then
			part:Destroy()
		end
	end

	if instance:GetAttribute(KitNumber.ATTR) ~= nil then
		instance:SetAttribute(KitNumber.ATTR, nil)
	end
end

local function pieces(instance)
	local parts = {}

	for _, part in instance:GetChildren() do
		if part.Name == KitNumber.NAME and part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end

	return parts
end

function KitNumber.recolor(p, color3: Color3?, color4: Color3?)
	local v3 = pieces(p)

	if #v3 == 0 then
		return
	end

	if not (color3 and color4) then
		local colors, v4 = KitNumber.colors(p)
		color3 = color3 or colors
		color4 = color4 or v4
	end

	for _, v4 in v3 do
		local color5

		if v4:GetAttribute(KitNumber.RING) == true then
			color5 = color4
		else
			color5 = color3
		end

		if v4.Color ~= color5 then
			v4.Color = color5
		end
	end
end

function KitNumber.wear(parent2, p, color3: Color3?, color4: Color3?): boolean
	local valid = KitNumber.valid(p)
	local part = parent2:FindFirstChild(KitNumber.ON)
	local v3

	if part and part:IsA("BasePart") then
		v3 = BodyLook.of(part)
	end

	local v4 = assets() -- inferred equivalent call

	if not valid or not v3 or not v4 or ReplicatedStorage:GetAttribute(BodyLook.OLD_ATTR) == true then
		KitNumber.off(parent2)
		return false
	end

	if parent2:GetAttribute(KitNumber.ATTR) == valid and #pieces(parent2) > 0 then
		KitNumber.recolor(parent2, color3, color4)
		return true
	end

	local v5 = {}

	for _, v6 in KitNumber.layout(valid) do
		for _, v7 in { "", "Ring" } do
			local part2 = v4:FindFirstChild(v6[1] .. v6[2] .. v7)
			local at = part2 and part2:GetAttribute("At")

			if part2 and part2:IsA("BasePart") and typeof(at) == "Vector3" then
				table.insert(v5, {
					template = part2,
					at = at,
					ring = v7 == "Ring"
				})
			else
				KitNumber.off(parent2)
				return false
			end
		end
	end

	KitNumber.off(parent2)

	if not (color3 and color4) then
		local colors, v6 = KitNumber.colors(parent2)
		color4 = color4 or v6
		color3 = color3 or colors
	end

	local offset = BodyLook.offset(part, v3)

	if BodyLook.isKit(v3) then
		offset *= CFrame.new(KitNumber.KIT_SHIFT)
	end

	for _, v6 in v5 do
		local clone = v6.template:Clone()
		clone.Name = KitNumber.NAME

		for k in clone:GetAttributes() do
			clone:SetAttribute(k, nil)
		end

		clone.Anchored = false
		clone.Massless = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.CastShadow = false
		local color5 = if v6.ring then color4 else color3
		clone.Color = color5

		if v6.ring then
			clone:SetAttribute(KitNumber.RING, true)
		end

		local c0 = offset * CFrame.new(v6.at)
		clone.CFrame = part.CFrame * c0
		local weld = Instance.new("Weld")
		weld.Name = KitNumber.WELD
		weld.Part0 = part
		weld.Part1 = clone
		weld.C0 = c0
		weld.C1 = CFrame.identity
		weld.Parent = clone
		clone:AddTag(KitNumber.TAG)
		clone.Parent = parent2
	end

	parent2:SetAttribute(KitNumber.ATTR, valid)
	return true
end

local v3 = {}

function KitNumber.watch(instance)
	if v3[instance] then
		return
	end

	local function recolor()
		task.defer(function()
			if instance.Parent then
				KitNumber.recolor(instance)
			end
		end)
	end
	v3[instance] = {
		instance:GetAttributeChangedSignal("ClubKit"):Connect(recolor),
		instance:GetAttributeChangedSignal("KitColor"):Connect(recolor)
	}
	instance.Destroying:Connect(function()
		local v4 = v3[instance]
		v3[instance] = nil

		for _, connection in v4 or {} do
			connection:Disconnect()
		end
	end)
end

local v4 = {}

local function unbind(part) -- 1 equivalent call inferred from this helper
	local v5 = v4[part]

	if v5 then
		v4[part] = nil

		for _, connection in v5 do
			connection:Disconnect()
		end
	end
end

local function bind(part)
	if not part:IsA("BasePart") or v4[part] then
		return
	end

	local weld = part:FindFirstChild(KitNumber.WELD)
	local part0

	if weld and weld:IsA("Weld") then
		part0 = weld.Part0
	end

	if not part0 or part0.Parent == nil or part0.Parent ~= part.Parent then
		return
	end

	local v5 = BodyLook.of(part0) or part0
	local connections = {}
	local function ltm() -- 1 equivalent call inferred from this helper
		local localTransparencyModifier = v5.LocalTransparencyModifier

		if part.LocalTransparencyModifier ~= localTransparencyModifier then
			part.LocalTransparencyModifier = localTransparencyModifier
		end
	end

	ltm() -- inferred equivalent call
	table.insert(connections, v5:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(ltm))
	table.insert(connections, part:GetPropertyChangedSignal("Parent"):Connect(function()
		unbind(part) -- inferred equivalent call
	end))
	v4[part] = connections
end

local v5 = false
function KitNumber.start()
	if v5 or not RunService:IsClient() then
		return
	end

	v5 = true
	CollectionService:GetInstanceAddedSignal(KitNumber.TAG):Connect(function(p)
		task.defer(bind, p)
	end)
	CollectionService:GetInstanceRemovedSignal(KitNumber.TAG):Connect(unbind)

	for _, v6 in CollectionService:GetTagged(KitNumber.TAG) do
		bind(v6)
	end
end

return KitNumber