local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local ballSim = Game:WaitForChild("BallSim")
local module = require(ballSim)
local World = require(ballSim:WaitForChild("World"))
local Sounds = require((script.Parent:WaitForChild("Sounds")))
local World2 = require((script.Parent:WaitForChild("World")))

local BallPath = Dribble.BallPath

local Ball = {}
Ball.__index = Ball

function Ball.new(world)
	local tutorialBall = world.ball:Clone()
	tutorialBall.Name = "TutorialBall"
	tutorialBall.Parent = world.folder
	local object = setmetatable({}, Ball)
	object.world = world
	object.part = tutorialBall
	object.R = world.radius
	object.mode = "rest"
	object.pos = world.centre + Vector3.new(0, world.groundY - world.groundTop, 0)
	object.vel = Vector3.new(0, 0, 0)
	object.spin = Vector3.new(0, 0, 0)
	object.seg = nil
	object.owner = nil
	object.rot = CFrame.identity
	object.runner = module.new(World.FLIGHT, world.sim, function()
		return world.flight
	end)

	object.seq = 0
	object.freeAt = -1e999
	object.freeBy = nil
	object.scanned = nil
	object.lastNet = -1e999
	object.lastPos = object.pos
	object.goalFns = {}
	object.drawnVel = Vector3.new(0, 0, 0)

	for _, frame in world.sim.frames do
		if frame.IS_GOAL_FRAME then
			function frame.onTouched(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
				local config = Sounds.config()

				if config and vector3_2.Magnitude >= config.WoodworkMinSpeed then
					Sounds.play("Woodwork", vector3, (vector3_3 - vector3_2).Magnitude)
				end
			end
		end
	end

	object:place(object.pos)
	return object
end

function Ball:place(vector3: Vector3)
	self.mode = "rest"
	self.seg = nil
	self.owner = nil
	self.runner:stop()
	self.pos = Vector3.new(vector3.X, self.world.groundY, vector3.Z)
	self.vel = Vector3.new(0, 0, 0)
	self.spin = Vector3.new(0, 0, 0)
	self.lastPos = self.pos
	self.scanned = nil
	self:draw(0)
end

function Ball:setPath(seg, owner)
	if self.mode ~= "path" or self.owner ~= owner then
		self.runner:stop()
		self.scanned = nil
	end

	self.mode = "path"
	self.seg = seg
	self.owner = owner
end

function Ball:setFree(pos: Vector3, vel2: Vector3, vector3: Vector3?, p: number, freeBy, p2: string?)
	local vel = self.vel
	self.seq += 1
	local spin = vector3 or World.FLIGHT.rollingSpin(vel2)
	self.runner:start({
		seq = self.seq,
		t = p,
		pos = pos,
		vel = vel2,
		spin = spin,
		kind = "kick",
		by = 0,
		pid = self.seq,
		n = 0
	}, p)
	self.mode = "free"
	self.seg = nil
	self.owner = nil
	self.freeAt = p
	self.freeBy = freeBy
	self.scanned = p

	if p2 then
		Sounds.play(p2, pos, (vel2 - vel).Magnitude)
	end
end

function Ball.sample(data, p: number)
	if data.mode == "path" and data.seg then
		local sample, v = BallPath.sample(data.seg, p, data.world.P)
		return sample, v, (Vector3.new(0, 1, 0)):Cross(v) / data.R
	end

	if data.mode ~= "free" then
		return data.pos, Vector3.new(0, 0, 0), Vector3.new(0, 0, 0)
	end

	data.runner:advance(p)
	return data.runner:sample(p)
end

function Ball.resting(p)
	if p.mode == "rest" then
		return true
	end

	local v

	if p.mode == "free" then
		v = p.runner:state()
	else
		v = false
	end

	return v ~= nil and v ~= false and module.resting(v, World.FLIGHT)
end

function Ball.onGoal(p, callback)
	table.insert(p.goalFns, callback)
	return function()
		local index = table.find(p.goalFns, callback)

		if index then
			table.remove(p.goalFns, index)
		end
	end
end

function Ball:_walls(p: number)
	local walls = self.world.P.walls
	local state = self.runner:state()

	if not (walls and state) then
		return
	end

	local pos = state.pos
	local vel = state.vel

	local v = pos.X < walls.lo.X and vel.X < 0 and 1 or pos.X > walls.hi.X and vel.X > 0 and -1 or 0

	local v2 = pos.Z < walls.lo.Z and vel.Z < 0 and 1 or pos.Z > walls.hi.Z and vel.Z > 0 and -1 or 0

	if v == 0 and v2 == 0 then
		return
	end

	local v3

	if v == 0 then
		v3 = vel.X * 0.85
	else
		v3 = -vel.X * 0.55
	end

	local v4

	if v2 == 0 then
		v4 = vel.Z * 0.85
	else
		v4 = -vel.Z * 0.55
	end

	local vector3 = Vector3.new(
		math.clamp(pos.X, walls.lo.X, walls.hi.X),
		pos.Y,
		(math.clamp(pos.Z, walls.lo.Z, walls.hi.Z))
	)
	self.seq += 1
	self.runner:start({
		seq = self.seq,
		t = state.t,
		pos = vector3,
		vel = Vector3.new(v3, vel.Y, v4),
		spin = state.spin * 0.5,
		kind = "hit",
		by = 0,
		pid = self.seq,
		n = 0
	}, p)
	local play = Sounds.play
	local v5 = if v == 0 then vel.Z else vel.X
	play("Bounce", vector3, math.abs(v5) * 0.5)
end

function Ball:_scan(scanned: number)
	local scanned2 = self.scanned
	self.scanned = scanned

	if not scanned2 then
		return
	end

	local past = self.runner.past
	local groundY = self.world.groundY

	for i = 2, #past do
		local v = past[i - 1]
		local v2 = past[i]

		if not (scanned2 < v2.t and v2.t <= scanned and v.vel.Y < -1 and v2.vel.Y > 0) then
			continue
		end

		if not (math.min(v.pos.Y, v2.pos.Y) <= groundY + 0.3) then
			continue
		end

		Sounds.play("Bounce", v2.pos, -v.vel.Y)
	end
end

function Ball:inGoal(vector3: Vector3): boolean
	local mouth = self.world.mouth
	return (vector3.X - mouth.x) * mouth.out > 0
		and math.abs(vector3.Z - mouth.z) < mouth.halfWidth
		and vector3.Y < mouth.top
end

function Ball:draw(p: number)
	local spin = self.spin

	if p > 0 and spin.Magnitude > 0.0001 then
		self.rot = CFrame.fromAxisAngle(spin.Unit, spin.Magnitude * p) * self.rot
	end

	self.part.CFrame = CFrame.new(self.pos) * self.rot
end

function Ball:update(p: number, p2: number)
	if self.mode == "free" then
		self.runner:advance(p2)
		self:_walls(p2)
		self:_scan(p2)
	end

	local sample, v, spin = self:sample(p2)
	local lastPos = self.lastPos
	self.lastPos = sample
	local drawnVel = self.drawnVel
	self.pos = sample
	self.vel = v
	self.spin = spin
	self.drawnVel = v

	if self.mode ~= "free" then
		World2.idle(p, sample, v)
	end

	self:draw(p)

	local mouth = self.world.mouth

	if self.mode == "free" and (lastPos.X - mouth.x) * mouth.out <= 0 and (sample.X - mouth.x) * mouth.out > 0 then
		local lerped = lastPos:Lerp(sample, (math.clamp((mouth.x - lastPos.X) / (sample.X - lastPos.X), 0, 1)))

		if math.abs(lerped.Z - mouth.z) < mouth.halfWidth and lerped.Y < mouth.top then
			for _, callback in table.clone(self.goalFns) do
				task.spawn(callback)
			end
		end
	end

	if self.mode == "free" and self:inGoal(sample) and os.clock() - self.lastNet > 0.5 then
		local magnitude = (v - drawnVel).Magnitude
		local config = Sounds.config()

		if magnitude > 8 and config and sample.Y - self.world.groundY > config.NetMinHeight * 0.5 then
			self.lastNet = os.clock()
			Sounds.play("Net", sample, magnitude * 1.4)
		end
	end
end

function Ball.destroy(data)
	data.runner:stop()
	data.part:Destroy()
	table.clear(data.goalFns)
end

return Ball