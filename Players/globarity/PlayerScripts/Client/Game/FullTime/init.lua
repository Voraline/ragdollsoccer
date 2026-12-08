local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local FullTime = require((Game:WaitForChild("FullTime")))

local LocalPlayer = Players.LocalPlayer

local FullTime2 = {
	VOLUME = 1.2,
	REFEREE_VOLUME = 1.6,
	FALLOFF = {
		[0] = 1,
		[60] = 1,
		[180] = 0.7,
		[350] = 0.4,
		[600] = 0.15,
		[900] = 0
	},
	MIN_BLACK = 0.9,
	SETTLE = 0.3,
	BODY_MAX = 6,
	SENT_MAX = 6,
	GIVE_UP = 18,
	HOLD_MAX = 3
}

local v = nil
local v2 = nil
local v3 = nil
local v4 = nil
local flag = false
local v5 = false
local v6 = false

local function refereeHead()
	local proMode = Game:FindFirstChild("ProMode")

	if not (proMode and proMode:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, proMode)

	if not success or type(result) ~= "table" or not result.REFEREE_TAG then
		return nil
	end

	for _, v7 in CollectionService:GetTagged(result.REFEREE_TAG) do
		if v7:GetAttribute(result.REFEREE_ROLE) ~= "Head" then
			continue
		end

		local head = v7:FindFirstChild("Head")

		if head and head:IsA("BasePart") then
			return head
		end
	end

	return nil
end

local function blast(p, volume: number, duration: number?)
	local v7 = v3

	if not (v7 and p.Parent) then
		return
	end

	local finalWhistle = v7:Clone()
	finalWhistle.Name = "FinalWhistle"
	finalWhistle.Volume = volume
	finalWhistle.TimePosition = FullTime.WHISTLE_FROM
	finalWhistle.Parent = p
	local wire = Instance.new("Wire")
	wire.SourceInstance = finalWhistle
	wire.TargetInstance = p
	wire.Parent = finalWhistle
	finalWhistle:Play()

	if duration then
		task.delay(duration, function()
			TweenService:Create(finalWhistle, TweenInfo.new(FullTime.CUT_FADE), { Volume = 0 }):Play()
		end)
	end

	local v8

	if duration then
		v8 = duration + FullTime.CUT_FADE
	else
		v8 = FullTime.WHISTLE_END - FullTime.WHISTLE_FROM
	end

	task.delay(v8 + 0.2, function()
		finalWhistle:Destroy()
	end)
end

local function whistle(p: number)
	local matchEndAlert = script.Parent:FindFirstChild("MatchEndAlert")

	if matchEndAlert and matchEndAlert:IsA("ModuleScript") then
		local success, result = pcall(function()
			local module = require(matchEndAlert)
			module.show(p - workspace:GetServerTimeNow())
		end)

		if not success then
			warn("[FullTime] match end alert: " .. tostring(result))
		end
	end

	local v7 = (not v4 or type(v4.MasterVolume) ~= "number") and 1 or math.clamp(v4.MasterVolume, 0, 1)
	local parent = refereeHead()
	local finalWhistle, v8

	if parent then
		finalWhistle = Instance.new("AudioEmitter")
		finalWhistle.Name = "FinalWhistle"
		finalWhistle:SetDistanceAttenuation(FullTime2.FALLOFF)
		finalWhistle.Parent = parent

		v8 = FullTime2.REFEREE_VOLUME * v7
	else
		finalWhistle = Instance.new("AudioDeviceOutput")
		finalWhistle.Name = "FinalWhistle"
		finalWhistle.Parent = script

		v8 = FullTime2.VOLUME * v7
	end

	for _, v9 in FullTime.BLASTS do
		task.delay(math.max(0, p + v9.at - workspace:GetServerTimeNow()), blast, finalWhistle, v8, v9.hold)
	end

	task.delay(math.max(0, p - workspace:GetServerTimeNow()) + FullTime.whistleLength() + 1, function()
		finalWhistle:Destroy()
	end)
end

FullTime2.whistle = whistle

local function screenModule()
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")

	if not (screen and screen:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, screen)
	return if success then result else nil
end

local function cover()
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
	local result

	if screen and screen:IsA("ModuleScript") then
		local success
		success, result = pcall(require, screen)

		if not success then
			result = nil
		end
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not (result and playerGui) then
		return nil
	end

	local character = LocalPlayer.Character
	local build = result.build

	if not (character and character:FindFirstChild("Head")) then
		character = nil
	end

	local parent = build(character)
	parent.Name = FullTime.SCREEN
	local fade = Instance.new("Frame")
	fade.Name = "Fade"
	fade.BackgroundColor3 = result.BLACK
	fade.BackgroundTransparency = 1
	fade.BorderSizePixel = 0
	fade.Size = UDim2.fromScale(1, 1)
	fade.ZIndex = 1
	fade.Parent = parent
	parent.Parent = playerGui

	result.adopt(parent)
	local top = parent:FindFirstChild("Top")
	local bottom = parent:FindFirstChild("Bottom")

	if top and top:IsA("GuiObject") then
		top.Position = UDim2.fromScale(0, -0.505)
	end

	if bottom and bottom:IsA("GuiObject") then
		bottom.Position = UDim2.fromScale(0, 1.505)
	end

	local player = parent:FindFirstChild("Player")

	if player and player:IsA("ViewportFrame") then
		player.ImageTransparency = 1
	end

	TweenService:Create(fade, TweenInfo.new(FullTime.FADE_IN, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		BackgroundTransparency = 0
	}):Play()
	task.wait(FullTime.FADE_IN)

	if player and player:IsA("ViewportFrame") then
		TweenService:Create(player, TweenInfo.new(result.FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ImageTransparency = 0
		}):Play()
	end

	return parent
