local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Component = require(Shared:WaitForChild("Component"))
local Trove = require(Shared:WaitForChild("Trove"))
local NetSim = require(script.Parent:WaitForChild("NetSim"))
local FrameContact = require(script.Parent:WaitForChild("FrameContact"))
local FrameShake = require(script.Parent:WaitForChild("FrameShake"))

local isClient = RunService:IsClient()

local function worldBall()
	for _, part in CollectionService:GetTagged("SoccerBall") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			return part
		end
	end

	return nil
end

local v = Component.new({
	Tag = "SoccerGoalFrame",
	Ancestors = { workspace }
})
v.Driven = false

function v:Construct()
	self.trove = Trove.new()
end

function v:Start()
	local instance = self.Instance
	local model = instance:FindFirstAncestorWhichIsA("Model")
	local v2 = not model and Vector3.new(0, 0, 0) or model:GetBoundingBox().Position
	local goalCFrameFromFrame, v3 = NetSim.goalCFrameFromFrame(instance, v2)
	local sim = NetSim.new(goalCFrameFromFrame, isClient, v3)
	self.sim = sim

	local child = instance.Parent and instance.Parent:FindFirstChild((instance.Name:gsub("_Frame$", "_Colliders")))
	local contact

	if child then
		contact = FrameContact.new(child)
	end

	self.contact = contact
	self.trove:Add(sim, "destroy")

	if sim.parts and #sim.parts > 0 then
		for _, v4 in { false, true } do
			for _, part in sim.parts do
				if (part.Name == "RopeNetLive") == v4 then
					part.Parent = workspace
				end
			end
		end

		local part = instance.Parent and instance.Parent:FindFirstChild(instance:GetAttribute("NetName") or "")

		if part and part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
			self.trove:Add(function()
				part.LocalTransparencyModifier = 0
			end)
		end
	end

	local shake = isClient and FrameShake.new(instance, v2, sim)

	if shake then
		self.shake = shake
		self.trove:Add(shake, "destroy")

		if self.contact then
			function self.contact.onTouched(p, p2, p3, p4, p5, p6)
				shake:hit(p, p2, p3, p4, p5, p6)
			end
		end
	end
end

function v.Stop(p)
	p.trove:Destroy()
end

local function simulatesBall(object): boolean -- 2 equivalent calls inferred from this helper
	if object.Anchored then
		return false
	end

	if isClient then
		return object.ReceiveAge == 0
	end

	return object:GetNetworkOwner() == nil
end

function v.SteppedUpdate(p, p2: number)
	if v.Driven then
		return
	end

	local v2 = worldBall()

	if v2 then
		if p.contact and simulatesBall(v2) then -- inferred equivalent call
			p.contact:step(v2, p2)
		end

		local gravity = v2:GetAttribute("Gravity")
		local sim = p.sim
		local position = v2.Position
		local v3 = v2.Size.X / 2
		local assemblyLinearVelocity = v2.AssemblyLinearVelocity
		local assemblyMass = v2.AssemblyMass

		if type(gravity) ~= "number" then
			gravity = nil
		end

		local v4 = sim:step(p2, position, v3, assemblyLinearVelocity, assemblyMass, gravity)

		if v4 ~= Vector3.new(0, 0, 0) and simulatesBall(v2) then -- inferred equivalent call
			v2:ApplyImpulse(v4)
		end
	else
		p.sim:step(p2, nil, 0)
	end
end

return v