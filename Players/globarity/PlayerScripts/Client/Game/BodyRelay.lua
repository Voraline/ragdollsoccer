local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local BodyRelay = require((Game:WaitForChild("BodyRelay")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))

local isStudio = RunService:IsStudio()

local BodyRelay2 = {
	KEEP = 2,
	STALE = 0.3,
	STALE_STILL = 1,
	MIN_DELAY = 0.06,
	MAX_DELAY = 0.45,
	GAPS = 1.25,
	JITTERS = 2.5,
	EASE = 0.1,
	CATCH = 3,
	RATE_SWING = 0.1,
	JUMP = 0.4,
	HEADROOM = 0.025,
	RISE = 4,
	DRY = 0.6,
	REACH = 0.1,
	REACH_RISE = 0.03,
	REACH_FALL = 0.04,
	POOR_SHARE = 0.04,
	POOR_TIME = 4,
	POOR_FOR = 10,
	FRAME_MOST = 0.1,
	SLOW_FRAME = 0.05,
	TELEPORT = 10,
	STILL_SPEED = 0.2,
	BIG = 20,
	MOVING = 4,
	STATS_EVERY = 60
}

local class = {}
class.__index = class

local v = "off"
local v2 = {}

local total = 0
local count = 0
local connections = {}
local v3 = nil

local FLAG_STILL = BodyRelay.FLAG_STILL
local cut = bit32.bor(BodyRelay.FLAG_TELEPORT, BodyRelay.FLAG_PHYSICAL)

local function newMinute()
	return {
		fr = 0,
		gain = 0,
		dr = 0,
		jA = 0,
		jC = 0,
		bigA = 0,
		bigC = 0,
		pauseA = 0,
		pauseC = 0,
		holds = 0,
		play = 0,
		leaves = 0,
		enters = 0,
		late = 0,
		lateN = 0,
		buf = 0,
		rx = 0,
		frames = 0,
		secs = 0,
		slow = 0,
		copies = 0,
		copyMs = 0
	}
end

local v4 = newMinute()
local v5 = newMinute()
local function count2(p: string, p2: number) -- 21 equivalent calls inferred from this helper
	v4[p] += p2
	v5[p] += p2
end

local function newTrack(id: number)
	return (setmetatable({
		id = id,
		snaps = {},
		heardAt = -1e999,
		late = 0.05,
		jitter = 0.01,
		delay = 0.1,
		playT = nil,
		rate = 1,
		lag = 0.22,
		dry = 0,
		reach = BodyRelay2.REACH,
		poorUntil = 0
	}, class))
end

local function wrap(p: number) -- 2 equivalent calls inferred from this helper
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

function class:add(p: number, vector3: Vector3, yaw: number, vector3_2: Vector3, p2: number, p3: number, p4: number, heardAt: number)
	local snaps = self.snaps
	local count3 = #snaps
	local v6 = {
		t = p,
		p = vector3,
		yaw = yaw,
		v = vector3_2,
		w = p2,
		f = p3
	}

	if count3 > 0 and p <= snaps[count3].t then
		if p == snaps[count3].t or self.playT and p <= self.playT then
			return
		end

		for i = count3, 1, -1 do
			if snaps[i].t < p then
				table.insert(snaps, i + 1, v6)
				return
			elseif snaps[i].t == p then
				return
			end
		end
	else
		table.insert(snaps, v6)

		while #snaps > 2 and snaps[1].t < p4 - BodyRelay2.KEEP do
			table.remove(snaps, 1)
		end

		local late = p4 - p
		local ease = BodyRelay2.EASE

		if self.heardAt == -1e999 then
			self.late = late
		else
			self.jitter += (math.abs(late - self.late) - self.jitter) * ease
			self.late += (late - self.late) * ease
		end

		self.heardAt = heardAt
	end
end

local function segment(snaps, p: number) -- 1 equivalent call inferred from this helper
	for i = #snaps, 1, -1 do
		if snaps[i].t <= p then
			return i
		end
	end

	return 0
end

