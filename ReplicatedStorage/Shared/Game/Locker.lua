local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MannequinRig = require((script.Parent:WaitForChild("MannequinRig")))
local BodyLook = require((script.Parent:WaitForChild("BodyLook")))

local Locker = {}
Locker.LOAD = "LockerLoad"
Locker.SAVE = "LockerSave"
Locker.SLOTS = { "Hair", "Hat", "Face" }
Locker.WORN = "LockerWorn"
Locker.DEFAULT_FACE = "EyeBlack"
Locker.FACE_WORN = "LockerExpression"
Locker.TEAM = "Team"
Locker.TEAM_COLOR = "LockerTeamColor"
local color = Color3.fromRGB(242, 242, 242)

Locker.HAIR_COLORS = {
	"1A1A1E",
	"3B2A20",
	"5C3D2A",
	"8A5A3B",
	"8E3B26",
	"C46A2E",
	"A8875A",
	"D9B76E",
	"E8DFC8",
	"9A9A9E",
	"F2F2F2",
	"C8202E",
	"E86AA6",
	"7044B8",
	"2C62D6",
	"2BC28A"
}

Locker.COLORS = {
	"1C1C20",
	"F2F2F2",
	"7A7C80",
	"1F2E5A",
	"2C5BD6",
	"6FB7F0",
	"D12F3A",
	"7A1F2B",
	"F07A24",
	"F2D23C",
	"2E9E57",
	"2BFFAC",
	"7044B8",
	"E86AA6",
	"6B4630"
}

Locker.RETIRED_COLORS = { E8B04A = "F2D23C" }

Locker.BOOT_COLORS = {
	"1C1C20",
	"F2F2F2",
	"7A7C80",
	"1F2E5A",
	"2C5BD6",
	"6FB7F0",
	"D12F3A",
	"7A1F2B",
	"F07A24",
	"E8B04A",
	"F2D23C",
	"CCF23A",
	"2E9E57",
	"2BFFAC",
	"7044B8",
	"E86AA6",
	"6B4630"
}

Locker.SKIN_TONES = {
	"FAECE2",
	"F3D4BA",
	"E8BE9B",
	"D6A47C",
	"BE865F",
	"A06A48",
	"7A4E34",
	"563828"
}
Locker.DEFAULT_SKIN = Locker.SKIN_TONES[1]

Locker.NEW_PLAYER_SKIN = Locker.SKIN_TONES[5]

