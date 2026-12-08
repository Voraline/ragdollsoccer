local FrameContact = {}
FrameContact.__index = FrameContact

FrameContact.SUBSTEP = 0.08
FrameContact.LOOKAHEAD = 1 / 48

FrameContact.SEPARATION = 0.01
FrameContact.MIN_SPEED = 2

FrameContact.IS_GOAL_FRAME = true

function FrameContact.new(instance)
	local lo = Vector3.new(1, 1, 1) * 1e999
	local hi = Vector3.new(-1, -1, -1) * 1e999
	local segs = {}

	for _, part in instance:GetChildren() do
		if not (part:IsA("Part") and part.Shape == Enum.PartType.Cylinder and part.CanCollide) then
			continue
		end

		local v = part.CFrame.XVector * (part.Size.X / 2)
		local v2 = part.Position - v
		local v3 = part.Position + v
		local v4 = math.min(part.Size.Y, part.Size.Z) / 2
		table.insert(segs, {
			a = v2,
			ab = v3 - v2,
			len2 = (v3 - v2):Dot(v3 - v2),
			r = v4
		})
		lo = lo:Min(v2 - Vector3.new(1, 1, 1) * v4):Min(v3 - Vector3.new(1, 1, 1) * v4)
		hi = hi:Max(v2 + Vector3.new(1, 1, 1) * v4):Max(v3 + Vector3.new(1, 1, 1) * v4)
	end

	return (setmetatable({ segs = segs, lo = lo, hi = hi }, FrameContact))
end

function FrameContact:gap(vector3: Vector3)
	local v = 1e999
	local v2 = Vector3.new(0, 1, 0)

	for _, seg in self.segs do
		local v3 = not (seg.len2 > 0) and 0 or math.clamp((vector3 - seg.a):Dot(seg.ab) / seg.len2, 0, 1)
		local v4 = vector3 - (seg.a + seg.ab * v3)
		local magnitude = v4.Magnitude

		if not (magnitude - seg.r < v) then
			continue
		end

		v = magnitude - seg.r

		if magnitude > 1e-6 then
			v2 = v4 / magnitude
		else
			v2 = Vector3.new(0, 1, 0)
		end
	end

	return v, v2
end

function FrameContact:sweep(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number)
	local function at(p4) -- 4 equivalent calls inferred from this helper
		return vector3 + vector3_2 * p4 - Vector3.new(0, 1, 0) * (p * 0.5 * p4 * p4)
	end
	local v = p3 + 0.05
	local v2 = at(p2) -- inferred equivalent call

	if
		vector3:Min(v2).X > self.hi.X + v
		or vector3:Max(v2).X < self.lo.X - v
		or vector3:Min(v2).Y > self.hi.Y + v
		or vector3:Max(v2).Y < self.lo.Y - v
		or vector3:Min(v2).Z > self.hi.Z + v
		or vector3:Max(v2).Z < self.lo.Z - v
	then
		return nil
	end

	local gap, v3 = self:gap(vector3)

	if gap <= p3 then
		return 0, vector3 + v3 * (p3 - gap), v3
	end

	local v4 = math.clamp(math.ceil((v2 - vector3).Magnitude / FrameContact.SUBSTEP), 1, 200)
	local v5 = 0

	for i = 1, v4 do
		local v6 = p2 * i / v4

		if self:gap(at(v6)) <= p3 then -- inferred equivalent call
			for _ = 1, 10 do
				local midpoint = (v5 + v6) / 2

				if self:gap(at(midpoint)) <= p3 then -- inferred equivalent call
					v6 = midpoint
				else
					v5 = midpoint
				end
			end

			local v7 = at(v5) -- inferred equivalent call
			local _, v8 = self:gap(v7)
			return v5, v7, v8
		end

		v5 = v6
	end

	return nil
end

function FrameContact.touched(p, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p2, p3: string)
	local onTouched = p.onTouched

	if onTouched then
		onTouched(vector3, vector3_2, vector3_3, vector3_4, p2, p3)
	end
end

local function attr(instance, attributeName: string, p: number) -- 3 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else p
end

function FrameContact:step(instance, p: number): boolean
	if instance.AssemblyRootPart ~= instance then
		return false
	end

	local v = instance.Size.X / 2
	local assemblyLinearVelocity = instance.AssemblyLinearVelocity
	local v2 = attr(instance, "Gravity", workspace.Gravity) -- inferred equivalent call
	local sweep, v3, v4 = self:sweep(
		instance.Position,
		assemblyLinearVelocity,
		v2,
		math.max(p * 1.25, FrameContact.LOOKAHEAD),
		v
	)

	if not sweep then
		return false
	end

	local vector = assemblyLinearVelocity - Vector3.new(0, 1, 0) * (v2 * sweep)
	local dot = vector:Dot(v4)

	if -math.max(FrameContact.MIN_SPEED, v2 * 3 * p) < dot then
		return false
	end

	local currentPhysicalProperties = instance.CurrentPhysicalProperties
	local v5 = math.clamp(attr(instance, "Bounce", currentPhysicalProperties.Elasticity), 0, 1) -- inferred equivalent call
	local v6 = math.max(attr(instance, "Friction", currentPhysicalProperties.Friction), 0) -- inferred equivalent call
	local assemblyAngularVelocity = instance.AssemblyAngularVelocity

	local v7 = -(v5 + 1) * dot

	local v8 = -(vector - v4 * dot + assemblyAngularVelocity:Cross(-v4 * v)) / 3.5
	local v9 = v6 * v7

	if v9 < v8.Magnitude then
		v8 = v8.Unit * v9
	end

	instance.CFrame = CFrame.new(v3 + v4 * FrameContact.SEPARATION) * instance.CFrame.Rotation
	instance.AssemblyLinearVelocity = vector + v4 * v7 + v8
	instance.AssemblyAngularVelocity = assemblyAngularVelocity + (-v4 * v):Cross(v8) / (0.4 * v * v)
	return true
end

return FrameContact