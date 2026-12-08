local IK = {}

function IK.frameYX(vector3: Vector3, vector: Vector3)
	local unit = vector3.Unit
	local v = vector - unit * vector:Dot(unit)

	if v.Magnitude < 0.0001 then
		local vector2 = math.abs(unit.X) < 0.9 and Vector3.new(1, 0, 0) or Vector3.new(0, 0, 1)
		v = vector2 - unit * vector2:Dot(unit)
	end

	local unit2 = v.Unit
	return CFrame.fromMatrix(Vector3.new(0, 0, 0), unit2, unit, unit2:Cross(unit))
end

function IK.twoBone(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, vector: Vector3)
	local v = vector3_2 - vector3
	local magnitude = v.Magnitude
	local v2 = not (magnitude > 0.00001) and Vector3.new(0, -1, 0) or v / magnitude
	local v3 = math.clamp(magnitude, math.abs(p - p2) + 0.001, (p + p2) * 0.9999)
	local v4 = math.clamp((p * p + v3 * v3 - p2 * p2) / (p * 2 * v3), -1, 1)
	local v5 = math.sqrt(1 - v4 * v4)
	local v6 = vector - v2 * vector:Dot(v2)

	if v6.Magnitude < 0.0001 then
		local vector2 = math.abs(v2.Y) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(0, 0, 1)
		v6 = vector2 - v2 * vector2:Dot(v2)
	end

	local unit = v6.Unit
	return vector3 + (v2 * v4 + unit * v5) * p, vector3 + v2 * v3
end

function IK.limb(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, frontSign: number)
	local unit = (vector3_2 - vector3).Unit
	local unit2 = (vector3_3 - vector3_2).Unit
	local cross = unit:Cross(Vector3.new(0, 0, -1))
	return {
		upperLength = (vector3_2 - vector3).Magnitude,
		lowerLength = (vector3_3 - vector3_2).Magnitude,
		upperRestInv = IK.frameYX(-unit, cross):Inverse(),
		lowerRestInv = IK.frameYX(-unit2, cross):Inverse(),
		frontSign = frontSign
	}
end

function IK.solveLimb(data, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	local twoBone, v = IK.twoBone(vector3, vector3_2, data.upperLength, data.lowerLength, vector3_3)
	local unit = (twoBone - vector3).Unit
	local unit2 = (v - twoBone).Unit

	local v2 = twoBone - vector3 - (v - vector3).Unit * (twoBone - vector3):Dot((v - vector3).Unit)
	local v3

	if v2.Magnitude > 0.0001 then
		v3 = v2.Unit * data.frontSign
	else
		v3 = vector3_3.Unit * data.frontSign
	end

	local v4 = unit:Cross(v3)

	if v4.Magnitude < 0.0001 then
		v4 = unit:Cross(vector3_3)
	end

	return IK.frameYX(-unit, v4) * data.upperRestInv, IK.frameYX(-unit2, v4) * data.lowerRestInv, twoBone, v
end

return IK