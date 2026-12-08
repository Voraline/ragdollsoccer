local class = {}
class.__index = class

function class.new(p: number, p2: number, p3: number, p4: number)
	local self = setmetatable({ X = p, Y = p2, Z = p3, W = p4 }, class)

	table.freeze(self)

	return self
end

function class.euler(p: number, p2: number, p3: number)
	local v = math.cos(p * 0.5)
	local v2 = math.cos(p2 * 0.5)
	local v3 = math.cos(p3 * 0.5)
	local v4 = math.sin(p * 0.5)
	local v5 = math.sin(p2 * 0.5)
	local v6 = math.sin(p3 * 0.5)

	return class.new(
		v * v5 * v6 + v2 * v3 * v4,
		v * v3 * v5 - v2 * v4 * v6,
		v * v2 * v6 - v3 * v4 * v5,
		v4 * v5 * v6 + v * v2 * v3
	)
end

function class.axisAngle(vector3: Vector3, p: number)
	local v = p / 2
	local v2 = math.sin(v)

	return class.new(v2 * vector3.X, v2 * vector3.Y, v2 * vector3.Z, (math.cos(v)))
end

function class.lookRotation(vector3: Vector3, vector3_2: Vector3?)
	local vector = vector3_2 == nil and Vector3.new(0, 1, 0) or vector3_2.Unit
	local unit = vector3.Unit

	local cross = vector:Cross(unit)
	local cross2 = unit:Cross(cross)

	local x = cross.X
	local y = cross.Y
	local z = cross.Z
	local x2 = cross2.X
	local y2 = cross2.Y
	local z2 = cross2.Z
	local x3 = unit.X
	local y3 = unit.Y
	local z3 = unit.Z

	local v = x + y2 + z3

	if v > 0 then
		local v2 = math.sqrt(v + 1)

		return class.new((z2 - y3) * v2, (x3 - z) * v2, (y - x2) * v2, v2 * 0.5)
	end

	if y2 <= x and z3 <= x then
		local v2 = math.sqrt(1 + x - y2 - z3)
		local v3 = 0.5 / v2

		return class.new(v2 * 0.5, (y + x2) * v3, (z + x3) * v3, (z2 - y3) * v3)
	elseif z3 < y2 then
		local v2 = math.sqrt(1 + y2 - x - z3)
		local v3 = 0.5 / v2

		return class.new((x2 + y) * v3, v2 * 0.5, (y3 + z2) * v3, (x3 - z) * v3)
	else
		local v2 = math.sqrt(z3 + 1 - x - y2)
		local v3 = 0.5 / v2

		return class.new((x3 + z) * v3, (y3 + z2) * v3, v2 * 0.5, (y - x2) * v3)
	end
end

function class.cframe(cframe: CFrame)
	local _, _, _, v, v2, v3, v4, v5, v6, v7, v8, v9 = cframe:Orthonormalize():GetComponents()

	local v10 = v + v5 + v9
	local v11, v12, v13, v14

	if v10 > 0 then
		local v15 = math.sqrt(v10 + 1) * 2
		v11 = (v8 - v6) / v15
		v12 = (v3 - v7) / v15
		v13 = (v4 - v2) / v15
		v14 = v15 * 0.25
	elseif v5 < v and v9 < v then
		local v15 = math.sqrt(1 + v - v5 - v9) * 2
		v11 = v15 * 0.25
		v12 = (v2 + v4) / v15
		v13 = (v3 + v7) / v15
		v14 = (v8 - v6) / v15
	elseif v9 < v5 then
		local v15 = math.sqrt(1 + v5 - v - v9) * 2
		v11 = (v2 + v4) / v15
		v12 = v15 * 0.25
		v13 = (v6 + v8) / v15
		v14 = (v3 - v7) / v15
	else
		local v15 = math.sqrt(1 + v9 - v - v5) * 2
		v11 = (v3 + v7) / v15
		v12 = (v6 + v8) / v15
		v13 = v15 * 0.25
		v14 = (v4 - v2) / v15
	end

	return class.new(v11, v12, v13, v14)
end

function class:Dot(data)
	return self.X * data.X + self.Y * data.Y + self.Z * data.Z + self.W * data.W
end

function class:Slerp(data, p: number)
	local dot = self:Dot(data)
	local flag

	if dot < 0 then
		dot = -dot
		flag = true
	else
		flag = false
	end

	local v

	if dot > 0.99999 then
		v = 1 - p

		if flag then
			p = -p
		end
	else
		local v2 = math.acos(dot)
		local v3 = 1 / math.sin(v2)

		v = math.sin((1 - p) * v2) * v3

		if flag then
			p = -math.sin(p * v2) * v3
		else
			p = math.sin(p * v2) * v3
		end
	end

	return class.new(v * self.X + p * data.X, v * self.Y + p * data.Y, v * self.Z + p * data.Z, v * self.W + p * data.W)
