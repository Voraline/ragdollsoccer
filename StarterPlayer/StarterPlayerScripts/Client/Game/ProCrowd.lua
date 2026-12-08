local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))

local LocalPlayer = Players.LocalPlayer

local config2 = {
	Volume = 1,
	SteadyAttack = 0.1,
	SteadyRelease = 0.6,
	Bed = {
		Id = 9112780027,
		Volume = 0.7,
		Steady = { Threshold = -28.9, Ratio = 6, Makeup = 5.2 }
	},
	Excite = {
		Id = 9112766203,
		Volume = 0.75,
		Loop = { 1.5, 73 }
	},
	Murmur = {
		Id = 9112766543,
		Volume = 2.4,
		Steady = { Threshold = -43.6, Ratio = 6, Makeup = 7.6 }
	},
	Stands = {
		Id = 9112766533,
		Volume = 2.5,
		Steady = { Threshold = -44, Ratio = 6, Makeup = 7.7 },
		Out = 84,
		Up = 30,
		Corner = 40,
		Falloff = {
			[0] = 1,
			[50] = 1,
			[120] = 0.5,
			[250] = 0.18,
			[420] = 0
		},
		Even = 0.95,
		Hold = { 0.6, 1.4 }
	},
	Levels = {
		Off = { Bed = 0.55, Stands = 0.55, Murmur = 0.7 },
		Play = { Bed = 1, Stands = 1, Murmur = 0 },
		Dead = { Bed = 1, Stands = 1, Murmur = 0 },
		Restart = { Bed = 1, Stands = 1, Murmur = 0 },
		Review = { Bed = 0.45, Stands = 0.45, Murmur = 1 },
		HalfTime = { Bed = 0.5, Stands = 0.5, Murmur = 0.9 },
		FullTime = { Bed = 0.75, Stands = 0.75, Murmur = 0.5 },
		Shootout = { Bed = 0.5, Stands = 0.5, Murmur = 0.4 },
		Penalty = { Bed = 0.35, Stands = 0.35, Murmur = 0.3 }
	},
	LevelRate = 0.5,
	GoalAfterglow = 9,
	AfterglowPower = 1.5,
	Reactions = {
		GoalBurst = {
			Clips = {
				{ Id = 9120974125, Start = 9.4, Length = 5.85, Level = 0.34 },
				{ Id = 9120974365, Start = 1.1, Length = 4.95, Level = 0.38 },
				{ Id = 9120974507, Start = 0.65, Length = 2.65, Level = 0.38 },
				{ Id = 9120974700, Start = 0.55, Length = 3.37, Level = 0.45 }
			},
			Volume = 2.5,
			FadeIn = 0.25,
			FadeOut = 2,
			Delay = 0.12,
			Cuts = { "Ooh", "Groan", "Gasp", "Cheer", "Jeer" },
			PitchJitter = 0.03
		},
		Goal = {
			Clips = {
				{ Id = 1847279317, Start = 1, Length = 15, Level = 0.37 },
				{ Id = 1847279315, Start = 0.9, Length = 14, Level = 0.33 },
				{ Id = 1847279359, Start = 1, Length = 15.5, Level = 0.31 }
			},
			Volume = 1.3,
			FadeIn = 0.4,
			FadeOut = 4,
			Delay = 0.12,
			Cuts = { "Ooh", "Groan", "Gasp", "Cheer", "Jeer" },
			PitchJitter = 0.02
		},
		Ooh = {
			Clips = {
				{ Id = 9114010375, Start = 0.22, Length = 3.4, Level = 2.09 },
				{ Id = 9114010280, Start = 0.05, Length = 3.4, Level = 3 },
				{ Id = 9114010229, Start = 0.33, Length = 3.4, Level = 2.05 },
				{ Id = 9114010279, Start = 0.75, Length = 3.4, Level = 2.19 }
			},
			Volume = 1,
			FadeIn = 0.04,
			FadeOut = 1.6,
			Delay = 0,
			Gap = 1.5,
			Cuts = { "Groan", "Gasp" },
			PitchJitter = 0.04
		},
		Groan = {
			Clips = {
				{ Id = 9114010375, Start = 0.25, Length = 4.3, Level = 2.09 },
				{ Id = 9114010280, Start = 0, Length = 4.4, Level = 3 },
				{ Id = 9114010229, Start = 0.3, Length = 5, Level = 2.05 },
				{ Id = 9114010279, Start = 0.6, Length = 4.9, Level = 2.19 }
			},
			Volume = 0.75,
			FadeIn = 0.12,
			FadeOut = 1.5,
			Delay = 0.2,
			Gap = 1.5,
			PitchJitter = 0.04
		},
		Gasp = {
			Clips = {
				{ Id = 9114010375, Start = 0.22, Length = 1.9, Level = 2.09 },
				{ Id = 9114010229, Start = 0.33, Length = 1.9, Level = 2.05 },
				{ Id = 9114010279, Start = 0.75, Length = 1.9, Level = 2.19 }
			},
			Volume = 0.6,
			FadeIn = 0.04,
			FadeOut = 1,
			Delay = 0.1,
			Gap = 1.5,
			PitchJitter = 0.06
		},
		Jeer = {
			Clips = {
				{ Id = 9120974911, Start = 0.05, Length = 3.9, Level = 0.38 },
				{ Id = 9120974976, Start = 0.3, Length = 5.5, Level = 0.4 },
				{ Id = 9120974976, Start = 7, Length = 6.2, Level = 0.35 }
			},
			Volume = 0.8,
			FadeIn = 0.3,
			FadeOut = 1.5,
			Delay = 0.3,
			Gap = 2,
			PitchJitter = 0.03
		},
		Cheer = {
			Clips = {
				{ Id = 9120973900, Start = 0.3, Length = 4.5, Level = 0.51 },
				{ Id = 9120973904, Start = 2.4, Length = 4.5, Level = 0.55 },
				{ Id = 9120973900, Start = 8.7, Length = 4.5, Level = 0.24 },
				{ Id = 9120973904, Start = 12.8, Length = 3.8, Level = 0.46 }
			},
			Volume = 0.8,
			FadeIn = 0.1,
			FadeOut = 1.5,
			Delay = 0.2,
			Gap = 1.5,
			PitchJitter = 0.03
		},
		Applause = {
			Clips = {
				{ Id = 9112766176, Start = 10, Length = 7, Level = 1.02 },
				{ Id = 9112779476, Start = 5, Length = 8, Level = 0.85 }
			},
			Volume = 0.75,
			FadeIn = 0.8,
			FadeOut = 3,
			Delay = 0.4,
			Gap = 3,
			PitchJitter = 0.02
		}
	},
	Shouts = {
		Clips = {
			{ Id = 9120683420, Start = 0.08, Length = 1, Level = 1.15 },
			{ Id = 9120684093, Start = 0.08, Length = 1.35, Level = 2.81 },
			{ Id = 9125997043, Start = 0.05, Length = 1.6, Level = 1.72 },
			{ Id = 9125997045, Start = 0.1, Length = 2, Level = 1.64 },
			{ Id = 9119564320, Start = 0.1, Length = 2, Level = 1.68 }
		},
		Volume = 0.3,
		Every = { 7, 16 }
	},
	ShotSpeed = 60,
	ShotRange = 90,
	ShotWide = 16,
	ShotTime = 2.5,
	BallGravity = 46,
	TurnMin = 14,
	FrameReach = 1.2,
	KeeperReach = 8,
	BodyReach = 4.5,
	NearMiss = 6,
	GoalConfirm = 1.6,
	ShotGap = 1.2,
	Debug = false
}
local ProCrowd = {}
ProCrowd.Config = config2
local v = nil
local v2 = nil
local v3 = nil
local v4 = 0.84

