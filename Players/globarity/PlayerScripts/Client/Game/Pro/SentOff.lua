local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ProMode = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("ProMode")))
local parent = script.Parent.Parent
local Lobby = require((parent:WaitForChild("Lobby")))
local Alert = require((parent:WaitForChild("UI"):WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local SentOff = {
	EVERY = 0.2,
	BOARDS = { "PackIndex_", "Featured_", "DailyFeatured_", "DailyPackIndex" },
	SCENES = { "Locker" },
	NO_PICK = "You're sent off. You'll be back on the pitch when the timer runs out.",
	PULSE = 1.1,
	REST_FROM = 86400,
	REST = "REST OF MATCH"
}

local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function panel()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local pro = gameUI and gameUI:FindFirstChild("Pro")
	local sentOff = pro and pro:FindFirstChild("SentOff")
	return if sentOff and sentOff:IsA("GuiObject") then sentOff else nil
end

local function boardUp(): boolean
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

	if not playerGui then
		return false
	end

	for _, billboardGui in playerGui:GetChildren() do
		if not (billboardGui:IsA("BillboardGui") and billboardGui.Enabled) then
			continue
		end

		for _, v in SentOff.BOARDS do
			if billboardGui.Name:sub(1, #v) == v then
				return true
			end
		end
	end

	return false
end

local v = nil
local function sceneUp(): boolean
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")

	if gameUI then
		for _, childName in SentOff.SCENES do
			local guiObject = gameUI:FindFirstChild(childName)

			if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
				return true
			end
		end
	end

	if v == nil then
		local instantReplay = parent:FindFirstChild("InstantReplay")
		local success, result = pcall(require, instantReplay)

		if not success or type(result) ~= "table" then
			result = false
		end

		v = result
	end

	local playing

	if v then
		playing = v.playing
	end

	return type(playing) == "function" and playing() == true
end

local function pop(parent2)
	local sentOffPulse = parent2:FindFirstChild("SentOffPulse")

	if not (sentOffPulse and sentOffPulse:IsA("UIScale")) then
		sentOffPulse = Instance.new("UIScale")
		sentOffPulse.Name = "SentOffPulse"
		sentOffPulse.Parent = parent2
	end

	local tween = TweenService:Create(sentOffPulse, tweenInfo, { Scale = SentOff.PULSE })
	tween.Completed:Connect(function(p)
		if p == Enum.PlaybackState.Completed then
			TweenService:Create(sentOffPulse, tweenInfo2, { Scale = 1 }):Play()
		end
	end)
	tween:Play()
end

function SentOff.start()
	function Lobby.benched(): boolean
		return LocalPlayer:GetAttribute(ProMode.SENT_OFF) ~= nil
	end

	function Lobby.benchedPick()
		Alert.show(SentOff.NO_PICK, 4)
		local parent2 = panel()

		if parent2 and parent2.Visible then
			pop(parent2)
		end
	end
	task.spawn(function()
		while true do
			local v2 = panel()

			if v2 then
				local attribute = LocalPlayer:GetAttribute(ProMode.SENT_OFF)
				local v3 = type(attribute) == "number"

				if v3 then
					local v4 = math.max(math.ceil(attribute - workspace:GetServerTimeNow()), 0)
					local time = v2:FindFirstChild("Time", true)

					if time and time:IsA("TextLabel") then
						local text

						if SentOff.REST_FROM < v4 then
							text = SentOff.REST
						else
							text = string.format("%d:%02d", v4 // 60, v4 % 60)
						end

						time.Text = text
					end
				end

				local visible = v3 and not (boardUp() or sceneUp())

				if v2.Visible ~= visible then
					v2.Visible = visible
				end
			end

			task.wait(SentOff.EVERY)
		end
	end)
end

return SentOff