local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ProMode = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("ProMode")))
local Pitch = require((ReplicatedStorage.Shared.Game.ProMode:WaitForChild("Pitch")))

local LocalPlayer = Players.LocalPlayer

local Hud = {}
Hud.BANNER_SHOW = 3.2
Hud.GOAL_BANNERS = {
	GOAL = true,
	["NO GOAL"] = true,
	["VAR CHECK"] = true,
	SCORED = true,
	MISSED = true
}
Hud.WHISTLES = {
	short = { id = "rbxassetid://9118113825", volume = 1.4, length = 0.9 },
	foul = { id = "rbxassetid://9117261163", volume = 1.5 },
	goal = { id = "rbxassetid://9117261163", volume = 1.2 },
	["end"] = { id = "rbxassetid://9117259635", volume = 1.6 }
}

Hud.WHISTLE_FALLOFF = {
	[0] = 1,
	[60] = 1,
	[180] = 0.7,
	[350] = 0.4,
	[600] = 0.15,
	[900] = 0
}
Hud.WHISTLE_LATE = 1
Hud.WHISTLE_GAP = 0.25
Hud.CARD = { Yellow = Color3.fromRGB(255, 214, 10), Red = Color3.fromRGB(222, 32, 40) }
Hud.RING_COLOR = Color3.fromRGB(255, 249, 235)

local child = nil
local v = nil
local v2 = 0
local flag = false

local v3 = nil
local function clubSides()
	if v3 ~= nil then
		return v3 or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage2:FindFirstChild("Shared")
	local Game = Shared and Shared:FindFirstChild("Game")
	local clubSides2 = Game and Game:FindFirstChild("ClubSides")
	local v4

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v4 = require(clubSides2)
	else
		v4 = false
	end

	v3 = v4

	return v3 or nil
end

local v4 = {}

local v5 = {}

local v6 = nil
local nows = {}
local v7 = nil

local function v8(): boolean
	return false
end

local function find(instance, items) -- 10 equivalent calls inferred from this helper
	for _, childName in items do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(items, text: string)
	local label = find(v, items) -- inferred equivalent call

	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

function Hud.frame()
	return v
end

