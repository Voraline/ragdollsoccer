local Rules = require(script.Parent.Parent:WaitForChild("Dribble"):WaitForChild("Rules"))

local v = { -1, 1 }

local v2 = {
	Laces = { at = Vector3.new(0, 0.4, -1), toward = Vector3.new(0, 0, -1) },
	Inside = {
		at = Vector3.new(-0.24, 0.35, -0.45),
		toward = Vector3.new(-1, 0, 0)
	},
	Outside = { at = Vector3.new(0.24, 0.35, -0.6), toward = Vector3.new(1, 0, 0) },
	Sole = { at = Vector3.new(0, 0, -0.6), toward = Vector3.new(0, -1, 0) }
}

local BALL_RADIUS = Rules.BALL_RADIUS

local v3 = v2.Sole.at + v2.Sole.toward * BALL_RADIUS

local function contactFor(vector3: Vector3) -- 1 equivalent call inferred from this helper
	if vector3.Z <= 0 then
		return (Vector3.new(vector3.X * 0.24, 0.38, vector3.Z * 0.24 + -0.77))
	end

	return (Vector3.new((vector3.X >= 0 and 1 or -1) * 0.24, 0.38, -0.45))
end

local function smoothstep(value: number) -- 7 equivalent calls inferred from this helper
	local v4 = math.clamp(value, 0, 1)
	return v4 * v4 * (3 - v4 * 2)
end

local function eased(data, state, vector3: Vector3) -- 4 equivalent calls inferred from this helper
	local v4 = math.clamp(data.time - (state.bendAt or data.time), 0, 0.1)
	state.bendAt = data.time
	local v5 = vector3 - state.bendNow
	local v6 = v4 * 60

	if v6 < v5.Magnitude then
		v5 = v5.Unit * v6
	end

	state.bendNow += v5
	return state.bendNow
end

local function inward(data, p: number, vector3: Vector3, vector3_2: Vector3, cframe: CFrame, p2: number, p3: number)
	local v4 = v[p]
	local v5 = cframe * Vector3.new(1, 0, 0)
	local v6 = -(p2 + 0.1) - v4 * (vector3 - vector3_2):Dot(v5)
	local leg = data.legs[3 - p]
	local v7

	if leg.planted or not (leg.remaining and leg.remaining < p3) then
		v7 = leg.ground
	else
		v7 = leg.landGround
	end

	if not v7 then
		return v6
	end

	local v8 = cframe:Inverse() * (vector3 - v7)
	local v9 = 0.5 - v4 * v8.X

	if v9 > 0 then
		return (math.max(v6, v9 * (1 - smoothstep((math.abs(v8.Z) - 0.6) / 0.8)))) -- inferred equivalent call
	end

	return v6
end

local DribbleLegs = {}

function DribbleLegs:init()
	self.touch = {}
	self.sole = nil
	self.ballAt = nil
	self.dribbling = 0
	self.dribbleW = 0
	self.cut = 0
	self.cutW = 0

	for _, leg in self.legs do
		leg.bend = nil
		leg.bendS = 0
		leg.soleW = 0
		leg.soleTop = nil
		leg.touchW = 0
		leg.bendNow = Vector3.new(0, 0, 0)
		leg.bendAt = nil
	end
end

function DribbleLegs.landed(p, p2: number, state)
	local v4 = p.touch[p2]

	if state.bend and state.bendS > 0.9 and v4 and v4.part == "Sole" then
		state.soleW = 1
	end

	state.bend = nil
	state.bendSole = nil
	state.touchW = 0
	state.landShift = nil
	state.appliedShift = nil
	state.bendNow = Vector3.new(0, 0, 0)
	state.bendAt = nil
end

