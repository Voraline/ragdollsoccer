local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local MannequinRig = require((Shared:WaitForChild("Game"):WaitForChild("MannequinRig")))
local BodyLook = require((Shared:WaitForChild("Game"):WaitForChild("BodyLook")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))

local LocalPlayer = Players.LocalPlayer
local v = nil

local Lobby = {}

local v2 = { "Blue", "Red" }

local v3 = nil
local function clubSides()
	if v3 ~= nil then
		return v3 or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared2 = ReplicatedStorage2:FindFirstChild("Shared")
	local Game = Shared2 and Shared2:FindFirstChild("Game")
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

local color = Color3.fromRGB(23, 21, 18)
local color2 = Color3.fromRGB(255, 249, 235)
local color3 = Color3.fromRGB(43, 255, 172)

local color4 = Color3.fromRGB(128, 130, 136)

local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v4 = { "Head", "Chest", "LeftUpperArm", "RightUpperArm" }

local color5 = Color3.fromRGB(150, 152, 158)
local color6 = Color3.fromRGB(200, 200, 204)
local color7 = Color3.new(1, 1, 1)

local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local v5 = {
	Mannequin = { "Move", "Sprint" },
	Camera = { "ShiftLock" },
	Emote = { "EmoteWheel" }
}

Lobby.benched = nil

Lobby.benchedPick = nil

function Lobby.isIn()
	local character = LocalPlayer.Character

	if character == nil or character:GetAttribute("Team") == nil then
		return true
	end

	local benched = Lobby.benched
	return benched ~= nil and benched()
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

local function zoneBox(part)
	if part:IsA("BasePart") then
		return part.CFrame, part.Size
	end

	return part:GetBoundingBox()
end

local function onZone(cframe: CFrame, vector3: Vector3, p): boolean
	local pointToObjectSpace = cframe:PointToObjectSpace(p.Position)
	local v6 = pointToObjectSpace.Y + vector3.Y / 2
	return math.abs(pointToObjectSpace.X) <= vector3.X / 2
		and math.abs(pointToObjectSpace.Z) <= vector3.Z / 2
		and v6 > -2
		and v6 < 12
end

local function moveAction() -- 1 equivalent call inferred from this helper
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
	local move = mannequin and mannequin:FindFirstChild("Move")
	return if move and move:IsA("InputAction") then move else nil
end

local function takeLeaderboards(lobby, playerGui)
	local leaderboards = lobby:FindFirstChild("Leaderboards")

	if not leaderboards then
		return
	end

	local surfaceGuis = {}

	for _, surfaceGui in leaderboards:GetDescendants() do
		if not (surfaceGui:IsA("SurfaceGui") and surfaceGui.Parent and surfaceGui.Parent:IsA("BasePart")) then
			continue
		end

		table.insert(surfaceGuis, surfaceGui)
	end

	for _, v6 in surfaceGuis do
		local parent = v6.Parent
		v6.Adornee = parent
		v6.ResetOnSpawn = false
		v6.Name = "Lobby" .. parent.Name
		v6.Parent = playerGui
	end
end

local function worksInLobby(inputAction): boolean
	local parent = inputAction.Parent

	if not parent then
		return false
	end

	local v6 = v5[parent.Name]

	if parent.Name == "LobbyMenu" or parent.Name == "EmoteWheelMenu" or parent:GetAttribute("WorksInLobby") == true then
		return true
	elseif v6 == nil then
		return false
	else
		return table.find(v6, inputAction.Name) ~= nil
	end
end

local function lobbyBindings(instance)
	local inputBindings = {}

	for childName, v6 in v5 do
		local child = instance:FindFirstChild(childName)

		for _, childName2 in v6 do
			local child2 = child and child:FindFirstChild(childName2)

			for _, inputBinding in not child2 and {} or child2:GetChildren() do
				if inputBinding:IsA("InputBinding") then
					table.insert(inputBindings, inputBinding)
				end
			end
		end
	end

	return inputBindings
end

local function rowWorks(folder, nameSet)
	local v6 = false

	for _, descendant in folder:GetDescendants() do
		local keyCode = descendant:GetAttribute("KeyCode")

		if type(keyCode) ~= "string" then
			continue
		end

		if not nameSet[keyCode] then
			return false
		end

		v6 = true
	end

	return v6
end