Locker.HAT_FIT = {
	Bandana = {
		Afro = { 1.5, 0.36 },
		Bob = { 1.12, 0.1 },
		BuzzCut = { 1.04, 0.04 },
		CombOver = { 1.3, 0.24 },
		CurlyTop = { 1.08, 0.26 },
		Dreadlocks = { 1.16, 0.08 },
		Edgar = { 1.18, 0.18 },
		FrenchCrop = { 1.1, 0.1 },
		HighPonytail = { 1.04, 0.06 },
		LongBangs = { 1.16, 0.16 },
		LongWaves = { 1.14, 0.1 },
		ManBun = { 1.06, 0.08 },
		MiddlePart = { 1.16, 0.18 },
		Ponytail = { 1.18, 0.1 },
		Quiff = { 1.24, 0.26 },
		SlickBack = { 1.18, 0.12 },
		Spiky = { 1.14, 0.24 },
		Wonderkid = { 1.22, 0.14 }
	},
	BaseballCap = {
		Afro = { 1.5, 0.36 },
		Bob = { 1.1, 0.08 },
		BuzzCut = { 1.02, 0.02 },
		CombOver = { 1.3, 0.24 },
		CurlyTop = { 1.1, 0.24 },
		Dreadlocks = { 1.16, 0.06 },
		Edgar = { 1.18, 0.16 },
		FrenchCrop = { 1.08, 0.08 },
		HighPonytail = { 1.02, 0.06 },
		LongBangs = { 1.16, 0.14 },
		LongWaves = { 1.12, 0.08 },
		ManBun = { 1.02, 0.06 },
		MiddlePart = { 1.14, 0.18 },
		Ponytail = { 1.22, 0.08 },
		Quiff = { 1.28, 0.24 },
		SlickBack = { 1.14, 0.14 },
		Spiky = { 1.1, 0.24 },
		Wonderkid = { 1.18, 0.12 }
	},
	Beanie = {
		Afro = { 1.44, 0.34 },
		Bob = { 1.1, 0.08 },
		BuzzCut = { 1, 0.02 },
		CombOver = { 1.2, 0.28 },
		CurlyTop = { 1.02, 0.28 },
		Dreadlocks = { 1.14, 0.06 },
		Edgar = { 1.16, 0.16 },
		FrenchCrop = { 1.06, 0.08 },
		HighPonytail = { 1.02, 0.04 },
		LongBangs = { 1.14, 0.14 },
		LongWaves = { 1.1, 0.08 },
		ManBun = { 1.02, 0.04 },
		MiddlePart = { 1.14, 0.16 },
		Ponytail = { 1.18, 0.08 },
		Quiff = { 1.18, 0.28 },
		SlickBack = { 1.08, 0.16 },
		Spiky = { 1.08, 0.24 },
		Wonderkid = { 1.22, 0.12 }
	},
	BucketHat = {
		Afro = { 1.46, 0.48 },
		Bob = { 1.14, 0.1 },
		BuzzCut = { 1.06, 0.04 },
		CombOver = { 1.32, 0.16 },
		CurlyTop = { 1.04, 0.24 },
		Dreadlocks = { 1.16, 0.06 },
		Edgar = { 1.2, 0.16 },
		FrenchCrop = { 1.1, 0.1 },
		HighPonytail = { 1.06, 0.04 },
		LongBangs = { 1.16, 0.14 },
		LongWaves = { 1.14, 0.1 },
		ManBun = { 1.06, 0.06 },
		MiddlePart = { 1.16, 0.16 },
		Ponytail = { 1.14, 0.08 },
		Quiff = { 1.22, 0.2 },
		SlickBack = { 1.12, 0.08 },
		Spiky = { 1.12, 0.2 },
		Wonderkid = { 1.2, 0.14 }
	},
	CowboyHat = {
		Afro = { 1, 0.54 },
		Bob = { 1.14, 0.06 },
		BuzzCut = { 1.02, 0.02 },
		CombOver = { 1.32, 0.06 },
		CurlyTop = { 1.1, 0.18 },
		Dreadlocks = { 1.12, 0.04 },
		Edgar = { 1.14, 0.16 },
		FrenchCrop = { 1.08, 0.06 },
		HighPonytail = { 1, 0.04 },
		LongBangs = { 1.14, 0.12 },
		LongWaves = { 1.14, 0.06 },
		ManBun = { 1.04, 0.04 },
		MiddlePart = { 1.18, 0.1 },
		Ponytail = { 1.18, 0.04 },
		Quiff = { 1.3, 0.1 },
		SlickBack = { 1.22, 0.04 },
		Spiky = { 1.2, 0.12 },
		Wonderkid = { 1.18, 0.1 }
	},
	Crown = {
		Afro = { 1.12, 0.4 },
		Bob = { 1.14, 0.04 },
		BuzzCut = { 1.06, 0 },
		CombOver = { 1.18, 0.18 },
		CurlyTop = { 1.06, 0.22 },
		Dreadlocks = { 1.22, 0.02 },
		Edgar = { 1.26, 0.12 },
		FrenchCrop = { 1.08, 0.06 },
		HighPonytail = { 1, 0.04 },
		LongBangs = { 1.2, 0.1 },
		LongWaves = { 1.16, 0.04 },
		ManBun = { 1.1, 0.02 },
		MiddlePart = { 1.22, 0.14 },
		Ponytail = { 1.28, 0.04 },
		Quiff = { 1.4, 0.18 },
		SlickBack = { 1.3, 0.06 },
		Spiky = { 1.04, 0.18 },
		Wonderkid = { 1.24, 0.08 }
	},
	Halo = {
		Afro = { 1.06, 0.06 }
	},
	ObsidianCrown = {
		Bob = { 1.12, 0.08 },
		HighPonytail = { 1.02, 0.06 },
		ManBun = { 1.02, 0.08 }
	},
	NightfallHorns = {
		Afro = { 1, 0.3 },
		CombOver = { 1.02, 0 },
		Edgar = { 1, 0.08 },
		LongBangs = { 1.04, 0 },
		MiddlePart = { 1.04, 0.02 },
		Quiff = { 1.04, 0 },
		SlickBack = { 1, 0.02 },
		Wonderkid = { 1, 0.04 }
	},
	AmethystHorns = {
		Afro = { 1, 0.3 },
		CombOver = { 1.02, 0 },
		Edgar = { 1, 0.08 },
		LongBangs = { 1.04, 0 },
		MiddlePart = { 1.04, 0.02 },
		Quiff = { 1.04, 0 },
		SlickBack = { 1, 0.02 },
		Wonderkid = { 1, 0.04 }
	},
	FrostHorns = {
		Afro = { 1, 0.3 },
		CombOver = { 1.02, 0 },
		Edgar = { 1, 0.08 },
		LongBangs = { 1.04, 0 },
		MiddlePart = { 1.04, 0.02 },
		Quiff = { 1.04, 0 },
		SlickBack = { 1, 0.02 },
		Wonderkid = { 1, 0.04 }
	},
	Headband = {
		Afro = { 1, 0.6 },
		Bob = { 1.12, 0.1 },
		BuzzCut = { 1.02, 0.08 },
		CombOver = { 1.02, 0.1 },
		CurlyTop = { 1.08, 0 },
		Dreadlocks = { 1.12, 0.06 },
		Edgar = { 1.16, 0.18 },
		FrenchCrop = { 1.06, 0.18 },
		HighPonytail = { 1, 0.1 },
		LongBangs = { 1.12, 0.22 },
		LongWaves = { 1.16, 0 },
		ManBun = { 1.02, 0.12 },
		MiddlePart = { 1.14, 0.08 },
		Ponytail = { 1.1, 0.02 },
		Quiff = { 1.02, 0.04 },
		SlickBack = { 1.04, 0 },
		Spiky = { 1.06, 0 },
		Wonderkid = { 1.2, 0 }
	},
	Headphones = {
		Afro = { 1.26, 0.4 },
		Bob = { 1, 0.02 },
		CombOver = { 1, 0.02 },
		CurlyTop = { 1, 0.14 },
		Dreadlocks = { 1.04, 0 },
		Edgar = { 1, 0.08 },
		FrenchCrop = { 1, 0.02 },
		LongBangs = { 1, 0.08 },
		MiddlePart = { 1, 0.04 },
		Quiff = { 1, 0.04 },
		SlickBack = { 1, 0.02 },
		Spiky = { 1, 0.1 },
		Wonderkid = { 1.2, 0 }
	},
	TopHat = {
		Afro = { 1, 0.54 },
		Bob = { 1.22, 0 },
		BuzzCut = { 1.1, 0 },
		CombOver = { 1.22, 0 },
		CurlyTop = { 1.1, 0 },
		Dreadlocks = { 1.2, 0 },
		Edgar = { 1.28, 0 },
		FrenchCrop = { 1.18, 0 },
		HighPonytail = { 1.1, 0 },
		LongBangs = { 1.26, 0 },
		LongWaves = { 1.22, 0 },
		ManBun = { 1.12, 0 },
		MiddlePart = { 1.24, 0 },
		Ponytail = { 1.2, 0 },
		Quiff = { 1.22, 0 },
		SlickBack = { 1.16, 0 },
		Spiky = { 1.18, 0 },
		Wonderkid = { 1.32, 0 }
	},
	VikingHelmet = {
		Afro = { 1.42, 0.32 },
		Bob = { 1.08, 0.06 },
		CombOver = { 1.22, 0.24 },
		CurlyTop = { 1.04, 0.24 },
		Dreadlocks = { 1.12, 0.04 },
		Edgar = { 1.14, 0.14 },
		FrenchCrop = { 1.06, 0.06 },
		HighPonytail = { 1, 0.02 },
		LongBangs = { 1.12, 0.12 },
		LongWaves = { 1.1, 0.06 },
		ManBun = { 1, 0.04 },
		MiddlePart = { 1.1, 0.16 },
		Ponytail = { 1.14, 0.08 },
		Quiff = { 1.16, 0.26 },
		SlickBack = { 1.1, 0.12 },
		Spiky = { 1.08, 0.22 },
		Wonderkid = { 1.14, 0.1 }
	}
}

