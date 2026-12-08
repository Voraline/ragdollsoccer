local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require((Shared:WaitForChild("Net")))
local ServerList = require((Game:WaitForChild("ServerList")))
local ProMode = require((Game:WaitForChild("ProMode")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))

local LocalPlayer = Players.LocalPlayer

local HighPing = {
	FRAME = "HighPing",
	THRESHOLD = 180,
	SETTLE = 8,
	SAMPLE_TIME = 8,
	SAMPLE_EVERY = 0.5,
	SHOW_FOR = 15,
	CARD_X = 0.985,
	CARD_Y = 0.17,
	GAP = 0.008,
	LOWEST = 0.6,
	LOOK_EVERY = 0.2,
	MENU_PRIORITY = 1000,
	TEST_ATTR = "HighPingTest"
}

local v = {
	"TeamSelect",
	"PlayMenu",
	"ServerBrowser",
	"Settings",
	"LayoutEditor",
	"Shop",
	"Locker",
	"Clubs",
	"EmoteWheel",
	"MatchSummary",
	"MatchPack",
	"FreeCoins",
	"GiftReceived",
	"ReturnLobby",
	"ClubIntro",
	"ClubCountdown",
	"ClubRejoin",
	"Clips",
	"PlayerStats",
	"PlayerCard",
	"AfkNotice",
	"PracticeInvite",
	"Tutorial",
	"Replay",
	"EventSignup",
	"Ranked"
}

local v2 = { "PackOpening", "PracticeLoading", "FullTimeLoading", "ClubKickOffLoading" }
local v3 = { "PracticeLoading", "FullTimeLoading", "ClubKickOffLoading" }

local v4 = { "ClubInvite", "PracticeInviteCard", "RankedInvite" }

local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFC24D")
local color3 = Color3.fromHex("FF6B5E")

local v5 = 100
local v6 = 180

local PlayMenu = script.Parent:FindFirstChild("PlayMenu")
local servers = PlayMenu and PlayMenu:FindFirstChild("Servers")

if servers and servers:IsA("ModuleScript") then
	local success, result = pcall(require, servers)

	if success and type(result) == "table" then
		if type(result.GOOD_PING) == "number" then
			v5 = result.GOOD_PING
		end

		if type(result.OK_PING) == "number" then
			v6 = result.OK_PING
		end
	end
end

local function usingGamepad(): boolean
	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and result then
		return result == Enum.PreferredInput.Gamepad
	end

	return string.find(UserInputService:GetLastInputType().Name, "Gamepad") ~= nil
end

local function shows(instance)
	if not (instance and instance:IsA("GuiObject")) then
		return false
	end

	while instance do
		if instance:IsA("GuiObject") then
			if not instance.Visible then
				return false
			end
		elseif instance:IsA("LayerCollector") then
			return instance.Enabled
		end

		instance = instance.Parent
	end

	return false
end

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function offPitch() -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character

	if not (character and character:GetAttribute("Team") ~= nil) then
		return true
	end

	local lobby = script.Parent:FindFirstChild("Lobby")
	local result

	if lobby and lobby:IsA("ModuleScript") then
		local success
		success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	local benched = result and result.benched

	if type(benched) ~= "function" then
		return false
	end

	local success, result2 = pcall(benched)
	return success and result2 == true
end

local function hasGui(instance, items): boolean
	for _, childName in items do
		local layerCollector = instance:FindFirstChild(childName)

		if layerCollector and (not layerCollector:IsA("LayerCollector") or layerCollector.Enabled) then
			return true
		end
	end

	return false
end

local function covered(gameUI, playerGui)
	for _, childName in v do
		if shows(gameUI:FindFirstChild(childName)) then
			return true
		end
	end

	return hasGui(playerGui, v2)
end

local function pingNow()
	if RunService:IsStudio() then
		local attribute = workspace:GetAttribute(HighPing.TEST_ATTR)

		if type(attribute) == "number" then
			return attribute
		end
	end

	local success, networkPing = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)

	if success and type(networkPing) == "number" and networkPing > 0 then
		return networkPing * 1000
	end

	return nil
end

