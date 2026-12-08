local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local PokeLegs = require(Game:WaitForChild("MannequinAnimation"):WaitForChild("PokeLegs"))
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local Net = require(Shared:WaitForChild("Net"))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local BallView = require((script.Parent:WaitForChild("BallView")))
local ClosePass = require((script.Parent:WaitForChild("ClosePass")))

local Motion = Dribble.Motion
local Rules = Dribble.Rules
local Contacts = Dribble.Contacts
local Reach = Rules.Reach
local BALL_RADIUS = Rules.BALL_RADIUS

local function flat(vector3: Vector3) -- 13 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function numberAttr(instance, attributeName: string) -- 13 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else 0
end

local function reachShare(model, p)
	local team = model:GetAttribute("Team")

	if team == nil then
		return 1
	end

	local v

	if p and type(p.by) == "number" then
		v = p.by
	else
		local ball = BallView.getBall()

		if ball then
			v = numberAttr(ball, Rules.ATTR_RELEASED_BY) -- inferred equivalent call
		else
			v = 0
		end
	end

	if v == 0 then
		return 1
	end

	if v == numberAttr(model, Rules.ATTR_CHARACTER_ID) then -- inferred equivalent call
		return 1
	end

	for _, model2 in CollectionService:GetTagged("MannequinCharacter") do
		if model2:IsA("Model") and numberAttr(model2, Rules.ATTR_CHARACTER_ID) == v then -- inferred equivalent call
			local team2 = model2:GetAttribute("Team")

			if team2 == nil or team2 == team then
				return 1
			end

			return Reach.Opponent or 1
		end
	end

	return 1
end

local id = 1000000
local function nextId() -- 2 equivalent calls inferred from this helper
	id += 1
	return id
end

local function probeFrom(p)
	local v = World.get()
	local frames = {}

	for _, frame in v.frames do
		if frame.touched == nil then
			table.insert(frames, frame)
		elseif frame.IS_GOAL_FRAME then
			table.insert(frames, (setmetatable({ touched = false }, { __index = frame })))
		end
	end

	local v2 = BallSim.new(World.FLIGHT, { groundY = v.groundY, frames = frames, bodies = {} }, World.params)
	v2:start(p, p.t)
	return v2
end

local function footable(p: number, vector3: Vector3, vector3_2: Vector3): boolean
	if vector3.Y < -Reach.DropSpeed and Reach.DropLow < p and flat(vector3_2).Magnitude < Reach.DropPass then -- inferred equivalent call
		return false
	end

	return p <= Reach.SoleHigh or flat(vector3_2).Magnitude >= PokeLegs.SLOW or math.abs(vector3_2.Y) > PokeLegs.DROP -- inferred equivalent call
end

