local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local BodyLook = {}
BodyLook.NAME = "Look"
BodyLook.WELD = "LookWeld"
BodyLook.SKIN = "SkinLook"
BodyLook.SKIN_WELD = "SkinLookWeld"
BodyLook.TAG = "MannequinLook"
BodyLook.OFFSET_ATTR = "LookOffset"
BodyLook.HIT_ATTR = "LookHitTransparency"
BodyLook.CONFIG = "bodyOldLook"
BodyLook.OLD_ATTR = "BodyOldLook"
BodyLook.KIT_CONFIG = "kitLook"
BodyLook.KIT_ATTR = "BodyKitLook"
BodyLook.KIND_ATTR = "LookKind"
BodyLook.WAIT_TAG = "MannequinWaitingLook"
BodyLook.WAIT_NAME = "BoldLook"
BodyLook.WAIT_WELD = "BoldLookWeld"
BodyLook.AS_ATTR = "LookAs"
BodyLook.SHOW_ATTR = "LookTransparency"
BodyLook.FACE_ATTR = "LookFace"
BodyLook.ON_ATTR = "LookOn"
BodyLook.PARTS = {
	"Pelvis",
	"Chest",
	"LeftUpperArm",
	"LeftForearm",
	"RightUpperArm",
	"RightForearm",
	"LeftThigh",
	"LeftShin",
	"RightThigh",
	"RightShin"
}

BodyLook.ALL = table.clone(BodyLook.PARTS)
table.insert(BodyLook.ALL, "Head")
table.insert(BodyLook.ALL, "LeftHand")
table.insert(BodyLook.ALL, "RightHand")
table.insert(BodyLook.ALL, "LeftFoot")
table.insert(BodyLook.ALL, "RightFoot")

local v = { LeftHand = true, RightHand = true }

BodyLook.GLOVES = { Color3.fromRGB(46, 200, 120) }

local names = { BodyLook.NAME, BodyLook.SKIN }
BodyLook.NAMES = names

BodyLook.LONG_SHORTS = "KitLongShorts"
BodyLook.SOCK_SKIN = "KitSockSkin"
BodyLook.PIECES = { BodyLook.LONG_SHORTS, BodyLook.SOCK_SKIN }

local v2 = { BodyLook.NAME, BodyLook.SKIN, BodyLook.LONG_SHORTS, BodyLook.SOCK_SKIN }
local set = { [BodyLook.LONG_SHORTS] = true, [BodyLook.SOCK_SKIN] = true }

local function child(instance, childName: string) -- 6 equivalent calls inferred from this helper
	local part = instance:FindFirstChild(childName)
	return if part and part:IsA("BasePart") then part else nil
end

function BodyLook.of(instance)
	return child(instance, BodyLook.NAME) -- inferred equivalent call
end

function BodyLook.skinOf(instance)
	return child(instance, BodyLook.SKIN) -- inferred equivalent call
end

function BodyLook.looks(instance)
	local result = {}

	for _, v3 in v2 do
		local part = child(instance, v3) -- inferred equivalent call

		if part then
			table.insert(result, part)
		end
	end

	return result
end

function BodyLook.isLook(part)
	local parent = part.Parent
	local name = part.Name
	local v3

	if name == BodyLook.NAME or name == BodyLook.SKIN or name == BodyLook.WAIT_NAME or set[name] == true then
		v3 = part:IsA("BasePart")

		if v3 then
			if parent == nil then
				return false
			end

			return (parent:IsA("BasePart"))
		end
	else
		return false
	end

	return v3
end

function BodyLook.isPiece(part)
	return set[part.Name] == true and part:IsA("BasePart")
end

function BodyLook.isSkin(p): boolean
	return p.Name == BodyLook.SKIN or p.Name == BodyLook.SOCK_SKIN
end

function BodyLook.isKit(instance): boolean
	return instance:GetAttribute(BodyLook.KIND_ATTR) == "Kit"
end