Locker.UNDER_HAT_FIT = {
	Bandana = {
		Afro = { 1.1, 0.1, "Deep" },
		Bob = { 1.06, 0.04 },
		CombOver = { 1.04, 0.04 },
		CurlyTop = { 1.04, 0.06 },
		Dreadlocks = { 1.06, 0.04 },
		Edgar = { 1.06, 0.06 },
		FrenchCrop = { 1.04, 0.04 },
		LongBangs = { 1.06, 0.06 },
		LongWaves = { 1.06, 0.04 },
		ManBun = { 1.04, 0.06 },
		MiddlePart = { 1.04, 0.06 },
		Ponytail = { 1.04, 0.06 },
		Quiff = { 1.04, 0.04 },
		SlickBack = { 1.04, 0.04 },
		Spiky = { 1.04, 0.06 },
		Wonderkid = { 1.06, 0.04, "Deep" }
	},
	BaseballCap = {
		Afro = { 1.08, 0.08 },
		Bob = { 1.04, 0.04 },
		CombOver = { 1.02, 0.04 },
		CurlyTop = { 1, 0.04 },
		Dreadlocks = { 1.04, 0.02 },
		Edgar = { 1.04, 0.04 },
		FrenchCrop = { 1.02, 0.04 },
		LongBangs = { 1.04, 0.04 },
		LongWaves = { 1.04, 0.02 },
		MiddlePart = { 1.04, 0.04 },
		Ponytail = { 1.06, 0.04 },
		Quiff = { 1.02, 0.04 },
		SlickBack = { 1.02, 0.04 },
		Spiky = { 1.02, 0.04 },
		Wonderkid = { 1.04, 0.04 }
	},
	Beanie = {
		Afro = { 1.08, 0.08, "Deep" },
		Bob = { 1.04, 0.02 },
		CombOver = { 1.02, 0.02 },
		CurlyTop = { 1, 0.04 },
		Dreadlocks = { 1.04, 0.02 },
		Edgar = { 1.02, 0.04 },
		FrenchCrop = { 1.02, 0.02 },
		LongBangs = { 1.04, 0.02 },
		LongWaves = { 1.04, 0.02 },
		MiddlePart = { 1.04, 0.02 },
		Ponytail = { 1.04, 0.04 },
		Quiff = { 1.02, 0.02 },
		SlickBack = { 1.02, 0.02 },
		Spiky = { 1, 0.04 },
		Wonderkid = { 1.04, 0.02, "Deep" }
	},
	BucketHat = {
		Afro = { 1.12, 0.08 },
		Bob = { 1.08, 0.04 },
		CombOver = { 1.04, 0.04 },
		CurlyTop = { 1.04, 0.06 },
		Dreadlocks = { 1.08, 0.04 },
		Edgar = { 1.08, 0.06 },
		FrenchCrop = { 1.08, 0.04 },
		LongBangs = { 1.08, 0.06 },
		LongWaves = { 1.08, 0.04 },
		MiddlePart = { 1.06, 0.06 },
		Ponytail = { 1.08, 0.04 },
		Quiff = { 1.04, 0.04 },
		SlickBack = { 1.06, 0.04 },
		Spiky = { 1.04, 0.06 },
		Wonderkid = { 1.08, 0.04 }
	},
	CowboyHat = {
		Afro = { 1.08, 0.06, "CowboyHat" },
		Bob = { 1.08, 0.02, "CowboyHat" },
		CombOver = { 1.08, 0.02, "CowboyHat" },
		CurlyTop = { 1, 0.04, "CowboyHat" },
		Dreadlocks = { 1.04, 0.02, "CowboyHat" },
		Edgar = { 1.08, 0.02, "CowboyHat" },
		FrenchCrop = { 1.04, 0.02, "CowboyHat" },
		LongBangs = { 1.08, 0.02, "CowboyHat" },
		LongWaves = { 1.08, 0.02, "CowboyHat" },
		MiddlePart = { 1.04, 0.02, "CowboyHat" },
		Ponytail = { 1.08, 0, "CowboyHat" },
		Quiff = { 1.08, 0.02, "CowboyHat" },
		SlickBack = { 1.08, 0.02, "CowboyHat" },
		Spiky = { 1.02, 0.02, "CowboyHat" },
		Wonderkid = { 1.08, 0.02, "CowboyHat" }
	},
	Crown = {
		Afro = { 1, 0.06, "Crown" },
		Bob = { 1.02, 0, "Crown" },
		CombOver = { 1.06, 0, "Crown" },
		CurlyTop = { 1.08, 0, "Crown" },
		Dreadlocks = { 1.02, 0, "Crown" },
		Edgar = { 1, 0.02, "Crown" },
		FrenchCrop = { 1.02, 0, "Crown" },
		LongBangs = { 1.12, 0, "Crown" },
		LongWaves = { 1.02, 0, "Crown" },
		ManBun = { 1.02, 0.02, "Crown" },
		MiddlePart = { 1.12, 0, "Crown" },
		Ponytail = { 1.12, 0, "Crown" },
		Quiff = { 1.12, 0, "Crown" },
		SlickBack = { 1.04, 0, "Crown" },
		Spiky = { 1.06, 0, "Crown" },
		Wonderkid = { 1.12, 0, "Crown" }
	},
	ObsidianCrown = {
		Afro = { 1, 0.18, "Crown" },
		CombOver = { 1.08, 0.04, "Crown" },
		CurlyTop = { 1.02, 0.06, "Crown" },
		Dreadlocks = { 1, 0.1, "Crown" },
		Edgar = { 1, 0.14, "Crown" },
		FrenchCrop = { 1, 0.1, "Crown" },
		LongBangs = { 1.18, 0.04, "Crown" },
		LongWaves = { 1.02, 0.1, "Crown" },
		MiddlePart = { 1, 0.14, "Crown" },
		NumberTen = { 1.04, 0.1, "Crown" },
		Ponytail = { 1, 0.12, "Crown" },
		Quiff = { 1.12, 0.06, "Crown" },
		SlickBack = { 1.02, 0.1, "Crown" },
		Spiky = { 1, 0.12, "Crown" },
		Wonderkid = { 1, 0.14, "Crown" }
	},
	Headband = {
		Bob = { 1.06, 0.04, "Headband" },
		CombOver = { 1.02, 0.06, "Headband" },
		Dreadlocks = { 1.04, 0.08, "Headband" },
		Edgar = { 1.06, 0.04, "Headband" },
		FrenchCrop = { 1.06, 0.02, "Headband" },
		LongBangs = { 1.06, 0.08, "Headband" },
		LongWaves = { 1.06, 0.02, "Headband" },
		MiddlePart = { 1.06, 0.06, "Headband" },
		Ponytail = { 1.06, 0.02, "Headband" },
		Wonderkid = { 1.06, 0.04, "Headband" }
	},
	Headphones = {
		Afro = { 1, 0.04, "Headphones" },
		CurlyTop = { 1, 0, "Headphones" },
		Dreadlocks = { 1, 0, "Headphones" },
		Edgar = { 1, 0, "Headphones" },
		LongBangs = { 1, 0, "Headphones" },
		MiddlePart = { 1, 0, "Headphones" },
		Quiff = { 1, 0, "Headphones" },
		Spiky = { 1, 0, "Headphones" },
		Wonderkid = { 1, 0, "Headphones" }
	},
	TopHat = {
		Afro = { 1.04, 0.1, "TopHat" },
		Bob = { 1.12, 0, "TopHat" },
		CombOver = { 1.1, 0, "TopHat" },
		Dreadlocks = { 1.1, 0, "TopHat" },
		Edgar = { 1.14, 0, "TopHat" },
		FrenchCrop = { 1.1, 0, "TopHat" },
		LongBangs = { 1.12, 0, "TopHat" },
		LongWaves = { 1.1, 0, "TopHat" },
		MiddlePart = { 1.12, 0, "TopHat" },
		Ponytail = { 1.1, 0, "TopHat" },
		Quiff = { 1.1, 0, "TopHat" },
		SlickBack = { 1.1, 0, "TopHat" },
		Spiky = { 1.1, 0, "TopHat" },
		Wonderkid = { 1.12, 0, "TopHat" }
	},
	VikingHelmet = {
		Afro = { 1.06, 0.06 },
		Bob = { 1.02, 0 },
		CombOver = { 1.02, 0 },
		CurlyTop = { 1, 0.02 },
		Dreadlocks = { 1.02, 0 },
		Edgar = { 1.02, 0.02 },
		FrenchCrop = { 1.02, 0 },
		LongBangs = { 1.02, 0.02 },
		LongWaves = { 1.02, 0 },
		MiddlePart = { 1.02, 0.02 },
		Ponytail = { 1.02, 0.02 },
		Quiff = { 1, 0.02 },
		SlickBack = { 1, 0 },
		Spiky = { 1, 0.02 },
		Wonderkid = { 1.02, 0 }
	}
}

