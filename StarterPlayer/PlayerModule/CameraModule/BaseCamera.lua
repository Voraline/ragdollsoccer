local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local GuiService = game:GetService("GuiService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local connectionUtil = CommonUtils.get("ConnectionUtil")

local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local ZoomController = require(script.Parent:WaitForChild("ZoomController"))
local CameraToggleStateController = require(script.Parent:WaitForChild("CameraToggleStateController"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUI = require(script.Parent:WaitForChild("CameraUI"))

local cameraGamepadZoomAction = script.Parent.Parent:WaitForChild("InputContexts"):WaitForChild("CameraContext"):WaitForChild("CameraGamepadZoomAction")

local LocalPlayer = Players.LocalPlayer

local _ = {
	CHARACTER_ADDED = "CHARACTER_ADDED",
	CAMERA_MODE_CHANGED = "CAMERA_MODE_CHANGED",
	CAMERA_MIN_DISTANCE_CHANGED = "CAMERA_MIN_DISTANCE_CHANGED",
	CAMERA_MAX_DISTANCE_CHANGED = "CAMERA_MAX_DISTANCE_CHANGED",
	SELECTION_MODE_CHANGED = "SELECTION_MODE_CHANGED"
}

local BaseCamera = {}
BaseCamera.__index = BaseCamera

function BaseCamera.new()
	local object = setmetatable({}, BaseCamera)

	object._connections = connectionUtil.new()

	object.gamepadZoomLevels = { 0, 10, 20 }

	object.FIRST_PERSON_DISTANCE_THRESHOLD = 1

	object.cameraType = nil
	object.cameraMovementMode = nil

	object.lastCameraTransform = nil
	object.lastUserPanCamera = tick()

	object.humanoidRootPart = nil
	object.humanoidCache = {}

	object.lastSubject = nil
	object.lastSubjectPosition = Vector3.new(0, 5, 0)
	object.lastSubjectCFrame = CFrame.new(object.lastSubjectPosition)

	object.currentSubjectDistance = math.clamp(
		12.5,
		LocalPlayer.CameraMinZoomDistance,
		LocalPlayer.CameraMaxZoomDistance
	)

	object.inFirstPerson = false
	object.inMouseLockedMode = false

	object.resetCameraAngle = true

	object.enabled = false

	object.cameraChangedConn = nil

	object.shouldUseVRRotation = false
	object.VRRotationIntensityAvailable = false
	object.lastVRRotationIntensityCheckTime = 0
	object.lastVRRotationTime = 0
	object.vrRotateKeyCooldown = {}
	object.cameraTranslationConstraints = Vector3.new(1, 1, 1)
	object.humanoidJumpOrigin = nil
	object.trackingHumanoid = nil
	object.cameraFrozen = false
	object.subjectStateChangedConn = nil

	object.gamepadZoomPressConnection = cameraGamepadZoomAction.Pressed:Connect(function()
		object:GamepadZoomPress()
	end)

	object.mouseLockOffset = Vector3.new(0, 0, 0)

	UserGameSettings:SetCameraYInvertVisible()
	UserGameSettings:SetGamepadCameraSensitivityVisible()

	return object
end

function BaseCamera.GetModuleName(_): string
	return "BaseCamera"
end

local function onSelectedObjectChanged() -- 1 equivalent call inferred from this helper
	cameraGamepadZoomAction.Enabled = not GuiService.SelectedObject
end

function BaseCamera:_setUpConfigurations()
	self._connections:trackConnection("CHARACTER_ADDED", LocalPlayer.CharacterAdded:Connect(function(character)
		self:OnCharacterAdded(character)
	end))

	self.humanoidRootPart = nil

	self._connections:trackConnection(
		"CAMERA_MODE_CHANGED",
		LocalPlayer:GetPropertyChangedSignal("CameraMode"):Connect(function()
			self:OnPlayerCameraPropertyChange()
		end)
	)

	self._connections:trackConnection(
		"CAMERA_MIN_DISTANCE_CHANGED",
		LocalPlayer:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(function()
			self:OnPlayerCameraPropertyChange()
		end)
	)

	self._connections:trackConnection(
		"CAMERA_MAX_DISTANCE_CHANGED",
		LocalPlayer:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(function()
			self:OnPlayerCameraPropertyChange()
		end)
	)

	self._connections:trackConnection(
		"SELECTION_MODE_CHANGED",
		GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
			onSelectedObjectChanged() -- inferred equivalent call
		end)
	)

	self:OnPlayerCameraPropertyChange()
end

function BaseCamera:OnCharacterAdded(_)
	self.resetCameraAngle = self.resetCameraAngle or self:GetEnabled()
	self.humanoidRootPart = nil
end

function BaseCamera:GetHumanoidRootPart()
	local humanoid = (not self.humanoidRootPart and LocalPlayer.Character and true or false)
		and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		self.humanoidRootPart = humanoid.RootPart
	end

	return self.humanoidRootPart
end

function BaseCamera:GetSubjectCFrame()
	local subjectCFrame = self.lastSubjectCFrame
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return subjectCFrame
	end

	if cameraSubject:IsA("Humanoid") then
		local v = cameraSubject:GetState() == Enum.HumanoidStateType.Dead

		local v2 = cameraSubject.CameraOffset

		if self:GetIsMouseLocked() then
			v2 = Vector3.new()
		end

		local part = cameraSubject.RootPart

		part = v
			and cameraSubject.Parent
			and cameraSubject.Parent:IsA("Model")
			and cameraSubject.Parent:FindFirstChild("Head")
			or part

		if part and part:IsA("BasePart") then
			local v3

			if cameraSubject.RigType == Enum.HumanoidRigType.R15 then
				if cameraSubject.AutomaticScalingEnabled then
					v3 = Vector3.new(0, 1.5, 0)

					local rootPart = cameraSubject.RootPart

					if part == rootPart then
						v3 += Vector3.new(0, (rootPart.Size.Y - 2) / 2, 0)
					end
				else
					v3 = Vector3.new(0, 2, 0)
				end
			else
				v3 = Vector3.new(0, 1.5, 0)
			end

			subjectCFrame = part.CFrame * CFrame.new((v and Vector3.new(0, 0, 0) or v3) + v2)
		end
	elseif cameraSubject:IsA("BasePart") then
		subjectCFrame = cameraSubject.CFrame
	elseif cameraSubject:IsA("Model") then
		if cameraSubject.PrimaryPart then
			subjectCFrame = cameraSubject:GetPrimaryPartCFrame()
		else
			subjectCFrame = CFrame.new()
		end
	end

	if subjectCFrame then
		self.lastSubjectCFrame = subjectCFrame
	end

	return subjectCFrame
end

function BaseCamera.GetSubjectVelocity(_)
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return Vector3.new(0, 0, 0)
	end

	if cameraSubject:IsA("BasePart") then
		return cameraSubject.Velocity
	end

	if cameraSubject:IsA("Humanoid") then
		local rootPart = cameraSubject.RootPart

		if rootPart then
			return rootPart.Velocity
		end
	else
		local primaryPart = cameraSubject:IsA("Model") and cameraSubject.PrimaryPart

		if primaryPart then
			return primaryPart.Velocity
		end
	end

	return Vector3.new(0, 0, 0)
end

function BaseCamera.GetSubjectRotVelocity(_)
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return Vector3.new(0, 0, 0)
	end

	if cameraSubject:IsA("BasePart") then
		return cameraSubject.RotVelocity
	end

	if cameraSubject:IsA("Humanoid") then
		local rootPart = cameraSubject.RootPart

		if rootPart then
			return rootPart.RotVelocity
		end
	else
		local primaryPart = cameraSubject:IsA("Model") and cameraSubject.PrimaryPart

		if primaryPart then
			return primaryPart.RotVelocity
		end
	end

	return Vector3.new(0, 0, 0)
end

function BaseCamera:StepZoom(p: number?)
	local currentSubjectDistance = self.currentSubjectDistance
	local zoomDelta = CameraInput.getZoomDelta(p)

	if math.abs(zoomDelta) > 0 then
		local v

		if zoomDelta > 0 then
			v = math.max(
				currentSubjectDistance + zoomDelta * (currentSubjectDistance * 0.5 + 1),
				self.FIRST_PERSON_DISTANCE_THRESHOLD
			)
		else
			v = math.max((currentSubjectDistance + zoomDelta) / (1 - zoomDelta * 0.5), 0.5)
		end

		self:SetCameraToSubjectDistance(v < self.FIRST_PERSON_DISTANCE_THRESHOLD and 0.5 or v)
	end

	return ZoomController.GetZoomRadius()
end

function BaseCamera:GetSubjectPosition()
	local lastSubjectPosition = self.lastSubjectPosition
	local currentCamera = game.Workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return nil
	end

	if cameraSubject:IsA("Humanoid") then
		local v = cameraSubject:GetState() == Enum.HumanoidStateType.Dead

		local v2 = cameraSubject.CameraOffset

		if self:GetIsMouseLocked() then
			v2 = Vector3.new()
		end

		local part = cameraSubject.RootPart

		part = v
			and cameraSubject.Parent
			and cameraSubject.Parent:IsA("Model")
			and cameraSubject.Parent:FindFirstChild("Head")
			or part

		if part and part:IsA("BasePart") then
			local v3

			if cameraSubject.RigType == Enum.HumanoidRigType.R15 then
				if cameraSubject.AutomaticScalingEnabled then
					v3 = Vector3.new(0, 1.5, 0)

					if part == cameraSubject.RootPart then
						v3 += Vector3.new(0, cameraSubject.RootPart.Size.Y / 2 - 1, 0)
					end
				else
					v3 = Vector3.new(0, 2, 0)
				end
			else
				v3 = Vector3.new(0, 1.5, 0)
			end

			lastSubjectPosition = part.CFrame.Position + part.CFrame:vectorToWorldSpace((v and Vector3.new(0, 0, 0) or v3) + v2)
		end
	elseif cameraSubject:IsA("VehicleSeat") then
		lastSubjectPosition = cameraSubject.CFrame.Position + cameraSubject.CFrame:vectorToWorldSpace(Vector3.new(0, 5, 0))
	elseif cameraSubject:IsA("SkateboardPlatform") then
		lastSubjectPosition = cameraSubject.CFrame.Position + Vector3.new(0, 5, 0)
	elseif cameraSubject:IsA("BasePart") then
		lastSubjectPosition = cameraSubject.CFrame.Position
	elseif cameraSubject:IsA("Model") then
		if cameraSubject.PrimaryPart then
			lastSubjectPosition = cameraSubject:GetPrimaryPartCFrame().Position
		else
			lastSubjectPosition = cameraSubject:GetModelCFrame().Position
		end
	end

	self.lastSubject = cameraSubject
	self.lastSubjectPosition = lastSubjectPosition

	return lastSubjectPosition
end

function BaseCamera:OnCurrentCameraChanged()
	if self.cameraSubjectChangedConn then
		self.cameraSubjectChangedConn:Disconnect()
		self.cameraSubjectChangedConn = nil
	end

	local currentCamera = game.Workspace.CurrentCamera

	if currentCamera then
		self.cameraSubjectChangedConn = currentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
			self:OnNewCameraSubject()
		end)
		self:OnNewCameraSubject()
	end
end

function BaseCamera:OnPlayerCameraPropertyChange()
	self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera.InputTranslationToCameraAngleChange(_, p, p2)
	return p * p2
end

function BaseCamera:GamepadZoomPress()
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()

	local v = LocalPlayer.CameraMaxZoomDistance

	for i = #self.gamepadZoomLevels, 1, -1 do
		local v2 = self.gamepadZoomLevels[i]

		if v < v2 then
			continue
		end

		if v2 < LocalPlayer.CameraMinZoomDistance then
			v2 = LocalPlayer.CameraMinZoomDistance

			if v == v2 then
				break
			end
		end

		if v2 + (v - v2) / 2 < cameraToSubjectDistance then
			self:SetCameraToSubjectDistance(v2)
			return
		end

		v = v2
	end

	self:SetCameraToSubjectDistance(self.gamepadZoomLevels[#self.gamepadZoomLevels])
end

function BaseCamera:Enable(enabled: boolean)
	if self.enabled ~= enabled then
		self.enabled = enabled

		self:OnEnabledChanged()
	end
end

function BaseCamera:OnEnabledChanged()
	if self.enabled then
		self:_setUpConfigurations()

		CameraInput.setInputEnabled(true)

		cameraGamepadZoomAction.Enabled = true

		if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
			self.currentSubjectDistance = 0.5

			if not self.inFirstPerson then
				self:EnterFirstPerson()
			end
		end

		if self.cameraChangedConn then
			self.cameraChangedConn:Disconnect()
			self.cameraChangedConn = nil
		end

		self.cameraChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			self:OnCurrentCameraChanged()
		end)
		self:OnCurrentCameraChanged()
	else
		self._connections:disconnectAll()

		CameraInput.setInputEnabled(false)

		cameraGamepadZoomAction.Enabled = false

		self:Cleanup()
	end
end

function BaseCamera:GetEnabled()
	return self.enabled
end

function BaseCamera:Cleanup()
	if self.subjectStateChangedConn then
		self.subjectStateChangedConn:Disconnect()
		self.subjectStateChangedConn = nil
	end

	if self.cameraChangedConn then
		self.cameraChangedConn:Disconnect()
		self.cameraChangedConn = nil
	end

	self.lastCameraTransform = nil
	self.lastSubjectCFrame = nil

	CameraUtils.restoreMouseBehavior()
end

function BaseCamera:UpdateMouseBehavior()
	local v = UserGameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove

	if self.isCameraToggle and v == false then
		CameraUI.setCameraModeToastEnabled(true)
		CameraInput.enableCameraToggleInput()
		CameraToggleStateController(self.inFirstPerson)
	else
		CameraUI.setCameraModeToastEnabled(false)
		CameraInput.disableCameraToggleInput()

		if self.inFirstPerson or self.inMouseLockedMode then
			CameraUtils.setRotationTypeOverride(Enum.RotationType.CameraRelative)
			CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
		else
			CameraUtils.restoreRotationType()

			if CameraInput.getPanActivated() then
				CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCurrentPosition)
			else
				CameraUtils.restoreMouseBehavior()
			end
		end
	end
end

function BaseCamera:UpdateForDistancePropertyChange()
	self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera:SetCameraToSubjectDistance(value: number)
	local currentSubjectDistance = self.currentSubjectDistance

	if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
		self.currentSubjectDistance = 0.5

		if not self.inFirstPerson then
			self:EnterFirstPerson()
		end
	else
		local currentSubjectDistance2 = math.clamp(
			value,
			LocalPlayer.CameraMinZoomDistance,
			LocalPlayer.CameraMaxZoomDistance
		)

		if currentSubjectDistance2 < 1 then
			self.currentSubjectDistance = 0.5

			if not self.inFirstPerson then
				self:EnterFirstPerson()
			end
		else
			self.currentSubjectDistance = currentSubjectDistance2

			if self.inFirstPerson then
				self:LeaveFirstPerson()
			end
		end
	end

	ZoomController.SetZoomParameters(self.currentSubjectDistance, (math.sign(value - currentSubjectDistance)))

	return self.currentSubjectDistance
end

function BaseCamera:SetCameraType(cameraType)
	self.cameraType = cameraType
end

function BaseCamera.GetCameraType(p)
	return p.cameraType
end

function BaseCamera:SetCameraMovementMode(cameraMovementMode)
	self.cameraMovementMode = cameraMovementMode
end

function BaseCamera.GetCameraMovementMode(p)
	return p.cameraMovementMode
end

function BaseCamera:SetIsMouseLocked(inMouseLockedMode: boolean)
	self.inMouseLockedMode = inMouseLockedMode
end

function BaseCamera:GetIsMouseLocked()
	return self.inMouseLockedMode
end

function BaseCamera:SetMouseLockOffset(mouseLockOffset)
	self.mouseLockOffset = mouseLockOffset
end

function BaseCamera.GetMouseLockOffset(p)
	return p.mouseLockOffset
end

function BaseCamera.InFirstPerson(p)
	return p.inFirstPerson
end

function BaseCamera:EnterFirstPerson()
	self.inFirstPerson = true
	self:UpdateMouseBehavior()
end

function BaseCamera:LeaveFirstPerson()
	self.inFirstPerson = false
	self:UpdateMouseBehavior()
end

function BaseCamera:GetCameraToSubjectDistance()
	return self.currentSubjectDistance
end

function BaseCamera.GetMeasuredDistanceToFocus(_)
	local currentCamera = game.Workspace.CurrentCamera

	if currentCamera then
		return (currentCamera.CoordinateFrame.Position - currentCamera.Focus.Position).magnitude
	end

	return nil
end

function BaseCamera:GetCameraLookVector()
	return game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CFrame.LookVector or Vector3.new(0, 0, 1)
end

function BaseCamera:CalculateNewLookCFrameFromArg(vector3: Vector3?, vector2: Vector2)
	local v = vector3 or self:GetCameraLookVector()
	local v2 = math.asin(v.Y)
	local v3 = math.clamp(vector2.Y, v2 + -1.3962634015954636, v2 + 1.3962634015954636)
	local vector2_2 = Vector2.new(vector2.X, v3)
	local cframe = CFrame.new(Vector3.new(0, 0, 0), v)
	return CFrame.Angles(0, -vector2_2.X, 0) * cframe * CFrame.Angles(-vector2_2.Y, 0, 0)
end

function BaseCamera:CalculateNewLookVectorFromArg(vector3: Vector3?, vector2: Vector2)
	return self:CalculateNewLookCFrameFromArg(vector3, vector2).LookVector
end

function BaseCamera:CalculateNewLookVectorVRFromArg(vector2: Vector2)
	local unit = ((self:GetSubjectPosition() - game.Workspace.CurrentCamera.CFrame.Position) * Vector3.new(1, 0, 1)).unit
	local vector2_2 = Vector2.new(vector2.X, 0)
	local cframe = CFrame.new(Vector3.new(0, 0, 0), unit)
	return ((CFrame.Angles(0, -vector2_2.X, 0) * cframe * CFrame.Angles(-vector2_2.Y, 0, 0)).LookVector * Vector3.new(1, 0, 1)).unit
end

function BaseCamera.GetHumanoid(p)
	local character = LocalPlayer and LocalPlayer.Character

	if not character then
		return nil
	end

	local v = p.humanoidCache[LocalPlayer]

	if v and v.Parent == character then
		return v
	end

	p.humanoidCache[LocalPlayer] = nil
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		p.humanoidCache[LocalPlayer] = humanoid
	end

	return humanoid
end

function BaseCamera:OnNewCameraSubject()
	if self.subjectStateChangedConn then
		self.subjectStateChangedConn:Disconnect()
		self.subjectStateChangedConn = nil
	end
end

function BaseCamera.IsInFirstPerson(p)
	return p.inFirstPerson
end

function BaseCamera.Update(_, _)
	error("BaseCamera:Update() This is a virtual function that should never be getting called.", 2)
end

function BaseCamera.GetCameraHeight(p)
	if VRService.VREnabled and not p.inFirstPerson then
		return 0.25881904510252074 * p.currentSubjectDistance
	end

	return 0
end

return BaseCamera