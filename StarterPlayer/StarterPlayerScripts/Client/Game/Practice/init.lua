local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Client = script:FindFirstAncestor("Client")
local parent = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require((Shared:WaitForChild("Net")))
local Practice = require((Game:WaitForChild("Practice")))
local PracticeGear = require((Game:WaitForChild("PracticeGear")))
local InputActions = require((Client:WaitForChild("InputActions")))
local ui = parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Panel = require((script:WaitForChild("Panel")))
local Menu = require((script:WaitForChild("Menu")))
local Drag = require((script:WaitForChild("Drag")))
local MachineView = require((script:WaitForChild("MachineView")))
local KeeperDrill = require((script:WaitForChild("KeeperDrill")))

local Practice2 = {
	PRIORITY = 110,
	ARM_UP = 0.7,
	NOTICE_TIME = 2.6,
	MIN_SHUT = 1.5,
	WAIT_PRACTICE = 8,
	ANSWER_WAIT = 20,
	TELEPORT_WAIT = 60,
	RESET_ICON = "rbxassetid://116762685245882",
	MENU = true,
	MENU_TEST = "PracticeMenu",
	INPUT_TEST = "PracticeInput"
}

local v = {
	{
		name = "PracticeReset",
		label = "Reset",
		key = "R",
		pad = "DPadRight",
		padText = "D-RIGHT",
		order = 20
	},
	{
		name = "PracticeCall",
		label = "Call machine",
		key = "G",
		pad = "DPadLeft",
		padText = "D-LEFT",
		order = 21
	}
}

local v2 = nil
local v3 = false
local v4 = nil

local function send(p: string, ...)
	if v2 then
		v2:FireServer(p, ...)
	end
end

local function gameUI() -- 1 equivalent call inferred from this helper
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if playerGui then
		return (playerGui:FindFirstChild("GameUI"))
	end

	return nil
end

local function look() -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera
	local v5

	if currentCamera then
		v5 = currentCamera.CFrame.LookVector
	else
		v5 = Vector3.new(Practice.ATTACK_SIDE, 0, 0)
	end

	local vector3 = Vector3.new(v5.X, 0, v5.Z)

	if vector3.Magnitude > 0.001 then
		return vector3.Unit
	end

	return (Vector3.new(Practice.ATTACK_SIDE, 0, 0))
end

local function preferredInput()
	if RunService:IsStudio() then
		local attribute = workspace:GetAttribute(Practice2.INPUT_TEST)

		if attribute == "Touch" or attribute == "Gamepad" or attribute == "KeyboardAndMouse" then
			return attribute
		end
	end

	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		local name = result.Name
		return if name == "MicroGamepad" then "Gamepad" else name
	else
		local lastInputType = UserInputService:GetLastInputType()

		if lastInputType.Name:sub(1, 7) == "Gamepad" then
			return "Gamepad"
		end

		if lastInputType == Enum.UserInputType.Touch then
			return "Touch"
		end

		return "KeyboardAndMouse"
	end
end

Practice2.preferredInput = preferredInput

local count = 0
function Practice2.notice(text: string, p: number?)
	local v5 = gameUI() -- inferred equivalent call
	local notice = v5 and v5:FindFirstChild("Practice") and v5.Practice:FindFirstChild("Notice")

	if not (notice and notice:IsA("GuiObject")) then
		warn("[Practice] " .. text)
		return
	end

	count += 1
	local v6 = count
	local label = notice:FindFirstChild("Label", true)

	if label and label:IsA("TextLabel") then
		label.Text = text
	end

	local scale = notice:FindFirstChild("Scale")
	notice.Visible = true

	if scale then
		scale.Scale = 0.85
		TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end

	task.delay(p or Practice2.NOTICE_TIME, function()
		if v6 ~= count then
			return
		end

		if scale then
			local tween = TweenService:Create(
				scale,
				TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Scale = 0 }
			)
			tween:Play()
			tween.Completed:Wait()
		end

		if v6 == count then
			notice.Visible = false
		end
	end)
end

local v5 = nil
local lastTime = 0

local function screenModule()
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")

	if not (screen and screen:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, screen)
	return if success then result else nil
end