function BodyLook.kind(instance): nil | string
	local chest = instance:FindFirstChild("Chest")
	local v3

	if chest then
		v3 = BodyLook.of(chest)
	end

	if not v3 then
		return nil
	end

	return if BodyLook.isKit(v3) then "Kit" else "Bold"
end

function BodyLook.shown(instance): boolean
	if instance.Transparency < 1 then
		return true
	end

	for _, v3 in names do
		local part = child(instance, v3) -- inferred equivalent call

		if part and part.Transparency < 1 then
			return true
		end
	end

	return false
end

function BodyLook.drawn(p)
	return not BodyLook.isLook(p) and BodyLook.shown(p)
end

local v3 = nil
local function rgbKey(color: Color3) -- 3 equivalent calls inferred from this helper
	return math.round(color.R * 255) * 65536 + math.round(color.G * 255) * 256 + math.round(color.B * 255)
end

local function glove(color: Color3): boolean
	local v4 = rgbKey(color) -- inferred equivalent call

	for _, v5 in BodyLook.GLOVES do
		if rgbKey(v5) == v4 then -- inferred equivalent call
			return true
		end
	end

	if v3 then
		return v3[v4] == true
	end

	local clubs = script.Parent and script.Parent:FindFirstChild("Clubs")
	local success, result = pcall(function()
		if clubs and clubs:IsA("ModuleScript") then
			local module = require(clubs)
			return module
		end

		return nil
	end)

	if not success or type(result) ~= "table" or type(result.COLORS) ~= "table" then
		return false
	end

	local set2 = {}

	for _, v5 in result.COLORS do
		if not (type(v5) == "table" and typeof(v5.color) == "Color3") then
			continue
		end

		set2[rgbKey(v5.color)] = true -- inferred equivalent call
	end

	v3 = set2

	return v3[v4] == true
end

function BodyLook.skinColor(instance)
	if v[instance.Name] and glove(instance.Color) then
		return instance.Color
	end

	local parent = instance.Parent
	local head

	if parent then
		head = parent:FindFirstChild("Head")
	end

	if head and head:IsA("BasePart") then
		return head.Color
	end

	local skinColor

	if parent then
		skinColor = parent:GetAttribute("SkinColor")
	end

	return if typeof(skinColor) == "Color3" then skinColor else nil
end

local function paintSkin(instance) -- 2 equivalent calls inferred from this helper
	local part = child(instance, BodyLook.SKIN) -- inferred equivalent call
	local color

	if part then
		color = BodyLook.skinColor(instance)
	end

	if part and color and part.Color ~= color then
		part.Color = color
	end
end

function BodyLook:setColor(color: Color3)
	self.Color = color
	local v4 = BodyLook.of(self)

	if v4 then
		v4.Color = color
	end

	if self.Name == "Head" then
		local parent = self.Parent

		if parent then
			for _, part in parent:GetChildren() do
				if part:IsA("BasePart") then
					paintSkin(part) -- inferred equivalent call
				end
			end
		end
	else
		paintSkin(self) -- inferred equivalent call
	end
end

function BodyLook.offset(instance, instance2)
	for _, weld in instance:GetChildren() do
		if weld:IsA("Weld") and weld.Part1 == instance2 then
			return weld.C0 * weld.C1:Inverse()
		end
	end

	local attribute = instance2:GetAttribute(BodyLook.OFFSET_ATTR)

	if typeof(attribute) == "Vector3" then
		return (CFrame.new(attribute))
	end

	return CFrame.identity
end

function BodyLook.follow(instance)
	for _, childName in BodyLook.ALL do
		local part = instance:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		for _, v4 in v2 do
			local part2 = child(part, v4) -- inferred equivalent call

			if part2 then
				part2.CFrame = part.CFrame * BodyLook.offset(part, part2)
			end
		end
	end
end

local function unweld(parent, p)
	for _, weld in parent:GetChildren() do
		if weld:IsA("Weld") and weld.Part1 == p then
			weld:Destroy()
		end
	end
