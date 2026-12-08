local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local ClubConcede = require((Game:WaitForChild("ClubConcede")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local ClubConcede2 = {
	ASPECT = 3,
	LABEL_SHARE = 0.62,
	CARD_X = 0.985,
	CARD_Y = 0.13,
	TOUCH_X = 0.07,
	TOUCH_Y = 0.31,
	GAP = 0.008,
	LOOK_EVERY = 0.2,
	MENU_PRIORITY = 1000,
	ASK_WAIT = 5,
	MATCH_WAIT = 10,
	ALERT_FOR = 4,
	["PAD_KEY"] = Enum.KeyCode.ButtonSelect,
	PAD_TEXT = "VIEW"
}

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

local function moveAction() -- 1 equivalent call inferred from this helper
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
	local move = mannequin and mannequin:FindFirstChild("Move")
	return if move and move:IsA("InputAction") then move else nil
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
	local v = 1e999
	local v2 = 1e999
	local v3 = -1e999
	local v4 = -1e999
	local function take(p)
		local absolutePosition = p.AbsolutePosition
		local absoluteSize = p.AbsoluteSize

		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			local v5 = math.min(v, absolutePosition.X)
			local v6 = math.min(v2, absolutePosition.Y)
			v = v5
			v2 = v6
			local v7 = math.max(v3, absolutePosition.X + absoluteSize.X)
			local v8 = math.max(v4, absolutePosition.Y + absoluteSize.Y)
			v3 = v7
			v4 = v8
		end
	end

	if playerList.BackgroundTransparency < 1 then
		local absolutePosition = playerList.AbsolutePosition
		local absoluteSize = playerList.AbsoluteSize

		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			local x = absolutePosition.X
			v = math.min(v, x)
			local y = absolutePosition.Y
			v2 = math.min(v2, y)
			local v5 = absolutePosition.X + absoluteSize.X
			v3 = math.max(v3, v5)
			local v6 = absolutePosition.Y + absoluteSize.Y
			v4 = math.max(v4, v6)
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
		v = math.min(v, x)
		local y = absolutePosition.Y
		v2 = math.min(v2, y)
		local v5 = absolutePosition.X + absoluteSize.X
		v3 = math.max(v3, v5)
		local v6 = absolutePosition.Y + absoluteSize.Y
		v4 = math.max(v4, v6)
	end

	local v5

	if v < v3 and v2 < v4 then
		return (Rect.new(v, v2, v3, v4))
	end

	return v5
end

function ClubConcede2.OnStart()
	local lastTime = os.clock()

	while workspace:GetAttribute(ClubConcede.MATCH) ~= true do
		if os.clock() - lastTime > ClubConcede2.MATCH_WAIT then
			return
		end

		task.wait(0.5)
	end

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local child = gameUI:WaitForChild(ClubConcede.BUTTON, 30)
	local button = child and child:FindFirstChild("Button")

	if not (button and button:IsA("GuiButton")) then
		warn("[ClubConcede] no GameUI." .. ClubConcede.BUTTON .. ".Button: no CONCEDE button")
		return
	end

	local guiObject = gameUI:WaitForChild(ClubConcede.FRAME, 30)

	if not (guiObject and guiObject:IsA("GuiObject")) then
		warn("[ClubConcede] no GameUI." .. ClubConcede.FRAME .. ": no CONCEDE button")
		return
	end

	local remoteEvent = Net:RemoteEvent(ClubConcede.REMOTE)
	local userId = LocalPlayer.UserId

	local label = button:FindFirstChild("Label", true)
	local icon = button:FindFirstChild("Icon", true)
	local uiAspectRatioConstraint = child:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > ClubConcede2.ASPECT then
		local v = uiAspectRatioConstraint.AspectRatio / ClubConcede2.ASPECT
		uiAspectRatioConstraint.AspectRatio = ClubConcede2.ASPECT

		if icon then
			icon.Size = UDim2.new(icon.Size.X.Scale * v, icon.Size.X.Offset, icon.Size.Y.Scale, icon.Size.Y.Offset)
		end

		if label then
			label.Size = UDim2.new(
				label.Size.X.Scale * v * ClubConcede2.LABEL_SHARE,
				label.Size.X.Offset,
				label.Size.Y.Scale,
				label.Size.Y.Offset
			)
		end
	end

	if icon then
		icon.Image = ClubConcede.FLAG
	end

	local keyBadge = button:FindFirstChild("KeyBadge")
	local glyph = keyBadge and keyBadge:FindFirstChild("Glyph")
	local key = keyBadge and keyBadge:FindFirstChild("Key")
	button.Visible = false

	local v = Window.new(guiObject, { startOpen = false })
	local title = guiObject:FindFirstChild("Title", true)
	local question = guiObject:FindFirstChild("Question", true)
	local yes = guiObject:FindFirstChild("Yes", true)
	local no = guiObject:FindFirstChild("No", true)
	local label2 = yes and yes:FindFirstChild("Label", true)
	local count = guiObject:FindFirstChild("Count", true)
	local value = count and count:FindFirstChild("Value")
	local bar = guiObject:FindFirstChild("Bar", true)
	local closeButton = guiObject:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiObject") then
		closeButton.Visible = false
	end

	if title then
		title.Text = ClubConcede.TITLE
	end

	if question then
		question.Text = ClubConcede.QUESTION
	end

	guiObject.Active = true

	local clubConcedeMenu = InputActions.new("ClubConcedeMenu", {
		Priority = ClubConcede2.MENU_PRIORITY,
		Sink = true,
		Enabled = false
	})
	clubConcedeMenu:Bind("Card", {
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

	local clubConcede = InputActions.new("ClubConcede", {
		Priority = ClubConcede2.MENU_PRIORITY,
		Sink = true,
		Enabled = false
	})

	local v2 = nil
	local v3 = nil
	local v4 = nil
	local flag = false
	local count2 = 0
	local v5 = false
	local v6 = false

	local function sinkClicks() -- 6 equivalent calls inferred from this helper
		clubConcedeMenu:SetEnabled(v5 or v6)
	end

	local function watchHover()
		local v7 = false

		for _, v8 in { button, yes, no } do
			if not (v8 and shows(v8) and (v8.GuiState == Enum.GuiState.Hover or v8.GuiState == Enum.GuiState.Press)) then
				continue
			end

			v7 = true
		end

		v6 = v7
		sinkClicks() -- inferred equivalent call
	end

	local v7 = nil
	local v8 = false
	local heartbeatConnection = nil

	for _, v9 in { button, yes, no } do
		if not v9 then
			continue
		end

		v9:GetPropertyChangedSignal("GuiState"):Connect(watchHover)
		v9:GetPropertyChangedSignal("Visible"):Connect(watchHover)
	end

	guiObject:GetPropertyChangedSignal("Visible"):Connect(watchHover)

	local function setFocus(flag2: boolean)
		if flag2 == v5 then
			return
		end

		v5 = flag2

		if flag2 then
			local move = moveAction() -- inferred equivalent call

			if move and move.Enabled then
				move.Enabled = false
				v7 = move
			end

			v8 = GameCamera.isLocked()

			if v8 then
				GameCamera.setLocked(false)
			end

			if preferredInput() == "Gamepad" and no then
				GuiService.SelectedObject = no

				task.delay(0.1, function()
					local selectedObject = GuiService.SelectedObject

					if v5 and no and not (selectedObject and selectedObject:IsDescendantOf(guiObject)) then
						GuiService.SelectedObject = no
					end
				end)
			end
		else
			if v7 then
				v7.Enabled = true
				v7 = nil
			end

			if v8 and not GameCamera.isLocked() then
				GameCamera.setLocked(true)
			end

			v8 = false
			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject:IsDescendantOf(guiObject) then
				GuiService.SelectedObject = nil
			end
		end

		sinkClicks() -- inferred equivalent call
	end

	local function teammates()
		local count3 = 0

		for _, v9 in Players:GetPlayers() do
			local character = v9.Character

			if character and character:GetAttribute("Team") == v2 then
				count3 += 1
			end
		end

		return (math.max(count3, 1))
	end

	local function votedYes(): boolean -- 2 equivalent calls inferred from this helper
		return v4 ~= nil and type(v4.yes) == "table" and table.find(v4.yes, userId) ~= nil
	end

	local function paint()
		if label then
			local text

			if v4 then
				text = ClubConcede.VOTING_TEXT
			else
				text = ClubConcede.BUTTON_TEXT
			end

			label.Text = text
		end

		if value then
			if v3 == "vote" and v4 and type(v4.voters) == "table" and type(v4.yes) == "table" then
				value.Text = #v4.yes .. "/" .. #v4.voters
			else
				value.Text = "0/" .. teammates()
			end
		end

		if label2 then
			local text

			if v3 == "vote" then
				if votedYes() then -- inferred equivalent call
					text = ClubConcede.VOTED
				else
					text = ClubConcede.YES
				end
			else
				text = ClubConcede.YES
			end

			label2.Text = text
		end
	end

	local function place()
		local absoluteSize = gameUI.AbsoluteSize
		local absolutePosition = gameUI.AbsolutePosition

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		if preferredInput() == "Touch" then
			guiObject.AnchorPoint = Vector2.new(0, 0)
			guiObject.Position = UDim2.fromScale(ClubConcede2.TOUCH_X, ClubConcede2.TOUCH_Y)
		else
			local absoluteSize2 = guiObject.AbsoluteSize
			local v9 = ClubConcede2.GAP * absoluteSize.Y
			local v10 = ClubConcede2.CARD_X * absoluteSize.X + absolutePosition.X
			local v11 = ClubConcede2.CARD_Y * absoluteSize.Y + absolutePosition.Y

			local absolutePosition2 = button.AbsolutePosition
			local absoluteSize3 = button.AbsoluteSize

			if button.Visible and absoluteSize3.Y > 0 then
				v11 = math.max(v11, absolutePosition2.Y + absoluteSize3.Y + v9)
			end

			local playerList = gameUI:FindFirstChild("PlayerList")
			local v12

			if playerList and shows(playerList) then
				v12 = shownBox(playerList)
			end

			if
				v12
				and v10 - absoluteSize2.X < v12.Max.X
				and v12.Min.X < v10
				and v11 < v12.Max.Y
				and v12.Min.Y < v11 + absoluteSize2.Y
			then
				v10 = v12.Min.X - v9
			end

			guiObject.AnchorPoint = Vector2.new(1, 0)
			guiObject.Position = UDim2.fromScale(
				(v10 - absolutePosition.X) / absoluteSize.X,
				(v11 - absolutePosition.Y) / absoluteSize.Y
			)
		end
	end

	local function stepBar()
		if not bar then
			return
		end

		local v9 = (v3 ~= "vote" or not v4 or type(v4.endsAt) ~= "number") and 1
			or math.clamp((v4.endsAt - workspace:GetServerTimeNow()) / ClubConcede.VOTE_TIME, 0, 1)

		bar.Size = UDim2.fromScale(v9, 1)
	end

	local function openCard() -- 2 equivalent calls inferred from this helper
		paint()
		stepBar()

		if not v:isOpen() then
			place()
			v:open()
		end

		if not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(stepBar)
		end
	end

	local function closeCard() -- 7 equivalent calls inferred from this helper
		v3 = nil
		flag = false
		count2 += 1

		if v5 ~= false then
			v5 = false

			if v7 then
				v7.Enabled = true
				v7 = nil
			end

			if v8 and not GameCamera.isLocked() then
				GameCamera.setLocked(true)
			end

			v8 = false
			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject:IsDescendantOf(guiObject) then
				GuiService.SelectedObject = nil
			end

			sinkClicks() -- inferred equivalent call
		end

		if v:isOpen() then
			v:close()
		end

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end

		paint()
	end

	local function press() -- 1 equivalent call inferred from this helper
		if not v2 then
			return
		end

		if v3 == "ask" then
			closeCard() -- inferred equivalent call
		elseif v3 == "vote" then
			if preferredInput() == "Gamepad" then
				setFocus(not v5)
			end
		else
			v3 = "ask"
			openCard() -- inferred equivalent call
			setFocus(true)
		end
	end
	button.Activated:Connect(press)
	clubConcede:Bind("Open", {
		Bindings = { ClubConcede2.PAD_KEY },
		Pressed = function()
			press() -- inferred equivalent call
		end
	})

	if yes then
		Button.bind(yes, {
			onActivated = function()
				if v3 == "ask" then
					if flag then
						return
					end

					flag = true
					count2 += 1
					local v9 = count2
					remoteEvent:FireServer("start")

					task.delay(ClubConcede2.ASK_WAIT, function()
						if count2 == v9 and v3 == "ask" then
							closeCard() -- inferred equivalent call
						end
					end)
				elseif v3 == "vote" and v4 then
					if not votedYes() and type(v4.yes) == "table" then -- inferred equivalent call
						table.insert(v4.yes, userId)
						paint()
						remoteEvent:FireServer("vote", true)
					end

					if v5 == false then
						return
					end

					v5 = false

					if v7 then
						v7.Enabled = true
						v7 = nil
					end

					if v8 and not GameCamera.isLocked() then
						GameCamera.setLocked(true)
					end

					v8 = false
					local selectedObject = GuiService.SelectedObject

					if selectedObject and selectedObject:IsDescendantOf(guiObject) then
						GuiService.SelectedObject = nil
					end

					sinkClicks() -- inferred equivalent call
				end
			end
		})
	end

	if no then
		Button.bind(no, {
			onActivated = function()
				if v3 == "vote" and v4 then
					remoteEvent:FireServer("vote", false)
				end

				closeCard() -- inferred equivalent call
			end
		})
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and v5 then
			if v3 == "ask" then
				closeCard() -- inferred equivalent call
			else
				if v5 == false then
					return
				end

				v5 = false

				if v7 then
					v7.Enabled = true
					v7 = nil
				end

				if v8 and not GameCamera.isLocked() then
					GameCamera.setLocked(true)
				end

				v8 = false
				local selectedObject = GuiService.SelectedObject

				if selectedObject and selectedObject:IsDescendantOf(guiObject) then
					GuiService.SelectedObject = nil
				end

				sinkClicks() -- inferred equivalent call
			end
		end
	end)

	remoteEvent.OnClientEvent:Connect(function(p, value2, p2)
		if p == "vote" and type(value2) == "table" then
			if value2.side ~= v2 then
				return
			end

			local v9 = v3 == "ask"
			v4 = value2
			v3 = "vote"
			flag = false
			count2 += 1
			openCard() -- inferred equivalent call

			if v9 then
				if v5 == false then
					return
				end

				v5 = false

				if v7 then
					v7.Enabled = true
					v7 = nil
				end

				if v8 and not GameCamera.isLocked() then
					GameCamera.setLocked(true)
				end

				v8 = false
				local selectedObject = GuiService.SelectedObject

				if selectedObject and selectedObject:IsDescendantOf(guiObject) then
					GuiService.SelectedObject = nil
				end

				sinkClicks() -- inferred equivalent call
			end
		elseif p == "done" then
			v4 = nil
			closeCard() -- inferred equivalent call

			if value2 == "no" and p2 ~= userId then
				Alert.show(ClubConcede.NO_LINE, ClubConcede2.ALERT_FOR)
			elseif value2 == "time" then
				Alert.show(ClubConcede.TIME_LINE, ClubConcede2.ALERT_FOR)
			end
		elseif p == "error" then
			if v3 == "ask" then
				closeCard() -- inferred equivalent call
			end

			if type(value2) == "string" then
				Alert.show(value2, ClubConcede2.ALERT_FOR)
			end
		elseif p == "mercy" and type(value2) == "number" then
			local v9 = ClubConcede.MERCY_WARN_LINES[value2]

			if type(v9) == "string" then
				Alert.show(v9, ClubConcede.MERCY_FOR)
			end
		end
	end)

	local v9 = nil
	local function showBadge(visible: boolean)
		if visible == v9 or not keyBadge then
			return
		end

		v9 = visible

		if visible then
			local success, result = pcall(function()
				return UserInputService:GetImageForKeyCode(ClubConcede2.PAD_KEY)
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
				key.Text = ClubConcede2.PAD_TEXT
				key.Visible = not success
			end
		end

		keyBadge.Visible = visible
	end

	local function sideNow()
		if
			workspace:GetAttribute(ClubConcede.MATCH_STATE) ~= "Playing"
			or workspace:GetAttribute(ClubConcede.CONCEDED) ~= nil
			or workspace:GetAttribute(ClubConcede.MERCY) ~= nil
			or workspace:GetAttribute(ClubConcede.OFF) == true
		then
			return nil
		end

		local character = LocalPlayer.Character

		if not character then
			return v2
		end

		local team = character:GetAttribute("Team")

		if
			team ~= "Blue" and team ~= "Red"
			or (tonumber(ClubConcede.BEHIND_BY) or 0) > 0 and workspace:GetAttribute(ClubConcede.BEHIND) ~= team
		then
			return nil
		end

		return team
	end

	task.spawn(function()
		while true do
			local v10 = sideNow()

			if v10 ~= v2 then
				v2 = v10

				if not v10 then
					v4 = nil
					closeCard() -- inferred equivalent call
				end

				clubConcede:SetEnabled(v10 ~= nil)
				paint()
			end

			if button.Visible ~= (v10 ~= nil) then
				button.Visible = v10 ~= nil
			end

			if v10 then
				showBadge(preferredInput() == "Gamepad")

				if v3 then
					place()
				end
			end

			task.wait(ClubConcede2.LOOK_EVERY)
		end
	end)
end

return ClubConcede2