local v5 = nil
local proCrowd = nil
local recordings = nil
local v6 = {}
local master = nil
local reactions = nil

local layersByName = {}
local v7 = {}
local v8 = {}
local v9 = 1
local v10 = 0

local v11 = {}
local nows = {}
local v12 = {}

local v13 = 1
local v14 = -1e999
local v15 = 1

local v16 = nil
local v17 = Vector3.new(0, 0, 0)

local v18 = nil
local v19 = -1e999

local v20 = 0
local v21 = nil

local lastTime = -1e999
local v22 = nil

local function v23(): boolean
	return false
end

local v24 = false

local function debugOn(): boolean -- 3 equivalent calls inferred from this helper
	return config2.Debug == true or workspace:GetAttribute("CrowdDebug") == true
end

local function slider() -- 2 equivalent calls inferred from this helper
	local masterVolume = v3 and v3.MasterVolume

	if type(masterVolume) == "number" then
		return (math.clamp(masterVolume, 0, 1))
	end

	return 1
end

local function phase() -- 8 equivalent calls inferred from this helper
	local phase2 = v5:GetAttribute("Phase")
	return if type(phase2) == "string" then phase2 else "Off"
end

local function inPlay(): boolean -- 1 equivalent call inferred from this helper
	local v25 = phase() -- inferred equivalent call
	return v25 == "Play" or v25 == "Restart" or v25 == "Shootout"
end

local function smooth(value: number) -- 3 equivalent calls inferred from this helper
	local v25 = math.clamp(value, 0, 1)
	return v25 * v25 * (3 - v25 * 2)
end

local function recording(p: number)
	local v25 = v6[p]

	if v25 then
		return v25
	end

	local audioPlayer = Instance.new("AudioPlayer")
	audioPlayer.Name = tostring(p)
	audioPlayer.Asset = "rbxassetid://" .. tostring(p)
	audioPlayer.Parent = recordings
	v6[p] = audioPlayer
	return audioPlayer
end

local function wire(sourceInstance, targetInstance, p) -- 9 equivalent calls inferred from this helper
	local wire2 = Instance.new("Wire")
	wire2.SourceInstance = sourceInstance
	wire2.TargetInstance = targetInstance
	wire2.Parent = p or targetInstance
	return wire2
end

local function emitterPart(name: string, proCrowd2)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	local audioEmitter = Instance.new("AudioEmitter")
	audioEmitter:SetDistanceAttenuation(config2.Stands.Falloff)
	audioEmitter.Parent = part
	part.Parent = proCrowd2
	return part, audioEmitter
end

local function stop(p: string, stopFade: number)
	local now = os.clock()

	for _, v25 in v11 do
		if v25.kind ~= p or v25.stopAt then
			continue
		end

		v25.stopAt = now
		v25.stopFade = stopFade
	end