function DribbleLegs.landingSpot(data, p: number, vector3: Vector3, p2: number, p3: number, p4: number?, p5: number?)
	local leg = data.legs[p]
	local landShift = leg.landShift
	leg.appliedShift = landShift
	local v4

	if landShift then
		v4 = vector3 + landShift
	else
		v4 = vector3
	end

	local v5 = data.touch[p]

	if v5 and v5.part == "Sole" and v5.at >= -0.02 then
		return v4
	end

	local cframe = CFrame.Angles(0, p4 or p2, 0)
	local v6 = cframe * Vector3.new(1, 0, 0)
	local v7 = v[p]
	leg.keptSide = nil

	if landShift and p5 then
		local keptSide = inward(data, p, v4, vector3, cframe, p5, p3)

		if keptSide > 0 then
			v4 += v6 * (v7 * keptSide)
			leg.keptSide = keptSide
		end
	end

	local ballAt = data.ballAt

	if not ballAt then
		return v4
	end

	local v8 = ballAt(p3)

	if not v8 then
		return v4
	end

	local cframe2 = CFrame.Angles(0, p2, 0)
	local function clearance(vector3_2: Vector3)
		local v9 = vector3_2 + cframe2 * Vector3.new(0, 0, -1.01)
		local v10 = vector3_2 + cframe2 * Vector3.new(0, 0, 0.32)
		local vector3_3 = Vector3.new(v8.X, vector3_2.Y, v8.Z)
		local vector = v9 - v10
		local v11 = v10 + vector * math.clamp((vector3_3 - v10):Dot(vector) / vector:Dot(vector), 0, 1) - vector3_3
		return v11, v11.Magnitude
	end

	local v9 = BALL_RADIUS + 0.24 + 0.05
	local v10, magnitude = clearance(v4)

	if v9 <= magnitude then
		return v4
	end

	local v11

	if magnitude > 0.001 then
		v11 = v10 / magnitude
	else
		v11 = cframe2 * Vector3.new(v7, 0, 0)
	end

	local v12 = v4 + v11 * (v9 - magnitude)

	if not p5 or inward(data, p, v12, vector3, cframe, p5, p3) <= 0.02 then
		return v12
	end

	local v13 = v9 - v7 * (v4 - Vector3.new(v8.X, v4.Y, v8.Z)):Dot(v6)
	leg.keptSide = (leg.keptSide or 0) + v13
	return v4 + v6 * (v7 * v13)
end

function DribbleLegs.swingBend(data, p: number, state, p2: number, callback)
	state.touchW = 0
	local v4 = data.touch[p]

	if v4 or state.bend then
		local bendS

		if v4 and (v4.at >= 0 or not state.bend) then
			local v5 = data.freq / math.max(1 - state.liftBeta, 0.05)
			bendS = p2 + v4.at * v5
		else
			bendS = -1
		end

		local bend

		if bendS < 0 or bendS > 1 then
			if state.bend then
				bend = state.bend
				bendS = state.bendS
			else
				return eased(data, state, Vector3.new(0, 0, 0)) -- inferred equivalent call
			end
		else
			local v5, v6 = callback(bendS)
			local cframe = CFrame.Angles(0, v6, 0)
			local v7 = v[p]
			local v8, v9

			if v4.part == "Sole" then
				v8 = v2.Sole.at
				v9 = v2.Sole.toward
			else
				local v10 = v2[v4.part] or v2.Inside
				v9 = Vector3.new(v10.toward.X * v7, 0, v10.toward.Z)

				if v4.dir then
					local v11 = cframe:Inverse() * v4.dir

					if Vector3.new(v11.X, 0, v11.Z).Magnitude > 0.001 then
						v9 = Vector3.new(v11.X, 0, v11.Z).Unit
					end
				end

				v8 = contactFor(v9) -- inferred equivalent call
			end

			local v10 = v4.ball - cframe * (v8 + v9 * BALL_RADIUS) - v5
			local v11 = Vector3.new(v10.X, 0, v10.Z)
			local v12 = v4.part == "Sole" and 4.2 or 2

			if v12 < v11.Magnitude then
				v11 = v11.Unit * v12
			end

			bend = v11 + Vector3.new(0, 1, 0) * math.clamp(v10.Y, -0.2, 1.9)
			state.bend = bend
			state.bendS = bendS
			state.bendSole = v4.part == "Sole"
		end

		if p2 <= bendS then
			local v5 = math.max(bendS - 0.45, 0)
			local touchW = smoothstep((p2 - v5) / math.max(bendS - v5, 0.001)) -- inferred equivalent call
			state.touchW = touchW
			return eased(data, state, bend * touchW) -- inferred equivalent call
		else
			local touchW = 1 - smoothstep((p2 - bendS) / math.max(1 - bendS, 0.001)) -- inferred equivalent call
			state.touchW = touchW

			if state.bendSole then
				local sole = data.sole
				local v5

				if sole == nil then
					v5 = false
				else
					v5 = sole.leg == p
				end

				if v5 or v4 and v4.part == "Sole" and v4.at > -0.05 then
					local v6

					if v5 then
						v6 = sole.ball
					elseif data.ballAt then
						v6 = data.ballAt(0)
					end

					if v6 then
						local v7, v8 = callback(p2)
						local v9 = v6 - CFrame.Angles(0, v8, 0) * v3 - v7
						local v10 = Vector3.new(v9.X, 0, v9.Z)

						if v10.Magnitude > 4.2 then
							v10 = v10.Unit * 4.2
						end

						bend = v10 + Vector3.new(0, 1, 0) * math.clamp(v9.Y, -0.2, 1.9)
						state.bend = bend
					end

					touchW = 1
					state.touchW = 1

					if v5 then
						state.soleW = 1
					end
				end

				return eased(data, state, bend * touchW) -- inferred equivalent call
			else
				local vector3 = Vector3.new(bend.X, 0, bend.Z)
				state.landShift = vector3
				local appliedShift = state.appliedShift
				local v5

				if appliedShift then
					local v6 = callback(0)
					local v7 = callback(1) - v6
					local vector3_2 = Vector3.new(v7.X, 0, v7.Z)
					local v8

					if vector3_2.Magnitude > 0.001 then
						local v9 = callback(p2) - v6
						v8 = math.clamp(Vector3.new(v9.X, 0, v9.Z):Dot(vector3_2) / vector3_2:Dot(vector3_2), 0, 1)
					else
						v8 = 1
					end

					v5 = appliedShift * v8
				else
					v5 = Vector3.new(0, 0, 0)
				end

				state.bendNow = vector3 - v5 + Vector3.new(0, 1, 0) * (bend.Y * touchW)
				state.bendAt = data.time
				return state.bendNow
			end
		end
	else
		return eased(data, state, Vector3.new(0, 0, 0)) -- inferred equivalent call
	end
