local Rules = require(script.Parent:WaitForChild("Rules"))
local Dribble = script.Parent.Parent:WaitForChild("Dribble")
local Motion = require(Dribble:WaitForChild("Motion"))
local TouchPlanner = require(Dribble:WaitForChild("TouchPlanner"))

local v = {}

local v2 = { -1, 1 }
local v3 = { 0, 0.5 }

local function flat(vector3: Vector3) -- 35 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function yawOf(vector: Vector3) -- 1 equivalent call inferred from this helper
	return (math.atan2(-vector.X, -vector.Z))
end

function v.reach(p, p2: number)
	local reach = p.reach

	if not reach then
		return Rules.Kick.BallAhead, Rules.Kick.BallSide, 0, 0
	end

	local v4 = reach[1]
	local v5 = v4[2]
	local v6 = v4[3]

	if not (v4[1] < p2) then
		return v5, v6, v5 - v4[2], v6 - v4[3]
	end

	v5 = reach[#reach][2]
	v6 = reach[#reach][3]

	for i = 2, #reach do
		local v7 = reach[i - 1]
		local v8 = reach[i]

		if p2 <= v8[1] then
			local v9 = (p2 - v7[1]) / math.max(v8[1] - v7[1], 1e-6)
			v5 = v7[2] + (v8[2] - v7[2]) * v9
			v6 = v7[3] + (v8[3] - v7[3]) * v9
			break
		end
	end

	return v5, v6, v5 - v4[2], v6 - v4[3]
end

function v.spots(vector3: Vector3, vector: Vector3, p: number, data, value: number?, value2: number?, vector3_2: Vector3?)
	vector = data.faceRun and vector3_2 or vector
	local v4 = vector:Cross(Vector3.new(0, 1, 0)) * v2[p]
	local reach, v5, v6, v7 = v.reach(data, value2 or 0)
	local v8 = flat(vector3) - vector * reach - v4 * v5 -- inferred equivalent call
	local v9 = flat(vector3) - vector * (data.plantBehind + v6) - v4 * (data.plantSide + v7) -- inferred equivalent call
	return
		v8,
		Vector3.new(v9.X, value or 0, v9.Z),
		yawOf(vector) + (data.name ~= "Finesse" and 0 or v2[p] * 0.3141592653589793) -- inferred equivalent call
end

function v.runFoot(p, vector: Vector3, vector2: Vector3, p2: number): boolean
	local dot = vector:Dot(vector2:Cross(Vector3.new(0, 1, 0)) * v2[p2])
	local faceRun = p.faceRun

	if faceRun == "back" then
		return -Rules.Kick.Run.BackCross < dot
	elseif faceRun == "across" then
		return dot < -Rules.Kick.Run.SideMin
	end

	return faceRun ~= "out" or Rules.Kick.Run.SideMin < dot
end

function v.around(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number)
	local v4 = flat(vector3) -- inferred equivalent call
	local v5 = flat(vector3_2) -- inferred equivalent call
	local v6 = flat(vector3_3) -- inferred equivalent call
	local vector = v5 - v4
	local dot = vector:Dot(vector)

	if dot < 1e-6 then
		return nil, 0
	end

	local v7 = (v6 - v4):Dot(vector) / dot

	if v7 <= 0 or v7 >= 1 then
		return nil, 0
	end

	local v8 = v4 + vector * v7 - v6
	local magnitude = v8.Magnitude

	if p <= magnitude then
		return nil, 0
	end

	local v9

	if magnitude > 0.001 then
		v9 = v8 / magnitude
	else
		v9 = vector:Cross(Vector3.new(0, 1, 0)).Unit
	end

	local v10 = v6 + v9 * p
	return v10, (v10 - v4).Magnitude + (v5 - v10).Magnitude - math.sqrt(dot)
end

function v.toward(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3?, vector3_5: Vector3?, p: number?, p2: number, p3: number, p4: number, p5: number)
	local v4 = flat(vector3) -- inferred equivalent call
	local v5 = flat(vector3_2) -- inferred equivalent call
	local v6 = flat(vector3_3) - v4 -- inferred equivalent call

	local v7 = math.max(p2, 1 / 60)

	if vector3_4 and vector3_5 and p then
		local v8 = v4 - flat(vector3_4) -- inferred equivalent call
		local v9 = flat(vector3_3) - flat(vector3_5) -- inferred equivalent call

		local around, v10 = v.around(v8, v9, Vector3.new(0, 0, 0), p)
		local v11

		if around then
			v11 = around - v8
		end

		if v11 and v11.Magnitude > 0.001 then
			v6 = flat(vector3_5 - vector3_4) + v11.Unit * ((v9 - v8).Magnitude + v10) -- inferred equivalent call
		end
	end

	local v8 = v6 - v5 * v7
	local magnitude = v8.Magnitude

	if magnitude < 0.0001 and v5.Magnitude <= p5 then
		return v5, 0, v5
	end

	local v9 = not (magnitude > 0.0001) and Vector3.new(0, 0, 0) or v8 / magnitude
	local v10 = v5
	local v11 = p3
	local v12 = 1

	for _ = 1, 2 do
		v12 = math.max(v11, 1) / math.max(p4, 0.02)
		local v13

		if magnitude < v12 * v7 * v7 / 2 then
			v13 = v12 * (v7 - math.sqrt(v7 * v7 - 2 * magnitude / v12))
		else
			v13 = v12 * v7
		end

		v10 = v5 + v9 * v13
		v11 = math.max(p3, (math.min(v10.Magnitude, p5)))
	end

	if p5 < v10.Magnitude then
		v10 = v10.Unit * p5
		v12 = math.max(p3, p5, 1) / math.max(p4, 0.02)
	end

	local v13 = v10 - v5
	local magnitude2 = v13.Magnitude

	if magnitude2 < 1e-6 then
		return v10, (v6 - v5 * v7).Magnitude, v10
	end

	local v14 = math.min(magnitude2 / v12, v7)
	return
		v10,
		(v6 - (v5 * v7 + v13 * (v12 * v14 * (v7 - v14 / 2) / magnitude2))).Magnitude,
		v5 + v13 * (v12 * v14 / magnitude2)
end

function v.plantLead(data, p: number, flag: boolean?)
	local v4 = math.clamp((p - 4) / 10, 0, 1)
	local standPlant = data.standPlant or 0.2

	if flag then
		standPlant = math.min(standPlant, Rules.Kick.Prompt.StandPlant)
	end

	local v5 = standPlant + (data.plantAt - standPlant) * v4
	local v6

	if data.reach then
		v6 = data.reach[1][2]
	else
		v6 = Rules.Kick.BallAhead
	end

	local v7 = Rules.Kick.PlantReach - v6 + data.plantBehind

	if p > 1 then
		return (math.min(v5, (math.max(v7 / p, 0.05))))
	end

	return v5
end

function v.approach(vector3: Vector3, p, p2: number, p3: number?)
	local magnitude = vector3.Magnitude
	local v4 = p3 or p.approach

	if magnitude <= v4 then
		return vector3
	end

	return vector3 * ((v4 + (magnitude - v4) * math.clamp(p2 / Rules.Kick.Brake, 0, 1)) / magnitude)
end

function v.carry(vector3: Vector3, p, p2: number, p3: number?)
	local magnitude = vector3.Magnitude
	local v4 = p3 or p.approach

	if magnitude <= v4 then
		return vector3
	end

	return vector3 * ((v4 + (magnitude - v4) * math.clamp((p2 - 0.15) / 0.4, 0, 1)) / magnitude)
end

function v.bodyAt(p, p2: number, vector3: Vector3, p3, p4: number?)
	local magnitude = vector3.Magnitude
	local v4 = p4 or p3.approach

	if magnitude <= v4 or p2 <= 0 then
		return Motion.at(p, p2)
	end

	local v5 = math.min(Rules.Kick.Brake, p2)
	local v6, v7 = Motion.at(p, p2 - v5)
	local magnitude2 = v7.Magnitude

	local v8 = math.min(magnitude2, v4 + (magnitude - v4) * v5 / Rules.Kick.Brake)
	local v9 = math.min(magnitude2, v4)
	local v10

	if magnitude2 > 0.001 then
		v10 = v7 / magnitude2
	else
		v10 = vector3 / magnitude
	end

	return v6 + v10 * (v5 * (v8 + v9) / 2), v10 * v9
end

local function canFold(gait, p: number, now: number, p2: number, fold: number?): boolean
	local v4 = fold or 0.12

	if not (gait and gait.active and gait.freq > 0.05) then
		return v4 <= p2 - now
	end

	local v5 = (gait.phase + v3[p]) % 1

	if v5 < gait.beta then
		return v4 <= p2 - now
	end

	if (v5 - gait.beta) / math.max(1 - gait.beta, 0.05) < 0.35 then
		return p2 - now >= math.min(0.08, v4)
	end

	return v4 <= p2 - (now + (1 - v5) / gait.freq)
end

function v.find(data)
	local now = data.now
	local minLead = data.minLead or Rules.Kick.MinLead
	local maxLead = data.maxLead or Rules.Kick.MaxLead
	local family = data.family
	local v4 = flat(data.aimDir) -- inferred equivalent call
	local v5 = if v4.Magnitude > 0.0001 then v4.Unit else data.facing
	local target = data.target
	local trajectory = Motion.trajectory(
		data.pos,
		data.vel,
		target,
		data.topSpeed,
		data.accelTime,
		data.decelTime,
		maxLead + 0.1,
		data.turn
	)
	local gait = data.gait
	local strongFoot = data.strongFoot or 2

	local v6 = { {}, {} }

	if gait and gait.active then
		for _, v7 in TouchPlanner.swings(gait, now, maxLead + 0.4, 1) do
			table.insert(v6[v7.leg], v7.land)
		end
	end

	local groundY = data.groundY
	local v7 = family.ballHeight[1]
	local v8 = family.ballHeight[2]
	local maxBallSpeed = data.maxBallSpeed or family.maxBallSpeed or Rules.Kick.MaxBallSpeed
	local prompt

	if data.prompt then
		prompt = Rules.Kick.Prompt
	end

	local promptTarget

	if prompt then
		promptTarget = data.promptTarget or prompt.Target
	end

	local maxAssist = Rules.Kick.MaxAssist
	local ballAt = data.ballAt(now)
	local fastest

	if prompt then
		local topSpeed = data.topSpeed
		fastest = math.max(topSpeed, flat(data.vel).Magnitude) + (family.over or prompt.Over) -- inferred equivalent call
	end

	local slack = family.slack or Rules.Kick.Reach
	local approach2

	if prompt then
		local approach = family.approach
		approach2 = math.max(approach, flat(data.vel).Magnitude * prompt.Keep) -- inferred equivalent call
	end

	local unit

	if flat(data.vel).Magnitude > 2 then -- inferred equivalent call
		unit = flat(data.vel).Unit -- inferred equivalent call
	else
		unit = flat(data.facing).Unit -- inferred equivalent call
	end

	local why = data.why
	local function skip(p: string)
		if why then
			why[p] = (why[p] or 0) + 1
		end
	end

	local result = nil

	for _, leg in { strongFoot, 3 - strongFoot } do
		if not (not data.onlyFoot or data.onlyFoot == leg) then
			continue
		end

		if family.faceRun and not v.runFoot(family, v5, unit, leg) then
			if why then
				why.foot = (why.foot or 0) + 1
			end
		else
			local v9 = 3 - leg
			local v10 = now + minLead

			while v10 <= now + maxLead + 1e-6 do
				if canFold(gait, leg, now, v10 - family.swing, family.fold) then
					local ballAt2, ballVel = data.ballAt(v10)
					local v11 = not groundY and 0 or ballAt2.Y - groundY

					if groundY and (v11 < v7 or v8 < v11) then
						if why then
							why.height = (why.height or 0) + 1
						end
					else
						local v12, v13 = v.bodyAt(trajectory, v10 - now, target, family, approach2)
						local spots, plant, plantYaw = v.spots(ballAt2, v5, leg, family, 0, v11, unit)
						local magnitude = flat(v12 - spots).Magnitude -- inferred equivalent call
						local v14

						if prompt and fastest then
							local v15
							v15, v14, v13 = v.toward(
								data.pos,
								data.vel,
								spots,
								ballAt,
								ballAt2,
								prompt.Clear,
								v10 - now,
								data.topSpeed,
								data.accelTime,
								fastest
							)
							v12 = spots
						else
							v14 = math.max(magnitude - maxAssist * (v10 - now) * 0.55, 0)
						end

						local plantLead = v.plantLead(family, v13.Magnitude, prompt ~= nil)

						local v15 = v10 - plantLead
						local v16, v17, vector, v18, v19, v20, v21, v22, v23, cost, clear, face, v24, minValue, feet, v25, v26, v27

						if gait and gait.active and gait.freq > 0.05 and not data.anyPlant then
							local v28 = (gait.phase + v3[v9]) % 1
							local v29 = v15 - now >= 0.16

							if gait.beta <= v28 then
								local v30 = now + (1 - v28) / gait.freq

								v29 = math.abs(v15 - v30) <= (not prompt and 0.1 or prompt.Stretch) or v30 + 0.16 <= v15
							end

							if v29 then
								v16 = 0

								if data.anyPlant then
									v17 = ballAt2 - v12
									vector = flat(v17) -- inferred equivalent call
									v18 = not prompt and vector:Dot(v5) < -1.5
									v19 = ballVel - v13
									v20 = maxBallSpeed < flat(v19).Magnitude -- inferred equivalent call

									v21 = prompt and not v20 and slack <= v14

									if (v14 < slack or v21) and not (v18 or v20) then
										if v21 then
											v22 = 1000 + v14 * 10 + (v10 - now)
										elseif prompt then
											if promptTarget then
												v23 = math.abs(v10 - now - promptTarget) * prompt.Steady
											else
												v23 = (v10 - now) * prompt.Time
											end

											v22 = v23 + v14 * v14 * prompt.Off + magnitude * 0.05 + v16 * prompt.Rhythm + (leg == strongFoot and 0 or prompt.WeakFoot)
										else
											v22 = (v10 - now) * 2.2 + v14 * v14 * 2.5 + magnitude * 0.15 + v16 * 6 + (leg == strongFoot and 0 or 0.35)
										end

										cost = v22 + (family.costBias or 0)

										if v21 and why then
											why.reach = (why.reach or 0) + 1
										end

										if not result or cost < result.cost then
											result = {
												leg = leg,
												t = v10,
												ball = ballAt2,
												ballVel = ballVel,
												plant = plant,
												plantYaw = plantYaw,
												plantAt = plantLead,
												hip = spots,
												err = magnitude,
												cost = cost,
												family = family,
												approach = approach2,
												fastest = fastest,
												clear = 0,
												face = 0
											}

											if prompt then
												clear = prompt.Clear
											end

											result.clear = clear

											if family.faceRun then
												face = unit
											end

											result.face = face
										end
									else
										v24 = v20 and "fast" or v18 and "behind" or "reach"

										if why then
											why[v24] = (why[v24] or 0) + 1
										end
									end
								elseif gait and gait.active then
									minValue = 1e999

									for k, v38 in v6[v9] do
										minValue = math.min(minValue, (math.abs(v38 - v15)))
									end

									v16 = math.min(minValue, 0.25)

									v17 = ballAt2 - v12
									vector = flat(v17) -- inferred equivalent call
									v18 = not prompt and vector:Dot(v5) < -1.5
									v19 = ballVel - v13
									v20 = maxBallSpeed < flat(v19).Magnitude -- inferred equivalent call

									v21 = prompt and not v20 and slack <= v14

									if (v14 < slack or v21) and not (v18 or v20) then
										if v21 then
											v22 = 1000 + v14 * 10 + (v10 - now)
										elseif prompt then
											if promptTarget then
												v23 = math.abs(v10 - now - promptTarget) * prompt.Steady
											else
												v23 = (v10 - now) * prompt.Time
											end

											v22 = v23 + v14 * v14 * prompt.Off + magnitude * 0.05 + v16 * prompt.Rhythm + (leg == strongFoot and 0 or prompt.WeakFoot)
										else
											v22 = (v10 - now) * 2.2 + v14 * v14 * 2.5 + magnitude * 0.15 + v16 * 6 + (leg == strongFoot and 0 or 0.35)
										end

										cost = v22 + (family.costBias or 0)

										if v21 and why then
											why.reach = (why.reach or 0) + 1
										end

										if not result or cost < result.cost then
											result = {
												leg = leg,
												t = v10,
												ball = ballAt2,
												ballVel = ballVel,
												plant = plant,
												plantYaw = plantYaw,
												plantAt = plantLead,
												hip = spots,
												err = magnitude,
												cost = cost,
												family = family,
												approach = approach2,
												fastest = fastest,
												clear = 0,
												face = 0
											}

											if prompt then
												clear = prompt.Clear
											end

											result.clear = clear

											if family.faceRun then
												face = unit
											end

											result.face = face
										end
									else
										v24 = v20 and "fast" or v18 and "behind" or "reach"

										if why then
											why[v24] = (why[v24] or 0) + 1
										end
									end
								else
									feet = data.feet
									v25 = feet and feet[v9]
									v26 = v25 and v25.planted

									if v26 then
										v27 = v25.ground - plant
										v26 = flat(v27).Magnitude < (family.keepPlant or 0.7) -- inferred equivalent call
									end

									if v26 or not (v15 - now < (not prompt and 0.22 or prompt.Step)) then
										v17 = ballAt2 - v12
										vector = flat(v17) -- inferred equivalent call
										v18 = not prompt and vector:Dot(v5) < -1.5
										v19 = ballVel - v13
										v20 = maxBallSpeed < flat(v19).Magnitude -- inferred equivalent call

										v21 = prompt and not v20 and slack <= v14

										if (v14 < slack or v21) and not (v18 or v20) then
											if v21 then
												v22 = 1000 + v14 * 10 + (v10 - now)
											elseif prompt then
												if promptTarget then
													v23 = math.abs(v10 - now - promptTarget) * prompt.Steady
												else
													v23 = (v10 - now) * prompt.Time
												end

												v22 = v23 + v14 * v14 * prompt.Off + magnitude * 0.05 + v16 * prompt.Rhythm + (leg == strongFoot and 0 or prompt.WeakFoot)
											else
												v22 = (v10 - now) * 2.2 + v14 * v14 * 2.5 + magnitude * 0.15 + v16 * 6 + (leg == strongFoot and 0 or 0.35)
											end

											cost = v22 + (family.costBias or 0)

											if v21 and why then
												why.reach = (why.reach or 0) + 1
											end

											if not result or cost < result.cost then
												result = {
													leg = leg,
													t = v10,
													ball = ballAt2,
													ballVel = ballVel,
													plant = plant,
													plantYaw = plantYaw,
													plantAt = plantLead,
													hip = spots,
													err = magnitude,
													cost = cost,
													family = family,
													approach = approach2,
													fastest = fastest,
													clear = 0,
													face = 0
												}

												if prompt then
													clear = prompt.Clear
												end

												result.clear = clear

												if family.faceRun then
													face = unit
												end

												result.face = face
											end
										else
											v24 = v20 and "fast" or v18 and "behind" or "reach"

											if why then
												why[v24] = (why[v24] or 0) + 1
											end
										end
									elseif why then
										why.step = (why.step or 0) + 1
									end
								end
							elseif why then
								why.stride = (why.stride or 0) + 1
							end
						else
							v16 = 0

							if data.anyPlant then
								v17 = ballAt2 - v12
								vector = flat(v17) -- inferred equivalent call
								v18 = not prompt and vector:Dot(v5) < -1.5
								v19 = ballVel - v13
								v20 = maxBallSpeed < flat(v19).Magnitude -- inferred equivalent call

								v21 = prompt and not v20 and slack <= v14

								if (v14 < slack or v21) and not (v18 or v20) then
									if v21 then
										v22 = 1000 + v14 * 10 + (v10 - now)
									elseif prompt then
										if promptTarget then
											v23 = math.abs(v10 - now - promptTarget) * prompt.Steady
										else
											v23 = (v10 - now) * prompt.Time
										end

										v22 = v23 + v14 * v14 * prompt.Off + magnitude * 0.05 + v16 * prompt.Rhythm + (leg == strongFoot and 0 or prompt.WeakFoot)
									else
										v22 = (v10 - now) * 2.2 + v14 * v14 * 2.5 + magnitude * 0.15 + v16 * 6 + (leg == strongFoot and 0 or 0.35)
									end

									cost = v22 + (family.costBias or 0)

									if v21 and why then
										why.reach = (why.reach or 0) + 1
									end

									if not result or cost < result.cost then
										result = {
											leg = leg,
											t = v10,
											ball = ballAt2,
											ballVel = ballVel,
											plant = plant,
											plantYaw = plantYaw,
											plantAt = plantLead,
											hip = spots,
											err = magnitude,
											cost = cost,
											family = family,
											approach = approach2,
											fastest = fastest,
											clear = 0,
											face = 0
										}

										if prompt then
											clear = prompt.Clear
										end

										result.clear = clear

										if family.faceRun then
											face = unit
										end

										result.face = face
									end
								else
									v24 = v20 and "fast" or v18 and "behind" or "reach"

									if why then
										why[v24] = (why[v24] or 0) + 1
									end
								end
							elseif gait and gait.active then
								minValue = 1e999

								for k, v38 in v6[v9] do
									minValue = math.min(minValue, (math.abs(v38 - v15)))
								end

								v16 = math.min(minValue, 0.25)

								v17 = ballAt2 - v12
								vector = flat(v17) -- inferred equivalent call
								v18 = not prompt and vector:Dot(v5) < -1.5
								v19 = ballVel - v13
								v20 = maxBallSpeed < flat(v19).Magnitude -- inferred equivalent call

								v21 = prompt and not v20 and slack <= v14

								if (v14 < slack or v21) and not (v18 or v20) then
									if v21 then
										v22 = 1000 + v14 * 10 + (v10 - now)
									elseif prompt then
										if promptTarget then
											v23 = math.abs(v10 - now - promptTarget) * prompt.Steady
										else
											v23 = (v10 - now) * prompt.Time
										end

										v22 = v23 + v14 * v14 * prompt.Off + magnitude * 0.05 + v16 * prompt.Rhythm + (leg == strongFoot and 0 or prompt.WeakFoot)
									else
										v22 = (v10 - now) * 2.2 + v14 * v14 * 2.5 + magnitude * 0.15 + v16 * 6 + (leg == strongFoot and 0 or 0.35)
									end

									cost = v22 + (family.costBias or 0)

									if v21 and why then
										why.reach = (why.reach or 0) + 1
									end

									if not result or cost < result.cost then
										result = {
											leg = leg,
											t = v10,
											ball = ballAt2,
											ballVel = ballVel,
											plant = plant,
											plantYaw = plantYaw,
											plantAt = plantLead,
											hip = spots,
											err = magnitude,
											cost = cost,
											family = family,
											approach = approach2,
											fastest = fastest,
											clear = 0,
											face = 0
										}

										if prompt then
											clear = prompt.Clear
										end

										result.clear = clear

										if family.faceRun then
											face = unit
										end

										result.face = face
									end
								else
									v24 = v20 and "fast" or v18 and "behind" or "reach"

									if why then
										why[v24] = (why[v24] or 0) + 1
									end
								end
							else
								feet = data.feet
								v25 = feet and feet[v9]
								v26 = v25 and v25.planted

								if v26 then
									v27 = v25.ground - plant
									v26 = flat(v27).Magnitude < (family.keepPlant or 0.7) -- inferred equivalent call
								end

								if v26 or not (v15 - now < (not prompt and 0.22 or prompt.Step)) then
									v17 = ballAt2 - v12
									vector = flat(v17) -- inferred equivalent call
									v18 = not prompt and vector:Dot(v5) < -1.5
									v19 = ballVel - v13
									v20 = maxBallSpeed < flat(v19).Magnitude -- inferred equivalent call

									v21 = prompt and not v20 and slack <= v14

									if (v14 < slack or v21) and not (v18 or v20) then
										if v21 then
											v22 = 1000 + v14 * 10 + (v10 - now)
										elseif prompt then
											if promptTarget then
												v23 = math.abs(v10 - now - promptTarget) * prompt.Steady
											else
												v23 = (v10 - now) * prompt.Time
											end

											v22 = v23 + v14 * v14 * prompt.Off + magnitude * 0.05 + v16 * prompt.Rhythm + (leg == strongFoot and 0 or prompt.WeakFoot)
										else
											v22 = (v10 - now) * 2.2 + v14 * v14 * 2.5 + magnitude * 0.15 + v16 * 6 + (leg == strongFoot and 0 or 0.35)
										end

										cost = v22 + (family.costBias or 0)

										if v21 and why then
											why.reach = (why.reach or 0) + 1
										end

										if not result or cost < result.cost then
											result = {
												leg = leg,
												t = v10,
												ball = ballAt2,
												ballVel = ballVel,
												plant = plant,
												plantYaw = plantYaw,
												plantAt = plantLead,
												hip = spots,
												err = magnitude,
												cost = cost,
												family = family,
												approach = approach2,
												fastest = fastest,
												clear = 0,
												face = 0
											}

											if prompt then
												clear = prompt.Clear
											end

											result.clear = clear

											if family.faceRun then
												face = unit
											end

											result.face = face
										end
									else
										v24 = v20 and "fast" or v18 and "behind" or "reach"

										if why then
											why[v24] = (why[v24] or 0) + 1
										end
									end
								elseif why then
									why.step = (why.step or 0) + 1
								end
							end
						end
					end
				elseif why then
					why.fold = (why.fold or 0) + 1
				end

				v10 += 1 / 60
			end
		end
	end

	return result
end

function v.assist(data, p: number, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number, p3: number, p4: number, p5, vector3_4: Vector3?)
	local v4 = data.t - p

	if v4 <= 0.02 then
		return v.approach(vector3_3, data.family, 0, data.approach)
	end

	if data.fastest then
		return (v.toward(vector3, vector3_2, data.hip, vector3_4, data.ball, data.clear, v4, p2, p3, data.fastest))
	end

	local assist = data.family.assist or Rules.Kick.MaxAssist
	local trajectory = Motion.trajectory(vector3, vector3_2, vector3_3, p2, p3, p4, v4, p5)
	local bodyAt = v.bodyAt(trajectory, v4, vector3_3, data.family, data.approach)
	local v5 = flat(data.hip - bodyAt) / math.max(v4, 0.12) * 1.3 -- inferred equivalent call

	if assist < v5.Magnitude then
		v5 = v5.Unit * assist
	end

	return flat(v.approach(vector3_3, data.family, v4, data.approach)) + v5 -- inferred equivalent call
end

return table.freeze(v)