end

local function start(name: string, reaction, p: number, p2: string?, now: number)
	for _, v25 in v11 do
		local reaction2 = config2.Reactions[v25.kind]

		if
			not v25.stopAt
			and now <= v25.started
			and reaction2
			and reaction2.Cuts
			and table.find(reaction2.Cuts, name)
		then
			return
		end
	end

	if reaction.Cuts then
		for _, cut in reaction.Cuts do
			stop(cut, 0.35)
		end
	end

	local count = #reaction.Clips
	local v25 = math.random(1, count)

	if count > 1 and v25 == v12[name] then
		v25 = v25 % count + 1
	end

	v12[name] = v25
	local clip = reaction.Clips[v25]
	local id = clip.Id
	local v26 = v6[id]

	if not v26 then
		v26 = Instance.new("AudioPlayer")
		v26.Name = tostring(id)
		v26.Asset = "rbxassetid://" .. tostring(id)
		v26.Parent = recordings
		v6[id] = v26
	end

	local clone = v26:Clone()
	clone.Name = name
	clone.Looping = false
	clone.Volume = 0
	clone.PlaybackSpeed = 1 + (math.random() * 2 - 1) * (reaction.PitchJitter or 0)
	clone.PlaybackRegion = NumberRange.new(clip.Start, clip.Start + clip.Length)
	clone.TimePosition = clip.Start
	clone.Parent = proCrowd
	wire(clone, reactions, clone) -- inferred equivalent call
	clone:Play()
	table.insert(v11, {
		player = clone,
		kind = name,
		started = os.clock(),
		length = clip.Length / clone.PlaybackSpeed,
		fadeIn = reaction.FadeIn or 0.05,
		fadeOut = math.min(reaction.FadeOut or 0.5, clip.Length * 0.8),
		gain = (reaction.Volume or 1) * (clip.Level or 1) * p,
		stopAt = nil,
		stopFade = 0.5
	})

	if debugOn() then -- inferred equivalent call
		print(string.format("[Crowd] %s %.2f%s", name, (reaction.Volume or 1) * p, not p2 and "" or " (" .. p2 .. ")"))
	end
end

function ProCrowd.react(p: string, value: number?, p2: string?, p3: number?)
	local reaction = config2.Reactions[p]

	if not reaction or not reaction.Clips or #reaction.Clips == 0 or v13 <= 0 then
		return
	end

	local now = os.clock()

	if now - (nows[p] or -1e999) < (reaction.Gap or 0) then
		return
	end

	nows[p] = now
	local v25 = p3 or reaction.Delay or 0

	if v25 > 0 then
		task.delay(v25, start, p, reaction, value or 1, p2, now)
	else
		start(p, reaction, value or 1, p2, now)
	end
end
local react = ProCrowd.react

local function updateVoices()
	local now = os.clock()

	for i = #v11, 1, -1 do
		local v25 = v11[i]
		local v26 = now - v25.started
		local v27

		if v25.fadeIn > 0 then
			v27 = smooth(v26 / v25.fadeIn) -- inferred equivalent call
		else
			v27 = 1
		end

		if v25.length - v25.fadeOut < v26 then
			v27 *= smooth((v25.length - v26) / v25.fadeOut) -- inferred equivalent call
		end

		local v28 = v25.length + 0.1 <= v26

		if v25.stopAt then
			local v29 = (now - v25.stopAt) / v25.stopFade
			v27 *= smooth(1 - v29) -- inferred equivalent call
			v28 = v28 or v29 >= 1
		end

		if v28 or v25.player.Parent == nil then
			v25.player:Destroy()
			table.remove(v11, i)
		else
			v25.player.Volume = math.min(v25.gain * v27, 3)
		end
	end
end

local function roar(p: number, p2: string)
	lastTime = os.clock()

	if v23() then
		if debugOn() then -- inferred equivalent call
			print("[Crowd] goal roar: quiet in the lobby (" .. p2 .. ")")
		end
	else
		v14 = lastTime + config2.GoalAfterglow
		react("GoalBurst", p, p2)
		react("Goal", p, p2)
	end
end

local function letDown(p: string) -- 3 equivalent calls inferred from this helper
	stop("GoalBurst", 0.6)
	stop("Goal", 0.9)
	v14 = -1e999

	if not v23() then
		react("Groan", 0.9, p, 0.1)
	end
end

