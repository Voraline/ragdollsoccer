local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local TeamSwitch = require((Game:WaitForChild("TeamSwitch")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local TeamSwitch2 = {}
TeamSwitch2.CARD_X = 0.985
TeamSwitch2.CARD_Y = 0.13
TeamSwitch2.GAP = 0.008
TeamSwitch2.PRIORITY = 1001
TeamSwitch2.ALERT_FOR = 4
TeamSwitch2.COLORS = { Blue = Color3.fromRGB(52, 84, 218), Red = Color3.fromRGB(218, 52, 60) }

local v = nil
local function clubSides()
	if v ~= nil then
		return v or nil
	end

	local Shared2 = ReplicatedStorage:FindFirstChild("Shared")
	local Game2 = Shared2 and Shared2:FindFirstChild("Game")
	local clubSides2 = Game2 and Game2:FindFirstChild("ClubSides")
	local v2

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v2 = require(clubSides2)
	else
		v2 = false
	end

	v = v2

	return v or nil
end

local function colourSides() -- 2 equivalent calls inferred from this helper
	local v2 = clubSides()

	if v2 and v2.colorSides and v2.colorSides() == true then
		return v2
	end

	return nil
end

TeamSwitch2.MENU_PRIORITY = 200
TeamSwitch2.ALWAYS_ON = { ReturnLobby = true, TeamSwitch = true, TeamSwitchCard = true }

local v2 = { "Head", "Chest", "LeftUpperArm", "RightUpperArm" }

local function preferredInput()
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		local name = result.Name
		return if name == "MicroGamepad" then "Gamepad" else name
	elseif UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Touch"
	else
		return "KeyboardAndMouse"
	end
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

local function shownBox(playerList)
	local v3 = 1e999
	local v4 = 1e999
	local v5 = -1e999
	local v6 = -1e999
	local function take(p)
		local absolutePosition = p.AbsolutePosition
		local absoluteSize = p.AbsoluteSize

		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			local v7 = math.min(v3, absolutePosition.X)
			local v8 = math.min(v4, absolutePosition.Y)
			v3 = v7
			v4 = v8
			local v9 = math.max(v5, absolutePosition.X + absoluteSize.X)
			local v10 = math.max(v6, absolutePosition.Y + absoluteSize.Y)
			v5 = v9
			v6 = v10
		end
	end

	if playerList.BackgroundTransparency < 1 then
		local absolutePosition = playerList.AbsolutePosition
		local absoluteSize = playerList.AbsoluteSize

		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			local x = absolutePosition.X
			v3 = math.min(v3, x)
			local y = absolutePosition.Y
			v4 = math.min(v4, y)
			local v7 = absolutePosition.X + absoluteSize.X
			v5 = math.max(v5, v7)
			local v8 = absolutePosition.Y + absoluteSize.Y
			v6 = math.max(v6, v8)
		end
	end

	for _, guiObject in playerList:GetChildren() do
		if not (guiObject:IsA("GuiObject") and guiObject.Visible) then
			continue
		end

		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize = guiObject.AbsoluteSize

		if not (absoluteSize.X > 0 and absoluteSize.Y > 0) then
			continue
		end

		local x = absolutePosition.X
		v3 = math.min(v3, x)
		local y = absolutePosition.Y
		v4 = math.min(v4, y)
		local v7 = absolutePosition.X + absoluteSize.X
		v5 = math.max(v5, v7)
		local v8 = absolutePosition.Y + absoluteSize.Y
		v6 = math.max(v6, v8)
	end

	local v7

	if v3 < v5 and v4 < v6 then
		return (Rect.new(v3, v4, v5, v6))
	end

	return v7
end

local function drawBust(view)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not mannequin then
		return nil
	end

	local bust = Instance.new("Model")
	bust.Name = "Bust"

	for _, childName in v2 do
		local part = mannequin:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local clone = part:Clone()

		for _, surfaceAppearance in clone:GetChildren() do
			if surfaceAppearance:IsA("SurfaceAppearance") or surfaceAppearance.Name == "FaceFrontAttachment" then
				continue
			end

			surfaceAppearance:Destroy()
		end

		for _, tag in clone:GetTags() do
			clone:RemoveTag(tag)
		end

		clone.Anchored = true
		clone.Parent = bust

		for _, v3 in BodyLook.looks(part) do
			local clone2 = v3:Clone()

			for _, tag in clone2:GetTags() do
				clone2:RemoveTag(tag)
			end

			clone2.Anchored = true
			clone2.CFrame = clone.CFrame * BodyLook.offset(part, v3)
			clone2.Parent = clone
		end
	end

	local head = bust:FindFirstChild("Head")

	if not (head and head:IsA("BasePart")) then
		bust:Destroy()
		return nil
	end

	local v3 = head.CFrame.LookVector
	local faceFrontAttachment = head:FindFirstChild("FaceFrontAttachment")

	if
		faceFrontAttachment
		and faceFrontAttachment:IsA("Attachment")
		and faceFrontAttachment.Position.Magnitude > 0.05
	then
		v3 = head.CFrame:VectorToWorldSpace(faceFrontAttachment.Position).Unit
	end

	local upVector = head.CFrame.UpVector
	local v4 = head.Position - upVector * 0.2
	local headshotCamera = Instance.new("Camera")
	headshotCamera.Name = "HeadshotCamera"
	headshotCamera.FieldOfView = 30
	headshotCamera.CFrame = CFrame.lookAt(v4 + v3 * 4, v4, upVector)
	headshotCamera.Parent = view
	view.CurrentCamera = headshotCamera
	bust.Parent = view
	return bust
end

local function menuOpen(): boolean
	if GuiService.MenuIsOpen then
		return true
	end

	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

	for _, inputContext in not playerScripts and {} or playerScripts:GetChildren() do
		if
			inputContext:IsA("InputContext")
			and inputContext.Enabled
			and inputContext.Sink
			and inputContext.Priority >= TeamSwitch2.MENU_PRIORITY
			and not TeamSwitch2.ALWAYS_ON[inputContext.Name]
		then
			return true
		end
	end

	return false
end

local function keyFree(): boolean
	local settings = script.Parent:FindFirstChild("Settings")
	local remap = settings and settings:FindFirstChild("Remap")

	if not (remap and remap:IsA("ModuleScript")) then
		return true
	end

	local success, result = pcall(require, remap)

	if
		not success
		or type(result) ~= "table"
		or type(result.controls) ~= "function"
		or type(result.key) ~= "function"
	then
		return true
	end

	local success2, result2 = pcall(function(): boolean
		for _, v3 in result.controls("Keyboard") do
			if result.key("Keyboard", v3.id) == TeamSwitch.KEY.Name then
				return true
			end
		end

		return false
	end)

	return not (success2 and result2)
end

function TeamSwitch2.OnStart()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local guiObject = gameUI:WaitForChild(TeamSwitch.CARD, 30)

	if not (guiObject and guiObject:IsA("GuiObject")) then
		warn("[TeamSwitch] no GameUI." .. TeamSwitch.CARD .. ": no team switch offers")
		return
	end

	local remoteEvent = Net:RemoteEvent(TeamSwitch.REMOTE)
	local v3 = Window.new(guiObject, { startOpen = false })

	local header = guiObject:FindFirstChild("Header")
	local title = header and header:FindFirstChild("Title")
	local ask = guiObject:FindFirstChild("Ask")
	local reward = guiObject:FindFirstChild("Reward")
	local switch = guiObject:FindFirstChild("Switch")
	local no = guiObject:FindFirstChild("No")
	local label = switch and switch:FindFirstChild("Label", true)
	local label2 = no and no:FindFirstChild("Label", true)
	local keyBadge = switch and switch:FindFirstChild("KeyBadge")
	local key = keyBadge and keyBadge:FindFirstChild("Key")
	local glyph = keyBadge and keyBadge:FindFirstChild("Glyph")
	local headshot = guiObject:FindFirstChild("Headshot")
	local view = headshot and headshot:FindFirstChild("View")
	local bar = guiObject:FindFirstChild("Bar", true)
	local closeButton = header and header:FindFirstChild("CloseButton")

	if closeButton and closeButton:IsA("GuiObject") then
		closeButton.Visible = false
	end

	if title then
		title.Text = TeamSwitch.TITLE
	end

	if label then
		label.Text = TeamSwitch.YES
	end

	if label2 then
		label2.Text = TeamSwitch.NO
	end

	guiObject.Active = true
	local v4

	if view then
		v4 = drawBust(view)
	else
		v4 = nil
	end

	local clone = table.clone(TeamSwitch2.COLORS)
	local teamSelect = gameUI:FindFirstChild("TeamSelect")
	local teams = teamSelect and teamSelect:FindFirstChild("Teams", true)

	for childName in clone do
		local child = teams and teams:FindFirstChild(childName)
		local fill = child and (child:FindFirstChild("Fill") or child)

		if fill and fill:IsA("GuiObject") then
			clone[childName] = fill.BackgroundColor3
		end
	end

	local teamSwitch = InputActions.new("TeamSwitch", {
		Priority = TeamSwitch2.PRIORITY,
		Sink = true,
		Enabled = false
	})
	local teamSwitchCard = InputActions.new("TeamSwitchCard", {
		Priority = TeamSwitch2.PRIORITY,
		Sink = true,
		Enabled = false
	})
	teamSwitchCard:Bind("Card", {
		Bindings = { Enum.KeyCode.MouseLeftButton }
	})

	local v5 = nil
	local v6 = 0
	local v7 = nil

	local v8 = 0
	local flag = false

	local function wantKeys() -- 3 equivalent calls inferred from this helper
		return v5 ~= nil and not flag and shows(guiObject) and not menuOpen()
	end

	local function syncKeys() -- 1 equivalent call inferred from this helper
		local v9 = wantKeys() -- inferred equivalent call

		if teamSwitch.Instance.Enabled ~= v9 then
			teamSwitch:SetEnabled(v9)
		end
	end

	local function hovering(): boolean
		for _, v9 in { switch, no } do
			if
				v9
				and v5
				and shows(v9)
				and (v9.GuiState == Enum.GuiState.Hover or v9.GuiState == Enum.GuiState.Press)
			then
				return true
			end
		end

		return false
	end

	local function watchHover()
		local v9 = hovering()

		if teamSwitchCard.Instance.Enabled ~= v9 then
			teamSwitchCard:SetEnabled(v9)
		end
	end

	local v9 = true
	local heartbeatConnection = nil

	for _, v10 in { switch, no } do
		if v10 then
			v10:GetPropertyChangedSignal("GuiState"):Connect(watchHover)
		end
	end

	guiObject:GetPropertyChangedSignal("Visible"):Connect(watchHover)

	teamSwitch.Instance:GetPropertyChangedSignal("Enabled"):Connect(function()
		if teamSwitch.Instance.Enabled and not wantKeys() then -- inferred equivalent call
			teamSwitch:SetEnabled(false)
		end
	end)
	teamSwitchCard.Instance:GetPropertyChangedSignal("Enabled"):Connect(function()
		if teamSwitchCard.Instance.Enabled and not hovering() then
			teamSwitchCard:SetEnabled(false)
		end
	end)

	local function showBadge()
		if not keyBadge then
			return
		end

		local v10 = preferredInput()

		if v10 == "Gamepad" then
			local success, result = pcall(function()
				return UserInputService:GetImageForKeyCode(TeamSwitch.PAD_KEY)
			end)

			if success then
				if type(result) == "string" then
					success = result ~= ""
				else
					success = false
				end
			end

			if glyph then
				if success then
					glyph.Image = result
				end

				glyph.Visible = success
			end

			if key then
				key.Text = TeamSwitch.PAD_TEXT
				key.Visible = not success
			end

			keyBadge.Visible = true
		else
			if v10 == "Touch" or not v9 then
				keyBadge.Visible = false
				return
			end

			if glyph then
				glyph.Visible = false
			end

			if key then
				key.Text = TeamSwitch.KEY_TEXT
				key.Visible = true
			end

			keyBadge.Visible = true
		end
	end
	UserInputService.LastInputTypeChanged:Connect(function()
		if v5 then
			showBadge()
		end
	end)

	local function place()
		local absoluteSize = gameUI.AbsoluteSize
		local absolutePosition = gameUI.AbsolutePosition

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local uiScale = guiObject:FindFirstChildOfClass("UIScale")
		local v10 = not (uiScale and uiScale.Scale > 0.05) and 1 or uiScale.Scale
		local v11 = guiObject.AbsoluteSize / v10
		local v12 = TeamSwitch2.GAP * absoluteSize.Y
		local v13 = TeamSwitch2.CARD_X * absoluteSize.X + absolutePosition.X
		local v14 = TeamSwitch2.CARD_Y * absoluteSize.Y + absolutePosition.Y
		local returnLobbyButton = gameUI:FindFirstChild("ReturnLobbyButton")
		local button = returnLobbyButton and returnLobbyButton:FindFirstChild("Button")

		if button and button:IsA("GuiObject") and shows(button) and button.AbsoluteSize.Y > 0 then
			v14 = math.max(v14, button.AbsolutePosition.Y + button.AbsoluteSize.Y + v12)
		end

		local v15 = {}
		local playerList = gameUI:FindFirstChild("PlayerList")
		local v16

		if playerList and shows(playerList) then
			v16 = shownBox(playerList)
		end

		if v16 then
			table.insert(v15, v16)
		end

		local mobile = gameUI:FindFirstChild("Mobile")
		local buttons = mobile and mobile:FindFirstChild("Buttons")

		for _, guiObject2 in not buttons and {} or buttons:GetChildren() do
			if not (guiObject2:IsA("GuiObject") and shows(guiObject2) and guiObject2.AbsoluteSize.X > 0) then
				continue
			end

			table.insert(
				v15,
				Rect.new(guiObject2.AbsolutePosition, guiObject2.AbsolutePosition + guiObject2.AbsoluteSize)
			)
		end

		for _ = 1, 2 do
			for _, v17 in v15 do
				if not (v13 - v11.X < v17.Max.X and v17.Min.X < v13 and v14 < v17.Max.Y and v17.Min.Y < v14 + v11.Y) then
					continue
				end

				v13 = v17.Min.X - v12
			end
		end

		guiObject.AnchorPoint = Vector2.new(1, 0)
		guiObject.Position = UDim2.fromScale(
			(v13 - absolutePosition.X) / absoluteSize.X,
			(v14 - absolutePosition.Y) / absoluteSize.Y
		)
	end

	local function closeCard() -- 6 equivalent calls inferred from this helper
		v5 = nil
		teamSwitch:SetEnabled(false)
		teamSwitchCard:SetEnabled(false)

		if v3:isOpen() then
			v3:close()
		end

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end

	local function stepBar() -- 1 equivalent call inferred from this helper
		local v10 = v8 - workspace:GetServerTimeNow()

		if bar then
			bar.Size = UDim2.fromScale(math.clamp(v10 / TeamSwitch.OFFER_TIME, 0, 1), 1)
		end

		if v10 <= 0 and v5 then
			closeCard() -- inferred equivalent call
		else
			syncKeys() -- inferred equivalent call
		end
	end

	local function openCard(value: string, value2: number, value3: number, value4: number)
		v5 = value
		v6 = value4
		v8 = value3
		flag = false
		v9 = keyFree()
		local v10

		if v9 then
			v10 = { TeamSwitch.KEY, TeamSwitch.PAD_KEY }
		else
			v10 = { TeamSwitch.PAD_KEY }
		end

		teamSwitch:Rebind("Take", v10)
		local v11 = colourSides() -- inferred equivalent call

		if ask then
			if ask:GetAttribute("AutoBefore") == nil then
				ask:SetAttribute("AutoBefore", ask.AutoLocalize)
			end

			if v11 then
				ask.AutoLocalize = false
				ask.Text = v11.fill("SWITCH TO {1}?", { v11.rawName(value) })
			else
				ask.AutoLocalize = ask:GetAttribute("AutoBefore") ~= false
				ask.Text = TeamSwitch.ASK[value] or ""
			end
		end

		if reward then
			reward.Text = string.format(TeamSwitch.REWARD_LINE, value2)
		end

		if headshot then
			local v12

			if v11 then
				v12 = v11.teamColor(value)
			end

			headshot.BackgroundColor3 = v12 or clone[value] or headshot.BackgroundColor3
		end

		local clone2 = MannequinRig.PRESETS[value]
		local kit

		if v11 and clone2 then
			kit = v11.teamColor(value)
		end

		if kit then
			clone2 = table.clone(clone2)
			clone2.Kit = kit
			clone2.ClubKit = nil
		end

		if v4 and clone2 then
			MannequinRig.applyColors(v4, clone2)
		end

		showBadge()

		if not v3:isOpen() then
			place()
			v3:open()
		end

		stepBar() -- inferred equivalent call

		if not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(stepBar)
		end
	end

	local function answer(flag2: boolean)
		if not v5 or flag then
			return
		end

		flag = true

		if flag2 then
			v7 = v6
		end

		remoteEvent:FireServer(flag2 and "yes" or "no", v6)
		closeCard() -- inferred equivalent call
	end

	if switch then
		Button.bind(switch, {
			onActivated = function()
				if v5 then
					if flag then
						return
					end

					flag = true

					v7 = v6

					remoteEvent:FireServer("yes", v6)
					closeCard() -- inferred equivalent call
				end
			end
		})
	end

	if no then
		Button.bind(no, {
			onActivated = function()
				if v5 then
					if flag then
						return
					end

					flag = true

					remoteEvent:FireServer("no", v6)
					closeCard() -- inferred equivalent call
				end
			end
		})
	end

	teamSwitch:Bind("Take", {
		Bindings = { TeamSwitch.KEY, TeamSwitch.PAD_KEY },
		Pressed = function()
			if UserInputService:GetFocusedTextBox() == nil and wantKeys() and v5 then -- inferred equivalent call
				if flag then
					return
				end

				flag = true

				v7 = v6

				remoteEvent:FireServer("yes", v6)
				closeCard() -- inferred equivalent call
			end
		end
	})

	remoteEvent.OnClientEvent:Connect(function(p, value, value2, value3, value4)
		if
			p == "offer"
			and type(value) == "string"
			and type(value2) == "number"
			and type(value3) == "number"
			and type(value4) == "number"
		then
			openCard(value, value2, value3, value4)
		elseif p == "done" and type(value2) == "number" then
			if v5 and value2 == v6 then
				closeCard() -- inferred equivalent call
			end

			local v10 = v7 == value2

			if v10 and (value == "switched" or value == "even" or value == "late") then
				v7 = nil
			end

			local v11 = nil

			if value == "switched" and type(value3) == "string" and type(value4) == "number" and value4 > 0 then
				local v12 = colourSides() -- inferred equivalent call

				if v12 then
					v11 = v12.fill("You switched to {1}: +{2} coins", { v12.rawName(value3), (tostring(value4)) })
				else
					v11 = string.format(TeamSwitch.DONE_LINE[value3] or "", value4)
				end
			elseif v10 and value == "even" then
				v11 = TeamSwitch.EVEN_LINE
			elseif v10 and value == "late" then
				v11 = TeamSwitch.LATE_LINE
			end

			if type(v11) == "string" and v11 ~= "" then
				Alert.show(v11, TeamSwitch2.ALERT_FOR)
			end
		end
	end)
end

return TeamSwitch2