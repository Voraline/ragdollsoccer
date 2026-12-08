local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ProMode = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("ProMode")))

local LocalPlayer = Players.LocalPlayer

local ThrowIn = {}
ThrowIn.CONTEXT = "ProThrow"
ThrowIn.KICK_CONTEXTS = { "Kick", "KickWithBall" }

function ThrowIn.start(object, p)
	local client = script:FindFirstAncestor("Client")
	local InputActions = require((client:WaitForChild("InputActions")))
	local v = InputActions.new(ThrowIn.CONTEXT, { Priority = 210, Sink = true, Enabled = false })
	local v2 = false
	local lastTime = nil
	local v3 = false
	local enabledsByInputContext = {}

	local function frame() -- 1 equivalent call inferred from this helper
		local frame2 = p.frame()
		local throw = frame2 and frame2:FindFirstChild("Throw")
		return if throw and throw:IsA("Frame") then throw else nil
	end

	local function kickControls(flag: boolean)
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

		if not playerScripts then
			return
		end

		if flag then
			for k, enabled in enabledsByInputContext do
				k.Enabled = enabled
			end

			table.clear(enabledsByInputContext)
		else
			for _, childName in ThrowIn.KICK_CONTEXTS do
				local inputContext = playerScripts:FindFirstChild(childName)

				if not (inputContext and inputContext:IsA("InputContext")) then
					continue
				end

				enabledsByInputContext[inputContext] = inputContext.Enabled
				inputContext.Enabled = false
			end
		end
	end

	local function press() -- 1 equivalent call inferred from this helper
		if v2 and not (v3 or lastTime) then
			lastTime = os.clock()
		end
	end

	local function release()
		if not v2 or not lastTime or v3 then
			return
		end

		local power = math.clamp((os.clock() - lastTime) / ProMode.THROW_CHARGE, 0, 1)
		lastTime = nil
		v3 = true
		local lookVector = workspace.CurrentCamera.CFrame.LookVector
		object:FireServer("Throw", {
			dir = Vector3.new(lookVector.X, 0, lookVector.Z),
			power = power
		})
	end

	v:Bind("ProThrow", {
		Bindings = {
			Enum.KeyCode.MouseLeftButton,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.ButtonA,
			Enum.KeyCode.ButtonR2
		},
		Pressed = press,
		Released = release
	})

	local connections = {}
	local function touchButton(flag: boolean)
		for _, connection in connections do
			connection:Disconnect()
		end

		table.clear(connections)

		if not flag then
			return
		end

		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		local mobile = playerGui and playerGui:FindFirstChild("GameUI") and playerGui.GameUI:FindFirstChild("Mobile")
		local buttons = mobile and mobile:FindFirstChild("Buttons")
		local shoot = buttons and (buttons:FindFirstChild("Shoot") or buttons:FindFirstChild("KickShoot"))

		if shoot and shoot:IsA("GuiButton") then
			table.insert(connections, shoot.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch then
					press() -- inferred equivalent call
				end
			end))
			table.insert(connections, shoot.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch then
					release()
				end
			end))
		end
	end

	RunService.RenderStepped:Connect(function()
		local character = LocalPlayer.Character
		local v4

		if character == nil then
			v4 = false
		else
			v4 = character:GetAttribute(ProMode.THROWING) == true
		end

		if v4 ~= v2 then
			v2 = v4
			lastTime = nil
			v3 = false
			v:SetEnabled(v4)
			kickControls(not v4)
			touchButton(v4)
		end

		local throw = frame() -- inferred equivalent call

		if throw then
			throw.Visible = v2 and not v3
			local fill = throw:FindFirstChild("Bar") and throw.Bar:FindFirstChild("Fill")

			if fill and fill:IsA("GuiObject") then
				local v5 = not lastTime and 0 or math.clamp((os.clock() - lastTime) / ProMode.THROW_CHARGE, 0, 1)
				fill.Size = UDim2.fromScale(v5, 1)
			end
		end
	end)
end

return ThrowIn