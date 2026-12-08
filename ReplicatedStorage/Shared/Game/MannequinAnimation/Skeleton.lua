local Skeleton = {}
Skeleton.__index = Skeleton

local function newJoint(instance)
	local attachment0 = instance.Attachment0
	local attachment1 = instance.Attachment1
	local parent = attachment0.Parent
	local parent2 = attachment1.Parent
	local torqueLever = instance:GetAttribute("TorqueLever")
	return {
		name = instance.Name,
		constraint = instance,
		parent = parent,
		child = parent2,
		parentName = parent.Name,
		childName = parent2.Name,
		a0 = attachment0.CFrame,
		a0inv = attachment0.CFrame:Inverse(),
		a1 = attachment1.CFrame,
		a1inv = attachment1.CFrame:Inverse(),
		k = CFrame.identity,
		kinv = CFrame.identity,
		lever = typeof(torqueLever) ~= "number" and 0 or torqueLever
	}
end

function Skeleton.new(folder, root)
	local animationConstraints = {}

	for _, animationConstraint in folder:GetDescendants() do
		if
			animationConstraint:IsA("AnimationConstraint")
			and animationConstraint.Attachment0
			and animationConstraint.Attachment1
		then
			table.insert(animationConstraints, animationConstraint)
		end
	end

	local object = setmetatable({}, Skeleton)
	object.model = folder
	object.root = root
	object.joints = {}
	object.byName = {}
	local rootsByName = { [root.Name] = root }
	object.parts = rootsByName
	local identitiesByName = { [root.Name] = CFrame.identity }
	object.rest = identitiesByName

	local children = { root }

	while #children > 0 do
		local v = table.remove(children, 1)

		for i = #animationConstraints, 1, -1 do
			local constraint = animationConstraints[i]

			if constraint.Attachment0.Parent ~= v then
				continue
			end

			table.remove(animationConstraints, i)
			local rootJoint = newJoint(constraint)
			local v2 = object.rest[rootJoint.parentName] * rootJoint.a0
			rootJoint.k = v2.Rotation
			rootJoint.kinv = rootJoint.k:Inverse()
			object.rest[rootJoint.childName] = v2 * rootJoint.a1inv
			object.parts[rootJoint.childName] = rootJoint.child
			object.byName[rootJoint.name] = rootJoint

			if v == root then
				object.rootJoint = rootJoint
				object.pelvisName = rootJoint.childName
			else
				table.insert(object.joints, rootJoint)
			end

			table.insert(children, rootJoint.child)
		end
	end

	assert(object.rootJoint, "Skeleton: no AnimationConstraint starts at the Root part")

	object.restRot = {}
	object.restRotInv = {}

	for k, v in object.rest do
		object.restRot[k] = v.Rotation
		object.restRotInv[k] = v.Rotation:Inverse()
	end

	return object
end

function Skeleton.restPivot(p, p2: string)
	local v = p.byName[p2]
	return (p.rest[v.parentName] * v.a0).Position
end

function Skeleton.toTransform(p, cframe: CFrame)
	return p.kinv * cframe * p.k
end

function Skeleton.pelvisFrom(p, position: Vector3, cframe: CFrame)
	return CFrame.new(position) * cframe * p.restRot[p.pelvisName]
end

function Skeleton.boneOf(p, p2: string, cframe: CFrame)
	return cframe.Rotation * p.restRotInv[p2]
end

function Skeleton.solve(p, p2)
	local result = { [p.pelvisName] = p2.pelvis }

	for _, joint in p.joints do
		local v = p2.q[joint.name]
		local v2

		if v then
			v2 = joint.kinv * v * joint.k
		else
			v2 = CFrame.identity
		end

		result[joint.childName] = result[joint.parentName] * joint.a0 * v2 * joint.a1inv
	end

	return result
end

function Skeleton.bones(data, p)
	local result = {
		[data.pelvisName] = p.pelvis.Rotation * data.restRotInv[data.pelvisName]
	}

	for _, joint in data.joints do
		result[joint.childName] = result[joint.parentName] * (p.q[joint.name] or CFrame.identity)
	end

	return result
end

function Skeleton.apply(data, p, cframe: CFrame?)
	local rootJoint = data.rootJoint
	local cframe2 = cframe or data.root.CFrame
	rootJoint.constraint.Transform = rootJoint.a0inv * cframe2:Inverse() * p.pelvis * rootJoint.a1

	for _, joint in data.joints do
		local v = p.q[joint.name]
		local constraint = joint.constraint
		local transform

		if v then
			transform = joint.kinv * v * joint.k
		else
			transform = CFrame.identity
		end

		constraint.Transform = transform
	end
end

function Skeleton.applyRoot(p, cframe: CFrame, cframe2: CFrame)
	local rootJoint = p.rootJoint
	rootJoint.constraint.Transform = rootJoint.a0inv * cframe2:Inverse() * cframe * rootJoint.a1
end

function Skeleton.read(data)
	local v = {}

	for k, part in data.parts do
		v[k] = part.CFrame.Rotation * data.restRotInv[k]
	end

	local v2 = {}

	for _, joint in data.joints do
		v2[joint.name] = v[joint.parentName]:Inverse() * v[joint.childName]
	end

	return { pelvis = data.parts[data.pelvisName].CFrame, q = v2 }
end

function Skeleton.lerp(p, p2, p3: number, cframe: CFrame)
	local inverse = cframe:Inverse()
	local v = {}

	for k, v2 in p2.q do
		local v3 = p.q[k]

		if v3 then
			v2 = v3:Lerp(v2, p3)
		end

		v[k] = v2
	end

	return {
		pelvis = cframe * (inverse * p.pelvis):Lerp(inverse * p2.pelvis, p3),
		q = v
	}
end

return Skeleton