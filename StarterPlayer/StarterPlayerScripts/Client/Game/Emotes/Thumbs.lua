local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Emotes = require((Game:WaitForChild("Emotes")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local Skeleton = require((Game:WaitForChild("MannequinAnimation"):WaitForChild("Skeleton")))

local LocalPlayer = Players.LocalPlayer

local v = {}
local v2 = ""

local function bodyColors()
	local character = LocalPlayer.Character
	local attributes = {}
	local v3 = ""

	for _, v4 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v4 .. "Color")

		if typeof(attribute) ~= "Color3" then
			continue
		end

		attributes[v4] = attribute
		v3 ..= attribute:ToHex()
	end

	return attributes, v3
end

local function build(emote: string)
	local track = Emotes.track(emote)

	if not track then
		return nil
	end

	local clone = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin"):Clone()
	local pelvis = clone:FindFirstChild("Pelvis")

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored = true
	root.CFrame = CFrame.new(pelvis.Position)
	root.Parent = clone
	local attachment = Instance.new("Attachment")
	attachment.Parent = root
	local attachment2 = Instance.new("Attachment")
	attachment2.CFrame = pelvis.CFrame:ToObjectSpace(root.CFrame)
	attachment2.Parent = pelvis
	local animationConstraint = Instance.new("AnimationConstraint")
	animationConstraint.Attachment0 = attachment
	animationConstraint.Attachment1 = attachment2
	animationConstraint.Parent = pelvis
	local v3 = Skeleton.new(clone, root)
	local solve = v3:solve(Emotes.pose(v3, track, track.peak, CFrame.identity))
	local propHold, v4 = Emotes.propHold(v3, emote)
	local propTemplate = Emotes.propTemplate(emote)
	local name

	if propHold then
		name = propHold.Name
	end

	root:Destroy()

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("Constraint") or descendant:IsA("JointInstance") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end

	for childName, cframe in solve do
		local part = clone:FindFirstChild(childName)

		if part and part:IsA("BasePart") then
			part.CFrame = cframe
		end
	end

	BodyLook.follow(clone)

	if propTemplate and name and solve[name] then
		local clone2 = propTemplate:Clone()
		clone2.Anchored = true
		clone2.CFrame = solve[name] * v4
		clone2.Parent = clone
		clone:SetAttribute("Prop", true)
	end

	local _, v5 = Emotes.sample(track, track.peak)
	local lookVector = v5.LookVector
	clone:SetAttribute(
		"Yaw",
		not (Vector2.new(lookVector.X, lookVector.Z).Magnitude > 0.3) and 0 or math.atan2(-lookVector.X, -lookVector.Z)
	)
	return clone
end

local Thumbs = {}

function Thumbs:show(emote: string)
	if self:GetAttribute("Emote") == emote and self:GetAttribute("Colors") == v2 then
		return
	end

	self:SetAttribute("Emote", emote)
	self:SetAttribute("Colors", v2)

	for _, model in self:GetChildren() do
		if model:IsA("Model") then
			model:Destroy()
		end
	end

	local v3 = v[emote]

	if not v3 and emote ~= "" then
		v3 = build(emote)

		if v3 then
			MannequinRig.applyColors(v3, (bodyColors()))
			v[emote] = v3
		end
	end

	if not v3 then
		return
	end

	local clone = v3:Clone()
	clone.Parent = self

	local boundingBox, v4 = clone:GetBoundingBox()
	local currentCamera = self.CurrentCamera or Instance.new("Camera")
	currentCamera.FieldOfView = 30
	local v5 = v4.Magnitude / 2 / 0.2679491924311227 * 0.8

	if clone:GetAttribute("Prop") then
		v5 = math.max(v5, v4.Y / 2 / 0.2679491924311227 * 1.12)
	end

	local v6 = CFrame.Angles(0, clone:GetAttribute("Yaw") or 0, 0) * (Vector3.new(-0.45, 0.22, -1)).Unit
	currentCamera.CFrame = CFrame.lookAt(boundingBox.Position + v6 * v5, boundingBox.Position)
	currentCamera.Parent = self
	self.CurrentCamera = currentCamera
end

function Thumbs.refreshColors(): boolean
	local _, v3 = bodyColors()

	if v3 == v2 then
		return false
	end

	v2 = v3

	for _, v4 in v do
		v4:Destroy()
	end

	table.clear(v)
	return true
end

return Thumbs