local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local Kick = require(Game:WaitForChild("Kick"))
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))

local BallPath = Dribble.BallPath
local Rules = Dribble.Rules
local Contacts = Dribble.Contacts

local LocalPlayer = Players.LocalPlayer

local BALL_RADIUS = Rules.BALL_RADIUS

local Authority = {}

local v = false
local v2 = nil
local v3 = nil
local v4 = nil
local v5 = nil
local v6 = {}
local v7 = {}
local count = 0
local v8 = nil
local v9 = CFrame.identity
local identity = CFrame.identity
local v10 = {}
local v11 = 1000000
local connections = {}

Authority.onTackle = nil
Authority.onTouch = nil

local function now() -- 13 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3: Vector3) -- 7 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function idOf(instance) -- 10 equivalent calls inferred from this helper
	local attribute = instance and instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
	return if type(attribute) == "number" then attribute else 0
end

local function rootOf(instance) -- 2 equivalent calls inferred from this helper
	local instanceRoot = instance and instance:FindFirstChild("Root")

	if instanceRoot and instanceRoot:IsA("BasePart") then
		return instanceRoot
	end

	return nil
end

local function params() -- 2 equivalent calls inferred from this helper
	return BallPath.params(v2)
end

local function rollingSpin(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(0, 1, 0)):Cross(flat(vector3)) / BALL_RADIUS -- inferred equivalent call
end

local function finiteVector(p): boolean -- 7 equivalent calls inferred from this helper
	return typeof(p) == "Vector3" and p == p and p.Magnitude < 1000000
end

local function told(p, p2: string) -- 8 equivalent calls inferred from this helper
	local onTouch = Authority.onTouch

	if onTouch then
		local success, result = pcall(onTouch, p, p2)

		if not success then
			warn("[BotMatch] onTouch: " .. tostring(result))
		end
	end
end

local function modelById(value: number)
	if value == 0 then
		return nil
	end

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and idOf(model) == value then -- inferred equivalent call
			return model
		end
	end

	return nil
end

local function isLocalBody(model) -- 5 equivalent calls inferred from this helper
	return model:IsA("Model") and model:GetAttribute("BotMatchBody") == true
end

local function publish(p) -- 2 equivalent calls inferred from this helper
	local v12 = v2

	if v12 then
		v12:SetAttribute(BallSim.ATTR, BallSim.encode(p))
	end
end

local function place(p: number) -- 1 equivalent call inferred from this helper
	local v12 = v2

	if not (v12 and v3 and v3:running()) then
		return
	end

	local sample, assemblyLinearVelocity = v3:sample(p)
	v12.CFrame = CFrame.new(sample) * v9
	v12.AssemblyLinearVelocity = assemblyLinearVelocity
end

local filterDescendantsInstances = {}
local v12 = {}
local v13 = {}
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.RespectCanCollide = false
local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Include
overlapParams.RespectCanCollide = false
local object = setmetatable({}, { __mode = "k" })

local function bodyParts(folder)
	local v14 = object[folder]

	if v14 then
		return v14
	end

	local parts = {}

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end

	object[folder] = parts
	local connections2 = {}
	local function forget()
		object[folder] = nil

		for _, connection in connections2 do
			connection:Disconnect()
		end
	end
	connections2[1] = folder.DescendantAdded:Connect(forget)
	connections2[2] = folder.DescendantRemoving:Connect(forget)
	return parts
end

local function gatherBodies(p: number)
	table.clear(filterDescendantsInstances)
	table.clear(v12)

	for _, v14 in CollectionService:GetTagged("MannequinCharacter") do
		if not isLocalBody(v14) or p < (v7[idOf(v14)] or -1e999) or not (not v5 or v5.model ~= v14) then -- inferred equivalent call
			continue
		end

		for _, v15 in bodyParts(v14) do
			table.insert(filterDescendantsInstances, v15)
			v12[v15] = v14
		end
	end

	local v14 = #filterDescendantsInstances == #v13

	if v14 then
		for k, v15 in filterDescendantsInstances do
			if v13[k] ~= v15 then
				v14 = false
				break
			end
		end
	end

	if not v14 then
		v13 = table.clone(filterDescendantsInstances)
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		overlapParams.FilterDescendantsInstances = filterDescendantsInstances
	end
