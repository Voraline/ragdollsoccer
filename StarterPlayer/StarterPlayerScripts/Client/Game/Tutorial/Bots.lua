local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local MannequinRig = require(Game:WaitForChild("MannequinRig"))
local MannequinAnimation = require(Game:WaitForChild("MannequinAnimation"))
local Placement = require(Game:WaitForChild("Placement"))
local parent = script.Parent.Parent
local MannequinClient = require((parent:WaitForChild("MannequinClient")))

local Tuning = MannequinAnimation.Tuning

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color = Color3.fromRGB(23, 21, 18)

local function invisiblePart(name: string, size: Vector3) -- 3 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	return part
end

local function groundFrictionWeight() -- 1 equivalent call inferred from this helper
	local referenceGravity = Tuning.ReferenceGravity
	local gravity = workspace.Gravity

	if 2 * gravity - referenceGravity <= 0.01 * referenceGravity then
		return 100
	end

	return (math.clamp(referenceGravity / (2 * gravity - referenceGravity), 1, 100))
end

local function sideTag(clone, text: string)
	local head = clone:FindFirstChild("Head")

	if not (head and head:IsA("BasePart")) then
		return
	end

	local tutorialTag = Instance.new("BillboardGui")
	tutorialTag.Name = "TutorialTag"
	tutorialTag.Adornee = head
	tutorialTag.AlwaysOnTop = false
	tutorialTag.LightInfluence = 0
	tutorialTag.Size = UDim2.fromScale(9.600000000000001, 0.8)
	tutorialTag.StudsOffsetWorldSpace = Vector3.new(0, 1.8, 0)
	tutorialTag.MaxDistance = 250
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	textLabel.Text = text
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextStrokeColor3 = color
	textLabel.TextStrokeTransparency = 0.6
	textLabel.Parent = tutorialTag
	tutorialTag.Parent = head
end

local Bots = {}

