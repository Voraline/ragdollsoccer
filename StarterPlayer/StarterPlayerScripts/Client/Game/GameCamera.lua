local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Spring = require(Shared:WaitForChild("Spring"))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))

local LocalPlayer = Players.LocalPlayer

local GameCamera = {}

local v = false

local flag = false
local v2 = nil
local flag2 = false

local v3 = nil

local total = Vector2.zero
local v4 = 1

local v5 = 1

GameCamera.stickTaken = nil

GameCamera.override = nil

GameCamera.fakeVR = nil

function GameCamera.isVR()
	return GameCamera.fakeVR ~= nil or VRService.VREnabled
end

local function headPitch() -- 1 equivalent call inferred from this helper
	local fakeVR = GameCamera.fakeVR
	local v6

	if fakeVR then
		v6 = fakeVR.head or CFrame.identity
	else
		v6 = UserInputService:GetUserCFrame(Enum.UserCFrame.Head)
	end

	return (math.clamp(math.asin((math.clamp(v6.LookVector.Y, -1, 1))), -1.3089969389957472, 1.3089969389957472))
end

local function smoothTurns()
	local success, result = pcall(function()
		local UserGameSettings = UserSettings():GetService("UserGameSettings")
		return UserGameSettings.VRSmoothRotationEnabled
	end)

	return success and result == true
end

function GameCamera.isLocked()
	return v
end

function GameCamera.setLocked(flag3: boolean)
	v = flag3
	UserInputService.MouseIconEnabled = not flag3

	if not flag3 then
		local mouseBehavior

		if flag then
			mouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		else
			mouseBehavior = Enum.MouseBehavior.Default
		end

		UserInputService.MouseBehavior = mouseBehavior
	end
end

function GameCamera.setFocusOffset(callback)
	v2 = callback
end

function GameCamera.cut()
	flag2 = true
end

function GameCamera.face(at: Vector3)
	v3 = { at = at, t = os.clock() }
end

function GameCamera.turnBy(vector2: Vector2)
	total += vector2
end

function GameCamera.setTurnSpeed(p: number)
	if p == p and p > 0 then
		v5 = p
	end
end

function GameCamera.zoomBy(p: number)
	if p == p and p > 0 then
		v4 *= p
	end
end

