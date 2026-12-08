local Skeleton = require(script.Parent:WaitForChild("Skeleton"))
local Tuning = require(script.Parent:WaitForChild("Tuning"))
local Layers = require(script.Parent:WaitForChild("Layers"))
local IK = require(script.Parent:WaitForChild("IK"))

local v = nil
local function keeperDives() -- 3 equivalent calls inferred from this helper
	if v ~= nil then
		return v or nil
	end

	local keeperDives2 = script.Parent.Parent:FindFirstChild("KeeperDives")
	local v2

	if keeperDives2 and keeperDives2:IsA("ModuleScript") then
		v2 = require(keeperDives2)
	else
		v2 = false
	end

	v = v2

	return v or nil
end

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local isClient = RunService:IsClient()

local v2 = { "LeftThigh", "LeftShin", "LeftFoot", "RightThigh", "RightShin", "RightFoot" }
local set = {}

for _, v3 in v2 do
	set[v3] = true
end

local Body = {}
Body.__index = Body

local v3 = { "Left", "Right" }
local v4 = { -1, 1 }

local v5 = {
	Arms = { "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist" },
	Legs = { "LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle" },
	Spine = { "Waist", "Neck" }
}

local v6 = { "LeftAnkle", "RightAnkle" }
local v7 = { "LeftHip", "LeftKnee", "RightHip", "RightKnee" }

Body.RagdollGroup = "MannequinRagdoll"
Body.BodyGroup = "MannequinBody"
Body.SlideGroup = "MannequinSlide"
Body.TackledGroup = "MannequinTackled"

Body.IdleControllerName = "BodyIdleController"

local function smoothstep(value: number) -- 46 equivalent calls inferred from this helper
	local v8 = math.clamp(value, 0, 1)
	return v8 * v8 * (3 - v8 * 2)
end

local function lerp(p: number, p2: number, p3: number) -- 26 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local function flat(vector3: Vector3) -- 38 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function bottomOf(instance) -- 2 equivalent calls inferred from this helper
	local cframe = instance.CFrame
	local size = instance.Size
	return cframe.Y - 0.5 * (math.abs(cframe.RightVector.Y) * size.X + math.abs(cframe.UpVector.Y) * size.Y + math.abs(cframe.LookVector.Y) * size.Z)
end

local function wrapAngle(p: number) -- 4 equivalent calls inferred from this helper
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

local function symmetric(anim, data)
	local result = {
		["Waist"] = CFrame.Angles(-(data.waistBend or 0), 0, 0),
		Neck = CFrame.Angles(data.neckUp or 0, 0, 0)
	}

	for k, v8 in v3 do
		local v9 = v4[k]
		result[v8 .. "Hip"] = CFrame.Angles(0, 0, v9 * (data.hipOut or 0)) * CFrame.Angles(data.hip or 0, 0, 0)
		result[v8 .. "Knee"] = CFrame.Angles(-(data.knee or 0), 0, 0)
		result[v8 .. "Ankle"] = CFrame.Angles(data.ankle or 0, 0, 0)
		result[v8 .. "Shoulder"] = CFrame.Angles(0, 0, v9 * (data.shoulderOut or 0)) * CFrame.Angles(data.shoulder or 0, 0, 0)
		result[v8 .. "Elbow"] = CFrame.fromAxisAngle(anim.m.arms[k].hinge, data.elbow or 0)
		result[v8 .. "Wrist"] = CFrame.Angles(data.wrist or 0, 0, 0)
	end

	return result
end

local function mix(p, items, p2: number)
	local result = {}

	for k, item in items do
		local v8 = p[k]

		if v8 then
			item = v8:Lerp(item, p2)
		end

		result[k] = item
	end

	return result
end

local poses = {
	Relaxed = {
		hip = 0.25,
		knee = 0.45,
		ankle = -0.25,
		waistBend = 0.1,
		shoulder = 0.15,
		shoulderOut = 0.25,
		elbow = 0.5
	},
	ProneGather = {
		hip = 1.45,
		hipOut = 0.12,
		knee = 1.6,
		ankle = 0.1,
		waistBend = 0.1,
		neckUp = 0.55,
		shoulder = 1.35,
		shoulderOut = 0.12,
		elbow = 0.15
	},
	PronePush = {
		hip = 1.6,
		hipOut = 0.12,
		knee = 1.6,
		ankle = 0.2,
		waistBend = 0.35,
		neckUp = 0.6,
		shoulder = 0.6,
		shoulderOut = 0.15,
		elbow = 1.1
	},
	SupineGather = {
		hip = 1.6,
		hipOut = 0.25,
		knee = 2.1,
		ankle = 0.1,
		waistBend = 0.55,
		neckUp = -0.3,
		shoulder = -0.5,
		shoulderOut = 0.35,
		elbow = 0.2
	},
	SupinePush = {
		hip = 1.9,
		hipOut = 0.15,
		knee = 2.2,
		ankle = 0.3,
		waistBend = 0.45,
		neckUp = 0.4,
		shoulder = 1.2,
		shoulderOut = 0.15,
		elbow = 0.4
	},
	Crouch = {
		hip = 0.35,
		knee = 0.5,
		ankle = 0.15,
		waistBend = 0.12,
		neckUp = 0.1,
		shoulder = 0.2,
		shoulderOut = 0.15,
		elbow = 0.45
	},
	Stand = {
		hip = 0.06,
		knee = 0.12,
		ankle = 0.05,
		waistBend = 0.04,
		shoulder = 0.06,
		shoulderOut = 0.12,
		elbow = 0.3
	},
	DiveLegs = { hip = 0.12, hipOut = 0.08, knee = 0.15, ankle = -0.45 },
	BlockLegs = {
		hip = 0.3,
		hipOut = 0.06,
		knee = 0.6,
		ankle = -0.4,
		waistBend = 0.04
	},
	BlockLand = {
		hip = 0.15,
		hipOut = 0.06,
		knee = 0.25,
		ankle = -0.12,
		waistBend = 0.06
	}
}

Body.Poses = poses

function Body.new(anim)
	local object = setmetatable({}, Body)
	object.anim = anim
	object.sk = anim.skeleton
	object.model = anim.model
	object.root = anim.root
	object.parts = anim.skeleton.parts
	object.active = false
	object.mode = nil
	object.t = 0

	object.physicalAt = 0
	object.onRecovered = nil

	object.wish = nil
	object.drive = 0
	object.reseatPending = false
	object.seatPending = false

	local controllerManager = object.model:FindFirstChildOfClass("ControllerManager")
	object.cm = controllerManager

	if controllerManager then
		local idleController = controllerManager:FindFirstChild(Body.IdleControllerName)

		if not (idleController and idleController:IsA("AirController")) then
			idleController = Instance.new("AirController")
			idleController.Name = Body.IdleControllerName
			idleController.MoveMaxForce = 0
			idleController.TurnMaxTorque = 0
			idleController.BalanceMaxTorque = 0
			idleController.Parent = controllerManager
		end

		object.idleController = idleController
	end

	local total = 0

	for _, part in object.parts do
		if part ~= object.root then
			total += part:GetMass()
		end
	end

	object.mass = total

	local part = object.parts[object.sk.pelvisName]
	local bodyAssistAttachment = Instance.new("Attachment")
	bodyAssistAttachment.Name = "BodyAssistAttachment"
	bodyAssistAttachment.Parent = part
	local bodyAssistPosition = Instance.new("AlignPosition")
	bodyAssistPosition.Name = "BodyAssistPosition"
	bodyAssistPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
	bodyAssistPosition.Attachment0 = bodyAssistAttachment
	bodyAssistPosition.Responsiveness = Tuning.GetUp.AssistResponsiveness
	bodyAssistPosition.MaxForce = 0
	bodyAssistPosition.Enabled = false
	bodyAssistPosition.Parent = part
	local bodyAssistOrientation = Instance.new("AlignOrientation")
	bodyAssistOrientation.Name = "BodyAssistOrientation"
	bodyAssistOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
	bodyAssistOrientation.Attachment0 = bodyAssistAttachment
	bodyAssistOrientation.Responsiveness = Tuning.GetUp.AssistResponsiveness
	bodyAssistOrientation.MaxTorque = 0
	bodyAssistOrientation.Enabled = false
	bodyAssistOrientation.Parent = part

	local bodySlideVelocity = Instance.new("LinearVelocity")
	bodySlideVelocity.Name = "BodySlideVelocity"
	bodySlideVelocity.Attachment0 = bodyAssistAttachment
	bodySlideVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
	bodySlideVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	bodySlideVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	bodySlideVelocity.MaxAxesForce = Vector3.new(0, 0, 0)
	bodySlideVelocity.Enabled = false
	bodySlideVelocity.Parent = part
	object.assist = {
		attachment = bodyAssistAttachment,
		position = bodyAssistPosition,
		orientation = bodyAssistOrientation,
		velocity = bodySlideVelocity
	}

	object.feetPins = {}

	for k, v8 in v3 do
		local part2 = object.parts[v8 .. "Foot"]

		if not part2 then
			continue
		end

		local bodyFootPinAttachment = Instance.new("Attachment")
		bodyFootPinAttachment.Name = "BodyFootPinAttachment"
		bodyFootPinAttachment.CFrame = CFrame.new(part2.PivotOffset.Position)
		bodyFootPinAttachment.Parent = part2
		local bodyFootPinPosition = Instance.new("AlignPosition")
		bodyFootPinPosition.Name = "BodyFootPinPosition"
		bodyFootPinPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
		bodyFootPinPosition.Attachment0 = bodyFootPinAttachment
		bodyFootPinPosition.Responsiveness = Tuning.GetUp.PinResponsiveness
		bodyFootPinPosition.MaxForce = 0
		bodyFootPinPosition.Enabled = false
		bodyFootPinPosition.Parent = part2
		local bodyFootPinOrientation = Instance.new("AlignOrientation")
		bodyFootPinOrientation.Name = "BodyFootPinOrientation"
		bodyFootPinOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		bodyFootPinOrientation.Attachment0 = bodyFootPinAttachment
		bodyFootPinOrientation.Responsiveness = Tuning.GetUp.PinResponsiveness
		bodyFootPinOrientation.MaxTorque = 0
		bodyFootPinOrientation.Enabled = false
		bodyFootPinOrientation.Parent = part2
		object.feetPins[k] = {
			attachment = bodyFootPinAttachment,
			position = bodyFootPinPosition,
			orientation = bodyFootPinOrientation
		}
	end

	object.feet = {}

	for k, v8 in v3 do
		local part2 = object.parts[v8 .. "Foot"]

		if not part2 then
			continue
		end

		local cframe = object.sk.restRot[v8 .. "Foot"]
		local position = part2.PivotOffset.Position
		local vectorToWorldSpaces = {}
		local minY = 1e999
		local minZ = 1e999
		local maxZ = -1e999

		for _, v9 in { -1, 1 } do
			for _, v10 in { -1, 1 } do
				for _, v11 in { -1, 1 } do
					local vectorToWorldSpace = cframe:VectorToWorldSpace(Vector3.new(v9, v10, v11) * part2.Size * 0.5 - position)
					table.insert(vectorToWorldSpaces, vectorToWorldSpace)
					minY = math.min(minY, vectorToWorldSpace.Y)
					minZ = math.min(minZ, vectorToWorldSpace.Z)
					maxZ = math.max(maxZ, vectorToWorldSpace.Z)
				end
			end
		end

		local v9 = maxZ - minZ
		local ballSocketConstraint = part2:FindFirstChild(v8 .. "AnkleLimit")

		if not (ballSocketConstraint and ballSocketConstraint:IsA("BallSocketConstraint")) then
			ballSocketConstraint = nil
		end

		object.feet[k] = {
			corners = vectorToWorldSpaces,
			ball = Vector3.new(0, minY, minZ + v9 * Tuning.GetUp.BallAt),
			heel = Vector3.new(0, minY, maxZ - v9 * Tuning.GetUp.HeelAt),
			limit = ballSocketConstraint,
			cone = not ballSocketConstraint and 0 or ballSocketConstraint.UpperAngle,
			twist = ballSocketConstraint and {
				ballSocketConstraint.TwistLowerAngle,
				ballSocketConstraint.TwistUpperAngle
			} or { 0, 0 },
			custom = part2.CustomPhysicalProperties,
			physics = part2.CurrentPhysicalProperties
		}
	end

	object.shoulders = {}

	for k, v8 in v3 do
		local part2 = object.parts[v8 .. "UpperArm"]
		local ballSocketConstraint = part2 and part2:FindFirstChild(v8 .. "ShoulderLimit")

		if ballSocketConstraint and ballSocketConstraint:IsA("BallSocketConstraint") then
			object.shoulders[k] = {
				limit = ballSocketConstraint,
				cone = ballSocketConstraint.UpperAngle
			}
		end
	end

	object.shouldersWide = false
	object.reaching = false

	object.rayParams = anim.rayParams
	return object
