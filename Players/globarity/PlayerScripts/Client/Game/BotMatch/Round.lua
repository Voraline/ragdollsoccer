local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Placement = require((Game:WaitForChild("Placement")))
local parent = script.Parent.Parent
local MannequinClient = require((parent:WaitForChild("MannequinClient")))
local GameCamera = require((parent:WaitForChild("GameCamera")))
local Authority = require((script.Parent:WaitForChild("Authority")))
local Bodies = require((script.Parent:WaitForChild("Bodies")))

local kickoffHold = Game:FindFirstChild("KickoffHold")
local module

if kickoffHold and kickoffHold:IsA("ModuleScript") then
	module = require(kickoffHold)
else
	module = nil
end

local kickoffHold2 = parent:FindFirstChild("KickoffHold")
local module2

if kickoffHold2 and kickoffHold2:IsA("ModuleScript") then
	module2 = require(kickoffHold2)
else
	module2 = nil
end

local LocalPlayer = Players.LocalPlayer

local Round = {}
Round.MINUTE = 20
Round.START_MINUTE = 86.5
Round.MATCH_MINUTES = 90
Round.STOPPAGE = 1
Round.OVERRUN_MAX = 1
Round.GOAL_PAUSE = 5
Round.HOLD_MAX = 30
Round.UNDER_REPLAY = 1
Round.ATTACK_ZONE = 0.3
Round.ATTACK_SPEED = 25
Round.BLUE_SIDE = -1
Round.KEEPER_OUT = 4
Round.OUTSIDE = 6
Round.TELEPORT_SPEED = 400
Round.onClock = nil
Round.HOLD = nil
Round.FINISH_IN_GOAL = false
Round.GOAL_SETTLE = 1
Round.opening = nil
Round.kickedOff = nil
Round.scored = nil
Round.fullTime = nil
Round.holdKickoff = nil
local v = {
	Vector2.new(4, 0),
	Vector2.new(12, 16),
	Vector2.new(12, -16),
	Vector2.new(24, 7),
	Vector2.new(24, -7)
}

local v2 = {
	Vector2.new(0, 0),
	Vector2.new(0, 30),
	Vector2.new(0, -30),
	Vector2.new(20, 55),
	Vector2.new(20, -55)
}

local v3 = nil
local v4 = {}
local v5 = nil
local state = "Off"
local v6 = { Blue = 0, Red = 0 }
local count = 0
local v7 = 0
local v8 = 0
local v9 = nil
local v10 = nil
local v11 = nil
local heartbeatConnection = nil
local count2 = 0
local v12 = -1e999
local v13 = -1e999

local function now() -- 11 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function other(p: string): string -- 1 equivalent call inferred from this helper
	return if p == "Blue" then "Red" else "Blue"
end

local function ownSide(p: string) -- 3 equivalent calls inferred from this helper
	if p == "Blue" then
		return Round.BLUE_SIDE
	end

	return -Round.BLUE_SIDE
end

local function worldBox(fieldLines)
	local cframe = fieldLines.CFrame
	local halfSize = fieldLines.Size / 2
	local rightVector = cframe.RightVector
	local upVector = cframe.UpVector
	local lookVector = cframe.LookVector
	local vector3 = Vector3.new(
		math.abs(rightVector.X) * halfSize.X + math.abs(upVector.X) * halfSize.Y + math.abs(lookVector.X) * halfSize.Z,
		math.abs(rightVector.Y) * halfSize.X + math.abs(upVector.Y) * halfSize.Y + math.abs(lookVector.Y) * halfSize.Z,
		math.abs(rightVector.Z) * halfSize.X + math.abs(upVector.Z) * halfSize.Y + math.abs(lookVector.Z) * halfSize.Z
	)

	return cframe.Position - vector3, cframe.Position + vector3
end

