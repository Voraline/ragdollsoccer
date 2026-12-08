local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Kick = require(Game:WaitForChild("Kick"))
local Dribble = require(Game:WaitForChild("Dribble"))
local MannequinAnimation = require(Game:WaitForChild("MannequinAnimation"))
local parent = script.Parent.Parent
local GameCamera = require((parent:WaitForChild("GameCamera")))
local KickUI = require((parent:WaitForChild("KickUI")))

local Rules = Kick.Rules
local Plan = Kick.Plan
local Select = Kick.Select
local Strike = Kick.Strike
local BallPath = Dribble.BallPath
local rules = Dribble.Rules
local Tuning = MannequinAnimation.Tuning

local v = not rules.Pickup.PassSpeed and 52 or rules.Pickup.PassSpeed - 10

local Kick2 = {}
Kick2.__index = Kick2

local function flat(vector3: Vector3) -- 18 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function unit(vector3: Vector3, vector3_2: Vector3) -- 6 equivalent calls inferred from this helper
	if vector3.Magnitude > 0.0001 then
		return vector3.Unit
	end

	return vector3_2
end

function Kick2.new(carrier)
	local self = setmetatable({}, Kick2)
	self.carrier = carrier
	self.charging = nil
	self.armed = nil
	self.active = nil
	self.meterHeight = 0
	self.kickId = 2000000
	self.assistTo = nil
	self.onCharge = nil
	self.onKick = nil
	return self
end

function Kick2:press(intent: string)
	if self.charging or self.active then
		return
	end

	self.charging = { intent = intent, since = os.clock(), label = "SHOT" }
	self.armed = nil

	if self.onCharge then
		task.spawn(self.onCharge, intent)
	end
end

function Kick2:release()
	local charging = self.charging

	if not charging then
		return
	end

	self.charging = nil
	local v2 = math.max(os.clock() - charging.since, Rules.Charge.MinTap)
	local now = os.clock()
	self.armed = {
		intent = charging.intent,
		charge = Rules.charge(v2),
		untilT = now + Rules.Kick.ArmedFor,
		since = now,
		label = charging.label,
		view = workspace.CurrentCamera.CFrame
	}
end

function Kick2:cancel()
	self.charging = nil
	self.armed = nil
	local animator = self.carrier:animator()

	if animator and self.active and animator.kick and animator.kick.id == self.active.id then
		animator.kick = nil
	end

	self.active = nil
	KickUI.hideMeter()
end

function Kick2.isLocked(_)
	return GameCamera.isLocked()
end

function Kick2.busy(data): boolean
	if data.charging == nil and data.armed == nil then
		if data.active == nil then
			return false
		end

		return not data.active.struck
	end

	return true
end

function Kick2:aimNow(vector3: Vector3, dir: Vector3, cframe: CFrame?)
	local v2 = cframe or workspace.CurrentCamera.CFrame
	local position = v2.Position
	local lookVector = v2.LookVector
	dir = unit(flat(lookVector), dir) -- inferred equivalent call
	local v3 = nil
	local mouth = self.carrier.ball.world.mouth

	if mouth and lookVector.X * mouth.out > 0.001 and (mouth.x - vector3.X) * mouth.out > 0 then
		local v4 = (mouth.x - position.X) / lookVector.X
		local v5 = vector3.Z + dir.Z * (mouth.x - vector3.X) / dir.X
		v3 = v4 > 0 and math.abs(v5 - mouth.z) < mouth.halfWidth + Rules.Aim.GoalMargin[1] and {
			kind = "Point",
			dir = dir,
			atGoal = (position + lookVector * v4).Y < mouth.top + Rules.Aim.GoalMargin[2]
		} or v3
	end

	if not v3 then
		local v4 = math.min(math.asin((math.clamp(lookVector.Y, -1, 1))), Rules.Aim.MaxUp)

		v3 = v4 > 0 and {
			kind = "Loft",
			dir = dir,
			loft = math.clamp(v4 / Rules.Aim.LoftRange, 0, 1),
			atGoal = false
		} or { kind = "Ground", dir = dir, atGoal = false }
	end

	local kickButton = Rules.KickButton

	local launch = not (kickButton and kickButton.LiftFrom) and 0
		or math.clamp(
			(math.asin((math.clamp(lookVector.Y, -1, 1))) - kickButton.LiftFrom) * kickButton.LiftRate,
			0,
			kickButton.MaxLaunch
		)

	v3.launch = launch
	v3.height = not (kickButton and kickButton.MaxLaunch) and 0 or launch / kickButton.MaxLaunch
	return v3