end

function BodyLook.strip(instance)
	local parent = instance.Parent

	if parent and parent:IsA("BasePart") then
		unweld(parent, instance)
		local v4 = false

		for _, childName in names do
			local child2 = parent:FindFirstChild(childName)

			if child2 and child2 ~= instance then
				v4 = true
			end
		end

		if not v4 then
			local attribute = parent:GetAttribute(BodyLook.HIT_ATTR)
			parent.Transparency = type(attribute) ~= "number" and 0 or attribute
			parent:SetAttribute(BodyLook.HIT_ATTR, nil)
		end
	end

	instance:Destroy()
end

function BodyLook:wake()
	local parent = self.Parent
	local attribute = self:GetAttribute(BodyLook.AS_ATTR)

	if
		not self:IsA("BasePart")
		or not parent
		or not parent:IsA("BasePart")
		or attribute ~= BodyLook.NAME and attribute ~= BodyLook.SKIN
	then
		return
	end

	local child2 = parent:FindFirstChild(attribute)

	if child2 and child2 ~= self then
		unweld(parent, child2)
		child2:Destroy()
	end

	if parent:GetAttribute(BodyLook.HIT_ATTR) == nil then
		parent:SetAttribute(BodyLook.HIT_ATTR, parent.Transparency)
	end

	parent.Transparency = 1

	for _, weld in parent:GetChildren() do
		if not (weld:IsA("Weld") and weld.Part1 == self) then
			continue
		end

		local name

		if attribute == BodyLook.NAME then
			name = BodyLook.WELD
		else
			name = BodyLook.SKIN_WELD
		end

		weld.Name = name
	end

	self.Name = attribute
	local attribute2 = self:GetAttribute(BodyLook.SHOW_ATTR)
	self.Transparency = type(attribute2) ~= "number" and 0 or attribute2
	self:RemoveTag(BodyLook.WAIT_TAG)
	self:AddTag(BodyLook.TAG)
end

function BodyLook.drop(instance)
	local parent = instance.Parent

	if parent then
		unweld(parent, instance)
	end

	instance:Destroy()
end

local flag = false
function BodyLook.settle(flag2: boolean, flag3: boolean)
	if flag then
		return
	end

	flag = true
	local function onLook(p) -- 1 equivalent call inferred from this helper
		if flag3 or not flag2 and BodyLook.isKit(p) then
			BodyLook.strip(p)
		end
	end
	local function onWaiting(p) -- 1 equivalent call inferred from this helper
		if flag3 or flag2 then
			BodyLook.drop(p)
		else
			BodyLook.wake(p)
		end
	end
	CollectionService:GetInstanceAddedSignal(BodyLook.TAG):Connect(onLook)
	CollectionService:GetInstanceAddedSignal(BodyLook.WAIT_TAG):Connect(onWaiting)

	for _, v4 in CollectionService:GetTagged(BodyLook.TAG) do
		onLook(v4) -- inferred equivalent call
	end

	for _, v4 in CollectionService:GetTagged(BodyLook.WAIT_TAG) do
		onWaiting(v4) -- inferred equivalent call
	end
end

local v4 = {}
local isClient = RunService:IsClient()

local function unbind(part) -- 1 equivalent call inferred from this helper
	local v5 = v4[part]

	if v5 then
		v4[part] = nil

		for _, connection in v5 do
			connection:Disconnect()
		end
	end
end

function BodyLook.faceKey(instance, p)
	local lockerExpression = instance:GetAttribute("LockerExpression")
	local success, result = pcall(function()
		return (tostring(p.ColorMap))
	end)

	return tostring(lockerExpression) .. "|" .. (not success and "?" or result) .. "|" .. tostring(p.Color)
end

