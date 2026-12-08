local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local BodyLook = require((Game:WaitForChild("BodyLook")))

local Armband = {}
Armband.NAME = "ClubArmband"
Armband.ARM = "LeftUpperArm"
Armband.STYLE = "ArmStyle"
Armband.WELD = "ArmbandWeld"

local function assets() -- 1 equivalent call inferred from this helper
	local clubKitAssets = ReplicatedStorage:FindFirstChild("ClubKitAssets")
	local armband = clubKitAssets and clubKitAssets:FindFirstChild("Armband")
	local armbandStyles = clubKitAssets and clubKitAssets:FindFirstChild("ArmbandStyles")

	if armband and armband:IsA("BasePart") and armbandStyles then
		return armband, armbandStyles
	end

	return nil, nil
end

local function onLook(p): boolean -- 3 equivalent calls inferred from this helper
	return p ~= nil and BodyLook.of(p) ~= nil and ReplicatedStorage:GetAttribute(BodyLook.OLD_ATTR) ~= true
end

local function onKit(p) -- 2 equivalent calls inferred from this helper
	local v

	if p and onLook(p) then -- inferred equivalent call
		v = BodyLook.of(p)
	end

	return v ~= nil and BodyLook.isKit(v)
end

function Armband.offset(p)
	local clubKitAssets = ReplicatedStorage:FindFirstChild("ClubKitAssets")
	local armband = clubKitAssets and clubKitAssets:FindFirstChild("Armband")
	local armbandStyles = clubKitAssets and clubKitAssets:FindFirstChild("ArmbandStyles")

	if not (armband and armband:IsA("BasePart") and armbandStyles) then
		armband = nil
	end

	local v

	if armband then
		v = onKit(p) and armband:GetAttribute("KitOffset") -- inferred equivalent call
	else
		v = armband
	end

	if typeof(v) ~= "Vector3" then
		if armband then
			v = onLook(p) and armband:GetAttribute("LookOffset") -- inferred equivalent call
		else
			v = armband
		end
	end

	if typeof(v) ~= "Vector3" then
		v = armband and armband:GetAttribute("ArmOffset")
	end

	if typeof(v) == "Vector3" then
		return (CFrame.new(v))
	end

	return CFrame.identity
end

function Armband.make(childName: string, color: Color3?, p)
	local armband, armbandStyles = assets() -- inferred equivalent call
	local surfaceAppearance = armbandStyles and armbandStyles:FindFirstChild(childName)

	if not (armband and surfaceAppearance and surfaceAppearance:IsA("SurfaceAppearance")) then
		return nil
	end

	local clone = armband:Clone()
	clone.Name = Armband.NAME
	local v = onKit(p) -- inferred equivalent call
	local v2

	if v then
		v2 = armband:GetAttribute("KitScale")
	end

	if typeof(v2) ~= "Vector3" then
		v2 = armband:GetAttribute("LookScale")
	end

	if typeof(v2) == "Vector3" and onLook(p) then -- inferred equivalent call
		clone.Size = armband.Size * v2
	end

	for k in clone:GetAttributes() do
		clone:SetAttribute(k, nil)
	end

	for _, child in clone:GetChildren() do
		child:Destroy()
	end

	clone.Anchored = false
	clone.Massless = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	local base = surfaceAppearance:GetAttribute("Base")

	if childName == "club" and color then
		clone.Color = color
	elseif typeof(base) == "Color3" then
		clone.Color = base
	end

	local clone_2 = surfaceAppearance:Clone()
	clone_2.Parent = clone
	clone:SetAttribute(Armband.STYLE, childName)
	return clone
end

function Armband.on(instance)
	local part = instance:FindFirstChild(Armband.NAME)
	return if part and part:IsA("BasePart") then part else nil
end

function Armband.off(instance)
	for _, child in instance:GetChildren() do
		if child.Name == Armband.NAME then
			child:Destroy()
		end
	end
end

function Armband.same(instance, p: string, color: Color3?): boolean
	if instance:GetAttribute(Armband.STYLE) == p then
		return p ~= "club" or color == nil or instance.Color == color
	end

	return false
end

function Armband.wear(parent, p: string, color: Color3?)
	local part = parent:FindFirstChild(Armband.ARM)

	if not (part and part:IsA("BasePart")) then
		return nil
	end

	local v = Armband.make(p, color, part)

	if not v then
		return nil
	end

	Armband.off(parent)
	local offset = Armband.offset(part)
	v.CFrame = part.CFrame * offset
	local weld = Instance.new("Weld")
	weld.Name = Armband.WELD
	weld.Part0 = part
	weld.Part1 = v
	weld.C0 = offset
	weld.C1 = CFrame.identity
	weld.Parent = v
	v.Parent = parent
	return v
end

return Armband