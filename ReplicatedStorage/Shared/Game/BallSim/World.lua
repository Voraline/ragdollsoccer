local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local parentModule = require(script.Parent)
local Bodies = require(script.Parent:WaitForChild("Bodies"))
local Kick = require(Game:WaitForChild("Kick"))
local soccerNet = Game:WaitForChild("SoccerNet")
local GoalNet = require(soccerNet:WaitForChild("GoalNet"))
local NetSim = require(soccerNet:WaitForChild("NetSim"))
local cornerFlags = Game:WaitForChild("CornerFlags")
local CornerFlags = require(cornerFlags:WaitForChild("CornerFlags"))

local World = {}

local Flight = Kick.Flight
World.FLIGHT = table.freeze({
	airStep = Flight.airStep,
	rollStep = Flight.rollStep,
	bounce = Flight.bounce,
	rollingSpin = Flight.rollingSpin,
	toGround = Flight.toGround,
	atRest = Flight.atRest,
	BOUNCE_MIN = Flight.BOUNCE_MIN
})

local v = { groundY = 0, frames = {}, bodies = {} }
local set = {}
local flag = true
local v2 = nil
local v3 = nil
local v4 = false

local function ball() -- 2 equivalent calls inferred from this helper
	local part = CollectionService:GetTagged("SoccerBall")[1]
	return if part and part:IsA("BasePart") then part else nil
end

function World.params()
	local part = ball() -- inferred equivalent call
	local clone = table.clone(Flight.params(part))
	local radius

	if part then
		radius = part.Size.X / 2
	else
		radius = Flight.RADIUS
	end

	clone.radius = radius
	clone.mass = not part and 0.43 or part:GetMass()
	return clone
end

local function findGroundTop()
	for k in set do
		local instance = k.Instance
		local instanceModel = instance and instance:FindFirstAncestorWhichIsA("Model")
		local groundCollider = instanceModel and instanceModel:FindFirstChild("GroundCollider")

		if groundCollider and groundCollider:IsA("BasePart") then
			return groundCollider.Position.Y + groundCollider.Size.Y / 2
		end
	end

	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local groundCollider = field_Roblox and field_Roblox:FindFirstChild("GroundCollider")

	if groundCollider and groundCollider:IsA("BasePart") then
		return groundCollider.Position.Y + groundCollider.Size.Y / 2
	end

	return nil
end

local function rebuild()
	flag = false
	table.clear(set)

	local clone = table.clone(GoalNet:GetAll())
	table.sort(clone, function(a, b): boolean
		return a.Instance:GetFullName() < b.Instance:GetFullName()
	end)
	local bodies = {}
	local frames = {}

	for _, v5 in clone do
		if not v5.sim then
			continue
		end

		set[v5] = true
		table.insert(bodies, Bodies.net(v5.sim, NetSim))

		if v5.contact then
			table.insert(frames, v5.contact)
		end
	end

	for _, v5 in CornerFlags:GetAll() do
		if not v5.flags then
			continue
		end

		set[v5] = true

		for _, flag2 in v5.flags do
			local pole = flag2.pole
			table.insert(frames, Bodies.pole({
				foot = flag2.foot,
				height = CornerFlags.POLE_HEIGHT * v5.S,
				radius = v5.poleRadius,
				studsPerM = v5.S,
				restitution = CornerFlags.BALL_RESTITUTION,
				friction = CornerFlags.BALL_FRICTION,
				poleHeightM = CornerFlags.POLE_HEIGHT,
				inverseMassAt = function(self: number)
					return pole:inverseMassAt(self)
				end,
				hit = function(p: number, vector3: Vector3)
					pole:applyImpulse(p, vector3)
				end
			}))
		end
	end

	local pitchBounds = script.Parent.Parent:FindFirstChild("PitchBounds")

	if pitchBounds and pitchBounds:IsA("ModuleScript") then
		local module = require(pitchBounds)
		table.insert(frames, module.frame())
	end

	local practiceGear = script.Parent.Parent:FindFirstChild("PracticeGear")

	if practiceGear and practiceGear:IsA("ModuleScript") then
		local module = require(practiceGear)

		for _, v5 in module.frames() do
			table.insert(frames, v5)
		end
	end

	v.frames = frames
	v.bodies = bodies
	v2 = findGroundTop()
end

function World.get()
	if flag then
		rebuild()
	end

	local params = World.params()
	v.groundY = (v2 or 0) + params.radius
	return v
end

function World.draw()
	if flag then
		rebuild()
	end

	for _, body in v.bodies do
		local sim = body.sim

		if sim and sim.draw then
			sim:draw()
		end
	end
end

function World.drive()
	GoalNet.Driven = true
	CornerFlags.Driven = true

	CornerFlags.BallPosition = World.ballPosition

	if RunService:IsClient() and not v4 then
		v4 = true

		RunService:BindToRenderStep("BallSimNets", Enum.RenderPriority.Camera.Value - 1, World.draw)
	end
end

function World.idle(p: number, vector3: Vector3?, vector3_2: Vector3?)
	local v5 = World.get()
	local params = World.params()

	for _, body in v5.bodies do
		if vector3 then
			body.sim:step(
				p,
				vector3,
				params.radius,
				vector3_2 or Vector3.new(0, 0, 0),
				params.mass,
				params.gravity,
				true
			)
		else
			body.sim:step(p, nil, 0, nil, nil, nil, true)
		end
	end
end

function World.setDrawn(callback)
	v3 = callback
end

function World.ballPosition()
	local v5 = v3 and v3()

	if v5 then
		return v5
	end

	local part = ball() -- inferred equivalent call
	return if part then part.Position else nil
end

for _, v5 in { GoalNet, CornerFlags } do
	v5.Started:Connect(function()
		flag = true
	end)
	v5.Stopped:Connect(function()
		flag = true
	end)
end

function World.runner()
	return parentModule.new(World.FLIGHT, World.get(), World.params)
end

return World