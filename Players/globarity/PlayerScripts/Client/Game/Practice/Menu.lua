local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Practice = require((Game:WaitForChild("Practice")))
local ui = parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local GameCamera = require((parent:WaitForChild("GameCamera")))
local Net = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net")))
local Placement = require((Game:WaitForChild("Placement")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local DefendDrill = require((script.Parent:WaitForChild("DefendDrill")))
local GearTab = require((script.Parent:WaitForChild("GearTab")))
local PracticeGear = require((Game:WaitForChild("PracticeGear")))

local TopbarPlus = Client:FindFirstChild("TopbarPlus")
local result

if TopbarPlus and TopbarPlus:IsA("ModuleScript") then
	local success
	success, result = pcall(require, TopbarPlus)

	if not success or type(result) ~= "table" then
		result = nil
	end
else
	result = nil
end

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")
local color4 = Color3.fromHex("E8D7B4")
local color5 = Color3.fromHex("D8D2C4")
local color6 = Color3.fromHex("FFD37A")
local color7 = Color3.fromHex("FF6B5B")
local color8 = Color3.fromHex("B9B2A6")
local color9 = Color3.fromHex("FFF0D2")

local ButtonSelect = Enum.KeyCode.ButtonSelect

local v = { "Free", "Drills", "Friends" }
local v2 = { [-1] = "LEFT", [1] = "RIGHT" }

local v3 = {
	Outfield = { name = "Practice" },
	Keeper = {
		name = "QuickPlay",
		from = Vector3.new(-6, 8.5, 2),
		look = Vector3.new(-0.5, 9, 25.5),
		fov = 30
	},
	KeeperDrill = {
		name = "QuickPlay",
		from = Vector3.new(-1, 7.5, 9.5),
		look = Vector3.new(-1, 9.5, 26),
		fov = 34
	},
	Defend = {
		name = "QuickPlay",
		from = Vector3.new(16, 6, -12),
		look = Vector3.new(1.4, 5, 5),
		fov = 26
	}
}

local function shine(fill)
	local shine2 = fill:FindFirstChild("Shine")

	if shine2 then
		shine2:Destroy()
	end

	local shine3 = Instance.new("Frame")
	shine3.Name = "Shine"
	shine3.Size = UDim2.fromScale(1, 1)
	shine3.BackgroundColor3 = Color3.new(1, 1, 1)
	shine3.BackgroundTransparency = 0
	shine3.BorderSizePixel = 0
	shine3.ZIndex = fill.ZIndex + 2

	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 20
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(0.7, 1),
		NumberSequenceKeypoint.new(1, 1)
	})

	uiGradient.Offset = Vector2.new(-1, 0)
	uiGradient.Parent = shine3
	shine3.Parent = fill
	local tween = TweenService:Create(
		uiGradient,
		TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ Offset = Vector2.new(1, 0) }
	)
	tween.Completed:Once(function()
		shine3:Destroy()
	end)
	tween:Play()
end

local function cubicOut(value: number) -- 1 equivalent call inferred from this helper
	local v4 = 1 - math.clamp(value, 0, 1)
	return 1 - v4 * v4 * v4
end

local v4 = {}