end

local function bodyEvent(instance, p: number, pos: Vector3, vector3: Vector3, vector: Vector3, vector3_2: Vector3, velocityAtPosition: Vector3, p2)
	local radius = p2.radius
	local vector2 = vector3 - velocityAtPosition
	local dot = vector2:Dot(vector3_2)
	local v14 = -1.35 * dot
	local v15 = -(vector2 - vector3_2 * dot + vector:Cross(-vector3_2 * radius)) / 3.5
	local v16 = 0.25 * v14

	if v16 < v15.Magnitude then
		v15 = not (v15.Magnitude > 1e-9) and Vector3.new(0, 0, 0) or v15.Unit * v16
	end

	count += 1
	local by = idOf(instance) -- inferred equivalent call
	v7[by] = now() + 0.3 -- inferred equivalent call
	local v17 = {
		seq = count,
		t = p,
		pos = pos,
		vel = vector3 + vector3_2 * v14 + v15,
		spin = vector + (-vector3_2 * radius):Cross(v15) / (0.4 * radius * radius),
		kind = "body",
		by = by,
		pid = not v8 and 0 or v8.pid,
		n = 0
	}

	v8 = v17
	publish(v17) -- inferred equivalent call
	told(instance, "body") -- inferred equivalent call
	return v17
end

local function bodyCheck(data, data2, p)
	if #filterDescendantsInstances == 0 or not v8 then
		return nil
	end

	local v14 = data2.pos - data.pos
	local magnitude = v14.Magnitude

	if magnitude < 0.0001 then
		return nil
	end

	local spherecast = workspace:Spherecast(data.pos, p.radius, v14, raycastParams)

	if not spherecast then
		return nil
	end

	local v15 = v12[spherecast.Instance]

	if not v15 then
		return nil
	end

	local v16 = math.clamp(spherecast.Distance / magnitude, 0, 1)
	local v17 = data.pos + v14 * v16
	local lerped = data.vel:Lerp(data2.vel, v16)
	local velocityAtPosition = spherecast.Instance:GetVelocityAtPosition(spherecast.Position)
	local normal = spherecast.Normal

	if (lerped - velocityAtPosition):Dot(normal) > -1 then
		return nil
	end

	return bodyEvent(
		v15,
		data.t + (data2.t - data.t) * v16,
		v17 + normal * 0.02,
		lerped,
		data.spin:Lerp(data2.spin, v16),
		normal,
		velocityAtPosition,
		p
	)
end

local function bodyPush(p)
	if #filterDescendantsInstances == 0 or not (v8 and v3) then
		return
	end

	local state = v3:state()

	if not state then
		return
	end

	local radius = p.radius

	for _, part in workspace:GetPartBoundsInRadius(state.pos, radius, overlapParams) do
		local v14 = v12[part]

		if not (v14 and part:IsA("BasePart")) then
			continue
		end

		local cframe = part.CFrame
		local pointToObjectSpace = cframe:PointToObjectSpace(state.pos)
		local halfSize = part.Size / 2
		local v15 = pointToObjectSpace - Vector3.new(
			math.clamp(pointToObjectSpace.X, -halfSize.X, halfSize.X),
			math.clamp(pointToObjectSpace.Y, -halfSize.Y, halfSize.Y),
			(math.clamp(pointToObjectSpace.Z, -halfSize.Z, halfSize.Z))
		)
		local magnitude = v15.Magnitude

		if radius <= magnitude then
			continue
		end

		local v16

		if magnitude > 0.0001 then
			v16 = cframe:VectorToWorldSpace(v15 / magnitude)
		else
			v16 = (state.pos - part.Position).Unit
		end

		local v17 = v16 ~= v16 and Vector3.new(0, 1, 0) or v16
		local velocityAtPosition = part:GetVelocityAtPosition(state.pos)

		if not ((state.vel - velocityAtPosition):Dot(v17) > -1) then
			local v18 = bodyEvent(
				v14,
				state.t,
				state.pos + v17 * (radius - magnitude + 0.02),
				state.vel,
				state.spin,
				v17,
				velocityAtPosition,
				p
			)
			v3:start(v18, state.t)
			break
		end
	end