local function makeLayer(name: string, data, flag: boolean)
	local audioFader = Instance.new("AudioFader")
	audioFader.Name = name
	audioFader.Volume = 0
	audioFader.Parent = proCrowd
	local clone

	if data and type(data.Id) == "number" and data.Id ~= 0 then
		local id = data.Id
		local v25 = v6[id]

		if not v25 then
			v25 = Instance.new("AudioPlayer")
			v25.Name = tostring(id)
			v25.Asset = "rbxassetid://" .. tostring(id)
			v25.Parent = recordings
			v6[id] = v25
		end

		clone = v25:Clone()
		clone.Name = name .. "Loop"
		clone.Looping = true
		clone.Volume = math.clamp(data.Volume or 1, 0, 3)
		local v26, v27

		if type(data.Loop) == "table" then
			v26 = data.Loop[1]
			v27 = data.Loop[2]
			clone.LoopRegion = NumberRange.new(v26, v27)
		else
			v27 = 1e999
			v26 = 0
		end

		clone.Parent = proCrowd
		local steady = data.Steady

		if type(steady) == "table" then
			local audioCompressor = Instance.new("AudioCompressor")
			audioCompressor.Name = name .. "Steady"
			audioCompressor.Threshold = steady.Threshold + math.log10((math.max(clone.Volume, 0.01))) * 20
			audioCompressor.Ratio = steady.Ratio
			audioCompressor.Attack = config2.SteadyAttack
			audioCompressor.Release = config2.SteadyRelease
			audioCompressor.MakeupGain = steady.Makeup
			audioCompressor.Parent = proCrowd
			wire(clone, audioCompressor) -- inferred equivalent call
			wire(audioCompressor, audioFader) -- inferred equivalent call
		else
			wire(clone, audioFader) -- inferred equivalent call
		end

		task.spawn(function()
			if not clone.IsReady then
				clone:GetPropertyChangedSignal("IsReady"):Wait()
			end

			local v28 = math.min(v27, clone.TimeLength) - 1

			if v26 + 1 < v28 then
				clone.TimePosition = v26 + math.random() * (v28 - v26)
			end

			clone:Play()
		end)
	else
		clone = nil
	end

	if not flag then
		wire(audioFader, master) -- inferred equivalent call
	end

	local layer = { name = name, player = clone, fader = audioFader, level = 0 }
	layersByName[name] = layer
	return layer
end

local v25 = nil
local function standRing()
	if v25 then
		return v25
	end

	local v26 = v2.get()

	if not v26 then
		return nil
	end

	local stands = config2.Stands
	v25 = {
		cx = v26.centre.X,
		cz = v26.centre.Z,
		hx = v26.halfLength + stands.Out,
		hz = v26.halfWidth + stands.Out,
		y = v26.groundY + stands.Up
	}

	return v25
end