local function showBanner()
	local parent = find(v, { "Banner" }) -- inferred equivalent call

	if not parent then
		return
	end

	local banner = child:GetAttribute("Banner")
	local bannerSub = child:GetAttribute("BannerSub")
	local bannerAt = child:GetAttribute("BannerAt")

	if type(banner) ~= "string" or banner == "" or type(bannerAt) ~= "number" or Hud.GOAL_BANNERS[banner] and v8() then
		parent.Visible = false
		return
	end

	local label = find(v, { "Banner", "Title", "Label" }) -- inferred equivalent call

	if label and label:IsA("TextLabel") then
		label.Text = banner
	end

	local v9 = find(parent, { "Sub" }) -- inferred equivalent call
	local text = type(bannerSub) ~= "string" and "" or bannerSub
	local label2 = find(v, { "Banner", "Sub", "Label" }) -- inferred equivalent call

	if label2 and label2:IsA("TextLabel") then
		label2.Text = text
	end

	local label3 = find(v, { "Banner", "Sub", "Label" }) -- inferred equivalent call

	if label3 and label3:IsA("TextLabel") then
		local bannerSubPattern = child:GetAttribute("BannerSubPattern")
		local v10

		if type(bannerSubPattern) == "string" then
			v10 = clubSides()
		end

		if v10 then
			local Unpack, v11 = v10.unpack(bannerSubPattern)
			label3.AutoLocalize = false
			local fill = v10.fill(Unpack or "", v11)
			local v12

			if Unpack == "{1}" then
				v12 = v11[1] == (v10.rawName or v10.teamName)("Blue") and "Blue"
					or v11[1] == (v10.rawName or v10.teamName)("Red") and "Red"
					or nil
			end

			if v12 then
				v10.fitName(label3, v12, fill)
			else
				v10.unfit(label3)
				label3.Text = fill
			end

			flag = true
		elseif flag then
			flag = false
			label3.AutoLocalize = true
			local v11 = clubSides()

			if v11 then
				v11.unfit(label3)
			end
		end
	end

	if v9 then
		v9.Visible = type(bannerSub) == "string" and bannerSub ~= ""
	end

	local v10 = find(parent, { "Title", "Card" }) -- inferred equivalent call

	if v10 then
		local visible = banner == "YELLOW CARD" or banner == "RED CARD"
		v10.Visible = visible

		if visible then
			local backgroundColor

			if banner == "RED CARD" then
				backgroundColor = Hud.CARD.Red
			else
				backgroundColor = Hud.CARD.Yellow
			end

			v10.BackgroundColor3 = backgroundColor
		end
	end

	local v11 = not parent.Visible
	parent.Visible = true
	v2 = os.clock()

	if v11 then
		local uiScale = parent:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		uiScale.Parent = parent
		uiScale.Scale = 0.85
		TweenService:Create(uiScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end

	local v12 = v2
	task.delay(Hud.BANNER_SHOW, function()
		if v2 == v12 then
			parent.Visible = false
		end
	end)
end

local function showShootout()
	local v9 = find(v, { "Shootout" }) -- inferred equivalent call

	if not v9 then
		return
	end

	local shootout = child:GetAttribute("Shootout")

	if type(shootout) ~= "string" or shootout == "" then
		v9.Visible = false
		return
	end

	v9.Visible = true

	local v10 = clubSides()

	if v10 then
		for _, v11 in { "Blue", "Red" } do
			local guiObject = find(v9, { v11, "Tag" }) -- inferred equivalent call
			local label = guiObject and guiObject:FindFirstChild("Label")

			if not (guiObject and guiObject:IsA("GuiObject") and label and label:IsA("TextLabel")) then
				continue
			end

			v10.paintTag(guiObject, label, v11)
		end
	end

	for k, v11 in string.gmatch(shootout, "(%a+):([xo%-]+)") do
		local parent = find(v9, { k, "Kicks" }) -- inferred equivalent call
		local sample = parent and parent:FindFirstChild("Sample")

		if not (parent and sample and sample:IsA("GuiObject")) then
			continue
		end

		for _, guiObject in parent:GetChildren() do
			if guiObject:IsA("GuiObject") and guiObject.Name ~= "Sample" then
				guiObject:Destroy()
			end
		end

		for i = math.max(1, #v11 - 4), #v11 do
			local v12 = string.sub(v11, i, i)
			local clone = sample:Clone()
			clone.Name = string.format("%02d", i)
			clone.Visible = true
			local backgroundColor

			if v12 == "x" then
				backgroundColor = Color3.fromHex("2BFFAC")
			elseif v12 == "o" then
				backgroundColor = Hud.CARD.Red
			else
				backgroundColor = Color3.fromHex("FFF9EB")
			end

			clone.BackgroundColor3 = backgroundColor
			clone.Parent = parent
		end
	end
end

local function whistleRecording(id: string) -- 1 equivalent call inferred from this helper
	local whistle = v5[id]

	if whistle then
		return whistle
	end

	whistle = Instance.new("AudioPlayer")
	whistle.Name = "Whistle"
	whistle.Asset = id
	whistle.Parent = script
	v5[id] = whistle

	return whistle
end

function Hud.whistle(p: string)
	local now = os.clock()

	if now - (nows[p] or -1e999) < Hud.WHISTLE_GAP then
		return
	end

	nows[p] = now

	local v9 = v6

	if v9 then
		v6 = nil
		TweenService:Create(v9.player, TweenInfo.new(0.08), { Volume = 0 }):Play()
		task.delay(0.1, function()
			v9.out:Destroy()
		end)
	end

	local v10 = Hud.WHISTLES[p] or Hud.WHISTLES.short

	local CollectionService = game:GetService("CollectionService")
	local parent = nil

	for _, v11 in CollectionService:GetTagged(ProMode.REFEREE_TAG) do
		if v11:GetAttribute(ProMode.REFEREE_ROLE) ~= "Head" then
			continue
		end

		local head = v11:FindFirstChild("Head")

		if head and head:IsA("BasePart") then
			parent = head
		end
	end

	local v11 = (not v7 or type(v7.MasterVolume) ~= "number") and 1 or math.clamp(v7.MasterVolume, 0, 1)
	local clone = whistleRecording(v10.id):Clone() -- inferred equivalent call
	clone.Volume = v10.volume * v11
	local whistle

	if parent then
		whistle = Instance.new("AudioEmitter")
		whistle.Name = "Whistle"
		whistle:SetDistanceAttenuation(Hud.WHISTLE_FALLOFF)
		whistle.Parent = parent
	else
		whistle = Instance.new("AudioDeviceOutput")
		whistle.Parent = script
	end

	clone.Parent = whistle
	local wire = Instance.new("Wire")
	wire.SourceInstance = clone
	wire.TargetInstance = whistle
	wire.Parent = clone
	clone:Play()
	local v12 = { player = clone, out = whistle }
	v6 = v12

	if v10.length then
		task.delay(v10.length, function()
			TweenService:Create(clone, TweenInfo.new(0.15), { Volume = 0 }):Play()
		end)
	end

	task.delay(4, function()
		if v6 == v12 then
			v6 = nil
		end

		whistle:Destroy()
	end)
end

local function clearRing() -- 1 equivalent call inferred from this helper
	for _, v9 in v4 do
		v9:Destroy()
	end

	table.clear(v4)
end

local function dash(cframe: CFrame, magnitude: number) -- 1 equivalent call inferred from this helper
	local proRestartLine = Instance.new("Part")
	proRestartLine.Name = "ProRestartLine"
	proRestartLine.Anchored = true
	proRestartLine.CanCollide = false
	proRestartLine.CanQuery = false
	proRestartLine.CanTouch = false
	proRestartLine.CastShadow = false
	proRestartLine.Material = Enum.Material.SmoothPlastic
	proRestartLine.Color = Hud.RING_COLOR
	proRestartLine.Transparency = 0.45
	proRestartLine.Size = Vector3.new(magnitude, 0.04, 0.35)
	proRestartLine.CFrame = cframe
	proRestartLine.Parent = workspace
	table.insert(v4, proRestartLine)
end

local function showRing()
	clearRing() -- inferred equivalent call
	local ring = child:GetAttribute("Ring")
	local ringAt = child:GetAttribute("RingAt")
	child:GetAttribute("Box")
	local v9 = Pitch.get()

	if not v9 then
		return
	end

	local v10 = v9.groundY + 0.06

	if type(ring) == "number" and ring > 0 and typeof(ringAt) == "Vector3" then
		for i = 1, 48, 2 do
			local v11 = (i - 1) / 48 * 3.141592653589793 * 2
			local v12 = i / 48 * 3.141592653589793 * 2
			local vector3 = Vector3.new(ringAt.X + math.cos(v11) * ring, v10, ringAt.Z + math.sin(v11) * ring)
			local vector3_2 = Vector3.new(ringAt.X + math.cos(v12) * ring, v10, ringAt.Z + math.sin(v12) * ring)
			dash( -- inferred equivalent call
				CFrame.fromMatrix((vector3 + vector3_2) / 2, (vector3_2 - vector3).Unit, Vector3.new(0, 1, 0)),
				(vector3_2 - vector3).Magnitude
			)
		end
	end
end

function Hud.start(p)
	child = ReplicatedStorage:WaitForChild(ProMode.STATE)
	local soundController = script.Parent.Parent:FindFirstChild("SoundController")
	local config = soundController and soundController:FindFirstChild("Config")

	if config and config:IsA("ModuleScript") then
		local module = require(config)
		v7 = module
	end

	local lobby = script.Parent.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.isIn) == "function" then
			v8 = result.isIn
		end
	end

	for _, v9 in Hud.WHISTLES do
		local id = v9.id

		if v5[id] then
			continue
		end

		local whistle = Instance.new("AudioPlayer")
		whistle.Name = "Whistle"
		whistle.Asset = id
		whistle.Parent = script
		v5[id] = whistle
	end

	p.OnClientEvent:Connect(function(p2: string, p3)
		if p2 == "Whistle" and type(p3) == "table" then
			if type(p3.sentAt) == "number" and workspace:GetServerTimeNow() - p3.sentAt > Hud.WHISTLE_LATE then
				return
			end

			if p3.kind == "goal" and v8() then
				return
			end

			Hud.whistle(p3.kind)
		end
	end)
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI", 30)
	local pro = gameUI and gameUI:WaitForChild("Pro", 10)

	if pro and pro:IsA("Frame") then
		v = pro
		pro.Visible = true
	else
		warn("[Pro] no GameUI.Pro: the Pro match's banners won't show")
	end

	child:GetAttributeChangedSignal("BannerAt"):Connect(showBanner)
	child:GetAttributeChangedSignal("Shootout"):Connect(showShootout)
	child:GetAttributeChangedSignal("Ring"):Connect(showRing)
	showShootout()
	showRing()

	local bannerAt = child:GetAttribute("BannerAt")

	if type(bannerAt) == "number" and workspace:GetServerTimeNow() - bannerAt < Hud.BANNER_SHOW then
		showBanner()
	end
end

return Hud