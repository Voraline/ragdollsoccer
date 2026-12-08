local Motion = {}
Motion.__index = Motion

local function flat(vector3: Vector3) -- 9 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

function Motion.stepVelocity(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number)
	local v = vector3_2 - vector3
	local magnitude = v.Magnitude

	if magnitude < 1e-6 then
		return vector3_2
	end

	if vector3_2.Magnitude < 0.001 then
		p = p2
	end

	return vector3 + v * (math.min(magnitude, p * p3) / magnitude)
end

function Motion.controllerStep(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number, p4: number, value: number?)
	local magnitude = vector3.Magnitude
	local magnitude2 = vector3_2.Magnitude

	if magnitude2 < 0.001 or magnitude < 3 then
		return Motion.stepVelocity(vector3, vector3_2, p, p2, p4)
	end

	local vector = vector3 / magnitude
	local v = vector3_2 / magnitude2
	local v2 = math.acos((math.clamp(vector:Dot(v), -1, 1)))

	if (value or 2.6179938779914944) < v2 then
		return Motion.stepVelocity(vector3, vector3_2, p, p2, p4)
	end

	local v3 = v2 * math.exp(-((0.32 - p3) * 5 + 2.1) * p4)
	local v4 = vector:Cross(v).Y >= 0 and 1 or -1
	return CFrame.Angles(0, v4 * (v2 - v3), 0) * vector * (magnitude + math.clamp(magnitude2 - magnitude, -p2 * p4, p * p4))
end

function Motion.steer(vector3: Vector3, vector3_2: Vector3, p: number, data)
	local magnitude = vector3.Magnitude
	local magnitude2 = vector3_2.Magnitude

	if magnitude < data.MinSpeed or magnitude2 < 0.001 then
		return vector3
	end

	local vector = vector3 / magnitude
	local v = vector3_2 / magnitude2
	local v2 = math.acos((math.clamp(vector:Dot(v), -1, 1)))

	if v2 < 0.0001 or data.MaxAngle < v2 then
		return vector3
	end

	local v3 = math.min(v2, math.min(data.MaxRate, data.Grip / magnitude) * p)
	local v4 = vector:Cross(v).Y >= 0 and 1 or -1
	return CFrame.Angles(0, v4 * v3, 0) * vector * (magnitude * (1 - data.Loss * v3 / 1.5707963267948966))
end

function Motion.trajectory(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number, p2: number, p3: number, p4: number, p5, p6, p7: number?, value: number?)
	local v = flat(vector3) -- inferred equivalent call
	local vector = flat(vector3_2) -- inferred equivalent call
	local v2 = flat(vector3_3) -- inferred equivalent call
	local v3 = (not p7 or p7 == 0) and 0 or math.floor((value or 0) / (1 / 60) + 0.5)
	local cframe

	if v3 > 0 then
		cframe = CFrame.Angles(0, p7 * (1 / 60), 0)
	end

	local v4 = math.max(p, v2.Magnitude, 1)
	local magnitude = v2.Magnitude
	local v5 = v4 / math.max(p3, 0.02)
	local v6 = math.ceil(p4 / (1 / 60))
	local pos = table.create(v6 + 1)
	local vel = table.create(v6 + 1)
	pos[1] = v
	vel[1] = vector

	for i = 1, v6 do
		if cframe and i <= v3 then
			v2 = cframe * v2
		end

		local v7

		if p5 and p6 then
			local magnitude2 = vector.Magnitude
			v7 = p6.base

			if
				p5.MinSpeed < magnitude2
				and magnitude > 0.001
				and vector:Dot(v2) < math.cos(p5.MaxAngle) * magnitude2 * magnitude
			then
				v7 *= p6.factor
			end
		else
			v7 = p2
		end

		local v8 = v4 / math.max(v7, 0.02)
		local v9

		if p5 then
			v9 = Motion.steer(vector, v2, 1 / 60, p5)
		else
			v9 = vector
		end

		local v10

		if p5 then
			v10 = Motion.controllerStep(v9, v2, v8, v5, v7, 1 / 60, p5.MaxAngle)
		else
			v10 = Motion.stepVelocity(v9, v2, v8, v5, 1 / 60)
		end

		v += (vector + v10) * (1 / 120)

		local v11 = i + 1
		local v12 = i + 1
		pos[v11] = v
		vel[v12] = v10
		vector = v10
	end

	return {
		pos = pos,
		vel = vel,
		horizon = v6 * (1 / 60)
	}
end

function Motion.at(data, p: number)
	local pos = data.pos
	local vel = data.vel

	if p <= 0 then
		return pos[1], vel[1]
	end

	local v = p / (1 / 60)
	local v2 = math.floor(v)
	local count = #pos

	if count <= v2 + 1 then
		return pos[count] + vel[count] * (p - data.horizon), vel[count]
	end

	local v3 = v - v2
	return pos[v2 + 1]:Lerp(pos[v2 + 2], v3), vel[v2 + 1]:Lerp(vel[v2 + 2], v3)
end