local v26 = nil
local function standShare(magnitude: number)
	local falloff = config2.Stands.Falloff
	local v27 = v26

	if not v27 then
		v27 = {}

		for k in falloff do
			table.insert(v27, k)
		end

		table.sort(v27)
		v26 = v27
	end

	if magnitude <= v27[1] then
		return falloff[v27[1]]
	end

	for i = 2, #v27 do
		local v28 = v27[i]

		if magnitude <= v28 then
			local v29 = v27[i - 1]
			return falloff[v29] + (falloff[v28] - falloff[v29]) * (magnitude - v29) / (v28 - v29)
		end
	end

	return falloff[v27[#v27]]
end

local function placeStands(position: Vector3)
	local v27 = standRing()

	if not v27 then
		return
	end

	local stands = config2.Stands
	local corner = stands.Corner
	local v28 = math.clamp(position.X, v27.cx - v27.hx + corner, v27.cx + v27.hx - corner)
	local v29 = math.clamp(position.Z, v27.cz - v27.hz + corner, v27.cz + v27.hz - corner)
	local v30 = {
		Vector3.new(v28, v27.y, v27.cz + v27.hz),
		Vector3.new(v28, v27.y, v27.cz - v27.hz),
		Vector3.new(v27.cx + v27.hx, v27.y, v29),
		(Vector3.new(v27.cx - v27.hx, v27.y, v29))
	}
	local total = 0

	for k, v31 in v7 do
		local v32 = v30[k]

		if (v31.Position - v32).Magnitude > 0.5 then
			v31.CFrame = CFrame.new(v32)
		end

		total += standShare((v31.Position - position).Magnitude)
	end

	local v31

	if total > 0 then
		v31 = math.clamp(stands.Even / total, stands.Hold[1], stands.Hold[2])
	else
		v31 = stands.Hold[2]
	end

	v15 = v31
end

local function seat()
	local v27 = standRing()

	if not v27 then
		return nil
	end

	local v28 = math.random(1, 4)
	local v29 = math.random() * 2 - 1
	local v30 = v27.y + (math.random() * 2 - 1) * 14

	if v28 <= 2 then
		local v31 = v27.cx + v29 * (v27.hx - config2.Stands.Corner)
		local cz = v27.cz
		local v32

		if v28 == 1 then
			v32 = v27.hz
		else
			v32 = -v27.hz
		end

		return (Vector3.new(v31, v30, cz + v32))
	else
		local cx = v27.cx
		local v31

		if v28 == 3 then
			v31 = v27.hx
		else
			v31 = -v27.hx
		end

		return (Vector3.new(cx + v31, v30, v27.cz + v29 * (v27.hz - config2.Stands.Corner)))
	end
end

local function shout()
	local shouts = config2.Shouts

	if #shouts.Clips == 0 or #v8 == 0 then
		return
	end

	local v27 = seat()

	if not v27 then
		return
	end

	local count = #shouts.Clips
	local shouts2 = math.random(1, count)

	if count > 1 and shouts2 == v12.Shouts then
		shouts2 = shouts2 % count + 1
	end

	v12.Shouts = shouts2
	local clip = shouts.Clips[shouts2]
	local parent = v8[v9]
	v9 = v9 % #v8 + 1
	parent.CFrame = CFrame.new(v27)
	local audioEmitter = parent:FindFirstChildOfClass("AudioEmitter")

	if not audioEmitter then
		return
	end

	local id = clip.Id
	local v28 = v6[id]

	if not v28 then
		v28 = Instance.new("AudioPlayer")
		v28.Name = tostring(id)
		v28.Asset = "rbxassetid://" .. tostring(id)
		v28.Parent = recordings
		v6[id] = v28
	end

	local shout2 = v28:Clone()
	shout2.Name = "Shout"
	shout2.Looping = false
	shout2.Volume = shouts.Volume * (clip.Level or 1) * slider() * config2.Volume * v13 -- inferred equivalent call
	shout2.PlaybackSpeed = 0.94 + math.random() * 0.12
	shout2.PlaybackRegion = NumberRange.new(clip.Start, clip.Start + clip.Length)
	shout2.TimePosition = clip.Start
	shout2.Parent = parent
	wire(shout2, audioEmitter, shout2) -- inferred equivalent call
	shout2:Play()
	task.delay(clip.Length / shout2.PlaybackSpeed + 0.2, function()
		shout2:Destroy()
	end)

	if debugOn() then -- inferred equivalent call
		print(string.format("[Crowd] shout %d at %.0f %.0f %.0f", shouts2, v27.X, v27.Y, v27.Z))
	end
end

local function frameGap(data, vector3: Vector3)
	local v27 = data.height * (3 / 122)
	local lineX = data.lineX
	local v28 = data.bottom + data.height + v27
	local v29 = data.z - data.halfWidth - v27
	local v30 = data.z + data.halfWidth + v27
	local function seg(vector3_2: Vector3, vector3_3: Vector3)
		local vector = vector3_3 - vector3_2
		return (vector3 - (vector3_2 + vector * math.clamp((vector3 - vector3_2):Dot(vector) / vector:Dot(vector), 0, 1))).Magnitude
	end

	local vector3_2 = Vector3.new(lineX, data.bottom, v29)
	local vector = Vector3.new(lineX, v28, v29) - vector3_2
	local magnitude = (vector3 - (vector3_2 + vector * math.clamp(
		(vector3 - vector3_2):Dot(vector) / vector:Dot(vector),
		0,
		1
	))).Magnitude

	local vector3_3 = Vector3.new(lineX, data.bottom, v30)
	local vector2 = Vector3.new(lineX, v28, v30) - vector3_3
	local magnitude2 = (vector3 - (vector3_3 + vector2 * math.clamp(
		(vector3 - vector3_3):Dot(vector2) / vector2:Dot(vector2),
		0,
		1
	))).Magnitude

	local vector3_4 = Vector3.new(lineX, v28, v29)
	local vector4 = Vector3.new(lineX, v28, v30) - vector3_4
	return math.min(
		magnitude,
		magnitude2,
		(vector3 - (vector3_4 + vector4 * math.clamp((vector3 - vector3_4):Dot(vector4) / vector4:Dot(vector4), 0, 1))).Magnitude
	) - v27
end

local function crossingOff(goal, p: number, position: Vector3, vector3: Vector3, groundY: number)
	local v27 = vector3.X * p
	local v28 = (goal.lineX - position.X) * p

	if v27 <= 1 then
		return 1e999
	end

	local v29 = math.max(v28, 0) / v27
	local v30 = position.Z + vector3.Z * v29
	local v31 = math.max(position.Y + vector3.Y * v29 - 0.5 * config2.BallGravity * v29 * v29, groundY + v4)
	local v32 = math.max(0, math.abs(v30 - goal.z) - goal.halfWidth)
	local v34 = math.max(0, v31 - (goal.bottom + goal.height))
	return (math.sqrt(v32 * v32 + v34 * v34))
end

local function nearestBody(vector3: Vector3, flag: boolean)
	local v27 = 1e999
	local v28 = nil

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model:IsA("Model") and model.Parent and flag == (model:GetAttribute("Role") == "Goalkeeper" or model:GetAttribute("AIGoalie") ~= nil)) then
			continue
		end

		local root = model:FindFirstChild("Root")

		if not (root and root:IsA("BasePart")) then
			continue
		end

		local magnitude = (root.Position - vector3).Magnitude

		if not (magnitude < v27) then
			continue
		end

		v28 = model
		v27 = magnitude
	end

	return v28, v27
end

local function shotReaction(p: string, p2: number, p3: string, p4: number?): boolean -- 1 equivalent call inferred from this helper
	local now = os.clock()

	if now - v19 < config2.ShotGap or now - lastTime < 4 then
		return false
	end

	v19 = now
	react(p, p2, p3, p4)
	return true
end

local function shotTurned(data, goal, position: Vector3, vector3: Vector3)
	local v27 = math.clamp((data.speed - config2.ShotSpeed) / 40, 0, 1)

	if math.min(frameGap(goal, position), frameGap(goal, vector3)) - v4 <= config2.FrameReach then
		local v28 = v27 * 0.15 + 0.85
		local now = os.clock()

		if not (now - v19 < config2.ShotGap) then
			if now - lastTime < 4 then
				return
			end

			v19 = now
			react("Ooh", v28, "woodwork", nil)
		end
	elseif data.onTarget or data.off < 2 then
		local _, v28 = nearestBody(position, true)

		if v28 <= config2.KeeperReach then
			if shotReaction("Ooh", v27 * 0.35 + 0.6, "save") and data.onTarget then -- inferred equivalent call
				react("Applause", v27 * 0.35 + 0.45, "save", 1.1)
			end
		else
			local v29, v30 = nearestBody(position, false)
			local team = v29 and v29:GetAttribute("Team")
			local v31

			if team == "Blue" or team == "Red" then
				v31 = ProMode.ownSide(team) == data.side
			else
				v31 = false
			end

			if v30 <= config2.BodyReach and data.onTarget and v31 then
				local v32 = v27 * 0.2 + 0.4
				local now = os.clock()

				if not (now - v19 < config2.ShotGap) then
					if now - lastTime < 4 then
						return
					end

					v19 = now
					react("Ooh", v32, "block", nil)
				end
			end
		end
	end
end

local function shotOut(p, p2: number)
	if p2 <= config2.NearMiss then
		local v27 = 0.55 + 0.4 * (1 - p2 / config2.NearMiss)
		local v28, v29 = string.format("near miss %.1f", p2)
		local now = os.clock()

		if not (now - v19 < config2.ShotGap) then
			if now - lastTime < 4 then
				return
			end

			v19 = now
			react("Ooh", v27, v28, v29)
		end
	elseif p2 <= config2.ShotWide and p.speed >= config2.ShotSpeed * 1.2 then
		local v27, v28 = string.format("wide %.1f", p2)
		local now = os.clock()

		if not (now - v19 < config2.ShotGap) then
			if now - lastTime < 4 then
				return
			end

			v19 = now
			react("Groan", 0.35, v27, v28)
		end
	end
end

local function teamOfId(possessor: number)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and model:GetAttribute("DribbleId") == possessor then
			local team = model:GetAttribute("Team")
			return if type(team) == "string" then team else nil
		end
	end

	return nil
end

local function watchBall(p: number)
	local v27 = v2.get()
	local position = v.getPosition()

	if v27 and position and not (p <= 0) then
		local source = v.getSource()
		local v28 = source == "free" or source == "released"
		local v29 = v16
		local v30

		if v28 then
			local _
			_, v30 = v.freeState()
		else
			v30 = not v29 and Vector3.new(0, 0, 0) or (position - v29) / p
		end

		v16 = position

		local ball = v.getBall()
		local possessor = ball and ball:GetAttribute("Possessor")

		if type(possessor) == "number" and possessor ~= v20 then
			v20 = possessor

			if possessor ~= 0 then
				v21 = teamOfId(possessor)
			end
		end

		if v29 and not ((position - v29).Magnitude > 60) then
			local v31 = v17
			v17 = v30
			local v32 = inPlay() -- inferred equivalent call

			for k, goal in v27.goals do
				local v34 = (position.X - goal.lineX) * k
				local v35 = (v29.X - goal.lineX) * k

				if
					v34 > 0
					and v35 <= 0
					and math.abs(position.Z - goal.z) < goal.halfWidth
					and position.Y < goal.bottom + goal.height
					and v32
				then
					v18 = nil

					if os.clock() - lastTime > 6 then
						v22 = { at = os.clock() }
						roar(1, "ball in")
					end

					return
				end
			end

			local v34 = v18

			if v34 then
				local goal = v27.goals[v34.side]
				local v35 = (v29.X - goal.lineX) * v34.side
				local v36 = (position.X - goal.lineX) * v34.side
				local magnitude = (v30 - v31).Magnitude

				if v32 and not (os.clock() - v34.at > config2.ShotTime) then
					if v35 < 0 and v36 >= 0 then
						v18 = nil
						local lerped = v29:Lerp(position, -v35 / (v36 - v35))

						if math.abs(lerped.Z - goal.z) >= goal.halfWidth or lerped.Y >= goal.bottom + goal.height then
							shotOut(v34, math.max(0, frameGap(goal, lerped) - v4))
						end
					elseif v28 then
						if config2.TurnMin <= magnitude then
							local v37 = v30 - v31
							local v38

							if position.Y - v27.groundY < v4 + 0.8 then
								local y = math.abs(v37.Y)
								v38 = 0.8 * magnitude < y
							else
								v38 = false
							end

							if not v38 then
								v18 = nil
								shotTurned(v34, goal, position, v29)
							end
						elseif v30.Magnitude < 8 then
							v18 = nil
						else
							v34.off = crossingOff(goal, v34.side, position, v30, v27.groundY)
							v34.onTarget = v34.off <= 0
						end
					else
						v18 = nil
						local _, v37 = nearestBody(position, true)

						if v34.onTarget and v37 <= config2.KeeperReach then
							shotTurned(v34, goal, position, v29)
						end
					end
				else
					v18 = nil
				end
			end

			if not v18 and v28 and v32 then
				local magnitude = v30.Magnitude

				if config2.ShotSpeed <= magnitude then
					for k, goal in v27.goals do
						local v35 = v30.X * k
						local v36 = (goal.lineX - position.X) * k
						local v37

						if v21 == nil then
							v37 = false
						else
							v37 = ProMode.ownSide(v21) == k
						end

						if not (0.55 * magnitude < v35) or not (v36 > 0) or not (v36 < config2.ShotRange) or v37 then
							continue
						end

						local off = crossingOff(goal, k, position, v30, v27.groundY)

						if off <= config2.ShotWide then
							v18 = {
								side = k,
								onTarget = off <= 0,
								off = off,
								at = os.clock(),
								speed = magnitude
							}
						end
					end
				end
			end
		else
			v17 = v30
			v18 = nil
		end
	else
		v16 = nil
		v18 = nil
	end
end

local function step(p: number)
	local now = os.clock()

	local inTutorial = LocalPlayer:GetAttribute("InTutorial") == true
	local v27 = v13
	local v28

	if inTutorial then
		v28 = -p
	else
		v28 = p
	end

	v13 = math.clamp(v27 + v28 * 2, 0, 1)

	local v29 = v23()

	if v29 and not v24 then
		stop("GoalBurst", 0.6)
		stop("Goal", 0.9)
		v14 = -1e999
	end

	v24 = v29

	if v then
		watchBall(p)
	end

	local v30 = v22

	if v30 and now - v30.at > config2.GoalConfirm then
		local v31 = phase() -- inferred equivalent call

		if v31 == "Review" then
			v22 = nil
		elseif v31 == "Shootout" then
			if now - v30.at > config2.GoalConfirm + 4 then
				v22 = nil
			end
		else
			v22 = nil
			letDown("not given") -- inferred equivalent call
		end
	end

	local v31 = phase() -- inferred equivalent call
	local v32 = v31 ~= "Shootout"
		and v5:GetAttribute("Restart") == "Penalty"
		and (v31 == "Dead" or v31 == "Restart")
		and "Penalty"
		or v31

	local v34 = config2.Levels[v32] or config2.Levels.Play
	local v35 = not (now < v14) and 0 or ((v14 - now) / config2.GoalAfterglow) ^ config2.AfterglowPower
	local volume = slider() * config2.Volume * v13 -- inferred equivalent call
	master.Volume = volume
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		placeStands(currentCamera.CFrame.Position)
	end

	for k, v37 in layersByName do
		local v38 = k ~= "Excite" and (v34[k] or 0) or v35
		v37.level += math.clamp(
			v38 - v37.level,
			-config2.LevelRate * p,
			config2.LevelRate * p * (k == "Excite" and 4 or 1)
		)
		local fader = v37.fader
		local volume2

		if k == "Stands" then
			volume2 = v37.level * volume * v15
		else
			volume2 = v37.level
		end

		fader.Volume = volume2
	end

	updateVoices()

	if v10 <= now then
		v10 = now + config2.Shouts.Every[1] + math.random() * (config2.Shouts.Every[2] - config2.Shouts.Every[1])
		local v37 = phase() -- inferred equivalent call

		if (v37 == "Play" or v37 == "Dead" or v37 == "Restart") and v32 ~= "Penalty" and v13 > 0.5 then
			shout()
		end
	end
end

local function onPhase(p: string, p2: string?)
	if p == "Play" and (p2 == "Off" or p2 == "FullTime" or p2 == nil) then
		react("Cheer", 0.9, "kick-off", 1.5)
		react("Applause", 0.6, "kick-off", 1.7)
	elseif p == "Play" and p2 == "HalfTime" then
		react("Cheer", 0.75, "second half", 1.5)
	elseif p == "HalfTime" then
		react("Applause", 0.9, "half-time", 0.5)
	elseif p == "FullTime" then
		react("Cheer", 1, "full time", 0.3)
		react("Applause", 1, "full time", 0.8)
	elseif p == "Review" then
		stop("GoalBurst", 1)
		stop("Goal", 1.5)
		v14 = -1e999
	end
end

local function onRestart(restart)
	if restart == "Penalty" and phase() ~= "Shootout" then -- inferred equivalent call
		react("Cheer", 1, "penalty")
		react("Jeer", 0.35, "penalty", 0.6)
	elseif restart == "Corner" then
		react("Cheer", 0.35, "corner")
	end
end

local function onBanner()
	local banner = v5:GetAttribute("Banner")

	if banner == "ADVANTAGE" then
		react("Cheer", 0.3, "advantage")
	elseif banner == "NO GOAL" and phase() ~= "Review" then -- inferred equivalent call
		v22 = nil
		letDown("no goal") -- inferred equivalent call

		if not v23() then
			react("Jeer", 0.6, "no goal", 0.5)
		end
	end
end

local function onEvent(value: string, p)
	local v27 = type(p) ~= "table" and {} or p

	if value == "Whistle" then
		if v27.kind == "goal" then
			if v22 then
				v22 = nil
			elseif os.clock() - lastTime > 4 then
				roar(1, "goal given")
			end
		end
	elseif value == "Foul" then
		react("Gasp", 1, "foul")

		if math.random() < 0.6 then
			react("Jeer", 0.35, "foul", 0.7)
		end
	elseif value == "Card" then
		if v27.color ~= "Red" then
			react("Jeer", 0.6, "yellow card")
			return
		end

		react("Jeer", 1, "red card")
		react("Gasp", 0.6, "red card", 0)
	elseif value == "Flag" then
		react("Groan", 0.5, "offside")
	elseif value == "RefereeDown" then
		react("Ooh", 0.9, "referee down")
		react("Cheer", 0.5, "referee down", 0.7)
	elseif value == "ShootoutKick" then
		if v27.scored then
			if v22 then
				v22 = nil
			elseif os.clock() - lastTime > 4 then
				roar(0.9, "shootout goal")
			end
		elseif v22 then
			v22 = nil
			letDown("shootout miss") -- inferred equivalent call
		elseif os.clock() - v19 > 3 then
			v19 = os.clock()
			react("Ooh", 0.85, "shootout miss")
		end
	elseif value == "VarVerdict" then
		if v27.verdict == "GOAL" then
			roar(1, "VAR: goal")
		elseif v27.verdict == "NO GOAL" and not v23() then
			react("Groan", 0.9, "VAR: no goal")
			react("Jeer", 0.7, "VAR: no goal", 0.6)
		end
	end
end

function ProCrowd.OnStart()
	if not ProMode.isPro() then
		return
	end

	local remoteEvent = ReplicatedStorage:WaitForChild(ProMode.REMOTE, 60)
	local folder = ReplicatedStorage:WaitForChild(ProMode.STATE, 60)

	if not (remoteEvent and remoteEvent:IsA("RemoteEvent") and folder and folder:IsA("Folder")) then
		warn("[ProCrowd] no " .. ProMode.REMOTE .. " or " .. ProMode.STATE .. ": the server's Pro rules aren't on")
		return
	end

	v5 = folder
	local Pitch = require((Game.ProMode:WaitForChild("Pitch")))
	v2 = Pitch
	local dribble = Game:FindFirstChild("Dribble")

	if dribble and dribble:IsA("ModuleScript") then
		local module = require(dribble)
		local rules = module.Rules

		if rules and type(rules.BALL_RADIUS) == "number" then
			v4 = rules.BALL_RADIUS
		end
	end

	local ballView = script.Parent:FindFirstChild("BallView")

	if ballView and ballView:IsA("ModuleScript") then
		local module = require(ballView)
		v = module
	else
		warn("[ProCrowd] no BallView: the crowd won't follow the ball")
	end

	local soundController = script.Parent:FindFirstChild("SoundController")
	local config = soundController and soundController:FindFirstChild("Config")

	if config and config:IsA("ModuleScript") then
		local module = require(config)
		v3 = module
	end

	local lobby = script.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.isIn) == "function" then
			v23 = result.isIn
		end
	end

	proCrowd = Instance.new("Folder")
	proCrowd.Name = "ProCrowd"
	proCrowd.Archivable = false
	recordings = Instance.new("Folder")
	recordings.Name = "Recordings"
	recordings.Parent = proCrowd
	proCrowd.Parent = SoundService
	local audioDeviceOutput = Instance.new("AudioDeviceOutput")
	audioDeviceOutput.Parent = proCrowd
	master = Instance.new("AudioFader")
	master.Name = "Master"
	master.Volume = 0
	master.Parent = proCrowd
	wire(master, audioDeviceOutput) -- inferred equivalent call
	reactions = Instance.new("AudioFader")
	reactions.Name = "Reactions"
	reactions.Parent = proCrowd
	wire(reactions, master) -- inferred equivalent call

	for _, reaction in config2.Reactions do
		for _, clip in reaction.Clips do
			local id = clip.Id

			if v6[id] then
				continue
			end

			local audioPlayer = Instance.new("AudioPlayer")
			audioPlayer.Name = tostring(id)
			audioPlayer.Asset = "rbxassetid://" .. tostring(id)
			audioPlayer.Parent = recordings
			v6[id] = audioPlayer
		end
	end

	for _, clip in config2.Shouts.Clips do
		local id = clip.Id

		if v6[id] then
			continue
		end

		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Name = tostring(id)
		audioPlayer.Asset = "rbxassetid://" .. tostring(id)
		audioPlayer.Parent = recordings
		v6[id] = audioPlayer
	end

	makeLayer("Bed", config2.Bed, false)
	makeLayer("Excite", config2.Excite, false)
	makeLayer("Murmur", config2.Murmur, false)
	local layer = makeLayer("Stands", config2.Stands, true)
	local proCrowd2 = Instance.new("Folder")
	proCrowd2.Name = "ProCrowd"
	proCrowd2.Archivable = false

	for i = 1, 4 do
		local parent, v27 = emitterPart("Stand" .. i, proCrowd2)
		wire(layer.fader, v27) -- inferred equivalent call
		table.insert(v7, parent)
	end

	local v27 = emitterPart("Shout" .. 1, proCrowd2)
	table.insert(v8, v27)
	local v28 = emitterPart("Shout" .. 2, proCrowd2)
	table.insert(v8, v28)

	proCrowd2.Parent = workspace
	v10 = os.clock() + config2.Shouts.Every[2]
	local v29 = phase() -- inferred equivalent call
	v5:GetAttributeChangedSignal("Phase"):Connect(function()
		local v30 = phase() -- inferred equivalent call
		local v31 = v29
		v29 = v30
		onPhase(v30, v31)
	end)
	v5:GetAttributeChangedSignal("Restart"):Connect(function()
		onRestart(v5:GetAttribute("Restart"))
	end)
	v5:GetAttributeChangedSignal("BannerAt"):Connect(onBanner)
	remoteEvent.OnClientEvent:Connect(function(value, p)
		if type(value) == "string" then
			onEvent(value, p)
		end
	end)

	RunService:BindToRenderStep("ProCrowd", Enum.RenderPriority.Camera.Value - 1, step)
	print("[ProCrowd] the crowd is in")
end

return ProCrowd