local function lobbyControls(playerScripts, gameUI)
	local v6 = false

	local v7 = {}
	local v8 = {}

	local function switchOff(inputAction)
		if not v6 or not inputAction:IsA("InputAction") or v7[inputAction] or worksInLobby(inputAction) then
			return
		end

		local v9 = { was = inputAction.Enabled, watch = nil }
		inputAction.Enabled = false

		v9.watch = inputAction:GetPropertyChangedSignal("Enabled"):Connect(function()
			if v6 and inputAction.Enabled then
				v9.was = true
				inputAction.Enabled = false
			end
		end)
		v7[inputAction] = v9
	end

	local function setShown(p, flag: boolean) -- 3 equivalent calls inferred from this helper
		local visible = v8[p]

		if flag and visible ~= nil then
			v8[p] = nil
			p.Visible = visible
		elseif not flag and visible == nil then
			v8[p] = p.Visible
			p.Visible = false
		end
	end

	local function updateScreen()
		local v9 = lobbyBindings(playerScripts)
		local nameSet = {}

		for _, v10 in v9 do
			for _, v11 in { v10.KeyCode, v10.Up, v10.Down, v10.Left, v10.Right } do
				if v11 ~= Enum.KeyCode.Unknown then
					nameSet[v11.Name] = true
				end
			end
		end

		local controls = gameUI:FindFirstChild("Controls")

		for _, v10 in not controls and {} or controls:GetChildren() do
			for _, guiObject in v10:GetChildren() do
				if guiObject:IsA("GuiObject") then
					setShown(guiObject, not v6 or rowWorks(guiObject, nameSet)) -- inferred equivalent call
				end
			end
		end

		local mobile = gameUI:FindFirstChild("Mobile")
		local buttons = mobile and mobile:FindFirstChild("Buttons")

		for _, button in not buttons and {} or buttons:GetChildren() do
			if not button:IsA("GuiButton") then
				continue
			end

			local v10 = false

			for _, v11 in v9 do
				if v11.UIButton == button or v11.Name == "Touch" .. button.Name then
					v10 = true
					break
				end
			end

			setShown(button, not v6 or v10) -- inferred equivalent call
		end

		local kickTools = gameUI:FindFirstChild("KickTools")

		for _, guiObject in not kickTools and {} or kickTools:GetChildren() do
			if guiObject:IsA("GuiObject") then
				setShown(guiObject, not v6) -- inferred equivalent call
			end
		end
	end

	local v9 = false
	local function bindingsChanged(inputBinding) -- 1 equivalent call inferred from this helper
		if v6 and not v9 and inputBinding:IsA("InputBinding") then
			v9 = true
			task.defer(function()
				v9 = false
				updateScreen()
			end)
		end
	end
	playerScripts.DescendantAdded:Connect(function(descendant)
		if v6 then
			switchOff(descendant)
			bindingsChanged(descendant) -- inferred equivalent call
		end
	end)
	playerScripts.DescendantRemoving:Connect(bindingsChanged)

	return function(flag: boolean)
		if flag == v6 then
			return
		end

		v6 = flag

		if flag then
			for _, inputContext in playerScripts:GetChildren() do
				if not inputContext:IsA("InputContext") then
					continue
				end

				for _, child in inputContext:GetChildren() do
					switchOff(child)
				end
			end
		else
			for k, v10 in v7 do
				v10.watch:Disconnect()
				k.Enabled = v10.was
			end

			table.clear(v7)
		end

		updateScreen()
	end
end

