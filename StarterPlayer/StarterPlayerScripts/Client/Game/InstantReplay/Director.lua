local CollectionService = game:GetService("CollectionService")

local Director = {
	STEP = 1 / 60,
	CARRY_REACH = 5,
	CARRY_HEIGHT = 3.2,
	SUBJECT_SMOOTH = 0.12,
	HEADING_SMOOTH = 0.55,
	MODE_SMOOTH = 0.35,
	CAMERA_SMOOTH = 0.28,
	LOOK_SMOOTH = 0.1,
	BACK = { 17, 22 },
	HEIGHT = { 5.8, 4.4 },
	SIDE = { 4.5, 6.5 },
	LEAD = { 3, 6 },
	GROUND_CLEAR = 1.4,
	FOV = 70,
	SLOW_FOV = 62,
	ORBIT = 0.13962634015954636,
	ORBIT_MAX = 0.3141592653589793,
	GOAL_LOOK = 0.35,
	GOAL_NEAR = 45,
	KEEPER_LOOK = 0.4,
	KEEPER_BACK = 6,
	KEEPER_NEAR = 30,
	SHAKE = 0.003839724354387525,
	AIM_BACK = 20,
	HEADING_MAX = 0.8726646259971648,
	PAIR_BALL = 0.3,
	PAIR_MARGIN = 0.75,
	PAIR_NEAR = 14,
	PAIR_MAX = 46,
	PAIR_RISE = 0.22,
	PAIR_LEAD = 2,
	RECEIVE_REACH = 5.5,
	PAIR_RELEASE = 0.6,
	MIN_DISTANCE = 0.85,
	BODY_CLEAR = 7,
	FRAME_KNEE = Vector2.new(0.45, 0.4),
	FRAME_EDGE = Vector2.new(0.7, 0.64),
	LINE_CLEAR = 3,
	LINE_KNEE = 7
}

local function smoothBoth(list, p: number, step: number)
	local count = #list

	if count == 0 or p <= 0 then
		return list
	end

	local v = 1 - math.exp(-step / p)
	local clone = table.clone(list)

	for i = 2, count do
		clone[i] = clone[i - 1] + (clone[i] - clone[i - 1]) * v
	end

	for i = count - 1, 1, -1 do
		clone[i] = clone[i + 1] + (clone[i] - clone[i + 1]) * v
	end

	return clone
end

local function flat(vector3: Vector3) -- 7 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function goalNear(vector3: Vector3)
	local v = 1e999
	local v2 = nil

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		local magnitude = (part.Position - vector3).Magnitude

		if not (magnitude < v) then
			continue
		end

		v2 = part
		v = magnitude
	end

	return v2
end

local function faceUp(vector3: Vector3, vector3_2: Vector3)
	if vector3.Magnitude < 0.001 then
		return vector3_2
	end

	local unit = vector3.Unit
	local v = math.atan2(vector3_2:Cross(unit).Y, (vector3_2:Dot(unit)))

	if math.abs(v) <= Director.HEADING_MAX then
		return unit
	end

	return CFrame.fromAxisAngle(Vector3.new(0, 1, 0), math.sign(v) * Director.HEADING_MAX) * vector3_2
end

local function nearestTo(callback, p: number)
	local v, v2 = callback(p)

	if not v then
		return nil
	end

	local v3 = 10
	local v4 = nil

	for k, v5 in v2 do
		local magnitude = (v5 - v).Magnitude

		if not (magnitude < v3) then
			continue
		end

		v4 = k
		v3 = magnitude
	end

	return v4
end

