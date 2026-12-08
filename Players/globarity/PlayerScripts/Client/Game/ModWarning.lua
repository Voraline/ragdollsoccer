local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))

local LocalPlayer = Players.LocalPlayer

local ModWarning = { REMOTE = "ModWarning", FRAME = "ModWarning", SELECT_AGAIN = 0.1 }

local function sibling(childName: string)
	local moduleScript = script.Parent and script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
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

function ModWarning.OnStart()
	local remoteEvent = Net:RemoteEvent(ModWarning.REMOTE)
	local v = nil
	local fn
	local v2 = nil

	remoteEvent.OnClientEvent:Connect(function(p, value)
		if p == "show" and type(value) == "number" and fn then
			fn(value)
		end
	end)

	task.spawn(function()
		local guiObject = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild(
			ModWarning.FRAME,
			60
		)

		if not (guiObject and guiObject:IsA("GuiObject")) then
			warn("[ModWarning] no GameUI." .. ModWarning.FRAME .. ": a moderator's warning can't show")
			return
		end

		local v3 = Window.new(guiObject, { startOpen = false })
		local ok = guiObject:FindFirstChild("Ok", true)
		local v4 = sibling("GameCamera")
		local function locked() -- 2 equivalent calls inferred from this helper
			if not v4 or type(v4.isLocked) ~= "function" then
				return false
			end

			local success, result = pcall(v4.isLocked)
			return success and result == true
		end

		local function lock(flag: boolean) -- 2 equivalent calls inferred from this helper
			if v4 and type(v4.setLocked) == "function" then
				pcall(v4.setLocked, flag)
			end
		end
		local v5 = false

		local v6 = sibling("GamepadCursor")

		if v6 and type(v6.addMenu) == "function" then
			pcall(v6.addMenu, guiObject, { popup = true })
		end

		local function hide()
			local v7 = v

			if not v7 then
				return
			end

			v = nil
			v3:close()

			if v5 and not locked() then -- inferred equivalent call
				lock(true) -- inferred equivalent call
			end

			v5 = false
			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject:IsDescendantOf(guiObject) then
				GuiService.SelectedObject = nil
			end

			remoteEvent:FireServer("seen", v7)
		end

		fn = function(value: number)
			if v then
				v = value
				return
			end

			v = value
			v3:open()
			v5 = locked() -- inferred equivalent call

			if v5 then
				lock(false) -- inferred equivalent call
			end

			if usingGamepad() and ok then
				GuiService.SelectedObject = ok
				task.delay(ModWarning.SELECT_AGAIN, function()
					local selectedObject = GuiService.SelectedObject

					if v and ok and not (selectedObject and selectedObject:IsDescendantOf(guiObject)) then
						GuiService.SelectedObject = ok
					end
				end)
			end
		end

		if ok then
			Button.bind(ok, { onActivated = hide })
		end

		local closeButton = guiObject:FindFirstChild("CloseButton", true)

		if closeButton and closeButton:IsA("GuiButton") then
			closeButton.Activated:Connect(hide)
		end

		UserInputService.InputBegan:Connect(function(input)
			if v and input.KeyCode == Enum.KeyCode.ButtonB then
				hide()
			end
		end)
		v2 = hide
		remoteEvent:FireServer("ready")
	end)

	ModWarning._test = {
		shown = function()
			return v
		end,
		close = function()
			if v2 then
				v2()
			end
		end
	}
end

return ModWarning