end

local function ensure() -- 4 equivalent calls inferred from this helper
	if not v3 then
		v3 = World.runner()
		v3.onStep = bodyCheck
	end

	return v3
end

function Authority.free(p: number, pos: Vector3, vel: Vector3, spin: Vector3, kind: string, by: number, pid: number)
	count += 1
	local v14 = {
		seq = count,
		t = p,
		pos = pos,
		vel = vel,
		spin = spin,
		kind = kind,
		by = by,
		pid = pid,
		n = 0
	}
	v8 = v14
	local v15 = now() -- inferred equivalent call

	if by ~= 0 then
		v7[by] = math.max(p, v15) + 0.3
	end

	publish(v14) -- inferred equivalent call
	local v16 = ensure() -- inferred equivalent call
	World.get()
	gatherBodies(v15)
	v16:start(v14, v15)
	local v17 = v2

	if v17 and v3 then
		if not v3:running() then
			return v14
		end

		local sample, assemblyLinearVelocity = v3:sample(v15)
		v17.CFrame = CFrame.new(sample) * v9
		v17.AssemblyLinearVelocity = assemblyLinearVelocity
	end

	return v14
end

function Authority.spare(p: number, p2: number)
	if p ~= 0 then
		v7[p] = math.max(p2, now()) + 0.3
	end
end

local function holdFree() -- 2 equivalent calls inferred from this helper
	v8 = nil

	if v3 then
		v3:stop()
	end
end

function Authority.running()
	return ensure():running() -- inferred equivalent call
end

function Authority.sample(p: number)
	return ensure():sample(p) -- inferred equivalent call
end

function Authority.current()
	return v8
end

local function setForcesIdle(instance) -- 3 equivalent calls inferred from this helper
	local ballAir = instance:FindFirstChild("BallAir")
	local ballSpin = instance:FindFirstChild("BallSpin")

	if ballAir and ballAir:IsA("VectorForce") then
		ballAir.Force = Vector3.new(0, 0, 0)
	end

	if ballSpin and ballSpin:IsA("Torque") then
		ballSpin.Torque = Vector3.new(0, 0, 0)
	end
end

local function pidNow() -- 11 equivalent calls inferred from this helper
	local attribute = v2 and v2:GetAttribute(Rules.ATTR_POSSESSION_ID)
	return if type(attribute) == "number" then attribute else 0
end

local function release(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, vector3_3: Vector3?, p3: number?, value: string?)
	local v14 = v2

	if not v14 then
		return
	end

	local v15 = v4
	v4 = nil
	v5 = nil

	if v15 and p2 > 0 then
		v6[v15.id] = now() + p2 -- inferred equivalent call
	end

	setForcesIdle(v14) -- inferred equivalent call
	local v16 = pidNow() + 1 -- inferred equivalent call

	if v15 then
		Authority.spare(v15.id, p3 or now()) -- inferred equivalent call
	end

	Authority.free(p3 or now(), vector3, vector3_2, vector3_3 or rollingSpin(vector3_2), value or "free", p, v16) -- inferred equivalent call
	v14:SetAttribute(Rules.ATTR_PATH, "")
	v14:SetAttribute(Rules.ATTR_RELEASED_AT, now())
	v14:SetAttribute(Rules.ATTR_RELEASED_BY, p)
	v14:SetAttribute(Rules.ATTR_POSSESSOR, 0)
	v14:SetAttribute(Rules.ATTR_POSSESSION_ID, v16)
end

local function releaseOnPath(lostLock: number) -- 1 equivalent call inferred from this helper
	local v14 = v4

	if not (v14 and v2) then
		return
	end

	local v15 = now() -- inferred equivalent call
	local sample, v16 = BallPath.sample(v14.seg, v15, params())
	release(sample, v16, v14.id, lostLock, nil, v15, "lost")
