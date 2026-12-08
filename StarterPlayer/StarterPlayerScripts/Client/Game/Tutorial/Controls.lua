local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Keys = require((script.Parent:WaitForChild("Keys")))
local KickUI = require((script.Parent.Parent:WaitForChild("KickUI")))

local v = {
	Shoot = { "Pass", "Shoot" },
	Poke = { "Poke" }
}
local v2 = { Shoot = "Kick", Poke = "Poke" }
local v3 = { Shoot = true }

local Controls = {}
Controls.__index = Controls

local function gameUI() -- 2 equivalent calls inferred from this helper
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI2 = playerGui and playerGui:FindFirstChild("GameUI")
	return if gameUI2 and gameUI2:IsA("ScreenGui") then gameUI2 else nil
end

local function selectedTool(kickTools)
	local v4 = kickTools:GetAttribute("SelectedColor")

	if typeof(v4) ~= "Color3" then
		v4 = Color3.fromHex("2BFFAC")
	end

	for _, button in kickTools:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local guiObject = button:FindFirstChild("Fill")

		if guiObject then
			if not guiObject:IsA("GuiObject") then
				guiObject = button
			end
		else
			guiObject = button
		end

		if guiObject.BackgroundColor3 == v4 then
			return button.Name
		end
	end

	return "Shoot"
end

function Controls.new()
	local object = setmetatable({}, Controls)
	object.enabled = {}
	object.held = nil
	object.onPress = nil
	object.onRelease = nil
	object.onPoke = nil
	object.onTool = nil
	object.conns = {}
	object.touch = {}
	object.touchFor = {}
	local gameUI2 = gameUI() -- inferred equivalent call
	local kickTools = gameUI2 and gameUI2:FindFirstChild("KickTools")
	object.tools = kickTools
	local toolsVisible

	if kickTools and kickTools:IsA("GuiObject") then
		toolsVisible = kickTools.Visible
	end

	object.toolsVisible = toolsVisible
	object.toolShown = {}
	object.startTool = not kickTools and "Shoot" or selectedTool(kickTools)
	object.clickedTool = nil
	object.tool = not v3[object.startTool] and "Shoot" or object.startTool

	if kickTools then
		for _, button in kickTools:GetChildren() do
			if not button:IsA("GuiButton") then
				continue
			end

			object.toolShown[button] = button.Visible
			table.insert(object.conns, button.Activated:Connect(function()
				if not v3[button.Name] then
					task.defer(KickUI.setTool, object.tool)

					return
				end

				object.clickedTool = button.Name
				object:choose(button.Name)
			end))
		end
	end

	KickUI.setTool(object.tool)

	table.insert(object.conns, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		object:_began(input, gameProcessed)
	end))
	table.insert(object.conns, UserInputService.InputEnded:Connect(function(input)
		local held = object.held

		if held and (held.input == input or held.input == input.KeyCode or held.input == input.UserInputType) then
			object:_release()
		end
	end))
	table.insert(object.conns, UserInputService.TouchEnded:Connect(function(otherPart)
		local held = object.held

		if held and held.input == otherPart then
			object:_release()
		end
	end))

	table.insert(object.conns, UserInputService.WindowFocusReleased:Connect(function()
		if object.held then
			object:_release()
		end
	end))
	object:_buildTouch()
	object:_showTools()
	table.insert(object.conns, UserInputService.LastInputTypeChanged:Connect(function()
		object:_showTools()
	end))
	return object
end

function Controls:choose(tool: string)
	if not (v3[tool] and self.enabled.Tools) then
		task.defer(KickUI.setTool, self.tool)
		return
	end

	self.tool = tool
	KickUI.setTool(tool)

	if self.onTool then
		task.spawn(self.onTool, tool)
	end
end

function Controls:set(enabled)
	self.enabled = enabled

	if self.held and not enabled[self.held.intent] then
		self:_release()
	end

	for k, v4 in self.touch do
		local visible = false

		for _, v5 in v[k] do
			visible = visible or enabled[v5] == true
		end

		v4.Visible = visible
	end

	self:_showTools()
end

function Controls:_showTools()
	local tools = self.tools

	if not (tools and tools:IsA("GuiObject")) then
		return
	end

	local v4

	if self.enabled.Tools == true then
		v4 = Keys.device() == "Keyboard"
	else
		v4 = false
	end

	tools.Visible = v4 or self.toolsVisible == true

	for k in self.toolShown do
		k.Visible = v4 and v3[k.Name] == true
	end
end

local function matches(list, p) -- 6 equivalent calls inferred from this helper
	if table.find(list, p.KeyCode) then
		return p.KeyCode
	end

	if table.find(list, p.UserInputType) then
		return p.UserInputType
	end

	return nil
end

function Controls:_press(intent: string, input)
	if self.held then
		return
	end

	self.held = { intent = intent, input = input }

	if self.onPress then
		self.onPress(intent)
	end
end

function Controls:_release()
	local held = self.held
	self.held = nil

	if not held then
		return
	end

	local v4 = self.touchFor[held.intent]
	local tutorialPress = v4 and v4:FindFirstChild("TutorialPress")

	if tutorialPress then
		TweenService:Create(tutorialPress, TweenInfo.new(0.08), { Scale = 1 }):Play()
	end

	if self.onRelease then
		self.onRelease()
	end
end

function Controls:_poke()
	if self.onPoke then
		self.onPoke()
	end
end