function Locker.assets()
	return ReplicatedStorage:FindFirstChild("LockerAssets")
end

local function inList(list, value): boolean -- 5 equivalent calls inferred from this helper
	return type(value) == "string" and table.find(list, value) ~= nil
end

local function toColor(value: string?) -- 1 equivalent call inferred from this helper
	if type(value) ~= "string" then
		return nil
	end

	local success, result = pcall(Color3.fromHex, value)
	return if success then result else nil
end

Locker.toColor = toColor

function Locker.teamColor(instance)
	local attribute = instance:GetAttribute(Locker.TEAM_COLOR)

	if typeof(attribute) == "Color3" then
		return attribute
	end

	local team = instance:GetAttribute("Team")
	local v

	if type(team) == "string" then
		v = MannequinRig.PRESETS[team]
	end

	return if v and typeof(v.Kit) == "Color3" then v.Kit else nil
end

function Locker.items(p: string)
	local result = {}
	local assets = Locker.assets()
	local cosmetics = assets and assets:FindFirstChild("Cosmetics")

	if not cosmetics then
		return result
	end

	for _, part in cosmetics:GetDescendants() do
		if not (part:IsA("BasePart") and part.Parent and part.Parent:IsA("Folder") and part:GetAttribute("Slot") == p) then
			continue
		end

		table.insert(result, { name = part.Name, part = part, group = part.Parent.Name })
	end

	table.sort(result, function(a, b): boolean
		if a.group == b.group then
			return a.name < b.name
		end

		return a.group < b.group
	end)

	return result
