local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local KickoffHold = require((Game:WaitForChild("KickoffHold")))

local LocalPlayer = Players.LocalPlayer

local KickoffHold2 = {}
KickoffHold2.FREEZE_UNDER = 200
KickoffHold2.FREEZE_KEEP = {
	Camera = true,
	Emote = true,
	GamepadCursor = true,
	GamepadCursorKey = true
}

KickoffHold2.WHISTLE = {
	Id = 9118113825,
	Volume = 0.2,
	Start = 0,
	Length = 0.9,
	FadeOut = 0.15
}
KickoffHold2.LATE = 0.25
KickoffHold2.DEBUG = false
local v = nil
local function v2(): boolean
	return false
end

local v3 = nil
local v4 = nil
local v5 = nil

local v6 = nil
local v7 = false
local count = 0

local function now() -- 5 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function debugOn(): boolean -- 1 equivalent call inferred from this helper
	return KickoffHold2.DEBUG == true or workspace:GetAttribute("KickoffHoldDebug") == true
end

local function say(p: string) -- 6 equivalent calls inferred from this helper
	if debugOn() then -- inferred equivalent call
		print(string.format("[KickoffHold] %s (%.2f)", p, now()))
	end
end

local v8 = false
local v9 = {}
local descendantAddedConnection = nil

local function hold(inputAction)
	if not v8 or not inputAction:IsA("InputAction") or v9[inputAction] then
		return
	end

	local inputContext = inputAction:FindFirstAncestorOfClass("InputContext")

	if
		not inputContext
		or inputContext.Priority >= KickoffHold2.FREEZE_UNDER
		or KickoffHold2.FREEZE_KEEP[inputContext.Name]
	then
		return
	end

	local v10 = { was = inputAction.Enabled, watch = nil }
	inputAction.Enabled = false
	v10.watch = inputAction:GetPropertyChangedSignal("Enabled"):Connect(function()
		if v8 and inputAction.Enabled then
			v10.was = true
			inputAction.Enabled = false
		end
	end)
	v9[inputAction] = v10
end

local function freeze(flag: boolean)
	if flag == v8 then
		return
	end

	v8 = flag
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

	if flag then
		if playerScripts then
			for _, descendant in playerScripts:GetDescendants() do
				hold(descendant)
			end

			descendantAddedConnection = playerScripts.DescendantAdded:Connect(hold)
		end
	else
		if descendantAddedConnection then
			descendantAddedConnection:Disconnect()
			descendantAddedConnection = nil
		end

		for k, v10 in v9 do
			v10.watch:Disconnect()
			k.Enabled = v10.was
		end

		table.clear(v9)
	end
end

local function wire(p, targetInstance) -- 2 equivalent calls inferred from this helper
	local wire2 = Instance.new("Wire")
	wire2.SourceInstance = p
	wire2.TargetInstance = targetInstance
	wire2.Parent = p
end

local function whistle()
	local whistle2 = KickoffHold2.WHISTLE
	local v10 = v5
	local targetInstance = v4
	local parent = v3
	local masterVolume = v and v.MasterVolume
	local v11 = type(masterVolume) ~= "number" and 1 or math.clamp(masterVolume, 0, 1)

	if v10 and v10.IsReady and targetInstance and parent then
		if v11 <= 0 then
			return
		end

		local v12 = whistle2.Volume * v11
		local clone = v10:Clone()
		clone.Volume = math.min(v12, 3)
		clone.TimePosition = whistle2.Start
		local voice = Instance.new("AudioFader")
		voice.Name = "Voice"
		voice.Volume = not (v12 > 3) and 1 or math.min(v12 / 3, 3)
		clone.Parent = voice
		wire(clone, voice) -- inferred equivalent call
		wire(voice, targetInstance) -- inferred equivalent call
		voice.Parent = parent
		clone:Play()
		say(string.format("whistle, slider %.2f", v11)) -- inferred equivalent call
		task.delay(whistle2.Length, function()
			TweenService:Create(voice, TweenInfo.new(whistle2.FadeOut), { Volume = 0 }):Play()
			task.delay(whistle2.FadeOut + 0.05, function()
				voice:Destroy()
			end)
		end)
	else
		say("whistle not loaded yet") -- inferred equivalent call
	end