end

function Kick2:situation(intent: string, data, charge: number, foot: number, vector3: Vector3, p: number, p2: number, atFeet: boolean?)
	local carrier = self.carrier
	local root = carrier.root
	local cm = carrier.cm
	local magnitude = vector3.Magnitude
	local facing = unit(flat(root.CFrame.LookVector), Vector3.new(0, 0, -1)) -- inferred equivalent call
	local sideStepping = self:isLocked()
	local v2 = flat(cm.MovingDirection) -- inferred equivalent call
	local v3 = v2.Magnitude < 0.1 or v2.Unit:Dot(facing) >= 0.55
	local v4 = Tuning.Speed.Jog * (not carrier:kickState() and 1 or rules.Move.SpeedFactor)
	local v5 = {
		intent = intent,
		aimKind = data.kind,
		loft = data.loft,
		atGoal = data.atGoal,
		charge = charge,
		foot = foot,
		strongFoot = 2,
		aimDir = data.dir,
		travel = 0,
		facing = 0,
		speed = 0,
		sprinting = 0,
		sideStepping = 0,
		ballHeight = 0,
		atFeet = 0
	}
	local travel

	if magnitude > 2 then
		travel = flat(vector3).Unit -- inferred equivalent call
	else
		travel = facing
	end

	v5.travel = travel
	v5.facing = facing
	v5.speed = magnitude
	v5.sprinting = v3 and v4 + 1.5 < magnitude

	if sideStepping then
		if v2.Magnitude > 0.1 then
			sideStepping = not v3
		else
			sideStepping = false
		end
	end

	v5.sideStepping = sideStepping
	v5.ballHeight = p - p2
	v5.atFeet = atFeet
	return v5
end

function Kick2:plan(data, p, now: number, p2: number)
	local carrier = self.carrier
	local root = carrier.root
	local cm = carrier.cm
	local ground = carrier.ground
	local animator = carrier:animator()
	local seg = p.seg
	local p3 = p.P
	local vel = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local pos = flat(root.Position) -- inferred equivalent call
	local facing = unit(flat(root.CFrame.LookVector), Vector3.new(0, 0, -1)) -- inferred equivalent call
	local sample = BallPath.sample(seg, now, p3)
	local aimNow = self:aimNow(sample, facing, data.view)

	if data.intent == "Pass" and self.assistTo then
		local v2 = self.assistTo()

		if v2 then
			v2 = flat(v2 - sample) -- inferred equivalent call
		end

		if
			v2
			and v2.Magnitude > 3
			and math.acos((math.clamp(v2.Unit:Dot(aimNow.dir), -1, 1))) <= 0.6981317007977318
		then
			aimNow.dir = v2.Unit
			aimNow.assisted = true
		end
	end

	local groundY = carrier.ball.world.groundY
	local function ballAt(p4: number)
		return BallPath.sample(seg, p4, p3)
	end

	local function find(onlyFoot: number?, family)
		local find2 = Plan.find
		local v2 = {
			now = now,
			pos = pos,
			vel = vel,
			facing = facing,
			target = flat(cm.MovingDirection) * cm.BaseMoveSpeed, -- inferred equivalent call
			topSpeed = cm.BaseMoveSpeed,
			accelTime = ground.AccelerationTime,
			decelTime = ground.DecelerationTime,
			turn = 0,
			gait = 0,
			feet = 0,
			ballAt = 0,
			aimDir = 0,
			family = 0,
			strongFoot = 2,
			onlyFoot = 0,
			prompt = true
		}
		local turn

		if not self:isLocked() then
			turn = rules.Turn
		end

		v2.turn = turn
		local gait = {
			active = animator.gaitActive,
			phase = 0,
			freq = 0,
			beta = 0,
			legs = 0
		}
		local phase

		if animator.gaitActive then
			phase = (animator.phase + animator.freq * p2) % 1
		else
			phase = animator.phase
		end

		gait.phase = phase
		gait.freq = animator.freq
		gait.beta = animator.beta
		gait.legs = animator.legs
		v2.gait = gait

		v2.feet = {
			{ planted = animator.legs[1].planted, ground = animator.legs[1].ground },
			{ planted = animator.legs[2].planted, ground = animator.legs[2].ground }
		}

		v2.ballAt = ballAt
		v2.aimDir = aimNow.dir
		v2.family = family

		v2.onlyFoot = onlyFoot
		return find2(v2)
	end

	local pick = Select.pick(self:situation("Shoot", aimNow, data.charge, 2, vel, sample.Y, groundY, true))
	local plan = find(nil, pick.family)

	if not plan and pick.family.faceRun then
		local v2 = Select.pick(self:situation("Shoot", aimNow, data.charge, 1, vel, sample.Y, groundY, true))

		if v2.family.faceRun and v2.family ~= pick.family then
			plan = find(1, v2.family)
		else
			plan = nil
		end

		if plan then
			pick = v2
		else
			pick = Select.pick(self:situation("Shoot", aimNow, data.charge, 2, vel, sample.Y, groundY))
			plan = find(nil, pick.family)
		end
	end

	if plan and plan.leg ~= 2 and not pick.family.faceRun then
		local v2 = Select.pick(self:situation("Shoot", aimNow, data.charge, plan.leg, vel, plan.ball.Y, groundY))

		if v2.family ~= pick.family then
			local v3 = find(2, pick.family)

			if v3 then
				plan = v3
			else
				local v4 = find(plan.leg, v2.family)

				if v4 then
					pick = v2
					plan = v4
				end
			end
		end
	end

	if not plan then
		return nil
	end

	self.kickId += 1
	return {
		id = self.kickId,
		plan = plan,
		pick = pick,
		family = pick.family,
		intent = data.intent,
		charge = data.charge,
		aim = aimNow,
		view = data.view,
		seg = seg,
		struck = false,
		strikeAt = nil
	}