function class:sample(p: number)
	local snaps = self.snaps
	local count3 = #snaps
	local v6 = segment(snaps, p) -- inferred equivalent call

	if v6 == 0 then
		local snap = snaps[1]
		return snap.p, snap.yaw, Vector3.new(0, 0, 0), 0, snap.f
	end

	if v6 == count3 then
		local snap = snaps[count3]
		local v7 = bit32.band(snap.f, FLAG_STILL) ~= 0
		return snap.p, snap.yaw, v7 and Vector3.new(0, 0, 0) or snap.v, v7 and 0 or snap.w, snap.f
	else
		local snap = snaps[v6]
		local snap2 = snaps[v6 + 1]

		if bit32.band(snap2.f, BodyRelay.FLAG_TELEPORT) ~= 0 then
			return snap.p, snap.yaw, snap.v, snap.w, snap2.f
		end

		local v7 = snap.t
		local v8 = snap2.t - snap.t
		local v9 = snap.v
		local v10 = snap.w

		if bit32.band(snap.f, FLAG_STILL) ~= 0 and bit32.band(snap2.f, FLAG_STILL) == 0 then
			local magnitude = snap2.v.Magnitude
			local v11

			if magnitude > 1 then
				v11 = snap2.t - 2 * (snap2.p - snap.p).Magnitude / magnitude
			else
				v11 = snap.t
			end

			if v7 < v11 then
				if p < v11 then
					return snap.p, snap.yaw, Vector3.new(0, 0, 0), 0, snap2.f
				end

				v8 = snap2.t - v11
				v7 = v11
			end

			v9 = Vector3.new(0, 0, 0)
			v10 = 0
		end

		if v8 <= 0.0001 then
			return snap2.p, snap2.yaw, snap2.v, snap2.w, snap2.f
		end

		local v11 = math.clamp((p - v7) / v8, 0, 1)
		local v12 = v11 * v11
		local v13 = v11 * v11 * v11
		local v14 = v13 * 2 - v12 * 3 + 1
		local v15 = v13 - v12 * 2 + v11
		local v16 = v13 * -2 + v12 * 3
		local v17 = v13 - v12
		local v18 = v12 * 6 - v11 * 6
		local v19 = v12 * 3 - v11 * 4 + 1
		local v20 = v12 * -6 + v11 * 6
		local v21 = v12 * 3 - v11 * 2
		local v22 = snap2.v
		local v23 = snap.p * v14 + v9 * (v8 * v15) + snap2.p * v16 + v22 * (v8 * v17)
		local v24 = (snap.p * v18 + snap2.p * v20) / v8 + v9 * v19 + v22 * v21
		local v25 = snap.yaw + wrap(snap2.yaw - snap.yaw) -- inferred equivalent call
		local v26 = snap.yaw * v14 + v10 * v8 * v15 + v25 * v16 + snap2.w * v8 * v17
		local v27 = (snap.yaw * v18 + v25 * v20) / v8 + v10 * v19 + snap2.w * v21
		return v23, wrap(v26), v24, v27, snap2.f -- inferred equivalent call
	end
end

