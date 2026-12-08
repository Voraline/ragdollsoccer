local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local GoalLine = require((Game:WaitForChild("GoalLine")))
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local MatchLink = require((Game:WaitForChild("MatchLink")))
local KeeperRules = require((Game:WaitForChild("KeeperRules")))
local Dribble = require(Game:WaitForChild("Dribble"))
local BallView = require((script.Parent:WaitForChild("BallView")))
local KeeperHands = require((Game:WaitForChild("KeeperHands")))
local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))

local BallPath = Dribble.BallPath
local Rules = Dribble.Rules
local LocalPlayer = Players.LocalPlayer

local GoalLine2 = {}

GoalLine2.PICKUP = Rules.Pickup.ClaimWindow

local isStudio = RunService:IsStudio()

local v = nil
local v2 = nil
task.spawn(function()
	while not v2 do
		local success, result = pcall(Net.RemoteEvent, Net, KeeperHands.REMOTE)

		if success then
			v2 = result
		end
	end
end)

local v3 = nil
local v4 = 0

local function now() -- 2 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function oneWay() -- 1 equivalent call inferred from this helper
	local success, networkPing = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)

	if success and type(networkPing) == "number" and networkPing == networkPing then
		return (math.clamp(networkPing / 2, 0, 0.75))
	end

	return 0
end

local frames = nil
local v5 = { groundY = 0, frames = 0, bodies = 0 }
v5.frames = {}
v5.bodies = {}
local function lookWorld()
	local v6 = World.get()

	if v6.frames ~= frames then
		frames = v6.frames
		local frames2 = {}

		for k, frame in v6.frames do
			if frame.touched then
				frame = setmetatable({ touched = false }, { __index = frame })
			end

			frames2[k] = frame
		end

		v5 = { groundY = v6.groundY, frames = frames2, bodies = {} }
	end

	v5.groundY = v6.groundY
	return v5
end

local function freeOver(goals, p, p2: number)
	local flight = World.FLIGHT
	local params = World.params()
	local radius = params.radius
	local v6 = lookWorld()
	local v7 = v6.groundY - radius
	local v8 = BallSim.fromEvent(flight, p, v6.groundY)

	for _ = 1, math.ceil(1.5 / BallSim.STEP) do
		if p2 <= v8.t or BallSim.resting(v8, flight) then
			return nil, nil, nil
		end

		local pos = v8.pos
		local t = v8.t
		v8 = BallSim.step(flight, v8, BallSim.STEP, params, v6, false, 0, nil)
		local over, v9 = GoalLine.over(goals, pos, v8.pos, radius, v7)

		if over and v9 then
			local v10 = t + (v8.t - t) * over

			if p2 < v10 then
				return nil, nil, nil
			end

			return v10, v9, pos:Lerp(v8.pos, over)
		end
	end

	return nil, nil, nil
end

local function dribbleOver(goals, decoded, p, p2: number, p3: number)
	local v6 = World.get().groundY - World.params().radius

	local v7 = BallPath.sample(decoded, p2, p)

	for _ = 1, 120 do
		if p3 <= p2 then
			break
		end

		local v8 = math.min(p2 + 1 / 60, p3)
		local sample = BallPath.sample(decoded, v8, p)
		local over, v9 = GoalLine.over(goals, v7, sample, 0, v6)

		if over and v9 then
			return p2 + (v8 - p2) * over, v9, v7:Lerp(sample, over)
		end

		v7 = sample
		p2 = v8
	end

	return nil, nil, nil
end

local count = 0
RunService.Heartbeat:Connect(function()
	count += 1
end)
local v6 = nil

local function tell()
	local v7 = v2
	local character = LocalPlayer.Character

	if
		not v7
		or not character
		or not GoalLine.KEEPER
		or MatchLink.isLocal()
		or workspace:GetAttribute(GoalLine.ATTR) ~= true
	then
		return
	end

	if not KeeperRules.inGoal(character) then
		return
	end

	local _, _, v8 = BallView.freeSim()

	if
		not v8
		or type(v8.seq) ~= "number"
		or v8.seq < 0
		or type(v8.t) ~= "number"
		or v8.by == character:GetAttribute(Rules.ATTR_CHARACTER_ID)
	then
		return
	end

	local ownSide = KeeperRules.ownSide(character:GetAttribute("Team"))
	local freeState, v9 = BallView.freeState()

	if not freeState or not ownSide or v9.X * ownSide <= 1 then
		return
	end

	local v10 = false

	for _, v11 in GoalLine.goals() do
		if not (v11.side == ownSide and math.abs(freeState.X - v11.lineX) <= GoalLine.KEEPER_TELL_NEAR) then
			continue
		end

		v10 = true
	end

	if not v10 then
		return
	end

	local v11 = now() -- inferred equivalent call
	local late = math.max(v11 - BallView.drawnTime(), 0)
	local v12 = v

	if
		v12
		and v12.seq == v8.seq
		and (v11 - v12.at < GoalLine.KEEPER_TELL_EVERY or math.abs(late - v12.late) < GoalLine.KEEPER_TELL_STEP)
	then
		return
	end

	v7:FireServer("told", v8.seq, late)
	local toldLate = GoalLine.toldLate(late, v8.t, v11)

	if not v12 or v12.seq ~= v8.seq then
		v = {
			seq = v8.seq,
			first = v11,
			at = v11,
			late = late,
			least = toldLate
		}

		return
	end

	local least = math.min(v12.least, toldLate)
	v12.at = v11
	v12.late = late
	v12.least = least
end
RunService.Heartbeat:Connect(tell)

