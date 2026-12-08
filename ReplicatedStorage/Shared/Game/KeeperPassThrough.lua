local CollectionService = game:GetService("CollectionService")

local KeeperPassThrough = {
	["NEAR"] = nil,
	["NEAR"] = nil,
	["NEAR"] = nil,
	NEAR = 12,
	PAST = 5,
	MAX = 1.5,
	MIN_SPEED = 2,
	ATTR = "KeeperPassThrough",
	RELEASES = { roll = true, throw = true, punt = true }
}

local function flat(vector3: Vector3) -- 5 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

function KeeperPassThrough.releasing(instance, vector3: Vector3, p: string?): boolean
	local aiKeeperAct = instance:GetAttribute("AIKeeperAct")
	local bodyState = instance:GetAttribute("BodyState")

	if
		type(aiKeeperAct) == "string"
		and KeeperPassThrough.RELEASES[aiKeeperAct]
		and (bodyState == nil or bodyState == "Animated")
	then
		return p == "kick" or flat(vector3).Magnitude >= KeeperPassThrough.MIN_SPEED -- inferred equivalent call
	end

	return false
end

function KeeperPassThrough.near(vector3: Vector3, vector3_2: Vector3?, vector3_3: Vector3, value: number?): boolean
	local v = KeeperPassThrough.NEAR + (value or 0)

	if flat(vector3_3 - vector3).Magnitude < v then -- inferred equivalent call
		return true
	end

	return vector3_2 ~= nil and flat(vector3_3 - vector3_2).Magnitude < v -- inferred equivalent call
end

function KeeperPassThrough.gather(instance, vector3: Vector3, p: number?, p2)
	local root = instance:FindFirstChild("Root")
	local v

	if root and root:IsA("BasePart") then
		v = root.Position
	else
		v = vector3
	end

	local magnitudesByDribbleId = {}
	local modelsByDribbleId = {}

	for _, model in p2 or CollectionService:GetTagged("MannequinCharacter") do
		if not (model ~= instance and model:IsA("Model")) then
			continue
		end

		local dribbleId = model:GetAttribute("DribbleId")
		local root2 = model:FindFirstChild("Root")

		if not (type(dribbleId) == "number" and dribbleId ~= 0 and root2 and root2:IsA("BasePart")) then
			continue
		end

		if not KeeperPassThrough.near(v, vector3, root2.Position, p) then
			continue
		end

		magnitudesByDribbleId[dribbleId] = flat(root2.Position - vector3).Magnitude -- inferred equivalent call
		modelsByDribbleId[dribbleId] = model
	end

	return magnitudesByDribbleId, modelsByDribbleId
end

function KeeperPassThrough.encode(data)
	local v = {}

	for k, id in data.ids do
		table.insert(v, tostring(k) .. ":" .. string.format("%.3f", id))
	end

	return table.concat(
		{
			"1",
			tostring(data.seq),
			tostring(data.pid),
			string.format("%.17g", data.t),
			string.format("%.9g", data.pos.X),
			string.format("%.9g", data.pos.Y),
			string.format("%.9g", data.pos.Z),
			table.concat(v, ",")
		},
		"|"
	)
end

local v = nil
local v2 = nil

function KeeperPassThrough.decode(value)
	if type(value) ~= "string" or value == "" or #value > 4000 then
		return nil
	end

	if value == v then
		return v2
	end

	local v3 = string.split(value, "|")
	local v4 = nil

	if #v3 == 8 and v3[1] == "1" then
		local seq = tonumber(v3[2])
		local pid = tonumber(v3[3])
		local v5 = tonumber(v3[4])
		local v6 = tonumber(v3[5])
		local v7 = tonumber(v3[6])
		local v8 = tonumber(v3[7])

		if seq and pid and v5 and v6 and v7 and v8 and v5 == v5 and v6 == v6 and v7 == v7 and v8 == v8 then
			local ids = {}

			if v3[8] ~= "" then
				for _, v9 in string.split(v3[8], ",") do
					local v10, v11 = string.match(v9, "^(-?[%d%.]+):(-?[%d%.]+)$")
					local v12 = tonumber(v10)
					local v13 = tonumber(v11)

					if v12 and v13 and v13 == v13 then
						ids[v12] = v13
					end
				end
			end

			v4 = {
				seq = seq,
				pid = pid,
				t = v5,
				pos = Vector3.new(v6, v7, v8),
				ids = ids
			}
		end
	end

	v = value
	v2 = v4
	return v4
end

function KeeperPassThrough.read(instance)
	if instance then
		return (KeeperPassThrough.decode(instance:GetAttribute(KeeperPassThrough.ATTR)))
	end

	return nil
end

function KeeperPassThrough.matches(data, data2): boolean
	if not data or type(data2) ~= "table" or data2.pid ~= data.pid then
		return false
	end

	if type(data2.seq) == "number" and data2.seq > 0 and data.seq > 0 then
		return data2.seq == data.seq
	end

	return type(data2.t) == "number"
		and math.abs(data2.t - data.t) < 0.02
		and typeof(data2.pos) == "Vector3"
		and (data2.pos - data.pos).Magnitude < 1.5
end

function KeeperPassThrough.through(data, p, p2: number, p3: number, vector3: Vector3?): boolean
	if not (data and KeeperPassThrough.matches(data, p)) then
		return false
	end

	local id = data.ids[p2]

	if id == nil or p3 - data.t > KeeperPassThrough.MAX then
		return false
	end

	return vector3 == nil or flat(vector3 - data.pos).Magnitude < id + KeeperPassThrough.PAST -- inferred equivalent call
end

return KeeperPassThrough