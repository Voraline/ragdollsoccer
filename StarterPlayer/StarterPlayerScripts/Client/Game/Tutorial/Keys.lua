local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Remap = require((script.Parent.Parent:WaitForChild("Settings"):WaitForChild("Remap")))

local controls = {
	Move = {
		Keyboard = {
			keys = { "W", "A", "S", "D" }
		},
		Gamepad = {
			keys = { "Thumbstick1" }
		},
		stick = true
	},
	Kick = {
		Keyboard = { context = "Kick", action = "KickTool", default = "MouseLeftButton" },
		Gamepad = { context = "Kick", action = "KickTrigger", default = "ButtonR2" },
		touch = "Shoot"
	},
	KickAlt = {
		Gamepad = { context = "Kick", action = "KickShoot", default = "ButtonB" }
	},
	KickA = {
		Gamepad = { context = "Kick", action = "KickPass", default = "ButtonA" }
	},
	KickTool = {
		Keyboard = { context = "Kick", action = "ToolShoot", default = "One" }
	},
	Poke = {
		Keyboard = { context = "Poke", action = "Poke", default = "Q" },
		Gamepad = { context = "Poke", action = "Poke", default = "ButtonB" },
		touch = "Poke"
	},
	Sprint = {
		Keyboard = { remap = "Sprint" },
		Gamepad = {
			keys = { "Thumbstick1" }
		}
	}
}

local Keys = {}
Keys.CONTROLS = controls

function Keys.device(): string
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		local name = result.Name

		if name == "Gamepad" or name == "MicroGamepad" then
			return "Gamepad"
		end

		return if name == "Touch" then "Touch" else "Keyboard"
	else
		local lastInputType = UserInputService:GetLastInputType()

		if lastInputType.Name:sub(1, 7) == "Gamepad" then
			return "Gamepad"
		end

		if lastInputType == Enum.UserInputType.Touch then
			return "Touch"
		end

		return "Keyboard"
	end
end

function Keys.onDeviceChanged(callback)
	local v = Keys.device()
	local function check()
		local device = Keys.device()

		if device ~= v then
			v = device
			callback(device)
		end
	end
	local connections = { UserInputService.LastInputTypeChanged:Connect(check) }
	pcall(function()
		table.insert(connections, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(check))
	end)
	table.insert(connections, UserInputService.GamepadConnected:Connect(check))
	table.insert(connections, UserInputService.GamepadDisconnected:Connect(check))
	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

local function boundKey(context: string, action: string, flag: boolean, default: string)
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local child = playerScripts
		and playerScripts:FindFirstChild(context)
		and playerScripts[context]:FindFirstChild(action)

	if not child then
		return default
	end

	for _, inputBinding in child:GetChildren() do
		if not (inputBinding:IsA("InputBinding") and inputBinding.KeyCode ~= Enum.KeyCode.Unknown) then
			continue
		end

		local name = inputBinding.KeyCode.Name

		if Remap.isGamepadKey(name) == flag and not name:match("^Keypad") then
			return name
		end
	end

	return default
end

function Keys.keys(p: string, p2: string)
	local v = controls[p]
	local v2 = v and v[p2]

	if not v2 then
		return nil
	end

	if v2.keys then
		return v2.keys
	end

	if v2.remap then
		return { Remap.key(p2, v2.remap) }
	end

	return { boundKey(v2.context, v2.action, p2 == "Gamepad", v2.default) }
end

local v = {
	MouseLeftButton = Enum.UserInputType.MouseButton1,
	MouseRightButton = Enum.UserInputType.MouseButton2,
	MouseMiddleButton = Enum.UserInputType.MouseButton3
}

function Keys.inputs(p: string, p2: string)
	local v2 = controls[p]
	local v3 = v2 and v2[p2]
	local v4 = {}

	if not v3 then
		return v4
	end

	local function add(p3: string)
		local result = v[p3]

		if not result then
			local success
			success, result = pcall(function()
				return Enum.KeyCode[p3]
			end)

			if not success then
				result = nil
			end
		end

		if result and not table.find(v4, result) then
			table.insert(v4, result)
		end
	end

	if v3.keys then
		for _, key in v3.keys do
			add(key)
		end

		return v4
	else
		if v3.remap then
			add(Remap.key(p2, v3.remap))
			return v4
		end

		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local child = playerScripts
			and playerScripts:FindFirstChild(v3.context)
			and playerScripts[v3.context]:FindFirstChild(v3.action)

		if child then
			for _, inputBinding in child:GetChildren() do
				if not (inputBinding:IsA("InputBinding") and inputBinding.KeyCode ~= Enum.KeyCode.Unknown) then
					continue
				end

				local name = inputBinding.KeyCode.Name

				if Remap.isGamepadKey(name) == (p2 == "Gamepad") then
					add(name)
				end
			end
		end

		if #v4 == 0 then
			add(v3.default)
		end

		return v4
	end
end

function Keys.label(p: string)
	return Remap.label(p)
end

function Keys.glyph(p: string)
	return Remap.glyph(p)
end

local v2 = {}

function Keys.setTouchButton(p: string, p2)
	v2[p] = p2
end

function Keys.touchButton(p: string)
	local v3 = v2[p]

	if v3 and v3.Parent then
		return v3
	end

	local v4 = controls[p]
	local touch = v4 and v4.touch
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local mobile = gameUI and gameUI:FindFirstChild("Mobile")

	if v4 and v4.stick then
		local stick = mobile and mobile:FindFirstChild("Stick")

		if stick and stick:IsA("GuiObject") and stick.Visible then
			return stick
		end

		return nil
	else
		local buttons = mobile and mobile:FindFirstChild("Buttons")
		local guiObject = touch and buttons and buttons:FindFirstChild(touch)

		if guiObject and guiObject:IsA("GuiObject") then
			return guiObject
		end

		return nil
	end
end

function Keys.touchLook(p: string, p2)
	local v3 = controls[p]

	if v3 and type(v3.look) == "function" then
		local success, result = pcall(v3.look, p2)

		if success and typeof(result) == "Instance" and result:IsA("GuiObject") then
			return result
		end
	end

	if v3 and v3.stick then
		local gameUI = StarterGui:FindFirstChild("GameUI")
		local mobile = gameUI and gameUI:FindFirstChild("Mobile")
		local stick = mobile and mobile:FindFirstChild("Stick")

		if stick and stick:IsA("GuiObject") then
			return stick
		end
	end

	return p2
end

return Keys