local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local PokeLegs = require(Game:WaitForChild("MannequinAnimation"):WaitForChild("PokeLegs"))

local BALL_RADIUS = Dribble.Rules.BALL_RADIUS

local v = PokeLegs.REACH + PokeLegs.HOLD + PokeLegs.BACK

local Poke = {}
Poke.__index = Poke

local function flat(vector3: Vector3) -- 7 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

function Poke.new(carrier, target)
	local self = setmetatable({}, Poke)
	self.carrier = carrier
	self.target = target
	self.pokedAt = -1e999
	self.readyAt = -1e999
	self.id = 3000000

	self.stepDir = Vector3.new(0, 0, 0)
	self.stepSpeed = 0
	return self
end

function Poke:press(): boolean
	local carrier = self.carrier
	local animator = carrier:animator()
	local model = carrier.model
	local root = carrier.root
	local cm = carrier.cm
	local bodyState = model:GetAttribute("BodyState")

	if not animator or bodyState ~= nil and bodyState ~= "Animated" or cm.ActiveController ~= carrier.ground then
		return false
	end

	local now = os.clock()

	if now < self.readyAt then
		return false
	end

	local kickS = animator.kickS

	if animator.kick or kickS and not kickS.done or PokeLegs.reaching(animator) then
		return false
	end

	local ball = carrier.ball
	local groundY = ball.world.groundY
	local visualOffset = animator.visualOffset
	local v2 = root.Position + (typeof(visualOffset) ~= "Vector3" and Vector3.new(0, 0, 0) or visualOffset)
	local v3 = flat(root.CFrame.LookVector) -- inferred equivalent call
	local v4 = not (v3.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v3.Unit
	local cframe = CFrame.lookAt(v2, v2 + v4)
	local target = self.target()
	local v5

	if target == nil then
		v5 = false
	else
		v5 = target:has()
	end

	local flag = false
	local v6 = ball.pos + flat(ball.vel) * PokeLegs.CONTACT -- inferred equivalent call
	local v7 = flat(v6 - v2) -- inferred equivalent call
	local magnitude = v7.Magnitude
	local v8 = magnitude < 0.5 or v7.Unit:Dot(v4) >= math.cos(PokeLegs.MAX_TURN)
	local v9 = v6.Y - (groundY - BALL_RADIUS)

	if v5 and magnitude <= PokeLegs.MAX_REACH and v8 and v9 <= PokeLegs.MAX_HEIGHT then
		flag = true
	else
		if magnitude > 0.5 and v8 then
			v4 = v7.Unit
		end

		local v10 = v2 + v4 * (not v8 and 4.6 or math.clamp(magnitude, 2.5, 5.199999999999999))
		v6 = Vector3.new(v10.X, groundY, v10.Z)
	end

	local v10 = v6
	local v11 = not flag
	local function aimAt(p: number)
		if v11 then
			return v10
		end

		if not (target and target:has()) then
			v11 = true
			return v10
		end

		v10 = ball.pos + flat(ball.vel) * p -- inferred equivalent call
		return v10
	end

	self.id += 1
	animator.poke = {
		id = self.id,
		leg = PokeLegs.pickLeg(animator, v6, cframe),
		own = true,
		target = aimAt
	}
	self.pokedAt = now
	self.readyAt = now + 1.2
	local assemblyLinearVelocity = root.AssemblyLinearVelocity
	local vector3 = Vector3.new(
		assemblyLinearVelocity.X * 0.8,
		assemblyLinearVelocity.Y,
		assemblyLinearVelocity.Z * 0.8
	)

	self.stepSpeed = 0

	if flag then
		local v12 = flat(v6 - v2) -- inferred equivalent call
		local magnitude2 = v12.Magnitude
		local v13 = not (magnitude2 > 0.001) and 0
			or magnitude2 - 6.2 - math.max(flat(vector3):Dot(v12 / magnitude2), 0) * PokeLegs.REACH * 0.8 -- inferred equivalent call

		if v13 > 0 then
			self.stepDir = v12 / magnitude2
			self.stepSpeed = math.min(v13, 1.6) / PokeLegs.REACH
			vector3 += self.stepDir * self.stepSpeed
		end
	end

	root.AssemblyLinearVelocity = vector3

	if self.stepSpeed > 0 and cm.ActiveController == carrier.ground then
		cm.ActiveController = nil
		cm.ActiveController = carrier.ground
	end

	return true
end

function Poke.active(p, p2: number): boolean
	return p2 - p.pokedAt < v
end

function Poke.reaching(p)
	local animator = p.carrier:animator()
	return animator ~= nil and PokeLegs.reaching(animator)
end

function Poke:step()
	local carrier = self.carrier
	local cm = carrier.cm
	local v2 = os.clock() - self.pokedAt

	if v2 < v + 0.3 then
		local v3 = math.clamp((v2 - v) / 0.3, 0, 1)
		local v4 = v3 * 0.44999999999999996 * v3 * (3 - v3 * 2) + 0.55
		cm.BaseMoveSpeed *= v4
	end

	if self.stepSpeed > 0 then
		if v2 < PokeLegs.REACH then
			local v3 = flat(cm.MovingDirection) * cm.BaseMoveSpeed + self.stepDir * self.stepSpeed -- inferred equivalent call
			cm.MovingDirection = v3.Unit
			cm.BaseMoveSpeed = v3.Magnitude
		elseif v2 < PokeLegs.REACH + 0.15 then
			local ground = carrier.ground
			ground.AccelerationTime = math.min(ground.AccelerationTime, 0.08)
			ground.DecelerationTime = math.min(ground.DecelerationTime, 0.08)
		else
			self.stepSpeed = 0
		end
	end
end

return Poke