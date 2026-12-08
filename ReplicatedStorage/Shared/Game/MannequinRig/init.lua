local BodyLook = require((script.Parent:WaitForChild("BodyLook")))

local MannequinRig = {}

MannequinRig.PARTS = {
	"Pelvis",
	"Chest",
	"Head",
	"LeftUpperArm",
	"LeftForearm",
	"LeftHand",
	"RightUpperArm",
	"RightForearm",
	"RightHand",
	"LeftThigh",
	"LeftShin",
	"LeftFoot",
	"RightThigh",
	"RightShin",
	"RightFoot"
}

MannequinRig.JOINTS = {
	"Waist",
	"Neck",
	"LeftShoulder",
	"LeftElbow",
	"LeftWrist",
	"RightShoulder",
	"RightElbow",
	"RightWrist",
	"LeftHip",
	"LeftKnee",
	"LeftAnkle",
	"RightHip",
	"RightKnee",
	"RightAnkle"
}

MannequinRig.COLOR_SLOTS = {
	Kit = {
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
	},
	Glove = { "LeftHand", "RightHand" },
	Boot = { "LeftFoot", "RightFoot" },
	Skin = { "Head" },
	Hair = { "Hair" }
}

MannequinRig.BLACK_BOOT = Color3.fromHex("1C1C20")

MannequinRig.PRESETS = {
	Blue = {
		Kit = Color3.fromRGB(52, 84, 218),
		Glove = Color3.fromRGB(242, 242, 246),
		Boot = MannequinRig.BLACK_BOOT,
		Skin = Color3.fromRGB(250, 236, 226),
		Hair = Color3.fromRGB(26, 26, 30)
	},
	Red = {
		Kit = Color3.fromRGB(212, 46, 52),
		Glove = Color3.fromRGB(242, 242, 246),
		Boot = MannequinRig.BLACK_BOOT,
		Skin = Color3.fromRGB(250, 236, 226),
		Hair = Color3.fromRGB(92, 58, 36)
	},
	Keeper = {
		Kit = Color3.fromRGB(242, 178, 36),
		Glove = Color3.fromRGB(46, 200, 120),
		Boot = MannequinRig.BLACK_BOOT,
		Skin = Color3.fromRGB(236, 200, 170),
		Hair = Color3.fromRGB(26, 26, 30)
	}
}

MannequinRig.KEEPER_SHADE = 0.42
MannequinRig.KEEPER_MIN_STEP = 0.25
MannequinRig.KEEPER_LIFT = 0.3

function MannequinRig.keeperKit(color: Color3)
	local hsv, v, v2 = color:ToHSV()
	local v3 = v2 * MannequinRig.KEEPER_SHADE

	if not (v2 - v3 >= MannequinRig.KEEPER_MIN_STEP) then
		v3 = math.min(1, v2 + MannequinRig.KEEPER_LIFT)
	end

	return Color3.fromHSV(hsv, v, v3)
end

function MannequinRig.keeperColors(p: string?)
	local clone = table.clone(MannequinRig.PRESETS.Keeper)
	local v

	if p and p ~= "Keeper" then
		v = MannequinRig.PRESETS[p]
	end

	if v and typeof(v.KeeperKit) == "Color3" then
		clone.Kit = v.KeeperKit
		local clubKit

		if type(v.KeeperClubKit) == "string" then
			clubKit = v.KeeperClubKit
		end

		clone.ClubKit = clubKit

		if typeof(v.KeeperGlove) == "Color3" then
			clone.Glove = v.KeeperGlove
			return clone
		end
	elseif v and typeof(v.Kit) == "Color3" then
		clone.Kit = MannequinRig.keeperKit(v.Kit)
	end

	return clone
end

local function part(instance, childName: string) -- 1 equivalent call inferred from this helper
	return (instance:FindFirstChild(childName))
end

MannequinRig.KIT_ATTR = "ClubKit"
MannequinRig.kitPainter = nil

function MannequinRig.applyKit(instance, p: string?)
	instance:SetAttribute(MannequinRig.KIT_ATTR, p)
	local kitPainter = MannequinRig.kitPainter

	if kitPainter then
		kitPainter(instance)
	end
