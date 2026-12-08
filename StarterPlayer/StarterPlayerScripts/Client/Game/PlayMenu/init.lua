local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local Scenes = require((script:WaitForChild("Scenes")))
local Servers = require((script:WaitForChild("Servers")))

local LocalPlayer = Players.LocalPlayer

local PlayMenu = {}

local v = nil
local function inLobby(character): boolean
	if not character then
		return false
	end

	if character:GetAttribute("Team") == nil then
		return true
	end

	if v == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v = result
	end

	local benched

	if v then
		benched = v.benched
	end

	return benched ~= nil and benched() == true
end

local v2 = { "QuickPlay", "ProServers", "Clubs", "Ranked", "Practice" }
local v3 = {
	ProServers = true,
	QuickPlay = true,
	Practice = true,
	Clubs = true,
	Ranked = true
}

local color = Color3.fromRGB(112, 112, 112)

local color2 = Color3.fromHex("9A978F")
local color3 = Color3.fromHex("D4D0C6")
local udim = UDim2.fromScale(0.5, 0.21)

local udim2 = UDim2.fromScale(0.5, 0.64)

local function proClosed(): boolean
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage:FindFirstChild("Shared")
	local Game = Shared and Shared:FindFirstChild("Game")
	local proMode = Game and Game:FindFirstChild("ProMode")

	if not (proMode and proMode:IsA("ModuleScript")) then
		return false
	end

	local success, result = pcall(require, proMode)

	if not success or type(result) ~= "table" or result.OPEN ~= false then
		return false
	end

	local success2, result2 = pcall(result.isPro)
	return not success2 or result2 ~= true
end

local color4 = Color3.fromHex("FFF9EB")
local color5 = Color3.fromHex("2BFFAC")

local function usingTouch()
	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and result then
		return result == Enum.PreferredInput.Touch
	end

	return UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled)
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

local function cubicOut(value: number) -- 2 equivalent calls inferred from this helper
	local v4 = 1 - math.clamp(value, 0, 1)
	return 1 - v4 * v4 * v4
end

local function basesOf(folder, p)
	local v4 = {}
	local function add(instance)
		if p[instance] or not instance:IsA("GuiObject") then
			return
		end

		local v5 = { obj = instance, bg = instance.BackgroundTransparency, stroke = {} }

		if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
			v5.text = instance.TextTransparency
		elseif instance:IsA("ImageLabel") or instance:IsA("ImageButton") or instance:IsA("ViewportFrame") then
			v5.image = instance.ImageTransparency
		end

		for _, uiStroke in instance:GetChildren() do
			if uiStroke:IsA("UIStroke") then
				v5.stroke[uiStroke] = uiStroke.Transparency
			end
		end

		table.insert(v4, v5)
	end
	add(folder)

	for _, descendant in folder:GetDescendants() do
		add(descendant)
	end

	return v4
end

local function fade(items, p: number)
	local function f(p2: number) -- 4 equivalent calls inferred from this helper
		return 1 - (1 - p2) * p
	end

	for _, item in items do
		item.obj.BackgroundTransparency = f(item.bg) -- inferred equivalent call

		if item.text then
			item.obj.TextTransparency = f(item.text) -- inferred equivalent call
		end

		if item.image then
			item.obj.ImageTransparency = f(item.image) -- inferred equivalent call
		end

		for k, v4 in item.stroke do
			k.Transparency = f(v4) -- inferred equivalent call
		end
	end
end

