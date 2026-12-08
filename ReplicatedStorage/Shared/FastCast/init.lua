local FastCast = {}
FastCast.DebugLogging = false
FastCast.VisualizeCasts = false
FastCast.__index = FastCast
FastCast.__type = "FastCast"

FastCast.HighFidelityBehavior = { Default = 1, Always = 3 }

local ActiveCast = require(script.ActiveCast)
local Signal = require(script.Signal)
require(script.Table)

require(script.TypeDefinitions)

ActiveCast.SetStaticFastCastReference(FastCast)

function FastCast.new()
	return (setmetatable({
		LengthChanged = Signal.new("LengthChanged"),
		RayHit = Signal.new("RayHit"),
		RayPierced = Signal.new("RayPierced"),
		CastTerminating = Signal.new("CastTerminating"),
		WorldRoot = workspace
	}, FastCast))
end

function FastCast.newBehavior()
	return {
		RaycastParams = nil,
		Acceleration = Vector3.new(),
		MaxDistance = 1000,
		CanPierceFunction = nil,
		HighFidelityBehavior = FastCast.HighFidelityBehavior.Default,
		HighFidelitySegmentSize = 0.5,
		CosmeticBulletTemplate = nil,
		CosmeticBulletProvider = nil,
		CosmeticBulletContainer = nil,
		AutoIgnoreContainer = true
	}
end

local behavior = FastCast.newBehavior()
function FastCast.Fire(p, vector3: Vector3, vector3_2: Vector3, p2, p3)
	if p3 == nil then
		p3 = behavior
	end

	local v = ActiveCast.new(p, vector3, vector3_2, p2, p3)
	v.RayInfo.WorldRoot = p.WorldRoot
	return v
end

return FastCast