local function settledPing()
	local v7 = os.clock() + HighPing.SAMPLE_TIME
	local v8 = {}

	while os.clock() < v7 do
		local v9 = pingNow()

		if v9 then
			table.insert(v8, v9)
		end

		task.wait(HighPing.SAMPLE_EVERY)
	end

	if #v8 == 0 then
		return nil
	end

	table.sort(v8)
	local count = #v8

	if count % 2 == 1 then
		return v8[(count + 1) // 2]
	end

	return (v8[count // 2] + v8[count // 2 + 1]) / 2
end

local function worthOffering(p: string)
	local success, result = pcall(function()
		return Net:RemoteFunction(ServerList.ASK):InvokeServer(p)
	end)

	if not success or type(result) ~= "table" or result.ok ~= true or type(result.rows) ~= "table" then
		return false, "the server list can't be read"
	end

	local v7 = false
	local flag = false

	for _, row in result.rows do
		if not (type(row) == "table" and type(row.n) == "number" and type(row.m) == "number") then
			continue
		end

		if row.here == true then
			v7 = true
		elseif not ServerList.isFull(row) then
			flag = true
		end
	end

	if not v7 then
		return false, "this server isn't in the list (a private server)"
	end

	if flag then
		return flag, ""
	end

	return flag, "no other server with room"
end

local function settledIn(playerGui): boolean -- 2 equivalent calls inferred from this helper
	return LocalPlayer.Character ~= nil and LocalPlayer:GetAttribute("InTutorial") ~= true and not hasGui(playerGui, v3)
end

local function run()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI = playerGui:WaitForChild("GameUI", 30)
	local guiObject = gameUI and gameUI:WaitForChild(HighPing.FRAME, 10)

	if not (gameUI and guiObject and guiObject:IsA("GuiObject")) then
		warn("[HighPing] no GameUI." .. HighPing.FRAME .. ": no high ping card")
		return
	end

	local v7 = Window.new(guiObject, { startOpen = false })
	local servers2 = guiObject:FindFirstChild("Servers", true)
	local no = guiObject:FindFirstChild("No", true)
	local closeButton = guiObject:FindFirstChild("CloseButton", true)
	local value = guiObject:FindFirstChild("Value", true)
	local timer = guiObject:FindFirstChild("Timer")

	if timer then
		timer = timer:FindFirstChild("Bar")
	end

	while not settledIn(playerGui) do -- inferred equivalent call
		task.wait(0.5)
	end

	task.wait(HighPing.SETTLE)

	while not settledIn(playerGui) do -- inferred equivalent call
		task.wait(0.5)
	end

	local v8 = settledPing()

	if
		not v8
		or v8 < HighPing.THRESHOLD
		or (workspace:GetAttribute("PracticeServer") == true or workspace:GetAttribute("ClubMatch") == true)
	then
		return
	end

	local v9

	if ProMode.isPro() then
		v9 = ServerList.PRO
	else
		v9 = ServerList.MAIN
	end

	local v10, v11 = worthOffering(v9)

	if not v10 then
		print(string.format("[HighPing] ping %d ms, no card: %s", math.round(v8), v11))
		return
	end

	print(string.format("[HighPing] ping %d ms: offering the server browser", (math.round(v8))))

	if value then
		value.Text = tostring((math.round(v8)))
		local textColor

		if v8 <= v5 then
			textColor = color
		else
			textColor = if v8 <= v6 then color2 else color3
		end

		value.TextColor3 = textColor
	end

	local gamepadCursor = script.Parent:FindFirstChild("GamepadCursor")
	local result

	if gamepadCursor and gamepadCursor:IsA("ModuleScript") then
		local success
		success, result = pcall(require, gamepadCursor)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	local result2

	if result and type(result.addMenu) == "function" then
		local success
		success, result2 = pcall(result.addMenu, guiObject, { popup = true })

		if not success or type(result2) ~= "function" then
			result2 = nil
		end
	else
		result2 = nil
	end

	local flag = false
	local flag2 = false
	local SHOW_FOR = HighPing.SHOW_FOR
	local v12 = nil

	local function shownBox(playerList)
		local v13 = 1e999
		local v14 = 1e999
		local v15 = -1e999
		local v16 = -1e999
		local function take(p)
			local absolutePosition = p.AbsolutePosition
			local absoluteSize = p.AbsoluteSize

			if absoluteSize.X > 0 and absoluteSize.Y > 0 then
				local v17 = math.min(v13, absolutePosition.X)
				local v18 = math.min(v14, absolutePosition.Y)
				v13 = v17
				v14 = v18
				local v19 = math.max(v15, absolutePosition.X + absoluteSize.X)
				local v20 = math.max(v16, absolutePosition.Y + absoluteSize.Y)
				v15 = v19
				v16 = v20
			end
		end

		if playerList.BackgroundTransparency < 1 then
			local absolutePosition = playerList.AbsolutePosition
			local absoluteSize = playerList.AbsoluteSize

			if absoluteSize.X > 0 and absoluteSize.Y > 0 then
				local x = absolutePosition.X
				v13 = math.min(v13, x)
				local y = absolutePosition.Y
				v14 = math.min(v14, y)
				local v17 = absolutePosition.X + absoluteSize.X
				v15 = math.max(v15, v17)
				local v18 = absolutePosition.Y + absoluteSize.Y
				v16 = math.max(v16, v18)
			end
		end

		for _, guiObject2 in playerList:GetChildren() do
			if not (guiObject2:IsA("GuiObject") and guiObject2.Visible) then
				continue
			end

			local absolutePosition = guiObject2.AbsolutePosition
			local absoluteSize = guiObject2.AbsoluteSize

			if not (absoluteSize.X > 0 and absoluteSize.Y > 0) then
				continue
			end

			local x = absolutePosition.X
			v13 = math.min(v13, x)
			local y = absolutePosition.Y
			v14 = math.min(v14, y)
			local v17 = absolutePosition.X + absoluteSize.X
			v15 = math.max(v15, v17)
			local v18 = absolutePosition.Y + absoluteSize.Y
			v16 = math.max(v16, v18)
		end

		local v17

		if v13 < v15 and v14 < v16 then
			return (Rect.new(v13, v14, v15, v16))
		end

		return v17
	end

	local v13 = nil
	local v14 = nil
	local function place()
		local absoluteSize = gameUI.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local absolutePosition = gameUI.AbsolutePosition
		local absoluteSize2 = guiObject.AbsoluteSize
		local v15 = HighPing.GAP * absoluteSize.Y
		local v16 = HighPing.CARD_X * absoluteSize.X + absolutePosition.X
		local v17 = HighPing.CARD_Y * absoluteSize.Y + absolutePosition.Y

		local playerList = gameUI:FindFirstChild("PlayerList")
		local v18

		if playerList and shows(playerList) then
			v18 = shownBox(playerList)
		end

		if
			v18
			and v16 - absoluteSize2.X < v18.Max.X
			and v18.Min.X < v16
			and v17 < v18.Max.Y
			and v18.Min.Y < v17 + absoluteSize2.Y
		then
			if v18.Max.Y + v15 + absoluteSize2.Y <= absolutePosition.Y + HighPing.LOWEST * absoluteSize.Y then
				v17 = v18.Max.Y + v15
			else
				v16 = v18.Min.X - v15
			end
		end

		for _, childName in v4 do
			local child = gameUI:FindFirstChild(childName)

			if not (child and child ~= guiObject and shows(child)) then
				continue
			end

			local absolutePosition2 = child.AbsolutePosition
			local absoluteSize3 = child.AbsoluteSize

			if not (v16 - absoluteSize2.X < absolutePosition2.X + absoluteSize3.X and absolutePosition2.X < v16 and v17 < absolutePosition2.Y + absoluteSize3.Y and absolutePosition2.Y < v17 + absoluteSize2.Y) then
				continue
			end

			v17 = absolutePosition2.Y + absoluteSize3.Y + v15
		end

		guiObject.AnchorPoint = Vector2.new(1, 0)
		local udim = UDim2.fromScale(
			(v16 - absolutePosition.X) / absoluteSize.X,
			(v17 - absolutePosition.Y) / absoluteSize.Y
		)

		if v13 and math.abs(v13.X.Scale - udim.X.Scale) < 0.001 and math.abs(v13.Y.Scale - udim.Y.Scale) < 0.001 then
			return
		end

		if v14 then
			v14:Cancel()
			v14 = nil
		end

		if flag2 and v13 then
			local tween = TweenService:Create(guiObject, tweenInfo, { Position = udim })
			v14 = tween
			tween:Play()
		else
			guiObject.Position = udim
		end

		v13 = udim
	end

	local function stopBar() -- 2 equivalent calls inferred from this helper
		if v12 then
			v12:Cancel()
			v12 = nil
		end

		if timer then
			timer.Size = UDim2.fromScale(math.clamp(SHOW_FOR / HighPing.SHOW_FOR, 0, 1), 1)
		end
	end

	local function letGoOfSelection() -- 1 equivalent call inferred from this helper
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(guiObject) then
			GuiService.SelectedObject = nil
		end
	end

	local function show()
		if flag2 then
			return
		end

		v13 = nil
		pcall(place)
		flag2 = true
		v7:open()
		stopBar() -- inferred equivalent call

		if timer and SHOW_FOR > 0 then
			local tween = TweenService:Create(timer, TweenInfo.new(SHOW_FOR, Enum.EasingStyle.Linear), {
				Size = UDim2.fromScale(0, 1)
			})
			v12 = tween
			tween:Play()
		end

		if usingGamepad() and servers2 then
			GuiService.SelectedObject = servers2
		end
	end

	local function hide() -- 2 equivalent calls inferred from this helper
		if not flag2 then
			return
		end

		flag2 = false
		stopBar() -- inferred equivalent call
		v7:close()
		letGoOfSelection() -- inferred equivalent call
	end

	local function finish() -- 3 equivalent calls inferred from this helper
		if flag then
			return
		end

		flag = true
		hide() -- inferred equivalent call

		if result2 then
			result2()
			result2 = nil
		end
	end

	local function sinkWhileOpen(result3)
		local highPingMenu = InputActions.new("HighPingMenu", {
			Priority = HighPing.MENU_PRIORITY,
			Sink = true,
			Enabled = false
		})
		highPingMenu:Bind("Window", {
			Bindings = {
				Enum.KeyCode.MouseLeftButton,
				Enum.KeyCode.ButtonA,
				Enum.KeyCode.ButtonB,
				Enum.KeyCode.ButtonX,
				Enum.KeyCode.ButtonY,
				Enum.KeyCode.ButtonL1,
				Enum.KeyCode.ButtonL2,
				Enum.KeyCode.ButtonR1,
				Enum.KeyCode.ButtonR2,
				Enum.KeyCode.ButtonL3
			}
		})

		highPingMenu:SetEnabled(true)
		task.spawn(function()
			while result3.isOpen() do
				task.wait(0.1)
			end

			highPingMenu:Destroy()
		end)
	end

	local function openBrowser()
		if flag then
			return
		end

		finish() -- inferred equivalent call
		local playMenu = script.Parent:FindFirstChild("PlayMenu")
		local result3

		if playMenu and playMenu:IsA("ModuleScript") then
			local success
			success, result3 = pcall(require, playMenu)

			if not success or type(result3) ~= "table" then
				result3 = nil
			end
		end

		if not result3 or type(result3.openServers) ~= "function" then
			warn("[HighPing] Client.Game.PlayMenu.openServers isn't there: the server browser can't open from the card")
			return
		end

		local v15 = not offPitch() -- inferred equivalent call

		local success, result4 = pcall(result3.openServers, v9)

		if not success or result4 ~= true then
			warn("[HighPing] the server browser didn't open: " .. tostring(result4))
		elseif v15 and type(result3.isOpen) == "function" then
			sinkWhileOpen(result3)
		end
	end

	if servers2 then
		Button.bind(servers2, { onActivated = openBrowser })
	end

	if no then
		Button.bind(no, { onActivated = finish })
	end

	if closeButton then
		closeButton.Activated:Connect(finish)
	end

	local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and flag2 and offPitch() then -- inferred equivalent call
			finish() -- inferred equivalent call
		end
	end)

	local v15 = os.clock()

	while not flag and SHOW_FOR > 0 do
		task.wait(HighPing.LOOK_EVERY)
		local now = os.clock()

		if flag2 then
			SHOW_FOR -= now - v15
		end

		local v16 = not covered(gameUI, playerGui)

		if v16 then
			if
				LocalPlayer:GetAttribute("InTutorial") == true
				or LocalPlayer:GetAttribute("QuietLobby") == true
				or LocalPlayer.Character == nil
			then
				v16 = false
			else
				v16 = not usingGamepad() or offPitch() -- inferred equivalent call
			end
		end

		if flag then
			break
		end

		if v16 and SHOW_FOR > 0 then
			show()
			pcall(place)
		else
			hide() -- inferred equivalent call
		end

		v15 = now
	end

	finish() -- inferred equivalent call
	inputBeganConnection:Disconnect()
end

function HighPing.OnStart()
	task.spawn(run)
end

return HighPing