function PlayMenu.OnStart()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI = playerGui:WaitForChild("GameUI")
	local playMenu = gameUI:WaitForChild("PlayMenu", 30)

	if not (playMenu and playMenu:IsA("GuiObject")) then
		warn("[PlayMenu] no GameUI.PlayMenu: the PLAY menu can't open")
		return
	end

	playMenu.Visible = false
	local content = playMenu:FindFirstChild("Content")
	local toast = content and content:FindFirstChild("Toast")

	local playMenuSelection = Instance.new("Frame")
	playMenuSelection.Name = "PlayMenuSelection"
	playMenuSelection.BackgroundTransparency = 1

	if proClosed() then
		v3.ProServers = nil
	end

	local v4 = {}
	local v5 = {}

	for _, childName in v2 do
		local button = playMenu:FindFirstChild(childName, true)

		if not (button and button:IsA("GuiButton")) then
			continue
		end

		local fill = button:FindFirstChild("Fill")
		local dim = fill and fill:FindFirstChild("Dim")

		local soon = fill and fill:FindFirstChild("Soon")

		if v3[childName] and soon and soon:IsA("GuiObject") then
			soon.Visible = false
		end

		if not v3[childName] and fill and fill:IsA("GuiObject") then
			local closed = Instance.new("Frame")
			closed.Name = "Closed"
			closed.BackgroundColor3 = color
			closed.BackgroundTransparency = 0.32
			closed.BorderSizePixel = 0
			closed.Size = UDim2.fromScale(1, 1)
			closed.ZIndex = 10
			closed.Parent = fill

			if soon and soon:IsA("GuiObject") then
				soon.Visible = true
				soon.ZIndex = 11
				soon.AnchorPoint = Vector2.new(0.5, 0.5)
				soon.Size = udim
				soon.Position = udim2
				local textLabel = soon:FindFirstChildWhichIsA("TextLabel")

				if textLabel then
					textLabel.Text = "UNDER CONSTRUCTION"
				end

				if not soon:FindFirstChildOfClass("UIScale") then
					local uiScale = Instance.new("UIScale")
					uiScale.Parent = soon
				end
			end

			button.BackgroundColor3 = color2
		end

		local v6 = {
			name = childName,
			button = button,
			scale = button:FindFirstChildOfClass("UIScale"),
			dim = dim,
			scene = nil,
			basePos = button.Position,
			hovered = false,
			hoverAt = 0,
			dimLevel = 0.5,
			dimTween = nil,
			leftAt = nil,
			leftFrom = 0,
			shown = 0,
			locked = not v3[childName],
			soon = 0
		}

		if v3[childName] or not (soon and soon:IsA("GuiObject")) then
			soon = nil
		end

		v6.soon = soon

		button.SelectionImageObject = playMenuSelection
		local private = fill and fill:FindFirstChild("Private")

		if private and private:IsA("GuiButton") then
			v6.extra = private
			private.SelectionImageObject = playMenuSelection
		end

		table.insert(v4, v6)
		v5[v6] = basesOf(button, dim and { [dim] = true } or {})
	end

	local set = {}

	for _, v6 in v4 do
		set[v6.button] = true

		for _, descendant in v6.button:GetDescendants() do
			set[descendant] = true
		end
	end

	if toast then
		set[toast] = true

		for _, descendant in toast:GetDescendants() do
			set[descendant] = true
		end
	end

	local v6 = basesOf(playMenu, set)
	local v7 = nil
	local v8 = nil

	for _, v9 in v4 do
		if v9.name == "Ranked" then
			v8 = v9
		elseif v9.name == "Practice" then
			v7 = v9
		end
	end

	local v9 = {}
	local v10 = nil

	if v7 then
		local button = v7.button
		v9[button] = { pos = button.Position, size = button.Size }
		local fill = button:FindFirstChild("Fill")

		if fill and fill:IsA("GuiObject") then
			v9[fill] = { pos = fill.Position, size = fill.Size }
			v10 = fill
		end

		for _, childName in { "Title", "Sub", "Soon" } do
			local guiObject = fill and fill:FindFirstChild(childName)

			if guiObject and guiObject:IsA("GuiObject") then
				v9[guiObject] = { pos = guiObject.Position, size = guiObject.Size }
			end
		end
	end

	local v11 = nil
	local function layRanked()
		local visible

		if v8 == nil then
			visible = false
		else
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			visible = ReplicatedStorage:GetAttribute("RankedOn") == true
		end

		if visible == v11 then
			return
		end

		v11 = visible
		local v12 = v8

		if v12 then
			v12.button.Visible = visible
		end

		local v13 = v7

		if not v13 then
			return
		end

		local v14 = v9[v13.button]
		local scale

		if visible and v12 then
			scale = v12.button.Size.X.Scale
		else
			scale = v14.size.X.Scale
		end

		local v15 = v14.size.X.Scale / math.max(scale, 0.01)

		for k, v16 in v9 do
			if k == v13.button then
				k.Size = UDim2.new(scale, 0, v16.size.Y.Scale, v16.size.Y.Offset)
				k.Position = UDim2.new(v14.pos.X.Scale + v14.size.X.Scale - scale, 0, v16.pos.Y.Scale, v16.pos.Y.Offset)
			elseif k == v10 then
				local v17 = v16.pos.X.Scale * v15
				k.Position = UDim2.new(v17, v16.pos.X.Offset, v16.pos.Y.Scale, v16.pos.Y.Offset)
				k.Size = UDim2.new(
					v16.size.X.Scale - 2 * (v17 - v16.pos.X.Scale),
					v16.size.X.Offset,
					v16.size.Y.Scale,
					v16.size.Y.Offset
				)
			else
				k.Size = UDim2.new(
					math.min(v16.size.X.Scale * v15, 0.98),
					v16.size.X.Offset,
					v16.size.Y.Scale,
					v16.size.Y.Offset
				)
				k.Position = UDim2.new(v16.pos.X.Scale * v15, v16.pos.X.Offset, v16.pos.Y.Scale, v16.pos.Y.Offset)
			end
		end

		v13.basePos = v13.button.Position
	end
	layRanked()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	ReplicatedStorage:GetAttributeChangedSignal("RankedOn"):Connect(layRanked)

	local quickPlay = playMenu:FindFirstChild("QuickPlay", true)
	local match = quickPlay and quickPlay:FindFirstChild("Match", true)
	local caption = quickPlay and quickPlay:FindFirstChild("Caption", true)
	local waiting = quickPlay and quickPlay:FindFirstChild("Waiting", true)

	local function liveBoard() -- 1 equivalent call inferred from this helper
		local scoreboard = playerGui:FindFirstChild("Scoreboard")
		return scoreboard and scoreboard:FindFirstChild("Board", true)
	end

	local function showMatch()
		local v12 = liveBoard() -- inferred equivalent call
		local scoreboard = playerGui:FindFirstChild("Scoreboard")
		local visible

		if v12 == nil or scoreboard == nil then
			visible = false
		else
			visible = scoreboard:GetAttribute("ClockStart") ~= nil
		end

		if match then
			match.Visible = visible
		end

		if caption then
			caption.Visible = visible
		end

		if waiting then
			waiting.Visible = not visible
		end

		if not (visible and v12 and match) then
			return
		end

		for _, childName in { "BlueScore", "RedScore", "Clock", "Stoppage" } do
			local guiObject = v12:FindFirstChild(childName)
			local guiObject2 = match:FindFirstChild(childName)

			if not (guiObject and guiObject2 and guiObject:IsA("GuiObject") and guiObject2:IsA("GuiObject")) then
				continue
			end

			guiObject2.Visible = guiObject.Visible
			local label = guiObject:FindFirstChild("Label")
			local label2 = guiObject2:FindFirstChild("Label")

			if not (label and label2 and label:IsA("TextLabel") and label2:IsA("TextLabel")) then
				continue
			end

			if label2.Text == label.Text then
				continue
			end

			label2.Text = label.Text
		end
	end

	local flag = false
	local lastTime = 0
	local v12 = false
	local v13 = 0
	local v14 = false
	local v15 = 0
	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)
	local v16

	if success and result then
		v16 = result == Enum.PreferredInput.Touch
	else
		v16 = UserInputService.TouchEnabled
			and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled)
	end

	local v17 = nil
	local v18 = false

	local function moveAction() -- 2 equivalent calls inferred from this helper
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
		local move = mannequin and mannequin:FindFirstChild("Move")
		return if move and move:IsA("InputAction") then move else nil
	end

	local function setDim(state, dimLevel: number, duration: number)
		if state.dimTween then
			state.dimTween:Cancel()
			state.dimTween = nil
		end

		local dim = state.dim

		if not dim then
			return
		end

		state.dimLevel = dimLevel

		if duration <= 0 then
			dim.BackgroundTransparency = 1 - dimLevel
			return
		end

		local tween = TweenService:Create(
			dim,
			TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				BackgroundTransparency = 1 - dimLevel
			}
		)

		state.dimTween = tween
		tween:Play()
	end

	local function setHover(state, hovered: boolean)
		if state.hovered == hovered then
			return
		end

		state.hovered = hovered
		local button = state.button
		local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

		if state.scale then
			TweenService:Create(state.scale, tweenInfo, {
				Scale = hovered and 1.02 or 1
			}):Play()
		end

		local tweenInfo2 = TweenInfo.new(0.15)
		local backgroundColor = if hovered then color5 else color4
		TweenService:Create(button, tweenInfo2, { BackgroundColor3 = backgroundColor }):Play()

		if v16 then
			return
		end

		setDim(state, hovered and 0.04 or 0.5, 0.25)

		if hovered then
			local v19 = 1 - (1 - math.clamp(state.shown / (1 / 3), 0, 1)) ^ (1 / 3)
			state.hoverAt = os.clock() - v19 * 5
			state.leftAt = nil
		else
			state.leftAt = os.clock()
			state.leftFrom = state.shown
		end
	end

	local function resetTile(state)
		setHover(state, false)
		state.leftAt = nil

		if state.scene then
			state.shown = not v16 and 0 or state.scene.duration
			state.scene.pose(state.shown)
		end

		if state.scale then
			state.scale.Scale = 1
		end

		local button = state.button
		local backgroundColor = if state.locked then color2 else color4
		button.BackgroundColor3 = backgroundColor
		local dimLevel = v16 and not state.locked and 0.04 or 0.5

		if state.dimTween then
			state.dimTween:Cancel()
			state.dimTween = nil
		end

		local dim = state.dim

		if not dim then
			return
		end

		state.dimLevel = dimLevel

		dim.BackgroundTransparency = 1 - dimLevel
	end

	local function shut(flag2: boolean?)
		if not flag then
			return
		end

		flag = false
		v12 = not flag2
		v13 = os.clock()
		v17 = nil
		v18 = false
		Servers.close()
		local move = moveAction() -- inferred equivalent call

		if move then
			move.Enabled = true
		end

		if v14 and not GameCamera.isLocked() then
			GameCamera.setLocked(true)
		end

		v14 = false
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(playMenu) then
			GuiService.SelectedObject = nil
		end

		if flag2 then
			playMenu.Visible = false
		end
	end

	function PlayMenu.open()
		if flag then
			return
		end

		local character = LocalPlayer.Character

		if not (inLobby(character) or v18 and character) then
			return
		end

		flag = true
		v12 = false
		lastTime = os.clock()
		local success2, result2 = pcall(function()
			return UserInputService.PreferredInput
		end)
		local v19

		if success2 and result2 then
			v19 = result2 == Enum.PreferredInput.Touch
		else
			v19 = UserInputService.TouchEnabled
				and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled)
		end

		v16 = v19
		layRanked()

		for _, v20 in v4 do
			resetTile(v20)
			v20.button.Position = v20.basePos + UDim2.fromScale(0, 0.035)
			fade(v5[v20], 0)

			if v20.dim then
				v20.dim.BackgroundTransparency = 1
			end
		end

		fade(v6, 0)

		if toast then
			toast.Visible = false
		end

		showMatch()

		if content then
			content.Visible = true
		end

		playMenu.Visible = true
		local move = moveAction() -- inferred equivalent call

		if move then
			move.Enabled = false
		end

		v14 = GameCamera.isLocked()

		if v14 then
			GameCamera.setLocked(false)
		end

		if usingGamepad() and v4[1] then
			GuiService.SelectedObject = v4[1].button
		end
	end

	function PlayMenu.close()
		shut(false)
	end

	function PlayMenu.isOpen()
		return flag
	end

	local function pickTeam()
		shut(false)
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success2, result2 = pcall(require, lobby)

		if success2 and type(result2) == "table" and type(result2.openPicker) == "function" then
			result2.openPicker()
		end
	end

	local function choose(data)
		if not flag or os.clock() - lastTime < 0.15 then
			return
		end

		if data.name == "QuickPlay" then
			pickTeam()
		elseif data.name == "Practice" then
			shut(false)
			local practice = script.Parent:FindFirstChild("Practice")
			local success2, result2 = pcall(require, practice)

			if success2 and type(result2) == "table" and type(result2.enter) == "function" then
				result2.enter()
			end
		elseif data.name == "Ranked" then
			shut(false)
			local ranked = script.Parent:FindFirstChild("Ranked")
			local success2, result2 = pcall(require, ranked)

			if success2 and type(result2) == "table" and type(result2.open) == "function" then
				result2.open()
			end
		elseif data.name == "Clubs" then
			shut(false)
			local clubs = script.Parent:FindFirstChild("Clubs")
			local success2, result2 = pcall(require, clubs)

			if success2 and type(result2) == "table" and type(result2.open) == "function" then
				result2.open()
			end
		elseif data.name == "ProServers" and not data.locked then
			shut(false)
			local pro = script.Parent:FindFirstChild("Pro")
			local join = pro and pro:FindFirstChild("Join")
			local success2, result2 = pcall(require, join)

			if success2 and type(result2) == "table" and type(result2.enter) == "function" then
				task.spawn(result2.enter)
			end
		elseif data.locked and data.soon then
			local uiScale = data.soon:FindFirstChildOfClass("UIScale")

			if uiScale then
				uiScale.Scale = 1.15
				TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Scale = 1
				}):Play()
			end
		elseif not v3[data.name] and toast and content then
			local v19 = data.button.AbsolutePosition + data.button.AbsoluteSize / 2 - content.AbsolutePosition
			local absoluteSize = content.AbsoluteSize
			toast.AnchorPoint = Vector2.new(0.5, 0.5)
			toast.Position = UDim2.fromScale(v19.X / math.max(absoluteSize.X, 1), v19.Y / math.max(absoluteSize.Y, 1))
			v15 = os.clock() + 1.6
		end
	end

	for _, v19 in v4 do
		v19.button.Activated:Connect(function()
			choose(v19)
		end)
	end

	local closeButton = playMenu:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(function()
			shut(false)
		end)
	end

	local function leaveServers() -- 1 equivalent call inferred from this helper
		if v18 then
			shut(false)
			return
		end

		local v19 = v17
		v17 = nil
		Servers.close()

		if content then
			content.Visible = true
		end

		if v19 and v19.servers and usingGamepad() then
			GuiService.SelectedObject = v19.servers
		end
	end
	local function openServers(p, p2: string)
		if not flag or v17 or os.clock() - lastTime < 0.15 then
			return
		end

		v17 = p

		if content then
			content.Visible = false
		end

		Servers.open(p2)
	end
	local v19 = Servers.start(gameUI, {
		back = leaveServers,
		exit = function()
			shut(false)
		end,
		usingGamepad = usingGamepad
	})

	for _, v20 in v4 do
		local fill = v20.button:FindFirstChild("Fill")
		local servers = fill and fill:FindFirstChild("Servers")
		local v21 = Servers.KINDS[v20.name]

		if not (servers and servers:IsA("GuiButton")) then
			continue
		end

		if v19 and v21 and not v20.locked then
			v20.servers = servers
			v20.chip = servers:FindFirstChild("Fill")
			servers.SelectionImageObject = playMenuSelection

			v20.button.NextSelectionUp = servers
			servers.NextSelectionDown = v20.button
			servers.Activated:Connect(function()
				local v22 = v20

				if flag and not v17 then
					if os.clock() - lastTime < 0.15 then
						return
					end

					v17 = v22

					if content then
						content.Visible = false
					end

					Servers.open(v21)
				end
			end)
		else
			servers.Visible = false
		end
	end

	function PlayMenu.openServers(p: string): boolean
		local v20 = nil

		for _, v21 in v4 do
			if v21.servers and Servers.KINDS[v21.name] == p then
				v20 = v21
			end
		end

		local character = LocalPlayer.Character

		if not (v20 and character) then
			return false
		end

		if v17 then
			return v17 == v20
		end

		if not flag then
			v18 = not inLobby(character)
			PlayMenu.open()

			if not flag then
				v18 = false
				return false
			end
		end

		v17 = v20

		if content then
			content.Visible = false
		end

		Servers.open(p)
		return true
	end

	UserInputService.InputBegan:Connect(function(input)
		if flag and input.KeyCode == Enum.KeyCode.ButtonB and os.clock() - lastTime > 0.1 then
			if v17 then
				leaveServers() -- inferred equivalent call
			else
				shut(false)
			end
		end
	end)

	RunService.RenderStepped:Connect(function()
		local now = os.clock()

		if v12 then
			local v20 = 1 - math.clamp((now - v13) / 0.12, 0, 1)
			fade(v6, v20)

			for _, v21 in v4 do
				fade(v5[v21], v20)

				if v21.dim then
					v21.dim.BackgroundTransparency = 1 - v21.dimLevel * v20
				end
			end

			if v20 <= 0 then
				v12 = false
				playMenu.Visible = false
			end
		else
			if not flag then
				return
			end

			local character = LocalPlayer.Character

			if not (inLobby(character) or v18 and character) then
				shut(true)
				return
			end

			local v20 = now - lastTime
			fade(v6, math.clamp(v20 / 0.15, 0, 1))
			local selectedObject = GuiService.SelectedObject

			for k, v21 in v4 do
				local v22 = cubicOut((v20 - (k - 1) * 0.06) / 0.22) -- inferred equivalent call

				if v22 < 1 or v21.button.Position ~= v21.basePos then
					fade(v5[v21], v22)
					v21.button.Position = v21.basePos + UDim2.fromScale(0, (1 - v22) * 0.035)

					if v21.dim and not v21.dimTween then
						v21.dim.BackgroundTransparency = 1 - v21.dimLevel * v22
					end
				end

				local guiState = v21.button.GuiState

				local servers = v21.servers
				local guiState2

				if servers then
					guiState2 = servers.GuiState
				end

				local v23

				if servers == nil then
					v23 = false
				else
					v23 = guiState2 == Enum.GuiState.Hover
						or guiState2 == Enum.GuiState.Press
						or selectedObject == servers
				end

				local extra = v21.extra
				local v24

				if extra == nil then
					v24 = false
				else
					v24 = extra.Visible
						and (extra.GuiState == Enum.GuiState.Hover or extra.GuiState == Enum.GuiState.Press or selectedObject == extra)
				end

				if v22 > 0.5 then
					if
						guiState == Enum.GuiState.Hover
						or guiState == Enum.GuiState.Press
						or selectedObject == v21.button
						or v23
						or v24
					then
						v24 = not (v16 or v21.locked)
					end
				else
					v24 = false
				end

				setHover(v21, v24)

				if v21.chip then
					local chip = v21.chip
					local backgroundColor

					if v23 then
						backgroundColor = color5
					else
						backgroundColor = color4
					end

					chip.BackgroundColor3 = backgroundColor
				end

				if v21.locked then
					local button = v21.button
					local backgroundColor

					if selectedObject == v21.button then
						backgroundColor = color3
					else
						backgroundColor = color2
					end

					button.BackgroundColor3 = backgroundColor
				end

				local scene = v21.scene

				if not scene or v16 then
					continue
				end

				if v21.hovered then
					v21.shown = math.min(cubicOut((now - v21.hoverAt) / 5) * (1 / 3), scene.duration) -- inferred equivalent call
					scene.pose(v21.shown)
				elseif v21.leftAt then
					local v25 = math.clamp((now - v21.leftAt) / 0.2, 0, 1)
					v21.shown = v21.leftFrom * (1 - TweenService:GetValue(
						v25,
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.InOut
					))
					scene.pose(v21.shown)

					if v25 >= 1 then
						v21.leftAt = nil
					end
				end
			end

			if toast then
				toast.Visible = now < v15
			end

			showMatch()
		end
	end)

	task.spawn(function()
		for _, v20 in v4 do
			local fill = v20.button:FindFirstChild("Fill")
			local scene = fill and fill:FindFirstChild("Scene")

			if not (scene and scene:IsA("ViewportFrame")) then
				continue
			end

			v20.scene = Scenes.build(v20.name, scene, nil, nil, { randomSkins = true })

			if v20.scene and v16 then
				v20.scene.pose(v20.scene.duration)
			end

			local set2

			if v20.dim then
				set2 = {}
				set2[v20.dim] = true
			else
				set2 = {}
			end

			for _, v21 in v5[v20] do
				set2[v21.obj] = true

				if v21.obj == scene then
					v21.bg = scene.BackgroundTransparency
				end
			end

			for _, v21 in basesOf(fill, set2) do
				table.insert(v5[v20], v21)
			end
		end
	end)
end

return PlayMenu