local function syncFace(parent, instance)
	local surfaceAppearance = instance:FindFirstChildOfClass("SurfaceAppearance")
	local v5

	if surfaceAppearance then
		v5 = BodyLook.faceKey(instance, surfaceAppearance)
	end

	local v6 = nil

	for _, surfaceAppearance2 in parent:GetChildren() do
		if not surfaceAppearance2:IsA("SurfaceAppearance") then
			continue
		end

		if v5 and not v6 and surfaceAppearance2:GetAttribute(BodyLook.FACE_ATTR) == v5 then
			v6 = surfaceAppearance2
		else
			surfaceAppearance2:Destroy()
		end
	end

	if surfaceAppearance and not v6 then
		local clone = surfaceAppearance:Clone()
		clone:SetAttribute(BodyLook.FACE_ATTR, v5)
		clone.Parent = parent
	end
end
BodyLook.syncFace = syncFace

function BodyLook.fitHead(p)
	local parent = BodyLook.of(p)

	if not parent then
		return
	end

	parent.CFrame = p.CFrame * BodyLook.offset(p, parent)
	parent.Color = p.Color
	syncFace(parent, p)
end

local function bind(part)
	if not part:IsA("BasePart") or v4[part] then
		return
	end

	local parent = part.Parent

	if not (parent and parent:IsA("BasePart")) then
		return
	end

	local connections = {}
	local skin = BodyLook.isSkin(part)
	local parent2 = parent.Parent
	local function color() -- 1 equivalent call inferred from this helper
		local color2

		if skin then
			color2 = BodyLook.skinColor(parent)
		else
			color2 = parent.Color
		end

		if color2 and part.Color ~= color2 then
			part.Color = color2
		end
	end

	color() -- inferred equivalent call
	table.insert(connections, parent:GetPropertyChangedSignal("Color"):Connect(color))

	if skin and parent2 then
		local head = parent2:FindFirstChild("Head")

		if head and head ~= parent and head:IsA("BasePart") then
			table.insert(connections, head:GetPropertyChangedSignal("Color"):Connect(color))
		end

		table.insert(connections, parent2:GetAttributeChangedSignal("SkinColor"):Connect(color))
	end

	if not skin and parent.Name == "Head" and BodyLook.isKit(part) then
		local flag2 = false
		local function face() -- 2 equivalent calls inferred from this helper
			if flag2 then
				return
			end

			flag2 = true
			task.defer(function()
				flag2 = false

				if part.Parent == parent then
					syncFace(part, parent)
				end
			end)
		end

		face() -- inferred equivalent call

		local function onChild(surfaceAppearance)
			if surfaceAppearance:IsA("SurfaceAppearance") then
				face() -- inferred equivalent call
			end
		end
		table.insert(connections, parent.ChildAdded:Connect(onChild))
		table.insert(connections, parent.ChildRemoved:Connect(onChild))
		table.insert(connections, parent:GetAttributeChangedSignal("LockerExpression"):Connect(face))
		table.insert(connections, part.ChildAdded:Connect(onChild))
	end

	if isClient then
		local function ltm() -- 1 equivalent call inferred from this helper
			local localTransparencyModifier = parent.LocalTransparencyModifier

			if part.LocalTransparencyModifier ~= localTransparencyModifier then
				part.LocalTransparencyModifier = localTransparencyModifier
			end
		end

		ltm() -- inferred equivalent call
		table.insert(connections, parent:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(ltm))
	end

	table.insert(connections, part:GetPropertyChangedSignal("Parent"):Connect(function()
		unbind(part) -- inferred equivalent call

		if part.Parent and part:IsDescendantOf(game) and part:HasTag(BodyLook.TAG) then
			bind(part)
		end
	end))
	v4[part] = connections
end

local flag2 = false

function BodyLook.start()
	if flag2 then
		return
	end

	flag2 = true
	CollectionService:GetInstanceAddedSignal(BodyLook.TAG):Connect(bind)
	CollectionService:GetInstanceRemovedSignal(BodyLook.TAG):Connect(unbind)

	for _, v5 in CollectionService:GetTagged(BodyLook.TAG) do
		bind(v5)
	end
end

return BodyLook