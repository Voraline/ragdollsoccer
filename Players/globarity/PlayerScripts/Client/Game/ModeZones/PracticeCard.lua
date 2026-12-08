local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local ui = parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))

local LocalPlayer = Players.LocalPlayer

local v = nil
local practiceEnterMenu = nil
local flag = false
local count = 0
local v2 = nil
local v3 = nil
local v4 = nil

local function padFirst(): boolean
	local success, result = pcall(function(): boolean
		return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	end)

	if success then
		return result == true
	end

	return string.find(UserInputService:GetLastInputType().Name, "Gamepad") ~= nil
end

local function hide()
	if not flag then
		return
	end

	flag = false
	count += 1
	v2 = nil
	v3 = nil
	local v5 = v

	if v5 then
		v5.window:close()
	end

	if practiceEnterMenu then
		practiceEnterMenu:SetEnabled(false)
	end

	if v4 then
		v4.Enabled = true
		v4 = nil
	end

	local selectedObject = GuiService.SelectedObject

	if v5 and selectedObject and selectedObject:IsDescendantOf(v5.card) then
		GuiService.SelectedObject = nil
	end
end

local function build()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local practiceConfirm = gameUI and gameUI:FindFirstChild("PracticeConfirm")

	if not (practiceConfirm and practiceConfirm:IsA("GuiObject")) then
		return nil
	end

	if v and v.card == practiceConfirm then
		return v
	end

	local yes = practiceConfirm:FindFirstChild("Yes", true)
	local no = practiceConfirm:FindFirstChild("No", true)
	local v5 = {
		card = practiceConfirm,
		window = Window.new(practiceConfirm, { startOpen = false }),
		yes = 0,
		no = 0
	}

	if not (yes and yes:IsA("GuiButton")) then
		yes = nil
	end

	v5.yes = yes

	if not (no and no:IsA("GuiButton")) then
		no = nil
	end

	v5.no = no

	v = v5

	if v5.yes then
		Button.bind(v5.yes, {
			onActivated = function()
				local v6 = v2

				if flag and v6 then
					hide()
					v6()
				end
			end
		})
	end

	if v5.no then
		Button.bind(v5.no, { onActivated = hide })
	end

	local closeButton = practiceConfirm:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(hide)
	end

	local gamepadCursor = parent:FindFirstChild("GamepadCursor")

	if gamepadCursor then
		local success, result = pcall(require, gamepadCursor)

		if success and type(result) == "table" and type(result.addMenu) == "function" then
			pcall(result.addMenu, practiceConfirm)
		end
	end

	return v5
end

local PracticeCard = {
	ask = function(callback, callback2): boolean
		local v5 = build()

		if not v5 then
			return false
		end

		if not practiceEnterMenu then
			practiceEnterMenu = InputActions.new("PracticeEnterMenu", {
				Priority = 1000,
				Sink = true,
				Enabled = false
			})
			practiceEnterMenu:Bind("Card", {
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
		end

		v2 = callback
		v3 = callback2

		if flag then
			return true
		end

		flag = true
		count += 1
		local v6 = count
		v5.window:open()
		practiceEnterMenu:SetEnabled(true)

		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
		local move = mannequin and mannequin:FindFirstChild("Move")

		if move and move:IsA("InputAction") and move.Enabled then
			move.Enabled = false
			v4 = move
		end

		if padFirst() and v5.no then
			GuiService.SelectedObject = v5.no
		end

		task.spawn(function()
			while flag and count == v6 do
				task.wait(0.2)
				local v7 = v3

				if not flag or count ~= v6 or not v7 or v7() then
					continue
				end

				hide()
			end
		end)
		return true
	end,
	isOpen = function()
		return flag
	end,
	close = hide
}

UserInputService.InputBegan:Connect(function(input)
	if flag and input.KeyCode == Enum.KeyCode.ButtonB then
		hide()
	end
end)

return PracticeCard