end

function Body:_groundY(vector3: Vector3)
	local raycastResult = workspace:Raycast(vector3 + Vector3.new(0, 2, 0), Vector3.new(0, -14, 0), self.rayParams)

	if raycastResult then
		return raycastResult.Position.Y
	end

	return vector3.Y - 1
end

function Body:_aloft(): boolean
	local position = self.parts[self.sk.pelvisName].Position
	local v8 = self.anim.m.pelvisHeight + Tuning.Fall.AloftClear
	return workspace:Raycast(position, Vector3.new(0, -v8, 0), self.rayParams) == nil
end

function Body:_strength(items, p: number)
	local gravity = workspace.Gravity

	for _, item in items do
		local v8 = self.sk.byName[item]

		if v8 then
			v8.constraint.MaxTorque = (not (v8.lever > 0) and 40 or v8.lever) * gravity * p
		end
	end
end

function Body:_atLeast(items, p: number)
	for _, item in items do
		local v8 = self.sk.byName[item]

		if v8 then
			v8.constraint.MaxTorque = math.max(v8.constraint.MaxTorque, p)
		end
	end
end

function Body:_pinFeet(feetPinned: boolean)
	if (self.feetPinned or false) == feetPinned then
		return
	end

	self.feetPinned = feetPinned
	local getUp = Tuning.GetUp

	for k, v8 in v3 do
		local foot = self.feet[k]
		local part = self.parts[v8 .. "Foot"]

		if not (foot and part) then
			continue
		end

		local physics = foot.physics
		local customPhysicalProperties

		if feetPinned then
			customPhysicalProperties = PhysicalProperties.new(
				physics.Density,
				0,
				physics.Elasticity,
				100,
				physics.ElasticityWeight
			)
		else
			customPhysicalProperties = foot.custom
		end

		part.CustomPhysicalProperties = customPhysicalProperties

		local limit = foot.limit

		if not limit then
			continue
		end

		local upperAngle

		if feetPinned then
			upperAngle = getUp.AnkleRange
		else
			upperAngle = foot.cone
		end

		limit.UpperAngle = upperAngle
		local twistLowerAngle

		if feetPinned then
			twistLowerAngle = -getUp.AnkleTwist
		else
			twistLowerAngle = foot.twist[1]
		end

		limit.TwistLowerAngle = twistLowerAngle
		local twistUpperAngle

		if feetPinned then
			twistUpperAngle = getUp.AnkleTwist
		else
			twistUpperAngle = foot.twist[2]
		end

		limit.TwistUpperAngle = twistUpperAngle
	end
end

function Body:_targets(p)
	for _, joint in self.sk.joints do
		local v8 = p[joint.name]
		local constraint = joint.constraint
		local transform

		if v8 then
			transform = Skeleton.toTransform(joint, v8)
		else
			transform = CFrame.identity
		end

		constraint.Transform = transform
	end
end

function Body:_setCollision(flag: boolean, p: string?)
	for _, part in self.parts do
		if part == self.root then
			continue
		end

		local collisionGroup

		if flag then
			collisionGroup = p or Body.RagdollGroup
		else
			collisionGroup = Body.BodyGroup
		end

		part.CollisionGroup = collisionGroup
	end

	local collider = self.model:FindFirstChild("Collider")

	if collider and collider:IsA("BasePart") then
		collider.CanCollide = not flag
	end
end

function Body:holdController()
	local cm = self.cm
	local idleController = self.idleController

	if cm and idleController and cm.ActiveController ~= idleController then
		cm.ActiveController = idleController
	end
end

function Body:_goPhysical()
	self:holdController()
	local sk = self.sk
	local startPose = sk:read()
	self:_targets(startPose.q)
	self:_strength(v5.Arms, 1)
	self:_strength(v5.Legs, 1)
	self:_strength(v5.Spine, 1)

	for _, joint in sk.joints do
		joint.constraint.IsKinematic = false
	end

	self:_setCollision(true)
	self.startPose = startPose
	self.active = true
	self.physicalAt = os.clock()
	self.t = 0
	self.still = 0
	self.seatPending = true

	if not isClient then
		self:seatRoot()
	end
end

function Body:seatRoot()
	if not self.seatPending then
		return
	end

	self.seatPending = false

	if not self.active then
		return
	end

	local rootJoint = self.sk.rootJoint
	local cframe = self.parts[self.sk.pelvisName].CFrame
	rootJoint.constraint.Transform = CFrame.identity
	self.root.CFrame = cframe * rootJoint.a1 * rootJoint.a0inv
end

function Body:_motion()
	local assemblyLinearVelocity = self.parts[self.sk.pelvisName].AssemblyLinearVelocity
	local v8 = flat(assemblyLinearVelocity) -- inferred equivalent call

	if v8.Magnitude > 1 then
		return assemblyLinearVelocity, v8.Unit
	end

	return assemblyLinearVelocity, flat(self.root.CFrame.LookVector).Unit -- inferred equivalent call
end

function Body:fall(impulse: Vector3?, point: Vector3?, part: string?, swept: boolean?)
	if self.active then
		return
	end

	self:_goPhysical()

	if swept then
		self:_setCollision(true, Body.TackledGroup)
		self:_slick(true, v2)
	end

	self.mode = "Fall"
	self.pending = { impulse = impulse, point = point, part = part, swept = swept }
	self.sweptFall = swept == true
	local _, fallDir = self:_motion()

	if impulse and flat(impulse).Magnitude > 1 then -- inferred equivalent call
		if swept then
			fallDir = -flat(impulse).Unit -- inferred equivalent call
		else
			fallDir = (fallDir + flat(impulse).Unit * 0.5).Unit -- inferred equivalent call
		end
	end

	self.fallDir = fallDir
	self.model:SetAttribute("BodyState", "Ragdoll")
end

function Body:knock(dv: Vector3, point: Vector3, vector3: Vector3?, _: number?, spin: Vector3?, flag: boolean?)
	if self.active then
		return
	end

	if flag then
		self:_frontFall(
			self.parts[self.sk.pelvisName].AssemblyLinearVelocity + (vector3 or Vector3.new(0, 0, 0)) + dv * Tuning.FrontFall.KnockShare,
			spin,
			{ dv = dv, point = point }
		)
		return
	end

	self:fall()
	local part = self.parts[self.sk.pelvisName]
	self.pending = {
		knock = {
			dv = dv,
			point = point,
			carry = vector3 or Vector3.new(0, 0, 0),
			spin = spin
		}
	}
	local v8 = flat(dv) -- inferred equivalent call

	if v8.Magnitude > 0.001 then
		local fallDir

		if point.Y > part.Position.Y then
			fallDir = v8.Unit
		else
			fallDir = -v8.Unit
		end

		self.fallDir = fallDir
	end
end

function Body:kickFall(vector3: Vector3, vector: Vector3?, flag: boolean?, p)
	if self.active then
		return false
	end

	if flag then
		return self:_frontFall(vector3, vector, nil, type(p) == "table" and p.spread == true)
	else
		local kickFall = Tuning.KickFall
		local sk = self.sk
		local parts = self.parts
		local part = parts[sk.pelvisName]

		if vector3.Magnitude > kickFall.MaxSpeed then
			vector3 = vector3.Unit * kickFall.MaxSpeed
		end

		local bone = sk:boneOf(sk.pelvisName, part.CFrame)
		local upVector = bone.UpVector
		local v8 = flat(sk:boneOf("Chest", parts.Chest.CFrame).UpVector) -- inferred equivalent call

		if v8.Magnitude < 0.3 then
			v8 = -flat(bone.LookVector) -- inferred equivalent call
		end

		if v8.Magnitude < 0.001 then
			v8 = -flat(self.root.CFrame.LookVector) -- inferred equivalent call
		end

		local unit = v8.Unit
		local unit2 = (Vector3.new(0, 1, 0)):Cross(unit).Unit
		local v9 = math.acos((math.clamp(upVector.Y, -1, 1)))

		local gravity = workspace.Gravity
		local com = self:_com()
		local v10 = math.max(com.Y - self:_groundY(com) - kickFall.LandCom, 0)
		local y = vector3.Y
		local v11 = math.max((y + math.sqrt(y * y + 2 * gravity * v10)) / gravity, 0.15)
		local rate = math.clamp((kickFall.LandTilt - v9) / v11, kickFall.Spin[1], kickFall.Spin[2])
		local v12 = rate * kickFall.LegSpin

		if vector then
			v12 = math.max(rate, (math.min(vector:Dot(unit2), kickFall.MaxSpin)))
		end

		self:_goPhysical()
		self.mode = "KickFall"
		self.fromKick = {
			v = vector3,
			w = unit2 * rate,
			legW = unit2 * v12,
			axis = unit2,
			back = unit,
			rate = rate,
			roll = math.min(rate * v11, (math.max(kickFall.MaxTilt - v9, 0))),
			from = part.CFrame.Rotation,
			launched = false,
			landed = nil
		}

		self.fallDir = unit
		local assist = self.assist
		assist.orientation.CFrame = part.CFrame.Rotation
		assist.orientation.MaxTorque = 0
		assist.orientation.Enabled = true
		self.model:SetAttribute("BodyState", "Ragdoll")
		return true
	end
end

