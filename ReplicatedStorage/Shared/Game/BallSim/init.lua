local BallSim = {}
BallSim.STEP = 1 / 120
BallSim.BODY_EVERY = 2
BallSim.FRAME_BOUNCE_MIN = 2
BallSim.FRAME_SEPARATION = 0.01
BallSim.REST_SPEED = 0.001
BallSim.HISTORY = 2.5
BallSim.MAX_CATCHUP = 20

local function flat(vector3: Vector3) -- 7 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function frameBounce(vector3: Vector3, vector: Vector3, vector2: Vector3, vector3_2: Vector3, data)
	local radius = data.radius
	local dot = vector:Dot(vector3_2)

	if dot >= 0 then
		return vector3 + vector3_2 * BallSim.FRAME_SEPARATION, vector, vector2
	end

	local v = -((not (-dot > BallSim.FRAME_BOUNCE_MIN) and 0 or data.bounce) + 1) * dot
	local v2 = -(vector - vector3_2 * dot + vector2:Cross(-vector3_2 * radius)) / 3.5
	local v3 = data.friction * v

	if v3 < v2.Magnitude then
		v2 = v2.Unit * v3
	end

	return
		vector3 + vector3_2 * BallSim.FRAME_SEPARATION,
		vector + vector3_2 * v + v2,
		vector2 + (-vector3_2 * radius):Cross(v2) / (radius * 0.4 * radius)
end

local function frameTouch(data, vector3: Vector3, vector3_2: Vector3, p: number, p2: number, radius: number)
	local v = nil
	local v2 = nil
	local v3 = nil
	local v4 = nil

	for _, frame in data.frames do
		local sweep, v5, v6 = frame:sweep(vector3, vector3_2, p, p2, radius)

		if not (sweep and (v == nil or sweep < v)) then
			continue
		end

		v4 = frame
		v3 = v6
		v2 = v5
		v = sweep
	end

	return v, v2, v3, v4
end

local function toGround(p, vector3: Vector3, vector3_2: Vector3)
	if p.toGround then
		return p.toGround(vector3, vector3_2)
	end

	local v = flat(vector3) -- inferred equivalent call
	return v, p.rollingSpin(v) + Vector3.new(0, vector3_2.Y, 0)
end

local function atRest(p, vector3: Vector3, vector3_2: Vector3) -- 2 equivalent calls inferred from this helper
	if p and p.atRest then
		return p.atRest(vector3, vector3_2)
	end

	return flat(vector3).Magnitude < BallSim.REST_SPEED -- inferred equivalent call
end

local function move(data, t: number, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, flag: boolean, p: number, p2, groundY: number, n: number, list)
	if flag then
		if atRest(data, vector3_2, vector3_3) then -- inferred equivalent call
			return vector3, Vector3.new(0, 0, 0), Vector3.new(0, 0, 0), true
		end

		local rollStep, v, v2 = data.rollStep(vector3, vector3_2, vector3_3, p, p2)
		return rollStep, v, v2, true
	else
		local v, v2, v3 = data.airStep(vector3, vector3_2, vector3_3, p, p2)

		if not (v.Y < groundY and v2.Y < 0) then
			return v, v2, v3, false
		end

		local v4 = math.clamp((vector3.Y - groundY) / math.max(vector3.Y - v.Y, 1e-6), 0, 1)
		local airStep, vel, spin = data.airStep(vector3, vector3_2, vector3_3, p * v4, p2)
		local bounce, spin2 = data.bounce(vel, spin, p2)
		local vector3_4 = Vector3.new(airStep.X, groundY, airStep.Z)
		local v5 = p * (1 - v4)
		local rolling = bounce.Y < data.BOUNCE_MIN

		if rolling then
			if data.toGround then
				bounce, spin2 = data.toGround(bounce, spin2)
			else
				bounce = flat(bounce) -- inferred equivalent call
				spin2 = data.rollingSpin(bounce) + Vector3.new(0, spin2.Y, 0)
			end
		end

		if list then
			local v6 = t + p * v4
			table.insert(list, {
				t = v6,
				pos = vector3_4,
				vel = vel,
				spin = spin,
				rolling = false,
				n = n
			})
			table.insert(list, {
				t = v6 + 1e-6,
				pos = vector3_4,
				vel = bounce,
				spin = spin2,
				rolling = rolling,
				n = n
			})
		end

		if rolling then
			local rollStep, v6, v7 = data.rollStep(vector3_4, bounce, spin2, v5, p2)
			return rollStep, v6, v7, true
		end

		v, v2, v3 = data.airStep(vector3_4, bounce, spin2, v5, p2)

		return v, v2, v3, false
	end
