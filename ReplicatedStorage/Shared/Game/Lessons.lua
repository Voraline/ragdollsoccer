local Practice = require((script.Parent:WaitForChild("Practice")))

local Lessons = {}
Lessons.REMOTE = "PracticeLesson"
Lessons.ACTION = "Lesson"
Lessons.ATTR_DONE = "LessonsDone"
Lessons.ATTR_ON = "Lesson"
Lessons.AWAY = { x = 150, z = -95 }
Lessons.MAX_TIME = 3600
Lessons.GROUPS = {
	{ id = "Basics", label = "BASICS" },
	{ id = "Shooting", label = "SHOOTING" },
	{ id = "Passing", label = "PASSING" },
	{ id = "Skills", label = "SKILL MOVES" },
	{ id = "Special", label = "SPECIAL KICKS" },
	{ id = "Defending", label = "DEFENDING" },
	{ id = "Keeping", label = "GOALKEEPING" }
}

local families = { "Header", "JumpHeader", "RunningHeader" }

local function skillKeys(keyboard)
	return {
		Keyboard = keyboard,
		Gamepad = { "SkillHold", "+", "RStick" },
		Touch = { "SkillStick" }
	}
end

local function sprintSkillKeys(items)
	local keyboard = { "Sprint", "+" }

	for _, item in items do
		table.insert(keyboard, item)
	end

	return {
		Keyboard = keyboard,
		Gamepad = { "SkillHold", "+", "RStick" },
		Touch = { "SkillStick" }
	}
end

local keys = {
	Keyboard = { "Kick", "+", "CurveLeft", "OR", "CurveRight" },
	Gamepad = { "Kick", "+", "CurveStick", "+", "RStick" },
	Touch = { "Kick", "+", "Move" }
}

local keys2 = {
	Keyboard = { "Lob", "THEN", "Kick" },
	Gamepad = { "Lob" },
	Touch = { "Lob" }
}
local keys3 = {
	Keyboard = { "Sprint", "+", "Kick" },
	Gamepad = { "Move", "+", "Kick" },
	Touch = { "Move", "+", "Kick" }
}
local keys4 = {
	Keyboard = { "Sprint" },
	Gamepad = { "Move" },
	Touch = { "Move" }
}

local play = {
	kind = "bicycle",
	time = { 2.1, 2.4 },
	height = { 9, 10 },
	side = { 0, 0.8 },
	back = { 2, 6 },
	ahead = 0,
	right = 0
}

local play2 = {
	kind = "bounce",
	height = { 4.2, 5.4 },
	ahead = 8,
	right = 0
}

local function skillLesson(id: string, title: string, line: string, move: string, keyboard, data, options)
	local steps = {
		{
			short = "Do it twice",
			text = data.first,
			keys = skillKeys(keyboard),
			reps = 2,
			setup = {
				me = { x = 150, z = 0, face = "goal" },
				ball = { x = 146, z = 0 }
			},
			judge = {
				kind = "skill",
				moves = { move }
			}
		},
		{
			short = "At a sprint",
			text = data.sprint,
			keys = sprintSkillKeys(keyboard),
			devices = data.sprintDevices,
			setup = {
				me = { x = 150, z = 0, face = "goal" },
				ball = { x = 146, z = 0 }
			},
			judge = {
				kind = "skill",
				moves = { move },
				pace = "sprint"
			}
		}
	}

	for _, v in options or {} do
		table.insert(steps, v)
	end

	return {
		id = id,
		group = "Skills",
		title = title,
		line = line,
		keys = skillKeys(keyboard),
		move = move,
		steps = steps
	}
end

