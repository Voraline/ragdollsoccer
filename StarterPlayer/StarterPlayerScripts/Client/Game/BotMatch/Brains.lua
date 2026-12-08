local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Bots = require((Game:WaitForChild("Bots")))
local BallSim = require((Game:WaitForChild("BallSim")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local Kick = require((Game:WaitForChild("Kick")))
local Dribble = require((Game:WaitForChild("Dribble")))
local BallPath = Dribble.BallPath
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local pitchBounds = Game:FindFirstChild("PitchBounds")
local module

if pitchBounds and pitchBounds:IsA("ModuleScript") then
	module = require(pitchBounds)
else
	module = nil
end

local Tutorial = script.Parent.Parent:WaitForChild("Tutorial")
local Bots2 = require((Tutorial:WaitForChild("Bots")))
local Dribble2 = require((Tutorial:WaitForChild("Dribble")))
local Kick2 = require((Tutorial:WaitForChild("Kick")))
local Poke = require((Tutorial:WaitForChild("Poke")))
local Authority = require((script.Parent:WaitForChild("Authority")))
local BallLink = require((script.Parent:WaitForChild("BallLink")))
local Round = require((script.Parent:WaitForChild("Round")))
local Bodies = require((script.Parent:WaitForChild("Bodies")))

local Config = Bots.Config
local Tactics = Bots.Tactics
local Tuning = MannequinAnimation.Tuning
local maxLaunch = Kick.Rules.KickButton and Kick.Rules.KickButton.MaxLaunch or 0.7

local LocalPlayer = Players.LocalPlayer

local Brains = {}
Brains.calm = nil
local v = { 0.3, 0.6 }

local v2 = {}

local v3 = nil
local v4 = {}
local v5 = nil
local connections = {}
local flag = false
local v6 = -1e999
local v7 = nil
local v8 = nil

local function flat(vector3: Vector3) -- 46 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function unit(vector3: Vector3, vector3_2: Vector3) -- 16 equivalent calls inferred from this helper
	local v9 = flat(vector3) -- inferred equivalent call
	return if v9.Magnitude > 0.0001 then v9.Unit else vector3_2
end

local function lerp(p: number, p2: number, p3: number)
	return p + (p2 - p) * p3
end

local function turned(unit2: Vector3, p: number) -- 1 equivalent call inferred from this helper
	local v9 = math.cos(p)
	local v10 = math.sin(p)
	return (Vector3.new(unit2.X * v9 - unit2.Z * v10, 0, unit2.X * v10 + unit2.Z * v9))
end

local function now() -- 8 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function teamOf(instance) -- 14 equivalent calls inferred from this helper
	local team = instance:GetAttribute("Team")
	return if type(team) == "string" then team else nil
end

local function isKeeper(instance): boolean -- 3 equivalent calls inferred from this helper
	return instance:GetAttribute("Role") == "Goalkeeper"
end

local function up(instance): boolean -- 8 equivalent calls inferred from this helper
	local bodyState = instance:GetAttribute("BodyState")
	return bodyState == nil or bodyState == "Animated"
end

local function attackSign(p: string) -- 10 equivalent calls inferred from this helper
	return -Round.sideOf(p)
end

local function goalAt(team: string) -- 2 equivalent calls inferred from this helper
	return Round.goal(attackSign(team)) -- inferred equivalent call
end

local function ownGoal(team: string) -- 4 equivalent calls inferred from this helper
	return Round.goal(Round.sideOf(team))
end

local function inside(vector3: Vector3)
	local pitch = Round.pitch()

	if not pitch then
		return vector3
	end

	local centre = pitch.centre
	local edge = Config.Edge
	return (Vector3.new(
		math.clamp(vector3.X, centre.X - pitch.halfLength + edge, centre.X + pitch.halfLength - edge),
		vector3.Y,
		(math.clamp(vector3.Z, centre.Z - pitch.halfWidth + edge, centre.Z + pitch.halfWidth - edge))
	))
end

local function between(rng, list) -- 5 equivalent calls inferred from this helper
	return list[1] + rng:NextNumber() * (list[2] - list[1])
end

local function everyone()
	local result = {}
	local character = LocalPlayer.Character

	if character and character.Parent then
		table.insert(result, character)
	end

	for _, v9 in Bodies.all() do
		if v9.Parent then
			table.insert(result, v9)
		end
	end

	return result
end

local function record()
	local v9 = now() -- inferred equivalent call

	if not Authority.ball() then
		return
	end

	local sample, ballVel = BallLink.ball:sample(v9)
	local v10 = {
		t = v9,
		ball = sample,
		ballVel = ballVel,
		holder = Authority.getPossessor(),
		bodies = {}
	}

	for _, v11 in everyone() do
		local root = v11:FindFirstChild("Root")

		if root and root:IsA("BasePart") then
			v10.bodies[v11] = { pos = root.Position, vel = root.AssemblyLinearVelocity }
		end
	end

	table.insert(v2, v10)

	while #v2 > 2 and v9 - v2[1].t > 1.2 do
		table.remove(v2, 1)
	end
end

local function seenAt(p: number) -- 1 equivalent call inferred from this helper
	for i = #v2, 1, -1 do
		if v2[i].t <= p then
			return v2[i]
		end
	end

	return v2[1]
end

local function extend(state, p: number)
	local flight = World.FLIGHT
	local step = BallSim.STEP
	local s = state.s
	local count = 0

	while not state.rest and s.t < p and count < 2400 do
		s = BallSim.step(flight, s, step, state.P, state.world, false, step * BallSim.BODY_EVERY, nil)
		count += 1
		table.insert(state.ts, s.t)
		table.insert(state.ps, s.pos)

		if BallSim.resting(s, flight) then
			state.rest = true
		end
	end

	state.s = s
end

local function updateForecast()
	local current = Authority.current()

	if not current then
		v3 = nil
		return
	end

	local v9 = v3

	if not v9 or v9.seq ~= current.seq then
		local v10 = World.get()

		local frames = {}

		if module then
			local success, result = pcall(module.frame)

			if success and result then
				table.insert(frames, result)
			end
		end

		local v11 = BallSim.fromEvent(World.FLIGHT, current, v10.groundY)
		v9 = {
			seq = current.seq,
			ts = { v11.t },
			ps = { v11.pos },
			s = v11,
			rest = BallSim.resting(v11, World.FLIGHT),
			P = World.params(),
			world = { groundY = v10.groundY, frames = frames, bodies = {} }
		}

		v3 = v9
	end

	extend(v9, now() + 3) -- inferred equivalent call
end

local function ballAt(p: number, p2)
	local v9 = v3

	if not v9 or p2.holder then
		return p2.ball
	end

	local ts = v9.ts
	local ps = v9.ps
	local count = #ts

	if count == 1 or p <= ts[1] then
		return ps[1]
	end

	if ts[count] <= p then
		return ps[count]
	end

	local v10 = math.clamp(math.floor((p - ts[1]) / BallSim.STEP) + 1, 1, count - 1)
	local v11 = math.clamp((p - ts[v10]) / math.max(ts[v10 + 1] - ts[v10], 1e-6), 0, 1)
	return ps[v10]:Lerp(ps[v10 + 1], v11)
end

local function topOf(instance) -- 3 equivalent calls inferred from this helper
	if instance == LocalPlayer.Character then
		return Tuning.Speed.Sprint
	end

	local v9 = Config.Side[teamOf(instance) or "Red"] or Config.Side.Red -- inferred equivalent call
	return Tuning.Speed.Sprint * v9.Sprint
end

local function outfield(p, p2: string)
	local result = {}

	for k in p.bodies do
		if not k.Parent or teamOf(k) ~= p2 or isKeeper(k) then -- inferred equivalent call
			continue
		end

		table.insert(result, k)
	end

	return result
end

local function keeperOf(p: string) -- 2 equivalent calls inferred from this helper
	local v9 = v5 and v5.keepers and v5.keepers[p]
	return if v9 and v9.Parent then v9 else nil
end

local function racers(p, p2: string)
	local result = {}

	for _, model in outfield(p, p2) do
		local body = p.bodies[model]

		if not (body and up(model)) then -- inferred equivalent call
			continue
		end

		local v9, v10 = Tactics.intercept(body.pos, body.vel, topOf(model), 0.32, function(p3: number) -- inferred equivalent call
			return ballAt(p.t + p3, p)
		end, Config.LooseStep, Config.LooseAhead, 2.5)
		table.insert(result, {
			model = model,
			t = v9 or 1e999,
			at = v10 or ballAt(p.t + Config.LooseAhead, p)
		})
	end

	table.sort(result, function(a, b): boolean
		return a.t < b.t
	end)

	return result
end

local function movers(p, team: string)
	local result = {}

	for k, body in p.bodies do
		if not (k.Parent and teamOf(k) ~= team and up(k)) then -- inferred equivalent call
			continue
		end

		local late

		if k == LocalPlayer.Character then
			late = 0.25
		else
			late = (Config.Side[teamOf(k) or "Red"] or Config.Side.Red).Reaction[1] -- inferred equivalent call
		end

		local v9 = {
			pos = body.pos,
			vel = body.vel,
			top = topOf(k), -- inferred equivalent call
			accel = 0.32,
			late = late
		}
		table.insert(result, v9)
	end

	return result
end

local function nearestTo(p, vector3: Vector3, p2: string, p3)
	local v9 = 1e999
	local v10 = nil

	for k, body in p.bodies do
		if not (k ~= p3 and k.Parent and teamOf(k) == p2 and up(k)) then -- inferred equivalent call
			continue
		end

		local magnitude = flat(body.pos - vector3).Magnitude -- inferred equivalent call

		if not (magnitude < v9) then
			continue
		end

		v10 = k
		v9 = magnitude
	end

	return v10, v9
end

local function urgencyFrom() -- 2 equivalent calls inferred from this helper
	local onClock = Round.onClock

	if onClock and type(onClock.urgency) == "number" then
		return onClock.urgency
	end

	return Config.Urgency
end

local function letInFrom() -- 1 equivalent call inferred from this helper
	local onClock = Round.onClock

	if onClock and type(onClock.letIn) == "number" then
		return onClock.letIn
	end

	return -Config.LetIn
end

local function lettingIn(): boolean -- 2 equivalent calls inferred from this helper
	local score = Round.getScore()
	return score.Blue <= score.Red and Round.secondsLeft() < letInFrom() -- inferred equivalent call
end

local function highOf(team: string, vector3: Vector3) -- 2 equivalent calls inferred from this helper
	local pitch = Round.pitch()

	if pitch then
		return (math.clamp((vector3.X - pitch.centre.X) * attackSign(team) / pitch.halfLength, -1, 1) + 1) / 2 -- inferred equivalent call
	end

	return 0.5
end

local function boxSpot(data) -- 1 equivalent call inferred from this helper
	local v9 = goalAt(data.team) -- inferred equivalent call

	if not v9 then
		return nil
	end

	local v10 = attackSign(data.team) -- inferred equivalent call
	return inside(Vector3.new(v9.lineX - v10 * Config.Shape.Box, 0, v9.z + data.lane * 6 * v10) + data.drift)
end

local function shapeSpot(data, vector3: Vector3, flag2: boolean)
	local pitch = Round.pitch()

	if not pitch then
		return vector3
	end

	local shape = Config.Shape
	local v9 = attackSign(data.team) -- inferred equivalent call
	local v10 = pitch.halfWidth - Config.Edge
	local v11 = highOf(data.team, vector3) -- inferred equivalent call
	local v12

	if flag2 then
		local width = shape.Width
		local narrow = shape.Narrow
		local v13 = math.clamp((v11 - shape.NarrowFrom) / (1 - shape.NarrowFrom), 0, 1)
		v12 = width * ((narrow - 1) * v13 + 1)
	else
		v12 = shape.WidthDefend
	end

	local v13 = pitch.centre.Z + data.lane * v12 * v10 * v9 + (vector3.Z - pitch.centre.Z) * shape.Shift
	local v14

	if flag2 then
		if data.lane == 0 then
			local v15 = -shape.Behind
			v14 = v15 + (shape.Ahead[2] - v15) * v11
		else
			local v15 = shape.Ahead[1]
			v14 = v15 + (shape.Ahead[2] - v15) * v11
		end
	else
		local v15

		if data.lane == 0 then
			v15 = shape.Defend[2]
		else
			v15 = shape.Defend[1]
		end

		v14 = -v15
	end

	local x = pitch.centre.X
	local v15 = if flag2 then shape.Home[1] else shape.Home[2]
	local v16 = x + v9 * v15
	local x2 = vector3.X
	local follow = shape.Follow
	local v17 = v16 + (x2 - v16) * follow + v9 * v14
	return inside(Vector3.new(v17, 0, v13) + data.drift)
end

local function shortSpot(data, vector3: Vector3)
	local v9 = attackSign(data.team) -- inferred equivalent call
	local pitch = Round.pitch()
	local v10

	if data.lane == 0 then
		v10 = pitch and vector3.Z > pitch.centre.Z and -1 or 1
	else
		v10 = data.lane * v9
	end

	return inside(vector3 + Vector3.new(math.cos(data.shortAngle) * v9, 0, math.sin(data.shortAngle) * v10) * data.shortDist + data.drift * 0.3)
end

local function goTo(p, to: Vector3) -- 6 equivalent calls inferred from this helper
	return {
		kind = "go",
		to = to,
		sprint = (flat(p.root.Position) - to).Magnitude > Config.SprintBeyond -- inferred equivalent call
	}
end

local function shootAt(data)
	if data.team ~= "Blue" then
		return data.S.ShotQuality
	end

	local secondsLeft = Round.secondsLeft()
	local score = Round.getScore()

	if secondsLeft < urgencyFrom() or score.Blue <= score.Red and secondsLeft < 0 then -- inferred equivalent call
		return Config.UrgentQuality
	end

	return (math.max(data.S.ShotQuality, 0.7))
end

local function aimOff(p, pos: Vector3, vector3: Vector3)
	local magnitude = flat(vector3 - pos).Magnitude -- inferred equivalent call
	return vector3 + unit(vector3 - pos, Vector3.new(1, 0, 0)):Cross(Vector3.new(0, 1, 0)) * (p.rng:NextNumber() * 2 - 1) * p.S.AimError * magnitude -- inferred equivalent call
end

local function armPass(state, to: Vector3, since: number)
	local kick = state.kick
	local pos = BallLink.ball.pos
	local v9 = aimOff(state, pos, to)
	kick.botAim = {
		kind = "Ground",
		dir = unit(v9 - pos, Vector3.new(1, 0, 0)), -- inferred equivalent call
		atGoal = false,
		launch = 0,
		height = 0
	}
	function kick.assistTo()
		return v9
	end

	kick.armed = {
		intent = "Pass",
		charge = 0.35,
		untilT = since + 1.2,
		since = since,
		label = "PASS",
		view = nil
	}
end

local function armLoft(state, to: Vector3, since: number)
	local kick = state.kick
	local pos = BallLink.ball.pos
	local v9 = aimOff(state, pos, to)
	kick.botAim = {
		kind = "Loft",
		dir = unit(v9 - pos, Vector3.new(1, 0, 0)), -- inferred equivalent call
		loft = 0.6,
		atGoal = false,
		launch = 0.5,
		height = 0.5 / maxLaunch,
		lofted = true
	}
	function kick.assistTo()
		return v9
	end

	kick.armed = {
		intent = "Pass",
		charge = 0.6,
		untilT = since + 1.2,
		since = since,
		label = "LOB",
		view = nil
	}
end

local function armShot(data, goal, since: number, miss: boolean)
	local kick = data.kick
	local pos = BallLink.ball.pos
	local v9 = keeperOf(data.team == "Blue" and "Red" or "Blue") -- inferred equivalent call
	local root = v9 and v9:FindFirstChild("Root")
	local position

	if root then
		position = root.Position
	end

	local v10 = Tactics.shotTarget(pos, goal, position, 2.5)
	local charge = 0.8 + data.rng:NextNumber() * 0.2
	local launch = 0.03 + data.rng:NextNumber() * 0.07

	if miss then
		local number = data.rng:NextNumber()

		if number < 0.6 or not position then
			local v11 = data.rng:NextNumber() < 0.5 and -1 or 1
			local v12 = Config.MissWide[1] + data.rng:NextNumber() * (Config.MissWide[2] - Config.MissWide[1])
			v10 = Vector3.new(goal.lineX, 0, goal.z + v11 * (goal.halfWidth + v12))
		elseif number < 0.85 then
			launch = maxLaunch
			charge = 1
		else
			v10 = Vector3.new(position.X, 0, position.Z)
			charge = Config.MissSoft
			launch = 0
		end
	else
		v10 = aimOff(data, pos, v10)
	end

	kick.botAim = {
		kind = "Point",
		dir = unit(v10 - pos, Vector3.new(1, 0, 0)), -- inferred equivalent call
		atGoal = true,
		launch = launch,
		height = launch / maxLaunch,
		exact = miss
	}
	kick.assistTo = nil
	kick.armed = {
		intent = "Shoot",
		charge = charge,
		untilT = since + 1.2,
		since = since,
		label = "SHOT",
		view = nil
	}
end

local function armClear(state, since: number)
	local kick = state.kick
	local pos = BallLink.ball.pos
	local pitch = Round.pitch()
	local v9 = pitch and pos.Z > pitch.centre.Z and 1 or -1
	local v10 = flat(Vector3.new(attackSign(state.team), 0, v9 * 0.6)) -- inferred equivalent call
	kick.botAim = {
		kind = "Loft",
		dir = not (v10.Magnitude > 0.0001) and Vector3.new(1, 0, 0) or v10.Unit,
		loft = 0.6,
		atGoal = false,
		launch = 0.35,
		height = 0.35 / maxLaunch
	}
	kick.assistTo = nil
	kick.armed = {
		intent = "Shoot",
		charge = 1,
		untilT = since + 1.2,
		since = since,
		label = "CLEAR",
		view = nil
	}
end

local function onBall(data, p, p2: number)
	local v9 = flat(data.root.Position) -- inferred equivalent call
	local team = data.team
	local goal = goalAt(team) -- inferred equivalent call
	local v10 = attackSign(team) -- inferred equivalent call
	local v11 = movers(p, team)
	local _, v12 = nearestTo(p, v9, data.other)
	local character = LocalPlayer.Character

	local v14 = nil
	local act = data.act
	local function consider(state)
		if act and state.kind == act.kind and state.mate == act.mate then
			state.score += Config.Stick
		end

		state.score += (data.rng:NextNumber() * 2 - 1) * Config.Variety

		if not v14 or state.score > v14.score then
			v14 = state
		end
	end

	local v15

	if p2 - data.takenAt < data.settle then
		v15 = Config.Pressed <= v12
	else
		v15 = false
	end

	if team == "Blue" and character and p2 - v6 < 4 + Config.KickoffPass and teamOf(character) == "Blue" then -- inferred equivalent call
		local body = p.bodies[character]

		if p2 - v6 < Config.KickoffPass or v15 then
			local v16

			if body then
				v16 = flat(body.pos) - v9 -- inferred equivalent call
			else
				v16 = Vector3.new(v10, 0, 0)
			end

			return {
				kind = "dribble",
				dir = unit(v16, Vector3.new(v10, 0, 0)), -- inferred equivalent call
				sprint = false,
				pace = 0.15,
				score = 0
			}
		end

		v6 = -1e999

		if body then
			return {
				kind = "pass",
				to = inside(flat(body.pos) + flat(body.vel) * Config.PassLead), -- inferred equivalent call
				mate = character,
				score = 10
			}
		end
	end

	for _, mate in outfield(p, team) do
		if v15 or mate == data.model or not up(mate) then -- inferred equivalent call
			continue
		end

		local body = p.bodies[mate]
		local to = inside(Tactics.passLead(v9, body.pos, body.vel, Config))
		local magnitude = (to - v9).Magnitude

		if magnitude < Config.PassMin or Config.PassMax < magnitude then
			continue
		end

		local v16 = (to.X - v9.X) * v10 / 100
		local _, v17 = nearestTo(p, to, data.other)
		local v18 = not goal and 0 or Tactics.shotQuality(to, goal, nil, {})
		local v19 = v16 * 0.6 + math.clamp(v17 / 25, 0, 1) * 0.3 + v18 * 0.8

		if v12 < Config.Pressed then
			v19 += 0.25
		end

		if Tactics.passMargin(v9, to, magnitude / Tactics.passTime(magnitude, Config), v11, 2.5) >= Config.PassMargin then
			local score = 0.25 + v19

			if mate == character then
				score += data.S.PassToYou
			end

			consider({ kind = "pass", to = to, mate = mate, score = score })
		end

		if not (mate ~= character and Config.LoftMin <= magnitude and Config.LoftClear <= v17) then
			continue
		end

		local score = 0.12 + v19

		if math.abs(to.Z - v9.Z) >= Config.Switch then
			score += Config.SwitchBonus
		end

		consider({ kind = "loft", to = to, mate = mate, score = score })
	end

	local v16

	if team == "Blue" then
		v16 = Round.secondsLeft() < urgencyFrom() -- inferred equivalent call
	else
		v16 = false
	end

	if
		goal
		and not v15
		and (Vector3.new(goal.lineX, 0, goal.z) - v9).Magnitude < data.S.ShootFrom * (v16 and 1.35 or 1)
	then
		local v17 = keeperOf(data.other) -- inferred equivalent call
		local v18 = v17 and p.bodies[v17]
		local pos = {}

		for k, body in p.bodies do
			if k ~= v17 and k.Parent and teamOf(k) == data.other then -- inferred equivalent call
				table.insert(pos, body.pos)
			end
		end

		local shotQuality = Tactics.shotQuality
		local v19

		if v18 then
			v19 = v18.pos
		end

		local v20 = shotQuality(v9, goal, v19, pos)

		if team == "Red" then
			if data.S.ShotQuality <= v20 then
				consider({
					kind = "shoot",
					goal = goal,
					miss = true,
					score = 0.45 + v20
				})
			end
		elseif shootAt(data) <= v20 then
			consider({
				kind = "shoot",
				goal = goal,
				miss = false,
				score = 0.6 + v20
			})
		end
	end

	local vector3

	if goal then
		local v17 = Vector3.new(goal.lineX, 0, goal.z) - v9
		vector3 = Vector3.new(v10, 0, 0)
		vector3 = unit(v17, vector3) -- inferred equivalent call
	else
		vector3 = Vector3.new(v10, 0, 0)
	end

	local v17 = false
	local v18 = nil

	for k, body in p.bodies do
		if not (k.Parent and teamOf(k) == data.other and up(k)) then -- inferred equivalent call
			continue
		end

		local vector = flat(body.pos) - v9 -- inferred equivalent call
		v17 = vector.Magnitude < Config.Space
			and vector:Dot(vector3) > 0
			and (vector - vector3 * vector:Dot(vector3)).Magnitude < 7
			or v17

		if vector.Magnitude < Config.Pressed then
			v18 = flat(body.pos) -- inferred equivalent call
		end
	end

	local dir

	if v17 then
		local pitch = Round.pitch()
		dir = unit(vector3 + Vector3.new(0, 0, pitch and v9.Z > pitch.centre.Z and -1 or 1) * 0.9, vector3) -- inferred equivalent call
	else
		dir = vector3
	end

	if v18 then
		dir = unit(v9 - v18 + vector3 * 0.5, vector3) -- inferred equivalent call
	end

	local score = (v17 and 0 or 0.25) + 0.35 - (v18 and 0.3 or 0)

	if not v16 then
		score -= math.clamp((p2 - data.takenAt - 2) * 0.15, 0, 0.7)
	end

	if team == "Red" and goal and math.abs(v9.X - goal.lineX) < Config.RedKeepOut then
		score -= 1
	end

	if goal and (Vector3.new(goal.lineX, 0, goal.z) - v9).Magnitude < 25 then
		score -= 0.4
	end

	consider({
		kind = "dribble",
		dir = dir,
		sprint = not (v17 or v18),
		score = score
	})
	local v19 = ownGoal(team) -- inferred equivalent call

	if v18 and v19 and not v15 and math.abs(v9.X - v19.lineX) < 70 then
		consider({ kind = "clear", score = 0.4 })
	end

	return v14
end

local function support(state, p, holder, p2: number)
	local body = p.bodies[holder]

	if not body then
		return { kind = "idle" }
	end

	local v9 = flat(body.pos) -- inferred equivalent call

	if state.possOf ~= holder then
		state.possOf = holder
		state.shortAngle = 0.5 + state.rng:NextNumber() * 1.3
		state.shortDist = between(state.rng, Config.Short) -- inferred equivalent call
	end

	local runTo = state.runTo

	if runTo and p2 - state.passedAt < Config.GiveAndGo then
		return { kind = "go", to = runTo, sprint = true }
	end

	local character = LocalPlayer.Character
	local v10 = character and p.bodies[character]
	local v11 = nil
	local v12, bodyState, position, magnitude

	if state.team == "Blue" and v10 and holder ~= character then
		if not ((flat(v10.pos) - v9).Magnitude < 35) then -- inferred equivalent call
			v12 = 1e999

			for k, v13 in v4 do
				if not (v13.team == state.team and v13.model ~= holder and v13.model.Parent) then
					continue
				end

				bodyState = v13.model:GetAttribute("BodyState")

				if not (bodyState == nil or bodyState == "Animated") then
					continue
				end

				position = v13.root.Position
				magnitude = (flat(position) - v9).Magnitude -- inferred equivalent call

				if not (magnitude < v12) then
					continue
				end

				v11 = v13
				v12 = magnitude
			end
		end
	else
		v12 = 1e999

		for k, v13 in v4 do
			if not (v13.team == state.team and v13.model ~= holder and v13.model.Parent) then
				continue
			end

			bodyState = v13.model:GetAttribute("BodyState")

			if not (bodyState == nil or bodyState == "Animated") then
				continue
			end

			position = v13.root.Position
			magnitude = (flat(position) - v9).Magnitude -- inferred equivalent call

			if not (magnitude < v12) then
				continue
			end

			v11 = v13
			v12 = magnitude
		end
	end

	if v11 ~= state then
		local freeRun = state.freeRun

		if freeRun and p2 < freeRun.untilT then
			return { kind = "go", to = freeRun.to, sprint = true }
		end

		if state.freeRunAt <= p2 then
			local freeRun2 = Config.FreeRun
			local v13 = attackSign(state.team) -- inferred equivalent call
			state.freeRunAt = p2 + between(state.rng, freeRun2.Every) -- inferred equivalent call
			local v14 = between(state.rng, freeRun2.Ahead) * (state.rng:NextNumber() < 0.25 and -0.5 or 1) -- inferred equivalent call
			state.freeRun = {
				to = inside(shapeSpot(state, v9, true) + Vector3.new(
					v13 * v14,
					0,
					(state.rng:NextNumber() * 2 - 1) * freeRun2.Across
				)),
				untilT = p2 + between(state.rng, freeRun2.For) -- inferred equivalent call
			}
			return { kind = "go", to = state.freeRun.to, sprint = true }
		end
	end

	local v13

	if v11 == state then
		v13 = shortSpot(state, v9)
	else
		v13 = shapeSpot(state, v9, true)
	end

	if v11 == state and highOf(state.team, v9) > Config.Shape.BoxFrom then -- inferred equivalent call
		v13 = boxSpot(state) or v13 -- inferred equivalent call
	end

	local _, v14 = nearestTo(p, flat(state.root.Position), state.other) -- inferred equivalent call

	if v14 > 12 and state.callUntil + 2.5 < p2 and state.rng:NextNumber() < 0.35 then
		state.callUntil = p2 + 1.2
	end

	return goTo(state, v13) -- inferred equivalent call
end

local function defend(state, p, holder)
	local body = p.bodies[holder]
	local v9 = ownGoal(state.team) -- inferred equivalent call

	if not (body and v9) then
		return { kind = "idle" }
	end

	local v10 = flat(body.pos) -- inferred equivalent call
	local vector3 = Vector3.new(v9.lineX, 0, v9.z)

	if isKeeper(holder) then -- inferred equivalent call
		return goTo(state, shapeSpot(state, v10, false)) -- inferred equivalent call
	else
		local v11 = {}

		for _, model in outfield(p, state.team) do
			local body2 = p.bodies[model]

			if not (body2 and up(model)) then -- inferred equivalent call
				continue
			end

			local v12 = {
				model = model,
				t = Tactics.reachTime(body2.pos, body2.vel, v10, topOf(model), 0.32, 3) -- inferred equivalent call
			}
			table.insert(v11, v12)
		end

		table.sort(v11, function(a, b): boolean
			return a.t < b.t
		end)
		local v12 = 0

		for k, v13 in v11 do
			if v13.model == state.model then
				v12 = k
			end
		end

		if state.team == "Red" and lettingIn() and holder ~= LocalPlayer.Character then -- inferred equivalent call
			return goTo(state, shapeSpot(state, v10, false)) -- inferred equivalent call
		end

		if v12 == 1 then
			return { kind = "press", target = holder }
		end

		if v12 == 2 then
			return goTo(state, inside(v10 + unit(vector3 - v10, Vector3.new(1, 0, 0)) * Config.Cover)) -- inferred equivalent call
		else
			local v13 = shapeSpot(state, v10, false)
			local v14, v15 = nearestTo(p, v13, state.team == "Blue" and "Red" or "Blue", holder)

			if v14 and not isKeeper(v14) and v15 < 40 then -- inferred equivalent call
				local v16 = flat(p.bodies[v14].pos) -- inferred equivalent call
				v13 = inside(v13:Lerp(
					v16 + unit(vector3 - v16, Vector3.new(1, 0, 0)) * Config.MarkGoalSide, -- inferred equivalent call
					Config.Mark
				))
			end

			return goTo(state, v13) -- inferred equivalent call
		end
	end
end

local function loose(data, p)
	local v9 = racers(p, data.team)
	local v10 = racers(p, data.other)
	local v11 = v9[1]
	local character = LocalPlayer.Character
	local v12 = nil
	local v13 = nil
	local v14 = nil

	for _, v15 in v9 do
		if v15.model == character then
			v14 = v15
		elseif not v12 then
			v12 = v15
		end

		if v15.model == data.model then
			v13 = v15
		end
	end

	if v13 then
		local v15

		if v12 == v13 then
			v15 = not (v14 and v14.t + Config.YouFirst < v13.t)
		else
			v15 = false
		end

		local v16 = (flat(data.root.Position) - flat(p.ball)).Magnitude < Config.ChaseNear -- inferred equivalent call

		if v15 or v16 then
			return { kind = "chase", to = v13.at, sprint = true }
		end
	end

	local v15

	if v11 == nil then
		v15 = false
	else
		v15 = not v10[1] or v11.t <= v10[1].t + 0.2
	end

	local v16 = if v11 then v11.at else p.ball
	return goTo(data, shapeSpot(data, flat(v16), v15)) -- inferred equivalent call
end

local function pick(object, items)
	local number = object:NextNumber()
	local v9 = "Stand"

	for k, item in items do
		number -= item

		if number <= 0 then
			return k
		end

		v9 = k
	end

	return v9
end

local function mood(data, since: number)
	local state = Round.getState()
	local v9 = v7
	local v10

	if state == "Over" then
		v10 = data.team == "Blue"
	elseif v9 == nil then
		v10 = false
	else
		v10 = v9.team == data.team
	end

	local scorer

	if v9 and state ~= "Over" then
		scorer = v9.scorer
	end

	local v11

	if v10 then
		if scorer == data.model then
			v11 = "Celebrate"
		else
			local rng = data.rng
			local happy = Config.Happy
			local number = rng:NextNumber()
			v11 = "Stand"

			for k, v12 in happy do
				number -= v12

				if number <= 0 then
					v11 = k
					break
				end

				v11 = k
			end
		end
	else
		local rng = data.rng
		local sad = Config.Sad
		local number = rng:NextNumber()
		v11 = "Stand"

		for k, v12 in sad do
			number -= v12

			if number <= 0 then
				v11 = k
				break
			end

			v11 = k
		end
	end

	local plan = v11 == "Join" and not (scorer and scorer.Parent) and "Wander" or v11

	local pitch = Round.pitch()
	local v12 = flat(data.root.Position) -- inferred equivalent call
	local v14 = attackSign(data.team) -- inferred equivalent call
	local v15 = { kind = "mood", plan = plan, since = since }

	if plan == "Celebrate" then
		local v16 = data.rng:NextNumber() < 0.5 and -1 or 1
		v15.dir = unit(Vector3.new(-v14 * (0.3 + data.rng:NextNumber() * 0.6), 0, v16), Vector3.new(0, 0, 1)) -- inferred equivalent call
		v15.untilT = since + between(data.rng, Config.CelebrateRun) -- inferred equivalent call
		return v15
	elseif plan == "Join" then
		v15.target = scorer
		local v16 = data.rng:NextNumber() * 3.141592653589793 * 2
		local v17 = math.cos(v16)
		local v18 = math.sin(v16)
		v15.offset = Vector3.new(v17 * 1 - v18 * 0, 0, v18 * 1 + v17 * 0) * (3.5 + data.rng:NextNumber() * 3)
		return v15
	else
		if plan == "Walk" and pitch then
			v15.to = inside(Vector3.new(
				pitch.centre.X - v14 * (15 + data.rng:NextNumber() * 40),
				0,
				v12.Z + (data.rng:NextNumber() * 2 - 1) * 30
			))
			return v15
		end

		if plan == "Wander" then
			local v16 = data.rng:NextNumber() * 3.141592653589793 * 2
			local v17 = math.cos(v16)
			local v18 = math.sin(v16)
			v15.to = inside(v12 + Vector3.new(v17 * 1 - v18 * 0, 0, v18 * 1 + v17 * 0) * (8 + data.rng:NextNumber() * 18))
			v15.next = since + 2 + data.rng:NextNumber() * 2
			return v15
		else
			v15.plan = "Stand"
			local v16 = data.rng:NextNumber() * 3.141592653589793 * 2
			local v17 = math.cos(v16)
			local v18 = math.sin(v16)
			v15.face = Vector3.new(v17 * 1 - v18 * 0, 0, v18 * 1 + v17 * 0)

			return v15
		end
	end
end

local function think(state, p: number)
	local v9 = seenAt(p - state.late) -- inferred equivalent call

	if not (v9 and state.model.Parent) then
		return
	end

	if state.driftAt <= p then
		state.driftAt = p + Config.Shape.DriftEvery * (0.7 + state.rng:NextNumber() * 0.6)
		local v10 = state.rng:NextNumber() * 3.141592653589793 * 2
		local v11 = math.cos(v10)
		local v12 = math.sin(v10)
		state.driftTo = Vector3.new(v11 * 1 - v12 * 0, 0, v12 * 1 + v11 * 0) * state.rng:NextNumber() * Config.Shape.Drift
	end

	state.drift = state.drift:Lerp(state.driftTo, 0.08)

	if not up(state.model) then -- inferred equivalent call
		state.act = { kind = "idle" }
	elseif Round.holding and Round.holding() then
		if state.kick.armed or state.kick.active then
			state.kick:cancel()
		end

		state.act = { kind = "idle" }
		state.moodKey = nil
	else
		local state2 = Round.getState()

		if state2 == "Playing" then
			state.moodKey = nil

			local kick = state.kick

			if kick.armed or kick.active and not kick.active.struck then
				if state.carrier:has() then
					return
				end

				kick:cancel()
			end

			if state.carrier:has() then
				if state.takenAt == 1e999 then
					state.takenAt = p
					state.settle = v[1] + state.rng:NextNumber() * (v[2] - v[1])
				end
			else
				state.takenAt = 1e999
			end

			local calm = Brains.calm
			local role = calm
				and state.team == "Red"
				and not state.carrier:has()
				and p < calm.untilT
				and calm.roles[state.model]

			if role then
				state.act = { kind = "shadow", role = role }
				return
			end

			local act

			if state.carrier:has() then
				act = onBall(state, v9, p)
			elseif v9.holder and v9.holder.Parent then
				if teamOf(v9.holder) == state.team then -- inferred equivalent call
					act = support(state, v9, v9.holder, p)
				else
					act = defend(state, v9, v9.holder)
				end
			else
				act = loose(state, v9)
			end

			if not act then
				return
			end

			state.act = act
			local kind = act.kind

			if kind == "pass" or kind == "loft" then
				if kind == "pass" then
					armPass(state, act.to, p)
				else
					armLoft(state, act.to, p)
				end

				local v10 = flat(state.root.Position) -- inferred equivalent call
				local v11 = attackSign(state.team) -- inferred equivalent call
				state.passedAt = p
				state.runTo = inside(v10 + Vector3.new(
					v11 * (22 + state.rng:NextNumber() * 14),
					0,
					(state.rng:NextNumber() * 2 - 1) * 18
				))
			elseif kind == "shoot" then
				armShot(state, act.goal, p, act.miss)
			elseif kind == "clear" then
				armClear(state, p)
			end
		else
			local score = Round.getScore()
			local moodKey = state2 .. score.Blue .. "-" .. score.Red

			if state.moodKey ~= moodKey then
				state.moodKey = moodKey
				state.kick:cancel()
				state.act = mood(state, p)
			end
		end
	end
end

local function drive(data, vector3: Vector3, p: number, vector3_2: Vector3?)
	if not up(data.model) then -- inferred equivalent call
		return
	end

	local activeController

	if data.sensor and data.sensor.SensedPart then
		activeController = data.ground
	else
		activeController = data.air
	end

	if activeController and data.cm.ActiveController ~= activeController then
		data.cm.ActiveController = activeController
	end

	Bots2.drive(data.model, vector3, p, vector3_2)
end

local function steer(state, vector3: Vector3, flag2: boolean, vector3_2: Vector3?, progressAt: number, p: number?)
	local progressPos = flat(state.root.Position) -- inferred equivalent call
	local v9 = flat(vector3) - progressPos -- inferred equivalent call

	local magnitude = v9.Magnitude

	if not p then
		if flag2 or Config.SprintBeyond < magnitude then
			p = Tuning.Speed.Sprint * state.S.Sprint
		else
			p = Tuning.Speed.Jog
		end
	end

	if state.team == "Red" and lettingIn() and (state.act or {}).kind ~= "press" then -- inferred equivalent call
		p *= Config.LetInSprint
	end

	local v10

	if magnitude > 0.4 then
		local unit2 = v9.Unit

		if not state.arcFor or (state.arcFor - flat(vector3)).Magnitude > 12 then -- inferred equivalent call
			state.arcFor = flat(vector3) -- inferred equivalent call
			state.arc = (state.rng:NextNumber() * 2 - 1) * Config.Shape.Arc
		end

		v10 = turned(unit2, state.arc * math.clamp((magnitude - 6) / 40, 0, 1)) * math.clamp(magnitude / Config.Arrive, 0, 1) -- inferred equivalent call
	else
		v10 = Vector3.new(0, 0, 0)
	end

	for _, v11 in everyone() do
		if v11 == state.model then
			continue
		end

		local root = v11:FindFirstChild("Root")

		if not (root and root:IsA("BasePart")) then
			continue
		end

		local v12 = progressPos - flat(root.Position) -- inferred equivalent call
		local magnitude2 = v12.Magnitude

		if magnitude2 > 0.001 and magnitude2 < Config.AvoidRange and v10.Magnitude > 0.1 then
			v10 += v12.Unit * (1 - magnitude2 / Config.AvoidRange) * 0.6
		end
	end

	local sidestep = state.sidestep

	if sidestep and progressAt < sidestep.untilT then
		v10 = sidestep.dir
	elseif magnitude > 4 and v10.Magnitude > 0.3 then
		if (progressPos - state.progressPos).Magnitude > 1.5 then
			state.progressPos = progressPos
			state.progressAt = progressAt
		elseif progressAt - state.progressAt > Config.Stuck then
			state.sidestep = {
				dir = v9.Unit:Cross(Vector3.new(0, 1, 0)) * (state.rng:NextNumber() < 0.5 and -1 or 1),
				untilT = progressAt + 0.8
			}
			state.progressAt = progressAt
		end
	else
		state.progressPos = progressPos
		state.progressAt = progressAt
	end

	if v10.Magnitude > 1 then
		v10 = v10.Unit
	end

	drive(state, v10, p, vector3_2)
end

local function press(state, p, p2: number, p3: number)
	local target = p.target
	local root = target and target.Parent and target:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		drive(state, Vector3.new(0, 0, 0), Tuning.Speed.Jog, nil)
		return
	end

	local v9 = ownGoal(state.team) -- inferred equivalent call
	local v10 = flat(root.Position) -- inferred equivalent call
	local v11

	if v9 then
		v11 = unit(Vector3.new(v9.lineX, 0, v9.z) - v10, Vector3.new(1, 0, 0)) -- inferred equivalent call
	else
		v11 = Vector3.new(1, 0, 0)
	end

	local v12 = flat(BallLink.ball.pos) -- inferred equivalent call
	local v13 = flat(state.root.Position) -- inferred equivalent call
	local vector = v12 - v13

	local v14 = 2 + (1 - state.S.Press) * 6
	local v15

	if vector.Magnitude < 12 then
		v15 = v12
	else
		v15 = v12 + v11 * v14
	end

	steer(state, v15, true, vector, p2)
	local v16 = Authority.dribble() == target
	local v17 = p2 - state.triedAt > state.S.TackleEvery

	if vector.Magnitude < state.S.PokeReach and p2 - state.pokeAt > state.S.PokeEvery then
		local v18 = flat(state.root.CFrame.LookVector) -- inferred equivalent call

		if
			v18.Magnitude > 0.001
			and vector.Magnitude > 0.001
			and v18.Unit:Dot(vector.Unit) > 0.3
			and state.poke:press()
		then
			state.pokeAt = p2
			state.triedAt = p2
			v17 = false
		end
	end

	if
		v16
		and p2 - state.slideAt > state.S.SlideEvery
		and vector.Magnitude < 9
		and vector.Magnitude > 2
		and (v17 or state.rng:NextNumber() < state.S.SlideChance * p3)
	then
		state.slideAt = p2
		state.triedAt = p2
		vector = unit(v12 + flat(root.AssemblyLinearVelocity) * 0.25 - v13, vector) -- inferred equivalent call
		local cross = vector:Cross(Vector3.new(0, 1, 0))
		local v18 = (v12 - v13):Dot(cross) > 0 and 2 or 1
		Bodies.slide(state.model, vector, v18)
	end
end

local function shadow(data, p, progressAt: number)
	local calm = Brains.calm
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local v9 = flat(BallLink.ball.pos) - flat(data.root.Position) -- inferred equivalent call

	if not (v9.Magnitude > 1) then
		v9 = nil
	end

	if not (calm and progressAt < calm.untilT and characterRoot and characterRoot:IsA("BasePart")) then
		drive(data, Vector3.new(0, 0, 0), Tuning.Speed.Jog, v9)
		return
	end

	local v10 = flat(characterRoot.Position) -- inferred equivalent call

	if progressAt < calm.standUntil then
		local jog = Tuning.Speed.Jog
		drive(data, Vector3.new(0, 0, 0), jog, v10 - flat(data.root.Position)) -- inferred equivalent call
	else
		local role = p.role
		local v11 = ownGoal(data.team) -- inferred equivalent call
		local vector

		if v11 then
			vector = unit(Vector3.new(v11.lineX, 0, v11.z) - v10, Vector3.new(1, 0, 0)) -- inferred equivalent call
		else
			vector = Vector3.new(1, 0, 0)
		end

		local v12 = inside(v10 + vector:Cross(Vector3.new(0, 1, 0)) * role.side * role.lateral + vector * role.ahead)
		local sprint = role.sprint == true
		local v13

		if not role.sprint then
			v13 = Tuning.Speed.Jog
		end

		steer(data, v12, sprint, v9, progressAt, v13)
	end
end

local function moodMove(data, state, progressAt: number)
	local v9 = flat(data.root.Position) -- inferred equivalent call
	local plan = state.plan

	if plan == "Celebrate" then
		if progressAt < state.untilT then
			drive(data, state.dir, Tuning.Speed.Sprint * data.S.Sprint, state.dir)
			return
		end

		if state.slid then
			drive(data, Vector3.new(0, 0, 0), Tuning.Speed.Jog, nil)
			return
		end

		state.slid = true
		Bodies.slide(data.model, state.dir, data.rng:NextNumber() < 0.5 and 1 or 2)
	elseif plan == "Join" then
		local root = state.target and state.target.Parent and state.target:FindFirstChild("Root")

		if not (root and root:IsA("BasePart")) then
			drive(data, Vector3.new(0, 0, 0), Tuning.Speed.Jog, nil)
			return
		end

		local v10 = flat(root.Position) + state.offset -- inferred equivalent call
		local v11 = flat(root.Position) - v9 -- inferred equivalent call

		if (v10 - v9).Magnitude > 1.5 then
			steer(data, v10, true, nil, progressAt)
		else
			drive(data, Vector3.new(0, 0, 0), Tuning.Speed.Jog, v11)
		end
	elseif plan == "Wander" then
		if state.next < progressAt or (state.to - v9).Magnitude < 2 then
			local v10 = data.rng:NextNumber() * 3.141592653589793 * 2
			local v11 = math.cos(v10)
			local v12 = math.sin(v10)
			state.to = inside(v9 + Vector3.new(v11 * 1 - v12 * 0, 0, v12 * 1 + v11 * 0) * (8 + data.rng:NextNumber() * 18))
			state.next = progressAt + 2 + data.rng:NextNumber() * 2
		end

		steer(data, state.to, false, nil, progressAt, Tuning.Speed.Jog)
	elseif plan ~= "Walk" then
		drive(data, Vector3.new(0, 0, 0), Tuning.Speed.Jog, state.face)
	elseif (state.to - v9).Magnitude > 2 then
		steer(data, state.to, false, nil, progressAt, Tuning.Speed.Jog * 0.45)
	else
		drive(data, Vector3.new(0, 0, 0), Tuning.Speed.Jog, nil)
	end
end

local function actuate(data, p: number, p2: number)
	if not data.model.Parent then
		return
	end

	local v9 = Round.holding and Round.holding() and { kind = "idle" } or data.act or {
		kind = "idle"
	}
	local pos = BallLink.ball.pos
	local v10 = flat(data.root.Position) -- inferred equivalent call
	local v11 = flat(pos) - v10 -- inferred equivalent call

	local kind = v9.kind

	if kind == "go" or kind == "chase" then
		local to = v9.to
		local sprint = v9.sprint == true

		if kind == "chase" then
			v11 = nil
		end

		steer(data, to, sprint, v11, p)
	elseif kind == "press" then
		press(data, v9, p, p2)
	elseif kind == "dribble" then
		local v12

		if v9.sprint then
			v12 = Tuning.Speed.Sprint * data.S.Sprint
		else
			v12 = Tuning.Speed.Jog
		end

		drive(data, v9.dir * (v9.pace or 1), v12, v9.dir)
	elseif kind == "pass" or kind == "loft" or kind == "shoot" or kind == "clear" then
		local botAim = data.kick.botAim
		local v12

		if botAim then
			v12 = botAim.dir
		else
			v12 = unit(v11, Vector3.new(1, 0, 0)) -- inferred equivalent call
		end

		drive(data, v12 * 0.5, Tuning.Speed.Jog, v12)
	elseif kind == "shadow" then
		shadow(data, v9, p)
	elseif kind == "mood" then
		moodMove(data, v9, p)
	else
		local jog = Tuning.Speed.Jog

		if not (v11.Magnitude > 1) then
			v11 = nil
		end

		drive(data, Vector3.new(0, 0, 0), jog, v11)
	end

	data.model:SetAttribute("Call", p < data.callUntil and kind ~= "mood" and 2 or nil)
end

local function loftVelocity(pos: Vector3, vector3: Vector3)
	local v9 = flat(vector3 - pos) -- inferred equivalent call
	local v10 = math.max(v9.Magnitude - 4, 5)
	local v11 = unit(v9, Vector3.new(1, 0, 0)) -- inferred equivalent call
	local v12 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local v13 = { groundY = v12.groundY, frames = {}, bodies = {} }

	local v14 = 2 * BallSim.STEP
	local function carry(p: number)
		local vel = v11 * p * 0.8775825618903728 + Vector3.new(0, 1, 0) * p * 0.479425538604203
		local v15 = BallSim.fromEvent(flight, {
			seq = 0,
			t = 0,
			pos = pos,
			vel = vel,
			spin = Vector3.new(0, 0, 0),
			kind = "kick",
			by = 0,
			pid = 0,
			n = 0
		}, v12.groundY)
		local flag2 = false

		for _ = 1, 600 do
			v15 = BallSim.step(flight, v15, v14, params, v13, false, 0, nil)

			if v15.vel.Y < 0 then
				flag2 = true
			elseif flag2 then
				break
			end

			if flag2 and v15.pos.Y <= v12.groundY + 0.05 then
				break
			end
		end

		return flat(v15.pos - pos).Magnitude -- inferred equivalent call
	end

	local v15 = 10
	local v16 = 160

	for _ = 1, 16 do
		local midpoint = (v15 + v16) / 2

		if carry(midpoint) < v10 then
			v15 = midpoint
		else
			v16 = midpoint
		end
	end

	local midpoint = (v15 + v16) / 2
	return v11 * midpoint * 0.8775825618903728 + Vector3.new(0, 1, 0) * midpoint * 0.479425538604203
end

local function makeBrain(model, team: string, k: number, lane: number)
	local carrier = Dribble2.new(model, BallLink.ball, {
		team = team,
		serverTime = true,
		others = function()
			local character = LocalPlayer.Character
			local characterRoot = character and character:FindFirstChild("Root")

			if characterRoot and characterRoot:IsA("BasePart") and teamOf(character) ~= team then -- inferred equivalent call
				return { characterRoot.Position }
			end

			return {}
		end
	})

	carrier.canTake = true
	BallLink.add(carrier)
	local kick = Kick2.new(carrier)
	function kick.isLocked(): boolean
		return false
	end

	function kick.aimNow(p, _: Vector3, dir: Vector3, _)
		return p.botAim or {
			kind = "Ground",
			dir = dir,
			atGoal = false,
			launch = 0,
			height = 0
		}
	end

	function kick:cancel()
		self.charging = nil
		self.armed = nil
		local animator = carrier:animator()

		if animator and self.active and animator.kick and animator.kick.id == self.active.id then
			animator.kick = nil
		end

		self.active = nil
	end

	function kick.solve(p, data, pos: Vector3)
		local v9

		if data.aim and data.aim.exact then
			local clone = table.clone(data.pick)
			clone.errorScale = 0
			clone.straight = true
			v9 = table.clone(data)
			v9.pick = clone
		else
			v9 = data
		end

		local solve = Kick2.solve(p, v9, pos)
		local v10

		if data.intent == "Pass" and p.assistTo then
			v10 = p.assistTo()
		end

		local v11

		if v10 then
			v11 = flat(v10 - pos) -- inferred equivalent call
		else
			v11 = Vector3.new(0, 0, 0)
		end

		if not (v10 and v11.Magnitude > 1) then
			return solve
		end

		local world = BallLink.ball.world

		if data.aim and data.aim.lofted then
			solve.vel = loftVelocity(pos, v10)
			solve.spin = Vector3.new(0, 0, 0)
			return solve
		else
			local passLaunch = Tactics.passLaunch(v11.Magnitude, function(p2: number, p3: number)
				return (BallPath.roll(p2, p3, world.P))
			end, Config)

			local unit2 = v11.Unit
			solve.vel = unit2 * passLaunch + Vector3.new(0, math.clamp(solve.vel.Y, 0, 1), 0)
			solve.spin = (Vector3.new(0, 1, 0)):Cross(unit2 * passLaunch) / world.radius
		end

		return solve
	end

	carrier.kick = kick

	local poke = Poke.new(carrier, function()
		local dribble = Authority.dribble()

		if not dribble then
			return nil
		end

		if teamOf(dribble) == team then -- inferred equivalent call
			return nil
		end

		for _, v9 in v4 do
			if v9.model == dribble then
				return v9.carrier
			end
		end

		return {
			has = function(): boolean
				return Authority.dribble() == dribble
			end
		}
	end)

	local v9 = Config.Side[team] or Config.Side.Red
	local random = Random.new()
	local root = carrier.root
	return {
		model = model,
		team = team,
		other = team == "Blue" and "Red" or "Blue",
		index = k,
		lane = lane,
		S = v9,
		rng = random,
		carrier = carrier,
		kick = kick,
		poke = poke,
		root = root,
		cm = carrier.cm,
		ground = carrier.ground,
		air = carrier.cm:FindFirstChild("AirController"),
		sensor = root:FindFirstChild("GroundSensor"),
		late = v9.Reaction[1] + random:NextNumber() * (v9.Reaction[2] - v9.Reaction[1]),
		thinkAt = 0,
		act = { kind = "idle" },
		pokeAt = -1e999,
		slideAt = -1e999,
		callUntil = 0,
		takenAt = 1e999,
		settle = v[1],
		passedAt = -1e999,
		runTo = nil,
		triedAt = -1e999,
		freeRun = nil,
		freeRunAt = 0,
		possOf = nil,
		shortAngle = 1,
		shortDist = Config.Short[1],
		drift = Vector3.new(0, 0, 0),
		driftTo = Vector3.new(0, 0, 0),
		driftAt = 0,
		arcFor = nil,
		arc = 0,
		moodKey = nil,
		progressAt = now(), -- inferred equivalent call
		progressPos = flat(root.Position), -- inferred equivalent call
		sidestep = nil
	}
end

local function lanesFor(p: number, flag2: boolean)
	if flag2 then
		if p == 1 then
			return { -1 }
		end

		return { -1, 1, 0 }
	end

	if p == 1 then
		return { 0 }
	elseif p == 2 then
		return { -1, 1 }
	end

	return { -1, 0, 1 }
end

function Brains.start(p)
	Brains.stop()
	v5 = p
	v7 = nil
	BallLink.clear()
	local character = LocalPlayer.Character

	for _, v9 in { "Blue", "Red" } do
		local v10 = {}
		local v11 = false

		for _, v12 in p[v9] do
			if v12 == character then
				v11 = true
			else
				table.insert(v10, v12)
			end
		end

		local v12 = lanesFor(#v10, v11)

		for k, v13 in v10 do
			table.insert(v4, makeBrain(v13, v9, k, v12[(k - 1) % #v12 + 1]))
		end
	end

	local v9 = { kickedOff = Round.kickedOff, scored = Round.scored, mayTackle = Bodies.mayTackle }
	v8 = v9
	function Bodies.mayTackle(instance, instance2)
		if Round.getState() ~= "Playing" then
			return false
		end

		if teamOf(instance) ~= teamOf(instance2) then -- inferred equivalent call
			if instance2 == LocalPlayer.Character and teamOf(instance) == "Red" then -- inferred equivalent call
				return false
			end

			return v9.mayTackle == nil or v9.mayTackle(instance, instance2)
		end

		return false
	end

	function Round.kickedOff(p2: string)
		v3 = nil
		table.clear(v2)

		for _, v10 in v4 do
			v10.kick:cancel()
			v10.act = { kind = "idle" }
			v10.moodKey = nil
			v10.runTo = nil
			v10.possOf = nil
		end

		if p2 == "Blue" then
			v6 = math.max(now(), not Round.goAt and -1e999 or Round.goAt()) -- inferred equivalent call
		end

		if v9.kickedOff then
			v9.kickedOff(p2)
		end
	end

	function Round.scored(team: string)
		local scorer = nil
		local screens = script.Parent:FindFirstChild("Screens")

		if screens and screens:IsA("ModuleScript") then
			local success, result = pcall(function()
				local module2 = require(screens)

				if module2.goals then
					return (module2.goals())
				end

				return nil
			end)

			local v10 = success and result and result[#result]

			if v10 and v10.team == team then
				scorer = v10.scorer
			end
		end

		v7 = { team = team, scorer = scorer }

		if v9.scored then
			v9.scored(team)
		end
	end

	if Round.getState() == "Playing" then
		v6 = now() -- inferred equivalent call
	end

	table.insert(connections, RunService.Heartbeat:Connect(function()
		local success, result = pcall(function()
			record()
			updateForecast()
		end)

		if not success then
			warn("[BotMatch] bots seeing: " .. tostring(result))
		end
	end))

	RunService:BindToRenderStep("BotMatchMove", Enum.RenderPriority.Input.Value + 2, function(p2: number)
		local v10 = now() -- inferred equivalent call

		for _, v11 in v4 do
			local success, result = pcall(function()
				if v10 >= v11.thinkAt then
					v11.thinkAt = v10 + Config.ThinkEvery * (1 + (v11.rng:NextNumber() * 2 - 1) * Config.Jitter)
					think(v11, v10)
				end

				actuate(v11, v10, p2)
				v11.poke:step()
				v11.carrier:step(v10, p2)
			end)

			if not success then
				warn("[BotMatch] bot: " .. tostring(result))
			end
		end
	end)
	RunService:BindToRenderStep("BotMatchKick", Enum.RenderPriority.Input.Value + 3, function(p2: number)
		local v10 = now() -- inferred equivalent call

		for _, v11 in v4 do
			local success, result = pcall(function()
				v11.kick:step(v10, p2)
				v11.carrier:keepTurn()
			end)

			if not success then
				warn("[BotMatch] bot kick: " .. tostring(result))
			end
		end
	end)
	RunService:BindToRenderStep("BotMatchDraw", Enum.RenderPriority.Camera.Value - 2, function(p2: number)
		local v10 = now() -- inferred equivalent call

		for _, v11 in v4 do
			pcall(v11.carrier.feed, v11.carrier, v10, p2)
		end
	end)
	flag = true
end

function Brains.stop()
	if flag then
		flag = false

		for _, v9 in { "BotMatchMove", "BotMatchKick", "BotMatchDraw" } do
			RunService:UnbindFromRenderStep(v9)
		end
	end

	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)

	for _, v9 in v4 do
		pcall(function()
			v9.kick:cancel()
			v9.carrier:destroy()
			BallLink.remove(v9.carrier)

			if v9.model.Parent then
				v9.model:SetAttribute("Call", nil)
			end
		end)
	end

	table.clear(v4)
	table.clear(v2)
	v3 = nil
	v5 = nil
	v7 = nil
	v6 = -1e999
	Brains.calm = nil
	local v9 = v8

	if v9 then
		v8 = nil
		Bodies.mayTackle = v9.mayTackle
		Round.kickedOff = v9.kickedOff
		Round.scored = v9.scored
	end
end

return Brains