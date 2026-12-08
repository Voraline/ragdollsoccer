local Places = require((script:WaitForChild("Places")))

local v = {}

for k, v2 in Places.REGIONS do
	for k2 in string.gmatch(v2, "%u%u") do
		v[k2] = k
	end
end

local ServerList = {}
ServerList.ASK = "ServerListAsk"
ServerList.JOIN = "ServerListJoin"
ServerList.MAIN = "Main"
ServerList.PRO = "Pro"
ServerList.HOME_PLACE_ID = 106931373443671
local testPlace = script.Parent and script.Parent:FindFirstChild("TestPlace")

if testPlace and testPlace:IsA("ModuleScript") then
	local module = require(testPlace)
	ServerList.HOME_PLACE_ID = module.place(ServerList.HOME_PLACE_ID)
end

ServerList.PICK_TEAM = "ServerListPick"
ServerList.FULL = "That server just filled up."
ServerList.GONE = "That server has closed."
ServerList.FAILED = "Couldn't reach the server. Try again in a moment."

ServerList.BROWSER_VERSION = 2

ServerList.FRIENDS_MAX = 20
ServerList.OWNERS_MAX = 50

ServerList.REGION_CODES = { "NAE", "NAW", "SA", "EU", "AS", "OC", "AF" }
ServerList.UNKNOWN = "XX"
ServerList.WEST_OF = -102
ServerList.REGION_OF = {
	["SOUTH AMERICA"] = "SA",
	EUROPE = "EU",
	ASIA = "AS",
	OCEANIA = "OC",
	AFRICA = "AF"
}

ServerList.ANCHORS = {
	NAE = { "IAD", "EWR", "ATL", "MIA", "ORD", "DFW" },
	NAW = { "LAX", "SJC", "SEA", "DEN", "PHX" },
	SA = { "GRU", "EZE", "SCL", "BOG", "LIM" },
	EU = { "LHR", "AMS", "FRA", "CDG", "MAD", "WAW", "ARN" },
	AS = { "SIN", "HKG", "NRT", "ICN", "BOM", "DXB" },
	OC = { "SYD", "MEL", "AKL" },
	AF = { "JNB", "CAI", "LOS", "NBO" }
}

ServerList.NEAR_PING = 150
ServerList.NEAR_MAX = 3

ServerList.BASE_PING = 25
ServerList.PER_KM = 0.016
ServerList.MIN_PING = 15
ServerList.PING_SHIFT = 60
ServerList.GOOD_PING = 100
ServerList.OK_PING = 180

ServerList.NEAR_HERE = 90

ServerList.REGION_FIX = {
	NAE = { NAW = -10, SA = 70 },
	NAW = { NAE = 15, SA = 80, EU = 20 },
	SA = { NAE = 10, NAW = 15, EU = 45, AS = 130 },
	EU = { NAW = 15, SA = 55, AS = 100 },
	AS = { NAE = -15, NAW = -20, SA = 55, EU = -35 },
	AF = { SA = 65, EU = 45 }
}

function ServerList.matchOn(p): boolean
	return type(p.cs) == "number"
end

function ServerList.isFull(p): boolean
	return p.n >= p.m
end

function ServerList.region(p)
	if p.cc then
		return v[p.cc]
	end

	return nil
end

function ServerList.regionCode(p)
	local cc

	if p then
		cc = p.cc
	end

	local v2

	if type(cc) == "string" then
		v2 = v[cc]
	end

	if not v2 then
		return ServerList.UNKNOWN
	end

	if v2 ~= "NORTH AMERICA" then
		return ServerList.REGION_OF[v2] or ServerList.UNKNOWN
	end

	local co

	if p then
		co = p.co
	end

	local v3

	if type(co) == "string" then
		v3 = Places.COLOS[co]
	end

	if type(v3) == "table" and type(v3[2]) == "number" and v3[2] < ServerList.WEST_OF then
		return "NAW"
	end

	return "NAE"
end

function ServerList.isRegion(p): boolean
	if p == ServerList.UNKNOWN then
		return true
	end

	for _, v2 in ServerList.REGION_CODES do
		if v2 == p then
			return true
		end
	end

	return false
end

function ServerList.shardOf(value: string, p: number)
	if p <= 1 then
		return 0
	end

	local v2 = 2166136261

	for i = 1, #value do
		local v3 = bit32.bxor(v2, string.byte(value, i))

		v2 = (bit32.lshift(v3, 24) + v3 * 403) % 4294967296
	end

	return v2 % p