Lessons.LIST = {
	{
		id = "Move",
		group = "Basics",
		title = "MOVING AND SPRINTING",
		line = "Run, sprint, and move with shift lock.",
		keys = {
			Keyboard = { "Move", "Sprint", "ShiftLock" },
			Gamepad = { "Move", "ShiftLock" },
			Touch = { "Move", "ShiftLock" }
		},
		steps = {
			{
				short = "Run to the ring",
				text = "Run to the ring.",
				keys = { "Move" },
				setup = {
					me = { x = 125, z = 0, face = "goal" },
					ball = "away"
				},
				props = {
					rings = {
						{ x = 95, z = 0 }
					}
				},
				judge = { kind = "reach", ring = 1 }
			},
			{
				short = "Sprint to the next ring",
				text = {
					Keyboard = "Sprint to the next ring.",
					Gamepad = "Push the stick all the way to sprint to the next ring.",
					Touch = "Push the stick to the edge of its ring to sprint to the next ring."
				},
				keys = keys4,
				setup = {
					me = { x = 100, z = 0, face = "goal" },
					ball = "away"
				},
				props = {
					rings = {
						{ x = 35, z = 28 }
					}
				},
				judge = { kind = "reach", ring = 1, sprint = true }
			},
			{
				short = "Shift lock",
				text = "Turn on shift lock. You face where you look, so you can run backwards to the ring.",
				keys = { "ShiftLock" },
				setup = {
					me = { x = 60, z = 0, face = "goal" },
					ball = "away"
				},
				props = {
					rings = {
						{ x = 88, z = 0 }
					}
				},
				judge = { kind = "reach", ring = 1, lock = true }
			}
		}
	},
	{
		id = "Dribble",
		group = "Basics",
		title = "DRIBBLING",
		line = "Take the ball, weave through gates, sprint and stop.",
		keys = {
			Keyboard = { "Move", "Sprint" },
			Gamepad = { "Move" },
			Touch = { "Move" }
		},
		steps = {
			{
				short = "Take the ball",
				text = "Walk into the ball to take it.",
				keys = { "Move" },
				setup = {
					me = { x = 132, z = 0, face = "goal" },
					ball = { x = 124, z = 0 }
				},
				judge = { kind = "possess" }
			},
			{
				short = "Dribble through the gates",
				text = "Dribble through the three gates.",
				keys = { "Move" },
				setup = {
					me = { x = 136, z = 0, face = "goal" },
					ball = { x = 132, z = 0 }
				},
				props = {
					gates = {
						{ x = 114, z = -12, w = 9, axis = "z" },
						{ x = 94, z = 12, w = 9, axis = "z" },
						{ x = 74, z = -12, w = 9, axis = "z" }
					}
				},
				judge = { kind = "gates" }
			},
			{
				short = "Sprint with the ball",
				text = "Sprint with the ball to the ring.",
				keys = keys4,
				setup = {
					me = { x = 136, z = 0, face = "goal" },
					ball = { x = 132, z = 0 }
				},
				props = {
					rings = {
						{ x = 66, z = 0, r = 9 }
					}
				},
				judge = { kind = "reach", ring = 1, sprint = true, ball = true }
			},
			{
				short = "Stop on the ring",
				text = {
					Keyboard = "Dribble onto the ring and let go of the movement keys to stop the ball under your foot.",
					Gamepad = "Dribble onto the ring and let go of the stick to stop the ball under your foot.",
					Touch = "Dribble onto the ring and let go of the stick to stop the ball under your foot."
				},
				keys = { "Move" },
				setup = {
					me = { x = 136, z = 0, face = "goal" },
					ball = { x = 132, z = 0 }
				},
				props = {
					rings = {
						{ x = 105, z = 0, r = 6 }
					}
				},
				judge = { kind = "still", ring = 1 }
			}
		}
	},
	{
		id = "Receive",
		group = "Basics",
		title = "RECEIVING THE BALL",
		line = "Call for passes and control them along the grass, bouncing and in the air.",
		keys = { "Call" },
		steps = {
			{
				short = "Call for a pass",
				text = "Call for the ball, then take it as it comes.",
				keys = { "Call" },
				setup = {
					me = { x = 70, z = 0, face = "machine" },
					machine = { x = 112, z = 0, mode = "Ground" },
					ball = "away"
				},
				judge = { kind = "possess", call = true }
			},
			{
				short = "Control a bouncing ball",
				text = "Call again. Get in line with the bouncing ball and take it.",
				keys = { "Call" },
				setup = {
					me = { x = 70, z = 0, face = "machine" },
					machine = { x = 112, z = 0, mode = "Bounce" },
					ball = "away"
				},
				judge = { kind = "possess", call = true }
			},
			{
				short = "Bring down a high ball",
				text = "Call for a high ball. Stand under it to bring it down.",
				keys = { "Call" },
				setup = {
					me = { x = 70, z = 0, face = "machine" },
					machine = { x = 112, z = 0, mode = "High" },
					ball = "away"
				},
				judge = { kind = "possess", call = true }
			}
		}
	},
	{
		id = "Kicking",
		group = "Basics",
		title = "SHOOTING BASICS",
		line = "Charge a shot, keep it low or lift it, and cancel a kick.",
		keys = { "Kick", "Cancel" },
		steps = {
			{
				short = "Charge and score",
				text = "Hold to charge, let go to shoot. Score.",
				keys = { "Kick" },
				setup = {
					me = { x = 46, z = 0, face = "goal" },
					ball = { x = 42, z = 0 },
					aiKeeper = false
				},
				judge = { kind = "kick", out = "goal" }
			},
			{
				short = "Keep it low",
				text = "Shots go where you look. Look down to keep it low and score along the grass.",
				keys = { "Kick" },
				setup = {
					me = { x = 46, z = 0, face = "goal" },
					ball = { x = 42, z = 0 },
					aiKeeper = false
				},
				props = { target = "low" },
				judge = { kind = "kick", out = "goal", zone = "low" }
			},
			{
				short = "Lift it high",
				text = "Look up to lift it. Score in the top half of the goal.",
				keys = { "Kick" },
				setup = {
					me = { x = 46, z = 0, face = "goal" },
					ball = { x = 42, z = 0 },
					aiKeeper = false
				},
				props = { target = "high" },
				judge = { kind = "kick", out = "goal", zone = "high" }
			},
			{
				short = "Cancel a kick",
				text = "Start charging a kick, then cancel it.",
				keys = { "Kick", "THEN", "Cancel" },
				devices = { Touch = false },
				setup = {
					me = { x = 46, z = 0, face = "goal" },
					ball = { x = 42, z = 0 },
					aiKeeper = false
				},
				judge = { kind = "cancel" }
			}
		}
	},
	{
		id = "Power",
		group = "Shooting",
		title = "POWER SHOT",
		line = "Sprint onto the ball and hit it with a full charge.",
		keys = keys3,
		steps = {
			{
				short = "Score a power shot",
				text = "Sprint at the ball and shoot with a full charge, straight ahead.",
				keys = keys3,
				reps = 2,
				setup = {
					me = { x = 92, z = 0, face = "goal" },
					ball = { x = 74, z = 0 },
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "Power" },
					out = "goal",
					miss = "Keep sprinting and charge it all the way."
				}
			}
		}
	},
	{
		id = "Curve",
		group = "Shooting",
		title = "CURVE SHOT",
		line = "Bend the ball round into the corner, either way.",
		keys = keys,
		steps = {
			{
				short = "Curl one in",
				text = {
					Keyboard = "Hold a curve key while you charge to bend the ball into the far corner.",
					Gamepad = "Hold the curve button and push the right stick across while you charge.",
					Touch = "Hold the kick button and push the move stick to one side to curl it.",
					TouchFlick = "Swipe sideways as you let go of the kick button to curl it."
				},
				keys = keys,
				reps = 2,
				mirror = true,
				setup = {
					me = { x = 52, z = 32, face = "goal" },
					ball = { x = 48, z = 29 },
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "Finesse", "Trivela" },
					out = "goal",
					miss = "Hold a curve as you charge."
				}
			}
		}
	},
	{
		id = "Chip",
		group = "Shooting",
		title = "CHIP SHOT",
		line = "A soft lob floats the ball over the keeper.",
		keys = keys2,
		steps = {
			{
				short = "Chip it in",
				text = {
					Keyboard = "Pick the lob, then tap it softly to chip the ball into the goal.",
					Gamepad = "Tap the lob button softly to chip the ball into the goal.",
					Touch = "Tap the lob button softly to chip the ball into the goal."
				},
				keys = keys2,
				setup = {
					me = { x = 50, z = 0, face = "goal" },
					ball = { x = 46, z = 0 },
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "Chip" },
					out = "goal",
					miss = "A softer lob is a chip."
				}
			},
			{
				short = "Chip the keeper",
				text = "Dribble at the goal. When the keeper charges you, chip it over them.",
				keys = keys2,
				setup = {
					me = { x = 96, z = 0, face = "goal" },
					ball = { x = 92, z = 0 },
					aiKeeper = true,
					keeperRush = 68
				},
				judge = {
					kind = "kick",
					families = { "Chip" },
					out = "goal",
					miss = "A softer lob is a chip.",
					beaten = "The keeper got there first. Chip it as they come out."
				}
			}
		}
	},
	{
		id = "RunKicks",
		group = "Shooting",
		title = "BACKHEEL AND RUNNING KICKS",
		line = "Kick without turning: a backheel, or the side of the foot on the run.",
		keys = { "Kick" },
		steps = {
			{
				short = "Backheel",
				text = "Dribble away from the goal, toward the camera, and kick: a backheel.",
				keys = { "Kick" },
				setup = {
					me = { x = 20, z = 0, face = "out", view = "goal" },
					ball = { x = 24, z = 0 },
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "Backheel" },
					out = "goal",
					miss = "Keep running away from the goal and kick back behind you."
				}
			},
			{
				short = "Kick on the run",
				text = "Run across the box and shoot at the goal without turning to it.",
				keys = { "Kick" },
				reps = 1,
				mirror = true,
				setup = {
					me = { x = 34, z = -50, face = "right" },
					ball = { x = 34, z = -46 },
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "RunOutside", "RunInside" },
					out = "goal",
					miss = "Keep running across, and aim well off to the side."
				}
			}
		}
	},
	{
		id = "Passing",
		group = "Passing",
		title = "PASSING",
		line = "Soft kicks along the grass, to a gate, to a spot, and first time.",
		keys = { "Kick", "Call" },
		steps = {
			{
				short = "Pass through a gate",
				text = "A soft kick is a pass. Pass the ball through the gate.",
				keys = { "Kick" },
				reps = 2,
				mirror = true,
				setup = {
					me = {
						x = 112,
						z = -34,
						face = { x = 112, z = 10 }
					},
					ball = { x = 112, z = -30 }
				},
				props = {
					gates = {
						{ x = 112, z = 10, w = 8 }
					}
				},
				judge = { kind = "kick", out = "gate", gate = 1 }
			},
			{
				short = "Pass to the ring",
				text = "Weight your pass so it rolls into the ring.",
				keys = { "Kick" },
				setup = {
					me = {
						x = 106,
						z = -35,
						face = { x = 176, z = 59 }
					},
					ball = { x = 109, z = -31 }
				},
				props = {
					rings = {
						{ x = 176, z = 59, r = 12 }
					}
				},
				judge = { kind = "kick", out = "ring", ring = 1 }
			},
			{
				short = "First-time pass",
				text = "Call for a pass and kick it through the gate first time, without stopping it.",
				keys = { "Call", "THEN", "Kick" },
				setup = {
					me = { x = 100, z = 0, face = "machine" },
					machine = { x = 140, z = -30, mode = "Ground" },
					ball = "away"
				},
				props = {
					gates = {
						{ x = 72, z = 26, w = 9 }
					}
				},
				judge = {
					kind = "kick",
					out = "gate",
					gate = 1,
					free = true,
					call = true,
					miss = "Kick it while it's still rolling to you."
				}
			}
		}
	},
	{
		id = "LongBalls",
		group = "Passing",
		title = "LONG BALLS AND CROSSES",
		line = "Use the lob to switch play and to cross into the box.",
		keys = keys2,
		steps = {
			{
				short = "Long ball",
				text = "Pick the lob and charge it hard to land the ball in the ring.",
				keys = keys2,
				setup = {
					me = {
						x = 150,
						z = -60,
						face = { x = 70, z = 34 }
					},
					ball = { x = 147, z = -57 }
				},
				props = {
					rings = {
						{ x = 70, z = 34, r = 15 }
					}
				},
				judge = {
					kind = "kick",
					families = { "Lofted" },
					out = "land",
					ring = 1,
					miss = "Charge the lob more for a long ball."
				}
			},
			{
				short = "Cross it in",
				text = "Run down the wing and cross it with the lob into the ring in the box.",
				keys = keys2,
				mirror = true,
				setup = {
					me = { x = 104, z = 104, face = "line" },
					ball = { x = 99, z = 104 }
				},
				props = {
					rings = {
						{ x = 24, z = 0, r = 15 }
					}
				},
				judge = {
					kind = "kick",
					families = { "Lofted", "Chip" },
					out = "land",
					ring = 1
				}
			}
		}
	},
	skillLesson(
		"Chop",
		"RONALDO CHOP",
		"Chop the ball across you and cut away.",
		"Chop",
		{ "SkillLeft", "OR", "SkillRight" },
		{
			first = {
				Keyboard = "Dribble forward and press a side key to chop the ball across you.",
				Gamepad = "Dribble forward, hold the skill button and flick the right stick left or right.",
				Touch = "Dribble forward and flick the skills stick left or right."
			},
			sprint = "Now do it at a sprint."
		}
	),
	skillLesson(
		"StepOver",
		"STEP OVER",
		"Roll your foot over the ball to send the defender the wrong way.",
		"StepOver",
		{ "SkillMiddle", "THEN", "SkillRight" },
		{
			first = {
				Keyboard = "Dribble forward and roll over the ball: the middle key, then a side key.",
				Gamepad = "Dribble forward, hold the skill button and roll the right stick over the top.",
				Touch = "Dribble forward and roll the skills stick over the top."
			},
			sprint = "Now do it at a sprint."
		},
		{
			{
				short = "Fake step over",
				text = {
					Keyboard = "Stand still with the ball and press a side key: a fake step over.",
					Gamepad = "Stand still with the ball, hold the skill button and flick the right stick to a side.",
					Touch = "Stand still with the ball and flick the skills stick to a side."
				},
				keys = skillKeys({ "SkillLeft", "OR", "SkillRight" }),
				reps = 2,
				setup = {
					me = { x = 150, z = 0, face = "goal" },
					ball = { x = 146, z = 0 }
				},
				judge = {
					kind = "skill",
					moves = { "Fake" },
					pace = "stand"
				}
			}
		}
	),
	skillLesson(
		"Elastico",
		"ELASTICO",
		"Push the ball out one way and snap it back the other.",
		"Elastico",
		{ "SkillLeft", "THEN", "SkillMiddle" },
		{
			first = {
				Keyboard = "Dribble forward and press a side key, then the middle key: out one way, back the other.",
				Gamepad = "Dribble forward, hold the skill button and flick the right stick one way, then back the other.",
				Touch = "Dribble forward and flick the skills stick one way, then straight back the other."
			},
			sprint = "Now do it at a sprint."
		}
	),
	skillLesson(
		"Rainbow",
		"RAINBOW FLICK",
		"Flick the ball up over your head and run onto it.",
		"Rainbow",
		{ "SkillMiddle", "THEN", "SkillMiddle" },
		{
			first = {
				Keyboard = "Dribble forward and press the middle key twice to flick the ball over your head.",
				Gamepad = "Dribble forward, hold the skill button and flick the right stick down, down, then up.",
				Touch = "Dribble forward and flick the skills stick down, then up."
			},
			sprint = "Now flick it at a sprint, and run onto it."
		}
	),
	skillLesson(
		"Roulette",
		"ROULETTE",
		"Spin round the ball and away from the defender.",
		"Roulette",
		{ "SkillLeft", "THEN", "SkillMiddle", "THEN", "SkillRight" },
		{
			first = {
				Keyboard = "Dribble forward and press all three keys from one side to the other to spin round the ball.",
				Gamepad = "Dribble forward, hold the skill button and roll the right stick round the bottom.",
				Touch = "Dribble forward and roll the skills stick round the bottom."
			},
			sprint = "Now spin at a sprint."
		}
	),
	skillLesson(
		"Cruyff",
		"CRUYFF TURN",
		"Drag the ball behind your standing leg and turn away.",
		"Cruyff",
		{ "SkillMiddle" },
		{
			first = {
				Keyboard = "Jog with the ball, not sprinting, and press the middle key to turn back with it.",
				Gamepad = "Jog with the ball, hold the skill button and flick the right stick down.",
				Touch = "Jog with the ball and flick the skills stick down."
			},
			sprint = "Now do it at a sprint.",
			sprintDevices = { Keyboard = false }
		},
		{
			{
				short = "Drag back",
				text = {
					Keyboard = "Turn on shift lock, jog with the ball, not sprinting, and press the middle key: a drag back.",
					Gamepad = "Turn on shift lock, then do it again: in shift lock it's a drag back.",
					Touch = "Turn on shift lock, then do it again: in shift lock it's a drag back."
				},
				keys = {
					Keyboard = { "ShiftLock", "THEN", "SkillMiddle" },
					Gamepad = { "ShiftLock", "THEN", "SkillHold", "+", "RStick" },
					Touch = { "ShiftLock", "THEN", "SkillStick" }
				},
				setup = {
					me = { x = 150, z = 0, face = "goal" },
					ball = { x = 146, z = 0 }
				},
				judge = {
					kind = "skill",
					moves = { "Cruyff" },
					pace = "lock",
					said = { KnockOn = "That was a knock-on. Jog, don't sprint, then press it." }
				}
			}
		}
	),
	skillLesson(
		"KnockOn",
		"KNOCK-ON",
		"Knock the ball past a defender and race onto it.",
		"KnockOn",
		{ "SkillMiddle" },
		{
			first = {
				Keyboard = "Sprint with the ball and press the middle key to knock it on.",
				Gamepad = "Dribble forward, hold the skill button and flick the right stick up.",
				Touch = "Dribble forward and flick the skills stick up."
			},
			sprint = "Now knock it on at full sprint, and get to it first."
		}
	),
	skillLesson(
		"Croqueta",
		"LA CROQUETA",
		"Shift the ball from one foot to the other, past a lunge.",
		"Croqueta",
		{ "SkillRight", "THEN", "SkillRight" },
		{
			first = {
				Keyboard = "Dribble forward and press the same side key twice to shift the ball across.",
				Gamepad = "Dribble forward, hold the skill button and hold the right stick to one side.",
				Touch = "Dribble forward and hold the skills stick to one side."
			},
			sprint = "Now do it at a sprint."
		}
	),
	{
		id = "Chain",
		group = "Skills",
		title = "CHAINING MOVES",
		line = "Link skill moves together, then use them to beat a defender.",
		keys = skillKeys({ "SkillLeft", "SkillMiddle", "SkillRight" }),
		steps = {
			{
				short = "Two moves in a row",
				text = "Do one skill move straight after another.",
				keys = skillKeys({ "SkillLeft", "SkillMiddle", "SkillRight" }),
				reps = 2,
				setup = {
					me = { x = 150, z = 0, face = "goal" },
					ball = { x = 146, z = 0 }
				},
				judge = { kind = "chain", within = 1.8 }
			},
			{
				short = "Beat the defender",
				text = "Take on the defender with a skill move, then score.",
				keys = skillKeys({ "SkillLeft", "SkillMiddle", "SkillRight" }),
				setup = {
					me = { x = 120, z = 0, face = "goal" },
					ball = { x = 116, z = 0 },
					defender = true,
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					out = "goal",
					skill = true,
					miss = "Use a skill move on the way to goal."
				}
			}
		}
	},
	{
		id = "Headers",
		group = "Special",
		title = "HEADERS",
		line = "Attack a cross and head it in. The header picks itself.",
		keys = { "Call", "Kick" },
		steps = {
			{
				short = "Head a cross",
				text = "Call for a cross and press kick as the ball reaches your head.",
				keys = { "Call", "THEN", "Kick" },
				mirror = true,
				setup = {
					me = { x = 34, z = 0, face = "goal" },
					machine = { x = 16, z = 106, mode = "High" },
					ball = "away",
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = families,
					out = "any",
					call = true,
					miss = "Wait for the ball to reach your head, then press kick."
				}
			},
			{
				short = "Score a header",
				text = "Now head one into the goal.",
				keys = { "Call", "THEN", "Kick" },
				mirror = true,
				setup = {
					me = { x = 34, z = 0, face = "goal" },
					machine = { x = 16, z = 106, mode = "High" },
					ball = "away",
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = families,
					out = "goal",
					call = true,
					miss = "Wait for the ball to reach your head, then press kick."
				}
			}
		}
	},
	{
		id = "DivingHeader",
		group = "Special",
		title = "DIVING HEADER",
		line = "Throw yourself at a low cross and head it in.",
		keys = { "Call", "Kick" },
		steps = {
			{
				short = "Dive at a low cross",
				text = "Call for a low cross, run onto it and press kick to dive at it.",
				keys = { "Call", "THEN", "Kick" },
				setup = {
					me = { x = 32, z = -6, face = "goal" },
					machine = { x = 20, z = 104, mode = "Bounce", play = play2 },
					ball = "away",
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "DivingHeader" },
					out = "any",
					call = true,
					miss = "Run onto the ball and press kick while it's low in front of you."
				}
			},
			{
				short = "Score a diving header",
				text = "Now dive and head one into the goal.",
				keys = { "Call", "THEN", "Kick" },
				setup = {
					me = { x = 32, z = -6, face = "goal" },
					machine = { x = 20, z = 104, mode = "Bounce", play = play2 },
					ball = "away",
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "DivingHeader" },
					out = "goal",
					call = true,
					miss = "Run onto the ball and press kick while it's low in front of you."
				}
			}
		}
	},
	{
		id = "Volley",
		group = "Special",
		title = "VOLLEYS",
		line = "Hit a bouncing ball before it lands.",
		keys = { "Call", "Kick" },
		steps = {
			{
				short = "Score a volley",
				text = "Call for a bouncing ball and shoot before it lands again.",
				keys = { "Call", "THEN", "Kick" },
				reps = 2,
				mirror = true,
				setup = {
					me = { x = 60, z = 0, face = "goal" },
					machine = { x = 22, z = 60, mode = "Bounce" },
					ball = "away",
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "Volley", "SideVolley", "VolleyPass", "VolleyPush" },
					out = "goal",
					call = true,
					free = true,
					miss = "Kick it while it's in the air."
				}
			}
		}
	},
	{
		id = "Bicycle",
		group = "Special",
		title = "BICYCLE KICK",
		line = "Back to goal, high ball: kick it over your head.",
		keys = { "Call", "Kick" },
		steps = {
			{
				short = "Try a bicycle kick",
				text = "With your back to goal, call for a high ball and press kick as it drops over you.",
				keys = { "Call", "THEN", "Kick" },
				setup = {
					me = { x = 42, z = 0, face = "out" },
					machine = { x = 100, z = 0, mode = "High", play = play },
					ball = "away",
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "Bicycle" },
					out = "any",
					call = true,
					miss = "Keep your back to goal and kick as the ball drops over your head."
				}
			},
			{
				short = "Score a bicycle kick",
				text = "Now score one.",
				keys = { "Call", "THEN", "Kick" },
				setup = {
					me = { x = 42, z = 0, face = "out" },
					machine = { x = 100, z = 0, mode = "High", play = play },
					ball = "away",
					aiKeeper = false
				},
				judge = {
					kind = "kick",
					families = { "Bicycle" },
					out = "goal",
					call = true,
					miss = "Keep your back to goal and kick as the ball drops over your head."
				}
			}
		}
	},
	{
		id = "Poke",
		group = "Defending",
		title = "POKE TACKLE",
		line = "Get close and poke the ball off an attacker's feet.",
		keys = { "Poke" },
		steps = {
			{
				short = "Poke it away",
				text = "Get close to the attacker and poke the ball away.",
				keys = { "Poke" },
				reps = 2,
				setup = {
					defend = {
						kinds = { "OneVOne" },
						level = "Easy",
						keeper = true
					}
				},
				judge = {
					kind = "defend",
					used = "poke",
					miss = "Poke the ball as the attacker comes at you."
				}
			}
		}
	},
	{
		id = "Slide",
		group = "Defending",
		title = "SLIDE TACKLE",
		line = "Slide in and win the ball. Get the ball, not the legs.",
		keys = { "Slide" },
		steps = {
			{
				short = "Win it with a slide",
				text = "Slide in to take the ball. Get the ball, not the legs.",
				keys = { "Slide" },
				reps = 2,
				setup = {
					defend = {
						kinds = { "OneVOne" },
						level = "Easy",
						keeper = true
					}
				},
				judge = {
					kind = "defend",
					used = "slide",
					miss = "Slide in from the side or front, at the ball."
				}
			}
		}
	},
	{
		id = "OneVOne",
		group = "Defending",
		title = "DEFENDING ONE ON ONE",
		line = "Stay goal-side, block the shot or win the ball.",
		keys = { "Poke", "Slide" },
		steps = {
			{
				short = "Stop the attacker",
				text = "Stay between the attacker and your goal. Win the ball or block the shot.",
				keys = { "Poke", "OR", "Slide" },
				reps = 2,
				setup = {
					defend = {
						kinds = { "OneVOne" },
						level = "Medium",
						keeper = true
					}
				},
				judge = { kind = "defend" }
			}
		}
	},
	{
		id = "Through",
		group = "Defending",
		title = "THROUGH BALLS AND CROSSES",
		line = "Beat the runner to a ball in behind, and clear a cross.",
		keys = { "Poke", "Slide" },
		steps = {
			{
				short = "Stop a through ball",
				text = "A ball is played in behind you. Get there before the runner.",
				keys = keys4,
				setup = {
					defend = {
						kinds = { "Through" },
						level = "Medium",
						keeper = true
					}
				},
				judge = { kind = "defend" }
			},
			{
				short = "Clear a cross",
				text = "Mark the attacker at the back post and clear the cross.",
				keys = { "Kick" },
				setup = {
					defend = {
						kinds = { "Cross" },
						level = "Medium",
						keeper = true
					}
				},
				judge = { kind = "defend" }
			}
		}
	},
	{
		id = "Keeper",
		group = "Keeping",
		title = "GOALKEEPER BASICS",
		line = "Get in line, catch it, and jump for high balls.",
		keys = { "Move", "KeeperJump" },
		keeper = true,
		steps = {
			{
				short = "Catch a shot",
				text = "Stay in line with the shot and it goes into your hands.",
				keys = { "Move" },
				reps = 2,
				setup = {
					keeper = true,
					machine = { x = 52, z = 0 },
					shot = { z = 0, h = 0.3, speed = 62 }
				},
				judge = { kind = "save", catch = true }
			},
			{
				short = "Jump for a high ball",
				text = {
					Keyboard = "Jump to catch a ball over your head.",
					Gamepad = "Jump to catch a ball over your head.",
					Touch = "Flick the dive stick straight up to jump for it.",
					TouchButton = "Push the move stick straight up and press DIVE to jump for it."
				},
				keys = {
					Keyboard = { "KeeperJump" },
					Gamepad = { "KeeperJump" },
					Touch = { "DiveStick" }
				},
				setup = {
					keeper = true,
					machine = { x = 52, z = 0 },
					shot = { z = 0, h = 0.62, speed = 55 }
				},
				judge = { kind = "save", jump = true }
			},
			{
				short = "Move across",
				text = "Shuffle across your goal to get in line, then catch it.",
				keys = { "Move" },
				mirror = true,
				setup = {
					keeper = true,
					machine = { x = 46, z = 26 },
					shot = { z = 9, h = 0.3, speed = 58 }
				},
				judge = { kind = "save" }
			}
		}
	},
	{
		id = "Dives",
		group = "Keeping",
		title = "DIVING SAVES",
		line = "Low, medium and high dives to either side.",
		keys = { "@DiveLow", "@DiveMid", "@DiveHigh" },
		keeper = true,
		steps = {
			{
				short = "Low dive",
				text = {
					Keyboard = "A low shot to your side: dive low to save it.",
					Gamepad = "A low shot: hold the dive button and push the left stick down to the side.",
					Touch = "A low shot: flick the dive stick down to the side.",
					TouchButton = "A low shot: push the move stick down to the side and press DIVE."
				},
				keys = {
					Keyboard = { "@DiveLow" },
					Gamepad = { "PadDive", "+", "LStick" },
					Touch = { "DiveStick" }
				},
				mirror = true,
				setup = {
					keeper = true,
					machine = { x = 85, z = 0 },
					shot = { z = 13, h = 0.08, speed = 66 }
				},
				judge = { kind = "save", dive = "Low" }
			},
			{
				short = "Medium dive",
				text = {
					Keyboard = "Waist height: dive across to save it.",
					Gamepad = "Waist height: hold the dive button and push the left stick straight to the side.",
					Touch = "Waist height: flick the dive stick straight to the side.",
					TouchButton = "Waist height: push the move stick to the side and press DIVE."
				},
				keys = {
					Keyboard = { "@DiveMid" },
					Gamepad = { "PadDive", "+", "LStick" },
					Touch = { "DiveStick" }
				},
				mirror = true,
				setup = {
					keeper = true,
					machine = { x = 85, z = 0 },
					shot = { z = 13, h = 0.4, speed = 78, launch = 30 }
				},
				judge = { kind = "save", dive = "Mid" }
			},
			{
				short = "High dive",
				text = {
					Keyboard = "Top corner: jump and dive to tip it away.",
					Gamepad = "Top corner: hold the dive button and push the left stick up to the side.",
					Touch = "Top corner: flick the dive stick up to the side.",
					TouchButton = "Top corner: push the move stick up to the side and press DIVE."
				},
				keys = {
					Keyboard = { "@DiveHigh" },
					Gamepad = { "PadDive", "+", "LStick" },
					Touch = { "DiveStick" }
				},
				mirror = true,
				setup = {
					keeper = true,
					machine = { x = 85, z = 0 },
					shot = { z = 13, h = 0.78, speed = 74, launch = 32 }
				},
				judge = { kind = "save", dive = "High" }
			}
		}
	},
	{
		id = "Smother",
		group = "Keeping",
		title = "SMOTHER",
		line = "Rush out and smother a ball before it reaches the goal.",
		keys = { "Move", "Smother" },
		keeper = true,
		steps = {
			{
				short = "Smother it",
				text = {
					Keyboard = "Rush out at the ball and smother it while you move.",
					Gamepad = "Rush out at the ball and smother it while you move.",
					Touch = "Rush out at the ball and flick the dive stick straight down to smother it.",
					TouchButton = "Rush out at the ball and press SLIDE to smother it."
				},
				keys = {
					Keyboard = { "Move", "+", "Smother" },
					Gamepad = { "Move", "+", "Smother" },
					Touch = { "Move", "+", "DiveStick" },
					TouchButton = { "Move", "+", "Smother" }
				},
				reps = 2,
				setup = {
					keeper = true,
					machine = { x = 70, z = 0 },
					shot = { z = 0, h = 0, speed = 44, roll = true }
				},
				judge = { kind = "save", smother = true }
			}
		}
	},
	{
		id = "Hands",
		group = "Keeping",
		title = "THROWS, ROLLS AND PUNTS",
		line = "With the ball in your hands: roll it, throw it, punt it or drop it.",
		keys = { "Lob", "Kick", "Drop" },
		keeper = true,
		steps = {
			{
				short = "Roll it out",
				text = "Catch it, then look down at the grass and use the lob to roll it out.",
				keys = keys2,
				setup = {
					keeper = true,
					machine = { x = 52, z = 0 },
					shot = { z = 0, h = 0.3, speed = 50 },
					hold = true
				},
				judge = { kind = "hands", act = "roll" }
			},
			{
				short = "Throw it",
				text = "Catch it, then look up the pitch and use the lob to throw it.",
				keys = keys2,
				setup = {
					keeper = true,
					machine = { x = 52, z = 0 },
					shot = { z = 0, h = 0.3, speed = 50 },
					hold = true
				},
				judge = { kind = "hands", act = "throw" }
			},
			{
				short = "Punt it",
				text = "Catch it, then kick it to punt it up the pitch.",
				keys = { "Kick" },
				setup = {
					keeper = true,
					machine = { x = 52, z = 0 },
					shot = { z = 0, h = 0.3, speed = 50 },
					hold = true
				},
				judge = { kind = "hands", act = "punt" }
			},
			{
				short = "Drop it and dribble",
				text = "Catch it, then drop it at your feet to dribble out.",
				keys = { "Drop" },
				setup = {
					keeper = true,
					machine = { x = 52, z = 0 },
					shot = { z = 0, h = 0.3, speed = 50 },
					hold = true
				},
				judge = { kind = "hands", act = "drop" }
			}
		}
	},
	{
		id = "Shooters",
		group = "Keeping",
		title = "FACE THE SHOOTERS",
		line = "Long shots, crosses and passes from the keeper drill's shooters.",
		keys = { "@DiveMid", "KeeperJump" },
		keeper = true,
		steps = {
			{
				short = "Make three saves",
				text = "Shooters come at you one at a time. Make three saves.",
				keys = { "@DiveMid" },
				reps = 3,
				setup = {
					keeperDrill = {
						kinds = { "Long", "Cross", "Pass" }
					}
				},
				judge = { kind = "drill" }
			}
		}
	}
}

