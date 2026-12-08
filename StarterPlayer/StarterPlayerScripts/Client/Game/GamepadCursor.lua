local GamepadService = game:GetService("GamepadService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))

local LocalPlayer = Players.LocalPlayer

local GamepadCursor = {}

local v = {
	{ path = "TeamSelect" },
	{ path = "Settings" },
	{ path = "Locker" },
	{ path = "Shop" },
	{ path = "PlayMenu" },
	{ path = "Clubs" },
	{ path = "MatchSummary" },
	{ path = "ReturnLobby" },
	{ path = "FreeCoins" },
	{ path = "GiftReceived" },
	{ path = "Practice.Panel" },
	{ path = "Practice.LeaveConfirm" },
	{ path = "ClubInvite", popup = true },
	{ path = "ClubJoin", quiet = true }
}

local v2 = { "EmoteWheel" }

local v3 = { "PackOpening" }

local v4 = { "SettingsCapture" }

local DPadUp = Enum.KeyCode.DPadUp

local ButtonB = Enum.KeyCode.ButtonB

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
	elseif UserInputService:GetLastInputType().Name:sub(1, 7) == "Gamepad" then
		return "Gamepad"
	else
		return "KeyboardAndMouse"
	end
end

local function shown(guiObject, playerGui): boolean
	if not (guiObject and guiObject:IsA("GuiObject") and guiObject.Visible) then
		return false
	end

	local parent = guiObject.Parent

	while parent and parent ~= playerGui do
		if parent:IsA("GuiObject") then
			if not parent.Visible then
				return false
			end
		elseif parent:IsA("LayerCollector") and not parent.Enabled then
			return false
		end

		parent = parent.Parent
	end

	return parent == playerGui
end

local function find(instance, path: string)
	for childName in string.gmatch(path, "[^%.]+") do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local v5 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v5 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v5 = result
	end

	local benched

	if v5 then
		benched = v5.benched
	end

	return benched ~= nil and benched() == true
end

local function inMatch(): boolean -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and not offPitch(character)
end

local function topbarButton(selectedObject): boolean -- 2 equivalent calls inferred from this helper
	return selectedObject ~= nil and selectedObject:GetAttribute("CorrespondingIconUID") ~= nil
end

local function sibling(childName: string)
	local moduleScript = script.Parent and script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local v6 = false
local function v7() end
local function fn() end

local function padInUse() -- 2 equivalent calls inferred from this helper
	return v6 or preferredInput() == "Gamepad"
end

function GamepadCursor.isOn()
	if v6 then
		return LocalPlayer:GetAttribute("GamepadCursorFake") == true
	end

	return GamepadService.GamepadCursorEnabled
end

local function enableCursor(p) -- 1 equivalent call inferred from this helper
	if v6 then
		LocalPlayer:SetAttribute("GamepadCursorFake", true)
	else
		pcall(function()
			GamepadService:EnableGamepadCursor(p)
		end)
	end
end

local function disableCursor()
	if v6 then
		LocalPlayer:SetAttribute("GamepadCursorFake", false)
	else
		pcall(function()
			GamepadService:DisableGamepadCursor()
		end)
	end
end

function GamepadCursor.fake(flag: boolean)
	if flag == v6 then
		return
	end

	if not flag then
		if v6 then
			LocalPlayer:SetAttribute("GamepadCursorFake", false)
		else
			pcall(function()
				GamepadService:DisableGamepadCursor()
			end)
		end

		LocalPlayer:SetAttribute("GamepadCursorFake", nil)
	end

	v6 = flag

	if flag then
		LocalPlayer:SetAttribute("GamepadCursorFake", false)
	end

	v7()
end

function GamepadCursor.back()
	fn()
end

local v8 = {}

function GamepadCursor.addMenu(p, p2)
	v8[p] = {
		path = p.Name,
		popup = p2 and p2.popup,
		quiet = p2 and p2.quiet
	}
	return function()
		v8[p] = nil
	end
end

function GamepadCursor.OnStart()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")

	GuiService.AutoSelectGuiEnabled = false

	local object = setmetatable({}, { __mode = "k" })
	local object2 = setmetatable({}, { __mode = "k" })
	local function watch(guiObject) -- 1 equivalent call inferred from this helper
		if object2[guiObject] then
			return
		end

		object2[guiObject] = true

		if not guiObject.Visible then
			object[guiObject] = true
		end

		guiObject:GetPropertyChangedSignal("Visible"):Connect(function()
			if not guiObject.Visible then
				object[guiObject] = true
			end
		end)
	end

	local gamepadCursor = InputActions.new("GamepadCursor", {
		Priority = 160,
		Sink = true,
		Enabled = false
	})
	gamepadCursor.Instance:SetAttribute("WorksInLobby", true)
	gamepadCursor:Bind("Buttons", {
		Bindings = {
			Enum.KeyCode.ButtonA,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.ButtonX,
			Enum.KeyCode.ButtonY,
			Enum.KeyCode.ButtonL1,
			Enum.KeyCode.ButtonR1,
			Enum.KeyCode.ButtonL2,
			Enum.KeyCode.ButtonR2,
			Enum.KeyCode.ButtonL3,
			Enum.KeyCode.ButtonR3,
			Enum.KeyCode.MouseLeftButton
		}
	})

	gamepadCursor:Bind("Stick", {
		Type = Enum.InputActionType.Direction2D,
		Bindings = { Enum.KeyCode.Thumbstick1 }
	})

	local v9 = false
	local lastTime = -1e999
	local v10 = false
	local v11 = false
	local v12 = {}
	local lastTime2 = 0
	local lastTime3 = -1e999
	local lastTime4 = -1e999
	local v13 = nil
	local lastTime5 = -1e999
	local lastTime6 = -1e999
	local v14 = false

	local function setCursor(flag: boolean, p) -- 1 equivalent call inferred from this helper
		v9 = flag

		if flag then
			lastTime = os.clock()
			enableCursor(p) -- inferred equivalent call
		elseif v6 then
			LocalPlayer:SetAttribute("GamepadCursorFake", false)
		else
			pcall(function()
				GamepadService:DisableGamepadCursor()
			end)
		end
	end

	local function openMenus(gameUI)
		local v15 = {}
		local v16 = false
		local function consider(guiObject, p)
			if not (guiObject and guiObject:IsA("GuiObject")) then
				return
			end

			watch(guiObject) -- inferred equivalent call

			if object[guiObject] and shown(guiObject, playerGui) then
				local v17 = not p.quiet

				if v17 then
					v17 = not (p.popup and inMatch()) -- inferred equivalent call
				end

				v15[guiObject] = v17
				v16 = v16 or v17
			end
		end

		if gameUI then
			for _, v17 in v do
				consider(find(gameUI, v17.path), v17)
			end
		end

		for k, v17 in v8 do
			if k.Parent then
				consider(k, v17)
			else
				v8[k] = nil
			end
		end

		return v15, v16
	end

	local function blocked(gameUI): boolean
		if not padInUse() or GuiService.MenuIsOpen then -- inferred equivalent call
			return true
		end

		local success, result = pcall(function()
			return GuiService.SelectedCoreObject
		end)

		if success and result ~= nil then
			return true
		end

		if gameUI then
			for _, childName in v2 do
				if shown(gameUI:FindFirstChild(childName), playerGui) then
					return true
				end
			end
		end

		for _, childName in v3 do
			if playerGui:FindFirstChild(childName) then
				return true
			end
		end

		for _, childName in v4 do
			local inputContext = playerScripts:FindFirstChild(childName)

			if inputContext and inputContext:IsA("InputContext") and inputContext.Enabled then
				return true
			end
		end

		return false
	end

	local function startOn(items)
		local selectedObject = GuiService.SelectedObject

		if selectedObject then
			for ancestor in items do
				if selectedObject:IsDescendantOf(ancestor) then
					return selectedObject
				end
			end
		end

		if v13 and items[v13] ~= nil then
			return v13
		end

		return (next(items))
	end

	local function reconcile()
		lastTime2 = os.clock()
		local gameUI = playerGui:FindFirstChild("GameUI")

		local function fn2()
			GamepadService:DisableGamepadCursor()
		end

		if padInUse() then -- inferred equivalent call
			local v15, v16 = openMenus(gameUI)
			local v17 = nil
			local flag = false
			local flag2 = false

			for k, v18 in v15 do
				if v12[k] ~= nil then
					continue
				end

				flag = true

				if v18 then
					v17 = k
				end
			end

			for k in v12 do
				if v15[k] ~= nil then
					continue
				end

				flag = true
				flag2 = true
			end

			local teamSelect = gameUI and gameUI:FindFirstChild("TeamSelect")

			if teamSelect and v15[teamSelect] ~= nil then
				if v12[teamSelect] == nil then
					v14 = os.clock() - lastTime6 < 0.5
				end
			else
				v14 = false
			end

			local playMenu = gameUI and gameUI:FindFirstChild("PlayMenu")

			if playMenu and v15[playMenu] ~= nil then
				lastTime6 = os.clock()
			end

			v12 = v15

			if v17 then
				v13 = v17
			end

			if flag then
				v11 = false
			end

			if flag2 then
				v10 = false
			elseif inMatch() or LocalPlayer:GetAttribute("InTutorial") == true then -- inferred equivalent call
				v10 = false
			end

			local v18 = not blocked(gameUI) and (v16 and not v11 or v10)
			local on = GamepadCursor.isOn()

			if v18 and (v17 ~= nil or not on and os.clock() - lastTime >= 0.5) then
				setCursor(true, startOn(v15)) -- inferred equivalent call
			elseif not v18 and (on or v9) then
				v9 = false

				if v6 then
					LocalPlayer:SetAttribute("GamepadCursorFake", false)
				else
					pcall(fn2)
				end
			end

			local on2 = GamepadCursor.isOn()

			if on2 then
				lastTime4 = os.clock()
			end

			local v19 = v18 and on2

			if gamepadCursor.Instance.Enabled ~= v19 then
				gamepadCursor:SetEnabled(v19)
			end
		else
			openMenus(gameUI)
			table.clear(v12)
			v10 = false
			v11 = false

			if v9 or GamepadCursor.isOn() then
				v9 = false

				if v6 then
					LocalPlayer:SetAttribute("GamepadCursorFake", false)
				else
					pcall(fn2)
				end
			end

			if gamepadCursor.Instance.Enabled then
				gamepadCursor:SetEnabled(false)
			end
		end
	end
	v7 = reconcile

	local gamepadCursorKey = InputActions.new("GamepadCursorKey", { Priority = 105 })
	gamepadCursorKey.Instance:SetAttribute("WorksInLobby", true)
	gamepadCursorKey:Bind("Toggle", {
		Bindings = { Enum.KeyCode.ButtonSelect },
		Pressed = function()
			if LocalPlayer:GetAttribute("InTutorial") == true then
				return
			end

			if GamepadCursor.isOn() or v9 then
				v10 = false
				v11 = next(v12) ~= nil
			else
				v10 = true
				v11 = false
			end

			reconcile()
		end
	})

	local function cursorChanged()
		local on = GamepadCursor.isOn()

		if on == v9 then
			return
		end

		v9 = on

		if on then
			lastTime4 = os.clock()
		else
			task.defer(function()
				if os.clock() - lastTime3 < 0.6 then
					v11 = true
					v10 = false
				elseif topbarButton(GuiService.SelectedObject) then -- inferred equivalent call
					GuiService.SelectedObject = nil
					lastTime = -1e999
				elseif os.clock() - lastTime5 < 0.4 then
					lastTime = -1e999
				else
					v11 = true
					v10 = false
				end

				reconcile()
			end)
		end
	end
	GamepadService:GetPropertyChangedSignal("GamepadCursorEnabled"):Connect(function()
		if not v6 then
			cursorChanged()
		end
	end)
	LocalPlayer:GetAttributeChangedSignal("GamepadCursorFake"):Connect(function()
		if v6 then
			cursorChanged()
		end
	end)

	GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
		local selectedObject = GuiService.SelectedObject

		if
			topbarButton(selectedObject) -- inferred equivalent call
			and os.clock() - lastTime4 < 0.6
			and os.clock() - lastTime3 >= 0.6
			and not GamepadCursor.isOn()
		then
			task.defer(function()
				if GuiService.SelectedObject == selectedObject then
					GuiService.SelectedObject = nil
				end
			end)
		end
	end)

	fn = function()
		lastTime5 = os.clock()
		local gameUI = playerGui:FindFirstChild("GameUI")

		if not gameUI then
			return
		end

		local v15 = openMenus(gameUI)

		local function onTop(guiObject): boolean -- 2 equivalent calls inferred from this helper
			if guiObject and guiObject:IsA("GuiObject") and v15[guiObject] ~= nil then
				return v13 == guiObject or v13 == nil or v15[v13] == nil
			end

			return false
		end

		local shop = gameUI:FindFirstChild("Shop")

		if onTop(shop) then -- inferred equivalent call
			local odds = shop:FindFirstChild("Odds")

			if odds and odds:IsA("GuiObject") and odds.Visible then
				odds.Visible = false
			else
				local v16 = sibling("Shop")

				if v16 and type(v16.close) == "function" then
					v16.close()
				end
			end
		end

		local teamSelect = gameUI:FindFirstChild("TeamSelect")

		if v14 and onTop(teamSelect) then -- inferred equivalent call
			task.delay(0.2, function()
				local _, v16 = openMenus(gameUI)

				if not (shown(teamSelect, playerGui) or v16) and not inMatch() then -- inferred equivalent call
					local v17 = sibling("PlayMenu")

					if v17 and type(v17.open) == "function" then
						v17.open()
					end
				end
			end)
		end
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == DPadUp then
			lastTime3 = os.clock()
		elseif input.KeyCode == ButtonB then
			fn()
		end
	end)

	RunService.Heartbeat:Connect(function()
		if os.clock() - lastTime2 >= 0.05 then
			reconcile()
		end
	end)
end

return GamepadCursor