end

local function onPitch(): boolean -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	return character == nil or character:GetAttribute("Team") ~= nil
end

function KickoffHold2.hold(p: number, flag: boolean?)
	if p - now() <= 0 then -- inferred equivalent call
		return
	end

	count += 1
	local v10 = count
	v6 = p
	v7 = false

	if v8 ~= true then
		v8 = true
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

		if playerScripts then
			for _, descendant in playerScripts:GetDescendants() do
				hold(descendant)
			end

			descendantAddedConnection = playerScripts.DescendantAdded:Connect(hold)
		end
	end

	say(string.format("held for %.2f s", p - now())) -- inferred equivalent call
	task.spawn(function()
		while count == v10 and now() < p do -- inferred equivalent call
			if onPitch() then -- inferred equivalent call
				RunService.Heartbeat:Wait()
			else
				say("off the pitch: let go") -- inferred equivalent call
				KickoffHold2.release()
				return
			end
		end

		if count ~= v10 then
			return
		end

		v6 = nil
		v7 = false

		if v8 ~= false then
			v8 = false
			LocalPlayer:FindFirstChild("PlayerScripts")

			if descendantAddedConnection then
				descendantAddedConnection:Disconnect()
				descendantAddedConnection = nil
			end

			for k, v11 in v9 do
				v11.watch:Disconnect()
				k.Enabled = v11.was
			end

			table.clear(v9)
		end

		say("on") -- inferred equivalent call

		if not (flag or v2()) then
			whistle()
		end
	end)
end

function KickoffHold2.release()
	count += 1
	v6 = nil
	v7 = false

	if v8 == false then
		return
	end

	v8 = false
	LocalPlayer:FindFirstChild("PlayerScripts")

	if descendantAddedConnection then
		descendantAddedConnection:Disconnect()
		descendantAddedConnection = nil
	end

	for k, v10 in v9 do
		v10.watch:Disconnect()
		k.Enabled = v10.was
	end

	table.clear(v9)
end

function KickoffHold2.holding(): boolean
	return v6 ~= nil
end

local function fromAttribute()
	local attribute = LocalPlayer:GetAttribute(KickoffHold.ATTR)

	if type(attribute) == "number" then
		if attribute ~= v6 and now() < attribute then -- inferred equivalent call
			KickoffHold2.hold(attribute)
			v7 = true
		end
	elseif v7 and v6 and now() < v6 - KickoffHold2.LATE then -- inferred equivalent call
		say("called off") -- inferred equivalent call
		KickoffHold2.release()
	end
end

function KickoffHold2.OnStart()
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

	local kickoffWhistle = Instance.new("Folder")
	kickoffWhistle.Name = "KickoffWhistle"
	kickoffWhistle.Archivable = false
	kickoffWhistle.Parent = SoundService
	local audioDeviceOutput = Instance.new("AudioDeviceOutput")
	audioDeviceOutput.Parent = kickoffWhistle
	local whistle2 = Instance.new("AudioPlayer")
	whistle2.Name = "Whistle"
	whistle2.Asset = "rbxassetid://" .. tostring(KickoffHold2.WHISTLE.Id)
	whistle2.Parent = kickoffWhistle
	v3 = kickoffWhistle
	v4 = audioDeviceOutput
	v5 = whistle2

	LocalPlayer:GetAttributeChangedSignal(KickoffHold.ATTR):Connect(fromAttribute)

	local function watchBody(character) -- 1 equivalent call inferred from this helper
		character:GetAttributeChangedSignal("Team"):Connect(fromAttribute)
		fromAttribute()
	end
	LocalPlayer.CharacterAdded:Connect(watchBody)

	if LocalPlayer.Character then
		watchBody(LocalPlayer.Character) -- inferred equivalent call
	end

	fromAttribute()
end

return KickoffHold2