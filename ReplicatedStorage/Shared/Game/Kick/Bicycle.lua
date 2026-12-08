local Rules = require(script.Parent:WaitForChild("Rules"))
local Plan = require(script.Parent:WaitForChild("Plan"))
local Header = require(script.Parent:WaitForChild("Header"))
local Dribble = script.Parent.Parent:WaitForChild("Dribble")
local Motion = require(Dribble:WaitForChild("Motion"))

local v = {}
v.FAMILY = "Bicycle"

local function flat(vector3: Vector3) -- 24 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function unit(vector3: Vector3, vector3_2: Vector3) -- 9 equivalent calls inferred from this helper
	if vector3.Magnitude > 0.0001 then
		return vector3.Unit
	end

	return vector3_2
end

local function yawOf(vector: Vector3) -- 2 equivalent calls inferred from this helper
	return (math.atan2(-vector.X, -vector.Z))
end

local function angle(vector: Vector3, vector3: Vector3) -- 4 equivalent calls inferred from this helper
	return (math.acos((math.clamp(vector:Dot(vector3), -1, 1))))
end

function v.inZone(vector3: Vector3, items, p: number?): boolean
	for _, item in items do
		if Header.inBicycleZone(vector3, item, p) then
			return true
		end
	end

	return false
end

function v.goalBehind(vector3: Vector3, vector3_2: Vector3, items, p: number?)
	local v2 = math.cos(Rules.Bicycle.BackArc)

	for _, item in items do
		if vector3_2.X * item.out < v2 and Header.inBicycleZone(vector3, item, p) then
			return item
		end
	end

	return nil
end

function v.aimFor(vector3: Vector3, vector3_2: Vector3, data)
	local bicycle = Rules.Bicycle
	local dir = unit(flat(-vector3_2), Vector3.new(data.out, 0, 0)) -- inferred equivalent call
	local v2 = data.halfWidth * bicycle.GoalInset
	local v3 = data.z

	if math.abs(dir.X) > 0.001 then
		local v4 = (data.x - vector3.X) / dir.X

		if v4 > 0 then
			v3 = math.clamp(vector3.Z + dir.Z * v4, data.z - v2, data.z + v2)
		end
	end

	local ground = data.ground or vector3.Y - 10
	local top = data.top or ground + 13.48
	local vector3_3 = Vector3.new(data.x, ground + (top - ground) * bicycle.Height, v3)
	dir = unit(flat(vector3_3 - vector3), dir) -- inferred equivalent call
	return { kind = "Point", dir = dir, point = vector3_3, atGoal = true }
end

function v.jump(p: number, p2: number)
	local bicycle = Rules.Bicycle
	local v2 = math.max(p + bicycle.Over, bicycle.MinApex)
	local v3 = math.sqrt(p2 * 2 * v2)
	return v2, v3, v3 / p2 + math.sqrt(math.max(v2 - p, 0) * 2 / p2)
end