end

function class:Angle(p)
	local v = math.min(math.abs((self:Dot(p))), 1)

	if v > 0.99999 then
		return 0
	end

	return math.acos(v) * 2
end

function class:RotateTowards(p, p2: number)
	local angle = self:Angle(p)

	if angle == 0 then
		return self
	end

	return self:Slerp(p, p2 / angle)
end

function class.ToCFrame(data, vector3: Vector3?)
	local v = vector3 == nil and Vector3.new(0, 0, 0) or vector3

	return CFrame.new(v.X, v.Y, v.Z, data.X, data.Y, data.Z, data.W)
end

function class.ToEulerAngles(data)
	local v = data.X * data.Y + data.Z * data.W

	if v > 0.49999 then
		return (Vector3.new(0, math.atan2(data.X, data.W) * 2, 1.5707963267948966))
	end

	if v < -0.49999 then
		return (Vector3.new(0, math.atan2(data.X, data.W) * -2, -1.5707963267948966))
	end

	local v2 = data.X * data.X
	local v3 = data.Y * data.Y
	local v4 = data.Z * data.Z

	return (Vector3.new(
		math.atan2(data.X * 2 * data.W - data.Y * 2 * data.Z, 1 - v2 * 2 - v4 * 2),
		math.atan2(data.Y * 2 * data.W - data.X * 2 * data.Z, 1 - v3 * 2 - v4 * 2),
		(math.asin(v * 2))
	))
end

function class.ToAxisAngle(data)
	local v = math.sqrt(data.X * data.X + data.Y * data.Y + data.Z * data.Z)

	if math.abs(v) < 0.00001 or data.W > 1 or data.W < -1 then
		return Vector3.new(0, 1, 0), 0
	end

	local v2 = 1 / v

	return Vector3.new(data.X * v2, data.Y * v2, data.Z * v2), math.acos(data.W) * 2
end

function class:Inverse()
	local v = 1 / self:Dot(self)
	return class.new(-self.X * v, -self.Y * v, -self.Z * v, self.W * v)
end

function class.Conjugate(data)
	return class.new(-data.X, -data.Y, -data.Z, data.W)
end

function class:Normalize()
	local magnitude = self:Magnitude()

	if magnitude < 0.00001 then
		return class.identity
	end

	return class.new(self.X / magnitude, self.Y / magnitude, self.Z / magnitude, self.W / magnitude)
end

function class:Magnitude()
	return (math.sqrt((self:Dot(self))))
end

function class:SqrMagnitude()
	return self:Dot(self)
end

function class._MulVector3(data, vector3: Vector3)
	local v = data.X * 2
	local v2 = data.Y * 2
	local v3 = data.Z * 2

	local v4 = data.X * v
	local v5 = data.Y * v2
	local v6 = data.Z * v3
	local v7 = data.X * v2
	local v8 = data.X * v3
	local v9 = data.Y * v3
	local v10 = data.W * v
	local v11 = data.W * v2
	local v12 = data.W * v3

	return (Vector3.new(
		(1 - (v5 + v6)) * vector3.X + (v7 - v12) * vector3.Y + (v8 + v11) * vector3.Z,
		(v7 + v12) * vector3.X + (1 - (v4 + v6)) * vector3.Y + (v9 - v10) * vector3.Z,
		(v8 - v11) * vector3.X + (v9 + v10) * vector3.Y + (1 - (v4 + v5)) * vector3.Z
	))
end

function class._MulQuaternion(data, data2)
	return class.new(
		data.W * data2.X + data.X * data2.W + data.Y * data2.Z - data.Z * data2.Y,
		data.W * data2.Y + data.Y * data2.W + data.Z * data2.X - data.X * data2.Z,
		data.W * data2.Z + data.Z * data2.W + data.X * data2.Y - data.Y * data2.X,
		data.W * data2.W - data.X * data2.X - data.Y * data2.Y - data.Z * data2.Z
	)
end

function class.__mul(p, p2)
	local typeName = typeof(p2)

	if typeName == "Vector3" then
		return class._MulVector3(p, p2)
	end

	if typeName == "table" and getmetatable(p2) == class then
		return class._MulQuaternion(p, p2)
	end

	error(`cannot multiply quaternion with type {typeName}`, 2)
end

function class.__unm(data)
	return class.new(-data.X, -data.Y, -data.Z, -data.W)
end

function class.__eq(data, data2): boolean
	return data.X == data2.X and data.Y == data2.Y and data.Z == data2.Z and data.W == data2.W
end

function class.__tostring(data)
	return `{data.X}, {data.Y}, {data.Z}, {data.W}`
end

class.mul = class.__mul

class.identity = class.new(0, 0, 0, 1)

return {
	new = class.new,
	euler = class.euler,
	axisAngle = class.axisAngle,
	lookRotation = class.lookRotation,
	cframe = class.cframe,
	identity = class.identity
}