Lessons.BY_ID = {}

for k, v in Lessons.LIST do
	v.index = k
	Lessons.BY_ID[v.id] = v
	v.minutes = math.max(1, (math.round(#v.steps * 0.6)))
end

function Lessons.inGroup(p: string)
	local result = {}

	for _, v in Lessons.LIST do
		if v.group == p then
			table.insert(result, v)
		end
	end

	return result
end

function Lessons.groupLabel(value: string)
	for _, v in Lessons.GROUPS do
		if v.id == value then
			return v.label
		end
	end

	return string.upper(value)
end

function Lessons.mouth(p: number)
	local cframe, v = Practice.pitch()

	if not (cframe and v) then
		return nil
	end

	local pointToWorldSpace = cframe:PointToWorldSpace((Vector3.new(v.X / 2, 0, 0)))
	local pointToWorldSpace2 = cframe:PointToWorldSpace((Vector3.new(-v.X / 2, 0, 0)))

	if (pointToWorldSpace.X - cframe.Position.X) * p > 0 then
		return pointToWorldSpace
	end

	return pointToWorldSpace2
end

function Lessons.basis(p: number, vector3: Vector3)
	return vector3, Vector3.new(-p, 0, 0), (Vector3.new(0, 0, p))
end

function Lessons.world(p: number, vector3: Vector3, p2: number, p3: number)
	return vector3 + Vector3.new(-p, 0, 0) * p2 + Vector3.new(0, 0, p) * p3
end

function Lessons.point(p, flag: boolean)
	local x = p.x

	if flag then
		return x, -p.z
	end

	return x, p.z
end

function Lessons.decode(value)
	local result = {}

	if type(value) ~= "string" then
		return result
	end

	for k, v in string.gmatch(value, "([%w]+):(%d+)") do
		if Lessons.BY_ID[k] then
			result[k] = tonumber(v)
		end
	end

	return result
end

function Lessons.encode(p)
	local v = {}

	for _, v2 in Lessons.LIST do
		local v3 = p[v2.id]

		if v3 then
			table.insert(v, v2.id .. ":" .. tostring((math.clamp(math.floor(v3), 0, Lessons.MAX_TIME))))
		end
	end

	return table.concat(v, ",")
end

return Lessons