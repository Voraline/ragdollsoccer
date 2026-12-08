local Families = require(script.Parent:WaitForChild("Families"))

local v = {
	ATTR_FLIGHT = "KickFlight",
	REMOTE_PLAN = "KickPlan",
	REMOTE_PLAN_RELAY = "KickPlanRelay",
	REMOTE_CANCEL = "KickCancel",
	REMOTE_CANCEL_RELAY = "KickCancelRelay",
	Charge = { FullTime = 0.44, Curve = 1.35, MaxBand = 0.85, MinTap = 0.035 },
	Miss = { Scale = 0.7, WeakFoot = 1.3, Across = 0.4 },
	Curve = { FullTime = 0.35, Spin = 50, Pick = 0.05 },
	Kick = {
		MinLead = 0.1,
		MaxLead = 0.75,
		ArmedFor = 0.5,
		NoTouchAfter = 0.35,
		BallAhead = 1.5,
		BallSide = 0.95,
		MaxAssist = 9,
		PlantReach = 2.1,
		Brake = 0.3,
		Reach = 1.6,
		MaxBallSpeed = 45,
		Prompt = {
			Time = 12,
			Rhythm = 1.5,
			Off = 1.5,
			WeakFoot = 0.15,
			Clear = 1.45,
			Step = 0.15,
			StandPlant = 0.17,
			Keep = 0.8,
			Over = 4,
			Target = 0.33,
			PassTarget = 0.28,
			Steady = 60,
			Stretch = 0.15
		},
		Run = {
			MinSpeed = 7,
			Back = 2.007128639793479,
			Side = 0.9599310885968813,
			BackCross = 0.45,
			SideMin = 0.3
		}
	},
	Header = {
		ZoneRatio = 560 / 183,
		MinBallHeight = 6.9,
		HeadStand = 7.37,
		HeadStandDown = 7.32,
		HeadAhead = -0.13,
		HeadAheadPerSpeed = 0.016,
		Contact = 1.5,
		MaxTurn = 1.05,
		MaxTurnLocked = 1.65,
		FaceFrom = 0.5,
		FaceShare = 0.6,
		Gravity = 80,
		ApexOver = 0.2,
		BrakeMax = 40,
		Reach = 1.2,
		MoveCost = 0.4,
		SlowCost = 0.08,
		JumpMin = 0.45,
		JumpKeep = 0.05,
		JumpSooner = 0.08,
		JumpSpare = 0.12,
		JumpLiftCost = 0.02,
		AirFix = 8,
		AirShare = 0.9,
		MaxUp = 0.75,
		MaxDown = 0.55,
		LineArc = 1.8325957145940461,
		GoalArc = 2.181661564992912,
		GoalInset = 0.75,
		GoalHeight = 0.3,
		ClearLoft = 0.6
	},
	Bicycle = {
		Near = 0.9174311926605504,
		Far = 3.771661569826707,
		Across = 4100 / 981,
		BackArc = 1.8325957145940461,
		MinBallHeight = 8,
		MaxBallHeight = 11.5,
		BestHeight = 9.6,
		Reach = 4.35,
		Lean = 0.3141592653589793,
		HipSide = 0.45,
		PelvisStand = 4.68,
		MinApex = 1.2,
		Over = 0.3,
		FromBehind = 0.35,
		MaxTurnLocked = 0.6981317007977318,
		GoalInset = 0.8,
		Height = 0.4,
		FallAfter = 0.06,
		FallSpin = 2.5
	},
	DivingHeader = {
		Out = 1.27420998980632,
		Across = 1525 / 981,
		MinBallHeight = 1.8,
		MaxBallHeight = 6.9,
		BestHeight = 4,
		Trunk = {
			{ 1.8, 110, 22, 30 },
			{ 2.6, 100, 22, 30 },
			{ 3.5, 90, 20, 30 },
			{ 4.5, 72, 16, 26 },
			{ 6, 46, 10, 16 },
			{ 6.9, 30, 5, 10 }
		},
		Chain = { 0.347, 1.689, 0.686 },
		PelvisStand = 4.68,
		MinPelvis = 1.45,
		Rises = { 0.22, 0.26, 0.3, 0.34, 0.38, 0.42 },
		BestRise = 0.3,
		MinSpeed = 9,
		MaxSpeed = 36,
		AirFix = 6,
		StandPush = 14,
		StandFade = 18,
		CarryMin = 12,
		TakeoffFix = 8,
		NeckTurn = 1.05,
		Ahead = 1.2217304763960306,
		AheadLocked = 0.6981317007977318,
		Gravity = 46,
		Lunge = 0.45,
		LungeMax = 1.4,
		FallAfter = 0.05,
		FallPush = 4,
		FallSpin = 1.2,
		HeaderSooner = 0.15,
		VolleySooner = 0.15,
		Waist = 3.5,
		Keep = 0.05
	},
	Aim = {
		MaxGround = 160,
		GoalMargin = { 10, 7 },
		LoftRange = 0.3839724354387525,
		MaxUp = 0.20943951023931956,
		LoftReach = 230
	},
	KickButton = {
		MaxUp = 0.6108652381980153,
		LiftFrom = -0.10471975511965978,
		LiftRate = 2,
		MaxLaunch = 0.6981317007977318,
		BaseLift = 1000 / 71,
		FullPower = 1.05
	},
	Pace = { Scale = 0.96, MinSpeed = 5, MaxAngle = 0.5235987755982988 },
	Lob = {
		Launch = { 0.7417649320975901, 0.5977752688080579 },
		TopSpeed = 124.88262910798123
	},
	PassLaunch = { Max = 0.03490658503988659 },
	PassHelp = {
		Cone = 0.24434609527920614,
		CallBonus = 0.06981317007977318,
		PaceNudge = 0.4,
		ArriveSpeed = 34,
		LeadReach = 2.5,
		MaxRange = 260
	},
	Server = { SpeedSlack = 1.08, MaxSpin = 75, MaxPlanAhead = 1.2, MaxPlanLate = 0.4 },
	family = function(value)
		if type(value) == "string" then
			return Families[value]
		end

		return nil
	end
}

local function finite(vector3: Vector3): boolean -- 2 equivalent calls inferred from this helper
	local magnitude = vector3.Magnitude
	return magnitude == magnitude and magnitude < 1e999
end

function v.checkStrike(p, p2, p3)
	local family = v.family(p)

	if not family or typeof(p2) ~= "Vector3" then
		return nil, Vector3.new(0, 0, 0)
	end

	if not finite(p2) then -- inferred equivalent call
		return nil, Vector3.new(0, 0, 0)
	end

	local v2 = math.max(family.speed[2], not family.shotSpeed and 0 or family.shotSpeed[2]) * v.Server.SpeedSlack * (family.header and 1 or v.KickButton.FullPower)

	if v2 < p2.Magnitude then
		p2 = p2.Unit * v2
	end

	local v3

	if typeof(p3) == "Vector3" then
		v3 = not finite(p3) and Vector3.new(0, 0, 0) or p3 -- inferred equivalent call
	else
		v3 = Vector3.new(0, 0, 0)
	end

	if v3.Magnitude > v.Server.MaxSpin then
		v3 = v3.Unit * v.Server.MaxSpin
	end

	return p2, v3
end

function v.charge(p: number)
	local charge = v.Charge
	return math.clamp(math.max(p, 0) / charge.FullTime, 0, 1) ^ charge.Curve
end

return table.freeze(v)