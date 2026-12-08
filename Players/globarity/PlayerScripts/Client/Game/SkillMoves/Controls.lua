local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local InputActions = require((client:WaitForChild("InputActions")))
local skillMoves = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("SkillMoves")
local module = require(skillMoves)
local Gestures = require((skillMoves:WaitForChild("Gestures")))
local parent = script.Parent.Parent
local DribbleClient = require((parent:WaitForChild("DribbleClient")))
local GameCamera = require((parent:WaitForChild("GameCamera")))
local MannequinClient = require((parent:WaitForChild("MannequinClient")))

local v = 0
local function fn(): boolean
	return false
end

local Controls = {}

function Controls.pace()
	return if fn() then v else nil
end

function Controls.start(callback, callback2)
	local skillKeys = InputActions.new("SkillKeys", { Priority = 125, Sink = true, Enabled = false })
	local keys = Gestures.keys()
	local function bindKey(p: string, p2, p3: string)
		skillKeys:Bind(p, {
			Bindings = { p2 },
			Pressed = function()
				local press = keys:press(os.clock(), p3)

				if press then
					callback(press, "Keys")
				end
			end
		})
	end
	bindKey("SkillLeft", Enum.KeyCode.Z, "L")
	bindKey("SkillMiddle", Enum.KeyCode.X, "M")
	bindKey("SkillRight", Enum.KeyCode.C, "R")

	local function anyHeld(): boolean
		for _, child in skillKeys.Instance:GetChildren() do
			for _, inputBinding in child:GetChildren() do
				if not (inputBinding:IsA("InputBinding") and inputBinding.KeyCode ~= Enum.KeyCode.Unknown) then
					continue
				end

				local success, result = pcall(UserInputService.IsKeyDown, UserInputService, inputBinding.KeyCode)

				if success and result then
					return true
				end
			end
		end

		return false
	end

	local v2 = InputActions.new("SkillPad", { Priority = 125, Sink = true }):Bind("SkillHold", {
		Bindings = { Enum.KeyCode.ButtonL2 }
	})
	local stick = Gestures.stick()
	local v3 = Vector2.zero
	UserInputService.InputChanged:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v3 = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v3 = Vector2.zero
		end
	end)

	function GameCamera.stickTaken()
		return v2:GetState() == true and (DribbleClient.kickState() ~= nil or callback2())
	end

	local v4 = -1e999
	local v5 = -1e999
	local v6 = -1e999
	local function coast(instance, vector3: Vector3, flag: boolean?)
		if flag then
			return vector3
		end

		local now = os.clock()

		if vector3.Magnitude > 0.05 then
			v4 = now
			local root = instance:FindFirstChild("Root")

			if root and root:IsA("BasePart") then
				local assemblyLinearVelocity = root.AssemblyLinearVelocity
				v = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude
			end

			return vector3
		else
			if callback2() then
				v5 = now
				v4 = now
			elseif anyHeld() or keys.keys ~= "" then
				v4 = now
			end

			if now - v4 > 0.3 then
				return vector3
			end

			local lastInputType = UserInputService:GetLastInputType()

			if
				lastInputType == Enum.UserInputType.Touch
				or string.sub(lastInputType.Name, 1, 7) == "Gamepad"
				or DribbleClient.kickState() == nil and now - v5 > 0.3
			then
				return vector3
			end

			local root = instance:FindFirstChild("Root")

			if not (root and root:IsA("BasePart")) then
				return vector3
			end

			local assemblyLinearVelocity = root.AssemblyLinearVelocity
			local vector3_2 = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z)

			if vector3_2.Magnitude < 4 then
				return vector3
			end

			v6 = now
			return vector3_2.Unit
		end
	end

	fn = function(): boolean
		return os.clock() - v6 < 0.1
	end

	function MannequinClient.keepSprint()
		return fn() and v > module.SPRINT_SPEED
	end

	local limitMove = nil
	local function limitMove2(p, vector3: Vector3, flag: boolean?)
		local v7 = coast(p, vector3, flag)

		if limitMove then
			return (limitMove(p, v7, flag))
		end

		return v7
	end

	local flag = false
	RunService:BindToRenderStep("SkillMovesInput", Enum.RenderPriority.Input.Value, function()
		local now = os.clock()

		if MannequinClient.limitMove ~= limitMove2 then
			limitMove = MannequinClient.limitMove
			MannequinClient.limitMove = limitMove2
		end

		local v7 = DribbleClient.kickState() ~= nil or callback2()

		if skillKeys.Instance.Enabled ~= v7 and not anyHeld() then
			skillKeys:SetEnabled(v7)
			keys:reset()
		end

		local v8 = keys:update(now)

		if v8 then
			callback(v8, "Keys")
		end

		if v2:GetState() == true then
			flag = true
			local feed = stick:feed(now, v3.X, v3.Y)

			if feed then
				callback(feed, "Pad")
			end
		elseif flag then
			flag = false
			stick:reset()
		end
	end)
end

return Controls