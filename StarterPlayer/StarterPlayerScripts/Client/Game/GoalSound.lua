local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")

local LocalPlayer = Players.LocalPlayer

local GoalSound = {}

local config2 = {
	Sounds = {
		{
			Id = 9125965988,
			Volume = 0.3,
			Start = 0.1,
			Length = nil,
			FadeOut = 0,
			Pro = 0
		},
		{
			Id = 81933188942245,
			Volume = 5,
			Start = 0,
			Length = nil,
			FadeOut = 0,
			Pro = 1
		}
	},
	Delay = 0,
	Gap = 3,
	Practice = true,
	Debug = false
}

GoalSound.Config = config2

local v = nil
local function v2(): boolean
	return false
end

local function v3(): boolean
	return false
end

local goalSound = nil
local audioDeviceOutput = nil
local v4 = {}
local v5 = -1e999

local function debugOn(): boolean -- 3 equivalent calls inferred from this helper
	return config2.Debug == true or workspace:GetAttribute("GoalSoundDebug") == true
end

local function slider() -- 1 equivalent call inferred from this helper
	local masterVolume = v and v.MasterVolume

	if type(masterVolume) == "number" then
		return (math.clamp(masterVolume, 0, 1))
	end

	return 1
end

local function wire(p, targetInstance) -- 2 equivalent calls inferred from this helper
	local wire2 = Instance.new("Wire")
	wire2.SourceInstance = p
	wire2.TargetInstance = targetInstance
	wire2.Parent = p
end

local function recording(p: number)
	local v6 = v4[p]

	if v6 then
		return v6
	end

	v6 = Instance.new("AudioPlayer")
	v6.Name = tostring(p)
	v6.Asset = "rbxassetid://" .. p
	v6.Parent = goalSound
	v4[p] = v6

	return v6
end

local function playOne(sound, p: number)
	local v6 = v4[sound.Id]

	if v6 and v6.IsReady then
		local v7 = sound.Volume * p
		local clone = v6:Clone()
		clone.Volume = math.min(v7, 3)
		clone.TimePosition = sound.Start or 0
		local voice = Instance.new("AudioFader")
		voice.Name = "Voice"
		voice.Volume = not (v7 > 3) and 1 or math.min(v7 / 3, 3)
		clone.Parent = voice
		wire(clone, voice) -- inferred equivalent call
		wire(voice, audioDeviceOutput) -- inferred equivalent call
		voice.Parent = goalSound
		clone:Play()
		local length = sound.Length or math.max(v6.TimeLength - (sound.Start or 0), 0.1)
		local v8 = math.min(sound.FadeOut or 0, length)
		task.delay(length - v8, function()
			if v8 > 0 then
				TweenService:Create(voice, TweenInfo.new(v8, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
					Volume = 0
				}):Play()
			end

			task.delay(v8 + 0.05, function()
				voice:Destroy()
			end)
		end)
	elseif debugOn() then -- inferred equivalent call
		print("[GoalSound] " .. tostring(sound.Id) .. " isn't loaded yet")
	end
end

function GoalSound.play(value: string?)
	local now = os.clock()
	local v6

	if LocalPlayer:GetAttribute("InTutorial") == true then
		v6 = LocalPlayer:GetAttribute("InBotMatch") ~= true
	else
		v6 = false
	end

	if now - v5 < config2.Gap or v6 then
		return
	end

	v5 = now
	task.delay(config2.Delay, function()
		local v7 = v2()
		local v8 = slider() -- inferred equivalent call

		for _, sound in config2.Sounds do
			local v9 = v8 * (v7 and sound.Pro or 1)

			if v9 > 0 then
				playOne(sound, v9)
			end
		end

		if debugOn() then -- inferred equivalent call
			print(string.format("[GoalSound] %s, slider %.2f%s", value or "goal", v8, v7 and ", Pro" or ""))
		end
	end)
end

function GoalSound.OnStart()
	local proMode = Game:FindFirstChild("ProMode")

	if proMode and proMode:IsA("ModuleScript") then
		local success, result = pcall(require, proMode)

		if success and type(result) == "table" and type(result.isPro) == "function" then
			v2 = result.isPro
		end
	end

	local soundController = script.Parent:FindFirstChild("SoundController")
	local config = soundController and soundController:FindFirstChild("Config")

	if config and config:IsA("ModuleScript") then
		local module = require(config)
		v = module
	end

	local lobby = script.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.isIn) == "function" then
			v3 = result.isIn
		end
	end

	goalSound = Instance.new("Folder")
	goalSound.Name = "GoalSound"
	goalSound.Archivable = false
	goalSound.Parent = SoundService
	audioDeviceOutput = Instance.new("AudioDeviceOutput")
	audioDeviceOutput.Parent = goalSound

	for _, sound in config2.Sounds do
		if sound.Id == 0 then
			continue
		end

		local id = sound.Id

		if v4[id] then
			continue
		end

		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Name = tostring(id)
		audioPlayer.Asset = "rbxassetid://" .. id
		audioPlayer.Parent = goalSound
		v4[id] = audioPlayer
	end

	task.spawn(function()
		local goalPopup = ReplicatedStorage:WaitForChild("GoalPopup", 60)

		if goalPopup and goalPopup:IsA("RemoteEvent") then
			goalPopup.OnClientEvent:Connect(function()
				if not v3() and LocalPlayer:GetAttribute("InTutorial") ~= true then
					GoalSound.play("match goal")
				elseif debugOn() then -- inferred equivalent call
					print("[GoalSound] match goal: quiet (in the lobby or the tutorial)")
				end
			end)
		else
			warn("[GoalSound] no GoalPopup remote: match goals make no sound")
		end
	end)

	local practice = Game:FindFirstChild("Practice")
	local net = Shared:FindFirstChild("Net")

	if config2.Practice and practice and practice:IsA("ModuleScript") and net and net:IsA("ModuleScript") then
		task.spawn(function()
			local success, result = pcall(function()
				local module = require(net)
				local module2 = require(practice)
				return module:RemoteEvent(module2.RESULT)
			end)

			if success and result then
				result.OnClientEvent:Connect(function(p, p2)
					if p == "info" and p2 == "Goal!" then
						GoalSound.play("practice goal")
					end
				end)
			end
		end)
	end
end

return GoalSound