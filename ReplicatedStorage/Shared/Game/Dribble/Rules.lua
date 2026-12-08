local BallPath = require(script.Parent:WaitForChild("BallPath"))

local Rules = {}
Rules.BALL_RADIUS = 0.84
Rules.ATTR_CHARACTER_ID = "DribbleId"
Rules.ATTR_POSSESSOR = "Possessor"
Rules.ATTR_POSSESSION_ID = "PossessionId"
Rules.ATTR_PATH = "DribblePath"
Rules.ATTR_RELEASED_AT = "ReleasedAt"
Rules.ATTR_RELEASED_BY = "ReleasedBy"
Rules.Pickup = {
	FootReach = 0.8,
	BodyReach = 1.9,
	OutSlack = 0.6,
	OutFrom = 1.5,
	SettleAhead = 1.6,
	SettleTime = { 0.14, 0.3 },
	SprintLead = 0.7,
	SprintAhead = 2.5,
	MaxCarry = 5.5,
	CatchUp = 0.3,
	SettleMax = 3.2,
	KeepOut = 1.2,
	CloseIn = 3,
	MaxHeight = 2.4,
	MaxSweep = 10,
	MaxGlide = 3,
	TakeGlide = 1.2,
	MaxRelSpeed = 60,
	PassSpeed = 120,
	PassRelSpeed = 160,
	CushionReach = 3.6,
	CushionTime = 0.8,
	OpenSpace = 6,
	ClaimWindow = 0.06,
	LostLock = 0.4,
	KickLock = 0.25,
	RetryAfter = 0.3,
	HistoryAge = 0.6,
	Tolerance = 2.2
}

function Rules.takeable(vector3: Vector3, vector3_2: Vector3, p: number?, value: number?): boolean
	local pickup = Rules.Pickup
	local v = value or 0
	local magnitude = (vector3 - vector3_2).Magnitude

	if magnitude <= (p or pickup.MaxRelSpeed) + v then
		return true
	end

	return Vector3.new(vector3.X, 0, vector3.Z).Magnitude <= pickup.PassSpeed + v
		and magnitude <= pickup.PassRelSpeed + v
end

Rules.Block = {
	Time = 0.12,
	Range = 10,
	Air = 0.35,
	Rise = 0.06992681194351041,
	Lock = 0.4,
	Slack = 0.04,
	Kinds = { kick = true, pass = true }
}

function Rules.blocked(data, p: number?, p2: number, vector3: Vector3, p3: number, value: number?): boolean
	local block = Rules.Block

	if
		type(data) ~= "table"
		or not block.Kinds[data.kind] and data.kicked ~= true
		or type(data.t) ~= "number"
		or typeof(data.pos) ~= "Vector3"
	then
		return false
	end

	if p ~= nil and data.by == p then
		return false
	end

	local v = value or 0
	local v2 = p2 - data.t

	if v2 < -0.05 or block.Time - v < v2 then
		return false
	end

	if Vector3.new(vector3.X - data.pos.X, 0, vector3.Z - data.pos.Z).Magnitude > block.Range - v then
		return false
	end

	if vector3.Y - p3 >= block.Air + v then
		return true
	end

	local vel = data.vel
	return typeof(vel) == "Vector3" and vel.Y > block.Rise * (1 + v) * Vector3.new(vel.X, 0, vel.Z).Magnitude
end

Rules.ClosePass = {
	Range = 20,
	Time = 0.5,
	Fade = 5,
	FadeTime = 0.15,
	Far = 2.5,
	ChestReach = 2.4,
	BodyReach = 1.2,
	Arms = 0.6,
	Legs = 0.75,
	LagFair = 0.5,
	Thin = {
		LeftUpperArm = "Arms",
		RightUpperArm = "Arms",
		LeftForearm = "Arms",
		RightForearm = "Arms",
		LeftHand = "Arms",
		RightHand = "Arms",
		LeftThigh = "Legs",
		RightThigh = "Legs",
		LeftShin = "Legs",
		RightShin = "Legs",
		LeftFoot = "Legs",
		RightFoot = "Legs"
	}
}