end

local function grant(instance, id: number, seg)
	local v14 = v2

	if not v14 then
		return
	end

	v4 = { model = instance, id = id, seg = seg, farSince = nil }
	holdFree() -- inferred equivalent call
	v14.Anchored = true
	v14.CanCollide = false
	v14.CanTouch = false
	setForcesIdle(v14) -- inferred equivalent call
	v14:SetAttribute(Rules.ATTR_POSSESSION_ID, seg.pid)
	v14:SetAttribute(Rules.ATTR_POSSESSOR, id)
	v14:SetAttribute(Rules.ATTR_PATH, BallPath.encode(seg))
	told(instance, "pickup") -- inferred equivalent call
end

local function canTake(instance, p: number): boolean -- 2 equivalent calls inferred from this helper
	local bodyState = instance:GetAttribute("BodyState")
	return (bodyState == nil or bodyState == "Animated") and (v6[p] or 0) <= now() -- inferred equivalent call
end

local function claim(instance, id: number, p: number, seg): boolean
	if not v2 or not seg or id == 0 then
		return false
	end

	if v4 or v5 then
		return false
	end

	if pidNow() == p and seg.pid == p + 1 and canTake(instance, id) then -- inferred equivalent call
		grant(instance, id, seg)
		return true
	end

	return false
end

local function touch(p, seg)
	local v14 = v4

	if not v14 or v14.model ~= p or not seg then
		return
	end

	v14.seg = seg

	if v2 then
		v2:SetAttribute(Rules.ATTR_PATH, BallPath.encode(seg))
	end
end

local function letGo(instance, p: number, p2: string, vector3: Vector3, vector3_2: Vector3, value: number, value2: number?, vector3_3: Vector3?, family: string?)
	local v14 = v4

	if not v14 or v14.model ~= instance or v14.seg.pid ~= p then
		return
	end

	if finiteVector(vector3) and finiteVector(vector3_2) and type(value) == "number" and value == value then -- inferred equivalent call
		if not finiteVector(vector3_3) then -- inferred equivalent call
			vector3_3 = nil
		end

		local v15 = now() -- inferred equivalent call
		local v16 = math.clamp(value, v15 - Rules.Server.LateMax, v15 + 0.05)
		local v17 = params() -- inferred equivalent call
		local pos = BallPath.sample(v14.seg, v16, v17)

		if not (flat(pos - vector3).Magnitude > 2.5) then -- inferred equivalent call
			pos = vector3
		end

		if p2 == "pass" and Kick.Rules.family(family) then
			local vel, spin = Kick.Rules.checkStrike(family, vector3_2, vector3_3)
			local v18 = v2

			if vel and v18 then
				v18:SetAttribute(Kick.Rules.ATTR_FLIGHT, Kick.Flight.encode({
					pid = pidNow() + 1, -- inferred equivalent call
					t = v16,
					pos = pos,
					vel = vel,
					spin = spin,
					by = v14.id,
					family = family
				}))

				release(pos, vel, v14.id, Rules.Pickup.KickLock, spin, v16, "kick")
				told(instance, "kick") -- inferred equivalent call
				return
			end
		end

		if vector3_2.Magnitude > 150 then
			vector3_2 = vector3_2.Unit * 150
		end

		if p2 == "pass" then
			release(pos, vector3_2, v14.id, Rules.Pickup.KickLock, nil, v16, "pass")
			told(instance, "kick") -- inferred equivalent call
		elseif p2 == "poke" then
			local v18

			if type(value2) == "number" then
				v18 = modelById(value2)
			end

			local team = instance:GetAttribute("Team")

			if v18 and team ~= nil and v18:GetAttribute("Team") == team then
				v18 = nil
			end

			local v19

			if v18 then
				v19 = idOf(v18) -- inferred equivalent call
			else
				v19 = 0
			end

			release(pos, vector3_2, v19, Rules.Pickup.LostLock, nil, v16, "poke")
			local onTouch = v18 and Authority.onTouch

			if onTouch then
				local success, result = pcall(onTouch, v18, "poke")

				if not success then
					warn("[BotMatch] onTouch: " .. tostring(result))
				end
			end
		elseif p2 == "hit" then
			release(pos, vector3_2, 0, Rules.Pickup.LostLock, nil, v16, "hit")
		else
			release(pos, vector3_2, p2 == "line" and 0 or v14.id, 0, nil, v16, p2 == "line" and "line" or "lost")
		end
	end
