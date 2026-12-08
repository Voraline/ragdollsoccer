local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local KeeperRules = require((Game:WaitForChild("KeeperRules")))
local AIGoalie = require((Game:WaitForChild("AIGoalie")))
local Kick = require((Game:WaitForChild("Kick")))
local BallSim = require((Game:WaitForChild("BallSim")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local PitchBounds = require((Game:WaitForChild("PitchBounds")))
local Contacts = require((Game:WaitForChild("Dribble"):WaitForChild("Contacts")))

local KeeperHands = {
	REMOTE = "KeeperHands",
	CATCH_EASY = 50,
	CATCH_SPEED = 85,
	CATCH_PARTS = {
		LeftHand = true,
		RightHand = true,
		LeftForearm = true,
		RightForearm = true,
		LeftUpperArm = true,
		RightUpperArm = true,
		Chest = true
	},
	BODY_PARTS = {
		"LeftHand",
		"RightHand",
		"LeftForearm",
		"RightForearm",
		"LeftUpperArm",
		"RightUpperArm",
		"Chest",
		"Head",
		"Pelvis",
		"LeftThigh",
		"RightThigh",
		"LeftShin",
		"RightShin",
		"LeftFoot",
		"RightFoot"
	},
	HAND_PARTS = { "LeftHand", "RightHand" },
	GATHER_REACH = 3,
	GATHER_HIGH = 4,
	MEET_SLACK = 0.25,
	SAVE_PAD = 0.3,
	DIVE_BOX = { pad = 0.6, glove = 0.9 },
	DIVE_BOX_MOST = 1.5,
	DIVE_BOX_ATTR = "KeeperDiveBox",
	diveBox = nil,
	DIVE_LEAD = { ahead = 0.12, most = 2, window = 0.35 },
	DIVE_LEAD_ATTR = "KeeperDiveLead",
	diveLead = nil,
	SMOTHER_REACH = 1.3,
	SMOTHER_REST = 2.5,
	AREA_SLACK = 1,
	HOLD_MAX = 8,
	LET_IGNORE = 0.3,
	JUMP_PARTS = {
		LeftHand = true,
		RightHand = true,
		LeftForearm = true,
		RightForearm = true,
		LeftUpperArm = true,
		RightUpperArm = true,
		Head = true,
		Chest = true
	},
	JUMP_CHEST = 0,
	JUMP_CATCH_MOST = 100,
	JUMP_DEFLECT_MOST = 55,
	JUMP_LIMB_MOST = 12,
	JUMP_REACH = 3,
	JUMP_BEAT_LATE = 0.7,
	JUMP_ATTR = "KeeperJumpAt",
	JUMP_LONGEST = 2,
	ROLL = { 57, 158 },
	ROLL_PAST = 14,
	ROLL_SPEED = { 8, 80 },
	ROLL_DOWN = -2,
	THROW = { 35, 130 },
	THROW_PACE = 55,
	THROW_TIME = { 0.55, 1.4 },
	PUNT = { 70, 230 },
	PUNT_PACE = 95,
	PUNT_TIME = { 1.5, 3.2 },
	ROLL_LOOK = -0.12,
	SOLVE_ROUNDS = 4,
	MAX_SPEED = { roll = 85, throw = 110, punt = 150, drop = 40 },
	LINE_KEEP = 8,
	ROLL_ON = 2.25,
	ROOM_LEAST = 20,
	DROP_AHEAD = 3,
	DROP_UP = 1,
	DROP_LEAD = 0.15,
	DOWN_HOLD = Vector3.new(0, -0.5, -1.45),
	PARRY_KEEP = 0.38,
	PARRY_SPEED = { 14, 60 },
	PARRY_OUT = 0.8,
	PARRY_WIDE = 0.45,
	PARRY_UP = 0.2,
	PARRY_UP_HIGH = 0.65,
	PARRY_HIGH = 9,
	PARRY_BOUNCE = 0.25,
	BLOCK_KEEP = 0.32,
	BLOCK_SPEED = { 8, 40 },
	BLOCK_OUT = 0.5,
	BLOCK_UP = { -0.15, 0.35 },
	PARRY_LEAST = 0.3,
	PARRY_SPIN = 0.2,
	PARRY_SLOW = 8,
	PARRY_SQUARE = 0.7,
	PARRY_GLANCE = 0.3,
	DEFLECT = {
		speed = { 1, 1.6 },
		curve = 1.5,
		wide = { 0.65, 1.1 },
		up = { 0.2, 0.45 },
		turn = { 15, 45 },
		bounce = 0.12,
		most = 80
	},
	DEFLECT_ATTR = "KeeperDeflect",
	deflect = nil
}

local v = {
	LeftHand = true,
	RightHand = true,
	LeftForearm = true,
	RightForearm = true,
	LeftUpperArm = true,
	RightUpperArm = true
}

local function flat(vector3: Vector3) -- 11 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function smooth(value: number) -- 1 equivalent call inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - v2 * 2)
end

local function lerp(p: number, p2: number, value: number) -- 7 equivalent calls inferred from this helper
	return p + (p2 - p) * math.clamp(value, 0, 1)
end

function KeeperHands.rolls(instance, p)
	local pid

	if p then
		pid = p.pid
	end

	if type(pid) ~= "number" or pid ~= pid then
		return 0.5, 0.5, 0.5
	end

	local v2 = (type(p.by) ~= "number" or p.by ~= p.by) and 0 or p.by
	local dribbleId = instance:GetAttribute("DribbleId")
	local v3 = (type(dribbleId) ~= "number" or dribbleId ~= dribbleId) and 0 or dribbleId
	local v4 = (math.floor(pid) % 1000003 * 92821 + math.floor(v2) % 10007 * 6211 + math.floor(v3) % 10007 * 3571) % 2147483647
	local random = Random.new(v4)
	return random:NextNumber(), random:NextNumber(), random:NextNumber()
end

function KeeperHands.catchChance(p: number)
	return 1 - math.clamp((p - KeeperHands.CATCH_EASY) / (KeeperHands.CATCH_SPEED - KeeperHands.CATCH_EASY), 0, 1)
end

function KeeperHands.jumpingNow(instance): boolean
	local attribute = instance:GetAttribute(KeeperHands.JUMP_ATTR)
	return type(attribute) == "number"
		and instance:GetAttribute("BodyState") == "Diving"
		and workspace:GetServerTimeNow() - attribute <= KeeperHands.JUMP_LONGEST
end

function KeeperHands.jumpCatch(instance, p: string, vector3: Vector3, p2: number)
	if KeeperHands.JUMP_CATCH_MOST < p2 or not KeeperHands.JUMP_PARTS[p] then
		return false
	end

	if p ~= "Chest" then
		return true
	end

	local chest = instance:FindFirstChild("Chest")
	return chest ~= nil
		and chest:IsA("BasePart")
		and chest.CFrame:PointToObjectSpace(vector3).Y >= KeeperHands.JUMP_CHEST
end

function KeeperHands.jumpPv(p, vector3: Vector3)
	if vector3.Magnitude > KeeperHands.JUMP_LIMB_MOST and KeeperHands.jumpingNow(p) then
		return vector3.Unit * KeeperHands.JUMP_LIMB_MOST
	end

	return vector3
end

function KeeperHands.nearestOnWay(instance, vector3: Vector3, vector3_2: Vector3)
	local halfSize = instance.Size / 2
	local v2 = vector3_2
	local v3 = 1e999

	for i = 0, 8 do
		local lerped = vector3:Lerp(vector3_2, i / 8)
		local pointToObjectSpace = instance.CFrame:PointToObjectSpace(lerped)
		local magnitude = (pointToObjectSpace - Vector3.new(
			math.clamp(pointToObjectSpace.X, -halfSize.X, halfSize.X),
			math.clamp(pointToObjectSpace.Y, -halfSize.Y, halfSize.Y),
			(math.clamp(pointToObjectSpace.Z, -halfSize.Z, halfSize.Z))
		)).Magnitude

		if not (magnitude < v3) then
			continue
		end

		v2 = lerped
		v3 = magnitude
	end

	return v2
end

function KeeperHands.isHeader(value): boolean
	local v2

	if type(value) == "string" then
		v2 = Kick.Families[value]
	end

	return type(v2) == "table" and v2.header == true
end

function KeeperHands.inArea(p, vector3: Vector3): boolean
	local area = KeeperRules.area(p)

	if not area then
		return false
	end

	local AREA_SLACK = KeeperHands.AREA_SLACK
	local inside, _, v2 = KeeperRules.inside(area, vector3)
	local v3 = (vector3.X - area.centre.X) * area.side
	return -AREA_SLACK <= inside and -AREA_SLACK <= v2 and v3 <= area.line
end

function KeeperHands.mayTake(instance, p: number, p2, flag: boolean): boolean
	if flag then
		return false
	end

	if not p2 or p2.by == 0 or p2.by == p or p2.kind ~= "kick" then
		return true
	end

	local team = instance:GetAttribute("Team")
	local CollectionService = game:GetService("CollectionService")

	for _, v2 in CollectionService:GetTagged("MannequinCharacter") do
		if v2:GetAttribute("DribbleId") == p2.by then
			return v2:GetAttribute("Team") ~= team
		end
	end

	return true
end

function KeeperHands.savePad(instance, p)
	if not p or not instance or not KeeperRules.inGoal(instance) or instance:GetAttribute("BodyState") ~= "Diving" then
		return 0
	end

	local dribbleId = instance:GetAttribute("DribbleId")

	if
		p.by ~= nil and p.by ~= 0 and p.by == dribbleId
		or KeeperRules.inBox(instance, KeeperRules.BOX_SLACK) ~= true
	then
		return 0
	end

	local diveBox = KeeperHands.diveBox
	return if diveBox then diveBox.pad else KeeperHands.SAVE_PAD
end

function KeeperHands.padFor(p: number, p2: string)
	local diveBox = KeeperHands.diveBox

	if p > 0 and diveBox and (p2 == "LeftHand" or p2 == "RightHand") then
		return (math.max(p, diveBox.glove))
	end

	return p
end

function KeeperHands.parry(instance, p: string, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, vector3_5: Vector3, p2)
	if not (instance and KeeperRules.inGoal(instance)) then
		return nil, nil
	end

	local dribbleId = instance:GetAttribute("DribbleId")

	if
		p2
		and p2.by ~= nil
		and p2.by ~= 0
		and p2.by == dribbleId
		and (instance:GetAttribute("BodyState") ~= "Diving" or p2.kind ~= "knock" and p2.kind ~= "body")
	then
		return nil, nil
	end

	local team = instance:GetAttribute("Team")
	local area = KeeperRules.area(team)

	if
		not area
		or not KeeperHands.inArea(team, vector3)
		or KeeperRules.inBox(instance, KeeperRules.BOX_SLACK) ~= true
	then
		return nil, nil
	end

	local jumpingNow = KeeperHands.jumpingNow(instance)
	local jumpPv = KeeperHands.jumpPv(instance, vector3_5)
	local vector = vector3_2 - jumpPv
	local dot = vector:Dot(vector3_4)

	if vector.Magnitude < KeeperHands.PARRY_SLOW or dot > -1 then
		return nil, nil
	end

	local vector3_6 = Vector3.new(-area.side, 0, 0)
	local radius = World.params().radius
	local v2 = vector3.Y - (World.get().groundY + radius)

	local deflect = KeeperHands.deflect
	local v3, v4, v5

	if deflect then
		v3, v4, v5 = KeeperHands.rolls(instance, p2)
	else
		v5 = 0.5
		v4 = 0.5
		v3 = 0.5
	end

	local v6

	if deflect and not jumpingNow then
		v6 = lerp(deflect.speed[1], deflect.speed[2], v3 ^ deflect.curve) -- inferred equivalent call
	else
		v6 = 1
	end

	local v7 = vector3.Z - area.centre.Z
	local v8

	if math.abs(v7) > 1 then
		v8 = math.sign(v7)
	else
		v8 = not (math.abs(vector3_2.Z) > 1) and 1 or math.sign(vector3_2.Z)
	end

	local vector2, v9

	if v[p] then
		local v10

		if KeeperHands.PARRY_HIGH < v2 and not jumpingNow then
			v10 = KeeperHands.PARRY_UP_HIGH
		elseif deflect then
			v10 = lerp(deflect.up[1], deflect.up[2], v5) -- inferred equivalent call
		else
			v10 = KeeperHands.PARRY_UP
		end

		local v11

		if deflect then
			v11 = lerp(deflect.wide[1], deflect.wide[2], v4) -- inferred equivalent call
		else
			v11 = KeeperHands.PARRY_WIDE
		end

		vector2 = (vector3_6 * KeeperHands.PARRY_OUT + Vector3.new(0, 0, 1) * (v8 * v11) + Vector3.new(0, 1, 0) * v10).Unit
		local v12 = vector - vector3_4 * (2 * dot)
		local v13

		if deflect then
			v13 = deflect.bounce
		else
			v13 = KeeperHands.PARRY_BOUNCE
		end

		if v12.Magnitude > 0.001 then
			vector2 = (vector2 * (1 - v13) + v12.Unit * v13).Unit
		end

		local v14 = vector.Magnitude * KeeperHands.PARRY_KEEP * v6
		local v15 = KeeperHands.PARRY_SPEED[1]
		local v16

		if jumpingNow then
			v16 = KeeperHands.JUMP_DEFLECT_MOST
		elseif deflect then
			v16 = deflect.most
		else
			v16 = KeeperHands.PARRY_SPEED[2]
		end

		v9 = math.clamp(v14, v15, v16)
	else
		local v10 = flat(vector3_4) -- inferred equivalent call
		local vector4

		if v10.Magnitude > 0.001 then
			vector4 = v10.Unit
		else
			vector4 = vector3_6
		end

		if deflect then
			vector4 = (vector4 + Vector3.new(0, 0, 1) * (v8 * math.tan((math.rad(lerp(deflect.turn[1], deflect.turn[2], v4)))))).Unit -- inferred equivalent call
		end

		if vector4:Dot(vector3_6) < KeeperHands.BLOCK_OUT then
			vector4 = (vector4 + vector3_6 * (KeeperHands.BLOCK_OUT - vector4:Dot(vector3_6))).Unit
		end

		vector2 = (vector4 + Vector3.new(0, 1, 0) * math.clamp(
			vector3_4.Y,
			KeeperHands.BLOCK_UP[1],
			KeeperHands.BLOCK_UP[2]
		)).Unit
		local v11 = vector.Magnitude * KeeperHands.BLOCK_KEEP * v6
		local v12 = KeeperHands.BLOCK_SPEED[1]
		local v13

		if jumpingNow then
			v13 = KeeperHands.JUMP_DEFLECT_MOST
		elseif deflect then
			v13 = deflect.most
		else
			v13 = KeeperHands.BLOCK_SPEED[2]
		end

		v9 = math.clamp(v11, v12, v13)
	end

	if vector2:Dot(vector3_6) < KeeperHands.PARRY_LEAST then
		vector2 = (vector2 + vector3_6 * (KeeperHands.PARRY_LEAST - vector2:Dot(vector3_6))).Unit
	end

	if v2 <= 0.05 and vector2.Y < 0 then
		local v10 = flat(vector2) -- inferred equivalent call
		vector2 = if v10.Magnitude > 0.001 then v10.Unit else vector3_6
	end

	local v10 = vector2 * math.min(v9, vector.Magnitude)
	local v11 = vector3_3 * KeeperHands.PARRY_SPIN

	local v12 = -dot / vector.Magnitude
	local v13 = math.clamp(
		(KeeperHands.PARRY_SQUARE - v12) / (KeeperHands.PARRY_SQUARE - KeeperHands.PARRY_GLANCE),
		0,
		1
	)

	if v13 > 0 then
		local bounce, v14 = Contacts.bounce(vector3_2, vector3_3, vector3_4, jumpPv)

		if bounce then
			v10 = v10:Lerp(bounce, v13)
			v11 = v11:Lerp(v14 or v11, v13)

			if v2 <= 0.05 and v10.Y < 0 then
				v10 = Vector3.new(v10.X, 0, v10.Z)
			end
		end
	end

	return v10, v11
end

function KeeperHands.gapTo(instance, cframe: CFrame?, vector3: Vector3, vector3_2: Vector3, value: number?, vector3_3: Vector3?)
	local v2 = instance.Size + Vector3.new(1, 1, 1) * (2 * (value or 0))

	local v3 = not ((value or 0) > 0) and 0 or Contacts.HIT_LIFT
	local v4 = vector3_3 or Vector3.new(0, 0, 0)
	local v5, v6 = Contacts.raise(instance.CFrame + v4, v2, v3)
	local gapToBox = KeeperHands.gapToBox
	local v7

	if cframe then
		v7 = cframe + v4 + Vector3.new(0, 1, 0) * (v3 / 2)
	end

	return gapToBox(v5, v6, v7, vector3, vector3_2)
end

function KeeperHands.gapToBox(cframe: CFrame, vector3: Vector3, cframe2: CFrame?, vector3_2: Vector3, vector3_3: Vector3)
	local cframe3 = cframe2 or cframe
	local v2 = vector3 / 2
	local pointToObjectSpace = cframe3:PointToObjectSpace(vector3_2)
	local v3 = math.clamp(math.ceil((cframe:PointToObjectSpace(vector3_3) - pointToObjectSpace).Magnitude / 0.5), 4, 40)
	local minMagnitude = 1e999

	for i = 0, v3 do
		local v4 = i / v3
		local pointToObjectSpace2 = cframe3:Lerp(cframe, v4):PointToObjectSpace(vector3_2:Lerp(vector3_3, v4))
		minMagnitude = math.min(
			minMagnitude,
			(pointToObjectSpace2 - Vector3.new(
				math.clamp(pointToObjectSpace2.X, -v2.X, v2.X),
				math.clamp(pointToObjectSpace2.Y, -v2.Y, v2.Y),
				(math.clamp(pointToObjectSpace2.Z, -v2.Z, v2.Z))
			)).Magnitude
		)
	end

	return minMagnitude
end

function KeeperHands.airHold(instance, cframe: CFrame)
	local leftHand = instance:FindFirstChild("LeftHand")
	local rightHand = instance:FindFirstChild("RightHand")

	if not (leftHand and rightHand and leftHand:IsA("BasePart") and rightHand:IsA("BasePart")) then
		return cframe * AIGoalie.HOLD
	end

	local midpoint = (leftHand.Position + rightHand.Position) / 2
	local chest = instance:FindFirstChild("Chest")
	local v2

	if chest and chest:IsA("BasePart") then
		v2 = chest.Position
	else
		v2 = cframe.Position
	end

	local v3 = midpoint - v2
	return midpoint + (not (v3.Magnitude > 0.001) and Vector3.new(0, 1, 0) or v3.Unit) * (World.params().radius * 0.75)
end

function KeeperHands.downHold(instance, cframe: CFrame)
	local chest = instance:FindFirstChild("Chest")

	if chest and chest:IsA("BasePart") then
		return chest.CFrame * KeeperHands.DOWN_HOLD
	end

	return cframe * AIGoalie.HOLD
end

function KeeperHands.punt(cframe: CFrame, vector3: Vector3)
	local position = cframe.Position
	local cframe2 = CFrame.lookAt(position, position + vector3)
	local reach, v2 = Kick.Plan.reach(Kick.Families.Volley, AIGoalie.PUNT_H)
	local punt, v3, v4, v5 = AIGoalie.punt(cframe2, World.get().groundY, World.params().gravity, reach, v2)
	return PitchBounds.inLines(punt), v3, v4, v5
end

function KeeperHands.puntBall(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, vector3_3: Vector3)
	local gravity = World.params().gravity
	local v2 = p + AIGoalie.PUNT_OUT_UP
	local v3 = math.sqrt(math.max(v2 - vector3.Y, 0.2) * 2 / gravity)
	local v4 = vector3_2 * AIGoalie.PUNT_DROP_PUSH
	local v5 = Vector3.new(vector3.X, v2, vector3.Z) - v4 * v3
	local v6 = p2 + v3

	if v6 >= 0 then
		local v7 = math.min(v6, v3)
		return
			v5 + v4 * v7 - Vector3.new(0, 1, 0) * (0.5 * gravity * v7 * v7),
			v4 - Vector3.new(0, 1, 0) * (gravity * v7)
	end

	return vector3_3:Lerp(v5, smooth((v6 + AIGoalie.PUNT_EXTEND) / AIGoalie.PUNT_EXTEND)), Vector3.new(0, 0, 0) -- inferred equivalent call
end

function KeeperHands.moveBall(p, cframe: CFrame, vector3: Vector3, p2: number)
	local position = cframe.Position
	local cframe2 = CFrame.lookAt(position, position + vector3)
	local v2 = PitchBounds.inLines(cframe2 * AIGoalie.ballAt(p, p2, World.params().radius))
	return (Vector3.new(v2.X, math.max(v2.Y, World.get().groundY + 0.05), v2.Z))
end

function KeeperHands.kindFor(p: string, value: number, vector3: Vector3)
	if p == "Shoot" then
		return "punt", lerp(KeeperHands.PUNT[1], KeeperHands.PUNT[2], value) -- inferred equivalent call
	end

	if vector3.Unit.Y < KeeperHands.ROLL_LOOK then
		return "roll", lerp(KeeperHands.ROLL[1], KeeperHands.ROLL[2], value) -- inferred equivalent call
	end

	return "throw", lerp(KeeperHands.THROW[1], KeeperHands.THROW[2], value) -- inferred equivalent call
end

function KeeperHands.solve(pos2: Vector3, vector3: Vector3, p: number, spin: Vector3)
	local v2 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local v3 = { groundY = v2.groundY, frames = {}, bodies = {} }
	local gravity = params.gravity
	local vector3_2 = Vector3.new(vector3.X, v2.groundY, vector3.Z)
	local vel = flat(vector3_2 - pos2) / p + Vector3.new(0, (vector3_2.Y - pos2.Y) / p + 0.5 * gravity * p, 0) -- inferred equivalent call
	local step = BallSim.STEP

	for _ = 1, KeeperHands.SOLVE_ROUNDS do
		local v4 = BallSim.fromEvent(flight, {
			t = 0,
			pos = pos2,
			vel = vel,
			spin = spin,
			kind = "kick",
			n = 0
		}, v2.groundY)
		local pos = nil

		for _ = 1, math.ceil((p + 1.5) / step) do
			local v5 = BallSim.step(flight, v4, step, params, v3, false, step * BallSim.BODY_EVERY, nil)

			if v4.vel.Y < 0 and v5.vel.Y >= 0 or BallSim.resting(v5, flight) then
				pos = v5.pos
				break
			end

			v4 = v5
		end

		local v5 = flat(vector3_2 - (pos or v4.pos)) -- inferred equivalent call

		if v5.Magnitude < 0.3 then
			break
		end

		vel += v5 / p
	end

	return vel
end

function KeeperHands.solveRoll(pos: Vector3, vector3: Vector3, flag: boolean?)
	local v2 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local v3 = { groundY = v2.groundY, frames = {}, bodies = {} }
	local step = BallSim.STEP
	local v4 = flat(vector3 - pos) -- inferred equivalent call
	local v5 = not (v4.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v4.Unit
	local v6 = v4.Magnitude + KeeperHands.ROLL_PAST
	local function launch(p: number) -- 1 equivalent call inferred from this helper
		return v5 * p + Vector3.new(0, KeeperHands.ROLL_DOWN, 0), Vector3.new(v5.Z, 0, -v5.X) * (p / params.radius)
	end

	local function reach(p: number)
		local vel, spin = launch(p) -- inferred equivalent call
		local v7 = BallSim.fromEvent(flight, {
			t = 0,
			pos = pos,
			vel = vel,
			spin = spin,
			kind = "kick",
			n = 0
		}, v2.groundY)

		for _ = 1, math.ceil(8 / step) do
			if BallSim.resting(v7, flight) then
				break
			end

			v7 = BallSim.step(flight, v7, step, params, v3, false, step * BallSim.BODY_EVERY, nil)
			local dot = flat(v7.pos - pos):Dot(v5) -- inferred equivalent call

			if v6 < dot then
				return dot
			end
		end

		return flat(v7.pos - pos):Dot(v5) -- inferred equivalent call
	end

	local v7 = KeeperHands.ROLL_SPEED[1]
	local v8 = KeeperHands.ROLL_SPEED[2]

	for _ = 1, 10 do
		local midpoint = (v7 + v8) / 2

		if reach(midpoint) < v6 then
			v7 = midpoint
		else
			v8 = midpoint
		end

		if flag then
			task.wait()
		end
	end

	return launch((v7 + v8) / 2)
end

function KeeperHands.mostSent(vector3: Vector3, vector3_2: Vector3, p: number)
	local room, v2 = PitchBounds.room(vector3, vector3_2, KeeperHands.LINE_KEEP)

	if room then
		return math.min(room, v2) / (1 + KeeperHands.ROLL_ON / p)
	end

	return nil
end

function KeeperHands.mostRolled(vector3: Vector3, vector3_2: Vector3)
	local room, v2 = PitchBounds.room(vector3, vector3_2, KeeperHands.LINE_KEEP)

	if room then
		return (math.max(math.min(room, v2) - KeeperHands.ROLL_PAST, 0))
	end

	return nil
end

function KeeperHands.aimIn(vector3: Vector3, vector3_2: Vector3)
	local room, v2 = PitchBounds.room(vector3, vector3_2, KeeperHands.LINE_KEEP)

	if not room then
		return vector3_2
	end

	local ROOM_LEAST = KeeperHands.ROOM_LEAST
	local v3

	if room < ROOM_LEAST then
		v3 = -vector3_2.X
	else
		v3 = vector3_2.X
	end

	local v4

	if v2 < ROOM_LEAST then
		v4 = -vector3_2.Z
	else
		v4 = vector3_2.Z
	end

	return (Vector3.new(v3, 0, v4))
end

function KeeperHands.launch(p: string, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number, flag: boolean?)
	local v2 = flat(vector3_2) + vector3_3 * p2 -- inferred equivalent call

	local dot = flat(v2 - vector3):Dot(vector3_3) -- inferred equivalent call

	if p == "roll" then
		local mostRolled = KeeperHands.mostRolled(vector3, vector3_3)

		if mostRolled then
			v2 = flat(vector3) + vector3_3 * math.clamp(dot, 0.1, (math.max(mostRolled, 0.1))) -- inferred equivalent call
		end

		return KeeperHands.solveRoll(vector3, v2, flag)
	else
		local v3

		if p == "punt" then
			v3 = math.clamp(p2 / KeeperHands.PUNT_PACE, KeeperHands.PUNT_TIME[1], KeeperHands.PUNT_TIME[2])
		else
			v3 = math.clamp(p2 / KeeperHands.THROW_PACE, KeeperHands.THROW_TIME[1], KeeperHands.THROW_TIME[2])
		end

		local mostSent = KeeperHands.mostSent(vector3, vector3_3, v3)

		if mostSent then
			v2 = flat(vector3) + vector3_3 * math.clamp(dot, 0, mostSent) -- inferred equivalent call
		end

		local v4 = KeeperHands.solve(vector3, v2, v3, Vector3.new(0, 0, 0))

		local v5 = KeeperHands.MAX_SPEED[p]

		if v5 and v5 < v4.Magnitude then
			v4 = v4.Unit * v5
		end

		return v4, Vector3.new(0, 0, 0)
	end
end

local HttpService = game:GetService("HttpService")
local function num(value, min: number, max: number, p: number) -- 10 equivalent calls inferred from this helper
	if type(value) == "number" and value == value then
		return (math.clamp(value, min, max))
	end

	return p
end

local function pair(list, min: number, max: number, list2)
	if type(list) ~= "table" or type(list[1]) ~= "number" or type(list[2]) ~= "number" then
		return list2
	end

	local v2 = num(list[1], min, max, list2[1]) -- inferred equivalent call
	local v3 = num(list[2], min, max, list2[2]) -- inferred equivalent call
	return { math.min(v2, v3), (math.max(v2, v3)) }
end

local function readDeflect()
	local attribute = ReplicatedStorage:GetAttribute(KeeperHands.DEFLECT_ATTR)
	local result

	if type(attribute) == "string" then
		local success
		success, result = pcall(HttpService.JSONDecode, HttpService, attribute)

		if not success or type(result) ~= "table" or result.on ~= true then
			result = nil
		end
	end

	if not result then
		KeeperHands.deflect = nil
		return
	end

	local deflect = KeeperHands.DEFLECT
	KeeperHands.deflect = {
		speed = pair(result.speed, 0.5, 2.5, deflect.speed),
		curve = num(result.curve, 0.2, 5, deflect.curve), -- inferred equivalent call
		wide = pair(result.wide, 0, 3, deflect.wide),
		up = pair(result.up, -0.2, 1, deflect.up),
		turn = pair(result.turn, 0, 70, deflect.turn),
		bounce = num(result.bounce, 0, 1, deflect.bounce), -- inferred equivalent call
		most = num(result.most, 14, 88, deflect.most) -- inferred equivalent call
	}
end
readDeflect()
ReplicatedStorage:GetAttributeChangedSignal(KeeperHands.DEFLECT_ATTR):Connect(readDeflect)

local function readDiveBox()
	local attribute = ReplicatedStorage:GetAttribute(KeeperHands.DIVE_BOX_ATTR)
	local result

	if type(attribute) == "string" then
		local success
		success, result = pcall(HttpService.JSONDecode, HttpService, attribute)

		if not success or type(result) ~= "table" or result.on ~= true then
			result = nil
		end
	end

	if not result then
		KeeperHands.diveBox = nil
		return
	end

	local DIVE_BOX = KeeperHands.DIVE_BOX
	local DIVE_BOX_MOST = KeeperHands.DIVE_BOX_MOST
	KeeperHands.diveBox = {
		pad = num(result.pad, 0, DIVE_BOX_MOST, DIVE_BOX.pad), -- inferred equivalent call
		glove = num(result.glove, 0, DIVE_BOX_MOST, DIVE_BOX.glove) -- inferred equivalent call
	}
end
readDiveBox()
ReplicatedStorage:GetAttributeChangedSignal(KeeperHands.DIVE_BOX_ATTR):Connect(readDiveBox)

local function readDiveLead()
	local attribute = ReplicatedStorage:GetAttribute(KeeperHands.DIVE_LEAD_ATTR)
	local result

	if type(attribute) == "string" then
		local success
		success, result = pcall(HttpService.JSONDecode, HttpService, attribute)

		if not success or type(result) ~= "table" or result.on ~= true then
			result = nil
		end
	end

	if not result then
		KeeperHands.diveLead = nil
		return
	end

	local DIVE_LEAD = KeeperHands.DIVE_LEAD
	KeeperHands.diveLead = {
		ahead = num(result.ahead, 0, 0.3, DIVE_LEAD.ahead), -- inferred equivalent call
		most = num(result.most, 0, 3, DIVE_LEAD.most), -- inferred equivalent call
		window = num(result.window, 0, 1, DIVE_LEAD.window) -- inferred equivalent call
	}
end
readDiveLead()
ReplicatedStorage:GetAttributeChangedSignal(KeeperHands.DIVE_LEAD_ATTR):Connect(readDiveLead)

return KeeperHands