local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Component = require(Shared:WaitForChild("Component"))
local Trove = require(Shared:WaitForChild("Trove"))

local isClient = RunService:IsClient()

local v = Component.new({
	Tag = "SoccerBall",
	Ancestors = { workspace }
})

v.DEFAULTS = {
	Gravity = 46,
	Bounce = 0.7,
	Friction = 0.5,
	RollingResistance = 4.7,
	AirDrag = 1,
	Curve = 1
}

local function attr(instance, attributeName: string) -- 6 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)

	if type(attribute) == "number" then
		return attribute
	end

	return v.DEFAULTS[attributeName]
end

local function newForce(className: string, name: string, ballCenter) -- 3 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	instance.Name = name
	instance.Attachment0 = ballCenter
	instance.RelativeTo = Enum.ActuatorRelativeTo.World

	if instance:IsA("VectorForce") then
		instance.ApplyAtCenterOfMass = true
	end

	instance.Parent = ballCenter.Parent
	return instance
end

function v:Construct()
	self.trove = Trove.new()
	self.params = RaycastParams.new()
	self.params.FilterType = Enum.RaycastFilterType.Exclude
	self.params.FilterDescendantsInstances = { self.Instance }
	self.params.RespectCanCollide = true
end

function v:Start()
	local instance = self.Instance

	if isClient then
		self.gravity = instance:WaitForChild("BallGravity")
		self.air = instance:WaitForChild("BallAir")
		self.spin = instance:WaitForChild("BallSpin")
	else
		for attributeName, v2 in v.DEFAULTS do
			if instance:GetAttribute(attributeName) == nil then
				instance:SetAttribute(attributeName, v2)
			end
		end

		local function applyMaterial() -- 1 equivalent call inferred from this helper
			instance.CustomPhysicalProperties = PhysicalProperties.new(
				instance.CurrentPhysicalProperties.Density,
				math.clamp(attr(instance, "Friction"), 0, 2), -- inferred equivalent call
				math.clamp(attr(instance, "Bounce"), 0, 1), -- inferred equivalent call
				100,
				100
			)
		end

		applyMaterial() -- inferred equivalent call
		self.trove:Connect(instance:GetAttributeChangedSignal("Bounce"), applyMaterial)
		self.trove:Connect(instance:GetAttributeChangedSignal("Friction"), applyMaterial)

		local ballCenter = self.trove:Add(Instance.new("Attachment"))
		ballCenter.Name = "BallCenter"
		ballCenter.Parent = instance
		self.gravity = self.trove:Add(newForce("VectorForce", "BallGravity", ballCenter)) -- inferred equivalent call
		self.air = self.trove:Add(newForce("VectorForce", "BallAir", ballCenter)) -- inferred equivalent call
		self.spin = self.trove:Add(newForce("Torque", "BallSpin", ballCenter)) -- inferred equivalent call
	end
end

function v.Stop(p)
	p.trove:Destroy()
end

function v.SteppedUpdate(data, p: number)
	local instance = data.Instance

	if instance.Anchored then
		return
	end

	if isClient then
		if instance.ReceiveAge ~= 0 then
			return
		end
	elseif instance:GetNetworkOwner() ~= nil then
		return
	end

	local force, force2, torque

	if instance.AssemblyRootPart == instance then
		local assemblyMass = instance.AssemblyMass
		local v2 = instance.Size.X * 0.5
		local assemblyLinearVelocity = instance.AssemblyLinearVelocity
		local assemblyAngularVelocity = instance.AssemblyAngularVelocity
		local magnitude = assemblyLinearVelocity.Magnitude
		local v3 = Vector3.new(0, 0, 0)
		local v4 = Vector3.new(0, 0, 0)

		if magnitude > 0.05 then
			local v5 = magnitude * 0.213

			local v6 = math.clamp((v5 - 9) / 6, 0, 1)
			v3 -= assemblyLinearVelocity * (0.05414681059050548 * (0.45 - v6 * 0.2 * v6 * (3 - v6 * 2)) * attr(instance, "AirDrag") * v5) -- inferred equivalent call

			local vector = assemblyAngularVelocity - assemblyLinearVelocity * (assemblyAngularVelocity:Dot(assemblyLinearVelocity) / (magnitude * magnitude))
			local magnitude2 = vector.Magnitude

			if magnitude2 > 0.001 then
				local v7 = math.min(110 / 213 * magnitude2 / magnitude, 0.3) * attr(instance, "Curve") -- inferred equivalent call
				v3 += vector:Cross(assemblyLinearVelocity) * (0.05414681059050548 * v7 * v5 / magnitude2)
			end
		end

		data.params.CollisionGroup = instance.CollisionGroup
		local raycastResult = workspace:Raycast(instance.Position, Vector3.new(0, -(v2 + 0.15), 0), data.params)

		if raycastResult and assemblyLinearVelocity:Dot(raycastResult.Normal) < 2 then
			local v5 = attr(instance, "RollingResistance") -- inferred equivalent call
			local v6 = assemblyLinearVelocity - raycastResult.Normal * assemblyLinearVelocity:Dot(raycastResult.Normal)
			local magnitude2 = v6.Magnitude

			if magnitude2 > 0.001 then
				v3 -= v6 * (math.min(v5, magnitude2 / p) / magnitude2)
			end

			local magnitude3 = assemblyAngularVelocity.Magnitude

			if magnitude3 > 0.001 then
				v4 -= assemblyAngularVelocity * (math.min(v5 / v2, magnitude3 / p) / magnitude3)
			end
		else
			v4 -= assemblyAngularVelocity * 0.15
		end

		local gravity = workspace.Gravity
		force = Vector3.new(0, assemblyMass * (gravity - attr(instance, "Gravity")), 0) -- inferred equivalent call
		force2 = v3 * assemblyMass
		torque = v4 * (0.4 * assemblyMass * v2 * v2)
	else
		force = Vector3.new(0, 0, 0)
		force2 = Vector3.new(0, 0, 0)
		torque = Vector3.new(0, 0, 0)
	end

	if data.gravity.Force ~= force then
		data.gravity.Force = force
	end

	if data.air.Force ~= force2 then
		data.air.Force = force2
	end

	if data.spin.Torque ~= torque then
		data.spin.Torque = torque
	end
end

return v