function class.span(p)
	local snaps = p.snaps
	return snaps[1].t, snaps[#snaps].t
end

function class.nearest(p, vector3: Vector3, p2: number, p3: number)
	local snaps = p.snaps
	local v6 = 1e999
	local v7 = nil

	for i = 1, #snaps - 1 do
		local snap = snaps[i]
		local snap2 = snaps[i + 1]

		if bit32.band(snap2.f, BodyRelay.FLAG_TELEPORT) ~= 0 then
			continue
		end

		local vector = snap2.p - snap.p
		local dot = vector:Dot(vector)
		local v8

		if dot > 1e-6 then
			v8 = math.clamp((vector3 - snap.p):Dot(vector) / dot, 0, 1)
		else
			v8 = math.clamp((p3 - snap.t) / math.max(snap2.t - snap.t, 0.0001), 0, 1)
		end

		local v9 = snap.t + (snap2.t - snap.t) * v8
		local magnitude = (vector3 - (snap.p + vector * v8)).Magnitude
		local v10 = magnitude + math.abs(v9 - p3) * 2

		if not (magnitude <= p2 and v10 < v6) then
			continue
		end

		v7 = v9
		v6 = v10
	end

	return v7
end

function class.cuts(p, p2: number, p3: number): boolean
	local snaps = p.snaps

	for i = #snaps, 1, -1 do
		local snap = snaps[i]

		if snap.t <= p2 then
			return bit32.band(snap.f, BodyRelay.FLAG_PHYSICAL) ~= 0
		end

		if snap.t <= p3 and bit32.band(snap.f, cut) ~= 0 then
			return true
		end
	end

	return false
end

function class:healthy(p: number): boolean
	local snaps = self.snaps
	local snap = snaps[#snaps]
	local v6

	if snap and bit32.band(snap.f, FLAG_STILL) ~= 0 then
		v6 = BodyRelay2.STALE_STILL
	else
		v6 = BodyRelay2.STALE
	end

	return #snaps >= 2 and self.playT ~= nil and p - self.heardAt < v6 and self.poorUntil <= p
end

function class:advance(p: number, p2: number, p3: number)
	local snaps = self.snaps
	local count3 = #snaps

	if count3 == 0 then
		return
	end

	local snap = snaps[count3]

	local v6 = bit32.band(snap.f, (bit32.bor(FLAG_STILL, BodyRelay.FLAG_PHYSICAL))) ~= 0

	if not v6 then
		local v7 = p - snap.t

		if self.reach < v7 then
			self.reach += (v7 - self.reach) * (1 - math.exp(-p2 / BodyRelay2.REACH_RISE))
		else
			self.reach = math.max(self.reach - BodyRelay2.REACH_FALL * p2, 0)
		end
	end

	local delay = math.clamp(
		math.max(
			self.late + BodyRelay2.GAPS / BodyRelay.RATE + BodyRelay2.JITTERS * self.jitter,
			self.reach + BodyRelay2.HEADROOM
		),
		BodyRelay2.MIN_DELAY,
		BodyRelay2.MAX_DELAY
	)
	self.delay = delay
	local playT2 = p - delay
	local playT = self.playT

	if playT == nil or math.abs(playT2 - playT) > BodyRelay2.JUMP then
		if not v6 then
			playT2 = math.min(playT2, snap.t)
		end

		self.playT = playT2
		self.rate = 1
	else
		local v7 = math.clamp((playT2 - playT) * BodyRelay2.CATCH, -BodyRelay2.RATE_SWING, BodyRelay2.RATE_SWING) + 1
		local v8 = false

		if not v6 then
			local v9 = snap.t - playT

			if v9 < BodyRelay2.HEADROOM and math.max(v9, 0) / BodyRelay2.HEADROOM < v7 then
				v7 = math.max(v9, 0) / BodyRelay2.HEADROOM
				v8 = true
			end
		end

		local rate = math.min(v7, self.rate + BodyRelay2.RISE * p2)

		local playT3 = playT + p2 * rate

		if not v6 and snap.t < playT3 then
			playT3 = snap.t
			v8 = true
		end

		self.playT = playT3

		if p2 > 0.0001 then
			rate = (playT3 - playT) / p2
		end

		self.rate = rate

		if v6 or not (p3 - self.heardAt < BodyRelay2.STALE) then
			self.dry -= self.dry * (1 - math.exp(-p2 / BodyRelay2.POOR_TIME))
		else
			local v9 = v8 and playT3 - playT < BodyRelay2.DRY * p2
			count2("play", 1) -- inferred equivalent call

			if v9 then
				count2("holds", 1) -- inferred equivalent call
			end

			self.dry += ((v9 and 1 or 0) - self.dry) * (1 - math.exp(-p2 / BodyRelay2.POOR_TIME))

			if self.dry > BodyRelay2.POOR_SHARE then
				self.poorUntil = p3 + BodyRelay2.POOR_FOR
				self.dry = 0
			end
		end

		count2("late", self.late) -- inferred equivalent call
		count2("buf", delay - self.late) -- inferred equivalent call
		count2("lateN", 1) -- inferred equivalent call
	end
end

local function idOf(instance) -- 2 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(BodyRelay.ID_ATTR)
	return if type(attribute) == "number" then attribute else nil
end

local object = setmetatable({}, { __mode = "k" })

local function trackOf(character, flag: boolean?) -- 1 equivalent call inferred from this helper
	local v6 = object[character]

	if v6 == nil or v6 and v6.Character ~= character then
		v6 = Players:GetPlayerFromCharacter(character) or false
		object[character] = v6
	end

	if not v6 or v6 == LocalPlayer then
		return nil
	end

	local attribute = idOf(v6) -- inferred equivalent call
	local v7 = attribute and v2[attribute]
	return if v7 and (flag or v7:healthy(total)) then v7 else nil
end

local total2 = 0
local v6 = nil
local v7 = nil
local v8 = nil
local v9 = -1e999
local v10 = -1
local v11 = 0
local v12 = nil

local function downHere(character): boolean
	local bodyState = character:GetAttribute("BodyState")

	if bodyState ~= nil and bodyState ~= "Animated" then
		return true
	end

	local v13 = v3 and v3.getAnimator(character)

	if not v13 then
		return false
	end

	if v13.physical == true or v13.enabled == false then
		return true
	elseif v13.body == nil then
		return false
	else
		return v13.body.active == true
	end
end

local function send()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if character and characterRoot and characterRoot:IsA("BasePart") then
		local v13 = workspace:GetServerTimeNow() - total2
		local v14 = v6

		if v14 ~= nil and not (math.abs(v13 - v14) > 0.1) then
			v13 = v14 + (v13 - v14) * 0.02
		end

		v6 = v13
		local position = characterRoot.Position

		if characterRoot == v7 then
			if v8 and (position - v8).Magnitude > BodyRelay2.TELEPORT then
				v11 = bit32.bor(v11, BodyRelay.FLAG_TELEPORT)
			end
		else
			v7 = characterRoot
			v11 = bit32.bor(v11, BodyRelay.FLAG_TELEPORT)
		end

		local v15 = v8 == nil or position ~= v8
		v8 = position

		if characterRoot.Anchored or characterRoot.ReceiveAge ~= 0 then
			return
		end

		local assemblyLinearVelocity = characterRoot.AssemblyLinearVelocity
		local y = characterRoot.AssemblyAngularVelocity.Y
		local v16

		if assemblyLinearVelocity.Magnitude < BodyRelay2.STILL_SPEED then
			v16 = math.abs(y) < BodyRelay2.STILL_SPEED
		else
			v16 = false
		end

		if not (v15 or v16) then
			return
		end

		local v17 = v11

		if v16 then
			v17 = bit32.bor(v17, FLAG_STILL)
		end

		if downHere(character) then
			v17 = bit32.bor(v17, BodyRelay.FLAG_PHYSICAL)
		end

		local v18 = total2 + v13
		local v19

		if bit32.band(v17, (bit32.bor(FLAG_STILL, BodyRelay.FLAG_PHYSICAL))) == 0 then
			v19 = 1 / BodyRelay.RATE
		else
			v19 = 1 / BodyRelay.STILL_RATE
		end

		if
			bit32.band(v17, (bit32.bor(FLAG_STILL, cut))) == bit32.band(v10, (bit32.bor(FLAG_STILL, cut)))
			and v18 - v9 < v19 - 0.004
		then
			return
		end

		local lookVector = characterRoot.CFrame.LookVector
		local buf = buffer.create(BodyRelay.SIZE)
		BodyRelay.write(buf, 0, v18, position, math.atan2(-lookVector.X, -lookVector.Z), assemblyLinearVelocity, y, v17)
		v12:FireServer(buf)
		v9 = v18
		v10 = v17
		v11 = 0
	else
		v7 = nil
		v8 = nil
	end
end

local function heard(buf)
	if typeof(buf) ~= "buffer" or buffer.len(buf) < 1 then
		return
	end

	local v13 = buffer.readu8(buf, 0)

	if buffer.len(buf) ~= 1 + v13 * BodyRelay.RECORD then
		return
	end

	count2("rx", buffer.len(buf)) -- inferred equivalent call
	local attribute = idOf(LocalPlayer) -- inferred equivalent call
	local serverTimeNow = workspace:GetServerTimeNow()
	local v14 = total

	for i = 0, v13 - 1 do
		local v15 = 1 + i * BodyRelay.RECORD
		local id = buffer.readu16(buf, v15)

		if id == attribute then
			continue
		end

		local v16, v17, v18, v19, v20, v21 = BodyRelay.read(buf, v15 + 2)

		if not BodyRelay.finite(v17) then
			continue
		end

		local v22 = v2[id]

		if not v22 then
			v22 = newTrack(id)
			v2[id] = v22
		end

		v22:add(BodyRelay.unstamp(v16, serverTimeNow), v17, v18, v19, v20, v21, serverTimeNow, v14)
	end
end

local object2 = setmetatable({}, { __mode = "k" })

local function flatV(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local relay = {
	drive = false,
	CUT = cut,
	track = trackOf,
	now = function()
		return workspace:GetServerTimeNow()
	end,
	note = function(p, _: Vector3, vector3: Vector3?, _: number, driven: boolean, gain: number)
		local v13 = object2[p]

		if not v13 then
			v13 = {}
			object2[p] = v13
		end

		local now = os.clock()
		local can = vector3 ~= nil
		v13.noteAt = now
		v13.can = can
		v13.driven = driven
		v13.gain = gain
	end,
	switched = function(flag: boolean)
		count2(flag and "enters" or "leaves", 1) -- inferred equivalent call
	end,
	copied = function(p: number)
		count2("copies", 1) -- inferred equivalent call
		count2("copyMs", p * 1000) -- inferred equivalent call
	end
}

local function measure()
	local now = os.clock()
	local currentCamera = workspace.CurrentCamera

	for k, v13 in object2 do
		local v14

		if v3 and k.Parent then
			v14 = v3.getAnimator(k)
		end

		if v14 then
			local v15 = now - (v13.at or now)
			v13.at = now
			local relayCopy = v14.relayCopy or v14.glideCopy
			local folder

			if relayCopy then
				folder = relayCopy.folder
			end

			local v16

			if typeof(folder) == "Instance" then
				v16 = folder:FindFirstChild("Pelvis")
			end

			local part = v16 or k:FindFirstChild("Pelvis")
			local v17 = trackOf(k)
			local v18

			if currentCamera and part and part:IsA("BasePart") then
				local _
				_, v18 = currentCamera:WorldToViewportPoint(part.Position)
			else
				v18 = false
			end

			if
				now - (v13.noteAt or -1e999) > BodyRelay2.FRAME_MOST
				or v15 <= 0.0001
				or BodyRelay2.FRAME_MOST < v15
				or not (part and part:IsA("BasePart") and v17 and v17.playT and v18)
			then
				v13.a = nil
				v13.va = nil
				v13.c = nil
				v13.vc = nil
			else
				local position = part.Position
				local v19

				if v14.relayOn then
					v19 = position
				elseif v13.can then
					v19 = v17:sample(v17.playT)
				end

				local va = flatV(position - (v13.a or position)) / v15 -- inferred equivalent call
				local vc

				if v19 and v13.c then
					vc = flatV(v19 - v13.c) / v15 -- inferred equivalent call
				end

				if
					v13.va
					and vc
					and v13.vc
					and (va.Magnitude > BodyRelay2.MOVING or v13.va.Magnitude > BodyRelay2.MOVING)
				then
					count2("fr", 1) -- inferred equivalent call
					count2("gain", v13.gain or 0) -- inferred equivalent call

					if v13.driven then
						count2("dr", 1) -- inferred equivalent call
					end

					local magnitude = (va - v13.va).Magnitude
					local magnitude2 = (vc - v13.vc).Magnitude
					count2("jA", magnitude) -- inferred equivalent call
					count2("jC", magnitude2) -- inferred equivalent call

					if BodyRelay2.BIG < magnitude then
						count2("bigA", 1) -- inferred equivalent call
					end

					if BodyRelay2.BIG < magnitude2 then
						count2("bigC", 1) -- inferred equivalent call
					end

					if v13.va.Magnitude > 8 and va.Magnitude < 0.15 * v13.va.Magnitude then
						count2("pauseA", 1) -- inferred equivalent call
					end

					if v13.vc.Magnitude > 8 and vc.Magnitude < 0.15 * v13.vc.Magnitude then
						count2("pauseC", 1) -- inferred equivalent call
					end
				end

				if not v13.a then
					va = nil
				end

				v13.a = position
				v13.va = va
				v13.c = v19
				v13.vc = vc
			end
		else
			object2[k] = nil
		end
	end
end

function BodyRelay2.bufferFor(p)
	if v ~= "on" then
		return nil
	end

	local v13 = v3 and v3.getAnimator(p)

	if not (v13 and v13.relayOn) then
		return nil
	end

	local v14 = trackOf(p)

	if v14 then
		return (math.max(v14.delay - v14.late, 0))
	end

	return nil
end

function BodyRelay2.mode()
	return v
end

function BodyRelay2.newest(character)
	if v ~= "on" then
		return nil, nil, nil
	end

	local v13 = trackOf(character, true) -- inferred equivalent call
	local v14

	if v13 then
		v14 = v13.snaps[#v13.snaps]
	end

	if v14 and bit32.band(v14.f, cut) == 0 then
		return v14.p, v14.v, v14.t
	end

	return nil, nil, nil
end

local function stop()
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
	pcall(RunService.UnbindFromRenderStep, RunService, "BodyRelayClock")
	pcall(RunService.UnbindFromRenderStep, RunService, "BodyRelayMeasure")
	table.clear(object2)
	MannequinAnimation.relay = nil
	table.clear(v2)
	v7 = nil
	v8 = nil
	v6 = nil
	v9 = -1e999
	v10 = -1
	v11 = 0
end

local function start(): boolean
	if not v3 then
		local success, mannequinClient = pcall(require, (script.Parent:WaitForChild("MannequinClient")))

		if not success then
			mannequinClient = nil
		end

		v3 = mannequinClient
	end

	local success, result = pcall(function()
		return Net:UnreliableRemoteEvent(BodyRelay.REMOTE)
	end)

	if not success then
		warn("[BodyRelay] no relay remote: off here")
		return false
	end

	v12 = result
	table.insert(connections, result.OnClientEvent:Connect(heard))
	table.insert(connections, RunService.PreSimulation:Connect(function(dt: number)
		total2 += dt
	end))
	table.insert(connections, RunService.PostSimulation:Connect(function()
		local success2, result2 = pcall(send)

		if not success2 then
			warn("[BodyRelay] " .. tostring(result2))
		end
	end))

	RunService:BindToRenderStep("BodyRelayMeasure", Enum.RenderPriority.Last.Value + 1, measure)

	RunService:BindToRenderStep("BodyRelayClock", Enum.RenderPriority.Camera.Value - 2, function(p: number)
		local serverTimeNow = workspace:GetServerTimeNow()
		total += math.min(p, BodyRelay2.FRAME_MOST)
		count += 1
		local v13 = total
		count2("frames", 1) -- inferred equivalent call
		count2("secs", p) -- inferred equivalent call

		if BodyRelay2.SLOW_FRAME <= p then
			count2("slow", 1) -- inferred equivalent call
		end

		for k, v14 in v2 do
			if v13 - v14.heardAt > BodyRelay2.KEEP then
				v2[k] = nil
			else
				v14:advance(serverTimeNow, p, v13)
			end
		end
	end)
	MannequinAnimation.relay = relay
	return true
end

local function setMode(p: string)
	local v13 = p ~= "watch" and p ~= "on" and "off" or p

	if v13 == v then
		return
	end

	local v14 = v
	v = v13
	relay.drive = v13 == "on"

	if v13 == "off" then
		stop()
	elseif v14 == "off" and not start() then
		v = "off"
		relay.drive = false
	end
end

function BodyRelay2.OnStart()
	local function read() -- 1 equivalent call inferred from this helper
		local attribute = workspace:GetAttribute(BodyRelay.MODE_ATTR)
		local v13 = type(attribute) ~= "string" and "off" or attribute
		local v14 = v13 ~= "watch" and v13 ~= "on" and "off" or v13

		if v14 == v then
			return
		end

		local v15 = v
		v = v14
		relay.drive = v14 == "on"

		if v14 == "off" then
			stop()
		elseif v15 == "off" and not start() then
			v = "off"
			relay.drive = false
		end
	end
	workspace:GetAttributeChangedSignal(BodyRelay.MODE_ATTR):Connect(read)
	read() -- inferred equivalent call
	task.spawn(function()
		local result = nil

		while true do
			task.wait(isStudio and 2 or BodyRelay2.STATS_EVERY)

			if isStudio then
				pcall(function()
					script:SetAttribute("Stats", HttpService:JSONEncode(v5))
				end)
			end

			if not (v ~= "off" and os.clock() >= 0 and (not isStudio or os.clock() % BodyRelay2.STATS_EVERY < 2)) then
				continue
			end

			if not (v4.fr > 0 or v4.play > 0) then
				continue
			end

			if not result then
				local success
				success, result = pcall(function()
					return Net:RemoteEvent(BodyRelay.STATS_REMOTE)
				end)

				if not success then
					result = nil
				end
			end

			if result then
				result:FireServer(v4)
			end

			v4 = newMinute()
		end
	end)
end

return BodyRelay2