end

function Kick2.solve(p, data, from: Vector3)
	local world = p.carrier.ball.world
	local aim = data.aim
	local dir = aim.dir
	local v2

	if aim.assisted and p.assistTo then
		v2 = p.assistTo()
	end

	if v2 then
		dir = unit(flat(v2 - from), dir) -- inferred equivalent call
	end

	local solve = Strike.solve({
		family = data.family,
		charge = data.charge,
		foot = data.plan.leg,
		from = from,
		groundY = world.groundY,
		aim = { kind = "Loft", dir = dir, launch = aim.launch },
		P = world.flight,
		errorScale = v2 and 0 or data.pick.errorScale,
		maxLaunch = data.pick.maxLaunch,
		straight = data.pick.straight or v2 ~= nil,
		exact = data.pick.exact
	})

	if not v2 then
		return solve
	end

	local magnitude = flat(v2 - from).Magnitude -- inferred equivalent call
	local solve2 = BallPath.solve(magnitude + 22, 60, world.P, v)
	local v3 = math.clamp(math.max(flat(solve.vel).Magnitude, solve2), 0, v) -- inferred equivalent call
	solve.vel = dir * v3 + Vector3.new(0, math.clamp(solve.vel.Y, 0, 2), 0)
	solve.spin = (Vector3.new(0, 1, 0)):Cross(dir * v3) / world.radius

	return solve
end

local function steerTo(cm, vector3: Vector3, baseMoveSpeed: number) -- 2 equivalent calls inferred from this helper
	local magnitude = vector3.Magnitude

	if magnitude < 0.001 then
		cm.MovingDirection = Vector3.new(0, 0, 0)
		return
	end

	if magnitude <= baseMoveSpeed then
		cm.MovingDirection = vector3 / baseMoveSpeed
		return
	end

	cm.BaseMoveSpeed = magnitude
	cm.MovingDirection = vector3 / magnitude
end