local function backOut(p: string?) -- 3 equivalent calls inferred from this helper
	local v6 = v5
	v5 = nil
	task.spawn(function()
		local v7 = Practice2.MIN_SHUT - (os.clock() - lastTime)

		if v7 > 0 then
			task.wait(v7)
		end

		local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
		local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
		local result

		if screen and screen:IsA("ModuleScript") then
			local success
			success, result = pcall(require, screen)

			if not success then
				result = nil
			end
		end

		if v6 and result then
			pcall(TeleportService.SetTeleportGui, TeleportService, nil)
			result.open(v6)
		elseif v6 then
			v6:Destroy()
		end

		v3 = false

		if p then
			Practice2.notice(p, 4)
		end
	end)
end

function Practice2.enter()
	if v3 or Practice.isPractice() then
		return
	end

	v3 = true
	v4 = nil
	local remoteEvent = Net:RemoteEvent(Practice.ENTER)
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
	local result

	if screen and screen:IsA("ModuleScript") then
		local success
		success, result = pcall(require, screen)

		if not success then
			result = nil
		end
	end

	if result then
		local success, result2 = pcall(result.build, LocalPlayer.Character)

		if success and result2 then
			result2.Parent = LocalPlayer:WaitForChild("PlayerGui")
			v5 = result2
			lastTime = os.clock()
			result.close(result2)
			pcall(TeleportService.SetTeleportGui, TeleportService, result2)
		else
			warn("[Practice] no loading screen: " .. tostring(result2))
		end
	end

	remoteEvent:FireServer()

	task.spawn(function()
		local lastTime2 = os.clock()

		while v3 and v5 do
			local v6

			if v4 == nil then
				v6 = false
			else
				v6 = v4 ~= Enum.TeleportState.Failed
			end

			local v7 = os.clock() - lastTime2
			local v8

			if v6 then
				v8 = Practice2.TELEPORT_WAIT
			else
				v8 = Practice2.ANSWER_WAIT
			end

			if v8 < v7 then
				warn("[Practice] gave up on the teleport (" .. tostring(v4) .. ")")
				backOut(v6 and "The practice server is taking too long to start. Try again in a moment." or "The practice server didn't answer. Try again in a moment.") -- inferred equivalent call
				break
			end

			task.wait(0.5)
		end
	end)
end

