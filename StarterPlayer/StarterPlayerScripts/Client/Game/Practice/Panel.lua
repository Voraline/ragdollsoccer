local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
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
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local DefendDrill = require((script.Parent:WaitForChild("DefendDrill")))

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFF9EB")

local ButtonSelect = Enum.KeyCode.ButtonSelect

local color3 = Color3.fromHex("FF6B5B")
local color4 = Color3.fromHex("B9B2A6")
local color5 = Color3.fromHex("FFF0D2")

local v = {
	"ConesTitle",
	"Cones",
	"Move",
	"PlayersTitle",
	"Goalie",
	"Defender",
	"MachineTitle",
	"Machine",
	"Modes",
	"Call",
	"GoalReset"
}
local v2 = {
	"KeeperTitle",
	"KeeperKinds",
	"KeeperHint",
	"ScoreTitle",
	"Score",
	"Streak",
	"KeeperTip"
}

local rows = DefendDrill.ROWS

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

	local uiCorner = fill:FindFirstChildOfClass("UICorner")

	if uiCorner then
		local clone = uiCorner:Clone()
		clone.Parent = shine3
	end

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

local function goalResetRow(body)
	if body:FindFirstChild("GoalReset") then
		return
	end

	local defender = body:FindFirstChild("Defender")

	if not (defender and defender:IsA("GuiObject")) then
		return
	end

	local goalReset = defender:Clone()
	goalReset.Name = "GoalReset"
	local leave = body:FindFirstChild("Leave")
	local layoutOrder

	if leave and leave:IsA("GuiObject") then
		layoutOrder = leave.LayoutOrder - 1
	else
		layoutOrder = defender.LayoutOrder + 50
	end

	goalReset.LayoutOrder = layoutOrder
	local label = goalReset:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = "Reset after goals"
	end

	goalReset.Parent = body
end