function Controls:_began(p, flag: boolean)
	if flag or UserInputService:GetFocusedTextBox() then
		return
	end

	local enabled = self.enabled
	local userInputType = p.UserInputType
	local v4 = userInputType.Name:sub(1, 7) == "Gamepad"

	if userInputType == Enum.UserInputType.Touch then
		return
	end

	local v5 = v4 and "Gamepad" or "Keyboard"

	if enabled.Poke and matches(Keys.inputs("Poke", v5), p) then -- inferred equivalent call
		self:_poke()
		return
	end

	local v6 = enabled.Pass and "Pass" or enabled.Shoot and "Shoot" or nil

	if v4 then
		local v7 = matches(Keys.inputs("Kick", "Gamepad"), p) -- inferred equivalent call

		if not v7 then
			v7 = matches(Keys.inputs("KickAlt", "Gamepad"), p) or matches(Keys.inputs("KickA", "Gamepad"), p) -- inferred equivalent call
		end

		if v7 and v6 then
			self:_press(v6, v7)
		end
	else
		if enabled.Tools and matches(Keys.inputs("KickTool", "Keyboard"), p) then -- inferred equivalent call
			self:choose("Shoot")
			return
		end

		local v7 = matches(Keys.inputs("Kick", "Keyboard"), p) -- inferred equivalent call

		if v7 and v6 then
			if userInputType.Name:sub(1, 5) == "Mouse" then
				local v8 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
				local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

				for _, button in not playerGui and {} or playerGui:GetGuiObjectsAtPosition(v8.X, v8.Y) do
					if button:IsA("GuiButton") and button.Visible then
						return
					end
				end
			end

			self:_press(v6, v7)
		end
	end
end

function Controls:_buildTouch()
	local gameUI2 = StarterGui:FindFirstChild("GameUI")
	local mobile = gameUI2 and gameUI2:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")
	local gameUI3 = gameUI() -- inferred equivalent call
	local mobile2 = gameUI3 and gameUI3:FindFirstChild("Mobile")
	local buttons2 = mobile2 and mobile2:FindFirstChild("Buttons")

	if not (gameUI2 and gameUI2:IsA("ScreenGui") and buttons and buttons:IsA("GuiObject")) then
		return
	end

	local tutorialTouch = Instance.new("ScreenGui")
	tutorialTouch.Name = "TutorialTouch"
	tutorialTouch.ResetOnSpawn = false
	tutorialTouch.DisplayOrder = gameUI2.DisplayOrder
	tutorialTouch.IgnoreGuiInset = gameUI2.IgnoreGuiInset
	tutorialTouch.ScreenInsets = gameUI2.ScreenInsets
	tutorialTouch.ZIndexBehavior = gameUI2.ZIndexBehavior
	local clone = buttons:Clone()

	for _, guiObject in clone:GetChildren() do
		if not guiObject:IsA("GuiObject") or v[guiObject.Name] then
			continue
		end

		guiObject:Destroy()
	end

	for _, luaSourceContainer in clone:GetDescendants() do
		if luaSourceContainer:IsA("LuaSourceContainer") then
			luaSourceContainer:Destroy()
		end
	end

	if buttons2 and buttons2:IsA("GuiObject") then
		local position = buttons2.Position
		local size = buttons2.Size
		local anchorPoint = buttons2.AnchorPoint
		clone.Position = position
		clone.Size = size
		clone.AnchorPoint = anchorPoint
	end

	clone.Visible = Keys.device() == "Touch"

	for childName, v4 in v do
		local guiObject = clone:FindFirstChild(childName)
		local guiObject2 = buttons2 and buttons2:FindFirstChild(childName)

		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		if guiObject2 and guiObject2:IsA("GuiObject") then
			local position = guiObject2.Position
			local size = guiObject2.Size
			local anchorPoint = guiObject2.AnchorPoint
			guiObject.Position = position
			guiObject.Size = size
			guiObject.AnchorPoint = anchorPoint
		end

		guiObject.Visible = false
		local tutorialPress = Instance.new("UIScale")
		tutorialPress.Name = "TutorialPress"
		tutorialPress.Parent = guiObject
		self.touch[childName] = guiObject

		for _, v5 in v4 do
			self.touchFor[v5] = guiObject
		end

		Keys.setTouchButton(v2[childName], guiObject)
		table.insert(self.conns, guiObject.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch or not guiObject.Visible then
				return
			end

			TweenService:Create(tutorialPress, TweenInfo.new(0.06), { Scale = 0.92 }):Play()

			if childName == "Poke" then
				self:_poke()
				task.delay(0.12, function()
					TweenService:Create(tutorialPress, TweenInfo.new(0.08), { Scale = 1 }):Play()
				end)
			else
				for _, v5 in v4 do
					if self.enabled[v5] then
						self:_press(v5, input)
						return
					end
				end
			end
		end))
	end

	clone.Parent = tutorialTouch
	tutorialTouch.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	self.screen = tutorialTouch
	table.insert(self.conns, UserInputService.LastInputTypeChanged:Connect(function()
		clone.Visible = Keys.device() == "Touch"
	end))
end

function Controls:destroy()
	if self.held then
		self.held = nil
	end

	for _, conn in self.conns do
		conn:Disconnect()
	end

	table.clear(self.conns)

	for k in self.touch do
		Keys.setTouchButton(v2[k], nil)
	end

	if self.screen then
		self.screen:Destroy()
	end

	local tools = self.tools

	if tools and tools.Parent then
		for k, visible in self.toolShown do
			k.Visible = visible
		end

		if self.toolsVisible ~= nil then
			tools.Visible = self.toolsVisible
		end
	end

	KickUI.setTool(self.clickedTool or self.startTool)
end

return Controls