end

function ServerList.clock(data, p: number)
	local cs = data.cs
	local ml = data.ml
	local v2

	if type(cs) == "number" and type(ml) == "number" and ml > 0 then
		if type(data.ce) == "number" then
			p = data.ce
		end

		v2 = math.max(0, (math.floor((p - cs) / ml * 60 + 0.01)))
	else
		v2 = 0
	end

	return string.format("%d'", v2 // 60)
end

function ServerList.pingBand(value: number?): number
	if type(value) ~= "number" then
		return 2
	end

	if value <= ServerList.GOOD_PING then
		return 1
	end

	return if value <= ServerList.OK_PING then 2 else 3
end

function ServerList.sorted(p, p2, callback)
	local clone = table.clone(p)
	local set = {}
	local v2 = {}

	for _, v3 in clone do
		for _, v4 in v3.u do
			if p2[v4] then
				set[v3] = true
				break
			end
		end

		v2[v3] = not callback and 0 or callback(v3)
	end

	table.sort(clone, function(a, b)
		local v3 = set[a] == true

		if v3 ~= (set[b] == true) then
			return v3
		end

		local full = ServerList.isFull(a)
		local full2 = ServerList.isFull(b)

		if full ~= full2 then
			return full2
		end

		if v2[a] ~= v2[b] then
			return v2[a] < v2[b]
		end

		if a.n == b.n then
			return a.j < b.j
		end

		return a.n > b.n
	end)

	return clone
end

local function coordsOf(p)
	if not p then
		return nil
	end

	local v2

	if p.co then
		v2 = Places.COLOS[p.co]
	end

	if v2 then
		return v2
	end

	if p.cc then
		return Places.COUNTRIES[p.cc]
	end

	return nil
end

local function distance(list, list2)
	local v2 = math.rad(list[1])
	local v3 = math.rad(list2[1])
	local v4 = v3 - v2
	local v5 = math.rad(list2[2] - list[2])
	return math.asin((math.min(
		1,
		(math.sqrt(math.sin(v4 / 2) ^ 2 + math.cos(v2) * math.cos(v3) * math.sin(v5 / 2) ^ 2))
	))) * 12742
end

local function fromDistance(p: number) -- 4 equivalent calls inferred from this helper
	return ServerList.BASE_PING + p * ServerList.PER_KM
end

function ServerList.ping(data, items, data2)
	if data.here then
		return data2.ping, data2.ping ~= nil
	end

	local spot = data2.spot

	if data2.ping and spot and data.co and data.co == spot.co then
		return data2.ping, false
	end

	local country = data2.country

	if country then
		local selected

		if data.pc then
			selected = data.pc[country]
		end

		if type(selected) == "number" then
			return selected, false
		end

		if data.co then
			local total = 0
			local count = 0

			for _, item in items do
				local v2

				if item.co == data.co and item.pc then
					v2 = item.pc[country]
				end

				if type(v2) ~= "number" then
					continue
				end

				total += v2
				count += 1
			end

			if count > 0 then
				return total / count, false
			end
		end
	end

	local v2

	if country then
		v2 = Places.COUNTRIES[country]
	end

	local v3

	if data then
		if data.co then
			v3 = Places.COLOS[data.co]
		end

		if not v3 then
			if data.cc then
				v3 = Places.COUNTRIES[data.cc]
			else
				v3 = nil
			end
		end
	end

	if not (v2 and v3) then
		return nil, false
	end

	local v4 = fromDistance(distance(v2, v3)) -- inferred equivalent call
	local v5

	if spot then
		if spot.co then
			v5 = Places.COLOS[spot.co]
		end

		if not v5 then
			if spot.cc then
				v5 = Places.COUNTRIES[spot.cc]
			else
				v5 = nil
			end
		end
	end

	if data2.ping and v5 then
		local ping = data2.ping
		v4 += math.clamp(ping - fromDistance(distance(v2, v5)), -ServerList.PING_SHIFT, ServerList.PING_SHIFT) -- inferred equivalent call
	end

	return math.max(v4, ServerList.MIN_PING), false
end

local function regionPing(p, p2: string)
	local minValue = 1e999

	for _, v2 in ServerList.ANCHORS[p2] or {} do
		local v3 = Places.COLOS[v2]

		if v3 then
			minValue = math.min(minValue, distance(p, v3))
		end
	end

	if minValue < 1e999 then
		return fromDistance(minValue) -- inferred equivalent call
	end

	return 1e999
end

function ServerList.regionPings(value: string?, value2: number?, p)
	local v2

	if p then
		if p.co then
			v2 = Places.COLOS[p.co]
		end

		if not v2 then
			if p.cc then
				v2 = Places.COUNTRIES[p.cc]
			else
				v2 = nil
			end
		end
	end

	local v3, v4

	if type(value2) == "number" and v2 and value2 <= ServerList.NEAR_HERE then
		v3 = ServerList.regionCode(p)
		v4 = v2
	end

	local v5

	if type(value) == "string" then
		v5 = Places.COUNTRIES[value]
	end

	if not v4 and v5 then
		local v6 = v[value]

		if v6 == "NORTH AMERICA" then
			if v5[2] < ServerList.WEST_OF then
				v4 = v5
				v3 = "NAW"
			else
				v4 = v5
				v3 = "NAE"
			end
		elseif v6 then
			v3 = ServerList.REGION_OF[v6]
			v4 = v5
		else
			v4 = v5
			v3 = nil
		end
	end

	if not v4 then
		return nil, nil
	end

	local result = {}
	local v6 = 1e999
	local v7 = nil

	for _, v8 in ServerList.REGION_CODES do
		local v9 = regionPing(v4, v8)
		result[v8] = v9

		if not (v9 < v6) then
			continue
		end

		v7 = v8
		v6 = v9
	end

	if v3 then
		if v3 == ServerList.UNKNOWN then
			v3 = v7
		end
	else
		v3 = v7
	end

	local v8

	if type(value2) == "number" and v2 then
		v8 = math.clamp(value2 - fromDistance(distance(v4, v2)), -ServerList.PING_SHIFT, ServerList.PING_SHIFT) -- inferred equivalent call
	else
		v8 = 0
	end

	local v9 = ServerList.REGION_FIX[v3] or {}

	for k, v10 in result do
		result[k] = math.max(ServerList.MIN_PING, v10 + v8 + (v9[k] or 0))
	end

	return result, v3
end

function ServerList.nearRegions(p: string?, p2: string?, p3)
	local v2

	if p then
		v2 = Places.COUNTRIES[p]
	end

	if not v2 then
		if p3 then
			if p3.co then
				v2 = Places.COLOS[p3.co]
			else
				v2 = nil
			end

			if not v2 then
				if p3.cc then
					v2 = Places.COUNTRIES[p3.cc]
				else
					v2 = nil
				end
			end
		else
			v2 = nil
		end
	end

	local v3 = {}
	local function add(p4: string?) -- 3 equivalent calls inferred from this helper
		if p4 and p4 ~= ServerList.UNKNOWN and #v3 < ServerList.NEAR_MAX and not table.find(v3, p4) then
			table.insert(v3, p4)
		end
	end

	if v2 then
		local v4 = {}

		for _, code in ServerList.REGION_CODES do
			table.insert(v4, { code = code, ms = regionPing(v2, code) })
		end

		table.sort(v4, function(a, b): boolean
			if a.ms == b.ms then
				return a.code < b.code
			end

			return a.ms < b.ms
		end)

		add(v4[1].code) -- inferred equivalent call

		if
			p2
			and p2 ~= v4[1].code
			and p2
			and p2 ~= ServerList.UNKNOWN
			and #v3 < ServerList.NEAR_MAX
			and not table.find(v3, p2)
		then
			table.insert(v3, p2)
		end

		for i = 2, #v4 do
			if v4[i].ms <= ServerList.NEAR_PING then
				add(v4[i].code) -- inferred equivalent call
			end
		end
	else
		add(p2) -- inferred equivalent call
	end

	if #v3 ~= 0 then
		return v3
	end

	if ServerList.UNKNOWN ~= "NAE" and #v3 < ServerList.NEAR_MAX and not table.find(v3, "NAE") then
		table.insert(v3, "NAE")
	end

	if ServerList.UNKNOWN ~= "EU" and #v3 < ServerList.NEAR_MAX and not table.find(v3, "EU") then
		table.insert(v3, "EU")
	end

	return v3
end

return ServerList