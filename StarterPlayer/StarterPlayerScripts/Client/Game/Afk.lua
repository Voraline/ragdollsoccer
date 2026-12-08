local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Afk = require((Game:WaitForChild("Afk")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Alert = require((ui:WaitForChild("Alert")))
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))

local LocalPlayer = Players.LocalPlayer

local v = { "Blue", "Red" }

local set = {
	[Enum.UserInputType.Accelerometer] = true,
	[Enum.UserInputType.Gyro] = true,
	[Enum.UserInputType.Focus] = true,
	[Enum.UserInputType.None] = true
}

local v2 = nil
local v3 = os.clock()
local lastTime = -1e999
local v4 = -1e999
local v5 = false
local v6 = Vector3.new(0, 0, 0)

local function tell() -- 6 equivalent calls inferred from this helper
	lastTime = os.clock()
	v4 = v3
	v2:FireServer("active")
end

local function onInput()
	local now = os.clock()
	v3 = now

	if v5 or now - lastTime >= Afk.ACTIVE_GAP then
		v5 = false
		tell() -- inferred equivalent call
	end
end

local function pushed(input)
	local userInputType = input.UserInputType

	if set[userInputType] then
		return false
	end

	if userInputType == Enum.UserInputType.MouseMovement then
		local v7 = input.Delta.Magnitude > 0 or input.Position ~= v6
		v6 = input.Position
		return v7
	else
		local keyCode = input.KeyCode

		if keyCode == Enum.KeyCode.Thumbstick1 or keyCode == Enum.KeyCode.Thumbstick2 then
			return Vector2.new(input.Position.X, input.Position.Y).Magnitude > 0.3
		end

		return keyCode ~= Enum.KeyCode.ButtonL2 and keyCode ~= Enum.KeyCode.ButtonR2 or input.Position.Z > 0.3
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

local function sibling(childName: string)
	local moduleScript = script.Parent and script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function moveAction() -- 1 equivalent call inferred from this helper
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
	local move = mannequin and mannequin:FindFirstChild("Move")
	return if move and move:IsA("InputAction") then move else nil
end

local function pickTeam()
	local lobby = workspace:FindFirstChild("Lobby")

	if not lobby then
		return nil
	end

	local teamCap = lobby:GetAttribute("TeamCap")
	local v7 = 1e999
	local attributeNames = {}

	for _, attributeName in v do
		local attribute = lobby:GetAttribute(attributeName)
		local v8 = type(attribute) ~= "number" and 0 or attribute

		if not (type(teamCap) ~= "number" or not (teamCap <= v8)) then
			continue
		end

		if v8 < v7 then
			v7 = v8
			attributeNames = { attributeName }
		elseif v8 == v7 then
			table.insert(attributeNames, attributeName)
		end
	end

	if #attributeNames > 0 then
		return attributeNames[math.random(1, #attributeNames)]
	end

	return nil
end

local function makeCard(guiObject)
	local v7 = Window.new(guiObject, { startOpen = false })
	local hopBack = guiObject:FindFirstChild("HopBack", true)
	local remoteEvent = Net:RemoteEvent("LobbyChooseTeam")
	local flag = false
	local flag2 = false
	local v8 = false
	local v9 = nil
	local count = 0

	local v10 = sibling("GamepadCursor")

	if v10 and type(v10.addMenu) == "function" then
		pcall(v10.addMenu, guiObject, { popup = true })
	end

	local function hide()
		if not flag then
			return
		end

		flag = false
		v7:close()

		if v9 then
			v9.Enabled = true
			v9 = nil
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

	local function show()
		count += 1
		flag2 = false

		if flag then
			return
		end

		flag = true
		v7:open()
		local move = moveAction() -- inferred equivalent call

		if move and move.Enabled then
			move.Enabled = false
			v9 = move
		end

		v8 = GameCamera.isLocked()

		if v8 then
			GameCamera.setLocked(false)
		end

		if usingGamepad() and hopBack then
			GuiService.SelectedObject = hopBack
			task.delay(0.1, function()
				local selectedObject = GuiService.SelectedObject

				if flag and hopBack and not (selectedObject and selectedObject:IsDescendantOf(guiObject)) then
					GuiService.SelectedObject = hopBack
				end
			end)
		end
	end

	if hopBack then
		Button.bind(hopBack, {
			onActivated = function()
				if not flag then
					return
				end

				hide()
				count += 1
				local v11 = count
				local v12 = pickTeam()

				if v12 then
					remoteEvent:FireServer(v12)
				end

				task.delay(v12 and 2.5 or 0, function()
					local character = LocalPlayer.Character

					if
						v11 ~= count
						or flag
						or not character
						or character:GetAttribute("Team") ~= nil
						or LocalPlayer:GetAttribute("InTutorial") == true
					then
						return
					end

					local v13 = sibling("Lobby")

					if v13 and type(v13.openPicker) == "function" then
						pcall(v13.openPicker)
					end
				end)
			end
		})
	end

	local closeButton = guiObject:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(hide)
	end

	UserInputService.InputBegan:Connect(function(input)
		if flag and input.KeyCode == Enum.KeyCode.ButtonB then
			hide()
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.25)
			local character = LocalPlayer.Character

			if not (flag and character) then
				continue
			end

			if character:GetAttribute("Team") == nil then
				flag2 = true
			elseif flag2 then
				hide()
			end
		end
	end)
	return show
end

return {
	OnStart = function()
		v2 = Net:RemoteEvent(Afk.REMOTE)
		local v7 = nil
		task.spawn(function()
			local guiObject = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild(Afk.FRAME, 30)

			if guiObject and guiObject:IsA("GuiObject") then
				v7 = makeCard(guiObject)
			else
				warn("[Afk] no GameUI." .. Afk.FRAME .. ": no card when you're taken out of a match for being away")
			end
		end)
		v2.OnClientEvent:Connect(function(p)
			if p == "warn" then
				v5 = true
				Alert.show(Afk.WARN_TEXT, Afk.WARN_SHOW)

				if v4 < v3 then
					v5 = false
					tell() -- inferred equivalent call
				end
			elseif p == "sent" then
				v5 = false

				if v7 then
					v7()
				end
			end
		end)

		UserInputService.InputBegan:Connect(function(input)
			if pushed(input) then
				local now = os.clock()
				v3 = now

				if v5 or now - lastTime >= Afk.ACTIVE_GAP then
					v5 = false
					tell() -- inferred equivalent call
				end
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if pushed(input) then
				local now = os.clock()
				v3 = now

				if v5 or now - lastTime >= Afk.ACTIVE_GAP then
					v5 = false
					tell() -- inferred equivalent call
				end
			end
		end)
		tell() -- inferred equivalent call
		task.spawn(function()
			while true do
				task.wait(1)

				if v4 < v3 and os.clock() - lastTime >= Afk.ACTIVE_GAP then
					tell() -- inferred equivalent call
				end
			end
		end)
	end
}