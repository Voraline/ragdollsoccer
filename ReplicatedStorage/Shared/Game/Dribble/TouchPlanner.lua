local BallPath = require(script.Parent:WaitForChild("BallPath"))
local Rules = require(script.Parent:WaitForChild("Rules"))
local Motion = require(script.Parent:WaitForChild("Motion"))

local v = { 0, 0.5 }
local v2 = { -1, 1 }

local Touch = Rules.Touch
local Stop = Rules.Stop
local BALL_RADIUS = Rules.BALL_RADIUS

local TouchPlanner = {}
TouchPlanner.debug = nil

local function flat(vector3: Vector3) -- 173 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function unit(vector3: Vector3, vector3_2: Vector3) -- 28 equivalent calls inferred from this helper
	local magnitude = vector3.Magnitude

	if magnitude > 0.0001 then
		return vector3 / magnitude
	end

	return vector3_2
end

local function angleBetween(vector: Vector3, vector3: Vector3) -- 37 equivalent calls inferred from this helper
	return (math.acos((math.clamp(vector:Dot(vector3), -1, 1))))
end

local function curve(list, magnitude: number)
	if magnitude <= list[1][1] then
		return list[1][2]
	end

	for i = 2, #list do
		local item = list[i]

		if magnitude <= item[1] then
			local item2 = list[i - 1]
			return item2[2] + (item[2] - item2[2]) * (magnitude - item2[1]) / (item[1] - item2[1])
		end
	end

	return list[#list][2]
end

TouchPlanner.curve = curve

function TouchPlanner.swings(data, p: number, p2: number, p3: number)
	local result = {}

	if not data.active or data.freq <= 0.05 then
		return result
	end

	local v3 = (1 - data.beta) / data.freq

	for i = 1, 2 do
		local v4 = (1 - (data.phase + v[i]) % 1) / data.freq

		for j = 0, 12 do
			local land = p + v4 + j / data.freq
			local v5 = land - (1 - p3) * v3

			if p2 < v5 - p then
				break
			end

			if p - 0.05 <= v5 and p < land then
				table.insert(result, { leg = i, touch = math.max(v5, p), land = land, k = j })
			end
		end
	end

	table.sort(result, function(a, b): boolean
		return a.touch < b.touch
	end)

	return result
end

local class = {}
class.__index = class
TouchPlanner.Planner = class

function TouchPlanner.new(seg)
	local self = setmetatable({}, class)
	self.seg = seg
	self.state = "Roll"
	self.next = nil
	self.count = 0
	self.mode = "Close"
	self.queued = nil
	self.assist = nil
	self.hold = nil
	self.lostSince = nil
	self.cutSince = nil
	self.cutFacing = nil
	self.cutSide = 0
	self.stopFacing = nil
	self.lastCutTime = nil
	self.holdPace = nil
	self.holdPaceAt = 0

	self.face = nil
	self.reverse = false
	self.kickHold = nil

	self.firstHold = nil
	self.handOver = nil
	return self
end

function class:setSegment(seg)
	self.seg = seg
	self.next = nil

	if seg.kind ~= "Stop" and seg.kind ~= "Hold" then
		self.state = "Roll"
		self.hold = nil
	end
end

function class.legTouches(data, p: number, p2)
	local v3 = {}
	local seg = data.seg

	if seg.leg ~= 0 and seg.part ~= "None" and p - seg.t0 < 0.4 then
		local v4 = flat(seg.v0) -- inferred equivalent call
		local leg = seg.leg
		local v5 = {
			at = seg.t0 - p,
			ball = seg.p0,
			part = seg.part,
			dir = 0
		}
		local dir

		if v4.Magnitude > 0.5 then
			dir = v4.Unit
		end

		v5.dir = dir
		v3[leg] = v5
	end

	local nextNode = data.next

	if nextNode then
		local t = nextNode.t

		if p - 0.05 <= t then
			v3[nextNode.leg] = {
				at = nextNode.t - p,
				ball = nextNode.point,
				part = nextNode.part,
				dir = nextNode.dir
			}
		end
	end

	local stopPlan = data.stopPlan

	if data.state == "Stop" and stopPlan then
		local land = stopPlan.land

		if p - 0.05 <= land then
			v3[stopPlan.leg] = {
				at = stopPlan.land - p,
				ball = BallPath.sample(seg, stopPlan.land, p2),
				part = "Sole"
			}
		end
	end

	return v3
end

function class.soleOn(data, p: number, p2)
	local seg = data.seg

	if seg.part == "Sole" and seg.leg ~= 0 and seg.t0 <= p and p < seg.t1 then
		return { leg = seg.leg, ball = BallPath.sample(seg, p, p2) }
	end

	local hold = data.hold

	if data.state == "Held" and hold then
		return { leg = hold.leg, ball = BallPath.sample(seg, p, p2) }
	end

	return nil
end

function class:firstTouch(data, vector3: Vector3, leg: number, p: string, kickHold: number?)
	local now = data.now
	local magnitude = data.input.Magnitude
	local v3 = magnitude > 0.1
	local dir = not v3 and Vector3.new(0, 0, 0) or data.input / magnitude
	local mode = v3 and data.sprint and data.vel.Magnitude > Touch.SprintMinSpeed and "Sprint" or "Close"
	local v4 = mode == "Sprint" and 3.2 or 1.6
	local trajectory = Motion.trajectory(
		data.pos,
		data.vel,
		dir * (data.topSpeed * math.min(magnitude, 1)),
		data.topSpeed,
		data.accelTime,
		data.decelTime,
		v4,
		data.turn,
		data.turnaround
	)
	local v5 = {}

	for _, v6 in TouchPlanner.swings(data.gait, now, v4, Touch.SwingShare) do
		if (kickHold or now) <= v6.touch then
			table.insert(v5, v6)
		end
	end

	self.mode = mode
	self.lastTouch = { leg = leg, land = now, k = 0 }

	if kickHold and now < kickHold then
		self.kickHold = kickHold

		if not v3 then
			dir = nil
		end

		self.firstHold = { dir = dir }
	end

	local nextNode = self:_chooseNext(data, trajectory, v5, now, vector3, mode)

	if not nextNode then
		return nil
	end

	local launch = self:_launch(data, now, vector3, Vector3.new(0, 0, 0), nextNode, leg, p, "Start")
	self.seg = launch
	self.next = nextNode
	self.count = 1
	self.lastTouchTime = now
	return launch
end

function class:queueRelease(vel: Vector3)
	self.queued = { vel = vel }
end

function class:holdTouches(kickHold: number)
	self.kickHold = kickHold
	self.next = nil
	self.stopPlan = nil
	self.queued = nil
end

local function ballSideLeg(data)
	local v3 = 8
	local v4 = nil

	for _, v5 in data.opponents or {} do
		local magnitude = flat(v5 - data.pos).Magnitude -- inferred equivalent call

		if not (magnitude < v3) then
			continue
		end

		v4 = v5
		v3 = magnitude
	end

	if not v4 then
		return Touch.PreferredLeg
	end

	local cross = data.facing:Cross(Vector3.new(0, 1, 0))
	return if (v4 - data.pos):Dot(cross) > 0 then 1 else 2
end

local function pressed(data, vector3: Vector3): boolean
	for _, v3 in data.opponents or {} do
		local vector = flat(v3 - data.pos) -- inferred equivalent call
		local magnitude = vector.Magnitude

		if
			magnitude < Touch.PressedDistance
			and magnitude > 0.1
			and vector:Dot(vector3) / magnitude > 0.766044443118978
		then
			return true
		end
	end

	return false
end

local object = setmetatable({}, { __mode = "k" })
local function holdPath(p) -- 3 equivalent calls inferred from this helper
	object[p] = true
	return p
end

local object2 = setmetatable({}, { __mode = "k" })
local function setPath(data, vector3: Vector3, p: number, vector3_2: Vector3, p2: number)
	local trajectory = Motion.trajectory(
		data.pos,
		data.vel,
		vector3,
		data.topSpeed,
		data.accelTime,
		data.decelTime,
		p,
		data.turn,
		data.turnaround
	)
	local count = #trajectory.pos
	local trajectory2 = Motion.trajectory(
		trajectory.pos[count],
		trajectory.vel[count],
		vector3_2,
		data.topSpeed,
		data.accelTime,
		data.decelTime,
		math.max(p2 - trajectory.horizon, 1 / 60),
		data.turn,
		data.turnaround
	)

	for i = 2, #trajectory2.pos do
		table.insert(trajectory.pos, trajectory2.pos[i])
		table.insert(trajectory.vel, trajectory2.vel[i])
	end

	object2[trajectory] = data.now + trajectory.horizon
	trajectory.horizon += trajectory2.horizon
	return trajectory
end

local function facingAt(data, p: number, vector3: Vector3?)
	if vector3 then
		return vector3
	end

	local facing = data.facing
	local turnSpeed = data.turnSpeed
	local v3

	if data.locked then
		v3 = data.view
	elseif data.input.Magnitude >= 0.05 then
		v3 = unit(flat(data.input), facing) -- inferred equivalent call
	end

	if not (turnSpeed and v3) then
		return facing
	end

	local v4 = angleBetween(facing, v3) -- inferred equivalent call

	if v4 < 0.001 then
		return facing
	end

	local v5 = math.min(turnSpeed * math.max(p - data.now, 0), v4)

	if not (facing:Cross(v3).Y >= 0) then
		v5 = -v5
	end

	return CFrame.Angles(0, v5, 0) * facing
end

function class:_spot(data, p, data2)
	local gait = data.gait
	local v3, v4 = Motion.at(p, data2.land - data.now)
	local magnitude = v4.Magnitude
	local v5 = object2[p]
	local vector

	if v5 and self.cutFacing then
		if data2.touch <= v5 then
			vector = self.cutFacing
		else
			vector = facingAt(data, data2.touch - (v5 - data.now), nil)
		end
	else
		local touch = data2.touch
		local v6

		if object[p] then
			v6 = self.cutFacing
		end

		vector = facingAt(data, touch, v6)
	end

	local cross = vector:Cross(Vector3.new(0, 1, 0))
	local tuning = data.tuning
	local v6 = curve(tuning.LandAhead, magnitude)
	local v7 = curve(tuning.StepWidth, magnitude)
	local v8 = math.max(gait.freq, 0.3)
	local v9 = v4 * (gait.beta / v8 * 0.5 * v6)

	if v9.Magnitude > tuning.MaxLandAhead then
		v9 = v9.Unit * tuning.MaxLandAhead
	end

	local v10 = v3 + v9 + cross * (v2[data2.leg] * v7)

	if magnitude > 2 then
		return v10, vector, cross, v4 / magnitude
	end

	return v10, vector, cross, vector
end

local v3 = {
	{ 0.3, 0.72 },
	{ 0.4, 0.59 },
	{ 0.5, 0.46 },
	{ 0.6, 0.33 },
	{ 0.7, 0.197 },
	{ 0.8, 0.078 },
	{ 0.88, 0 }
}
local function strideBehind(share: number)
	for i = 2, #v3 do
		local v4 = v3[i - 1]
		local v5 = v3[i]

		if share <= v5[1] then
			local v6 = math.clamp((share - v4[1]) / (v5[1] - v4[1]), 0, 1)
			return v4[2] + (v5[2] - v4[2]) * v6
		end
	end

	return 0
end

function class:_contact(data, p, data2, vector3: Vector3?)
	local spot, v4, v5, v6 = self:_spot(data, p, data2)
	local vector = unit(flat(vector3 or v4), v4) -- inferred equivalent call
	local vector2 = CFrame.Angles(0, -v2[data2.leg] * (data.tuning.ToeOut or 0), 0) * v4
	local cross = vector2:Cross(Vector3.new(0, 1, 0))
	local v7 = spot - v6 * 1.01

	if data2.share and data2.share < Touch.SwingShare then
		local _, v8 = Motion.at(p, data2.land - data.now)
		v7 -= v6 * (v8.Magnitude / math.max(data.gait.freq, 0.3) * strideBehind(data2.share))
	end

	local v8

	if vector:Dot(vector2) >= 0 then
		v8 = v7 + vector2 * 0.77 + vector * 0.24
	else
		local v9 = v7 + vector2 * 0.45

		if not (vector:Dot(cross) >= 0) then
			cross = -cross
		end

		v8 = v9 + cross * 0.24
	end

	local v9 = v8 + vector * BALL_RADIUS

	local v10 = vector:Dot(v4) < 0.9063077870366499
		and ((vector:Dot(v5) > 0) == (data2.leg == 1) and "Inside" or "Outside")
		or "Laces"

	return Vector3.new(v9.X, self.seg.p0.Y, v9.Z), v4, v10
end

local function pushFor(p: string, leg: number, vector: Vector3) -- 1 equivalent call inferred from this helper
	local cross = vector:Cross(Vector3.new(0, 1, 0))

	if p == "Inside" then
		return cross * -v2[leg]
	elseif p == "Outside" then
		return cross * v2[leg]
	end

	return nil
end

function class:_natural(p, p2, p3, p4: string, p5: string)
	local y = self.seg.p0.Y

	if p5 == "Side" or p5 == "Back" then
		local v4, v5 = Motion.at(p2, p3.touch - p.now)
		local v6

		if p5 == "Back" then
			v6 = Rules.Side.BackFront
		else
			v6 = Rules.Side.Front
		end

		local cross = p.facing:Cross(Vector3.new(0, 1, 0))
		local v7 = v4 + p.facing * v6 + cross * (v2[p3.leg] * 0.15)
		return Vector3.new(v7.X, y, v7.Z), unit(v5, p.facing) -- inferred equivalent call
	else
		local _, v4 = self:_spot(p, p2, p3)
		local contact, v5 = self:_contact(p, p2, p3, pushFor(p4, p3.leg, v4)) -- inferred equivalent call
		return contact, v5
	end
end

local function reachable(vector: Vector3, vector3: Vector3, value: number?, p: string?, flag: boolean?, flag2: boolean?): boolean
	local dot = vector:Dot(vector3)
	local magnitude = (vector - vector3 * dot).Magnitude
	local v4 = value or 1

	if flag2 then
		local reach = Rules.Glue.Reach
		return dot <= reach.Ahead * v4 and -dot <= reach.Back * v4 and magnitude <= reach.Side * v4
	elseif p == "Sprint" then
		return math.abs(dot) <= Touch.ReachAlong * v4 and magnitude <= Touch.ReachSide * v4
	else
		local v5 = if flag then Touch.CutReach else Touch.CloseReach
		return dot <= v5.Ahead * v4 and -dot <= v5.Back * v4 and magnitude <= v5.Side * v4
	end
end

function class:_justTouched(p, _): boolean
	local lastTouch = self.lastTouch
	return lastTouch ~= nil and lastTouch.leg == p.leg and lastTouch.k == p.k
end

local function sameSwing(data, data2, data3): boolean -- 6 equivalent calls inferred from this helper
	if data.leg ~= data2.leg then
		return false
	end

	if data.k == nil then
		return math.abs(data2.land - data.land) < 0.3 / math.max(data3.gait.freq, 0.5)
	end

	return data.k == data2.k
end

function class:_countLandings(p)
	local lastPhase = self.lastPhase
	local lastPhase2 = { (p.phase + v[1]) % 1, (p.phase + v[2]) % 1 }

	if lastPhase and p.active then
		for i = 1, 2 do
			if not (lastPhase2[i] < lastPhase[i] - 0.5) then
				continue
			end

			for _, v4 in { self.next, self.lastTouch, self.stopPlan } do
				if v4 and v4.leg == i and v4.k ~= nil then
					v4.k -= 1
				end
			end
		end
	end

	self.lastPhase = lastPhase2
end

function class:_chooseNext(data, p, items, p2: number, vector3: Vector3, p3: string, p4: number?, vector3_2: Vector3?, p5: number?, p6: number?)
	local v4 = ballSideLeg(data)
	local v5

	if self.count % Touch.OtherFootEvery == Touch.OtherFootEvery - 1 and p3 == "Close" then
		v5 = 3 - v4
	else
		v5 = v4
	end

	if p3 == "Back" then
		v5 = v4
	elseif p3 == "Side" then
		local cross = data.facing:Cross(Vector3.new(0, 1, 0))
		v5 = data.input:Dot(cross) > 0 and 1 or 2
	end

	if p3 == "Sprint" then
		local _, v6 = Motion.at(p, 0.5)

		if not p6 then
			if pressed(data, unit(v6, data.facing)) then -- inferred equivalent call
				p6 = Touch.SprintGapPressed
			else
				p6 = Touch.SprintGap
			end
		end
	else
		p6 = 0
	end

	local v6 = 1e999
	local nextNode = nil

	for _, item in items do
		local v7 = item.touch - p2

		if v7 < Touch.MinGap or self:_justTouched(item, data) then
			continue
		end

		local point, part

		if p3 == "Side" or p3 == "Back" then
			point = self:_natural(data, p, item, "Sole", p3)
			part = "Sole"
		else
			local v8
			point, v8, part = self:_contact(data, p, item, nil)
		end

		local magnitude = flat(point - (vector3_2 or vector3)).Magnitude -- inferred equivalent call
		local _, v8 = BallPath.solve(magnitude, item.touch - (p4 or p2), data.P, p5 or Touch.MaxLaunch)

		if not v8 then
			continue
		end

		local v9

		if p3 == "Sprint" then
			v9 = math.abs(v7 - p6) + (item.leg == v5 and 0 or Touch.SprintOtherFoot)
		elseif p3 == "Side" or p3 == "Back" then
			if item.leg == v5 and v7 <= Touch.SideMaxGap then
				v9 = v7 - 10
			else
				v9 = v7
			end
		else
			v9 = v7 + (item.leg == v5 and 0 or Touch.OtherFootDelay)
		end

		if v9 < v6 then
			nextNode = {
				leg = item.leg,
				t = item.touch,
				land = item.land,
				point = point,
				part = part,
				kind = p3 == "Sprint" and "Push" or "Tap",
				err = Vector3.new(0, 0, 0),
				k = item.k
			}
			v6 = v9
		end

		if p3 ~= "Sprint" and v7 > 1.5 then
			break
		end
	end

	return nextNode
end

function class:_fallbackPlan(data, p, p2: string, p3: number, leg: number, p4: number, vector3: Vector3?, p5: number?, p6: number?)
	local function at(p7: number)
		local v4, v5 = Motion.at(p, p7)

		if p2 == "Side" or p2 == "Back" then
			local facing = data.facing
			local v6

			if p2 == "Back" then
				v6 = Rules.Side.BackFront
			else
				v6 = Rules.Side.Front
			end

			return v4 + facing * v6
		end

		return v4 + unit(v5, data.facing) * (math.min(v5.Magnitude * 0.06, data.tuning.MaxLandAhead) + 1.9 + Touch.Ahead.Laces - 0.9) -- inferred equivalent call
	end

	local v4 = at(p3)

	if vector3 and p6 and Touch.ReachSoonest then
		local v5 = (p5 or data.now) - data.now

		while p3 - 0.05 >= Touch.ReachSoonest do
			if select(2, BallPath.solve(flat(v4 - vector3).Magnitude, p3 - v5, data.P, p6)) then -- inferred equivalent call
				break
			end

			p3 -= 0.05
			v4 = at(p3)
		end
	end

	return {
		leg = leg,
		t = data.now + p3,
		land = data.now + p3 + 0.05,
		point = Vector3.new(v4.X, p4, v4.Z),
		part = (p2 == "Side" or p2 == "Back") and "Sole" or "Laces",
		kind = "Tap",
		err = Vector3.new(0, 0, 0)
	}
end

function class:_launch(data, p: number, vector3: Vector3, vector3_2: Vector3, data2, leg: number, part: string, kind: string, p2: number?, vector3_3: Vector3?, value: number?)
	local v4 = {
		pid = self.seg.pid,
		seq = self.seg.seq + 1,
		leg = leg,
		part = part,
		kind = kind,
		stride = data.stride or 0,
		root = flat(data.pos), -- inferred equivalent call
		nleg = data2.leg,
		nt = data2.t
	}

	if p2 and p2 > 0.02 and vector3_3 then
		local v5 = p + p2
		local v6 = vector3 + flat(vector3_3) * p2 -- inferred equivalent call

		local v7 = flat(data2.point - v6) -- inferred equivalent call
		local solve = BallPath.solve
		local magnitude = v7.Magnitude
		local v8 = math.max(data2.t - v5, 0.05)
		local p3 = data.P
		local v9

		if kind == "Start" then
			v9 = Touch.StartMaxLaunch
		else
			v9 = Touch.MaxLaunch
		end

		local v10 = solve(magnitude, v8, p3, (math.min(v9, value or 1e999)))
		local v11 = unit(v7, unit(vector3_3, data.facing)) * v10 -- inferred equivalent call
		return BallPath.carry(v4, p, vector3, vector3_2, v5, v6, v11)
	else
		local v5 = flat(data2.point - vector3) -- inferred equivalent call
		local solve = BallPath.solve(
			v5.Magnitude,
			math.max(data2.t - p, 0.05),
			data.P,
			(math.min(Touch.MaxLaunch, value or 1e999))
		)
		return BallPath.kick(v4, p, vector3, unit(v5, data.facing) * solve) -- inferred equivalent call
	end
end

function class:_planStop(data, items, vector3: Vector3)
	local v4 = math.max(data.vel:Dot(vector3), 0)

	local v5 = math.max(data.topSpeed, 1)
	local v6 = v5 / math.max(data.decelTime, 0.02)
	local v7 = math.max(data.accelTime, 0.02)
	local v8 = math.max(v5, v4)
	local stopPlan = self.stopPlan
	local v9 = nil
	local v10 = 0

	for _, item in items do
		local v11 = item.land - data.now

		if v11 <= 0 then
			continue
		end

		local v12

		if stopPlan == nil or stopPlan.leg ~= item.leg then
			v12 = false
		elseif stopPlan.k == nil then
			v12 = math.abs(item.land - stopPlan.land) < 0.3 / math.max(data.gait.freq, 0.5)
		else
			v12 = stopPlan.k == item.k
		end

		local dot = (BallPath.sample(self.seg, item.land, data.P) - data.pos):Dot(vector3)
		local v13 = nil
		local v14 = 1e999

		for i = 0, 20 do
			local v15 = v8 * i / 20
			local v16 = math.abs(v15 - v4)

			if v11 < Stop.ApproachMin and v16 > 2 then
				continue
			end

			local v17

			if v15 < 0.001 then
				v17 = v6
			else
				v17 = math.max(v5, v15) / v7
			end

			local v18 = v16 / v17
			local v19, v20

			if v18 <= v11 then
				v19 = (v4 + v15) * 0.5 * v18 + v15 * (v11 - v18)
				v20 = v15
			else
				if not (v4 < v15) then
					v17 = -v17
				end

				v20 = v4 + v17 * v11
				v19 = (v4 + v20) * 0.5 * v11
			end

			local v21 = dot - v19
			local v22 = math.max(
				math.max(Stop.SoleMin, v20 * v20 / (v6 * 2) + Stop.StandAhead - Stop.MaxGive) - v21,
				v21 - Stop.SoleMax,
				0
			)

			if not (v22 < v14 - 1e-6) then
				continue
			end

			if v22 == 0 then
				v14 = v22
				v13 = v15
				break
			end

			v14 = v22
			v13 = v15
		end

		if v13 and v12 and v14 <= 0.6 then
			return item, v13
		end

		if not v13 or v14 ~= 0 or v9 then
			continue
		end

		v10 = v13
		v9 = item
	end

	return v9, v10
end

function class:_planStopFront(data, items, vector3: Vector3)
	local v4 = math.max(data.vel:Dot(vector3), 0)
	local v5 = math.max(data.topSpeed, 1)
	local v6 = v5 / math.max(data.decelTime, 0.02)
	local v7 = math.max(data.accelTime, 0.02)
	local cross = data.facing:Cross(Vector3.new(0, 1, 0))
	local stopPlan = self.stopPlan
	local v8 = nil
	local v9 = 0

	for _, item in items do
		local v10 = item.land - data.now
		local v11

		if stopPlan == nil or stopPlan.leg ~= item.leg then
			v11 = false
		elseif stopPlan.k == nil then
			v11 = math.abs(item.land - stopPlan.land) < 0.3 / math.max(data.gait.freq, 0.5)
		else
			v11 = stopPlan.k == item.k
		end

		if v10 <= 0 or not (not (v10 < 0.08) or v11) then
			continue
		end

		local v12 = flat(BallPath.sample(self.seg, item.land, data.P) - data.pos) -- inferred equivalent call
		local v13 = v11 and 0.4 or 0
		local v14 = 1e999
		local v15 = nil

		for i = 0, 20 do
			local v16 = v4 * i / 20
			local v17

			if v16 < 0.001 then
				v17 = v6
			else
				v17 = math.max(v5, v16) / v7
			end

			local v18 = (v4 - v16) / v17
			local v19

			if v18 <= v10 then
				v19 = (v4 + v16) * 0.5 * v18 + v16 * (v10 - v18)
			else
				v19 = (v4 * 2 - v17 * v10) * 0.5 * v10
			end

			local vector = v12 - vector3 * v19
			local dot = vector:Dot(data.facing)
			local v20 = math.abs((vector:Dot(cross)))

			if not (0.7 - v13 <= dot and dot <= v13 + 2.6 and v20 <= v13 + 0.9) then
				continue
			end

			local v21

			if self.reverse then
				v21 = v16
			else
				v21 = math.abs(dot - Rules.Side.Front) + v20
			end

			if not (v21 < v14 - 1e-6) then
				continue
			end

			v15 = v16
			v14 = v21
		end

		if v15 and v11 then
			return item, v15
		end

		if not v15 or v8 then
			continue
		end

		v9 = v15
		v8 = item
	end

	return v8, v9
end

function class:_fireStop(data, leg: number, pos: Vector3, vector3: Vector3, vector3_2: Vector3, flag: boolean?)
	local seg = self.seg
	local now = data.now
	self.stopPlan = nil
	self.next = nil

	if self.queued then
		local queued = self.queued
		self.queued = nil
		self.state = "Roll"
		return { kind = "Release", pos = pos, vel = queued.vel, reason = "pass" }
	else
		local magnitude = data.vel.Magnitude
		local magnitude2 = vector3.Magnitude
		local v4 = math.max(data.topSpeed, 1) / math.max(data.decelTime, 0.02)
		local v5 = data.pos + data.vel * (magnitude / (v4 * 2))
		local v6 = (v5 + vector3_2 * Stop.StandAhead - pos):Dot(vector3_2)
		local stopFront = self.stopFront

		if stopFront then
			local v7

			if stopFront == "Back" then
				v7 = Rules.Side.BackFront
			else
				v7 = Rules.Side.Front
			end

			v6 = (v5 + data.facing * v7 - pos):Dot(vector3_2)
		end

		self.stopFront = nil
		local v7 = if flag then Stop.DragMaxCarry else Stop.MaxGive
		local v8 = math.clamp(v6, 0.1, v7)

		if not stopFront and magnitude2 > 0.5 and (data.pos - pos):Dot(vector3_2) > 0.3 then
			v8 = math.clamp((v5 - vector3_2 * Stop.StandAhead - pos):Dot(vector3_2), 0.02, v7)
		end

		if magnitude2 < 1 then
			v8 = math.min(v8, 0.3)
		end

		local v9 = v8 * 2 / math.max(magnitude2, 0.1)
		local v10 = if flag then Stop.OnBallCarry else Stop.MaxCarry
		local v11 = math.clamp(v9, 0.02, v10)
		local point = pos + vector3_2 * v8
		local v12 = {
			pid = seg.pid,
			seq = seg.seq + 1,
			leg = leg,
			part = "Sole",
			kind = "Stop",
			stride = data.stride or 0,
			root = flat(data.pos), -- inferred equivalent call
			nleg = 0,
			nt = now
		}

		if vector3.Magnitude > Touch.MaxLaunch then
			vector3 = vector3.Unit * Touch.MaxLaunch
		end

		local carry = BallPath.carry(v12, now, pos, vector3, now + v11, point, Vector3.new(0, 0, 0))
		self.seg = carry
		self.state = "Held"
		self.hold = { leg = leg, point = point, facing = data.facing }
		self.count += 1
		self.assist = { target = Vector3.new(0, 0, 0) }
		return { kind = "Touch", seg = carry }
	end
end

function class:_chaseToStop(data, items, pos: Vector3, vector3: Vector3, vector3_2: Vector3, p: number)
	local now = data.now
	local p2 = data.P
	local seg = self.seg
	local magnitude = data.vel.Magnitude
	local v4 = math.max(data.topSpeed, 1) / math.max(data.decelTime, 0.02)
	local v5 = data.pos + data.vel * (magnitude / (v4 * 2))
	local vector = flat(BallPath.sample(seg, math.min(BallPath.restTime(seg, p2), now + 30), p2) - v5) -- inferred equivalent call

	if
		vector:Dot(vector3_2) <= Stop.SoleReach + 0.4
		and (vector - vector3_2 * vector:Dot(vector3_2)).Magnitude <= Stop.SoleReach
	then
		self.next = nil
		self.assist = { target = Vector3.new(0, 0, 0) }
		return nil
	else
		local v6 = math.min(
			vector3.Magnitude + 3,
			(math.max(data.topSpeed, magnitude, self.stopSpeed or 0, Rules.Move.CatchUpSpeed))
		)

		if self.reverse then
			v6 = math.min(
				vector3.Magnitude + Stop.TurnBackBurst,
				math.max(data.topSpeed, magnitude, self.stopSpeed or 0, Rules.Move.CatchUpSpeed) + Stop.TurnBackBurst
			)
		end

		local v7 = math.min(p / math.max(v6, 1), 1.5)
		local target = unit(flat(BallPath.sample(seg, now + v7, p2) - data.pos), vector3_2) * v6 -- inferred equivalent call
		self.assist = { target = target }

		local trajectory = Motion.trajectory(
			data.pos,
			data.vel,
			target,
			data.topSpeed,
			data.accelTime,
			data.decelTime,
			1.6,
			data.turn,
			data.turnaround
		)

		local nextNode2 = nil
		local nextNode = self.next

		if nextNode and nextNode.kind == "Cushion" then
			for _, item in items do
				if sameSwing(nextNode, item, data) then -- inferred equivalent call
					local natural, v8 = self:_natural(data, trajectory, item, nextNode.part, "Close")
					local sample = BallPath.sample(seg, item.touch, p2)
					local vector2 = flat(sample - natural) -- inferred equivalent call
					local v9 = Touch.KeepReach * (math.max(item.touch - now, 0) * 0.5 + 1)
					local dot = vector2:Dot(v8)
					local magnitude2 = (vector2 - v8 * dot).Magnitude
					local v10 = v9 or 1

					local closeReach = Touch.CloseReach
					local v11

					if dot <= closeReach.Ahead * v10 and -dot <= closeReach.Back * v10 then
						v11 = magnitude2 <= closeReach.Side * v10
					else
						v11 = false
					end

					if v11 then
						nextNode2 = {
							leg = item.leg,
							t = item.touch,
							land = item.land,
							point = sample,
							part = nextNode.part,
							kind = "Cushion",
							err = vector2,
							k = item.k
						}
					end

					break
				end
			end
		end

		if not nextNode2 then
			nextNode2 = self:_redesignate(data, items, trajectory, "Close", false, vector3_2, vector3_2, 1.6, nil)

			if nextNode2 then
				nextNode2.kind = "Cushion"
			end
		end

		self.next = nextNode2

		if not nextNode2 or now < nextNode2.t - 0.0001 then
			return nil
		end

		if self.queued then
			local queued = self.queued
			self.queued = nil
			self.next = nil
			self.state = "Roll"
			return { kind = "Release", pos = pos, vel = queued.vel, reason = "pass" }
		else
			local vector2 = flat(v5 + vector3_2 * Stop.CushionAhead - pos) -- inferred equivalent call
			local v8 = unit(vector2, vector3_2) -- inferred equivalent call
			local v9 = vector2.Magnitude

			if vector2:Dot(vector3_2) < 0.2 then
				v8 = vector3_2
				v9 = 0.2
			end

			local solve = BallPath.solve(v9, 30, p2, Touch.MaxLaunch)
			local v10 = {
				pid = seg.pid,
				seq = seg.seq + 1,
				leg = nextNode2.leg,
				part = nextNode2.part,
				kind = "Tap",
				stride = data.stride or 0,
				root = flat(data.pos), -- inferred equivalent call
				nleg = 0,
				nt = now
			}
			local seg2 = BallPath.kick(v10, now, pos, v8 * solve)
			self.seg = seg2
			self.next = nil
			self.count += 1
			self.lastTouch = { leg = nextNode2.leg, land = nextNode2.land, k = nextNode2.k }
			self.lastTouchTime = now
			self.assist = { target = Vector3.new(0, 0, 0) }
			return { kind = "Touch", seg = seg2 }
		end
	end
end

function class:_redesignate(data, items, p, p2: string, flag: boolean, vector3: Vector3, _: Vector3, p3: number, p4, p5: number?, p6: number?, flag2: boolean?)
	local now = data.now
	local seg = self.seg
	local p7 = data.P
	local v4 = nil
	local v5 = 1e999
	local lastTouchTime = self.lastTouchTime or -1e999

	local v6 = nil

	if (flag or flag2) and (p2 == "Close" or p2 == "Sprint") then
		local gait = data.gait
		local v7 = (1 - gait.beta) / math.max(gait.freq, 0.05)
		local v8 = {}

		for _, item in items do
			table.insert(v8, item)

			for _, cutShare in Touch.CutShares do
				local touch = item.land - (1 - cutShare) * v7

				if now + Touch.CutSoonest <= touch and touch < item.touch - 0.02 then
					table.insert(v8, {
						leg = item.leg,
						k = item.k,
						land = item.land,
						touch = touch,
						share = cutShare
					})
				end
			end
		end

		table.sort(v8, function(a, b): boolean
			return a.touch < b.touch
		end)
		items = v8
	end

	for _, item in items do
		if p3 < item.touch - now or p6 and p6 < item.touch then
			break
		end

		if p5 and item.touch < p5 then
			continue
		end

		if v6 and item.touch - v6.t > Touch.CrossWait then
			break
		end

		if self:_justTouched(item, data) then
			continue
		end

		local sample = BallPath.sample(seg, item.touch, p7)
		local part, v7, v8, v9

		if p2 == "Side" or p2 == "Back" then
			part = "Sole"
			v7, v8 = self:_natural(data, p, item, part, p2)
			v9 = data.facing
		else
			local v10

			if flag then
				v10 = vector3
			end

			v7, v8, part = self:_contact(data, p, item, v10)
			v9 = v8
		end

		local vector = flat(sample - v7) -- inferred equivalent call
		local dot = vector:Dot(v8)

		if TouchPlanner.debug then
			TouchPlanner.debug(string.format(
				"    cand leg=%d k=%d in=%.2f part=%s along=%.2f side=%.2f",
				item.leg,
				item.k,
				item.touch - now,
				part,
				dot,
				(vector - v8 * dot).Magnitude
			))
		end

		if not (reachable(vector, v8, nil, p2, flag, flag2) and (p2 ~= "Sprint" or flag or flag2 or not (item.touch - lastTouchTime < Touch.SprintMinGap and -Touch.ReachAlong * 0.5 < dot))) then
			continue
		end

		local v10

		if p4 == nil or p2 ~= "Sprint" then
			v10 = false
		else
			v10 = not flag
		end

		local v11

		if v10 then
			v11 = math.abs(item.touch - p4.t)
		else
			v11 = item.touch - now
		end

		local v12 = {
			leg = item.leg,
			t = item.touch,
			land = item.land,
			point = sample,
			part = part,
			kind = flag and "Cut" or p2 == "Sprint" and "Push" or "Tap",
			err = vector,
			k = item.k,
			dir = 0,
			share = 0
		}
		local dir

		if flag then
			dir = vector3
		end

		v12.dir = dir
		v12.share = item.share

		if flag2 then
			local dot2 = vector:Dot(v8)
			local magnitude = (vector - v8 * dot2).Magnitude

			local cutReach = Touch.CutReach
			local v13

			if dot2 <= cutReach.Ahead * 1 and -dot2 <= cutReach.Back * 1 then
				v13 = magnitude <= cutReach.Side * 1
			else
				v13 = false
			end

			if not v13 then
				v12.stretch = true
			end
		end

		if flag then
			v8 = vector3
		end

		if self:_crosses(data, p, item, sample, v9, part, v8) > Touch.CrossTouch then
			if v10 then
				v11 += Touch.CrossWait
			else
				v6 = v6 or v12
				continue
			end
		end

		if not (v11 < v5) then
			continue
		end

		if v10 then
			v4 = v12
			v5 = v11
		else
			v4 = v12
			break
		end
	end

	if v4 then
		return v4
	end

	return if not p5 then v6 else nil
end

function class:_crosses(p, p2, p3, vector3: Vector3, vector: Vector3, p4: string, vector3_2: Vector3)
	local v4 = Motion.at(p2, p3.touch - p.now)
	local cross = vector:Cross(Vector3.new(0, 1, 0))
	local dot = flat(vector3 - v4):Dot(cross) -- inferred equivalent call

	if p4 ~= "Sole" then
		dot -= flat(vector3_2):Dot(cross) * (0.24 + BALL_RADIUS) -- inferred equivalent call
	end

	return -v2[p3.leg] * dot
end

local frozen = table.freeze({})

local function openEnds(data, vector3: Vector3)
	local v4 = false
	local v5 = false

	for _, v6 in data.mouths or frozen do
		if not (vector3.Z > v6.zLo and vector3.Z < v6.zHi) then
			continue
		end

		if v6.side > 0 then
			v5 = true
		else
			v4 = true
		end
	end

	return v4, v5
end

local function wallInput(walls, pos: Vector3, vel: Vector3, input: Vector3, sample: Vector3)
	local walls2 = Rules.Walls
	local vector = input

	local v4 = false
	local v5 = false
	local v6

	if walls.mouths == nil then
		v6 = false
	else
		v6 = #walls.mouths > 0
	end

	local function off(vector3: Vector3, p: number, flag: boolean)
		local dot = vector:Dot(vector3)

		if dot < 0 then
			local v7 = walls2.Keep

			if flag then
				local vector2 = flat(sample - pos) -- inferred equivalent call
				local v8 = -vector2:Dot(vector3)
				local magnitude = (vector2 + vector3 * v8).Magnitude
				local v9 = math.clamp((walls2.Across[2] - magnitude) / (walls2.Across[2] - walls2.Across[1]), 0, 1) * math.clamp(
					(v8 - walls2.Ahead[1]) / (walls2.Ahead[2] - walls2.Ahead[1]),
					0,
					1
				)

				local magnitude2 = input.Magnitude
				local v10 = math.max(
					v9,
					(math.clamp(
						((not (magnitude2 > 0.001) and 0 or -input:Dot(vector3) / magnitude2) - walls2.Push[1]) / (walls2.Push[2] - walls2.Push[1]),
						0,
						1
					))
				)
				v7 = walls2.Keep * v10 - walls2.Out * (1 - v10)
			end

			local v8 = math.clamp((p - math.max(-vel:Dot(vector3), 0) * walls2.Look - v7) / walls2.Ramp, 0, 1)

			if v8 < 1 then
				vector -= vector3 * (dot * (1 - v8))

				if vector3.X == 0 then
					v5 = true
				else
					v4 = true
				end
			end
		end
	end
	local v7, v8 = openEnds(walls, pos)

	if not v7 then
		off(Vector3.new(1, 0, 0), pos.X - walls.lo.X, v6)
	end

	if not v8 then
		off(-Vector3.new(1, 0, 0), walls.hi.X - pos.X, v6)
	end

	off(Vector3.new(0, 0, 1), pos.Z - walls.lo.Z, v6)
	off(-Vector3.new(0, 0, 1), walls.hi.Z - pos.Z, v6)

	for _, net in walls.nets do
		local v9

		if pos.X > net.lo.X then
			v9 = pos.X < net.hi.X
		else
			v9 = false
		end

		local v10

		if pos.Z > net.lo.Z then
			v10 = pos.Z < net.hi.Z
		else
			v10 = false
		end

		if v9 and not v10 then
			if pos.Z <= net.lo.Z then
				local v11 = net.lo.Z - pos.Z
				local dot = vector:Dot(-Vector3.new(0, 0, 1))

				if dot < 0 then
					local keep = walls2.Keep

					local v12 = math.clamp(
						(v11 - math.max(-vel:Dot(-Vector3.new(0, 0, 1)), 0) * walls2.Look - keep) / walls2.Ramp,
						0,
						1
					)

					if v12 < 1 then
						vector -= -Vector3.new(0, 0, 1) * (dot * (1 - v12))

						v5 = true
					end
				end
			else
				local v11 = pos.Z - net.hi.Z
				local dot = vector:Dot(Vector3.new(0, 0, 1))

				if dot < 0 then
					local keep = walls2.Keep

					local v12 = math.clamp(
						(v11 - math.max(-vel:Dot(Vector3.new(0, 0, 1)), 0) * walls2.Look - keep) / walls2.Ramp,
						0,
						1
					)

					if v12 < 1 then
						vector -= Vector3.new(0, 0, 1) * (dot * (1 - v12))

						v5 = true
					end
				end
			end
		elseif v10 and not v9 then
			if pos.X <= net.lo.X and net.open > 0 then
				local v11 = net.lo.X - pos.X
				local dot = vector:Dot(-Vector3.new(1, 0, 0))

				if dot < 0 then
					local keep = walls2.Keep

					local v12 = math.clamp(
						(v11 - math.max(-vel:Dot(-Vector3.new(1, 0, 0)), 0) * walls2.Look - keep) / walls2.Ramp,
						0,
						1
					)

					if v12 < 1 then
						vector -= -Vector3.new(1, 0, 0) * (dot * (1 - v12))

						v4 = true
					end
				end
			elseif pos.X >= net.hi.X and net.open < 0 then
				local v11 = pos.X - net.hi.X
				local dot = vector:Dot(Vector3.new(1, 0, 0))

				if dot < 0 then
					local keep = walls2.Keep

					local v12 = math.clamp(
						(v11 - math.max(-vel:Dot(Vector3.new(1, 0, 0)), 0) * walls2.Look - keep) / walls2.Ramp,
						0,
						1
					)

					if v12 < 1 then
						vector -= Vector3.new(1, 0, 0) * (dot * (1 - v12))

						v4 = true
					end
				end
			end
		end
	end

	if not (v4 or v5) then
		return vector
	end

	local vector3 = Vector3.new(not v4 and 0 or vector.X, 0, not v5 and 0 or vector.Z)
	local v9 = vector - vector3
	local magnitude = v9.Magnitude

	if magnitude > 0.001 then
		v9 *= math.min(math.sqrt((math.max(input.Magnitude ^ 2 - vector3.Magnitude ^ 2, 0))), magnitude * walls2.Along) / magnitude
	end

	vector = v9 + vector3

	if vector.Magnitude < walls2.Stop then
		vector = Vector3.new(0, 0, 0)
	end

	return vector
end

local function pastLines(walls, pos: Vector3, vel: Vector3, target: Vector3)
	if not (walls.mouths and #walls.mouths > 0) then
		return target
	end

	local walls2 = Rules.Walls
	local vector = target
	local function cap(vector3: Vector3, p: number)
		local dot = vector:Dot(vector3)

		if dot < 0 then
			local v4 = p - math.max(-vel:Dot(vector3), 0) * walls2.Look
			vector -= vector3 * (dot * (1 - math.clamp((v4 + walls2.Out) / walls2.CapRamp, 0, 1)))
		end
	end
	local v4, v5 = openEnds(walls, pos)

	if not v4 then
		cap(Vector3.new(1, 0, 0), pos.X - walls.lo.X)
	end

	if not v5 then
		cap(-Vector3.new(1, 0, 0), walls.hi.X - pos.X)
	end

	cap(Vector3.new(0, 0, 1), pos.Z - walls.lo.Z)
	cap(-Vector3.new(0, 0, 1), walls.hi.Z - pos.Z)
	return vector
end

function class:_sprintSet(data, p, vector: Vector3, vector3: Vector3, p2: number, p3: number, vector3_2: Vector3, p4: number)
	local now = data.now
	local vector2 = unit(flat(data.vel), vector) -- inferred equivalent call
	local cross = vector2:Cross(Vector3.new(0, 1, 0))

	if Touch.MaxCut < p2 then
		local v4

		if vector:Cross(vector3).Y >= 0 then
			v4 = Touch.MaxCut
		else
			v4 = -Touch.MaxCut
		end

		vector3 = CFrame.Angles(0, v4, 0) * vector
	end

	local v4 = math.max(p3, 4)
	local sample = BallPath.sample(self.seg, now + Touch.SprintSet, data.P)

	local v5 = {}

	for _, off in Touch.SprintSetSide do
		for i = v4 * 0.8, Touch.SprintBurst do
			table.insert(v5, {
				sp = i,
				off = off,
				cost = math.abs(i - v4) * 0.1 + math.abs(off) * 0.5 + (i < v4 and 0.3 or 0)
			})
		end
	end

	table.sort(v5, function(a, b): boolean
		return a.cost < b.cost
	end)

	local v6 = now + Touch.SprintSet - Touch.SprintSetEarly
	local cutSetUntil = now + Touch.SprintSet + Touch.SprintSetLate
	local v7 = unit(flat(data.facing), vector2) -- inferred equivalent call
	local nextNode = nil
	local setVel = nil
	local v8 = 1e999
	local function search(sample2: Vector3, p5: number)
		for _, v9 in v5 do
			local cost = v9.cost

			if v8 <= cost then
				break
			end

			local v10 = unit(flat(sample2 + cross * v9.off - data.pos), vector2) * v9.sp -- inferred equivalent call
			local redesignate = self:_redesignate(
				data,
				p,
				setPath(data, v10, p5 - now, vector3_2, p4),
				"Sprint",
				true,
				vector3,
				vector,
				p4,
				nil,
				v6,
				p5
			)

			if not redesignate then
				continue
			end

			local err = redesignate.err or Vector3.new(0, 0, 0)
			local dot = err:Dot(v7)
			local v11 = math.max(math.abs(dot) / Touch.ReachAlong, (err - v7 * dot).Magnitude / Touch.ReachSide)
			local v12 = v9.cost + Touch.SprintSetMargin * v11

			if not (v12 < v8) then
				continue
			end

			nextNode = redesignate
			setVel = v10
			v8 = v12
		end
	end
	search(sample, cutSetUntil)

	if not nextNode and Touch.SprintSetLater > 0 then
		cutSetUntil += Touch.SprintSetLater
		search(BallPath.sample(self.seg, cutSetUntil, data.P), cutSetUntil)

		if nextNode then
			cutSetUntil = math.min(cutSetUntil, nextNode.t + Touch.SprintSetLate)
		end
	end

	if nextNode then
		nextNode.held = true
		self.next = nextNode
		self.cutSetUntil = cutSetUntil
		self.setVel = setVel
	end
end

local Glue = Rules.Glue

function TouchPlanner.isGlue(p): boolean
	return p.kind == "Glue"
end

function class:_clearance(p, p2, p3, p4: number)
	local now = p.now
	local p5 = p.P
	local v4 = p4 - now
	local total = 1 / 30
	local minMagnitude = 1e999

	while total <= v4 + 1e-6 do
		minMagnitude = math.min(
			minMagnitude,
			flat(BallPath.sample(p3, now + total, p5) - Motion.at(p2, total)).Magnitude -- inferred equivalent call
		)
		total += 1 / 30
	end

	return minMagnitude
end

function class:_throughBody(p, p2, p3, p4: number): boolean
	return self:_clearance(p, p2, p3, (math.min(p4, p.now + Glue.ClearFor))) < Glue.Clear
end

local Feet = Rules.Feet

function class:_strays(p, p2, p3, p4: number)
	local now = p.now
	local p5 = p.P
	local total = 0

	while now + total <= p4 + 1e-6 do
		local v4, v5 = Motion.at(p2, total)
		local v6 = flat(v5) -- inferred equivalent call

		if v6.Magnitude > Feet.MinSpeed then
			local unit2 = v6.Unit
			local vector = flat(BallPath.sample(p3, now + total, p5) - v4) -- inferred equivalent call
			local dot = vector:Dot(unit2)

			if dot < Feet.Lead or (vector - unit2 * dot).Magnitude > math.max(Feet.Side, dot * Feet.SideShare) then
				return now + total
			end
		end

		total += 1 / 30
	end

	return nil
end

function class:_atShares(p, items, p2: number, p3: number, p4: number)
	local gait = p.gait
	local result = {}

	if not gait.active or gait.freq <= 0.05 then
		return result
	end

	local v4 = (1 - gait.beta) / gait.freq

	for _, item in items do
		if self:_justTouched(item, p) then
			continue
		end

		local fromShare = Feet.FromShare

		while fromShare <= Feet.ToShare + 1e-6 do
			local touch = item.land - (1 - fromShare) * v4

			if p2 <= touch and touch <= p3 then
				table.insert(result, {
					leg = item.leg,
					k = item.k,
					land = item.land,
					touch = touch,
					share = fromShare
				})
			end

			fromShare += p4
		end
	end

	table.sort(result, function(a, b): boolean
		return a.touch < b.touch
	end)

	return result
end

function class:_soonest(data, p, p2, p3: string, flag: boolean, vector3: Vector3, p4: number)
	local v4 = self:_atShares(
		data,
		p,
		math.max(data.now + Feet.Soonest, (self.lastTouchTime or -1e999) + Feet.AfterTouch),
		p4,
		Feet.ShareStep
	)
	local v5 = nil
	local v6 = 1e999
	local v7 = 0

	for _, v8 in v4 do
		if v5 and v8.touch - v5.t > Touch.CrossWait then
			break
		end

		local sample = BallPath.sample(self.seg, v8.touch, data.P)
		local v9

		if flag then
			v9 = vector3
		end

		local contact, v10, part = self:_contact(data, p2, v8, v9)
		local vector = flat(sample - contact) -- inferred equivalent call

		if vector.Magnitude < v6 then
			v6 = vector.Magnitude
			v7 = v8.touch - data.now
		end

		local dot = vector:Dot(v10)
		local magnitude = (vector - v10 * dot).Magnitude

		local cutReach = Touch.CutReach
		local v11

		if dot <= cutReach.Ahead * 1 and -dot <= cutReach.Back * 1 then
			v11 = magnitude <= cutReach.Side * 1
		else
			v11 = false
		end

		if not v11 then
			continue
		end

		local result = {
			leg = v8.leg,
			t = v8.touch,
			land = v8.land,
			point = sample,
			part = part,
			kind = flag and "Cut" or p3 == "Sprint" and "Push" or "Tap",
			err = vector,
			k = v8.k,
			dir = 0,
			share = 0
		}
		local dir

		if flag then
			dir = vector3
		end

		result.dir = dir
		result.share = v8.share
		local v12 = if flag then vector3 else v10

		if self:_crosses(data, p2, v8, sample, v10, part, v12) <= Touch.CrossTouch then
			return result
		end

		v5 = v5 or result
	end

	if TouchPlanner.debug and not v5 then
		local vector = flat(BallPath.sample(self.seg, data.now, data.P) - data.pos) -- inferred equivalent call
		local v8 = unit(flat(data.vel), data.facing) -- inferred equivalent call
		TouchPlanner.debug(string.format(
			"    soonest none n=%d least=%.2f at=%.2f lead=%.2f side=%.2f v=%.1f bv=%.1f",
			#v4,
			v6,
			v7,
			vector:Dot(v8),
			(vector - v8 * vector:Dot(v8)).Magnitude,
			data.vel.Magnitude,
			select(2, BallPath.sample(self.seg, data.now, data.P)).Magnitude
		))
	end

	return v5
end

local SoleTurn = Rules.SoleTurn

function class:_soleAt(data, p, data2)
	local spot, v4, v5, v6 = self:_spot(data, p, data2)
	local v7 = CFrame.Angles(0, -v2[data2.leg] * (data.tuning.ToeOut or 0), 0) * v4
	local share = data2.share or Touch.SwingShare
	local v8

	if Touch.SwingShare <= share then
		v8 = 1.01 * (1 - (share - Touch.SwingShare) / (1 - Touch.SwingShare))
	else
		local _, v9 = Motion.at(p, data2.land - data.now)
		v8 = 1.01 + v9.Magnitude / math.max(data.gait.freq, 0.3) * strideBehind(share)
	end

	local v9 = spot - v6 * v8 + v7 * 0.6
	local v10 = Motion.at(p, data2.touch - data.now) + v5 * (v2[data2.leg] * SoleTurn.HipSide)
	local y = self.seg.p0.Y
	return Vector3.new(v9.X, y, v9.Z), Vector3.new(v10.X, y, v10.Z), v4
end

function class:_soleCheck(p, p2, data, dir: Vector3, value: number?, flag: boolean?)
	local now = p.now
	local p3 = p.P
	local sample = BallPath.sample(self.seg, data.touch, p3)

	if sample.Y - self.seg.p0.Y > 0.5 then
		return nil
	end

	local soleAt, v4, vector = self:_soleAt(p, p2, data)
	local err = flat(sample - soleAt) -- inferred equivalent call
	local v5 = value or 1
	local v6 = math.max(data.touch - now, 0)

	if
		not (err.Magnitude > SoleTurn.Bend * v5)
		and (value or not (err.Magnitude > SoleTurn.Speed * v6 + 0.05))
		and not (flat(sample - v4).Magnitude > SoleTurn.Reach * v5) -- inferred equivalent call
	then
		local v7 = Motion.at(p2, v6)
		local cross = vector:Cross(Vector3.new(0, 1, 0))
		local vector2 = flat(sample - v7) -- inferred equivalent call

		if
			flag
			or not (v2[data.leg] * vector2:Dot(cross) < -SoleTurn.Across * v5 and vector2:Dot(vector) < SoleTurn.AcrossAhead)
		then
			return {
				leg = data.leg,
				t = data.touch,
				land = data.land,
				point = sample,
				part = "Sole",
				kind = "Turn",
				err = err,
				k = data.k,
				dir = dir,
				share = data.share
			}
		end

		if TouchPlanner.debug and __SOLEDBG then
			TouchPlanner.debug(string.format(
				"    solechk across leg=%d share=%.2f at=%.2f ahead=%.2f across=%.2f",
				data.leg,
				data.share or -1,
				v6,
				vector2:Dot(vector),
				v2[data.leg] * vector2:Dot(cross)
			))
		end

		return nil
	end

	if TouchPlanner.debug and __SOLEDBG then
		local Debug = TouchPlanner.debug
		local leg = data.leg
		local share = data.share or -1
		Debug(string.format(
			"    solechk leg=%d share=%.2f at=%.2f err=%.2f hip=%.2f",
			leg,
			share,
			v6,
			err.Magnitude,
			flat(sample - v4).Magnitude -- inferred equivalent call
		))
	end

	return nil
end

function class:_keepSole(data, p, data2, vector3: Vector3)
	local now = data.now

	for _, v4 in TouchPlanner.swings(data.gait, now, math.max(data2.t - now, 0) + 1, 1) do
		if sameSwing(data2, v4, data) then -- inferred equivalent call
			return self:_soleCheck(data, p, {
				leg = v4.leg,
				k = v4.k,
				land = v4.land,
				touch = math.max(data2.t, now),
				share = data2.share
			}, vector3, Touch.KeepReach, true)
		end
	end

	if data2.t <= now + 0.05 then
		local sample = BallPath.sample(self.seg, now, data.P)
		local cross = data.facing:Cross(Vector3.new(0, 1, 0))

		if flat(sample - (flat(data.pos) + cross * (v2[data2.leg] * SoleTurn.HipSide))).Magnitude <= SoleTurn.Reach * Touch.KeepReach then -- inferred equivalent call
			local clone = table.clone(data2)
			clone.t = now
			clone.point = sample
			return clone
		end
	end

	return nil
end

function class:_soleTurn(data, p, vector3: Vector3, p2: number, callback)
	local gait = data.gait

	if not gait.active or gait.freq <= 0.05 then
		return nil
	end

	local now = data.now
	local v4 = math.max(now + SoleTurn.Soonest, (self.lastTouchTime or -1e999) + SoleTurn.AfterTouch)
	local v5 = (1 - gait.beta) / gait.freq
	local v6 = {}

	for _, v7 in TouchPlanner.swings(gait, now, p2 - now + v5, 1) do
		local fromShare = SoleTurn.FromShare

		while fromShare <= 1.000001 do
			local touch = v7.land - (1 - fromShare) * v5

			if v4 <= touch and touch <= p2 then
				table.insert(v6, {
					leg = v7.leg,
					k = v7.k,
					land = v7.land,
					touch = touch,
					share = math.min(fromShare, 1)
				})
			end

			fromShare += SoleTurn.ShareStep
		end
	end

	table.sort(v6, function(a, b): boolean
		return a.touch < b.touch
	end)

	local sample = BallPath.sample(self.seg, now, data.P)
	local cross = data.facing:Cross(Vector3.new(0, 1, 0))
	local v7 = flat(sample - data.pos):Dot(cross) >= 0 and 2 or 1 -- inferred equivalent call
	local v8 = nil
	local v9 = nil
	local v10 = 1e999
	local v11 = nil

	for _, v12 in v6 do
		if not callback and v8 and v12.touch - v8.t > Touch.OtherFootDelay then
			break
		end

		local soleCheck = self:_soleCheck(data, p, v12, vector3)

		if not (soleCheck or v9) then
			v9 = self:_soleCheck(data, p, v12, vector3, nil, true)
		end

		if soleCheck and callback then
			local v13 = callback(soleCheck) + (soleCheck.t - now) + (soleCheck.leg == v7 and 0 or Touch.OtherFootDelay)

			if v13 < v10 then
				v11 = soleCheck
				v10 = v13
			end
		elseif soleCheck then
			if soleCheck.leg == v7 then
				return soleCheck
			end

			v8 = v8 or soleCheck
		end
	end

	if callback then
		return v11 or v9
	end

	if not v8 and v9 then
		return v9
	end

	if not TouchPlanner.debug or v8 then
		return v8
	end

	local v12 = 1e999
	local v13 = "-"

	for _, v14 in v6 do
		local sample2 = BallPath.sample(self.seg, v14.touch, data.P)
		local soleAt, v15 = self:_soleAt(data, p, v14)
		local magnitude = flat(sample2 - soleAt).Magnitude -- inferred equivalent call

		if not (magnitude < v12) then
			continue
		end

		local v16 = Motion.at(p, v14.touch - now)
		v13 = string.format(
			"leg=%d share=%.2f at=%.2f err=%.2f hip=%.2f across=%.2f",
			v14.leg,
			v14.share,
			v14.touch - now,
			magnitude,
			flat(sample2 - v15).Magnitude, -- inferred equivalent call
			v2[v14.leg] * flat(sample2 - v16):Dot(data.facing:Cross(Vector3.new(0, 1, 0))) -- inferred equivalent call
		)
		v12 = magnitude
	end

	TouchPlanner.debug(string.format("    sole none n=%d best %s", #v6, v13))

	return v8
end

function class:_freeStop(data, items, data2, pos: Vector3, vector3: Vector3, vector3_2: Vector3, p: number, flag: boolean)
	local now = data.now
	local p2 = data.P
	local seg = self.seg
	local magnitude = vector3.Magnitude

	local v4 = data2.horizon
	local v5 = data2.pos[#data2.pos]
	local vector = unit(flat(data.vel), vector3_2) -- inferred equivalent call

	for i = 2, #data2.vel do
		if data2.vel[i]:Dot(vector) <= 0.5 then
			v4 = (i - 1) / 60
			v5 = data2.pos[i]
			break
		end
	end

	if flag then
		local v6 = 1e999
		local v7 = 1

		for i = 2, #data2.vel do
			local magnitude2 = data2.vel[i].Magnitude

			if magnitude2 < v6 then
				v7 = i
				v6 = magnitude2
			elseif v6 + 1 < magnitude2 then
				break
			end
		end

		if (v7 - 1) / 60 < v4 then
			v4 = (v7 - 1) / 60
			v5 = data2.pos[v7]
		end
	end

	local v6

	if data.locked and data.view then
		v6 = data.view
	else
		v6 = data.facing
	end

	local stopFront = self.stopFront
	local v7

	if stopFront == "Back" then
		v7 = Rules.Side.BackFront
	elseif stopFront == "Side" then
		v7 = Rules.Side.Front
	else
		v7 = Stop.StandAhead
	end

	if not stopFront then
		v6 = vector
	end

	local v8 = v5 + v6 * v7
	local vector3_3 = Vector3.new(v8.X, pos.Y, v8.Z)

	if p2.walls then
		vector3_3 = BallPath.offWalls(p2.walls, seg.p0, vector3_3)
	end

	if (not data.gait.active or data.vel.Magnitude < 1.5) and p <= Stop.SoleReach + 0.4 and magnitude < 6 then
		return self:_fireStop(data, ballSideLeg(data), pos, vector3, vector3_2)
	end

	if flat(BallPath.sample(seg, math.min(BallPath.restTime(seg, p2), now + 30), p2) - vector3_3).Magnitude <= Glue.StopNear then -- inferred equivalent call
		self.next = nil
		return nil
	end

	local v9 = nil
	local nextNode = self.next

	if nextNode and (nextNode.kind == "SoleStop" or nextNode.kind == "Turn") then
		local t = nextNode.t

		if now - 0.05 <= t then
			v9 = self:_keepSole(data, data2, nextNode, vector)

			v9 = v9 and v9.err.Magnitude > SoleTurn.Bend and self:_soleTurn(data, data2, vector, now + Glue.StopLook)
				or v9
		end
	end

	local v10

	if flag then
		v10 = SoleTurn.TurnBackRoll
	else
		v10 = SoleTurn.StopRoll
	end

	local nextNode2 = v9 or self:_soleTurn(data, data2, vector, now + Glue.StopLook, function(p3)
		return math.max(math.abs((flat(vector3_3 - p3.point):Dot(vector3_2))) - v10, 0) * SoleTurn.StopCost -- inferred equivalent call
	end)

	local rescue = SoleTurn.Rescue
	local face

	if rescue then
		local v11 = unit(flat(pos + vector3 * rescue.Lead - data.pos), vector) -- inferred equivalent call
		local v12 = angleBetween(vector, v11) -- inferred equivalent call
		local v13 = math.min(v12, rescue.Steer)

		if v12 > 0.001 then
			if not (vector:Cross(v11).Y >= 0) then
				v13 = -v13
			end

			face = CFrame.Angles(0, v13, 0) * vector
		else
			face = vector
		end
	else
		face = vector
	end

	local dot = flat(vector3):Dot(face) -- inferred equivalent call

	if
		data.input.Magnitude <= 0.1
		and SoleTurn.ChaseSpeed < magnitude
		and flat(pos - data.pos):Dot(face) > 0 -- inferred equivalent call
		and SoleTurn.ChaseSpeed < dot
		and (not nextNode2 or nextNode2.err.Magnitude > SoleTurn.ChaseErr)
	then
		self.stopChase = self.stopChase or now

		if now - self.stopChase <= SoleTurn.RunOnMax then
			local magnitude2 = data.vel.Magnitude
			self.assist = {
				target = face * math.max(
					magnitude2,
					(math.min(dot + SoleTurn.ChaseGain, math.max(magnitude2, self.stopSpeed or 0) + SoleTurn.ChaseGain))
				)
			}
			self.face = face
		end
	end

	if rescue and flag and not nextNode2 then
		if flat(pos - data.pos).Magnitude <= rescue.Range then -- inferred equivalent call
			if flat(pos - data.pos):Dot(vector) > -1 then -- inferred equivalent call
				self.backRescue = self.backRescue or now

				if now - self.backRescue <= rescue.Max then
					local v11 = unit(flat(pos + vector3 * rescue.Lead - data.pos), vector) -- inferred equivalent call
					local v12 = angleBetween(vector, v11) -- inferred equivalent call
					local v13 = math.min(v12, rescue.Steer)

					if v12 > 0.001 then
						if not (vector:Cross(v11).Y >= 0) then
							v13 = -v13
						end

						vector = CFrame.Angles(0, v13, 0) * vector
					end

					local magnitude2 = data.vel.Magnitude
					self.assist = {
						target = vector * math.clamp(
							flat(vector3):Dot(vector) + rescue.Gain, -- inferred equivalent call
							magnitude2,
							(math.max(magnitude2, Touch.SprintBurst))
						)
					}
					self.face = vector
				end
			elseif nextNode2 or not flag then
				self.backRescue = nil
			end
		elseif nextNode2 or not flag then
			self.backRescue = nil
		end
	elseif nextNode2 or not flag then
		self.backRescue = nil
	end

	if nextNode2 then
		nextNode2.kind = "SoleStop"
		self.next = nextNode2

		if now < nextNode2.t - 0.0001 then
			return nil
		end

		if self.queued then
			local queued = self.queued
			self.queued = nil
			self.next = nil
			self.state = "Roll"
			return { kind = "Release", pos = pos, vel = queued.vel, reason = "pass" }
		else
			local v11 = math.clamp(flat(vector3_3 - pos):Dot(vector3_2), -v10, v10) -- inferred equivalent call

			if math.abs(v11) < Stop.Give * 0.3 then
				v11 = Stop.Give * 0.3
			end

			local v12 = math.clamp(math.abs(v11) * 2 / math.max(magnitude, 1), Stop.MinCarry, SoleTurn.StopCarry)

			if flag then
				v12 = math.clamp(math.max(v12, v4), Stop.MinCarry, SoleTurn.TurnBackCarry)
			end

			local point = pos + vector3_2 * v11

			if flag and SoleTurn.TurnBackSide then
				local vector2 = flat(vector3_3 - pos) -- inferred equivalent call
				local v13 = vector2 - vector3_2 * vector2:Dot(vector3_2)

				if v13.Magnitude > SoleTurn.TurnBackSide then
					local v14 = vector3_2 * v11 + v13

					if v10 < v14.Magnitude then
						v14 = v14.Unit * v10
					end

					point = pos + v14
				end
			end

			local v13 = {
				pid = seg.pid,
				seq = seg.seq + 1,
				leg = nextNode2.leg,
				part = "Sole",
				kind = "Stop",
				stride = data.stride or 0,
				root = flat(data.pos), -- inferred equivalent call
				nleg = 0,
				nt = now
			}
			local carry = BallPath.carry

			if vector3.Magnitude > Touch.MaxLaunch then
				vector3 = vector3.Unit * Touch.MaxLaunch
			end

			local seg2 = carry(v13, now, pos, vector3, now + v12, point, Vector3.new(0, 0, 0))
			self.seg = seg2
			self.next = nil
			self.state = "Held"
			self.hold = { leg = nextNode2.leg, point = point, facing = data.facing }
			self.count += 1
			self.lastTouch = { leg = nextNode2.leg, land = nextNode2.land, k = nextNode2.k }
			self.lastTouchTime = now
			self.soleDir = nil
			self.soleAgain = 0
			local stopDir

			if flag and data.input.Magnitude > 0.1 then
				stopDir = flat(data.input).Unit -- inferred equivalent call
			end

			self.stopDir = stopDir
			return { kind = "Touch", seg = seg2 }
		end
	else
		if nextNode and nextNode.kind == "Cushion" then
			local t = nextNode.t

			if now - 0.05 <= t then
				for _, item in items do
					if sameSwing(nextNode, item, data) then -- inferred equivalent call
						local v11 = {
							leg = item.leg,
							k = item.k,
							land = item.land,
							touch = math.max(nextNode.t, now)
						}
						local contact, v12, part = self:_contact(data, data2, v11, nil)
						local sample = BallPath.sample(seg, v11.touch, p2)
						local vector2 = flat(sample - contact) -- inferred equivalent call
						local keepReach = Touch.KeepReach
						local dot2 = vector2:Dot(v12)
						local magnitude2 = (vector2 - v12 * dot2).Magnitude
						local v13 = keepReach or 1

						local cutReach = Touch.CutReach
						local v14

						if dot2 <= cutReach.Ahead * v13 and -dot2 <= cutReach.Back * v13 then
							v14 = magnitude2 <= cutReach.Side * v13
						else
							v14 = false
						end

						if v14 then
							nextNode2 = {
								leg = v11.leg,
								t = v11.touch,
								land = v11.land,
								point = sample,
								part = part,
								kind = "Cushion",
								err = vector2,
								k = v11.k,
								share = nextNode.share
							}
						end

						break
					end
				end
			end
		end

		local nextNode3 = nextNode2 or self:_soonest(data, items, data2, "Close", false, vector3_2, now + Glue.StopLook)

		if not nextNode3 then
			self.next = nil
			return nil
		end

		nextNode3.kind = "Cushion"
		self.next = nextNode3

		if now < nextNode3.t - 0.0001 then
			return nil
		end

		if self.queued then
			local queued = self.queued
			self.queued = nil
			self.next = nil
			self.state = "Roll"
			return { kind = "Release", pos = pos, vel = queued.vel, reason = "pass" }
		else
			local v11 = flat(vector3_3 - pos) -- inferred equivalent call
			local solve = BallPath.solve(v11.Magnitude, 30, p2, Touch.MaxLaunch)
			local v12 = {
				pid = seg.pid,
				seq = seg.seq + 1,
				leg = nextNode3.leg,
				part = nextNode3.part,
				kind = "Tap",
				stride = data.stride or 0,
				root = flat(data.pos), -- inferred equivalent call
				nleg = 0,
				nt = now
			}
			local seg2 = BallPath.kick(v12, now, pos, unit(v11, vector3_2) * solve) -- inferred equivalent call
			self.seg = seg2
			self.next = nil
			self.count += 1
			self.lastTouch = { leg = nextNode3.leg, land = nextNode3.land, k = nextNode3.k }
			self.lastTouchTime = now
			return { kind = "Touch", seg = seg2 }
		end
	end
end

function class:_spin(p, flag: boolean, vector3: Vector3)
	local spin = Touch.Spin

	if not spin then
		return 0
	end

	local now = p.now
	local spinDir = self.spinDir
	local spinAt = self.spinAt
	local spinDir2

	if flag then
		spinDir2 = vector3
	end

	self.spinDir = spinDir2
	self.spinAt = now

	if not flag or not spinDir or not spinAt or now <= spinAt or now - spinAt > 0.1 then
		self.spinRate = 0
		return 0
	end

	local v4 = math.atan2(spinDir:Cross(vector3).Y, (spinDir:Dot(vector3)))

	if math.abs(v4) > spin.Jump then
		self.spinRate = 0
		return 0
	end

	local v5 = now - spinAt
	local spinRate = self.spinRate or 0
	local spinRate2 = spinRate + (v4 / v5 - spinRate) * math.clamp(v5 / spin.Smooth, 0, 1)
	self.spinRate = spinRate2
	return if math.abs(spinRate2) >= spin.Min then spinRate2 else 0
end

local function firstHoldBroken(firstHold, flag: boolean, vector: Vector3) -- 1 equivalent call inferred from this helper
	if firstHold.dir then
		return not flag or angleBetween(firstHold.dir, vector) >= SoleTurn.Again -- inferred equivalent call
	end

	return flag
end

function class:_firstTurn(data, vector3: Vector3, vector3_2: Vector3, flag: boolean, stopDir: Vector3)
	local seg = self.seg
	local leg = seg.leg

	if leg == 0 or vector3.Y - seg.p0.Y > 0.5 then
		return nil, false
	end

	local cross = data.facing:Cross(Vector3.new(0, 1, 0))

	if flat(vector3 - (data.pos + cross * (v2[leg] * SoleTurn.HipSide))).Magnitude > SoleTurn.Reach then -- inferred equivalent call
		return nil, false
	end

	local v4 = unit(flat(vector3_2), unit(flat(data.vel), data.facing)) -- inferred equivalent call

	if flag and not (angleBetween(stopDir, v4) > Touch.DragAngle) then -- inferred equivalent call
		return nil, true
	end

	if not flag then
		stopDir = nil
	end

	self.stopDir = stopDir
	return self:_fireStop(data, leg, vector3, vector3_2, v4, true), false
end

function class:_updateFree(data)
	local now = data.now
	local p = data.P
	local seg = self.seg
	local sample, vector = BallPath.sample(seg, now, p)
	local magnitude = vector.Magnitude
	magnitude = data.vel.Magnitude
	local v4 = data.input.Magnitude
	local v5 = v4 > 0.1
	local vector2 = not v5 and Vector3.new(0, 0, 0) or data.input / v4
	local v6 = vector2 * (data.topSpeed * math.min(v4, 1))
	v4 = self:_spin(data, v5, vector2)

	local v7 = math.clamp(now - (self.prevNow or now), 0, 0.05)
	self.prevNow = now
	self.assist = nil
	self.face = nil
	self.faceCut = false
	self.cutSince = nil
	self.cutSetUntil = nil
	self:_countLandings(data.gait)

	local magnitude2 = flat(sample - data.pos).Magnitude -- inferred equivalent call
	local firstHold, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, magnitude3, v18, v19, trajectory, pos, vel, topSpeed, accelTime, decelTime, turn, turnaround, keep, v20, v21, leg, v22, v23, vector3, v24, v25, reverse, v26, seg2, v27, v28, stopFront, v29, v30, v31, v32, v37, nextNode2, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, seg3, v58, v59, v60, v61, nextNode, v62, v63, v64, part, v66, v67, v68, sample2, v69, vector4, v70, v71, v72, v73, v74, v75, magnitude4, v76, reach, v77, dir, v79, magnitude5, v80, cutReach, v81, nextNode3, v83, angles, v84, v85, assist, v87, rescue, v88, v89, v90, magnitude6, v91, v92, v93, angles2, v94, v95, sideSoon, v96, magnitude7, rescue2, v97, v98, v99, magnitude8, v100, v101, v102, angles3, v103, v104, v105, v106, v107, v108, v109, Debug, format, v110, v111, v112, soleDir, y, v114, v115, v116, v117, magnitude9, v118, v119, v120, v121, v122, v123, v124, v125, v126, v127, v128, v129, sprintCutGap, nextNode4, v131, v132, v133, seg4, clone, v135, v136, v137, v138, _, v140, v141, vector5, magnitude10, v142, v143, plan, seg5, v146, v147

	-- [DEDUP] synthesized from 2 duplicated terminal regions
	local function deduplicatedTail()
		if reverse then
			if self.reverse and self.reverseDir then
				vector2 = self.reverseDir
			end
		else
			vector2 = nil
		end

		self.reverseDir = vector2
		self.reverse = reverse
		return self:_freeStop(data, v21, v20, sample, vector, vector3, magnitude2, reverse)
	end

	if Rules.Release.LostDistance < magnitude2 then
		self.lostSince = self.lostSince or now

		if now - self.lostSince > Rules.Release.LostTime then
			return { kind = "Release", pos = sample, vel = vector, reason = "lost" }
		end
	else
		self.lostSince = nil
	end

	if self.kickHold and now < self.kickHold then
		firstHold = self.firstHold

		if not firstHold then
			return nil
		end

		v8 = firstHoldBroken(firstHold, v5, vector2) -- inferred equivalent call

		if not v8 then
			return nil
		end

		self.kickHold = nil
		self.firstHold = nil
		self.handOver = now

		v9, v10 = self:_firstTurn(data, sample, vector, v5, vector2)

		if v9 then
			return v9
		end

		v11 = "Close"

		if v5 then
			if data.locked and data.view then
				v12 = data.view
			else
				v12 = data.facing
			end

			v13 = vector2:Dot(v12)
		else
			v13 = 1
		end

		if data.locked and v5 and v13 < 0.55 then
			v14 = v13 < -0.55 and "Back" or "Side"
		else
			v14 = v5 and data.sprint and (Touch.SprintMinSpeed < magnitude or self.mode == "Sprint") and "Sprint" or v11
		end

		self.mode = v14

		if v5 then
			self.moveMode = v14
		end

		if v14 == "Sprint" then
			self.sprintAt = now
		end

		if not v10 then
			if v5 then
				if
					self.state == "Roll"
					and seg.part == "Sole"
					and seg.leg ~= 0
					and seg.t1 > seg.t0 + 0.02
					and self.soleDir ~= nil
					and now < seg.t1 + SoleTurn.AgainAfter
					and (self.soleAgain or 0) < SoleTurn.AgainMax
				then
					v10 = angleBetween(self.soleDir, vector2) >= SoleTurn.Again -- inferred equivalent call
				else
					v10 = false
				end
			else
				v10 = v5
			end
		end

		if
			not v10
			and v5
			and self.state == "Held"
			and seg.kind == "Stop"
			and now < seg.t1
			and self.stopDir ~= nil
			and angleBetween(self.stopDir, vector2) >= SoleTurn.Again -- inferred equivalent call
		then
			self.state = "Roll"
			self.hold = nil
			self.stopDir = nil
			v10 = true
		end

		if
			v5
			or self.state ~= "Roll" and (self.state ~= "Held" or seg.kind ~= "Stop" or self.stopDir == nil)
			or seg.part ~= "Sole"
			or seg.leg == 0
			or not (seg.t1 > seg.t0 + 0.02 and now < seg.t1 - Stop.LetGoLeft)
		then
			if v5 then
				if self.state == "Held" then
					if seg.kind == "Roll" then
						v15 = true
					elseif seg.kind == "Stop" then
						if self.stopDir == nil then
							v15 = true
						else
							v15 = SoleTurn.OffWith

							if v15 then
								if data.vel:Dot(vector2) > SoleTurn.OffWith then
									v16 = data.vel
									v17 = flat(v16) -- inferred equivalent call
									magnitude3 = v17.Magnitude

									if magnitude3 > 0.0001 then
										v18 = v17 / magnitude3
									else
										v18 = vector2
									end

									v15 = angleBetween(v18, vector2) <= SoleTurn.OffAngle -- inferred equivalent call
								else
									v15 = false
								end
							end
						end
					else
						v15 = false
					end
				else
					v15 = false
				end
			else
				v15 = v5
			end

			if now < seg.t1 and seg.kind ~= "Glue" and not (v10 or v15) then
				return nil
			end

			v19 = v14 == "Sprint" and 3.2 or 1.6
			trajectory = Motion.trajectory
			pos = data.pos
			vel = data.vel
			topSpeed = data.topSpeed
			accelTime = data.accelTime
			decelTime = data.decelTime
			turn = data.turn
			turnaround = data.turnaround

			if Touch.Spin then
				keep = Touch.Spin.Keep
			end

			v20 = trajectory(pos, vel, v6, topSpeed, accelTime, decelTime, v19, turn, turnaround, v4, keep)

			if self.state == "Held" then
				v21 = self.hold

				if v5 then
					if self.queued then
						leg = self.queued
						self.queued = nil
						return { kind = "Release", pos = sample, vel = leg.vel, reason = "pass" }
					end

					leg = if v21 then v21.leg else Touch.PreferredLeg
					v22 = sample - data.pos
					v23 = flat(v22) -- inferred equivalent call
					vector3 = data.facing
					v24 = v23.Magnitude

					if v24 > 0.0001 then
						vector3 = v23 / v24
					end

					v25 = not data.locked and angleBetween(vector2, vector3) > Touch.DragAngle -- inferred equivalent call

					reverse = data.facing:Cross(Vector3.new(0, 1, 0))
					v26 = sample - (data.pos + reverse * (v2[leg] * SoleTurn.HipSide))
					seg2 = flat(v26).Magnitude <= SoleTurn.Reach -- inferred equivalent call

					v27, v28 = Motion.at(v20, Stop.HeldSoon)
					stopFront = flat(v28) -- inferred equivalent call

					if stopFront.Magnitude > Stop.DragSpeed then
						v29 = stopFront.Unit
					else
						v29 = vector2
					end

					if
						not v25
						and data.vel:Dot(vector2) < -Stop.HeldTurn
						and seg2
						and stopFront.Magnitude <= magnitude
					then
						return nil
					end

					self.state = "Roll"
					self.hold = nil

					if v25 then
						v30 = {
							pid = seg.pid,
							seq = seg.seq + 1,
							leg = leg,
							part = "Sole",
							kind = "Drag",
							stride = data.stride or 0,
							root = 0,
							nleg = 0,
							nt = 0
						}
						v31 = data.pos
						v30.root = flat(v31) -- inferred equivalent call
						v30.nt = now
						v32 = math.clamp(Stop.DragTime * 0.7, Stop.DragMin, Stop.DragMax)
						self.turnBackAt = nil
						self.dragEnd = now + v32
						v37, nextNode2 = Motion.at(v20, v32)

						if flat(nextNode2).Magnitude > Stop.DragSpeed then -- inferred equivalent call
							v39 = flat(nextNode2).Unit -- inferred equivalent call
						else
							v39 = vector2
						end

						v40 = v37 + v39 * Stop.DragPast
						v41 = data.facing:Cross(Vector3.new(0, 1, 0))
						v42 = v40 - v37
						v43 = flat(v42):Dot(v41) -- inferred equivalent call

						if v2[leg] * v43 < Stop.DragSide * 0.5 then
							v40 += v41 * (v2[leg] * Stop.DragSide * 0.5 - v43)
						end

						v44 = Vector3.new(v40.X, sample.Y, v40.Z)
						v45 = v44 - sample

						if flat(v45).Magnitude > Stop.DragMaxCarry then -- inferred equivalent call
							v46 = v44 - sample
							v44 = sample + flat(v46).Unit * Stop.DragMaxCarry -- inferred equivalent call
						end

						v47, v48 = Motion.at(v20, v32 + Glue.DragOn)
						v49 = flat(v48) -- inferred equivalent call
						v50 = v49.Magnitude

						if v50 > 0.0001 then
							v51 = v49 / v50
						else
							v51 = v39
						end

						v52 = v47 + v51 * Stop.DragPast - v44
						v53 = flat(v52) -- inferred equivalent call
						v54 = v53.Magnitude

						if v54 > 0.0001 then
							v39 = v53 / v54
						end

						v55 = v39 * math.min(
							math.max(v53.Magnitude / Glue.DragOn + Glue.DragLead, Stop.DragSpeed),
							Touch.MaxLaunch
						)

						if Touch.LeadMax then
							v56 = math.max(
								Touch.LeadFloor or 0,
								Stop.DragSpeed,
								flat(nextNode2).Magnitude + Touch.LeadMax -- inferred equivalent call
							)

							if v56 < v55.Magnitude then
								v55 = v55.Unit * v56
							end
						end

						seg3 = BallPath.carry(v30, now, sample, Vector3.new(0, 0, 0), now + v32, v44, v55)
						self.seg = seg3
						self.count += 1
						self.soleDir = vector2
						self.soleAgain = 0
						return { kind = "Touch", seg = seg3 }
					end

					v30 = TouchPlanner.swings(data.gait, now, v19, Touch.SwingShare)
					v31 = v29 * math.max(magnitude, 6)

					if Touch.LeadMax then
						v32 = math.max(Touch.LeadFloor or 0, magnitude + Touch.LeadMax)
					end

					v37 = math.min(Touch.StartMaxLaunch, v32 or 1e999)
					nextNode2 = self:_chooseNext(
							data,
							v20,
							v30,
							now,
							sample,
							v14,
							now + 0.1,
							sample + flat(v31) * 0.1, -- inferred equivalent call
							v37
						)
						or self:_fallbackPlan(
							data,
							v20,
							v14,
							0.55,
							3 - leg,
							sample.Y,
							sample + flat(v31) * 0.1, -- inferred equivalent call
							now + 0.1,
							v37
						)

					assert(nextNode2)
					v39 = self:_launch(
						data,
						now,
						sample,
						Vector3.new(0, 0, 0),
						nextNode2,
						leg,
						"Sole",
						"Start",
						0.1,
						v31,
						v32
					)
					self.seg = v39
					self.next = nextNode2
					self.count += 1
					self.soleDir = vector2
					self.soleAgain = 0
					return { kind = "Touch", seg = v39 }
				end

				self.turnBackAt = nil

				if self.queued then
					leg = self.queued
					self.queued = nil
					return { kind = "Release", pos = sample, vel = leg.vel, reason = "pass" }
				end

				if data.vel.Magnitude < 1.5 then
					leg = sample - data.pos
					v22 = flat(leg):Dot(data.facing) < 0 -- inferred equivalent call
				else
					v22 = false
				end

				if not (v21 and (angleBetween(v21.facing, data.facing) > 0.6981317007977318 or v22)) then -- inferred equivalent call
					return nil
				end

				v23 = data.pos + data.facing * Stop.StandAhead
				vector3 = Vector3.new(v23.X, seg.p0.Y, v23.Z)
				v24 = vector3 - sample

				if flat(v24).Magnitude > Stop.DragMaxCarry then -- inferred equivalent call
					v25 = vector3 - sample
					vector3 = sample + flat(v25).Unit * Stop.DragMaxCarry -- inferred equivalent call
				end

				if p.walls and (BallPath.offWalls(p.walls, sample, vector3) - vector3).Magnitude > 0.05 then
					return nil
				end

				v21.facing = data.facing
				v21.point = vector3
				reverse = {
					pid = seg.pid,
					seq = seg.seq + 1,
					leg = v21.leg,
					part = "Sole",
					kind = "Roll",
					stride = data.stride or 0,
					root = 0,
					nleg = 0,
					nt = 0
				}
				v26 = data.pos
				reverse.root = flat(v26) -- inferred equivalent call
				reverse.nt = now
				seg2 = BallPath.carry(
					reverse,
					now,
					sample,
					Vector3.new(0, 0, 0),
					now + 0.3,
					vector3,
					Vector3.new(0, 0, 0)
				)
				self.seg = seg2
				return { kind = "Touch", seg = seg2 }
			end

			v21 = TouchPlanner.swings(data.gait, now, v19, Touch.SwingShare)
			leg = flat(vector) -- inferred equivalent call
			v22 = data.vel
			v23 = flat(v22) -- inferred equivalent call
			vector3 = data.facing
			v24 = v23.Magnitude

			if v24 > 0.0001 then
				vector3 = v23 / v24
			end

			v25 = leg.Magnitude

			if v25 > 0.0001 then
				vector3 = leg / v25
			end

			reverse = false

			if v5 and magnitude > 2 then
				v26 = data.vel
				seg2 = flat(v26) -- inferred equivalent call
				v27 = seg2.Magnitude

				if v27 > 0.0001 then
					v28 = seg2 / v27
				else
					v28 = vector3
				end

				if angleBetween(vector2, v28) > Touch.DragAngle then -- inferred equivalent call
					v58 = magnitude

					for i = 1, math.min(#v20.vel, 45) do
						v59 = v20.vel[i]
						v58 = math.min(v58, flat(v59).Magnitude) -- inferred equivalent call
					end

					if v58 < Glue.ReverseStop * magnitude then
						reverse = true
					elseif self.state == "Stop" and self.reverse == true and self.reverseDir ~= nil then
						reverse = angleBetween(self.reverseDir, vector2) < SoleTurn.Again -- inferred equivalent call
					else
						reverse = false
					end
				end
			end

			if
				reverse
				and self.state == "Roll"
				and seg.part == "Sole"
				and seg.leg ~= 0
				and seg.t1 > seg.t0 + 0.02
				and now < seg.t1 - Stop.LetGoLeft
			then
				self.stopDir = vector2
				stopFront = seg.leg
				v29 = flat(vector) -- inferred equivalent call
				v30 = data.facing
				v31 = v29.Magnitude

				if v31 > 0.0001 then
					v30 = v29 / v31
				end

				return self:_fireStop(data, stopFront, sample, vector, v30, true)
			end

			if self.state == "Roll" and (not v5 or reverse) then
				self.state = "Stop"
				self.stopSpeed = magnitude
				self.stopChase = nil

				if self.moveMode == "Side" or self.moveMode == "Back" then
					stopFront = self.moveMode
				end

				self.stopFront = stopFront
			end

			if self.state == "Stop" then
				if v5 and not reverse then
					self.state = "Roll"
					self.next = nil
					self.stopPlan = nil
					self.stopFront = nil
				else
					return deduplicatedTail()
				end
			end

			v29 = not v5 and 0 or angleBetween(vector2, vector3) -- inferred equivalent call

			if v5 then
				if Touch.CutAngle < v29 then
					v60 = v14 == "Close" or v14 == "Sprint"
				else
					v60 = false
				end
			else
				v60 = v5
			end

			if v60 and Touch.MaxCut < v29 then
				v30 = CFrame.Angles
				v31 = 0

				if vector3:Cross(vector2).Y >= 0 then
					v32 = Touch.MaxCut
				else
					v32 = -Touch.MaxCut
				end

				v61 = v30(v31, v32, 0) * vector3
			else
				v61 = vector2
			end

			if v60 then
				self.cutSince = now
			end

			nextNode = self.next

			if v10 then
				v37 = self.lastTouch

				if v37 == nil then
					nextNode2 = false
				else
					nextNode2 = v37.leg == seg.leg
				end

				v62 = {
					leg = seg.leg,
					t = now,
					land = 0,
					point = 0,
					part = "Sole",
					kind = "Turn",
					err = Vector3.new(0, 0, 0),
					k = 0,
					dir = 0,
					share = 1
				}
				v39 = if nextNode2 then v37.land else now
				v62.land = v39
				v62.point = sample

				if nextNode2 then
					v40 = v37.k
				end

				v62.k = v40
				v62.dir = vector2
				nextNode = nil
			end

			if nextNode and nextNode.kind == "Turn" then
				v41 = if v5 then vector2 else vector3
				v62 = self:_keepSole(data, v20, nextNode, v41)
				nextNode = nil
			end

			if nextNode and nextNode.kind ~= "Stop" and nextNode.kind ~= "Cushion" then
				for k, v149 in v21 do
					v63 = sameSwing(nextNode, v149, data) -- inferred equivalent call

					if v63 then
						v64 = nextNode.share and {
							leg = v149.leg,
							k = v149.k,
							land = v149.land,
							touch = math.max(nextNode.t, now),
							share = nextNode.share
						} or v149

						if v14 == "Side" or v14 == "Back" then
							part = nextNode.part
							v66, v67 = self:_natural(data, v20, v64, part, v14)
						else
							v68 = if v60 then v61 else nil
							v66, v67, part = self:_contact(data, v20, v64, v68)
						end

						sample2 = BallPath.sample(self.seg, v64.touch, p)
						v69 = sample2 - v66
						vector4 = flat(v69) -- inferred equivalent call
						v70 = Touch.KeepReach * (math.max(v64.touch - now, 0) * 0.5 + 1)
						v71 = v64.touch - now <= Touch.CrossLate and vector4.Magnitude <= Touch.LastReach and 1e999
							or v70

						if v64.touch - now > Touch.CrossLate then
							if v14 == "Side" or v14 == "Back" then
								v72 = data.facing
							else
								v72 = v67
							end

							v73 = if v60 then v61 else v67
							v74 = self:_crosses(data, v20, v64, sample2, v72, part, v73) > Touch.CrossTouch
						else
							v74 = false
						end

						v75 = vector4:Dot(v67)
						magnitude4 = (vector4 - v67 * v75).Magnitude
						v76 = v71 or 1

						reach = Rules.Glue.Reach

						if v75 <= reach.Ahead * v76 and -v75 <= reach.Back * v76 then
							v77 = magnitude4 <= reach.Side * v76
						else
							v77 = false
						end

						if not (v77 and not v74) then
							break
						end

						v62 = {
							leg = v64.leg,
							t = v64.touch,
							land = v64.land,
							point = sample2,
							part = part,
							kind = v60 and "Cut" or nextNode.kind,
							err = vector4,
							k = v64.k,
							dir = 0,
							share = 0
						}
						dir = if v60 then v61 else nil
						v62.dir = dir
						v62.share = v64.share
						v79 = vector4:Dot(v67)
						magnitude5 = (vector4 - v67 * v79).Magnitude
						v80 = v71 or 1

						cutReach = Touch.CutReach

						if v79 <= cutReach.Ahead * v80 and -v79 <= cutReach.Back * v80 then
							v81 = magnitude5 <= cutReach.Side * v80
						else
							v81 = false
						end

						v62.stretch = not v81
						break
					end
				end
			end

			nextNode3 = v62 or self:_redesignate(data, v21, v20, v14, v60, v61, vector3, v19, nextNode, nil, nil, true)

			v42 = false

			if (v14 == "Close" or v14 == "Sprint") and (not nextNode3 or nextNode3.kind ~= "Turn") then
				v43 = self.seg

				if nextNode3 then
					v44 = nextNode3.t
				else
					v44 = now + Feet.Look
				end

				v45 = self:_strays(data, v20, v43, v44)

				if v45 then
					if nextNode3 then
						v46 = nextNode3.t - 0.001
					else
						v46 = now + Feet.Look
					end

					v48 = self:_soonest(data, v21, v20, v14, v60, v61, v46)

					if v48 then
						nextNode3 = v48
					end
				end

				if v45 == nil then
					v47 = false
				else
					v47 = v48 == nil
				end

				if
					v47
					and v5
					and seg.leg ~= 0
					and seg.part ~= "Sole"
					and seg.t1 <= seg.t0 + 0.001
					and now - seg.t0 <= Touch.FollowFor
					and self.followAt ~= seg.t0
					and self.lastTouch
					and self.lastTouch.leg == seg.leg
				then
					v49 = self.lastTouch
					nextNode3 = {
						leg = seg.leg,
						t = now,
						land = v49.land,
						point = sample,
						part = seg.part,
						kind = "Tap",
						err = Vector3.new(0, 0, 0),
						k = v49.k,
						share = 1
					}
					self.followAt = now
					v47 = false
				end

				if v5 and (v47 or SoleTurn.Angle <= v29) then
					v50 = self:_soleTurn(data, v20, vector2, now + SoleTurn.Look)

					if v50 and (v47 or not nextNode3 or v50.t <= nextNode3.t + SoleTurn.Wait) then
						nextNode3 = v50
					end
				end

				v51 = v14 == "Sprint" or now - (self.sprintAt or -1e999) < SoleTurn.ChaseAfter
				v52 = not v51 and flat(vector).Magnitude > SoleTurn.ChaseSpeed -- inferred equivalent call

				if v47 and v5 and (v51 or v52) and (not nextNode3 or nextNode3.kind ~= "Turn") then
					v53 = sample - data.pos

					if flat(v53):Dot(vector3) > 0 and angleBetween(vector2, vector3) <= SoleTurn.ChaseAngle then -- inferred equivalent call
						self.chaseSince = self.chaseSince or now
						v54 = now - self.chaseSince

						if v51 then
							v55 = SoleTurn.ChaseMax
						else
							v55 = SoleTurn.RunOnMax
						end

						if v54 <= v55 then
							v42 = true
							v56 = flat(vector).Magnitude -- inferred equivalent call
							seg3 = angleBetween(vector2, vector3) -- inferred equivalent call

							if (SoleTurn.ChaseSteer or 0) > 0 and seg3 > 0.001 then
								v83 = math.min(seg3, SoleTurn.ChaseSteer)
								angles = CFrame.Angles
								v84 = 0

								if not (vector2:Cross(vector3).Y >= 0) then
									v83 = -v83
								end

								v85 = angles(v84, v83, 0) * vector2
							else
								v85 = vector2
							end

							assist = { target = 0 }

							if v51 then
								v87 = math.max(magnitude, v56)
							else
								v87 = math.max(
									magnitude,
									(math.min(
										v56 + SoleTurn.ChaseGain,
										math.max(magnitude, data.topSpeed) + SoleTurn.ChaseGain
									))
								)
							end

							assist.target = v85 * v87
							self.assist = assist
						end
					end
				end

				rescue = SoleTurn.Rescue

				if rescue and v47 and v5 and not v42 and (not nextNode3 or nextNode3.kind ~= "Turn") then
					v88 = sample - data.pos

					if flat(v88).Magnitude <= rescue.Range then -- inferred equivalent call
						self.rescueSince = self.rescueSince or now

						if now - self.rescueSince <= rescue.Max then
							v42 = true
							v89 = sample + vector * rescue.Lead - data.pos
							v90 = flat(v89) -- inferred equivalent call
							magnitude6 = v90.Magnitude

							if magnitude6 > 0.0001 then
								v91 = v90 / magnitude6
							else
								v91 = vector2
							end

							v92 = angleBetween(vector2, v91) -- inferred equivalent call
							v93 = math.min(v92, rescue.Steer)

							if v92 > 0.001 then
								angles2 = CFrame.Angles
								v94 = 0

								if not (vector2:Cross(v91).Y >= 0) then
									v93 = -v93
								end

								v95 = angles2(v94, v93, 0) * vector2
							else
								v95 = vector2
							end

							self.assist = {
								target = v95 * math.clamp(
									flat(vector):Dot(v95) + rescue.Gain, -- inferred equivalent call
									magnitude,
									(math.max(magnitude, Touch.SprintBurst))
								)
							}
						end
					end
				end
			end

			if (v14 == "Side" or v14 == "Back") and v5 then
				sideSoon = SoleTurn.SideSoon
				v96 = BallPath.sample(seg, now + sideSoon, p) - Motion.at(v20, sideSoon)
				magnitude7 = flat(v96).Magnitude -- inferred equivalent call
				nextNode3 = (not nextNode3 or sideSoon < nextNode3.t - now and SoleTurn.SideAway < magnitude7)
					and self:_soleTurn(data, v20, vector2, now + SoleTurn.Look)
					or nextNode3

				rescue2 = SoleTurn.Rescue

				if rescue2 and not nextNode3 then
					v97 = sample - data.pos

					if flat(v97).Magnitude <= rescue2.Range then -- inferred equivalent call
						self.rescueSince = self.rescueSince or now

						if now - self.rescueSince <= rescue2.Max then
							v42 = true
							v98 = sample + vector * rescue2.Lead - data.pos
							v99 = flat(v98) -- inferred equivalent call
							magnitude8 = v99.Magnitude

							if magnitude8 > 0.0001 then
								v100 = v99 / magnitude8
							else
								v100 = vector2
							end

							v101 = angleBetween(vector2, v100) -- inferred equivalent call
							v102 = math.min(v101, rescue2.SideSteer or rescue2.Steer)

							if v101 > 0.001 then
								angles3 = CFrame.Angles
								v103 = 0

								if not (vector2:Cross(v100).Y >= 0) then
									v102 = -v102
								end

								v104 = angles3(v103, v102, 0) * vector2
							else
								v104 = vector2
							end

							self.assist = {
								target = v104 * math.clamp(
									flat(vector):Dot(v104) + rescue2.Gain, -- inferred equivalent call
									magnitude,
									(math.max(magnitude, Touch.SprintBurst))
								)
							}
						end
					end
				end
			end

			if not v42 then
				self.chaseSince = nil
				self.rescueSince = nil
			end

			v105 = Feet.CatchLetGo and now - (self.sprintAt or -1e999) < Feet.CatchLetGo

			if v14 == "Close" and v5 and (not nextNode3 or nextNode3.t - now > Feet.CatchWithin or v105) then
				v106 = vector:Dot(vector2)
				v107 = sample - data.pos
				v108 = flat(v107):Dot(vector2) -- inferred equivalent call

				if v108 > 0 and data.topSpeed + 0.5 < v106 and angleBetween(vector3, vector2) < Feet.CatchAngle then -- inferred equivalent call
					if Feet.CatchNear then
						v109 = Feet.CatchUp * math.clamp((v108 - Feet.CatchNear) / Feet.CatchNear, 0, 1)
					else
						v109 = Feet.CatchUp
					end

					self.assist = {
						target = vector2 * math.min(v106 + v109, Feet.CatchMax)
					}
				end
			end

			if TouchPlanner.debug then
				Debug = TouchPlanner.debug
				format = string.format
				v110 = "    free kept=%s fresh=%s cutting=%s"

				if nextNode == nil or nextNode3 == nil or nextNode.leg ~= nextNode3.leg then
					v111 = false
				elseif nextNode.k == nil then
					v111 = math.abs(nextNode3.land - nextNode.land) < 0.3 / math.max(data.gait.freq, 0.5)
				else
					v111 = nextNode.k == nextNode3.k
				end

				Debug(format(
					v110,
					tostring(v111),
					not nextNode3 and "-" or string.format(
						"%d@%.2f share=%s stretch=%s",
						nextNode3.leg,
						nextNode3.t - now,
						tostring(nextNode3.share),
						(tostring(nextNode3.stretch))
					),
					(tostring(v60))
				))
			end

			self.next = nextNode3

			v112 = (not nextNode3 or nextNode3.kind ~= "Turn" or not Touch.EarlyBy) and 0.0001
				or math.min(v7 * 0.5, Touch.EarlyBy)

			if not nextNode3 or now < nextNode3.t - math.max(v112, 0.0001) then
				return nil
			end

			if self.queued then
				soleDir = self.queued
				self.queued = nil
				return { kind = "Release", pos = sample, vel = soleDir.vel, reason = "pass" }
			end

			self.count += 1
			self.lastTouch = { leg = nextNode3.leg, land = nextNode3.land, k = nextNode3.k }
			self.lastTouchTime = now
			self.soleAgain = not v10 and 0 or (self.soleAgain or 0) + 1

			if nextNode3.kind == "Turn" and v5 then
				soleDir = vector2
			end

			self.soleDir = soleDir

			if nextNode3.kind == "Cut" then
				self.lastCutTime = now

				if nextNode3.dir then
					y = math.sign(vector3:Cross(nextNode3.dir).Y)
				end

				self.lastCutSide = y
			end

			if nextNode3.kind == "Turn" then
				v114 = SoleTurn.Time
				v115, v116 = Motion.at(v20, v114)
				v117 = flat(v116) -- inferred equivalent call
				magnitude9 = v117.Magnitude

				if magnitude9 > 0.0001 then
					vector2 = v117 / magnitude9
				end

				v118 = vector2:Cross(Vector3.new(0, 1, 0))
				v119 = sample + flat(v116) * v114 -- inferred equivalent call

				v120 = v115 + vector2 * SoleTurn.Ahead + v118 * (v2[nextNode3.leg] * SoleTurn.Side)

				if v14 == "Side" or v14 == "Back" then
					if data.locked and data.view then
						v121 = data.view
					else
						v121 = data.facing
					end

					if v14 == "Back" then
						v122 = Rules.Side.BackFront
					else
						v122 = Rules.Side.Front
					end

					v120 = v115 + v121 * v122
				end

				v123 = v120 - v119
				v124 = flat(v123) -- inferred equivalent call

				if v124.Magnitude > SoleTurn.Pull then
					v124 = v124.Unit * SoleTurn.Pull
				end

				v125 = flat(v116) + v124 / v114 -- inferred equivalent call

				if v125.Magnitude > Touch.MaxLaunch then
					v125 = v125.Unit * Touch.MaxLaunch
				end

				v126 = now + v114
				v127 = sample + v125 * v114
			end

			if nextNode3.kind == "Turn" then
				v128 = math.max(SoleTurn.TurnFloor or Touch.StartMaxLaunch, data.vel.Magnitude + SoleTurn.TurnLead)
			end

			if Touch.LeadMax then
				v129 = math.max(Touch.LeadFloor or 0, data.vel.Magnitude + Touch.LeadMax)
			end

			if v128 and v129 then
				v129 = math.min(v129, v128)
			end

			if nextNode3.kind == "Cut" or nextNode3.kind == "Turn" then
				sprintCutGap = Touch.SprintCutGap
			end

			nextNode4 = self:_chooseNext(data, v20, v21, now, sample, v14, v126, v127, v128, sprintCutGap)
				or self:_fallbackPlan(data, v20, v14, 0.5, 3 - nextNode3.leg, sample.Y)

			assert(nextNode4)

			v131 = nextNode3.kind == "Turn" and v125 or vector

			if (v14 == "Side" or v14 == "Back") and nextNode3.kind ~= "Turn" then
				v114 = (nextNode4.t - now) * Rules.Side.RollShare
				v132 = Motion.at(v20, v114) - v20.pos[1]
				v125 = flat(v132) / math.max(v114, 0.001) -- inferred equivalent call
				v131 = data.vel
			end

			if nextNode3.kind == "Turn" then
				v133 = "Turn"
			elseif v14 == "Back" then
				v133 = "Drag"
			elseif v14 == "Side" then
				v133 = "Roll"
			else
				v133 = nextNode3.kind
			end

			seg4 = self:_launch(
				data,
				now,
				sample,
				v131,
				nextNode4,
				nextNode3.leg,
				nextNode3.part,
				v133,
				v114,
				v125,
				v129
			)

			if v14 ~= "Side" and v14 ~= "Back" and self:_throughBody(data, v20, seg4, nextNode4.t) then
				clone = table.clone(v21)
				v135 = nextNode4
				v138 = -1

				for i = 0, Feet.Others do
					if v135 then
						for k, v149 in Feet.Out do
							if v149 > 0 then
								_, v140 = Motion.at(v20, v135.t - now)
								v141 = flat(v140) -- inferred equivalent call
								vector5 = data.facing
								magnitude10 = v141.Magnitude

								if magnitude10 > 0.0001 then
									vector5 = v141 / magnitude10
								end

								v142 = vector5:Cross(Vector3.new(0, 1, 0))
								v143 = sample - Motion.at(v20, v135.t - now)

								if not (flat(v143):Dot(v142) >= 0) then -- inferred equivalent call
									v142 = -v142
								end

								plan = table.clone(v135)
								plan.point = v135.point + v142 * v149
								plan.err = (v135.err or Vector3.new(0, 0, 0)) + v142 * v149
							else
								plan = v135
							end

							seg5 = self:_launch(
								data,
								now,
								sample,
								v131,
								plan,
								nextNode3.leg,
								nextNode3.part,
								v133,
								v114,
								v125,
								v129
							)
							v146 = self:_clearance(data, v20, seg5, (math.min(plan.t, now + Glue.ClearFor)))

							if Glue.Clear <= v146 then
								v136 = { plan = plan, seg = seg5 }
								break
							elseif v138 < v146 then
								v138 = v146
								v137 = { plan = plan, seg = seg5 }
							end
						end

						if v136 then
							break
						end

						for j = #clone, 1, -1 do
							if clone[j].leg == v135.leg and clone[j].k == v135.k then
								table.remove(clone, j)
							end
						end
					end

					v135 = self:_chooseNext(data, v20, clone, now, sample, v14, nil, nil, nil, sprintCutGap)

					if not v135 then
						break
					end
				end

				v147 = v136 or v137

				if TouchPlanner.debug and not v136 then
					TouchPlanner.debug(string.format("    through widest=%.2f", v138))
				end

				if v147 then
					nextNode4 = v147.plan
					seg4 = v147.seg
				end
			end

			self.seg = seg4
			self.next = nextNode4
			return { kind = "Touch", seg = seg4 }
		else
			self.stopDir = nil
			v15 = seg.leg
			v16 = flat(vector) -- inferred equivalent call
			v17 = data.facing
			magnitude3 = v16.Magnitude

			if magnitude3 > 0.0001 then
				v17 = v16 / magnitude3
			end

			return self:_fireStop(data, v15, sample, vector, v17, true)
		end

		return nil
	end

	v10 = false
	v11 = "Close"

	if v5 then
		if data.locked and data.view then
			v12 = data.view
		else
			v12 = data.facing
		end

		v13 = vector2:Dot(v12)
	else
		v13 = 1
	end

	if data.locked and v5 and v13 < 0.55 then
		v14 = v13 < -0.55 and "Back" or "Side"
	else
		v14 = v5 and data.sprint and (Touch.SprintMinSpeed < magnitude or self.mode == "Sprint") and "Sprint" or v11
	end

	self.mode = v14

	if v5 then
		self.moveMode = v14
	end

	if v14 == "Sprint" then
		self.sprintAt = now
	end

	if v5 then
		if
			self.state == "Roll"
			and seg.part == "Sole"
			and seg.leg ~= 0
			and seg.t1 > seg.t0 + 0.02
			and self.soleDir ~= nil
			and now < seg.t1 + SoleTurn.AgainAfter
			and (self.soleAgain or 0) < SoleTurn.AgainMax
		then
			v10 = angleBetween(self.soleDir, vector2) >= SoleTurn.Again -- inferred equivalent call
		else
			v10 = false
		end
	else
		v10 = v5
	end

	if
		not v10
		and v5
		and self.state == "Held"
		and seg.kind == "Stop"
		and now < seg.t1
		and self.stopDir ~= nil
		and angleBetween(self.stopDir, vector2) >= SoleTurn.Again -- inferred equivalent call
	then
		self.state = "Roll"
		self.hold = nil
		self.stopDir = nil
		v10 = true
	end

	if
		v5
		or self.state ~= "Roll" and (self.state ~= "Held" or seg.kind ~= "Stop" or self.stopDir == nil)
		or seg.part ~= "Sole"
		or seg.leg == 0
		or not (seg.t1 > seg.t0 + 0.02 and now < seg.t1 - Stop.LetGoLeft)
	then
		if v5 then
			if self.state == "Held" then
				if seg.kind == "Roll" then
					v15 = true
				elseif seg.kind == "Stop" then
					if self.stopDir == nil then
						v15 = true
					else
						v15 = SoleTurn.OffWith

						if v15 then
							if data.vel:Dot(vector2) > SoleTurn.OffWith then
								v16 = data.vel
								v17 = flat(v16) -- inferred equivalent call
								magnitude3 = v17.Magnitude

								if magnitude3 > 0.0001 then
									v18 = v17 / magnitude3
								else
									v18 = vector2
								end

								v15 = angleBetween(v18, vector2) <= SoleTurn.OffAngle -- inferred equivalent call
							else
								v15 = false
							end
						end
					end
				else
					v15 = false
				end
			else
				v15 = false
			end
		else
			v15 = v5
		end

		if now < seg.t1 and seg.kind ~= "Glue" and not (v10 or v15) then
			return nil
		end

		v19 = v14 == "Sprint" and 3.2 or 1.6
		trajectory = Motion.trajectory
		pos = data.pos
		vel = data.vel
		topSpeed = data.topSpeed
		accelTime = data.accelTime
		decelTime = data.decelTime
		turn = data.turn
		turnaround = data.turnaround

		if Touch.Spin then
			keep = Touch.Spin.Keep
		end

		v20 = trajectory(pos, vel, v6, topSpeed, accelTime, decelTime, v19, turn, turnaround, v4, keep)

		if self.state == "Held" then
			v21 = self.hold

			if v5 then
				if self.queued then
					leg = self.queued
					self.queued = nil
					return { kind = "Release", pos = sample, vel = leg.vel, reason = "pass" }
				end

				leg = if v21 then v21.leg else Touch.PreferredLeg
				v22 = sample - data.pos
				v23 = flat(v22) -- inferred equivalent call
				vector3 = data.facing
				v24 = v23.Magnitude

				if v24 > 0.0001 then
					vector3 = v23 / v24
				end

				v25 = not data.locked and angleBetween(vector2, vector3) > Touch.DragAngle -- inferred equivalent call

				reverse = data.facing:Cross(Vector3.new(0, 1, 0))
				v26 = sample - (data.pos + reverse * (v2[leg] * SoleTurn.HipSide))
				seg2 = flat(v26).Magnitude <= SoleTurn.Reach -- inferred equivalent call

				v27, v28 = Motion.at(v20, Stop.HeldSoon)
				stopFront = flat(v28) -- inferred equivalent call

				if stopFront.Magnitude > Stop.DragSpeed then
					v29 = stopFront.Unit
				else
					v29 = vector2
				end

				if not v25 and data.vel:Dot(vector2) < -Stop.HeldTurn and seg2 and stopFront.Magnitude <= magnitude then
					return nil
				end

				self.state = "Roll"
				self.hold = nil

				if v25 then
					v30 = {
						pid = seg.pid,
						seq = seg.seq + 1,
						leg = leg,
						part = "Sole",
						kind = "Drag",
						stride = data.stride or 0,
						root = 0,
						nleg = 0,
						nt = 0
					}
					v31 = data.pos
					v30.root = flat(v31) -- inferred equivalent call
					v30.nt = now
					v32 = math.clamp(Stop.DragTime * 0.7, Stop.DragMin, Stop.DragMax)
					self.turnBackAt = nil
					self.dragEnd = now + v32
					v37, nextNode2 = Motion.at(v20, v32)

					if flat(nextNode2).Magnitude > Stop.DragSpeed then -- inferred equivalent call
						v39 = flat(nextNode2).Unit -- inferred equivalent call
					else
						v39 = vector2
					end

					v40 = v37 + v39 * Stop.DragPast
					v41 = data.facing:Cross(Vector3.new(0, 1, 0))
					v42 = v40 - v37
					v43 = flat(v42):Dot(v41) -- inferred equivalent call

					if v2[leg] * v43 < Stop.DragSide * 0.5 then
						v40 += v41 * (v2[leg] * Stop.DragSide * 0.5 - v43)
					end

					v44 = Vector3.new(v40.X, sample.Y, v40.Z)
					v45 = v44 - sample

					if flat(v45).Magnitude > Stop.DragMaxCarry then -- inferred equivalent call
						v46 = v44 - sample
						v44 = sample + flat(v46).Unit * Stop.DragMaxCarry -- inferred equivalent call
					end

					v47, v48 = Motion.at(v20, v32 + Glue.DragOn)
					v49 = flat(v48) -- inferred equivalent call
					v50 = v49.Magnitude

					if v50 > 0.0001 then
						v51 = v49 / v50
					else
						v51 = v39
					end

					v52 = v47 + v51 * Stop.DragPast - v44
					v53 = flat(v52) -- inferred equivalent call
					v54 = v53.Magnitude

					if v54 > 0.0001 then
						v39 = v53 / v54
					end

					v55 = v39 * math.min(
						math.max(v53.Magnitude / Glue.DragOn + Glue.DragLead, Stop.DragSpeed),
						Touch.MaxLaunch
					)

					if Touch.LeadMax then
						v56 = math.max(Touch.LeadFloor or 0, Stop.DragSpeed, flat(nextNode2).Magnitude + Touch.LeadMax) -- inferred equivalent call

						if v56 < v55.Magnitude then
							v55 = v55.Unit * v56
						end
					end

					seg3 = BallPath.carry(v30, now, sample, Vector3.new(0, 0, 0), now + v32, v44, v55)
					self.seg = seg3
					self.count += 1
					self.soleDir = vector2
					self.soleAgain = 0
					return { kind = "Touch", seg = seg3 }
				end

				v30 = TouchPlanner.swings(data.gait, now, v19, Touch.SwingShare)
				v31 = v29 * math.max(magnitude, 6)

				if Touch.LeadMax then
					v32 = math.max(Touch.LeadFloor or 0, magnitude + Touch.LeadMax)
				end

				v37 = math.min(Touch.StartMaxLaunch, v32 or 1e999)
				nextNode2 = self:_chooseNext(
						data,
						v20,
						v30,
						now,
						sample,
						v14,
						now + 0.1,
						sample + flat(v31) * 0.1, -- inferred equivalent call
						v37
					)
					or self:_fallbackPlan(
						data,
						v20,
						v14,
						0.55,
						3 - leg,
						sample.Y,
						sample + flat(v31) * 0.1, -- inferred equivalent call
						now + 0.1,
						v37
					)

				assert(nextNode2)
				v39 = self:_launch(
					data,
					now,
					sample,
					Vector3.new(0, 0, 0),
					nextNode2,
					leg,
					"Sole",
					"Start",
					0.1,
					v31,
					v32
				)
				self.seg = v39
				self.next = nextNode2
				self.count += 1
				self.soleDir = vector2
				self.soleAgain = 0
				return { kind = "Touch", seg = v39 }
			end

			self.turnBackAt = nil

			if self.queued then
				leg = self.queued
				self.queued = nil
				return { kind = "Release", pos = sample, vel = leg.vel, reason = "pass" }
			end

			if data.vel.Magnitude < 1.5 then
				leg = sample - data.pos
				v22 = flat(leg):Dot(data.facing) < 0 -- inferred equivalent call
			else
				v22 = false
			end

			if not (v21 and (angleBetween(v21.facing, data.facing) > 0.6981317007977318 or v22)) then -- inferred equivalent call
				return nil
			end

			v23 = data.pos + data.facing * Stop.StandAhead
			vector3 = Vector3.new(v23.X, seg.p0.Y, v23.Z)
			v24 = vector3 - sample

			if flat(v24).Magnitude > Stop.DragMaxCarry then -- inferred equivalent call
				v25 = vector3 - sample
				vector3 = sample + flat(v25).Unit * Stop.DragMaxCarry -- inferred equivalent call
			end

			if p.walls and (BallPath.offWalls(p.walls, sample, vector3) - vector3).Magnitude > 0.05 then
				return nil
			end

			v21.facing = data.facing
			v21.point = vector3
			reverse = {
				pid = seg.pid,
				seq = seg.seq + 1,
				leg = v21.leg,
				part = "Sole",
				kind = "Roll",
				stride = data.stride or 0,
				root = 0,
				nleg = 0,
				nt = 0
			}
			v26 = data.pos
			reverse.root = flat(v26) -- inferred equivalent call
			reverse.nt = now
			seg2 = BallPath.carry(reverse, now, sample, Vector3.new(0, 0, 0), now + 0.3, vector3, Vector3.new(0, 0, 0))
			self.seg = seg2
			return { kind = "Touch", seg = seg2 }
		end

		v21 = TouchPlanner.swings(data.gait, now, v19, Touch.SwingShare)
		leg = flat(vector) -- inferred equivalent call
		v22 = data.vel
		v23 = flat(v22) -- inferred equivalent call
		vector3 = data.facing
		v24 = v23.Magnitude

		if v24 > 0.0001 then
			vector3 = v23 / v24
		end

		v25 = leg.Magnitude

		if v25 > 0.0001 then
			vector3 = leg / v25
		end

		reverse = false

		if v5 and magnitude > 2 then
			v26 = data.vel
			seg2 = flat(v26) -- inferred equivalent call
			v27 = seg2.Magnitude

			if v27 > 0.0001 then
				v28 = seg2 / v27
			else
				v28 = vector3
			end

			if angleBetween(vector2, v28) > Touch.DragAngle then -- inferred equivalent call
				v58 = magnitude

				for i = 1, math.min(#v20.vel, 45) do
					v59 = v20.vel[i]
					v58 = math.min(v58, flat(v59).Magnitude) -- inferred equivalent call
				end

				if v58 < Glue.ReverseStop * magnitude then
					reverse = true
				elseif self.state == "Stop" and self.reverse == true and self.reverseDir ~= nil then
					reverse = angleBetween(self.reverseDir, vector2) < SoleTurn.Again -- inferred equivalent call
				else
					reverse = false
				end
			end
		end

		if
			reverse
			and self.state == "Roll"
			and seg.part == "Sole"
			and seg.leg ~= 0
			and seg.t1 > seg.t0 + 0.02
			and now < seg.t1 - Stop.LetGoLeft
		then
			self.stopDir = vector2
			stopFront = seg.leg
			v29 = flat(vector) -- inferred equivalent call
			v30 = data.facing
			v31 = v29.Magnitude

			if v31 > 0.0001 then
				v30 = v29 / v31
			end

			return self:_fireStop(data, stopFront, sample, vector, v30, true)
		end

		if self.state == "Roll" and (not v5 or reverse) then
			self.state = "Stop"
			self.stopSpeed = magnitude
			self.stopChase = nil

			if self.moveMode == "Side" or self.moveMode == "Back" then
				stopFront = self.moveMode
			end

			self.stopFront = stopFront
		end

		if self.state == "Stop" then
			if v5 and not reverse then
				self.state = "Roll"
				self.next = nil
				self.stopPlan = nil
				self.stopFront = nil
			else
				return deduplicatedTail()
			end
		end

		v29 = not v5 and 0 or angleBetween(vector2, vector3) -- inferred equivalent call

		if v5 then
			if Touch.CutAngle < v29 then
				v60 = v14 == "Close" or v14 == "Sprint"
			else
				v60 = false
			end
		else
			v60 = v5
		end

		if v60 and Touch.MaxCut < v29 then
			v30 = CFrame.Angles
			v31 = 0

			if vector3:Cross(vector2).Y >= 0 then
				v32 = Touch.MaxCut
			else
				v32 = -Touch.MaxCut
			end

			v61 = v30(v31, v32, 0) * vector3
		else
			v61 = vector2
		end

		if v60 then
			self.cutSince = now
		end

		nextNode = self.next

		if v10 then
			v37 = self.lastTouch

			if v37 == nil then
				nextNode2 = false
			else
				nextNode2 = v37.leg == seg.leg
			end

			v62 = {
				leg = seg.leg,
				t = now,
				land = 0,
				point = 0,
				part = "Sole",
				kind = "Turn",
				err = Vector3.new(0, 0, 0),
				k = 0,
				dir = 0,
				share = 1
			}
			v39 = if nextNode2 then v37.land else now
			v62.land = v39
			v62.point = sample

			if nextNode2 then
				v40 = v37.k
			end

			v62.k = v40
			v62.dir = vector2
			nextNode = nil
		end

		if nextNode and nextNode.kind == "Turn" then
			v41 = if v5 then vector2 else vector3
			v62 = self:_keepSole(data, v20, nextNode, v41)
			nextNode = nil
		end

		if nextNode and nextNode.kind ~= "Stop" and nextNode.kind ~= "Cushion" then
			for k, v149 in v21 do
				v63 = sameSwing(nextNode, v149, data) -- inferred equivalent call

				if v63 then
					v64 = nextNode.share and {
						leg = v149.leg,
						k = v149.k,
						land = v149.land,
						touch = math.max(nextNode.t, now),
						share = nextNode.share
					} or v149

					if v14 == "Side" or v14 == "Back" then
						part = nextNode.part
						v66, v67 = self:_natural(data, v20, v64, part, v14)
					else
						v68 = if v60 then v61 else nil
						v66, v67, part = self:_contact(data, v20, v64, v68)
					end

					sample2 = BallPath.sample(self.seg, v64.touch, p)
					v69 = sample2 - v66
					vector4 = flat(v69) -- inferred equivalent call
					v70 = Touch.KeepReach * (math.max(v64.touch - now, 0) * 0.5 + 1)
					v71 = v64.touch - now <= Touch.CrossLate and vector4.Magnitude <= Touch.LastReach and 1e999 or v70

					if v64.touch - now > Touch.CrossLate then
						if v14 == "Side" or v14 == "Back" then
							v72 = data.facing
						else
							v72 = v67
						end

						v73 = if v60 then v61 else v67
						v74 = self:_crosses(data, v20, v64, sample2, v72, part, v73) > Touch.CrossTouch
					else
						v74 = false
					end

					v75 = vector4:Dot(v67)
					magnitude4 = (vector4 - v67 * v75).Magnitude
					v76 = v71 or 1

					reach = Rules.Glue.Reach

					if v75 <= reach.Ahead * v76 and -v75 <= reach.Back * v76 then
						v77 = magnitude4 <= reach.Side * v76
					else
						v77 = false
					end

					if not (v77 and not v74) then
						break
					end

					v62 = {
						leg = v64.leg,
						t = v64.touch,
						land = v64.land,
						point = sample2,
						part = part,
						kind = v60 and "Cut" or nextNode.kind,
						err = vector4,
						k = v64.k,
						dir = 0,
						share = 0
					}
					dir = if v60 then v61 else nil
					v62.dir = dir
					v62.share = v64.share
					v79 = vector4:Dot(v67)
					magnitude5 = (vector4 - v67 * v79).Magnitude
					v80 = v71 or 1

					cutReach = Touch.CutReach

					if v79 <= cutReach.Ahead * v80 and -v79 <= cutReach.Back * v80 then
						v81 = magnitude5 <= cutReach.Side * v80
					else
						v81 = false
					end

					v62.stretch = not v81
					break
				end
			end
		end

		nextNode3 = v62 or self:_redesignate(data, v21, v20, v14, v60, v61, vector3, v19, nextNode, nil, nil, true)

		v42 = false

		if (v14 == "Close" or v14 == "Sprint") and (not nextNode3 or nextNode3.kind ~= "Turn") then
			v43 = self.seg

			if nextNode3 then
				v44 = nextNode3.t
			else
				v44 = now + Feet.Look
			end

			v45 = self:_strays(data, v20, v43, v44)

			if v45 then
				if nextNode3 then
					v46 = nextNode3.t - 0.001
				else
					v46 = now + Feet.Look
				end

				v48 = self:_soonest(data, v21, v20, v14, v60, v61, v46)

				if v48 then
					nextNode3 = v48
				end
			end

			if v45 == nil then
				v47 = false
			else
				v47 = v48 == nil
			end

			if
				v47
				and v5
				and seg.leg ~= 0
				and seg.part ~= "Sole"
				and seg.t1 <= seg.t0 + 0.001
				and now - seg.t0 <= Touch.FollowFor
				and self.followAt ~= seg.t0
				and self.lastTouch
				and self.lastTouch.leg == seg.leg
			then
				v49 = self.lastTouch
				nextNode3 = {
					leg = seg.leg,
					t = now,
					land = v49.land,
					point = sample,
					part = seg.part,
					kind = "Tap",
					err = Vector3.new(0, 0, 0),
					k = v49.k,
					share = 1
				}
				self.followAt = now
				v47 = false
			end

			if v5 and (v47 or SoleTurn.Angle <= v29) then
				v50 = self:_soleTurn(data, v20, vector2, now + SoleTurn.Look)

				if v50 and (v47 or not nextNode3 or v50.t <= nextNode3.t + SoleTurn.Wait) then
					nextNode3 = v50
				end
			end

			v51 = v14 == "Sprint" or now - (self.sprintAt or -1e999) < SoleTurn.ChaseAfter
			v52 = not v51 and flat(vector).Magnitude > SoleTurn.ChaseSpeed -- inferred equivalent call

			if v47 and v5 and (v51 or v52) and (not nextNode3 or nextNode3.kind ~= "Turn") then
				v53 = sample - data.pos

				if flat(v53):Dot(vector3) > 0 and angleBetween(vector2, vector3) <= SoleTurn.ChaseAngle then -- inferred equivalent call
					self.chaseSince = self.chaseSince or now
					v54 = now - self.chaseSince

					if v51 then
						v55 = SoleTurn.ChaseMax
					else
						v55 = SoleTurn.RunOnMax
					end

					if v54 <= v55 then
						v42 = true
						v56 = flat(vector).Magnitude -- inferred equivalent call
						seg3 = angleBetween(vector2, vector3) -- inferred equivalent call

						if (SoleTurn.ChaseSteer or 0) > 0 and seg3 > 0.001 then
							v83 = math.min(seg3, SoleTurn.ChaseSteer)
							angles = CFrame.Angles
							v84 = 0

							if not (vector2:Cross(vector3).Y >= 0) then
								v83 = -v83
							end

							v85 = angles(v84, v83, 0) * vector2
						else
							v85 = vector2
						end

						assist = { target = 0 }

						if v51 then
							v87 = math.max(magnitude, v56)
						else
							v87 = math.max(
								magnitude,
								(math.min(
									v56 + SoleTurn.ChaseGain,
									math.max(magnitude, data.topSpeed) + SoleTurn.ChaseGain
								))
							)
						end

						assist.target = v85 * v87
						self.assist = assist
					end
				end
			end

			rescue = SoleTurn.Rescue

			if rescue and v47 and v5 and not v42 and (not nextNode3 or nextNode3.kind ~= "Turn") then
				v88 = sample - data.pos

				if flat(v88).Magnitude <= rescue.Range then -- inferred equivalent call
					self.rescueSince = self.rescueSince or now

					if now - self.rescueSince <= rescue.Max then
						v42 = true
						v89 = sample + vector * rescue.Lead - data.pos
						v90 = flat(v89) -- inferred equivalent call
						magnitude6 = v90.Magnitude

						if magnitude6 > 0.0001 then
							v91 = v90 / magnitude6
						else
							v91 = vector2
						end

						v92 = angleBetween(vector2, v91) -- inferred equivalent call
						v93 = math.min(v92, rescue.Steer)

						if v92 > 0.001 then
							angles2 = CFrame.Angles
							v94 = 0

							if not (vector2:Cross(v91).Y >= 0) then
								v93 = -v93
							end

							v95 = angles2(v94, v93, 0) * vector2
						else
							v95 = vector2
						end

						self.assist = {
							target = v95 * math.clamp(
								flat(vector):Dot(v95) + rescue.Gain, -- inferred equivalent call
								magnitude,
								(math.max(magnitude, Touch.SprintBurst))
							)
						}
					end
				end
			end
		end

		if (v14 == "Side" or v14 == "Back") and v5 then
			sideSoon = SoleTurn.SideSoon
			v96 = BallPath.sample(seg, now + sideSoon, p) - Motion.at(v20, sideSoon)
			magnitude7 = flat(v96).Magnitude -- inferred equivalent call
			nextNode3 = (not nextNode3 or sideSoon < nextNode3.t - now and SoleTurn.SideAway < magnitude7)
				and self:_soleTurn(data, v20, vector2, now + SoleTurn.Look)
				or nextNode3

			rescue2 = SoleTurn.Rescue

			if rescue2 and not nextNode3 then
				v97 = sample - data.pos

				if flat(v97).Magnitude <= rescue2.Range then -- inferred equivalent call
					self.rescueSince = self.rescueSince or now

					if now - self.rescueSince <= rescue2.Max then
						v42 = true
						v98 = sample + vector * rescue2.Lead - data.pos
						v99 = flat(v98) -- inferred equivalent call
						magnitude8 = v99.Magnitude

						if magnitude8 > 0.0001 then
							v100 = v99 / magnitude8
						else
							v100 = vector2
						end

						v101 = angleBetween(vector2, v100) -- inferred equivalent call
						v102 = math.min(v101, rescue2.SideSteer or rescue2.Steer)

						if v101 > 0.001 then
							angles3 = CFrame.Angles
							v103 = 0

							if not (vector2:Cross(v100).Y >= 0) then
								v102 = -v102
							end

							v104 = angles3(v103, v102, 0) * vector2
						else
							v104 = vector2
						end

						self.assist = {
							target = v104 * math.clamp(
								flat(vector):Dot(v104) + rescue2.Gain, -- inferred equivalent call
								magnitude,
								(math.max(magnitude, Touch.SprintBurst))
							)
						}
					end
				end
			end
		end

		if not v42 then
			self.chaseSince = nil
			self.rescueSince = nil
		end

		v105 = Feet.CatchLetGo and now - (self.sprintAt or -1e999) < Feet.CatchLetGo

		if v14 == "Close" and v5 and (not nextNode3 or nextNode3.t - now > Feet.CatchWithin or v105) then
			v106 = vector:Dot(vector2)
			v107 = sample - data.pos
			v108 = flat(v107):Dot(vector2) -- inferred equivalent call

			if v108 > 0 and data.topSpeed + 0.5 < v106 and angleBetween(vector3, vector2) < Feet.CatchAngle then -- inferred equivalent call
				if Feet.CatchNear then
					v109 = Feet.CatchUp * math.clamp((v108 - Feet.CatchNear) / Feet.CatchNear, 0, 1)
				else
					v109 = Feet.CatchUp
				end

				self.assist = {
					target = vector2 * math.min(v106 + v109, Feet.CatchMax)
				}
			end
		end

		if TouchPlanner.debug then
			Debug = TouchPlanner.debug
			format = string.format
			v110 = "    free kept=%s fresh=%s cutting=%s"

			if nextNode == nil or nextNode3 == nil or nextNode.leg ~= nextNode3.leg then
				v111 = false
			elseif nextNode.k == nil then
				v111 = math.abs(nextNode3.land - nextNode.land) < 0.3 / math.max(data.gait.freq, 0.5)
			else
				v111 = nextNode.k == nextNode3.k
			end

			Debug(format(
				v110,
				tostring(v111),
				not nextNode3 and "-" or string.format(
					"%d@%.2f share=%s stretch=%s",
					nextNode3.leg,
					nextNode3.t - now,
					tostring(nextNode3.share),
					(tostring(nextNode3.stretch))
				),
				(tostring(v60))
			))
		end

		self.next = nextNode3

		v112 = (not nextNode3 or nextNode3.kind ~= "Turn" or not Touch.EarlyBy) and 0.0001
			or math.min(v7 * 0.5, Touch.EarlyBy)

		if not nextNode3 or now < nextNode3.t - math.max(v112, 0.0001) then
			return nil
		end

		if self.queued then
			soleDir = self.queued
			self.queued = nil
			return { kind = "Release", pos = sample, vel = soleDir.vel, reason = "pass" }
		end

		self.count += 1
		self.lastTouch = { leg = nextNode3.leg, land = nextNode3.land, k = nextNode3.k }
		self.lastTouchTime = now
		self.soleAgain = not v10 and 0 or (self.soleAgain or 0) + 1

		if nextNode3.kind == "Turn" and v5 then
			soleDir = vector2
		end

		self.soleDir = soleDir

		if nextNode3.kind == "Cut" then
			self.lastCutTime = now

			if nextNode3.dir then
				y = math.sign(vector3:Cross(nextNode3.dir).Y)
			end

			self.lastCutSide = y
		end

		if nextNode3.kind == "Turn" then
			v114 = SoleTurn.Time
			v115, v116 = Motion.at(v20, v114)
			v117 = flat(v116) -- inferred equivalent call
			magnitude9 = v117.Magnitude

			if magnitude9 > 0.0001 then
				vector2 = v117 / magnitude9
			end

			v118 = vector2:Cross(Vector3.new(0, 1, 0))
			v119 = sample + flat(v116) * v114 -- inferred equivalent call

			v120 = v115 + vector2 * SoleTurn.Ahead + v118 * (v2[nextNode3.leg] * SoleTurn.Side)

			if v14 == "Side" or v14 == "Back" then
				if data.locked and data.view then
					v121 = data.view
				else
					v121 = data.facing
				end

				if v14 == "Back" then
					v122 = Rules.Side.BackFront
				else
					v122 = Rules.Side.Front
				end

				v120 = v115 + v121 * v122
			end

			v123 = v120 - v119
			v124 = flat(v123) -- inferred equivalent call

			if v124.Magnitude > SoleTurn.Pull then
				v124 = v124.Unit * SoleTurn.Pull
			end

			v125 = flat(v116) + v124 / v114 -- inferred equivalent call

			if v125.Magnitude > Touch.MaxLaunch then
				v125 = v125.Unit * Touch.MaxLaunch
			end

			v126 = now + v114
			v127 = sample + v125 * v114
		end

		if nextNode3.kind == "Turn" then
			v128 = math.max(SoleTurn.TurnFloor or Touch.StartMaxLaunch, data.vel.Magnitude + SoleTurn.TurnLead)
		end

		if Touch.LeadMax then
			v129 = math.max(Touch.LeadFloor or 0, data.vel.Magnitude + Touch.LeadMax)
		end

		if v128 and v129 then
			v129 = math.min(v129, v128)
		end

		if nextNode3.kind == "Cut" or nextNode3.kind == "Turn" then
			sprintCutGap = Touch.SprintCutGap
		end

		nextNode4 = self:_chooseNext(data, v20, v21, now, sample, v14, v126, v127, v128, sprintCutGap)
			or self:_fallbackPlan(data, v20, v14, 0.5, 3 - nextNode3.leg, sample.Y)

		assert(nextNode4)

		v131 = nextNode3.kind == "Turn" and v125 or vector

		if (v14 == "Side" or v14 == "Back") and nextNode3.kind ~= "Turn" then
			v114 = (nextNode4.t - now) * Rules.Side.RollShare
			v132 = Motion.at(v20, v114) - v20.pos[1]
			v125 = flat(v132) / math.max(v114, 0.001) -- inferred equivalent call
			v131 = data.vel
		end

		if nextNode3.kind == "Turn" then
			v133 = "Turn"
		elseif v14 == "Back" then
			v133 = "Drag"
		else
			v133 = if v14 == "Side" then "Roll" else nextNode3.kind
		end

		seg4 = self:_launch(data, now, sample, v131, nextNode4, nextNode3.leg, nextNode3.part, v133, v114, v125, v129)

		if v14 ~= "Side" and v14 ~= "Back" and self:_throughBody(data, v20, seg4, nextNode4.t) then
			clone = table.clone(v21)
			v135 = nextNode4
			v138 = -1

			for i = 0, Feet.Others do
				if v135 then
					for k, v149 in Feet.Out do
						if v149 > 0 then
							_, v140 = Motion.at(v20, v135.t - now)
							v141 = flat(v140) -- inferred equivalent call
							vector5 = data.facing
							magnitude10 = v141.Magnitude

							if magnitude10 > 0.0001 then
								vector5 = v141 / magnitude10
							end

							v142 = vector5:Cross(Vector3.new(0, 1, 0))
							v143 = sample - Motion.at(v20, v135.t - now)

							if not (flat(v143):Dot(v142) >= 0) then -- inferred equivalent call
								v142 = -v142
							end

							plan = table.clone(v135)
							plan.point = v135.point + v142 * v149
							plan.err = (v135.err or Vector3.new(0, 0, 0)) + v142 * v149
						else
							plan = v135
						end

						seg5 = self:_launch(
							data,
							now,
							sample,
							v131,
							plan,
							nextNode3.leg,
							nextNode3.part,
							v133,
							v114,
							v125,
							v129
						)
						v146 = self:_clearance(data, v20, seg5, (math.min(plan.t, now + Glue.ClearFor)))

						if Glue.Clear <= v146 then
							v136 = { plan = plan, seg = seg5 }
							break
						elseif v138 < v146 then
							v138 = v146
							v137 = { plan = plan, seg = seg5 }
						end
					end

					if v136 then
						break
					end

					for j = #clone, 1, -1 do
						if clone[j].leg == v135.leg and clone[j].k == v135.k then
							table.remove(clone, j)
						end
					end
				end

				v135 = self:_chooseNext(data, v20, clone, now, sample, v14, nil, nil, nil, sprintCutGap)

				if not v135 then
					break
				end
			end

			v147 = v136 or v137

			if TouchPlanner.debug and not v136 then
				TouchPlanner.debug(string.format("    through widest=%.2f", v138))
			end

			if v147 then
				nextNode4 = v147.plan
				seg4 = v147.seg
			end
		end

		self.seg = seg4
		self.next = nextNode4
		return { kind = "Touch", seg = seg4 }
	end

	self.stopDir = nil
	v15 = seg.leg
	v16 = flat(vector) -- inferred equivalent call
	v17 = data.facing
	magnitude3 = v16.Magnitude

	if magnitude3 > 0.0001 then
		v17 = v16 / magnitude3
	end

	return self:_fireStop(data, v15, sample, vector, v17, true)
end

function class:update(data)
	local walls = data.P.walls
	local input

	if walls and data.input.Magnitude > 0.1 then
		input = wallInput(walls, data.pos, data.vel, data.input, BallPath.sample(self.seg, data.now, data.P))
	end

	local v4

	if Rules.Move.BodyFirst then
		v4 = self._updateFree
	else
		v4 = self._update
	end

	local v5

	if input and not ((input - data.input).Magnitude < 0.001) then
		local clone = table.clone(data)
		clone.input = input
		v5 = v4(self, clone)
		local magnitude = input.Magnitude

		if not self.assist then
			self.assist = {
				target = not (magnitude > 0.1) and Vector3.new(0, 0, 0) or input / magnitude * (data.topSpeed * math.min(magnitude, 1))
			}
		end

		if not self.face and magnitude > 0.1 then
			self.face = input / magnitude
		end
	else
		v5 = v4(self, data)
	end

	if walls and self.assist then
		self.assist.target = pastLines(walls, data.pos, data.vel, self.assist.target)
	end

	return v5
end

function class:_update(data)
	local now = data.now
	local p = data.P
	local seg = self.seg
	local sample, vel = BallPath.sample(seg, now, p)
	local magnitude = vel.Magnitude
	local magnitude2 = data.vel.Magnitude
	local magnitude3 = data.input.Magnitude
	local v4 = magnitude3 > 0.1
	local vector = not v4 and Vector3.new(0, 0, 0) or data.input / magnitude3
	local v5 = vector * (data.topSpeed * math.min(magnitude3, 1))
	local v6

	if self.holdPace and now - self.holdPaceAt < 0.1 then
		v6 = math.max(magnitude2, self.holdPace)
	else
		v6 = magnitude2
	end

	self.assist = nil
	self.face = nil
	self.faceCut = false
	self:_countLandings(data.gait)

	local magnitude4 = flat(sample - data.pos).Magnitude -- inferred equivalent call

	if Rules.Release.LostDistance < magnitude4 then
		self.lostSince = self.lostSince or now

		if now - self.lostSince > Rules.Release.LostTime then
			return { kind = "Release", pos = sample, vel = vel, reason = "lost" }
		end
	else
		self.lostSince = nil
	end

	if self.kickHold and now < self.kickHold then
		return nil
	end

	local v7 = "Close"
	local v8

	if v4 then
		local v9

		if data.locked and data.view then
			v9 = data.view
		else
			v9 = data.facing
		end

		v8 = vector:Dot(v9)
	else
		v8 = 1
	end

	local v9

	if data.locked and v4 and v8 < 0.55 then
		v9 = v8 < -0.55 and "Back" or "Side"
	else
		v9 = v4 and data.sprint and (Touch.SprintMinSpeed < magnitude2 or self.mode == "Sprint") and "Sprint" or v7
	end

	self.mode = v9

	if v4 then
		self.moveMode = v9
	end

	if now < seg.t1 then
		if self.state == "Held" or seg.kind == "Drag" and v9 ~= "Back" then
			self.assist = { target = Vector3.new(0, 0, 0) }
		end

		return nil
	else
		local v10 = v9 == "Sprint" and 3.2 or 1.6
		local trajectory = Motion.trajectory(
			data.pos,
			data.vel,
			v5,
			data.topSpeed,
			data.accelTime,
			data.decelTime,
			v10,
			data.turn,
			data.turnaround
		)

		if self.state == "Held" then
			local hold = self.hold

			if v4 then
				if self.queued then
					local queued = self.queued
					self.queued = nil
					return { kind = "Release", pos = sample, vel = queued.vel, reason = "pass" }
				else
					local leg

					if hold then
						leg = hold.leg
					else
						leg = Touch.PreferredLeg
					end

					local v11 = unit(flat(sample - data.pos), data.facing) -- inferred equivalent call

					local v12 = not data.locked and angleBetween(vector, v11) > Touch.DragAngle -- inferred equivalent call

					if v12 and magnitude2 > 4 then
						self.assist = { target = Vector3.new(0, 0, 0) }
						return nil
					end

					if not v12 and data.vel:Dot(vector) < -Stop.HeldTurn then
						return nil
					end

					self.state = "Roll"
					self.hold = nil

					if v12 then
						local v13 = {
							pid = seg.pid,
							seq = seg.seq + 1,
							leg = leg,
							part = "Sole",
							kind = "Drag",
							stride = data.stride or 0,
							root = flat(data.pos), -- inferred equivalent call
							nleg = 0,
							nt = now
						}

						local v14 = sample + vector * math.max(flat(data.pos - sample):Dot(vector) + Stop.DragPast, 0.5) -- inferred equivalent call
						local cross = data.facing:Cross(Vector3.new(0, 1, 0))
						local dot = flat(v14 - data.pos):Dot(cross) -- inferred equivalent call

						if v2[leg] * dot < Stop.DragSide then
							v14 += cross * (v2[leg] * Stop.DragSide - dot)
						end

						local v15 = Stop.DragTime * 0.7

						if self.turnBackAt then
							local v16

							if (self.stopSpeed or 0) > Touch.SprintMinSpeed then
								v16 = Stop.SprintTurnBack
							else
								v16 = Stop.TurnBack
							end

							v15 = math.clamp(v16 - (now - self.turnBackAt), Stop.DragMin, Stop.DragMax)
						end

						self.turnBackAt = nil
						self.dragEnd = now + v15
						local carry = BallPath.carry(
							v13,
							now,
							sample,
							Vector3.new(0, 0, 0),
							now + v15,
							v14,
							vector * Stop.DragSpeed
						)
						self.seg = carry
						self.count += 1
						self.assist = { target = Vector3.new(0, 0, 0) }
						return { kind = "Touch", seg = carry }
					else
						local swings = TouchPlanner.swings(data.gait, now, v10, Touch.SwingShare)
						local v13 = vector * math.max(magnitude2, 6)
						local nextNode = self:_chooseNext(
								data,
								trajectory,
								swings,
								now,
								sample,
								v9,
								now + 0.1,
								sample + flat(v13) * 0.1, -- inferred equivalent call
								Touch.StartMaxLaunch
							)
							or self:_fallbackPlan(data, trajectory, v9, 0.55, 3 - leg, sample.Y)

						assert(nextNode)
						local launch = self:_launch(
							data,
							now,
							sample,
							Vector3.new(0, 0, 0),
							nextNode,
							leg,
							"Sole",
							"Start",
							0.1,
							v13
						)
						self.seg = launch
						self.next = nextNode
						self.count += 1
						self.soleDir = vector
						self.soleAgain = 0
						return { kind = "Touch", seg = launch }
					end
				end
			else
				self.turnBackAt = nil

				if self.queued then
					local queued = self.queued
					self.queued = nil
					return { kind = "Release", pos = sample, vel = queued.vel, reason = "pass" }
				else
					if not (hold and angleBetween(hold.facing, data.facing) > 0.6981317007977318) then -- inferred equivalent call
						return nil
					end

					local v11 = data.pos + data.facing * Stop.StandAhead
					local vector3 = Vector3.new(v11.X, seg.p0.Y, v11.Z)

					if p.walls and (BallPath.offWalls(p.walls, sample, vector3) - vector3).Magnitude > 0.05 then
						return nil
					end

					hold.facing = data.facing
					hold.point = vector3
					local v12 = {
						pid = seg.pid,
						seq = seg.seq + 1,
						leg = hold.leg,
						part = "Sole",
						kind = "Roll",
						stride = data.stride or 0,
						root = flat(data.pos), -- inferred equivalent call
						nleg = 0,
						nt = now
					}
					local carry = BallPath.carry(
						v12,
						now,
						sample,
						Vector3.new(0, 0, 0),
						now + 0.3,
						vector3,
						Vector3.new(0, 0, 0)
					)
					self.seg = carry
					return { kind = "Touch", seg = carry }
				end
			end
		else
			local swings = TouchPlanner.swings(data.gait, now, v10, Touch.SwingShare)
			local vector2 = unit(flat(vel), unit(flat(data.vel), data.facing)) -- inferred equivalent call
			local reverse

			if v4 then
				if magnitude > 2 then
					reverse = angleBetween(vector, vector2) > Touch.DragAngle -- inferred equivalent call
				else
					reverse = false
				end
			else
				reverse = v4
			end

			if self.state == "Roll" and (not v4 or reverse) and (magnitude > 0.5 or Stop.SoleReach < magnitude4) then
				self.state = "Stop"
				self.stopSpeed = magnitude2
				self.stopChase = false
				local turnBackAt

				if reverse then
					turnBackAt = now
				end

				self.turnBackAt = turnBackAt
				self.stopFacing = data.facing
				local stopFront

				if self.moveMode == "Side" or self.moveMode == "Back" then
					stopFront = self.moveMode
				end

				self.stopFront = stopFront
			elseif self.state == "Roll" and not v4 and magnitude <= 0.5 and magnitude4 <= Stop.SoleReach then
				self.state = "Stop"
				self.stopSpeed = magnitude2
				self.stopChase = false
				self.turnBackAt = nil
				self.stopFront = nil
			end

			if self.state == "Stop" then
				if v4 and not reverse then
					self.state = "Roll"
					self.next = nil
					self.stopPlan = nil
					self.stopFront = nil
				else
					self.reverse = reverse

					if reverse then
						self.face = self.stopFacing
					end

					local stopPlan = self.stopPlan

					if stopPlan and stopPlan.k ~= nil and stopPlan.k < 0 and magnitude4 <= Stop.SoleMax + 0.8 then
						return self:_fireStop(data, stopPlan.leg, sample, vel, vector2)
					end

					local v11 = math.clamp(
						math.max(magnitude4 - Stop.SoleReach, 0) / math.max(magnitude2, 1) + Stop.Lookahead,
						Stop.Lookahead,
						Stop.FarLookahead
					)
					local swings2 = TouchPlanner.swings(data.gait, now, v11, Rules.Touch.SoleShare)
					local v12, v13

					if self.stopFront then
						v12, v13 = self:_planStopFront(data, swings2, vector2)
					else
						v13 = 0
					end

					if not v12 then
						v12, v13 = self:_planStop(data, swings2, vector2)

						if v12 and Stop.SoleMax + 0.5 < magnitude4 and (v12.land - now > 0.5 or self.stopChase) then
							v12 = nil
						end
					end

					if
						(not data.gait.active or magnitude2 < 1.5)
						and magnitude4 <= Stop.SoleReach + 0.4
						and magnitude < 6
					then
						return self:_fireStop(data, ballSideLeg(data), sample, vel, vector2)
					end

					self.stopPlan = v12 and { leg = v12.leg, land = v12.land, k = v12.k } or nil

					if not v12 then
						self.stopChase = true
						return self:_chaseToStop(data, swings, sample, vel, vector2, magnitude4)
					end

					local sample2 = BallPath.sample(seg, v12.land, p)

					local vector3 = flat(sample2 - data.pos) -- inferred equivalent call
					local v14 = vector3 - vector2 * vector3:Dot(vector2)
					local target = vector2 * v13

					if v14.Magnitude > Stop.SoleSide then
						target += v14.Unit * math.min(
							(v14.Magnitude - Stop.SoleSide) / math.max(v12.land - now, 0.15),
							Stop.SideClose
						)
					end

					self.assist = { target = target }
					self.next = {
						leg = v12.leg,
						t = v12.land,
						land = v12.land,
						point = sample2,
						part = "Sole",
						kind = "Stop",
						err = Vector3.new(0, 0, 0),
						k = v12.k
					}

					if not (v12.land - 0.0001 <= now) then
						return nil
					end

					if magnitude4 <= Stop.SoleMax + 0.8 then
						return self:_fireStop(data, v12.leg, sample, vel, vector2)
					end

					self.stopPlan = nil
					self.next = nil
					return self:_chaseToStop(data, swings, sample, vel, vector2, magnitude4)
				end
			end

			local v11 = not v4 and 0 or angleBetween(vector, vector2) -- inferred equivalent call
			local v12

			if v4 then
				if Touch.CutAngle < v11 then
					v12 = v9 == "Close" or v9 == "Sprint"
				else
					v12 = false
				end
			else
				v12 = v4
			end

			if v12 and v9 == "Sprint" and flat(sample - data.pos):Dot(vector2) > 0 then -- inferred equivalent call
				v6 = math.max(v6, Rules.Move.TurnSprint)
			end

			local v13

			if v9 == "Close" and self.lastCutTime ~= nil and now - self.lastCutTime < Touch.CutFollow then
				v13 = self.lastCutSide == nil or not v4 or math.sign(vector2:Cross(vector).Y) == self.lastCutSide
			else
				v13 = false
			end

			local cutSide = not v4 and 0 or math.sign(vector2:Cross(vector).Y)

			if v12 and not v13 and (not self.cutSince or cutSide ~= self.cutSide) then
				self.cutSince = now
				self.cutSide = cutSide
				self.cutFacing = data.facing
				local v14

				if v9 == "Sprint" then
					v14 = Touch.SprintSet
				else
					v14 = Touch.CutSet
				end

				self.cutSetUntil = now + v14
				self.setVel = nil

				if v9 == "Sprint" then
					self:_sprintSet(data, swings, vector2, vector, v11, v6, v5, v10)
				end
			elseif not (v12 or self.cutSetUntil) then
				self.cutSince = nil
				self.cutFacing = nil
				self.setVel = nil
			end

			if self.cutSetUntil and (self.cutSetUntil <= now or v9 == "Side" or v9 == "Back") then
				self.cutSetUntil = nil
			end

			local v14

			if self.cutSetUntil then
				v14 = self.cutSetUntil - now
			end

			local v15

			if v14 then
				local target = self.setVel or unit(flat(data.vel), vector2) * math.max(v6, 4) -- inferred equivalent call
				self.holdPace = target.Magnitude
				self.holdPaceAt = now
				self.assist = { target = target }
				v15 = setPath(data, target, v14, v5, v10)
			else
				v15 = trajectory
			end

			local function faceLine()
				local assist = self.assist

				if self.cutSetUntil and self.cutFacing then
					self.face = self.cutFacing
					self.faceCut = true
				elseif v12 and self.cutFacing and assist and assist.target.Magnitude > 1 then
					local v16 = unit(flat(assist.target), vector2) -- inferred equivalent call

					if angleBetween(v16, vector2) < angleBetween(v16, vector) then -- inferred equivalent call
						self.face = self.cutFacing
						self.faceCut = true
					end
				end
			end

			local v16

			if v12 and v9 == "Close" and Touch.MaxCut < v11 then
				local v17

				if vector2:Cross(vector).Y >= 0 then
					v17 = Touch.MaxCut
				else
					v17 = -Touch.MaxCut
				end

				v16 = CFrame.Angles(0, v17, 0) * vector2
			else
				v16 = vector
			end

			local nextNode = self.next
			local nextNode2 = nil
			local v17 = unit(flat(data.vel), vector2) -- inferred equivalent call

			local function keepOn(p2, flag: boolean)
				assert(nextNode)

				for _, swing in swings do
					if sameSwing(nextNode, swing, data) then -- inferred equivalent call
						if nextNode.share then
							local gait = data.gait
							local v18 = (1 - gait.beta) / math.max(gait.freq, 0.05)
							swing = {
								leg = swing.leg,
								k = swing.k,
								land = swing.land,
								touch = math.max(swing.land - (1 - nextNode.share) * v18, now),
								share = nextNode.share
							}
						end

						local part, v18, v19

						if v9 == "Side" or v9 == "Back" then
							part = nextNode.part
							v18, v19 = self:_natural(data, p2, swing, part, v9)
						else
							local v20

							if v12 then
								v20 = v16
							end

							v18, v19, part = self:_contact(data, p2, swing, v20)
						end

						local sample2 = BallPath.sample(seg, swing.touch, p)
						local vector3 = flat(sample2 - v18) -- inferred equivalent call

						local v20 = not flag and 1 or Touch.KeepReach * (math.max(swing.touch - now, 0) * 0.5 + 1)
						local v21 = nextNode.kind == "Cut"
							and v12
							and swing.touch - now <= Touch.CrossLate
							and vector3.Magnitude <= Touch.LastReach
							and 1e999
							or v20
						local v22

						if swing.touch - now > Touch.CrossLate then
							local v23

							if v9 == "Side" or v9 == "Back" then
								v23 = data.facing
							else
								v23 = v19
							end

							local v24 = if v12 then v16 else v19
							v22 = self:_crosses(data, p2, swing, sample2, v23, part, v24) > Touch.CrossTouch
						else
							v22 = false
						end

						local v23 = v12
						local dot = vector3:Dot(v19)
						local magnitude5 = (vector3 - v19 * dot).Magnitude
						local v24 = v21 or 1
						local v25

						if v9 == "Sprint" then
							if math.abs(dot) <= Touch.ReachAlong * v24 then
								v25 = magnitude5 <= Touch.ReachSide * v24
							else
								v25 = false
							end
						else
							local v26

							if v23 then
								v26 = Touch.CutReach
							else
								v26 = Touch.CloseReach
							end

							if dot <= v26.Ahead * v24 and -dot <= v26.Back * v24 then
								v25 = magnitude5 <= v26.Side * v24
							else
								v25 = false
							end
						end

						if not v25 or v12 and nextNode.kind ~= "Cut" or v22 then
							return nil
						end

						local result = {
							leg = swing.leg,
							t = swing.touch,
							land = swing.land,
							point = sample2,
							part = part,
							kind = v12 and "Cut" or nextNode.kind,
							err = vector3,
							k = swing.k,
							dir = 0,
							share = 0
						}
						local dir

						if v12 then
							dir = v16
						end

						result.dir = dir
						result.share = swing.share
						return result
					end
				end

				return nil
			end

			if nextNode and nextNode.kind ~= "Stop" and nextNode.kind ~= "Cushion" then
				if nextNode.held and v9 == "Sprint" and not (self.cutSince and now - self.cutSince < Touch.CutHold) then
					nextNode2 = keepOn(v15, false)

					if not nextNode2 then
						local target = v17 * math.max(v6, 4)
						nextNode2 = keepOn(
							holdPath(Motion.trajectory( -- inferred equivalent call
								data.pos,
								data.vel,
								target,
								data.topSpeed,
								data.accelTime,
								data.decelTime,
								v10,
								data.turn,
								data.turnaround
							)),
							true
						)

						if nextNode2 then
							nextNode2.held = true
							self.assist = { target = target }
							self.holdPace = target.Magnitude
							self.holdPaceAt = now
						end
					end
				else
					nextNode2 = keepOn(v15, true)

					if nextNode2 and object[v15] then
						nextNode2.held = true
					end
				end
			end

			if not nextNode2 then
				nextNode2 = self:_redesignate(data, swings, v15, v9, v12, v16, vector2, v10, nextNode)

				if nextNode2 and object[v15] then
					nextNode2.held = true
				end

				local v18 = flat(vel):Dot(v17) < math.max(v6, 4) + 1 -- inferred equivalent call

				if not nextNode2 and v18 and v9 ~= "Side" and v9 ~= "Back" and not (v12 or self.cutSince) then
					local target = v17 * math.max(v6, 4)
					nextNode2 = self:_redesignate(
						data,
						swings,
						holdPath(Motion.trajectory( -- inferred equivalent call
							data.pos,
							data.vel,
							target,
							data.topSpeed,
							data.accelTime,
							data.decelTime,
							v10,
							data.turn,
							data.turnaround
						)),
						v9,
						v12,
						v16,
						vector2,
						v10,
						nextNode
					)

					if nextNode2 then
						nextNode2.held = true
						self.assist = { target = target }
						self.holdPace = target.Magnitude
						self.holdPaceAt = now
					elseif magnitude > 2 and flat(sample - data.pos):Dot(vector2) < Touch.Ahead.Laces + 1.9 then -- inferred equivalent call
						local target2 = vector2 * (magnitude * 0.6)
						nextNode2 = self:_redesignate(
							data,
							swings,
							holdPath(Motion.trajectory( -- inferred equivalent call
								data.pos,
								data.vel,
								target2,
								data.topSpeed,
								data.accelTime,
								data.decelTime,
								v10,
								data.turn,
								data.turnaround
							)),
							v9,
							v12,
							v16,
							vector2,
							v10,
							nextNode
						)

						if nextNode2 then
							self.assist = { target = target2 }
						end
					end
				end
			end

			if nextNode2 and v9 == "Close" and v4 and nextNode2.t - now > Touch.CloseWait then
				local v18 = unit(flat(sample - data.pos), vector2) -- inferred equivalent call

				if flat(vel):Dot(v18) > data.vel:Dot(v18) - Touch.CloseClosing then -- inferred equivalent call
					nextNode2 = nil
				end
			end

			self.next = nextNode2

			if nextNode2 then
				faceLine()

				if now < nextNode2.t - 0.0001 then
					return nil
				end

				if self.queued then
					local queued = self.queued
					self.queued = nil
					return { kind = "Release", pos = sample, vel = queued.vel, reason = "pass" }
				else
					if not self.cutSetUntil and nextNode2.kind ~= "Cut" then
						self.cutSince = nil
						self.cutFacing = nil
					end

					self.count += 1
					self.lastTouch = { leg = nextNode2.leg, land = nextNode2.land, k = nextNode2.k }
					self.lastTouchTime = now

					if nextNode2.kind == "Cut" then
						self.lastCutTime = now
						local lastCutSide

						if nextNode2.dir then
							lastCutSide = math.sign(vector2:Cross(nextNode2.dir).Y)
						end

						self.lastCutSide = lastCutSide
					end

					if not self.cutSetUntil then
						v15 = trajectory
					end

					local v18

					if nextNode2.kind == "Cut" then
						v18 = Touch.SprintCutGap
					end

					local nextNode3 = self:_chooseNext(data, v15, swings, now, sample, v9, nil, nil, nil, v18)
						or self:_fallbackPlan(data, trajectory, v9, 0.5, 3 - nextNode2.leg, sample.Y)

					assert(nextNode3)
					local v19, v20

					if v9 == "Side" or v9 == "Back" then
						v19 = (nextNode3.t - now) * Rules.Side.RollShare
						v20 = flat(Motion.at(trajectory, v19) - trajectory.pos[1]) / math.max(v19, 0.001) -- inferred equivalent call
						vel = data.vel
					end

					local launch = self:_launch(
						data,
						now,
						sample,
						vel,
						nextNode3,
						nextNode2.leg,
						nextNode2.part,
						v9 == "Back" and "Drag" or v9 == "Side" and "Roll" or nextNode2.kind,
						v19,
						v20
					)
					self.seg = launch
					self.next = nextNode3
					return { kind = "Touch", seg = launch }
				end
			else
				local dot = flat(sample - data.pos):Dot(vector2) -- inferred equivalent call

				if
					v9 == "Close"
					and magnitude > 2
					and dot < Touch.LevelAhead
					and -Touch.LevelBehind < dot
					and data.vel:Dot(vector2) > 0
				then
					self.assist = {
						target = vector2 * (magnitude * 0.6)
					}
					faceLine()
					return nil
				else
					local holdPace = math.min(
						magnitude + 3 + 2 * magnitude4,
						(math.max(data.topSpeed, 4, Rules.Move.CatchUpSpeed, v6))
					)
					local v18 = math.min(magnitude4 / math.max(holdPace, 1), 1.5)
					local vector3 = flat(BallPath.sample(seg, now + v18, p) - data.pos) -- inferred equivalent call

					if self.dragEnd and now - self.dragEnd < Stop.DragGo and v4 and vector3:Dot(vector) > 0 then
						local vector4 = flat(sample - data.pos) -- inferred equivalent call
						local v19 = vector4 - vector * vector4:Dot(vector)
						local target = vector * math.min(holdPace, data.topSpeed)

						if v19.Magnitude > 0.6 then
							target += v19.Unit * math.min((v19.Magnitude - 0.6) / 0.3, Stop.DragClose)
						end

						self.assist = { target = target }
						self.holdPace = target.Magnitude
						self.holdPaceAt = now
						faceLine()
						return nil
					end

					self.assist = {
						target = unit(vector3, vector2) * holdPace -- inferred equivalent call
					}
					self.holdPace = holdPace
					self.holdPaceAt = now
					faceLine()
					return nil
				end
			end
		end
	end
end

return TouchPlanner