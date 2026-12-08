local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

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

local function moveAction() -- 1 equivalent call inferred from this helper
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
	local move = mannequin and mannequin:FindFirstChild("Move")
	return if move and move:IsA("InputAction") then move else nil
end

return {
	OnStart = function()
		if workspace:GetAttribute("ClubMatch") == true then
			return
		end

		local clubRejoin = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild("ClubRejoin", 30)

		if not (clubRejoin and clubRejoin:IsA("GuiObject")) then
			warn("[ClubRejoin] no GameUI.ClubRejoin: the club match rejoin pop-up is off")
			return
		end

		local remoteEvent = Net:RemoteEvent("ClubRejoin")
		local v = Window.new(clubRejoin, { startOpen = false })
		local rejoin = clubRejoin:FindFirstChild("Rejoin", true)
		local no = clubRejoin:FindFirstChild("No", true)
		local label = rejoin and rejoin:FindFirstChild("Label", true)
		local text = not label and "REJOIN" or label.Text

		local clubRejoinMenu = InputActions.new("ClubRejoinMenu", {
			Priority = 1000,
			Sink = true,
			Enabled = false
		})
		clubRejoinMenu:Bind("Card", {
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
		local flag2 = false
		local count = 0
		local v2 = false
		local v3 = nil

		local function resetRejoin() -- 4 equivalent calls inferred from this helper
			flag2 = false
			count += 1

			if label then
				label.Text = text
			end
		end

		local function show()
			if flag then
				return
			end

			flag = true
			resetRejoin() -- inferred equivalent call
			v:open()
			clubRejoinMenu:SetEnabled(true)
			local move = moveAction() -- inferred equivalent call

			if move and move.Enabled then
				move.Enabled = false
				v3 = move
			end

			v2 = GameCamera.isLocked()

			if v2 then
				GameCamera.setLocked(false)
			end

			if preferredInput() == "Gamepad" and rejoin then
				GuiService.SelectedObject = rejoin
				task.delay(0.1, function()
					local selectedObject = GuiService.SelectedObject

					if flag and rejoin and not (selectedObject and selectedObject:IsDescendantOf(clubRejoin)) then
						GuiService.SelectedObject = rejoin
					end
				end)
			end
		end

		local function hide()
			if not flag then
				return
			end

			flag = false
			v:close()
			clubRejoinMenu:SetEnabled(false)

			if v3 then
				v3.Enabled = true
				v3 = nil
			end

			if v2 and not GameCamera.isLocked() then
				GameCamera.setLocked(true)
			end

			v2 = false
			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject:IsDescendantOf(clubRejoin) then
				GuiService.SelectedObject = nil
			end
		end

		local function decline()
			if flag and not flag2 then
				hide()
				remoteEvent:FireServer("no")
			end
		end

		if no then
			Button.bind(no, { onActivated = decline })
		end

		local closeButton = clubRejoin:FindFirstChild("CloseButton", true)

		if closeButton and closeButton:IsA("GuiButton") then
			closeButton.Activated:Connect(function()
				if flag2 then
					hide()
				elseif flag then
					if flag2 then
						return
					end

					hide()
					remoteEvent:FireServer("no")
				end
			end)
		end

		if rejoin then
			Button.bind(rejoin, {
				onActivated = function()
					if not flag or flag2 then
						return
					end

					flag2 = true
					count += 1
					local v4 = count

					if label then
						label.Text = "REJOINING..."
					end

					remoteEvent:FireServer("rejoin")

					task.delay(40, function()
						if count == v4 then
							resetRejoin() -- inferred equivalent call
						end
					end)
				end
			})
		end

		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.ButtonB and flag and flag then
				if flag2 then
					return
				end

				hide()
				remoteEvent:FireServer("no")
			end
		end)

		remoteEvent.OnClientEvent:Connect(function(p, value)
			if p == "offer" then
				show()
			elseif p == "error" then
				resetRejoin() -- inferred equivalent call

				if type(value) == "string" then
					Alert.show(value, 4)
				end
			elseif p == "over" then
				resetRejoin() -- inferred equivalent call
				hide()

				if type(value) == "string" then
					Alert.show(value, 4)
				end
			end
		end)
		remoteEvent:FireServer("ask")
	end
}