function Body:_stepKickFall(p: number)
	local kickFall = Tuning.KickFall
	local fall = Tuning.Fall
	local anim = self.anim
	local sk = self.sk
	local parts = self.parts
	local part = parts[sk.pelvisName]
	local fromKick = self.fromKick
	local t = self.t

	if not fromKick.launched then
		fromKick.launched = true
		local com = self:_com()
		local position = part.Position
		local v8 = fromKick.v + fromKick.w:Cross(position - com)

		for k, part2 in parts do
			if set[k] then
				part2.AssemblyLinearVelocity = v8 + fromKick.legW:Cross(part2.Position - position)
				part2.AssemblyAngularVelocity = fromKick.legW
			else
				part2.AssemblyLinearVelocity = fromKick.v + fromKick.w:Cross(part2.Position - com)
				part2.AssemblyAngularVelocity = fromKick.w
			end
		end
	end

	local cframe = parts.Chest.CFrame
	local chest = sk:boneOf("Chest", cframe)

	if
		not fromKick.landed
		and t > 0.08
		and (cframe.Position.Y - self:_groundY(cframe.Position) < kickFall.LandHeight or kickFall.MaxFlight < t)
	then
		fromKick.landed = t
	end

	local v8 = not fromKick.landed and 0 or t - fromKick.landed
	local v9

	if fromKick.landed then
		v9 = smoothstep(v8 / 0.25) -- inferred equivalent call
	else
		v9 = 0
	end

	local v10 = symmetric(anim, poses.Relaxed)
	local v11 = mix(self.startPose.q, symmetric(anim, kickFall.LegsUp), smoothstep(t / kickFall.LegsUpTime)) -- inferred equivalent call

	if fromKick.landed then
		v11 = mix(v11, v10, smoothstep((v8 - 0.05) / kickFall.LegsDownTime)) -- inferred equivalent call
	end

	v11.Waist = CFrame.Angles(-kickFall.WaistCurl, 0, 0):Lerp(v10.Waist, v9)
	v11.Neck = CFrame.Angles(-kickFall.ChinTuck, 0, 0)

	local unit = (Vector3.new(0, -1, 0) - fromKick.back * 0.2).Unit

	for k, arm in anim.m.arms do
		local v12 = v4[k]
		local v13 = cframe * arm.shoulderA0
		local v14 = chest.RightVector * v12
		local v15 = (arm.limb.upperLength + arm.limb.lowerLength) * 0.95
		local shoulderAllows = self:_shoulderAllows(k, (unit + v14 * 0.8).Unit)
		local v16 = -shoulderAllows + v14 * 0.6
		local armTo, v17 = Layers.armTo(anim, k, cframe, chest, v13 + shoulderAllows * v15, v16)
		v11[arm.side .. "Shoulder"] = armTo
		v11[arm.side .. "Elbow"] = v17
		v11[arm.side .. "Wrist"] = CFrame.Angles(0.5, 0, 0)
	end

	self:_targets(v11)

	local assist = self.assist
	assist.orientation.CFrame = CFrame.fromAxisAngle(fromKick.axis, (math.min(fromKick.rate * t, fromKick.roll))) * fromKick.from
	local v12

	if fromKick.landed then
		v12 = 1 - smoothstep(v8 / kickFall.AssistFade) -- inferred equivalent call
	else
		v12 = 1
	end

	assist.orientation.MaxTorque = self.mass * workspace.Gravity * kickFall.AssistTorque * v12
	local v13

	if fromKick.landed then
		if math.max(part.AssemblyLinearVelocity.Magnitude, parts.Chest.AssemblyLinearVelocity.Magnitude) < fall.SettleSpeed then
			self.still += p
		else
			self.still = 0
		end

		v13 = smoothstep(self.still / fall.SettleTime) -- inferred equivalent call
	else
		v13 = 0
	end

	local v14 = lerp(lerp(kickFall.FlightStrength, kickFall.LandStrength, v9), fall.RestStrength, v13) -- inferred equivalent call
	local v15 = kickFall.ReachStrength * smoothstep(t / 0.08) -- inferred equivalent call

	if fromKick.landed then
		v15 = lerp(v15, kickFall.LandStrength, smoothstep((v8 - kickFall.ArmHold) / 0.4)) -- inferred equivalent call
	end

	local v16 = lerp(v15, fall.RestStrength, v13) -- inferred equivalent call
	self:_strength(v5.Legs, v14)
	self:_strength(v5.Spine, (math.max(v14, 0.2)))
	self:_strength(v5.Arms, v16)

	if fromKick.landed and (fall.MinDownTime < t and self.still > fall.SettleTime or fall.MaxDownTime < t) then
		assist.orientation.MaxTorque = 0
		self.fromKick = nil
		self:_beginGetUp()
	end
end

function Body:_frontFall(vector3: Vector3, _: Vector3?, knock, flag: boolean?): boolean
	if self.active then
		return false
	end

	local frontFall = Tuning.FrontFall
	local sk = self.sk
	local parts = self.parts
	local part = parts[sk.pelvisName]

	if vector3.Magnitude > frontFall.MaxSpeed then
		vector3 = vector3.Unit * frontFall.MaxSpeed
	end

	local upVector = sk:boneOf(sk.pelvisName, part.CFrame).UpVector
	local v8 = flat(upVector) -- inferred equivalent call

	if v8.Magnitude < 0.3 then
		v8 = flat(parts.Head.Position - part.Position) -- inferred equivalent call
	end

	if v8.Magnitude < 0.3 then
		v8 = flat(vector3) -- inferred equivalent call
	end

	if v8.Magnitude < 0.001 then
		v8 = flat(self.root.CFrame.LookVector) -- inferred equivalent call
	end

	local unit = v8.Unit
	local unit2 = (Vector3.new(0, 1, 0)):Cross(unit).Unit
	local v9 = math.atan2(upVector:Dot(unit), upVector.Y)

	local gravity = workspace.Gravity
	local com = self:_com()
	local v10 = math.max(com.Y - self:_groundY(com) - frontFall.LandCom, 0)
	local y = vector3.Y
	local v11 = math.max((y + math.sqrt(y * y + 2 * gravity * v10)) / gravity, 0.12)
	local roll = frontFall.LandTilt - v9
	local rate = math.clamp(roll / v11, frontFall.Spin[1], frontFall.Spin[2])

	self:_goPhysical()
	self:_slick(true)
	self.mode = "FrontFall"
	self.fromFront = {
		v = vector3,
		w = unit2 * rate,
		knock = knock,
		fwd = unit,
		axis = unit2,
		rate = rate,
		roll = roll,
		from = part.CFrame.Rotation,
		launched = false,
		handsAt = nil,
		landed = nil,
		slideDir = unit,
		slideSpeed = 0,
		stopped = nil,
		spread = flag == true
	}

	self.fallDir = unit
	local assist = self.assist
	assist.orientation.CFrame = part.CFrame.Rotation
	assist.orientation.MaxTorque = 0
	assist.orientation.Enabled = true
	assist.velocity.MaxAxesForce = Vector3.new(0, 0, 0)
	assist.velocity.Enabled = false
	self.model:SetAttribute("BodyState", "Ragdoll")
	return true
end

function Body:_stepFrontFall(p: number)
	local frontFall = Tuning.FrontFall
	local fall = Tuning.Fall
	local anim = self.anim
	local sk = self.sk
	local parts = self.parts
	local part = parts[sk.pelvisName]
	local fromFront = self.fromFront
	local t = self.t
	local assist = self.assist
	local v8 = self.mass * workspace.Gravity

	if not fromFront.launched then
		fromFront.launched = true
		local com = self:_com()

		for _, part2 in parts do
			if part2 == self.root then
				continue
			end

			part2.AssemblyLinearVelocity = fromFront.v + fromFront.w:Cross(part2.Position - com)
			part2.AssemblyAngularVelocity = fromFront.w
		end
	end

	local cframe = parts.Chest.CFrame
	local chest = sk:boneOf("Chest", cframe)

	if not fromFront.handsAt then
		for _, arm in anim.m.arms do
			local part2 = parts[arm.side .. "Hand"]

			if part2 and part2.Position.Y - self:_groundY(part2.Position) < frontFall.HandsAt then
				fromFront.handsAt = t
			end
		end
	end

	local v9 = bottomOf(parts.Chest) - self:_groundY(cframe.Position) -- inferred equivalent call
	local v10 = math.min(v9, bottomOf(part) - self:_groundY(part.Position)) -- inferred equivalent call

	if not fromFront.landed and t > 0.05 and (v10 < frontFall.LandHeight or frontFall.MaxFlight < t) then
		fromFront.landed = t
		fromFront.handsAt = fromFront.handsAt or t

		local v11 = flat(part.AssemblyLinearVelocity) -- inferred equivalent call

		if v11.Magnitude > 1 then
			fromFront.slideDir = v11.Unit
		end

		fromFront.slideSpeed = math.min(v11.Magnitude * frontFall.Keep, frontFall.MaxSlide)
	end

	local v11 = not fromFront.landed and 0 or t - fromFront.landed
	local v12

	if fromFront.landed then
		v12 = smoothstep(v11 / 0.2) -- inferred equivalent call
	else
		v12 = 0
	end

	local v13 = symmetric(anim, poses.Relaxed)
	local v14 = mix(self.startPose.q, symmetric(anim, frontFall.Legs), smoothstep(t / 0.15)) -- inferred equivalent call

	if fromFront.landed then
		local v15 = smoothstep((v11 - 0.05) / frontFall.LegsDownTime) -- inferred equivalent call

		for _, leg in v5.Legs do
			v14[leg] = v14[leg]:Lerp(v13[leg], v15)
		end
	end

	local maxValue = 0

	if fromFront.spread and fromFront.landed then
		for _, v15 in frontFall.FlopAt do
			local v16 = (v11 - v15) / frontFall.FlopTime

			if v16 > 0 and v16 < 1 then
				maxValue = math.max(maxValue, (math.sin(3.141592653589793 * v16)))
			end
		end

		if maxValue > 0 then
			local v15 = symmetric(anim, {
				hip = frontFall.Legs.hip - frontFall.FlopHip,
				hipOut = frontFall.Legs.hipOut,
				knee = frontFall.Legs.knee + frontFall.FlopKnee,
				ankle = frontFall.Legs.ankle
			})

			for _, leg in v5.Legs do
				v14[leg] = v14[leg]:Lerp(v15[leg], maxValue)
			end
		end
	end

	v14.Waist = CFrame.Angles(frontFall.ArchBack + frontFall.FlopArch * maxValue, 0, 0)
	v14.Neck = CFrame.Angles(frontFall.ChinUp, 0, 0)
	local v15

	if fromFront.handsAt and not fromFront.spread then
		v15 = smoothstep((t - fromFront.handsAt - frontFall.BraceTime) / frontFall.GiveTime) -- inferred equivalent call
	else
		v15 = 0
	end

	local unit = (fromFront.fwd * frontFall.ReachAhead + Vector3.new(0, -1, 0)).Unit

	for k, arm in anim.m.arms do
		local v16 = v4[k]
		local v17 = cframe * arm.shoulderA0
		local v18 = chest.RightVector * (v16 * frontFall.HandsOut)
		local v19 = (arm.limb.upperLength + arm.limb.lowerLength) * ((frontFall.GiveReach - 0.95) * v15 + 0.95)
		local v20 = self:_shoulderAllows(k, (unit + v18).Unit)
		local v21 = -fromFront.fwd * 0.4 + chest.RightVector * (v16 * 0.8)

		if fromFront.spread then
			v20 = self:_shoulderAllows(
				k,
				(chest.RightVector * v16 + fromFront.fwd * frontFall.SpreadAhead + Vector3.new(0, -frontFall.SpreadDown, 0)).Unit
			)
			v19 = (arm.limb.upperLength + arm.limb.lowerLength) * 0.97
			v21 = -fromFront.fwd * 0.6 + Vector3.new(0, 0.4, 0)
		end

		local armTo, v22 = Layers.armTo(anim, k, cframe, chest, v17 + v20 * v19, v21)
		v14[arm.side .. "Shoulder"] = armTo
		v14[arm.side .. "Elbow"] = v22
		v14[arm.side .. "Wrist"] = CFrame.Angles(fromFront.spread and 0.15 or 0.6, 0, 0)
	end

	self:_targets(v14)

	assist.orientation.CFrame = CFrame.fromAxisAngle(
		fromFront.axis,
		(math.clamp(fromFront.rate * t, math.min(fromFront.roll, 0), (math.max(fromFront.roll, 0))))
	) * fromFront.from
	assist.orientation.MaxTorque = v8 * frontFall.AssistTorque

	if fromFront.handsAt and not fromFront.landed then
		if part.AssemblyLinearVelocity.Y < -frontFall.BraceSpeed then
			assist.velocity.VectorVelocity = Vector3.new(0, -frontFall.BraceSpeed, 0)
			assist.velocity.MaxAxesForce = Vector3.new(0, v8 * frontFall.BraceForce, 0)
			assist.velocity.Enabled = true
		else
			assist.velocity.Enabled = false
		end
	end

	if fromFront.landed and not fromFront.stopped then
		local v16 = math.max(fromFront.slideSpeed - frontFall.Decel * v11, 0)
		local dot = flat(part.AssemblyLinearVelocity):Dot(fromFront.slideDir) -- inferred equivalent call

		if v16 <= 0 and dot < frontFall.EndSpeed then
			fromFront.stopped = t
			assist.velocity.Enabled = false
			assist.velocity.MaxAxesForce = Vector3.new(0, 0, 0)
		else
			assist.velocity.VectorVelocity = fromFront.slideDir * v16
			assist.velocity.MaxAxesForce = Vector3.new(1, 0, 1) * v8 * frontFall.DriveForce
			assist.velocity.Enabled = true
		end
	end

	local v16

	if fromFront.stopped then
		if math.max(part.AssemblyLinearVelocity.Magnitude, parts.Chest.AssemblyLinearVelocity.Magnitude) < fall.SettleSpeed then
			self.still += p
		else
			self.still = 0
		end

		v16 = smoothstep(self.still / fall.SettleTime) -- inferred equivalent call
	else
		v16 = 0
	end

	local flightStrength = frontFall.FlightStrength
	local v17 = flightStrength + (frontFall.SlideStrength - flightStrength) * v12
	local v18 = frontFall.ReachStrength * smoothstep(t / 0.06) -- inferred equivalent call

	if fromFront.spread then
		v18 = frontFall.SpreadStrength * smoothstep(t / 0.06) -- inferred equivalent call
	elseif fromFront.handsAt then
		local v19 = smoothstep((t - fromFront.handsAt) / 0.03) -- inferred equivalent call
		local v20 = v18 + (frontFall.BraceStrength - v18) * v19
		v18 = v20 + (frontFall.SlideStrength - v20) * v15
	end

	local v19 = v17 + (fall.RestStrength - v17) * v16

	if maxValue > 0 then
		v19 = math.max(v19, frontFall.FlopStrength * maxValue)
	end

	self:_strength(v5.Legs, v19)
	self:_strength(v5.Spine, (math.max(v17, frontFall.SpineStrength)))
	self:_strength(v5.Arms, v18)

	if fromFront.stopped and (fall.MinDownTime < t and self.still > fall.SettleTime or fall.MaxDownTime < t) then
		assist.orientation.MaxTorque = 0
		self.fromFront = nil
		self:_beginGetUp()
	end