function Director.plan(from: number, p: number, p2: number, groundY: number, callback, p3, data)
	local step = Director.STEP
	local v = math.max(2, math.floor((p - from) / step) + 1)
	local v2 = callback(p2)
	local v3

	if v2 then
		v3 = goalNear(v2)
	end

	local position

	if v3 then
		position = v3.Position
	end

	local inward, lineX

	if v3 then
		local field_Roblox = workspace:FindFirstChild("Field_Roblox")
		inward = (not (field_Roblox and field_Roblox:IsA("Model")) and 0 or field_Roblox:GetPivot().Position.X) > v3.Position.X
			and -1
			or 1
		lineX = v3.Position.X - inward * v3.Size.X / 2
	else
		inward = 1
	end

	local vector3 = Vector3.new(inward, 0, 0)

	local v4 = nil
	local v5 = nil
	local pass

	if data and data.pass then
		pass = data.pass
	end

	local v6 = if data and data.strike then data.strike else p2

	if pass and data and data.strike then
		local v7, v8 = callback(pass)

		if v7 then
			local v9 = 10

			for k, v10 in v8 do
				local magnitude = (v10 - v7).Magnitude

				if not (magnitude < v9) then
					continue
				end

				v4 = k
				v9 = magnitude
			end
		end

		local v9, v10 = callback(data.strike)

		if v9 then
			local v11 = 10

			for k, v12 in v10 do
				local magnitude = (v12 - v9).Magnitude

				if not (magnitude < v11) then
					continue
				end

				v5 = k
				v11 = magnitude
			end
		end

		if v4 == v5 then
			v4 = nil
			v5 = nil
		end
	end

	local v7 = table.create(v, false)
	local v8 = table.create(v, false)

	local v9 = table.create(v, false)
	local v10 = table.create(v)
	local ball = table.create(v)
	local v11 = table.create(v)
	local v12 = table.create(v)
	local v13 = Vector3.new(0, 0, 0)
	local v14 = nil

	for i = 1, v do
		local v15 = from + (i - 1) * step
		local v16, v17 = callback(v15)
		local v18 = v16 or v13

		ball[i] = v18
		v10[i] = v17

		if position then
			local v19 = Director.KEEPER_NEAR
			v13 = v18
			local v20 = nil

			for k, v21 in v17 do
				if not (p3[k] and flat(v21 - position).Magnitude < 60) then -- inferred equivalent call
					continue
				end

				local magnitude = (v21 - v18).Magnitude

				if not (magnitude < v19) then
					continue
				end

				v20 = v21
				v19 = magnitude
			end

			v9[i] = v20 or false
		else
			v13 = v18
		end

		if v4 and v5 and pass then
			local v19 = v17[v4]
			local v20 = v17[v5]

			if v19 and v20 then
				v7[i] = v19
				v8[i] = v20

				if
					not v14
					and pass + 0.15 < v15
					and v15 <= v6 + 0.05
					and (v20 - v18).Magnitude < Director.RECEIVE_REACH
				then
					v14 = v15
				end
			end
		end

		local v19 = nil
		local v20 = Director.CARRY_REACH

		if v18.Y - groundY < Director.CARRY_HEIGHT then
			for _, v21 in v17 do
				local magnitude = flat(v21 - v18).Magnitude -- inferred equivalent call

				if not (magnitude < v20) then
					continue
				end

				v19 = v21
				v20 = magnitude
			end
		end

		if v19 then
			v11[i] = v19:Lerp(v18, 0.45) + Vector3.new(0, 1.2, 0)
			v12[i] = 0
		else
			v11[i] = v18
			v12[i] = 1
		end
	end

	local v15 = table.create(v, 0)

	if v4 and v5 then
		local v16 = v14 or v6

		for i = 1, v do
			if not v7[i] then
				continue
			end

			local v17 = math.clamp((from + (i - 1) * step - v16) / Director.PAIR_RELEASE, 0, 1)
			v15[i] = 1 - v17 * v17 * (3 - v17 * 2)
		end

		v15 = smoothBoth(v15, 0.2, step)

		for i = 1, v do
			local v17 = v7[i]
			local v18 = v8[i]

			if not (v17 and v18 and v15[i] > 0) then
				continue
			end

			local v19 = ((v17 + v18) / 2):Lerp(ball[i], Director.PAIR_BALL) + Vector3.new(0, 1.2, 0)
			v11[i] = v11[i]:Lerp(v19, v15[i])
		end
	end

	local v16 = smoothBoth(v11, Director.SUBJECT_SMOOTH, step)
	local v17 = smoothBoth(v12, Director.MODE_SMOOTH, step)

	local v18 = table.create(v)

	if position then
		local v19 = position + vector3 * Director.AIM_BACK
		local v20 = vector3

		for i = 1, v do
			if from + (i - 1) * step < p2 then
				v20 = faceUp(flat(v19 - v16[i]), vector3) -- inferred equivalent call
			end

			v18[i] = v20
		end
	else
		local v19 = vector3

		for i = 1, v do
			local v20 = v16[math.max(i - 2, 1)]
			local v21 = flat(v16[math.min(i + 2, v)] - v20) / (step * (math.min(i + 2, v) - math.max(i - 2, 1))) -- inferred equivalent call

			if v21.Magnitude > 4 then
				v19 = v21.Unit
			end

			v18[i] = v19
		end
	end

	local v19 = smoothBoth(v18, Director.HEADING_SMOOTH, step)

	for i = 1, v do
		local v20 = v19[i]
		local v21 = if v20.Magnitude > 0.001 then v20.Unit else vector3
		v19[i] = v21
	end

	local v20 = table.create(v, Director.BACK[1])

	if v4 and v5 then
		local v21 = math.clamp(not (data and data.aspect) and 16 / 9 or data.aspect, 1.2, 2.4)
		local v22 = math.tan(math.rad(Director.FOV) / 2) * v21 * Director.PAIR_MARGIN

		for i = 1, v do
			local v23 = v7[i]
			local v24 = v8[i]

			if not (v23 and v24 and v15[i] > 0) then
				continue
			end

			local vector = v19[i]
			local vector2 = vector:Cross(Vector3.new(0, 1, 0))
			local v25 = Director.BACK[1]

			for _, v26 in { v23, v24, ball[i] } do
				local v27 = v26 - v16[i]
				local dot = vector:Dot(v27)
				v25 = math.max(v25, math.abs((vector2:Dot(v27))) / v22 - dot, Director.PAIR_NEAR - dot)
			end

			v20[i] = math.min(v25, Director.PAIR_MAX)
		end

		v20 = smoothBoth(v20, 0.3, step)
	end

	local v21 = table.create(v)
	local v22 = table.create(v)
	local magnitudes = table.create(v)

	for i = 1, v do
		local vector = v19[i]
		local cross = vector:Cross(Vector3.new(0, 1, 0))
		local v23 = v17[i]
		local v24 = v16[i]
		local v25 = Director.BACK[1] + (Director.BACK[2] - Director.BACK[1]) * v23
		local v26 = Director.HEIGHT[1] + (Director.HEIGHT[2] - Director.HEIGHT[1]) * v23
		local v27 = Director.SIDE[1] + (Director.SIDE[2] - Director.SIDE[1]) * v23
		local v28 = Director.LEAD[1] + (Director.LEAD[2] - Director.LEAD[1]) * v23
		local v29 = v15[i]

		if v29 > 0 then
			local v30 = v20[i]
			v25 += (v30 - v25) * v29
			v26 += (Director.HEIGHT[1] + (v30 - Director.BACK[1]) * Director.PAIR_RISE - v26) * v29
			v27 *= 1 - v29
			v28 += (Director.PAIR_LEAD - v28) * v29
		end

		local v30 = v24 + vector * v28

		local v31 = v24 - vector * v25 + cross * v27 + Vector3.new(0, 1, 0) * v26 - Vector3.new(0, 1, 0) * math.max(v24.Y - groundY - 6, 0) * 0.45

		if position then
			local v32 = math.clamp(1 - flat(ball[i] - position).Magnitude / Director.GOAL_NEAR, 0, 1) -- inferred equivalent call
			local v36 = v32 * v32 * (3 - v32 * 2)
			v30 = v30:Lerp(position, Director.GOAL_LOOK * v36)
			local v37 = v9[i]

			if v37 then
				local v38 = math.clamp(1 - (v37 - ball[i]).Magnitude / Director.KEEPER_NEAR, 0, 1)
				local v39 = v36 * v38 * v38 * (3 - v38 * 2)
				v30 = v30:Lerp((ball[i] + v37) / 2, Director.KEEPER_LOOK * v39)
				v31 -= vector * (Director.KEEPER_BACK * v39)
			end
		end

		v21[i] = v30
		v22[i] = v31
		magnitudes[i] = (v31 - v24).Magnitude
	end

	local look = smoothBoth(v21, Director.LOOK_SMOOTH, step)
	local v23 = smoothBoth(v22, Director.CAMERA_SMOOTH, step)

	for i = 1, v do
		local v24 = v23[i] - v16[i]
		local magnitude = v24.Magnitude
		local v25 = magnitudes[i] * Director.MIN_DISTANCE

		if not (magnitude > 0.001 and magnitude < v25 * 1.25) then
			continue
		end

		local v26 = (magnitude - v25) / (0.25 * v25)

		if not (v26 >= 1) then
			v26 = v26 <= -1 and 0 or (v26 + 1) * (v26 + 1) / 4
		end

		v23[i] = v16[i] + v24 / magnitude * (v25 + v26 * 0.25 * v25)
	end

	local v24 = table.create(v, Vector3.new(0, 0, 0))

	for i = 1, v do
		local v25 = v23[i]
		local total = Vector3.new(0, 0, 0)

		for _, v26 in v10[i] do
			local v27 = flat(v25 - v26) -- inferred equivalent call
			local magnitude = v27.Magnitude

			if not (magnitude < Director.BODY_CLEAR) then
				continue
			end

			local v28 = Director.BODY_CLEAR - magnitude
			local v29

			if magnitude > 0.001 then
				v29 = v27 / magnitude
			else
				v29 = v19[i]:Cross(Vector3.new(0, 1, 0))
			end

			total += v29 * (v28 * 0.8) + Vector3.new(0, 1, 0) * (v28 * 0.35)
		end

		v24[i] = total
	end

	local v25 = smoothBoth(v24, 0.2, step)

	for i = 1, v do
		v23[i] += v25[i]
	end

	local cam = smoothBoth(v23, 0.06, step)

	local v26 = math.clamp(math.floor((p2 - from) / step) + 1, 1, v)
	local v27 = flat(look[v26] - cam[v26]) -- inferred equivalent call
	local vector

	if v27.Magnitude > 0.001 then
		vector = v27.Unit
	else
		vector = v19[v26]
	end

	local v28 = math.atan2(vector:Cross(vector3).Y, (vector:Dot(vector3)))
	local v29 = {
		from = from,
		step = step,
		look = look,
		cam = cam,
		ball = ball,
		goal = position,
		lineX = lineX,
		inward = inward,
		groundY = groundY,
		orbitSign = v28 >= 0 and 1 or -1,
		orbitMax = 0
	}
	local orbitMax

	if position then
		orbitMax = math.clamp(math.abs(v28) + 0.13962634015954636, 0.13962634015954636, Director.ORBIT_MAX)
	else
		orbitMax = Director.ORBIT_MAX
	end

	v29.orbitMax = orbitMax
	return v29
