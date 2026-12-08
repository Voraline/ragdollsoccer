local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer

local v = {
	"PrivateIdEntry",
	"TeamSelect",
	"Locker",
	"Settings",
	"Coins",
	"Shop",
	"Music",
	"Play",
	"PlayMenu",
	"ServerBrowser",
	"Clubs",
	"ClubInvite",
	"ClubJoin",
	"ReturnLobby",
	"ReturnLobbyButton",
	"FreeCoins",
	"GiftReceived",
	"MatchPack",
	"AfkNotice",
	"PracticeInviteButton",
	"PracticeInvite",
	"PracticeInviteCard",
	"PlayerStats",
	"PlayerCard",
	"HighPing",
	"ConcedeVote",
	"TeamSwitchCard",
	"EventSignup",
	"Ranked",
	"RankedInvite",
	"RankedStrip"
}

local v2 = { CloseButton = true, Done = true }

local v3 = {
	Click = { Id = "rbxassetid://15675032796", Volume = 0.55 },
	Hover = { Id = "rbxassetid://10066936758", Volume = 0.85 },
	Close = { Id = "rbxassetid://15675032796", Volume = 0.55 },
	Reward = { Id = "rbxassetid://80253153181684", Volume = 0.75 },
	Purchase = { Id = "rbxassetid://130232154285110", Volume = 0.4 }
}

local UISounds = {}

local v4 = {}
local v5 = 0
local v6 = 0
local v7 = -1e999
local v8 = nil

local object = setmetatable({}, { __mode = "k" })

local function master()
	if v8 == nil then
		v8 = false
		local soundController = script.Parent:FindFirstChild("SoundController")
		local config = soundController and soundController:FindFirstChild("Config")

		if config and config:IsA("ModuleScript") then
			local success, result = pcall(require, config)

			if success and type(result) == "table" then
				v8 = result
			end
		end
	end

	local masterVolume = v8 and v8.MasterVolume
	return if type(masterVolume) == "number" then masterVolume else 1
end

function UISounds.play(p: string)
	local v9 = v3[p]
	local v10 = v4[p]

	if not (v9 and v10) then
		return
	end

	local now = os.clock()

	if p == "Hover" then
		if now - v5 < 0.05 or now - v6 < 0.05 then
			return
		end

		v5 = now
	else
		v6 = now

		if p == "Purchase" then
			v7 = now
		end
	end

	local volume = v9.Volume * master()

	if volume <= 0 then
		return
	end

	v10.Volume = volume
	SoundService:PlayLocalSound(v10)
end

local function hook(button)
	if object[button] then
		return
	end

	object[button] = true
	local v9 = v2[button.Name] == true
	button.Activated:Connect(function()
		if v9 then
			UISounds.play("Close")
			return
		end

		v6 = os.clock()
		task.defer(function()
			if os.clock() - v7 > 0.1 then
				UISounds.play("Click")
			end
		end)
	end)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			UISounds.play("Hover")
		end
	end)
end

local function watch(folder)
	for _, button in folder:GetDescendants() do
		if button:IsA("GuiButton") then
			hook(button)
		end
	end

	folder.DescendantAdded:Connect(function(button)
		if button:IsA("GuiButton") then
			hook(button)
		end
	end)

	local flag = false
	folder:GetPropertyChangedSignal("Visible"):Connect(function()
		if folder.Visible then
			flag = true
		elseif flag then
			flag = false

			if os.clock() - v6 > 0.4 then
				UISounds.play("Close")
			end
		end
	end)
end

local function watchTopbar()
	local client = script:FindFirstAncestor("Client")
	local topbarPlus = client and client:FindFirstChild("TopbarPlus")

	if not (topbarPlus and topbarPlus:IsA("ModuleScript")) then
		return
	end

	local success, result = pcall(require, topbarPlus)

	if not success or type(result) ~= "table" then
		return
	end

	local object2 = setmetatable({}, { __mode = "k" })
	local function hookIcon(p)
		if type(p) ~= "table" or object2[p] or type(p.toggled) ~= "table" then
			return
		end

		object2[p] = true
		p.toggled:Connect(function(p2, p3)
			if p3 == "User" then
				UISounds.play(p2 and "Click" or "Close")
			end
		end)
	end

	if type(result.iconAdded) == "table" then
		result.iconAdded:Connect(hookIcon)
	end

	if type(result.getIcons) == "function" then
		for _, v9 in result.getIcons() do
			if type(v9) ~= "table" or object2[v9] or type(v9.toggled) ~= "table" then
				continue
			end

			object2[v9] = true
			v9.toggled:Connect(function(p, p2)
				if p2 == "User" then
					UISounds.play(p and "Click" or "Close")
				end
			end)
		end
	end
end

function UISounds.OnStart()
	local uiSounds = Instance.new("Folder")
	uiSounds.Name = "UISounds"

	for k, v9 in v3 do
		local sound = Instance.new("Sound")
		sound.Name = k
		sound.SoundId = v9.Id
		sound.Volume = v9.Volume
		sound.Parent = uiSounds
		v4[k] = sound
	end

	uiSounds.Parent = SoundService
	task.spawn(watchTopbar)

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local guiObjects = {}

	for _, childName in v do
		task.spawn(function()
			local guiObject = gameUI:WaitForChild(childName, 30)

			if guiObject and guiObject:IsA("GuiObject") then
				table.insert(guiObjects, guiObject)
				watch(guiObject)
			end
		end)
	end

	GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
		local selectedObject = GuiService.SelectedObject

		if not selectedObject then
			return
		end

		for _, ancestor in guiObjects do
			if selectedObject:IsDescendantOf(ancestor) then
				UISounds.play("Hover")
				break
			end
		end
	end)
end

return UISounds