workspace:GetAttributeChangedSignal(GoalLine.ATTR):Connect(function()
	if workspace:GetAttribute(GoalLine.ATTR) == true then
		v3 = nil

		return
	end

	local _, _, v7 = BallView.freeSim()
	local now2 = os.clock()
	v3 = v7
	v4 = now2
end)

local function waitHere(side: number, ownSide: number?, position: Vector3, vector3: Vector3, p: number, p2: number, flag: boolean?) -- 2 equivalent calls inferred from this helper
	if side == ownSide and not ((flat(position) - flat(vector3)).Magnitude > GoalLine.NEAR - 5) then -- inferred equivalent call
		return GoalLine.waitFor(p, p2, flag) - 0.04
	end

	return 0
end

function GoalLine2.tooLate(p: number, value: number?)
	if MatchLink.isLocal() then
		return false
	end

	if workspace:GetAttribute(GoalLine.ATTR) == true then
		local extra = value or 0
		local v7 = v6

		if v7 and v7.frame == count and v7.t == p and v7.extra == extra then
			return v7.late
		end

		local late = false
		local ball = BallView.getBall()
		local character = LocalPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")
		local freeState, v8 = BallView.freeState()
		local goals = GoalLine.goals()

		if ball and character and characterRoot and characterRoot:IsA("BasePart") and freeState and #goals > 0 then
			local v9 = now() -- inferred equivalent call
			local v10 = oneWay() -- inferred equivalent call
			local v11 = v9 + v10 + 1 / 30 + extra

			local v12 = v8.Magnitude * (v11 - p + 0.1) + 6
			local flag = false
			local v13 = nil

			for _, goal in goals do
				if math.abs(freeState.X - goal.lineX) <= v12 then
					flag = true
				end
			end

			local ownSide = KeeperRules.ownSide(character:GetAttribute("Team"))
			local attribute = character:GetAttribute(Rules.ATTR_CHARACTER_ID)
			local attribute2 = ball:GetAttribute(Rules.ATTR_POSSESSOR)
			local attribute3 = ball:GetAttribute(Rules.ATTR_PATH)

			if flag then
				if type(attribute2) == "number" and attribute2 ~= 0 then
					local decoded

					if not (attribute2 == attribute or type(attribute3) ~= "string" or attribute3 == "") then
						decoded = BallPath.decode(attribute3)
					end

					local v14

					if decoded then
						v14 = BallPath.params(ball)
					end

					if
						decoded
						and GoalLine.inside(
							goals,
							BallPath.sample(decoded, p, v14),
							0,
							World.get().groundY - World.params().radius
						)
					then
						v13 = "dribble in the goal already"
						late = true
					elseif decoded then
						local v15 = math.max(v9 - p - v10 - 0.1, 0)
						local v16, v17, v18 = dribbleOver(goals, decoded, v14, p, v11 - v15)

						if v16 and v17 and v18 then
							local v19 = waitHere(v17.side, ownSide, characterRoot.Position, v18, v10, 0) -- inferred equivalent call
							late = v16 + v15 + v19 < v11
							v13 = string.format("dribble over in %.3f (lag %.3f), wait %.3f", v16 + v15 - v9, v15, v19)
						end
					end
				else
					local _, _, v14, v15 = BallView.freeSim()
					local radius = World.params().radius

					if v15 and GoalLine.inside(goals, v15.pos, radius, World.get().groundY - radius) then
						v13 = "free ball in the goal already"
						late = true
					elseif v15 then
						local v16, v17, v18 = freeOver(goals, v15, v11)

						if v16 and v17 and v18 then
							local v19

							if v14 == nil or v14.by == 0 then
								v19 = false
							else
								v19 = v14.by == attribute
							end

							local v20 = KeeperRules.inGoal(character)
							local drawnLate = GoalLine.drawnLate
							local v21

							if v14 then
								v21 = v14.t
							end

							local v22 = drawnLate(v16, v21, v10, v19, v20)

							local v23 = v
							local v24

							if
								v20
								and GoalLine.KEEPER
								and not v19
								and v14
								and v23
								and v23.seq == v14.seq
								and v23.first + v10 + 1 / 30 <= v16 + GoalLine.waitFor(v10, v22, v20) - 0.04
							then
								v22 = v23.least
								v24 = true
							else
								v24 = false
							end

							local v25 = waitHere(v17.side, ownSide, characterRoot.Position, v18, v10, v22, v20) -- inferred equivalent call
							late = v16 + v25 < v11
							v13 = string.format(
								"free ball over in %.3f, wait %.3f, drawn %.3f late%s",
								v16 - v9,
								v25,
								v9 - p,
								not v24 and "" or string.format(" (told %.3f)", v22)
							)
						end
					end
				end
			else
				late = false
			end

			if isStudio and v13 then
				character:SetAttribute(
					"GoalLineDebug",
					string.format(
						"%.3f %s: %s, word arrives in %.3f%s",
						v9,
						late and "TOO LATE" or "in time",
						v13,
						v11 - v9,
						extra > 0 and " (pickup)" or ""
					)
				)

				if late then
					character:SetAttribute("GoalLineLateAt", v9)
				end
			end
		end

		v6 = { t = p, extra = extra, frame = count, late = late }
		return late
	else
		local _, _, v7 = BallView.freeSim()
		local v8

		if v3 == nil or v7 ~= v3 then
			v8 = false
		else
			v8 = os.clock() - v4 < 2
		end

		local character = LocalPlayer.Character

		if isStudio and v8 and character then
			character:SetAttribute("GoalLineDebug", string.format("%.3f TOO LATE: goal given already", now()))
			character:SetAttribute("GoalLineLateAt", now())
		end

		return v8
	end
end

return GoalLine2