function Rules.closeShare(data, p: number, vector3: Vector3)
	local closePass = Rules.ClosePass

	if
		type(data) ~= "table"
		or not Rules.Block.Kinds[data.kind] and data.kicked ~= true
		or type(data.t) ~= "number"
		or typeof(data.pos) ~= "Vector3"
	then
		return 0
	end

	local v = p - data.t

	if v < -0.05 then
		return 0
	end

	local magnitude = Vector3.new(vector3.X - data.pos.X, 0, vector3.Z - data.pos.Z).Magnitude
	return (math.min(
		math.clamp((closePass.Range + closePass.Fade - magnitude) / closePass.Fade, 0, 1),
		(math.clamp((closePass.Time + closePass.FadeTime - v) / closePass.FadeTime, 0, 1))
	))
end

Rules.Reach = {
	Look = 0.45,
	Lead = 0.28,
	MinMeet = 0.12,
	Near = 1.5,
	Far = 6.3,
	Side = 1,
	DropSpeed = 4,
	DropLow = 1.3,
	SoleHigh = 1.6,
	DropStart = 2.6,
	DropPass = 20,
	FootHigh = 3.2,
	ChestLow = 3.2,
	ChestHigh = 8,
	ChestReach = 4,
	ChestWide = 3.2,
	ChestMinSpeed = 3,
	ChestLead = 0.3,
	ChestTouch = 1.25,
	Gap = 0.25,
	Opponent = 0.95,
	OpponentSpeed = 20
}

Rules.Move = {
	SpeedFactor = 0.925,
	CloseAccelTime = 0.22,
	CatchUpSpeed = 26,
	TurnSprint = 31,
	BodyFirst = true,
	ViewTurn = 3.141592653589793,
	TurnSlow = 1.15,
	SideGrip = 0.5
}

Rules.Glue = {
	StopNear = 1.2,
	StopLook = 0.6,
	DragLead = 4,
	DragOn = 0.3,
	Reach = { Ahead = 2.2, Back = 2, Side = 2.5 },
	Clear = 0.9,
	ClearFor = 0.35,
	ReverseStop = 0.3,
	Overspeed = 1.35
}

Rules.Feet = {
	Lead = 0.5,
	Side = 2,
	SideShare = 0.5,
	MinSpeed = 5,
	FromShare = 0.3,
	ToShare = 0.95,
	ShareStep = 0.05,
	Soonest = 0.04,
	AfterTouch = 0.1,
	Look = 0.6,
	Out = { 0, 0.6, 1.2, 1.8, 2.4 },
	Others = 3,
	CatchWithin = 0.3,
	CatchAngle = 0.7853981633974483,
	CatchUp = 2,
	CatchMax = 31,
	CatchLetGo = 0.6,
	CatchNear = 1.5
}

Rules.SoleTurn = {
	Angle = 1.0471975511965976,
	Wait = 0.08,
	Time = 0.12,
	FromShare = 0.15,
	ShareStep = 0.05,
	Soonest = 0.04,
	AfterTouch = 0.03,
	Look = 0.45,
	Bend = 4,
	Speed = 60,
	Reach = 4,
	HipSide = 0.475,
	Across = 0.6,
	AcrossAhead = 1.4,
	Ahead = 1.6,
	Side = 0.5,
	Pull = 1.2,
	Again = 0.5235987755982988,
	AgainAfter = 0.05,
	AgainMax = 6,
	ChaseMax = 0.2,
	ChaseAfter = 0.6,
	ChaseSpeed = 8,
	ChaseErr = 3.9,
	ChaseGain = 4,
	RunOnMax = 0.5,
	ChaseAngle = 1.0471975511965976,
	ChaseSteer = 0.5235987755982988,
	TurnLead = 10,
	Rescue = {
		Max = 0.8,
		Steer = 2.0943951023931953,
		Range = 10,
		Lead = 0.1,
		Gain = 4,
		SideSteer = 3.141592653589793
	},
	SideSoon = 0.15,
	SideAway = 3.6,
	StopRoll = 1.5,
	StopCarry = 0.3,
	TurnBackRoll = 5.5,
	TurnBackCarry = 0.6,
	TurnBackSide = 1.5,
	OffWith = 3,
	OffAngle = 1.0471975511965976,
	StopCost = 0.5
}