end

function Locker.item(p: string, value: string?)
	if type(value) ~= "string" then
		return nil
	end

	for _, v in Locker.items(p) do
		if v.name == value then
			return v.part
		end
	end

	return nil
end

function Locker.patterns()
	local assets = Locker.assets()
	local bootPatterns = assets and assets:FindFirstChild("BootPatterns")
	local result = {}

	for _, surfaceAppearance in not bootPatterns and {} or bootPatterns:GetChildren() do
		if surfaceAppearance:IsA("SurfaceAppearance") then
			table.insert(result, { name = surfaceAppearance.Name, look = surfaceAppearance })
		end
	end

	table.sort(result, function(a, b): boolean
		return (a.look:GetAttribute("Order") or 0) < (b.look:GetAttribute("Order") or 0)
	end)

	return result
end

local function pattern(pattern2: string?) -- 2 equivalent calls inferred from this helper
	for _, v in Locker.patterns() do
		if v.name == pattern2 then
			return v.look
		end
	end

	return nil
end

function Locker.faces()
	local assets = Locker.assets()
	local faces = assets and assets:FindFirstChild("Faces")
	local result = {}

	for _, surfaceAppearance in not faces and {} or faces:GetChildren() do
		if surfaceAppearance:IsA("SurfaceAppearance") then
			table.insert(result, { name = surfaceAppearance.Name, look = surfaceAppearance })
		end
	end

	table.sort(result, function(a, b): boolean
		return (a.look:GetAttribute("Order") or 0) < (b.look:GetAttribute("Order") or 0)
	end)

	return result
