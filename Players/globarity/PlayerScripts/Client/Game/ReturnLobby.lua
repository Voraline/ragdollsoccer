local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local MatchLink = require((Game:WaitForChild("MatchLink")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local ButtonSelect = Enum.KeyCode.ButtonSelect

local v = {
	Quick = "Leave this match and go back to the lobby?",
	Pro = "Leave this Pro match and go back to the lobby?"
}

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
	elseif UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Touch"
	else
		return "KeyboardAndMouse"
	end
end

local function proServer()
	local proMode = Game:FindFirstChild("ProMode")

	if proMode and proMode:IsA("ModuleScript") then
		local success, result = pcall(function()
			local module = require(proMode)
			return module.isPro()
		end)

		return success and result == true
	end

	return false
end

local function matchKind(flag: boolean): nil | string
	if LocalPlayer:GetAttribute("InBotMatch") == true then
		return "Quick"
	end

	if
		LocalPlayer:GetAttribute("InTutorial") == true
		or workspace:GetAttribute("PracticeServer") == true
		or workspace:GetAttribute("ClubMatch") == true
	then
		return nil
	end

	local character = LocalPlayer.Character
	local v2

	if character == nil then
		v2 = false
	else
		v2 = character:GetAttribute("Team") ~= nil
	end

	if flag then
		if not workspace:FindFirstChild("Lobby") or v2 and LocalPlayer:GetAttribute("ProSentOff") == nil then
			return "Pro"
		end

		return nil
	elseif v2 and workspace:FindFirstChild("Lobby") then
		return "Quick"
	else
		return nil
	end
end

local function moveAction() -- 1 equivalent call inferred from this helper
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
	local move = mannequin and mannequin:FindFirstChild("Move")
	return if move and move:IsA("InputAction") then move else nil
end

return {
	OnStart = function()
		local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
		local returnLobby = gameUI:WaitForChild("ReturnLobby", 30)

		if not (returnLobby and returnLobby:IsA("GuiObject")) then
			warn("[ReturnLobby] no GameUI.ReturnLobby: the Return to lobby button is off")
			return
		end

		local returnLobbyButton = gameUI:WaitForChild("ReturnLobbyButton", 30)
		local button = returnLobbyButton and returnLobbyButton:FindFirstChild("Button")

		if not (button and button:IsA("GuiButton")) then
			warn("[ReturnLobby] no GameUI.ReturnLobbyButton.Button: the Return to lobby button is off")
			return
		end

		local route = MatchLink.route(Net:RemoteEvent("ReturnLobby"))
		local v2 = Window.new(returnLobby, { startOpen = false })
		local text = returnLobby:FindFirstChild("Text", true)
		local leave = returnLobby:FindFirstChild("Leave", true)
		local stay = returnLobby:FindFirstChild("Stay", true)
		local label = leave and leave:FindFirstChild("Label", true)
		local text2 = not label and "LEAVE" or label.Text
		local keyBadge = button:FindFirstChild("KeyBadge")
		local glyph = keyBadge and keyBadge:FindFirstChild("Glyph")
		local key = keyBadge and keyBadge:FindFirstChild("Key")
		button.Visible = false

		local returnLobbyMenu = InputActions.new("ReturnLobbyMenu", {
			Priority = 1000,
			Sink = true,
			Enabled = false
		})
		returnLobbyMenu:Bind("Card", {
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

		local returnLobby2 = InputActions.new("ReturnLobby", {
			Priority = 1000,
			Sink = true,
			Enabled = false
		})

		local v3 = nil
		local flag = false
		local v4 = false
		local v5 = false
		local count = 0
		local v6 = false
		local v7 = nil

		local function sinkClicks() -- 4 equivalent calls inferred from this helper
			returnLobbyMenu:SetEnabled(flag or v4)
		end

		local function resetLeave() -- 4 equivalent calls inferred from this helper
			v5 = false
			count += 1

			if label then
				label.Text = text2
			end
		end

		local function show()
			if flag or not v3 then
				return
			end

			flag = true

			if text then
				text.Text = v[v3] or "Leave this match and go back to the lobby?"
			end

			resetLeave() -- inferred equivalent call
			v2:open()
			sinkClicks() -- inferred equivalent call
			local move = moveAction() -- inferred equivalent call

			if move and move.Enabled then
				move.Enabled = false
				v7 = move
			end

			v6 = GameCamera.isLocked()

			if v6 then
				GameCamera.setLocked(false)
			end

			if preferredInput() == "Gamepad" and stay then
				GuiService.SelectedObject = stay

				task.delay(0.1, function()
					local selectedObject = GuiService.SelectedObject

					if flag and stay and not (selectedObject and selectedObject:IsDescendantOf(returnLobby)) then
						GuiService.SelectedObject = stay
					end
				end)
			end
		end

		local function hide()
			if not flag then
				return
			end

			flag = false
			v2:close()
			sinkClicks() -- inferred equivalent call

			if v7 then
				v7.Enabled = true
				v7 = nil
			end

			if v6 and not GameCamera.isLocked() then
				GameCamera.setLocked(true)
			end

			v6 = false
			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject:IsDescendantOf(returnLobby) then
				GuiService.SelectedObject = nil
			end
		end

		local function toggle() -- 1 equivalent call inferred from this helper
			if flag then
				hide()
			else
				show()
			end
		end

		Button.bind(button, { onActivated = toggle })
		button:GetPropertyChangedSignal("GuiState"):Connect(function()
			local guiState = button.GuiState
			v4 = guiState == Enum.GuiState.Hover or guiState == Enum.GuiState.Press
			sinkClicks() -- inferred equivalent call
		end)
		button:GetPropertyChangedSignal("Visible"):Connect(function()
			if not button.Visible and v4 then
				v4 = false
				sinkClicks() -- inferred equivalent call
			end
		end)
		returnLobby2:Bind("Open", {
			Bindings = { ButtonSelect },
			Pressed = function()
				if v3 then
					toggle() -- inferred equivalent call
				end
			end
		})

		if stay then
			Button.bind(stay, { onActivated = hide })
		end

		local closeButton = returnLobby:FindFirstChild("CloseButton", true)

		if closeButton and closeButton:IsA("GuiButton") then
			closeButton.Activated:Connect(hide)
		end

		if leave then
			Button.bind(leave, {
				onActivated = function()
					if not flag or v5 or not v3 then
						return
					end

					v5 = true
					count += 1
					local v8 = count

					if label then
						label.Text = "LEAVING..."
					end

					route:FireServer()

					task.delay((v3 == "Quick" or workspace:FindFirstChild("Lobby")) and 6 or 40, function()
						if count == v8 then
							resetLeave() -- inferred equivalent call
						end
					end)
				end
			})
		end

		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.ButtonB and flag then
				hide()
			end
		end)

		route.OnClientEvent:Connect(function(p, value)
			if p == "error" then
				resetLeave() -- inferred equivalent call
				hide()

				if type(value) == "string" then
					Alert.show(value, 4)
				end
			end
		end)

		local v8 = nil
		local function showBadge(visible: boolean)
			if visible == v8 or not keyBadge then
				return
			end

			v8 = visible

			if visible then
				local success, result = pcall(function()
					return UserInputService:GetImageForKeyCode(ButtonSelect)
				end)

				if success then
					if type(result) == "string" then
						success = result ~= ""
					else
						success = false
					end
				end

				if glyph then
					if success then
						glyph.Image = result
					end

					glyph.Visible = success
				end

				if key then
					key.Text = "VIEW"
					key.Visible = not success
				end
			end

			keyBadge.Visible = visible
		end

		task.spawn(function()
			local v9 = proServer()

			while true do
				local v10 = matchKind(v9)

				if v10 ~= v3 then
					v3 = v10

					if not v10 then
						hide()
						resetLeave() -- inferred equivalent call
					end

					button.Visible = v10 ~= nil
					returnLobby2:SetEnabled(v10 ~= nil)
				end

				if v10 then
					showBadge(preferredInput() == "Gamepad")
				end

				task.wait(0.25)
			end
		end)
	end
}