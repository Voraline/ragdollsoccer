local MemoryStoreService = game:GetService("MemoryStoreService")
local RunService = game:GetService("RunService")

local ProMode = {}
ProMode.PLACE_ID = 76989843787467
local testPlace = script.Parent and script.Parent:FindFirstChild("TestPlace")
local module

if testPlace and testPlace:IsA("ModuleScript") then
	module = require(testPlace)
end

ProMode.PRIVATE_PLACE_ID = 134415766792804

if module then
	ProMode.PLACE_ID = module.place(ProMode.PLACE_ID)

	ProMode.PRIVATE_PLACE_ID = module.place(ProMode.PRIVATE_PLACE_ID)
end

ProMode.OPEN = true

if module and module.ON and ProMode.PLACE_ID == 0 then
	ProMode.OPEN = false
end

ProMode.TEST_ATTR = "ProMode"
ProMode.PRIVATE_TEST_ATTR = "PrivatePlace"
ProMode.MAX_PLAYERS = 16
ProMode.SERVER_ATTR = "ProServer"
ProMode.TEST_SERVER_ATTR = "ProTestServer"
ProMode.TEST_SERVERS = "ProTestServers"
ProMode.TEST_KEEP = 3600

ProMode.STATE = "ProState"
ProMode.REMOTE = "ProEvent"

ProMode.PHASES = { "Off", "Play", "Dead", "Restart", "HalfTime", "Shootout", "Review", "FullTime" }

ProMode.BOOKED = "ProBooked"
ProMode.WARNED = "ProWarned"
ProMode.SENT_OFF = "ProSentOff"
ProMode.THROWING = "ProThrowing"
ProMode.GESTURE = "ProGesture"

ProMode.REFEREE_TAG = "ProReferee"
ProMode.REFEREE_ROLE = "RefRole"
ProMode.REFEREE_KIT = {
	Kit = Color3.fromRGB(24, 24, 27),
	Glove = Color3.fromRGB(28, 28, 31),
	Boot = Color3.fromRGB(16, 16, 18)
}

ProMode.MINUTE = 10
ProMode.HALF_MINUTES = 45
ProMode.HALF_TIME = 10
ProMode.RED_OFF = 45
ProMode.THROW_REACH = 5
ProMode.THROW_SPEED = { 30, 82 }
ProMode.THROW_CHARGE = 0.7
ProMode.THROW_UP = 0.4188790204786391
ProMode.THROW_HEIGHT = 8.7
ProMode.THROW_BACK = 0.55

local function testServer(): boolean
	if game.PrivateServerId == "" or game.PrivateServerOwnerId ~= 0 then
		return false
	end

	local hashMap = MemoryStoreService:GetHashMap(ProMode.TEST_SERVERS)

	for i = 1, 3 do
		local success, async = pcall(hashMap.GetAsync, hashMap, game.PrivateServerId)

		if success then
			return async ~= nil
		end

		task.wait(i)
	end

	warn("[Pro] couldn't look up whether this private server is a test Pro server")
	return false
end

local v

if RunService:IsServer() and not RunService:IsStudio() then
	if testServer() then
		workspace:SetAttribute(ProMode.TEST_SERVER_ATTR, true)
		v = true
	else
		v = ProMode.PLACE_ID ~= 0 and game.PlaceId == ProMode.PLACE_ID
			or ProMode.PRIVATE_PLACE_ID ~= 0 and game.PlaceId == ProMode.PRIVATE_PLACE_ID
	end

	workspace:SetAttribute(ProMode.SERVER_ATTR, v)
else
	v = nil
end

function ProMode.isPro(): boolean
	if RunService:IsStudio() then
		return ProMode.PLACE_ID ~= 0 and game.PlaceId == ProMode.PLACE_ID
			or (ProMode.PRIVATE_PLACE_ID ~= 0 and game.PlaceId == ProMode.PRIVATE_PLACE_ID or workspace:GetAttribute(ProMode.TEST_ATTR) == true)
	end

	if v ~= nil then
		return v == true
	end

	local attribute = workspace:GetAttribute(ProMode.SERVER_ATTR)
	local lastTime = os.clock()

	while attribute == nil and os.clock() - lastTime < 10 do
		task.wait(0.1)
		attribute = workspace:GetAttribute(ProMode.SERVER_ATTR)
	end

	v = attribute == true

	return v == true
end

function ProMode.isTestServer(): boolean
	return workspace:GetAttribute(ProMode.TEST_SERVER_ATTR) == true
end

function ProMode.isPrivatePlace(): boolean
	if RunService:IsStudio() then
		return workspace:GetAttribute(ProMode.PRIVATE_TEST_ATTR) == true
	end

	return ProMode.PRIVATE_PLACE_ID ~= 0 and game.PlaceId == ProMode.PRIVATE_PLACE_ID
end

function ProMode.encodeGesture(p: string, p2: number)
	return string.format("%s;%.3f", p, p2)
end

function ProMode.decodeGesture(value)
	if type(value) ~= "string" then
		return nil, 0
	end

	local v2, v3 = string.match(value, "^(%w+);([%-%d%.]+)$")
	local v4 = tonumber(v3)

	if v2 and v4 then
		return v2, v4
	end

	return nil, 0
end

function ProMode.other(p: string): string
	return if p == "Blue" then "Red" else "Blue"
end

function ProMode.ownSide(p: string)
	local selected = workspace:GetAttribute("BlueSide") == 1 and 1 or -1

	if p == "Blue" then
		return selected
	end

	return -selected
end

return ProMode