function Bots.build(name: string, team: string, vector3: Vector3, vector3_2: Vector3, parent2, text: string?)
	local clone = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin"):Clone()
	clone.Name = name
	clone.Archivable = false
	local pelvis = clone:FindFirstChild("Pelvis")
	local rotation = clone:GetPivot().Rotation
	local minValue = 1e999

	for _, v in { "Left", "Right" } do
		local child = clone:FindFirstChild(v .. "Foot")
		minValue = math.min(minValue, child.Position.Y - child.Size.Y / 2)
	end

	local v = pelvis.Position.Y - minValue
	local v2 = invisiblePart("Root", Vector3.new(1, 1, 1)) -- inferred equivalent call
	v2.Massless = false
	v2.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 1, 1)
	v2.RootPriority = 127
	v2.CollisionGroup = "MannequinCollider"
	v2.CFrame = CFrame.new(pelvis.Position) * rotation
	v2.Parent = clone
	local rootJointAttachment = Instance.new("Attachment")
	rootJointAttachment.Name = "RootJointAttachment"
	rootJointAttachment.Parent = v2
	local rootJointAttachment2 = Instance.new("Attachment")
	rootJointAttachment2.Name = "RootJointAttachment"
	rootJointAttachment2.CFrame = pelvis.CFrame:ToObjectSpace(v2.CFrame)
	rootJointAttachment2.Parent = pelvis
	local root = Instance.new("AnimationConstraint")
	root.Name = "Root"
	root.Attachment0 = rootJointAttachment
	root.Attachment1 = rootJointAttachment2
	root.IsKinematic = true
	root.Parent = pelvis
	local v3 = invisiblePart("Collider", Vector3.new(5.4, 2.1, 2.1)) -- inferred equivalent call
	v3.Shape = Enum.PartType.Cylinder
	v3.CanCollide = true
	v3.CollisionGroup = "MannequinCollider"
	v3.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 100, 1)
	v3.CFrame = v2.CFrame * CFrame.new(0, 0.75, 0) * CFrame.Angles(0, 0, 1.5707963267948966)
	v3.Parent = clone
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = v2
	weldConstraint.Part1 = v3
	weldConstraint.Parent = v3
	local v4 = invisiblePart("CameraFocus", Vector3.new(0.2, 0.2, 0.2)) -- inferred equivalent call
	v4.CFrame = v2.CFrame * CFrame.new(0, 1.9, 0)
	v4.Parent = clone
	local weldConstraint2 = Instance.new("WeldConstraint")
	weldConstraint2.Part0 = v2
	weldConstraint2.Part1 = v4
	weldConstraint2.Parent = v4

	for _, childName in MannequinRig.PARTS do
		local part = clone:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		part.Anchored = false
		part.CanCollide = true
		part.CollisionGroup = "MannequinBody"
	end

	for _, animationConstraint in clone:GetDescendants() do
		if animationConstraint:IsA("AnimationConstraint") then
			animationConstraint.IsKinematic = true
		end
	end

	local controllerManager = Instance.new("ControllerManager")
	controllerManager.RootPart = v2
	controllerManager.BaseMoveSpeed = Tuning.Speed.Jog
	controllerManager.BaseTurnSpeed = 9
	controllerManager.FacingDirection = v2.CFrame.LookVector
	local groundSensor = Instance.new("ControllerPartSensor")
	groundSensor.Name = "GroundSensor"
	groundSensor.SensorMode = Enum.SensorMode.Floor
	groundSensor.SearchDistance = v + 1.5
	groundSensor.Parent = v2
	controllerManager.GroundSensor = groundSensor
	local groundController = Instance.new("GroundController")
	groundController.Name = "GroundController"
	groundController.GroundOffset = v - v2.Size.Y / 2
	groundController.Friction = 2
	groundController.FrictionWeight = groundFrictionWeight() -- inferred equivalent call
	groundController.AccelerationTime = 0.32
	groundController.DecelerationTime = 0.22
	groundController.AccelerationLean = 0
	groundController.Parent = controllerManager
	local airController = Instance.new("AirController")
	airController.Name = "AirController"
	airController.Parent = controllerManager
	controllerManager.ActiveController = groundController
	controllerManager.Parent = clone

	clone.PrimaryPart = v2
	MannequinRig.applyColors(clone, MannequinRig.PRESETS[team] or MannequinRig.PRESETS.Blue)
	clone:SetAttribute("BodyState", "Animated")
	clone:SetAttribute("PelvisHeight", v)
	clone:SetAttribute("Team", team)
	clone:SetAttribute("Role", "Outfield")

	if text then
		sideTag(clone, text)
	end

	clone:PivotTo(Placement.standCFrame(clone, vector3, vector3_2) * v2.CFrame:ToObjectSpace(clone:GetPivot()))
	clone.Parent = parent2
	CollectionService:AddTag(clone, "MannequinCharacter")
	return clone
end

function Bots.place(p, vector3: Vector3, vector3_2: Vector3)
	Placement.move(p, Placement.standCFrame(p, vector3, vector3_2))
	local animator = MannequinClient.getAnimator(p)

	if animator then
		Placement.settle(animator)
	end
end

function Bots.drive(instance, vector3: Vector3, baseMoveSpeed: number, vector3_2: Vector3?)
	local controllerManager = instance:FindFirstChildOfClass("ControllerManager")
	local groundController = controllerManager and controllerManager:FindFirstChild("GroundController")

	if not (controllerManager and groundController) then
		return
	end

	groundController.AccelerationTime = 0.32
	groundController.DecelerationTime = 0.22
	controllerManager.BaseMoveSpeed = baseMoveSpeed
	local v = Vector3.new(vector3.X, 0, vector3.Z)
	local movingDirection

	if v.Magnitude > 1 then
		movingDirection = v.Unit
	else
		movingDirection = v.Magnitude < 0.05 and Vector3.new(0, 0, 0) or v
	end

	controllerManager.MovingDirection = movingDirection

	if vector3_2 then
		v = vector3_2
	elseif not (v.Magnitude > 0.05) then
		v = nil
	end

	if v then
		local vector3_3 = Vector3.new(v.X, 0, v.Z)

		if vector3_3.Magnitude > 0.001 then
			controllerManager.FacingDirection = vector3_3.Unit
		end
	end
end

return Bots