function GameCamera.OnStart()
	local currentCamera = workspace.CurrentCamera
	local v6 = 0
	local v7 = -0.22689280275926285
	local v8 = 22
	local v9 = Vector2.zero
	local v10 = Spring.new(Vector3.new(0, 0, 0), 0.05)
	local v11 = Spring.new(0, 0.12)
	local v12 = nil

	local flag3 = true
	local v13 = 0

	local function taken() -- 2 equivalent calls inferred from this helper
		return GameCamera.stickTaken ~= nil and GameCamera.stickTaken()
	end

	currentCamera.VRTiltAndRollEnabled = false

	InputActions.new("Camera", { Priority = 100 }):Bind("ShiftLock", {
		Bindings = { Enum.KeyCode.LeftControl, Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonR3 },
		Pressed = function()
			GameCamera.setLocked(not v)
		end
	})

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.RespectCanCollide = true
	raycastParams.IgnoreWater = true

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseButton2 and not gameProcessed then
			flag = true
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			flag = false

			if not v then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v9 = Vector2.zero
		end
	end)
	UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			if flag or v then
				v6 -= input.Delta.X * 0.0045 * v5
				v7 = math.clamp(v7 - input.Delta.Y * 0.0045 * v5, -1.3089969389957472, 1.3089969389957472)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and not gameProcessed then
			v8 = math.clamp(v8 * (1 - 0.12 * input.Position.Z), 8, 70)
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			local v14 = Vector2.new(input.Position.X, input.Position.Y)

			if not (v14.Magnitude > 0.15) then
				v14 = Vector2.zero
			end

			v9 = v14
		end
	end)

	local function characterOf(instance)
		local model = instance:FindFirstAncestorOfClass("Model")

		while model do
			if model:FindFirstChild("CameraFocus") then
				return model
			end

			model = model:FindFirstAncestorOfClass("Model")
		end

		return nil
	end

	local function seeThrough(instance) -- 1 equivalent call inferred from this helper
		local parent = instance.Parent

		if parent and parent:IsA("Model") and string.match(parent.Name, "^Goal_.+_Colliders$") then
			return parent
		end

		return characterOf(instance)
	end

	local function focusPoint(character)
		if character:GetAttribute("BodyState") ~= "Animated" then
			local pelvis = character:FindFirstChild("Pelvis")

			if pelvis and pelvis:IsA("BasePart") then
				return pelvis.Position + Vector3.new(0, 1.4, 0)
			end
		end

		local cameraFocus = character:FindFirstChild("CameraFocus")

		if not (cameraFocus and cameraFocus:IsA("BasePart")) then
			return nil
		end

		local v14

		if v2 then
			v14 = v2(character)
		end

		if v14 then
			return cameraFocus.Position + v14
		end

		return cameraFocus.Position
	end

	RunService:BindToRenderStep("GameCamera", Enum.RenderPriority.Camera.Value, function(p)
		local character = LocalPlayer.Character

		if not character then
			return
		end

		local target = focusPoint(character)

		if not target then
			return
		end

		if character ~= v12 then
			v12 = character
			local root = character:FindFirstChild("Root")

			if root and root:IsA("BasePart") then
				local lookVector = root.CFrame.LookVector
				v6 = math.atan2(-lookVector.X, -lookVector.Z)
			end

			v7 = -0.22689280275926285
			v8 = 22
			v10:Reset(target)
			raycastParams.FilterDescendantsInstances = { character }
		end

		if flag2 then
			flag2 = false
			v10:Reset(target)
		end

		local v14 = v3

		if v14 then
			v3 = nil
			local vector3 = Vector3.new(v14.at.X - target.X, 0, v14.at.Z - target.Z)

			if os.clock() - v14.t < 2 and vector3.Magnitude > 0.001 then
				v6 = math.atan2(-vector3.X, -vector3.Z)
				v7 = -0.22689280275926285
				v8 = 22
				v10:Reset(target)
			end
		end

		if total ~= Vector2.zero then
			v6 -= total.X * 0.0045 * v5
			v7 = math.clamp(v7 - total.Y * 0.0045 * v5, -1.3089969389957472, 1.3089969389957472)
			total = Vector2.zero
		end

		if v4 ~= 1 then
			v8 = math.clamp(v8 * v4, 8, 70)
			v4 = 1
		end

		local vr = GameCamera.isVR()
		local fakeVR = GameCamera.fakeVR
		local v15

		if fakeVR and fakeVR.stick then
			v15 = fakeVR.stick
		else
			v15 = v9
		end

		if vr then
			local x = v15.X

			if taken() then -- inferred equivalent call
				flag3 = false
				v13 = 1e999
			else
				local success, result = pcall(function()
					local UserGameSettings = UserSettings():GetService("UserGameSettings")
					return UserGameSettings.VRSmoothRotationEnabled
				end)

				if success and result == true then
					if math.abs(x) > 0.15 then
						v6 -= x * 2.0943951023931953 * v5 * p
					end
				elseif math.abs(x) < 0.4 then
					flag3 = true
				elseif math.abs(x) >= 0.7 then
					if flag3 then
						v6 -= math.sign(x) * 0.5235987755982988
						flag3 = false
						v13 = os.clock() + 0.45
					else
						local now = os.clock()

						if v13 <= now then
							v6 -= math.sign(x) * 0.5235987755982988
							flag3 = false
							v13 = os.clock() + 0.45
						end
					end
				end
			end
		elseif v15 ~= Vector2.zero and not taken() then -- inferred equivalent call
			v6 -= v15.X * 3.4 * v5 * p
			v7 = math.clamp(v7 + v15.Y * 3.4 * 0.6 * v5 * p, -1.3089969389957472, 1.3089969389957472)
		end

		if v then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		end

		v10.Target = target
		local v16 = vr and -0.22689280275926285 or v7
		local v17

		if v16 > 0.20943951023931956 then
			local v18 = (v16 - 0.20943951023931956) / 1.0995574287564276
			v17 = v18 * 0.4188790204786391 * v18
		else
			v17 = 0
		end

		local v18 = CFrame.Angles(0, v6, 0) * CFrame.Angles(v16, 0, 0)
		local v19 = CFrame.Angles(0, v6, 0) * CFrame.Angles(v16 - v17, 0, 0)
		v11.Target = v and 2.6 or 0
		local v20 = v10:Update(p) + v19.RightVector * v11:Update(p)

		local v21 = v19 * Vector3.new(0, 0, v8)
		local raycastResult = workspace:Raycast(v20, v21, raycastParams)
		local count = 0

		while raycastResult and count < 6 do
			local v22 = seeThrough(raycastResult.Instance) -- inferred equivalent call

			if not v22 then
				break
			end

			raycastParams:AddToFilter(v22)
			count += 1
			raycastResult = workspace:Raycast(v20, v21, raycastParams)
		end

		if count > 0 then
			raycastParams.FilterDescendantsInstances = { character }
		end

		local v22

		if raycastResult then
			v22 = raycastResult.Position - v21.Unit * 0.6
		else
			v22 = v20 + v21
		end

		currentCamera.CameraType = Enum.CameraType.Scriptable
		local cframe

		if v17 > 0 then
			cframe = CFrame.new(v22) * v18
		else
			cframe = CFrame.lookAt(v22, v20)
		end

		if vr then
			cframe = CFrame.new(v22) * CFrame.Angles(0, v6, 0) * CFrame.Angles(headPitch(), 0, 0) -- inferred equivalent call
		end

		local override = GameCamera.override

		if override then
			local success, result = pcall(override, cframe, p)

			if success and typeof(result) == "CFrame" then
				v20 = result.Position + result.LookVector * 12
				cframe = result
			elseif not success then
				GameCamera.override = nil
				warn("[GameCamera] override: " .. tostring(result))
			end
		end

		currentCamera.CFrame = cframe
		currentCamera.Focus = CFrame.new(v20)
	end)
end

return GameCamera