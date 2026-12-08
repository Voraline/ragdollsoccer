local Practice = {
	["SERVER"] = nil,
	["SERVER"] = nil,
	["SERVER"] = nil,
	["SERVER"] = nil,
	["SERVER"] = nil,
	SERVER = "PracticeServer",
	TEST = "PracticeTest",
	FOLDER = "Practice",
	ASSETS = "PracticeAssets",
	TELEPORT_MODE = "practice",
	REMOTE = "Practice",
	ENTER = "PracticeEnter",
	RESULT = "PracticeResult",
	ATTR = {
		Goalie = "Goalie",
		Defender = "Defender",
		Machine = "Machine",
		Mode = "MachineMode",
		Cones = "Cones",
		GoalReset = "GoalReset",
		Shots = "MachineShots",
		Aim = "MachineAim",
		InGoal = "InGoal",
		KeeperShots = "KeeperShots",
		Saves = "KeeperSaves",
		Goals = "KeeperGoals",
		Result = "KeeperResult"
	},
	KEEPER_KINDS = { "Long", "Cross", "Pass" },
	KEEPER_LABEL = { Long = "LONG SHOTS", Cross = "CROSSES", Pass = "PASSES" },
	KEEPER_TEAM = "Red",
	KEEPER_MACHINE = "KeeperMachine",
	FADE = { To = "FadeTo", At = "FadeAt", Time = "FadeTime" },
	SHOOTER = "KeeperShooter",
	BALL_GONE = "KeeperBallGone",
	BALL_HELD = "KeeperBallHeld",
	SHOT = {
		Id = "ShotId",
		At = "ShotAt",
		Ball = "ShotBall",
		Dir = "ShotDir",
		Family = "ShotFamily",
		Leg = "ShotLeg",
		Power = "ShotPower",
		Plant = "ShotPlant",
		PlantYaw = "ShotPlantYaw",
		PlantAt = "ShotPlantAt",
		Lift = "ShotLift",
		Apex = "ShotApex",
		Push = "ShotPush",
		From = "ShotFrom",
		Sent = "ShotSent"
	},
	MAX_CONES = 6,
	MODES = { "High", "Bounce", "Ground" },
	KIND = { High = "high", Bounce = "bounce", Ground = "ground" },
	MODE_LABEL = { High = "HIGH", Bounce = "BOUNCE", Ground = "GROUND", Shots = "SHOTS AT ME" },
	SHOTS = "Shots",
	ATTACK_SIDE = 1,
	TEAM = "Blue",
	MARGIN = 2,
	MACHINE_MIN = 16,
	MACHINE_MAX = 400
}

function Practice.isPractice(): boolean
	return workspace:GetAttribute(Practice.SERVER) == true
end

function Practice.folder()
	local folder = workspace:FindFirstChild(Practice.FOLDER)
	return if folder and folder:IsA("Folder") then folder else nil
end

function Practice.pitch()
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local fieldLines = field_Roblox and field_Roblox:FindFirstChild("FieldLines")

	if fieldLines and fieldLines:IsA("BasePart") then
		return fieldLines.CFrame, fieldLines.Size
	end

	return nil, nil
end

function Practice.clamp(vector3: Vector3, p: number?)
	local cframe, v = Practice.pitch()

	if not (cframe and v) then
		return vector3
	end

	local v2 = p or Practice.MARGIN
	local pointToObjectSpace = cframe:PointToObjectSpace(vector3)
	local v3 = math.max(v.X / 2 - v2, 0)
	local v4 = math.max(v.Z / 2 - v2, 0)
	local pointToWorldSpace = cframe:PointToWorldSpace((Vector3.new(
		math.clamp(pointToObjectSpace.X, -v3, v3),
		pointToObjectSpace.Y,
		(math.clamp(pointToObjectSpace.Z, -v4, v4))
	)))
	return (Vector3.new(pointToWorldSpace.X, vector3.Y, pointToWorldSpace.Z))
end

function Practice.goalMouth()
	local cframe, v = Practice.pitch()

	if cframe and v then
		return cframe:PointToWorldSpace((Vector3.new(Practice.ATTACK_SIDE * v.X / 2, 0, 0)))
	end

	return nil
end

function Practice.inGoal(): boolean
	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer

	if localPlayer then
		return localPlayer:GetAttribute(Practice.ATTR.InGoal) == true
	end

	local folder = Practice.folder()
	return folder ~= nil and folder:GetAttribute(Practice.ATTR.InGoal) == true
end

function Practice.keeperKinds()
	local folder = Practice.folder()
	local attribute

	if folder then
		attribute = folder:GetAttribute(Practice.ATTR.KeeperShots)
	end

	local result = {}
	local v = false

	if type(attribute) == "string" then
		for k in string.gmatch(attribute, "[^,]+") do
			if not Practice.KEEPER_LABEL[k] then
				continue
			end

			result[k] = true
			v = true
		end
	end

	if not v then
		for _, v2 in Practice.KEEPER_KINDS do
			result[v2] = true
		end
	end

	return result
end

Practice.DEFEND = {
	On = "Defending",
	Kinds = "DefendKinds",
	Level = "DefendLevel",
	Keeper = "DefendKeeper",
	Side = "DefendSide",
	Stops = "DefendStops",
	Goals = "DefendGoals",
	Result = "DefendResult",
	Owner = "DefendOwner"
}

Practice.DEFEND_KINDS = { "OneVOne", "Through", "Cross" }
Practice.DEFEND_LABEL = { OneVOne = "1V1", Through = "THROUGH BALLS", Cross = "CROSSES" }
Practice.DEFEND_LEVELS = { "Easy", "Medium", "Hard" }
Practice.LEVEL_LABEL = { Easy = "EASY", Medium = "MEDIUM", Hard = "HARD" }
Practice.DEFEND_TEAM = "Red"
Practice.DEFEND_MACHINE = "DefendMachine"

Practice.DRILL_SIDE = "DrillSide"

Practice.FREE = {
	Goal = "KeeperGoal",
	At = "FreeKeeper",
	Saves = "FreeSaves",
	Goals = "FreeGoals",
	Result = "FreeResult",
	Fade = "FreeBallFade"
}

function Practice.keeperGoal(instance)
	if not instance then
		local Players = game:GetService("Players")
		instance = Players.LocalPlayer
	end

	local attribute

	if instance then
		attribute = instance:GetAttribute(Practice.FREE.Goal)
	end

	return if attribute == 1 or attribute == -1 then attribute else 0
end

function Practice.freeKeeper(p: number)
	local folder = Practice.folder()
	local attribute

	if folder then
		attribute = folder:GetAttribute(Practice.FREE.At .. tostring(p))
	end

	if type(attribute) ~= "number" or attribute == 0 then
		return nil
	end

	local Players = game:GetService("Players")
	return Players:GetPlayerByUserId(attribute)
end

function Practice.drillRunning(): boolean
	local folder = Practice.folder()

	if not folder then
		return false
	end

	for _, v in { -1, 1 } do
		local attribute = folder:GetAttribute(Practice.DRILL_SIDE .. v)

		if type(attribute) == "string" and attribute ~= "" then
			return true
		end
	end

	return false
end

function Practice.defending(instance): boolean
	if not instance then
		local Players = game:GetService("Players")
		instance = Players.LocalPlayer
	end

	return instance ~= nil and instance:GetAttribute(Practice.DEFEND.On) == true
end

return Practice