local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Spring = require(Shared:WaitForChild("Spring"))

local Skeleton = require(script:WaitForChild("Skeleton"))
local IK = require(script:WaitForChild("IK"))
local Tuning = require(script:WaitForChild("Tuning"))
local RemoteBody = require(script:WaitForChild("RemoteBody"))
local RunService = game:GetService("RunService")
local isClient = RunService:IsClient()
local localPlayer

if isClient then
	local Players = game:GetService("Players")
	localPlayer = Players.LocalPlayer
else
	localPlayer = nil
end

local Layers = require(script:WaitForChild("Layers"))

local DribbleLegs = require(script:WaitForChild("DribbleLegs"))

local KickLegs = require(script:WaitForChild("KickLegs"))

local PokeLegs = require(script:WaitForChild("PokeLegs"))

local v = nil
local function keeperDives() -- 5 equivalent calls inferred from this helper
	if v ~= nil then
		return v or nil
	end

	local keeperDives2 = script.Parent:FindFirstChild("KeeperDives")
	local v2

	if keeperDives2 and keeperDives2:IsA("ModuleScript") then
		v2 = require(keeperDives2)
	else
		v2 = false
	end

	v = v2

	return v or nil
end

local v2 = { "Left", "Right" }
local v3 = { -1, 1 }
local v4 = { 0, 0.5 }

local MannequinAnimation = {}
MannequinAnimation.__index = MannequinAnimation
MannequinAnimation.Tuning = Tuning
MannequinAnimation.Skeleton = Skeleton
MannequinAnimation.IK = IK

