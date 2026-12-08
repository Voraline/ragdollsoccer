local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))

local Rules = Dribble.Rules

local v = nil
local v2 = nil

local BALL_RADIUS = Rules.BALL_RADIUS

local v3 = {
	reset = true,
	place = true,
	line = true,
	lost = true,
	check = true,
	checkroll = true
}

local v4 = {}

local v5 = nil
local v6 = nil
local v7 = nil

local function debugOn(): boolean -- 1 equivalent call inferred from this helper
	return workspace:GetAttribute("TurfDebug") == true
end

local function watchKicks(now: number)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		local attribute = model:GetAttribute(Rules.ATTR_CHARACTER_ID)

		if not (model:IsA("Model") and type(attribute) == "number") then
			continue
		end

		local animator = v2.getAnimator(model)
		local kick

		if animator then
			kick = animator.kick
		end

		local v8 = v4[attribute]

		if type(kick) == "table" and not kick.hold and type(kick.at) == "number" and type(kick.family) == "table" then
			if v8 and v8.id == kick.id then
				v8.strike = now + kick.at
				v8.power = type(kick.power) ~= "number" and 0 or kick.power
				v8.family = kick.family
				local dir

				if typeof(kick.dir) == "Vector3" then
					dir = kick.dir
				end

				v8.dir = dir
			else
				local v9 = {
					id = kick.id,
					strike = now + kick.at,
					power = type(kick.power) ~= "number" and 0 or kick.power,
					family = kick.family,
					dir = 0,
					used = false
				}
				local dir

				if typeof(kick.dir) == "Vector3" then
					dir = kick.dir
				end

				v9.dir = dir
				v4[attribute] = v9
			end
		elseif v8 and now < v8.strike - 0.1 then
			v4[attribute] = nil
		end
	end

	for k, v8 in v4 do
		if now - v8.strike > 0.5 then
			v4[k] = nil
		end
	end
end

local function emit(pos: Vector3, vel: Vector3, dir: Vector3?, groundY: number)
	local v8 = v6
	local v9 = v7

	if not (v8 and v9) then
		return
	end

	local vector3 = Vector3.new(vel.X, 0, vel.Z)

	if vector3.Magnitude < 0.001 and dir then
		vector3 = Vector3.new(dir.X, 0, dir.Z)
	end

	if vector3.Magnitude < 0.001 then
		return
	end

	local unit = vector3.Unit
	local v10 = Vector3.new(pos.X, groundY - BALL_RADIUS + 0.08, pos.Z) - unit * 0.45
	local v11 = unit * 0.766044443118978 + Vector3.new(0, 0.64278764, 0)
	local unit2 = unit:Cross(Vector3.new(0, 1, 0)).Unit

	v8.CFrame = CFrame.fromMatrix(v10, unit2, v11)
	v9:Emit(math.random(5, 8))

	if debugOn() then -- inferred equivalent call
		print(string.format("[KickTurf] at %.1f %.1f %.1f toward %.2f %.2f", v10.X, v10.Y, v10.Z, unit.X, unit.Z))
	end
end

local function step()
	local now = os.clock()
	watchKicks(now)
	local freeSim, _, v8 = v.freeSim()

	if not freeSim or not v8 or v8 == v5 then
		return
	end

	v5 = v8

	if v8.n ~= 0 or v3[v8.kind] or workspace:GetServerTimeNow() - v8.t > 1.5 or type(v8.by) ~= "number" then
		return
	end

	local v9 = v4[v8.by]

	if not v9 or v9.used or math.abs(now - v9.strike) > 0.3 then
		return
	end

	v9.used = true
	local family = v9.family

	if v9.power < 0.99 or family.header or family.bicycle or family.dive then
		return
	end

	local groundY = World.get().groundY

	if v8.pos.Y - groundY > 0.6 then
		return
	end

	emit(v8.pos, v8.vel, v9.dir, groundY)
end

return {
	OnStart = function()
		local BallView = require((script.Parent:WaitForChild("BallView")))
		v = BallView
		local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
		v2 = MannequinClient

		local kickTurf = Instance.new("Part")
		kickTurf.Name = "KickTurf"
		kickTurf.Archivable = false
		kickTurf.Anchored = true
		kickTurf.CanCollide = false
		kickTurf.CanQuery = false
		kickTurf.CanTouch = false
		kickTurf.CastShadow = false
		kickTurf.Transparency = 1
		kickTurf.Size = Vector3.new(0.5, 0.05, 0.35)
		kickTurf.CFrame = CFrame.new(0, -500, 0)
		local grass = Instance.new("ParticleEmitter")
		grass.Name = "Grass"
		grass.Enabled = false
		grass.Texture = "rbxassetid://134299891270244"

		grass.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2
		grass.FlipbookMode = Enum.ParticleFlipbookMode.Loop
		grass.FlipbookStartRandom = true
		grass.FlipbookFramerate = NumberRange.new(0)
		grass.Shape = Enum.ParticleEmitterShape.Box
		grass.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		grass.EmissionDirection = Enum.NormalId.Top
		grass.SpreadAngle = Vector2.new(28, 28)
		grass.Speed = NumberRange.new(6, 12)
		grass.Acceleration = Vector3.new(0, -40, 0)
		grass.Drag = 2.5
		grass.Lifetime = NumberRange.new(0.5, 0.8)
		grass.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.26, 0.07),
			NumberSequenceKeypoint.new(1, 0.26, 0.07)
		})
		grass.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.7, 0.1),
			NumberSequenceKeypoint.new(1, 1)
		})

		grass.Rotation = NumberRange.new(0, 360)
		grass.RotSpeed = NumberRange.new(-420, 420)
		grass.LightInfluence = 1
		grass.LightEmission = 0
		grass.Orientation = Enum.ParticleOrientation.FacingCamera
		grass.Parent = kickTurf
		kickTurf.Parent = workspace
		v6 = kickTurf
		v7 = grass

		RunService:BindToRenderStep("KickTurf", Enum.RenderPriority.Camera.Value - 2, step)
	end
}