end

function Locker.face(childName: string?)
	local assets = Locker.assets()
	local faces = assets and assets:FindFirstChild("Faces")
	local surfaceAppearance

	if faces and type(childName) == "string" then
		surfaceAppearance = faces:FindFirstChild(childName)
	end

	if surfaceAppearance and surfaceAppearance:IsA("SurfaceAppearance") then
		return surfaceAppearance
	end

	return nil
end

function Locker.clean(data)
	local result = {}

	if type(data) ~= "table" then
		return result
	end

	for _, v in Locker.SLOTS do
		if Locker.item(v, data[v]) then
			result[v] = data[v]
		end

		local v2 = v .. "Color"

		if v == "Hair" then
			if inList(Locker.HAIR_COLORS, data[v2]) then -- inferred equivalent call
				result[v2] = data[v2]
			end
		else
			local v3

			if type(data[v2]) == "string" then
				v3 = Locker.RETIRED_COLORS[data[v2]] or data[v2]
			end

			if v3 ~= Locker.TEAM and not inList(Locker.COLORS, v3) then -- inferred equivalent call
				continue
			end

			result[v2] = v3
		end
	end

	if
		type(data.Expression) == "string"
		and data.Expression ~= Locker.DEFAULT_FACE
		and Locker.face(data.Expression)
	then
		result.Expression = data.Expression
	end

	if data.BootColor == Locker.TEAM then
		result.BootColor = data.BootColor
	elseif inList(Locker.BOOT_COLORS, data.BootColor) then -- inferred equivalent call
		result.BootColor = data.BootColor
	end

	if type(data.Pattern) == "string" and pattern(data.Pattern) then -- inferred equivalent call
		result.Pattern = data.Pattern
	end

	if data.PatternColor == Locker.TEAM then
		result.PatternColor = data.PatternColor
	elseif inList(Locker.BOOT_COLORS, data.PatternColor) then -- inferred equivalent call
		result.PatternColor = data.PatternColor
	end

	if inList(Locker.SKIN_TONES, data.Skin) then -- inferred equivalent call
		result.Skin = data.Skin
	end

	local number = data.Number

	if
		type(number) == "string"
		and (number == "00" or string.match(number, "^%d$") or string.match(number, "^[1-9]%d$"))
	then
		result.Number = number
	end

	return result
end

function Locker.skin(p)
	local skin = p.Skin
	local result

	if type(skin) == "string" then
		local success
		success, result = pcall(Color3.fromHex, skin)

		if not success then
			result = nil
		end
	end

	return result or Color3.fromHex(Locker.DEFAULT_SKIN)
end

local function underHat(childName: string)
	local assets = Locker.assets()
	local cosmetics = assets and assets:FindFirstChild("Cosmetics")
	local underHat2 = cosmetics and cosmetics:FindFirstChild("UnderHat")
	local part = underHat2 and underHat2:FindFirstChild(childName)
	return if part and part:IsA("BasePart") then part else nil
end