Rules.Turn = {
	Grip = 120,
	MaxRate = 8,
	MinSpeed = 3,
	MaxAngle = 2.0943951023931953,
	Loss = 0.06,
	Turnaround = 1.4,
	SprintTurnaround = 2
}

Rules.BallTurn = table.clone(Rules.Turn)
Rules.BallTurn.Grip = Rules.Turn.Grip / Rules.Move.TurnSlow
Rules.BallTurn.MaxRate = Rules.Turn.MaxRate / Rules.Move.TurnSlow
Rules.BallTurn.Turnaround = Rules.Turn.Turnaround * Rules.Move.TurnSlow
Rules.BallTurn.SprintTurnaround = Rules.Turn.SprintTurnaround * Rules.Move.TurnSlow
Rules.BallTurn.Slow = Rules.Move.TurnSlow
Rules.BallTurn.SlowFrom = 0.5235987755982988

Rules.Touch = {
	SwingShare = 0.88,
	SoleShare = 1,
	PreferredLeg = 2,
	OtherFootEvery = 4,
	OtherFootDelay = 0.06,
	SideMaxGap = 0.75,
	MinGap = 0.18,
	SprintGap = 0.45,
	SprintGapPressed = 0.35,
	SprintOtherFoot = 0.3,
	SprintMinGap = 0.3,
	SprintMinSpeed = 22,
	PressedDistance = 16,
	Ahead = { Laces = 0.8, Inside = 0.45, Outside = 0.55, Sole = 0.35 },
	Inset = { Laces = 0, Inside = 0.85, Outside = -0.85, Sole = 0 },
	ReachAlong = 1.6,
	ReachSide = 1,
	CloseReach = { Ahead = 1, Back = 1.4, Side = 1.3 },
	CutReach = { Ahead = 2, Back = 1.8, Side = 1.8 },
	KeepReach = 1.25,
	CutAngle = 0.5235987755982988,
	CutHold = 0.35,
	CutSet = 0.08,
	SprintSet = 0.12,
	SprintSetEarly = 0.06,
	SprintSetLate = 0.04,
	SprintBurst = 38,
	SprintSetSide = { 0, 0.5, -0.5, 1, -1 },
	SprintSetMargin = 3,
	SprintSetLater = 0.08,
	CutShares = { 0.6, 0.7, 0.8 },
	CutSoonest = 0.05,
	LastReach = 1.9,
	SprintCutGap = 0.3,
	CutFollow = 0.6,
	MaxCut = 0.7853981633974483,
	DragAngle = 1.9198621771937625,
	MaxLaunch = 42,
	LeadMax = 8,
	LeadFloor = 18,
	ReachSoonest = 0.25,
	Spin = { Keep = 0.3, Jump = 0.20943951023931956, Smooth = 0.08, Min = 0.2617993877991494 },
	EarlyBy = 0.0085,
	FollowFor = 0.05,
	StartMaxLaunch = 26,
	CloseWait = 0.45,
	CloseClosing = 4,
	LevelAhead = 1,
	LevelBehind = 1.5,
	CrossTouch = 0.25,
	CrossWait = 0.12,
	CrossLate = 0.15
}

