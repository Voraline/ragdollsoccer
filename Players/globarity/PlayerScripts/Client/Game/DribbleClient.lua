local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local BallSim = require(Game:WaitForChild("BallSim"))
local MannequinAnimation = require(Game:WaitForChild("MannequinAnimation"))
local Net = require(Shared:WaitForChild("Net"))

local MatchLink = require((Game:WaitForChild("MatchLink")))
local Trove = require(Shared:WaitForChild("Trove"))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local BallView = require((script.Parent:WaitForChild("BallView")))

local PokeLegs = require(Game:WaitForChild("MannequinAnimation"):WaitForChild("PokeLegs"))
local FirstTouch = require((script.Parent:WaitForChild("FirstTouch")))

local GoalLine = require((script.Parent:WaitForChild("GoalLine")))

local KeeperHands = require((Game:WaitForChild("KeeperHands")))

local BallPath = Dribble.BallPath
local Contacts = Dribble.Contacts
local Motion = Dribble.Motion
local Rules = Dribble.Rules
local TouchPlanner = Dribble.TouchPlanner
local Tuning = MannequinAnimation.Tuning

local BALL_RADIUS = Rules.BALL_RADIUS

local isStudio = RunService:IsStudio()

local v = Rules.Server.LateMax + Rules.Server.ClaimWait + 0.5

local v2 = { 0.5, 1 }

local DribbleClient = {}
DribbleClient.keeperHands = nil
DribbleClient.keeperJumpCatch = nil
DribbleClient.mayPickup = nil

local function flat(vector3: Vector3) -- 50 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function now() -- 9 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function numberAttr(instance, attributeName: string) -- 21 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else 0
end

local closestOnBox = Contacts.closestOnBox

local function pokeScatter(p: number, p2: number) -- 4 equivalent calls inferred from this helper
	return (p * 7919 + p2 * 104729) % 2000 / 1000 - 1
end

local function pokeBoost(p: number, p2: number)
	local tackleBoost = Rules.Poke.TackleBoost
	return tackleBoost[1] + (tackleBoost[2] - tackleBoost[1]) * ((p * 15485863 + p2 * 32452843) % 1000 / 999)
end

local function pokeSpread(p: number, p2: number) -- 3 equivalent calls inferred from this helper
	return Random.new(p * 4099 + p2):NextNumber(-1, 1) * Rules.Poke.TackleSpread
end

local function freePid(instance)
	local v3 = BallView.pendingPid()

	if v3 then
		return v3
	end

	local attribute = instance:GetAttribute(Rules.ATTR_POSSESSION_ID)
	return if type(attribute) == "number" then attribute else 0
end

local v3 = nil

function DribbleClient.kickState()
	if v3 then
		return (v3.state())
	end

	return nil
end

function DribbleClient:holdTouches()
	if v3 then
		v3.hold(self)
	end
end

function DribbleClient.strike(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?, p: string?, p2: number)
	if v3 then
		return (v3.strike(vector3, vector3_2, vector3_3, p, p2))
	end

	return false
end

function DribbleClient.holdFree(p: number)
	if v3 then
		v3.holdFree(p)
	end
end

function DribbleClient.strikeFree(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: string, p2: number)
	if v3 then
		return (v3.strikeFree(vector3, vector3_2, vector3_3, p, p2))
	end

	return false
end