function v.find(data)
	local bicycle = Rules.Bicycle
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
	local gravity = Header.gravity(family)
	local v2 = unit(flat(data.aimDir), -data.facing) -- inferred equivalent call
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
	local v3 = family.lift[1]
	local v4 = family.lift[2]
	local prep = family.prep or 0.16
	local assist = family.assist or Rules.Kick.MaxAssist
	local airFix = family.airFix or header.AirFix
	local v5 = math.max(data.topSpeed, data.target.Magnitude, 1) / math.max(data.accelTime, 0.02)
	local v6 = data.leg == 1 and -1 or 1

	local v7 = now + minLead
	local result = nil

	while v7 <= now + maxLead + 1e-6 do
		local ballAt, ballVel = data.ballAt(v7)
		local height = ballAt.Y - data.pitchY

		if height < bicycle.MinBallHeight or bicycle.MaxBallHeight < height or maxBallSpeed < ballVel.Magnitude then
			if why then
				why.height = (why.height or 0) + 1
			end
		else
			local dir

			if data.aimPoint then
				dir = unit(flat(data.aimPoint - ballAt), v2) -- inferred equivalent call
			else
				dir = v2
			end

			local vector

			if data.canTurn then
				vector = -dir
			else
				vector = data.facing
			end

			if data.canTurn or not (angle(vector, -dir) > bicycle.MaxTurnLocked) then -- inferred equivalent call
				local vector2 = flat(ballVel) -- inferred equivalent call

				if vector2.Magnitude > 3 and vector2:Dot(vector) > bicycle.FromBehind * vector2.Magnitude then
					if why then
						why.behind = (why.behind or 0) + 1
					end
				else
					local cross = vector:Cross(Vector3.new(0, 1, 0))
					local hip = flat(ballAt) + vector * (bicycle.Reach * math.sin(bicycle.Lean)) - cross * (v6 * bicycle.HipSide) -- inferred equivalent call
					local lift = height - bicycle.Reach * math.cos(bicycle.Lean) - bicycle.PelvisStand

					if lift < v3 or v4 < lift then
						if why then
							why.lift = (why.lift or 0) + 1
						end
					else
						local jump, _, v8 = v.jump(lift, gravity)
						local takeoff = v7 - v8
						local v9 = takeoff - now

						if v9 < prep then
							if why then
								why.prep = (why.prep or 0) + 1
							end
						else
							local v10, v11, v12, vector3, magnitude, v13, v14, magnitude2, v15, vel, v16, vel2, v17, v18, v19, magnitude3, v20, v21, v22, v23, magnitude4, v24, magnitude5, vel4, v25, vel3, v26, cost, vector3_2, v27

							if data.canTurn then
								local v28 = angle(data.facing, vector) -- inferred equivalent call

								if 1.2 + 8 * v9 < v28 then
									if why then
										why.turn = (why.turn or 0) + 1
									end
								elseif data.zone and not data.zone(hip) then
									if why then
										why.zone = (why.zone or 0) + 1
									end
								else
									v10, v11 = Plan.bodyAt(trajectory, v9, data.target, family)
									v12 = flat(v11) -- inferred equivalent call
									vector3 = hip - (flat(v10) + v12 * v8) -- inferred equivalent call
									magnitude = vector3.Magnitude
									v13, v14 = Motion.at(trajectory, v9)
									magnitude2 = (hip - (flat(v13) + flat(v14) * v8)).Magnitude -- inferred equivalent call

									if magnitude > 0.001 then
										if v12.Magnitude > 1 then
											v15 = v12.Unit
										else
											vel = data.vel
											v16 = flat(vel) -- inferred equivalent call
											v15 = data.facing
											v15 = unit(v16, v15) -- inferred equivalent call
										end

										vel2 = data.vel
										v17 = math.max(flat(vel2).Magnitude, v12.Magnitude) -- inferred equivalent call

										if data.turn and data.turn.MinSpeed < v17 then
											v18 = math.min(v5, data.turn.Grip, data.turn.MaxRate * v17)
										else
											v18 = v5
										end

										v19 = vector3:Dot(v15)
										magnitude3 = (vector3 - v15 * vector3:Dot(v15)).Magnitude
										v20 = math.max(math.abs(v19) - Header.reach(v9, v8, assist, v5), 0)
										v21 = math.max(magnitude3 - Header.reach(v9, v8, assist, v18), 0)
										v22 = math.max(
											math.sqrt(v20 * v20 + v21 * v21) - airFix * header.AirShare * v8,
											0
										)
									else
										v22 = magnitude
									end

									v23 = Header.nudge(vector3, v9, v8, assist, v5)
									magnitude4 = v23.Magnitude

									if v5 * v9 < magnitude4 then
										v24 = v23.Unit * (v5 * v9)
									else
										v24 = v23
									end

									magnitude5 = (v12 + v24).Magnitude

									if
										magnitude5 < (family.minSpeed or 0)
										or (family.maxSpeed or 1e999) < magnitude5
									then
										if why then
											why.speed = (why.speed or 0) + 1
										end
									else
										vel4 = (hip - flat(v10) - v23 * Header.nudged(v9, v23.Magnitude, v5)) / v8 -- inferred equivalent call

										if vel4.Magnitude > (family.maxLeap or 1e999) then
											if why then
												why.leap = (why.leap or 0) + 1
											end
										elseif v22 < header.Reach then
											v25 = not data.canTurn and 0 or angle(data.facing, vector) * 0.3 -- inferred equivalent call
											vel3 = data.vel
											v26 = math.max(
												math.min(flat(vel3).Magnitude, data.target.Magnitude) - magnitude5, -- inferred equivalent call
												0
											)
											cost = (v7 - now) * 2.2 + v22 * v22 * 2.5 + magnitude2 * header.MoveCost + v26 * header.SlowCost + math.abs(height - bicycle.BestHeight) * 0.5 + v25 + (family.costBias or 0)

											if not result or cost < result.cost then
												vector3_2 = Vector3.new(
													hip.X,
													data.pitchY + bicycle.PelvisStand + lift,
													hip.Z
												)
												result = {
													leg = data.leg,
													t = v7,
													ball = ballAt,
													ballVel = ballVel,
													hip = hip,
													vel = vel4,
													face = vector,
													n = 0,
													dir = 0,
													lift = 0,
													apex = 0,
													rise = 0,
													takeoff = 0,
													air = 0,
													height = 0,
													plant = 0,
													plantYaw = 0,
													plantAt = 0,
													err = 0,
													cost = 0,
													family = 0
												}

												v27 = ballAt - vector3_2
												result.n = unit(v27, Vector3.new(0, 1, 0)) -- inferred equivalent call
												result.dir = dir
												result.lift = lift
												result.apex = jump
												result.rise = v8
												result.takeoff = takeoff

												result.air = v8 * 2
												result.height = height
												result.plant = Vector3.new(hip.X, data.pitchY, hip.Z)
												result.plantYaw = yawOf(vector) -- inferred equivalent call
												result.plantAt = v8
												result.err = magnitude
												result.cost = cost
												result.family = family
											end
										elseif why then
											why.reach = (why.reach or 0) + 1
										end
									end
								end
							elseif data.zone and not data.zone(hip) then
								if why then
									why.zone = (why.zone or 0) + 1
								end
							else
								v10, v11 = Plan.bodyAt(trajectory, v9, data.target, family)
								v12 = flat(v11) -- inferred equivalent call
								vector3 = hip - (flat(v10) + v12 * v8) -- inferred equivalent call
								magnitude = vector3.Magnitude
								v13, v14 = Motion.at(trajectory, v9)
								magnitude2 = (hip - (flat(v13) + flat(v14) * v8)).Magnitude -- inferred equivalent call

								if magnitude > 0.001 then
									if v12.Magnitude > 1 then
										v15 = v12.Unit
									else
										vel = data.vel
										v16 = flat(vel) -- inferred equivalent call
										v15 = data.facing
										v15 = unit(v16, v15) -- inferred equivalent call
									end

									vel2 = data.vel
									v17 = math.max(flat(vel2).Magnitude, v12.Magnitude) -- inferred equivalent call

									if data.turn and data.turn.MinSpeed < v17 then
										v18 = math.min(v5, data.turn.Grip, data.turn.MaxRate * v17)
									else
										v18 = v5
									end

									v19 = vector3:Dot(v15)
									magnitude3 = (vector3 - v15 * vector3:Dot(v15)).Magnitude
									v20 = math.max(math.abs(v19) - Header.reach(v9, v8, assist, v5), 0)
									v21 = math.max(magnitude3 - Header.reach(v9, v8, assist, v18), 0)
									v22 = math.max(math.sqrt(v20 * v20 + v21 * v21) - airFix * header.AirShare * v8, 0)
								else
									v22 = magnitude
								end

								v23 = Header.nudge(vector3, v9, v8, assist, v5)
								magnitude4 = v23.Magnitude

								if v5 * v9 < magnitude4 then
									v24 = v23.Unit * (v5 * v9)
								else
									v24 = v23
								end

								magnitude5 = (v12 + v24).Magnitude

								if magnitude5 < (family.minSpeed or 0) or (family.maxSpeed or 1e999) < magnitude5 then
									if why then
										why.speed = (why.speed or 0) + 1
									end
								else
									vel4 = (hip - flat(v10) - v23 * Header.nudged(v9, v23.Magnitude, v5)) / v8 -- inferred equivalent call

									if vel4.Magnitude > (family.maxLeap or 1e999) then
										if why then
											why.leap = (why.leap or 0) + 1
										end
									elseif v22 < header.Reach then
										v25 = not data.canTurn and 0 or angle(data.facing, vector) * 0.3 -- inferred equivalent call
										vel3 = data.vel
										v26 = math.max(
											math.min(flat(vel3).Magnitude, data.target.Magnitude) - magnitude5, -- inferred equivalent call
											0
										)
										cost = (v7 - now) * 2.2 + v22 * v22 * 2.5 + magnitude2 * header.MoveCost + v26 * header.SlowCost + math.abs(height - bicycle.BestHeight) * 0.5 + v25 + (family.costBias or 0)

										if not result or cost < result.cost then
											vector3_2 = Vector3.new(
												hip.X,
												data.pitchY + bicycle.PelvisStand + lift,
												hip.Z
											)
											result = {
												leg = data.leg,
												t = v7,
												ball = ballAt,
												ballVel = ballVel,
												hip = hip,
												vel = vel4,
												face = vector,
												n = 0,
												dir = 0,
												lift = 0,
												apex = 0,
												rise = 0,
												takeoff = 0,
												air = 0,
												height = 0,
												plant = 0,
												plantYaw = 0,
												plantAt = 0,
												err = 0,
												cost = 0,
												family = 0
											}

											v27 = ballAt - vector3_2
											result.n = unit(v27, Vector3.new(0, 1, 0)) -- inferred equivalent call
											result.dir = dir
											result.lift = lift
											result.apex = jump
											result.rise = v8
											result.takeoff = takeoff

											result.air = v8 * 2
											result.height = height
											result.plant = Vector3.new(hip.X, data.pitchY, hip.Z)
											result.plantYaw = yawOf(vector) -- inferred equivalent call
											result.plantAt = v8
											result.err = magnitude
											result.cost = cost
											result.family = family
										end
									elseif why then
										why.reach = (why.reach or 0) + 1
									end
								end
							end
						end
					end
				end
			elseif why then
				why.locked = (why.locked or 0) + 1
			end
		end

		v7 += 1 / 60
	end

	return result
end

function v.errorScale(p, p2: number)
	local bicycle = Rules.Bicycle
	return (math.abs((p.height or bicycle.BestHeight) - bicycle.BestHeight) * 0.25 + 1) * (math.clamp((p2 - 10) / 10, 0, 1) * 0.2 + 1)
end

function v.fallMotion(data, p: number, p2: number?, vector3: Vector3?)
	local bicycle = Rules.Bicycle
	local v2 = p2 or Header.gravity(data.family)
	local _, v3 = v.jump(data.lift, v2)
	local v4 = v3 - v2 * (data.rise + p)
	local cross = unit(flat(data.face), Vector3.new(0, 0, -1)):Cross(Vector3.new(0, 1, 0)) -- inferred equivalent call
	return flat(vector3 or data.vel) + Vector3.new(0, 1, 0) * v4, cross * bicycle.FallSpin -- inferred equivalent call
end

return table.freeze(v)