local function curve(list, p: number)
	if p <= list[1][1] then
		return list[1][2]
	end

	for i = 2, #list do
		local item = list[i]

		if p <= item[1] then
			local item2 = list[i - 1]
			return item2[2] + (item[2] - item2[2]) * (p - item2[1]) / (item[1] - item2[1])
		end
	end

	return list[#list][2]
end

MannequinAnimation.curve = curve

local function smoothstep(value: number) -- 25 equivalent calls inferred from this helper
	local v5 = math.clamp(value, 0, 1)
	return v5 * v5 * (3 - v5 * 2)
end

local function wrapAngle(p: number) -- 23 equivalent calls inferred from this helper
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

local function lerp(p: number, p2: number, p3: number) -- 10 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local function yawOf(cframe: CFrame) -- 9 equivalent calls inferred from this helper
	local lookVector = cframe.LookVector
	return (math.atan2(-lookVector.X, -lookVector.Z))
end

MannequinAnimation.yawOf = yawOf

local function measure(object)
	local minValue = 1e999
	local v5 = { legs = {}, arms = {} }

	for k, side in v2 do
		local part = object.parts[side .. "Foot"]
		local v6 = object.rest[part.Name]
		local halfSize = part.Size / 2
		local minY = 1e999
		local minZ = 1e999
		local maxZ = -1e999

		for _, v7 in { -1, 1 } do
			for _, v8 in { -1, 1 } do
				for _, v9 in { -1, 1 } do
					local v10 = v6 * Vector3.new(halfSize.X * v7, halfSize.Y * v8, halfSize.Z * v9)
					minY = math.min(minY, v10.Y)
					minZ = math.min(minZ, v10.Z)
					maxZ = math.max(maxZ, v10.Z)
				end
			end
		end

		minValue = math.min(minValue, minY)
		local restPivot = object:restPivot(side .. "Hip")
		local restPivot2 = object:restPivot(side .. "Knee")
		local restPivot3 = object:restPivot(side .. "Ankle")
		local toeZ = minZ - restPivot3.Z
		local heelZ = maxZ - restPivot3.Z
		v5.legs[k] = {
			side = side,
			hipA0 = object.byName[side .. "Hip"].a0.Position,
			ankleJoint = object.byName[side .. "Ankle"],
			restAnkle = restPivot3,
			limb = IK.limb(restPivot, restPivot2, restPivot3, 1),
			toeZ = toeZ,
			heelZ = heelZ,
			ballZ = heelZ + 0.96 * (toeZ - heelZ)
		}
	end

	for _, leg in v5.legs do
		leg.ankleH = leg.restAnkle.Y - minValue
	end

	v5.groundY = minValue
	v5.pelvisHeight = object.rest[object.pelvisName].Position.Y - minValue

	for k, side in v2 do
		local restPivot = object:restPivot(side .. "Shoulder")
		local restPivot2 = object:restPivot(side .. "Elbow")
		local restPivot3 = object:restPivot(side .. "Wrist")
		v5.arms[k] = {
			side = side,
			shoulderA0 = object.byName[side .. "Shoulder"].a0.Position,
			limb = IK.limb(restPivot, restPivot2, restPivot3, -1),
			hinge = (restPivot2 - restPivot).Unit:Cross(Vector3.new(0, 0, -1)).Unit
		}
	end

	v5.waist = object.byName.Waist
	v5.neck = object.byName.Neck
	v5.headHeight = (object.rest.Head.Position - object:restPivot("Neck")).Y
	return v5
end

function MannequinAnimation.new(model, options)
	local v5 = options or {}
	local root = v5.root or model:WaitForChild("Root")
	local skeleton = Skeleton.new(model, root)
	local object = setmetatable({}, MannequinAnimation)
	object.model = model
	object.root = root
	object.skeleton = skeleton
	object.tune = Tuning
	object.m = measure(skeleton)
	object.time = math.random() * 10
	object.lookTarget = nil
	object.enabled = true

	local v6 = Tuning
	object.velSpring = Spring.new(Vector3.new(0, 0, 0), v6.VelocitySmooth)
	object.accSpring = Spring.new(Vector3.new(0, 0, 0), v6.AccelSmooth)
	object.travelAccSpring = Spring.new(Vector2.zero, v6.TravelAccelSmooth)
	object.turnSpring = Spring.new(0, v6.TurnSmooth)
	object.lean = Vector2.zero
	object.leanVel = Vector2.zero
	object.lookSpring = Spring.new(Vector2.zero, v6.LookSmooth)
	object.activitySpring = Spring.new(0, v6.ActivitySmooth)
	object.strideSpring = Spring.new(0, 0.05)
	object.gaitSpeed = 0
	object.freqSpring = Spring.new(curve(Tuning.Cadence, 0), Tuning.GaitSmooth)
	object.betaSpring = Spring.new(curve(Tuning.Duty, 0), Tuning.GaitSmooth)

	object.backSpring = Spring.new(0, Tuning.Backpedal.Smooth)
	object.backW = 0
	object.dropSpring = Spring.new(0, 0.05)
	object.heightRaw = nil
	object.heightOffset = 0
	object.flight = nil
	object.lastVel = Vector3.new(0, 0, 0)
	object.lastYaw = nil
	object.chestLook = 0

	object.hipTurn = 0

	object.physPos = nil
	object.physYaw = 0
	object.physAt = 0

	object.movedAt = nil
	object.caughtAt = nil

	object.seenVel = Vector3.new(0, 0, 0)
	object.seenPos = nil
	object.seenAt = 0
	object.visPos = nil
	object.visYaw = 0
	object.visualOffset = Vector3.new(0, 0, 0)

	object.pendingPelvis = nil
	object.preRootCF = nil
	object.preSteps = 0
	object.stepEvery = 4
	object.phases = { true, true, true, true }
	object.preSpeed = 0
	object.preSpin = 0

	object.preAt = nil
	object.rideOff = nil

	object.stepped = false
	object.stepShare = 0
	object.stepSeenPos = nil
	object.stepMovedAt = 0
	object.framesStill = 0

	object.packetUntil = 0
	object.packetRun = 0
	object.heldSpeed2 = 0
	object.pace = 0
	object.holdAvg = 0.1
	object.holdCount = 0
	object.holdAt = -1e999

	object.glide = nil
	object.glidePath = nil
	object.glideCopy = nil

	object.cadenceVotes = { 0, 0, 0 }

	object.phase = 0
	object.beta = 0.6
	object.freq = 1
	object.gaitActive = false
	object.moving = false
	object.stillFor = 0
	object.moveW = 0
	object.wasAirborne = false
	object.physical = false

	object.remote = nil

	object.heldRoot = nil

	object.relayOn = false
	object.relayS = nil
	object.relayH = 0
	object.relayBias = Vector3.new(0, 0, 0)
	object.relayYawBias = 0
	object.relayLocked = 0
	object.relayE = nil
	object.relayEYaw = 0
	object.relayLag = 0
	object.relayEase = Vector3.new(0, 0, 0)
	object.relayYawEase = 0
	object.relayVel = Vector3.new(0, 0, 0)
	object.relaySpin = 0
	object.relayGain = 0
	object.relayCand = nil
	object.relayPrev = nil
	object.relayLeave = nil
	object.relayLeftAt = nil
	object.relayPose = nil
	object.relayCopy = nil
	object.relayLost = 0
	object.relayKeptAt = -1e999
	object.relayBehind = 0
	object.relayAheadFor = 0
	object.relayAheadAt = -1e999
	object.relayLooks = nil
	object.relayLookAt = nil
	object.lookGen = 0
	object.relaySpare = nil

	object.kickLean = 0

	object.lastPose = nil
	object.lastPoseAt = 0
	object.prevPose = nil
	object.prevPoseAt = 0
	object.blend = nil

	if v5.rayParams then
		object.rayParams = v5.rayParams
	else
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { model }
		raycastParams.IgnoreWater = true

		raycastParams.RespectCanCollide = true
		pcall(function()
			raycastParams.CollisionGroup = "MannequinFootQuery"
		end)
		object.rayParams = raycastParams
	end

	object.legs = {}

	for i = 1, 2 do
		object.legs[i] = {
			planted = true,
			skip = false,
			ground = Vector3.new(0, 0, 0),
			yaw = 0,
			normal = Vector3.new(0, 1, 0),
			pitch = 0,
			liftGround = Vector3.new(0, 0, 0),
			arcFrom = Vector3.new(0, 0, 0),
			bow = 0,
			liftYaw = 0,
			liftPitch = 0,
			landGround = Vector3.new(0, 0, 0),
			landYaw = 0,
			curGround = Vector3.new(0, 0, 0),
			curYaw = 0,
			stanceT = nil,
			swingS = nil,
			remaining = 0,
			liftBeta = 0.5,
			lastP = nil,
			heelUp = 0,
			cross = 0
		}
	end

	object.layers = Layers.new(object)

	DribbleLegs.init(object)

	KickLegs.init(object)

	PokeLegs.init(object)
	object:resetFeet(false)
	return object
end

function MannequinAnimation:groundAt(vector3: Vector3, p: number)
	local raycastResult = workspace:Raycast(
		Vector3.new(vector3.X, p + 3, vector3.Z),
		Vector3.new(0, -7, 0),
		self.rayParams
	)

	if raycastResult then
		return raycastResult.Position.Y, raycastResult.Normal
	end

	return p, Vector3.new(0, 1, 0)
end

function MannequinAnimation:resetFeet(flag: boolean)
	local cframe = self.root.CFrame
	local v5 = yawOf(cframe) -- inferred equivalent call
	local v6 = cframe.Position.Y - self.m.pelvisHeight

	for k, leg in self.legs do
		local leg2 = self.m.legs[k]
		local v7

		if flag then
			v7 = (self.skeleton.parts[leg2.side .. "Shin"].CFrame * leg2.ankleJoint.a0).Position - Vector3.new(0, 1, 0) * leg2.ankleH
			local part = self.skeleton.parts[leg2.side .. "Foot"]
			leg.yaw = yawOf(part.CFrame * self.skeleton.restRotInv[part.Name]) -- inferred equivalent call
		else
			v7 = cframe * Vector3.new(leg2.restAnkle.X, 0, 0)
			leg.yaw = v5 - v3[k] * Tuning.ToeOut
		end

		local groundAt, normal = self:groundAt(v7, v6)
		leg.ground = Vector3.new(v7.X, groundAt, v7.Z)
		leg.normal = normal
		leg.planted = true
		leg.skip = false
		leg.pitch = 0
		leg.curGround = leg.ground
		leg.curYaw = leg.yaw
		leg.stanceT = nil
		leg.swingS = nil
		leg.lastP = nil
		leg.heelUp = 0
		leg.swingTurn = nil
		leg.aim = nil
		leg.cross = 0

		leg.soleW = 0
		leg.soleTop = nil
		leg.bend = nil
		leg.bendS = 0
		leg.touchW = 0
		leg.bendNow = Vector3.new(0, 0, 0)
		leg.bendAt = nil
	end

	self.gaitActive = false
	self.flight = nil
	self.hipTurn = 0
end

function MannequinAnimation:_standSpot(p: number, data)
	local v5 = curve(Tuning.StepWidth, 0)
	local v6 = p == 1 and -0.14 or 0.1
	local v7 = data.pos + data.yawRot * Vector3.new(v3[p] * v5, 0, v6)
	return (Vector3.new(v7.X, data.groundY, v7.Z))
end

function MannequinAnimation:_footError(p: number, p2)
	local leg = self.legs[p]
	local standSpot = self:_standSpot(p, p2)
	return
		Vector3.new(leg.ground.X - standSpot.X, 0, leg.ground.Z - standSpot.Z).Magnitude,
		(math.abs(wrapAngle(leg.yaw - (p2.yaw - v3[p] * Tuning.ToeOut)))) -- inferred equivalent call
end

function MannequinAnimation:_settled(p): boolean
	for k, leg in self.legs do
		if not leg.planted then
			return false
		end

		local footError, v5 = self:_footError(k, p)

		if Tuning.SettleDistance < footError or Tuning.SettleAngle < v5 then
			return false
		end
	end

	return true
end

function MannequinAnimation:footPose(p: number, vector3: Vector3, p2: number, vector3_2: Vector3, p3: number)
	local leg = self.m.legs[p]
	local v5 = CFrame.fromRotationBetweenVectors(Vector3.new(0, 1, 0), vector3_2) * CFrame.Angles(0, p2, 0)
	local v6 = if p3 >= 0 then leg.heelZ else leg.ballZ
	local vector3_3 = Vector3.new(0, 0, v6)
	local v7 = v5 * CFrame.Angles(p3, 0, 0)
	return v7, vector3 + v5 * vector3_3 + v7 * (Vector3.new(0, leg.ankleH, 0) - vector3_3)
end

function MannequinAnimation:_stillFor()
	if localPlayer and self.model ~= localPlayer.Character then
		return self.time - (self.movedAt or self.time)
	end

	return 0
end

function MannequinAnimation:_root()
	local heldRoot = self.heldRoot

	if heldRoot then
		return heldRoot.cf, heldRoot.v, heldRoot.w
	end

	local root = self.root
	return root.CFrame, root.AssemblyLinearVelocity, root.AssemblyAngularVelocity
end

function MannequinAnimation:_rootMotion()
	if self.relayOn then
		return self.relayVel, self.relaySpin
	end

	local _, v5, v6 = self:_root()
	local glide = self.glide

	if glide then
		return Vector3.new(glide.vel.X, v5.Y, glide.vel.Z), glide.spin
	end

	local seenOver = self:_seenOver(v5)
	local y = v6.Y
	local remote = Tuning.Remote
	local v7 = self:_stillFor() - remote.Stall

	if v7 > 0 then
		local v8 = math.exp(-v7 / remote.StallFade)
		return seenOver * v8, y * v8
	end

	return seenOver, y
end

function MannequinAnimation:_seenOver(vector3: Vector3)
	local remote = Tuning.Remote

	if self.seenPos and self.time - self.seenAt < remote.SeenFor then
		local seenVel = self.seenVel
		local v5 = seenVel.X * seenVel.X + seenVel.Z * seenVel.Z

		if remote.SeenMin * remote.SeenMin < v5 and vector3.X * vector3.X + vector3.Z * vector3.Z < 0.25 * v5 then
			return (Vector3.new(seenVel.X, vector3.Y, seenVel.Z))
		end
	end

	return vector3
end

function MannequinAnimation:_seeMove(seenPos: Vector3, seenAt: number)
	if not localPlayer or self.model == localPlayer.Character then
		return
	end

	local remote = Tuning.Remote
	local seenPos2 = self.seenPos
	local v5 = seenAt - self.seenAt
	self.seenPos = seenPos
	self.seenAt = seenAt

	if not seenPos2 or v5 <= 0 or remote.SeenFor < v5 then
		self.seenVel = Vector3.new(0, 0, 0)
		return
	end

	local v6 = Vector3.new(seenPos.X - seenPos2.X, 0, seenPos.Z - seenPos2.Z) / v5

	if v6.Magnitude > remote.SeenMax then
		self.seenVel = Vector3.new(0, 0, 0)
	else
		self.seenVel += (v6 - self.seenVel) * (1 - math.exp(-v5 / remote.SeenSmooth))
	end
end

function MannequinAnimation:_visualRoot(p: number)
	local v5 = Tuning
	local root, v6 = self:_root()
	local position = root.Position
	local physYaw = yawOf(root) -- inferred equivalent call
	local time = self.time

	if position ~= self.physPos or physYaw ~= self.physYaw then
		if
			self.physPos == nil
			or (position - self.physPos).Magnitude > 0.001
			or math.abs(wrapAngle(physYaw - self.physYaw)) > 0.0001 -- inferred equivalent call
		then
			if self:_stillFor() > v5.Remote.Stall and v6.X * v6.X + v6.Z * v6.Z > 1 then
				self.caughtAt = time
			end

			self.movedAt = time
			self:_seeMove(position, time)
		end

		local physAt = self.physAt
		local physAt2

		if self:_packets(os.clock()) or not (self.physPos and time - physAt < 0.1) then
			physAt2 = time
		else
			local v7 = physAt + math.max(math.floor((time - physAt) / v5.PhysicsStep), 1) * v5.PhysicsStep
			physAt2 = math.clamp(v7 + (time - v7) * 0.05, time - 2 * v5.PhysicsStep, time)
		end

		self.physPos = position
		self.physYaw = physYaw
		self.physAt = physAt2
	end

	local v7 = (self.relayOn or MannequinAnimation.relay and self.relayS) and self:_relayRoot(p, position)

	if v7 then
		return v7
	end

	local glide, v8 = self:_glide(position, physYaw, p)

	if glide then
		local visYaw = wrapAngle(v8) -- inferred equivalent call
		self.visPos = glide
		self.visYaw = visYaw

		self.visualOffset = glide - position
		return CFrame.new(glide) * CFrame.Angles(0, self.visYaw, 0)
	else
		local v9 = math.min(time - self.physAt, 2 * v5.PhysicsStep)
		local rootMotion, v10 = self:_rootMotion()
		local visPos2 = position + rootMotion * v9
		local stillFor = self:_stillFor()

		if v9 < stillFor then
			local remote = v5.Remote

			if self:_packets(os.clock()) then
				v6 = self:_seenOver(v6)
			end

			local v11 = math.min(stillFor, remote.Stall) + remote.StallFade * (1 - math.exp(-math.max(stillFor - remote.Stall, 0) / remote.StallFade))
			visPos2 = position + v6 * v9 + Vector3.new(v6.X, 0, v6.Z) * (v11 - v9)
		end

		local relayLeave = self.relayLeave

		if relayLeave then
			local visPos = self.visPos

			if relayLeave.off == nil and visPos then
				local v11 = visPos - visPos2
				relayLeave.off = not (v11.Magnitude <= v5.Relay.LeaveMax) and Vector3.new(0, 0, 0) or v11
			end

			local v11 = math.exp(-(time - relayLeave.at) / v5.Relay.LeaveFor)

			if visPos == nil or v11 < 0.01 then
				self.relayLeave = nil
			else
				visPos2 += relayLeave.off * v11
			end
		end

		local v11 = physYaw + v10 * v9
		local visPos = self.visPos
		local visYaw = self.visYaw

		local v12 = v5.RenderSmooth
		local v13 = v5.RenderSnap

		if self:_packets(os.clock()) then
			v12 = v5.Remote.PacketSmooth
		end

		if visPos and self.caughtAt and time - self.caughtAt < v5.Remote.CatchUpFor then
			local vector3 = Vector3.new(rootMotion.X, 0, rootMotion.Z)

			if vector3.Magnitude > 1 and (visPos2 - visPos):Dot(vector3) < 0 then
				v12 = v5.Remote.CatchUp
				v13 = v5.Remote.CatchUpSnap
			end
		end

		if visPos == nil or v13 < (visPos2 - visPos).Magnitude then
			if visPos then
				self:resetFeet(false)
			end
		else
			local v14 = visPos + rootMotion * p
			local v15 = visYaw + v10 * p
			visPos2 = v14 + (visPos2 - v14) * (1 - math.exp(-p / v12))
			v11 = v15 + wrapAngle(v11 - v15) * (1 - math.exp(-p / v5.RenderSmooth)) -- inferred equivalent call
		end

		local visYaw2 = wrapAngle(v11) -- inferred equivalent call
		self.visPos = visPos2
		self.visYaw = visYaw2
		local v14

		if self.relayCopy then
			v14 = visPos2
		else
			v14 = visPos or visPos2
		end

		self.visualOffset = v14 - position
		return CFrame.new(visPos2) * CFrame.Angles(0, visYaw2, 0)
	end
end

local v5 = { 1, 2, 4 }

function MannequinAnimation:_expectedSteps(p: number)
	local stepEvery = self.stepEvery
	local total = 0
	local count = 0

	for i = 0, stepEvery - 1 do
		if not self.phases[i + 1] then
			continue
		end

		total += (i + p) // stepEvery
		count += 1
	end

	if count > 0 then
		return total / count
	end

	return p / stepEvery
end

function MannequinAnimation:_resetPhases()
	local stepEvery = self.stepEvery

	self.phases[1] = stepEvery > 0
	self.phases[2] = stepEvery > 1
	self.phases[3] = stepEvery > 2
	self.phases[4] = stepEvery > 3
end

function MannequinAnimation:_seeSteps(p: number, p2: number)
	local root = self.root
	local position = root.Position
	local stepSeenPos = self.stepSeenPos
	self.stepSeenPos = position
	self.framesStill += 1
	local remote = Tuning.Remote

	if stepSeenPos and p2 > 0 then
		local magnitude = Vector3.new(position.X - stepSeenPos.X, 0, position.Z - stepSeenPos.Z).Magnitude

		if magnitude < remote.SeenMax * remote.PacketHold then
			self.pace += (magnitude / p2 - self.pace) * (1 - math.exp(-p2 / remote.GlidePace))
		end
	end

	if stepSeenPos and not ((position - stepSeenPos).Magnitude <= 0.001) then
		local v6 = p - self.stepMovedAt
		local v7 = self.framesStill > 1
		local v8

		if v7 then
			if remote.StepHold + p2 < v6 and v6 <= remote.PacketHold then
				v8 = math.max(self.heldSpeed2, self.pace * self.pace) > remote.SeenMin * remote.SeenMin
			else
				v8 = false
			end
		else
			v8 = v7
		end

		if v8 then
			self.packetUntil = p + remote.PacketFor
			self.packetRun = 0
			self.holdAvg += (v6 - self.holdAvg) * 0.3
			self.holdCount = not (p - self.holdAt < remote.GlideWithin) and 1 or self.holdCount + 1
			self.holdAt = p
		else
			self.packetRun += v6
		end

		if v6 <= remote.Held then
			self.stepShare += ((v7 and not v8 and 1 or 0) - self.stepShare) * remote.StepAdapt
			local stepShare = self.stepShare
			local v9

			if self.stepped then
				v9 = remote.StepOff
			else
				v9 = remote.StepOn
			end

			self.stepped = v9 < stepShare
		end

		self.stepMovedAt = p
		self.framesStill = 0
	else
		local assemblyLinearVelocity = root.AssemblyLinearVelocity
		self.heldSpeed2 = assemblyLinearVelocity.X * assemblyLinearVelocity.X + assemblyLinearVelocity.Z * assemblyLinearVelocity.Z
	end
end

function MannequinAnimation:_packets(p: number)
	return self.glide ~= nil or self:_movedInPackets(p)
end

function MannequinAnimation:_movedInPackets(p: number): boolean
	return p < self.packetUntil and self.packetRun < Tuning.Remote.PacketRunFor
end

function MannequinAnimation:_mayGlide(): boolean
	if not isClient or not localPlayer or self.model == localPlayer.Character then
		return false
	end

	if self.physical or self.remote or self.body or self.heldRoot or self.glideCopy or self.relayCopy then
		return false
	end

	local Players = game:GetService("Players")
	local playerFromCharacter = Players:GetPlayerFromCharacter(self.model)

	if playerFromCharacter and playerFromCharacter:GetAttribute("InTutorial") == true then
		return false
	end

	local chest = self.skeleton.parts.Chest
	return chest == nil or chest.LocalTransparencyModifier < 1
end

local function tracePath(list, drawn: Vector3, yaw: number)
	local remote = Tuning.Remote
	local v6 = list and list[#list]

	if not v6 then
		return {
			{ p = drawn, yaw = yaw, s = 0 }
		}, v6 ~= nil
	end

	local magnitude = Vector3.new(drawn.X - v6.p.X, 0, drawn.Z - v6.p.Z).Magnitude

	if magnitude <= remote.SeenMax * remote.PacketHold and #list <= 4000 then
		if magnitude > 0.001 or math.abs(drawn.Y - v6.p.Y) > 0.001 or math.abs(wrapAngle(yaw - v6.yaw)) > 0.0001 then -- inferred equivalent call
			table.insert(list, {
				p = drawn,
				yaw = yaw,
				s = v6.s + magnitude
			})
		end

		return list, false
	end

	return {
		{ p = drawn, yaw = yaw, s = 0 }
	}, v6 ~= nil
end

local function pathAt(p, count: number, p2: number)
	while p[count + 1] and p[count + 1].s <= p2 do
		count += 1
	end

	local v6 = p[count]
	local v7 = p[count + 1]

	if not v7 then
		return v6.p, v6.yaw, Vector3.new(0, 0, 0), count
	end

	local v8 = (p2 - v6.s) / (v7.s - v6.s)
	local unit = Vector3.new(v7.p.X - v6.p.X, 0, v7.p.Z - v6.p.Z).Unit
	return v6.p:Lerp(v7.p, v8), v6.yaw + wrapAngle(v7.yaw - v6.yaw) * v8, unit, count -- inferred equivalent call
end

function MannequinAnimation:_glideLag()
	local remote = Tuning.Remote
	return self.pace * math.clamp(remote.GlideLag * self.holdAvg, remote.GlideLagRange[1], remote.GlideLagRange[2])
end

function MannequinAnimation:_glide(drawn: Vector3, yaw: number, p: number)
	local remote = Tuning.Remote
	local glide = self.glide
	local movedInPackets = self:_movedInPackets(os.clock())

	if glide then
		local Players = game:GetService("Players")
		local playerFromCharacter = Players:GetPlayerFromCharacter(self.model)

		if
			self.physical
			or self.remote
			or self.heldRoot
			or playerFromCharacter and playerFromCharacter:GetAttribute("InTutorial") == true
		then
			self:_endGlide()
			return nil, yaw
		end

		local trail, v6 = tracePath(glide.trail, drawn, yaw)

		if v6 then
			glide.trail = trail
			glide.i = 1
			glide.s = 0
			glide.off = Vector3.new(0, 0, 0)
			glide.turnOff = 0
			glide.drawn = drawn
			self:resetFeet(false)
		end
	else
		if not movedInPackets then
			self.glidePath = nil
			return nil, yaw
		end

		local v6 = tracePath(self.glidePath, drawn, yaw)
		self.glidePath = v6

		if self.holdCount < remote.GlideHolds or not self:_mayGlide() then
			return nil, yaw
		end

		self.glidePath = nil
		local v7 = math.max(v6[#v6].s - self:_glideLag(), 0)
		local v8, v9, dir, v10 = pathAt(v6, 1, v7)

		local visPos = self.visPos or drawn
		glide = {
			trail = v6,
			i = v10,
			s = v7,
			u = self.pace,
			dir = dir,
			vel = Vector3.new(0, 0, 0),
			spin = 0
		}
		local off = visPos - v8
		local turnOff = wrapAngle(self.visYaw - v9) -- inferred equivalent call
		glide.off = off
		glide.turnOff = turnOff
		glide.drawn = visPos
		glide.face = nil
		glide.evenAt = nil
		self.glide = glide
	end

	local trail = glide.trail
	local v6 = trail[#trail]

	local v7 = 0
	local v8 = remote.GlideCatchUp

	if movedInPackets then
		v7 = self:_glideLag()
		v8 = remote.GlideCatch
		glide.evenAt = nil
	else
		glide.evenAt = glide.evenAt or os.clock()
	end

	local v9 = math.max(self.pace + (v6.s - glide.s - v7) / v8, 0)
	glide.u += (v9 - glide.u) * (1 - math.exp(-p / remote.GlideEase))
	local v10 = math.max(glide.u, 0)
	glide.s = math.min(glide.s + v10 * p, v6.s)
	local v11, v12, dir, v13 = pathAt(trail, glide.i, glide.s)

	if v13 > 200 then
		local v14 = #trail - v13 + 1
		table.move(trail, v13, #trail, 1)

		for i = #trail, v14 + 1, -1 do
			trail[i] = nil
		end

		v13 = 1
	end

	glide.i = v13

	if dir.Magnitude > 0.5 then
		glide.dir = dir
	end

	glide.vel = glide.dir * v10
	local v14 = math.exp(-p / remote.GlideOnto)
	glide.off *= v14
	glide.turnOff *= v14
	local drawn2 = v11 + glide.off
	local face = v12 + glide.turnOff

	local dot = (drawn2 - glide.drawn):Dot(glide.dir)

	if dot < 0 then
		drawn2 -= glide.dir * dot
		glide.off -= glide.dir * dot
	end

	glide.drawn = drawn2

	if p > 0 then
		local v15 = not glide.face and 0 or wrapAngle(face - glide.face) / p -- inferred equivalent call
		glide.spin += (v15 - glide.spin) * (1 - math.exp(-p / remote.PacketSmooth))
	end

	glide.face = face
	local v15

	if v6.s - glide.s < 0.05 then
		v15 = glide.off.Magnitude < 0.05
	else
		v15 = false
	end

	if not movedInPackets and (v15 or os.clock() - glide.evenAt > remote.GlideEnd) then
		self.glide = nil
	end

	return drawn2, face
end

function MannequinAnimation:_drawGlide(p)
	local glideCopy = self.glideCopy

	if self.glide and not glideCopy and Tuning.Remote.GlideCopy then
		glideCopy = RemoteBody.new(self, os.clock(), self:_takeSpare())
		self.glideCopy = glideCopy
	end

	if not glideCopy then
		return
	end

	if self.glide then
		glideCopy:carry(p)
		return
	end

	glideCopy.keep = self:_keepsSpare(glideCopy)

	if glideCopy:handOver(p, os.clock()) then
		self.glideCopy = nil

		if glideCopy.spared then
			self:_putSpare(glideCopy.spared)
		end
	end
end

function MannequinAnimation:_endGlide()
	self.glide = nil
	local glideCopy = self.glideCopy

	if glideCopy then
		self.glideCopy = nil
		glideCopy:destroy()
	end

	local relayCopy = self.relayCopy

	if relayCopy then
		self.relayCopy = nil
		relayCopy:destroy()
	end
end

function MannequinAnimation:_takeGlide()
	self.glide = nil
	local glideCopy = self.glideCopy or self.relayCopy
	local relayCopy

	if self.glideCopy then
		relayCopy = self.relayCopy
	end

	self.glideCopy = nil
	self.relayCopy = nil

	if relayCopy then
		relayCopy:destroy()
	end

	if not glideCopy then
		return self:_takeSpare()
	end

	local v6 = glideCopy:release()
	glideCopy:destroy()
	return v6
end

function MannequinAnimation:_takeSpare()
	local relaySpare = self.relaySpare

	if not relaySpare then
		return nil
	end

	self.relaySpare = nil

	if self.relayLooks ~= nil and relaySpare.looks ~= nil and relaySpare.looks == self.lookGen then
		return relaySpare
	end

	relaySpare.folder:Destroy()
	return nil
end

function MannequinAnimation:_putSpare(relaySpare)
	local relaySpare2 = self.relaySpare
	self.relaySpare = relaySpare

	if relaySpare2 and relaySpare2 ~= relaySpare then
		relaySpare2.folder:Destroy()
	end
end

function MannequinAnimation:_keepsSpare(p): boolean
	local relay = MannequinAnimation.relay
	return Tuning.Relay.Spare == true
		and relay ~= nil
		and relay.drive == true
		and self.relayLooks ~= nil
		and p.looks ~= nil
		and p.looks == self.lookGen
end

local v6 = -1e999
local function relayCopyFree(now: number): boolean -- 2 equivalent calls inferred from this helper
	if now - v6 < Tuning.Relay.CopyGap then
		return false
	end

	v6 = now
	return true
end

function MannequinAnimation:_drawRelay(p)
	local relay = Tuning.Relay
	local now = os.clock()
	local v7 = self.relayCopy

	if self.relayOn then
		self.relayKeptAt = now

		if not v7 and relay.Copy then
			v7 = self:_newRelayCopy(now)
		end
	elseif v7 and self:_relayStill() then
		self.relayKeptAt = now
	end

	if not v7 then
		return
	end

	local relay2 = MannequinAnimation.relay
	local v8

	if relay2 == nil then
		v8 = false
	else
		v8 = relay2.drive

		if v8 then
			if now - self.relayKeptAt < relay.KeepFor then
				v8 = self:_relayShown(false)
			else
				v8 = false
			end
		end
	end

	if self.relayOn or v8 then
		if self.relayLookAt and now - self.relayLookAt > relay.LookQuiet and relayCopyFree(now) then -- inferred equivalent call
			v7:destroy()
			v7 = self:_newRelayCopy(now)
		end

		v7:carry(p)
	else
		if self:_packets(now) then
			v7:carry(p)
			return
		end

		v7.keep = self:_keepsSpare(v7)

		if v7:handOver(p, now) then
			self.relayCopy = nil
			self.relayLookAt = nil

			if v7.spared then
				self:_putSpare(v7.spared)
			end
		end
	end
end

function MannequinAnimation:_relayStill(): boolean
	return self:_stillFor() > Tuning.Relay.StillFor
end

function MannequinAnimation:_newRelayCopy(p: number)
	self:_watchLooks()
	local lastTime = os.clock()

	local v7 = self:_takeSpare()
	local relayCopy = RemoteBody.new(self, p, v7)
	self.relayCopy = relayCopy
	self.relayLookAt = nil
	local relay = MannequinAnimation.relay

	if relay and relay.copied and not v7 then
		relay.copied(os.clock() - lastTime)
	end

	return relayCopy
end

local v7 = {
	"Color",
	"Transparency",
	"Material",
	"MaterialVariant",
	"Size",
	"TextureContent",
	"TextureID",
	"MeshId"
}
local v8 = { SurfaceAppearance = true, Decal = true, Texture = true, SpecialMesh = true }
function MannequinAnimation:_watchLooks()
	if self.relayLooks then
		return
	end

	local connections = {}
	self.relayLooks = connections
	local function changed() -- 3 equivalent calls inferred from this helper
		self.lookGen += 1

		if self.relayCopy then
			self.relayLookAt = os.clock()
		end
	end
	local function watch(part)
		for _, v9 in v7 do
			local success, propertyChangedSignal = pcall(part.GetPropertyChangedSignal, part, v9)

			if success then
				table.insert(connections, propertyChangedSignal:Connect(changed))
			end
		end
	end

	for _, part in self.model:GetDescendants() do
		if part:IsA("BasePart") then
			watch(part)
		end
	end

	table.insert(connections, self.model.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			watch(part)
			changed() -- inferred equivalent call
		elseif v8[part.ClassName] then
			changed() -- inferred equivalent call
		end
	end))
	table.insert(connections, self.model.DescendantRemoving:Connect(function(part)
		if part:IsA("BasePart") or v8[part.ClassName] then
			changed() -- inferred equivalent call
		end
	end))
end

function MannequinAnimation:relayCarry()
	local relayCopy = self.relayCopy
	local relayPose = self.relayPose

	if not (relayCopy and relayPose and self.relayOn) then
		return
	end

	local relayAt = self:_relayAt()
	local pose = relayCopy:pose()

	if relayAt and pose then
		local clone = table.clone(pose)
		clone.pelvis = relayAt * relayPose.at:Inverse() * relayPose.pelvis
		relayCopy:carry(clone)
		self.visualOffset = relayAt.Position - self.root.Position
	end
end

function MannequinAnimation:_relayShown(flag: boolean): boolean
	if not Tuning.Relay.Copy then
		return true
	end

	local Players = game:GetService("Players")
	local playerFromCharacter = Players:GetPlayerFromCharacter(self.model)

	if playerFromCharacter and playerFromCharacter:GetAttribute("InTutorial") == true then
		return false
	end

	if flag and not self.relayCopy then
		local chest = self.skeleton.parts.Chest
		return chest == nil or chest.LocalTransparencyModifier < 1
	end

	return true
end

function MannequinAnimation:_relayRoot(p: number, vector3: Vector3)
	local relay = MannequinAnimation.relay
	local relay2 = Tuning.Relay
	local v9

	if relay and relay.drive then
		v9 = relay.track(self.model)
	end

	local relayS = self.relayS
	local family = self.kick and self.kick.family
	local v10

	if type(family) == "table" and family.header ~= nil then
		v10 = family.header ~= false
	else
		v10 = false
	end

	local v11 = self.relayOn and self.relayCopy ~= nil
	local v12

	if v9 == nil then
		v12 = false
	elseif relayS == nil then
		if v11 then
			if self.relayLost < relay2.LostFor then
				if self.relayOn or self.relayLocked >= relay2.LockFor then
					v12 = not self.physical

					if v12 then
						if self.remote == nil and self.heldRoot == nil then
							v12 = not (self.body and self.body.active)

							if v12 then
								if v11 then
									v12 = v11
								elseif self.glide == nil and self.glideCopy == nil then
									v12 = not self:_movedInPackets(os.clock())
								else
									v12 = false
								end
							end
						else
							v12 = false
						end
					end
				else
					v12 = false
				end
			else
				v12 = false
			end
		else
			v12 = v11
		end
	elseif self.relayOn or self.relayLocked >= relay2.LockFor then
		v12 = not self.physical

		if v12 then
			if self.remote == nil and self.heldRoot == nil then
				v12 = not (self.body and self.body.active)

				if v12 then
					if v11 then
						v12 = v11
					elseif self.glide == nil and self.glideCopy == nil then
						v12 = not self:_movedInPackets(os.clock())
					else
						v12 = false
					end
				end
			else
				v12 = false
			end
		end
	else
		v12 = false
	end

	local v13 = (relayS or 0) + self.relayH

	if v12 and v10 and relayS == nil and not v11 then
		v12 = false
	end

	if v12 and not self.relayOn then
		v12 = not v10

		if v12 then
			if v9.playT - v13 < relay2.WarpMax then
				v12 = not v9:cuts(v13, v9.playT) and self:_relayShown(true)

				if v12 then
					if v9.playT - v13 >= relay2.GainMin and os.clock() - self.relayAheadAt > relay2.AheadHold then
						v12 = not relay2.Copy

						if not v12 then
							if self.relayCopy == nil then
								v12 = relayCopyFree(os.clock()) -- inferred equivalent call
							else
								v12 = true
							end
						end
					else
						v12 = false
					end
				end
			else
				v12 = false
			end
		end
	elseif v12 and self.relayCopy then
		v12 = self:_relayShown(false)
	end

	if v12 and self.relayOn and not v10 then
		if self.relayAheadFor > 0 or relayS ~= nil and v9.playT < v13 then
			self.relayBehind += p
		elseif relayS ~= nil then
			self.relayBehind = 0
		end

		if self.relayBehind < relay2.BehindFor then
			v12 = self.relayAheadFor < relay2.AheadFor
		else
			v12 = false
		end
	end

	local relayLag = self.relayLag

	if v12 then
		if self.relayOn then
			local v14

			if v10 then
				if relayS then
					v14 = math.max(v9.playT - v13, 0)
				else
					v14 = relayLag
				end
			else
				v14 = 0
			end

			relayLag += math.clamp(v14 - relayLag, -relay2.Warp * p, relay2.Warp * p)

			if v10 and not v11 and math.abs(v14 - relayLag) < relay2.WarpDone then
				v12 = false
			end
		else
			relayLag = math.max(v9.playT - v13, 0)
		end
	end

	local v14, v15, v16, v17

	if v12 then
		local v18
		v14, v15, v16, v17, v18 = v9:sample(v9.playT - relayLag)
		v12 = bit32.band(v18, relay.CUT) == 0
	end

	if not v12 then
		self:_relayOff(true)
		return nil
	end

	local v18 = 1

	if self.relayOn then
		v18 = math.clamp(1 - (relayLag - self.relayLag) / p, 0.5, 1.5)
	else
		self.relayOn = true
		self.relayLeave = nil

		local visPos = self.visPos
		self.relayEase = not (visPos and (visPos - v14).Magnitude < relay2.EaseMax) and Vector3.new(0, 0, 0)
			or visPos - v14
		self.relayYawEase = not visPos and 0 or wrapAngle(self.visYaw - v15) -- inferred equivalent call
		relay.switched(true)
	end

	self.relayLag = relayLag
	local v19 = math.exp(-p / relay2.EaseOn)
	self.relayEase *= v19
	self.relayYawEase *= v19
	local visPos2 = v14 + self.relayEase
	local visYaw = wrapAngle(v15 + self.relayYawEase) -- inferred equivalent call
	local visPos = self.visPos
	self.visPos = visPos2
	self.visYaw = visYaw
	local v20

	if relay2.Copy then
		v20 = visPos2
	else
		v20 = visPos or visPos2
	end

	self.visualOffset = v20 - vector3

	local relayVel = v16 * v18
	local relaySpin = v17 * v18
	self.relayVel = relayVel
	self.relaySpin = relaySpin
	return CFrame.new(visPos2) * CFrame.Angles(0, visYaw, 0)
end

function MannequinAnimation:_relayAt()
	local relay = MannequinAnimation.relay
	local v9

	if relay and relay.drive then
		v9 = relay.track(self.model)
	end

	if not (v9 and v9.playT) then
		return nil
	end

	local sample, v10, _, _, v11 = v9:sample(v9.playT - self.relayLag)

	if bit32.band(v11, relay.CUT) == 0 then
		return CFrame.new(sample + self.relayEase) * CFrame.Angles(0, wrapAngle(v10 + self.relayYawEase), 0) -- inferred equivalent call
	end

	return nil
end

function MannequinAnimation:_relayOff(flag: boolean)
	if not self.relayOn then
		return
	end

	self.relayOn = false
	self.relayLag = 0
	self.relayLost = 0
	self.relayBehind = 0
	self.relayLeave = flag and { off = nil, at = self.time } or nil
	self.relayLeftAt = os.clock()
	local relay = MannequinAnimation.relay

	if relay then
		relay.switched(false)
	end
end

function MannequinAnimation:_relayTrack(relayAheadAt: number, p: number, relayH: number)
	local relay = MannequinAnimation.relay
	local relay2 = Tuning.Relay
	local track = relay.track(self.model)
	local v9 = not self.physical and self.enabled

	if v9 then
		if self.remote == nil and self.heldRoot == nil then
			local active = self.body and self.body.active
			v9 = not active
		else
			v9 = false
		end
	end

	if track and v9 then
		local cframe = self.root.CFrame
		local position = cframe.Position
		local relayPrev = self.relayPrev

		if relayPrev and self.glide == nil and self.glideCopy == nil then
			local v10

			if relayPrev.cand and relayPrev.candTarget then
				v10 = relayPrev.cand + (relay2.Copy and Vector3.new(0, 0, 0) or position - relayPrev.candTarget)
			end

			local v11

			if relayPrev.copied then
				v11 = relayPrev.pose
			else
				v11 = relayPrev.pose + (position - relayPrev.target)
			end

			relay.note(self.model, v11, v10, p, self.relayOn, relayPrev.gain)
		end

		local span, v10 = track:span()

		local sample, _, v11 = track:sample(v10)
		local vector3 = Vector3.new(v11.X, 0, v11.Z)
		local assemblyLinearVelocity = self.root.AssemblyLinearVelocity
		self.relayAheadFor = not (vector3.Magnitude > relay2.TrackSpeed and (position - sample):Dot(vector3.Unit) > relay2.AheadBy and assemblyLinearVelocity.X * vector3.X + assemblyLinearVelocity.Z * vector3.Z > 0)
			and 0
			or self.relayAheadFor + p

		if self.relayAheadFor >= relay2.AheadFor then
			self.relayAheadAt = relayAheadAt
		end

		local v12 = self.relayS

		if v12 then
			v12 += self.relayH

			if v12 < span or v10 + relay2.Ahead < v12 then
				v12 = nil
			end
		end

		if v12 then
			local v13 = position - track:sample(v12) - self.relayBias

			if v13.Magnitude > relay2.Seek then
				v12 = nil
			elseif v13.Magnitude > relay2.Snap then
				v12 = track:nearest(position - self.relayBias, relay2.SeekNear, v12) or v12
			else
				local _, _, v14 = track:sample(v12)
				local v15 = v14.X * v14.X + v14.Z * v14.Z

				if relay2.TrackSpeed * relay2.TrackSpeed < v15 then
					v12 += math.clamp((v13.X * v14.X + v13.Z * v14.Z) / v15, -relay2.StepMax, relay2.StepMax) * (1 - math.exp(-p / relay2.TrackSmooth))

					track.lag = math.clamp(
						track.lag + (relay.now() - v12 - track.lag) * relay2.LagEase,
						relay2.LagMin,
						relay2.LagMax
					)
				end
			end
		end

		local v13

		if v12 then
			v13 = false
		else
			v12 = track:nearest(position, relay2.SeekNear, relay.now() - track.lag)

			if v12 then
				v13 = true
			else
				if self.relayOn and self.relayCopy then
					self.relayLost += p
				else
					self:_relayOff(true)
				end

				self.relayS = nil
				self.relayE = nil
				self.relayCand = nil
				self.relayLocked = 0
				return
			end
		end

		self.relayLost = 0
		local relayS = math.min(v12, v10 + relay2.Ahead)
		local sample2, v14 = track:sample(relayS)
		local relayBias = position - sample2
		local magnitude = (relayBias - self.relayBias).Magnitude

		if v13 or relay2.Snap < magnitude then
			self.relayBias = relayBias
		else
			self.relayBias += (relayBias - self.relayBias) * (1 - math.exp(-p / relay2.BiasSmooth))
		end

		local relayYawBias = wrapAngle(yawOf(cframe) - v14) -- inferred equivalent call

		if v13 or math.abs(wrapAngle(relayYawBias - self.relayYawBias)) > relay2.YawSnap then -- inferred equivalent call
			self.relayYawBias = relayYawBias
		else
			self.relayYawBias += wrapAngle(relayYawBias - self.relayYawBias) * (1 - math.exp(-p / relay2.BiasSmooth)) -- inferred equivalent call
		end

		self.relayLocked = (v13 or not (magnitude < relay2.LockNear)) and 0 or self.relayLocked + p

		local v15 = math.floor(relayH / (1 / 240) + 0.5)
		local v16 = self:_stillFor() > Tuning.Remote.Held
		local v17

		if v16 then
			v17 = 0
		elseif self:_packets(relayAheadAt) or not self.stepped then
			v17 = relayH
		else
			v17 = self:_expectedSteps(v15) * self.stepEvery * (1 / 240)
		end

		local _, _, v18 = track:sample(relayS)

		if not (v16 and v18.X * v18.X + v18.Z * v18.Z < relay2.TrackSpeed * relay2.TrackSpeed) then
			relayH = v17
		end

		self.relayS = relayS
		self.relayH = relayH
		local sample3, v19 = track:sample(relayS + v17)
		self.relayE = sample3 + self.relayBias
		self.relayEYaw = v19 + self.relayYawBias
		local relayCand

		if not self.relayOn then
			relayCand = track:sample(track.playT)
		end

		self.relayCand = relayCand
		local relayGain

		if self.relayAheadFor > 0 or relayAheadAt - self.relayAheadAt < relay2.AheadHold then
			relayGain = math.min(track.playT - (relayS + relayH), track.playT - v10)
		else
			relayGain = track.playT - (relayS + relayH)
		end

		self.relayGain = relayGain
	else
		self:_relayOff(v9)
		self.relayS = nil
		self.relayE = nil
		self.relayCand = nil
		self.relayPrev = nil
		self.relayLocked = 0
	end
end

function MannequinAnimation:preSimulate(p: number)
	local body = self.body

	if body and body.reseatPending then
		body:reseat()
	end

	if body and body.seatPending then
		body:seatRoot()
	end

	local now = os.clock()
	local v9 = math.min(now - (self.preAt or now), Tuning.MaxFrame)
	self.preAt = now
	local v10

	if localPlayer == nil then
		v10 = false
	else
		v10 = self.model ~= localPlayer.Character
	end

	if v10 then
		self:_seeSteps(now, v9)

		if MannequinAnimation.relay then
			self:_relayTrack(now, v9, p)
		elseif self.relayOn or self.relayS then
			self:_relayOff(true)
			self.relayS = nil
			self.relayE = nil
			self.relayCand = nil
			self.relayPrev = nil
		end
	end

	local pelvis = self.pendingPelvis
	local v11 = self.visPos

	if v10 and self.relayOn and self.visPos then
		local relayPose = self.relayPose

		if pelvis then
			local at = CFrame.new(self.visPos) * CFrame.Angles(0, self.visYaw, 0)

			if relayPose then
				relayPose.pelvis = pelvis
				relayPose.at = at
			else
				self.relayPose = { pelvis = pelvis, at = at }
			end
		elseif relayPose then
			local relayAt = self:_relayAt()

			if relayAt then
				pelvis = relayAt * relayPose.at:Inverse() * relayPose.pelvis
				v11 = relayAt.Position
			end
		end
	else
		self.relayPose = nil
		local relayPrev = self.relayPrev

		if v10 and not pelvis and relayPrev and self.relayCand and self.relayE then
			local relayCand = self.relayCand
			local relayE = self.relayE
			relayPrev.cand = relayCand
			relayPrev.candTarget = relayE
		end
	end

	if not pelvis or self.physical or not self.enabled or body and body.active then
		self.preRootCF = nil
		return
	end

	local root = self.root
	local preRootCF = root.CFrame

	local preSteps = math.floor(p / (1 / 240) + 0.5)
	self.preRootCF = preRootCF
	self.preSteps = preSteps
	local magnitude = root.AssemblyLinearVelocity.Magnitude
	local y = root.AssemblyAngularVelocity.Y
	self.preSpeed = magnitude
	self.preSpin = y

	local remote = Tuning.Remote
	local v12 = self:_stillFor() > remote.Held

	local v13 = v10 and self:_packets(now)

	if v10 and self.relayOn and self.relayE then
		self.rideOff = nil
		preRootCF = CFrame.new(self.relayE) * CFrame.Angles(0, wrapAngle(self.relayEYaw - yawOf(preRootCF)), 0) * preRootCF.Rotation -- inferred equivalent call
	elseif v10 and (v13 or not self.stepped) then
		local v14 = self.visPos - preRootCF.Position
		local rideOff = self.rideOff
		local rideOff2

		if rideOff and not v12 and not v13 and (v14 - rideOff).Magnitude < remote.RideSnap then
			rideOff2 = rideOff + (v14 - rideOff) * (1 - math.exp(-v9 / remote.RideSmooth))
			preRootCF = CFrame.new(preRootCF.Position + v14 - rideOff2) * preRootCF.Rotation
		else
			rideOff2 = v14
		end

		self.rideOff = rideOff2
	else
		self.rideOff = nil

		local expectedSteps = self:_expectedSteps(preSteps)

		if expectedSteps > 0 and not v12 then
			local v14 = expectedSteps * self.stepEvery * (1 / 240)
			local rootMotion = self:_rootMotion()
			preRootCF = CFrame.new(preRootCF.Position + rootMotion * v14) * CFrame.Angles(0, self:_turnAhead(preRootCF, v14), 0) * preRootCF.Rotation
		end
	end

	local relayE = self.relayE

	if relayE and v11 then
		local relayPrev = self.relayPrev

		if not relayPrev then
			relayPrev = { pose = v11, target = preRootCF.Position, gain = 0 }
			self.relayPrev = relayPrev
		end

		local position = preRootCF.Position
		local relayGain = self.relayGain
		relayPrev.pose = v11
		relayPrev.target = position
		relayPrev.candTarget = relayE
		relayPrev.gain = relayGain

		if not self.relayOn then
			v11 = self.relayCand
		end

		relayPrev.cand = v11

		relayPrev.copied = self.relayCopy ~= nil
	end

	self.skeleton:applyRoot(pelvis, preRootCF)
end

function MannequinAnimation:_turnAhead(cframe: CFrame, p: number)
	local root = self.root
	local v9 = root.AssemblyAngularVelocity.Y
	local controllerManager = self.controllerManager

	if controllerManager == nil then
		local success, result = pcall(function()
			return self.model:FindFirstChildOfClass("ControllerManager")
		end)
		controllerManager = success and result or false
		self.controllerManager = controllerManager
	end

	local activeController = controllerManager and controllerManager.ActiveController

	if not activeController or activeController.ClassName ~= "GroundController" or root.ReceiveAge ~= 0 then
		return v9 * p
	end

	local facingDirection = controllerManager.FacingDirection

	if facingDirection.X * facingDirection.X + facingDirection.Z * facingDirection.Z < 1e-6 then
		return v9 * p
	end

	local angle = wrapAngle(math.atan2(-facingDirection.X, -facingDirection.Z) - yawOf(cframe)) -- inferred equivalent call

	if math.abs(angle) > 3.121592653589793 then
		return v9 * p
	end

	local v10 = Tuning
	local v11 = self.stepEvery * (1 / 240)
	local v12 = controllerManager.BaseTurnSpeed * activeController.TurnSpeedFactor
	local v13 = 1 - (1 - v10.TurnClose) ^ (v11 * 60)
	local v14 = p / v11
	local total = 0

	while v14 > 0.001 do
		local v15 = math.sign(angle)
		v9 = v15 * math.min(v12, math.max(v9 * v15, 0) + v10.TurnAccel * v11, math.abs(angle) * v13 / v11)
		local v16 = v9 * v11 * math.min(v14, 1)
		total += v16
		angle -= v16
		v14 -= 1
	end

	return total
end

function MannequinAnimation:_drivenSpeed()
	local controllerManager = self.controllerManager

	if controllerManager == nil then
		local success, result = pcall(function()
			return self.model:FindFirstChildOfClass("ControllerManager")
		end)
		controllerManager = success and result or false
		self.controllerManager = controllerManager
	end

	local activeController = controllerManager and controllerManager.ActiveController

	if activeController and activeController.ClassName == "GroundController" and self.root.ReceiveAge == 0 then
		return controllerManager.BaseMoveSpeed
	end

	return nil
end

function MannequinAnimation:postSimulate()
	local preRootCF = self.preRootCF

	if not preRootCF then
		return
	end

	self.preRootCF = nil
	local root = self.root
	local preSteps = self.preSteps

	if preSteps == 0 then
		return
	end

	local v9 = self.stepEvery
	local cframe = root.CFrame
	local assemblyLinearVelocity = root.AssemblyLinearVelocity
	local y = root.AssemblyAngularVelocity.Y

	if assemblyLinearVelocity.Magnitude < 0.5 and math.abs(y) < 0.3 then
		self:_resetPhases()
		return
	end

	local v10 = cframe ~= preRootCF
	local v11 = nil
	local v12 = nil
	local v13 = nil

	if v10 then
		if math.max(assemblyLinearVelocity.Magnitude, self.preSpeed) * (1 / 240) > 0.004 then
			v11 = (cframe.Position - preRootCF.Position).Magnitude
			v12 = self.preSpeed
			v13 = assemblyLinearVelocity.Magnitude
		elseif math.max(math.abs(y), (math.abs(self.preSpin))) * (1 / 240) > 0.001 then
			v11 = math.abs(wrapAngle(yawOf(cframe) - yawOf(preRootCF))) -- inferred equivalent call
			v12 = math.abs(self.preSpin)
			v13 = math.abs(y)
		end
	end

	local function movesAt(p: number)
		local v14 = preSteps // p
		local v15 = (preSteps + p - 1) // p

		if v10 then
			if not v11 then
				return nil
			end

			local v16 = math.max(v12, v13) * 0.3 * (1 / 240)

			for i = math.max(v14, 1), v15 do
				if math.abs(v11 - p * (1 / 240) * (i * v12 + (v13 - v12) * (i + 1) / 2)) < v16 then
					return i
				end
			end

			return nil
		else
			return if v14 == 0 then 0 else nil
		end
	end

	local v14 = nil

	if not v10 or v11 then
		local cadenceVotes = self.cadenceVotes
		local v15 = -1
		local v16 = false
		local stepEvery = nil
		local v17 = nil

		for k, v18 in v5 do
			local v19 = movesAt(v18)
			cadenceVotes[k] = cadenceVotes[k] * 0.6 + (v19 and 1 or 0)

			if v19 and v15 <= cadenceVotes[k] then
				v15 = cadenceVotes[k]
				v17 = v19
				stepEvery = v18
			end

			if not (v18 == v9 and v19) then
				continue
			end

			v14 = v19
			v16 = true
		end

		if not v16 and stepEvery then
			self.stepEvery = stepEvery
			self:_resetPhases()
			v14 = v17
			v9 = stepEvery
		end
	end

	local phases = { false, false, false, false }
	local flag = false

	for i = 0, v9 - 1 do
		if not self.phases[i + 1] then
			continue
		end

		local v15 = (i + preSteps) // v9
		local v16

		if v14 then
			v16 = v15 == v14
		else
			v16 = v15 >= 1
		end

		if not v16 then
			continue
		end

		phases[(i + preSteps) % v9 + 1] = true
		flag = true
	end

	if flag then
		self.phases = phases
	else
		self:_resetPhases()
	end
end

function MannequinAnimation:_sense(dt: number)
	local visualRoot = self:_visualRoot(dt)
	local position = visualRoot.Position
	local v9 = yawOf(visualRoot) -- inferred equivalent call
	local v10 = not self.lastYaw and 0 or wrapAngle(v9 - self.lastYaw) / dt -- inferred equivalent call

	self.lastYaw = v9
	self.turnSpring.Target = math.clamp(v10, -10, 10)
	local yawRate = self.turnSpring:Update(dt)

	local rootMotion = self:_rootMotion()
	local vector3 = Vector3.new(rootMotion.X, 0, rootMotion.Z)
	self.velSpring.Target = vector3
	local v11 = self.velSpring:Update(dt)
	local target = (v11 - self.lastVel) / dt

	if target.Magnitude > 160 then
		target = target.Unit * 160
	end

	self.accSpring.Target = target
	local acc = self.accSpring:Update(dt)

	local magnitude = self.lastVel.Magnitude
	local magnitude2 = v11.Magnitude
	local v12, v13

	if magnitude > 0.5 and magnitude2 > 0.5 then
		v12 = (magnitude2 - magnitude) / dt
		v13 = magnitude2 * wrapAngle(math.atan2(-v11.X, -v11.Z) - math.atan2(-self.lastVel.X, -self.lastVel.Z)) / dt -- inferred equivalent call
	else
		v12 = 0
		v13 = 0
	end

	self.travelAccSpring.Target = Vector2.new(math.clamp(v12, -160, 160), (math.clamp(v13, -160, 160)))
	local v14 = self.travelAccSpring:Update(dt)
	self.lastVel = v11
	local v15 = math.clamp((magnitude2 - 2) / 4, 0, 1)
	local heading

	if vector3.Magnitude > 1 then
		heading = vector3.Unit
	else
		heading = not (magnitude2 > 0.001) and Vector3.new(0, 0, 0) or v11.Unit
	end

	if v15 > 0 then
		acc = acc:Lerp(heading * v14.X + Vector3.new(heading.Z, 0, -heading.X) * v14.Y, v15)
	end

	local pelvisHeight = self.m.pelvisHeight
	local raycastResult = workspace:Raycast(position, Vector3.new(0, -(pelvisHeight + 4), 0), self.rayParams)
	local groundY

	if raycastResult then
		groundY = raycastResult.Position.Y
	else
		groundY = position.Y - pelvisHeight
	end

	local normal = not raycastResult and Vector3.new(0, 1, 0) or raycastResult.Normal
	local v16 = {
		dt = dt,
		pos = position,
		rootCF = visualRoot,
		yaw = v9,
		yawRot = CFrame.Angles(0, v9, 0),
		yawRate = yawRate,
		vel = v11,
		speed = v11.Magnitude,
		acc = acc,
		heading = heading,
		groundY = groundY,
		normal = normal,
		airborne = 0
	}
	local airborne

	if raycastResult == nil then
		airborne = true
	else
		local v17 = position.Y - groundY
		airborne = pelvisHeight + 1.4 < v17
	end

	v16.airborne = airborne
	return v16
end

function MannequinAnimation:_swingProgress(p: number, p2: number, p3: number)
	local v9 = Tuning
	local v10 = curve(v9.SwingStart, p3)
	local v11 = curve(v9.SwingEnd, p3)
	local v12 = (1 - p2) / math.max(p2, 0.05)
	local swingPlant = v9.SwingPlant
	local v13 = smoothstep((p - v10) / (v11 - v10)) - v12 * p * math.exp(-p / swingPlant) + v12 * (1 - p) * math.exp(-(1 - p) / swingPlant) -- inferred equivalent call
	return (1 - p2) * p + p2 * v13
end

function MannequinAnimation:_swingBow(p, vector3: Vector3, p2: number)
	local vector3_2 = Vector3.new(vector3.X - p.arcFrom.X, 0, vector3.Z - p.arcFrom.Z)
	local magnitude = vector3_2.Magnitude

	if magnitude < 0.001 or p.bow == 0 then
		return Vector3.new(0, 0, 0)
	end

	return Vector3.new(-vector3_2.Z, 0, vector3_2.X) / magnitude * (p.bow * 4 * p2 * (1 - p2))
end

function MannequinAnimation:_gait(data)
	local v9 = Tuning
	local dt = data.dt
	local speed = data.speed

	if self.moving then
		self.stillFor = v9.StopSpeed < speed and 0 or self.stillFor + dt
		self.moving = self.stillFor < v9.StopHold
	else
		self.moving = v9.StartSpeed < speed
		self.stillFor = 0
	end

	local moving = self.moving
	self.moveW += ((moving and 1 or 0) - self.moveW) * (1 - math.exp(-dt / 0.1))

	local v10 = not (speed > 0.1) and Vector3.new(0, 0, 0) or data.vel / speed
	local dot = data.acc:Dot(v10)

	local v11 = data.yawRot:Inverse() * data.vel
	local v12 = not (speed > 0.5) and 1 or -v11.Z / speed
	local v13 = not (speed > 0.5) and 0 or math.abs(v11.X) / speed

	local shares = Vector2.new(v12, v13)

	if self.shares then
		shares = self.shares + (shares - self.shares) * (1 - math.exp(-dt / v9.ShareSmooth))
	end

	self.shares = shares
	local x = shares.X
	local y = shares.Y
	local v14 = math.clamp(x, 0, 1)
	local v15 = math.clamp(-x, 0, 1)

	local v16 = not moving and 0 or math.max(speed, speed + dot * v9.GaitLookAhead)
	local gaitSpeed = self.gaitSpeed + (v16 - self.gaitSpeed) * (1 - math.exp(-dt / v9.GaitSpeedSmooth))
	self.gaitSpeed = gaitSpeed
	local v17 = curve(v9.HeelStrike, gaitSpeed) * v14 - v9.BackStepToe * v15

	local backpedal = v9.Backpedal
	local v18 = (math.abs(data.yawRate) - backpedal.TurnRate[1]) / (backpedal.TurnRate[2] - backpedal.TurnRate[1])
	local backSpring = self.backSpring
	local target

	if moving then
		target = smoothstep((v15 - 0.25) / 0.6) * (1 - smoothstep(v18)) -- inferred equivalent call
	else
		target = 0
	end

	backSpring.Target = target
	local backW = self.backSpring:Update(dt)
	self.backW = backW
	local vector

	if data.heading.Magnitude > 0.5 then
		vector = data.heading
	else
		vector = v10
	end

	local dot2 = data.acc:Dot(vector)
	local v19 = data.acc - vector * dot2
	local magnitude = v19.Magnitude

	local v20 = not (speed > 0.001 and magnitude > 0.001) and 0
		or magnitude / speed * (vector:Cross(v19).Y < 0 and -1 or 1)
	local v21, v22

	if speed > 0.001 and math.abs(v20) > 0.001 then
		v21 = v20 / speed
		v22 = smoothstep((speed - v9.ArcMinSpeed) / 4) * smoothstep((1 / math.abs(v21) - v9.ArcMinRadius) / v9.ArcMinRadius) * (1 - smoothstep((-dot2 - v9.ArcBrake[1]) / (v9.ArcBrake[2] - v9.ArcBrake[1]))) -- inferred equivalent call
	else
		v22 = 0
		v21 = 0
	end

	self.freqSpring.Target = math.max(
		curve(v9.Cadence, gaitSpeed) * math.max(1 + v9.SideCadence * y, 1 + backpedal.Cadence * backW),
		curve(v9.TurnCadence, math.abs(data.yawRate)),
		curve(v9.CurveCadence, math.abs(v20)) * v22
	)

	local v23 = curve(v9.Duty, gaitSpeed)
	self.betaSpring.Target = v23 + math.max(backpedal.Duty - v23, 0) * backW
	local freq = self.freqSpring:Update(dt)
	local beta = self.betaSpring:Update(dt)
	self.freq = freq
	self.beta = beta

	if not self.gaitActive and (moving or not self:_settled(data)) then
		self.gaitActive = true
		local v24

		if moving then
			local unit = data.vel.Unit
			local dot3 = (self.legs[1].ground - data.pos):Dot(unit)
			local dot4 = (self.legs[2].ground - data.pos):Dot(unit)
			local v25 = math.abs((data.yawRot:Inverse() * unit).X) > 0.7
			v24 = (dot3 <= dot4) == v25 and 2 or 1
		else
			local footError, v25 = self:_footError(1, data)
			local footError2, v26 = self:_footError(2, data)
			local v27 = footError + v25
			v24 = footError2 + v26 <= v27 and 1 or 2
		end

		self.phase = (beta - v4[v24] + 0.001) % 1
	end

	if self.gaitActive then
		self.phase = (self.phase + freq * dt) % 1
	end

	KickLegs.gait(self, data, gaitSpeed)
	PokeLegs.gait(self, data, gaitSpeed)
	local v24 = curve(v9.StepWidth, gaitSpeed)

	for k, leg in self.legs do
		if KickLegs.leg(self, k, leg, data, gaitSpeed) or PokeLegs.leg(self, k, leg, data, gaitSpeed) then
			continue
		end

		if self.gaitActive then
			local lastP = (self.phase + v4[k]) % 1
			local v25

			if leg.lastP == nil then
				v25 = false
			else
				v25 = lastP < leg.lastP - 0.5
			end

			leg.lastP = lastP

			local v26 = not leg.planted
			local v27

			if v26 or not (moving and speed > 0.1 and lastP < beta) then
				v27 = false
			else
				local vector2 = data.pos + data.yawRot * Vector3.new(v3[k] * v24, 0, 0) - leg.ground
				local v28

				if data.heading.Magnitude > 0.5 then
					v28 = data.heading
				else
					v28 = data.vel
				end

				local vector3 = Vector3.new(vector2.X, 0, vector2.Z)
				local v29 = math.abs((data.yawRot:Inverse() * vector3).X) / math.max(vector3.Magnitude, 0.001)

				if vector2:Dot(v28) > 0 then
					local magnitude2 = vector3.Magnitude
					v27 = lerp(v9.MaxStanceReach, v9.MaxSideReach, v29) < magnitude2 -- inferred equivalent call
				else
					v27 = false
				end
			end

			if v26 and v25 or not v26 and lastP < beta and not v27 then
				if not leg.planted then
					leg.planted = true
					leg.ground = leg.landGround
					leg.yaw = leg.landYaw
					DribbleLegs.landed(self, k, leg)
				end

				leg.skip = false
				local stanceT = math.min(lastP / beta, 1)
				leg.stanceT = stanceT
				leg.swingS = nil
				leg.remaining = 0

				local v28 = curve(v9.HeelOffStart, gaitSpeed)
				local v29

				if v17 > 0 then
					v29 = v17 * (1 - smoothstep(stanceT / 0.22)) -- inferred equivalent call
				else
					v29 = v17 * (1 - smoothstep(stanceT / 0.14)) -- inferred equivalent call
				end

				if v28 < stanceT then
					local v30 = (stanceT - v28) / (1 - v28)
					v29 = math.min(v29, -curve(v9.ToeOff, gaitSpeed) * (v14 * 0.6 + 0.4) * v30 * v30)
				end

				local angle = wrapAngle(data.yaw - v3[k] * v9.ToeOut - leg.yaw) -- inferred equivalent call
				local v30 = math.abs(angle) - v9.PivotTwist
				local v31 = v30 > 0

				if v31 then
					local leg2 = self.m.legs[k]
					local vector3 = Vector3.new(0, 0, leg2.heelZ + v9.PivotBall * (leg2.toeZ - leg2.heelZ))
					local v32 = leg.ground + CFrame.Angles(0, leg.yaw, 0) * vector3
					leg.yaw += math.sign(angle) * v30
					leg.ground = v32 - CFrame.Angles(0, leg.yaw, 0) * vector3
				end

				leg.heelUp += ((v31 and 1 or 0) - leg.heelUp) * (1 - math.exp(-dt / 0.08))
				leg.pitch = math.min(v29, -v9.PivotHeel * leg.heelUp)
				leg.curGround = leg.ground
				leg.curYaw = leg.yaw
			else
				if leg.planted then
					leg.liftBeta = math.min(lastP, beta)
				end

				local swingS = math.clamp((lastP - leg.liftBeta) / (1 - leg.liftBeta), 0, 1)
				leg.remaining = (1 - lastP) / freq

				if leg.planted and not leg.skip then
					local footError, v28 = self:_footError(k, data)

					if moving or not (footError < v9.SettleDistance * 0.4 and v28 < v9.SettleAngle * 0.4) then
						leg.planted = false
						leg.liftGround = leg.ground
						leg.arcFrom = leg.ground
						leg.bow = 0
						leg.liftYaw = leg.yaw
						leg.liftPitch = leg.pitch
						leg.swingTurn = nil
						leg.aim = nil
						leg.heelUp = 0
						leg.cross = 0
					else
						leg.skip = true
					end
				end

				if leg.skip then
					leg.pitch *= math.exp(-dt * 12)
					leg.curGround = leg.ground
					leg.curYaw = leg.yaw
					leg.stanceT = nil
					leg.swingS = nil
				else
					leg.stanceT = nil
					leg.swingS = swingS

					local remaining = leg.remaining
					local v28 = data.yaw + math.clamp(data.yawRate * remaining, -0.7, 0.7)
					local cframe = CFrame.Angles(0, v28, 0)
					local aim

					if moving then
						local v29 = nil
						local inverse = data.yawRot:Inverse()
						local v30

						if speed > 0.001 then
							v30 = vector
						else
							v30 = data.acc
						end

						if math.abs((inverse * v30).X) > 0.7 then
							v29 = self:_drivenSpeed()
						end

						local v31, v32

						if speed > 0.001 then
							local v42

							if dot2 < 0 then
								v42 = math.min(remaining, speed / -dot2)
							else
								v42 = remaining
							end

							local v43

							if v29 and dot2 > 0 then
								v43 = math.min(v42, math.max(v29 - speed, 0) / dot2)
							else
								v43 = v42
							end

							local v44 = speed * v42 + dot2 * v43 * (v42 - 0.5 * v43)
							local v45 = math.clamp(v20 * v42, -3.141592653589793, 3.141592653589793)

							if math.abs(v45) > 0.0001 then
								v44 = v44 * math.sin(v45 / 2) / (v45 / 2)
							end

							v31 = CFrame.Angles(0, v45 / 2, 0) * vector * v44
							v32 = CFrame.Angles(0, v45, 0) * vector * (speed + dot2 * v43)
						else
							local v42

							if v29 and data.acc.Magnitude > 0.001 then
								v42 = math.min(remaining, v29 / data.acc.Magnitude)
							else
								v42 = remaining
							end

							v31 = data.acc * (v42 * (remaining - 0.5 * v42))
							v32 = data.acc * v42
						end

						local v42 = lerp(curve(v9.LandAhead, gaitSpeed), v9.Backpedal.LandAhead, self.backW) -- inferred equivalent call
						local v43 = v32 * (beta / freq * 0.5 * v42) - v10 * math.clamp(dot * v9.AccelStep * v14, -0.6, 1.2)

						if v43.Magnitude > v9.MaxLandAhead then
							v43 = v43.Unit * v9.MaxLandAhead
						end

						local x2 = math.abs((cframe:Inverse() * v32).X)
						local v44 = smoothstep((x2 / math.max(v32.Magnitude, 0.001) - v9.SideStepFrom) / (v9.SideStepFull - v9.SideStepFrom)) -- inferred equivalent call

						local v45 = v24 + math.max(
							0,
							x2 / math.max(freq, self.freqSpring.Target) / 4 + v9.SideStepGap / 2 - v24
						) * v44
						aim = data.pos + v31 + v43 + cframe * Vector3.new(v3[k] * v45, 0, 0)

						local leg2 = self.legs[3 - k]
						local v46

						if leg2.planted or not (leg2.remaining < remaining) then
							v46 = leg2.ground
						else
							v46 = leg2.landGround
						end

						local v47 = cframe:Inverse() * (aim - v46)
						local v48 = v9.SideStepGap - v3[k] * v47.X

						if v48 > 0 then
							local v49 = 1 - smoothstep((math.abs(v47.Z) - v9.SideBySide) / 0.8) -- inferred equivalent call

							if v32.Magnitude > 0.001 then
								v49 *= 1 - smoothstep((data.pos + v31 - v46):Dot(v32.Unit) - (v9.MaxStanceReach - 1)) -- inferred equivalent call
							end

							aim += cframe * Vector3.new(v3[k] * v48 * v49, 0, 0)
						end
					else
						local v29 = k == 1 and -0.14 or 0.1
						aim = data.pos + cframe * Vector3.new(v3[k] * v24, 0, v29)
					end

					if leg.aim then
						aim = leg.aim:Lerp(aim, 1 - math.exp(-dt / v9.SwingAimSmooth))
					end

					leg.aim = aim

					local landingSpot = DribbleLegs.landingSpot(
						self,
						k,
						aim,
						v28 - v3[k] * v9.ToeOut,
						remaining,
						v28,
						v24
					)
					local groundAt, normal = self:groundAt(landingSpot, data.groundY)
					local vector3 = Vector3.new(landingSpot.X, groundAt, landingSpot.Z)
					leg.landGround = vector3
					leg.landYaw = v28 - v3[k] * v9.ToeOut
					leg.normal = normal

					local swingProgress = self:_swingProgress(swingS, beta, gaitSpeed)
					local v29 = curve(v9.SwingLift, gaitSpeed)
					local v30 = (v29 + (math.min(v29, v9.Backpedal.Lift) - v29) * self.backW) * (0.7 + 0.3 * self.moveW)

					local v31 = curve(v9.SwingPeak, gaitSpeed)
					local function arcAt(p: number) -- 2 equivalent calls inferred from this helper
						if p < v31 then
							return 1 - (1 - p / v31) ^ 2
						end

						local v32 = (p - v31) / (1 - v31)
						return (1 - v32) ^ v9.SwingDrop * (1 + v9.SwingDrop * v32) + v9.SwingTouch * v32 * v32 * (1 - v32)
					end

					local v32 = arcAt(swingS) -- inferred equivalent call
					leg.curGround = leg.liftGround:Lerp(vector3, swingProgress)

					local magnitude2 = Vector3.new(vector3.X - leg.arcFrom.X, 0, vector3.Z - leg.arcFrom.Z).Magnitude
					local v43

					if math.abs(v21) > 0.0001 and magnitude2 > 0.001 then
						local v44 = math.abs(v21)
						v43 = math.min(
							(1 - math.sqrt((math.max(1 - v44 * v44 * magnitude2 * magnitude2 / 4, 0)))) / v44,
							v9.ArcMaxBow * magnitude2
						) * math.sign(v21) * v22
					else
						v43 = 0
					end

					leg.bow += (v43 - leg.bow) * (1 - math.exp(-dt / v9.ArcSmooth))
					leg.curGround += self:_swingBow(leg, vector3, swingProgress)
					leg.curGround += Vector3.new(0, 1, 0) * (v30 * v32)

					local leg2 = self.legs[3 - k]
					local v44 = 0

					if leg2.planted then
						local inverse = data.yawRot:Inverse()
						local v45 = inverse * (leg.liftGround - leg2.ground)
						local v46 = inverse * (vector3 - leg2.ground)

						if v45.X * v46.X < 0 then
							local v47 = v45.Z + (v46.Z - v45.Z) * (v45.X / (v45.X - v46.X))
							local v48 = math.max(0, v9.CrossClearance - math.abs(v47))

							v44 = (v47 > 0.05 and 1 or -1) * v48
						end
					end

					leg.cross += (v44 - leg.cross) * (1 - math.exp(-dt / v9.CrossSmooth))
					leg.curGround += data.yawRot * Vector3.new(
						0,
						0,
						leg.cross * math.sin(3.141592653589793 * swingProgress)
					)

					local swingTurn = wrapAngle(leg.landYaw - leg.liftYaw) -- inferred equivalent call

					if leg.swingTurn then
						swingTurn = leg.swingTurn + wrapAngle(swingTurn - leg.swingTurn) -- inferred equivalent call
					end

					leg.swingTurn = swingTurn
					leg.curYaw = leg.liftYaw + swingTurn * swingProgress

					leg.curGround += DribbleLegs.swingBend(self, k, leg, swingS, function(p: number)
						local swingProgress2 = self:_swingProgress(p, beta, gaitSpeed)
						return
							leg.liftGround:Lerp(vector3, swingProgress2) + self:_swingBow(leg, vector3, swingProgress2) + Vector3.new(0, 1, 0) * (v30 * arcAt(p)), -- inferred equivalent call
							leg.liftYaw + swingTurn * swingProgress2
					end)

					local v46 = -curve(v9.SwingToeDown, gaitSpeed) * (v14 * 0.5 + 0.5)

					if swingS < 0.45 then
						leg.pitch = lerp(leg.liftPitch, v46, smoothstep(swingS / 0.45)) -- inferred equivalent call
					else
						leg.pitch = lerp(v46, v17, smoothstep((swingS - 0.45) / 0.55)) -- inferred equivalent call
					end

					leg.pitch *= 1 - leg.touchW
				end
			end
		else
			leg.pitch *= math.exp(-dt * 12)
			leg.curGround = leg.ground
			leg.curYaw = leg.yaw
			leg.stanceT = nil
			leg.swingS = nil
			leg.lastP = nil
		end
	end

	DribbleLegs.afterGait(self, dt)

	if self.gaitActive and not moving and self.legs[1].planted and self.legs[2].planted and self:_settled(data) then
		self.gaitActive = false
	end
end

function MannequinAnimation:_stanceKnee(p: number?, p2: number)
	if p == nil then
		return Tuning.StandKnee
	end

	local stanceKnee = Tuning.StanceKnee
	local v9 = curve(stanceKnee.Contact, p2)
	local v10 = curve(stanceKnee.Load, p2)
	local v11 = curve(stanceKnee.Terminal, p2)
	local v12 = curve(stanceKnee.Release, p2)
	local v13 = curve(stanceKnee.LoadAt, p2)
	local terminalAt = stanceKnee.TerminalAt

	if p < v13 then
		return v9 + (v10 - v9) * math.sin(1.5707963267948966 * p / v13)
	end

	if p < terminalAt then
		return v10 + (v11 - v10) * smoothstep((p - v13) / (terminalAt - v13)) -- inferred equivalent call
	end

	return v11 + (v12 - v11) * smoothstep((p - terminalAt) / (1 - terminalAt)) -- inferred equivalent call
end

local function kneeLength(limb, p: number) -- 4 equivalent calls inferred from this helper
	local upperLength = limb.upperLength
	local lowerLength = limb.lowerLength
	return (math.sqrt(upperLength * upperLength + lowerLength * lowerLength + 2 * upperLength * lowerLength * math.cos(p)))
end

function MannequinAnimation:_legHeight(p: number, vector3: Vector3, p2: number, vector3_2: Vector3, cframe: CFrame)
	local v9 = kneeLength(self.m.legs[p].limb, p2) ^ 2 -- inferred equivalent call
	local v10 = cframe * self.m.legs[p].hipA0
	local v11 = vector3_2.X + v10.X - vector3.X
	local v12 = vector3_2.Z + v10.Z - vector3.Z
	return vector3.Y + math.sqrt((math.max(v9 - v11 * v11 - v12 * v12, v9 * 0.04))) - v10.Y
end

function MannequinAnimation:_pelvisHeight(data, vector3: Vector3, cframe: CFrame, p: number, p2)
	local v9 = Tuning
	local backW = self.backW
	local function level(p3: number, y: number, vector3_2: Vector3, vector3_3: Vector3)
		local leg = self.m.legs[p3]
		local v10 = y + leg.ankleH
		return (math.min(
			v10 + kneeLength(leg.limb, v9.Backpedal.Knee) - (cframe * leg.hipA0).Y, -- inferred equivalent call
			self:_legHeight(p3, vector3_2, v9.Backpedal.MinKnee, vector3_3, cframe)
		))
	end

	local v10 = 1e999
	local flag = false

	for k, leg in self.legs do
		if not leg.planted then
			continue
		end

		flag = true
		local v11 = self:_stanceKnee(leg.stanceT, p)
		local leg2 = self.legs[3 - k]

		if leg2.planted and leg.stanceT and leg2.stanceT and leg.stanceT > leg2.stanceT then
			v11 = v9.TrailKnee
		end

		local legHeight = self:_legHeight(k, p2[k], v11, vector3, cframe)

		if backW > 0 then
			legHeight = lerp(legHeight, level(k, leg.curGround.Y, p2[k], vector3), backW) -- inferred equivalent call
		end

		v10 = math.min(v10, legHeight)
	end

	local v11 = 1e999
	local v12 = nil

	for k, leg in self.legs do
		if leg.planted or not leg.swingS then
			continue
		end

		local remaining = leg.remaining

		if not (remaining < v11) then
			continue
		end

		v12 = k
		v11 = remaining
	end

	local v13

	if v12 then
		local leg = self.legs[v12]
		local _, v14 = self:footPose(v12, leg.landGround, leg.landYaw, leg.normal, curve(v9.HeelStrike, p))
		local v15 = vector3 + data.vel * v11
		v13 = self:_legHeight(v12, v14, curve(v9.StanceKnee.Contact, p), v15, cframe)

		if backW > 0 then
			v13 = lerp(v13, level(v12, leg.landGround.Y, v14, v15), backW) -- inferred equivalent call
		end
	end

	if flag then
		self.flight = nil

		if v13 and v12 then
			return v10 - smoothstep((self.legs[v12].swingS - 0.75) / 0.25) * math.max(0, v10 - v13) -- inferred equivalent call
		end

		return v10
	else
		local flight = self.flight

		if not flight then
			flight = {
				y0 = self.heightRaw or data.groundY + self.m.pelvisHeight,
				t = 0
			}
			self.flight = flight
		end

		flight.t += data.dt

		if not v13 then
			return flight.y0
		end

		local v14 = flight.t + v11
		local v15 = flight.t / v14
		return flight.y0 + (v13 - flight.y0) * v15 + 0.5 * v9.FlightGravity * v14 * v14 * v15 * (1 - v15)
	end
end

function MannequinAnimation:_smoothHeight(heightRaw: number, p: number)
	local heightRaw2 = self.heightRaw
	self.heightRaw = heightRaw

	if heightRaw2 then
		local v9 = heightRaw - heightRaw2
		local v10 = Tuning.HeightMaxSpeed * p

		if v10 < math.abs(v9) then
			self.heightOffset -= v9 - math.sign(v9) * v10
		end
	end

	self.heightOffset *= math.exp(-p / Tuning.HeightSettle)
	return heightRaw + self.heightOffset
end

local function soft(p: number, p2: number) -- 3 equivalent calls inferred from this helper
	return p2 * math.tanh(p / p2)
end

function MannequinAnimation:_leanStep(vector2: Vector2, vector2_2: Vector2, p: number)
	local v9 = Tuning
	local v10

	if vector2.X >= 0 then
		v10 = soft(vector2.X, v9.MaxLeanForward) -- inferred equivalent call
	else
		v10 = soft(vector2.X, v9.MaxLeanBack) -- inferred equivalent call
	end

	local vector2_3 = Vector2.new(v10, soft(vector2.Y, v9.MaxBank)) -- inferred equivalent call

	self.leanTarget = vector2_3
	local function spring(p2: number, p3: number, p4: number, p5: number, p6: number) -- 2 equivalent calls inferred from this helper
		local v11 = 6.283185307179586 * p5
		return (p3 + (p4 - p2) * (v11 * v11 * p)) / (1 + p6 * 2 * v11 * p)
	end

	local vector2_4 = Vector2.new(
		spring(self.lean.X, self.leanVel.X, vector2_3.X, v9.LeanFrequency, v9.LeanDamping), -- inferred equivalent call
		spring(self.lean.Y, self.leanVel.Y, vector2_3.Y, v9.BankFrequency, v9.BankDamping) -- inferred equivalent call
	)

	self.leanVel = vector2_4
	self.lean += vector2_4 * p
	local lean = self.lean
	local vector2_5 = Vector2.new(DribbleLegs.STANCE_LEAN * smoothstep(self.dribbleW), 0) -- inferred equivalent call
	return
		lean + vector2_2 + vector2_5,
		Vector2.new(lean.X * v9.BodyLean, lean.Y * v9.BodyLeanSide) + vector2_2 * v9.BodyLeanSteady
end

function MannequinAnimation:_openHips(data)
	local openHips = Tuning.OpenHips
	local dt = data.dt
	local hipTurn = self.hipTurn
	local kickS = self.kickS
	local headS = self.headS
	local pokeS = self.pokeS
	local poke = self.poke

	if
		self.kick == nil
		and (not kickS or kickS.done)
		and (not headS or headS.done)
		and (not pokeS or pokeS.done)
		and self.pokeFade == nil
		and (poke == nil or poke.id == self.pokeLastId)
	then
		local speed = data.speed
		local v9

		if speed > 0.001 and not data.airborne then
			local v10 = data.yawRot:Inverse() * data.vel

			local v11 = math.atan2(-v10.X, -v10.Z)

			local v12 = speed + math.max(data.acc:Dot(data.vel / speed), 0) * Tuning.GaitLookAhead
			v9 = math.clamp(v11, -openHips.Max, openHips.Max) * (1 - smoothstep((math.abs(v11) - openHips.BackFrom) / (openHips.BackTo - openHips.BackFrom))) * smoothstep((v12 - openHips.Speed[1]) / (openHips.Speed[2] - openHips.Speed[1])) * (1 - smoothstep(self.dribbleW or 0)) -- inferred equivalent call
		else
			v9 = 0
		end

		local v10 = math.clamp(
			(v9 - hipTurn) * (1 - math.exp(-dt / openHips.Smooth)),
			-openHips.MaxRate * dt,
			openHips.MaxRate * dt
		)
		local v11 = hipTurn + v10
		local hipTurn2 = v9 == 0 and math.abs(v11) < 0.001 and 0 or v11

		self.hipTurn = hipTurn2

		if hipTurn2 == 0 then
			return data
		end

		local clone = table.clone(data)
		clone.yaw = data.yaw + hipTurn2
		clone.yawRot = CFrame.Angles(0, clone.yaw, 0)
		clone.yawRate = data.yawRate + v10 / dt
		return clone
	else
		local lastPose = self.lastPose

		if math.abs(hipTurn) > 0.05 and lastPose and not self.blend then
			self:blendFrom({
				pelvis = lastPose.pelvis + data.vel * dt,
				q = lastPose.q
			}, openHips.Blend, true)
		end

		self.hipTurn = 0
		return data
	end
end

function MannequinAnimation:_buildPose(p)
	local v9 = Tuning
	local m = self.m
	local skeleton = self.skeleton
	local dt = p.dt
	local speed = p.speed

	local hips = self:_openHips(p)
	local hipTurn = self.hipTurn
	local v10 = math.clamp(hipTurn, -v9.OpenHips.Waist, v9.OpenHips.Waist)

	if hips.airborne then
		self.wasAirborne = true
	elseif self.wasAirborne then
		self.wasAirborne = false
		self:resetFeet(true)
	end

	if not hips.airborne then
		self:_gait(hips)
	end

	local v11 = not self.moving and 0 or self.gaitSpeed
	self.activitySpring.Target = self.gaitActive and self.moving and 1 or 0
	local v12 = self.activitySpring:Update(dt)
	local beta = self.beta
	local phase = self.phase
	local yawRot = hips.yawRot
	local v13 = yawRot:Inverse()

	local v14 = -(v13 * (self.legs[1].curGround - hips.pos)).Z
	local v15 = -(v13 * (self.legs[2].curGround - hips.pos)).Z
	local v16 = math.max(beta * (v11 / math.max(self.freq, 0.1)) * 0.5, 0.7)
	self.strideSpring.Target = math.clamp((v14 - v15) / v16, -1, 1)
	local v17 = self.strideSpring:Update(dt) * v12

	local v18 = v13 * hips.acc
	local v19 = v13 * hips.vel
	local v20 = curve(v9.SpeedLean, math.max(-v19.Z, 0))
	local v21 = curve(v9.SideLean, math.abs(v19.X)) * math.sign(v19.X)
	local v22 = Vector2.new(-v18.Z, v18.X) * v9.AccelLean

	if self.lunge then
		self.lungeAge += dt
		local v23 = self.lungeAge / v9.GetUp.DriveSettle

		if v23 >= 1 or self.physical then
			self.lunge = nil
		else
			v22 += Vector2.new(self.lunge * (1 - smoothstep(v23)), 0) -- inferred equivalent call
		end
	end

	local leanStep, v23 = self:_leanStep(v22, Vector2.new(v20, v21), dt)
	local x = leanStep.X
	local y = leanStep.Y

	local backW = self.backW
	local v24 = x + curve(v9.Backpedal.Lean, math.max(v19.Z, 0)) * backW
	local spineLeanShare = v9.SpineLeanShare

	local v25 = phase - beta / 2
	local v26 = -curve(v9.Sway, v11) * v12 * math.cos(6.283185307179586 * v25) + v9.IdleShift * math.sin(6.283185307179586 * v9.IdleShiftRate * self.time) * (1 - v12)
	local v27 = -curve(v9.PelvisYaw, v11) * v17
	local v28 = curve(v9.HipDrop, v11) * v12 * math.cos(6.283185307179586 * (phase - (1 + beta) / 2))

	if hips.airborne then
		v28 = 0
		v26 = 0
	end

	local body, v29, v30 = KickLegs.body(self, hips, v27, v24, y)

	local body2, v31, v32 = PokeLegs.body(self, hips, body, v29, v30)

	local pelvisHeight = m.pelvisHeight

	local v33 = RemoteBody.fallAt(self) ~= nil
	local kickLean = self.kickLean
	local v34

	if v33 then
		v34 = dt
	else
		v34 = -dt
	end

	self.kickLean = math.clamp(kickLean + v34 / v9.KickLeanEase, 0, 1)
	local v36 = (CFrame.Angles(-v23.X, 0, -v23.Y) * Vector3.new(0, pelvisHeight, 0) - Vector3.new(0, pelvisHeight, 0)) * (1 - smoothstep(self.kickLean)) -- inferred equivalent call

	local cframe = yawRot * CFrame.Angles(0, body2, 0) * CFrame.Angles(
		-v31 * (1 - spineLeanShare),
		0,
		-v32 * (1 - spineLeanShare)
	) * CFrame.Angles(0, 0, v28)
	local v37 = Vector3.new(hips.pos.X, hips.pos.Y, hips.pos.Z) + yawRot * (Vector3.new(v26, 0, 0) + v36)

	local v38 = {}
	local v39 = {}

	for k, leg in self.legs do
		if hips.airborne then
			local v40 = hips.rootCF * Vector3.new(m.legs[k].restAnkle.X, m.legs[k].restAnkle.Y + 0.5, -0.3)
			v38[k] = yawRot * CFrame.Angles(-0.35, 0, 0)
			v39[k] = v40
		else
			local footPose, v40 = self:footPose(k, leg.curGround, leg.curYaw, leg.normal, leg.pitch)
			v38[k] = footPose
			v39[k] = v40
		end
	end

	local v40 = v37.Y

	if hips.airborne then
		self.flight = nil
	else
		v40 = self:_pelvisHeight(hips, v37, cframe * skeleton.restRot[skeleton.pelvisName], v11, v39)
	end

	local stance, _ = DribbleLegs.stance(self, dt)
	local v41 = v40 - stance + KickLegs.height(self) + PokeLegs.height(self)
	local v42 = Vector3.new(v37.X, self:_smoothHeight(v41, dt), v37.Z) + PokeLegs.shift(self)

	local v43 = skeleton:pelvisFrom(v42, cframe)
	local maxValue = 0

	for k, leg in self.legs do
		local leg2 = m.legs[k]
		local v44 = kneeLength(leg2.limb, v9.TrailKnee) -- inferred equivalent call
		local v45 = v43 * leg2.hipA0
		local v46 = v39[k] - v45
		local v47 = v46.X * v46.X + v46.Z * v46.Z
		local v48 = -v46.Y

		if v47 < v44 * v44 then
			v48 -= math.sqrt(v44 * v44 - v47)
		end

		if leg.planted then
			maxValue = math.max(maxValue, v48)
		end
	end

	self.dropSpring.SmoothTime = self.dropSpring.Current < maxValue and 0.03 or 0.12
	self.dropSpring.Target = math.clamp(maxValue, 0, 1.6)
	local v44 = self.dropSpring:Update(dt)

	if v44 > 0.001 then
		v42 -= Vector3.new(0, v44, 0)
		v43 = skeleton:pelvisFrom(v42, cframe)
	end

	for k, leg in self.legs do
		local swingS = leg.swingS

		if leg.planted or hips.airborne or not swingS then
			continue
		end

		local leg2 = m.legs[k]
		local v45 = lerp(curve(v9.StanceKnee.Release, v11), curve(v9.SwingMinKnee, v11), smoothstep(swingS / 0.3)) -- inferred equivalent call
		local v46 = kneeLength(leg2.limb, v45) -- inferred equivalent call
		local v47 = v39[k] - v43 * leg2.hipA0

		if not (v46 < v47.Magnitude) then
			continue
		end

		local v48 = v47 - v47.Unit * v46
		leg.liftGround -= Vector3.new(v48.X, 0, v48.Z)
		leg.curGround -= v48
		v39[k] -= v48
	end

	local leap = KickLegs.leap(self, v42.Y - hips.groundY)
	local tip = KickLegs.tip(self, cframe, yawRot)

	if leap ~= 0 or tip ~= cframe then
		v43 = skeleton:pelvisFrom(v42 + Vector3.new(0, leap, 0), tip)
		cframe = tip
	end

	local v45 = cframe * Vector3.new(0, 0, -1)
	local v46 = {}

	for k in self.legs do
		local leg = m.legs[k]
		local side = leg.side
		local v47 = v43 * leg.hipA0
		local v48 = v38[k] * Vector3.new(0, 0, -1)
		local v49 = v45 + Vector3.new(v48.X, 0, v48.Z) + cframe * Vector3.new(1, 0, 0) * (v3[k] * 0.15)
		local cframe2, cframe3 = IK.solveLimb(leg.limb, v47, v39[k], v49)
		v46[side .. "Hip"] = cframe:Inverse() * cframe2
		v46[side .. "Knee"] = cframe2:Inverse() * cframe3
		v46[side .. "Ankle"] = cframe3:Inverse() * v38[k]
	end

	local v47 = v9.BreathAngle * math.sin(6.283185307179586 * v9.BreathRate * self.time) * (1 - 0.7 * v12)
	local chestLook = self.chestLook
	local waist2 = CFrame.Angles(0, -body2 * v9.ShoulderCounter + chestLook - v10, 0) * CFrame.Angles(
		-v31 * spineLeanShare + v47,
		0,
		-v32 * spineLeanShare - v28 * 0.6
	)
	v46.Waist = waist2
	local chestBone = cframe * waist2
	local waist = m.waist
	local chestCF = v43 * waist.a0 * Skeleton.toTransform(waist, waist2) * waist.a1inv

	local v51 = chestCF * m.neck.a0.Position + chestBone.UpVector * m.headHeight

	if hipTurn ~= 0 then
		v13 = CFrame.Angles(0, hips.yaw - hipTurn, 0):Inverse()
	end

	local lookTarget = self.lookTarget
	local v52 = 0
	local v53 = -0.05

	if lookTarget and (lookTarget - v51).Magnitude < v9.LookRange then
		local v54 = v13 * (lookTarget - v51)
		local v55 = math.atan2(-v54.X, -v54.Z)

		if math.abs(v55) < 2.2 then
			v53 = math.atan2(v54.Y, (math.sqrt(v54.X * v54.X + v54.Z * v54.Z)))
			v52 = v55
		end
	elseif self.moving then
		local v54 = v13 * hips.vel
		local v55 = math.atan2(-v54.X, -v54.Z)

		if math.abs(v55) < 1.2 then
			v52 = v55 * 0.5
		end

		v53 = -0.1
	end

	self.lookSpring.Target = Vector2.new(
		math.clamp(v52, -v9.NeckYawLimit - 0.3, v9.NeckYawLimit + 0.3),
		(math.clamp(v53, -v9.NeckPitchDown, v9.NeckPitchUp))
	)

	local v54 = self.lookSpring:Update(dt)

	local v55 = v54.X - hipTurn
	self.chestLook = math.clamp(v55 * v9.ChestLookShare, -0.3, 0.3)
	local v56 = math.clamp(
		v55 - (body2 * (1 - v9.ShoulderCounter) + chestLook - v10),
		-v9.NeckYawLimit,
		v9.NeckYawLimit
	)
	local v57 = math.clamp(v54.Y + v31 - v47, -v9.NeckPitchDown, v9.NeckPitchUp)

	v46.Neck = CFrame.Angles(0, v56, 0) * CFrame.Angles(v57, 0, v32 * v9.HeadLevel - v28 * 0.3)

	local backpedal = v9.Backpedal
	local v58 = lerp(curve(v9.ArmSwing, v11), curve(backpedal.ArmSwing, v11), backW) * v12 -- inferred equivalent call
	local v59 = lerp(curve(v9.ElbowBend, speed), curve(backpedal.ElbowBend, speed), backW) -- inferred equivalent call
	local v60 = curve(v9.ArmOut, speed)
	local v61 = lerp(curve(v9.ArmCarry, speed), backpedal.ArmCarry, backW) -- inferred equivalent call

	for k, arm in m.arms do
		local side = arm.side
		local v62

		if k == 1 then
			v62 = -v17
		else
			v62 = v17
		end

		local v63 = v62 * v58

		local v64 = v60 - v9.ArmCross * math.max(0, v63) * 0.5 + v9.ArmBalance * math.max(0, -v3[k] * v32) - math.max(0, v3[k] * v32) * 0.3
		v46[side .. "Shoulder"] = CFrame.Angles(0, 0, v3[k] * v64) * CFrame.Angles(v63 + v61 + v47, 0, 0)
		v46[side .. "Elbow"] = CFrame.fromAxisAngle(arm.hinge, v59 + v9.ElbowSwing * math.max(0, v63))
		v46[side .. "Wrist"] = CFrame.Angles(0.12 * v12, 0, 0)
	end

	self.layers:apply({
		ctx = hips,
		q = v46,
		pelvisCF = v43,
		pelvisBone = cframe,
		chestCF = chestCF,
		chestBone = chestBone
	})
	return { pelvis = v43, q = v46 }
end

function MannequinAnimation:_underGround(p, p2: number)
	local parts = self.skeleton.parts
	local minValue = 1e999

	for k, v9 in self.skeleton:solve(p) do
		local size = parts[k].Size
		local v10 = math.abs(v9.RightVector.Y) * size.X + math.abs(v9.UpVector.Y) * size.Y + math.abs(v9.LookVector.Y) * size.Z
		minValue = math.min(minValue, v9.Y - v10 * 0.5)
	end

	return (math.max(p2 - minValue, 0))
end

function MannequinAnimation:blendFrom(p, duration: number, flag: boolean?, pace: number?)
	local rel

	if not flag then
		rel = self.root.CFrame:Inverse() * p.pelvis
	end

	self.blend = {
		rel = rel,
		pelvis = p.pelvis,
		q = p.q,
		t = 0,
		duration = duration,
		pace = pace
	}
end

function MannequinAnimation:step(p: number)
	if p <= 0 or not self.enabled then
		return
	end

	local v9 = math.min(p, Tuning.MaxFrame)
	self.time += v9
	local bodyState = self.model:GetAttribute("BodyState")

	local keeperMove = self:_keeperMove(bodyState, v9)
	local v10

	if bodyState == nil or bodyState == "Animated" then
		v10 = false
	else
		v10 = not keeperMove
	end

	local v11 = self.physical and self.remote and not self.remote:standing(v10, os.clock()) and true or v10

	if v11 and not self.physical and isClient and not self.body then
		local now = os.clock()
		local remote = self.remote

		if not remote or remote.handOverAt then
			local v12

			if remote then
				v12 = remote:release()
			else
				v12 = self:_takeGlide()
			end

			if remote then
				remote:destroy()
			end

			remote = RemoteBody.new(self, now, v12)
			self.remote = remote
		end

		if remote:waiting(now) then
			local lastPose2 = self:_animate(v9)
			remote:carry(lastPose2)

			local lastPose = self.lastPose
			local lastPoseAt = self.lastPoseAt
			self.prevPose = lastPose
			self.prevPoseAt = lastPoseAt
			self.lastPose = lastPose2
			self.lastPoseAt = now
			self.pendingPelvis = nil
			return
		end
	end

	if v11 then
		local v12 = not self.physical

		self.kmove = nil
		self.downState = bodyState

		if v12 then
			KickLegs.stop(self)
			PokeLegs.stop(self)
		end

		self.physical = true
		self.kickLean = 0
		local body = self.body

		if body and body.active then
			body:step(v9)
		else
			if isClient and not body then
				local now = os.clock()
				local remote = self.remote

				if v12 or not remote then
					local v13

					if remote then
						v13 = remote:release()
					else
						v13 = self:_takeGlide()
					end

					if remote then
						remote:destroy()
					end

					remote = RemoteBody.new(self, now, v13)
					self.remote = remote
				end

				remote:step(now, v9)
			end

			local skeleton = self.skeleton
			skeleton:apply(skeleton:read())

			if not body then
				skeleton.rootJoint.constraint.Transform = CFrame.identity
			end
		end

		self.pendingPelvis = nil
	else
		local remote = self.remote
		local body = self.body

		if body and body.active then
			if not body.reseatPending then
				body:_handBack()
			end

			if body.active then
				self.pendingPelvis = nil
				return
			end
		end

		if self.physical then
			self.physical = false
			local v12

			if remote then
				v12 = remote:pose()
			else
				v12 = self.skeleton:read()
			end

			local handBackBlend = body and body.handBackBlend

			if body then
				body.handBackBlend = nil
			end

			local v13

			if not (handBackBlend or not remote or self.downState ~= "Diving") then
				v13 = keeperDives() -- inferred equivalent call
			end

			local v14 = v13 and {
				duration = v13.Tuning.HandBackBlend,
				pace = v13.Tuning.HandBackPace
			} or handBackBlend
			local v15

			if v14 then
				v15 = v14.duration
			else
				v15 = Tuning.RecoverBlend
			end

			local v16 = remote ~= nil
			local v17

			if v14 then
				v17 = v14.pace
			end

			self:blendFrom(v12, v15, v16, v17)

			self:resetFeet(true)
			self.lastYaw = nil
			self.visPos = nil

			local lunge = body and body.lunge

			if lunge then
				body.lunge = nil
				self.lean = Vector2.new(lunge, 0)
				self.leanVel = Vector2.zero
				self.lunge = lunge
				self.lungeAge = 0
			end
		end

		local lastPose2 = self:_animate(v9)

		self.skeleton:apply(lastPose2, self.root.CFrame)
		self.pendingPelvis = lastPose2.pelvis

		local lastPose = self.lastPose
		local lastPoseAt = self.lastPoseAt
		self.prevPose = lastPose
		self.prevPoseAt = lastPoseAt
		local now = os.clock()
		self.lastPose = lastPose2
		self.lastPoseAt = now

		if remote then
			remote.keep = self:_keepsSpare(remote)

			if remote:handOver(lastPose2, os.clock()) then
				self.remote = nil

				if remote.spared then
					self:_putSpare(remote.spared)
				end
			end
		end

		self:_drawGlide(lastPose2)
		self:_drawRelay(lastPose2)
	end
end

function MannequinAnimation:_keeperMove(p, p2: number): boolean
	local kmove = self.kmove
	local body = self.body
	local kdive = body and body.kdive

	if kmove == nil and p ~= "Diving" and not (kdive and kdive.animated) then
		return false
	end

	local v9 = keeperDives() -- inferred equivalent call

	if not v9 then
		self.kmove = nil
		return false
	end

	if kdive and kdive.animated then
		local move = kdive.move
		self.kmove = move

		if p == "Diving" then
			local v10 = v9.stepMove(body, p2)

			if v10 == "down" then
				self.kmove = nil
				return false
			end

			if v10 == "end" then
				self:_endKeeperMove(move)
			end

			return true
		end

		v9.cutMove(body)
		self.kmove = nil
		return false
	elseif body then
		self.kmove = nil
		return p == "Diving" and not body.active and self.model:GetAttribute(v9.ATTRIBUTE) ~= nil
	else
		local attribute

		if p == "Diving" then
			attribute = self.model:GetAttribute(v9.ATTRIBUTE)
		end

		if attribute == nil then
			if not kmove then
				return false
			end

			if p == "Diving" and not kmove.ended and isClient then
				kmove.t = workspace:GetServerTimeNow() - kmove.t0
				return false
			end

			if not kmove.ended then
				self:_endKeeperMove(kmove)
			end

			self.kmove = nil

			return false
		end

		if not kmove or kmove.key ~= attribute then
			if kmove and not kmove.ended then
				self:_endKeeperMove(kmove)
			end

			kmove = v9.decode(attribute)

			if kmove then
				kmove.key = attribute
				self.kmove = kmove
			else
				self.kmove = nil
				return false
			end
		end

		kmove.t = workspace:GetServerTimeNow() - kmove.t0

		if not kmove.ended and kmove.t >= kmove.handAt then
			self:_endKeeperMove(kmove)
		end

		return true
	end
end

function MannequinAnimation:_endKeeperMove(state)
	state.ended = true
	local v9 = keeperDives() -- inferred equivalent call

	if state.last and v9 and self.enabled and not self.physical then
		self:blendFrom(state.last, v9.Tuning.HandBackBlend, true, v9.Tuning.HandBackPace)
		self:resetFeet(true)
		self.lastYaw = nil
	end

	local lunge = state.lunge

	if lunge then
		self.lean = Vector2.new(lunge, 0)
		self.leanVel = Vector2.zero
		self.lunge = lunge
		self.lungeAge = 0
	end
end

function MannequinAnimation:_keeperPose(state, p)
	local v9 = keeperDives() -- inferred equivalent call
	local lerped = v9.movePose(self.skeleton, state, state.t)
	local now = os.clock()

	if not state.shownAt then
		state.shownAt = now
		state.from = self.lastPose
	end

	local v10 = now - state.shownAt
	local blendIn = v9.Tuning.BlendIn

	if state.from and v10 < blendIn then
		lerped = Skeleton.lerp(state.from, lerped, smoothstep(v10 / blendIn), p.rootCF) -- inferred equivalent call
	end

	local underGround = self:_underGround(lerped, p.groundY)

	if underGround > 0 then
		lerped.pelvis += Vector3.new(0, underGround, 0)
	end

	state.last = lerped
	return lerped
end

function MannequinAnimation:_animate(p: number)
	local sense = self:_sense(p)
	local v9 = self:_buildPose(sense)
	local blend = self.blend

	if blend then
		blend.t += p
		blend.rel = blend.rel or sense.rootCF:Inverse() * blend.pelvis
		local v10 = math.clamp(blend.t / blend.duration, 0, 1)
		local pace = blend.pace
		local v11

		if pace then
			v11 = v10 * (pace + v10 * (3 - 2 * pace + v10 * (pace - 2)))
		else
			v11 = smoothstep(v10) -- inferred equivalent call
		end

		if v11 >= 1 then
			self.blend = nil
		else
			local v12 = {
				pelvis = sense.rootCF * blend.rel,
				q = blend.q
			}
			v9 = Skeleton.lerp(v12, v9, v11, sense.rootCF)

			local underGround = self:_underGround(v9, sense.groundY)

			if underGround > 0 then
				v9.pelvis += Vector3.new(0, underGround, 0)
			end
		end
	end

	local kmove = self.kmove

	if kmove and not kmove.ended then
		v9 = self:_keeperPose(kmove, sense)
	end

	local poseHook = self.poseHook

	if poseHook then
		return (poseHook(self, v9, sense, p))
	end

	return v9
end

function MannequinAnimation:standNow()
	local body = self.body
	local bodyState = self.model:GetAttribute("BodyState")

	if body and body.active or bodyState ~= nil and bodyState ~= "Animated" then
		return
	end

	self.physical = false
	self.blend = nil
	self.heldRoot = nil
	self.kickLean = 0
	self.lunge = nil

	self.kmove = nil
	local kdive = body and body.kdive

	if kdive and kdive.animated then
		local v9 = keeperDives() -- inferred equivalent call

		if v9 then
			v9.cutMove(body)
		end
	end

	local remote = self.remote

	if remote then
		self.remote = nil
		remote:destroy()
	end

	self.glide = nil
	local glideCopy = self.glideCopy

	if glideCopy then
		self.glideCopy = nil
		glideCopy:destroy()
	end

	self:_relayOff(false)
	self.relayLocked = 0
end

function MannequinAnimation:getBody()
	if not self.body then
		local Body = require(script:WaitForChild("Body"))
		self.body = Body.new(self)
	end

	return self.body
end

function MannequinAnimation:setLayer(p: string, p2: number, p3)
	self.layers:set(p, p2, p3)
end

function MannequinAnimation.updateShields(items)
	local v9 = {}

	local teams = {}
	local positions = {}

	for k, item in items do
		if not (k.Parent and k:GetAttribute("BodyState") == "Animated") then
			continue
		end

		table.insert(v9, item)
		teams[item] = k:GetAttribute("Team")
		positions[item] = item.root.Position
	end

	for _, v10 in v9 do
		local cframe = v10.root.CFrame
		local v11 = teams[v10]
		local v12 = 4.8
		local v13 = nil
		local v14 = 0

		for _, v15 in v9 do
			if not (v15 ~= v10 and (v11 == nil or teams[v15] ~= v11)) then
				continue
			end

			local pointToObjectSpace = cframe:PointToObjectSpace(positions[v15])
			local magnitude = Vector3.new(pointToObjectSpace.X, 0, pointToObjectSpace.Z).Magnitude

			if not (magnitude < v12 and pointToObjectSpace.Z > -1.8 and math.abs(pointToObjectSpace.X) > 0.7) then
				continue
			end

			if pointToObjectSpace.X < 0 then
				v13 = v15
				v12 = magnitude
				v14 = 1
			else
				v13 = v15
				v12 = magnitude
				v14 = 2
			end
		end

		for i = 1, 2 do
			local v15 = i == 1 and "ShieldLeft" or "ShieldRight"

			if v13 and v10.moving and v14 == i then
				v10:setLayer(v15, 1, {
					kind = "Shield",
					side = i,
					target = v13.skeleton.parts.Chest.Position
				})
			else
				v10:setLayer(v15, 0)
			end
		end
	end
end

function MannequinAnimation.launched(vector3: Vector3, value: number?): boolean
	local launch = Tuning.Launch
	local v9 = value or 1
	local v10 = Vector3.new(vector3.X, 0, vector3.Z).Magnitude / (launch.Speed * v9)
	local v11 = math.max(vector3.Y, 0) / (launch.Rise * v9)
	return v10 * v10 + v11 * v11 > 1
end

function MannequinAnimation:destroy()
	self.enabled = false

	if self.body then
		self.body:destroy()
	end

	if self.remote then
		self.remote:destroy()
		self.remote = nil
	end

	self:_endGlide()
	local relaySpare = self.relaySpare

	if relaySpare then
		self.relaySpare = nil
		relaySpare.folder:Destroy()
	end

	local relayLooks = self.relayLooks

	if relayLooks then
		self.relayLooks = nil

		for _, relayLook in relayLooks do
			relayLook:Disconnect()
		end
	end
end

return MannequinAnimation