local function drawHeadshot(headshot, childName: string)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")
	local v6 = MannequinRig.PRESETS[childName]

	if not (mannequin and v6) then
		return {}
	end

	local bust = Instance.new("Model")
	bust.Name = "Bust"
	local clones = {}

	for _, childName2 in v4 do
		local part = mannequin:FindFirstChild(childName2)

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

		for _, v7 in BodyLook.looks(part) do
			local clone2 = v7:Clone()

			for _, tag in clone2:GetTags() do
				clone2:RemoveTag(tag)
			end

			clone2.Anchored = true
			clone2.CFrame = clone.CFrame * BodyLook.offset(part, v7)
			clone2.Parent = clone

			if not (v7.Name == BodyLook.NAME and table.find(MannequinRig.COLOR_SLOTS.Kit, childName2)) then
				continue
			end

			table.insert(clones, clone2)
		end

		if table.find(MannequinRig.COLOR_SLOTS.Kit, childName2) then
			table.insert(clones, clone)
		end
	end

	MannequinRig.applyColors(bust, v6)
	local head = bust:FindFirstChild("Head")

	if not (head and head:IsA("BasePart")) then
		bust:Destroy()
		return {}
	end

	local v7 = head.CFrame.LookVector
	local faceFrontAttachment = head:FindFirstChild("FaceFrontAttachment")

	if
		faceFrontAttachment
		and faceFrontAttachment:IsA("Attachment")
		and faceFrontAttachment.Position.Magnitude > 0.05
	then
		v7 = head.CFrame:VectorToWorldSpace(faceFrontAttachment.Position).Unit
	end

	local upVector = head.CFrame.UpVector
	local v8 = head.Position - upVector * 0.2
	local headshotCamera = Instance.new("Camera")
	headshotCamera.Name = "HeadshotCamera"
	headshotCamera.FieldOfView = 30
	headshotCamera.CFrame = CFrame.lookAt(v8 + v7 * 4, v8, upVector)
	headshotCamera.Parent = headshot
	headshot.CurrentCamera = headshotCamera
	bust.Parent = headshot
	return clones
end

