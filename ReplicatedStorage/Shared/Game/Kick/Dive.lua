local Rules = require(script.Parent:WaitForChild("Rules"))
local Plan = require(script.Parent:WaitForChild("Plan"))
local Header = require(script.Parent:WaitForChild("Header"))
local Dribble = script.Parent.Parent:WaitForChild("Dribble")
local Motion = require(Dribble:WaitForChild("Motion"))

local v = {}
v.FAMILY = "DivingHeader"

local function flat(vector3: Vector3) -- 22 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function unit(vector3: Vector3, vector3_2: Vector3) -- 7 equivalent calls inferred from this helper
	if vector3.Magnitude > 0.0001 then
		return vector3.Unit
	end

	return vector3_2
end

local function yawOf(vector3: Vector3) -- 1 equivalent call inferred from this helper
	return (math.atan2(-vector3.X, -vector3.Z))
end

local function angle(vector: Vector3, vector3: Vector3) -- 5 equivalent calls inferred from this helper
	return (math.acos((math.clamp(vector:Dot(vector3), -1, 1))))
end

function v.inZone(vector3: Vector3, items, value: number?): boolean
	local divingHeader = Rules.DivingHeader
	local v2 = value or 0

	for _, item in items do
		local v3 = (item.x - vector3.X) * item.out
		local v4 = math.abs(vector3.Z - item.z)

		if
			-1 - v2 <= v3
			and v3 <= divingHeader.Out * item.halfWidth + v2
			and v4 <= divingHeader.Across * item.halfWidth + v2
		then
			return true
		end
	end

	return false
end