local function scan(data, p: number, p2: number)
	local freeSim, v, v2, v3 = BallView.freeSim()

	if not (freeSim and v3) then
		return nil, nil, nil, nil
	end

	local root = data.root
	local cm = data.cm
	local v4 = p - v
	local v5 = flat(root.Position) -- inferred equivalent call
	local v6 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local magnitude = flat(freeSim.pos - v5).Magnitude -- inferred equivalent call

	if Reach.Far + 3 + (v6.Magnitude + flat(freeSim.vel).Magnitude) * Reach.Look < magnitude then -- inferred equivalent call
		return nil, nil, nil, nil
	end

	local v7 = reachShare(data.model, v2)
	local opponentSpeed = Reach.OpponentSpeed or 0
	local v8 = Reach.Far * v7
	local v9 = Reach.ChestReach * v7

	local closePass = Rules.ClosePass
	local v10 = Contacts.closeFoe(data.model, v2)
	local v11 = math.min(v, closePass.LagFair)
	local v12 = probeFrom(v3)
	v12:advance(v4 + Reach.Look)
	local v13 = flat(cm.MovingDirection) -- inferred equivalent call
	local baseMoveSpeed = cm.BaseMoveSpeed
	local v14

	if not GameCamera.isLocked() then
		v14 = Rules.Turn
	end

	local trajectory = Motion.trajectory(
		v5,
		v6,
		v13 * baseMoveSpeed,
		baseMoveSpeed,
		data.ground.AccelerationTime,
		data.ground.DecelerationTime,
		Reach.Look,
		v14
	)
	local v15 = nil
	local v16 = 1e999
	local v17 = nil
	local v18 = 1e999
	local v19 = nil
	local v20 = nil
	local v21 = 0
	local v22 = nil
	local v23 = 1e999
	local v24 = nil
	local v25 = nil
	local v26 = nil
	local v27 = 1e999
	local v28 = nil
	local v29 = nil
	local v30 = nil
	local v31 = nil
	local v32 = nil
	local v34 = nil

	for i = 0, math.ceil(Reach.Look / (1 / 60)) do
		local v35 = i * (1 / 60)
		local sample, v36 = v12:sample(v4 + v35)
		local v37, v38 = Motion.at(trajectory, v35)
		local v39 = sample.Y - (BallView.groundBallY(sample) - BALL_RADIUS)
		local v40 = flat(sample - v37) -- inferred equivalent call
		local magnitude2 = v40.Magnitude
		local v41 = v36 - v38

		local v42 = not v10 and 0 or Rules.closeShare(v2, v4 + v35, sample)
		local v43

		if v42 > 0 and v11 > 0 then
			local v44

			if v11 <= v35 then
				v44 = Motion.at(trajectory, v35 - v11)
			else
				v44 = ClosePass.bodyAt(p + v35 - v11)
			end

			if v44 then
				v43 = magnitude2 + (math.max(magnitude2, flat(sample - v44).Magnitude) - magnitude2) * v42 -- inferred equivalent call
			else
				v43 = magnitude2
			end
		else
			v43 = magnitude2
		end

		if
			not v15
			and v39 <= Reach.ChestHigh
			and magnitude2 <= Rules.Pickup.BodyReach + flat(v41).Magnitude * (1 / 60) / 2 -- inferred equivalent call
		then
			v24 = sample
			v15 = v35
		end

		if v39 <= Reach.FootHigh and p2 - 1e-6 <= v35 and magnitude2 < v16 and footable(v39, v36, v41) then
			v29 = v41
			v25 = sample
			v23 = v43
			v22 = v35
			v21 = v42
			v20 = v36
			v16 = magnitude2
		end

		local v44

		if opponentSpeed <= v36.Magnitude then
			v44 = v9
		else
			v44 = Reach.ChestReach
		end

		if v42 > 0 then
			v44 += (math.min(closePass.ChestReach, v44) - v44) * v42
		end

		if not (Reach.ChestLow <= v39 and v39 <= Reach.ChestHigh and v43 <= v44 and magnitude2 > 0.05) then
			continue
		end

		if not (-flat(v41):Dot(v40 / magnitude2) >= Reach.ChestMinSpeed) then -- inferred equivalent call
			continue
		end

		if not v17 and magnitude2 <= Reach.ChestTouch then
			v30 = v36
			v28 = v41
			v27 = magnitude2
			v26 = sample
			v17 = v35
		end

		if not (magnitude2 < v18) then
			continue
		end

		v34 = v36
		v32 = v41
		v31 = sample
		v19 = v35
		v18 = magnitude2
	end

	if not v17 and v19 then
		v30 = v34
		v28 = v32
		v27 = v18
		v26 = v31
		v17 = v19
	end

	if not (v20 and opponentSpeed <= v20.Magnitude) then
		v8 = Reach.Far
	end

	if v21 > 0 then
		v8 += (math.min(closePass.Far, v8) - v8) * v21
	end

	local v35

	if v22 == nil or not (Reach.Near < v16 and v23 <= v8) then
		v35 = false
	else
		v35 = Rules.takeable(v20, v20 - v29, Rules.Body.Control.LeftFoot)
	end

	local v36

	if v17 == nil then
		v36 = false
	else
		v36 = Rules.takeable(v30, v30 - v28, Rules.Body.Control.Chest)
	end

	local v37 = numberAttr(data.model, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call

	if v15 and Rules.blocked(v2, v37, v4 + v15, v24, BallView.groundBallY(v24)) then
		return nil, nil, nil, nil
	end

	if v35 and Rules.blocked(v2, v37, v4 + v22, v25, BallView.groundBallY(v25)) then
		v35 = false
	end

	if v36 and Rules.blocked(v2, v37, v4 + v17, v26, BallView.groundBallY(v26)) then
		v36 = false
	end

	if v36 and (not v35 or v17 <= v22 and v27 <= Reach.ChestWide) then
		return "chest", v26, v17, v28
	end

	if v35 then
		return "control", v25, v22, v29
	end

	return nil, nil, nil, nil
end

local v = -1e999
local FirstTouch = {}

function FirstTouch.update(data, p: number)
	local anim = data.anim

	if not PokeLegs.free(anim) then
		return
	end

	local kickS = anim.kickS

	if anim.kick or kickS and not kickS.done or p - v < Reach.Gap then
		return
	end

	local style, at, meetIn, dir = scan(data, p, Reach.MinMeet)

	if not (style and at and meetIn and dir) then
		return
	end

	if style == "control" and flat(dir).Magnitude < PokeLegs.SLOW then -- inferred equivalent call
		local freeState, v2 = BallView.freeState()

		if
			freeState
			and v2.Y < -Reach.DropSpeed
			and freeState.Y - (BallView.groundBallY(freeState) - BALL_RADIUS) > Reach.DropStart
		then
			return
		end
	end

	local v2 = if style == "chest" then Reach.ChestLead else Reach.Lead

	if v2 < meetIn then
		return
	end

	local ball = BallView.getBall()

	if not ball then
		return
	end

	local model = data.model
	local root = data.root
	local v3 = numberAttr(model, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
	local v4 = flat(root.CFrame.LookVector) -- inferred equivalent call
	local v5 = not (v4.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v4.Unit
	local visualOffset = anim.visualOffset
	local v6 = root.Position + (typeof(visualOffset) ~= "Vector3" and Vector3.new(0, 0, 0) or visualOffset)
	local cframe = CFrame.lookAt(v6, v6 + v5)
	local leg

	if style == "control" then
		local x = cframe:PointToObjectSpace(at).X
		leg = Reach.Side < x and 2 or x < -Reach.Side and 1 or PokeLegs.pickLeg(anim, at, cframe)
	else
		leg = 1
	end

	v = p

	local v7 = { at = at, meetIn = meetIn, dir = dir, t = p }

	local function track()
		local serverTimeNow = workspace:GetServerTimeNow()

		if serverTimeNow - v7.t < 0.001 then
			return v7.at, v7.meetIn - (serverTimeNow - v7.t), v7.dir
		end

		local v8, at2, meetIn2, dir2 = scan(data, serverTimeNow, 0)

		if v8 ~= style or not (at2 and meetIn2 and dir2 and meetIn2 > 0.03 and (at2 - v7.at).Magnitude < 3) then
			return nil, nil, nil
		end

		v7.at = at2
		v7.meetIn = meetIn2
		v7.dir = dir2
		v7.t = serverTimeNow
		return at2, meetIn2, dir2
	end

	local function status(): string
		local v8 = numberAttr(ball, Rules.ATTR_POSSESSOR) -- inferred equivalent call

		if BallView.getSource() == "local" then
			return "taken"
		end

		if v8 ~= 0 and v8 ~= v3 then
			return "gone"
		end

		local v9 = numberAttr(ball, Rules.ATTR_RELEASED_BY) -- inferred equivalent call

		if BallView.getSource() == "released" or v9 == v3 and p < numberAttr(ball, Rules.ATTR_RELEASED_AT) then -- inferred equivalent call
			return "taken"
		end

		local v10 = numberAttr(ball, Rules.ATTR_RELEASED_AT) -- inferred equivalent call
		return if p + 0.02 < v10 and v9 ~= v3 then "gone" else "wait"
	end

	local function ballNow()
		return BallView.getPosition()
	end

	anim.poke = {
		id = nextId(), -- inferred equivalent call
		leg = leg,
		own = true,
		style = style,
		at = at,
		meetIn = meetIn,
		dir = dir,
		track = track,
		status = status,
		ball = ballNow
	}

	local pointToObjectSpace = cframe:PointToObjectSpace(at)
	Net:RemoteEvent("MannequinPoke"):FireServer(
		leg,
		Vector3.new(pointToObjectSpace.X, at.Y - (BallView.groundBallY(at) - BALL_RADIUS), pointToObjectSpace.Z),
		at,
		style,
		dir,
		meetIn
	)

	if RunService:IsStudio() then
		model:SetAttribute(
			"FirstTouchDebug",
			string.format(
				"%.2f %s leg%d in %.3f at(%.1f,%.1f,%.1f) way(%.1f,%.1f,%.1f)",
				p,
				style,
				leg,
				meetIn,
				at.X,
				at.Y,
				at.Z,
				dir.X,
				dir.Y,
				dir.Z
			)
		)
	end
end

function FirstTouch.remote(instance, leg: number, at: Vector3, style: string, dir: Vector3, value: number)
	local v2 = numberAttr(instance, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
	local ball = BallView.getBall()
	local serverTimeNow = workspace:GetServerTimeNow()
	local function status(): string
		if not ball then
			return "wait"
		end

		local v3 = numberAttr(ball, Rules.ATTR_POSSESSOR) -- inferred equivalent call

		if v3 == v2 then
			if BallView.getSource() == "remote" then
				return "taken"
			end

			return "wait"
		else
			if v3 ~= 0 then
				return "gone"
			end

			local _, _, v4 = BallView.freeSim()

			if v4 and type(v4.t) == "number" then
				local t = v4.t

				if serverTimeNow - 0.5 < t and v4.by == v2 then
					return "taken"
				end
			end

			local v5 = numberAttr(ball, Rules.ATTR_RELEASED_AT) -- inferred equivalent call

			if serverTimeNow + 0.02 < v5 and numberAttr(ball, Rules.ATTR_RELEASED_BY) ~= v2 then -- inferred equivalent call
				return "gone"
			end

			return "wait"
		end
	end

	local function ballNow()
		return BallView.getPosition()
	end

	return {
		id = nextId(), -- inferred equivalent call
		leg = leg,
		style = style,
		at = at,
		dir = dir,
		meetIn = math.clamp(value, 0, 0.6),
		holdMax = 0.3,
		status = status,
		ball = ballNow
	}
end

return FirstTouch