function Kick2:step(since: number, p: number)
	local carrier = self.carrier
	local root = carrier.root
	local cm = carrier.cm
	local ground = carrier.ground
	local animator = carrier:animator()

	if not animator then
		return
	end

	local v2 = carrier:kickState()
	local baseMoveSpeed = cm.BaseMoveSpeed
	local v3 = flat(cm.MovingDirection) * baseMoveSpeed -- inferred equivalent call

	local armed = self.armed

	if armed and not self.active then
		if armed.untilT < since and (not (since - armed.since < 2.5) or v2 == nil) then
			self.armed = nil
		else
			local active = v2 and self:plan(armed, v2, since, p)

			if active then
				self.armed = nil
				self.active = active
				carrier:holdTouches(active.plan.t + 0.12)
			end
		end
	end

	local active = self.active

	if not active then
		return
	end

	if not active.struck then
		if not v2 or v2.seg.pid ~= active.seg.pid then
			self:cancel()
			return
		end

		if v2.seg.seq == active.seg.seq then
			local plan = active.plan

			if plan.t <= since then
				local sample = BallPath.sample(v2.seg, plan.t, v2.P)
				local solve = self:solve(active, sample)
				carrier:release("pass", sample, solve.vel, plan.t, solve.spin, "Kick")
				active.struck = true
				active.strikeAt = plan.t
				animator.kick = nil

				if self.onKick then
					task.spawn(self.onKick, active.intent)
				end
			else
				local v4 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
				local assist = Plan.assist
				local v5 = flat(root.Position) -- inferred equivalent call
				local accelerationTime = ground.AccelerationTime
				local decelerationTime = ground.DecelerationTime
				local v6

				if not self:isLocked() then
					v6 = rules.Turn
				end

				steerTo( -- inferred equivalent call
					cm,
					assist(
						plan,
						since,
						v5,
						v4,
						v3,
						baseMoveSpeed,
						accelerationTime,
						decelerationTime,
						v6,
						BallPath.sample(v2.seg, since, v2.P)
					),
					baseMoveSpeed
				)

				if not self:isLocked() then
					local v7

					if plan.face then
						v7 = plan.face
					elseif v4.Magnitude > 2 then
						v7 = v4.Unit + active.aim.dir
					else
						v7 = active.aim.dir
					end

					cm.FacingDirection = unit(flat(v7), active.aim.dir) -- inferred equivalent call
				end

				animator.kick = {
					id = active.id,
					leg = plan.leg,
					at = plan.t - since,
					ball = plan.ball,
					dir = active.aim.dir,
					family = active.family,
					power = active.charge,
					plant = plan.plant,
					plantYaw = plan.plantYaw,
					plantAt = plan.plantAt
				}
			end
		else
			self:cancel()
			self.armed = {
				intent = active.intent,
				charge = active.charge,
				untilT = since + Rules.Kick.ArmedFor,
				since = since,
				label = active.pick.label,
				view = active.view
			}
			return
		end
	end

	if active.struck then
		local v4 = since - active.strikeAt

		if v4 > 0.6 then
			self.active = nil
			return
		end

		steerTo(cm, Plan.carry(v3, active.family, v4, active.plan.approach), baseMoveSpeed) -- inferred equivalent call
	end
end

function Kick2:meter()
	local carrier = self.carrier
	local root = carrier.root
	local charging = self.charging

	if charging then
		local v2 = carrier:kickState()
		local charge = Rules.charge(os.clock() - charging.since)
		local v3

		if v2 then
			v3 = BallPath.sample(v2.seg, os.clock(), v2.P)
		else
			v3 = root.Position
		end

		local aimNow = self:aimNow(v3, unit(flat(root.CFrame.LookVector), Vector3.new(0, 0, -1))) -- inferred equivalent call
		self.meterHeight = aimNow.height
		local label

		if v2 then
			label = Select.pick(self:situation(
				"Shoot",
				aimNow,
				charge,
				2,
				flat(root.AssemblyLinearVelocity), -- inferred equivalent call
				v3.Y,
				carrier.ball.world.groundY,
				true
			)).label
		else
			label = "SHOT"
		end

		charging.label = label
		KickUI.showMeter(charge, label, Rules.Charge.MaxBand <= charge, root.Position, self.meterHeight)
	elseif self.active and not self.active.struck then
		local active = self.active
		KickUI.showMeter(
			active.charge,
			active.pick.label,
			active.charge >= Rules.Charge.MaxBand,
			root.Position,
			self.meterHeight
		)
	elseif self.armed then
		local armed = self.armed
		KickUI.showMeter(
			armed.charge,
			armed.label,
			armed.charge >= Rules.Charge.MaxBand,
			root.Position,
			self.meterHeight
		)
	end
end

return Kick2