end

function Body:_stepFall(p: number)
	local fall = Tuning.Fall
	local t = self.t
	local anim = self.anim
	local parts = self.parts

	local pending = self.pending

	if pending then
		self.pending = nil
		local impulse = pending.impulse
		local knock = pending.knock

		if knock then
			local spread = Tuning.AirKnock.Spread
			local spin = knock.spin
			local v8 = not spin and Vector3.new(0, 0, 0) or self:_com()

			for _, part in parts do
				if part == self.root then
					continue
				end

				local v9 = math.clamp(1 - (part.Position - knock.point).Magnitude / spread, 0, 1)
				local v10 = not spin and Vector3.new(0, 0, 0) or spin:Cross(part.Position - v8)
				part:ApplyImpulse((knock.carry + v10 + knock.dv * v9) * part:GetMass())
			end
		elseif impulse and pending.swept then
			local slide = Tuning.Slide
			local v8 = flat(impulse) / self.mass -- inferred equivalent call
			local v9 = string.sub(pending.part or "", 1, 4) == "Left" and "Left" or "Right"

			for _, v10 in v2 do
				local part = parts[v10]

				if part then
					part:ApplyImpulse(v8 * (string.sub(v10, 1, #v9) == v9 and 1 or slide.TackleOtherLeg) * part:GetMass())
				end
			end
		elseif impulse then
			local v8 = pending.part and parts[pending.part] or parts[self.sk.pelvisName]
			v8:ApplyImpulseAtPosition(impulse, pending.point or v8.Position)
		end
	end

	if self.sweptFall and Tuning.Slide.TackleSlip < t then
		self:_slick(false)
	end

	local motion, v8 = self:_motion()

	if flat(motion).Magnitude < 2 or self.sweptFall then -- inferred equivalent call
		v8 = self.fallDir
	end

	local v9 = smoothstep((t - fall.HoldTime) / 0.5) -- inferred equivalent call
	local v10 = mix(self.startPose.q, symmetric(anim, poses.Relaxed), v9)

	local cframe = parts.Chest.CFrame
	local chest = self.sk:boneOf("Chest", cframe)
	local v11 = cframe.LookVector:Dot(v8) > -0.2
	local unit = (v8 * 0.8 + Vector3.new(0, -1, 0)).Unit

	for k, arm in anim.m.arms do
		local v12 = v4[k]
		local v13 = cframe * arm.shoulderA0
		local v14 = chest.RightVector * (v12 * 0.35)
		local v15 = (arm.limb.upperLength + arm.limb.lowerLength) * 0.95
		local v16 = v13 + (unit + v14).Unit * v15
		local v17 = -unit + chest.RightVector * (v12 * 0.6)
		local armTo, v18 = Layers.armTo(anim, k, cframe, chest, v16, v17)
		v10[arm.side .. "Shoulder"] = armTo
		v10[arm.side .. "Elbow"] = v18
		v10[arm.side .. "Wrist"] = CFrame.Angles(0.5, 0, 0)
	end

	local neck

	if v11 then
		neck = CFrame.Angles(0.45, 0, 0)
	else
		neck = CFrame.Angles(-0.6, 0, 0)
	end

	v10.Neck = neck
	self:_targets(v10)

	if math.max(motion.Magnitude, parts.Chest.AssemblyLinearVelocity.Magnitude) < fall.SettleSpeed then
		self.still += p
	else
		self.still = 0
	end

	local v12 = smoothstep(self.still / fall.SettleTime) -- inferred equivalent call
	local v13 = 1 - smoothstep(t / fall.HoldTime) -- inferred equivalent call
	local v14 = lerp(lerp(fall.LooseStrength, fall.BodyStrength, v13), fall.RestStrength, v12) -- inferred equivalent call
	local v15 = fall.ReachStrength * smoothstep(t / 0.08) -- inferred equivalent call

	if fall.ReachFade < t then
		v15 = lerp(fall.ReachStrength, fall.LooseStrength * 1.5, smoothstep((t - fall.ReachFade) / 0.5)) -- inferred equivalent call
	end

	local v16 = lerp(v15, fall.RestStrength, v12) -- inferred equivalent call
	self:_strength(v5.Legs, v14)
	self:_strength(v5.Spine, (math.max(v14, 0.2)))
	self:_strength(v5.Arms, v16)

	if fall.MinDownTime < t and self.still > fall.SettleTime or fall.MaxDownTime < t and not self:_aloft() then
		self:_beginGetUp()
	end
end

function Body:_beginGetUp(flag: boolean?)
	local parts = self.parts
	local part = parts[self.sk.pelvisName]
	local cframe = parts.Chest.CFrame
	self.mode = "GetUp"
	self.t = 0
	self.prone = not flag and cframe.LookVector.Y < 0
	local v8 = flat(parts.Head.Position - part.Position) -- inferred equivalent call

	if not self.prone then
		v8 = -v8
	end

	if flag then
		v8 = flat(self.sk:boneOf(self.sk.pelvisName, part.CFrame).LookVector) -- inferred equivalent call
	end

	if v8.Magnitude < 0.2 then
		v8 = flat(cframe.LookVector) -- inferred equivalent call
	end

	local v9 = not (v8.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v8.Unit
	self.yaw = math.atan2(-v9.X, -v9.Z)
	self.naturalYaw = self.yaw
	self.drive = 0
	self.driveDir = nil
	self.driveOff = nil
	self.groundY = self:_groundY(part.Position)
	self.from = part.CFrame
	self.getUpFrom = self.sk:read().q
	self.feetCenter = nil
	self.spots = nil
	self.balls = nil
	self.heels = nil
	self.footRoll = nil
	self.rollNow = nil
	self.shinLean = nil
	self.comOffset = nil
	self.gatherWait = 0

	self.getUpEarly = nil
	local assist = self.assist
	assist.position.Position = part.Position
	assist.position.MaxForce = 0
	assist.position.Enabled = true
	assist.orientation.CFrame = part.CFrame.Rotation
	assist.orientation.MaxTorque = 0
	assist.orientation.Enabled = true
end

function Body:_com()
	local total = Vector3.new(0, 0, 0)
	local total2 = 0

	for _, part in self.parts do
		if part == self.root then
			continue
		end

		local mass = part.Mass
		total += part.Position * mass
		total2 += mass
	end

	return total / math.max(total2, 1e-6)
end

function Body:_stepGetUp(p: number)
	local getUp = Tuning.GetUp
	local anim = self.anim
	local sk = self.sk
	local parts = self.parts
	local part = parts[sk.pelvisName]
	local v8 = self.t
	local v9 = self.mass * workspace.Gravity

	local wish = self.wish
	local v10 = wish and wish.Magnitude > getUp.DriveDeadzone and 1 or 0
	self.drive += math.clamp(v10 - self.drive, -p / getUp.DriveEase, p / getUp.DriveEase)
	local drive = self.drive

	if v10 > 0 and wish then
		local unit = flat(wish).Unit -- inferred equivalent call

		if not self.spots then
			local v11 = math.clamp(
				wrapAngle(math.atan2(-unit.X, -unit.Z) - self.naturalYaw), -- inferred equivalent call
				-getUp.DriveTurn,
				getUp.DriveTurn
			)
			local angle = wrapAngle(self.naturalYaw + v11 - self.yaw) -- inferred equivalent call
			self.yaw += math.clamp(angle, -getUp.DriveTurnRate * p, getUp.DriveTurnRate * p)
		end

		self.driveDir = unit
	end

	local cframe = CFrame.Angles(0, self.yaw, 0)
	local lookVector = cframe.LookVector
	local v11 = sk.restRot[sk.pelvisName]
	local upVector = part.CFrame.UpVector
	local v12 = math.atan2(upVector:Dot(lookVector), upVector.Y)

	if self.driveDir then
		local driveFacing = getUp.DriveFacing
		drive *= smoothstep((lookVector:Dot(self.driveDir) - driveFacing[1]) / (driveFacing[2] - driveFacing[1])) -- inferred equivalent call
	end

	local pelvisHeight = anim.m.pelvisHeight
	local groundY = self.groundY
	local prone = self.prone
	local gatherTime = getUp.GatherTime
	local v13 = getUp.GatherTime + getUp.PushTime
	local v14 = getUp.GatherTime + getUp.PushTime + getUp.RiseTime
	local v15 = v14 + getUp.StandTime
	local assist = self.assist

	local v16 = if prone then poses.ProneGather else poses.SupineGather
	local v17 = symmetric(anim, v16)
	local v18 = if prone then poses.PronePush else poses.SupinePush
	local v19 = symmetric(anim, v18)
	local v20

	if prone then
		v20 = getUp.ProneGatherHeight
	else
		v20 = getUp.SupineGatherHeight
	end

	local v21

	if prone then
		v21 = getUp.ProneGatherPitch
	else
		v21 = getUp.SupineGatherPitch
	end

	local v22

	if prone then
		v22 = getUp.PronePushHeight
	else
		v22 = getUp.SupinePushHeight
	end

	local v23

	if prone then
		v23 = getUp.PronePushPitch
	else
		v23 = getUp.SupinePushPitch
	end

	local v24 = pelvisHeight - getUp.RiseDrop

	if
		gatherTime <= v8
		and not self.spots
		and self.gatherWait < getUp.GatherWait
		and part.Position.Y - groundY < v20 - getUp.GatherSlack
	then
		self.gatherWait += p
		v8 = gatherTime - 0.001
		self.t = v8
	end

	local spots = self.spots
	local feetCenter = self.feetCenter

	if gatherTime <= v8 and not spots then
		local rightVector = cframe.RightVector

		self.footRoll = {}
		local v25 = {}
		local total = Vector3.new(0, 0, 0)

		for k, leg in anim.m.legs do
			local part2 = parts[leg.side .. "Foot"]
			local cframe2 = CFrame.Angles(0, self.yaw - v4[k] * Tuning.ToeOut, 0)

			local lookVector2 = sk:boneOf(leg.side .. "Foot", part2.CFrame).LookVector
			local v26 = math.atan2(-lookVector2.Y, (lookVector2:Dot(cframe2.LookVector)))

			if v26 < -1.5707963267948966 then
				v26 += 6.283185307179586
			end

			self.footRoll[k] = v26
			local position = part2:GetPivot().Position

			if prone then
				local v27 = position + (cframe2 * CFrame.Angles(-v26, 0, 0)):VectorToWorldSpace(self.feet[k].ball)
				v25[k] = Vector3.new(v27.X, groundY, v27.Z) - cframe2:VectorToWorldSpace((Vector3.new(0, 0, self.feet[k].ball.Z)))
			else
				v25[k] = Vector3.new(position.X, groundY, position.Z)
			end

			total += v25[k] * 0.5
		end

		local clone = table.clone(v25)
		local vector3 = Vector3.new(self.from.X, groundY, self.from.Z)
		local v26 = if prone then getUp.ProneFeet else getUp.SupineFeet
		local v27 = vector3 + lookVector * v26 - total
		local v28 = if prone then getUp.ProneFeetIn else getUp.FeetIn
		local v29 = v27 * v28
		local v30 = total + v29

		for k in v25 do
			v25[k] += v29
		end

		self.balls = {}
		self.heels = {}
		self.rollNow = {}
		self.shinLean = {}
		self.stepFrom = {}

		self.leadFoot = (self.leadFoot or 2) % 2 + 1
		self.stepAt = {}
		spots = {}

		for k in anim.m.legs do
			local vector = v25[k] - v30
			local v31 = math.clamp(vector:Dot(lookVector), -getUp.FeetStagger * 0.5, getUp.FeetStagger * 0.5)
			local v32 = math.clamp(vector:Dot(rightVector) * v4[k], getUp.FeetApart[1], getUp.FeetApart[2])
			spots[k] = v30 + lookVector * v31 + rightVector * (v4[k] * v32)
			local cframe2 = CFrame.Angles(0, self.yaw - v4[k] * Tuning.ToeOut, 0)
			self.balls[k] = spots[k] + cframe2:VectorToWorldSpace((Vector3.new(0, 0, self.feet[k].ball.Z)))
			self.heels[k] = spots[k] + cframe2:VectorToWorldSpace((Vector3.new(0, 0, self.feet[k].heel.Z)))
			self.stepFrom[k] = clone[k] - spots[k]
			self.stepAt[k] = gatherTime + (k == self.leadFoot and 0 or getUp.StepDelay)
			self.rollNow[k] = self.footRoll[k]
		end

		feetCenter = (spots[1] + spots[2]) * 0.5
		self.spots = spots
		self.feetCenter = feetCenter
		self:_pinFeet(true)
		self:_slick(false)
	end

	local v25 = getUp.Strength
	local v26, v27, v28, v29

	if v8 < gatherTime then
		local v30 = smoothstep(v8 / gatherTime) -- inferred equivalent call
		v26 = mix(self.getUpFrom, v17, v30)

		if prone then
			local v31 = cframe * CFrame.Angles(-1.5707963267948966 - getUp.ShinTilt, 0, 0)

			for _, leg in anim.m.legs do
				local cframe2 = sk:boneOf(leg.side .. "Thigh", parts[leg.side .. "Thigh"].CFrame)
				v26[leg.side .. "Knee"] = v26[leg.side .. "Knee"]:Lerp(cframe2:Inverse() * v31, v30)
			end
		end

		v25 = (getUp.Strength - 0.5) * v30 + 0.5
		local v31 = self.from.Y - groundY
		v27 = v31 + (v20 - v31) * v30

		local v32 = getUp.GatherForce[1]
		v28 = v32 + (getUp.GatherForce[2] - v32) * v30
		v29 = 0
	elseif v8 < v13 then
		local v30 = smoothstep((v8 - gatherTime) / getUp.PushTime) -- inferred equivalent call
		v26 = mix(v17, v19, v30)
		v27 = v20 + (v22 - v20) * v30
		v21 += (v23 - v21) * v30
		v29 = smoothstep((v8 - gatherTime) / (getUp.PushTime * getUp.BalanceTime)) -- inferred equivalent call
		local v31 = getUp.GatherForce[2]
		v28 = v31 + (getUp.AssistForce - v31) * v30
	else
		if v8 < v14 then
			local v30 = smoothstep((v8 - v13) / getUp.RiseTime) -- inferred equivalent call
			v26 = mix(v19, symmetric(anim, poses.Crouch), v30)
			v27 = v22 + (v24 - v22) * v30
			v21 = v23 + (getUp.RisePitch - v23) * v30
		else
			local v30 = smoothstep((v8 - v14) / getUp.StandTime) -- inferred equivalent call
			v26 = mix(symmetric(anim, poses.Crouch), symmetric(anim, poses.Stand), v30)
			v27 = v24 + (pelvisHeight - 0.06 - v24) * v30
			local risePitch = getUp.RisePitch
			v21 = risePitch + (-0.02 - risePitch) * v30
		end

		v28 = getUp.AssistForce
		v29 = 1
	end

	if drive > 0 and v13 <= v8 then
		v21 -= getUp.DriveLean * drive * smoothstep((v8 - v13) / (getUp.RiseTime * getUp.DriveLeanIn)) -- inferred equivalent call
	end

	local cframe6 = cframe * CFrame.Angles(v21, 0, 0) * v11

	if v8 < gatherTime then
		cframe6 = self.from.Rotation:Lerp(cframe6, smoothstep(v8 / gatherTime)) -- inferred equivalent call
	end

	local cframe2 = part.CFrame
	local comOffset2 = flat(self:_com() - cframe2.Position) -- inferred equivalent call
	local comOffset = self.comOffset

	if comOffset then
		comOffset2 = comOffset:Lerp(comOffset2, (math.min(1, p * 12)))
	end

	self.comOffset = comOffset2
	local vector3 = Vector3.new(self.from.X, 0, self.from.Z)

	if feetCenter then
		local total = Vector3.new(0, 0, 0)

		for k in anim.m.legs do
			local lookVector2 = CFrame.Angles(0, self.yaw - v4[k] * Tuning.ToeOut, 0).LookVector
			total += flat(spots[k] + lookVector2 * getUp.Balance) * 0.5 -- inferred equivalent call
		end

		vector3 = vector3:Lerp(total - comOffset2, v29)

		if drive > 0 and self.driveDir then
			vector3 += lookVector * (getUp.DriveLead * drive * v29 * smoothstep(v12 / getUp.DriveLeanMin)) -- inferred equivalent call
		end
	end

	local v30 = groundY + v27

	if feetCenter then
		local cframe3 = sk:boneOf(sk.pelvisName, cframe2)
		local v31 = smoothstep((v8 - gatherTime) / 0.15) -- inferred equivalent call

		local v32 = Vector3.new(vector3.X, v30, vector3.Z) - cframe2.Position

		if v32.Magnitude > getUp.LegLead then
			v32 = v32.Unit * getUp.LegLead
		end

		local v38 = cframe2 + v32

		for k, leg in anim.m.legs do
			local foot = self.feet[k]
			local v39 = self.yaw - v4[k] * Tuning.ToeOut
			local cframe4 = CFrame.Angles(0, v39, 0)

			local vector = parts[leg.side .. "Shin"]:GetPivot().Position - parts[leg.side .. "Foot"]:GetPivot().Position
			local v40 = math.atan2(vector:Dot(cframe4.LookVector), vector.Y)
			local shinLean = self.shinLean
			local v41 = self.shinLean[k] or v40
			local v42 = math.min(1, p * 15)
			shinLean[k] = v41 + (v40 - v41) * v42
			local v43 = self.stepAt[k]
			local v44 = self.footRoll[k]
			local v45 = math.max(
				v44 * (1 - smoothstep((v8 - v43) / getUp.RollTime)), -- inferred equivalent call
				(math.min(self.shinLean[k] - getUp.MaxDorsi, 1.5707963267948966))
			)
			local v46 = self.rollNow[k]
			local v47 = math.clamp(v45, v46 - getUp.HeelRate * p, v46 + getUp.HeelRate * p)
			self.rollNow[k] = v47
			local cframe5 = cframe4 * CFrame.Angles(-v47, 0, 0)
			local v48

			if v47 >= 0 then
				v48 = self.balls[k] - cframe5:VectorToWorldSpace(foot.ball)
			else
				v48 = self.heels[k] - cframe5:VectorToWorldSpace(foot.heel)
			end

			local v49 = smoothstep((v8 - v43) / getUp.StepTime) -- inferred equivalent call

			if v49 < 1 then
				v48 += self.stepFrom[k] * (1 - v49) + Vector3.new(
					0,
					getUp.StepLift * math.sin(3.141592653589793 * v49),
					0
				)
			end

			local minY = 0

			for _, corner in foot.corners do
				minY = math.min(minY, cframe5:VectorToWorldSpace(corner).Y)
			end

			local vector3_2 = Vector3.new(v48.X, math.max(v48.Y, groundY - minY + 0.02), v48.Z)
			local lookVector2 = CFrame.Angles(0, v39 - v4[k] * 0.2, 0).LookVector

			local solveLimb, v50 = IK.solveLimb(leg.limb, v38 * leg.hipA0, vector3_2, lookVector2)
			local v51 = cframe3:Inverse() * solveLimb
			local v52 = sk:boneOf(leg.side .. "Thigh", parts[leg.side .. "Thigh"].CFrame):Inverse() * v50
			local v53 = sk:boneOf(leg.side .. "Shin", parts[leg.side .. "Shin"].CFrame):Inverse() * cframe5.Rotation
			v26[leg.side .. "Hip"] = v26[leg.side .. "Hip"]:Lerp(v51, v31)
			v26[leg.side .. "Knee"] = v26[leg.side .. "Knee"]:Lerp(v52, v31)
			v26[leg.side .. "Ankle"] = v26[leg.side .. "Ankle"]:Lerp(v53, v31)
			local feetPin = self.feetPins[k]

			if feetPin then
				local v54 = smoothstep((v8 - gatherTime) / getUp.PinTime) -- inferred equivalent call
				feetPin.position.Position = vector3_2
				feetPin.position.MaxForce = v9 * getUp.PinForce * v54
				feetPin.position.Enabled = true
				feetPin.orientation.CFrame = cframe5.Rotation * sk.restRot[leg.side .. "Foot"]
				feetPin.orientation.MaxTorque = v9 * getUp.PinTorque * v54
				feetPin.orientation.Enabled = true
			end

			local part2 = parts[leg.side .. "Foot"]
			local v54

			if part2 then
				v54 = part2:GetPivot().Position
			else
				v54 = vector3_2
			end

			local v55 = cframe2 * leg.hipA0 - cframe2.Position
			local v56 = (leg.limb.upperLength + leg.limb.lowerLength) * 0.97
			local magnitude = (vector3 + flat(v55) - flat(v54)).Magnitude -- inferred equivalent call
			local v57 = math.sqrt((math.max(v56 * v56 - magnitude * magnitude, 0)))
			v30 = math.min(v30, (math.max(math.min(v54.Y, vector3_2.Y + 0.08) + v57 - v55.Y, groundY + v20)))
		end
	end

	assist.position.Position = Vector3.new(vector3.X, v30, vector3.Z)
	assist.position.MaxForce = v9 * v28
	assist.orientation.CFrame = cframe6
	local orientation = assist.orientation
	local v31 = v9 * getUp.AssistTorque
	local v32

	if v8 < gatherTime then
		v32 = smoothstep(v8 / gatherTime) * 0.7 + 0.3 -- inferred equivalent call
	else
		v32 = 1
	end

	orientation.MaxTorque = v31 * v32

	self:_targets(v26)
	self:_strength(v5.Legs, v25 * 1.4)

	if feetCenter then
		local v38 = smoothstep((v8 - gatherTime) / 0.15) -- inferred equivalent call
		self:_atLeast(v7, v9 * getUp.LegTorque * v38)
		local v39 = v9 * getUp.AnkleTorque
		local gatherAnkle = getUp.GatherAnkle
		self:_atLeast(v6, v39 * (gatherAnkle + (1 - gatherAnkle) * v38))
	else
		self:_atLeast(v6, v9 * getUp.AnkleTorque * getUp.GatherAnkle * smoothstep(v8 / gatherTime)) -- inferred equivalent call
	end

	self:_strength(v5.Spine, v25 * 1.6)
	local arms = v5.Arms

	if gatherTime <= v8 and v8 < v13 then
		local pushArms = getUp.PushArms
		local v38 = smoothstep((v8 - gatherTime) / getUp.PushTime) -- inferred equivalent call
		v25 *= (pushArms - 1) * v38 + 1
	elseif v13 <= v8 then
		v25 *= getUp.PushArms
	end

	self:_strength(arms, v25)

	local y = part.CFrame.UpVector.Y
	local y2 = part.Position.Y
	local v38

	if groundY + pelvisHeight - 0.35 < y2 then
		v38 = y > 0.97
	else
		v38 = false
	end

	local v39

	if
		drive > 0.5
		and self.driveDir ~= nil
		and v13 < v8
		and part.Position.Y > groundY + pelvisHeight * getUp.DriveHeight
		and getUp.DriveLeanMin < v12
	then
		v39 = v12 < getUp.DriveLeanMax
	else
		v39 = false
	end

	local getUpEarly = self.getUpEarly
	local v40

	if getUpEarly == nil or not (v14 < v8 and y > 0.9) then
		v40 = false
	else
		v40 = part.Position.Y > groundY + pelvisHeight - getUpEarly.height
	end

	if v15 < v8 and v38 or v39 or v40 or getUp.MaxTime < v8 then
		local driveOff

		if v39 then
			driveOff = self.driveDir
		end

		self.driveOff = driveOff

		if getUpEarly and not v39 then
			self.handBackBlend = { duration = getUpEarly.blend, pace = getUpEarly.pace }
		end

		self:_handBack()
	end
end

function Body:dive(vector3: Vector3, p: number, diveLift: number, aim: Vector3?, vector3_2: Vector3?)
	local v8 = flat(vector3) -- inferred equivalent call
	local part = self.parts[self.sk.pelvisName]
	local v9 = self.active

	if v9 then
		if self.mode == "Block" then
			v9 = not self.landed

			if v9 then
				if v8.Magnitude >= 0.001 then
					v9 = self.launch ~= nil or part.AssemblyLinearVelocity.Y > 0
				else
					v9 = false
				end
			end
		else
			v9 = false
		end
	end

	if self.active and not v9 then
		return
	end

	local dive = Tuning.Dive
	local cframe = self.root.CFrame

	if v8.Magnitude < 0.001 then
		self:_block(diveLift, aim, vector3_2)
		return
	end

	local unit = v8.Unit
	local v10 = flat(cframe.LookVector) -- inferred equivalent call
	local v11 = not (v10.Magnitude > 0.001) and 0 or math.atan2(-v10.X, -v10.Z)
	local v12 = not vector3_2 and Vector3.new(0, 0, 0) or flat(vector3_2) -- inferred equivalent call
	local yaw

	if v12.Magnitude > 0.001 then
		yaw = math.atan2(-v12.X, -v12.Z)
	else
		yaw = v11
	end

	local diveTurn = wrapAngle(yaw - v11) -- inferred equivalent call
	local dot = unit:Dot(CFrame.Angles(0, yaw, 0).RightVector)
	local diveSide = dot >= 0 and 1 or -1
	local assemblyLinearVelocity = part.AssemblyLinearVelocity

	if v9 then
		self.t = 0
		self.still = 0
	else
		self:_goPhysical()
	end

	self.mode = "Dive"
	self.diveDir = unit
	self.diveSide = diveSide

	self.diveAcross = math.abs(dot)
	self.diveTurn = diveTurn
	self.diveLift = diveLift

	self.diveRate = math.sqrt(workspace.Gravity / Tuning.ReferenceGravity)
	self.aim = aim
	self.landed = nil
	self:_widenShoulders()
	local v13 = (dive.Lift + dive.LiftPower * diveLift) * self.diveRate

	if v9 then
		local v14 = math.max(part.Position.Y - self:_groundY(part.Position) - self.anim.m.pelvisHeight, 0)
		v13 = math.max(math.sqrt((math.max(v13 * v13 - 2 * workspace.Gravity * v14, 0))), assemblyLinearVelocity.Y)
	end

	self.launch = {
		v = flat(assemblyLinearVelocity) * 0.3 + unit * (dive.Speed + dive.SpeedPower * p) * self.diveRate + Vector3.new(0, 1, 0) * v13, -- inferred equivalent call
		w = ((Vector3.new(0, 1, 0)):Cross(unit) * lerp(dive.Roll[1], dive.Roll[2], diveLift) + Vector3.new(0, 1, 0) * (diveTurn / dive.TurnTime)) * self.diveRate -- inferred equivalent call
	}

	self.yaw = yaw
	local assist = self.assist
	assist.orientation.CFrame = self.parts[self.sk.pelvisName].CFrame.Rotation
	assist.orientation.MaxTorque = 0
	assist.orientation.Enabled = true
	self.model:SetAttribute("BodyState", "Diving")
end

function Body.keyDive(p, p2: string, vector3: Vector3, vector3_2: Vector3?): boolean
	local v8 = keeperDives() -- inferred equivalent call
	return v8 ~= nil and v8.begin(p, p2, vector3, vector3_2) == true
end

function Body:_widenShoulders()
	for _, shoulder in self.shoulders do
		shoulder.limit.UpperAngle = math.max(shoulder.cone, Tuning.Dive.ShoulderRange)
	end

	self.shouldersWide = true
	self.reaching = true
end

function Body:_narrowShoulders(flag: boolean?)
	local shouldersWide = false

	for _, shoulder in self.shoulders do
		local limit = shoulder.limit
		local attachment0 = limit.Attachment0
		local attachment1 = limit.Attachment1
		local upperAngle = shoulder.cone

		if not flag and attachment0 and attachment1 then
			upperAngle = math.clamp(
				math.deg((math.acos((math.clamp(attachment0.WorldAxis:Dot(attachment1.WorldAxis), -1, 1))))) + 3,
				shoulder.cone,
				limit.UpperAngle
			)
		end

		limit.UpperAngle = upperAngle
		shouldersWide = shouldersWide or shoulder.cone < upperAngle
	end

	self.shouldersWide = shouldersWide
end

function Body:_shoulderAllows(p: number, vector: Vector3)
	local shoulder = self.shoulders[p]
	local limit = shoulder and shoulder.limit

	if not (limit and limit.LimitsEnabled and limit.Attachment0) then
		return vector
	end

	local worldAxis = limit.Attachment0.WorldAxis
	local v8 = math.rad(limit.UpperAngle) - 0.1

	if vector:Dot(worldAxis) >= math.cos(v8) then
		return vector
	end

	local v9 = vector - worldAxis * vector:Dot(worldAxis)

	if v9.Magnitude < 0.0001 then
		return worldAxis
	end

	return worldAxis * math.cos(v8) + v9.Unit * math.sin(v8)
end

function Body:_reachArms(p, cframe: CFrame, cframe2: CFrame, vector3: Vector3, p2: number)
	local anim = self.anim
	local upVector = cframe2.UpVector
	local arms = anim.m.arms
	local v8 = (cframe * arms[1].shoulderA0 + cframe * arms[2].shoulderA0) * 0.5

	for k, arm in arms do
		local v9 = v4[k]
		local v10 = arm.limb.upperLength + arm.limb.lowerLength
		local v11 = cframe * arm.shoulderA0
		local v12 = self:_shoulderAllows(k, (v8 + vector3 * v10 + cframe2.RightVector * (v9 * p2) - v11).Unit)

		local shoulder = self.shoulders[k]
		local worldAxis = shoulder and shoulder.limit.Attachment1 and shoulder.limit.Attachment1.WorldAxis

		if worldAxis and worldAxis:Dot(v12) < Tuning.Dive.ArmSwingVia then
			v12 = (v12 + cframe2.LookVector).Unit
		end

		local v13 = v11 + v12 * v10
		local v14 = -cframe2.LookVector * 0.3 - upVector * 0.2 + cframe2.RightVector * (v9 * 0.6)
		local armTo, v15 = Layers.armTo(anim, k, cframe, cframe2, v13, v14)
		p[arm.side .. "Shoulder"] = armTo
		p[arm.side .. "Elbow"] = v15
	end
end

function Body:_stepDive(p: number)
	local dive = Tuning.Dive
	local anim = self.anim
	local sk = self.sk
	local parts = self.parts
	local part = parts[sk.pelvisName]
	local t = self.t

	local launch = self.launch

	if launch then
		self.launch = nil
		local position = part.Position

		for _, part2 in parts do
			part2.AssemblyLinearVelocity = launch.v + launch.w:Cross(part2.Position - position)
			part2.AssemblyAngularVelocity = launch.w
		end
	end

	local cframe = parts.Chest.CFrame
	local chest = sk:boneOf("Chest", cframe)
	local upVector = chest.UpVector
	local v8 = symmetric(anim, poses.DiveLegs)

	for k, leg in anim.m.legs do
		if v4[k] ~= self.diveSide and self.diveAcross > 0.5 then
			v8[leg.side .. "Hip"] = CFrame.Angles(0, 0, v4[k] * 0.25) * CFrame.Angles(0.3, 0, 0)
		end
	end

	local diveLift = self.diveLift
	local diveRate = self.diveRate or 1
	local arms = anim.m.arms
	local v9 = (cframe * arms[1].shoulderA0 + cframe * arms[2].shoulderA0) * 0.5
	local unit = (upVector * lerp(dive.ArmUp[1], dive.ArmUp[2], diveLift) + self.diveDir * lerp(dive.ArmOut[1], dive.ArmOut[2], diveLift) + chest.LookVector * lerp(dive.ArmForward[1], dive.ArmForward[2], diveLift)).Unit -- inferred equivalent call

	if self.aim then
		local vector = self.aim - v9

		if vector.Magnitude < 10 and vector:Dot(self.diveDir) > 0 then
			unit = unit:Lerp(vector.Unit, 0.5).Unit
		end
	end

	self:_reachArms(v8, cframe, chest, unit, dive.HandGap)
	v8.Waist = CFrame.Angles(0, 0, -self.diveSide * self.diveAcross * 0.12)
	v8.Neck = CFrame.Angles(0.2, 0, -self.diveSide * self.diveAcross * 0.2)

	local groundY = self:_groundY(part.Position)

	if
		not self.landed
		and 0.2 / diveRate < t
		and (part.Position.Y - groundY < 1.3 or dive.MaxFlight / diveRate < t)
	then
		self.landed = t
	end

	local flightStrength = dive.FlightStrength
	local legStrength = dive.LegStrength
	local v10, v11

	if self.landed then
		local v12 = t - self.landed
		local v13 = smoothstep(v12 / 0.25) -- inferred equivalent call
		local v14 = symmetric(anim, poses.Relaxed)

		local v15 = mix(v8, v14, v13 * 0.6)
		flightStrength = lerp(flightStrength, dive.LandStrength, v13) -- inferred equivalent call
		legStrength = lerp(legStrength, dive.LandStrength, v13) -- inferred equivalent call
		v10 = smoothstep((v12 - dive.ArmHold) / 0.4) -- inferred equivalent call
		local v16 = v8
		v8 = v15

		for _, arm in v5.Arms do
			local v17 = v16[arm]
			local v18 = v14[arm]

			if not v17 then
				continue
			end

			if v18 then
				v17 = v17:Lerp(v18, v10 * 0.6)
			end

			v8[arm] = v17
		end

		v11 = lerp(lerp(dive.FlightStrength, dive.HoldStrength, v13), dive.LandStrength, v10) -- inferred equivalent call

		if dive.ArmHold < v12 then
			self.reaching = false
		end
	else
		v11 = flightStrength
		v10 = 0
	end

	self:_targets(v8)
	self:_strength(v5.Arms, v11)

	local assist = self.assist
	local v12 = math.min(lerp(dive.Roll[1], dive.Roll[2], diveLift) * diveRate * t, dive.SideRoll) -- inferred equivalent call
	local cframe2 = CFrame.Angles(0, self.yaw - self.diveTurn * (1 - smoothstep(t * diveRate / dive.TurnTime)), 0) -- inferred equivalent call
	local cross = (Vector3.new(0, 1, 0)):Cross(CFrame.Angles(0, self.yaw, 0):VectorToObjectSpace(self.diveDir))
	assist.orientation.CFrame = cframe2 * CFrame.fromAxisAngle(cross, v12) * sk.restRot[sk.pelvisName]
	assist.orientation.MaxTorque = self.mass * workspace.Gravity * dive.AssistTorque * (1 - v10)
	self:_strength(v5.Spine, flightStrength * 0.8)
	self:_strength(v5.Legs, legStrength)

	if self.landed then
		if part.AssemblyLinearVelocity.Magnitude < Tuning.Fall.SettleSpeed then
			self.still += p
		else
			self.still = 0
		end

		if self.still > 0.3 and t - self.landed > 0.5 or t - self.landed > 2.5 then
			self:_beginGetUp()
		end
	end
end

function Body:_block(value: number, aim: Vector3?, vector3: Vector3?)
	local dive = Tuning.Dive
	local block = dive.Block
	local v8 = flat(self.root.CFrame.LookVector) -- inferred equivalent call
	local v9 = not (v8.Magnitude > 0.001) and 0 or math.atan2(-v8.X, -v8.Z)
	local v10 = not vector3 and Vector3.new(0, 0, 0) or flat(vector3) -- inferred equivalent call
	local yaw

	if v10.Magnitude > 0.001 then
		yaw = math.atan2(-v10.X, -v10.Z)
	else
		yaw = v9
	end

	local diveTurn = wrapAngle(yaw - v9) -- inferred equivalent call
	local assemblyLinearVelocity = self.parts[self.sk.pelvisName].AssemblyLinearVelocity
	self:_goPhysical()
	self.mode = "Block"
	self.yaw = yaw
	self.diveTurn = diveTurn
	self.aim = aim
	self.landed = nil
	self:_widenShoulders()

	local v11 = lerp(block.Height[1], block.Height[2], math.clamp(value, 0, 1)) + math.max(value - 1, 0) * block.HeightPast -- inferred equivalent call
	local v12 = math.sqrt(2 * workspace.Gravity * v11)
	self.launch = {
		v = flat(assemblyLinearVelocity) * block.Carry + Vector3.new(0, 1, 0) * v12, -- inferred equivalent call
		w = Vector3.new(0, 1, 0) * (diveTurn / dive.TurnTime)
	}

	local assist = self.assist
	assist.orientation.CFrame = self.parts[self.sk.pelvisName].CFrame.Rotation
	assist.orientation.MaxTorque = 0
	assist.orientation.Enabled = true
	self.model:SetAttribute("BodyState", "Diving")
end

function Body:_stepBlock(p: number)
	local dive = Tuning.Dive
	local block = dive.Block
	local anim = self.anim
	local sk = self.sk
	local parts = self.parts
	local part = parts[sk.pelvisName]
	local t = self.t

	local launch = self.launch

	if launch then
		self.launch = nil
		local position = part.Position

		for _, part2 in parts do
			part2.AssemblyLinearVelocity = launch.v + launch.w:Cross(part2.Position - position)
			part2.AssemblyAngularVelocity = launch.w
		end
	end

	local assemblyLinearVelocity = part.AssemblyLinearVelocity
	local groundY = self:_groundY(part.Position)
	local v8 = part.Position.Y - groundY
	local y = part.CFrame.UpVector.Y

	if not self.landed then
		if
			t > 0.15
			and assemblyLinearVelocity.Y < 0
			and block.UprightMin < y
			and v8 < anim.m.pelvisHeight + block.LandAbove
		then
			self:_handBack()
			return
		elseif t > 0.2 and (y < block.UprightMin and v8 < 2 or dive.MaxFlight < t) then
			self.landed = t
		end
	end

	local cframe = parts.Chest.CFrame
	local chest = sk:boneOf("Chest", cframe)
	local upVector = chest.UpVector

	local v9 = mix(
		symmetric(anim, poses.BlockLegs),
		symmetric(anim, poses.BlockLand),
		smoothstep(-assemblyLinearVelocity.Y / block.ReachDownSpeed) -- inferred equivalent call
	)

	local arms = anim.m.arms
	local v10 = (cframe * arms[1].shoulderA0 + cframe * arms[2].shoulderA0) * 0.5
	local unit = (upVector + chest.LookVector * block.ArmForward).Unit

	if self.aim then
		local v11 = self.aim - v10

		local jumpReach = self.jumpReach
		local v12 = not jumpReach and 0.3 or jumpReach.minUp
		local magnitude = v11.Magnitude

		if magnitude < block.AimRange and magnitude > 0.001 and v12 < v11.Unit:Dot(upVector) then
			local v13

			if jumpReach then
				local v14 = math.min(jumpReach.far or block.AimRange, block.AimRange)
				local v15 = 1 - math.clamp((magnitude - jumpReach.near) / math.max(v14 - jumpReach.near, 0.001), 0, 1)
				v13 = lerp(jumpReach.pull[1], jumpReach.pull[2], v15) -- inferred equivalent call
			else
				v13 = 0.5
			end

			unit = unit:Lerp(v11.Unit, v13).Unit
		end
	end

	self:_reachArms(v9, cframe, chest, unit, block.HandGap)
	v9.Neck = CFrame.Angles(block.LookUp, 0, 0)

	local flightStrength = dive.FlightStrength
	local v11 = dive.FlightStrength * 0.8
	local legStrength = block.LegStrength
	local assistTorque = block.AssistTorque

	if self.landed then
		local v12 = t - self.landed
		local v13 = smoothstep(v12 / 0.25) -- inferred equivalent call
		v9 = mix(v9, symmetric(anim, poses.Relaxed), v13 * 0.8)
		flightStrength = lerp(flightStrength, dive.LandStrength, v13) -- inferred equivalent call
		v11 = lerp(v11, dive.LandStrength, v13) -- inferred equivalent call
		legStrength = lerp(legStrength, dive.LandStrength, v13) -- inferred equivalent call
		assistTorque *= 1 - v13
		self.reaching = false

		if assemblyLinearVelocity.Magnitude < Tuning.Fall.SettleSpeed then
			self.still += p
		else
			self.still = 0
		end

		if self.still > 0.3 and v12 > 0.5 or v12 > 2.5 then
			self:_beginGetUp()
		end
	end

	self:_targets(v9)
	self:_strength(v5.Arms, flightStrength)
	self:_strength(v5.Spine, v11)
	self:_strength(v5.Legs, legStrength)

	local assist = self.assist
	local orientation = assist.orientation
	orientation.CFrame = CFrame.Angles(0, self.yaw - self.diveTurn * (1 - smoothstep(t / dive.TurnTime)), 0) * sk.restRot[sk.pelvisName] -- inferred equivalent call
	assist.orientation.MaxTorque = self.mass * workspace.Gravity * assistTorque
end

function Body:slide(vector3: Vector3, value: number?)
	if self.active then
		return
	end

	local slide = Tuning.Slide
	local v8 = flat(vector3) -- inferred equivalent call

	if v8.Magnitude < 0.001 then
		v8 = flat(self.root.CFrame.LookVector) -- inferred equivalent call
	end

	local unit = v8.Unit
	local part = self.parts[self.sk.pelvisName]
	local vector = flat(part.AssemblyLinearVelocity) -- inferred equivalent call
	local slideSpeed = math.min(math.max(math.max(vector:Dot(unit), 0) * slide.Boost, slide.MinSpeed), slide.MaxSpeed)
	self:_goPhysical()
	self:_setCollision(true, Body.SlideGroup)
	self:_slick(true)
	self.mode = "Slide"
	self.slideDir = unit
	self.yaw = math.atan2(-unit.X, -unit.Z)
	self.slideSpeed = slideSpeed
	self.lead = value or 2
	self.slideEnd = nil
	self.fromRot = part.CFrame.Rotation

	self.launch = {
		v = unit * slideSpeed + (vector - unit * vector:Dot(unit)) * 0.3,
		w = unit:Cross(Vector3.new(0, 1, 0)) * slide.TipBack
	}

	self.tackled = {}
	self.probeLast = {}

	local children = {}

	for _, v9 in CollectionService:GetTagged("MannequinCharacter") do
		if not (v9 ~= self.model and v9:GetAttribute("BodyState") == "Animated") then
			continue
		end

		for _, childName in v2 do
			local child = v9:FindFirstChild(childName)

			if child then
				table.insert(children, child)
			end
		end
	end

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.FilterDescendantsInstances = children

	overlapParams.CollisionGroup = "Ball"
	self.legParams = overlapParams
	local assist = self.assist
	assist.orientation.CFrame = self.fromRot
	assist.orientation.MaxTorque = 0
	assist.orientation.Enabled = true
	assist.velocity.VectorVelocity = unit * slideSpeed
	assist.velocity.MaxAxesForce = Vector3.new(0, 0, 0)
	assist.velocity.Enabled = true
	self.model:SetAttribute("BodyState", "Sliding")
end

function Body:_slick(flag: boolean, list)
	if flag then
		if self.slickSaved then
			return
		end

		local customPhysicalPropertiesByPart = {}

		for k, part in self.parts do
			if not (part ~= self.root and (list == nil or table.find(list, k) ~= nil)) then
				continue
			end

			customPhysicalPropertiesByPart[part] = part.CustomPhysicalProperties or false
			local currentPhysicalProperties = part.CurrentPhysicalProperties
			part.CustomPhysicalProperties = PhysicalProperties.new(
				currentPhysicalProperties.Density,
				Tuning.Slide.Friction,
				currentPhysicalProperties.Elasticity,
				100,
				currentPhysicalProperties.ElasticityWeight
			)
		end

		self.slickSaved = customPhysicalPropertiesByPart
	else
		local slickSaved = self.slickSaved

		if not slickSaved then
			return
		end

		self.slickSaved = nil

		for k, v8 in slickSaved do
			k.CustomPhysicalProperties = v8 or nil
		end
	end
end

function Body:_slidePose(p: number)
	local slide = Tuning.Slide
	local anim = self.anim
	local parts = self.parts
	local lead = self.lead
	local v8 = 3 - self.lead
	local result = symmetric(anim, poses.Relaxed)
	local v9 = v3[lead]
	local v10 = v3[v8]

	local pelvisName = self.sk.pelvisName
	local upVector = self.sk:boneOf(pelvisName, parts[pelvisName].CFrame).UpVector
	local v11 = math.atan2(-upVector:Dot(self.slideDir), upVector.Y)

	result[v9 .. "Hip"] = CFrame.Angles(0, 0, v4[lead] * 0.06) * CFrame.Angles(
		math.clamp(slide.LeadThigh - v11, 0, 1.6),
		0,
		0
	)
	result[v9 .. "Knee"] = CFrame.Angles(-0.08, 0, 0)
	result[v9 .. "Ankle"] = CFrame.Angles(0.3, 0, 0)

	result[v10 .. "Hip"] = CFrame.Angles(0, 0, v4[v8] * slide.TrailOut) * CFrame.Angles(
		math.clamp(slide.TrailThigh - v11, 0, 1.6),
		0,
		0
	) * CFrame.Angles(0, -v4[v8] * slide.TrailTurn, 0)
	result[v10 .. "Knee"] = CFrame.Angles(-slide.TrailKnee, 0, 0)
	result[v10 .. "Ankle"] = CFrame.Angles(0.2, 0, 0)

	result.Waist = CFrame.Angles(-slide.TrunkCurl, 0, 0)
	result.Neck = CFrame.Angles(-0.45, 0, 0)

	local cframe = parts.Chest.CFrame
	local chest = self.sk:boneOf("Chest", cframe)
	local slideDir = self.slideDir

	for k, arm in anim.m.arms do
		local v12 = v4[k]
		local v13 = chest.RightVector * v12
		local v14 = cframe * arm.shoulderA0
		local v15 = arm.limb.upperLength + arm.limb.lowerLength
		local v16, v17

		if k == v8 then
			v16 = v14 + (-slideDir * 0.5 + Vector3.new(0, -0.85, 0) + v13 * 0.55).Unit * v15 * 0.95
			v17 = -slideDir * 0.5 + v13 * 0.5
		else
			v16 = v14 + (slideDir * 0.35 + Vector3.new(0, 0.45, 0) + v13 * 0.7).Unit * v15 * 0.85
			v17 = Vector3.new(0, -0.6, 0) + v13 * 0.4
		end

		local armTo, v18 = Layers.armTo(anim, k, cframe, chest, v16, v17)
		result[arm.side .. "Shoulder"] = armTo
		result[arm.side .. "Elbow"] = v18
		result[arm.side .. "Wrist"] = CFrame.Angles(k == v8 and 0.6 or 0.1, 0, 0)
	end

	if p < 1 then
		local v12 = {}

		for _, v13 in { v9 .. "Hip", v9 .. "Knee", v9 .. "Ankle" } do
			v12[v13] = result[v13]
		end

		result = mix(self.startPose.q, result, p)

		for k, v13 in v12 do
			result[k] = v13
		end
	end

	return result
end

function Body:_stepSlide(_: number)
	local slide = Tuning.Slide
	local parts = self.parts
	local part = parts[self.sk.pelvisName]
	local t = self.t
	local assist = self.assist
	local v8 = self.mass * workspace.Gravity

	local launch = self.launch

	if launch then
		self.launch = nil
		local position = part.Position

		for _, part2 in parts do
			part2.AssemblyLinearVelocity = launch.v + launch.w:Cross(part2.Position - position)
			part2.AssemblyAngularVelocity = launch.w
		end
	end

	local v9 = smoothstep(t / slide.DropTime) -- inferred equivalent call
	local slidePose = self:_slidePose(v9)
	local cframe = CFrame.Angles(0, self.yaw, 0)
	local v10 = -v4[3 - self.lead] * slide.Roll
	local v11 = cframe * CFrame.Angles(0, 0, v10) * CFrame.Angles(slide.Lean, 0, 0) * self.sk.restRot[self.sk.pelvisName]
	assist.orientation.CFrame = self.fromRot:Lerp(v11, v9)

	local v12 = math.max(self.slideSpeed - slide.Decel * math.max(t - slide.DropTime * 0.5, 0), 0)
	local dot = flat(part.AssemblyLinearVelocity):Dot(self.slideDir) -- inferred equivalent call
	local v13 = self.slideEnd

	if not v13 and slide.DropTime < t and (v12 < slide.EndSpeed or dot < slide.EndSpeed or slide.MaxTime < t) then
		self.slideEnd = t

		assist.velocity.Enabled = false
		assist.velocity.MaxAxesForce = Vector3.new(0, 0, 0)
		self:_setCollision(true)

		self.legParams = nil
		self.tackled = nil
		self.probeLast = nil
		v13 = t
	end

	if v13 then
		local v14 = smoothstep((t - v13) / 0.3) -- inferred equivalent call
		local supineGatherPitch = Tuning.GetUp.SupineGatherPitch
		assist.orientation.CFrame = v11:Lerp(
			cframe * CFrame.Angles(supineGatherPitch, 0, 0) * self.sk.restRot[self.sk.pelvisName],
			v14
		)
		assist.orientation.MaxTorque = v8 * slide.AssistTorque * (1 - v14 * 0.5)
		self:_targets(mix(slidePose, symmetric(self.anim, poses.SupineGather), v14))
		self:_strength(v5.Legs, lerp(slide.LegStrength, 0.8, v14)) -- inferred equivalent call
		self:_strength(v5.Spine, lerp(slide.SpineStrength, 0.8, v14)) -- inferred equivalent call
		self:_strength(v5.Arms, lerp(slide.ArmStrength, 0.5, v14)) -- inferred equivalent call

		if t - v13 > slide.SitTime then
			assist.orientation.Enabled = false
			self:_beginGetUp(true)
			self.getUpRate = slide.GetUpRate
		end
	else
		assist.velocity.VectorVelocity = self.slideDir * v12
		assist.velocity.MaxAxesForce = Vector3.new(1, 0, 1) * v8 * slide.DriveForce * v9
		assist.orientation.MaxTorque = v8 * slide.AssistTorque
		self:_targets(slidePose)

		self:_strength(v5.Legs, lerp(slide.DropLegStrength, slide.LegStrength, smoothstep((t - slide.DropTime) / 0.3))) -- inferred equivalent call
		self:_strength(v5.Spine, slide.SpineStrength)
		self:_strength(v5.Arms, slide.ArmStrength)
		self:_catchLegs()
	end
end

function Body:_catchLegs()
	local onTackle = self.onTackle
	local legParams = self.legParams

	if not (onTackle and legParams) then
		return
	end

	local slide = Tuning.Slide

	for _, v8 in v2 do
		local part = self.parts[v8]

		if not part then
			continue
		end

		local position = part.Position
		local v9 = self.probeLast[v8] or position
		self.probeLast[v8] = position
		local v10 = (position + v9) * 0.5
		local v11 = slide.ContactRadius + (position - v9).Magnitude * 0.5

		for _, v12 in workspace:GetPartBoundsInRadius(v10, v11, legParams) do
			local model = v12:FindFirstAncestorOfClass("Model")

			if not model or self.tackled[model] or model:GetAttribute("BodyState") ~= "Animated" then
				continue
			end

			self.tackled[model] = true
			onTackle(model, v12.Name, v12.Position, self.parts[self.sk.pelvisName].AssemblyLinearVelocity)
		end
	end
end

function Body:_handBack()
	self.mode = "HandBack"
	self.handBackAt = os.clock()
	self.reseatPending = true

	if not isClient then
		self:reseat()
	end
end

function Body:reseat()
	if not self.reseatPending then
		return
	end

	self.reseatPending = false
	local sk = self.sk
	local root = self.root
	local part = self.parts[sk.pelvisName]
	local cframe = part.CFrame
	local assemblyLinearVelocity = part.AssemblyLinearVelocity
	local driveOff = self.driveOff
	self.driveOff = nil
	local lunge

	if driveOff then
		lunge = Tuning.GetUp.DriveLunge
	end

	self.lunge = lunge

	self:finishHandBack()
	local groundY = self:_groundY(cframe.Position)
	local cframe2 = CFrame.new(cframe.X, groundY + self.anim.m.pelvisHeight, cframe.Z) * CFrame.Angles(0, self.yaw or 0, 0)
	local rootJoint = sk.rootJoint
	rootJoint.constraint.Transform = rootJoint.a0inv * cframe2:Inverse() * cframe * rootJoint.a1
	root.CFrame = cframe2
	local assemblyLinearVelocity2

	if driveOff then
		assemblyLinearVelocity2 = driveOff * math.max(
			flat(assemblyLinearVelocity):Dot(driveOff), -- inferred equivalent call
			Tuning.GetUp.DriveSpeed
		)
	else
		assemblyLinearVelocity2 = flat(assemblyLinearVelocity) * 0.5 -- inferred equivalent call
	end

	root.AssemblyLinearVelocity = assemblyLinearVelocity2
	root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

	local controllerManager = self.model:FindFirstChildOfClass("ControllerManager")
	local groundController = controllerManager and controllerManager:FindFirstChild("GroundController")

	if controllerManager and groundController and groundController:IsA("ControllerBase") then
		controllerManager.ActiveController = groundController
	end

	self:_guardStand(cframe2.Y)

	if self.onRecovered then
		self.onRecovered()
	end
end

function Body:_guardStand(p: number)
	if self.guardConn then
		self.guardConn:Disconnect()
	end

	local root = self.root
	local v8 = os.clock() + Tuning.GetUp.GuardTime
	self.guardConn = RunService.PreSimulation:Connect(function()
		if v8 < os.clock() or self.active or not root.Parent then
			if self.guardConn then
				self.guardConn:Disconnect()
				self.guardConn = nil
			end
		else
			local position = root.Position

			if position.Y < p - 0.1 then
				root.CFrame += Vector3.new(0, p - position.Y, 0)
				local assemblyLinearVelocity = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(
					assemblyLinearVelocity.X,
					math.max(assemblyLinearVelocity.Y, 0),
					assemblyLinearVelocity.Z
				)
			end
		end
	end)
end

function Body:finishHandBack()
	if not self.active then
		return
	end

	local sk = self.sk
	self:_targets(sk:read().q)

	for _, joint in sk.joints do
		joint.constraint.IsKinematic = true
	end

	self:_setCollision(false)
	local assist = self.assist
	assist.position.Enabled = false
	assist.orientation.Enabled = false
	assist.velocity.Enabled = false

	for _, feetPin in self.feetPins do
		feetPin.position.Enabled = false
		feetPin.orientation.Enabled = false
	end

	self:_slick(false)
	self:_pinFeet(false)
	self:_narrowShoulders(true)

	if self.kdive then
		local v8 = keeperDives() -- inferred equivalent call

		if v8 then
			v8.release(self)
		end

		self.kdive = nil
	end

	self.getUpRate = nil
	self.getUpEarly = nil
	self.active = false
	self.mode = nil
	self.model:SetAttribute("BodyState", "Animated")
end

function Body:standNow()
	if not self.active then
		return
	end

	self.reseatPending = false
	self.seatPending = false
	self.driveOff = nil
	self.lunge = nil
	self:finishHandBack()

	local controllerManager = self.model:FindFirstChildOfClass("ControllerManager")
	local groundController = controllerManager and controllerManager:FindFirstChild("GroundController")

	if controllerManager and groundController and groundController:IsA("ControllerBase") then
		controllerManager.ActiveController = groundController
	end
end

function Body:step(p: number)
	if not self.active then
		return
	end

	local t = self.t
	local v8

	if self.mode == "GetUp" then
		v8 = p * (self.getUpRate or 1)
	else
		v8 = p
	end

	self.t = t + v8

	if self.mode == "Fall" then
		self:_stepFall(p)
	elseif self.mode == "GetUp" then
		self:_stepGetUp(p)
	elseif self.mode == "Dive" then
		self:_stepDive(p)
	elseif self.mode == "KeyDive" then
		local v9 = keeperDives() -- inferred equivalent call

		if v9 then
			v9.step(self, p)
		end
	elseif self.mode == "Block" then
		self:_stepBlock(p)
	elseif self.mode == "Slide" then
		self:_stepSlide(p)
	elseif self.mode == "KickFall" then
		self:_stepKickFall(p)
	elseif self.mode == "FrontFall" then
		self:_stepFrontFall(p)
	elseif self.mode == "HandBack" and os.clock() - (self.handBackAt or 0) > 0.5 then
		self:reseat()
	end

	if self.seatPending and self.t > 0.25 then
		self:seatRoot()
	end

	if
		self.shouldersWide
		and (self.mode ~= "Dive" and self.mode ~= "Block" and self.mode ~= "KeyDive" or not self.reaching)
	then
		self:_narrowShoulders()
	end
end

function Body.destroy(data)
	if data.guardConn then
		data.guardConn:Disconnect()
	end

	for _, feetPin in data.feetPins do
		feetPin.position:Destroy()
		feetPin.orientation:Destroy()
		feetPin.attachment:Destroy()
	end

	data.assist.velocity:Destroy()
	data.assist.position:Destroy()
	data.assist.orientation:Destroy()
	data.assist.attachment:Destroy()
end

return Body