local function headshot(p: number, headshot2) -- 3 equivalent calls inferred from this helper
	if v4[p] then
		headshot2.Image = v4[p]
	else
		task.spawn(function()
			local success, result2 = pcall(function()
				return Players:GetUserThumbnailAsync(p, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)

			if success and type(result2) == "string" then
				v4[p] = result2

				if headshot2.Parent then
					headshot2.Image = result2
				end
			end
		end)
	end
end

local function padGlyph(p)
	local success, result2 = pcall(function()
		return UserInputService:GetImageForKeyCode(p)
	end)

	if success and type(result2) == "string" and result2 ~= "" then
		return result2
	end

	return nil
end

local function inviteList() -- 6 equivalent calls inferred from this helper
	local practiceInvite = parent:FindFirstChild("PracticeInvite")

	if not (practiceInvite and practiceInvite:IsA("ModuleScript")) then
		return nil
	end

	local success, result2 = pcall(require, practiceInvite)

	if success and type(result2) == "table" then
		return result2.list
	end

	return nil
end

return {
	start = function(data)
		local button = data.gui
		local folder = data.folder
		local attr = Practice.ATTR
		local free = Practice.FREE
		local defend = Practice.DEFEND
		local localPlayer = Players.LocalPlayer
		local menu = button:WaitForChild("Menu")
		local window = menu:WaitForChild("Window")
		local shade = menu:FindFirstChild("Shade")
		local tab = button:FindFirstChild("Tab")
		local moveBar = button:FindFirstChild("MoveBar")

		local guiObject = button:FindFirstChild("Notice")

		if guiObject and guiObject:IsA("GuiObject") then
			guiObject.ZIndex = math.max(guiObject.ZIndex, 3)
		end

		guiObject = window:WaitForChild("Header")
		local tabs = window:WaitForChild("Tabs")
		local free2 = window:WaitForChild("Free")
		local drills = window:WaitForChild("Drills")
		local friends = window:WaitForChild("Friends")
		local footer = window:WaitForChild("Footer")
		local v5 = { Free = free2, Drills = drills, Friends = friends }

		local clone = table.clone(v)
		local success = window:FindFirstChild("Lessons")

		if data.lessons and success and success:IsA("GuiObject") then
			v5.Lessons = success
			table.insert(clone, 3, "Lessons")
		end

		success = tabs:FindFirstChild("Lessons")

		if success and success:IsA("GuiObject") then
			success.Visible = v5.Lessons ~= nil
		end

		local result2
		success, result2 = pcall(GearTab.build, window)

		if success and result2 then
			v5.Gear = result2
			table.insert(clone, 2, "Gear")
		elseif not success then
			warn("[Practice] the GEAR tab wasn't made: " .. tostring(result2))
		end

		local v6 = Window.new(window, { startOpen = false })
		local bindableEvent = Instance.new("BindableEvent")
		local menu2 = { closed = bindableEvent.Event }
		local backgroundTransparency = not shade and 0.45 or shade.BackgroundTransparency

		local function find(keeperDrill, items) -- 1 equivalent call inferred from this helper
			for _, childName in items do
				keeperDrill = keeperDrill and keeperDrill:FindFirstChild(childName)
			end

			return keeperDrill
		end

		local function textOf(button2) -- 5 equivalent calls inferred from this helper
			local label = button2 and button2:FindFirstChild("Label", true)

			if label and label:IsA("TextLabel") then
				return label
			end

			return nil
		end

		local v7 = {}
		local v8 = {}
		local function rebind(p) -- 6 equivalent calls inferred from this helper
			if v8[p] then
				v8[p]()
			end

			v8[p] = Button.bind(p, { onActivated = v7[p] })
		end
		local function bind(button2, callback) -- 14 equivalent calls inferred from this helper
			if not (button2 and button2:IsA("GuiButton")) then
				return nil
			end

			v7[button2] = callback
			rebind(button2) -- inferred equivalent call
			return button2
		end

		local v9 = {}
		local function paint(instance, backgroundColor: Color3, textColor: Color3?, flag: boolean)
			local fill = instance:FindFirstChild("Fill") or instance
			local label = textOf(instance) -- inferred equivalent call

			if textColor and label then
				label.TextColor3 = textColor
			end

			local uiStroke = fill:FindFirstChildOfClass("UIStroke")

			if uiStroke then
				v6:setRest(uiStroke, "Transparency", backgroundColor == color3 and 1 or 0.6)
			end

			local v10 = v9[instance]
			v9[instance] = backgroundColor

			if v10 == backgroundColor or v10 == nil and fill.BackgroundColor3 == backgroundColor then
				return
			end

			if flag then
				local tween = TweenService:Create(
					fill,
					TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ BackgroundColor3 = backgroundColor }
				)
				tween.Completed:Once(function()
					if v9[instance] == backgroundColor and instance.Parent then
						fill.BackgroundColor3 = backgroundColor
						rebind(instance) -- inferred equivalent call
					end
				end)
				tween:Play()

				if backgroundColor == color3 then
					shine(fill)
				end
			else
				fill.BackgroundColor3 = backgroundColor
				rebind(instance) -- inferred equivalent call
			end
		end

		local function drop(folder2)
			for _, button2 in { folder2, unpack(folder2:GetDescendants()) } do
				if button2:IsA("GuiButton") and v8[button2] then
					v8[button2]()
					v8[button2] = nil
					v7[button2] = nil
				end

				if button2:IsA("GuiButton") then
					v9[button2] = nil
				end
			end

			folder2:Destroy()
		end
		local function chip(button2, callback)
			return bind(button2, callback) -- inferred equivalent call
		end

		local function paintChip(p, flag: boolean, flag2: boolean) -- 4 equivalent calls inferred from this helper
			local v10 = if flag then color3 else color2
			paint(p, v10, nil, flag2)
		end

		local practiceMenu = InputActions.new("PracticeMenu", {
			Priority = 1000,
			Sink = true,
			Enabled = false
		})
		practiceMenu:Bind("Window", {
			Bindings = {
				Enum.KeyCode.MouseLeftButton,
				Enum.KeyCode.ButtonA,
				Enum.KeyCode.ButtonB,
				Enum.KeyCode.ButtonX,
				Enum.KeyCode.ButtonY,
				Enum.KeyCode.ButtonL2,
				Enum.KeyCode.ButtonR2,
				Enum.KeyCode.ButtonL3
			}
		})

		local v10 = "Free"
		local fn
		local function step(p: number)
			local index = table.find(clone, v10) or 1
			fn(clone[(index - 1 + p) % #clone + 1], true)

			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject.Parent == tabs then
				GuiService.SelectedObject = tabs:FindFirstChild(v10)
			end
		end
		practiceMenu:Bind("PrevTab", {
			Bindings = { Enum.KeyCode.ButtonL1 },
			Pressed = function()
				step(-1)
			end
		})
		practiceMenu:Bind("NextTab", {
			Bindings = { Enum.KeyCode.ButtonR1 },
			Pressed = function()
				step(1)
			end
		})

		local v11 = false
		local v12 = false
		local v13 = nil
		local function holdStill(flag: boolean) -- 2 equivalent calls inferred from this helper
			if flag then
				local playerScripts = localPlayer:FindFirstChild("PlayerScripts")
				local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
				local move = mannequin and mannequin:FindFirstChild("Move")

				if move and move:IsA("InputAction") and move.Enabled then
					move.Enabled = false
					v13 = move
				end
			elseif v13 then
				v13.Enabled = true
				v13 = nil
			end
		end
		local function showShade(flag: boolean) -- 2 equivalent calls inferred from this helper
			if not shade then
				return
			end

			local v14 = shade

			if flag then
				v14.BackgroundTransparency = 1
				v14.Visible = true
				TweenService:Create(v14, TweenInfo.new(0.16), {
					BackgroundTransparency = backgroundTransparency
				}):Play()
			else
				local tween = TweenService:Create(v14, TweenInfo.new(0.16), {
					BackgroundTransparency = 1
				})
				tween.Completed:Once(function()
					if not v6:isOpen() then
						v14.Visible = false
					end
				end)
				tween:Play()
			end
		end

		local v14 = nil
		local function hideTopBar(flag: boolean)
			if not result or type(result.setTopbarEnabled) ~= "function" then
				return
			end

			if flag and v14 == nil then
				v14 = result.topbarEnabled ~= false
				result.setTopbarEnabled(false)
			elseif not flag and v14 ~= nil then
				result.setTopbarEnabled(v14)
				v14 = nil
			end
		end

		local position = window.Position
		local uiAspectRatioConstraint = window:FindFirstChildOfClass("UIAspectRatioConstraint")
		local function clearBar()
			local absoluteSize = menu.AbsoluteSize
			local v15 = menu.AbsolutePosition + GuiService:GetGuiInset()
			local v16 = window.Size.X.Scale * absoluteSize.X + window.Size.X.Offset
			local v17 = window.Size.Y.Scale * absoluteSize.Y + window.Size.Y.Offset

			if uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > 0 then
				v16 = math.min(v16, v17 * uiAspectRatioConstraint.AspectRatio)
				v17 = v16 / uiAspectRatioConstraint.AspectRatio
			end

			local v18 = v15.X + position.X.Scale * absoluteSize.X + position.X.Offset - v16 * window.AnchorPoint.X
			local v19 = v15.Y + position.Y.Scale * absoluteSize.Y + position.Y.Offset - v17 * window.AnchorPoint.Y
			local topbarInset = GuiService.TopbarInset
			local v20

			if v19 < topbarInset.Max.Y and v18 < topbarInset.Min.X + 8 then
				local v21 = v15.X + absoluteSize.X - 8 - (v18 + v16)
				v20 = math.max(0, (math.min(topbarInset.Min.X + 8 - v18, v21)))
			else
				v20 = 0
			end

			local position2 = position + UDim2.fromOffset(math.round(v20), 0)

			if window.Position ~= position2 then
				window.Position = position2
			end
		end
		menu:GetPropertyChangedSignal("AbsoluteSize"):Connect(clearBar)
		menu:GetPropertyChangedSignal("AbsolutePosition"):Connect(clearBar)
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(clearBar)
		clearBar()
		local function tabButton(childName: string) -- 3 equivalent calls inferred from this helper
			local button2 = tabs:FindFirstChild(childName)

			if button2 and button2:IsA("GuiButton") then
				return button2
			end

			return nil
		end

		function menu2.open(flag: boolean?)
			if not v6:isOpen() then
				v11 = GameCamera.isLocked()

				if v11 then
					GameCamera.setLocked(false)
				end

				practiceMenu:SetEnabled(true)
				holdStill(true) -- inferred equivalent call
				showShade(true) -- inferred equivalent call

				if result and type(result.setTopbarEnabled) == "function" and v14 == nil then
					v14 = result.topbarEnabled ~= false
					result.setTopbarEnabled(false)
				end

				clearBar()
				v6:open()
				fn(v10, false)

				task.delay(0.4, menu2.showState)
			end

			if flag then
				GuiService.SelectedObject = tabButton(v10) -- inferred equivalent call
			end
		end
		function menu2.close()
			if v6:isOpen() then
				v6:close()
			end
		end
		function menu2.toggle(flag: boolean?)
			if v6:isOpen() then
				menu2.close()
			else
				menu2.open(flag)
			end
		end
		function menu2.isOpen()
			return v6:isOpen()
		end

		function menu2.showTab(p: string)
			if v5[p] then
				fn(p, v6:isOpen())
			end
		end

		local v15 = {}
		fn = function(p: string, flag: boolean)
			v10 = p

			for k, v16 in v5 do
				v16.Visible = k == p
				local button2 = tabButton(k) -- inferred equivalent call

				if not button2 then
					continue
				end

				local v17 = if k == p then color else color2
				local v18 = if k == p then color2 else color
				paint(button2, v17, v18, flag)
			end

			if v15[p] then
				v15[p]()
			end

			local v16 = inviteList() -- inferred equivalent call

			if v16 then
				v16.watch(v6:isOpen() and p == "Friends")
			end
		end

		for _, v16 in clone do
			local button2 = tabButton(v16) -- inferred equivalent call

			local function fn2()
				fn(v16, true)
			end

			if not (button2 and button2:IsA("GuiButton")) then
				continue
			end

			v7[button2] = fn2
			rebind(button2) -- inferred equivalent call
		end

		local v16 = window

		for _, childName in { "Players", "Value" } do
			v16 = v16 and v16:FindFirstChild(childName)
		end

		local function showPlayers() -- 2 equivalent calls inferred from this helper
			if v16 then
				v16.Text = `{#Players:GetPlayers()}/{4}`
			end
		end

		showPlayers() -- inferred equivalent call
		local v17 = {}
		local v18 = nil
		local function buildScene(p: string, instance)
			if v17[p] or not instance then
				return
			end

			local scene = instance:FindFirstChild("Scene", true)

			if not (scene and scene:IsA("ViewportFrame")) then
				return
			end

			local v19 = {
				button = instance,
				scene = nil,
				shown = 0,
				hoverAt = nil,
				building = true
			}
			v17[p] = v19
			task.spawn(function()
				if v18 == nil then
					local success2, result3 = pcall(require, find(parent, { "PlayMenu", "Scenes" })) -- inferred equivalent call

					if not success2 or type(result3) ~= "table" then
						result3 = false
					end

					v18 = result3
				end

				if not v18 then
					return
				end

				local v20 = v3[p]
				local success2, result3 = pcall(v18.build, v20.name, scene)
				v19.building = false

				if success2 and result3 then
					if v20.from and v20.look then
						local cframe = CFrame.lookAt(v20.from, v20.look)

						for _, viewportFrame in { scene, scene.Parent:FindFirstChild("SceneStill") } do
							local currentCamera = viewportFrame
								and viewportFrame:IsA("ViewportFrame")
								and viewportFrame.CurrentCamera

							if not currentCamera then
								continue
							end

							currentCamera.CFrame = cframe
							currentCamera.FieldOfView = v20.fov or currentCamera.FieldOfView
						end
					end

					v19.scene = result3
					v19.shown = result3.duration
					result3.pose(result3.duration)
				elseif not success2 then
					warn("[Practice] the " .. p .. " card's scene: " .. tostring(result3))
				end
			end)
		end
		local function hovered(button2): boolean
			if button2:IsA("GuiButton") then
				local guiState = button2.GuiState
				return guiState == Enum.GuiState.Hover
					or guiState == Enum.GuiState.Press
					or GuiService.SelectedObject == button2
			end

			local start = button2:FindFirstChild("Start")

			if start and start:IsA("GuiButton") then
				local guiState = start.GuiState

				if
					guiState == Enum.GuiState.Hover
					or guiState == Enum.GuiState.Press
					or GuiService.SelectedObject == start
				then
					return true
				end
			end

			return false
		end

		RunService.RenderStepped:Connect(function(dt: number)
			if not v6:isOpen() then
				return
			end

			local now = os.clock()

			for _, v19 in v17 do
				local scene = v19.scene

				if not (scene and v19.button.Visible and v19.button.Parent.Visible) then
					continue
				end

				if hovered(v19.button) and data.preferredInput() ~= "Touch" then
					if not v19.hoverAt then
						v19.hoverAt = now
					end

					v19.shown = math.min(cubicOut((now - v19.hoverAt) / 5) * (1 / 3), scene.duration) -- inferred equivalent call
				else
					v19.hoverAt = nil
					v19.shown += (scene.duration - v19.shown) * math.min(1, dt * 8)
				end

				scene.pose(v19.shown)
			end
		end)

		local outfield = free2:FindFirstChild("Outfield")
		local keeper = free2:FindFirstChild("Keeper")
		local asKeeper = free2:FindFirstChild("AsKeeper")
		local asOutfield = free2:FindFirstChild("AsOutfield")

		local function growApart(p, p2)
			if not (p and p2) then
				return
			end

			local v19 = p.Position.X.Scale < p2.Position.X.Scale

			for _, v20 in { p, p2 } do
				local vector2 = Vector2.new((v20 == p) == v19 and 1 or 0, 0.5)
				local v21 = vector2 - v20.AnchorPoint
				local size = v20.Size
				v20.Position += UDim2.new(
					size.X.Scale * v21.X,
					size.X.Offset * v21.X,
					size.Y.Scale * v21.Y,
					size.Y.Offset * v21.Y
				)
				v20.AnchorPoint = vector2
			end
		end
		growApart(outfield, keeper)
		growApart(asKeeper and asKeeper:FindFirstChild("Left"), asKeeper and asKeeper:FindFirstChild("Right"))

		local v19 = { Keeper = "keeper drill", Defend = "defending drill", Lesson = "lesson" }

		local function drillAt(p: number)
			local attribute = folder:GetAttribute(Practice.DRILL_SIDE .. p)

			if type(attribute) ~= "string" or attribute == "" then
				return nil, nil
			end

			local v20, v21 = string.match(attribute, "^(%a+):(%-?%d+)$")
			local v22

			if v21 then
				v22 = Players:GetPlayerByUserId((tonumber(v21)))
			end

			return v22, v20
		end

		local function openFor(p: number): boolean -- 2 equivalent calls inferred from this helper
			local freeKeeper = Practice.freeKeeper(p)

			if freeKeeper and freeKeeper ~= localPlayer then
				return false
			end

			local attribute = folder:GetAttribute(Practice.DRILL_SIDE .. p)
			local playerByUserId

			if type(attribute) == "string" and attribute ~= "" then
				local _, v20 = string.match(attribute, "^(%a+):(%-?%d+)$")

				if v20 then
					playerByUserId = Players:GetPlayerByUserId((tonumber(v20)))
				end
			end

			return playerByUserId == nil or playerByUserId == localPlayer
		end

		success = function()
			if Practice.keeperGoal(localPlayer) ~= 0 then
				data.send("Keep", 0)
			end

			if localPlayer:GetAttribute(attr.InGoal) == true then
				data.send("InGoal", false)
			end

			if Practice.defending() then
				data.send("Defend", false)
			end
		end

		bind(outfield, success) -- inferred equivalent call

		success = function()
			if Practice.keeperGoal(localPlayer) ~= 0 then
				return
			end

			local send = data.send
			local v20 = openFor(1) -- inferred equivalent call
			local v21

			if v20 then
				v21 = 1
			else
				v21 = openFor(-1) and -1 or 1 -- inferred equivalent call
			end

			send("Keep", v21)
		end

		bind(keeper, success) -- inferred equivalent call
		local children = {}

		for k, childName in { [-1] = "Left", [1] = "Right" } do
			local child = asKeeper and asKeeper:FindFirstChild(childName)
			local function fn2()
				if Practice.keeperGoal(localPlayer) ~= k then
					data.send("Keep", k)
				end
			end

			child = bind(child, fn2) -- inferred equivalent call

			if child then
				children[k] = child
			end
		end

		local v20

		if asKeeper then
			v20 = asKeeper

			for _, childName in { "Score", "Clear" } do
				v20 = v20 and v20:FindFirstChild(childName)
			end
		else
			v20 = asKeeper
		end

		success = function()
			data.send("FreeScore")
		end

		bind(v20, success) -- inferred equivalent call
		local savesValue = asKeeper and asKeeper:FindFirstChild("SavesValue", true)
		local goalsValue = asKeeper and asKeeper:FindFirstChild("GoalsValue", true)
		local function showFreeScore()
			local attribute = localPlayer:GetAttribute(free.Saves)
			local attribute2 = localPlayer:GetAttribute(free.Goals)

			if savesValue then
				savesValue.Text = tostring(type(attribute) ~= "number" and 0 or attribute)
			end

			if goalsValue then
				goalsValue.Text = tostring(type(attribute2) ~= "number" and 0 or attribute2)
			end
		end
		localPlayer:GetAttributeChangedSignal(free.Saves):Connect(showFreeScore)
		localPlayer:GetAttributeChangedSignal(free.Goals):Connect(showFreeScore)
		showFreeScore()

		local keepers = asOutfield and asOutfield:FindFirstChild("Keepers")
		local row = keepers and keepers:FindFirstChild("Row")
		local line = asOutfield and asOutfield:FindFirstChild("Line")
		local line2 = asOutfield and asOutfield:FindFirstChild("Line2")
		local v21 = not line and 0 or line.Position.Y.Scale
		local clones = {}
		local v22 = "G"

		local function showKeepers()
			for _, v23 in clones do
				v23:Destroy()
			end

			table.clear(clones)
			local v23 = {}
			local count = 0
			local v24 = nil
			local v25 = nil

			for _, layoutOrder in { -1, 1 } do
				local freeKeeper = Practice.freeKeeper(layoutOrder)
				local attribute = folder:GetAttribute(Practice.DRILL_SIDE .. layoutOrder)
				local v26, playerByUserId

				if type(attribute) == "string" and attribute ~= "" then
					local v27
					v26, v27 = string.match(attribute, "^(%a+):(%-?%d+)$")

					if v27 then
						playerByUserId = Players:GetPlayerByUserId((tonumber(v27)))
					end
				end

				local displayName = nil
				local text = ""
				local v27 = nil

				if playerByUserId and playerByUserId ~= localPlayer then
					v25 = v26
					v24 = playerByUserId
				end

				if freeKeeper and freeKeeper ~= localPlayer then
					displayName = freeKeeper.DisplayName

					if playerByUserId == freeKeeper and v26 == "Lesson" then
						v27 = freeKeeper
						text = "In a goalkeeping lesson."
					else
						text = `Call your pass machine with {v22} and shoot at them.`
						v27 = freeKeeper
					end
				elseif playerByUserId and v26 == "Keeper" and playerByUserId ~= localPlayer then
					displayName = playerByUserId.DisplayName
					v27 = playerByUserId
					text = "In the goalkeeper drill."
				elseif not (freeKeeper or playerByUserId) then
					table.insert(v23, layoutOrder)
				end

				if displayName then
					count += 1
				end

				if not (displayName and row and keepers) then
					continue
				end

				local clone2 = row:Clone()
				v6:adopt(clone2, row)
				clone2.Name = "Keeper" .. layoutOrder
				clone2.Visible = true
				clone2.LayoutOrder = layoutOrder
				local playerName = clone2:FindFirstChild("PlayerName")
				local sub = clone2:FindFirstChild("Sub")

				if playerName then
					playerName.Text = `{displayName}, {v2[layoutOrder]} GOAL`
				end

				if sub then
					sub.Text = text
				end

				local swatch = clone2:FindFirstChild("Swatch")

				if swatch and swatch:IsA("GuiObject") and v27 then
					local headshot2 = Instance.new("ImageLabel")
					headshot2.Name = "Headshot"
					headshot2.BackgroundTransparency = 1
					headshot2.Size = UDim2.fromScale(1, 1)
					headshot2.Parent = swatch
					headshot(v27.UserId, headshot2) -- inferred equivalent call
				end

				clone2.Parent = keepers
				table.insert(clones, clone2)
			end

			local v26 = folder:GetAttribute(attr.Goalie) == true
			local v27 = folder:GetAttribute(PracticeGear.WALL) == true
			local text, text2

			if #v23 == 2 and v27 then
				text = "The target wall is in both goals."
				text2 = "Go in one yourself to take its place."
			elseif #v23 == 2 and v26 then
				text = "The AI goalkeeper is in both goals."
				text2 = "Go in one yourself to take its place."
			elseif #v23 == 2 then
				text = "Both goals are open. Go in one yourself,"
				text2 = "or turn on the AI goalkeeper."
			elseif #v23 == 1 and v27 then
				text = `The target wall is in the {string.lower(v2[v23[1]])} goal.`
				text2 = "Go in it yourself to take its place."
			elseif #v23 == 1 and v26 then
				text = `The AI goalkeeper is in the {string.lower(v2[v23[1]])} goal.`
				text2 = "Go in it yourself to take its place."
			elseif #v23 == 1 then
				text = `The {string.lower(v2[v23[1]])} goal is open. Go in it yourself,`
				text2 = "or turn on the AI goalkeeper."
			elseif v24 then
				text = `{v24.DisplayName}'s {v19[v25 or ""] or "drill"} is using the ball.`
				text2 = "Shoot at the keeper once it's over."
			elseif count == 2 then
				text = "Both goals have a keeper."
				text2 = "Shoot at them with your pass machine."
			else
				text = "One goal has a keeper."
				text2 = "You're using the other end."
			end

			if line and line2 then
				line.Text = text
				line2.Text = text2

				local v28 = #clones
				local v29

				if keepers then
					v29 = keepers.Position.Y.Scale + v28 * (6 / 61)
				else
					v29 = v21
				end

				line.Position = UDim2.fromScale(line.Position.X.Scale, v29)
				line2.Position = UDim2.fromScale(line2.Position.X.Scale, v29 + 25 / 732)
			end
		end

		local modes = free2:FindFirstChild("Modes")
		local buttonsByChildName = {}
		local v23 = nil
		local fn2

		local function fn3() -- 1 equivalent call inferred from this helper
			return localPlayer:GetAttribute(attr.InGoal) == true or Practice.defending()
		end

		local function showFree(flag: boolean)
			local keeperGoal = Practice.keeperGoal(localPlayer)
			local visible = keeperGoal ~= 0

			if outfield then
				paintChip(outfield, not visible and not fn3(), flag) -- inferred equivalent call
			end

			if keeper then
				paintChip(keeper, visible, flag) -- inferred equivalent call
			end

			if asKeeper then
				asKeeper.Visible = visible
			end

			if asOutfield then
				asOutfield.Visible = not visible
			end

			for k, v24 in children do
				local freeKeeper = Practice.freeKeeper(k)
				local attribute = folder:GetAttribute(Practice.DRILL_SIDE .. k)
				local v25, playerByUserId

				if type(attribute) == "string" and attribute ~= "" then
					local v26
					v25, v26 = string.match(attribute, "^(%a+):(%-?%d+)$")

					if v26 then
						playerByUserId = Players:GetPlayerByUserId((tonumber(v26)))
					end
				end

				local sub = v24:FindFirstChild("Sub", true)
				local v26, text

				if keeperGoal == k then
					v26 = color3
					text = "You are in this goal"
				elseif freeKeeper and freeKeeper ~= localPlayer then
					v26 = color5
					text = `{freeKeeper.DisplayName} is in this goal`
				elseif playerByUserId and playerByUserId ~= localPlayer then
					v26 = color5

					if v25 == "Keeper" then
						text = `{playerByUserId.DisplayName}'s goalkeeper drill`
					elseif v25 == "Lesson" then
						text = `{playerByUserId.DisplayName}'s lesson`
					else
						text = `{playerByUserId.DisplayName}'s defending drill`
					end
				else
					v26 = color2
					text = "Open"
				end

				paint(v24, v26, nil, flag)

				if sub then
					sub.Text = text
				end
			end

			showKeepers()
			fn2(flag)
		end

		local function bindMode(childName: string) -- 1 equivalent call inferred from this helper
			local button2 = buttonsByChildName[childName]
			local function fn4()
				data.send("Mode", childName)
			end

			if button2 then
				if not button2:IsA("GuiButton") then
					return
				end

				v7[button2] = fn4
				rebind(button2) -- inferred equivalent call
			end
		end

		for _, childName in { "High", "Bounce", "Ground", Practice.SHOTS } do
			local button2 = modes and modes:FindFirstChild(childName)

			if not (button2 and button2:IsA("GuiButton")) then
				continue
			end

			buttonsByChildName[childName] = button2
			bindMode(childName) -- inferred equivalent call
		end

		local v24 = free2

		for _, childName in { "Call", "Hint" } do
			v24 = v24 and v24:FindFirstChild(childName)
		end

		local function showCall()
			if not v24 then
				return
			end

			local preferredInput = data.preferredInput()
			local v25 = localPlayer:GetAttribute(attr.Machine) == true
			local attribute = localPlayer:GetAttribute(attr.Mode)

			if not v25 then
				v24.Text = "Turn the machine on to use it"
			elseif attribute == Practice.SHOTS then
				v24.Text = preferredInput == "Touch" and "Tap CALL and your machine shoots at your goal"
					or preferredInput == "Gamepad" and "Press D-pad left and your machine shoots at your goal"
					or "Press G and your machine shoots at your goal"
			else
				v24.Text = preferredInput == "Touch" and "Tap CALL to call for the ball"
					or preferredInput == "Gamepad" and "Press D-pad left to call for the ball"
					or "Press G to call for the ball"
			end
		end
		fn2 = function(flag: boolean)
			local visible = Practice.keeperGoal(localPlayer) ~= 0
			local v25 = buttonsByChildName[Practice.SHOTS]

			if v25 and v25.Visible ~= visible then
				v25.Visible = visible
				local v26 = visible and 4 or 3

				for _, v27 in buttonsByChildName do
					v27.Size = UDim2.fromScale((552 - (v26 - 1) * 8) / v26 / 552, 1)
				end
			end

			local attribute = localPlayer:GetAttribute(attr.Mode)
			local v26 = (type(attribute) ~= "string" or not buttonsByChildName[attribute]) and "Ground" or attribute

			if v26 == v23 and not flag then
				return
			end

			local v27 = v26 ~= v23
			v23 = v26

			for k, v28 in buttonsByChildName do
				local v29 = if k == v26 then color3 else color2
				paint(v28, v29, nil, flag and v27)
			end

			showCall()
		end
		localPlayer:GetAttributeChangedSignal(attr.Mode):Connect(function()
			fn2(true)
		end)

		local function showMachine()
			local v25 = localPlayer:GetAttribute(attr.Machine) == true and 0 or 0.55

			for _, v26 in buttonsByChildName do
				local label = textOf(v26) -- inferred equivalent call

				if label then
					v6:setRest(label, "TextTransparency", v25)
				end
			end

			if v24 then
				v6:setRest(v24, "TextTransparency", v25 * 0.7 + 0.3)
			end

			showCall()
		end
		localPlayer:GetAttributeChangedSignal(attr.Machine):Connect(showMachine)

		local v25 = false
		local function switch(instance, attributeName: string, instance2, p: string)
			local toggle = instance and instance:FindFirstChild("Toggle")

			if not (toggle and toggle:IsA("GuiButton")) then
				return
			end

			local knob = toggle:FindFirstChild("Knob")
			local state = toggle:FindFirstChild("State")
			local v26

			if knob then
				v26 = knob.BackgroundColor3
			else
				v26 = color2
			end

			local function show(flag: boolean)
				if knob then
					knob.Position = UDim2.fromScale(flag and 0.5 or 0.04, knob.Position.Y.Scale)
					local backgroundColor = if flag then color3 else v26
					knob.BackgroundColor3 = backgroundColor
				end

				if state then
					state.Text = flag and "ON" or "OFF"
					state.Position = UDim2.fromScale(flag and 0.25 or 0.75, state.Position.Y.Scale)
				end
			end
			Button.bind(toggle, {
				onActivated = function()
					local v27 = instance2:GetAttribute(attributeName) == true

					show(not v27)

					if p == "Machine" then
						data.send(p, not v27, data.look())

						if not v27 and not v25 and data.preferredInput() == "Touch" then
							v25 = true
							data.notice("Hold the pass machine for a moment to pick it up and move it.", 4)
						end
					else
						data.send(p, not v27)
					end
				end
			})

			instance2:GetAttributeChangedSignal(attributeName):Connect(function()
				show(instance2:GetAttribute(attributeName) == true)
			end)
			show(instance2:GetAttribute(attributeName) == true)
		end
		switch(free2:FindFirstChild("Machine"), attr.Machine, localPlayer, "Machine")
		switch(free2:FindFirstChild("Goalie"), attr.Goalie, folder, "Goalie")
		switch(free2:FindFirstChild("Defender"), attr.Defender, folder, "Defender")
		switch(free2:FindFirstChild("GoalReset"), attr.GoalReset, folder, "GoalReset")
		folder:GetAttributeChangedSignal(attr.Goalie):Connect(showKeepers)
		folder:GetAttributeChangedSignal(PracticeGear.WALL):Connect(showKeepers)
		local v26 = free2

		for _, childName in { "Cones", "Add" } do
			v26 = v26 and v26:FindFirstChild(childName)
		end

		local v27 = free2

		for _, childName in { "Cones", "Count" } do
			v27 = v27 and v27:FindFirstChild(childName)
		end

		success = function()
			local attribute = folder:GetAttribute(attr.Cones)

			if type(attribute) == "number" and Practice.MAX_CONES <= attribute then
				data.notice(`That's all {Practice.MAX_CONES} cones out. Drag them where you want them.`)
			elseif PracticeGear.outCount(folder) >= PracticeGear.MAX_OUT then
				data.notice(`Only {PracticeGear.MAX_OUT} cones and gear can be out at once. Clear some to add more.`)
			else
				data.send("AddCone", data.look())
			end
		end

		bind(v26, success) -- inferred equivalent call
		local v28 = free2

		for _, childName in { "Cones", "Clear" } do
			v28 = v28 and v28:FindFirstChild(childName)
		end

		success = function()
			data.send("ClearCones")
		end

		bind(v28, success) -- inferred equivalent call
		local label2 = textOf(v26) -- inferred equivalent call

		local function showCones()
			local attribute = folder:GetAttribute(attr.Cones)
			local v29 = type(attribute) ~= "number" and 0 or attribute

			if v27 then
				v27.Text = `{v29}/{Practice.MAX_CONES}`
			end

			if label2 then
				v6:setRest(
					label2,
					"TextTransparency",
					(Practice.MAX_CONES <= v29 or PracticeGear.outCount(folder) >= PracticeGear.MAX_OUT) and 0.55 or 0
				)
			end
		end
		folder:GetAttributeChangedSignal(attr.Cones):Connect(showCones)

		for _, v29 in PracticeGear.COUNT do
			folder:GetAttributeChangedSignal(v29):Connect(showCones)
		end

		showCones()
		local v29 = free2

		for _, childName in { "Move", "Hint" } do
			v29 = v29 and v29:FindFirstChild(childName)
		end

		for _, childName in { "Move", "Button" } do
			free2 = free2 and free2:FindFirstChild(childName)
		end

		success = function()
			menu2.close()

			if data.preferredInput() == "Gamepad" then
				data.drag.padMode(true)
			else
				data.drag.touchMode(true)
			end
		end

		bind(free2, success) -- inferred equivalent call
		local v30 = nil

		function menu2.showState()
			showCones()
			showMachine()

			if v30 then
				v30.showState()
			end
		end

		for _, v31 in { free.Goal, attr.InGoal, defend.On } do
			localPlayer:GetAttributeChangedSignal(v31):Connect(function()
				showFree(true)
			end)
		end

		for _, v31 in {
			free.At .. "-1",
			free.At .. "1",
			Practice.DRILL_SIDE .. "-1",
			Practice.DRILL_SIDE .. "1"
		} do
			folder:GetAttributeChangedSignal(v31):Connect(function()
				showFree(true)
			end)
		end

		local v31 = Practice.keeperGoal(localPlayer)
		local v32 = 0
		local v38 = 0
		local v39 = -1e999
		local v40 = nil
		local function faceOut() -- 2 equivalent calls inferred from this helper
			if v32 ~= 0 and v40 and math.abs(v39 - v38) < 3 then
				GameCamera.face(v40.Position + Vector3.new(-v32 * 60, 0, 0))
				v32 = 0
			end
		end
		Net:RemoteEvent(Placement.REMOTE).OnClientEvent:Connect(function(p, p2)
			if p == localPlayer.Character and typeof(p2) == "CFrame" then
				v39 = os.clock()
				v40 = p2
				faceOut() -- inferred equivalent call
			end
		end)
		localPlayer:GetAttributeChangedSignal(free.Goal):Connect(function()
			local keeperGoal = Practice.keeperGoal(localPlayer)

			if keeperGoal ~= 0 and keeperGoal ~= v31 then
				local now = os.clock()
				v32 = keeperGoal
				v38 = now
				faceOut() -- inferred equivalent call
			end

			v31 = keeperGoal
		end)
		function v15.Free()
			buildScene("Outfield", outfield)
			buildScene("Keeper", keeper)
		end

		local keeperDrill = drills:FindFirstChild("KeeperDrill")
		local defend2 = drills:FindFirstChild("Defend")
		local keeperKinds = keeperDrill and keeperDrill:FindFirstChild("KeeperKinds")
		local childrenByChildName = {}

		local function showKinds(flag: boolean)
			local keeperKinds2 = Practice.keeperKinds()

			for k, v41 in childrenByChildName do
				paintChip(v41, keeperKinds2[k] == true, flag) -- inferred equivalent call
			end
		end

		local v41 = 0

		for _, childName in Practice.KEEPER_KINDS do
			local child = keeperKinds and keeperKinds:FindFirstChild(childName)
			local function fn4()
				local count = 0

				for _, v42 in childrenByChildName do
					if v9[v42] == color3 then
						count += 1
					end
				end

				local v42 = v9[childrenByChildName[childName]] == color3

				if v42 and count <= 1 then
					data.notice("Keep at least one kind of shot on.")
					return
				end

				paintChip(childrenByChildName[childName], not v42, true) -- inferred equivalent call
				data.send("KeeperShot", childName, not v42)
				local now = os.clock()
				v41 = now
				task.delay(1, function()
					if v41 == now then
						showKinds(true)
					end
				end)
			end

			child = bind(child, fn4) -- inferred equivalent call

			if child then
				childrenByChildName[childName] = child
			end
		end

		folder:GetAttributeChangedSignal(attr.KeeperShots):Connect(function()
			if os.clock() - v41 >= 1 then
				showKinds(true)
			end
		end)
		showKinds(false)

		drills = keeperDrill and keeperDrill:FindFirstChild("Score")
		local savesValue2 = drills and drills:FindFirstChild("SavesValue", true)
		local goalsValue2 = drills and drills:FindFirstChild("GoalsValue", true)
		success = drills and drills:FindFirstChild("Clear")
		drills = function()
			data.send("KeeperScore")
		end

		bind(success, drills) -- inferred equivalent call

		local function showScore()
			local attribute = folder:GetAttribute(attr.Saves)
			local attribute2 = folder:GetAttribute(attr.Goals)

			if savesValue2 then
				savesValue2.Text = tostring(type(attribute) ~= "number" and 0 or attribute)
			end

			if goalsValue2 then
				goalsValue2.Text = tostring(type(attribute2) ~= "number" and 0 or attribute2)
			end
		end
		folder:GetAttributeChangedSignal(attr.Saves):Connect(showScore)
		folder:GetAttributeChangedSignal(attr.Goals):Connect(showScore)
		showScore()
		local streak = keeperDrill and keeperDrill:FindFirstChild("Streak")
		local guiObjects = {}

		for i = 1, 20 do
			local guiObject2 = streak and streak:FindFirstChild("Dot" .. i, true)

			if guiObject2 and guiObject2:IsA("GuiObject") then
				table.insert(guiObjects, guiObject2)
			else
				break
			end
		end

		local v42 = {}
		local v43 = nil
		local function showStreak()
			for k, v44 in guiObjects do
				local v45 = v42[#v42 - #guiObjects + k]
				local backgroundColor

				if v45 == "save" or v45 == "catch" then
					backgroundColor = color3
				elseif v45 == "goal" then
					backgroundColor = color7
				elseif v45 == "miss" then
					backgroundColor = color8
				else
					backgroundColor = color9
				end

				v44.BackgroundColor3 = backgroundColor
			end
		end
		local function onResult(flag: boolean)
			local attribute = folder:GetAttribute(attr.Result)

			if attribute == "" or attribute == nil then
				table.clear(v42)
				v43 = 0
				showStreak()
			else
				local v44, v45 = string.match(tostring(attribute), "^(%d+)|(%a+)|")
				local v46 = tonumber(v44)

				if not (v46 and v45) then
					return
				end

				if not flag and v43 and v43 < v46 then
					table.insert(v42, v45)

					while #v42 > #guiObjects do
						table.remove(v42, 1)
					end

					showStreak()
				end

				v43 = v46
			end
		end
		folder:GetAttributeChangedSignal(attr.Result):Connect(function()
			onResult(false)
		end)
		drills = folder:GetAttribute(attr.Result)

		if drills == "" or drills == nil then
			table.clear(v42)
			v43 = 0
			showStreak()
		else
			local v44, v45 = string.match(tostring(drills), "^(%d+)|(%a+)|")
			local v46 = tonumber(v44)

			if v46 and v45 then
				v43 = v46
			end
		end

		showStreak()

		local v44 = not defend2 and {
			refresh = function(_: string) end
		} or DefendDrill.start({
			gui = button,
			body = defend2,
			chip = chip,
			paint = paintChip,
			bind = bind,
			send = data.send,
			notice = data.notice
		})

		local start = keeperDrill and keeperDrill:FindFirstChild("Start")
		local start2 = defend2 and defend2:FindFirstChild("Start")
		drills = function()
			local v45 = localPlayer:GetAttribute(attr.InGoal) == true
			data.send("InGoal", not v45)

			if not v45 then
				menu2.close()
			end
		end

		bind(start, drills) -- inferred equivalent call

		drills = function()
			local defending = Practice.defending()
			data.send("Defend", not defending)

			if not defending then
				menu2.close()
			end
		end

		bind(start2, drills) -- inferred equivalent call

		local function showStarts(flag: boolean)
			for k, v45 in {
				[start] = localPlayer:GetAttribute(attr.InGoal) == true,
				[start2] = Practice.defending()
			} do
				if not k then
					continue
				end

				local label = textOf(k) -- inferred equivalent call

				if label then
					label.Text = v45 and "STOP DRILL" or "START DRILL"
				end

				local v47 = if v45 then color else color3
				local v48 = if v45 then color2 else color
				paint(k, v47, v48, flag)
			end
		end
		localPlayer:GetAttributeChangedSignal(attr.InGoal):Connect(function()
			showStarts(true)
		end)
		localPlayer:GetAttributeChangedSignal(defend.On):Connect(function()
			showStarts(true)
		end)
		showStarts(false)
		function v15.Drills()
			buildScene("KeeperDrill", keeperDrill)
			buildScene("Defend", defend2)
		end

		local here = friends:FindFirstChild("Here")
		local row2 = here and here:FindFirstChild("Row")
		local open = here and here:FindFirstChild("Open")
		local v45 = friends

		for _, childName in { "HereTitle", "Count" } do
			v45 = v45 and v45:FindFirstChild(childName)
		end

		local clones2 = {}
		local clones3 = {}
		local function prompt()
			local v46 = inviteList() -- inferred equivalent call

			if v46 then
				v46.prompt()
			else
				data.notice("Invites aren't ready yet. Try again in a moment.")
			end
		end

		local function statusOf(player) -- 1 equivalent call inferred from this helper
			if Practice.keeperGoal(player) ~= 0 then
				return "IN GOAL", color3
			end

			if player:GetAttribute(attr.InGoal) == true then
				return "GOALKEEPER DRILL", color6
			end

			if Practice.defending(player) then
				return "DEFENDING DRILL", color6
			end

			return "OUTFIELD", color4
		end

		local function showHere()
			if not (here and row2) then
				return
			end

			for _, v46 in clones2 do
				drop(v46)
			end

			for _, v46 in clones3 do
				drop(v46)
			end

			table.clear(clones2)
			table.clear(clones3)
			local players = Players:GetPlayers()
			table.sort(players, function(a, b): boolean
				if a == localPlayer or b == localPlayer then
					return a == localPlayer
				end

				return a.DisplayName:lower() < b.DisplayName:lower()
			end)

			for k, player in players do
				local clone2 = row2:Clone()
				v6:adopt(clone2, row2)
				clone2.Name = "Player" .. player.UserId
				clone2.Visible = true
				clone2.LayoutOrder = k
				local displayName = clone2:FindFirstChild("DisplayName")

				if displayName then
					displayName.AutoLocalize = player == localPlayer
					displayName.Text = player == localPlayer and "You" or player.DisplayName
				end

				local text, backgroundColor = statusOf(player) -- inferred equivalent call
				local status = clone2:FindFirstChild("Status")

				if status then
					status.BackgroundColor3 = backgroundColor
					local label = status:FindFirstChild("Label")

					if label then
						label.Text = text
					end
				end

				local headshot2 = clone2:FindFirstChild("Headshot")

				if headshot2 then
					headshot(player.UserId, headshot2) -- inferred equivalent call
				end

				clone2.Parent = here
				table.insert(clones2, clone2)
			end

			if open then
				for i = #players + 1, 4 do
					local clone2 = open:Clone()
					v6:adopt(clone2, open)
					clone2.Name = "Open" .. i
					clone2.Visible = true
					clone2.LayoutOrder = i + 100
					bind(clone2, prompt) -- inferred equivalent call
					clone2.Parent = here
					table.insert(clones3, clone2)
				end
			end

			if v45 then
				v45.Text = `{#players}/{4}`
			end

			showPlayers() -- inferred equivalent call
		end
		local v46 = {}
		local function watchPlayer(object)
			local connections = {}

			for _, v47 in { free.Goal, attr.InGoal, defend.On } do
				table.insert(connections, object:GetAttributeChangedSignal(v47):Connect(function()
					showHere()
					showFree(true)
				end))
			end

			v46[object] = connections
		end

		for _, v47 in Players:GetPlayers() do
			watchPlayer(v47)
		end

		Players.PlayerAdded:Connect(function(player)
			watchPlayer(player)
			showHere()
			showFree(false)
		end)
		Players.PlayerRemoving:Connect(function(player)
			for _, connection in v46[player] or {} do
				connection:Disconnect()
			end

			v46[player] = nil
			task.defer(function()
				showHere()
				showFree(false)
			end)
		end)

		local now = friends:FindFirstChild("Now")
		local row3 = now and now:FindFirstChild("Row")
		local v47 = { friends:FindFirstChild("Empty"), friends:FindFirstChild("Empty2") }
		local v48 = {}
		local function sizeNow()
			if not now then
				return
			end

			local y = now.AbsoluteSize.Y

			if y <= 0 then
				return
			end

			local uiListLayout = now:FindFirstChildOfClass("UIListLayout")

			if uiListLayout then
				uiListLayout.Padding = UDim.new(0, (math.floor(y * (4 / 165))))
			end

			for _, v49 in v48 do
				v49.Size = UDim2.new(1, -10, 0, (math.floor(y * (31 / 165))))
			end
		end

		if now then
			now:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeNow)
		end

		local v49 = {
			invite = "INVITE",
			inviting = "INVITING...",
			invited = "INVITED",
			full = "FULL"
		}
		local v50 = { invite = color3, inviting = color3, invited = color2, full = color5 }
		local function showNow()
			local v51 = inviteList() -- inferred equivalent call
			local v52 = not v51 and {} or v51.entries()
			local idSet = {}

			for k, v53 in v52 do
				idSet[v53.id] = true
				local v54 = v48[v53.id]

				if not v54 and row3 and now then
					v54 = row3:Clone()
					v6:adopt(v54, row3)
					v54.Name = "Friend" .. v53.id
					v54.Visible = true
					local displayName = v54:FindFirstChild("DisplayName")
					local tag = v54:FindFirstChild("Tag")

					if displayName then
						displayName.AutoLocalize = false
						displayName.Text = v53.display
					end

					if tag then
						tag.Text = v53.clubmate and "CLUBMATE" or "FRIEND"
					end

					local headshot2 = v54:FindFirstChild("Headshot")

					if headshot2 then
						headshot(v53.id, headshot2) -- inferred equivalent call
					end

					local id = v53.id
					bind(v54:FindFirstChild("Invite"), function() -- inferred equivalent call
						local v55 = inviteList() -- inferred equivalent call

						if v55 then
							v55.invite(id)
						end
					end)
					v54.Parent = now
					v48[v53.id] = v54
				end

				if not v54 then
					continue
				end

				v54.LayoutOrder = k
				local invite = v54:FindFirstChild("Invite")
				local v55 = not v51 and "invite" or v51.state(v53.id)

				if not invite then
					continue
				end

				local label3 = textOf(invite) -- inferred equivalent call

				if label3 then
					label3.Text = v49[v55] or "INVITE"
				end

				local backgroundColor = v50[v55] or color3
				local fill = invite:FindFirstChild("Fill") or invite
				local label = invite and invite:FindFirstChild("Label", true)
				local _ = label and label:IsA("TextLabel")

				local uiStroke = fill:FindFirstChildOfClass("UIStroke")

				if uiStroke then
					v6:setRest(uiStroke, "Transparency", backgroundColor == color3 and 1 or 0.6)
				end

				local v58 = v9[invite]
				v9[invite] = backgroundColor

				if not (v58 ~= backgroundColor and (v58 ~= nil or fill.BackgroundColor3 ~= backgroundColor)) then
					continue
				end

				fill.BackgroundColor3 = backgroundColor
				rebind(invite) -- inferred equivalent call
			end

			for k, v53 in v48 do
				if idSet[k] then
					continue
				end

				drop(v53)
				v48[k] = nil
			end

			for _, guiObject2 in v47 do
				if guiObject2 and guiObject2:IsA("GuiObject") then
					guiObject2.Visible = #v52 == 0
				end
			end

			sizeNow()
		end
		bind(friends:FindFirstChild("More"), prompt)

		local v51 = nil
		local function hook()
			local v52 = inviteList() -- inferred equivalent call

			if not v52 or v52 == v51 then
				return
			end

			v51 = v52
			v52.changed:Connect(function()
				if v10 == "Friends" then
					showNow()
				end
			end)
			function v52.onButton(): boolean
				menu2.open(data.preferredInput() == "Gamepad")
				fn("Friends", true)
				return true
			end

			if v6:isOpen() and v10 == "Friends" then
				v52.watch(true)
			end
		end
		task.spawn(function()
			for _ = 1, 60 do
				hook()

				if v51 then
					break
				end

				task.wait(1)
			end
		end)
		function v15.Friends()
			hook()
			showHere()
			showNow()
		end

		bind(footer:FindFirstChild("Reset"), function()
			data.send("Reset", data.look())
		end)
		local leave = footer:FindFirstChild("Leave")
		local leaveConfirm = button:FindFirstChild("LeaveConfirm")
		local v52

		if leaveConfirm then
			v52 = Window.new(leaveConfirm, { startOpen = false })
		else
			v52 = nil
		end

		button = leaveConfirm and leaveConfirm:FindFirstChild("Leave", true)
		local stay = leaveConfirm and leaveConfirm:FindFirstChild("Stay", true)
		local v53 = textOf(button)
		local text2 = not v53 and "LEAVE" or v53.Text
		local practiceLeaveMenu = InputActions.new("PracticeLeaveMenu", {
			Priority = 1000,
			Sink = true,
			Enabled = false
		})
		practiceLeaveMenu:Bind("Card", {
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

		local flag = false
		local v55 = false
		local count = 0
		local function resetLeave() -- 3 equivalent calls inferred from this helper
			v55 = false
			count += 1

			if v53 then
				v53.Text = text2
			end
		end
		local function goLeave()
			if v55 or v52 and not flag then
				return
			end

			v55 = true
			count += 1
			local v56 = count

			if v53 then
				v53.Text = "LEAVING..."
			end

			data.send("Leave")

			task.delay(12, function()
				if count == v56 then
					resetLeave() -- inferred equivalent call
				end
			end)
		end
		local function hideCard()
			if not flag then
				return
			end

			flag = false

			if v52 then
				v52:close()
			end

			practiceLeaveMenu:SetEnabled(false)
			local selectedObject = GuiService.SelectedObject

			if leaveConfirm and selectedObject and selectedObject:IsDescendantOf(leaveConfirm) then
				local selectedObject2
				selectedObject2 = v6:isOpen() and leave or nil
				GuiService.SelectedObject = selectedObject2
			end
		end
		local function showCard()
			if flag or not v52 then
				return
			end

			flag = true
			resetLeave() -- inferred equivalent call
			v52:open()
			practiceLeaveMenu:SetEnabled(true)

			if data.preferredInput() == "Gamepad" and stay then
				GuiService.SelectedObject = stay
			end
		end
		bind(leave, function()
			if v52 then
				if not flag then
					if not v52 then
						return
					end

					flag = true
					resetLeave() -- inferred equivalent call
					v52:open()
					practiceLeaveMenu:SetEnabled(true)

					if data.preferredInput() == "Gamepad" and stay then
						GuiService.SelectedObject = stay
					end
				end
			else
				goLeave()
			end
		end)
		bind(stay, hideCard)
		bind(button, goLeave)

		button = leaveConfirm and leaveConfirm:FindFirstChild("CloseButton", true)

		if button and button:IsA("GuiButton") then
			button.Activated:Connect(hideCard)
		end

		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode ~= Enum.KeyCode.ButtonB then
				return
			end

			if flag then
				hideCard()
			elseif menu2.isOpen() then
				menu2.close()
			end
		end)
		bindableEvent.Event:Connect(hideCard)

		RunService.Heartbeat:Connect(function()
			local open2 = v6:isOpen()

			if tab then
				local visible2 = not open2

				if visible2 then
					local visible = moveBar and moveBar.Visible
					visible2 = not visible
				end

				tab.Visible = visible2
			end

			if v12 and not open2 then
				practiceMenu:SetEnabled(false)
				holdStill(false) -- inferred equivalent call
				showShade(false) -- inferred equivalent call

				if result and type(result.setTopbarEnabled) == "function" and v14 ~= nil then
					result.setTopbarEnabled(v14)
					v14 = nil
				end

				if v11 and not GameCamera.isLocked() then
					GameCamera.setLocked(true)
				end

				v11 = false
				local v56 = inviteList() -- inferred equivalent call

				if v56 then
					v56.watch(false)
				end

				bindableEvent:Fire()
			end

			v12 = open2
		end)
		bind(tab, function()
			menu2.open(false)
		end)

		pcall(function()
			local GamepadCursor = require((parent:WaitForChild("GamepadCursor")))
			GamepadCursor.addMenu(window)
		end)

		local keyBadge = tab and tab:FindFirstChild("KeyBadge")
		local key = keyBadge and keyBadge:FindFirstChild("Key")
		local glyph = keyBadge and keyBadge:FindFirstChild("Glyph")
		local closeHint = guiObject:FindFirstChild("CloseHint")
		local keyBadge2 = footer:FindFirstChild("KeyBadge", true)
		local v56 = keeperDrill and find(keeperDrill, { "KeeperTip", "Hint" })
		local padPrev = tabs:FindFirstChild("PadPrev")
		local padNext = tabs:FindFirstChild("PadNext")

		local function showBadge(keyBadge3, preferredInput: string, text: string, p, p2: string)
			if not keyBadge3 then
				return
			end

			local key2 = keyBadge3:FindFirstChild("Key")
			local glyph2 = keyBadge3:FindFirstChild("Glyph")
			local result3

			if preferredInput == "Gamepad" then
				local success2
				success2, result3 = pcall(function()
					return UserInputService:GetImageForKeyCode(p)
				end)

				if not success2 or type(result3) ~= "string" or result3 == "" then
					result3 = nil
				end
			end

			if glyph2 then
				if result3 then
					glyph2.Image = result3
				end

				glyph2.Visible = result3 ~= nil

				if key2 then
					glyph2.ImageColor3 = key2.TextColor3
				end
			end

			if key2 then
				if preferredInput == "Gamepad" then
					text = p2
				end

				key2.Text = text
				key2.Visible = result3 == nil
			end

			keyBadge3.Visible = preferredInput ~= "Touch"
		end
		function menu2.refresh()
			local preferredInput = data.preferredInput()
			local v57 = preferredInput == "Touch"

			if keyBadge then
				local result3

				if preferredInput == "Gamepad" then
					local v58 = ButtonSelect
					local success2
					success2, result3 = pcall(function()
						return UserInputService:GetImageForKeyCode(v58)
					end)

					if not success2 or type(result3) ~= "string" or result3 == "" then
						result3 = nil
					end
				end

				if glyph then
					if result3 then
						glyph.Image = result3
					end

					glyph.Visible = result3 ~= nil
				end

				if key then
					key.Text = preferredInput == "Gamepad" and "VIEW" or "P"
					key.Size = UDim2.fromScale(
						preferredInput == "Gamepad" and 0.86 or 1,
						preferredInput == "Gamepad" and 0.42 or 0.7
					)
					key.Visible = result3 == nil
				end

				keyBadge.Visible = not v57
			end

			if closeHint then
				showBadge(closeHint:FindFirstChild("KeyBadge"), preferredInput, "P", Enum.KeyCode.ButtonB, "B")
				closeHint.Visible = not v57
			end

			showBadge(keyBadge2, preferredInput, "R", Enum.KeyCode.DPadRight, "D-RIGHT")

			for _, v58 in {
				{ padPrev, Enum.KeyCode.ButtonL1 },
				{ padNext, Enum.KeyCode.ButtonR1 }
			} do
				local v59 = v58[1]

				if not v59 then
					continue
				end

				local result3

				if preferredInput == "Gamepad" then
					local v60 = v58[2]
					local success2
					success2, result3 = pcall(function()
						return UserInputService:GetImageForKeyCode(v60)
					end)

					if not success2 or type(result3) ~= "string" or result3 == "" then
						result3 = nil
					end
				end

				if result3 then
					v59.Image = result3
				end

				v59.Visible = result3 ~= nil
				v59.ImageColor3 = color
			end

			if v29 then
				v29.Visible = not v57 and preferredInput ~= "Gamepad"
			end

			if free2 then
				free2.Visible = v57 or preferredInput == "Gamepad"
			end

			if v30 then
				v30.refresh(preferredInput)
			end

			v22 = v57 and "CALL" or preferredInput == "Gamepad" and "D-pad left" or "G"

			if v56 then
				v56.Text = v57 and "Tap RESET for a new shooter"
					or preferredInput == "Gamepad" and "Press D-pad right for a new shooter"
					or "Press R for a new shooter"
			end

			showCall()
			showKeepers()
			v44.refresh(preferredInput)
		end

		if v5.Lessons and data.lessons then
			local success2, result3 = pcall(data.lessons.mountTab, {
				page = v5.Lessons,
				bind = bind,
				paint = paint,
				drop = drop,
				menu = menu2,
				adopt = function(self, p)
					v6:adopt(self, p)
				end,
				rest = function(p, p2: string, p3: number)
					v6:setRest(p, p2, p3)
				end
			})

			if success2 and type(result3) == "table" then
				v15.Lessons = result3.refresh
			else
				warn("[Practice] the LESSONS tab didn't start: " .. tostring(result3))
				v5.Lessons.Visible = false
				v5.Lessons = nil
				local v57 = table.find(clone, "Lessons")

				if v57 then
					table.remove(clone, v57)
				end

				v57 = tabButton("Lessons")

				if v57 then
					v57.Visible = false
				end
			end
		end

		if v5.Gear then
			local success2, result3 = pcall(GearTab.mount, {
				page = v5.Gear,
				folder = folder,
				send = data.send,
				look = data.look,
				notice = data.notice,
				preferredInput = data.preferredInput,
				drag = data.drag,
				menu = menu2,
				bind = bind,
				switch = switch,
				rest = function(p, p2: string, p3: number)
					v6:setRest(p, p2, p3)
				end
			})

			if success2 and type(result3) == "table" then
				v30 = result3
				v15.Gear = result3.showState
			else
				warn("[Practice] the GEAR tab didn't start: " .. tostring(result3))
				v5.Gear.Visible = false
				v5.Gear = nil
				local v57 = table.find(clone, "Gear")

				if v57 then
					table.remove(clone, v57)
				end

				v57 = tabButton("Gear")

				if v57 then
					v57.Visible = false
				end
			end
		end

		fn(v10, false)
		showFree(false)
		menu2.refresh()
		return menu2
	end
}