local Ping = {
	ATTR = "Ping",
	TEST_ATTR = "PingTest",
	GOOD_PING = 100,
	OK_PING = 180,
	MOST = 999
}

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFC24D")
local color3 = Color3.fromHex("FF6B5E")

function Ping.of(instance)
	local attribute = instance:GetAttribute(Ping.ATTR)

	if type(attribute) == "number" and attribute >= 0 then
		return attribute
	end

	return nil
end

function Ping.color(p: number)
	if p <= Ping.GOOD_PING then
		return color
	end

	return if p <= Ping.OK_PING then color2 else color3
end

function Ping.text(p: number)
	return (tostring((math.clamp(math.round(p), 0, Ping.MOST))))
end

return Ping