local function slotColor(p, p2, p3: string)
	local v = p2[p3 .. "Color"]

	if v == Locker.TEAM then
		return Locker.teamColor(p)
	end

	return toColor(v) -- inferred equivalent call
end

local function visual(p) -- 2 equivalent calls inferred from this helper
	p.Anchored = false
	p.Massless = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
end

local function wear(parent, head, instance, p: string, result: Color3?, list)
	local clone = instance:Clone()
	clone.Name = "Locker" .. p
	clone:SetAttribute(Locker.WORN, p)

	for _, part in { clone, unpack(clone:GetDescendants()) } do
		if not part:IsA("BasePart") then
			continue
		end

		visual(part) -- inferred equivalent call
		local v = nil

		for _, attachment in part:GetChildren() do
			if attachment:IsA("Attachment") and head:FindFirstChild(attachment.Name) then
				v = attachment
				break
			end
		end

		local child = v and head:FindFirstChild(v.Name)

		if v and child then
			if list then
				for _, attachment in part:GetChildren() do
					if attachment:IsA("Attachment") then
						attachment.CFrame = CFrame.new(attachment.CFrame.Position * list[1]) * attachment.CFrame.Rotation
					end
				end

				part.Size *= list[1]
				part.CFrame = child.WorldCFrame * v.CFrame:Inverse() + head.CFrame.UpVector * list[2]
			else
				part.CFrame = child.WorldCFrame * v.CFrame:Inverse()
			end
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = head
		weldConstraint.Part1 = part
		weldConstraint.Parent = part
	end

	local surfaceAppearance = clone:FindFirstChildOfClass("SurfaceAppearance")

	if surfaceAppearance and clone:GetAttribute("SkinFade") == true then
		surfaceAppearance.Color = head.Color
	end

	if result then
		clone.Color = result
	else
		local defaultColor = clone:GetAttribute("DefaultColor")

		if type(defaultColor) == "string" then
			clone.BrickColor = BrickColor.new(defaultColor)
		end
	end

	clone.Parent = parent
end

local function faceOnLook(parent) -- 2 equivalent calls inferred from this helper
	if not RunService:IsClient() then
		return
	end

	local v = BodyLook.of(parent)

	if v then
		BodyLook.syncFace(v, parent)
	end
end

local function dressFace(head, expression: string?)
	local v = Locker.face(expression) or Locker.face(Locker.DEFAULT_FACE)

	if not v then
		return
	end

	local surfaceAppearance = head:FindFirstChildOfClass("SurfaceAppearance")
	local attribute = head:GetAttribute(Locker.FACE_WORN)

	if surfaceAppearance and (attribute == v.Name or attribute == nil and v.Name == Locker.DEFAULT_FACE) then
		faceOnLook(head) -- inferred equivalent call
	else
		local clone = v:Clone()

		for k in clone:GetAttributes() do
			clone:SetAttribute(k, nil)
		end

		clone.Name = not surfaceAppearance and "SurfaceAppearance" or surfaceAppearance.Name

		for _, surfaceAppearance2 in head:GetChildren() do
			if surfaceAppearance2:IsA("SurfaceAppearance") then
				surfaceAppearance2:Destroy()
			end
		end

		clone.Parent = head
		head:SetAttribute(Locker.FACE_WORN, v.Name)
		faceOnLook(head) -- inferred equivalent call
	end
end

function Locker.dress(instance, data)
	for _, child in instance:GetChildren() do
		if child:GetAttribute(Locker.WORN) then
			child:Destroy()
		end
	end

	local head = instance:FindFirstChild("Head")

	if head and head:IsA("BasePart") then
		local v = Locker.item("Hair", data.Hair)
		local item = Locker.item("Hat", data.Hat)
		local v2

		if v and item then
			local v3 = Locker.UNDER_HAT_FIT[item.Name]
			local v4 = v3 and v3[v.Name]
			local v5

			if v4 then
				v5 = underHat(v.Name .. (v4[3] or ""))
			end

			if v4 and v5 then
				v2 = { v4[1], v4[2] }
				v = v5
			else
				local v6 = Locker.HAT_FIT[item.Name]

				if v6 then
					v2 = v6[v.Name]
				end
			end
		end

		for _, v3 in Locker.SLOTS do
			local v4

			if v3 == "Hair" then
				v4 = v
			elseif v3 == "Hat" then
				v4 = item
			else
				v4 = Locker.item(v3, data[v3])
			end

			if not v4 then
				continue
			end

			local v5 = data[v3 .. "Color"]
			local result

			if v5 == Locker.TEAM then
				result = Locker.teamColor(instance)
			elseif type(v5) == "string" then
				local success
				success, result = pcall(Color3.fromHex, v5)

				if not success then
					result = nil
				end
			end

			local v6

			if v3 == "Hat" then
				v6 = v2
			end

			wear(instance, head, v4, v3, result, v6)
		end

		dressFace(head, data.Expression)
	end

	Locker.dressBoots(instance, data)
