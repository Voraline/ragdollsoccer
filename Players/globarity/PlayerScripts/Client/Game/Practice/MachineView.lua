local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local v = {}

local function yawToward(pointToWorldSpace: Vector3, position: Vector3) -- 1 equivalent call inferred from this helper
	local vector3 = Vector3.new(position.X - pointToWorldSpace.X, 0, position.Z - pointToWorldSpace.Z)

	if vector3.Magnitude < 0.5 then
		return nil
	end

	return (math.atan2(-vector3.X, -vector3.Z))
end

local function angleDiff(p: number, yaw: number) -- 1 equivalent call inferred from this helper
	return (p - yaw + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

local function add(model)
	if v[model] then
		return
	end

	local root = model:WaitForChild("Root", 10)
	local head = model:WaitForChild("Head", 10)
	local swivel = head and head:WaitForChild("Swivel", 10)

	if not (root and root:IsA("BasePart") and head and head:IsA("Model") and swivel and swivel:IsA("BasePart")) then
		return
	end

	local headWheel = head:FindFirstChild("HeadWheel")
	local mouth = swivel:FindFirstChild("Mouth")
	local v2 = {
		model = model,
		root = root,
		head = head,
		swivel = swivel,
		rest = root.CFrame:PointToObjectSpace(swivel.Position),
		wheel = 0,
		wheelRest = 0,
		mouth = 0,
		puff = nil,
		sound = nil,
		yaw = nil,
		shots = 0,
		shotAt = -1e999,
		launched = true,
		keeper = 0,
		spin = 4,
		wheelAngle = 0
	}
	local wheel

	if headWheel and headWheel:IsA("BasePart") then
		wheel = headWheel
	end

	v2.wheel = wheel
	local wheelRest

	if headWheel and headWheel:IsA("BasePart") then
		wheelRest = swivel.CFrame:ToObjectSpace(headWheel.CFrame)
	end

	v2.wheelRest = wheelRest

	if not (mouth and mouth:IsA("Attachment")) then
		mouth = nil
	end

	v2.mouth = mouth

	v2.shots = model:GetAttribute("MachineShots") or 0

	v2.keeper = model.Name == "KeeperMachine"

	if v2.mouth then
		local puff = Instance.new("ParticleEmitter")
		puff.Name = "Puff"
		puff.Texture = "rbxasset://textures/particles/smoke_main.dds"
		puff.Enabled = false
		puff.EmissionDirection = Enum.NormalId.Front
		puff.Color = ColorSequence.new(Color3.fromRGB(235, 232, 225))
		puff.LightEmission = 0.1
		puff.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(0.3, 0.7),
			NumberSequenceKeypoint.new(1, 1)
		})

		puff.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 2.2) })
		puff.Lifetime = NumberRange.new(0.35, 0.7)
		puff.Speed = NumberRange.new(5, 11)
		puff.SpreadAngle = Vector2.new(22, 22)
		puff.Drag = 6
		puff.RotSpeed = NumberRange.new(-90, 90)
		puff.Rotation = NumberRange.new(0, 360)
		puff.Parent = v2.mouth
		v2.puff = puff
		local thump = Instance.new("Sound")
		thump.Name = "Thump"
		thump.SoundId = "rbxassetid://9119329104"
		thump.Volume = 1.4
		thump.PlaybackSpeed = 0.72
		thump.RollOffMode = Enum.RollOffMode.InverseTapered
		thump.RollOffMinDistance = 15
		thump.RollOffMaxDistance = 200
		thump.Parent = v2.mouth
		v2.sound = thump
	end

	v[model] = v2
	model:GetAttributeChangedSignal("MachineShots"):Connect(function()
		local machineShots = model:GetAttribute("MachineShots") or 0

		if v2.shots < machineShots then
			v2.shotAt = os.clock()
			v2.launched = false
		end

		v2.shots = machineShots
	end)
end

local function launch(state) -- 1 equivalent call inferred from this helper
	state.launched = true
	state.spin = 70

	if state.puff then
		state.puff:Emit(12)
	end

	local sound = state.sound

	if sound then
		sound.TimePosition = 0.1
		sound:Play()
	end
end

local function step(p: number)
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local now = os.clock()

	for k, v2 in v do
		if k.Parent and v2.root.Parent then
			local cframe = v2.root.CFrame
			local pointToWorldSpace = cframe:PointToWorldSpace(v2.rest)
			local v3

			if now - v2.shotAt < 1.2 or v2.keeper then
				v3 = k:GetAttribute("MachineAim")

				if type(v3) ~= "number" then
					v3 = nil
				end
			end

			if not v3 and characterRoot and characterRoot:IsA("BasePart") then
				v3 = yawToward(pointToWorldSpace, characterRoot.Position) -- inferred equivalent call
			end

			if not v2.yaw then
				local _, v4 = cframe:ToEulerAnglesYXZ()
				v2.yaw = v3 or v4
			end

			local yaw = v2.yaw

			if v3 then
				local v4 = angleDiff(v3, yaw) -- inferred equivalent call
				local v5 = math.clamp(v4 * (1 - math.exp(p * -6)), p * -7, p * 7)

				if now - v2.shotAt < 0.45 then
					v5 = v4 * (1 - math.exp(p * -18))
				end

				yaw += v5
				v2.yaw = yaw
			end

			if not v2.launched and now - v2.shotAt >= 0.45 then
				launch(v2) -- inferred equivalent call
			end

			local v4 = now - v2.shotAt - 0.45
			local v5

			if v4 >= 0 and v4 < 0.3 then
				local v6 = v4 / 0.3
				v5 = 0.22 * (1 - v6) * (1 - v6)
			else
				v5 = 0
			end

			local v6 = CFrame.new(pointToWorldSpace) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, v5)
			v2.head:PivotTo(v6)

			v2.spin = (v2.spin - 4) * math.exp(p * -1.6) + 4
			v2.wheelAngle = (v2.wheelAngle + v2.spin * p) % 6.283185307179586
			local wheel = v2.wheel
			local wheelRest = v2.wheelRest

			if wheel and wheelRest then
				wheel.CFrame = v2.swivel.CFrame * wheelRest * CFrame.Angles(v2.wheelAngle, 0, 0)
			end
		else
			v[k] = nil
		end
	end
end

return {
	start = function(instance)
		for _, model in instance:GetChildren() do
			if model:IsA("Model") and (model.Name == "PassMachine" or model.Name == "KeeperMachine") then
				task.spawn(add, model)
			end
		end

		instance.ChildAdded:Connect(function(model)
			if model:IsA("Model") and (model.Name == "PassMachine" or model.Name == "KeeperMachine") then
				add(model)
			end
		end)
		RunService.RenderStepped:Connect(step)
	end
}