function DribbleClient.OnStart()
	local route = MatchLink.route(Net:RemoteEvent("DribbleClaim"))
	local route2 = MatchLink.route(Net:RemoteEvent("DribbleTouch"))
	local route3 = MatchLink.route(Net:RemoteEvent("DribbleRelease"))
	local remoteEvent = Net:RemoteEvent("DribbleReject")
	local remoteEvent2 = Net:RemoteEvent("DribbleDev")
	local route4 = MatchLink.route(Net:RemoteEvent("DribbleKnock"))
	local remoteEvent3 = Net:RemoteEvent("DribbleKnockRefused")

	local unreliableRemoteEvent = Net:UnreliableRemoteEvent("DribbleBody")

	local dribble = InputActions.new("Dribble", { Priority = 100 })
	local fn = nil

	local f = Enum.KeyCode.F
	local function testPassFree(): boolean
		if not RunService:IsStudio() and LocalPlayer:GetAttribute("CanUseCmdr") ~= true then
			return false
		end

		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

		for _, inputContext in not playerScripts and {} or playerScripts:GetChildren() do
			if not (inputContext:IsA("InputContext") and inputContext ~= dribble.Instance and inputContext.Enabled) then
				continue
			end

			for _, inputAction in inputContext:GetChildren() do
				if not (inputAction:IsA("InputAction") and inputAction.Enabled) then
					continue
				end

				for _, inputBinding in inputAction:GetChildren() do
					if inputBinding:IsA("InputBinding") and inputBinding.KeyCode == f then
						return false
					end
				end
			end
		end

		return true
	end

	dribble:Bind("TestPass", {
		Bindings = { f },
		Pressed = function()
			if fn and testPassFree() then
				fn()
			end
		end
	})

	dribble:Bind("DevPressDummies", {
		Bindings = { Enum.KeyCode.J },
		Pressed = function()
			remoteEvent2:FireServer("PressDummies")
		end
	})
	local v4 = now() -- inferred equivalent call
	RunService.PostSimulation:Connect(function()
		v4 = now() -- inferred equivalent call
	end)

	local count = 0
	local function control(instance)
		local maid = Trove.new()
		count += 1
		local v5 = "#" .. count
		local root = instance:WaitForChild("Root")
		local controllerManager = instance:WaitForChild("ControllerManager")
		local groundController = controllerManager:WaitForChild("GroundController")

		local v6 = { instance:WaitForChild("LeftFoot"), (instance:WaitForChild("RightFoot")) }

		local anim = MannequinClient.getAnimator(instance)

		while not anim and instance.Parent do
			task.wait()
			anim = MannequinClient.getAnimator(instance)
		end

		if not anim or LocalPlayer.Character ~= instance then
			return maid
		end

		local planner = nil

		local v7 = nil
		local v8 = -1e999
		local v9 = -1e999

		local v10 = -1e999
		local v11 = -1e999
		local v12 = -1e999
		local v13 = -1e999
		local v14 = -1
		local v15 = -1e999
		local v16 = -1e999
		local v17 = nil

		local v18 = {}

		local cfs = {}
		local v19 = nil
		local v20 = nil
		local v21 = -1e999

		local v22 = nil

		local v23 = nil
		local v24 = 0.25
		local v25 = -1e999
		local v26 = -1e999
		local v27 = -1e999

		local v28 = -1e999

		local function myId() -- 9 equivalent calls inferred from this helper
			return numberAttr(instance, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
		end

		local function start(p, flag: boolean, leg: number, p2)
			v19 = nil
			planner = p2 or TouchPlanner.new(p)
			v15 = p.t0

			if flag then
				planner.state = "Held"
				planner.hold = {
					leg = leg,
					point = p.p1,
					facing = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
				}
			end

			BallView.setLocal(p)
		end

		local function drop(flag: boolean) -- 4 equivalent calls inferred from this helper
			planner = nil
			v7 = nil
			v19 = nil
			BallView.setLocal(nil)

			if flag then
				v8 = now() -- inferred equivalent call
				v25 = v8 + 0.3
			end
		end

		local function release(pid: number, reason: string, pos: Vector3, vel: Vector3, p: number, p2: number?, vector3: Vector3?, p3: string?)
			route3:FireServer(pid, reason, pos, vel, p, p2, vector3, p3)
			v14 = pid
			local localRelease = BallView.localRelease

			if reason ~= "poke" then
				p2 = nil
			end

			localRelease(pid, pos, vel, p, vector3, nil, p2, reason == "pass")
			planner = nil
			v7 = nil
			v19 = nil

			if reason == "pass" then
				v9 = p
				v10 = p
				v25 = p + Rules.Pickup.KickLock
			else
				v8 = p

				if reason == "poke" then
					v25 = p + 0.3
				end
			end
		end

		maid:Connect(remoteEvent.OnClientEvent, function(p: number, p2: string?, p3: number?)
			if p3 then
				if planner and planner.seg.pid == p and v15 - 0.001 <= p3 then
					if isStudio then
						instance:SetAttribute("PickupDebug", string.format("%.2f not yours on the server", now()))
					end

					drop(false) -- inferred equivalent call
					v8 = now() -- inferred equivalent call
					v25 = v8 + 0.3
				end
			elseif v7 and v7.pid == p and not p2 then
				if isStudio then
					instance:SetAttribute("PickupDebug", string.format("%.2f refused by the server", now()))
				end

				drop(false) -- inferred equivalent call
				v11 = now() -- inferred equivalent call
			elseif planner and planner.seg.pid == p then
				local decoded = p2 and BallPath.decode(p2)

				if decoded then
					planner:setSegment(decoded)
					BallView.setLocal(decoded)
				else
					drop(false) -- inferred equivalent call
					v8 = now() -- inferred equivalent call
					v25 = v8 + 0.3
				end
			end
		end)

		maid:Connect(remoteEvent3.OnClientEvent, function(p: number)
			BallView.cancelRelease(p)
			local v29 = v22

			if v29 and v29.pid == p then
				v29.n = (v29.n or 1) - 1

				if v29.n <= 0 then
					v22 = nil
				end
			end
		end)

		fn = function()
			if planner then
				local v29 = flat(root.CFrame.LookVector) -- inferred equivalent call
				planner:queueRelease(v29.Unit * Rules.Release.TestPassSpeed)
			end
		end
		local v29 = {
			state = function()
				local ball = BallView.getBall()

				if planner and ball then
					return {
						planner = planner,
						seg = planner.seg,
						pid = planner.seg.pid,
						P = BallPath.params(ball),
						root = root
					}
				end

				return nil
			end,
			hold = function(p: number)
				v27 = p

				if planner then
					planner:holdTouches(p)
				end
			end,
			strike = function(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?, p: string?, p2: number): boolean
				if not planner then
					return false
				end

				local pid = planner.seg.pid
				route3:FireServer(pid, "pass", vector3, vector3_2, p2, nil, vector3_3, p)
				v14 = pid
				BallView.localRelease(pid, vector3, vector3_2, p2, vector3_3, nil, nil, true)
				planner = nil
				v7 = nil
				v19 = nil

				v9 = p2
				v10 = p2
				v25 = p2 + Rules.Pickup.KickLock

				return true
			end,
			holdFree = function(p: number)
				v26 = p
			end,
			strikeFree = function(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: string, p2: number): boolean
				local ball = BallView.getBall()
				local source = BallView.getSource()

				if planner or v7 or not ball then
					return false
				end

				if not (numberAttr(ball, Rules.ATTR_POSSESSOR) == 0 and (source == "free" or source == "released")) then -- inferred equivalent call
					return false
				end

				if GoalLine.tooLate(p2) then
					return false
				end

				local v29 = BallView.pendingPid() or numberAttr(ball, Rules.ATTR_POSSESSION_ID) -- inferred equivalent call

				BallView.localRelease(v29, vector3, vector3_2, p2, vector3_3, nil, nil, true)
				route4:FireServer(v29, vector3, vector3_2, p2, vector3_3, p)
				local v30 = now() -- inferred equivalent call
				v21 = v30
				v24 = 0.25
				v9 = v30
				v10 = p2
				v25 = v30 + Rules.Pickup.KickLock
				v26 = -1e999
				v20 = nil
				v17 = nil
				return true
			end
		}

		v3 = v29
		maid:Add(function()
			fn = nil

			if v3 == v29 then
				v3 = nil
			end

			if planner then
				planner = nil
				v7 = nil
				v19 = nil
				BallView.setLocal(nil)
			end
		end)

		local function putBack(instance2, p: number): boolean
			local decoded = BallSim.decode(instance2:GetAttribute(BallSim.ATTR))

			if not decoded or decoded.by ~= 0 or decoded.pid ~= p then
				return false
			end

			if decoded.n == 0 then
				return decoded.kind == "reset"
			end

			local v30 = v19 or root.Position
			return (decoded.kind == "check" or decoded.kind == "checkroll")
				and (decoded.vel.Magnitude < 1 or (decoded.pos - v30).Magnitude > Rules.Pickup.MaxSweep)
		end

		local function follow(ball, p: number)
			local v30 = numberAttr(ball, Rules.ATTR_POSSESSOR) -- inferred equivalent call
			local v31 = numberAttr(ball, Rules.ATTR_POSSESSION_ID) -- inferred equivalent call
			local v32 = myId() -- inferred equivalent call

			if planner then
				local pid = planner.seg.pid

				if pid < v31 or v31 == pid and v30 ~= v32 or v30 ~= 0 and v30 ~= v32 then
					local v35

					if pid < v31 and v30 == 0 then
						v35 = putBack(ball, v31)
					else
						v35 = false
					end

					planner = nil
					v7 = nil
					v19 = nil
					BallView.setLocal(nil)

					if not v35 then
						v8 = now() -- inferred equivalent call
						v25 = v8 + 0.3
					end
				elseif v31 == pid and v30 == v32 then
					v7 = nil
				end
			elseif v30 == v32 and v32 ~= 0 and v31 ~= v14 then
				local decoded = BallPath.decode(ball:GetAttribute(Rules.ATTR_PATH))

				if decoded and decoded.pid == v31 then
					v7 = nil
					start(decoded, decoded.kind == "Stop" or decoded.kind == "Hold", decoded.leg)
				end
			end

			local v35 = v7

			if v35 and not planner then
				if v35.pid <= v31 and v30 ~= v32 then
					v7 = nil
				elseif v < p - v35.at and v31 < v35.pid then
					v7 = nil
				end
			elseif v35 and v < p - v35.at and v31 < v35.pid then
				drop(false) -- inferred equivalent call
			end
		end

		local function characterById(p: number)
			for _, model in CollectionService:GetTagged("MannequinCharacter") do
				if model:IsA("Model") and numberAttr(model, Rules.ATTR_CHARACTER_ID) == p then -- inferred equivalent call
					return model
				end
			end

			return nil
		end

		local function isOpponent(instance2): boolean -- 3 equivalent calls inferred from this helper
			local team = instance:GetAttribute("Team")
			return instance2 ~= instance and (team == nil or instance2:GetAttribute("Team") ~= team)
		end

		local function blockedHere(vector3: Vector3) -- 2 equivalent calls inferred from this helper
			local _, _, v30 = BallView.freeSim()
			return Rules.blocked(v30, myId(), BallView.drawnTime(), vector3, BallView.groundBallY(vector3)) -- inferred equivalent call
		end

		local function legsMeet(model, vector3: Vector3, sample: Vector3, vector3_2: Vector3, p: number, pid: number)
			local bodyState = model:GetAttribute("BodyState")
			local root2 = model:FindFirstChild("Root")
			local v30

			if root2 and root2:IsA("BasePart") then
				v30 = flat(sample - root2.Position) -- inferred equivalent call
			else
				v30 = Vector3.new(0, 0, 0)
			end

			local v31 = not (v30.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v30.Unit

			local playerFromCharacter = Players:GetPlayerFromCharacter(model)

			if playerFromCharacter then
				local animator = MannequinClient.getAnimator(model)
				local visualOffset = animator and animator.visualOffset

				if
					typeof(visualOffset) == "Vector3" and visualOffset.Magnitude > 1.5
					or animator and PokeLegs.active(animator)
				then
					return nil, nil
				end
			end

			local v32 = pokeScatter(pid, numberAttr(model, Rules.ATTR_CHARACTER_ID)) -- inferred equivalent call
			local limbNames = Contacts.limbNames
			local v35

			if bodyState == nil then
				v35 = false
			else
				v35 = bodyState ~= "Animated"
			end

			for _, childName in limbNames(v35) do
				local part = model:FindFirstChild(childName)
				local v36 = part and v18[part]

				if not (part and part:IsA("BasePart") and v36 and (not playerFromCharacter or (part.Position - v36.Position).Magnitude <= p * 8)) then
					continue
				end

				local limb, v37 = Contacts.limb(v36, part.CFrame, part.Size, vector3, sample, vector3_2, p, v31, v32)

				if limb then
					return limb, v37
				end
			end

			return nil, nil
		end

		local function keepLimbs(vector3: Vector3?)
			local cframesByPart = {}

			for _, model in CollectionService:GetTagged("MannequinCharacter") do
				if not model:IsA("Model") or model ~= instance and not isOpponent(model) then -- inferred equivalent call
					continue
				end

				local root2 = model:FindFirstChild("Root")

				if not (model == instance or vector3 and root2 and root2:IsA("BasePart") and (root2.Position - vector3).Magnitude < 30) then
					continue
				end

				for _, childName in Rules.Poke.DownLimbs do
					local part = model:FindFirstChild(childName)

					if part and part:IsA("BasePart") then
						cframesByPart[part] = part.CFrame
					end
				end
			end

			for _, v30 in { false, true } do
				for _, childName in Contacts.bodyNames(v30) do
					local part = instance:FindFirstChild(childName)

					if part and part:IsA("BasePart") then
						cframesByPart[part] = part.CFrame
					end
				end
			end

			v18 = cframesByPart
			table.clear(cfs)
			local hulls = Contacts.hulls(instance)

			if hulls then
				for _, hull in hulls do
					cfs[hull.key] = hull.cf
				end
			end
		end

		local function bodyMeet(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number, flag: boolean, flag2: boolean)
			local v30 = flat(vector3_2 - root.Position) -- inferred equivalent call
			local v31 = not (v30.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v30.Unit

			local v32 = math.clamp(math.ceil((vector3_2 - vector3).Magnitude / 0.35), 4, 16)

			local pokeS = anim and anim.pokeS
			local v35 = pokeS and PokeLegs.reaching(anim) and (pokeS.K == 1 and "Left" or "Right") or nil
			local result = nil

			for _, childName in Contacts.bodyNames(flag) do
				local part = instance:FindFirstChild(childName)
				local prev = part and v18[part]

				if not (part and part:IsA("BasePart") and prev) then
					continue
				end

				local hitSize = Contacts.hitSize(part.Size, part)

				if v35 and (childName == v35 .. "Foot" or childName == v35 .. "Shin") then
					hitSize += Vector3.new(0.4, 0.4, 0.4)
				end

				local hitLift = Contacts.hitLift(part)
				local v37, v38 = Contacts.raise(part.CFrame, hitSize, hitLift)
				local sweep, at, v40, pv = Contacts.sweep(
					prev + Vector3.new(0, 1, 0) * (hitLift / 2),
					v37,
					v38,
					vector3,
					vector3_2,
					p,
					v32,
					v31
				)
				result = sweep
					and at
					and v40
					and pv
					and (vector3_3 - pv):Dot(v40) < -Rules.Body.MinSpeed
					and (not result or sweep < result.a)
					and {
						a = sweep,
						part = part,
						name = childName,
						prev = prev,
						at = at,
						n = v40,
						pv = pv
					}
					or result

				local lead = Contacts.lead(part, prev, part.CFrame, p)

				if not (lead.Magnitude > 0.001) then
					continue
				end

				for _, lead2 in v2 do
					local v43 = lead * lead2
					local sweep2, at2, v45, pv2 = Contacts.sweep(
						prev + Vector3.new(0, 1, 0) * (hitLift / 2) + v43,
						v37 + v43,
						v38,
						vector3,
						vector3_2,
						p,
						v32,
						v31
					)

					if not (sweep2 and at2 and v45 and pv2) then
						continue
					end

					if not ((vector3_3 - pv2):Dot(v45) < -Rules.Body.MinSpeed and (not result or sweep2 < result.a)) then
						continue
					end

					result = {
						a = sweep2,
						part = part,
						name = childName,
						prev = prev,
						at = at2,
						n = v45,
						pv = pv2,
						lead = lead2
					}
				end
			end

			local hulls = Contacts.hulls(instance)

			if hulls then
				for _, hull in hulls do
					local v36 = cfs[hull.key]

					if not v36 then
						continue
					end

					local sweep, at, v38, pv = Contacts.sweep(v36, hull.cf, hull.size, vector3, vector3_2, p, v32, v31)

					if not (sweep and at and v38 and pv) then
						continue
					end

					if not ((vector3_3 - pv):Dot(v38) < -Rules.Body.MinSpeed and (not result or sweep < result.a)) then
						continue
					end

					local nearestPart = Contacts.nearestPart(instance, Contacts.bodyNames(flag), at)
					local prev = nearestPart and v18[nearestPart]

					if nearestPart and prev then
						result = {
							a = sweep,
							part = nearestPart,
							name = nearestPart.Name,
							prev = prev,
							at = at,
							n = v38,
							pv = pv,
							hull = hull.key
						}
					end
				end
			end

			if result and flag2 and Rules.Body.ArmsGive[result.name] then
				result.as = Contacts.armGivesAs(instance, result.at)
				return result
			end

			if result and flag2 and Rules.Body.Arms[result.name] then
				local v36 = vector3_2 + vector3_3 * Rules.Body.ArmsClear
				local v37 = math.clamp(math.ceil((v36 - vector3).Magnitude / 0.35), 4, 16)

				for childName in Rules.Body.Control do
					local part = instance:FindFirstChild(childName)

					if
						part
						and part:IsA("BasePart")
						and Contacts.sweep(
							part.CFrame,
							part.CFrame,
							Contacts.hitSize(part.Size, part),
							vector3,
							v36,
							p,
							v37,
							v31
						)
					then
						result.as = childName
						return result
					end
				end
			end

			return result
		end

		local function pathContact(ball, p: number, p2: number, p3): boolean
			local pid = planner.seg.pid
			local sample, v30 = BallPath.sample(planner.seg, p, p3)
			local v31 = v19 or sample
			v19 = sample
			local obstacle, v32 = Contacts.obstacle(v31, sample, v30, { ball })

			if obstacle then
				route3:FireServer(pid, "hit", obstacle, v32, p, nil, nil, nil)
				v14 = pid
				BallView.localRelease(pid, obstacle, v32, p, nil, nil, nil, false)
				planner = nil
				v7 = nil
				v19 = nil

				v8 = p

				return true
			elseif Contacts.crossedGoalMouth(v31, sample) or Contacts.outThroughNet(v31, sample) then
				route3:FireServer(pid, "line", sample, v30, p, nil, nil, nil)
				v14 = pid
				BallView.localRelease(pid, sample, v30, p, nil, nil, nil, false)
				planner = nil
				v7 = nil
				v19 = nil

				v8 = p

				return true
			else
				for _, model in CollectionService:GetTagged("MannequinCharacter") do
					if not (model:IsA("Model") and isOpponent(model)) then -- inferred equivalent call
						continue
					end

					local root2 = model:FindFirstChild("Root")

					if not (root2 and root2:IsA("BasePart") and flat(root2.Position - sample).Magnitude < Rules.Poke.Range) then -- inferred equivalent call
						continue
					end

					local v35, v36 = legsMeet(model, v31, sample, v30, p2, pid)

					if v35 and v36 then
						local v37 = numberAttr(model, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
						route3:FireServer(pid, "poke", v36, v35, p, v37, nil, nil)
						v14 = pid
						BallView.localRelease(pid, v36, v35, p, nil, nil, v37, false)
						planner = nil
						v7 = nil
						v19 = nil

						v8 = p

						v25 = p + 0.3

						return true
					end
				end

				return false
			end
		end

		local function canControl(instance2, data, vector: Vector3, p: number)
			local v30 = Rules.Body.Control[data.as or data.name]

			if not v30 then
				return false
			end

			if
				p - v8 < Rules.Pickup.LostLock
				or p - v9 < Rules.Pickup.KickLock
				or BallView.drawnTime() - v10 < Rules.Pickup.KickLock
				or p - v11 < Rules.Pickup.RetryAfter
			then
				return false
			end

			if
				numberAttr(instance2, Rules.ATTR_RELEASED_BY) == myId() -- inferred equivalent call
				and p - numberAttr(instance2, Rules.ATTR_RELEASED_AT) < Rules.Pickup.KickLock -- inferred equivalent call
				and p - v12 > 1
			then
				return false
			end

			if p - v28 < Rules.Block.Lock then
				return false
			end

			if blockedHere(data.at) then -- inferred equivalent call
				return false
			end

			local activeController = controllerManager.ActiveController

			if activeController == nil or activeController.Name == "BodyIdleController" then
				return false
			end

			return Rules.takeable(vector, root.AssemblyLinearVelocity, v30)
		end

		local function ownCushion(lastTouchTime: number): boolean -- 1 equivalent call inferred from this helper
			if lastTouchTime - v13 >= Rules.Pickup.CushionTime then
				return false
			end

			if BallView.getSource() == "released" then
				return true
			end

			local _, _, v30 = BallView.freeSim()

			if v30 == nil then
				return false
			elseif v30.by == myId() then -- inferred equivalent call
				return v30.kind == "body"
			else
				return false
			end
		end

		local function tryKnock(ball, p: number, p2: number)
			local v30 = v22

			if v30 then
				if numberAttr(ball, Rules.ATTR_POSSESSION_ID) == v30.pid then -- inferred equivalent call
					if v30 and v30.untilT <= p then
						v22 = nil
					end
				else
					v22 = nil

					if numberAttr(ball, Rules.ATTR_RELEASED_BY) == myId() then -- inferred equivalent call
						v9 = p
						v10 = BallView.drawnTime()
					end
				end
			elseif v30 and v30.untilT <= p then
				v22 = nil
			end

			local freeState, vector = BallView.freeState()
			local v31 = v20
			v20 = freeState

			if freeState and v31 and (freeState - v31).Magnitude > Rules.Pickup.MaxSweep then
				v31 = nil
			end

			if BallView.blendAhead(0).Magnitude > Rules.Pickup.MaxGlide then
				v20 = nil
				return
			end

			local source = BallView.getSource()

			if BallView.guessing() then
				v20 = nil
				return
			end

			local v32

			if v23 == nil or not (p - v21 < 1) then
				v32 = false
			elseif numberAttr(ball, Rules.ATTR_POSSESSION_ID) == v23 and anim ~= nil then -- inferred equivalent call
				v32 = PokeLegs.active(anim)
			else
				v32 = false
			end

			if
				not freeState
				or not v31
				or p < v26
				or p - v21 < v24 and not v32
				or source == "local"
				or source == "hold"
			then
				return
			end

			local v35 = p < v25
			local v36 = numberAttr(ball, Rules.ATTR_POSSESSOR) -- inferred equivalent call
			local v37 = numberAttr(ball, Rules.ATTR_POSSESSION_ID) -- inferred equivalent call

			if v36 == myId() and v37 ~= v14 then -- inferred equivalent call
				return
			end

			local pid, attribute, attribute2, attribute3, bodyState, v39, v40, v41, v42, v43, v44, v45, v46, v47, by, attribute4, v48, at, v49, v50, v51, blocked, attribute5, v52, v53, v54, v55, v56, v57, v58, attribute6, gravity, controlSoft, magnitude, v59, v60, position, v61, assemblyLinearVelocity, v62, movingDirection, v63, baseMoveSpeed, turn, bodyAt, v64, at2, knock, prev, cframe, n, v65, attribute7, v66, attribute8, attribute9, v67, tackleBoost, v68, lookVector, v69, angles, attribute10, v70, v71, v72, v73, v74, _, _, _, _

			-- [DEDUP] synthesized from 3 duplicated terminal regions
			local function deduplicatedTail()
				local v75, attribute11, v76, v77

				if v64 and at2 then
					v75 = BallView.drawnTime()

					if v64.Magnitude > Rules.Report.MaxSpeed then
						v64 = v64.Unit * Rules.Report.MaxSpeed
					end

					if v48 and v48.Magnitude > Rules.Body.MaxSpin then
						v48 = v48.Unit * Rules.Body.MaxSpin
					end

					if v36 == 0 then
						BallView.localRelease(pid, at2, v64, v75, v48, true)

						if v48 then
							route4:FireServer(pid, at2, v64, v75, v48, "body")
						else
							route4:FireServer(pid, at2, v64, v75)
						end
					else
						attribute11 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

						if v36 == (type(attribute11) ~= "number" and 0 or attribute11) or v48 then
							BallView.localRelease(pid, at2, v64, v75, v48, true)

							if v48 then
								route4:FireServer(pid, at2, v64, v75, v48, "body")
							else
								route4:FireServer(pid, at2, v64, v75)
							end
						else
							v76 = (not v22 or v22.pid ~= pid) and 0 or v22.n
							v22 = {
								pid = pid,
								untilT = p + 1,
								n = v76 + 1
							}

							if anim == nil or not PokeLegs.active(anim) then
								v77 = pid
							end

							v23 = v77
							route4:FireServer(pid, at2, v64, v75)
						end
					end

					v21 = p

					if v52 then
						v28 = p
					end

					if v48 then
						v12 = p
						v24 = Rules.Body.Gap
					else
						v9 = p
						v10 = v75
						v24 = 0.25
					end

					if isStudio then
						instance:SetAttribute(
							"ContactDebug",
							string.format(
								"%.2f %s %s%s %.1f",
								p,
								v43.name,
								v53 and "cushion" or v54 and "parry" or v48 and "bounce" or "knock",
								v52 and " (blocked)" or "",
								(vector - v43.pv).Magnitude
							) .. (not v43.hull and "" or " hull " .. v43.hull)
						)
					end

					v20 = nil
				end
			end

			if v36 == 0 then
				if v36 == 0 then
					pid = BallView.pendingPid()

					if not pid then
						attribute = ball:GetAttribute(Rules.ATTR_POSSESSION_ID)
						pid = type(attribute) ~= "number" and 0 or attribute
					end
				else
					attribute2 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

					if v36 == (type(attribute2) ~= "number" and 0 or attribute2) then
						pid = BallView.pendingPid()

						if not pid then
							attribute = ball:GetAttribute(Rules.ATTR_POSSESSION_ID)
							pid = type(attribute) ~= "number" and 0 or attribute
						end
					else
						pid = v37
					end
				end

				if v22 and v36 ~= 0 then
					attribute3 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

					if v36 ~= (type(attribute3) ~= "number" and 0 or attribute3) and v22.pid == v37 and not v32 then
						return
					end
				end

				bodyState = instance:GetAttribute("BodyState")

				if bodyState == nil then
					v39 = false
				else
					v39 = bodyState ~= "Animated"
				end

				v40 = bodyMeet
				v41 = freeState + vector * p2

				if v36 == 0 then
					v42 = not (v39 or v35)
				else
					v42 = false
				end

				v43 = v40(v31, v41, vector, p2, v39, v42)

				if not v43 or v35 and vector:Dot(v43.n) > -4 then
					return
				end

				if not v39 then
					if p - v13 >= Rules.Pickup.CushionTime then
						v44 = false
					elseif BallView.getSource() == "released" then
						v44 = true
					else
						v45, v46, v47 = BallView.freeSim()

						if v47 == nil then
							v44 = false
						else
							by = v47.by
							attribute4 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

							if by == (type(attribute4) ~= "number" and 0 or attribute4) then
								v44 = v47.kind == "body"
							else
								v44 = false
							end
						end
					end

					if
						v44
						and not table.find(Contacts.limbNames(false), v43.name)
						and (vector - v43.pv):Dot(v43.n) > -20
					then
						return
					end
				end

				if GoalLine.tooLate(BallView.drawnTime()) then
					return
				end

				if
					v36 == 0
					and DribbleClient.keeperJumpCatch
					and DribbleClient.keeperJumpCatch(ball, v43.name, v43.at, vector)
				then
					return
				end

				v48 = nil

				if v36 == 0 then
					at = v43.at
					v49, v50, v51 = BallView.freeSim()
					blocked = Rules.blocked
					attribute5 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
					v52 = blocked(
						v51,
						type(attribute5) ~= "number" and 0 or attribute5,
						BallView.drawnTime(),
						at,
						BallView.groundBallY(at)
					)
				else
					v52 = false
				end

				if v36 == 0 then
					v53 = not v39 and not PokeLegs.reaching(anim) and canControl(ball, v43, vector, p)
				else
					v53 = false
				end

				v54 = nil

				if not v53 then
					if v36 == 0 then
						v56, v57, v58 = BallView.freeSim()

						if v36 == 0 then
							v54, v55 = KeeperHands.parry(
								instance,
								v43.name,
								v43.at,
								vector,
								not v56 and Vector3.new(0, 0, 0) or v56.spin,
								v43.n,
								v43.pv,
								v58
							)
						else
							v54, v55 = KeeperHands.parry(
								instance,
								v43.name,
								v43.at,
								vector,
								Vector3.new(0, 0, 0),
								v43.n,
								v43.pv,
								nil
							)
						end
					else
						attribute6 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

						if v36 ~= (type(attribute6) ~= "number" and 0 or attribute6) and bodyState == "Diving" then
							v56, v57, v58 = BallView.freeSim()

							if v36 == 0 then
								v54, v55 = KeeperHands.parry(
									instance,
									v43.name,
									v43.at,
									vector,
									not v56 and Vector3.new(0, 0, 0) or v56.spin,
									v43.n,
									v43.pv,
									v58
								)
							else
								v54, v55 = KeeperHands.parry(
									instance,
									v43.name,
									v43.at,
									vector,
									Vector3.new(0, 0, 0),
									v43.n,
									v43.pv,
									nil
								)
							end
						end
					end
				end

				if v53 then
					gravity = ball:GetAttribute("Gravity")
					controlSoft = Rules.Body.ControlSoft

					magnitude = (vector - root.AssemblyLinearVelocity).Magnitude
					v59 = Rules.Body.Control[v43.as or v43.name]

					if v59 < magnitude then
						v59 = Rules.Pickup.PassRelSpeed
					end

					v60 = (magnitude / v59 - controlSoft) / (1 - controlSoft)

					position = root.Position
					v61 = flat(position) -- inferred equivalent call
					assemblyLinearVelocity = root.AssemblyLinearVelocity
					v62 = flat(assemblyLinearVelocity) -- inferred equivalent call
					movingDirection = controllerManager.MovingDirection
					v63 = flat(movingDirection) -- inferred equivalent call
					baseMoveSpeed = controllerManager.BaseMoveSpeed

					if GameCamera.isLocked() then
						turn = nil
					else
						turn = Rules.Turn
					end

					bodyAt = function(p3: number)
						local v76 = Motion.trajectory(
							v61,
							v62,
							v63 * baseMoveSpeed,
							baseMoveSpeed,
							groundController.AccelerationTime,
							groundController.DecelerationTime,
							p3,
							turn
						)
						return Motion.at(v76, p3)
					end

					v64 = Contacts.cushion(
						v43.at,
						vector,
						v43.n,
						root.AssemblyLinearVelocity,
						root.Position,
						bodyAt,
						BallView.groundBallY(v43.at),
						(type(gravity) ~= "number" or not (gravity > 0)) and 46 or gravity,
						v60
					)
					at2 = v43.at
					v48 = Vector3.new(0, 0, 0)
					v13 = p
				elseif v54 then
					at2 = v43.at
					v64 = v54
					v48 = v55 or Vector3.new(0, 0, 0)
				else
					if table.find(Contacts.limbNames(v39), v43.name) then
						knock = Contacts.knock
						prev = v43.prev
						cframe = v43.part.CFrame
						n = v43.n

						if v36 == 0 then
							v65 = math.random() * 2 - 1
						else
							attribute7 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
							v66 = type(attribute7) ~= "number" and 0 or attribute7

							v65 = pokeScatter(v37, v66) -- inferred equivalent call
						end

						v64 = knock(prev, cframe, p2, n, vector, v65)

						if v36 ~= 0 then
							attribute8 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

							if
								v36 ~= (type(attribute8) ~= "number" and 0 or attribute8)
								and PokeLegs.active(anim)
								and PokeLegs.firstTouch(anim) == nil
							then
								attribute9 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
								v67 = type(attribute9) ~= "number" and 0 or attribute9

								tackleBoost = Rules.Poke.TackleBoost
								v68 = tackleBoost[1] + (tackleBoost[2] - tackleBoost[1]) * ((v37 * 15485863 + v67 * 32452843) % 1000 / 999)

								lookVector = root.CFrame.LookVector
								v69 = flat(lookVector) -- inferred equivalent call

								if v69.Magnitude > 0.001 then
									angles = CFrame.Angles
									attribute10 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
									v70 = type(attribute10) ~= "number" and 0 or attribute10

									v71 = angles(0, pokeSpread(v37, v70), 0):VectorToWorldSpace(v69.Unit) -- inferred equivalent call
									v72 = flat(v64).Magnitude * v68 -- inferred equivalent call
									v64 = Vector3.new(v71.X * v72, v64.Y, v71.Z * v72)
								else
									v64 = Vector3.new(v64.X * v68, v64.Y, v64.Z * v68)
								end
							end
						end
					else
						v73 = BallView.freeSim()

						if v39 or not Rules.Body.ArmsGive[v43.name] then
							v74 = KeeperHands.jumpPv(instance, v43.pv)
						else
							v74 = root.AssemblyLinearVelocity
						end

						v64, v48 = Contacts.bounce(vector, not v73 and Vector3.new(0, 0, 0) or v73.spin, v43.n, v74)
					end

					at2 = v43.at
				end

				return deduplicatedTail()
			elseif v36 == myId() then -- inferred equivalent call
				if v36 == 0 then
					pid = BallView.pendingPid()

					if not pid then
						attribute = ball:GetAttribute(Rules.ATTR_POSSESSION_ID)
						pid = type(attribute) ~= "number" and 0 or attribute
					end
				else
					attribute2 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

					if v36 == (type(attribute2) ~= "number" and 0 or attribute2) then
						pid = BallView.pendingPid()

						if not pid then
							attribute = ball:GetAttribute(Rules.ATTR_POSSESSION_ID)
							pid = type(attribute) ~= "number" and 0 or attribute
						end
					else
						pid = v37
					end
				end

				if v22 and v36 ~= 0 then
					attribute3 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

					if v36 ~= (type(attribute3) ~= "number" and 0 or attribute3) and v22.pid == v37 and not v32 then
						return
					end
				end

				bodyState = instance:GetAttribute("BodyState")

				if bodyState == nil then
					v39 = false
				else
					v39 = bodyState ~= "Animated"
				end

				v40 = bodyMeet
				v41 = freeState + vector * p2

				if v36 == 0 then
					v42 = not (v39 or v35)
				else
					v42 = false
				end

				v43 = v40(v31, v41, vector, p2, v39, v42)

				if not v43 or v35 and vector:Dot(v43.n) > -4 then
					return
				end

				if not v39 then
					if p - v13 >= Rules.Pickup.CushionTime then
						v44 = false
					elseif BallView.getSource() == "released" then
						v44 = true
					else
						v45, v46, v47 = BallView.freeSim()

						if v47 == nil then
							v44 = false
						else
							by = v47.by
							attribute4 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

							if by == (type(attribute4) ~= "number" and 0 or attribute4) then
								v44 = v47.kind == "body"
							else
								v44 = false
							end
						end
					end

					if
						v44
						and not table.find(Contacts.limbNames(false), v43.name)
						and (vector - v43.pv):Dot(v43.n) > -20
					then
						return
					end
				end

				if GoalLine.tooLate(BallView.drawnTime()) then
					return
				end

				if
					v36 == 0
					and DribbleClient.keeperJumpCatch
					and DribbleClient.keeperJumpCatch(ball, v43.name, v43.at, vector)
				then
					return
				end

				v48 = nil

				if v36 == 0 then
					at = v43.at
					v49, v50, v51 = BallView.freeSim()
					blocked = Rules.blocked
					attribute5 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
					v52 = blocked(
						v51,
						type(attribute5) ~= "number" and 0 or attribute5,
						BallView.drawnTime(),
						at,
						BallView.groundBallY(at)
					)
				else
					v52 = false
				end

				if v36 == 0 then
					v53 = not v39 and not PokeLegs.reaching(anim) and canControl(ball, v43, vector, p)
				else
					v53 = false
				end

				v54 = nil

				if not v53 then
					if v36 == 0 then
						v56, v57, v58 = BallView.freeSim()

						if v36 == 0 then
							v54, v55 = KeeperHands.parry(
								instance,
								v43.name,
								v43.at,
								vector,
								not v56 and Vector3.new(0, 0, 0) or v56.spin,
								v43.n,
								v43.pv,
								v58
							)
						else
							v54, v55 = KeeperHands.parry(
								instance,
								v43.name,
								v43.at,
								vector,
								Vector3.new(0, 0, 0),
								v43.n,
								v43.pv,
								nil
							)
						end
					else
						attribute6 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

						if v36 ~= (type(attribute6) ~= "number" and 0 or attribute6) and bodyState == "Diving" then
							v56, v57, v58 = BallView.freeSim()

							if v36 == 0 then
								v54, v55 = KeeperHands.parry(
									instance,
									v43.name,
									v43.at,
									vector,
									not v56 and Vector3.new(0, 0, 0) or v56.spin,
									v43.n,
									v43.pv,
									v58
								)
							else
								v54, v55 = KeeperHands.parry(
									instance,
									v43.name,
									v43.at,
									vector,
									Vector3.new(0, 0, 0),
									v43.n,
									v43.pv,
									nil
								)
							end
						end
					end
				end

				if v53 then
					gravity = ball:GetAttribute("Gravity")
					controlSoft = Rules.Body.ControlSoft

					magnitude = (vector - root.AssemblyLinearVelocity).Magnitude
					v59 = Rules.Body.Control[v43.as or v43.name]

					if v59 < magnitude then
						v59 = Rules.Pickup.PassRelSpeed
					end

					v60 = (magnitude / v59 - controlSoft) / (1 - controlSoft)

					position = root.Position
					v61 = flat(position) -- inferred equivalent call
					assemblyLinearVelocity = root.AssemblyLinearVelocity
					v62 = flat(assemblyLinearVelocity) -- inferred equivalent call
					movingDirection = controllerManager.MovingDirection
					v63 = flat(movingDirection) -- inferred equivalent call
					baseMoveSpeed = controllerManager.BaseMoveSpeed

					if GameCamera.isLocked() then
						turn = nil
					else
						turn = Rules.Turn
					end

					bodyAt = function(p3: number)
						local v76 = Motion.trajectory(
							v61,
							v62,
							v63 * baseMoveSpeed,
							baseMoveSpeed,
							groundController.AccelerationTime,
							groundController.DecelerationTime,
							p3,
							turn
						)
						return Motion.at(v76, p3)
					end

					v64 = Contacts.cushion(
						v43.at,
						vector,
						v43.n,
						root.AssemblyLinearVelocity,
						root.Position,
						bodyAt,
						BallView.groundBallY(v43.at),
						(type(gravity) ~= "number" or not (gravity > 0)) and 46 or gravity,
						v60
					)
					at2 = v43.at
					v48 = Vector3.new(0, 0, 0)
					v13 = p
				elseif v54 then
					at2 = v43.at
					v64 = v54
					v48 = v55 or Vector3.new(0, 0, 0)
				else
					if table.find(Contacts.limbNames(v39), v43.name) then
						knock = Contacts.knock
						prev = v43.prev
						cframe = v43.part.CFrame
						n = v43.n

						if v36 == 0 then
							v65 = math.random() * 2 - 1
						else
							attribute7 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
							v66 = type(attribute7) ~= "number" and 0 or attribute7

							v65 = pokeScatter(v37, v66) -- inferred equivalent call
						end

						v64 = knock(prev, cframe, p2, n, vector, v65)

						if v36 ~= 0 then
							attribute8 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

							if
								v36 ~= (type(attribute8) ~= "number" and 0 or attribute8)
								and PokeLegs.active(anim)
								and PokeLegs.firstTouch(anim) == nil
							then
								attribute9 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
								v67 = type(attribute9) ~= "number" and 0 or attribute9

								tackleBoost = Rules.Poke.TackleBoost
								v68 = tackleBoost[1] + (tackleBoost[2] - tackleBoost[1]) * ((v37 * 15485863 + v67 * 32452843) % 1000 / 999)

								lookVector = root.CFrame.LookVector
								v69 = flat(lookVector) -- inferred equivalent call

								if v69.Magnitude > 0.001 then
									angles = CFrame.Angles
									attribute10 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
									v70 = type(attribute10) ~= "number" and 0 or attribute10

									v71 = angles(0, pokeSpread(v37, v70), 0):VectorToWorldSpace(v69.Unit) -- inferred equivalent call
									v72 = flat(v64).Magnitude * v68 -- inferred equivalent call
									v64 = Vector3.new(v71.X * v72, v64.Y, v71.Z * v72)
								else
									v64 = Vector3.new(v64.X * v68, v64.Y, v64.Z * v68)
								end
							end
						end
					else
						v73 = BallView.freeSim()

						if v39 or not Rules.Body.ArmsGive[v43.name] then
							v74 = KeeperHands.jumpPv(instance, v43.pv)
						else
							v74 = root.AssemblyLinearVelocity
						end

						v64, v48 = Contacts.bounce(vector, not v73 and Vector3.new(0, 0, 0) or v73.spin, v43.n, v74)
					end

					at2 = v43.at
				end

				return deduplicatedTail()
			else
				local v75 = characterById(v36)

				if v75 and isOpponent(v75) then -- inferred equivalent call
					local root2 = v75:FindFirstChild("Root")
					local animator = MannequinClient.getAnimator(v75)
					local visualOffset = animator and animator.visualOffset

					if
						root2
						and root2:IsA("BasePart")
						and flat(freeState - (root2.Position + (typeof(visualOffset) ~= "Vector3" and Vector3.new(0, 0, 0) or visualOffset))).Magnitude > 7 -- inferred equivalent call
					then
						return
					end

					if v36 == 0 then
						pid = BallView.pendingPid()

						if not pid then
							attribute = ball:GetAttribute(Rules.ATTR_POSSESSION_ID)
							pid = type(attribute) ~= "number" and 0 or attribute
						end
					else
						attribute2 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

						if v36 == (type(attribute2) ~= "number" and 0 or attribute2) then
							pid = BallView.pendingPid()

							if not pid then
								attribute = ball:GetAttribute(Rules.ATTR_POSSESSION_ID)
								pid = type(attribute) ~= "number" and 0 or attribute
							end
						else
							pid = v37
						end
					end

					if v22 and v36 ~= 0 then
						attribute3 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

						if v36 ~= (type(attribute3) ~= "number" and 0 or attribute3) and v22.pid == v37 and not v32 then
							return
						end
					end

					bodyState = instance:GetAttribute("BodyState")

					if bodyState == nil then
						v39 = false
					else
						v39 = bodyState ~= "Animated"
					end

					v40 = bodyMeet
					v41 = freeState + vector * p2

					if v36 == 0 then
						v42 = not (v39 or v35)
					else
						v42 = false
					end

					v43 = v40(v31, v41, vector, p2, v39, v42)

					if not v43 or v35 and vector:Dot(v43.n) > -4 then
						return
					end

					if not v39 then
						if p - v13 >= Rules.Pickup.CushionTime then
							v44 = false
						elseif BallView.getSource() == "released" then
							v44 = true
						else
							v45, v46, v47 = BallView.freeSim()

							if v47 == nil then
								v44 = false
							else
								by = v47.by
								attribute4 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

								if by == (type(attribute4) ~= "number" and 0 or attribute4) then
									v44 = v47.kind == "body"
								else
									v44 = false
								end
							end
						end

						if
							v44
							and not table.find(Contacts.limbNames(false), v43.name)
							and (vector - v43.pv):Dot(v43.n) > -20
						then
							return
						end
					end

					if GoalLine.tooLate(BallView.drawnTime()) then
						return
					end

					if
						v36 == 0
						and DribbleClient.keeperJumpCatch
						and DribbleClient.keeperJumpCatch(ball, v43.name, v43.at, vector)
					then
						return
					end

					v48 = nil

					if v36 == 0 then
						at = v43.at
						v49, v50, v51 = BallView.freeSim()
						blocked = Rules.blocked
						attribute5 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
						v52 = blocked(
							v51,
							type(attribute5) ~= "number" and 0 or attribute5,
							BallView.drawnTime(),
							at,
							BallView.groundBallY(at)
						)
					else
						v52 = false
					end

					if v36 == 0 then
						v53 = not v39 and not PokeLegs.reaching(anim) and canControl(ball, v43, vector, p)
					else
						v53 = false
					end

					v54 = nil

					if not v53 then
						if v36 == 0 then
							v56, v57, v58 = BallView.freeSim()

							if v36 == 0 then
								v54, v55 = KeeperHands.parry(
									instance,
									v43.name,
									v43.at,
									vector,
									not v56 and Vector3.new(0, 0, 0) or v56.spin,
									v43.n,
									v43.pv,
									v58
								)
							else
								v54, v55 = KeeperHands.parry(
									instance,
									v43.name,
									v43.at,
									vector,
									Vector3.new(0, 0, 0),
									v43.n,
									v43.pv,
									nil
								)
							end
						else
							attribute6 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

							if v36 ~= (type(attribute6) ~= "number" and 0 or attribute6) and bodyState == "Diving" then
								v56, v57, v58 = BallView.freeSim()

								if v36 == 0 then
									v54, v55 = KeeperHands.parry(
										instance,
										v43.name,
										v43.at,
										vector,
										not v56 and Vector3.new(0, 0, 0) or v56.spin,
										v43.n,
										v43.pv,
										v58
									)
								else
									v54, v55 = KeeperHands.parry(
										instance,
										v43.name,
										v43.at,
										vector,
										Vector3.new(0, 0, 0),
										v43.n,
										v43.pv,
										nil
									)
								end
							end
						end
					end

					if v53 then
						gravity = ball:GetAttribute("Gravity")
						controlSoft = Rules.Body.ControlSoft

						magnitude = (vector - root.AssemblyLinearVelocity).Magnitude
						v59 = Rules.Body.Control[v43.as or v43.name]

						if v59 < magnitude then
							v59 = Rules.Pickup.PassRelSpeed
						end

						v60 = (magnitude / v59 - controlSoft) / (1 - controlSoft)

						position = root.Position
						v61 = flat(position) -- inferred equivalent call
						assemblyLinearVelocity = root.AssemblyLinearVelocity
						v62 = flat(assemblyLinearVelocity) -- inferred equivalent call
						movingDirection = controllerManager.MovingDirection
						v63 = flat(movingDirection) -- inferred equivalent call
						baseMoveSpeed = controllerManager.BaseMoveSpeed

						if GameCamera.isLocked() then
							turn = nil
						else
							turn = Rules.Turn
						end

						bodyAt = function(p3: number)
							local v76 = Motion.trajectory(
								v61,
								v62,
								v63 * baseMoveSpeed,
								baseMoveSpeed,
								groundController.AccelerationTime,
								groundController.DecelerationTime,
								p3,
								turn
							)
							return Motion.at(v76, p3)
						end

						v64 = Contacts.cushion(
							v43.at,
							vector,
							v43.n,
							root.AssemblyLinearVelocity,
							root.Position,
							bodyAt,
							BallView.groundBallY(v43.at),
							(type(gravity) ~= "number" or not (gravity > 0)) and 46 or gravity,
							v60
						)
						at2 = v43.at
						v48 = Vector3.new(0, 0, 0)
						v13 = p
					elseif v54 then
						at2 = v43.at
						v64 = v54
						v48 = v55 or Vector3.new(0, 0, 0)
					else
						if table.find(Contacts.limbNames(v39), v43.name) then
							knock = Contacts.knock
							prev = v43.prev
							cframe = v43.part.CFrame
							n = v43.n

							if v36 == 0 then
								v65 = math.random() * 2 - 1
							else
								attribute7 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
								v66 = type(attribute7) ~= "number" and 0 or attribute7

								v65 = pokeScatter(v37, v66) -- inferred equivalent call
							end

							v64 = knock(prev, cframe, p2, n, vector, v65)

							if v36 ~= 0 then
								attribute8 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)

								if
									v36 ~= (type(attribute8) ~= "number" and 0 or attribute8)
									and PokeLegs.active(anim)
									and PokeLegs.firstTouch(anim) == nil
								then
									attribute9 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
									v67 = type(attribute9) ~= "number" and 0 or attribute9

									tackleBoost = Rules.Poke.TackleBoost
									v68 = tackleBoost[1] + (tackleBoost[2] - tackleBoost[1]) * ((v37 * 15485863 + v67 * 32452843) % 1000 / 999)

									lookVector = root.CFrame.LookVector
									v69 = flat(lookVector) -- inferred equivalent call

									if v69.Magnitude > 0.001 then
										angles = CFrame.Angles
										attribute10 = instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
										v70 = type(attribute10) ~= "number" and 0 or attribute10

										v71 = angles(0, pokeSpread(v37, v70), 0):VectorToWorldSpace(v69.Unit) -- inferred equivalent call
										v72 = flat(v64).Magnitude * v68 -- inferred equivalent call
										v64 = Vector3.new(v71.X * v72, v64.Y, v71.Z * v72)
									else
										v64 = Vector3.new(v64.X * v68, v64.Y, v64.Z * v68)
									end
								end
							end
						else
							v73 = BallView.freeSim()

							if v39 or not Rules.Body.ArmsGive[v43.name] then
								v74 = KeeperHands.jumpPv(instance, v43.pv)
							else
								v74 = root.AssemblyLinearVelocity
							end

							v64, v48 = Contacts.bounce(vector, not v73 and Vector3.new(0, 0, 0) or v73.spin, v43.n, v74)
						end

						at2 = v43.at
					end

					return deduplicatedTail()
				end
			end
		end

		local function opponents()
			local team = instance:GetAttribute("Team")
			local result = {}

			for _, model in CollectionService:GetTagged("MannequinCharacter") do
				if not (model ~= instance and model:IsA("Model") and (team == nil or model:GetAttribute("Team") ~= team)) then
					continue
				end

				local root2 = model:FindFirstChild("Root")

				if not (root2 and root2:IsA("BasePart") and flat(root2.Position - root.Position).Magnitude < 20) then -- inferred equivalent call
					continue
				end

				table.insert(result, flat(root2.Position)) -- inferred equivalent call
			end

			return result
		end

		local function firstTouchCtx(instance2, lastTouchTime: number, p: number, sprint: boolean)
			local vel = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
			local locked = GameCamera.isLocked()
			local v30 = flat(workspace.CurrentCamera.CFrame.LookVector) -- inferred equivalent call
			local v31 = anim.phase

			if anim.gaitActive then
				v31 = (anim.phase + anim.freq * p) % 1
			end

			local v32 = math.clamp(lastTouchTime - v4, 0, 1 / 30)
			local v36 = {
				now = lastTouchTime,
				pos = flat(root.Position + vel * v32), -- inferred equivalent call
				vel = vel,
				facing = flat(root.CFrame.LookVector).Unit, -- inferred equivalent call
				input = flat(controllerManager.MovingDirection), -- inferred equivalent call
				sprint = sprint,
				locked = locked,
				view = 0,
				topSpeed = 0,
				accelTime = 0,
				decelTime = 0,
				gait = 0,
				tuning = 0,
				P = 0,
				opponents = 0,
				stride = 0,
				turnSpeed = 0,
				turn = 0
			}
			local view

			if locked and v30.Magnitude > 0.001 then
				view = v30.Unit
			end

			v36.view = view
			v36.topSpeed = controllerManager.BaseMoveSpeed * Rules.Move.SpeedFactor
			v36.accelTime = groundController.AccelerationTime
			v36.decelTime = groundController.DecelerationTime
			v36.gait = {
				active = anim.gaitActive,
				phase = v31,
				freq = anim.freq,
				beta = anim.beta,
				legs = anim.legs
			}
			v36.tuning = Tuning
			v36.P = BallPath.params(instance2)
			v36.opponents = opponents()
			v36.stride = v31
			v36.turnSpeed = controllerManager.BaseTurnSpeed
			local turn

			if not locked then
				turn = Rules.BallTurn
			end

			v36.turn = turn
			return v36
		end

		local function tryPickup(ball, lastTouchTime: number, p: number)
			local freeState, v30 = BallView.freeState()
			local v31 = v17
			v17 = freeState

			if not freeState then
				return
			end

			if v31 and (freeState - v31).Magnitude > Rules.Pickup.MaxSweep then
				v31 = nil
			end

			if BallView.blendAhead(0).Magnitude > Rules.Pickup.TakeGlide then
				v17 = nil
				return
			end

			local function no(p2: string)
				if isStudio and (freeState - root.Position).Magnitude < 6 then
					instance:SetAttribute("PickupDebug", string.format("%.2f %s", lastTouchTime, p2))
				end
			end

			if
				lastTouchTime - v8 < Rules.Pickup.LostLock
				or lastTouchTime - v9 < Rules.Pickup.KickLock
				or BallView.drawnTime() - v10 < Rules.Pickup.KickLock
				or lastTouchTime - v11 < Rules.Pickup.RetryAfter
			then
				return no("lock")
			end

			if lastTouchTime < v26 then
				return no("first-time kick coming")
			end

			local mayPickup = DribbleClient.mayPickup

			if mayPickup and not mayPickup() then
				return no("struck first time only")
			end

			if lastTouchTime - v28 < Rules.Block.Lock then
				return no("a close kick in the air just came off you")
			end

			if
				numberAttr(ball, Rules.ATTR_RELEASED_BY) == myId() -- inferred equivalent call
				and lastTouchTime - numberAttr(ball, Rules.ATTR_RELEASED_AT) < Rules.Pickup.KickLock -- inferred equivalent call
				and lastTouchTime - v12 > 1
			then
				return no("own pass")
			end

			if BallView.guessing() then
				return no("their word to come")
			end

			if BallView.getSource() == "hold" then
				return no("still theirs here")
			end

			local v32 = BallView.pendingPid()
			local activeController = controllerManager.ActiveController

			if activeController == nil or activeController.Name == "BodyIdleController" then
				return no("not on its feet")
			end

			local groundBallY = BallView.groundBallY(freeState)

			if freeState.Y - (groundBallY - BALL_RADIUS) > Rules.Pickup.MaxHeight then
				return no("too high")
			end

			local v35 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
			local magnitude = (v30 - v35).Magnitude

			if not Rules.takeable(v30, v35) then
				return no(string.format("too fast (%.1f)", magnitude))
			end

			local firstTouch = PokeLegs.firstTouch(anim)
			local root2 = flat(root.Position) -- inferred equivalent call
			local v37 = v31 or freeState
			local magnitude2 = (freeState - v37).Magnitude
			local v38 = freeState + v30 * math.min(p, 1 / 60)
			local v39 = magnitude2 + (v38 - freeState).Magnitude
			local v40 = math.clamp(math.ceil(v39 / 0.4), 1, 12)

			local _, _, v41 = BallView.freeSim()
			local v42 = Rules.Pickup.BodyReach + (Rules.ClosePass.BodyReach - Rules.Pickup.BodyReach) * Contacts.closePass(
				instance,
				v41,
				BallView.drawnTime(),
				freeState
			)
			local v43 = nil
			local minValue = 1e999

			for i = magnitude2 > 1e-6 and 1 or 0, v40 do
				local v44 = v39 * i / v40
				local v45

				if v44 < magnitude2 then
					v45 = v37:Lerp(freeState, v44 / magnitude2)
				elseif magnitude2 + 1e-6 < v39 then
					v45 = freeState:Lerp(v38, (v44 - magnitude2) / (v39 - magnitude2))
				else
					v45 = freeState
				end

				for _, v46 in v6 do
					local v47 = not (flat(v46.Position - root.Position).Magnitude > Rules.Pickup.OutFrom) and 0 -- inferred equivalent call
						or Rules.Pickup.OutSlack
					minValue = math.min(
						minValue,
						(v45 - closestOnBox(v46.CFrame, v46.Size, v45)).Magnitude - BALL_RADIUS - v47
					)
				end

				if minValue <= Rules.Pickup.FootReach then
					v43 = v45
					break
				end

				if flat(v45 - root2).Magnitude <= v42 then -- inferred equivalent call
					v43 = v45
					break
				end
			end

			if
				not v43
				and ownCushion(lastTouchTime) -- inferred equivalent call
				and flat(freeState - root2).Magnitude <= Rules.Pickup.CushionReach -- inferred equivalent call
			then
				v43 = freeState
			end

			if not v43 then
				return no(string.format("not touching (boot %.2f)", minValue))
			end

			if blockedHere(v43) then -- inferred equivalent call
				return no("a close kick in the air")
			end

			if GoalLine.tooLate(BallView.drawnTime(), GoalLine.PICKUP) then
				return no("too late to keep it out of the goal")
			end

			local v44 = 1e999
			local leg = 0

			for k, v46 in v6 do
				local magnitude3 = (v43 - closestOnBox(v46.CFrame, v46.Size, v43)).Magnitude

				if not (magnitude3 < v44) then
					continue
				end

				leg = k
				v44 = magnitude3
			end

			if not v32 then
				v32 = numberAttr(ball, Rules.ATTR_POSSESSION_ID) -- inferred equivalent call
			end

			local vector3 = Vector3.new(v43.X, groundBallY, v43.Z)
			local magnitude3 = v35.Magnitude
			local v46 = flat(controllerManager.MovingDirection) -- inferred equivalent call
			local unit = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
			local v47

			if v46.Magnitude > 0.1 then
				v47 = v46.Unit
			else
				v47 = if magnitude3 > 2 then v35.Unit else unit
			end

			local settleTime = Rules.Pickup.SettleTime
			local v48 = math.clamp(settleTime[1] + magnitude / 150, settleTime[1], settleTime[2])
			local v49

			if magnitude3 < 3 then
				v49 = v46.Magnitude < 0.1
			else
				v49 = false
			end

			local v50 = false
			local v51, v52

			if v49 then
				v51 = root2 + unit * Rules.Side.Front
				v52 = Vector3.new(0, 0, 0)
			else
				local v53 = controllerManager.BaseMoveSpeed * Rules.Move.SpeedFactor
				local sprintLead = Rules.Pickup.SprintLead
				local v54

				if not GameCamera.isLocked() then
					v54 = Rules.BallTurn
				end

				local trajectory = Motion.trajectory(
					root2,
					v35,
					v46 * v53,
					v53,
					groundController.AccelerationTime,
					groundController.DecelerationTime,
					settleTime[2] + sprintLead,
					v54
				)

				local function settle(p2: number)
					local v55, v56 = Motion.at(trajectory, p2)
					local magnitude4 = v56.Magnitude
					local v57 = Rules.Pickup.SettleAhead + magnitude4 * 0.05
					local dot = (vector3 + flat(v30) * p2 - v55):Dot(v47) -- inferred equivalent call

					if v57 < dot then
						v57 = math.min(dot, Rules.Pickup.SettleMax)
					end

					return v55 + v47 * v57, magnitude4
				end

				local v55
				v51, v55 = settle(v48)

				for _ = 1, 3 do
					local magnitude4 = flat(v51 - vector3).Magnitude -- inferred equivalent call

					if magnitude4 <= Rules.Pickup.MaxCarry or v48 <= settleTime[1] then
						break
					end

					v48 = math.max(settleTime[1], v48 * Rules.Pickup.MaxCarry / magnitude4)
					v51, v55 = settle(v48)
				end

				v52 = v47 * math.min(v55, Rules.Touch.MaxLaunch)
				v50 = not GameCamera.isLocked()

				if v50 then
					if v46.Magnitude > 0.1 then
						v50 = controllerManager.BaseMoveSpeed > Tuning.Speed.Jog + 0.5
					else
						v50 = false
					end
				end

				if v50 then
					local v56 = (Motion.at(trajectory, v48 + sprintLead) - v51):Dot(v47) + Rules.Pickup.SprintAhead
					v52 = v47 * math.max(
						BallPath.solve(math.max(v56, 0), sprintLead, BallPath.params(ball), Rules.Touch.MaxLaunch),
						v52.Magnitude
					)
				end
			end

			local v53 = flat(v51 - vector3).Magnitude - Rules.Pickup.MaxCarry -- inferred equivalent call

			if v53 > 0 then
				v51 = vector3 + flat(v51 - vector3).Unit * Rules.Pickup.MaxCarry -- inferred equivalent call

				if not v49 then
					local v54 = math.min(v52.Magnitude + v53 / Rules.Pickup.CatchUp, Rules.Touch.MaxLaunch)

					if v52.Magnitude > 0.1 then
						v52 = v52.Unit * v54
					else
						v52 = v47 * v54
					end
				end
			end

			local vector3_2 = Vector3.new(v51.X, groundBallY, v51.Z)
			local v54 = flat(v30) -- inferred equivalent call
			local v55 = 2 * flat(vector3_2 - vector3).Magnitude / v48 -- inferred equivalent call

			if v55 < v54.Magnitude then
				v54 = v54.Unit * v55
			end

			if not v49 then
				local dot = flat(vector3 - root2):Dot(v47) -- inferred equivalent call
				local v56 = math.min(dot, Rules.Pickup.KeepOut)
				local dot2 = (v54 - v35):Dot(v47)
				local v57 = -Rules.Pickup.CloseIn * math.max(dot - v56, 0) / v48

				if dot2 < v57 then
					v54 += v47 * (v57 - dot2)
				end
			end

			local v56 = {
				pid = v32 + 1,
				seq = 1,
				leg = leg,
				part = v49 and "Sole" or "Inside",
				kind = v49 and "Stop" or "Start",
				stride = anim.phase,
				root = root2,
				nleg = 0,
				nt = lastTouchTime
			}
			local kickHold

			if firstTouch == "control" then
				kickHold = lastTouchTime + 0.38
			end

			local v58, v59

			if not v49 then
				v59 = TouchPlanner.new(BallPath.kick(table.clone(v56), lastTouchTime, vector3, flat(v30))) -- inferred equivalent call
				v59.seg.seq = 0
				v58 = v59:firstTouch(firstTouchCtx(ball, lastTouchTime, p, v50), vector3, leg, v56.part, kickHold)

				if not v58 then
					v59 = nil
				end
			end

			local v60 = v58 or BallPath.carry(v56, lastTouchTime, vector3, v54, lastTouchTime + v48, vector3_2, v52)

			assert(v60)
			route:FireServer(v32, BallPath.encode(v60))
			v7 = { pid = v60.pid, at = lastTouchTime }

			start(v60, v49, leg, v59)

			if planner and v59 then
				planner.kickHold = kickHold
			elseif planner then
				if v50 then
					planner.lastTouchTime = lastTouchTime
				end

				if kickHold then
					planner:holdTouches(kickHold)
				end
			end
		end

		local function mayReach(ball, p: number): boolean
			if
				p - v8 < Rules.Pickup.LostLock
				or p - v9 < Rules.Pickup.KickLock
				or BallView.drawnTime() - v10 < Rules.Pickup.KickLock
				or p - v11 < Rules.Pickup.RetryAfter
			then
				return false
			end

			if p < v26 or p - v28 < Rules.Block.Lock then
				return false
			end

			if
				numberAttr(ball, Rules.ATTR_RELEASED_BY) == myId() -- inferred equivalent call
				and p - numberAttr(ball, Rules.ATTR_RELEASED_AT) < Rules.Pickup.KickLock -- inferred equivalent call
				and p - v12 > 1
			then
				return false
			end

			if
				BallView.getSource() ~= "free"
				or BallView.guessing()
				or BallView.blendAhead(0).Magnitude > Rules.Pickup.MaxGlide
			then
				return false
			end

			local activeController = controllerManager.ActiveController
			return activeController ~= nil and activeController.Name ~= "BodyIdleController"
		end

		local v30 = {
			model = instance,
			anim = anim,
			root = root,
			cm = controllerManager,
			ground = groundController
		}

		local v31 = nil
		local function viewYaw() -- 1 equivalent call inferred from this helper
			local v32 = flat(workspace.CurrentCamera.CFrame.LookVector) -- inferred equivalent call

			if v32.Magnitude > 0.001 then
				return (math.atan2(-v32.X, -v32.Z))
			end

			return nil
		end

		maid:BindToRenderStep("DribbleControl" .. v5, Enum.RenderPriority.Input.Value + 2, function(p: number)
			local v32 = viewYaw() -- inferred equivalent call

			if planner and v32 and v31 and Rules.Move.ViewTurn then
				local v35 = Rules.Move.ViewTurn * p
				local v36 = (v32 - v31 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
				v31 += math.clamp(v36, -v35, v35)
			else
				v31 = v32
			end

			anim.ballTurn = nil
			local ball = BallView.getBall()

			if not ball then
				return
			end

			local now2 = now() -- inferred equivalent call
			follow(ball, now2)

			if DribbleClient.keeperHands and DribbleClient.keeperHands(ball, now2, p) then
				v17 = nil
				v20 = nil
				keepLimbs(BallView.getPosition())
			else
				local bodyState = instance:GetAttribute("BodyState")

				if bodyState == nil or bodyState == "Animated" then
					if planner then
						v17 = nil
						v20 = nil

						local unit = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
						local locked = GameCamera.isLocked()
						local v36 = flat(workspace.CurrentCamera.CFrame.LookVector) -- inferred equivalent call
						local unit2

						if locked and v36.Magnitude > 0.001 then
							unit2 = v36.Unit
						end

						local v37 = flat(controllerManager.MovingDirection) -- inferred equivalent call

						if v32 and v31 and v31 ~= v32 and v37.Magnitude > 0.001 then
							v37 = CFrame.Angles(0, v31 - v32, 0) * v37
							controllerManager.MovingDirection = v37

							if not locked then
								local facingDirection = v37.Unit

								if unit:Dot(facingDirection) < -0.99 then
									local v39 = root.AssemblyAngularVelocity.Y < -0.1 and -1 or 1
									facingDirection = CFrame.Angles(0, v39 * 2.941592653589793, 0) * unit
								end

								controllerManager.FacingDirection = facingDirection
							end
						end

						local turn

						if now2 < v27 or anim.kick ~= nil then
							turn = Rules.Turn
						else
							turn = Rules.BallTurn
						end

						local v39 = anim
						local ballTurn

						if turn == Rules.BallTurn then
							ballTurn = turn
						end

						v39.ballTurn = ballTurn
						local topSpeed, sprint, turnaround = Motion.withBall(
							controllerManager,
							groundController,
							root.AssemblyLinearVelocity,
							unit,
							locked,
							unit2,
							Tuning.Speed,
							Rules.Move,
							turn
						)
						local vel = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
						local v45 = math.clamp(now2 - v4, 0, 1 / 30)
						local v46 = anim.phase

						if anim.gaitActive then
							v46 = (anim.phase + anim.freq * p) % 1
						end

						local v47 = {
							now = now2,
							pos = flat(root.Position + vel * v45), -- inferred equivalent call
							vel = vel,
							facing = unit,
							input = v37,
							sprint = sprint,
							locked = locked,
							view = unit2,
							topSpeed = topSpeed,
							accelTime = groundController.AccelerationTime,
							decelTime = groundController.DecelerationTime,
							gait = {
								active = anim.gaitActive,
								phase = v46,
								freq = anim.freq,
								beta = anim.beta,
								legs = anim.legs
							},
							tuning = Tuning,
							P = BallPath.params(ball),
							opponents = opponents(),
							stride = v46,
							turnSpeed = controllerManager.BaseTurnSpeed,
							turn = 0,
							turnaround = 0
						}

						if locked then
							turn = nil
						end

						v47.turn = turn
						v47.turnaround = turnaround

						local v48 = planner:update(v47)

						if planner.handOver then
							planner.handOver = nil
							PokeLegs.handOver(anim)
						end

						if isStudio then
							local nextNode = planner.next
							local assist = planner.assist
							instance:SetAttribute(
								"DribbleDebug",
								string.format(
									"%s %s %s assist=%s",
									planner.state,
									planner.mode,
									not nextNode and "-" or string.format(
										"%s/%d@%.2f",
										nextNode.kind,
										nextNode.leg,
										nextNode.t - now2
									),
									not assist and "-" or string.format("%.1f", assist.target.Magnitude)
								)
							)
						end

						if v48 then
							if v48.kind == "Touch" and v48.seg then
								route2:FireServer(BallPath.encode(v48.seg))
								BallView.setLocal(v48.seg)
							elseif v48.kind == "Release" then
								release(planner.seg.pid, v48.reason or "lost", v48.pos, v48.vel, now2)
								keepLimbs(nil)
								return
							end
						end

						if now2 - v16 >= Rules.Report.BodyEvery then
							v16 = now2
							unreliableRemoteEvent:FireServer(planner.seg.pid, now2, v47.pos.X, v47.pos.Z)
						end

						local sample = BallPath.sample(planner.seg, now2, v47.P)
						local v49 = pathContact(ball, now2, p, v47.P)
						keepLimbs(sample)

						if v49 then
							return
						end

						local p2 = v47.P
						local seg = planner.seg
						anim.touch = planner:legTouches(now2, p2)
						anim.sole = planner:soleOn(now2, p2)

						if anim.sole then
							anim.sole.ball += BallView.blendAhead(p)
						end

						anim.dribbling = v47.sprint and 0.35 or 1

						anim.cut = (planner.cutSince or planner.lastCutTime and now2 - planner.lastCutTime < 0.35)
							and 1
							or 0
						function anim.ballAt(p3: number)
							return BallPath.sample(seg, now2 + p3, p2) + BallView.blendAhead(p3 + p)
						end

						if planner.face and (planner.faceCut or not locked) then
							controllerManager.FacingDirection = planner.face
						end

						local assist = planner.assist

						if assist then
							local v50 = flat(assist.target) -- inferred equivalent call
							local magnitude = v50.Magnitude

							if magnitude < 0.001 then
								controllerManager.MovingDirection = Vector3.new(0, 0, 0)
							elseif magnitude <= topSpeed then
								controllerManager.MovingDirection = v50 / topSpeed
							else
								controllerManager.BaseMoveSpeed = magnitude
								controllerManager.MovingDirection = v50 / magnitude
							end
						end
					else
						if v7 then
							v17 = nil
						elseif numberAttr(ball, Rules.ATTR_POSSESSOR) == 0 and not PokeLegs.reaching(anim) then -- inferred equivalent call
							if mayReach(ball, now2) then
								FirstTouch.update(v30, now2)
							end

							tryPickup(ball, now2, p)
						else
							v17 = nil
						end

						if planner or v7 then
							v20 = nil
						else
							tryKnock(ball, now2, p)
						end

						keepLimbs(BallView.getPosition())
					end
				else
					if planner then
						local sample, v36 = BallPath.sample(planner.seg, now2, BallPath.params(ball))
						local pid = planner.seg.pid
						route3:FireServer(pid, "down", sample, v36, now2, nil, nil, nil)
						v14 = pid
						BallView.localRelease(pid, sample, v36, now2, nil, nil, nil, false)
						planner = nil
						v7 = nil
						v19 = nil

						v8 = now2
					end

					v17 = nil
					tryKnock(ball, now2, p)
					keepLimbs(BallView.getPosition())
				end
			end
		end)
		return maid
	end

	local v5 = nil
	local function onCharacter(character)
		if v5 then
			v5:Destroy()
			v5 = nil
		end

		if character and CollectionService:HasTag(character, "MannequinCharacter") then
			local v6 = control(character)

			if LocalPlayer.Character == character and not v5 then
				v5 = v6
			else
				v6:Destroy()
			end
		end
	end
	LocalPlayer:GetPropertyChangedSignal("Character"):Connect(function()
		onCharacter(LocalPlayer.Character)
	end)
	task.spawn(onCharacter, LocalPlayer.Character)
end

return DribbleClient