end

local function settle(data, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, flag: boolean, groundY: number)
	if flag then
		if not (vector3_2.Y > data.BOUNCE_MIN) then
			local y = vector3.Y

			if not (groundY + 0.05 < y) then
				return Vector3.new(vector3.X, groundY, vector3.Z), flat(vector3_2), vector3_3, true -- inferred equivalent call
			end
		end

		return vector3, vector3_2, vector3_3, false
	elseif vector3.Y <= groundY + 0.001 and vector3_2.Y <= data.BOUNCE_MIN and vector3_2.Y >= -data.BOUNCE_MIN then
		local v, v2

		if data.toGround then
			v, v2 = data.toGround(vector3_2, vector3_3)
		else
			v = flat(vector3_2) -- inferred equivalent call
			v2 = data.rollingSpin(v) + Vector3.new(0, vector3_3.Y, 0)
		end

		return Vector3.new(vector3.X, groundY, vector3.Z), v, v2, true
	else
		if vector3.Y < groundY then
			vector3 = Vector3.new(vector3.X, groundY, vector3.Z)
		end

		return vector3, vector3_2, vector3_3, false
	end
end

function BallSim.step(p, data, p2: number, p3, data2, flag: boolean, p4: number, list)
	local groundY = data2.groundY
	local radius = p3.radius
	local pos = data.pos
	local vel = data.vel
	local spin = data.spin
	local rolling = data.rolling
	local t = data.t
	local v

	if #data2.frames > 0 then
		v = p2

		for _ = 1, 3 do
			if rolling and atRest(p, vel, spin) then -- inferred equivalent call
				break
			end

			local v2, pos2, v3, v4 = frameTouch(data2, pos, vel, rolling and 0 or p3.gravity, v, radius)

			if not (v2 and pos2 and v3 and v4) then
				break
			end

			if v2 > 0 then
				local v5
				v5, vel, spin, rolling = move(p, t, pos, vel, spin, rolling, v2, p3, groundY, data.n, list)
			end

			local v5, v6, v7

			if v4.bounce then
				v5, v6, v7 = v4:bounce(pos2, vel, spin, v3, p3)
			else
				v5, v6, v7 = frameBounce(pos2, vel, spin, v3, p3)
			end

			if v4.touched then
				v4:touched(pos2, vel, v6, v3, p3, string.format("%.6f", t + v2))
			end

			local vector, spin2
			pos, vector, spin2, rolling = settle(p, v5, v6, v7, rolling, groundY)
			t += v2
			v -= v2

			if list then
				table.insert(list, {
					t = t,
					pos = pos2,
					vel = vel,
					spin = spin,
					rolling = false,
					n = data.n
				})
				table.insert(list, {
					t = t + 1e-6,
					pos = pos,
					vel = vector,
					spin = spin2,
					rolling = rolling,
					n = data.n
				})
			end

			if vector:Dot(v3) <= 0 then
				spin = spin2
				vel = vector
				break
			end

			spin = spin2
			vel = vector
		end
	else
		v = p2
	end

	if v > 0 then
		pos, vel, spin, rolling = move(p, t, pos, vel, spin, rolling, v, p3, groundY, data.n, list)
	end

	if #data2.bodies > 0 then
		local flag2 = false

		for _, body in data2.bodies do
			local v2

			if body.near == nil then
				v2 = false
			else
				v2 = body:near(pos)
			end

			if not (flag or v2) then
				continue
			end

			local v3 = if v2 then p2 else p4
			local v4, v5, v6 = body:step(v3, pos, vel, spin, p3, true)

			if v4 and v4 ~= Vector3.new(0, 0, 0) then
				vel += v4
				flag2 = true
			end

			if v5 and v5 ~= Vector3.new(0, 0, 0) then
				spin += v5
				flag2 = true
			end

			if not (v6 and v6 ~= Vector3.new(0, 0, 0)) then
				continue
			end

			pos += v6
			flag2 = true
		end

		if flag2 then
			pos, vel, spin, rolling = settle(p, pos, vel, spin, rolling, groundY)
		end
	end

	return {
		t = data.t + p2,
		pos = pos,
		vel = vel,
		spin = spin,
		rolling = rolling,
		n = data.n + 1
	}