end

local set = { [Color3.fromRGB(255, 122, 0):ToHex()] = true }
MannequinRig.DARK_SOLE_BOOTS = set

local function swapSole(parent, childName: string)
	local surfaceAppearance = parent:FindFirstChildOfClass("SurfaceAppearance")

	if not (surfaceAppearance and (surfaceAppearance:GetAttribute("Sole") or "SoleWhite") ~= childName) then
		return
	end

	local surfaceAppearance2 = script:FindFirstChild(childName)

	if not (surfaceAppearance2 and surfaceAppearance2:IsA("SurfaceAppearance")) then
		return
	end

	local clone = surfaceAppearance2:Clone()
	clone.Name = surfaceAppearance.Name
	clone.Parent = parent
	surfaceAppearance:Destroy()
end

function MannequinRig.fitSole(parent)
	local v = MannequinRig.DARK_SOLE_BOOTS[parent.Color:ToHex()] and "SoleDark" or "SoleWhite"
	swapSole(parent, v)
	local parent2 = BodyLook.of(parent)

	if parent2 then
		if parent2.Color ~= parent.Color then
			parent2.Color = parent.Color
		end

		swapSole(parent2, v)
	end
end

function MannequinRig.applyColors(instance, p)
	for k, v in MannequinRig.COLOR_SLOTS do
		local v2 = p[k]

		if not v2 then
			continue
		end

		instance:SetAttribute(k .. "Color", v2)

		for _, childName in v do
			local part2 = instance:FindFirstChild(childName)

			if not (part2 and part2:IsA("BasePart")) then
				continue
			end

			BodyLook.setColor(part2, v2)

			if k == "Boot" then
				MannequinRig.fitSole(part2)
			end
		end
	end

	if p.Kit then
		MannequinRig.applyKit(instance, p.ClubKit)
	end
end

function MannequinRig.getJoint(folder, p: string)
	for _, animationConstraint in folder:GetDescendants() do
		if animationConstraint.Name == p and animationConstraint:IsA("AnimationConstraint") then
			return animationConstraint
		end
	end

	return nil
end

function MannequinRig.setPhysical(folder, physical: boolean, p)
	local clone

	if p then
		clone = table.clone(p)
	end

	for _, animationConstraint in folder:GetDescendants() do
		if not (animationConstraint:IsA("AnimationConstraint") and (not clone or table.find(clone, animationConstraint.Name))) then
			continue
		end

		animationConstraint.IsKinematic = not physical
	end

	folder:SetAttribute("Physical", physical)
end

function MannequinRig.setStrength(folder, p: number, list)
	local gravity = workspace.Gravity

	for _, animationConstraint in folder:GetDescendants() do
		if not (animationConstraint:IsA("AnimationConstraint") and (not list or table.find(list, animationConstraint.Name))) then
			continue
		end

		local torqueLever = animationConstraint:GetAttribute("TorqueLever")

		if typeof(torqueLever) == "number" then
			animationConstraint.MaxTorque = torqueLever * gravity * p
		end
	end
end

function MannequinRig.setResponse(folder, angularStrength: number, angularDamping: number, list)
	for _, animationConstraint in folder:GetDescendants() do
		if not (animationConstraint:IsA("AnimationConstraint") and (not list or table.find(list, animationConstraint.Name))) then
			continue
		end

		animationConstraint.AngularStrength = angularStrength
		animationConstraint.AngularDamping = angularDamping
	end
end

function MannequinRig.placeOnGround(instance, cframe: CFrame)
	local rootHeight = instance:GetAttribute("RootHeight")
	instance:PivotTo(cframe * CFrame.new(0, typeof(rootHeight) ~= "number" and 4.697 or rootHeight, 0))
end

function MannequinRig.getMass(instance)
	local mass = 0

	for _, v in MannequinRig.PARTS do
		local v2 = part(instance, v) -- inferred equivalent call

		if v2 then
			mass += v2:GetMass()
		end
	end

	return mass
end

return MannequinRig