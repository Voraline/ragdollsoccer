local Rules = require(script.Parent:WaitForChild("Rules"))
local Plan = require(script.Parent:WaitForChild("Plan"))
local Dribble = script.Parent.Parent:WaitForChild("Dribble")
local Motion = require(Dribble:WaitForChild("Motion"))

local v = {}

v.FAMILIES = table.freeze({ "Header", "JumpHeader", "RunningHeader" })

local function flat(vector3: Vector3) -- 36 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function unit(vector3: Vector3, vector3_2: Vector3) -- 11 equivalent calls inferred from this helper
	if vector3.Magnitude > 0.0001 then
		return vector3.Unit
	end

	return vector3_2
end

local function yawOf(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (math.atan2(-vector3.X, -vector3.Z))
end

local function angle(vector: Vector3, vector3: Vector3) -- 6 equivalent calls inferred from this helper
	return (math.acos((math.clamp(vector:Dot(vector3), -1, 1))))
end

local function toward(vector: Vector3, unit2: Vector3, p: number) -- 1 equivalent call inferred from this helper
	local v2 = math.atan2(vector:Cross(unit2).Y, (vector:Dot(unit2))) * p

	return CFrame.Angles(0, v2, 0) * vector
end

v.toward = toward

function v.inBicycleZone(vector3: Vector3, data, value: number?): boolean
	local bicycle = Rules.Bicycle
	local halfWidth = data.halfWidth
	local v2 = bicycle.Near * halfWidth
	local v3 = bicycle.Far * halfWidth
	local v4 = bicycle.Across * halfWidth
	local v5 = (v3 - v2) / 2

	local v6 = (data.x - vector3.X) * data.out
	local v7 = math.abs(vector3.Z - data.z)
	local v8 = v6 - (v2 + v3) / 2
	local v9 = math.max(v7 - (v4 - v5), 0)
	return v8 * v8 + v9 * v9 <= (v5 + (value or 0)) ^ 2
end

function v.inZone(vector3: Vector3, items, value: number?): boolean
	for _, item in items do
		local v2 = Rules.Header.ZoneRatio * item.halfWidth + (value or 0)
		local v3 = vector3.X - item.x
		local v4 = vector3.Z - item.z

		if v3 * item.out <= 1 and v3 * v3 + v4 * v4 <= v2 * v2 or v.inBicycleZone(vector3, item, value) then
			return true
		end
	end

	return false
end

function v.aimFor(p, vector3: Vector3, vector: Vector3, items)
	local header = Rules.Header

	if p.atGoal then
		return p
	end

	local v2 = 1e999
	local v3 = nil

	for _, item in items do
		local magnitude = (Vector3.new(item.x, 0, item.z) - flat(vector3)).Magnitude -- inferred equivalent call

		if not (magnitude < v2) then
			continue
		end

		v3 = item
		v2 = magnitude
	end

	if not v3 then
		return p
	end

	local function clear() -- 2 equivalent calls inferred from this helper
		return {
			kind = "Loft",
			dir = vector,
			loft = math.max(p.loft or 0, header.ClearLoft),
			atGoal = false
		}
	end

	if vector.X * v3.out < math.cos(header.LineArc) then
		return clear() -- inferred equivalent call
	end

	local v4 = v3.halfWidth * header.GoalInset
	local function off(p2: number) -- 2 equivalent calls inferred from this helper
		return angle(unit(Vector3.new(v3.x - vector3.X, 0, p2 - vector3.Z), vector), vector) -- inferred equivalent call
	end

	local v5 = off(v3.z - v4) -- inferred equivalent call
	local v6

	if v5 < off(v3.z + v4) then -- inferred equivalent call
		v6 = v3.z - v4
	else
		v6 = v3.z + v4
	end

	if math.abs(vector.X) > 0.001 then
		local v7 = (v3.x - vector3.X) / vector.X
		local v8 = vector3.Z + vector.Z * v7

		if v7 > 0 and math.abs(v8 - v3.z) < v4 then
			v6 = v8
		end
	end

	local ground = v3.ground or vector3.Y - 0.84
	local top = v3.top or ground + 10
	local vector3_2 = Vector3.new(v3.x, ground + (top - ground) * header.GoalHeight, v6)
	local dir = unit(flat(vector3_2 - vector3), vector) -- inferred equivalent call

	if vector:Dot(dir) < math.cos(header.GoalArc) then
		return clear() -- inferred equivalent call
	end

	return { kind = "Point", dir = dir, point = vector3_2, atGoal = true }
end

function v.outLaunch(p, p2)
	if p2.kind ~= "Loft" then
		return nil
	end

	local loftLaunch = p.loftLaunch or p.launch
	return loftLaunch[1] + (loftLaunch[2] - loftLaunch[1]) * math.clamp(p2.loft or 0.5, 0, 1)
end

function v.gravity(p)
	return p.gravity or Rules.Header.Gravity
end

function v.jump(p: number, p2: number, p3: number?)
	local v2 = p3 or Rules.Header.Gravity
	local v3 = math.sqrt(2 * v2 * math.max(p, 0))
	return v3, (v3 - math.sqrt((math.max(v3 * v3 - 2 * v2 * p2, 0)))) / v2, v3 * 2 / v2
end

function v.push(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	local header = Rules.Header
	local v2 = unit(vector3_2 - vector3, vector3_3) -- inferred equivalent call
	local v3 = math.clamp(v2.Y, -header.MaxDown, header.MaxUp)
	vector3_3 = unit(flat(v2), vector3_3) -- inferred equivalent call
	return vector3_3 * math.sqrt(1 - v3 * v3) + Vector3.new(0, 1, 0) * v3
end

function v.faceFor(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	local header = Rules.Header
	local v2 = unit(flat(vector3), Vector3.new(0, 0, -1)) -- inferred equivalent call
	local v3 = flat(-vector3_2) -- inferred equivalent call

	if v3.Magnitude < 1 then
		return v2
	end

	local unit2 = v3.Unit
	return toward( -- inferred equivalent call
		v2,
		unit2,
		math.clamp((angle(unit(flat(vector3_3), v2), unit2) - header.FaceFrom) / 1, 0, 1) * header.FaceShare -- inferred equivalent call
	)
end

function v.nudged(p: number, p2: number, p3: number)
	return math.max(p - p2 / (p3 * 2), p * 0.25) * 0.9
end

function v.nudge(vector3: Vector3, p: number, p2: number, p3: number, p4: number)
	local magnitude = vector3.Magnitude

	if magnitude < 0.0001 then
		return Vector3.new(0, 0, 0)
	end

	local v2 = math.min(magnitude / (p * 0.9 + p2), p3)
	local v3 = math.min(magnitude / (v.nudged(p, v2, p4) + p2), p3)
	return vector3.Unit * v3
end

function v.reach(p: number, p2: number, p3: number, p4: number)
	local v2

	if p4 * p <= p3 then
		v2 = p4 * 0.5 * p * p
		p3 = p4 * p
	else
		local v3 = p3 / p4
		v2 = p3 * 0.5 * v3 + p3 * (p - v3)
	end

	return (v2 + p3 * p2) * 0.9
end

function v.find(data)
	local header = Rules.Header
	local family = data.family
	local now = data.now
	local minLead = data.minLead or Rules.Kick.MinLead
	local maxLead = data.maxLead or Rules.Kick.MaxLead
	local why = data.why
	local function skip(p: string)
		if why then
			why[p] = (why[p] or 0) + 1
		end
	end
	local gravity = v.gravity(family)
	local v2 = unit(flat(data.aimDir), data.facing) -- inferred equivalent call
	local outLaunch = data.outLaunch or 0
	local v3 = (v2 * math.cos(outLaunch) + Vector3.new(0, 1, 0) * math.sin(outLaunch)) * data.outSpeed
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
	local v4 = family.lift[1]
	local v5 = family.lift[2]
	local prep = family.prep or 0.2
	local assist = family.assist or Rules.Kick.MaxAssist
	local v6 = math.max(data.topSpeed, data.target.Magnitude, 1) / math.max(data.accelTime, 0.02)
	local v7

	if data.canTurn then
		v7 = header.MaxTurn
	else
		v7 = header.MaxTurnLocked
	end

	local v8 = now + minLead
	local v9 = nil

	while v8 <= now + maxLead + 1e-6 do
		local ballAt, ballVel = data.ballAt(v8)

		if ballAt.Y - data.pitchY < header.MinBallHeight or maxBallSpeed < ballVel.Magnitude then
			if why then
				why.height = (why.height or 0) + 1
			end
		else
			local dir, v10

			if data.aimPoint then
				local v11 = flat(data.aimPoint - ballAt) -- inferred equivalent call
				dir = unit(v11, v2) -- inferred equivalent call
				local v12 = math.clamp(math.atan2(data.aimPoint.Y - ballAt.Y, (math.max(v11.Magnitude, 1))), -0.5, 0.3)
				v10 = (dir * math.cos(v12) + Vector3.new(0, 1, 0) * math.sin(v12)) * data.outSpeed
			else
				dir = v2
				v10 = v3
			end

			local v11 = v.push(ballVel, v10, dir)
			local v12 = ballAt - v11 * header.Contact
			local v13 = v12.Y - data.pitchY
			local v14

			if family.jump == "none" then
				v14 = header.HeadStandDown
			else
				v14 = header.HeadStand
			end

			local lift = v13 - v14

			if lift < v4 or v5 < lift then
				local v15 = family.name .. " lift"

				if why then
					why[v15] = (why[v15] or 0) + 1
				end
			else
				local v15 = unit(flat(v11), dir) -- inferred equivalent call
				local face

				if data.canTurn then
					face = v.faceFor(v11, ballVel, dir)
				else
					face = data.facing
				end

				if v7 < angle(face, v15) then -- inferred equivalent call
					if why then
						why.turn = (why.turn or 0) + 1
					end
				else
					local v16, apex, air

					if family.jump == "none" then
						v16 = 0
						apex = 0
						air = 0
					else
						apex = math.max(math.min(lift + header.ApexOver, v5 + 0.1), lift)
						local _
						_, v16, air = v.jump(apex, lift, gravity)
					end

					local takeoff = v8 - v16

					if takeoff - now < prep then
						local v17 = family.name .. " prep"

						if why then
							why[v17] = (why[v17] or 0) + 1
						end
					else
						local v17 = takeoff - now
						local v18, v19, v20, v21, hip, vector, magnitude, v22, v23, magnitude2, v24, vel, v25, vel2, v26, v27, v28, magnitude3, v29, v30, v31, v32, magnitude4, v41, magnitude5, v42, vel4, v44, v45, vel3, v46, cost, v48

						if family.jump == "two" then
							if flat(data.vel).Magnitude - (family.maxSpeed or 1e999) > header.BrakeMax * v17 then -- inferred equivalent call
								local v49 = family.name .. " brake"

								if why then
									why[v49] = (why[v49] or 0) + 1
								end
							else
								v18, v19 = Plan.bodyAt(trajectory, v17, data.target, family)
								v20 = flat(v19) -- inferred equivalent call
								v21 = flat(v18) + v20 * v16 -- inferred equivalent call
								hip = flat(v12) - face * header.HeadAhead - v20 * header.HeadAheadPerSpeed -- inferred equivalent call

								if data.zone and not data.zone(hip) then
									if why then
										why.zone = (why.zone or 0) + 1
									end
								else
									vector = hip - v21
									magnitude = vector.Magnitude

									v22, v23 = Motion.at(trajectory, v17)
									magnitude2 = (hip - (flat(v22) + flat(v23) * v16)).Magnitude -- inferred equivalent call

									if magnitude > 0.001 then
										if v20.Magnitude > 1 then
											v24 = v20.Unit
										else
											vel = data.vel
											v25 = flat(vel) -- inferred equivalent call
											v24 = data.facing
											v24 = unit(v25, v24) -- inferred equivalent call
										end

										vel2 = data.vel
										v26 = math.max(flat(vel2).Magnitude, v20.Magnitude) -- inferred equivalent call

										if data.turn and data.turn.MinSpeed < v26 then
											v27 = math.min(v6, data.turn.Grip, data.turn.MaxRate * v26)
										else
											v27 = v6
										end

										v28 = vector:Dot(v24)
										magnitude3 = (vector - v24 * vector:Dot(v24)).Magnitude
										v29 = math.max(math.abs(v28) - v.reach(v17, v16, assist, v6), 0)
										v30 = math.max(magnitude3 - v.reach(v17, v16, assist, v27), 0)

										v31 = math.max(
											math.sqrt(v29 * v29 + v30 * v30) - (family.jump == "none" and 0 or header.AirFix * header.AirShare * v16),
											0
										)
									else
										v31 = magnitude
									end

									v32 = v.nudge(vector, v17, v16, assist, v6)
									magnitude4 = v32.Magnitude

									if v6 * v17 < magnitude4 then
										v41 = v32.Unit * (v6 * v17)
									else
										v41 = v32
									end

									magnitude5 = (v20 + v41).Magnitude

									if
										magnitude5 < (family.minSpeed or 0)
										or (family.maxSpeed or 1e999) < magnitude5
									then
										v42 = family.name .. " speed"

										if why then
											why[v42] = (why[v42] or 0) + 1
										end
									else
										if v16 > 0 then
											vel4 = (hip - flat(v18) - v32 * v.nudged(v17, v32.Magnitude, v6)) / v16 -- inferred equivalent call
										else
											vel4 = v20 + v41
										end

										if v31 < header.Reach then
											v44 = not data.canTurn and 0 or angle(data.facing, face) * 0.3 -- inferred equivalent call

											v45 = family.jump == "none" and 0.08 or header.JumpLiftCost

											vel3 = data.vel
											v46 = math.max(
												math.min(flat(vel3).Magnitude, data.target.Magnitude) - magnitude5, -- inferred equivalent call
												0
											)
											cost = (v8 - now) * 2.2 + v31 * v31 * 2.5 + magnitude2 * header.MoveCost + v46 * header.SlowCost + math.max(lift, 0) * v45 + v44 + (family.costBias or 0)
											v9 = (not v9 or cost < v9.cost) and {
												leg = 2,
												t = v8,
												ball = ballAt,
												ballVel = ballVel,
												hip = hip,
												vel = vel4,
												face = face,
												n = v11,
												dir = dir,
												lift = lift,
												apex = apex,
												rise = v16,
												takeoff = takeoff,
												air = air,
												plant = Vector3.new(hip.X, data.pitchY, hip.Z),
												plantYaw = yawOf(face), -- inferred equivalent call
												plantAt = v16,
												err = magnitude,
												cost = cost,
												family = family
											} or v9
										else
											v48 = family.name .. " reach"

											if why then
												why[v48] = (why[v48] or 0) + 1
											end
										end
									end
								end
							end
						else
							v18, v19 = Plan.bodyAt(trajectory, v17, data.target, family)
							v20 = flat(v19) -- inferred equivalent call
							v21 = flat(v18) + v20 * v16 -- inferred equivalent call
							hip = flat(v12) - face * header.HeadAhead - v20 * header.HeadAheadPerSpeed -- inferred equivalent call

							if data.zone and not data.zone(hip) then
								if why then
									why.zone = (why.zone or 0) + 1
								end
							else
								vector = hip - v21
								magnitude = vector.Magnitude

								v22, v23 = Motion.at(trajectory, v17)
								magnitude2 = (hip - (flat(v22) + flat(v23) * v16)).Magnitude -- inferred equivalent call

								if magnitude > 0.001 then
									if v20.Magnitude > 1 then
										v24 = v20.Unit
									else
										vel = data.vel
										v25 = flat(vel) -- inferred equivalent call
										v24 = data.facing
										v24 = unit(v25, v24) -- inferred equivalent call
									end

									vel2 = data.vel
									v26 = math.max(flat(vel2).Magnitude, v20.Magnitude) -- inferred equivalent call

									if data.turn and data.turn.MinSpeed < v26 then
										v27 = math.min(v6, data.turn.Grip, data.turn.MaxRate * v26)
									else
										v27 = v6
									end

									v28 = vector:Dot(v24)
									magnitude3 = (vector - v24 * vector:Dot(v24)).Magnitude
									v29 = math.max(math.abs(v28) - v.reach(v17, v16, assist, v6), 0)
									v30 = math.max(magnitude3 - v.reach(v17, v16, assist, v27), 0)

									v31 = math.max(
										math.sqrt(v29 * v29 + v30 * v30) - (family.jump == "none" and 0 or header.AirFix * header.AirShare * v16),
										0
									)
								else
									v31 = magnitude
								end

								v32 = v.nudge(vector, v17, v16, assist, v6)
								magnitude4 = v32.Magnitude

								if v6 * v17 < magnitude4 then
									v41 = v32.Unit * (v6 * v17)
								else
									v41 = v32
								end

								magnitude5 = (v20 + v41).Magnitude

								if magnitude5 < (family.minSpeed or 0) or (family.maxSpeed or 1e999) < magnitude5 then
									v42 = family.name .. " speed"

									if why then
										why[v42] = (why[v42] or 0) + 1
									end
								else
									if v16 > 0 then
										vel4 = (hip - flat(v18) - v32 * v.nudged(v17, v32.Magnitude, v6)) / v16 -- inferred equivalent call
									else
										vel4 = v20 + v41
									end

									if v31 < header.Reach then
										v44 = not data.canTurn and 0 or angle(data.facing, face) * 0.3 -- inferred equivalent call

										v45 = family.jump == "none" and 0.08 or header.JumpLiftCost

										vel3 = data.vel
										v46 = math.max(
											math.min(flat(vel3).Magnitude, data.target.Magnitude) - magnitude5, -- inferred equivalent call
											0
										)
										cost = (v8 - now) * 2.2 + v31 * v31 * 2.5 + magnitude2 * header.MoveCost + v46 * header.SlowCost + math.max(lift, 0) * v45 + v44 + (family.costBias or 0)
										v9 = (not v9 or cost < v9.cost) and {
											leg = 2,
											t = v8,
											ball = ballAt,
											ballVel = ballVel,
											hip = hip,
											vel = vel4,
											face = face,
											n = v11,
											dir = dir,
											lift = lift,
											apex = apex,
											rise = v16,
											takeoff = takeoff,
											air = air,
											plant = Vector3.new(hip.X, data.pitchY, hip.Z),
											plantYaw = yawOf(face), -- inferred equivalent call
											plantAt = v16,
											err = magnitude,
											cost = cost,
											family = family
										} or v9
									else
										v48 = family.name .. " reach"

										if why then
											why[v48] = (why[v48] or 0) + 1
										end
									end
								end
							end
						end
					end
				end
			end
		end

		v8 += 1 / 60
	end

	return v9
end

function v.steer(data)
	if data.rise <= 0 then
		return data
	end

	return {
		t = data.takeoff,
		hip = data.hip - data.vel * data.rise,
		family = data.family
	}
end

function v.assist(data, p: number, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number, p3: number, p4: number, p5)
	local family = data.family
	local rise = data.rise
	local v2 = if rise > 0 then data.takeoff else data.t
	local v3 = v2 - p
	local v4 = flat(Plan.approach(vector3_3, family, (math.max(v3, 0)))) -- inferred equivalent call

	if v3 <= 0.02 then
		if family.dive then
			return (v.flightVel(data, p, vector3, vector3_2))
		end

		return v4
	else
		local trajectory = Motion.trajectory(vector3, vector3_2, vector3_3, p2, p3, p4, v3, p5)
		local bodyAt, v5 = Plan.bodyAt(trajectory, v3, vector3_3, family)

		if family.dive then
			v5 = v.diveCarry(flat(v5), data.face) -- inferred equivalent call
		end

		local v6 = flat(data.hip - bodyAt - v5 * rise) -- inferred equivalent call
		local v7 = math.max(p2, vector3_3.Magnitude, 1) / math.max(p3, 0.02)
		return v4 + v.nudge(v6, math.max(v3, 0.05), rise, family.assist or Rules.Kick.MaxAssist, v7)
	end
end

function v.diveCarry(vector: Vector3, vector3: Vector3)
	local dot = vector:Dot(vector3)
	local carryMin = Rules.DivingHeader.CarryMin

	if carryMin <= dot then
		return vector
	end

	return vector + vector3 * (carryMin - dot)
end

function v.flightVel(data, p: number, vector3: Vector3, vector3_2: Vector3)
	local v2 = data.t - p

	if v2 <= 0.02 then
		return flat(vector3_2) -- inferred equivalent call
	end

	local v3 = flat(data.hip - vector3) / v2 - flat(vector3_2) -- inferred equivalent call

	local airFix = data.airFix or data.family.airFix or Rules.Header.AirFix

	if airFix < v3.Magnitude then
		v3 = v3.Unit * airFix
	end

	return flat(vector3_2) + v3 -- inferred equivalent call
end

function v.choose(p, p2: string?, p3: number)
	local header = Rules.Header
	local header2 = p.Header
	local v2 = nil

	for _, v3 in v.FAMILIES do
		local v4 = p[v3]

		if not (v4 and v4.family.jump ~= "none") then
			continue
		end

		if v3 == p2 then
			v2 = v4
			break
		elseif not v2 or v4.cost < v2.cost then
			v2 = v4
		end
	end

	if p2 and v2 and v2.family.name == p2 and v2.lift >= header.JumpKeep then
		return v2
	end

	if
		p2 == "Header"
		and header2
		and not (v2 and v2.lift >= header.JumpMin and v2.t < header2.t - header.JumpSooner and v2.takeoff - p3 >= (v2.family.prep or 0.2) + header.JumpSpare)
	then
		return header2
	end

	if v2 and v2.lift >= header.JumpMin and (not header2 or v2.t <= header2.t + 0.02) then
		return v2
	end

	return header2 or v2
end

function v.turned(p)
	local v2 = flat(p.ballVel) -- inferred equivalent call

	if v2.Magnitude < 5 then
		return 3.141592653589793
	end

	return angle(v2.Unit, p.dir) -- inferred equivalent call
end

function v.errorScale(p, p2: number)
	return (math.clamp((2.6 - v.turned(p)) / 1.6, 0, 1) * 0.5 + 1) * (math.clamp((p2 - 18) / 12, 0, 1) * 0.2 + 1)
end

function v.label(p, p2: string?)
	if p2 == "Pass" then
		return "HEADED PASS"
	elseif p2 == "Lead" then
		return "HEADED THROUGH"
	elseif p2 == "Cross" then
		return "HEADED CROSS"
	end

	if v.turned(p) < 2.3 then
		return "GLANCING HEADER"
	end

	return p.family.label
end

return table.freeze(v)