end

function BallSim.fromEvent(data, data2, p: number)
	local pos = data2.pos
	local vel = data2.vel
	local spin = data2.spin

	if data2.kind == "check" or data2.kind == "checkroll" then
		return {
			t = data2.t,
			pos = pos,
			vel = vel,
			spin = spin,
			rolling = data2.kind == "checkroll",
			n = data2.n
		}
	end

	local rolling

	if pos.Y <= p + 0.05 then
		rolling = vel.Y <= data.BOUNCE_MIN
	else
		rolling = false
	end

	if rolling then
		pos = Vector3.new(pos.X, p, pos.Z)

		if data.toGround then
			vel, spin = data.toGround(vel, spin)
		else
			vel = flat(vel) -- inferred equivalent call
			spin = data.rollingSpin(vel) + Vector3.new(0, spin.Y, 0)
		end
	elseif pos.Y < p then
		pos = Vector3.new(pos.X, p, pos.Z)
	end

	return {
		t = data2.t,
		pos = pos,
		vel = vel,
		spin = spin,
		rolling = rolling,
		n = data2.n
	}
end

function BallSim.resting(data, p)
	local v = data.rolling

	if not v then
		return v
	end

	if not (data.vel.Magnitude < BallSim.REST_SPEED) then
		v = false
		return false
	end

	local vel = data.vel
	local spin = data.spin

	if p and p.atRest then
		return (p.atRest(vel, spin))
	end

	return flat(vel).Magnitude < BallSim.REST_SPEED -- inferred equivalent call
end

local class = {}
class.__index = class

function BallSim.new(p, world, params)
	return (setmetatable({
		F = p,
		world = world,
		params = params,
		ev = nil,
		s = nil,
		past = {},
		onStep = nil
	}, class))
end