local function stepSpeed(dot: number, p: number, p2: number, p3: number) -- 4 equivalent calls inferred from this helper
	if dot >= 0 then
		return p2 + (p - p2) * dot * dot
	end

	return p2 + (p3 - p2) * dot * dot
end

local function sideways(vector3: Vector3, cross: Vector3) -- 2 equivalent calls inferred from this helper
	local v = flat(vector3) -- inferred equivalent call

	if v.Magnitude < 1 then
		return 1
	end

	local dot = v.Unit:Dot(cross.Unit)
	return dot * dot
end

function Motion.stepGrip(data, flag: boolean, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, value: number?)
	local v = if flag then data.SprintStepGrip else data.StepGrip
	local v2 = if flag then data.SprintSideGrip else data.SideGrip
	local cross = flat(vector3):Cross(Vector3.new(0, 1, 0)) -- inferred equivalent call
	local v3 = flat(vector3_3 - vector3_2) -- inferred equivalent call

	if v3.Magnitude < 0.001 then
		v3 = flat(vector3_3) -- inferred equivalent call
	end

	if not v2 or cross.Magnitude < 0.001 or v3.Magnitude < 0.001 then
		return v
	end

	local dot = v3.Unit:Dot(cross.Unit)
	return v + (v2 * (value or 1) - v) * dot * dot * math.max(sideways(vector3_3, cross), sideways(vector3_2, cross)) -- inferred equivalent call
end

function Motion:withBall(p, vector3: Vector3, vector3_2: Vector3, flag: boolean, vector3_3: Vector3?, data, data2, data3)
	local v = flat(self.MovingDirection) -- inferred equivalent call
	local vector = flat(vector3) -- inferred equivalent call

	if data2.BodyFirst and flag and vector3_3 and v.Magnitude > 0.05 then
		local dot = v.Unit:Dot(vector3_3)
		local baseMoveSpeed = self.BaseMoveSpeed
		local v2 = math.abs(baseMoveSpeed - stepSpeed(dot, data.Sprint, data.SideSprint, data.BackSprint)) < math.abs(baseMoveSpeed - stepSpeed(dot, data.Jog, data.Strafe, data.StrafeBack)) -- inferred equivalent call
		local baseMoveSpeed2

		if v2 then
			baseMoveSpeed2 = stepSpeed(dot, data.Sprint, data.SideStepSprint, data.BackStepSprint) -- inferred equivalent call
		else
			baseMoveSpeed2 = stepSpeed(dot, data.Jog, data.SideStep, data.BackStep) -- inferred equivalent call
		end

		self.BaseMoveSpeed = baseMoveSpeed2
		p.AccelerationTime = baseMoveSpeed2 / Motion.stepGrip(
			data,
			v2,
			vector3_3,
			vector,
			v * baseMoveSpeed2 * data2.SpeedFactor,
			data2.SideGrip
		)

		local magnitude = vector.Magnitude

		if
			data3
			and data3.Slow
			and data3.MinSpeed < magnitude
			and v.Unit:Dot(vector / magnitude) < math.cos(data3.SlowFrom)
		then
			p.AccelerationTime *= data3.Slow
		end

		p.DecelerationTime = p.AccelerationTime
	elseif data2.BodyFirst and flag and vector3_3 then
		local baseMoveSpeed = self.BaseMoveSpeed
		local v2 = math.abs(baseMoveSpeed - data.Sprint) < math.abs(baseMoveSpeed - data.Jog)
		p.AccelerationTime = baseMoveSpeed / Motion.stepGrip(
			data,
			v2,
			vector3_3,
			vector,
			Vector3.new(0, 0, 0),
			data2.SideGrip
		)
		p.DecelerationTime = p.AccelerationTime
	end

	local baseMoveSpeed = self.BaseMoveSpeed
	local baseMoveSpeed2 = baseMoveSpeed * data2.SpeedFactor
	self.BaseMoveSpeed = baseMoveSpeed2

	local v2 = not flag

	if not v2 then
		if v.Magnitude > 0.1 then
			v2 = v.Unit:Dot(vector3_3 or vector3_2) >= 0.55
		else
			v2 = false
		end
	end

	local v3 = v2 and data.Jog * data2.SpeedFactor + 0.5 < baseMoveSpeed2
	local v4 = nil

	if data2.BodyFirst then
		if not flag then
			local magnitude = vector.Magnitude
			local v5 = v * baseMoveSpeed2
			local v6 = math.clamp((v.Magnitude * baseMoveSpeed - data.Jog) / (data.Sprint - data.Jog), 0, 1)
			v4 = {
				base = p.AccelerationTime,
				factor = data3.Turnaround + (data3.SprintTurnaround - data3.Turnaround) * v6
			}

			if
				data3.MinSpeed < magnitude
				and v5.Magnitude > 0.001
				and vector:Dot(v5) < math.cos(data3.MaxAngle) * magnitude * v5.Magnitude
			then
				p.AccelerationTime *= v4.factor
			end
		end
	elseif not (v3 or flag) then
		p.AccelerationTime = math.min(p.AccelerationTime, data2.CloseAccelTime)
	end

	return baseMoveSpeed2, v3, v4
end

return Motion