Rules.Stop = {
	Give = 0.35,
	MinCarry = 0.06,
	MaxCarry = 0.22,
	OnBallCarry = 0.9,
	StandAhead = 1,
	DragTime = 0.45,
	TurnBack = 0.6,
	SprintTurnBack = 0.75,
	DragMin = 0.15,
	DragMax = 0.45,
	TurnBackBurst = 8,
	DragGo = 0.5,
	DragClose = 4,
	DragPast = 1.4,
	DragSpeed = 9,
	DragMaxCarry = 5.5,
	ApproachMin = 0.12,
	SoleReach = 2.2,
	SoleMin = 1.2,
	SoleMax = 3,
	MaxGive = 0.6,
	HeldTurn = 3,
	HeldSoon = 0.15,
	LetGoLeft = 0.02,
	SoleSide = 0.7,
	SideClose = 10,
	DragSide = 1,
	CushionAhead = 1.6,
	Lookahead = 0.75,
	FarLookahead = 1.8
}

Rules.Side = { Front = 1.5, BackFront = 2.2, RollShare = 0.35 }

Rules.Server = {
	SeeLate = 0.45,
	MinSpeed = 17,
	ClaimWait = 1.5,
	LateMax = 2,
	MaxPace = 40
}

Rules.Walls = {
	Keep = 2,
	Ramp = 2.5,
	Look = 0.25,
	Along = 2,
	Stop = 0.4,
	Out = 0,
	CapRamp = 1,
	Across = { 1.2, 2.4 },
	Ahead = { -1, -0.2 },
	Push = { 0.5, 0.71 }
}

Rules.Release = { TestPassSpeed = 40, LostDistance = 14, LostTime = 1.2 }

Rules.Poke = {
	Limbs = { "LeftFoot", "RightFoot", "LeftShin", "RightShin" },
	DownLimbs = {
		"LeftFoot",
		"RightFoot",
		"LeftShin",
		"RightShin",
		"LeftThigh",
		"RightThigh",
		"Pelvis"
	},
	Restitution = 0.45,
	Transfer = 0.7,
	LimbShare = 0.4,
	LimbMaxSpeed = 45,
	MaxSpeed = 26,
	Scatter = 0.12,
	TackleBoost = { 1.32, 1.54 },
	TackleSpread = 0.17453292519943295,
	MinSpeed = 6,
	Rebound = 0.35,
	Range = 10
}

Rules.Body = {
	Parts = {
		"LeftThigh",
		"RightThigh",
		"Pelvis",
		"Chest",
		"Head",
		"Hair",
		"LeftUpperArm",
		"RightUpperArm",
		"LeftForearm",
		"RightForearm",
		"LeftHand",
		"RightHand"
	},
	DownParts = {
		"Chest",
		"Head",
		"Hair",
		"LeftUpperArm",
		"RightUpperArm",
		"LeftForearm",
		"RightForearm",
		"LeftHand",
		"RightHand"
	},
	Restitution = 0.35,
	Friction = 0.25,
	MinSpeed = 1,
	Control = {
		LeftFoot = 100,
		RightFoot = 100,
		LeftShin = 100,
		RightShin = 100,
		LeftThigh = 85,
		RightThigh = 85,
		Pelvis = 80,
		Chest = 80,
		Head = 70,
		Hair = 70
	},
	ControlAhead = 1.6,
	ControlAheadPerSpeed = 0.09,
	ControlAheadHigh = 0.25,
	ControlHighFrom = 1.6,
	ControlHighDrop = 6,
	ControlHighSpan = 1.5,
	ControlSoft = 0.6,
	ControlHeavy = 1.5,
	ControlKeep = 0.15,
	ControlRise = { -3, 2 },
	ControlDrop = { 4, 0.4 },
	ControlMinTime = 0.12,
	ControlMaxSlide = 8,
	ControlOut = 1.5,
	ControlRunFrom = 3,
	ControlRunSpan = 5,
	ControlRunAhead = 1.6,
	ControlRunSide = 0.8,
	ControlRunBehind = 0.6,
	MaxSpin = 80,
	Arms = {
		LeftUpperArm = true,
		RightUpperArm = true,
		LeftForearm = true,
		RightForearm = true,
		LeftHand = true,
		RightHand = true,
		Head = true,
		Hair = true
	},
	ArmsClear = 0.06,
	ArmsGive = {
		LeftUpperArm = true,
		RightUpperArm = true,
		LeftForearm = true,
		RightForearm = true,
		LeftHand = true,
		RightHand = true
	},
	Gap = 0.06,
	HitScale = 0.9
}