end

function Locker.dressBoots(parent, data)
	local v

	if data.BootColor == Locker.TEAM or data.PatternColor == Locker.TEAM then
		v = Locker.teamColor(parent)
	end

	local result

	if data.BootColor == Locker.TEAM then
		result = v
	else
		local bootColor = data.BootColor

		if type(bootColor) == "string" then
			local success
			success, result = pcall(Color3.fromHex, bootColor)

			if not success then
				result = nil
			end
		end
	end

	if result then
		if parent:GetAttribute("BootColor") ~= result then
			parent:SetAttribute("BootColor", result)
		end

		for _, v2 in { "Left", "Right" } do
			local part = parent:FindFirstChild(v2 .. "Foot")

			if part and part:IsA("BasePart") and part.Color ~= result then
				part.Color = result
			end

			if part and part:IsA("BasePart") then
				MannequinRig.fitSole(part)
			end
		end
	end

	local v2 = pattern(data.Pattern) -- inferred equivalent call
	local assets = Locker.assets()
	local bootShells = assets and assets:FindFirstChild("BootShells")

	for _, v3 in { "Left", "Right" } do
		local name = "LockerBoot" .. v3
		local v4 = parent:FindFirstChild(name)
		local part = parent:FindFirstChild(v3 .. "Foot")
		local part2 = bootShells and bootShells:FindFirstChild("BootShell" .. v3)

		if v2 and part and part:IsA("BasePart") and part2 and part2:IsA("BasePart") then
			local color2

			if data.PatternColor == Locker.TEAM then
				color2 = v or color
			else
				local patternColor = data.PatternColor
				local result2

				if type(patternColor) == "string" then
					local success
					success, result2 = pcall(Color3.fromHex, patternColor)

					if not success then
						result2 = nil
					end
				end

				color2 = result2 or Color3.new(1, 1, 1)
			end

			if not (v4 and v4:FindFirstChild(v2.Name)) then
				if v4 then
					v4:Destroy()
				end

				v4 = part2:Clone()
				v4.Name = name
				v4:SetAttribute(Locker.WORN, "Boots")
				visual(v4) -- inferred equivalent call
				local offset = v4:GetAttribute("Offset")
				v4.CFrame = part.CFrame * CFrame.new(typeof(offset) ~= "Vector3" and Vector3.new(0, 0, 0) or offset)
				local clone = v2:Clone()
				clone.Parent = v4
				local weldConstraint = Instance.new("WeldConstraint")
				weldConstraint.Part0 = part
				weldConstraint.Part1 = v4
				weldConstraint.Parent = v4
				v4.Parent = parent
			end

			local surfaceAppearance = v4:FindFirstChildOfClass("SurfaceAppearance")

			if surfaceAppearance and surfaceAppearance.Color ~= color2 then
				surfaceAppearance.Color = color2
			end
		elseif v4 then
			v4:Destroy()
		end
	end
end

function Locker.dressTeam(instance, p)
	for _, part in instance:GetChildren() do
		local attribute = part:GetAttribute(Locker.WORN)

		if not (type(attribute) == "string" and part:IsA("BasePart") and p[attribute .. "Color"] == Locker.TEAM) then
			continue
		end

		local teamColor = Locker.teamColor(instance)

		if teamColor then
			if part.Color ~= teamColor then
				part.Color = teamColor
			end
		else
			local defaultColor = part:GetAttribute("DefaultColor")

			if type(defaultColor) == "string" and part.BrickColor ~= BrickColor.new(defaultColor) then
				part.BrickColor = BrickColor.new(defaultColor)
			end
		end
	end
end

function Locker.dressSkin(instance, p)
	local skin = Locker.skin(p)

	if instance:GetAttribute("SkinColor") ~= skin then
		instance:SetAttribute("SkinColor", skin)
	end

	for _, childName in MannequinRig.COLOR_SLOTS.Skin do
		local part = instance:FindFirstChild(childName)

		if part and part:IsA("BasePart") and part.Color ~= skin then
			part.Color = skin
		end
	end

	for _, child in instance:GetChildren() do
		local surfaceAppearance

		if child:GetAttribute(Locker.WORN) and child:GetAttribute("SkinFade") == true then
			surfaceAppearance = child:FindFirstChildOfClass("SurfaceAppearance")
		end

		if surfaceAppearance and surfaceAppearance.Color ~= skin then
			surfaceAppearance.Color = skin
		end
	end
end

return Locker