function Lobby.OnStart()
	local lobby = workspace:WaitForChild("Lobby", 60)

	if not lobby then
		return
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI = playerGui:WaitForChild("GameUI")
	takeLeaderboards(lobby, playerGui)

	local v6 = lobbyControls(LocalPlayer:WaitForChild("PlayerScripts"), gameUI)
	RunService.Heartbeat:Connect(function()
		local character = LocalPlayer.Character

		if character then
			local benched = Lobby.benched
			local v7

			if character:GetAttribute("Team") == nil then
				v7 = true
			elseif benched == nil then
				v7 = false
			else
				v7 = benched()
			end

			v6(v7)
		end
	end)

	local queueZone = lobby:WaitForChild("queueZone", 30)

	if not (queueZone and (queueZone:IsA("BasePart") or queueZone:IsA("Model"))) then
		warn("[Lobby] no Workspace.Lobby.queueZone: the team picker can't open")
		return
	end

	local cframe, v7

	if queueZone:IsA("BasePart") then
		cframe = queueZone.CFrame
		v7 = queueZone.Size
	else
		cframe, v7 = queueZone:GetBoundingBox()
	end

	queueZone.DescendantAdded:Connect(function()
		local part = queueZone
		local v8, v9

		if part:IsA("BasePart") then
			v8 = part.CFrame
			v9 = part.Size
		else
			v8, v9 = part:GetBoundingBox()
		end

		cframe = v8
		v7 = v9
	end)
	local teamSelect = gameUI:WaitForChild("TeamSelect", 30)

	if not teamSelect then
		warn("[Lobby] no GameUI.TeamSelect: the team picker can't open")
		return
	end

	local remoteEvent = Net:RemoteEvent("LobbyChooseTeam")
	local v8 = Window.new(teamSelect, { startOpen = false })

	local flag = false
	local v9 = false
	local v10 = false
	local v11 = 0
	local v12 = false
	local buttonsByChildName = {}
	local v13 = {}
	local v14 = nil

	local lobbyMenu = InputActions.new("LobbyMenu", { Priority = 200, Sink = true, Enabled = false })

	local function setMove(enabled: boolean) -- 2 equivalent calls inferred from this helper
		local move = moveAction() -- inferred equivalent call

		if move then
			move.Enabled = enabled
		end
	end

	local function show()
		if flag then
			return
		end

		flag = true
		v8:open()
		lobbyMenu:SetEnabled(true)
		setMove(false) -- inferred equivalent call
		v12 = GameCamera.isLocked()

		if v12 then
			GameCamera.setLocked(false)
		end

		local selectedObject

		if v14 and buttonsByChildName[v14] then
			selectedObject = buttonsByChildName[v14]
		elseif buttonsByChildName.Blue and not v13.Blue then
			selectedObject = buttonsByChildName.Blue
		elseif buttonsByChildName.Red and not v13.Red then
			selectedObject = buttonsByChildName.Red
		end

		if usingGamepad() and selectedObject then
			GuiService.SelectedObject = selectedObject
		end
	end

	local function hide()
		v9 = false

		if not flag then
			return
		end

		flag = false
		v8:close()
		lobbyMenu:SetEnabled(false)
		setMove(true) -- inferred equivalent call

		if v12 and not GameCamera.isLocked() then
			GameCamera.setLocked(true)
		end

		v12 = false
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(teamSelect) then
			GuiService.SelectedObject = nil
		end
	end

	local function dismiss() -- 2 equivalent calls inferred from this helper
		if flag then
			v10 = true
			hide()
		end
	end

	local teams = teamSelect:FindFirstChild("Teams", true)

	local v15 = {}
	local backgroundColor3sByChildName = {}
	local v16 = {}

	local v17 = {}

	for _, childName in v2 do
		local button = teams and teams:FindFirstChild(childName)

		if not (button and button:IsA("GuiButton")) then
			continue
		end

		buttonsByChildName[childName] = button
		v15[childName] = (button:FindFirstChild("Fill") or button).BackgroundColor3
		backgroundColor3sByChildName[childName] = button.BackgroundColor3
		v16[childName] = Button.bind(button)
		local headshot = (button:FindFirstChild("Fill") or button):FindFirstChild("Headshot")

		if headshot and headshot:IsA("ViewportFrame") then
			v17[childName] = {
				viewport = headshot,
				kit = drawHeadshot(headshot, childName)
			}
		end

		button.Activated:Connect(function()
			if not flag or v13[childName] then
				return
			end

			remoteEvent:FireServer(childName, Lobby.inGoal and "Keeper" or nil)
			v11 = os.clock() + 2
			local v18 = v9
			hide()

			local character = LocalPlayer.Character
			task.delay(2, function()
				if
					v18
					and not flag
					and character
					and LocalPlayer.Character == character
					and character:GetAttribute("Team") == nil
				then
					Lobby.openPicker()
				end
			end)
		end)
	end

	local v18 = {}

	for _, v19 in v2 do
		local v20 = buttonsByChildName[v19]
		local fill = v20 and (v20:FindFirstChild("Fill") or v20)
		local label = fill and fill:FindFirstChild("Label")

		if not (label and label:IsA("TextLabel")) then
			continue
		end

		local count = fill and fill:FindFirstChild("Count")
		local v21 = {
			label = label,
			text = label.Text,
			auto = label.AutoLocalize,
			ink = label.TextColor3,
			fill = v15[v19],
			count = 0,
			countInk = 0,
			painted = false
		}
		local count2

		if count and count:IsA("TextLabel") then
			count2 = count
		end

		v21.count = count2
		local countInk

		if count and count:IsA("TextLabel") then
			countInk = count.TextColor3
		end

		v21.countInk = countInk
		v18[v19] = v21
	end

	local function recolor(k: string, backgroundColor: Color3) -- 2 equivalent calls inferred from this helper
		if v15[k] == backgroundColor then
			return
		end

		v15[k] = backgroundColor
		local v19 = buttonsByChildName[k]

		if v19 and not v13[k] then
			local fill = v19:FindFirstChild("Fill") or v19
			v16[k]()
			fill.BackgroundColor3 = backgroundColor
			v16[k] = Button.bind(v19)
		end
	end
	local function paintNames()
		local v19

		if workspace:GetAttribute("ClubSides") == true then
			v19 = workspace:GetAttribute("ClubMatch") ~= true
		else
			v19 = false
		end

		local v20 = clubSides()

		for k, v21 in v18 do
			local v22

			if v20 and v20.nameOf then
				v22 = v20.nameOf(k)
			else
				v22 = workspace:GetAttribute("Club" .. k .. "Name")
			end

			local attribute = workspace:GetAttribute("Club" .. k .. "Color")

			if v19 and type(v22) == "string" and v22 ~= "" then
				v21.painted = true
				v21.label.AutoLocalize = false
				local label = v21.label
				local text

				if v20 then
					text = v20.tileName(string.upper(v22))
				else
					text = string.upper(v22)
				end

				label.Text = text

				if typeof(attribute) == "Color3" then
					recolor(k, attribute) -- inferred equivalent call
					local v23 = 0.299 * attribute.R + 0.587 * attribute.G + 0.114 * attribute.B > 0.62
					local label2 = v21.label
					local textColor

					if v23 then
						textColor = Color3.fromHex("171512")
					else
						textColor = v21.ink
					end

					label2.TextColor3 = textColor
					local count = v21.count

					if count then
						local textColor2

						if v23 then
							textColor2 = Color3.fromHex("171512")
						else
							textColor2 = v21.countInk
						end

						count.TextColor3 = textColor2
					end

					local v24 = v17[k]

					if v24 and not v13[k] then
						for _, v25 in v24.kit do
							v25.Color = attribute
						end
					end
				end
			elseif v21.painted then
				v21.painted = false
				v21.label.AutoLocalize = v21.auto
				v21.label.Text = v21.text
				v21.label.TextColor3 = v21.ink
				local count = v21.count

				if count then
					count.TextColor3 = v21.countInk
				end

				recolor(k, v21.fill) -- inferred equivalent call
				local v23 = v17[k]
				local v24 = MannequinRig.PRESETS[k]

				if v23 and v24 and not v13[k] then
					for _, v25 in v23.kit do
						v25.Color = v24.Kit
					end
				end
			end
		end
	end

	for _, v19 in { "ClubSides", "ClubBlueName", "ClubRedName", "ClubBlueColor", "ClubRedColor" } do
		workspace:GetAttributeChangedSignal(v19):Connect(function()
			if v19 == "ClubSides" or workspace:GetAttribute("ClubSides") == true then
				paintNames()
			end
		end)
	end

	if workspace:GetAttribute("ClubSides") == true then
		paintNames()
	end

	local v19 = {}
	local function setFull(k: string, flag2: boolean)
		local v20 = buttonsByChildName[k]

		if not v20 or (v13[k] == true) == flag2 then
			return
		end

		v13[k] = flag2 and true or nil
		v19[k] = (v19[k] or 0) + 1
		local v21 = v19[k]
		local fill = v20:FindFirstChild("Fill") or v20
		local v22 = v17[k]

		if v22 then
			local viewport = v22.viewport
			local imageColor = if flag2 then color6 else color7
			TweenService:Create(viewport, tweenInfo, { ImageColor3 = imageColor }):Play()
			local v23 = MannequinRig.PRESETS[k]

			for _, instance in v22.kit do
				local color8 = if flag2 then color5 else v23.Kit
				TweenService:Create(instance, tweenInfo, { Color = color8 }):Play()
			end
		end

		if flag2 then
			v16[k]()
			v16[k] = function() end
			v20.Interactable = false
			TweenService:Create(fill, tweenInfo, { BackgroundColor3 = color4 }):Play()
			local scale = v20:FindFirstChild("Scale")

			if scale and scale:IsA("UIScale") then
				TweenService:Create(scale, tweenInfo, { Scale = 1 }):Play()
			end

			if GuiService.SelectedObject == v20 then
				local v23 = k == "Blue" and "Red" or "Blue"
				local selectedObject = buttonsByChildName[v23]

				if not selectedObject or v13[v23] then
					selectedObject = nil
				end

				GuiService.SelectedObject = selectedObject
			end
		else
			v20.Interactable = true
			local tween = TweenService:Create(fill, tweenInfo, { BackgroundColor3 = v15[k] })
			tween.Completed:Once(function()
				if v19[k] == v21 then
					v16[k] = Button.bind(v20)
				end
			end)
			tween:Play()
		end
	end

	local v20 = {}
	local function setRecommended(p: string, visible: boolean)
		local v21 = buttonsByChildName[p]

		if not v21 then
			return
		end

		v20[p] = (v20[p] or 0) + 1
		local v22 = v20[p]
		local backgroundColor = backgroundColor3sByChildName[p]

		if backgroundColor then
			if visible then
				backgroundColor = color3
			end

			TweenService:Create(v21, tweenInfo, { BackgroundColor3 = backgroundColor }):Play()
		end

		local highlight = v21:FindFirstChild("Highlight")

		if highlight and highlight:IsA("UIStroke") then
			if visible then
				highlight.Enabled = true
				TweenService:Create(highlight, tweenInfo2, { Thickness = 0.016 }):Play()
			else
				local tween = TweenService:Create(highlight, tweenInfo, { Thickness = 0 })
				tween.Completed:Once(function()
					if v20[p] == v22 then
						highlight.Enabled = false
					end
				end)
				tween:Play()
			end
		end

		local recommended = v21:FindFirstChild("Recommended")

		if recommended and recommended:IsA("GuiObject") then
			local uiScale = recommended:FindFirstChildOfClass("UIScale")

			if not uiScale then
				recommended.Visible = visible
			elseif visible then
				if not recommended.Visible then
					uiScale.Scale = 0
				end

				recommended.Visible = true
				TweenService:Create(uiScale, tweenInfo2, { Scale = 1 }):Play()
			else
				local tween = TweenService:Create(uiScale, tweenInfo, { Scale = 0 })
				tween.Completed:Once(function()
					if v20[p] == v22 then
						recommended.Visible = false
					end
				end)
				tween:Play()
			end
		end
	end
	local function recommend(p: string?) -- 1 equivalent call inferred from this helper
		if p == v14 then
			return
		end

		if v14 then
			setRecommended(v14, false)
		end

		v14 = p

		if p then
			setRecommended(p, true)
		end
	end

	Lobby.inGoal = false
	local keeperToggle

	if teams and teams:IsA("GuiObject") and not teamSelect:FindFirstChild("KeeperToggle") then
		teams.Size = UDim2.fromScale(teams.Size.X.Scale, teams.Size.Y.Scale * 0.84)
		teams.Position = UDim2.fromScale(teams.Position.X.Scale, teams.Position.Y.Scale - 0.05)
		keeperToggle = Instance.new("TextButton")
		keeperToggle.Name = "KeeperToggle"
		keeperToggle.AnchorPoint = Vector2.new(0.5, 0.5)
		keeperToggle.Position = UDim2.fromScale(0.5, 0.905)
		keeperToggle.Size = UDim2.fromScale(0.42, 0.085)
		keeperToggle.BackgroundColor3 = color2
		keeperToggle.BorderSizePixel = 0
		keeperToggle.AutoButtonColor = false
		keeperToggle.Text = "PLAY IN GOAL"
		keeperToggle.TextScaled = true
		keeperToggle.TextColor3 = color
		keeperToggle.FontFace = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
		local uiStroke = Instance.new("UIStroke")
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Color = color
		uiStroke.Thickness = 1.5
		uiStroke.Parent = keeperToggle
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingTop = UDim.new(0.18, 0)
		uiPadding.PaddingBottom = UDim.new(0.18, 0)
		uiPadding.Parent = keeperToggle
		keeperToggle.Parent = teamSelect

		local function v21() end

		local function bindToggle()
			v21 = Button.bind(keeperToggle, {
				onActivated = function()
					Lobby.inGoal = not Lobby.inGoal
					keeperToggle.Text = Lobby.inGoal and "PLAYING IN GOAL" or "PLAY IN GOAL"
					task.defer(function()
						v21()
						local v22 = keeperToggle
						local backgroundColor

						if Lobby.inGoal then
							backgroundColor = color3
						else
							backgroundColor = color2
						end

						v22.BackgroundColor3 = backgroundColor
						bindToggle()
					end)
					v()
				end
			})
		end

		v21 = Button.bind(keeperToggle, {
			onActivated = function()
				Lobby.inGoal = not Lobby.inGoal
				keeperToggle.Text = Lobby.inGoal and "PLAYING IN GOAL" or "PLAY IN GOAL"
				task.defer(function()
					v21()
					local v22 = keeperToggle
					local backgroundColor

					if Lobby.inGoal then
						backgroundColor = color3
					else
						backgroundColor = color2
					end

					v22.BackgroundColor3 = backgroundColor
					bindToggle()
				end)
				v()
			end
		})
	else
		keeperToggle = nil
	end

	local prompt = teamSelect:FindFirstChild("Prompt")
	local text

	if prompt and prompt:IsA("TextLabel") then
		text = prompt.Text
	else
		text = nil
	end

	local function showCounts()
		local teamCap = lobby:GetAttribute("TeamCap")
		local teamsEven = lobby:GetAttribute("TeamsEven") == true
		local teamsEvenGap = lobby:GetAttribute("TeamsEvenGap")
		local v21 = (type(teamsEvenGap) ~= "number" or not (teamsEvenGap >= 1)) and 1 or teamsEvenGap
		local v22 = next(buttonsByChildName) ~= nil

		local v23 = {}
		local v24 = false

		for _, attributeName in v2 do
			local attribute = lobby:GetAttribute(attributeName)
			v23[attributeName] = type(attribute) ~= "number" and 0 or attribute
		end

		for k, v25 in buttonsByChildName do
			local v26 = v23[k]
			local v27

			if type(teamCap) == "number" then
				v27 = teamCap <= v26
			else
				v27 = false
			end

			local v28 = false

			local v29 = Lobby.inGoal

			if v29 then
				if lobby:GetAttribute("TeamsKeeperJoin") == true then
					v29 = lobby:GetAttribute(k .. "Keeper") ~= true
				else
					v29 = false
				end
			end

			if teamsEven and not v29 then
				for _, v30 in v2 do
					if v30 ~= k and v21 <= v26 - v23[v30] then
						v28 = true
					end
				end
			end

			setFull(k, v27 or v28)
			v22 = v22 and v27
			v24 = v24 or v28 and not v27
			local count = v25:FindFirstChild("Count", true)

			if not (count and count:IsA("TextLabel")) then
				continue
			end

			local text2 = string.format("%d %s", v26, v26 == 1 and "PLAYER" or "PLAYERS")

			if v27 then
				text2 = teamCap == 0 and "TEAMS LOCKED" or "FULL"
			elseif Lobby.inGoal and lobby:GetAttribute(k .. "Keeper") == true then
				text2 ..= " - GOAL TAKEN"
			end

			count.Text = text2
		end

		if prompt and prompt:IsA("TextLabel") and text then
			prompt.Text = v22 and teamCap == 0 and "The host locked the teams until the match starts"
				or v22 and "Both teams are full right now"
				or v24 and "Join the team with fewer players"
				or text
		end

		local v25 = nil
		local v26 = false

		for k, v27 in v23 do
			local v28

			if v25 then
				v28 = v23[v25]
			end

			if v28 == nil or v27 < v28 then
				v25 = k
				v26 = false
			elseif v27 == v28 then
				v26 = true
			end
		end

		if not v25 or v26 or v13[v25] then
			v25 = nil
		end

		recommend(v25) -- inferred equivalent call
	end
	local function showCountsLater()
		showCounts()
	end

	v = showCountsLater

	for _, v21 in v2 do
		lobby:GetAttributeChangedSignal(v21):Connect(showCounts)
		lobby:GetAttributeChangedSignal(v21 .. "Keeper"):Connect(showCounts)
	end

	lobby:GetAttributeChangedSignal("TeamCap"):Connect(showCounts)
	lobby:GetAttributeChangedSignal("TeamsEven"):Connect(showCounts)
	lobby:GetAttributeChangedSignal("TeamsEvenGap"):Connect(showCounts)
	lobby:GetAttributeChangedSignal("TeamsKeeperJoin"):Connect(showCounts)

	showCounts()

	local closeButton = teamSelect:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(dismiss)
	end

	lobbyMenu:Bind("CloseTeamSelect", {
		Bindings = { Enum.KeyCode.ButtonB },
		Pressed = function()
			dismiss() -- inferred equivalent call
		end
	})

	function Lobby.openPicker()
		if workspace:GetAttribute("ClubMatchSize") ~= nil or workspace:GetAttribute("RankedMatch") ~= nil then
			return
		end

		local character = LocalPlayer.Character

		if character and character:GetAttribute("Team") == nil then
			v10 = false
			show()
			v9 = true
		else
			local benched = Lobby.benched
			local benchedPick = Lobby.benchedPick

			if character and benched and benchedPick and benched() then
				benchedPick()
			end
		end
	end

	function Lobby.closePicker()
		dismiss() -- inferred equivalent call
	end

	RunService.Heartbeat:Connect(function()
		local character = LocalPlayer.Character

		if v9 and flag and character and character:GetAttribute("Team") == nil then
			return
		end

		local characterRoot = character and character:FindFirstChild("Root")
		local v21

		if character == nil or characterRoot == nil then
			v21 = false
		else
			v21 = characterRoot:IsA("BasePart")

			if v21 then
				if character:GetAttribute("Team") == nil then
					local v22 = v7
					local pointToObjectSpace = cframe:PointToObjectSpace(characterRoot.Position)
					local v23 = pointToObjectSpace.Y + v22.Y / 2
					v21 = math.abs(pointToObjectSpace.X) <= v22.X / 2
						and math.abs(pointToObjectSpace.Z) <= v22.Z / 2
						and v23 > -2
						and v23 < 12
						and workspace:GetAttribute("ClubMatch") ~= true
				else
					v21 = false
				end
			end
		end

		if v21 then
			if not (flag or v10) then
				local now = os.clock()

				if v11 < now then
					show()
				end
			end
		else
			v10 = false
			hide()
		end
	end)
end

return Lobby