end

local function knock(instance, p: number, pos: Vector3, vector3: Vector3, value: number, vector3_2: Vector3?, family: string?): boolean
	local v14 = v2

	if not v14 or v5 then
		return false
	end

	if not (finiteVector(pos) and finiteVector(vector3) and type(value) == "number" and value == value) then -- inferred equivalent call
		return false
	end

	local v15 = now() -- inferred equivalent call
	local by = idOf(instance) -- inferred equivalent call
	local v16 = v4

	if v16 then
		if v16.seg.pid ~= p or v16.model == instance then
			return false
		end

		local team = instance:GetAttribute("Team")

		if team ~= nil and v16.model:GetAttribute("Team") == team then
			return false
		end
	elseif pidNow() ~= p then -- inferred equivalent call
		return false
	end

	local v17 = math.clamp(value, v15 - Rules.Server.LateMax, v15 + 0.05)
	local v18

	if v16 == nil then
		v18 = Kick.Rules.family(family)
	end

	if v18 then
		local checkStrike = Kick.Rules.checkStrike
		local v19 = finiteVector(vector3_2) -- inferred equivalent call
		local v20

		if v19 then
			v20 = vector3_2
		end

		local vel, spin = checkStrike(family, vector3, v20)

		if vel then
			v14:SetAttribute(Kick.Rules.ATTR_FLIGHT, Kick.Flight.encode({
				pid = pidNow() + 1, -- inferred equivalent call
				t = v17,
				pos = pos,
				vel = vel,
				spin = spin,
				by = by,
				family = family
			}))

			v6[by] = v15 + Rules.Pickup.KickLock
			release(pos, vel, by, 0, spin, v17, "kick")
			told(instance, "kick") -- inferred equivalent call
			return true
		end
	end

	if vector3.Magnitude > Rules.Report.MaxSpeed then
		vector3 = vector3.Unit * Rules.Report.MaxSpeed
	end

	if Rules.blocked(v8, by, v17, pos, World.get().groundY, Rules.Block.Slack) then
		v6[by] = math.max(v6[by] or 0, v17 + Rules.Block.Lock - Rules.Block.Slack)
	end

	local v19 = family == "body"
	local v20 = nil

	if v19 and finiteVector(vector3_2) then -- inferred equivalent call
		if vector3_2.Magnitude > Rules.Body.MaxSpin then
			v20 = vector3_2.Unit * Rules.Body.MaxSpin
		else
			v20 = vector3_2
		end
	end

	if v16 then
		local v21 = math.max(v17, v15 - 0.15)

		if v17 < v21 then
			pos = BallPath.sample(v16.seg, v21, params())
			v17 = v21
		end
	end

	release(pos, vector3, by, Rules.Pickup.LostLock, v20, v17, v19 and "body" or "knock")
	told(instance, v19 and "body" or "knock") -- inferred equivalent call
	return true
end