end

local function uncover(instance)
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
	local result

	if screen and screen:IsA("ModuleScript") then
		local success
		success, result = pcall(require, screen)

		if not success then
			result = nil
		end
	else
		result = nil
	end

	local fade = instance:FindFirstChild("Fade")
	local player = instance:FindFirstChild("Player")
	local tweenInfo = TweenInfo.new(FullTime.FADE_OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

	if player and player:IsA("ViewportFrame") then
		TweenService:Create(player, tweenInfo, { ImageTransparency = 1 }):Play()
	end

	if fade and fade:IsA("Frame") then
		TweenService:Create(fade, tweenInfo, { BackgroundTransparency = 1 }):Play()
	end

	task.wait(FullTime.FADE_OUT)

	task.spawn(function()
		local v7

		if result == nil then
			v7 = false
		else
			v7 = pcall(result.open, instance)
		end

		if not v7 then
			instance:Destroy()
		end
	end)
end

local function releaseSummary() -- 3 equivalent calls inferred from this helper
	v5 = false

	if v2 and type(v2.release) == "function" then
		local success, result = pcall(v2.release)

		if not success then
			warn("[FullTime] match summary: " .. tostring(result))
		end
	end
end

local function willRun() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local v7 = FullTime.on()

	if v7 then
		if character == nil or character:GetAttribute("Team") == nil then
			return false
		end

		return LocalPlayer:GetAttribute("InTutorial") ~= true
	end

	return v7
end

local function gate(): boolean
	if flag then
		v5 = true
		return true
	end

	if not willRun() then -- inferred equivalent call
		return false
	end

	v5 = true
	task.delay(FullTime2.HOLD_MAX, function()
		if v5 and not flag then
			releaseSummary() -- inferred equivalent call
		end
	end)
	return true
end

local function waitFor(p: number, callback)
	local lastTime = os.clock()

	while os.clock() - lastTime < p do
		if callback() then
			return true
		end

		task.wait(0.05)
	end

	return callback()
end

local function inLobby()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	return character ~= nil
		and characterRoot ~= nil
		and character:GetAttribute("Team") == nil
		and character:IsDescendantOf(workspace)
end

local function play(p: number)
	flag = true
	v6 = false
	local success, result = pcall(whistle, p)

	if not success then
		warn("[FullTime] whistle: " .. tostring(result))
	end

	local v7 = nil
	local success2, result2 = pcall(function()
		task.wait(math.max(0, p - workspace:GetServerTimeNow()) + FullTime.whistleLength() + FullTime.PAUSE)
		v7 = cover()
		local lastTime = os.clock()
		v:FireServer("covered")
		waitFor(FullTime2.SENT_MAX, function()
			return v6
		end)

		if waitFor(FullTime2.BODY_MAX, inLobby) then
			task.wait(FullTime2.SETTLE)
		end

		task.wait((math.max(0, FullTime2.MIN_BLACK - (os.clock() - lastTime))))
	end)

	if not success2 then
		warn("[FullTime] " .. tostring(result2))
	end

	flag = false
	releaseSummary() -- inferred equivalent call
	local v8 = v7

	if v8 and not pcall(uncover, v8) and v8.Parent then
		v8:Destroy()
	end
end

function FullTime2.OnStart()
	local soundController = script.Parent:FindFirstChild("SoundController")
	local config = soundController and soundController:FindFirstChild("Config")

	if config and config:IsA("ModuleScript") then
		local success, result = pcall(require, config)

		if not success then
			result = nil
		end

		v4 = result
	end

	local finalWhistle = Instance.new("AudioPlayer")
	finalWhistle.Name = "FinalWhistle"
	finalWhistle.Asset = FullTime.WHISTLE
	finalWhistle.Parent = script
	v3 = finalWhistle

	local matchSummary = script.Parent:FindFirstChild("MatchSummary")

	if matchSummary and matchSummary:IsA("ModuleScript") then
		local success, result = pcall(require, matchSummary)

		if success and type(result) == "table" then
			v2 = result
			result.gate = gate
		end
	end

	v = Net:RemoteEvent(FullTime.REMOTE)
	v.OnClientEvent:Connect(function(p: string, value)
		if p == "whistle" and type(value) == "number" and not flag then
			task.spawn(play, value)

			task.delay(FullTime2.GIVE_UP, function()
				local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
				local screenGui = playerGui and playerGui:FindFirstChild(FullTime.SCREEN)

				if flag and screenGui and screenGui:IsA("ScreenGui") then
					flag = false
					releaseSummary() -- inferred equivalent call
					pcall(uncover, screenGui)
				end
			end)
		elseif p == "sent" then
			v6 = true
		end
	end)
end

return FullTime2