local function addControlRows(instance)
	local controls = instance:FindFirstChild("Controls")

	if not (controls and controls:IsA("GuiObject")) then
		return
	end

	local keyboard = controls:FindFirstChild("Keyboard")
	local gamepad = controls:FindFirstChild("Gamepad")

	local gameUI2 = StarterGui:FindFirstChild("GameUI")
	local controls2 = gameUI2 and gameUI2:FindFirstChild("Controls")
	local keyboard2 = controls2 and controls2:FindFirstChild("Keyboard")
	local poke = keyboard2 and keyboard2:FindFirstChild("Poke") or keyboard and keyboard:FindFirstChild("Poke")

	if not (keyboard and gamepad and poke and poke:IsA("Frame")) then
		warn("[Practice] the controls list has no Poke row to copy: no Reset and Call machine rows")
		return
	end

	local uiListLayout = keyboard:FindFirstChildOfClass("UIListLayout")
	local v6 = not uiListLayout and 0.0217 or uiListLayout.Padding.Scale
	local scale = poke.Size.Y.Scale
	local maxValue = 0

	for _, v7 in { keyboard, gamepad } do
		local count2 = 0

		for _, guiObject in v7:GetChildren() do
			if guiObject:IsA("GuiObject") and guiObject:GetAttribute("ShowWhen") ~= "Keeper" then
				count2 += 1
			end
		end

		maxValue = math.max(maxValue, count2 + #v)
	end

	local v7 = math.max(maxValue * scale + (maxValue - 1) * v6, 1)

	if v7 > 1 then
		local uiAspectRatioConstraint = controls:FindFirstChildOfClass("UIAspectRatioConstraint")

		if uiAspectRatioConstraint then
			uiAspectRatioConstraint.AspectRatio /= v7
		end

		controls.Size = UDim2.new(
			controls.Size.X.Scale,
			controls.Size.X.Offset,
			controls.Size.Y.Scale * v7,
			controls.Size.Y.Offset
		)

		for _, v8 in { keyboard, gamepad } do
			for _, child in v8:GetChildren() do
				if child:IsA("GuiObject") then
					child.Size = UDim2.fromScale(child.Size.X.Scale, child.Size.Y.Scale / v7)
				elseif child:IsA("UIListLayout") then
					child.Padding = UDim.new(child.Padding.Scale / v7, 0)
				end
			end
		end
	end

	for _, v8 in v do
		for _, parent2 in { keyboard, gamepad } do
			local v9 = parent2 == gamepad
			local clone = poke:Clone()
			clone.Name = v8.name
			clone.LayoutOrder = v8.order
			clone.Visible = true
			local cooldown = clone:FindFirstChild("Cooldown")

			if cooldown then
				cooldown:Destroy()
			end

			for k in clone:GetAttributes() do
				clone:SetAttribute(k, nil)
			end

			local v10 = #v8.label * 0.043
			local v11 = v10 + 0.172 + 0.02
			clone.Size = UDim2.fromScale(v11, scale / v7)
			local keys = clone:FindFirstChild("Keys")
			local key = keys and keys:FindFirstChild("Key")
			local label = clone:FindFirstChild("Label")

			if keys then
				keys.Position = UDim2.fromScale(0.021 / v11, keys.Position.Y.Scale)
				keys.Size = UDim2.fromScale(0.117 / v11, keys.Size.Y.Scale)
			end

			if label then
				label.Text = v8.label
				label.Position = UDim2.fromScale(0.172 / v11, label.Position.Y.Scale)
				label.Size = UDim2.fromScale(v10 / v11, label.Size.Y.Scale)
			end

			if key then
				local v12 = if v9 then v8.pad else v8.key
				key:SetAttribute("KeyCode", v12)
				local text = key:FindFirstChild("Text")
				local glyph = key:FindFirstChild("Glyph")

				if text then
					local text2 = if v9 then v8.padText else v8.key
					text.Text = text2
					text.Visible = true
				end

				if glyph then
					glyph.Visible = false
				end

				if v9 and glyph then
					local v13 = v12
					local success, result = pcall(function()
						return UserInputService:GetImageForKeyCode(Enum.KeyCode[v13])
					end)

					if success and type(result) == "string" and result ~= "" then
						glyph.Image = result
						glyph.Visible = true

						if text then
							text.Visible = false
						end
					end
				end
			end

			clone.Parent = parent2
		end
	end
end

local v6 = nil
local count2 = 0
local function raiseArm()
	if not v6 then
		local mannequin = LocalPlayer:FindFirstChild("PlayerScripts")
			and LocalPlayer.PlayerScripts:FindFirstChild("Mannequin")
		local callRight = mannequin and mannequin:FindFirstChild("CallRight")

		if not (callRight and callRight:IsA("InputAction")) then
			return
		end

		local success, result = pcall(function()
			local practiceCall = Instance.new("InputBinding")
			practiceCall.Name = "PracticeCall"
			practiceCall.Type = Enum.InputBindingType.Scriptable
			practiceCall.Parent = callRight
			return practiceCall
		end)

		if not success then
			return
		end

		v6 = result
	end

	count2 += 1
	local v7 = count2
	pcall(function()
		v6:Fire(true)
	end)
	task.delay(Practice2.ARM_UP, function()
		if v7 == count2 then
			pcall(function()
				v6:Fire(false)
			end)
		end
	end)
end

local function resetButton(gameUI2)
	local buttons = gameUI2:FindFirstChild("Mobile") and gameUI2.Mobile:FindFirstChild("Buttons")
	local gameUI3 = StarterGui:FindFirstChild("GameUI")
	local mobile = gameUI3 and gameUI3:FindFirstChild("Mobile")
	local buttons2 = mobile and mobile:FindFirstChild("Buttons")
	local lock = buttons2 and buttons2:FindFirstChild("Lock")
	local call = buttons2 and buttons2:FindFirstChild("Call")

	if not (buttons and lock and lock:IsA("GuiButton") and call and call:IsA("GuiButton")) then
		warn("[Practice] no touch controls' LOCK and CALL to put RESET beside")
		return nil
	end

	local practiceReset = call:Clone()
	practiceReset.Name = "PracticeReset"

	for _, instance in { practiceReset, unpack(practiceReset:GetDescendants()) } do
		for _, tag in CollectionService:GetTags(instance) do
			CollectionService:RemoveTag(instance, tag)
		end
	end

	for k in practiceReset:GetAttributes() do
		practiceReset:SetAttribute(k, nil)
	end

	local position = lock.Position
	practiceReset.Position = UDim2.new(
		position.X.Scale - (call.Position.X.Scale - position.X.Scale),
		position.X.Offset,
		position.Y.Scale,
		position.Y.Offset
	)
	local content = practiceReset:FindFirstChild("Fill") and practiceReset.Fill:FindFirstChild("Content")
	local icon = content and content:FindFirstChild("Icon")

	if icon and icon:IsA("ImageLabel") then
		icon.Image = Practice2.RESET_ICON
	end

	local label = content and content:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = "RESET"
	end

	practiceReset.Parent = buttons
	return practiceReset
end

local function useMenu(practice) -- 1 equivalent call inferred from this helper
	local v7 = Practice2.MENU

	if RunService:IsStudio() then
		local attribute = workspace:GetAttribute(Practice2.MENU_TEST)

		if type(attribute) == "boolean" then
			v7 = attribute
		end
	end

	return v7 and practice:FindFirstChild("Menu") ~= nil
end

local function wrapMayTake()
	local keeperHands = Game:FindFirstChild("KeeperHands")

	if not (keeperHands and keeperHands:IsA("ModuleScript")) then
		return
	end

	local success, result = pcall(require, keeperHands)

	if not success or type(result) ~= "table" or type(result.mayTake) ~= "function" or result.practiceWrapped then
		return
	end

	local mayTake = result.mayTake
	result.practiceWrapped = true
	function result.mayTake(character, p: number, p2, flag: boolean, ...)
		if not flag and Practice.isPractice() then
			local playerFromCharacter = Players:GetPlayerFromCharacter(character)

			if playerFromCharacter and Practice.keeperGoal(playerFromCharacter) ~= 0 then
				return true
			end
		end

		return mayTake(character, p, p2, flag, ...)
	end
end

local flag = false
local function start()
	if flag then
		return
	end

	flag = true
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI2 = playerGui:WaitForChild("GameUI", 30)
	local practice = gameUI2 and gameUI2:WaitForChild("Practice", 10)
	local child = workspace:WaitForChild(Practice.FOLDER, 30)

	if not (gameUI2 and practice and child) then
		warn("[Practice] no GameUI.Practice or Workspace.Practice: the practice mode has no controls")
		return
	end

	local success, result = pcall(function()
		return Net:RemoteEvent(Practice.REMOTE)
	end)

	if not success then
		warn("[Practice] no practice remote: " .. tostring(result))
		return
	end

	v2 = result

	wrapMayTake()
	local v7 = useMenu(practice) -- inferred equivalent call
	local lessons = nil

	if v7 then
		local success2, result2 = pcall(function()
			local Lessons = require((script:WaitForChild("Lessons", 10)))
			Lessons.start({ gui = practice, send = send, notice = Practice2.notice })
			return Lessons
		end)

		if success2 then
			lessons = result2
		else
			warn("[Practice] the lessons didn't start: " .. tostring(result2))
		end
	end

	local v8 = {
		gui = practice,
		folder = child,
		send = send,
		look = look,
		preferredInput = preferredInput,
		notice = Practice2.notice,
		drag = Drag,
		lessons = lessons
	}
	local v9

	if v7 then
		v9 = Menu.start(v8)
	else
		v9 = Panel.start(v8)
	end

	Drag.start({
		gui = practice,
		folder = child,
		send = send,
		notice = Practice2.notice,
		preferredInput = preferredInput
	})
	MachineView.start(child)
	PracticeGear.startClient()
	KeeperDrill.start({ gui = practice, folder = child, notice = Practice2.notice })
	pcall(addControlRows, gameUI2)

	local buttons = gameUI2:FindFirstChild("Mobile") and gameUI2.Mobile:FindFirstChild("Buttons")
	local call = buttons and buttons:FindFirstChild("Call")
	local uiButton = resetButton(gameUI2)

	if uiButton then
		Button.bind(uiButton)
	end

	local function call2()
		send("Call")
		raiseArm()
	end
	local bindings = { Enum.KeyCode.R, Enum.KeyCode.DPadRight }
	local bindings2 = { Enum.KeyCode.G, Enum.KeyCode.ButtonY, Enum.KeyCode.DPadLeft }

	if uiButton then
		table.insert(bindings, { UIButton = uiButton })
	end

	if call then
		table.insert(bindings2, { UIButton = call })
	end

	local practice2 = InputActions.new("Practice", { Priority = Practice2.PRIORITY, Sink = true })
	practice2:Bind("Reset", {
		Bindings = bindings,
		Pressed = function()
			send("Reset", look()) -- inferred equivalent call
		end
	})

	practice2:Bind("Call", { Bindings = bindings2, Pressed = call2 })
	practice2:Bind("Panel", {
		Bindings = { Enum.KeyCode.P, Enum.KeyCode.ButtonSelect },
		Pressed = function()
			v9.toggle(preferredInput() == "Gamepad")
		end
	})

	pcall(function()
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(v9.refresh)
	end)
	UserInputService.LastInputTypeChanged:Connect(v9.refresh)

	if RunService:IsStudio() then
		workspace:GetAttributeChangedSignal(Practice2.INPUT_TEST):Connect(v9.refresh)
	end

	v9.refresh()

	task.spawn(function()
		local lastTime2 = os.clock()

		while playerGui:FindFirstChild("PracticeLoading") and os.clock() - lastTime2 < 30 do
			task.wait(0.2)
		end

		task.wait(0.3)
		v9.open(false)
	end)

	v9.closed:Connect(function()
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(practice) then
			GuiService.SelectedObject = nil
		end
	end)
end

function Practice2.OnStart()
	task.spawn(function()
		local success, result = pcall(function()
			return Net:RemoteEvent(Practice.RESULT)
		end)

		if success and result then
			result.OnClientEvent:Connect(function(p: string, value: string)
				if p == "error" and v5 then
					local v7 = v5
					v5 = nil
					task.spawn(function()
						local v8 = Practice2.MIN_SHUT - (os.clock() - lastTime)

						if v8 > 0 then
							task.wait(v8)
						end

						local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
						local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
						local result2

						if screen and screen:IsA("ModuleScript") then
							local success2
							success2, result2 = pcall(require, screen)

							if not success2 then
								result2 = nil
							end
						end

						if v7 and result2 then
							pcall(TeleportService.SetTeleportGui, TeleportService, nil)
							result2.open(v7)
						elseif v7 then
							v7:Destroy()
						end

						v3 = false

						if value then
							Practice2.notice(value, 4)
						end
					end)
				elseif type(value) == "string" then
					if p == "error" then
						v3 = false
					end

					Practice2.notice(value)
				end
			end)
		end
	end)
	TeleportService.TeleportInitFailed:Connect(function(p, p2, p3: string)
		if p == LocalPlayer and v5 then
			warn("[Practice] teleport failed: " .. tostring(p2) .. " " .. tostring(p3))
			backOut("The teleport didn't go through. Try again in a moment.") -- inferred equivalent call
		end
	end)
	LocalPlayer.OnTeleport:Connect(function(p)
		if not v3 then
			return
		end

		v4 = p

		if p == Enum.TeleportState.Failed and v5 then
			backOut("The teleport didn't go through. Try again in a moment.") -- inferred equivalent call
		end
	end)

	if Practice.isPractice() then
		task.spawn(start)
		return
	end

	local connection = nil
	connection = workspace:GetAttributeChangedSignal(Practice.SERVER):Connect(function()
		if Practice.isPractice() and connection then
			connection:Disconnect()
			task.spawn(start)
		end
	end)
	task.delay(Practice2.WAIT_PRACTICE, function()
		if connection and not flag then
			connection:Disconnect()
		end
	end)
end

return Practice2