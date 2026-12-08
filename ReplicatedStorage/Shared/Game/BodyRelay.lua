local BodyRelay = {
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	["CONFIG"] = nil,
	CONFIG = "bodyRelay",
	ON_KEY = "bodyRelayOn",
	MODE_ATTR = "BodyRelayMode",
	ID_ATTR = "BodyRelayId",
	REMOTE = "BodyRelay",
	STATS_REMOTE = "BodyRelayStats",
	RATE = 30,
	STILL_RATE = 10,
	SIZE = 25,
	RECORD = 27,
	BATCH_MAX = 32,
	FLAG_TELEPORT = 1,
	FLAG_PHYSICAL = 2,
	FLAG_STILL = 4
}

local function i16(p: number) -- 4 equivalent calls inferred from this helper
	return (math.clamp(math.floor(p + 0.5), -32768, 32767))
end

function BodyRelay.stamp(p: number)
	return math.floor(p * 1000) % 65536
end

function BodyRelay.unstamp(p: number, p2: number)
	local v = math.floor(p2 * 1000)
	local v2 = (v - p) % 65536

	if v2 > 32768 then
		v2 -= 65536
	end

	return (v - v2) / 1000
end

function BodyRelay.write(buf: buffer, offset: number, p: number, vector3: Vector3, p2: number, vector3_2: Vector3, p3: number, value: number)
	buffer.writeu16(buf, offset, (BodyRelay.stamp(p)))
	buffer.writef32(buf, offset + 2, vector3.X)
	buffer.writef32(buf, offset + 6, vector3.Y)
	buffer.writef32(buf, offset + 10, vector3.Z)
	buffer.writeu16(buf, offset + 14, math.floor(p2 % 6.283185307179586 * 10430.378350470453 + 0.5) % 65536)
	buffer.writei16(buf, offset + 16, i16(vector3_2.X * 50)) -- inferred equivalent call
	buffer.writei16(buf, offset + 18, i16(vector3_2.Y * 50)) -- inferred equivalent call
	buffer.writei16(buf, offset + 20, i16(vector3_2.Z * 50)) -- inferred equivalent call
	buffer.writei16(buf, offset + 22, i16(p3 * 1000)) -- inferred equivalent call
	buffer.writeu8(buf, offset + 24, value)
end

function BodyRelay.read(buf: buffer, offset: number)
	local v = buffer.readu16(buf, offset)
	local vector3 = Vector3.new(
		buffer.readf32(buf, offset + 2),
		buffer.readf32(buf, offset + 6),
		(buffer.readf32(buf, offset + 10))
	)
	local v2 = buffer.readu16(buf, offset + 14) / 10430.378350470453

	if v2 > 3.141592653589793 then
		v2 -= 6.283185307179586
	end

	return
		v,
		vector3,
		v2,
		Vector3.new(
			buffer.readi16(buf, offset + 16),
			buffer.readi16(buf, offset + 18),
			(buffer.readi16(buf, offset + 20))
		) / 50,
		buffer.readi16(buf, offset + 22) / 1000,
		(buffer.readu8(buf, offset + 24))
end

function BodyRelay.finite(vector3: Vector3): boolean
	local magnitude = vector3.Magnitude
	return magnitude == magnitude and magnitude < 100000
end

function BodyRelay.modeOf(value)
	if type(value) == "string" then
		local success, result = pcall(function()
			local HttpService = game:GetService("HttpService")
			return HttpService:JSONDecode(value)
		end)
		value = if success then result else nil
	end

	if type(value) == "table" and (value.mode == "watch" or value.mode == "on") then
		return value.mode
	end

	return "off"
end

return BodyRelay