function v.trunk(p: number)
	local trunk = Rules.DivingHeader.Trunk
	local v2 = trunk[1]
	local v3 = trunk[1]

	if trunk[#trunk][1] < p then
		v2 = trunk[#trunk]
		v3 = trunk[#trunk]
	else
		for i = 2, #trunk do
			if p <= trunk[i][1] then
				v2 = trunk[i - 1]
				v3 = trunk[i]
				break
			end
		end
	end

	local v4 = not (v3[1] > v2[1]) and 0 or math.clamp((p - v2[1]) / (v3[1] - v2[1]), 0, 1)
	local function at(p2: number) -- 3 equivalent calls inferred from this helper
		return (math.rad(v2[p2] + (v3[p2] - v2[p2]) * v4))
	end
	return at(2), at(3), at(4) -- inferred equivalent call
end

function v.headFrom(p: number)
	local trunk, v2, v3 = v.trunk(p)
	local chain = Rules.DivingHeader.Chain
	local v4 = trunk - v2
	local v5 = trunk - v2 - v3
	return
		chain[1] * math.sin(trunk) + chain[2] * math.sin(v4) + chain[3] * math.sin(v5),
		chain[1] * math.cos(trunk) + chain[2] * math.cos(v4) + chain[3] * math.cos(v5)
end

function v.maxFix(p: number)
	local divingHeader = Rules.DivingHeader
	return divingHeader.AirFix + divingHeader.StandPush * math.max(0, 1 - p / divingHeader.StandFade)
end

function v.lunge(p: number)
	local divingHeader = Rules.DivingHeader
	return (math.max(math.min(p, 0) * divingHeader.Lunge, -divingHeader.LungeMax))
end

function v.flight(p: number, p2: number, p3: number)
	local lunge = v.lunge(p)
	local v2 = math.max(p2, 0.05)
	return lunge, (p - lunge + p3 * 0.5 * v2 * v2) / v2
end

function v.height(p: number, p2: number, p3: number, p4: number)
	local flight, v2 = v.flight(p, p2, p3)
	return flight + v2 * p4 - p3 * 0.5 * p4 * p4, v2 - p3 * p4
end

function v.apex(p: number, p2: number, p3: number)
	local flight, v2 = v.flight(p, p2, p3)

	if v2 <= 0 then
		return flight
	end

	local v3 = math.min(v2 / p3, p2)
	return flight + v2 * v3 - p3 * 0.5 * v3 * v3
end

function v.find(data)
	local divingHeader = Rules.DivingHeader
	local header = Rules.Header
	local family = data.family
	local now = data.now
	local minLead = data.minLead or Rules.Kick.MinLead
	local maxLead = data.maxLead or Rules.Kick.MaxLead
	local why = data.why
	local function skip(p: string) -- 10 equivalent calls inferred from this helper
		if why then
			why[p] = (why[p] or 0) + 1
		end
	end
	local gravity = Header.gravity(family)
	local v2 = unit(flat(data.aimDir), data.facing) -- inferred equivalent call
	local v3 = v2 * data.outSpeed
	local maxBallSpeed = data.maxBallSpeed or family.maxBallSpeed or 130
	local trajectory = Motion.trajectory(
		data.pos,
		data.vel,
		data.target,
		data.topSpeed,
		data.accelTime,
		data.decelTime,
		maxLead + 0.1,
		data.turn
	)
	local prep = family.prep or 0.12
	local assist = family.assist or Rules.Kick.MaxAssist
	local v4 = math.max(data.topSpeed, data.target.Magnitude, 1) / math.max(data.accelTime, 0.02)
	local v5 = flat(data.vel) -- inferred equivalent call
	local unit2

	if v5.Magnitude > 4 then
		unit2 = v5.Unit
	end

	local v6

	if data.canTurn then
		v6 = divingHeader.Ahead
	else
		v6 = divingHeader.AheadLocked
	end

	local v7 = now + minLead
	local v8 = nil

	while v7 <= now + maxLead + 1e-6 do
		local ballAt, ballVel = data.ballAt(v7)
		local height = ballAt.Y - data.pitchY

		if
			height < divingHeader.MinBallHeight
			or divingHeader.MaxBallHeight < height
			or maxBallSpeed < ballVel.Magnitude
		then
			skip("height") -- inferred equivalent call
		elseif data.zone and not data.zone(flat(ballAt)) then -- inferred equivalent call
			skip("zone") -- inferred equivalent call
		else
			local dir, v9

			if data.aimPoint then
				local v10 = flat(data.aimPoint - ballAt) -- inferred equivalent call
				dir = unit(v10, v2) -- inferred equivalent call
				local v11 = math.clamp(math.atan2(data.aimPoint.Y - ballAt.Y, (math.max(v10.Magnitude, 1))), -0.45, 0.3)
				v9 = (dir * math.cos(v11) + Vector3.new(0, 1, 0) * math.sin(v11)) * data.outSpeed
			else
				dir = v2
				v9 = v3
			end

			local v10 = Header.push(ballVel, v9, dir)
			local v11 = unit(flat(v10), dir) -- inferred equivalent call
			local v12 = ballAt - v10 * header.Contact
			local headFrom, v13 = v.headFrom(height)
			local v14 = v12.Y - v13
			local lift = v14 - data.pitchY - divingHeader.PelvisStand

			if v14 - data.pitchY < divingHeader.MinPelvis or lift < family.lift[1] or family.lift[2] < lift then
				skip("pelvis") -- inferred equivalent call
			else
				for _, ris in divingHeader.Rises do
					local takeoff = v7 - ris
					local v15 = takeoff - now

					if v15 < prep then
						skip("prep") -- inferred equivalent call
					else
						local bodyAt, v16 = Plan.bodyAt(trajectory, v15, data.target, family)
						local v17 = flat(v16) -- inferred equivalent call
						local face = unit(flat(v12) - flat(bodyAt), v11) -- inferred equivalent call

						local hip = flat(v12) - face * headFrom -- inferred equivalent call

						for _ = 1, 4 do
							local nudge = Header.nudge(
								hip - flat(bodyAt) - Header.diveCarry(v17, face) * ris, -- inferred equivalent call
								v15,
								ris,
								assist,
								v4
							)
							local v18 = flat(bodyAt) + nudge * Header.nudged(v15, nudge.Magnitude, v4) -- inferred equivalent call
							face = unit(flat(v12) - v18, face) -- inferred equivalent call

							hip = flat(v12) - face * headFrom -- inferred equivalent call
						end

						local diveCarry = Header.diveCarry(v17, face)

						if angle(face, v11) > divingHeader.NeckTurn then -- inferred equivalent call
							skip("neck") -- inferred equivalent call
						elseif
							angle(face, data.facing) <= v6 -- inferred equivalent call
							or data.canTurn and unit2 ~= nil and angle(face, unit2) <= v6 -- inferred equivalent call
						then
							if data.canTurn then
								local v18 = angle(data.facing, face) -- inferred equivalent call

								if 1.2 + 8 * v15 < v18 then
									skip("turn") -- inferred equivalent call
									continue
								end
							end

							local vector = hip - (flat(bodyAt) + diveCarry * ris) -- inferred equivalent call
							local magnitude = vector.Magnitude
							local v18, v19 = Motion.at(trajectory, v15)
							local magnitude2 = (hip - (flat(v18) + flat(v19) * ris)).Magnitude -- inferred equivalent call
							local maxFix = v.maxFix(v17.Magnitude)
							local v20

							if magnitude > 0.001 then
								local v21

								if v17.Magnitude > 1 then
									v21 = v17.Unit
								else
									local v22 = flat(data.vel) -- inferred equivalent call
									v21 = data.facing
									v21 = unit(v22, v21) -- inferred equivalent call
								end

								local v22 = math.max(flat(data.vel).Magnitude, v17.Magnitude) -- inferred equivalent call
								local v23

								if data.turn and data.turn.MinSpeed < v22 then
									v23 = math.min(v4, data.turn.Grip, data.turn.MaxRate * v22)
								else
									v23 = v4
								end

								local dot = vector:Dot(v21)
								local magnitude3 = (vector - v21 * vector:Dot(v21)).Magnitude
								local v24 = math.max(math.abs(dot) - Header.reach(v15, ris, assist, v4), 0)
								local v25 = math.max(magnitude3 - Header.reach(v15, ris, assist, v23), 0)
								v20 = math.max(math.sqrt(v24 * v24 + v25 * v25) - maxFix * header.AirShare * ris, 0)
							else
								v20 = magnitude
							end

							local nudge = Header.nudge(vector, v15, ris, assist, v4)
							local magnitude3 = nudge.Magnitude
							local v21

							if v4 * v15 < magnitude3 then
								v21 = nudge.Unit * (v4 * v15)
							else
								v21 = nudge
							end

							local vel = (hip - flat(bodyAt) - nudge * Header.nudged(v15, nudge.Magnitude, v4)) / ris -- inferred equivalent call
							local magnitude4 = vel.Magnitude

							if magnitude4 < divingHeader.MinSpeed or divingHeader.MaxSpeed < magnitude4 then
								skip("speed") -- inferred equivalent call
							else
								local magnitude5 = (vel - (diveCarry + v21)).Magnitude

								if maxFix + 1 < magnitude5 or maxFix < (diveCarry - v17).Magnitude then
									skip("push") -- inferred equivalent call
								elseif v20 < header.Reach then
									local v22 = not data.canTurn and 0 or angle(data.facing, face) * 0.3 -- inferred equivalent call
									local v23 = math.max(
										math.min(flat(data.vel).Magnitude, data.target.Magnitude) - (v17 + v21).Magnitude, -- inferred equivalent call
										0
									)
									local cost = (v7 - now) * 2.2 + v20 * v20 * 2.5 + magnitude2 * header.MoveCost + v23 * header.SlowCost + math.abs(ris - divingHeader.BestRise) * 3 + math.abs(height - divingHeader.BestHeight) * 0.15 + v22 + (family.costBias or 0)

									if not v8 or cost < v8.cost then
										v8 = {
											leg = 2,
											t = v7,
											ball = ballAt,
											ballVel = ballVel,
											hip = hip,
											vel = vel,
											face = face,
											n = v10,
											dir = dir,
											lift = lift,
											apex = math.max(v.apex(lift, ris, gravity), 0),
											rise = ris,
											takeoff = takeoff,
											air = ris + 0.6,
											height = height,
											plant = Vector3.new(hip.X, data.pitchY, hip.Z),
											plantYaw = yawOf(face), -- inferred equivalent call
											plantAt = ris,
											err = magnitude,
											cost = cost,
											family = family,
											airFix = maxFix + 1 + divingHeader.TakeoffFix
										}
									end
								else
									skip("reach") -- inferred equivalent call
								end
							end
						else
							skip("ahead") -- inferred equivalent call
						end
					end
				end
			end
		end

		v7 += 1 / 60
	end

	return v8
end

function v.over(p, p2, value: number?): boolean
	if not p2 then
		return true
	end

	local divingHeader = Rules.DivingHeader
	local v2 = value or 0

	if p2.family.header then
		return p2.t > p.t - divingHeader.HeaderSooner - v2
	end

	if p.height >= divingHeader.Waist then
		return p2.t >= p.t - divingHeader.VolleySooner - v2
	end

	return p2.t >= p.t + divingHeader.VolleySooner - v2
end

function v.errorScale(p, p2: number)
	return (math.clamp((2.6 - Header.turned(p)) / 1.6, 0, 1) * 0.5 + 1) * (math.clamp((p2 - 20) / 16, 0, 1) * 0.15 + 1)
end

function v.fallMotion(data, p: number, p2: number?, vector3: Vector3?)
	local divingHeader = Rules.DivingHeader
	local v2 = p2 or Header.gravity(data.family)
	local _, v3 = v.height(data.lift, data.rise, v2, data.rise + p)
	local vector = unit(flat(data.face), Vector3.new(0, 0, -1)) -- inferred equivalent call
	local cross = vector:Cross(Vector3.new(0, 1, 0))
	local v4 = flat(vector3 or data.vel) + vector * divingHeader.FallPush -- inferred equivalent call

	if v4.Magnitude > divingHeader.MaxSpeed then
		v4 = v4.Unit * divingHeader.MaxSpeed
	end

	return v4 + Vector3.new(0, 1, 0) * v3, -cross * divingHeader.FallSpin
end

return table.freeze(v)