Rules.Report = {
	BallTolerance = 3,
	BallHistory = 0.7,
	Reach = 8,
	MaxSpeed = 90,
	KnockGap = 0.05,
	BodyEvery = 0.1
}

function Rules.checkTouch(data, data2, p: number, vector3: Vector3, p2: number, p3, value: number?, value2: number?)
	if data then
		if data2.pid ~= data.pid then
			return false, "possession"
		end

		if data2.seq <= data.seq then
			return false, "order"
		end

		if data2.t0 < data.t0 - 0.001 then
			return false, "time"
		end

		local sample = BallPath.sample(data, data2.t0, p3)

		if BallPath.flat(sample - data2.p0).Magnitude > 1 then
			return false, "continuity"
		end
	end

	local t0 = data2.t0

	if p + 0.25 < t0 or data2.t0 < p - Rules.Server.LateMax then
		return false, "clock"
	end

	if data2.t1 - data2.t0 > 1 then
		return false, "carry"
	end

	local v

	if data2.kind == "Glue" then
		v = Rules.Touch.MaxLaunch * Rules.Glue.Overspeed + 1
	else
		v = Rules.Touch.MaxLaunch + 1
	end

	if v < data2.v0.Magnitude or data2.v1.Magnitude > Rules.Touch.MaxLaunch + 1 then
		return false, "speed"
	end

	local magnitude = BallPath.flat(data2.p1 - data2.p0).Magnitude

	if
		magnitude > 6
		and (data2.kind ~= "Glue" or not (magnitude <= (Rules.Touch.MaxLaunch + 1) * (data2.t1 - data2.t0) + 1))
	then
		return false, "carry"
	end

	local server = Rules.Server
	local v2 = math.max(p - data2.t0, 0) + math.max(server.SeeLate, (math.min(value or 0, server.LateMax)))
	local v3 = math.max(p2, server.MinSpeed, (math.min(value2 or 0, server.MaxPace))) * v2 + 5
	local magnitude2 = BallPath.flat(data2.p0 - vector3).Magnitude

	if v3 < magnitude2 then
		return false, string.format("reach (%.1f away, reach %.1f, seen %.2f s late)", magnitude2, v3, v2)
	end

	return true, nil
end

Rules.CLASSIC_ATTR = "ClassicBall"
Rules.CLASSIC = {
	Pickup = { FootReach = 0.65, BodyReach = 1.7, OutSlack = 0.45 },
	Reach = { Far = 6 }
}

Rules.NEWER = {
	Pickup = {
		FootReach = Rules.Pickup.FootReach,
		BodyReach = Rules.Pickup.BodyReach,
		OutSlack = Rules.Pickup.OutSlack
	},
	Reach = { Far = Rules.Reach.Far }
}

local v = false
function Rules.classic()
	return v
end

local function applyClassic()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	v = ReplicatedStorage:GetAttribute(Rules.CLASSIC_ATTR) == true
	local v2 = if v then Rules.CLASSIC else Rules.NEWER

	for k, v3 in v2 do
		for k2, v4 in v3 do
			Rules[k][k2] = v4
		end
	end
end
applyClassic()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
ReplicatedStorage:GetAttributeChangedSignal(Rules.CLASSIC_ATTR):Connect(applyClassic)

return Rules