local function trim(state, t: number)
	local past = state.past
	local count = 0

	while count < #past - 2 and t - past[count + 1].t > BallSim.HISTORY do
		count += 1
	end

	if count > 0 then
		table.move(past, count + 1, #past, 1)

		for i = #past - count + 1, #past do
			past[i] = nil
		end
	end
end

local function push(p, p2)
	local past = p.past

	while #past > 0 and past[#past].t >= p2.t do
		past[#past] = nil
	end

	table.insert(past, p2)
end

function class:start(ev, p: number)
	self.ev = ev
	local v = BallSim.fromEvent(self.F, ev, self.world.groundY)
	self.s = v
	push(self, v)
	self:advance((math.min(p, ev.t + BallSim.MAX_CATCHUP)))

	if ev.t + BallSim.MAX_CATCHUP < p and self.s then
		local s = self.s
		self.s = {
			t = p,
			pos = s.pos,
			vel = s.vel,
			spin = s.spin,
			rolling = s.rolling,
			n = s.n
		}
		push(self, self.s)
	end
end

function class:stop()
	self.ev = nil
	self.s = nil
	table.clear(self.past)
end

function class.running(p): boolean
	return p.s ~= nil
end

function class:advance(p: number)
	local v = self.s

	if not v then
		return
	end

	local params = self.params()
	local f = self.F
	local world = self.world
	local step = BallSim.STEP
	local BODY_EVERY = BallSim.BODY_EVERY
	local count = 0

	while v.t < p and count < 4000 do
		count += 1
		local v2 = v.n + 1
		local v3 = v2 % BODY_EVERY == 0

		local v4 = {}
		local v5

		if BallSim.resting(v, f) and #world.bodies == 0 then
			v5 = {
				t = v.t + step,
				pos = v.pos,
				vel = Vector3.new(0, 0, 0),
				spin = Vector3.new(0, 0, 0),
				rolling = true,
				n = v2
			}
		else
			v5 = BallSim.step(f, v, step, params, world, v3, step * BODY_EVERY, v4)
		end

		for _, v6 in v4 do
			push(self, v6)
		end

		local onStep = self.onStep

		if onStep then
			local ev = onStep(v, v5, params)

			if ev then
				self.ev = ev
				v5 = BallSim.fromEvent(f, ev, world.groundY)
			end
		end

		push(self, v5)
		v = v5
	end

	self.s = v
	trim(self, v.t)
end

function class:sample(p: number)
	local past = self.past
	local count = #past

	if count == 0 then
		return Vector3.new(0, 0, 0), Vector3.new(0, 0, 0), Vector3.new(0, 0, 0)
	end

	local v = past[count]

	if v.t <= p then
		return v.pos + v.vel * (p - v.t), v.vel, v.spin
	end

	if p <= past[1].t then
		return past[1].pos, past[1].vel, past[1].spin
	end

	local v2 = count - 1

	while v2 > 1 and p < past[v2].t do
		v2 -= 1
	end

	local v3 = past[v2]
	local v4 = past[v2 + 1]
	local v5 = v4.t - v3.t

	if v5 <= 1e-9 then
		return v4.pos, v4.vel, v4.spin
	end

	local v6 = (p - v3.t) / v5

	local v7 = v6 * v6
	local v8 = v6 * v6 * v6
	local v9 = 2 * v8 - 3 * v7 + 1
	local v10 = v8 - 2 * v7 + v6
	local v11 = -2 * v8 + 3 * v7
	local v12 = v8 - v7
	local v13 = v3.pos * v9 + v3.vel * (v10 * v5) + v4.pos * v11 + v4.vel * (v12 * v5)
	local groundY = self.world.groundY

	if v13.Y < groundY then
		v13 = Vector3.new(v13.X, groundY, v13.Z)
	end

	return v13, v3.vel:Lerp(v4.vel, v6), v3.spin:Lerp(v4.spin, v6)
end

function class:adopt(ev)
	self.ev = ev
end

function class.state(p)
	return p.s
end

function class.event(p)
	return p.ev
end

function class.checkpoint(p)
	local s = p.s
	local ev = p.ev

	if s and ev then
		return {
			seq = ev.seq,
			t = s.t,
			pos = s.pos,
			vel = s.vel,
			spin = s.spin,
			kind = s.rolling and "checkroll" or "check",
			by = ev.by,
			pid = ev.pid,
			n = s.n
		}
	end

	return nil
end

function class:driftFrom(data)
	local sample, v = self:sample(data.t)
	return (sample - data.pos).Magnitude, (v - data.vel).Magnitude
end

BallSim.ATTR = "BallSim"

local function f32(p: number) -- 9 equivalent calls inferred from this helper
	return string.format("%.9g", p)
end

function BallSim.encode(data)
	local seq = tostring(data.seq)
	local v = string.format("%.17g", data.t)
	local v2 = f32(data.pos.X) -- inferred equivalent call
	local v3 = f32(data.pos.Y) -- inferred equivalent call
	local v4 = f32(data.pos.Z) -- inferred equivalent call
	local v5 = f32(data.vel.X) -- inferred equivalent call
	local v6 = f32(data.vel.Y) -- inferred equivalent call
	local v7 = f32(data.vel.Z) -- inferred equivalent call
	local v8 = f32(data.spin.X) -- inferred equivalent call
	local v9 = f32(data.spin.Y) -- inferred equivalent call
	return table.concat({
		"1",
		seq,
		v,
		v2,
		v3,
		v4,
		v5,
		v6,
		v7,
		v8,
		v9,
		f32(data.spin.Z), -- inferred equivalent call
		data.kind,
		tostring(data.by),
		tostring(data.pid),
		(tostring(data.n))
	}, "|")
end

function BallSim.decode(value)
	if type(value) ~= "string" or #value > 400 then
		return nil
	end

	local v = string.split(value, "|")

	if #v ~= 16 or v[1] ~= "1" then
		return nil
	end

	local v2 = {}

	for _, v3 in {
		2,
		3,
		4,
		5,
		6,
		7,
		8,
		9,
		10,
		11,
		12,
		14,
		15,
		16
	} do
		local v4 = tonumber(v[v3])

		if v4 == nil or v4 ~= v4 or v4 == 1e999 or v4 == -1e999 then
			return nil
		end

		v2[v3] = v4
	end

	return {
		seq = v2[2],
		t = v2[3],
		pos = Vector3.new(v2[4], v2[5], v2[6]),
		vel = Vector3.new(v2[7], v2[8], v2[9]),
		spin = Vector3.new(v2[10], v2[11], v2[12]),
		kind = v[13],
		by = v2[14],
		pid = v2[15],
		n = v2[16]
	}
end

return BallSim