local function measure(): boolean
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local fieldLines = field_Roblox and field_Roblox:FindFirstChild("FieldLines")
	local centreSpot = Placement.centreSpot()

	if not (field_Roblox and fieldLines and fieldLines:IsA("BasePart") and centreSpot) then
		return false
	end

	local v14, v15 = worldBox(fieldLines)
	local groundCollider = field_Roblox:FindFirstChild("GroundCollider")
	local v16

	if groundCollider and groundCollider:IsA("BasePart") then
		v16 = groundCollider.Position.Y + groundCollider.Size.Y / 2
	else
		v16 = centreSpot.Y
	end

	v3 = {
		centre = Vector3.new(centreSpot.X, v16, centreSpot.Z),
		halfLength = (v15.X - v14.X) / 2,
		halfWidth = (v15.Z - v14.Z) / 2,
		circle = (v15.Z - v14.Z) * (31 / 225)
	}

	table.clear(v4)

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(field_Roblox)) then
			continue
		end

		local side = part.Position.X > centreSpot.X and 1 or -1
		local v17 = 0.21428571428571425 * (part.Size.Y / (64 / 7))
		table.insert(v4, {
			side = side,
			lineX = part.Position.X - side * part.Size.X / 2 + side * v17,
			z = part.Position.Z,
			halfWidth = part.Size.Z / 2 - 2 * v17,
			bottom = part.Position.Y - part.Size.Y / 2,
			height = part.Size.Y - 2 * v17
		})
	end

	return #v4 == 2
end

local function goalBetween(vector3: Vector3, position: Vector3, p: number)
	for _, v14 in v4 do
		local v15 = (vector3.X - v14.lineX) * v14.side - p
		local v16 = (position.X - v14.lineX) * v14.side - p

		if not (v15 <= 0 and v16 > 0) then
			continue
		end

		local lerped = vector3:Lerp(position, v15 / (v15 - v16))

		if math.abs(lerped.Z - v14.z) < v14.halfWidth and lerped.Y - v14.bottom < v14.height then
			return v14.side
		end
	end

	return nil
end

local function label(label2, items)
	for _, childName in items do
		label2 = label2 and label2:FindFirstChild(childName)
	end

	return if label2 and label2:IsA("TextLabel") then label2 else nil
end

local function showBoard()
	local v14 = v10

	if not v14 then
		return
	end

	local v15 = label(v14, { "Board", "BlueScore", "Label" })
	local v16 = label(v14, { "Board", "RedScore", "Label" })

	if v15 then
		v15.Text = tostring(v6.Blue)
	end

	if v16 then
		v16.Text = tostring(v6.Red)
	end

	v14:SetAttribute("ClockStart", v7)
	v14:SetAttribute("MinuteLength", Round.MINUTE)
	v14:SetAttribute("Stoppage", v8)
	v14:SetAttribute("ClockEnd", v9)
end

local function giveBoard()
	if v10 then
		return
	end

	local botMatchScoreboard = ReplicatedStorage:FindFirstChild("BotMatchScoreboard")
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not (botMatchScoreboard and botMatchScoreboard:IsA("ScreenGui") and playerGui) then
		warn("[BotMatch] no scoreboard to show (ReplicatedStorage.BotMatchScoreboard)")
		return
	end

	local scoreboard = botMatchScoreboard:Clone()
	scoreboard.Name = "Scoreboard"
	scoreboard.ResetOnSpawn = false
	local status = scoreboard:FindFirstChild("Status")

	if status and status:IsA("GuiObject") then
		status.Visible = false
	end

	v10 = scoreboard
	showBoard()
	scoreboard.Parent = playerGui
end

local function sensitivity() -- 1 equivalent call inferred from this helper
	local settings = parent:FindFirstChild("Settings")
	local success, result = pcall(function()
		if settings and settings:IsA("ModuleScript") then
			local module3 = require(settings)
			return (module3.get("Sensitivity"))
		end

		return nil
	end)

	if success and type(result) == "number" and result > 0 then
		return result
	end

	return 1
end