end

local function at(ball, data, p: number) -- 2 equivalent calls inferred from this helper
	local v = (p - data.from) / data.step + 1
	local count = #ball

	if v <= 1 then
		return ball[1]
	end

	if count <= v then
		return ball[count]
	end

	local v2 = math.floor(v)
	return ball[v2]:Lerp(ball[v2 + 1], v - v2)
end

local function soft(p: number, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	local v = math.abs(p)

	if v <= p2 then
		return p
	end

	local v2 = p3 - p2
	return math.sign(p) * (p2 + v2 * math.tanh((v - p2) / v2))
end

function Director.view(data, p: number, p2: number, p3: number, p4: number, p5: number)
	local vector3 = at(data.look, data, p) -- inferred equivalent call
	local v = at(data.cam, data, p) - vector3 -- inferred equivalent call
	local v2 = vector3 + CFrame.fromAxisAngle(Vector3.new(0, 1, 0), p2 * data.orbitSign) * v

	local vector3_2 = Vector3.new(v2.X, math.max(v2.Y, data.groundY + Director.GROUND_CLEAR), v2.Z)

	local lineX = data.lineX

	if lineX then
		local v3 = (vector3_2.X - lineX) * data.inward
		local v4 = -Director.LINE_KNEE

		if v4 < v3 then
			local v5 = Director.LINE_KNEE - Director.LINE_CLEAR
			vector3_2 = Vector3.new(
				lineX + (v4 + v5 * math.tanh((v3 - v4) / v5)) * data.inward,
				vector3_2.Y,
				vector3_2.Z
			)
		end
	end

	local cframe = CFrame.lookAt(vector3_2, vector3)
	local v3 = Director.FOV + (Director.SLOW_FOV - Director.FOV) * p3

	local pointToObjectSpace = cframe:PointToObjectSpace(at(data.ball, data, p))

	if pointToObjectSpace.Z < -1 then
		local v4 = math.tan(math.rad(v3) / 2)
		local v5 = v4 * p5
		local v6 = pointToObjectSpace.X / -pointToObjectSpace.Z / v5
		local v7 = pointToObjectSpace.Y / -pointToObjectSpace.Z / v4
		local v8 = soft(v6, Director.FRAME_KNEE.X, Director.FRAME_EDGE.X) -- inferred equivalent call
		local v9 = soft(v7, Director.FRAME_KNEE.Y, Director.FRAME_EDGE.Y) -- inferred equivalent call

		if v8 ~= v6 or v9 ~= v7 then
			local v10 = math.atan(v6 * v5) - math.atan(v8 * v5)
			local v11 = math.atan(v7 * v4) - math.atan(v9 * v4)
			cframe = CFrame.lookAt(vector3_2, vector3_2 + (cframe * CFrame.Angles(v11, -v10, 0)).LookVector)
		end
	end

	local shake = Director.SHAKE
	return cframe * CFrame.Angles(math.noise(p4 * 0.35, 1.7) * shake, math.noise(p4 * 0.3, 4.1) * shake, 0), v3
end

return Director