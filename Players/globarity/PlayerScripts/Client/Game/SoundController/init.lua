local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local Kick = require(Game:WaitForChild("Kick"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local NetGeometry = require(Game:WaitForChild("SoccerNet"):WaitForChild("NetGeometry"))
local Config = require(script:WaitForChild("Config"))

local Rules = Dribble.Rules
local closestOnBox = Dribble.Contacts.closestOnBox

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
local v4 = { "LeftFoot", "RightFoot", "LeftShin", "RightShin" }

local v5 = { Root = true, Collider = true }

local HALF_WIDTH = NetGeometry.HALF_WIDTH
local top = NetGeometry.TOP
local DEPTH_TOP = NetGeometry.DEPTH_TOP
local DEPTH_BOTTOM = NetGeometry.DEPTH_BOTTOM
local vector3 = Vector3.new(DEPTH_TOP - DEPTH_BOTTOM, top, 0)
local magnitude = vector3.Magnitude
local v6 = Vector3.new(top, DEPTH_BOTTOM - DEPTH_TOP, 0) / magnitude

local SoundController = {}

local v7 = {}
local v8 = nil

local v9 = {}

local v10 = {}

local v11 = nil

local v12 = ""
local v13 = Vector3.new(0, 0, 0)
local v14 = 0
local lastTime = -1e999

local v15 = nil
local v16 = {}

local v17 = nil

local object = setmetatable({}, { __mode = "k" })

local v18 = {}

local function now() -- 3 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function debugOn(): boolean -- 2 equivalent calls inferred from this helper
	return Config.Debug == true or workspace:GetAttribute("SoundDebug") == true
end

local function characterById(p: number)
	if p == 0 then
		return nil
	end

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and model:GetAttribute(Rules.ATTR_CHARACTER_ID) == p then
			return model
		end
	end

	return nil
end

local function loudness(sound, p: number) -- 1 equivalent call inferred from this helper
	local v19 = math.clamp((p - sound.Soft) / math.max(sound.Hard - sound.Soft, 0.001), 0, 1)
	return sound.MinVolume + (1 - sound.MinVolume) * v19 ^ sound.Curve
end

local function play(name: string, position: Vector3, p: number, value: number?, p2: string?, value2: number?)
	local sound = Config.Sounds[name]
	local v19 = v7[name]
	local parent = v8

	if not sound or not v19 or #v19 == 0 or not parent or p < sound.Soft then
		return
	end

	local cuts = sound.Cuts
	local v20 = (value2 or 1) - 1
	local v21

	if cuts then
		v21 = #cuts
	else
		v21 = #v19
	end

	local v22 = v20 % v21 + 1
	local v23

	if cuts then
		v23 = v19[1]
	else
		v23 = v19[v22]
	end

	local v24

	if cuts then
		v24 = cuts[v22]
	end

	local now2 = os.clock()

	for i = #v10, 1, -1 do
		local v25 = v10[i]

		if now2 - v25.at > v25.gap then
			table.remove(v10, i)
		elseif v25.name == name and (v25.pos - position).Magnitude < Config.RepeatDistance then
			return
		end
	end

	table.insert(v10, {
		name = name,
		at = now2,
		pos = position,
		gap = sound.RepeatGap or Config.RepeatGap
	})
	local v25 = sound.Levels and sound.Levels[v22] or 1
	local volume = Config.MasterVolume * sound.Volume * v25 * loudness(sound, p) * (value or 1) -- inferred equivalent call

	local v26 = table.remove(v9)
	local parent2 = v26 or Instance.new("Attachment")
	parent2.Name = name
	parent2.Position = position
	local clone = v23:Clone()
	clone.Volume = volume
	clone.PlaybackSpeed = 1 + (math.random() * 2 - 1) * (sound.PitchJitter or 0)

	if v24 then
		clone.PlaybackRegion = NumberRange.new(v24[1], v24[1] + v24[2])
		clone.TimePosition = v24[1]
	else
		clone.TimePosition = sound.Start
	end

	clone.Parent = parent2
	local audioEmitter = Instance.new("AudioEmitter")
	audioEmitter:SetDistanceAttenuation(Config.Falloff[sound.Falloff or "Ball"])
	audioEmitter.Parent = parent2
	local wire = Instance.new("Wire")
	wire.SourceInstance = clone
	wire.TargetInstance = audioEmitter
	wire.Parent = parent2

	if not v26 then
		parent2.Parent = parent
	end

	clone:Play()
	local v27

	if v24 then
		v27 = v24[2]
	else
		v27 = (not (v23.TimeLength > 0) and 2 or v23.TimeLength) - sound.Start
	end

	task.delay(math.max(v27, 0.1) / clone.PlaybackSpeed + 0.2, function()
		wire:Destroy()
		audioEmitter:Destroy()
		clone:Destroy()

		if parent2.Parent == parent then
			parent2.Name = "Spare"
			table.insert(v9, parent2)
		end
	end)

	if debugOn() then -- inferred equivalent call
		print(string.format(
			"[Sound] %s %.2f (strength %.1f) at %.1f %.1f %.1f, %.3f%s",
			name,
			volume,
			p,
			position.X,
			position.Y,
			position.Z,
			now(), -- inferred equivalent call
			not p2 and "" or " " .. p2
		))
	end
end

local function gapTo(instance, childName: string, vector3_2: Vector3) -- 2 equivalent calls inferred from this helper
	local part = instance:FindFirstChild(childName)

	if part and part:IsA("BasePart") then
		return (vector3_2 - closestOnBox(part.CFrame, part.Size, vector3_2)).Magnitude - BALL_RADIUS
	end

	return 1e999
end

local function bodyGap(instance, pos: Vector3)
	local minValue = 1e999

	for _, part in instance:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			minValue = math.min(minValue, (pos - closestOnBox(part.CFrame, part.Size, pos)).Magnitude - BALL_RADIUS)
		end
	end

	return minValue
end

local function kickOf(data, _, instance)
	local decoded = Kick.Flight.decode(instance:GetAttribute(Kick.Rules.ATTR_FLIGHT))
	local v19 = decoded
		and decoded.by == data.by
		and math.abs(decoded.t - data.t) < 0.03
		and Kick.Rules.family(decoded.family)

	if v19 then
		return v19
	end

	if data.kind == "mine" and v11 and math.abs(os.clock() - v11.strike) < 0.25 then
		return v11.family
	end

	return nil
end

local function watchOwnKick()
	local character = Players.LocalPlayer and Players.LocalPlayer.Character

	if not (character and v2) then
		return
	end

	local success, result = pcall(function()
		local animator = v2.getAnimator(character)
		return animator and animator.kick
	end)

	if
		success
		and type(result) == "table"
		and not result.hold
		and type(result.at) == "number"
		and type(result.family) == "table"
	then
		v11 = {
			family = result.family,
			strike = os.clock() + result.at
		}
	elseif success and result == nil and v11 and os.clock() < v11.strike - 0.1 then
		v11 = nil
	end
end

local function headerAt(instance, pos: Vector3): (boolean, boolean)
	if not instance then
		return false, false
	end

	local v19 = gapTo(instance, "Head", pos) -- inferred equivalent call

	if Config.HeadReach < v19 then
		return false, false
	end

	for _, v20 in v4 do
		if gapTo(instance, v20, pos) < v19 then -- inferred equivalent call
			return false, false
		end
	end

	local head = instance:FindFirstChild("Head")
	local v20 = World.get().groundY - BALL_RADIUS
	return true, head.Position.Y - v20 > Config.JumpHeadHeight
end

local function woodwork(vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: string): boolean
	for _, frame in World.get().frames do
		if frame.IS_GOAL_FRAME and frame:gap(vector3_2) <= BALL_RADIUS + 0.1 then
			if vector3_3.Magnitude >= Config.WoodworkMinSpeed then
				play("Woodwork", vector3_2, (vector3_4 - vector3_3).Magnitude, nil, p)
			end

			return true
		end
	end

	return false
end

local function targetWall(vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: string): boolean
	for _, frame in World.get().frames do
		if frame.wallGap and frame:wallGap(vector3_2) <= BALL_RADIUS + 0.1 then
			if vector3_3.Magnitude >= Config.WallMinSpeed then
				play("Wall", vector3_2, (vector3_4 - vector3_3).Magnitude, nil, p)
			end

			return true
		end
	end

	return false
end

local function controlling(p: number, magnitude2: number): boolean
	local now2 = os.clock()
	local v19 = v18[p]

	if
		v19
		and now2 - v19.last <= Config.ControlGap
		and now2 - v19.first <= Config.ControlSpan
		and magnitude2 < v19.strength * Config.ControlLouder
	then
		v19.last = now2
		return true
	end

	for k, v20 in v18 do
		if now2 - v20.last > Config.ControlSpan then
			v18[k] = nil
		end
	end

	v18[p] = { first = now2, last = now2, strength = magnitude2 }
	return false
end

local function offBody(instance, data): boolean
	if typeof(data.spin) == "Vector3" and data.spin.Magnitude < 0.001 then
		return true
	end

	local v19 = 1e999
	local name = nil

	for _, part in instance:GetChildren() do
		if not part:IsA("BasePart") or v5[part.Name] then
			continue
		end

		local magnitude2 = (data.pos - closestOnBox(part.CFrame, part.Size, data.pos)).Magnitude

		if not (magnitude2 < v19) then
			continue
		end

		name = part.Name
		v19 = magnitude2
	end

	return name ~= nil and not table.find(v4, name)
end

local function contact(data, freeState: Vector3, vector3_2: Vector3, ball)
	if v3[data.kind] or data.kind == "guess" and data.vel.Magnitude < 0.001 then
		return
	end

	local magnitude2 = (data.vel - vector3_2).Magnitude
	local v19 = type(data.by) ~= "number" and 0 or data.by
	local v20 = characterById(v19)
	local v21 = string.format("%s by %d", tostring(data.kind), v19)

	if data.kind == "hit" or data.kind == "mine" and not (v20 and bodyGap(v20, data.pos) < Config.BodyReach) then
		if not targetWall(data.pos, vector3_2, data.vel, v21) then
			woodwork(data.pos, vector3_2, data.vel, v21)
		end
	else
		local v22 = kickOf(data, v20, ball)

		if v22 then
			v18[v19] = nil
			local v23 = v21 .. " " .. tostring(v22.name)

			if v22.header and not v22.bicycle then
				play(
					(v22.jump == "one" or v22.jump == "two") and "JumpHeader" or "GroundHeader",
					freeState,
					magnitude2,
					nil,
					v23
				)
			else
				play("Kick", freeState, magnitude2, nil, v23)
			end
		elseif v20 and v20:GetAttribute("Role") == "Goalkeeper" and v20:GetAttribute("BodyState") == "Diving" then
			play("Save", freeState, magnitude2, nil, v21)
		elseif controlling(v19, magnitude2) then
			if debugOn() then -- inferred equivalent call
				print(string.format("[Sound] - (strength %.1f, %s: the same control as just sounded)", magnitude2, v21))
			end
		else
			local v23, v24 = headerAt(v20, data.pos)

			if v23 then
				play(v24 and "JumpHeader" or "GroundHeader", freeState, magnitude2, nil, v21 .. " head")
			elseif
				data.kind == "body"
				or (data.kind == "mine" or data.kind == "guess") and v20 ~= nil and offBody(v20, data)
			then
				play("Touch", freeState, magnitude2, nil, v21)
			else
				play("Kick", freeState, magnitude2, nil, v21)
			end
		end
	end
end

local function sounded(p): boolean
	for _, v19 in v16 do
		if math.abs(v19.t - p.t) < 0.03 and (v19.pos - p.pos).Magnitude < 1 then
			return true
		end
	end

	return false
end

local function corner(freeSample: Vector3, vector3_2: Vector3, vector3_3: Vector3, groundY: number)
	local v19 = vector3_3 - vector3_2

	if freeSample.Y <= groundY + 0.05 and vector3_2.Y < 0 and v19.Y > 0 then
		play("Bounce", freeSample, -vector3_2.Y, nil, "bounce")
	elseif not targetWall(freeSample, vector3_2, vector3_3, "wall") then
		woodwork(freeSample, vector3_2, vector3_3, "frame")
	end
end

local function panelAt(i: number, vector3_2: Vector3)
	if i <= 2 then
		local v19 = i == 1 and 1 or -1
		local v20 = DEPTH_BOTTOM + (DEPTH_TOP - DEPTH_BOTTOM) * math.clamp(vector3_2.Y / top, 0, 1)
		return
			vector3_2.Z * v19 - HALF_WIDTH,
			Vector3.new(0, 0, v19),
			vector3_2.X > 0 and vector3_2.X < v20 and vector3_2.Y > 0 and vector3_2.Y < top
	elseif i == 3 then
		local vector = vector3_2 - Vector3.new(DEPTH_BOTTOM, 0, 0)
		local v19 = vector:Dot(vector3) / magnitude
		return vector:Dot(v6), v6, v19 > 0 and v19 < magnitude and math.abs(vector3_2.Z) < HALF_WIDTH
	else
		return
			vector3_2.Y - top,
			Vector3.new(0, 1, 0),
			vector3_2.X > 0 and vector3_2.X < DEPTH_TOP and math.abs(vector3_2.Z) < HALF_WIDTH
	end
end

local function nets(vector3_2: Vector3, freeSample: Vector3, vector3_3: Vector3, p: number, p2)
	if freeSample.Y - p2.groundY < Config.NetMinHeight then
		return
	end

	for _, body in p2.bodies do
		local sim = body.sim
		local cf = sim and sim.cf
		local scale = sim and sim.scale

		if typeof(cf) ~= "CFrame" or type(scale) ~= "number" or scale <= 0 then
			continue
		end

		local v19 = cf:PointToObjectSpace(freeSample) / scale
		local v20 = BALL_RADIUS / scale

		if v19.X < -v20 - 1 then
			continue
		end

		local x = v19.X

		if DEPTH_BOTTOM + v20 + 1 < x then
			continue
		end

		local y = v19.Y

		if top + v20 + 1 < y then
			continue
		end

		local z = math.abs(v19.Z)

		if HALF_WIDTH + v20 + 1 < z then
			continue
		end

		local v21 = cf:PointToObjectSpace(vector3_2) / scale

		for i = 1, 4 do
			local v22 = panelAt(i, v21)
			local v23, v24, v25 = panelAt(i, v19)
			local v26

			if v22 < -v20 then
				v26 = -v20 <= v23
			else
				v26 = false
			end

			local v27

			if v20 < v22 then
				v27 = v23 <= v20
			else
				v27 = false
			end

			if v25 and (v26 or v27) then
				local dot = cf:VectorToObjectSpace(vector3_3):Dot(v24)

				if not v26 then
					dot = -dot
				end

				if not (Config.NetMinSpeed <= dot and p - (object[sim] or -1e999) > Config.NetGap) then
					return
				end

				object[sim] = p
				local v28

				if i == 3 then
					v28 = 1
				elseif i == 4 then
					v28 = Config.NetRoofScale
				else
					v28 = Config.NetSideScale
				end

				play("Net", freeSample, dot, v28, i == 3 and "back" or i == 4 and "roof" or "side")

				return
			end
		end
	end
end

local function scan(p: number, p2: number)
	local v19 = World.get()

	local v20, v21 = v.freeSample(p)

	while p < p2 - 1e-6 do
		local v22 = math.min(p + 1 / 240, p2)
		local freeSample, v23 = v.freeSample(v22)
		local magnitude2 = (v23 - v21).Magnitude

		if (v22 - p) * 120 + 1.5 < magnitude2 then
			local v24 = v23
			local v25 = v22

			for _ = 1, 9 do
				local midpoint = (p + v25) / 2
				local _, v26 = v.freeSample(midpoint)

				if (v26 - v21).Magnitude >= (v24 - v26).Magnitude then
					v24 = v26
					v25 = midpoint
				else
					v21 = v26
					p = midpoint
				end
			end

			local freeSample2, v26 = v.freeSample(p - 0.00001)
			local _, v27 = v.freeSample(v25 + 0.00001)
			local magnitude3 = (v27 - v26).Magnitude

			if magnitude3 >= 1.5 and 0.6 * magnitude2 <= magnitude3 then
				corner(freeSample2, v26, v27, v19.groundY)
			end
		end

		nets(v20, freeSample, v23, v22, v19)
		v20 = freeSample
		v21 = v23
		p = v22
	end
end

local v19 = { "LeftFoot", "RightFoot" }

local object2 = setmetatable({}, { __mode = "k" })

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.RespectCanCollide = true
local v20 = nil

local function soleHeight(instance, p: number)
	local cframe = instance.CFrame
	local v21 = instance.Size * 0.5
	return cframe.Position.Y - math.abs(cframe.XVector.Y) * v21.X - math.abs(cframe.YVector.Y) * v21.Y - math.abs(cframe.ZVector.Y) * v21.Z - p
end

local function floorBelow(origin: Vector3, p: number, p2)
	if v20 ~= p2 then
		v20 = p2
		raycastParams.FilterDescendantsInstances = { p2 }
	end

	local raycastResult = workspace:Raycast(origin, Vector3.new(0, -p, 0), raycastParams)
	return if raycastResult then raycastResult.Position.Y else nil
end

local function footsteps(p: number)
	if not Config.Footsteps then
		return
	end

	local v21 = World.get().groundY - BALL_RADIUS
	local child = workspace:FindFirstChild(Config.Lobby)
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	local pelvis = character and character:FindFirstChild("Pelvis")

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		local pelvis2 = model:FindFirstChild("Pelvis")

		if not (model:IsA("Model") and pelvis2 and pelvis2:IsA("BasePart") and model:IsDescendantOf(workspace)) then
			continue
		end

		local v22 = object2[model]

		if not v22 then
			v22 = {
				up = {},
				pelvis = nil,
				speed = 0,
				n = 0,
				lobby = false,
				lobbyAt = -1e999
			}
			object2[model] = v22
		end

		local position = pelvis2.Position

		if v22.pelvis and p > 0 then
			local v23 = Vector3.new(position.X - v22.pelvis.X, 0, position.Z - v22.pelvis.Z).Magnitude / p

			if v23 <= 120 then
				v22.speed += (v23 - v22.speed) * math.min(p / 0.2, 1)
			end
		end

		v22.pelvis = position
		local bodyState = model:GetAttribute("BodyState")
		local v23 = bodyState == nil or bodyState == "Animated"
		local v24

		if model == character then
			v24 = true
		elseif pelvis == nil then
			v24 = false
		else
			v24 = pelvis:IsA("BasePart") and (position - pelvis.Position).Magnitude <= Config.StepRange
		end

		local v25

		if child and v24 then
			local now2 = os.clock()

			if now2 - v22.lobbyAt >= 0.25 then
				v22.lobbyAt = now2

				if v20 ~= child then
					v20 = child
					raycastParams.FilterDescendantsInstances = { child }
				end

				local raycastResult = workspace:Raycast(position, Vector3.new(0, -10, 0), raycastParams)
				local v26

				if raycastResult then
					v26 = raycastResult.Position.Y
				end

				v22.lobby = v26 ~= nil
			end

			v25 = v22.lobby
		else
			v25 = false
		end

		for _, childName in v19 do
			local part = model:FindFirstChild(childName)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			local y

			if child and v25 then
				local v26 = part.Position + Vector3.new(0, 1, 0)

				if v20 ~= child then
					v20 = child
					raycastParams.FilterDescendantsInstances = { child }
				end

				local raycastResult = workspace:Raycast(v26, Vector3.new(0, -4, 0), raycastParams)

				if raycastResult then
					y = raycastResult.Position.Y
				end
			end

			local cframe = part.CFrame
			local v26 = part.Size * 0.5
			local v27 = cframe.Position.Y - math.abs(cframe.XVector.Y) * v26.X - math.abs(cframe.YVector.Y) * v26.Y - math.abs(cframe.ZVector.Y) * v26.Z - (y or v21)

			if Config.StepLift < v27 then
				v22.up[childName] = true
			elseif v22.up[childName] and v27 <= Config.StepPlant then
				v22.up[childName] = false

				if v23 and v24 then
					v22.n += 1
					local position2 = part.Position

					if y then
						play("LobbyStep", Vector3.new(position2.X, y, position2.Z), v22.speed, nil, "lobby step", v22.n)
					else
						play("Step", Vector3.new(position2.X, v21, position2.Z), v22.speed, nil, "step", v22.n)
					end
				end
			end
		end
	end
end

local function step(p: number)
	watchOwnKick()
	footsteps(p)
	local ball = v.getBall()

	if not ball then
		return
	end

	local source = v.getSource()
	local freeState, v21 = v.freeState()

	if not freeState then
		return
	end

	local attribute = ball:GetAttribute(Rules.ATTR_POSSESSOR)
	local v22 = type(attribute) ~= "number" and 0 or attribute

	local freeSim, v23, v24 = v.freeSim()

	if freeSim and v24 then
		local v25 = math.min(now() - v23, freeSim.t) -- inferred equivalent call

		if v24 ~= v15 then
			v15 = v24

			if v24.n == 0 and now() - v24.t < 1.5 and not sounded(v24) then -- inferred equivalent call
				contact(v24, freeState, v13, ball)
				lastTime = os.clock()
				table.insert(v16, { t = v24.t, pos = v24.pos })

				if #v16 > 4 then
					table.remove(v16, 1)
				end

				v17 = math.max(v24.t, v25 - p)
			end
		end

		local v26 = v17 or v25

		if v26 < v25 then
			scan(math.max(v26, v25 - 0.5), v25)
			v17 = v25
		elseif not v17 then
			v17 = v25
		end
	else
		v17 = nil
	end

	local v25 = source == "local" or source == "remote"

	if Config.DribbleTouches and v25 and os.clock() - lastTime > Config.TouchGap then
		local v26 = v12 == "free" or v12 == "released" or v12 == "hold"

		if v12 == source and v22 == v14 or v26 then
			local magnitude2 = (v21 - v13).Magnitude

			if Config.TouchMinChange <= magnitude2 then
				lastTime = os.clock()
				play("Touch", freeState, magnitude2, nil, v26 and "taken" or "dribble")
			end
		end
	end

	v12 = source
	v13 = v21
	v14 = v22
end

function SoundController.OnStart()
	local BallView = require((script.Parent:WaitForChild("BallView")))
	v = BallView
	local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
	v2 = MannequinClient

	local gameSounds = Instance.new("Folder")
	gameSounds.Name = "GameSounds"
	gameSounds.Archivable = false
	local recordings = Instance.new("Folder")
	recordings.Name = "Recordings"
	recordings.Parent = gameSounds

	for k, sound in Config.Sounds do
		local v21 = {}

		for k2, v22 in sound.Ids or { sound.Id } do
			local audioPlayer = Instance.new("AudioPlayer")
			local name

			if k2 > 1 then
				name = k .. k2
			else
				name = k
			end

			audioPlayer.Name = name
			audioPlayer.Asset = "rbxassetid://" .. tostring(v22)
			audioPlayer.Parent = recordings
			table.insert(v21, audioPlayer)
		end

		v7[k] = v21
	end

	local emitters = Instance.new("Part")
	emitters.Name = "Emitters"
	emitters.Anchored = true
	emitters.CanCollide = false
	emitters.CanQuery = false
	emitters.CanTouch = false
	emitters.CastShadow = false
	emitters.Transparency = 1
	emitters.Size = Vector3.new(0.2, 0.2, 0.2)

	emitters.CFrame = CFrame.identity

	for _ = 1, 24 do
		local spare = Instance.new("Attachment")
		spare.Name = "Spare"
		spare.Parent = emitters
		table.insert(v9, spare)
	end

	emitters.Parent = gameSounds
	v8 = emitters
	gameSounds.Parent = workspace

	RunService:BindToRenderStep("GameSounds", Enum.RenderPriority.Camera.Value - 2, step)
end

return SoundController