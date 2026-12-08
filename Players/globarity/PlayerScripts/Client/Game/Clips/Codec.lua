--!native
local CollectionService = game:GetService("CollectionService")
local EncodingService = game:GetService("EncodingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local NetSim = require((Game:WaitForChild("SoccerNet"):WaitForChild("NetSim")))
local Locker = require((Game:WaitForChild("Locker")))
local Clips = require((Game:WaitForChild("Clips")))

local Codec = {
	VERSION = 1,
	KIT_VERSION = 2,
	ARM_VERSION = 3,
	NUM_VERSION = 4,
	HZ = 60,
	SEGMENTS = {
		"Pelvis",
		"Chest",
		"Head",
		"LeftUpperArm",
		"LeftForearm",
		"LeftHand",
		"RightUpperArm",
		"RightForearm",
		"RightHand",
		"LeftThigh",
		"LeftShin",
		"LeftFoot",
		"RightThigh",
		"RightShin",
		"RightFoot"
	},
	CHANNELS = 63,
	POS = 64,
	ROT = 4096,
	NET = 256,
	WORN_SLOTS = { "Hair", "Hat", "Face" },
	TIERS = {
		{
			hi = 2,
			mid = 4,
			low = 6,
			dense = true,
			net = 3
		},
		{
			hi = 4,
			mid = 8,
			low = 12,
			dense = true,
			net = 3
		},
		{
			hi = 6,
			mid = 12,
			low = 12,
			dense = false,
			net = 6
		}
	},
	HI_REACH = 15,
	CLOSE = 6,
	MID_REACH = 50,
	NET_MOVE = 0.01,
	MAX_TICKS = 1200
}

local v = {}
local v2 = { Hair = 1, Hat = 2, Face = 3 }

for k, v3 in Codec.SEGMENTS do
	v[v3] = k
end

local function writer(size: number) -- 1 equivalent call inferred from this helper
	return { buf = buffer.create(size), at = 0 }
end

local function room(state, p: number)
	local v3 = buffer.len(state.buf)

	if v3 < state.at + p then
		local buf = buffer.create((math.max(state.at + p, v3 * 2)))
		buffer.copy(buf, 0, state.buf, 0, state.at)
		state.buf = buf
	end
end

local function wu8(state, value: number) -- 12 equivalent calls inferred from this helper
	room(state, 1)
	buffer.writeu8(state.buf, state.at, (math.clamp(value, 0, 255)))
	state.at += 1
end

local function wu16(state, value: number) -- 6 equivalent calls inferred from this helper
	room(state, 2)
	buffer.writeu16(state.buf, state.at, (math.clamp(value, 0, 65535)))
	state.at += 2
end

local function wu32(state, value: number) -- 1 equivalent call inferred from this helper
	room(state, 4)
	buffer.writeu32(state.buf, state.at, value)
	state.at += 4
end

local function wf32(state, value: number) -- 4 equivalent calls inferred from this helper
	room(state, 4)
	buffer.writef32(state.buf, state.at, value)
	state.at += 4
end

local function trimmed(value: string?)
	if type(value) ~= "string" then
		return ""
	end

	local success, result = pcall(utf8.len, value)

	if success and result then
		if Clips.NAME_MAX < result then
			value = value:sub(1, utf8.offset(value, Clips.NAME_MAX + 1) - 1)
		end

		return value:sub(1, 255)
	end

	return ""
end

local function wstr(state, p: string?) -- 7 equivalent calls inferred from this helper
	local v3 = trimmed(p)
	wu8(state, #v3) -- inferred equivalent call
	room(state, #v3)
	buffer.writestring(state.buf, state.at, v3)
	state.at += #v3
end

local function wrgb(state, color: Color3?)
	local v3 = color or Color3.new(1, 1, 1)
	wu8(state, math.round(v3.R * 255)) -- inferred equivalent call
	wu8(state, math.round(v3.G * 255)) -- inferred equivalent call
	wu8(state, math.round(v3.B * 255)) -- inferred equivalent call
end

local function ru8(state) -- 18 equivalent calls inferred from this helper
	local v3 = buffer.readu8(state.buf, state.at)
	state.at += 1
	return v3
end

local function ru16(state) -- 6 equivalent calls inferred from this helper
	local v3 = buffer.readu16(state.buf, state.at)
	state.at += 2
	return v3
end

local function ru32(state) -- 1 equivalent call inferred from this helper
	local v3 = buffer.readu32(state.buf, state.at)
	state.at += 4
	return v3
end

local function rf32(state) -- 4 equivalent calls inferred from this helper
	local v3 = buffer.readf32(state.buf, state.at)
	state.at += 4
	return v3
end

local function rstr(state) -- 4 equivalent calls inferred from this helper
	local v3 = ru8(state) -- inferred equivalent call
	local v4 = buffer.readstring(state.buf, state.at, v3)
	state.at += v3
	return v4
end

local function rrgb(state) -- 6 equivalent calls inferred from this helper
	return Color3.fromRGB(ru8(state), ru8(state), ru8(state)) -- inferred equivalent call
end

local function wticks(state, list)
	wu16(state, #list) -- inferred equivalent call

	if #list == 0 then
		return
	end

	wu16(state, list[1]) -- inferred equivalent call

	for i = 2, #list do
		wu8(state, list[i] - list[i - 1]) -- inferred equivalent call
	end
end

local function rticks(state)
	local v3 = ru16(state) -- inferred equivalent call
	local result = table.create(v3)

	if v3 == 0 then
		return result
	end

	result[1] = ru16(state) -- inferred equivalent call

	for i = 2, v3 do
		local v4 = ru8(state) -- inferred equivalent call
		assert(v4 > 0, "bad tick gap")
		result[i] = result[i - 1] + v4
	end

	return result
end

local function q16(p: number) -- 17 equivalent calls inferred from this helper
	return (math.clamp(math.round(p), -32768, 32767))
end

local function quat(cframe: CFrame)
	local _, _, _, v3, v4, v5, v6, v7, v8, v9, v10, v11 = cframe:GetComponents()
	local v12 = v3 + v7 + v11

	if v12 > 0 then
		local v13 = math.sqrt(v12 + 1) * 2
		return (v10 - v8) / v13, (v5 - v9) / v13, (v6 - v4) / v13, v13 * 0.25
	end

	if v7 < v3 and v11 < v3 then
		local v13 = math.sqrt(1 + v3 - v7 - v11) * 2
		return v13 * 0.25, (v4 + v6) / v13, (v5 + v9) / v13, (v10 - v8) / v13
	end

	if v11 < v7 then
		local v13 = math.sqrt(1 + v7 - v3 - v11) * 2
		return (v4 + v6) / v13, v13 * 0.25, (v8 + v10) / v13, (v5 - v9) / v13
	end

	local v13 = math.sqrt(1 + v11 - v3 - v7) * 2
	return (v5 + v9) / v13, (v8 + v10) / v13, v13 * 0.25, (v6 - v4) / v13
end

Codec.quat = quat

local v3 = nil

local function meshOf(part) -- 3 equivalent calls inferred from this helper
	if part:IsA("MeshPart") then
		return part.MeshId
	end

	local specialMesh = part:FindFirstChildOfClass("SpecialMesh")
	return if specialMesh then specialMesh.MeshId else nil
end

local function itemByMesh()
	if v3 then
		return v3
	end

	local names = {}
	local result = {}

	for _, slot in Codec.WORN_SLOTS do
		for _, v4 in Locker.items(slot) do
			local v5 = meshOf(v4.part) -- inferred equivalent call

			if v5 and v5 ~= "" then
				result[v5] = { slot = slot, name = v4.name }
			end

			if slot == "Hair" then
				table.insert(names, v4.name)
			end
		end
	end

	local assets = Locker.assets()
	local cosmetics = assets and assets:FindFirstChild("Cosmetics")
	local underHat = cosmetics and cosmetics:FindFirstChild("UnderHat")

	for _, v4 in not underHat and {} or underHat:GetChildren() do
		local v5 = meshOf(v4) -- inferred equivalent call
		local name = nil

		for _, v6 in names do
			if not (v4.Name:sub(1, #v6) == v6 and (name == nil or #v6 > #name)) then
				continue
			end

			name = v6
		end

		if not v5 or v5 == "" or not name or result[v5] then
			continue
		end

		result[v5] = { slot = "Hair", name = name }
	end

	if next(result) then
		v3 = result
	end

	return result
end

local function lookOf(instance, p)
	local colors = table.create(#Codec.SEGMENTS)

	for k, childName in Codec.SEGMENTS do
		local part = instance and instance:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			part = p[k]
		end

		local v4

		if part then
			v4 = part.Color
		else
			v4 = Color3.new(1, 1, 1)
		end

		colors[k] = v4
	end

	local v4 = { colors = colors, worn = {} }

	if not instance then
		return v4
	end

	local head = instance:FindFirstChild("Head")
	local attribute = head and head:GetAttribute(Locker.FACE_WORN)

	if type(attribute) == "string" and attribute ~= Locker.DEFAULT_FACE then
		v4.expression = attribute
	end

	local v5 = itemByMesh()

	for _, part in instance:GetChildren() do
		local attribute2 = part:GetAttribute(Locker.WORN)

		if not (part:IsA("BasePart") and v2[attribute2]) then
			continue
		end

		local v6 = meshOf(part) -- inferred equivalent call
		local v7 = v6 and v5[v6]

		if v7 and v7.slot == attribute2 then
			table.insert(v4.worn, { slot = attribute2, name = v7.name, color = part.Color })
		end
	end

	local lockerBootLeft = instance:FindFirstChild("LockerBootLeft") or instance:FindFirstChild("LockerBootRight")
	local surfaceAppearance = lockerBootLeft and lockerBootLeft:FindFirstChildOfClass("SurfaceAppearance")

	if surfaceAppearance then
		v4.pattern = surfaceAppearance.Name
		v4.patternColor = surfaceAppearance.Color
	end

	local clubKit = instance:GetAttribute("ClubKit")

	if type(clubKit) == "string" and clubKit ~= "" then
		v4.kit = clubKit
	end

	local clubArmband = instance:FindFirstChild("ClubArmband")
	local armStyle

	if clubArmband and clubArmband:IsA("BasePart") then
		armStyle = clubArmband:GetAttribute("ArmStyle")
	end

	if type(armStyle) == "string" and armStyle ~= "" then
		v4.arm = armStyle
		v4.armColor = clubArmband.Color
	end

	local kitNumber = instance:GetAttribute("KitNumber")

	if type(kitNumber) ~= "string" or kitNumber == "" then
		return v4
	end

	local numberFill = nil
	local color = nil

	for _, part in instance:GetChildren() do
		if not (part.Name == "KitNumber" and part:IsA("BasePart")) then
			continue
		end

		if part:GetAttribute("KitNumberRing") == true then
			color = color or part.Color
		else
			numberFill = numberFill or part.Color
		end
	end

	if numberFill then
		v4.number = kitNumber
		v4.numberFill = numberFill
		v4.numberRing = color or numberFill
	end

	return v4
end

local function around(frames, p, p2: number)
	local i = p.i

	while i < #frames and frames[i + 1].t <= p2 do
		i += 1
	end

	while i > 1 and p2 < frames[i].t do
		i -= 1
	end

	p.i = i
	local item = frames[i]
	local v4 = frames[i + 1] or item
	local v5 = v4.t - item.t

	if v5 > 0.0001 then
		return item, v4, (math.clamp((p2 - item.t) / v5, 0, 1))
	end

	return item, v4, 0
end

local function goalFrames()
	local parts = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(parts, part)
		end
	end

	return parts
end

local function fieldCentre() -- 2 equivalent calls inferred from this helper
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")

	if field_Roblox and field_Roblox:IsA("Model") then
		return field_Roblox:GetPivot().Position
	end

	return Vector3.new(0, 0, 0)
end

function Codec.goalRef(p)
	local v4 = fieldCentre() -- inferred equivalent call
	local goalCFrameFromFrame = NetSim.goalCFrameFromFrame(p, v4)

	if p.Position.X > v4.X then
		return goalCFrameFromFrame, 1
	end

	return goalCFrameFromFrame, -1
end

function Codec.goalAt(p: number)
	local v4 = fieldCentre() -- inferred equivalent call
	local v5 = nil

	for _, v6 in goalFrames() do
		if (v6.Position.X > v4.X) == (p > 0) then
			return v6
		end

		v5 = v5 or v6
	end

	return v5
end

local function nearestFrame(vector3: Vector3)
	local v4 = 1e999
	local v5 = nil

	for _, v6 in goalFrames() do
		local magnitude = (v6.Position - vector3).Magnitude

		if not (magnitude < v4) then
			continue
		end

		v5 = v6
		v4 = magnitude
	end

	return v5
end

local function bodyModel(p: string)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model.Name == p and model:IsA("Model") then
			return model
		end
	end

	return nil
end

local function displayName(childName: string, instance)
	local player = Players:FindFirstChild(childName)

	if player and player:IsA("Player") then
		return player.DisplayName
	end

	local displayName2 = instance and instance:GetAttribute("DisplayName")
	return if type(displayName2) == "string" then displayName2 else nil
end

local function ticksAt(p: number, p2: number, p3: number, dense: boolean, p4: number, p5: number)
	local result = {}

	for i = p, p2 do
		if i == p or i == p2 or i % p3 == 0 or dense and p4 <= i and i <= p5 then
			table.insert(result, i)
		end
	end

	return result
end

local function emit(state, buf: buffer, p: number, items)
	for i = 0, p - 1 do
		local v4 = 0

		for _, item in items do
			local v5 = buffer.readi16(buf, (item * p + i) * 2)
			local v6 = (v5 - v4 + 32768) % 65536 - 32768
			local v7

			if v6 >= 0 then
				v7 = v6 * 2
			else
				v7 = -v6 * 2 - 1
			end

			buffer.writeu8(state.lo, state.at, v7 % 256)
			buffer.writeu8(state.hi, state.at, v7 // 256)
			state.at += 1
			v4 = v5
		end
	end
end

local function read(state, buf: buffer, p: number, p2: number)
	for i = 0, p - 1 do
		local v4 = 0

		for j = 0, p2 - 1 do
			local v5 = buffer.readu8(state.lo, state.at) + buffer.readu8(state.hi, state.at) * 256
			state.at += 1
			local v6

			if v5 % 2 == 0 then
				v6 = v5 // 2
			else
				v6 = -((v5 + 1) // 2)
			end

			v4 = (v4 + v6 + 32768) % 65536 - 32768

			buffer.writei16(buf, (j * p + i) * 2, v4)
		end
	end
end

function Codec.pack(data)
	local frames = data.frames

	if #frames < 10 then
		return nil, "too few frames"
	end

	local yield = data.yield or function() end
	local hz = Codec.HZ
	local from = data.from
	local to = data.to
	local goal = data.goal
	local v4 = math.min(math.floor((to - from) * hz) + 1, Codec.MAX_TICKS)
	local function timeOf(p: number) -- 4 equivalent calls inferred from this helper
		return from + p / hz
	end

	local v5 = {}
	local v6 = {}
	local v7 = {}

	for k, track in data.tracks do
		if track.ball then
			table.insert(v5, k)
		elseif track.owner ~= "" then
			local v8 = v[track.part.Name]

			if not v8 and type(track.seg) == "string" and track.seg ~= "Pelvis" then
				v8 = v[track.seg]
			end

			if v8 then
				local v9 = v6[track.owner]

				if not v9 then
					v9 = {}
					v6[track.owner] = v9
					v7[track.owner] = {}
				end

				v9[v8] = v9[v8] or {}
				table.insert(v9[v8], k)

				if not v7[track.owner][v8] or track.part.Name ~= "SkinLook" then
					v7[track.owner][v8] = track.copy or track.part
				end
			end
		end
	end

	if #v5 == 0 then
		return nil, "no ball"
	end

	local function cfIn(p, items)
		for _, item in items do
			if p.slot[item] then
				return data.cframe(p, item)
			end
		end

		return nil
	end

	local function sample(p, p2, p3: number)
		local v8, v9, v10 = around(frames, p, p3)
		local cframe = cfIn(v8, p2)
		local v11

		if v9 ~= v8 then
			v11 = cfIn(v9, p2)
		end

		if cframe and v11 then
			return cframe:Lerp(v11, v10)
		end

		return cframe or v11
	end

	local v8 = { i = 1 }
	local v9 = sample(v8, v5, goal)

	if v9 then
		local position = v9.Position
		local v10 = 1e999
		v9 = nil

		for _, v11 in goalFrames() do
			local magnitude = (v11.Position - position).Magnitude

			if not (magnitude < v10) then
				continue
			end

			v9 = v11
			v10 = magnitude
		end
	end

	if not v9 then
		return nil, "no goal"
	end

	local cframe, v10 = Codec.goalRef(v9)
	local inverse = cframe:Inverse()

	v8.i = 1

	local buf = buffer.create(v4 * 7 * 2)
	local v11 = -1
	local cframe2 = nil
	local positions = {}

	local v12 = { 0, 0, 0, 1 }

	for i = 0, v4 - 1 do
		local cframe3 = sample(v8, v5, timeOf(i)) -- inferred equivalent call

		if cframe3 then
			if v11 < 0 then
				v11 = i
			end

			cframe2 = inverse * cframe3
		end

		if not cframe2 then
			continue
		end

		local position = cframe2.Position
		positions[i] = cframe3 and cframe3.Position or (cframe * cframe2).Position
		local v13, v14, v15, v16 = quat(cframe2)

		if v13 * v12[1] + v14 * v12[2] + v15 * v12[3] + v16 * v12[4] < 0 then
			v13 = -v13
			v14 = -v14
			v15 = -v15
			v16 = -v16
		end

		v12[1] = v13
		v12[2] = v14
		v12[3] = v15
		v12[4] = v16
		local v17 = i * 7
		buffer.writei16(buf, v17 * 2, q16(position.X * Codec.POS)) -- inferred equivalent call
		buffer.writei16(buf, (v17 + 1) * 2, q16(position.Y * Codec.POS)) -- inferred equivalent call
		buffer.writei16(buf, (v17 + 2) * 2, q16(position.Z * Codec.POS)) -- inferred equivalent call
		buffer.writei16(buf, (v17 + 3) * 2, q16(v13 * Codec.ROT)) -- inferred equivalent call
		buffer.writei16(buf, (v17 + 4) * 2, q16(v14 * Codec.ROT)) -- inferred equivalent call
		buffer.writei16(buf, (v17 + 5) * 2, q16(v15 * Codec.ROT)) -- inferred equivalent call
		buffer.writei16(buf, (v17 + 6) * 2, q16(v16 * Codec.ROT)) -- inferred equivalent call
	end

	if v11 < 0 then
		return nil, "no ball"
	end

	if v11 > 0 then
		for i = 0, v11 - 1 do
			buffer.copy(buf, i * 14, buf, v11 * 14, 14)
		end
	end

	yield()
	local v13 = nil

	for k in v6 do
		local v14 = bodyModel(k)

		if v14 and data.by ~= 0 and v14:GetAttribute("DribbleId") == data.by then
			v13 = k
		end
	end

	local function nearestAt(p: number, p2: number, p3: string?)
		local vector3 = positions[math.clamp(math.round((p - from) * hz), 0, v4 - 1)]

		if not vector3 then
			return nil
		end

		local v14 = { i = 1 }
		local v15 = nil

		for k, v16 in v6 do
			local v17 = v16[1]
			local v18 = v17 and sample(v14, v17, p)
			v14.i = 1

			if not (v18 and k ~= p3) then
				continue
			end

			local magnitude = (v18.Position - vector3).Magnitude

			if not (magnitude < p2) then
				continue
			end

			v15 = k
			p2 = magnitude
		end

		return v15
	end

	local v14 = v13 or nearestAt(data.strike or goal - 0.3, 8)
	local v15

	if data.pass then
		v15 = nearestAt(data.pass, 8, v14)
	end

	local name = Players.LocalPlayer.Name

	local v16 = Codec.TIERS[1]
	local v17 = math.max(0, (math.floor((data.slowFrom - 0.15 - from) * hz)))
	local v18 = math.min(v4 - 1, (math.ceil((data.slowTo + 0.15 - from) * hz)))
	local v19 = (data.pass or data.strike or goal - 1) - 0.5
	local v20 = {}

	for childName, v21 in v6 do
		local v22 = v21[1]

		if not v22 then
			continue
		end

		local model = bodyModel(childName)
		local v23

		if model == nil then
			v23 = false
		else
			v23 = model:GetAttribute("Role") == "Goalkeeper"
		end

		local v24 = { i = 1 }
		local v25 = -1
		local minValue = 1e999
		local minValue2 = 1e999
		local v26 = -1

		for i = 0, v4 - 1 do
			local v27 = timeOf(i) -- inferred equivalent call
			local cframe3 = sample(v24, v22, v27)

			if not cframe3 then
				continue
			end

			if v25 < 0 then
				v25 = i
			end

			if i % 6 == 0 or i == v4 - 1 then
				local vector3 = positions[i]

				if vector3 then
					local magnitude = (cframe3.Position - vector3).Magnitude
					minValue = math.min(minValue, magnitude)

					if v19 <= v27 and v27 <= goal + 0.3 then
						minValue2 = math.min(minValue2, magnitude)
					end
				end
			end

			v26 = i
		end

		if v25 < 0 then
			continue
		end

		local total = 0

		if v23 then
			total += 1
		end

		if childName == v14 then
			total += 2
		end

		if childName == v15 then
			total += 4
		end

		if childName == name then
			total += 8
		end

		local tier = (childName == v14 or childName == v15 or v23 or minValue2 < Codec.HI_REACH or minValue < Codec.CLOSE)
			and "hi"
			or minValue < Codec.MID_REACH and "mid"
			or "low"

		local v27 = childName == v14 or v23 and minValue2 < 40
		local ticks = ticksAt(v25, v26, v16[tier], v27 and v16.dense, v17, v18)
		local buf2 = buffer.create(#ticks * Codec.CHANNELS * 2)
		local v28 = table.create(60, 0)
		local v29 = table.create(15)
		local v30 = table.create(15)

		for i = 1, 15 do
			v30[i] = { i = 1 }
		end

		for k, v31 in ticks do
			local v32 = timeOf(v31) -- inferred equivalent call
			local cframe3 = sample(v30[1], v22, v32)
			local v36 = (k - 1) * Codec.CHANNELS
			local v37

			if cframe3 then
				v37 = inverse * cframe3
			else
				v37 = v29[1]
			end

			for i = 1, 15 do
				local v38 = v21[i]
				local v39

				if i == 1 then
					v39 = cframe3
				elseif v38 then
					v39 = sample(v30[i], v38, v32)
				end

				local v40

				if v39 then
					v40 = inverse * v39
				else
					v40 = v29[i] or v37
				end

				if not v40 then
					continue
				end

				v29[i] = v40

				if i == 1 then
					local position = v40.Position
					buffer.writei16(buf2, v36 * 2, q16(position.X * Codec.POS)) -- inferred equivalent call
					buffer.writei16(buf2, (v36 + 1) * 2, q16(position.Y * Codec.POS)) -- inferred equivalent call
					buffer.writei16(buf2, (v36 + 2) * 2, q16(position.Z * Codec.POS)) -- inferred equivalent call
				end

				local v41, v42, v43, v44 = quat(v40)
				local v45 = (i - 1) * 4

				if v41 * v28[v45 + 1] + v42 * v28[v45 + 2] + v43 * v28[v45 + 3] + v44 * v28[v45 + 4] < 0 then
					v41 = -v41
					v42 = -v42
					v43 = -v43
					v44 = -v44
				end

				local v46 = v45 + 1
				local v47 = v45 + 2
				local v48 = v45 + 3
				local v49 = v45 + 4
				v28[v46] = v41
				v28[v47] = v42
				v28[v48] = v43
				v28[v49] = v44
				local v50 = v36 + 3 + v45
				buffer.writei16(buf2, v50 * 2, q16(v41 * Codec.ROT)) -- inferred equivalent call
				buffer.writei16(buf2, (v50 + 1) * 2, q16(v42 * Codec.ROT)) -- inferred equivalent call
				buffer.writei16(buf2, (v50 + 2) * 2, q16(v43 * Codec.ROT)) -- inferred equivalent call
				buffer.writei16(buf2, (v50 + 3) * 2, q16(v44 * Codec.ROT)) -- inferred equivalent call
			end
		end

		local displayName2

		if childName == v14 or childName == v15 then
			local player = Players:FindFirstChild(childName)

			if player and player:IsA("Player") then
				displayName2 = player.DisplayName
			else
				displayName2 = model and model:GetAttribute("DisplayName")

				if type(displayName2) ~= "string" then
					displayName2 = nil
				end
			end
		end

		table.insert(v20, {
			owner = childName,
			model = model,
			flags = total,
			name = displayName2,
			ticks = ticks,
			data = buf2,
			tier = tier,
			dense = v27 and true or false,
			look = lookOf(model, v7[childName])
		})

		yield()
	end

	if #v20 == 0 then
		return nil, "no players"
	end

	table.sort(v20, function(a, b): boolean
		local v21 = bit32.band(a.flags, 2) == 0
			and (bit32.band(a.flags, 4) == 0 and (bit32.band(a.flags, 1) == 0 and 3 or 2) or 1)
			or 0
		local v22 = bit32.band(b.flags, 2) == 0
			and (bit32.band(b.flags, 4) == 0 and (bit32.band(b.flags, 1) == 0 and 3 or 2) or 1)
			or 0

		if v21 == v22 then
			return a.owner < b.owner
		end

		return v21 < v22
	end)
	local v21 = 3
	local v22 = nil
	local v23 = nil

	for k, net in data.nets do
		local magnitude = (net.cf.Position - cframe.Position).Magnitude

		if not (magnitude < v21) then
			continue
		end

		v22 = k
		v21 = magnitude
	end

	local rest

	if v22 then
		rest = data.nets[v22].g.rest
	end

	if v22 and rest then
		local v24 = { i = 1 }

		local nets = {}
		local v25 = nil
		local set = {}

		for i = 0, v4 - 1 do
			local net = around(frames, v24, timeOf(i)).nets[v22] -- inferred equivalent call

			if not (net and #net == #rest) then
				continue
			end

			nets[i] = net

			if v25 then
				continue
			end

			for j = 1, #rest, 7 do
				if (net[j] - rest[j]).Magnitude > Codec.NET_MOVE then
					v25 = i
					break
				end
			end
		end

		if v25 then
			local first = math.max(0, v25 - 3)

			for i = first, v4 - 1 do
				local v26 = nets[i]

				if not v26 then
					continue
				end

				for j = 1, #rest do
					if set[j] or not ((v26[j] - rest[j]).Magnitude > Codec.NET_MOVE) then
						continue
					end

					set[j] = true
				end
			end

			local moving = {}

			for i = 1, #rest do
				if set[i] then
					table.insert(moving, i)
				end
			end

			if #moving > 0 then
				v23 = {
					first = first,
					shapes = nets,
					rest = rest,
					moving = moving,
					knots = #rest
				}
			end
		end
	end

	yield()
	local flag = false
	local v24 = false
	local v25 = false
	local v26 = nil
	local v27 = 0

	for _, v28 in v20 do
		v25 = v28.look.kit and true or v25

		v24 = v28.look.arm and true or v24

		if v28.look.number then
			flag = true
		end
	end

	for _, v28 in Codec.TIERS do
		local v29 = writer(4096) -- inferred equivalent call
		room(v29, 1)
		buffer.writeu8(v29.buf, v29.at, 71)
		v29.at += 1
		room(v29, 1)
		buffer.writeu8(v29.buf, v29.at, 67)
		v29.at += 1
		local v30

		if flag then
			v30 = Codec.NUM_VERSION
		elseif v24 then
			v30 = Codec.ARM_VERSION
		else
			v30 = if v25 then Codec.KIT_VERSION else Codec.VERSION
		end

		wu8(v29, v30) -- inferred equivalent call
		wf32(v29, from - goal) -- inferred equivalent call
		wf32(v29, to - goal) -- inferred equivalent call
		wu8(v29, (data.strike and 1 or 0) + (data.pass and 2 or 0)) -- inferred equivalent call
		wf32(v29, not data.strike and 0 or data.strike - goal) -- inferred equivalent call
		wf32(v29, not data.pass and 0 or data.pass - goal) -- inferred equivalent call
		wu8(v29, v10 > 0 and 1 or 0) -- inferred equivalent call
		wu16(v29, v4) -- inferred equivalent call
		local v31 = v4 * 7

		wu8(v29, #v20) -- inferred equivalent call
		local v32 = {}

		for k, v34 in v20 do
			local v35 = v28[v34.tier]
			local v36 = {}
			local ticks = {}

			for k2, tick in v34.ticks do
				if not (k2 == 1 or k2 == #v34.ticks or tick % v35 == 0 or v34.dense and v28.dense and v17 <= tick and tick <= v18) then
					continue
				end

				table.insert(v36, k2 - 1)
				table.insert(ticks, tick)
			end

			v32[k] = v36
			v31 += #v36 * Codec.CHANNELS
			wu8(v29, v34.flags) -- inferred equivalent call
			wstr(v29, v34.name) -- inferred equivalent call
			wticks(v29, ticks)

			for i = 1, 15 do
				wrgb(v29, v34.look.colors[i])
			end

			wstr(v29, v34.look.expression) -- inferred equivalent call
			wu8(v29, #v34.look.worn) -- inferred equivalent call

			for _, v37 in v34.look.worn do
				wu8(v29, v2[v37.slot]) -- inferred equivalent call
				wstr(v29, v37.name) -- inferred equivalent call
				wrgb(v29, v37.color)
			end

			wstr(v29, v34.look.pattern) -- inferred equivalent call
			wrgb(v29, v34.look.patternColor)

			if v25 or v24 or flag then
				wstr(v29, v34.look.kit) -- inferred equivalent call
			end

			if v24 or flag then
				wstr(v29, v34.look.arm) -- inferred equivalent call
				wrgb(v29, v34.look.armColor)
			end

			if not flag then
				continue
			end

			wstr(v29, v34.look.number) -- inferred equivalent call
			wrgb(v29, v34.look.numberFill)
			wrgb(v29, v34.look.numberRing)
		end

		local v34 = {}

		if v23 then
			for i = v23.first, v4 - 1 do
				if ((i - v23.first) % v28.net == 0 or i == v4 - 1) and v23.shapes[i] then
					table.insert(v34, i)
				end
			end
		end

		if v23 and #v34 > 1 then
			room(v29, 1)
			buffer.writeu8(v29.buf, v29.at, 1)
			v29.at += 1

			wu16(v29, v23.knots) -- inferred equivalent call
			wticks(v29, v34)
			wu16(v29, #v23.moving) -- inferred equivalent call

			for _, v35 in v23.moving do
				wu16(v29, v35) -- inferred equivalent call
			end

			v31 += #v34 * #v23.moving * 3
		else
			room(v29, 1)
			buffer.writeu8(v29.buf, v29.at, 0)
			v29.at += 1
		end

		wu32(v29, v31) -- inferred equivalent call
		local v35 = { lo = buffer.create(v31), hi = buffer.create(v31), at = 0 }
		local v36 = table.create(v4)

		for i = 0, v4 - 1 do
			v36[i + 1] = i
		end

		emit(v35, buf, 7, v36)

		for k, v37 in v20 do
			emit(v35, v37.data, Codec.CHANNELS, v32[k])
		end

		if v23 and #v34 > 1 then
			local v37 = #v23.moving * 3
			local buf2 = buffer.create(#v34 * v37 * 2)

			for k, v38 in v34 do
				local shape = v23.shapes[v38]
				local v39 = (k - 1) * v37

				for k2, v40 in v23.moving do
					local v41 = (shape[v40] - v23.rest[v40]) * Codec.NET
					local v42 = v39 + (k2 - 1) * 3
					buffer.writei16(buf2, v42 * 2, q16(v41.X)) -- inferred equivalent call
					buffer.writei16(buf2, (v42 + 1) * 2, q16(v41.Y)) -- inferred equivalent call
					buffer.writei16(buf2, (v42 + 2) * 2, q16(v41.Z)) -- inferred equivalent call
				end
			end

			local v38 = table.create(#v34)

			for i = 1, #v34 do
				v38[i] = i - 1
			end

			emit(v35, buf2, v37, v38)
		end

		room(v29, v31 * 2)
		buffer.copy(v29.buf, v29.at, v35.lo, 0, v31)
		buffer.copy(v29.buf, v29.at + v31, v35.hi, 0, v31)
		v29.at += v31 * 2
		local buf2 = buffer.create(v29.at)
		buffer.copy(buf2, 0, v29.buf, 0, v29.at)
		yield()
		local compressBuffer = EncodingService:CompressBuffer(buf2, Enum.CompressionAlgorithm.Zstd, 9)
		v27 = buffer.len(compressBuffer)

		if v27 <= Clips.MAX_BYTES then
			v26 = compressBuffer
			break
		end

		yield()
	end

	if not v26 then
		return nil, "too big (" .. v27 .. " bytes)"
	end

	local v28 = nil
	local v29 = nil

	for _, v30 in v20 do
		if bit32.band(v30.flags, 2) == 0 then
			if bit32.band(v30.flags, 4) ~= 0 then
				v29 = v30
			end
		else
			v28 = v30
		end
	end

	return v26, {
		by = v28 and v28.name,
		assist = v29 and v29.name,
		me = v28 ~= nil and v28.owner == name,
		bodies = #v20
	}
end

function Codec.unpack(buf: buffer)
	local decompressedBufferSize = EncodingService:GetDecompressedBufferSize(buf, Enum.CompressionAlgorithm.Zstd)
	local v4 = decompressedBufferSize > 0 and decompressedBufferSize < 16777216
	assert(v4, "bad clip size")
	local decompressBuffer = EncodingService:DecompressBuffer(buf, Enum.CompressionAlgorithm.Zstd)
	local v5 = { buf = decompressBuffer, at = 0 }
	local v6 = ru8(v5) == 71 and ru8(v5) == 67 -- inferred equivalent call

	assert(v6, "not a clip")
	local v7 = ru8(v5) -- inferred equivalent call
	assert(
		v7 == Codec.VERSION or v7 == Codec.KIT_VERSION or v7 == Codec.ARM_VERSION or v7 == Codec.NUM_VERSION,
		"clip version " .. v7
	)
	local from = rf32(v5) -- inferred equivalent call
	local to = rf32(v5) -- inferred equivalent call
	local v8 = ru8(v5) -- inferred equivalent call
	local strike = rf32(v5) -- inferred equivalent call
	local pass = rf32(v5) -- inferred equivalent call
	local side = ru8(v5) == 1 and 1 or -1 -- inferred equivalent call
	local v9
	local ticks = ru16(v5) -- inferred equivalent call

	if ticks > 1 then
		v9 = ticks <= Codec.MAX_TICKS
	else
		v9 = false
	end

	assert(v9, "bad clip length")
	local v10 = ru8(v5) -- inferred equivalent call
	local v11 = { "Hair", "Hat", "Face" }
	local bodies = {}

	for _ = 1, v10 do
		local flags = ru8(v5) -- inferred equivalent call
		local name = rstr(v5) -- inferred equivalent call
		local ticks2 = rticks(v5)
		local v12 = #ticks2 > 0 and ticks2[#ticks2] < ticks
		assert(v12, "bad body ticks")
		local colors = table.create(15)

		for i = 1, 15 do
			colors[i] = rrgb(v5) -- inferred equivalent call
		end

		local expression = rstr(v5) -- inferred equivalent call
		local v13 = ru8(v5) -- inferred equivalent call
		local worn = {}

		for _ = 1, v13 do
			local v14 = ru8(v5) -- inferred equivalent call
			local name2 = rstr(v5) -- inferred equivalent call
			local color = rrgb(v5) -- inferred equivalent call

			if v11[v14] then
				table.insert(worn, { slot = v11[v14], name = name2, color = color })
			end
		end

		local pattern = rstr(v5) -- inferred equivalent call
		local patternColor = rrgb(v5) -- inferred equivalent call
		local kit

		if Codec.KIT_VERSION <= v7 then
			local v14 = ru8(v5) -- inferred equivalent call
			kit = buffer.readstring(v5.buf, v5.at, v14)
			v5.at += v14
		else
			kit = ""
		end

		local v14, armColor

		if Codec.ARM_VERSION <= v7 then
			local v15 = ru8(v5) -- inferred equivalent call
			v14 = buffer.readstring(v5.buf, v5.at, v15)
			v5.at += v15

			armColor = rrgb(v5) -- inferred equivalent call
		else
			v14 = ""
		end

		local v15, numberFill, numberRing

		if Codec.NUM_VERSION <= v7 then
			local v16 = ru8(v5) -- inferred equivalent call
			v15 = buffer.readstring(v5.buf, v5.at, v16)
			v5.at += v16

			numberFill = rrgb(v5) -- inferred equivalent call
			numberRing = rrgb(v5) -- inferred equivalent call
		else
			v15 = ""
		end

		if name == "" then
			name = nil
		end

		local v16 = {
			flags = flags,
			name = name,
			ticks = ticks2,
			data = buffer.create(0),
			look = 0
		}

		if expression == "" then
			expression = nil
		end

		if pattern == "" then
			pattern = nil
		end

		if kit == "" then
			kit = nil
		end

		local arm

		if v14 ~= "" then
			arm = v14
		end

		if v14 == "" then
			armColor = nil
		end

		local number

		if v15 ~= "" then
			number = v15
		end

		if v15 == "" then
			numberFill = nil
		end

		if v15 == "" then
			numberRing = nil
		end

		v16.look = {
			colors = colors,
			expression = expression,
			worn = worn,
			pattern = pattern,
			patternColor = patternColor,
			kit = kit,
			arm = arm,
			armColor = armColor,
			number = number,
			numberFill = numberFill,
			numberRing = numberRing
		}
		table.insert(bodies, v16)
	end

	local net

	if ru8(v5) == 1 then -- inferred equivalent call
		local knots = ru16(v5) -- inferred equivalent call
		local ticks2 = rticks(v5)
		local moving = table.create(0)
		local v12 = ru16(v5) -- inferred equivalent call

		for _ = 1, v12 do
			local v13
			local v14 = ru16(v5) -- inferred equivalent call

			if v14 >= 1 then
				v13 = v14 <= knots
			else
				v13 = false
			end

			assert(v13, "bad knot")
			table.insert(moving, v14)
		end

		net = { knots = knots, ticks = ticks2, moving = moving, data = buffer.create(0) }
	end

	local v12 = ru32(v5) -- inferred equivalent call
	local v13 = ticks * 7

	for _, v14 in bodies do
		v13 += #v14.ticks * Codec.CHANNELS
	end

	if net then
		v13 += #net.ticks * #net.moving * 3
	end

	local v14 = v12 == v13 and v5.at + v12 * 2 <= buffer.len(decompressBuffer)
	assert(v14, "bad clip data")
	local buf2 = buffer.create(v12)
	local buf3 = buffer.create(v12)
	buffer.copy(buf2, 0, decompressBuffer, v5.at, v12)
	buffer.copy(buf3, 0, decompressBuffer, v5.at + v12, v12)
	local v15 = { lo = buf2, hi = buf3, at = 0 }
	local buf4 = buffer.create(ticks * 7 * 2)
	read(v15, buf4, 7, ticks)

	for _, v16 in bodies do
		v16.data = buffer.create(#v16.ticks * Codec.CHANNELS * 2)
		read(v15, v16.data, Codec.CHANNELS, #v16.ticks)
	end

	if net then
		net.data = buffer.create(#net.ticks * #net.moving * 3 * 2)
		read(v15, net.data, #net.moving * 3, #net.ticks)
	end

	if bit32.band(v8, 1) == 0 then
		strike = nil
	end

	if bit32.band(v8, 2) == 0 then
		pass = nil
	end

	return {
		from = from,
		to = to,
		strike = strike,
		pass = pass,
		side = side,
		ticks = ticks,
		ball = buf4,
		bodies = bodies,
		net = net
	}
end

return Codec