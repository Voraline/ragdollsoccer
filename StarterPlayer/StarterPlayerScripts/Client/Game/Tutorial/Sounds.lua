local v = nil
local v2 = {}
local v3 = {}

local function setup(): boolean
	if v then
		return true
	end

	local soundController = script.Parent.Parent:FindFirstChild("SoundController")
	local config = soundController and soundController:FindFirstChild("Config")

	if not (config and config:IsA("ModuleScript")) then
		return false
	end

	local success, result = pcall(require, config)

	if success and type(result) == "table" then
		v = result
	end

	return v ~= nil
end

local Sounds = {}

function Sounds.play(name: string, position: Vector3, p: number)
	if not setup() then
		return
	end

	local v4 = v
	local sound = v4.Sounds[name]
	local gameSounds = workspace:FindFirstChild("GameSounds")
	local recordings = gameSounds and gameSounds:FindFirstChild("Recordings")
	local emitters = gameSounds and gameSounds:FindFirstChild("Emitters")

	if not sound or not recordings or not emitters or p < sound.Soft then
		return
	end

	local v5 = #(sound.Ids or { sound.Id })
	v3[name] = (v3[name] or 0) % v5 + 1
	local v6 = v3[name]
	local v7

	if v6 > 1 then
		v7 = name .. v6
	else
		v7 = name
	end

	local audioPlayer = recordings:FindFirstChild(v7)

	if not (audioPlayer and audioPlayer:IsA("AudioPlayer")) then
		return
	end

	local now = os.clock()

	for i = #v2, 1, -1 do
		local v8 = v2[i]

		if now - v8.at > v8.gap then
			table.remove(v2, i)
		elseif v8.name == name and (v8.pos - position).Magnitude < v4.RepeatDistance then
			return
		end
	end

	table.insert(v2, {
		name = name,
		at = now,
		pos = position,
		gap = sound.RepeatGap or v4.RepeatGap
	})
	local v8 = math.clamp((p - sound.Soft) / math.max(sound.Hard - sound.Soft, 0.001), 0, 1)
	local v9 = sound.Levels and sound.Levels[v6] or 1
	local volume = v4.MasterVolume * sound.Volume * v9 * (sound.MinVolume + (1 - sound.MinVolume) * v8 ^ sound.Curve)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position
	local clone = audioPlayer:Clone()
	clone.Volume = volume
	clone.PlaybackSpeed = 1 + (math.random() * 2 - 1) * (sound.PitchJitter or 0)
	clone.TimePosition = sound.Start
	clone.Parent = attachment
	local audioEmitter = Instance.new("AudioEmitter")
	audioEmitter:SetDistanceAttenuation(v4.Falloff[sound.Falloff or "Ball"])
	audioEmitter.Parent = attachment
	local wire = Instance.new("Wire")
	wire.SourceInstance = clone
	wire.TargetInstance = audioEmitter
	wire.Parent = attachment
	attachment.Parent = emitters
	clone:Play()
	local v10 = not (audioPlayer.TimeLength > 0) and 2 or audioPlayer.TimeLength
	task.delay(math.max(v10 - sound.Start, 0.1) / clone.PlaybackSpeed + 0.2, function()
		attachment:Destroy()
	end)
end

function Sounds.config()
	setup()
	return v
end

return Sounds