return {
	start = function(data)
		local gui = data.gui
		local folder = data.folder
		local attr = Practice.ATTR
		local localPlayer = Players.LocalPlayer
		local panel = gui:WaitForChild("Panel")
		local tab = gui:FindFirstChild("Tab")
		local moveBar = gui:FindFirstChild("MoveBar")
		local body = panel:WaitForChild("Body")

		goalResetRow(body)
		local v3 = Window.new(panel, { startOpen = false })
		local bindableEvent = Instance.new("BindableEvent")
		local v4 = { closed = bindableEvent.Event }

		local v5 = false
		local v6 = false
		local function bind(button, onActivated) -- 9 equivalent calls inferred from this helper
			if button and button:IsA("GuiButton") then
				return Button.bind(button, { onActivated = onActivated })
			end

			return nil
		end

		local function find(items) -- 10 equivalent calls inferred from this helper
			local v7 = body

			for _, childName in items do
				v7 = v7 and v7:FindFirstChild(childName)
			end

			return v7
		end

		function v4.open(flag: boolean?)
			if not v3:isOpen() then
				v5 = GameCamera.isLocked()

				if v5 then
					GameCamera.setLocked(false)
				end

				v3:open()

				task.delay(0.4, v4.showState)
			end

			if flag then
				local guiObject = find({ "Reset", "Button" }) -- inferred equivalent call

				if guiObject and guiObject:IsA("GuiObject") then
					GuiService.SelectedObject = guiObject
				end
			end
		end
		function v4.close()
			if v3:isOpen() then
				v3:close()
			end
		end
		function v4.toggle(flag: boolean?)
			if v3:isOpen() then
				v4.close()
			else
				v4.open(flag)
			end
		end
		function v4.isOpen()
			return v3:isOpen()
		end

		RunService.Heartbeat:Connect(function()
			local open = v3:isOpen()

			if tab then
				local visible2 = not open

				if visible2 then
					local visible = moveBar and moveBar.Visible
					visible2 = not visible
				end

				tab.Visible = visible2
			end

			if v6 and not open then
				if v5 and not GameCamera.isLocked() then
					GameCamera.setLocked(true)
				end

				v5 = false
				bindableEvent:Fire()
			end

			v6 = open
		end)
		local function fn()
			v4.open(false)
		end

		bind(tab, fn) -- inferred equivalent call
		local v7 = find({ "Reset", "Button" }) -- inferred equivalent call
		local function fn2()
			data.send("Reset", data.look())
		end

		bind(v7, fn2) -- inferred equivalent call
		local v8 = find({ "Cones", "Add" }) -- inferred equivalent call
		local v9 = find({ "Cones", "Count" }) -- inferred equivalent call
		local function fn3()
			local attribute = folder:GetAttribute(attr.Cones)

			if type(attribute) == "number" and Practice.MAX_CONES <= attribute then
				data.notice(`That's all {Practice.MAX_CONES} cones out. Drag them where you want them.`)
			else
				data.send("AddCone", data.look())
			end
		end

		bind(v8, fn3) -- inferred equivalent call
		local v10 = find({ "Cones", "Clear" }) -- inferred equivalent call
		local function fn4()
			data.send("ClearCones")
		end

		bind(v10, fn4) -- inferred equivalent call
		local label = v8 and v8:FindFirstChild("Label", true)
		local function showCones() -- 2 equivalent calls inferred from this helper
			local attribute = folder:GetAttribute(attr.Cones)
			local v11 = type(attribute) ~= "number" and 0 or attribute

			if v9 then
				v9.Text = `{v11}/{Practice.MAX_CONES}`
			end

			if label then
				label.TextTransparency = Practice.MAX_CONES <= v11 and 0.55 or 0
			end
		end
		folder:GetAttributeChangedSignal(attr.Cones):Connect(showCones)
		showCones() -- inferred equivalent call
		local v11 = find({ "Move", "Hint" }) -- inferred equivalent call
		local v12 = find({ "Move", "Button" }) -- inferred equivalent call
		local function fn5()
			v4.close()
			data.drag.touchMode(true)
		end

		bind(v12, fn5) -- inferred equivalent call
		local v13 = {}
		local v14 = false

		for _, childName in { "Goalie", "Defender", "Machine", "GoalReset" } do
			local child = body:FindFirstChild(childName)
			local toggle = child and child:FindFirstChild("Toggle")

			if not (toggle and toggle:IsA("GuiButton")) then
				continue
			end

			local knob = toggle:FindFirstChild("Knob")
			local state = toggle:FindFirstChild("State")
			local v15

			if knob then
				v15 = knob.BackgroundColor3
			else
				v15 = color2
			end

			local function show(flag: boolean)
				if knob then
					knob.Position = UDim2.fromScale(flag and 0.5 or 0.04, knob.Position.Y.Scale)
					local backgroundColor = if flag then color else v15
					knob.BackgroundColor3 = backgroundColor
				end

				if state then
					state.Text = flag and "ON" or "OFF"
					state.Position = UDim2.fromScale(flag and 0.25 or 0.75, state.Position.Y.Scale)
				end
			end
			v13[childName] = show
			local v16 = attr[childName]
			local v17

			if childName == "Machine" then
				v17 = localPlayer
			else
				v17 = folder
			end

			Button.bind(toggle, {
				onActivated = function()
					local v18 = v17:GetAttribute(v16) == true

					show(not v18)

					if childName == "Machine" then
						data.send(childName, not v18, data.look())

						if not v18 and not v14 and data.preferredInput() == "Touch" then
							v14 = true
							data.notice("Hold the pass machine for a moment to pick it up and move it.", 4)
						end
					else
						data.send(childName, not v18)
					end
				end
			})
			local v18 = v17
			v17:GetAttributeChangedSignal(v16):Connect(function()
				show(v18:GetAttribute(v16) == true)
			end)
			show(v17:GetAttribute(v16) == true)
		end

		local modes = body:FindFirstChild("Modes")
		local v15 = find({ "Call", "Hint" }) -- inferred equivalent call
		local buttonsByChildName = {}
		local v16 = {}

		local function bindMode(p: string)
			local v17 = buttonsByChildName[p]

			if v16[p] then
				v16[p]()
			end

			v16[p] = Button.bind(v17, {
				onActivated = function()
					data.send("Mode", p)
				end
			})
		end

		local v17 = nil

		for _, childName in Practice.MODES do
			local button = modes and modes:FindFirstChild(childName)

			if not (button and button:IsA("GuiButton")) then
				continue
			end

			buttonsByChildName[childName] = button
			bindMode(childName)
		end

		local function showMode(flag: boolean)
			local attribute = localPlayer:GetAttribute(attr.Mode)
			local v18 = (type(attribute) ~= "string" or not buttonsByChildName[attribute]) and "Ground" or attribute

			if v18 == v17 then
				return
			end

			v17 = v18

			for k, v19 in buttonsByChildName do
				local fill = v19:FindFirstChild("Fill") or v19
				local backgroundColor

				if k == v18 then
					backgroundColor = color
				else
					backgroundColor = color2
				end

				local uiStroke = fill:FindFirstChildOfClass("UIStroke")

				if flag then
					local tween = TweenService:Create(
						fill,
						TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ BackgroundColor3 = backgroundColor }
					)
					tween.Completed:Once(function()
						bindMode(k)
					end)
					tween:Play()
				else
					fill.BackgroundColor3 = backgroundColor
					bindMode(k)
				end

				if uiStroke then
					uiStroke.Transparency = k == v18 and 1 or 0.6
				end

				if k == v18 and flag then
					shine(fill)
				end
			end
		end
		localPlayer:GetAttributeChangedSignal(attr.Mode):Connect(function()
			showMode(true)
		end)
		showMode(false)

		local function showMachine()
			local textTransparency = localPlayer:GetAttribute(attr.Machine) == true and 0 or 0.55

			for _, v18 in buttonsByChildName do
				local label2 = v18:FindFirstChild("Label", true)

				if label2 and label2:IsA("TextLabel") then
					label2.TextTransparency = textTransparency
				end
			end

			if v15 then
				v15.TextTransparency = textTransparency * 0.7 + 0.3
			end
		end
		localPlayer:GetAttributeChangedSignal(attr.Machine):Connect(showMachine)
		showMachine()
		function v4.showState()
			showCones() -- inferred equivalent call
			showMachine()
		end

		local v18 = {}
		local v19 = {}
		local function bindChip(p) -- 3 equivalent calls inferred from this helper
			if v19[p] then
				v19[p]()
			end

			v19[p] = Button.bind(p, { onActivated = v18[p] })
		end
		local function paintChip(instance, flag: boolean, flag2: boolean)
			local fill = instance:FindFirstChild("Fill") or instance
			local backgroundColor = if flag then color else color2

			if fill.BackgroundColor3 == backgroundColor then
				return
			end

			if flag2 then
				local tween = TweenService:Create(
					fill,
					TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ BackgroundColor3 = backgroundColor }
				)
				tween.Completed:Once(function()
					bindChip(instance) -- inferred equivalent call
				end)
				tween:Play()

				if flag then
					shine(fill)
				end
			else
				fill.BackgroundColor3 = backgroundColor
				bindChip(instance) -- inferred equivalent call
			end
		end
		local function chip(button, fn6) -- 4 equivalent calls inferred from this helper
			if not (button and button:IsA("GuiButton")) then
				return nil
			end

			v18[button] = fn6
			bindChip(button) -- inferred equivalent call
			return button
		end

		local role = body:FindFirstChild("Role")
		local outfield = role and role:FindFirstChild("Outfield")
		local function fn6()
			if localPlayer:GetAttribute(attr.InGoal) == true then
				data.send("InGoal", false)
			end

			if Practice.defending() then
				data.send("Defend", false)
			end
		end

		outfield = chip(outfield, fn6) -- inferred equivalent call
		local inGoal = role and role:FindFirstChild("InGoal")
		local function fn7()
			if localPlayer:GetAttribute(attr.InGoal) ~= true then
				data.send("InGoal", true)
			end
		end

		inGoal = chip(inGoal, fn7) -- inferred equivalent call
		local defend = role and role:FindFirstChild("Defend")
		local function fn8()
			if not Practice.defending() then
				data.send("Defend", true)
			end
		end

		defend = chip(defend, fn8) -- inferred equivalent call
		local keeperKinds = body:FindFirstChild("KeeperKinds")
		local childrenByChildName = {}

		for _, childName in Practice.KEEPER_KINDS do
			local child = keeperKinds and keeperKinds:FindFirstChild(childName)
			local function fn9()
				local keeperKinds2 = Practice.keeperKinds()
				local count = 0

				for _ in keeperKinds2 do
					count += 1
				end

				if keeperKinds2[childName] and count <= 1 then
					data.notice("Keep at least one kind of shot on.")
					return
				end

				paintChip(childrenByChildName[childName], not keeperKinds2[childName], true)
				data.send("KeeperShot", childName, not keeperKinds2[childName])
			end

			child = chip(child, fn9) -- inferred equivalent call

			if child then
				childrenByChildName[childName] = child
			end
		end

		local function showKinds(flag: boolean)
			local keeperKinds2 = Practice.keeperKinds()

			for k, v20 in childrenByChildName do
				paintChip(v20, keeperKinds2[k] == true, flag)
			end
		end
		folder:GetAttributeChangedSignal(attr.KeeperShots):Connect(function()
			showKinds(true)
		end)
		showKinds(false)

		local score = body:FindFirstChild("Score")
		local savesValue = score and score:FindFirstChild("SavesValue", true)
		local goalsValue = score and score:FindFirstChild("GoalsValue", true)
		local clear = score and score:FindFirstChild("Clear")
		local function fn9()
			data.send("KeeperScore")
		end

		bind(clear, fn9) -- inferred equivalent call

		local function showScore()
			local attribute = folder:GetAttribute(attr.Saves)
			local attribute2 = folder:GetAttribute(attr.Goals)

			if savesValue then
				savesValue.Text = tostring(type(attribute) ~= "number" and 0 or attribute)
			end

			if goalsValue then
				goalsValue.Text = tostring(type(attribute2) ~= "number" and 0 or attribute2)
			end
		end
		folder:GetAttributeChangedSignal(attr.Saves):Connect(showScore)
		folder:GetAttributeChangedSignal(attr.Goals):Connect(showScore)
		showScore()
		local streak = body:FindFirstChild("Streak")
		local guiObjects = {}

		for i = 1, 20 do
			local guiObject = streak and streak:FindFirstChild("Dot" .. i, true)

			if guiObject and guiObject:IsA("GuiObject") then
				table.insert(guiObjects, guiObject)
			else
				break
			end
		end

		local v20 = {}
		local v21 = nil
		local function showStreak()
			for k, v22 in guiObjects do
				local v23 = v20[#v20 - #guiObjects + k]
				local backgroundColor

				if v23 == "save" or v23 == "catch" then
					backgroundColor = color
				elseif v23 == "goal" then
					backgroundColor = color3
				elseif v23 == "miss" then
					backgroundColor = color4
				else
					backgroundColor = color5
				end

				v22.BackgroundColor3 = backgroundColor
			end
		end
		local function onResult(flag: boolean) -- 1 equivalent call inferred from this helper
			local attribute = folder:GetAttribute(attr.Result)

			if attribute == "" or attribute == nil then
				table.clear(v20)
				v21 = 0
				showStreak()
			else
				local v22, v23 = string.match(tostring(attribute), "^(%d+)|(%a+)|")
				local v24 = tonumber(v22)

				if not (v24 and v23) then
					return
				end

				if not flag and v21 and v21 < v24 then
					table.insert(v20, v23)

					while #v20 > #guiObjects do
						table.remove(v20, 1)
					end

					showStreak()
				end

				v21 = v24
			end
		end
		folder:GetAttributeChangedSignal(attr.Result):Connect(function()
			onResult(false)
		end)
		onResult(true) -- inferred equivalent call
		showStreak()

		local v22 = DefendDrill.start({
			gui = gui,
			body = body,
			chip = chip,
			paint = paintChip,
			bind = bind,
			send = data.send,
			notice = data.notice
		})

		local spacer = body:FindFirstChild("Spacer")
		local uiListLayout = body:FindFirstChildOfClass("UIListLayout")
		local function showPage(flag: boolean)
			local visible = localPlayer:GetAttribute(attr.InGoal) == true
			local visible2 = not visible and Practice.defending()

			for _, childName in v do
				local guiObject = body:FindFirstChild(childName)

				if guiObject and guiObject:IsA("GuiObject") then
					guiObject.Visible = not (visible or visible2)
				end
			end

			for _, childName in v2 do
				local guiObject = body:FindFirstChild(childName)

				if guiObject and guiObject:IsA("GuiObject") then
					guiObject.Visible = visible
				end
			end

			for _, childName in rows do
				local guiObject = body:FindFirstChild(childName)

				if guiObject and guiObject:IsA("GuiObject") then
					guiObject.Visible = visible2
				end
			end

			if outfield then
				paintChip(outfield, not (visible or visible2), flag)
			end

			if inGoal then
				paintChip(inGoal, visible, flag)
			end

			if defend then
				paintChip(defend, visible2, flag)
			end

			if spacer then
				local v23 = not (uiListLayout and uiListLayout.Padding.Scale) and 0 or uiListLayout.Padding.Scale
				local total = 0
				local count = 0

				for _, guiObject in body:GetChildren() do
					if not (guiObject:IsA("GuiObject") and guiObject.Visible and guiObject ~= spacer) then
						continue
					end

					total += guiObject.Size.Y.Scale
					count += 1
				end

				local v24 = 1 - (total + v23 * count) - 0.002
				spacer.Size = UDim2.fromScale(1, (math.max(v24, 0)))
				spacer.Visible = v23 * 2 < v24
			end

			local selectedObject = GuiService.SelectedObject
			local guiObject = selectedObject
			local v23 = false

			while guiObject and guiObject ~= body do
				v23 = guiObject:IsA("GuiObject") and not guiObject.Visible and true or v23

				guiObject = guiObject.Parent
			end

			if selectedObject and v23 and selectedObject:IsDescendantOf(body) then
				local selectedObject2

				if visible then
					selectedObject2 = inGoal
				elseif visible2 then
					selectedObject2 = defend
				else
					selectedObject2 = outfield
				end

				GuiService.SelectedObject = selectedObject2
			end
		end
		localPlayer:GetAttributeChangedSignal(attr.InGoal):Connect(function()
			showPage(true)
		end)
		localPlayer:GetAttributeChangedSignal(Practice.DEFEND.On):Connect(function()
			showPage(true)
		end)
		showPage(false)

		local guiObject = find({ "Leave", "Button" }) -- inferred equivalent call
		local leaveConfirm = gui:FindFirstChild("LeaveConfirm")
		local v23

		if leaveConfirm then
			v23 = Window.new(leaveConfirm, { startOpen = false })
		else
			v23 = nil
		end

		local leave = leaveConfirm and leaveConfirm:FindFirstChild("Leave", true)
		local stay = leaveConfirm and leaveConfirm:FindFirstChild("Stay", true)
		local label2 = leave and leave:FindFirstChild("Label", true)
		local text = not label2 and "LEAVE" or label2.Text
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
		local v24 = false
		local count = 0
		local v25 = nil
		local function resetLeave() -- 2 equivalent calls inferred from this helper
			v24 = false
			count += 1

			if label2 then
				label2.Text = text
			end
		end
		local function goLeave()
			if v24 or v23 and not flag then
				return
			end

			v24 = true
			count += 1
			local v26 = count

			if label2 then
				label2.Text = "LEAVING..."
			end

			data.send("Leave")

			task.delay(12, function()
				if count == v26 then
					resetLeave() -- inferred equivalent call
				end
			end)
		end
		local function hideCard()
			if not flag then
				return
			end

			flag = false

			if v23 then
				v23:close()
			end

			practiceLeaveMenu:SetEnabled(false)

			if v25 then
				v25.Enabled = true
				v25 = nil
			end

			local selectedObject = GuiService.SelectedObject

			if leaveConfirm and selectedObject and selectedObject:IsDescendantOf(leaveConfirm) then
				local selectedObject2

				if v3:isOpen() and guiObject and guiObject:IsA("GuiObject") then
					selectedObject2 = guiObject
				end

				GuiService.SelectedObject = selectedObject2
			end
		end
		local function showCard()
			if flag or not v23 then
				return
			end

			flag = true
			resetLeave() -- inferred equivalent call
			v23:open()
			practiceLeaveMenu:SetEnabled(true)

			local playerScripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
			local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
			local move = mannequin and mannequin:FindFirstChild("Move")

			if move and move:IsA("InputAction") and move.Enabled then
				move.Enabled = false
				v25 = move
			end

			if data.preferredInput() == "Gamepad" and stay then
				GuiService.SelectedObject = stay
			end
		end
		local function fn10()
			if v23 then
				showCard()
			else
				goLeave()
			end
		end

		bind(guiObject, fn10) -- inferred equivalent call
		bind(stay, hideCard) -- inferred equivalent call
		bind(leave, goLeave) -- inferred equivalent call
		local closeButton = leaveConfirm and leaveConfirm:FindFirstChild("CloseButton", true)

		if closeButton and closeButton:IsA("GuiButton") then
			closeButton.Activated:Connect(hideCard)
		end

		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode ~= Enum.KeyCode.ButtonB then
				return
			end

			if flag then
				hideCard()
			elseif v4.isOpen() then
				v4.close()
			end
		end)
		bindableEvent.Event:Connect(hideCard)

		local keyBadge = tab and tab:FindFirstChild("KeyBadge")
		local key = keyBadge and keyBadge:FindFirstChild("Key")
		local glyph = keyBadge and keyBadge:FindFirstChild("Glyph")
		local v26 = find({ "KeeperTip", "Hint" }) -- inferred equivalent call
		function v4.refresh()
			local preferredInput = data.preferredInput()
			local visible = preferredInput == "Touch"

			if keyBadge then
				local result

				if preferredInput == "Gamepad" then
					local success
					success, result = pcall(function()
						return UserInputService:GetImageForKeyCode(ButtonSelect)
					end)

					if not success or type(result) ~= "string" or result == "" then
						result = nil
					end
				end

				if glyph then
					if result then
						glyph.Image = result
					end

					glyph.Visible = result ~= nil
				end

				if key then
					key.Text = preferredInput == "Gamepad" and "VIEW" or "P"
					key.Size = UDim2.fromScale(
						preferredInput == "Gamepad" and 0.86 or 1,
						preferredInput == "Gamepad" and 0.42 or 0.7
					)
					key.Visible = result == nil
				end

				keyBadge.Visible = not visible
			end

			if v11 then
				v11.Visible = not visible
			end

			if v12 then
				v12.Visible = visible
			end

			if v15 then
				v15.Text = visible and "Tap CALL to call for the ball"
					or preferredInput == "Gamepad" and "Press D-pad left to call for the ball"
					or "Press G to call for the ball"
			end

			if v26 then
				v26.Text = visible and "Tap RESET for a new shooter"
					or preferredInput == "Gamepad" and "Press D-pad right for a new shooter"
					or "Press R for a new shooter"
			end

			v22.refresh(preferredInput)
		end
		v4.refresh()

		return v4
	end
}