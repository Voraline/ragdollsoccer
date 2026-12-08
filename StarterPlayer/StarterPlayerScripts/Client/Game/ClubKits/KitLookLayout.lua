return {
	sheet = 256,
	scale = 0.159727010919,
	pale = Vector2.new(0.800715828684, 0.734685932915),
	paleRect = { 804, 736, 32 },
	centers = {
		Pelvis = Vector3.new(-0.00109, 4.554, 0.00687),
		Chest = Vector3.new(-0.00103, 5.70116, 0.00307),
		LeftUpperArm = Vector3.new(-0.72083, 6.05172, 0.00054),
		RightUpperArm = Vector3.new(0.72263, 6.05227, 0.00182),
		LeftThigh = Vector3.new(-0.47603, 3.91973, 0.00079),
		RightThigh = Vector3.new(0.48032, 3.92029, 0.00219),
		LeftShin = Vector3.new(-0.47482, 1.17691, 0.00721),
		RightShin = Vector3.new(0.47553, 1.17692, 0.00719)
	},
	islands = {
		{
			part = "Chest",
			label = "front",
			x0 = 0.30859375,
			y0 = 0.0234375,
			w = 1.575758901109,
			h = 2.234874704049
		},
		{
			part = "Chest",
			label = "back",
			x0 = 0.58203125,
			y0 = 0.0234375,
			w = 1.557093216225,
			h = 2.299672196036
		},
		{
			part = "Pelvis",
			label = "front",
			x0 = 0.52734375,
			y0 = 0.4140625,
			w = 1.173613291889,
			h = 1.241731691969
		},
		{
			part = "Pelvis",
			label = "back",
			x0 = 0.5703125,
			y0 = 0.71875,
			w = 1.196928930022,
			h = 1.25799996896
		},
		{
			part = "LeftUpperArm",
			label = "limb",
			x0 = 0.0234375,
			y0 = 0.6796875,
			w = 1.478170773709,
			h = 1.659641885229
		},
		{
			part = "LeftThigh",
			label = "limb",
			x0 = 0.0234375,
			y0 = 0.0234375,
			w = 1.648113358096,
			h = 1.827336344111
		},
		{
			part = "LeftShin",
			label = "limb",
			x0 = 0.73828125,
			y0 = 0.4140625,
			w = 1.411450553615,
			h = 1.761935350381
		},
		{
			part = "RightUpperArm",
			label = "limb",
			x0 = 0.2734375,
			y0 = 0.40234375,
			w = 1.451581953089,
			h = 1.580765741487
		},
		{
			part = "RightThigh",
			label = "limb",
			x0 = 0.28125,
			y0 = 0.6796875,
			w = 1.653165282303,
			h = 1.852428748119
		},
		{
			part = "RightShin",
			label = "limb",
			x0 = 0.0234375,
			y0 = 0.3359375,
			w = 1.419352905447,
			h = 1.722306080525
		}
	},
	shorts = { Pelvis = true },
	fullChest = true,
	sockBand = { 0.26, 0.34 },
	sockTop = 0.24,
	animY = {
		{ 4.79, 4.18 },
		{ 5.37, 4.8 },
		{ 6.55, 6.06 }
	},
	moving = {
		{ "Chest", "front" },
		{ "Chest", "back" }
	},
	meshes = {
		Pelvis = 91422258491089,
		Chest = 140401858320420,
		LeftUpperArm = 121351851717551,
		RightUpperArm = 137519121173994,
		LeftThigh = 92718595839169,
		RightThigh = 128913006588338,
		LeftShin = 78289979429691,
		RightShin = 100697698884621
	},
	sleeves = {
		sheet = 128,
		scale = 0.319454021838,
		pale = Vector2.new(-1, -1),
		paleRect = { 0, 0, 0 },
		centers = {},
		meshes = {},
		islands = {
			{
				part = "LeftForearm",
				label = "skin",
				x0 = 0.07421875,
				y0 = 0.03515625,
				w = 1.149971074,
				h = 1.580558503
			},
			{
				part = "RightForearm",
				label = "skin",
				x0 = 0.53515625,
				y0 = 0.03515625,
				w = 1.199407971,
				h = 1.567319683
			},
			{
				part = "LeftUpperArm",
				label = "skin",
				x0 = 0.07421875,
				y0 = 0.59765625,
				w = 1.164153498,
				h = 1.134270147
			},
			{
				part = "RightUpperArm",
				label = "skin",
				x0 = 0.54296875,
				y0 = 0.59765625,
				w = 1.17596546,
				h = 1.131795431
			}
		},
		skin = {
			LeftUpperArm = 109594174736754,
			RightUpperArm = 114202331698315,
			LeftForearm = 111793482386515,
			RightForearm = 82165764111364
		},
		skinCenters = {
			LeftUpperArm = Vector3.new(-0.82873, 5.23387, -0.00005),
			RightUpperArm = Vector3.new(0.8287, 5.23946, 0.00011),
			LeftForearm = Vector3.new(-0.97056, 4.16032, -0.00012),
			RightForearm = Vector3.new(0.97056, 4.16014, 0.00018)
		}
	},
	longShorts = {
		sheet = 128,
		scale = 0.3195,
		pale = Vector2.new(-1, -1),
		paleRect = { 0, 0, 0 },
		centers = {},
		meshes = {},
		islands = {
			{
				part = "LeftThigh",
				label = "skin",
				x0 = 0.03125,
				y0 = 0.03125,
				w = 1.620268064,
				h = 0.691708849
			},
			{
				part = "RightThigh",
				label = "skin",
				x0 = 0.03125,
				y0 = 0.3146875,
				w = 1.617528949,
				h = 0.691483543
			}
		},
		skin = { LeftThigh = 133045680971047, RightThigh = 113180930282078 },
		skinCenters = {
			LeftThigh = Vector3.new(-0.47517, 3.05181, 0),
			RightThigh = Vector3.new(0.47517, 3.05181, 0)
		}
	},
	hems = {
		LeftUpperArm = { 201, 184, 3, 0.72 },
		RightUpperArm = { 206, 184, 3, 0.72 }
	},
	oldMeshes = { LeftUpperArm = 85208960443769, RightUpperArm = 123814393988210 }
}