local RunService = game:GetService("RunService")

local ViewModel = {}
ViewModel.__index = ViewModel

function ViewModel.new(instance, p)
	local object = setmetatable({}, ViewModel)

	object.Camera = workspace.CurrentCamera
	object.Offset = p or CFrame.new(0, 0, -5)

	object.Object = instance:Clone()
	object.Object.Parent = object.Camera

	if not object.Object.PrimaryPart then
		object.Object.PrimaryPart = object.Object:FindFirstChild("HumanoidRootPart")
			or object.Object:FindFirstChildWhichIsA("BasePart")
	end

	for _, part in ipairs(object.Object:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
	end

	object.Time = 0

	object.AnimState = {
		Spin = nil,
		SpinReturn = nil,
		Scale = nil,
		ModelScale = nil,
		Position = nil,
		DetachedPosition = nil,
		Shake = nil,
		Lid = nil
	}

	object.LastSpinAngle = 0

	object._PrimaryOffsetFromPivot = nil

	if object.Object.PrimaryPart then
		object._PrimaryOffsetFromPivot = object.Object:GetPivot():ToObjectSpace(object.Object.PrimaryPart.CFrame)
	end

	object.Connection = RunService.RenderStepped:Connect(function(dt)
		object:Update(dt)
	end)

	return object
end

function ViewModel.spinModel(p, value, value2, duration, value3)
	p.AnimState.SpinReturn = nil
	p.AnimState.Spin = {
		Speed = value or 0,
		RampUp = value2 or 0,
		Duration = duration,
		RampDown = value3 or 0,
		Elapsed = 0,
		State = "rampup",
		Angle = p.AnimState.Spin and p.AnimState.Spin.Angle or 0
	}
end

function ViewModel.stopModelSpin(p, p2)
	local spin = p.AnimState.Spin

	if not spin then
		return
	end

	spin.RampDown = p2 or spin.RampDown
	spin.State = "rampdown"
	spin.Elapsed = 0
end

function ViewModel.returnSpinToAngle(p, value, value2)
	local start = p.LastSpinAngle

	if p.AnimState.Spin then
		start = p.AnimState.Spin.Angle or start
		p.AnimState.Spin = nil
	end

	p.AnimState.SpinReturn = {
		Start = start,
		Target = math.rad(value or 0),
		Duration = value2 or 0.15,
		Elapsed = 0
	}
end

function ViewModel.scaleBreathing(p, value, value2)
	p.AnimState.Scale = {
		Amplitude = value or 0,
		Frequency = value2 or 1
	}
end

function ViewModel.stopScale(p)
	p.AnimState.Scale = nil
end

function ViewModel.tweenModelScale(p, target, value)
	p.AnimState.ModelScale = {
		Start = p.Object:GetScale(),
		Target = target,
		Duration = value or 0.5,
		Elapsed = 0
	}
end

function ViewModel.moveToOffset(p, target, value)
	p.AnimState.Position = {
		Target = target,
		Speed = value or 5
	}
end

function ViewModel:detachFromCamera()
	self.DetachedBaseCFrame = self.Camera.CFrame * self.Offset
end

function ViewModel:moveDetachedBy(position: Vector3, value)
	if not self.DetachedBaseCFrame then
		self:detachFromCamera()
	end

	self.AnimState.DetachedPosition = {
		Target = self.DetachedBaseCFrame * CFrame.new(position),
		Speed = value or 5
	}
end

function ViewModel.shake(p, value, value2, value3)
	p.AnimState.Shake = {
		Amount = value or 8,
		TiltDuration = value2 or 0.15,
		WaitDuration = value3 or 1,
		Elapsed = 0,
		Phase = "tiltLeft"
	}
end

function ViewModel.openLid(p, childName, value, value2)
	local folder = p.Object:FindFirstChild(childName)

	if not folder then
		warn("[ViewModel] openLid: could not find sub-model:", childName)
		return
	end

	local topContainer = folder:FindFirstChild("TopContainer")

	if not topContainer then
		warn("[ViewModel] openLid: could not find TopContainer inside", childName)
		return
	end

	local cframe = p.Object.PrimaryPart.CFrame

	local pivot = topContainer:GetPivot()
	local objectSpace = cframe:ToObjectSpace((CFrame.fromMatrix(
		pivot.Position,
		topContainer.CFrame.XVector,
		topContainer.CFrame.YVector,
		topContainer.CFrame.ZVector
	)))

	local partLocalCFs = {}

	for _, part in ipairs(folder:GetDescendants()) do
		if part:IsA("BasePart") then
			partLocalCFs[part] = cframe:ToObjectSpace(part.CFrame)
		end
	end

	p.AnimState.Lid = {
		HingeLocalCF = objectSpace,
		PartLocalCFs = partLocalCFs,
		OpenAngle = math.rad(value or 120),
		Duration = value2 or 1,
		Elapsed = 0
	}
end

function ViewModel:Update(p)
	if not self.Object then
		return
	end

	self.Time += p

	local cframe = self.Camera.CFrame
	local _offset = self.Offset

	local position = self.AnimState.Position

	if position then
		self.Offset = self.Offset:Lerp(position.Target, p * position.Speed)
	end

	local detachedPosition = self.AnimState.DetachedPosition

	if detachedPosition and self.DetachedBaseCFrame then
		self.DetachedBaseCFrame = self.DetachedBaseCFrame:Lerp(detachedPosition.Target, p * detachedPosition.Speed)
	end

	local spin = self.AnimState.Spin
	local v = 0

	if spin then
		spin.Elapsed += p

		local speed = spin.Speed

		if spin.State == "rampup" and spin.RampUp > 0 then
			local v2 = math.clamp(spin.Elapsed / spin.RampUp, 0, 1)
			v = speed * v2

			if v2 >= 1 then
				spin.State = "sustain"
				spin.Elapsed = 0
			end
		elseif spin.State == "sustain" then
			if spin.Duration and spin.Elapsed >= spin.Duration then
				spin.State = "rampdown"
				spin.Elapsed = 0
			end

			v = speed
		elseif spin.State == "rampdown" then
			local v2 = 1 - math.clamp(spin.Elapsed / math.max(spin.RampDown, 0.001), 0, 1)

			v = speed * v2

			if v2 <= 0 then
				self.LastSpinAngle = spin.Angle or 0
				self.AnimState.Spin = nil
			end
		end

		spin.Angle = (spin.Angle or 0) + math.rad(v * p)
	end

	local spinReturn = self.AnimState.SpinReturn

	if spinReturn then
		spinReturn.Elapsed = math.min(spinReturn.Elapsed + p, spinReturn.Duration)
		local v2 = 1 - (1 - spinReturn.Elapsed / spinReturn.Duration) ^ 3
		self.LastSpinAngle = spinReturn.Start + (spinReturn.Target - spinReturn.Start) * v2

		if spinReturn.Elapsed >= spinReturn.Duration then
			self.LastSpinAngle = spinReturn.Target
			self.AnimState.SpinReturn = nil
		end
	end

	local scale = self.AnimState.Scale
	local cframe2 = CFrame.new()

	if scale then
		local amplitude = scale.Amplitude
		local frequency = scale.Frequency

		local v2 = math.sin(self.Time * frequency * 2 * 3.141592653589793) * amplitude
		cframe2 = CFrame.new(v2, v2, v2)
	end

	local modelScale = self.AnimState.ModelScale

	if modelScale then
		modelScale.Elapsed = math.min(modelScale.Elapsed + p, modelScale.Duration)
		local v2 = 1 - (1 - modelScale.Elapsed / modelScale.Duration) ^ 3
		local v3 = modelScale.Start + (modelScale.Target - modelScale.Start) * v2
		self.Object:ScaleTo((math.max(v3, 0.0001)))

		if self.Object.PrimaryPart then
			self._PrimaryOffsetFromPivot = self.Object:GetPivot():ToObjectSpace(self.Object.PrimaryPart.CFrame)
		end

		if modelScale.Elapsed >= modelScale.Duration then
			self.AnimState.ModelScale = nil
		end
	end

	local v2

	if spin then
		v2 = spin.Angle or 0
	else
		v2 = self.LastSpinAngle
	end

	local cframe3 = CFrame.Angles(0, v2, 0)

	local cframe4 = CFrame.new()
	local shake = self.AnimState.Shake

	if shake then
		shake.Elapsed += p
		local tiltDuration = shake.TiltDuration
		local waitDuration = shake.WaitDuration
		local v3 = 0

		if shake.Phase == "tiltLeft" then
			local v4 = math.clamp(shake.Elapsed / tiltDuration, 0, 1)
			v3 = -math.rad(shake.Amount) * v4

			if v4 >= 1 then
				shake.Phase = "backFromLeft"
				shake.Elapsed = 0
			end
		elseif shake.Phase == "backFromLeft" then
			local v4 = math.clamp(shake.Elapsed / tiltDuration, 0, 1)
			v3 = -math.rad(shake.Amount) * (1 - v4)

			if v4 >= 1 then
				shake.Phase = "wait"
				shake.Elapsed = 0
			end
		elseif shake.Phase == "wait" then
			v3 = 0

			if waitDuration <= shake.Elapsed then
				shake.Phase = "tiltRight"
				shake.Elapsed = 0
			end
		elseif shake.Phase == "tiltRight" then
			local v4 = math.clamp(shake.Elapsed / tiltDuration, 0, 1)
			v3 = math.rad(shake.Amount) * v4

			if v4 >= 1 then
				shake.Phase = "backFromRight"
				shake.Elapsed = 0
			end
		elseif shake.Phase == "backFromRight" then
			local v4 = math.clamp(shake.Elapsed / tiltDuration, 0, 1)
			v3 = math.rad(shake.Amount) * (1 - v4)

			if v4 >= 1 then
				self.AnimState.Shake = nil
			end
		end

		cframe4 = CFrame.Angles(0, 0, v3)
	end

	local primaryPart = self.Object.PrimaryPart

	if primaryPart then
		local v3 = (self.DetachedBaseCFrame or cframe * self.Offset) * cframe4 * cframe3 * cframe2

		local primaryOffsetFromPivot = self._PrimaryOffsetFromPivot

		if primaryOffsetFromPivot then
			self.Object:PivotTo(v3 * primaryOffsetFromPivot:Inverse())
		else
			self.Object:SetPrimaryPartCFrame(v3)
		end
	end

	local lid = self.AnimState.Lid

	if lid and primaryPart then
		lid.Elapsed = math.min(lid.Elapsed + p, lid.Duration)
		local v3 = 1 - (1 - lid.Elapsed / lid.Duration) ^ 3
		local v4 = lid.OpenAngle * v3

		local cframe5 = primaryPart.CFrame

		local v5 = lid.HingeLocalCF * CFrame.Angles(v4, 0, 0) * lid.HingeLocalCF:Inverse()

		for k, partLocalCF in pairs(lid.PartLocalCFs) do
			if k and k.Parent then
				k.CFrame = cframe5 * v5 * partLocalCF
			end
		end

		if lid.Elapsed >= lid.Duration then
			self.AnimState.Lid = nil
		end
	end
end

function ViewModel:Destroy()
	if self.Connection then
		self.Connection:Disconnect()
	end

	if self.Object then
		self.Object:Destroy()
	end

	table.clear(self.AnimState)
end

return ViewModel