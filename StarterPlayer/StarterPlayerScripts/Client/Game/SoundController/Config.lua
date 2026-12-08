return {
	MasterVolume = 1,
	Falloff = {
		Ball = {
			[0] = 1,
			[20] = 1,
			[50] = 0.45,
			[100] = 0.15,
			[160] = 0.05,
			[250] = 0.01,
			[320] = 0
		},
		Step = { [0] = 1, [25] = 1, [40] = 0.3, [60] = 0 }
	},
	Sounds = {
		Kick = {
			Id = 9119329104,
			Start = 0.1,
			Volume = 1,
			MinVolume = 0.15,
			Soft = 4,
			Hard = 140,
			Curve = 0.6,
			PitchJitter = 0.05
		},
		Touch = {
			Id = 9119329104,
			Start = 0.1,
			Volume = 0.35,
			MinVolume = 0.25,
			Soft = 3,
			Hard = 35,
			Curve = 1,
			PitchJitter = 0.08
		},
		Bounce = {
			Id = 9119319842,
			Start = 0.06,
			Volume = 3,
			MinVolume = 0.12,
			Soft = 3,
			Hard = 45,
			Curve = 0.8,
			PitchJitter = 0.08
		},
		Woodwork = {
			Id = 96423059742178,
			Start = 0.36,
			Volume = 6,
			MinVolume = 0.35,
			Soft = 15,
			Hard = 160,
			Curve = 0.6,
			PitchJitter = 0.03
		},
		Wall = {
			Id = 9119340059,
			Start = 0,
			Volume = 2,
			MinVolume = 0.15,
			Soft = 15,
			Hard = 190,
			Curve = 0.7,
			PitchJitter = 0.05
		},
		Save = {
			Id = 9119342064,
			Start = 0.18,
			Volume = 2.6,
			MinVolume = 0.5,
			Soft = 2,
			Hard = 90,
			Curve = 0.7,
			PitchJitter = 0.04,
			RepeatGap = 0.25
		},
		JumpHeader = {
			Id = 9119349934,
			Start = 0.27,
			Volume = 4,
			MinVolume = 0.45,
			Soft = 3,
			Hard = 90,
			Curve = 0.7,
			PitchJitter = 0.04,
			RepeatGap = 0.15
		},
		GroundHeader = {
			Id = 9119347527,
			Start = 0.025,
			Volume = 4,
			MinVolume = 0.45,
			Soft = 3,
			Hard = 90,
			Curve = 0.7,
			PitchJitter = 0.04,
			RepeatGap = 0.15
		},
		Net = {
			Id = 96487201162341,
			Start = 0,
			Volume = 2.5,
			MinVolume = 0.3,
			Soft = 8,
			Hard = 110,
			Curve = 0.7,
			PitchJitter = 0.04
		},
		Step = {
			Id = 6370685879,
			Start = 0.34,
			Volume = 0.45,
			MinVolume = 0.6,
			Soft = 6,
			Hard = 30,
			Curve = 1,
			PitchJitter = 0.1,
			RepeatGap = 0.08,
			Falloff = "Step"
		},
		LobbyStep = {
			Id = 91557584218550,
			Cuts = {
				{ 0.045, 0.26 },
				{ 2.02, 0.28 },
				{ 2.53, 0.24 },
				{ 3, 0.23 },
				{ 3.46, 0.23 }
			},
			Levels = { 1, 1.3, 0.85, 1.3, 0.8 },
			Volume = 0.05,
			MinVolume = 0.6,
			Soft = 6,
			Hard = 30,
			Curve = 1,
			PitchJitter = 0.08,
			RepeatGap = 0.08,
			Falloff = "Step"
		}
	},
	WoodworkMinSpeed = 40,
	WallMinSpeed = 20,
	NetMinHeight = 2,
	NetMinSpeed = 8,
	NetGap = 0.5,
	NetSideScale = 0.4,
	NetRoofScale = 0.5,
	DribbleTouches = false,
	TouchMinChange = 3,
	TouchGap = 0.08,
	Footsteps = true,
	StepLift = 0.5,
	StepPlant = 0.02,
	StepRange = 25,
	Lobby = "Lobby",
	HeadReach = 1.2,
	JumpHeadHeight = 8.6,
	BodyReach = 2.5,
	ControlGap = 0.5,
	ControlSpan = 1.5,
	ControlLouder = 1.5,
	RepeatGap = 0.1,
	RepeatDistance = 1.5,
	Debug = false
}