local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))

local MatchLink = require((Game:WaitForChild("MatchLink")))
local SkillMoves = require((Game:WaitForChild("SkillMoves")))
local Dribble = require((Game:WaitForChild("Dribble")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local Skeleton = require((Game:WaitForChild("MannequinAnimation"):WaitForChild("Skeleton")))
local Placement = require((Game:WaitForChild("Placement")))
local Flight = require((Game:WaitForChild("Kick"):WaitForChild("Flight")))
local parent = script.Parent.Parent
local DribbleClient = require((parent:WaitForChild("DribbleClient")))
local BallView = require((parent:WaitForChild("BallView")))
local GameCamera = require((parent:WaitForChild("GameCamera")))

local BallPath = Dribble.BallPath
local Rules = Dribble.Rules

local LocalPlayer = Players.LocalPlayer

local isStudio = RunService:IsStudio()

local Playback = {}

local object = setmetatable({}, { __mode = "k" })

local object2 = setmetatable({}, { __mode = "k" })

local object3 = setmetatable({}, { __mode = "k" })
local function v(): nil
	return nil
end

local v2 = nil

local v3 = nil

local v4 = nil

local v5 = nil
local v6 = -1e999

local function now() -- 11 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3: Vector3) -- 18 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function smoothstep(value: number) -- 1 equivalent call inferred from this helper
	local v7 = math.clamp(value, 0, 1)
	return v7 * v7 * (3 - v7 * 2)
end

local function ownAnim()
	local character = LocalPlayer.Character

	if character then
		return character, (v(character))
	end

	return character, nil
end

local v7 = nil
local function movingOff(): boolean
	local inputAction = v7

	if not (inputAction and inputAction.Parent) then
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
		inputAction = mannequin and mannequin:FindFirstChild("Move")

		if not (inputAction and inputAction:IsA("InputAction")) then
			inputAction = nil
		end

		v7 = inputAction
	end

	local state

	if inputAction then
		state = inputAction:GetState()
	end

	return typeof(state) == "Vector2" and state.Magnitude >= 0.35
end

local function busy(data) -- 2 equivalent calls inferred from this helper
	local kickS = data.kickS
	local headS = data.headS
	local pokeS = data.pokeS
	local v8 = kickS ~= nil and not kickS.done or headS ~= nil and not headS.done

	if not v8 then
		if pokeS == nil then
			return false
		end

		return not pokeS.done
	end

	return v8
end

local function down(instance, p): boolean -- 2 equivalent calls inferred from this helper
	local bodyState = instance:GetAttribute("BodyState")
	return bodyState ~= nil and bodyState ~= "Animated" or p.physical == true
end

local function groundUnder(instance, p) -- 1 equivalent call inferred from this helper
	local pelvisHeight = p.m and p.m.pelvisHeight or 4.7
	local raycastResult = workspace:Raycast(instance.Position, Vector3.new(0, -(pelvisHeight + 4), 0), p.rayParams)

	if raycastResult then
		return raycastResult.Position.Y
	end

	return instance.Position.Y - pelvisHeight
end

local function finish(object4, flag: boolean) -- 3 equivalent calls inferred from this helper
	local v8 = object[object4]

	if not v8 then
		return
	end

	object[object4] = nil

	if flag and v8.last and object4.enabled and not object4.physical then
		object4:blendFrom(v8.last, SkillMoves.BLEND_OUT, true)
	end

	object4.lastYaw = nil
end

local function hook(object4, p, p2, p3: number)
	local v8 = object[object4]

	if v8 and not (v8.tau < 0) then
		local v9 = math.min(v8.tau, v8.tr.duration)
		local play = v8.play
		local v10 = play.anchor + SkillMoves.shiftAt(play, v9, v8.by)
		local lerped = SkillMoves.pose(object4.skeleton, v8.side, v9, v10)

		local now2 = os.clock()
		local shownAt = v8.shownAt or now2
		v8.shownAt = shownAt
		local v11 = now2 - shownAt

		if v11 < SkillMoves.BLEND_IN then
			lerped = Skeleton.lerp(p, lerped, smoothstep(v11 / SkillMoves.BLEND_IN), p2.rootCF) -- inferred equivalent call
		end

		local underGround = object4:_underGround(lerped, p2.groundY)

		if underGround > 0 then
			lerped.pelvis += Vector3.new(0, underGround, 0)
		end

		v8.last = lerped
		return lerped
	elseif v2 then
		return (v2(object4, p, p2, p3))
	else
		return p
	end
end

local function keepHook() -- 2 equivalent calls inferred from this helper
	local poseHook = MannequinAnimation.poseHook

	if poseHook ~= hook then
		v2 = poseHook
		MannequinAnimation.poseHook = hook
	end
end

local function strideAt(state, p, value: number, p2: number) -- 2 equivalent calls inferred from this helper
	local _, _, _, v8 = SkillMoves.rootAt(p.tr, p.side, (math.clamp(value, 0, p.tr.duration)))

	if state.gaitActive then
		state.phase = (v8 - (state.freq or 0) * p2) % 1
	end
end

local function trackBody(st, p: number)
	local play = st.play
	local rootAt, v8, v9 = SkillMoves.rootAt(st.tr, st.side, p)
	local shiftAt = SkillMoves.shiftAt(play, p, st.by)
	local v10 = (SkillMoves.shiftAt(play, p + 1 / 60, st.by) - shiftAt) * 60
	return play.anchor * rootAt + shiftAt, play.anchor.Rotation * v9 + v10, SkillMoves.yawOf(play.anchor) + v8, v8
end

local v8 = nil
local v9 = nil
local v10 = nil

local function endOwn(object4, flag: boolean, flag2: boolean, flag3: boolean?)
	local v11 = v3
	local v12 = v4
	v3 = nil
	v4 = nil

	if flag then
		v5 = nil
	end

	local v13 = object4 and object[object4]

	if v13 then
		object[object4] = nil

		if flag2 and v13.last and object4.enabled and not object4.physical then
			object4:blendFrom(v13.last, SkillMoves.BLEND_OUT, true)
		end

		object4.lastYaw = nil
	end

	v6 = now() + SkillMoves.GAP -- inferred equivalent call

	if flag and not flag3 and (v12 and not v12.free or v11 and v11.held) then
		DribbleClient.holdTouches(now())
	end

	if v12 and flag then
		v10:FireServer()
	end
end

local function refuse(p, p2: number): nil | string
	if v3 or v4 then
		return "busy"
	end

	if now() < v6 then -- inferred equivalent call
		return "too soon"
	end

	local character = LocalPlayer.Character
	local v11

	if character then
		v11 = v(character)
	end

	local characterRoot = character and character:FindFirstChild("Root")

	if not (character and v11 and characterRoot and characterRoot:IsA("BasePart")) then
		return "no body"
	end

	local bodyState = character:GetAttribute("BodyState")

	if bodyState ~= nil and bodyState ~= "Animated" or v11.physical == true or v11.body and v11.body.active then
		return "not now"
	end

	if busy(v11) then -- inferred equivalent call
		return "not now"
	end

	local v12 = DribbleClient.kickState()

	if not v12 then
		return "no ball"
	end

	local magnitude = flat(characterRoot.AssemblyLinearVelocity).Magnitude -- inferred equivalent call
	local v13 = math.max(magnitude, p2)

	if v13 < SkillMoves.MIN_SPEED and SkillMoves.forStand(p) then
		local _, v14 = BallPath.sample(v12.seg, now(), v12.P) -- inferred equivalent call

		if
			SkillMoves.STAND_SPEED <= v13
			or not v12.planner
			or v12.planner.state ~= "Held"
			or not v11.sole
			or flat(v14).Magnitude > SkillMoves.STAND_BALL -- inferred equivalent call
		then
			return "settling"
		end

		return nil
	elseif magnitude < SkillMoves.MIN_SPEED or not v11.gaitActive then
		return "too slow"
	else
		return nil
	end

	return "not now"
end

local function pick(p, p2: number, flag: boolean?)
	if p2 < SkillMoves.STAND_SPEED then
		local character = LocalPlayer.Character
		local v11

		if character then
			v11 = v(character)
		end

		local sole = v11 and v11.sole
		local forStand = SkillMoves.forStand
		local v12

		if sole then
			v12 = sole.leg
		end

		local v13, v14 = forStand(p, v12, flag)

		if v13 then
			local track = SkillMoves.track(v13)

			if track then
				return v13, track, v14
			end

			return nil, nil, nil
		end
	end

	local v11, v12 = SkillMoves.forGesture(p, SkillMoves.SPRINT_SPEED < p2)
	local v13

	if v11 then
		v13 = SkillMoves.forSpeed(v11, p2)
	end

	if v13 and GameCamera.isLocked() then
		v13 = SkillMoves.forLock(v13)
	end

	local selected

	if v13 then
		selected = SkillMoves.track(v13)
	end

	if v13 and selected then
		return v13, selected, v12
	end

	return nil, nil, nil
end

local function strideWait(p, p2, flag: boolean, value: number?)
	local v11 = math.max(p.freq or 1, 0.5)
	local touch = p2.right.touches[1]
	local late = SkillMoves.LATE
	local v12

	if touch then
		v12 = math.max(touch.t - SkillMoves.LATE_TOUCH, 0)
	else
		v12 = SkillMoves.LATE
	end

	local v13 = math.min(late, v12)
	local v14 = p2.phaseIn + (flag and 0.5 or 0)

	local function past(p3: number) -- 2 equivalent calls inferred from this helper
		return (p3 - v14 + 0.5) % 1 - 0.5
	end

	local v15 = value or 0
	local v16 = (p.phase + v15 * v11) % 1
	local v17 = v4

	if v17 then
		local st = v17.st
		local v18 = math.max(st.tau, 0)
		local duration = st.tr.duration

		while v18 + v15 < duration do
			local _, _, _, v19 = SkillMoves.rootAt(st.tr, st.side, v18 + v15)
			local v20 = past(v19) -- inferred equivalent call

			if -SkillMoves.EARLY <= v20 and v20 <= v13 * v11 then
				return v15 - math.max(v20, 0) / v11
			end

			v15 += 1 / 60
		end

		local _, _, _, v19 = SkillMoves.rootAt(st.tr, st.side, duration)
		v16 = (v19 + (v18 + v15 - duration) * v11) % 1
	end

	local v18 = past(v16) -- inferred equivalent call

	if -SkillMoves.EARLY <= v18 and v18 <= v13 * v11 then
		return v15 - math.max(v18, 0) / v11
	end

	return v15 + (-v18 - SkillMoves.EARLY / 2) % 1 / (v11 * SkillMoves.QUICKEN)
end

local function line(character, p, p2, value: number?)
	local root = character:FindFirstChild("Root")
	local v11 = v4
	local v12

	if v11 == nil then
		v12 = false
	else
		v12 = SkillMoves.STAND[v11.st.play.name] == true
	end

	local mirror

	if v11 and v12 and math.max(v11.st.tau, 0) <= SkillMoves.chainAt(v11.st.tr) + 0.08 then
		mirror = v11.st.play.mirror
	end

	local v13

	if v12 then
		v13 = 0
	else
		v13 = math.max(flat(root.AssemblyLinearVelocity).Magnitude, value or 0, not v11 and 0 or v11.st.tr.speedIn) -- inferred equivalent call
	end

	local name, tr, mirror2 = pick(p2, v13, mirror)

	if not name or not tr or v12 and not SkillMoves.STAND[name] then
		return nil
	end

	local v14 = now() -- inferred equivalent call
	local v15 = not v11 and 0 or math.max(SkillMoves.chainAt(v11.st.tr) - math.max(v11.st.tau, 0), 0)

	if v11 and v12 and not SkillMoves.STAND_ON[name] then
		v15 = math.max(v11.st.tr.duration - math.max(v11.st.tau, 0), 0)
	end

	if mirror2 == nil then
		mirror2 = strideWait(p, tr, true, v15) < strideWait(p, tr, false, v15)
	end

	local v16

	if SkillMoves.STAND[name] then
		v16 = v15
	else
		v16 = strideWait(p, tr, mirror2, v15)
	end

	local t0 = v14 + v16
	local at = math.max(t0, v14 + v15)
	local v17 = {
		name = name,
		tr = tr,
		mirror = mirror2,
		t0 = t0,
		at = at,
		held = false,
		quicken = true
	}

	if v11 then
		local st = v11.st
		local duration = st.tr.duration
		v17.quicken = st.play.t0 + duration < at
		local v18 = at - st.play.t0

		if v18 <= duration + 0.25 then
			local v19, v20, yaw = trackBody(st, math.min(v18, duration))
			local v21 = v19 + v20 * math.max(v18 - duration, 0)

			if v20.Magnitude > 3 and not SkillMoves.LOCKED[name] then
				yaw = math.atan2(-v20.X, -v20.Z)
			end

			local v22 = flat(v21 - v20 * (at - t0)) -- inferred equivalent call
			local touch = SkillMoves.side(tr, mirror2).touches[1]
			v17.yaw = yaw

			if touch then
				v17.q = SkillMoves.anchorOf(v22, yaw) * touch.at
				v17.tq = t0 + touch.t
				v17.leg = touch.leg
			end
		end
	end

	v3 = v17

	if isStudio then
		character:SetAttribute(
			"SkillMoveDebug",
			string.format(
				"%.2f %s%s in %.2f s%s",
				v14,
				name,
				mirror2 and " (left)" or "",
				at - v14,
				v11 and " (follows on)" or ""
			)
		)
	end

	return SkillMoves.LABEL[name]
end

local function standing(): boolean -- 3 equivalent calls inferred from this helper
	if v4 == nil or SkillMoves.STAND[v4.st.play.name] ~= true then
		if v3 == nil then
			return false
		end

		return SkillMoves.STAND[v3.name] == true
	end

	return true
end

local function standPair(p, value: number?)
	if type(p) ~= "table" or p.kind ~= "Elastico" and p.kind ~= "Hold" or p.dir ~= "Right" and p.dir ~= "Left" then
		return nil, nil
	end

	local v11 = standing() -- inferred equivalent call

	if not (v11 or v4 or v3) then
		local character = LocalPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")
		local v12

		if characterRoot and characterRoot:IsA("BasePart") then
			v12 = flat(characterRoot.AssemblyLinearVelocity).Magnitude -- inferred equivalent call
		else
			v12 = 1e999
		end

		v11 = math.max(v12, value or 0) < SkillMoves.MIN_SPEED
	end

	if not v11 then
		return nil, nil
	end

	local dir = p.dir == "Right" and "Left" or "Right"

	if p.kind ~= "Elastico" then
		dir = p.dir
	end

	return { kind = "Flick", dir = dir }, { kind = "Flick", dir = p.dir }
end

function Playback.request(p, value: number?, p2: number?)
	if standing() then -- inferred equivalent call
		value = nil
	end

	local v11, v12 = standPair(p, value)

	if v11 and v12 then
		if v4 or v3 then
			return Playback.request(v12, value, p2)
		end

		local request = Playback.request(v11, value, p2)

		if v3 or v4 then
			v5 = {
				g = v12,
				pace = nil,
				at = now(), -- inferred equivalent call
				life = 1.5,
				settle = false
			}
		end

		return request
	else
		local v13 = refuse(p, value or 0)
		local character = LocalPlayer.Character
		local v14

		if character then
			v14 = v(character)
		end

		if (v13 == "busy" or v13 == "too soon" or v13 == "settling") and character then
			local settle = v13 == "settling"
			local pace

			if not settle then
				pace = value
			end

			v5 = {
				g = p,
				pace = pace,
				at = p2 or now(), -- inferred equivalent call
				life = settle and 0.6 or 1.5,
				settle = settle
			}
			local root = character:FindFirstChild("Root")
			local v15

			if root and root:IsA("BasePart") then
				v15 = flat(root.AssemblyLinearVelocity).Magnitude -- inferred equivalent call
			else
				v15 = 0
			end

			local v16

			if settle then
				v16 = SkillMoves.forStand(p)
			elseif standing() then -- inferred equivalent call
				v16 = SkillMoves.forStand(p)
			else
				v16 = pick(p, (math.max(v15, value or 0)))
			end

			if v16 then
				return SkillMoves.LABEL[v16]
			end

			return nil
		elseif v13 or not (character and v14) then
			if isStudio and character then
				character:SetAttribute("SkillMoveDebug", string.format("%.2f refused: %s", now(), v13 or "?")) -- inferred equivalent call
			end

			return nil
		else
			return line(character, v14, p, value)
		end
	end
end

function Playback.busy(): boolean
	if v3 == nil and v4 == nil then
		if v5 == nil then
			return false
		end

		return not v5.settle
	end

	return true
end

local function begin(character, p, root, data, p2: number)
	local v11 = v3
	v3 = nil
	local tr = v11.tr
	local side = SkillMoves.side(tr, v11.mirror)
	local v12 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local v13

	if v12.Magnitude > 3 and not (SkillMoves.LOCKED[v11.name] or SkillMoves.STAND[v11.name]) then
		v13 = math.atan2(-v12.X, -v12.Z)
	else
		v13 = SkillMoves.yawOf(root.CFrame)
	end

	if v11.yaw and math.abs((v11.yaw - v13 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793) < 0.5 then
		v13 = v11.yaw
	end

	local v14 = root.Position - v12 * math.max(p2 - v11.t0, 0)
	local anchorOf = SkillMoves.anchorOf
	local x = v14.X
	local anchor = anchorOf(Vector3.new(x, groundUnder(root, p), v14.Z), v13) -- inferred equivalent call

	local _, _, v15 = SkillMoves.rootAt(tr, side, 0)
	local drift = flat(v12 - anchor.Rotation * v15) -- inferred equivalent call
	local touch = side.touches[1]
	local by = not touch and 0.15 or math.max(touch.t, 0.1)
	local shift = Vector3.new(0, 0, 0)

	if touch then
		shift = flat(BallPath.sample(data.seg, v11.t0 + touch.t, data.P) - anchor * touch.at) -- inferred equivalent call
	elseif side.ballIn then
		shift = flat(BallPath.sample(data.seg, v11.t0, data.P) - anchor * side.ballIn) -- inferred equivalent call
	end

	local magnitude = shift.Magnitude

	if SkillMoves.MAX_SHIFT < magnitude then
		shift = shift.Unit * SkillMoves.MAX_SHIFT
	end

	local play = {
		name = v11.name,
		mirror = v11.mirror,
		t0 = v11.t0,
		anchor = anchor,
		shift = shift,
		drift = drift
	}
	local st = {
		play = play,
		tr = tr,
		side = side,
		by = by,
		own = true,
		key = nil,
		id = 0,
		tau = p2 - v11.t0,
		shownAt = nil,
		last = nil
	}

	object[p] = st
	local encoded = SkillMoves.encode(play)
	v4 = {
		st = st,
		next = 1,
		seg = data.seg,
		pid = data.pid,
		free = false,
		value = encoded,
		acked = false
	}
	DribbleClient.holdTouches(v11.t0 + tr.duration)
	v9:FireServer(encoded)

	if isStudio then
		character:SetAttribute(
			"SkillMoveDebug",
			string.format(
				"%.2f %s%s: shift %.2f (ball off %.2f%s) drift %.1f",
				p2,
				v11.name,
				v11.mirror and " (left)" or "",
				shift.Magnitude,
				magnitude,
				v11.q and ", aimed" or "",
				drift.Magnitude
			)
		)
	end
end

local function aim(vector3: Vector3, p: number, vector3_2: Vector3?, p2: number?, p3) -- 2 equivalent calls inferred from this helper
	if not vector3_2 or not p2 or p2 - p < 0.05 then
		return nil
	end

	local v11 = flat(vector3_2 - vector3) -- inferred equivalent call

	if v11.Magnitude < 0.001 then
		return Vector3.new(0, 0, 0)
	end

	local solve = BallPath.solve(v11.Magnitude, p2 - p, p3, Rules.Touch.MaxLaunch)
	return v11.Unit * solve
end

local function overhead(st, sample: Vector3, vector3: Vector3, p: number)
	local play = st.play
	local tr = st.tr
	local side = st.side
	local ball = BallView.getBall()
	local params = Flight.params(ball)
	local v11 = not (ball and ball:IsA("BasePart")) and 0.84 or ball.Size.Y / 2
	local y = play.anchor.Position.Y
	local v12 = y + v11
	local rootAt, _, v13 = SkillMoves.rootAt(tr, side, tr.duration)
	local v14 = play.anchor * rootAt + SkillMoves.shiftAt(play, tr.duration, st.by)
	local _, _, v15 = SkillMoves.rootAt(tr, side, 0)
	local magnitude = (play.anchor.Rotation * v15 + play.drift).Magnitude
	local v16 = flat(play.anchor.Rotation * v13) -- inferred equivalent call
	local v17 = math.max(v16.Magnitude, magnitude) / Rules.Move.SpeedFactor
	local unit

	if v16.Magnitude > 0.001 then
		unit = v16.Unit
	else
		unit = flat(play.anchor.LookVector).Unit -- inferred equivalent call
	end

	local function bodyAt(p2: number)
		local v18 = p2 - play.t0

		if v18 <= tr.duration then
			local rootAt2 = SkillMoves.rootAt(tr, side, (math.max(v18, 0)))
			return play.anchor * rootAt2 + SkillMoves.shiftAt(play, v18, st.by)
		end

		return v14 + unit * (v17 * (v18 - tr.duration))
	end

	local function aim2(vector3_2: Vector3)
		local v18 = flat(vector3) -- inferred equivalent call

		for _ = 1, 4 do
			local simulate = Flight.simulate(
				sample,
				v18 + vector3_2,
				Flight.rollingSpin(v18 + vector3_2),
				p,
				params,
				v12,
				4
			)
			local landT = simulate.landT

			if not landT or landT < 0.2 then
				break
			end

			local sample2 = Flight.sample(simulate, p + landT)
			local v19 = flat(bodyAt(p + landT) + unit * SkillMoves.LAND_AHEAD - sample2) -- inferred equivalent call

			if v19.Magnitude < 0.2 then
				break
			end

			v18 += v19 * (1.1 / landT)
		end

		if v18.Magnitude > SkillMoves.OVERHEAD_MAX then
			return v18.Unit * SkillMoves.OVERHEAD_MAX
		end

		return v18
	end

	local function passing(vector3_2: Vector3)
		local simulate = Flight.simulate(sample, vector3_2, Flight.rollingSpin(vector3_2), p, params, v12, 4)
		local landT = simulate.landT or 0

		local v18 = flat(sample - bodyAt(p)):Dot(unit) >= -SkillMoves.BACK_AT and 1e999 or nil -- inferred equivalent call
		local total = 0
		local v19 = nil

		while total < landT do
			local sample2 = Flight.sample(simulate, p + total)
			local dot = flat(sample2 - bodyAt(p + total)):Dot(unit) -- inferred equivalent call

			if not v18 and -SkillMoves.BACK_AT <= dot then
				v18 = sample2.Y - y
			end

			if not v19 and dot >= 0 then
				v19 = sample2.Y - y
			end

			if SkillMoves.BACK_AT <= dot then
				return v18, v19, total
			end

			total += 1 / 120
		end

		return v18, v19, landT
	end

	local function clears(vector3_2: Vector3): boolean -- 3 equivalent calls inferred from this helper
		local v18, v19 = passing(vector3_2)
		return (v18 == nil or SkillMoves.BACK_CLEAR <= v18) and (v19 == nil or SkillMoves.HEAD_CLEAR <= v19)
	end

	local vector3_2 = Vector3.new(0, SkillMoves.OVERHEAD_UP[play.name] or vector3.Y, 0)
	local v18 = aim2(vector3_2)
	local v19 = v18 + vector3_2

	if not clears(v19) then -- inferred equivalent call
		local v20 = if v18.Magnitude > 0.001 then v18.Unit else unit
		local v21 = v18.Magnitude
		local v22 = v21

		for _ = 1, 8 do
			v22 *= 0.92

			if clears(v20 * v22 + vector3_2) then -- inferred equivalent call
				break
			end
		end

		for _ = 1, 8 do
			local midpoint = (v22 + v21) / 2

			if clears(v20 * midpoint + vector3_2) then -- inferred equivalent call
				v22 = midpoint
			else
				v21 = midpoint
			end
		end

		v19 = v20 * v22 + vector3_2
	end

	local _, _, v20 = passing(v19)
	return v19, p + v20
end

local function touches(p, p2: number)
	local v11 = v4
	local st = v11.st
	local play = st.play
	local side = st.side
	local rotation = play.anchor.Rotation
	local touches2 = side.touches
	local function spotOf(vector3: Vector3, p3: number) -- 4 equivalent calls inferred from this helper
		return play.anchor * vector3 + SkillMoves.shiftAt(play, p3, st.by)
	end

	while not v11.free and v11.next <= #touches2 and touches2[v11.next].t <= p2 do
		local nextNode = v11.next
		v11.next += 1
		local touch = touches2[nextNode]
		local v12 = play.t0 + touch.t
		local sample = BallPath.sample(v11.seg, v12, p.P)

		if SkillMoves.FREE[play.name] and nextNode == #touches2 then
			v11.free = DribbleClient.strike(sample, rotation * touch.v, nil, nil, v12)

			if v11.free then
				break
			end

			return
		else
			local touch2 = touches2[nextNode + 1]
			local release = side.release
			local v13

			if not (touch2 or release or not (v3 and v3.q)) then
				v13 = v3
			end

			local v14 = nil
			local v15 = nil

			if touch2 then
				v14 = spotOf(touch2.at, touch2.t) -- inferred equivalent call
				v15 = play.t0 + touch2.t
			elseif release then
				v14 = spotOf(release.at, release.t) -- inferred equivalent call
				v15 = play.t0 + release.t
			elseif v13 then
				v14 = v13.q
				v15 = v13.tq
			end

			local rootAt, _, _, stride = SkillMoves.rootAt(st.tr, side, touch.t)
			local v16 = {
				pid = v11.seg.pid,
				seq = v11.seg.seq + 1,
				leg = touch.leg,
				part = touch.part,
				kind = touch.kind,
				stride = stride,
				root = flat(spotOf(rootAt, touch.t)), -- inferred equivalent call
				nleg = 0,
				nt = 0
			}
			local nleg

			if touch2 then
				nleg = touch2.leg
			else
				nleg = v13 and v13.leg or 0
			end

			v16.nleg = nleg
			v16.nt = v15 or v12
			local seg

			if touch.t1 and touch.p1 and touch.v1 then
				local v17 = spotOf(touch.p1, touch.t1) -- inferred equivalent call
				local vector3 = Vector3.new(v17.X, sample.Y, v17.Z)
				local v18 = aim(vector3, play.t0 + touch.t1, v14, v15, p.P) or rotation * touch.v1 -- inferred equivalent call
				seg = BallPath.carry(v16, v12, sample, rotation * touch.v, play.t0 + touch.t1, vector3, v18)
			else
				seg = BallPath.kick(v16, v12, sample, aim(sample, v12, v14, v15, p.P) or rotation * touch.v) -- inferred equivalent call
			end

			v8:FireServer(BallPath.encode(seg))
			BallView.setLocal(seg)
			p.planner:setSegment(seg)
			v11.seg = seg
		end
	end

	local release = side.release

	if release and not v11.free and release.t <= p2 then
		local v12 = play.t0 + release.t
		local sample = BallPath.sample(v11.seg, v12, p.P)
		local v13 = rotation * release.v
		local v14

		if SkillMoves.OVERHEAD[play.name] then
			v13, v14 = overhead(st, sample, v13, v12)
		end

		v11.free = DribbleClient.strike(sample, v13, nil, nil, v12)

		if v11.free and v14 then
			DribbleClient.holdFree(v14)
		end
	end
end

local function stepOwn(p: number)
	local character = LocalPlayer.Character
	local v11

	if character then
		v11 = v(character)
	end

	if not (v3 or v4 or v5) then
		return
	end

	if character and v11 then
		local root = character:FindFirstChild("Root")
		local controllerManager = character:FindFirstChild("ControllerManager")

		if not (root and controllerManager) then
			return
		end

		local v12 = now() -- inferred equivalent call

		if down(character, v11) or v11.body and v11.body.active then -- inferred equivalent call
			endOwn(v11, true, false)
		elseif busy(v11) then -- inferred equivalent call
			local v13 = v4
			v3 = nil
			v4 = nil

			v5 = nil
			local v14 = v11 and object[v11]

			if v14 then
				object[v11] = nil

				if v14.last and v11.enabled and not v11.physical then
					v11:blendFrom(v14.last, SkillMoves.BLEND_OUT, true)
				end

				v11.lastYaw = nil
			end

			v6 = now() + SkillMoves.GAP -- inferred equivalent call

			if v13 then
				v10:FireServer()
			end
		else
			local v13 = DribbleClient.kickState()

			local v14 = v5

			if v14 and not v3 then
				if v12 - v14.at > v14.life then
					v5 = nil
				elseif
					not v4
					or v4.st.tau >= SkillMoves.chainAt(v4.st.tr)
					or not v4.free and SkillMoves.chainAt(v4.st.tr) < v4.st.tr.duration
				then
					v5 = nil

					if v4 then
						if v13 and not v4.free then
							line(character, v11, v14.g, v14.pace)
						end
					else
						Playback.request(v14.g, v14.pace, v14.at)
					end
				end
			end

			if v3 and not v13 then
				v3 = nil

				if not v4 then
					return
				end
			end

			if v3 then
				if v3.t0 - 0.1 <= v12 and not v3.held then
					v3.held = true
					DribbleClient.holdTouches(v3.t0 + v3.tr.duration)
				end

				if v3.at <= v12 then
					if v4 then
						v4 = nil
						finish(v11, true) -- inferred equivalent call
					end

					begin(character, v11, root, v13, v12)
				elseif not v4 then
					if v3.quicken and v11.gaitActive then
						v11.phase = (v11.phase + (SkillMoves.QUICKEN - 1) * (v11.freq or 0) * p) % 1
					end

					return
				end
			end

			local v15 = v4

			if not v15 then
				return
			end

			local st = v15.st
			local tau = v12 - st.play.t0
			st.tau = tau

			if st.tr.duration <= tau then
				if v3 then
					v4 = nil
					finish(v11, true) -- inferred equivalent call
				else
					v3 = nil
					v4 = nil
					local v16 = v11 and object[v11]

					if v16 then
						object[v11] = nil

						if v16.last and v11.enabled and not v11.physical then
							v11:blendFrom(v16.last, SkillMoves.BLEND_OUT, true)
						end

						v11.lastYaw = nil
					end

					v6 = now() + SkillMoves.GAP -- inferred equivalent call
				end
			else
				if v15.free then
					if v13 and v13.pid ~= v15.pid then
						endOwn(v11, true, true)
						return
					end
				elseif v13 and v13.pid == v15.pid and v13.seg == v15.seg then
					touches(v13, tau)
				else
					endOwn(v11, true, true)
					return
				end

				if not v15.acked then
					if character:GetAttribute(SkillMoves.ATTRIBUTE) == v15.value then
						v15.acked = true
					elseif tau > 1.5 then
						endOwn(v11, true, true)
						return
					end
				end

				if SkillMoves.STAND[st.play.name] and SkillMoves.chainAt(st.tr) <= tau and movingOff() then
					endOwn(v11, true, true)
					return
				end

				local play = st.play
				local rootAt, v16, v17 = SkillMoves.rootAt(st.tr, st.side, tau)
				local shiftAt = SkillMoves.shiftAt(play, tau, st.by)
				local v18 = (SkillMoves.shiftAt(play, tau + 1 / 60, st.by) - shiftAt) * 60
				local v19 = play.anchor * rootAt + shiftAt
				local v20 = play.anchor.Rotation * v17 + v18
				local _, v21 = SkillMoves.rootAt(st.tr, st.side, (math.min(tau + 1 / 60, st.tr.duration)))
				local v22 = SkillMoves.yawOf(play.anchor) + v16
				local position = root.Position
				root.CFrame = CFrame.new(v19.X, position.Y, v19.Z) * CFrame.Angles(0, v22, 0)
				root.AssemblyLinearVelocity = Vector3.new(v20.X, root.AssemblyLinearVelocity.Y, v20.Z)
				root.AssemblyAngularVelocity = Vector3.new(0, (v21 - v16) * 60, 0)
				local magnitude = v20.Magnitude
				controllerManager.MovingDirection = not (magnitude > 0.001) and Vector3.new(0, 0, 0) or v20 / magnitude
				controllerManager.BaseMoveSpeed = math.max(magnitude, 1)
				controllerManager.FacingDirection = root.CFrame.LookVector
				local activeController = controllerManager.ActiveController

				if activeController then
					controllerManager.ActiveController = nil
					controllerManager.ActiveController = activeController
				end

				strideAt(v11, st, tau, p) -- inferred equivalent call
			end
		end
	else
		v3 = nil
		v4 = nil
		v5 = nil
	end
end

function Playback.start(p)
	v = p.getAnimator
	v8 = MatchLink.route(Net:RemoteEvent("DribbleTouch"))
	v9 = MatchLink.route(Net:RemoteEvent(SkillMoves.PLAY))
	v10 = MatchLink.route(Net:RemoteEvent(SkillMoves.STOP))
	keepHook() -- inferred equivalent call
	Net:Connect(Placement.REMOTE, function(model)
		if typeof(model) ~= "Instance" or not model:IsA("Model") then
			return
		end

		local v11 = v(model)
		local v12 = v11 and object[v11]

		if model == LocalPlayer.Character then
			if v3 or v4 or v5 then
				endOwn(v11, true, false)
			end
		elseif v11 and (v12 or object3[v11]) then
			object[v11] = nil
			object3[v11] = nil
			local attribute = model:GetAttribute(SkillMoves.ATTRIBUTE)

			if type(attribute) == "string" then
				object2[model] = attribute
			end
		end
	end)

	Net:Connect(SkillMoves.STOP, function(p2)
		if v4 and p2 == v4.value then
			local character = LocalPlayer.Character
			local v11

			if character then
				v11 = v(character)
			end

			endOwn(v11, true, true)
		end
	end)

	RunService:BindToRenderStep("SkillMovesOwn", Enum.RenderPriority.Input.Value + 5, function(p2: number)
		local success, result = pcall(stepOwn, p2)

		if not success then
			warn("[SkillMoves] " .. tostring(result))
			local character = LocalPlayer.Character
			local v11

			if character then
				v11 = v(character)
			end

			endOwn(v11, true, true)
		end
	end)

	RunService:BindToRenderStep("SkillMovesSync", Enum.RenderPriority.Camera.Value - 2, function(p2: number)
		keepHook() -- inferred equivalent call
		local character = LocalPlayer.Character
		local v11 = now() -- inferred equivalent call

		for _, model in CollectionService:GetTagged("MannequinCharacter") do
			if not (model ~= character and model:IsA("Model")) then
				continue
			end

			local v12 = v(model)

			if not v12 then
				continue
			end

			local v13 = object[v12]

			if down(model, v12) then -- inferred equivalent call
				if v13 then
					object[v12] = nil
					object2[model] = v13.key
				end

				object3[v12] = nil
			else
				local attribute = model:GetAttribute(SkillMoves.ATTRIBUTE)
				local v14 = object2[model]

				if v14 ~= nil then
					if attribute == v14 then
						continue
					end

					object2[model] = nil
				end

				local v15 = object3[v12]

				if v15 and v15.key ~= attribute then
					object3[v12] = nil
					v15 = nil
				end

				local v16

				if v13 then
					v16 = v13.key
				end

				if attribute ~= v16 and not v15 then
					local decoded = SkillMoves.decode(attribute)
					local tr

					if decoded then
						tr = SkillMoves.track(decoded.name)
					end

					local v17

					if decoded and tr then
						local side = SkillMoves.side(tr, decoded.mirror)
						local touch = side.touches[1]
						local attribute2 = model:GetAttribute(Rules.ATTR_CHARACTER_ID)
						v17 = {
							play = decoded,
							tr = tr,
							side = side,
							by = not touch and 0.15 or math.max(touch.t, 0.1),
							own = false,
							key = attribute,
							id = type(attribute2) ~= "number" and 0 or attribute2,
							tau = -1,
							shownAt = nil,
							last = nil
						}
					end

					if
						v17
						and v13
						and v13.tau >= 0
						and v13.tau < v13.tr.duration
						and v11 - BallView.lateFor(v17.id) < v17.play.t0
					then
						object3[v12] = v17
						v15 = v17
					else
						local v18 = v13 and object[v12]

						if v18 then
							object[v12] = nil

							if v18.last and v12.enabled and not v12.physical then
								v12:blendFrom(v18.last, SkillMoves.BLEND_OUT, true)
							end

							v12.lastYaw = nil
						end

						object[v12] = v17
						v13 = v17
					end
				end

				if v15 and (not v13 or v11 - BallView.lateFor(v15.id) >= v15.play.t0) then
					object3[v12] = nil
					local v17 = v13 and object[v12]

					if v17 then
						object[v12] = nil

						if v17.last and v12.enabled and not v12.physical then
							v12:blendFrom(v17.last, SkillMoves.BLEND_OUT, true)
						end

						v12.lastYaw = nil
					end

					object[v12] = v15
					v13 = v15
				end

				if v13 then
					local tau = v11 - BallView.lateFor(v13.id) - v13.play.t0
					v13.tau = tau

					if v13.tr.duration <= tau then
						finish(v12, true) -- inferred equivalent call
						object2[model] = v13.key
					elseif tau >= 0 then
						strideAt(v12, v13, tau, p2) -- inferred equivalent call
					end
				end
			end
		end
	end)
end

return Playback