end

local function outOfBall(curGround: Vector3, curYaw: number, pitch: number, vector3: Vector3)
	local cframe = CFrame.Angles(0, curYaw, 0) * CFrame.Angles(pitch, 0, 0)
	local v4 = cframe:Inverse() * (vector3 - curGround)
	local v5 = v4 - Vector3.new(
		math.clamp(v4.X, -0.24, 0.24),
		math.clamp(v4.Y, 0, 0.77),
		(math.clamp(v4.Z, -1.01, 0.32))
	)
	local magnitude = v5.Magnitude

	if BALL_RADIUS <= magnitude then
		return Vector3.new(0, 0, 0)
	end

	if magnitude < 0.001 then
		return cframe * Vector3.new(0, 0, BALL_RADIUS - v4.Z + -1.01)
	end

	return cframe * (v5 / magnitude * -(BALL_RADIUS - magnitude))
end

function DribbleLegs.afterGait(data, p: number)
	local sole = data.sole

	for k, leg in data.legs do
		local v4

		if sole == nil then
			v4 = false
		else
			v4 = sole.leg == k
		end

		local soleW = leg.soleW
		local v5

		if v4 then
			v5 = p
		else
			v5 = -p
		end

		leg.soleW = math.clamp(soleW + v5 * 10, 0, 1)

		if leg.soleW > 0 and v4 and sole then
			local cframe = CFrame.Angles(0, leg.curYaw, 0)
			local v6 = sole.ball + Vector3.new(0, 1, 0) * BALL_RADIUS - cframe * Vector3.new(0, 0, -0.6)
			local v7 = smoothstep(leg.soleW) -- inferred equivalent call
			leg.curGround = leg.curGround:Lerp(v6, v7)
			leg.pitch *= 1 - v7
			leg.soleTop = leg.curGround
		elseif leg.soleW > 0 and leg.soleTop then
			leg.curGround = leg.curGround:Lerp(leg.soleTop, smoothstep(leg.soleW)) -- inferred equivalent call
		end
	end

	local ballAt = data.ballAt
	local v4

	if ballAt then
		v4 = ballAt(0)
	end

	if v4 then
		for _, leg in data.legs do
			if not leg.planted and leg.soleW < 0.5 or leg.soleW > 0 and leg.soleW < 1 then
				leg.curGround += outOfBall(leg.curGround, leg.curYaw, leg.pitch, v4)
			end
		end
	end
end

DribbleLegs.STANCE_LEAN = 0.07

function DribbleLegs:stance(p: number)
	local v4 = math.clamp(self.dribbling or 0, 0, 1)
	self.dribbleW += (v4 - self.dribbleW) * (1 - math.exp(-p * 4))
	local v5 = smoothstep(self.dribbleW) -- inferred equivalent call
	local v6 = math.clamp(self.cut or 0, 0, 1)
	local cutW = self.cutW or 0
	local cutW2 = cutW + (v6 - cutW) * (1 - math.exp(-p * (cutW < v6 and 12 or 5)))
	self.cutW = cutW2
	return v5 * 0.3 + smoothstep(cutW2) * 0.4 * v5, v5 * 0.07 -- inferred equivalent call
end

function DribbleLegs.wrapAngle(p: number)
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

return DribbleLegs