local function viewAlong(vector3: Vector3)
	local currentCamera = workspace.CurrentCamera

	if not currentCamera or Vector3.new(vector3.X, 0, vector3.Z).Magnitude < 0.001 then
		return
	end

	local lookVector = currentCamera.CFrame.LookVector
	local v14 = (math.atan2(-vector3.X, -vector3.Z) - math.atan2(-lookVector.X, -lookVector.Z) + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
	GameCamera.turnBy(Vector2.new(-v14 / (sensitivity() * 0.0045), 0)) -- inferred equivalent call
end

local function spot(p: string, vector2: Vector2, flag: boolean)
	local v14 = v3
	local vector3 = Vector3.new(ownSide(p), 0, 0) -- inferred equivalent call
	local v15 = math.min(vector2.X + (not flag and 0 or v14.circle + Round.OUTSIDE), v14.halfLength - 6)
	local v16 = math.clamp(vector2.Y, -(v14.halfWidth - 4), v14.halfWidth - 4)
	return v14.centre + vector3 * v15 + Vector3.new(0, 0, v16), -vector3
end

local function readyOwn(instance)
	local animator = MannequinClient.getAnimator(instance)

	if not animator then
		return
	end

	local emotes = parent:FindFirstChild("Emotes")
	local playback = emotes and emotes:FindFirstChild("Playback")

	if playback and playback:IsA("ModuleScript") then
		local success, result = pcall(function()
			local module3 = require(playback)
			module3.stopOwn(true)
		end)

		if not success then
			warn("[BotMatch] emote at a kick-off: " .. tostring(result))
		end
	end

	local body = animator.body

	if body and body.active then
		body:standNow()

		if type(body.onRecovered) == "function" then
			pcall(body.onRecovered)
		end
	end
end

local function put(instance, vector3: Vector3, vector3_2: Vector3)
	if not (instance.Parent and instance:FindFirstChild("Root")) then
		return
	end

	if instance ~= LocalPlayer.Character then
		pcall(Bodies.stand, instance)
	end

	local standCFrame = Placement.standCFrame(instance, vector3, vector3_2)

	if instance == LocalPlayer.Character then
		pcall(function()
			LocalPlayer:RequestStreamAroundAsync(standCFrame.Position, 3)
		end)

		readyOwn(instance)
	end

	Placement.move(instance, standCFrame)
	local animator = MannequinClient.getAnimator(instance)

	if animator then
		Placement.settle(animator)
	end

	if instance == LocalPlayer.Character then
		GameCamera.cut()

		local instantReplay = parent:FindFirstChild("InstantReplay")
		local success, result = pcall(function()
			return require(instantReplay)
		end)

		if success and type(result) == "table" and type(result.playing) == "function" and result.playing() then
			local v14 = count2
			task.spawn(function()
				local lastTime = os.clock()

				while result.playing() and count2 == v14 and os.clock() - lastTime < Round.HOLD_MAX do
					RunService.RenderStepped:Wait()
				end

				task.wait(type(result.DIP_IN) ~= "number" and 0.12 or result.DIP_IN)
				RunService.RenderStepped:Wait()
				RunService.RenderStepped:Wait()

				if count2 == v14 then
					viewAlong(vector3_2)
				end
			end)
		else
			viewAlong(vector3_2)
		end
	end
end

local function lineUp(p: string): boolean
	local v14 = v5
	local v15 = v3

	if not (v14 and v15) then
		return false
	end

	count += 1
	local ball = Authority.ball()

	if ball then
		Authority.setFree(v15.centre + Vector3.new(0, ball.Size.Y / 2, 0), Vector3.new(0, 0, 0))
		v11 = nil
	end

	local opening = Round.opening
	local v16

	if count == 1 and opening then
		local success, result = pcall(opening, v14, v15, put)

		if not success then
			warn("[BotMatch] opening: " .. tostring(result))
		end

		v16 = success and result == true
	else
		v16 = false
	end

	for _, v17 in { "Blue", "Red" } do
		local v18 = v14[v17]
		local v19 = v17 == p
		local v20 = v16 and 0 or #v18

		for i = 1, v20 do
			local v21

			if v19 then
				v21 = (i - 1 + count - 1) % v20 + 1
			else
				v21 = i
			end

			local v22 = if v19 then v else v2
			local v23, v24 = spot(v17, v22[(i - 1) % #v22 + 1], not v19)

			if v18[v21] == LocalPlayer.Character then
				local vector3 = Vector3.new(v15.centre.X - v23.X, 0, v15.centre.Z - v23.Z)

				if vector3.Magnitude > 1 then
					v24 = vector3.Unit
				end
			end

			put(v18[v21], v23, v24)
		end

		local keeper = v14.keepers[v17]

		if not keeper then
			continue
		end

		local vector3 = Vector3.new(ownSide(v17), 0, 0) -- inferred equivalent call
		put(keeper, v15.centre + vector3 * (v15.halfLength - Round.KEEPER_OUT), -vector3)
	end

	return true
end

local function holdFor(p: number) -- 3 equivalent calls inferred from this helper
	v12 = now() + p -- inferred equivalent call

	if module2 then
		local success, result = pcall(module2.hold, v12)

		if not success then
			warn("[BotMatch] kick-off hold: " .. tostring(result))
		end
	end
end

local function kickingOff(p: string) -- 2 equivalent calls inferred from this helper
	state = "Playing"
	local kickedOff = Round.kickedOff

	if kickedOff then
		local success, result = pcall(kickedOff, p)

		if not success then
			warn("[BotMatch] kick-off: " .. tostring(result))
		end
	end
end

local function kickoff(p: string, flag: boolean?) -- 2 equivalent calls inferred from this helper
	if not lineUp(p) then
		return
	end

	v12 = -1e999

	if flag and module then
		holdFor(Round.HOLD or module.HOLD) -- inferred equivalent call
	end

	kickingOff(p) -- inferred equivalent call
end

local function replayGap() -- 1 equivalent call inferred from this helper
	local instantReplay = Game:FindFirstChild("InstantReplay")
	local success, result = pcall(function()
		local module3 = require(instantReplay)
		return module3.KICKOFF_GAP
	end)

	return if success and type(result) == "number" then result else 0
end

local function onGoal(p: number)
	local v14 = p == Round.BLUE_SIDE and "Red" or "Blue"

	v6[v14] += 1
	state = "Goal"
	v13 = now() -- inferred equivalent call
	showBoard()
	local scored = Round.scored

	if scored then
		local success, result = pcall(scored, v14)

		if not success then
			warn("[BotMatch] goal: " .. tostring(result))
		end
	end

	local v15 = count2
	task.delay(Round.GOAL_PAUSE, function()
		local function waiting() -- 3 equivalent calls inferred from this helper
			local holdKickoff = Round.holdKickoff

			if not holdKickoff then
				return false
			end

			local success, result = pcall(holdKickoff)
			return success and result == true
		end

		local v16 = other(v14) -- inferred equivalent call
		local flag = false

		if module and waiting() then -- inferred equivalent call
			task.wait(Round.UNDER_REPLAY)

			if count2 ~= v15 or state ~= "Goal" then
				return
			end

			if waiting() and lineUp(v16) then -- inferred equivalent call
				holdFor(Round.HOLD_MAX + module.HOLD) -- inferred equivalent call
				flag = true
			end
		end

		local lastTime = os.clock()

		while count2 == v15 and state == "Goal" and os.clock() - lastTime < Round.HOLD_MAX do
			if not waiting() then -- inferred equivalent call
				break
			end

			task.wait(0.1)
		end

		if count2 == v15 and state == "Goal" then
			if flag then
				local hold = module.HOLD
				holdFor(math.max(hold - replayGap(), 0.5)) -- inferred equivalent call
				kickingOff(v16) -- inferred equivalent call
			else
				kickoff(v16, true) -- inferred equivalent call
			end
		end
	end)
end

local function ballVelocity()
	local possessor = Authority.getPossessor()

	if possessor then
		local root = possessor:FindFirstChild("Root")

		if root and root:IsA("BasePart") then
			return root.AssemblyLinearVelocity
		end

		return Vector3.new(0, 0, 0)
	else
		if not Authority.running() then
			return Vector3.new(0, 0, 0)
		end

		local _, v14 = Authority.sample(now())
		return v14
	end
end

local function attackOn(): boolean
	local ball = Authority.ball()
	local v14 = v3

	if not (ball and v14) then
		return false
	end

	local v15 = ball.Position.X - v14.centre.X

	if v14.halfLength - math.abs(v15) < 2 * v14.halfLength * Round.ATTACK_ZONE then
		return true
	end

	return ballVelocity().X * math.sign(v15) > Round.ATTACK_SPEED
end

local function finish()
	v9 = now() -- inferred equivalent call
	state = "Over"
	showBoard()
	local fullTime = Round.fullTime

	if fullTime then
		local success, result = pcall(fullTime, { Blue = v6.Blue, Red = v6.Red })

		if not success then
			warn("[BotMatch] full time: " .. tostring(result))
		end
	end
end

local function checkClock()
	if v9 then
		return
	end

	local v14 = (now() - v7) / Round.MINUTE -- inferred equivalent call

	if v8 == 0 and Round.MATCH_MINUTES <= v14 then
		v8 = Round.STOPPAGE
		showBoard()
	elseif v8 > 0 and Round.MATCH_MINUTES + v8 <= v14 then
		if v6.Blue <= v6.Red then
			return
		end

		if state == "Goal" and Round.FINISH_IN_GOAL and now() - v13 >= Round.GOAL_SETTLE then -- inferred equivalent call
			finish()
			return
		end

		if state ~= "Playing" then
			return
		end

		if Round.MATCH_MINUTES + v8 + Round.OVERRUN_MAX <= v14 or not attackOn() then
			finish()
		end
	end
end

local function step()
	if state == "Off" or state == "Over" then
		return
	end

	checkClock()
	local ball = Authority.ball()
	local v14 = v11
	local v15

	if ball then
		v15 = ball.Position
	end

	v11 = v15

	if state == "Playing" and ball and v14 then
		local position = ball.Position

		local v16 = (position - v14).Magnitude < Round.TELEPORT_SPEED * (1 / 30) + 10
			and goalBetween(v14, position, ball.Size.X / 2)

		if v16 then
			onGoal(v16)
		end
	end
end

function Round.start(p): boolean
	Round.stop()

	if not measure() then
		warn("[BotMatch] the pitch has no lines or goals to play to")
		return false
	end

	count2 += 1
	v5 = p
	v6 = { Blue = 0, Red = 0 }
	count = 0
	v8 = 0
	v9 = nil
	v13 = -1e999
	v7 = now() - Round.START_MINUTE * Round.MINUTE -- inferred equivalent call
	giveBoard()
	kickoff("Blue", false) -- inferred equivalent call
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local success, result = pcall(step)

		if not success then
			warn("[BotMatch] round: " .. tostring(result))
		end
	end)
	return true
end

function Round.stop()
	count2 += 1

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	if v10 then
		v10:Destroy()
		v10 = nil
	end

	if state ~= "Over" then
		v9 = v9 or now() -- inferred equivalent call
	end

	state = "Off"
	v5 = nil
	v11 = nil

	if now() < v12 and module2 then -- inferred equivalent call
		pcall(module2.release)
	end

	v12 = -1e999
end

function Round.goAt()
	return v12
end

function Round.holding(): boolean
	return now() < v12 -- inferred equivalent call
end

function Round.getState()
	return state
end

function Round.getScore()
	return { Blue = v6.Blue, Red = v6.Red }
end

function Round.minute()
	return ((v9 or now()) - v7) / Round.MINUTE -- inferred equivalent call
end

function Round.secondsLeft()
	return v7 + (Round.MATCH_MINUTES + Round.STOPPAGE) * Round.MINUTE - now() -- inferred equivalent call
end

function Round.pitch()
	return v3
end

function Round.goal(p: number)
	for _, v14 in v4 do
		if v14.side == p then
			return v14
		end
	end

	return nil
end

function Round.sideOf(p: string)
	return ownSide(p) -- inferred equivalent call
end

return Round