local function findPoke(p, position: Vector3, sample: Vector3, vector3: Vector3, p2: number)
	local team = p.model:GetAttribute("Team")
	local poke = Rules.Poke

	for _, v14 in CollectionService:GetTagged("MannequinCharacter") do
		if not (v14 ~= p.model and isLocalBody(v14) and (team == nil or v14:GetAttribute("Team") ~= team)) then -- inferred equivalent call
			continue
		end

		local instanceRoot = rootOf(v14) -- inferred equivalent call

		if not instanceRoot or flat(instanceRoot.Position - sample).Magnitude > poke.Range then -- inferred equivalent call
			continue
		end

		for _, childName in poke.Limbs do
			local part = v14:FindFirstChild(childName)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			local cframe = part.CFrame
			local v15 = v10[part] or cframe
			local v16 = flat(sample - instanceRoot.Position) -- inferred equivalent call
			local limb = Contacts.limb(
				v15,
				cframe,
				part.Size,
				position,
				sample,
				vector3,
				p2,
				not (v16.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v16.Unit,
				math.random() * 2 - 1
			)

			if limb then
				return limb, idOf(v14), v14 -- inferred equivalent call
			end
		end
	end

	return nil, 0, nil
end

local function updateLimbHistory()
	local partSet = {}

	for _, v14 in CollectionService:GetTagged("MannequinCharacter") do
		if not isLocalBody(v14) then -- inferred equivalent call
			continue
		end

		for _, childName in Rules.Poke.Limbs do
			local part = v14:FindFirstChild(childName)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			v10[part] = part.CFrame
			partSet[part] = true
		end
	end

	for k in v10 do
		if not partSet[k] then
			v10[k] = nil
		end
	end
end

local function step(p: number)
	local v14 = v2

	if not (v and v14 and v14.Parent) then
		return
	end

	local v15 = now() -- inferred equivalent call
	local v16 = ensure() -- inferred equivalent call

	if v16:running() then
		World.get()
		gatherBodies(v15)
		v16:advance(v15)
		bodyPush(World.params())
		local _, _, v17 = v16:sample(v15)
		local magnitude = v17.Magnitude

		if magnitude > 0.001 then
			v9 = CFrame.fromAxisAngle(v17 / magnitude, magnitude * p) * v9
		end

		place(v15) -- inferred equivalent call
	end

	local v17 = v5

	if v17 then
		if not v17.model.Parent then
			v5 = nil
			release(v14.Position, Vector3.new(0, 0, 0), v17.id, 0, nil, v15, "lost")
		end

		updateLimbHistory()
	else
		local v18 = v4

		if v18 then
			local model = v18.model
			local bodyState = model:GetAttribute("BodyState")

			if model.Parent and (bodyState == nil or bodyState == "Animated") then
				local v19 = params() -- inferred equivalent call
				local position = v14.Position
				local sample, assemblyLinearVelocity = BallPath.sample(v18.seg, v15, v19)
				local magnitude = flat(assemblyLinearVelocity).Magnitude -- inferred equivalent call

				if magnitude > 0.001 then
					identity = CFrame.fromAxisAngle(
						(Vector3.new(0, 1, 0)):Cross(flat(assemblyLinearVelocity)).Unit, -- inferred equivalent call
						magnitude * p / BALL_RADIUS
					) * identity
				end

				local poke, v20, v21 = findPoke(v18, position, sample, assemblyLinearVelocity, p)

				if poke then
					release(sample, poke, v20, Rules.Pickup.LostLock, nil, v15, "poke")
					told(v21, "poke") -- inferred equivalent call
				else
					if isLocalBody(model) then -- inferred equivalent call
						local obstacle, v22 = Contacts.obstacle(position, sample, assemblyLinearVelocity, { v14 })

						if obstacle then
							release(obstacle, v22, 0, Rules.Pickup.LostLock, nil, v15, "hit")
							updateLimbHistory()
							return
						elseif
							Contacts.crossedGoalMouth(position, sample)
							or Contacts.outThroughNet(position, sample)
						then
							release(sample, assemblyLinearVelocity, 0, 0, nil, v15, "line")
							updateLimbHistory()
							return
						else
							local instanceRoot = rootOf(model) -- inferred equivalent call

							if instanceRoot then
								if flat(sample - instanceRoot.Position).Magnitude > Rules.Release.LostDistance then -- inferred equivalent call
									v18.farSince = v18.farSince or v15

									if v15 - v18.farSince > Rules.Release.LostTime then
										release(sample, assemblyLinearVelocity, v18.id, 0, nil, v15, "lost")
									else
										v14.CFrame = CFrame.new(sample) * identity
										v14.AssemblyLinearVelocity = assemblyLinearVelocity
										World.idle(p, sample, assemblyLinearVelocity)
									end
								else
									v18.farSince = nil

									v14.CFrame = CFrame.new(sample) * identity
									v14.AssemblyLinearVelocity = assemblyLinearVelocity
									World.idle(p, sample, assemblyLinearVelocity)
								end

								updateLimbHistory()
								return
							end

							v18.farSince = nil
						end
					end

					v14.CFrame = CFrame.new(sample) * identity
					v14.AssemblyLinearVelocity = assemblyLinearVelocity
					World.idle(p, sample, assemblyLinearVelocity)
				end

				updateLimbHistory()
			else
				releaseOnPath(Rules.Pickup.LostLock) -- inferred equivalent call
				updateLimbHistory()
			end
		else
			if not v16:running() then
				Authority.free(v15, v14.Position, Vector3.new(0, 0, 0), Vector3.new(0, 0, 0), "place", 0, pidNow()) -- inferred equivalent call
			end

			updateLimbHistory()
		end
	end
end

function Authority.register(instance)
	v11 += 1
	instance:SetAttribute(Rules.ATTR_CHARACTER_ID, v11)
	instance:SetAttribute("BotMatchBody", true)
end

function Authority.getPossessor()
	if v4 then
		return v4.model
	end

	return if v5 then v5.model else nil
end

function Authority.dribble()
	local v14 = v4
	local model

	if v14 then
		model = v14.model
	end

	if v14 then
		return model, v14.seg
	end

	return model, nil
end

function Authority.possessionId()
	return pidNow() -- inferred equivalent call
end

function Authority.canTake(instance)
	return canTake(instance, idOf(instance)) -- inferred equivalent call
end

function Authority.claim(instance, seg)
	return claim(instance, idOf(instance), pidNow(), seg) -- inferred equivalent call
end

function Authority.touch(p, seg)
	local v14 = v4

	if v14 and v14.model == p then
		if not seg then
			return
		end

		v14.seg = seg

		if v2 then
			v2:SetAttribute(Rules.ATTR_PATH, BallPath.encode(seg))
		end
	end
end

function Authority.release(p, p2: string, vector3: Vector3, vector3_2: Vector3, p3: number, vector3_3: Vector3?, family: string?, p4: number?)
	local v14 = v4

	if v14 and v14.model == p then
		letGo(p, v14.seg.pid, p2, vector3, vector3_2, p3, p4, vector3_3, family)
	end
end

function Authority.knock(p, vector3: Vector3, vector3_2: Vector3, p2: number, vector3_3: Vector3?, family: string?)
	local v14 = v4
	local v15

	if v14 then
		v15 = v14.seg.pid
	else
		v15 = pidNow() -- inferred equivalent call
	end

	return knock(p, v15, vector3, vector3_2, p2, vector3_3, family)
end

function Authority.setFree(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?)
	if v4 or v5 then
		v5 = nil
		release(vector3, vector3_2, 0, 0, vector3_3, now(), "reset") -- inferred equivalent call
	elseif v2 then
		Authority.free(now(), vector3, vector3_2, vector3_3 or rollingSpin(vector3_2), "reset", 0, pidNow()) -- inferred equivalent call
	end
end

function Authority.keeperTake(instance, flag: boolean?): boolean
	local v14 = v2
	local id = idOf(instance) -- inferred equivalent call
	local v15 = v4

	if not v14 or id == 0 or v5 or v15 and (not flag or v15.model == instance) then
		return false
	end

	if v15 then
		local v16 = now() -- inferred equivalent call
		local sample, v17 = BallPath.sample(v15.seg, v16, params())
		release(sample, v17, id, Rules.Pickup.LostLock, nil, v16, "poke")
	end

	v5 = { model = instance, id = id }
	holdFree() -- inferred equivalent call
	v14.Anchored = true
	v14.CanCollide = false
	v14.CanTouch = false
	setForcesIdle(v14) -- inferred equivalent call
	v14:SetAttribute(Rules.ATTR_POSSESSION_ID, pidNow() + 1) -- inferred equivalent call
	v14:SetAttribute(Rules.ATTR_POSSESSOR, id)
	v14:SetAttribute(Rules.ATTR_PATH, "")
	told(instance, "hands") -- inferred equivalent call
	return true
end

function Authority.keeperRelease(p, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number, p3: string)
	local v14 = v5

	if not v14 or v14.model ~= p then
		return
	end

	v5 = nil
	release(vector3, vector3_2, v14.id, 0, vector3_3, p2, p3)
end

function Authority.ball()
	return v2
end

local function myBody() -- 4 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return if character and character.Parent then character else nil
end

Authority.handlers = {
	DribbleClaim = function(value, p)
		local model = myBody() -- inferred equivalent call

		if not model or type(value) ~= "number" then
			return
		end

		claim(model, idOf(model), value, BallPath.decode(p)) -- inferred equivalent call
	end,
	DribbleTouch = function(p)
		local character = myBody() -- inferred equivalent call
		local decoded = BallPath.decode(p)

		if character and decoded then
			local v14 = v4

			if v14 and v14.model == character then
				if not decoded then
					return
				end

				v14.seg = decoded

				if v2 then
					v2:SetAttribute(Rules.ATTR_PATH, BallPath.encode(decoded))
				end
			end
		end
	end,
	DribbleRelease = function(value, value2, p, p2, p3, p4, p5, family)
		local character = myBody() -- inferred equivalent call

		if not character or type(value) ~= "number" or type(value2) ~= "string" then
			return
		end

		letGo(character, value, value2, p, p2, p3, p4, p5, family)
	end,
	DribbleKnock = function(value, p, p2, p3, p4, family)
		local character = myBody() -- inferred equivalent call

		if not character or type(value) ~= "number" or knock(character, value, p, p2, p3, p4, family) then
			return
		end

		local ballView = script.Parent.Parent:FindFirstChild("BallView")

		if ballView and ballView:IsA("ModuleScript") then
			local success, result = pcall(require, ballView)

			if success and type(result) == "table" and result.cancelRelease then
				pcall(result.cancelRelease, value)
			end
		end
	end,
	KickPlan = function() end,
	KickCancel = function() end,
	SkillMovePlay = function() end,
	SkillMoveStop = function() end,
	MannequinTackle = function(instance, value, p)
		local onTackle = Authority.onTackle

		if
			onTackle
			and typeof(instance) == "Instance"
			and isLocalBody(instance) -- inferred equivalent call
			and type(value) == "string"
			and typeof(p) == "Vector3"
		then
			onTackle(instance, value, p)
		end
	end
}

function Authority:start()
	Authority.stop()
	v2 = self
	v = true
	self.Anchored = true
	self.CanCollide = false
	self.CanTouch = false
	v9 = self.CFrame.Rotation
	self:SetAttribute(Rules.ATTR_POSSESSOR, 0)
	self:SetAttribute(Rules.ATTR_POSSESSION_ID, 0)
	self:SetAttribute(Rules.ATTR_PATH, "")
	self:SetAttribute(Rules.ATTR_RELEASED_AT, 0)
	self:SetAttribute(Rules.ATTR_RELEASED_BY, 0)
	self:SetAttribute(Kick.Rules.ATTR_FLIGHT, "")
	self:SetAttribute(BallSim.ATTR, "")

	table.insert(connections, RunService.Heartbeat:Connect(function(dt: number)
		local success, result = pcall(step, dt)

		if not success then
			warn("[BotMatch] ball: " .. tostring(result))
		end
	end))
end

function Authority.stop()
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
	v = false

	if v3 then
		v3:stop()
		v3 = nil
	end

	v2 = nil
	v4 = nil
	v5 = nil
	v8 = nil
	table.clear(v6)
	table.clear(v7)
	table.clear(v10)
	table.clear(filterDescendantsInstances)
	table.clear(v12)
	v13 = {}
end

return Authority