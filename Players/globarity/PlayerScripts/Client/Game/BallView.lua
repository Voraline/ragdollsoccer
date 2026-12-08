local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local Observers = require(Shared:WaitForChild("Observers"))
local Net = require(Shared:WaitForChild("Net"))

local BallPath = Dribble.BallPath
local Rules = Dribble.Rules
local Contacts = Dribble.Contacts

local KeeperHands = require((Game:WaitForChild("KeeperHands")))
local v = nil

local BALL_RADIUS = Rules.BALL_RADIUS

local LateMax = Rules.Server.LateMax

local v2 = LateMax + 0.3

local v3 = Rules.Server.LateMax + 0.5

local v4 = { "LeftFoot", "RightFoot" }

local BallView = {}
BallView.heldAt = nil
BallView.passThrough = nil
local ball = nil
local v5 = nil
local v6 = CFrame.identity
local v7 = nil

local v8 = nil

local v9 = nil
local v10 = nil
local v11 = nil
local v12 = nil
local values = {}
local v13 = nil

local v14 = nil
local baseCheck = nil

local t = nil

local shift = 0
local v15 = 0
local sim = 0
local v16 = 1

local v17 = nil

local v18 = nil

local v19 = {}

local v20 = nil

local source = ""
local v21 = Vector3.new(0, 0, 0)
local v22 = 0
local v23 = nil
local v24 = Vector3.new(0, 0, 0)
local v25 = Vector3.new(0, 0, 0)
local v26 = Vector3.new(0, 0, 0)
local rate = 25
local v27 = CFrame.identity

local v28 = {}

local v29 = {}

local v30 = nil

local v31 = nil

local data = {}

local v32 = nil
local v37 = {}
local v38 = {}

local v39 = {}
local v40 = {}

local v41 = nil
local v42 = {}
local v43 = {}

local object = setmetatable({}, { __mode = "k" })
local v44 = nil
local v45 = false
local v46 = -1e999
local v47 = false
local v48 = nil

local v49 = nil
local v50 = nil

local v51 = {}
local v52 = {}
local v53 = {}
local v54 = nil

local v55 = {}
local v56 = nil
local function because(p: string) -- 2 equivalent calls inferred from this helper
	if v56 then
		p = v56 .. "+" .. p
	end

	v56 = p
end

local function flat(vector3: Vector3) -- 49 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function now() -- 23 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function noteGuess(data2, to: string, data3)
	if #v55 >= 400 then
		table.remove(v55, 1)
	end

	if data3 == nil and data2.how and (to == "start" or to == "unsure") then
		table.insert(v55, {
			t = now(), -- inferred equivalent call
			size = 0,
			from = "guess",
			to = to,
			why = "-",
			kind = data2.how,
			by = data2.id,
			et = data2.t0 or data2.ev.t,
			speed = data2.speed,
			offset = data2.across,
			gap = data2.spread,
			late = data2.lead,
			relay = data2.relayed
		})
	else
		table.insert(v55, {
			t = now(), -- inferred equivalent call
			size = 0,
			from = "guess",
			to = to,
			why = "-",
			kind = data3 and data3.kind,
			by = data2.id,
			et = data2.t0 or data2.ev.t,
			gap = data3 and (data3.pos - data2.ev.pos).Magnitude,
			late = data3 and data3.t - data2.ev.t
		})
	end
end

local function myId() -- 8 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local attribute = character and character:GetAttribute(Rules.ATTR_CHARACTER_ID)
	return if type(attribute) == "number" then attribute else 0
end

local function characterById(p: number)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and model:GetAttribute(Rules.ATTR_CHARACTER_ID) == p then
			return model
		end
	end

	return nil
end

local function decay(vector3: Vector3, vector3_2: Vector3, p: number, p2: number) -- 1 equivalent call inferred from this helper
	local v57 = math.exp(-p * p2)
	local v58 = vector3_2 + vector3 * p
	return (vector3 + v58 * p2) * v57, (vector3_2 - v58 * (p * p2)) * v57
end

local function keepOut(vector3: Vector3, vector3_2: Vector3)
	local flag = false

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		local root

		if model:IsA("Model") then
			root = model:FindFirstChild("Root")
		end

		if not root or not root:IsA("BasePart") or flat(root.Position - vector3).Magnitude > 6 then -- inferred equivalent call
			continue
		end

		local bodyState = model:GetAttribute("BodyState")
		local bodyNames = Contacts.bodyNames
		local v57

		if bodyState == nil then
			v57 = false
		else
			v57 = bodyState ~= "Animated"
		end

		for _, childName in bodyNames(v57) do
			local part = model:FindFirstChild(childName)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			local cframe = part.CFrame
			local size = part.Size
			local closestOnBox = Contacts.closestOnBox(cframe, size, vector3)
			local v58 = vector3 - closestOnBox

			if
				BALL_RADIUS <= v58.Magnitude
				or (vector3_2 - Contacts.closestOnBox(cframe, size, vector3_2)).Magnitude < BALL_RADIUS
			then
				continue
			end

			if v58.Magnitude > 0.001 then
				vector3 = closestOnBox + v58.Unit * BALL_RADIUS
			else
				local pointToObjectSpace = cframe:PointToObjectSpace(vector3)
				local v59 = size * 0.5
				local v60 = v59.X - math.abs(pointToObjectSpace.X)
				local v61 = v59.Y - math.abs(pointToObjectSpace.Y)
				local v62 = v59.Z - math.abs(pointToObjectSpace.Z)
				local vector3_3

				if v60 <= v61 and v60 <= v62 then
					vector3_3 = Vector3.new(math.sign(pointToObjectSpace.X), 0, 0)
				elseif v61 <= v62 then
					vector3_3 = Vector3.new(0, math.sign(pointToObjectSpace.Y), 0)
				else
					vector3_3 = Vector3.new(0, 0, (math.sign(pointToObjectSpace.Z)))
				end

				local v63 = vector3_3.Magnitude < 0.5 and Vector3.new(1, 0, 0) or vector3_3
				local v64

				if v63.X == 0 then
					v64 = pointToObjectSpace.X
				else
					v64 = v63.X * v59.X
				end

				local v65

				if v63.Y == 0 then
					v65 = pointToObjectSpace.Y
				else
					v65 = v63.Y * v59.Y
				end

				local v66

				if v63.Z == 0 then
					v66 = pointToObjectSpace.Z
				else
					v66 = v63.Z * v59.Z
				end

				vector3 = cframe:PointToWorldSpace(Vector3.new(v64, v65, v66) + v63 * BALL_RADIUS)
			end

			flag = true
		end
	end

	return if flag then vector3 else nil
end

local function rollingSpin(vector3: Vector3) -- 10 equivalent calls inferred from this helper
	return (Vector3.new(0, 1, 0)):Cross(flat(vector3)) / BALL_RADIUS -- inferred equivalent call
end

local function watchDribbler(id: number)
	if id ~= 0 and id ~= myId() then -- inferred equivalent call
		if v30 and v30.id == id then
			return
		end

		local model = characterById(id)
		v30 = model and { id = id, model = model, samples = {}, pending = {} } or nil
		return
	end

	v30 = nil
end

local function onPath(decoded)
	local v57 = data[#data]

	if v57 and (v57.pid ~= decoded.pid or decoded.t0 < v57.t0) then
		table.clear(data)
	end

	table.insert(data, decoded)

	if #data > 16 then
		table.remove(data, 1)
	end

	local v58 = v30

	if v58 and decoded.root and decoded.t0 then
		local pending = v58.pending
		local v59 = {
			root = flat(decoded.root), -- inferred equivalent call
			t0 = decoded.t0,
			first = decoded.seq == 1
		}
		table.insert(pending, v59)

		if #v58.pending > 12 then
			table.remove(v58.pending, 1)
		end
	end
end

local v57 = nil

local function remoteSample(data2, p: number, p2)
	local v58

	if p < data2.t0 then
		v58 = data2

		for i = #data, 1, -1 do
			local v59 = data[i]

			if v59.pid == data2.pid and v59.seq < data2.seq and v59.t0 <= p then
				v58 = v59
				break
			end
		end
	else
		v58 = data2
	end

	if not (p < v58.t0) then
		return BallPath.sample(v58, p, p2)
	end

	local v59 = v57
	local v60 = v58.t0 - p

	if v59 and v59.pid == v58.pid and v60 < 0.5 then
		return v58.p0 - v59.vel * v60, v59.vel
	end

	return v58.p0, Vector3.new(0, 0, 0)
end

local function drawnRoot(p, p2) -- 8 equivalent calls inferred from this helper
	local v58

	if v then
		v58 = v.getAnimator(p)
	end

	local visualOffset = v58 and v58.visualOffset

	if typeof(visualOffset) == "Vector3" then
		return p2.Position + visualOffset
	end

	return p2.Position
end

local v58 = nil

local function remoteClock(at: number, p: number, id: number, pid: number, p2: number?)
	local want = at - (v29[id] or 0.12)
	local v60 = v58

	if v60 and v60.id == id and v60.pid == pid and p <= 0 then
		return v60.t, v60.rate
	end

	if v60 and v60.id == id and v60.pid == pid and not (at - v60.at > 0.25 or want - (v60.t + v60.rate * p) > 0.35) then
		v60.t += v60.rate * p
		v60.at = at
		local v61 = math.clamp((want - v60.want) / p, 0, 2.5)
		v60.want = want
		v60.wantRate += (v61 - v60.wantRate) * (1 - math.exp(p * -20))
		local v62 = 100 * (want - v60.t) + 20 * (v60.wantRate - v60.rate)
		v60.rate = math.clamp(v60.rate + v62 * p, 0, 2.5)
		return v60.t, v60.rate
	else
		if not (p2 and math.abs(want - p2) <= 0.35) then
			p2 = want
		end

		local v61 = {
			id = id,
			pid = pid,
			t = p2,
			rate = 1,
			want = want,
			wantRate = 1,
			at = at
		}
		v58 = v61
		return v61.t, v61.rate
	end
end

local function remoteLate(p: number, p2: number) -- 5 equivalent calls inferred from this helper
	local v59 = v58

	if v59 and v59.id == p and p2 - v59.at <= 0.25 then
		return p2 - (v59.t + v59.rate * math.max(p2 - v59.at, 0))
	end

	return v29[p] or 0.12
end

local function updatesHeld(state, root, rawAt: number): boolean
	local rawPos2 = flat(root.Position) -- inferred equivalent call
	local magnitude = flat(root.AssemblyLinearVelocity).Magnitude -- inferred equivalent call
	local rawPos = state.rawPos

	if not rawPos or (rawPos2 - rawPos).Magnitude > 0.001 then
		local rawPace

		if rawPos and state.rawAt < rawAt then
			rawPace = (rawPos2 - rawPos).Magnitude / (rawAt - state.rawAt)
		end

		state.rawPace = rawPace
		state.rawPos = rawPos2
		state.rawAt = rawAt
	end

	if rawAt - state.rawAt > 0.06 then
		return magnitude > 2
	end

	local rawPace = state.rawPace
	return rawPace ~= nil and rawPace > 4 and rawPace <= 60 and magnitude < rawPace * 0.35
end

local function trailMoment(pts, vector3: Vector3, vector: Vector3?, p: number?, p2: number?)
	local v59 = nil
	local v60 = nil
	local v61 = nil
	local v62 = nil
	local v63 = 1e999

	for i = #pts, 2, -1 do
		local item = pts[i - 1]
		local item2 = pts[i]

		if p and item2.t < p then
			break
		end

		local v64 = item2.pos - item.pos
		local magnitude = v64.Magnitude
		local v65 = not (magnitude > 0.001) and 1
			or math.clamp((vector3 - item.pos):Dot(v64) / (magnitude * magnitude), 0, 1)
		local magnitude2 = (item.pos + v64 * v65 - vector3).Magnitude
		local v66 = item.t + (item2.t - item.t) * v65

		if magnitude2 <= 1.2 and (not vector or magnitude < 0.3 or vector:Dot(v64) > 0) and not (p and v66 < p) then
			if magnitude2 < v63 then
				v63 = magnitude2
				v59 = v66
			end

			v61 = v66
		elseif v59 then
			if not v60 or p2 and math.abs(v59 - p2) < math.abs(v60 - p2) then
				v62 = v61
				v60 = v59
			end

			if not p2 then
				break
			end

			v59 = nil
			v61 = nil
			v63 = 1e999
		end
	end

	if v59 and (not v60 or p2 and math.abs(v59 - p2) < math.abs(v60 - p2)) then
		v62 = v61
		v60 = v59
	end

	return v60, v62
end

local function trailBeyond(pts, vector3: Vector3, vector: Vector3?)
	local item = pts[#pts - 1]
	local item2 = pts[#pts]
	local v59 = item2.pos - item.pos
	local magnitude = v59.Magnitude

	if magnitude < 0.3 then
		return nil
	end

	local v60 = v59 / magnitude
	local vector2 = vector3 - item2.pos
	local dot = vector2:Dot(v60)

	if dot > 0 and (vector2 - v60 * dot).Magnitude <= 1.2 and (not vector or vector:Dot(v60) > 0) then
		return item2.t
	end

	return nil
end

local function measureDelay(bodyAt: number, p: number, decoded, params)
	local v59 = v30

	if not v59 then
		return
	end

	if decoded and v59.pid ~= decoded.pid then
		v59.pid = decoded.pid
		v59.bodyT = nil
		v59.bodyAt = nil
		v29[v59.id] = v28[v59.id] or 0.12
		local minT0 = 1e999

		for _, v60 in data do
			if v60.pid == decoded.pid and v60.t0 then
				minT0 = math.min(minT0, v60.t0)
			end
		end

		local v60 = bodyAt - (v28[v59.id] or 0.12) - 0.5

		for _, v61 in data do
			if not (v61.pid == decoded.pid and v61.root and v61.t0 and v60 <= v61.t0) then
				continue
			end

			local v62 = false

			for _, v64 in v59.pending do
				if v64.t0 == v61.t0 then
					v62 = true
					break
				end
			end

			if v62 then
				continue
			end

			local pending = v59.pending
			local v64 = {
				root = flat(v61.root), -- inferred equivalent call
				t0 = v61.t0,
				first = v61.t0 == minT0
			}
			table.insert(pending, v64)
		end
	end

	local root = v59.model:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		return
	end

	local pos = flat(drawnRoot(v59.model, root)) -- inferred equivalent call
	local samples = v59.samples
	table.insert(samples, { t = bodyAt, pos = pos })

	while #samples > 2 and bodyAt - samples[1].t > 1 do
		table.remove(samples, 1)
	end

	local count = #samples

	if count < 2 then
		return
	end

	local sample = samples[count - 1]
	local sample2 = samples[count]
	local v61 = sample2.pos - sample.pos
	local v62 = sample2.t - sample.t

	if v62 <= 0 then
		return
	end

	local v63 = v61.Magnitude / v62
	local v64

	if v63 >= 4 then
		v64 = v61 / v61.Magnitude
	else
		v64 = nil
	end

	local v65

	if v64 then
		v65 = v64
	else
		v65 = v64

		for i = count - 1, 1, -1 do
			local sample3 = samples[i]

			if sample2.t - sample3.t >= 0.1 then
				local v66 = sample2.pos - sample3.pos

				if v66.Magnitude >= 4 * (sample2.t - sample3.t) then
					v65 = v66.Unit
				else
					v65 = nil
				end

				break
			end
		end
	end

	local v66 = v31
	local t2, v67, v68, v69

	if v66 and v66.pid == v59.pid and #v66.pts >= 2 then
		t2 = v66.pts[#v66.pts].t
		local v70 = v59.bodyT and v59.bodyAt and bodyAt - v59.bodyAt <= 0.6
		local v71

		if v70 then
			v71 = v59.bodyT - 0.15
		end

		local v72

		if v70 then
			v72 = v59.bodyT + (bodyAt - v59.bodyAt)
		end

		v67, v68 = trailMoment(v66.pts, pos, v65, v71, v72)

		if not v67 then
			v69 = trailBeyond(v66.pts, pos, v65)
		end

		if v67 or v69 then
			v59.bodyT = v67 or v69
			v59.bodyAt = bodyAt
		end

		if v67 and v64 then
			local trailLate = bodyAt - v67

			if v59.trailLate then
				trailLate = v59.trailLate + (trailLate - v59.trailLate) * math.min(p * 4, 1)
			end

			v59.trailLate = trailLate
		end
	end

	local v70 = v67 or v69
	local t0 = nil
	local function pass(p2, p3: number)
		if (not v64 and 0 or (sample2.pos - p2.root - v64 * p3).Magnitude) <= 3 then
			if t0 then
				local t0_2 = p2.t0

				if t0 < t0_2 then
					t0 = p2.t0
				end
			else
				t0 = p2.t0
			end
		end
	end

	local v71 = 1

	while v71 <= #v59.pending do
		local v72 = v59.pending[v71]

		if v2 < bodyAt - v72.t0 or v70 and v72.t0 < v70 - 0.15 then
			table.remove(v59.pending, v71)
		elseif v64 then
			local dot = (sample.pos - v72.root):Dot(v64)
			local dot2 = (sample2.pos - v72.root):Dot(v64)

			if dot < 0 and dot2 >= 0 then
				local v74 = sample.t + v62 * (-dot / (dot2 - dot)) - v72.t0

				if v63 <= 60 and v74 > -0.05 and v74 < LateMax + 0.1 then
					local v75 = v28[v59.id] or 0.12
					local v76 = math.clamp(v74, 0, LateMax)

					local id = v59.id
					local v77

					if v72.first then
						v77 = v76
					else
						v77 = v75 + (v76 - v75) * (v76 < v75 - 0.1 and 0.6 or 0.3)
					end

					v28[id] = v77

					if v72.first then
						v29[v59.id] = v76
					end
				end

				if
					(not v64 and 0 or (sample2.pos - v72.root - v64 * dot2).Magnitude) <= 3
					and (not t0 or t0 < v72.t0)
				then
					t0 = v72.t0
				end

				table.remove(v59.pending, v71)
			elseif dot >= 0 and dot2 >= 0 then
				if
					(not v64 and 0 or (sample2.pos - v72.root - v64 * dot2).Magnitude) <= 3
					and (not t0 or t0 < v72.t0)
				then
					t0 = v72.t0
				end

				table.remove(v59.pending, v71)
			else
				v71 += 1
			end
		elseif (v72.root - sample2.pos).Magnitude <= 1.5 then
			if (not v64 and 0 or (sample2.pos - v72.root - v64 * 0).Magnitude) <= 3 and (not t0 or t0 < v72.t0) then
				t0 = v72.t0
			end

			table.remove(v59.pending, v71)
		else
			v71 += 1
		end
	end

	if t0 then
		local v72 = math.max(bodyAt - t0, 0)
		local v73 = v29[v59.id] or 0.12

		if v72 + 0.05 < v73 then
			v29[v59.id] = v72
			v28[v59.id] = math.min(v28[v59.id] or 0.12, v72)
		end
	end

	local v72 = nil

	if v64 and not v70 then
		local v73 = v63

		for i = count - 1, 1, -1 do
			local sample3 = samples[i]

			if sample2.t - sample3.t >= 0.1 then
				v73 = math.max((sample2.pos - sample3.pos).Magnitude / (sample2.t - sample3.t), 1)
				break
			end
		end

		for _, v74 in v59.pending do
			if not v74.first then
				continue
			end

			local vector = sample2.pos - v74.root
			local dot = vector:Dot(v64)

			if dot < 0 and (vector - v64 * dot).Magnitude <= 3 then
				v72 = bodyAt + -dot / v73 - v74.t0
			end
		end
	end

	if v72 then
		v29[v59.id] = math.clamp(v72, 0, LateMax)
	end

	local v73 = v29[v59.id] or 0.12
	local t0_2 = nil

	for _, v74 in v59.pending do
		local vector = v74.root - pos

		if
			v70
			or not (bodyAt - v73 > v74.t0 + 0.1)
			or not (vector.Magnitude > 1.5)
			or not (not v64 or vector:Dot(v64) > 0)
		then
			continue
		end

		if not (not t0_2 or v74.t0 < t0_2) then
			continue
		end

		t0_2 = v74.t0
	end

	local v74 = v72 ~= nil

	if t0_2 then
		v29[v59.id] = math.min(bodyAt - t0_2 - 0.1, LateMax)
		v74 = true
	end

	if t2 then
		local v75 = v29[v59.id] or 0.12
		local v76 = v63 > 60
		local v77

		if v69 and v76 then
			v77 = math.min(bodyAt - v69, v59.trailLate or bodyAt - v69)
		elseif v69 then
			v77 = bodyAt - v69
		elseif v67 and v64 and not v76 then
			v77 = bodyAt - v67
		elseif v67 then
			v77 = math.clamp(v59.trailLate or v28[v59.id] or 0.12, bodyAt - v67, bodyAt - (v68 or v67))
		end

		local v78, id, v79

		if v67 then
			local v80 = bodyAt - v75

			if v67 + 0.04 < v80 then
				v29[v59.id] = math.clamp(bodyAt - v67 - 0.04, 0, LateMax)
				v74 = true
			elseif v77 and not v74 and v77 + 0.04 < v75 then
				v78 = v29
				id = v59.id

				if v76 then
					v79 = math.max(v77, 0)
				else
					v79 = math.max(v77, v75 - p * 1.5)
				end

				v78[id] = v79
				v74 = true
			end
		elseif v77 and not v74 and v77 + 0.04 < v75 then
			v78 = v29
			id = v59.id

			if v76 then
				v79 = math.max(v77, 0)
			else
				v79 = math.max(v77, v75 - p * 1.5)
			end

			v78[id] = v79
			v74 = true
		end
	end

	local v75 = v29[v59.id] or 0.12
	local v76 = updatesHeld(v59, root, bodyAt)

	if v76 then
		v59.heldFrom = v59.heldFrom or bodyAt - v75
	else
		v59.heldFrom = nil
	end

	local heldFrom = v59.heldFrom or -1e999

	if
		v76
		and decoded
		and decoded.nleg ~= 0
		and decoded.nt > decoded.t0
		and not (t2 and decoded.nt + 0.25 <= t2)
		and not v67
	then
		local v77 = math.max(decoded.nt + 0.25, heldFrom)

		if v77 < bodyAt - v75 then
			v29[v59.id] = math.min(bodyAt - v77, LateMax)
			v74 = true
		end
	end

	local v77 = v29[v59.id] or 0.12

	if
		v76
		and not v67
		and not v69
		and decoded
		and decoded.root
		and decoded.nleg ~= 0
		and decoded.nt > decoded.t0 + 0.05
	then
		local v78 = flat(decoded.root) -- inferred equivalent call
		local v79 = flat(BallPath.sample(decoded, decoded.nt, params)) - (flat(decoded.p0) - v78) - v78 -- inferred equivalent call
		local magnitude = v79.Magnitude

		if magnitude > 1 then
			local v80 = (pos - v78):Dot(v79) / magnitude

			if (pos - v78 - v79 * (v80 / magnitude)).Magnitude <= 3 then
				local v81 = math.max(decoded.t0 + (decoded.nt - decoded.t0) * v80 / magnitude + 0.12, heldFrom)

				if v81 < bodyAt - v77 then
					v29[v59.id] = math.clamp(bodyAt - v81, 0, LateMax)
					v74 = true
				end
			end
		end
	end

	if not v74 then
		local v78 = v28[v59.id] or 0.12
		local v79 = v29[v59.id] or 0.12
		v29[v59.id] = v79 + math.clamp(v78 - v79, p * -0.8, p * 0.8)
	end
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local v59 = true
local v60 = nil
local v61 = nil
CollectionService:GetInstanceAddedSignal("MannequinCharacter"):Connect(function()
	v59 = true
end)
CollectionService:GetInstanceRemovedSignal("MannequinCharacter"):Connect(function()
	v59 = true
end)

local function groundBallY(vector3: Vector3?)
	local v62 = ball

	if not v62 then
		return BALL_RADIUS
	end

	local v63 = raycastParams

	if v59 or v60 ~= v62 or v61 ~= v7 then
		v59 = false
		v60 = v62
		v61 = v7
		local filterDescendantsInstances = { v62 }

		if v7 then
			table.insert(filterDescendantsInstances, v7)
		end

		for _, v66 in CollectionService:GetTagged("MannequinCharacter") do
			table.insert(filterDescendantsInstances, v66)
		end

		v63.FilterDescendantsInstances = filterDescendantsInstances
	end

	local v64 = vector3 or v62.Position
	local raycastResult = workspace:Raycast(v64 + Vector3.new(0, 2, 0), Vector3.new(0, -50, 0), v63)

	if raycastResult then
		return raycastResult.Position.Y + BALL_RADIUS
	end

	return World.get().groundY
end

local frozen = table.freeze({})

local function partGuess(p): string
	if p.part == "Sole" and (p.kind == "Roll" or p.kind == "Drag") then
		return "Sole"
	end

	return if p.kind == "Cut" then "Inside" else "Laces"
end

local function feedAnimators(p: number, p2: number, p3: number, data2, params)
	if not v then
		return
	end

	local character = LocalPlayer.Character

	local v62 = v21.Y - groundBallY(v21) < 0.6

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not model:IsA("Model") then
			continue
		end

		local animator = v.getAnimator(model)

		if not (animator and (model ~= character or not v8)) then
			continue
		end

		local attribute = model:GetAttribute(Rules.ATTR_CHARACTER_ID)

		if data2 and p3 ~= 0 and attribute == p3 then
			local v63 = p - remoteLate(p3, p) -- inferred equivalent call

			local touch = {}

			if data2.leg ~= 0 and data2.part ~= "None" and v63 - data2.t0 < 0.4 then
				local vector3 = Vector3.new(data2.v0.X, 0, data2.v0.Z)
				local leg = data2.leg
				local v65 = {
					at = data2.t0 - v63,
					ball = data2.p0,
					part = data2.part,
					dir = 0
				}
				local dir

				if vector3.Magnitude > 0.5 then
					dir = vector3.Unit
				end

				v65.dir = dir
				touch[leg] = v65
			end

			if data2.nleg ~= 0 then
				local nt = data2.nt

				if v63 - 0.05 <= nt and data2.nt - v63 < 1.5 then
					touch[data2.nleg] = {
						at = data2.nt - v63,
						ball = BallPath.sample(data2, data2.nt, params),
						part = data2.part == "Sole" and (data2.kind == "Roll" or data2.kind == "Drag") and "Sole" or data2.kind == "Cut" and "Inside" or "Laces"
					}
				end
			end

			animator.touch = touch

			animator.dribbling = (data2.kind == "Push" or data2.kind == "Glue" and data2.v1.Magnitude > 23) and 0.35
				or 1
			animator.cut = data2.kind == "Cut" and v63 - data2.t0 < 0.35 and 1 or 0
			local v65 = nil
			local sole

			if data2.part == "Sole" and data2.leg ~= 0 and data2.t0 <= v63 and v63 < data2.t1 then
				sole = {
					leg = data2.leg,
					ball = BallPath.sample(data2, v63, params) + v25
				}
			else
				sole = (data2.kind == "Stop" or data2.kind == "Hold")
					and data2.leg ~= 0
					and data2.t1 <= v63
					and data2.v1.Magnitude < 0.001
					and {
						leg = data2.leg,
						ball = data2.p1 + v25
					}
					or v65
			end

			animator.sole = sole

			function animator.ballAt(p4: number)
				return remoteSample(data2, v63 + p4, params) + BallView.blendAhead(p4)
			end

			local v67 = v63 - data2.t0

			if animator.gaitActive and v67 >= 0 and v67 < 0.5 then
				local v68 = ((data2.stride + animator.freq * v67) % 1 - animator.phase + 0.5) % 1 - 0.5
				animator.phase = (animator.phase + v68 * math.min(1, p2 * 3)) % 1
			end
		else
			animator.touch = frozen
			animator.sole = nil
			animator.dribbling = 0
			animator.cut = 0
			local root = model:FindFirstChild("Root")

			if v62 and root and root:IsA("BasePart") and (root.Position - v21).Magnitude < 30 then
				local v63 = v21
				local vector3 = Vector3.new(v24.X, 0, v24.Z)
				function animator.ballAt(p4: number)
					return v63 + vector3 * p4
				end
			else
				animator.ballAt = nil
			end
		end
	end
end

local function sameStart(decoded, ev): boolean -- 1 equivalent call inferred from this helper
	return decoded.t == ev.t and decoded.pos == ev.pos and decoded.vel == ev.vel and decoded.spin == ev.spin
end

local function runFrom(ev, p: number) -- 1 equivalent call inferred from this helper
	v9:start(ev, p)
	baseCheck = nil

	if ev.n == 0 then
		t = ev.t
	end
end

local function heardOf(ev, dribble: boolean)
	local v62 = v49

	if v62 and v62.ev.by == ev.by and v62.ev.t == ev.t then
		return
	end

	v49 = { ev = ev, at = now(), shift = shift, dribble = dribble } -- inferred equivalent call
end

local function lockLegs(by: number, t2: number, kind: string)
	local v62 = kind ~= "poke" and 0 or math.clamp(BallView.lateFor(by), 0, 0.4)
	v39[by] = math.max(v39[by] or -1e999, t2 + Rules.Pickup.KickLock + v62)

	if kind == "knock" or kind == "poke" then
		v40[by] = math.max(v40[by] or -1e999, t2 + 0.25 + v62)
	end
end

local function learnLead(decoded)
	local v62 = v51[decoded.by]

	if not v62 then
		return
	end

	local v63 = 0.05
	local v64 = nil

	for _, v65 in v62 do
		local v66 = math.abs(v65.t - decoded.t)

		if not (v66 < v63) then
			continue
		end

		v64 = v65
		v63 = v66
	end

	if not v64 then
		return
	end

	local magnitude = v64.rv.Magnitude

	if magnitude < 10 then
		return
	end

	local v65 = (decoded.pos - (v64.root + v64.rv * v64.lead)):Dot(v64.rv / magnitude) / magnitude
	local v66 = (v52[decoded.by] or 0) + math.clamp(v65, -0.15, 0.15) * 0.3
	v52[decoded.by] = math.clamp(v66, -0.25, 0.25)
end

local function dropPending() -- 2 equivalent calls inferred from this helper
	v56 = not v56 and "not taken" or v56 .. "+not taken"

	v14 = nil
	v12 = v11
	table.clear(values)

	if v32 then
		noteGuess(v32, "dropped")
		v32 = nil
	end

	v47 = true
end

local function readEvents()
	local attribute = ball and ball:GetAttribute(BallSim.ATTR)

	if attribute == v10 then
		return
	end

	v10 = attribute
	local decoded = BallSim.decode(attribute)

	if not decoded then
		return
	end

	v11 = decoded
	local v63 = v14

	if decoded.n > 0 then
		local v64 = now() - decoded.t -- inferred equivalent call

		if v64 >= 0 and v64 < 0.5 then
			if v50 then
				v64 = v50 + (v64 - v50) * 0.3
			end

			v50 = v64
		end
	end

	if decoded.n == 0 then
		if Rules.Block.Kinds[decoded.kind] then
			v41 = decoded
		elseif
			(decoded.kind == "body" or decoded.kind == "knock")
			and type(decoded.by) == "number"
			and decoded.by ~= 0
			and decoded.by ~= myId() -- inferred equivalent call
			and Rules.blocked(v41, decoded.by, decoded.t, decoded.pos, groundBallY(decoded.pos))
		then
			v39[decoded.by] = math.max(v39[decoded.by] or -1e999, decoded.t + Rules.Block.Lock)
		end
	end

	if decoded.n == 0 and type(decoded.by) == "number" and decoded.by ~= 0 and decoded.by ~= myId() then -- inferred equivalent call
		if decoded.kind == "body" or decoded.kind == "knock" then
			learnLead(decoded)
		end

		if decoded.kind == "knock" or decoded.kind == "kick" or decoded.kind == "pass" or decoded.kind == "poke" then
			lockLegs(decoded.by, decoded.t, decoded.kind)
		end

		local v64 = math.clamp(now() - decoded.t, 0, 1) -- inferred equivalent call
		local v65 = v19[decoded.by]
		local by = decoded.by

		if v65 then
			v64 = math.max(v64, v65 + (v64 - v65) * 0.3)
		end

		v19[by] = v64
	end

	if decoded.n == 0 then
		local v64 = v17

		if v64 and decoded.by ~= v64.id then
			v17 = nil
		end

		if v63 then
			if sameStart(decoded, v63.ev) then -- inferred equivalent call
				v14 = nil
				local v65 = v32

				if v65 then
					v65.base = decoded
				else
					v9:adopt(decoded)
				end

				return
			elseif decoded.t < v63.ev.t then
				return
			else
				v14 = nil
			end
		end

		local v65 = v32

		if v65 then
			noteGuess(v65, decoded.by == v65.id and "word" or "other", decoded)
			v32 = nil
			v47 = true

			if decoded.by == v65.id then
				v48 = decoded
			end
		end

		local v66 = v12

		if v63 or not v66 or v66 ~= v13 or not (v66.t < decoded.t and v9:running()) then
			v12 = decoded
			table.clear(values)
		else
			for i = #values, 1, -1 do
				if values[i].t >= decoded.t then
					table.remove(values, i)
				end
			end

			table.insert(values, decoded)
		end
	elseif v63 then
		if decoded.by == v63.ev.by and decoded.pid == v63.ev.pid and decoded.t >= v63.ev.t - 0.001 then
			v14 = nil
			local clone = table.clone(v63.ev)
			clone.seq = decoded.seq
			local v64 = v32

			if v64 then
				v64.base = clone
				v64.baseCheck = decoded
			else
				v9:adopt(clone)
				baseCheck = decoded
			end
		elseif decoded.pid > v63.ev.pid then
			v56 = not v56 and "moved on" or v56 .. "+moved on"

			v14 = nil
			v12 = decoded
			table.clear(values)

			if v32 then
				noteGuess(v32, "dropped")
				v32 = nil
			end

			v47 = true
		end
	else
		local v64 = v32

		if v64 and v64.base and decoded.seq == v64.base.seq then
			v64.baseCheck = decoded
			return
		end

		local event = v9:event()
		local v65 = v12

		if v65 and v65.n == 0 and v65.seq == decoded.seq then
			return
		end

		for _, v66 in values do
			if v66.seq == decoded.seq then
				return
			end
		end

		if v9:running() and event and event.seq == decoded.seq then
			baseCheck = decoded
			return
		end

		v12 = decoded

		if v64 then
			noteGuess(v64, "other", decoded)
			v32 = nil
			v47 = true
		end
	end
end

local function startFresh(data2, p: number, p2: number)
	because(string.format("start %s by %s", tostring(data2.kind), (tostring(data2.by)))) -- inferred equivalent call
	local v62 = v20
	local v63, v64, v65, frames, v66, v67, v68, v69, magnitude, t2, v70

	if v62 and data2.n == 0 and data2.by == myId() then -- inferred equivalent call
		v38[v62.possessor] = data2.t
		v18 = nil

		v63 = (data2.n ~= 0 or v23 == nil) and 0 or math.min(sim - data2.t, 0.4 - shift)
		v64 = 0

		if v63 >= 0.01 then
			v65 = World.get()

			frames = {}

			for k, frame in v65.frames do
				if frame.touched then
					frame = setmetatable({ touched = false }, { __index = frame })
				end

				frames[k] = frame
			end

			v66 = BallSim.new(World.FLIGHT, { groundY = v65.groundY, frames = frames, bodies = {} }, World.params)
			v66:start(data2, sim)
			v67 = v21 + v24 * p2
			v68 = 1e999

			for i = 0, 20 do
				v69 = v63 * i / 20
				magnitude = (v66:sample(sim - v69) - v67).Magnitude

				if not (magnitude < v68 - 0.001) then
					continue
				end

				v64 = v69
				v68 = magnitude
			end

			if v64 > 0 then
				shift += v64
				v15 = p
				sim -= v64
			end
		end

		t2 = data2.t

		if sim < t2 then
			v70 = data2.t - sim
			sim = data2.t
			shift = math.max(p - sim, 0)
			v15 = p
		else
			v70 = 0
		end

		v9:start(data2, sim)
		baseCheck = nil

		if data2.n == 0 then
			t = data2.t
		end

		heardOf(data2, false)
		return v64 - v70
	end

	if v62 and data2.n == 0 then
		shift = math.min(remoteLate(v62.possessor, p), 0.5) -- inferred equivalent call
		v15 = p
		sim = p - shift
		v18 = { seg = v62.seg, untilT = data2.t }

		if data2.by ~= v62.possessor then
			v38[v62.possessor] = data2.t
		end

		v9:start(data2, sim)
		baseCheck = nil

		if data2.n == 0 then
			t = data2.t
		end

		heardOf(data2, v62.possessor == data2.by)
		return 0
	end

	v63 = (data2.n ~= 0 or v23 == nil) and 0 or math.min(sim - data2.t, 0.4 - shift)
	v64 = 0

	if v63 >= 0.01 then
		v65 = World.get()

		frames = {}

		for k, frame in v65.frames do
			if frame.touched then
				frame = setmetatable({ touched = false }, { __index = frame })
			end

			frames[k] = frame
		end

		v66 = BallSim.new(World.FLIGHT, { groundY = v65.groundY, frames = frames, bodies = {} }, World.params)
		v66:start(data2, sim)
		v67 = v21 + v24 * p2
		v68 = 1e999

		for i = 0, 20 do
			v69 = v63 * i / 20
			magnitude = (v66:sample(sim - v69) - v67).Magnitude

			if not (magnitude < v68 - 0.001) then
				continue
			end

			v64 = v69
			v68 = magnitude
		end

		if v64 > 0 then
			shift += v64
			v15 = p
			sim -= v64
		end
	end

	t2 = data2.t

	if sim < t2 then
		v70 = data2.t - sim
		sim = data2.t
		shift = math.max(p - sim, 0)
		v15 = p
	else
		v70 = 0
	end

	v9:start(data2, sim)
	baseCheck = nil

	if data2.n == 0 then
		t = data2.t
	end

	heardOf(data2, false)
	return v64 - v70
end

local function checkDrift()
	local v62 = baseCheck
	local state = v9:state()

	if not v62 or not state or state.t < v62.t then
		return
	end

	baseCheck = nil
	local driftFrom, v63 = v9:driftFrom(v62)

	if driftFrom > 0.02 or v63 > 0.1 then
		if RunService:IsStudio() and v9:event() and v9:event().seq == v62.seq then
			warn(string.format(
				"[BallView] the free ball here drifted %.3f studs, %.3f studs/s from the server's; re-based",
				driftFrom,
				v63
			))
		end

		v56 = not v56 and "drift" or v56 .. "+drift"

		v9:start(v62, sim)
		baseCheck = nil

		if v62.n == 0 then
			t = v62.t
		end
	end
end

local function probeFrom(data2, t2: number)
	local v62 = World.get()
	local frames = {}

	for k, frame in v62.frames do
		if frame.touched then
			frame = setmetatable({ touched = false }, { __index = frame })
		end

		frames[k] = frame
	end

	local v63 = BallSim.new(World.FLIGHT, { groundY = v62.groundY, frames = frames, bodies = {} }, World.params)
	v63:start(data2, t2)
	return v63
end

local function caughtUp(value: number, p: number)
	local v62 = math.clamp(value, 0, 0.4)

	if p <= 0 then
		return v62
	end

	local v63 = math.min(math.ceil(p * 60), 60)
	local v64 = p / v63

	for i = 1, v63 do
		v62 -= math.clamp(i * v64 / 0.15, 0, 1) * 0.3 * math.sqrt((math.min(1, v62 / 0.05))) * v64

		if v62 < 0.0001 then
			return 0
		end
	end

	return v62
end

local function oldGuesses() -- 4 equivalent calls inferred from this helper
	return Rules.classic() or RunService:IsStudio() and workspace:GetAttribute("PredictedBlocksTest") == "old"
end

local function slowTakes() -- 1 equivalent call inferred from this helper
	return RunService:IsStudio() and workspace:GetAttribute("PassPaceTest") == "slow"
end

local function rollTakes(): boolean -- 3 equivalent calls inferred from this helper
	if oldGuesses() then -- inferred equivalent call
		return false
	end

	if not RunService:IsStudio() then
		return true
	end

	local passPaceTest = workspace:GetAttribute("PassPaceTest")
	return passPaceTest ~= "wait" and passPaceTest ~= "slow" and not oldGuesses() -- inferred equivalent call
end

local function rollMeet(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: number, p2: number)
	local vector = flat(vector3 - vector3_3) -- inferred equivalent call
	local v62 = vector:Dot(vector) - p * p

	if v62 <= 0 then
		return 0
	end

	local vector2 = flat(vector3_2 - vector3_4) -- inferred equivalent call
	local dot = vector2:Dot(vector2)
	local dot2 = vector:Dot(vector2)

	if dot < 1e-6 or dot2 >= 0 then
		return nil
	end

	local v63 = dot2 * dot2 - dot * v62

	if v63 < 0 then
		return nil
	end

	local v64 = (-dot2 - math.sqrt(v63)) / dot
	return if v64 <= p2 then v64 else nil
end

local function contesting(sample: Vector3, vector3: Vector3, data2, p: number): boolean
	if RunService:IsStudio() and workspace:GetAttribute("CrowdBallTest") == "old" then
		return false
	end

	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if not (character and characterRoot and characterRoot:IsA("BasePart")) then
		return false
	end

	local bodyState = character:GetAttribute("BodyState")

	if
		bodyState ~= nil and bodyState ~= "Animated"
		or data2 ~= nil and data2.by == myId() and data2.kind ~= "body" and p - data2.t < Rules.Pickup.KickLock -- inferred equivalent call
	then
		return false
	end

	if sample.Y - (groundBallY(sample) - BALL_RADIUS) > Rules.Pickup.MaxHeight then
		return false
	end

	local v62 = flat(characterRoot.AssemblyLinearVelocity) -- inferred equivalent call

	if Rules.takeable(vector3, v62) then
		return rollMeet(sample, vector3, characterRoot.Position, v62, 2.9, 0.15) ~= nil
	end

	return false
end

local v62 = nil
local function bodyBuffer(p: number) -- 1 equivalent call inferred from this helper
	local v63 = v62

	if not v63 or v63.mode() ~= "on" then
		return 0.2
	end

	local v64 = characterById(p)
	local selected = v64 and v63.bufferFor(v64)
	return selected or 0.2
end

local function theirLate(p: number)
	local v63 = BallView.lateFor(p)
	local v64 = v62

	if
		v28[p] == nil
		and (v30 == nil or v30.id ~= p)
		and v64
		and v64.newest
		and not Rules.classic()
		and (not RunService:IsStudio() or workspace:GetAttribute("PredictedBlocksTest") ~= "old")
	then
		local v65 = characterById(p)
		local v66

		if v65 then
			local _, v68
			_, v68, v66 = v64.newest(v65)
		end

		local v67

		if v66 then
			v67 = now() - v66 -- inferred equivalent call
		end

		if v67 and v67 > -0.05 and v67 < 0.5 then
			v63 = math.max(v67, 0) + 0.03
		end
	end

	local v65 = v50 or 0.05
	local v66 = v63 - v65
	local v67 = math.max(v66 - bodyBuffer(p), 0) -- inferred equivalent call
	local v68 = v49

	if not v68 then
		return shift, v65 + v67
	end

	local v69 = now() - v68.at -- inferred equivalent call

	local by = v68.ev.by
	local character = LocalPlayer.Character
	local attribute = character and character:GetAttribute(Rules.ATTR_CHARACTER_ID)
	local v70, v71

	if by == (type(attribute) ~= "number" and 0 or attribute) then
		local v72

		if v68.dribble then
			v72 = v63
		else
			v72 = v65 + v67
		end

		if v68.dribble then
			v70 = v63
		else
			v70 = v68.shift + v72
		end

		v71 = v69 - v72
	elseif v68.ev.by == p then
		if not v68.dribble then
			v63 = v65 + v67
		end

		v70 = v68.dribble and 0 or v68.shift - v63
		v71 = v69 + v63
	else
		v70 = v68.shift - v65 + v67
		v71 = v69 + v65 - v67
	end

	return caughtUp(v70, v71), v65 + v67
end

local function leadFor(p: number) -- 1 equivalent call inferred from this helper
	return (math.clamp(theirLate(p) - shift + BallView.lateFor(p) + (v52[p] or 0), 0, 0.8))
end

local function learnTakeWord(id: number, value: number) -- 2 equivalent calls inferred from this helper
	local v63 = math.clamp(value, 0, 1)
	local v64 = v53[id]

	if v64 then
		v63 = math.max(v63, v64 + (v63 - v64) * 0.3)
	end

	v53[id] = v63
end

local function sprinter(model): boolean -- 1 equivalent call inferred from this helper
	local v63 = v62

	if
		not (v63 and v63.newest)
		or Rules.classic()
		or RunService:IsStudio() and workspace:GetAttribute("PredictedBlocksTest") == "old"
	then
		return false
	end

	local _, v64 = v63.newest(model)
	return v64 ~= nil and flat(v64).Magnitude > 24 -- inferred equivalent call
end

local function relayLed(p, p2: number)
	local v63 = v62

	if
		not (v63 and v63.newest)
		or Rules.classic()
		or RunService:IsStudio() and workspace:GetAttribute("PredictedBlocksTest") == "old"
	then
		return nil, nil, nil
	end

	local newest, v64, v65 = v63.newest(p)

	if not (newest and v64 and v65) then
		return nil, nil, nil
	end

	local v66 = now() - v65 -- inferred equivalent call

	if v66 < -0.05 or v66 > 0.5 then
		return nil, nil, nil
	end

	local v67 = flat(v64) -- inferred equivalent call

	if v67.Magnitude > 24 then
		return nil, nil, nil
	end

	if v67.Magnitude > 40 then
		v67 = v67.Unit * 40
	end

	local v68 = theirLate(p2)
	return flat(newest), v67, (math.clamp(math.max(v66, 0) + v68 - shift + (v52[p2] or 0), 0, 0.8)) -- inferred equivalent call
end

local function partsBase(instance, p)
	local selected = drawnRoot(instance, p) -- inferred equivalent call
	local chest = instance:FindFirstChild("Chest")

	if
		chest
		and chest:IsA("BasePart")
		and flat(selected - p.Position).Magnitude > 0.5 -- inferred equivalent call
		and flat(chest.Position - selected).Magnitude < flat(chest.Position - p.Position).Magnitude -- inferred equivalent call
	then
		return selected
	end

	return p.Position
end

local function ledBody(model, root, attribute: number, vector3: Vector3)
	local v63, v64, v65 = relayLed(model, attribute)

	if v63 and v64 and v65 then
		local v66 = v63 + v64 * v65
		local y = root.Position.Y
		return
			Vector3.new(v66.X, y, v66.Z),
			v64,
			v65,
			flat(v66 - partsBase(model, root)), -- inferred equivalent call
			Vector3.new(v63.X, y, v63.Z),
			true
	else
		local v66 = leadFor(attribute) -- inferred equivalent call
		local v67 = vector3 * v66
		return root.Position + v67, vector3, v66, v67, root.Position, false
	end
end

local function guessOff(m, part, cf: CFrame, prev: CFrame, ahead: Vector3, at: Vector3, n: Vector3, pv: Vector3, vector3: Vector3, vector3_2: Vector3, p: number, down: boolean, isPlayer: boolean, flag: boolean?, event)
	if not isPlayer then
		return Contacts.bounce(vector3, vector3_2, n, pv)
	end

	local root = m:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		return nil, nil
	end

	local v63 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local v64 = drawnRoot(m, root) + ahead -- inferred equivalent call

	local name = part.Name
	local v65

	if down or not Rules.Body.ArmsGive[name] then
		if down or not Rules.Body.Arms[name] then
			v65 = name
		else
			local v66 = at + vector3 * Rules.Body.ArmsClear
			local v67 = flat(at - v64) -- inferred equivalent call
			local v68 = not (v67.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v67.Unit
			local v69 = math.clamp(math.ceil((v66 - at).Magnitude / 0.35), 4, 16)
			v65 = name

			for childName in Rules.Body.Control do
				local part2 = m:FindFirstChild(childName)

				if not (part2 and part2:IsA("BasePart")) then
					continue
				end

				local v71 = part2.CFrame + ahead

				if Contacts.sweep(v71, v71, Contacts.hitSize(part2.Size, part2), at, v66, p, v69, v68) then
					v65 = childName
					break
				end
			end
		end
	else
		v65 = Contacts.armGivesAs(m, at - ahead) or name
	end

	local v66

	if not (down or flag) then
		v66 = Rules.Body.Control[v65]
	end

	local magnitude = (vector3 - v63).Magnitude
	local attribute = ball and ball:GetAttribute(Rules.ATTR_RELEASED_BY)
	local attribute2 = ball and ball:GetAttribute(Rules.ATTR_RELEASED_AT)
	local v67

	if attribute == m:GetAttribute(Rules.ATTR_CHARACTER_ID) and type(attribute2) == "number" then
		v67 = now() - attribute2 < Rules.Pickup.KickLock -- inferred equivalent call
	else
		v67 = false
	end

	if v66 and Rules.takeable(vector3, v63, v66) and not v67 then
		local controlSoft = Rules.Body.ControlSoft

		if v66 < magnitude then
			v66 = Rules.Pickup.PassRelSpeed
		end

		local v68 = (magnitude / v66 - controlSoft) / (1 - controlSoft)
		local gravity = ball and ball:GetAttribute("Gravity")
		local function bodyAt(p2: number)
			return v64 + v63 * p2, v63
		end

		return
			Contacts.cushion(
				at,
				vector3,
				n,
				v63,
				v64,
				bodyAt,
				groundBallY(at),
				(type(gravity) ~= "number" or not (gravity > 0)) and 46 or gravity,
				v68
			),
			Vector3.new(0, 0, 0)
	else
		local parry, v68 = KeeperHands.parry(m, name, at, vector3, vector3_2, n, pv, event)

		if parry then
			return parry, v68
		end

		if table.find(Contacts.limbNames(down), name) then
			return UNNAMED_45079976740599, rollingSpin(Contacts.knock(prev, cf, p, n, vector3, 0)) -- inferred equivalent call
		end

		local bounce = Contacts.bounce

		if not down and Rules.Body.ArmsGive[name] then
			pv = root.AssemblyLinearVelocity
		end

		return bounce(vector3, vector3_2, n, pv)
	end
end

local function spreadAcross(vector3: Vector3, p: number, vector3_2: Vector3) -- 1 equivalent call inferred from this helper
	local v63 = flat(vector3_2 - vector3) -- inferred equivalent call

	if v63.Magnitude < 1 then
		return 0, nil
	end

	local unit = v63.Unit
	local vector = vector3 * (p * 0.25 + 0.05)
	return (vector - unit * vector:Dot(unit)).Magnitude, unit
end

local function across(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?) -- 2 equivalent calls inferred from this helper
	local vector = flat(vector3 - vector3_2) -- inferred equivalent call

	if vector3_3 then
		return (vector - vector3_3 * vector:Dot(vector3_3)).Magnitude
	end

	return vector.Magnitude
end

local function unsure(p: number, p2: number, p3: number): boolean -- 1 equivalent call inferred from this helper
	return p2 > 0.3 and p3 < p + p2
end

local function cushionedBy(data2, p: number, p2: number): boolean -- 1 equivalent call inferred from this helper
	return data2 ~= nil
		and data2.by == p
		and data2.kind == "body"
		and typeof(data2.spin) == "Vector3"
		and data2.spin.Magnitude < 0.001
		and p2 - data2.t < Rules.Pickup.CushionTime
end

local function wouldTake(model, attribute: number, vector3: Vector3, vector3_2: Vector3, p: number, vector3_3: Vector3, vector3_4: Vector3, vector3_5: Vector3, vector3_6: Vector3, data2, p2: number)
	local pickup = Rules.Pickup

	if
		vector3_5.Y - (groundBallY(vector3_5) - BALL_RADIUS) > pickup.MaxHeight
		or not Rules.takeable(vector3_6, vector3_2)
	then
		return nil, 0, 0, 0
	end

	if Rules.blocked(data2, attribute, p2, vector3_5, groundBallY(vector3_5)) then
		return nil, 0, 0, 0
	end

	local v63 = v38[attribute]

	if
		v63 and p2 - v63 < pickup.LostLock
		or p2 < (v39[attribute] or -1e999)
		or data2
		and (data2.by == attribute or data2.poker == attribute)
		and data2.kind ~= "body"
		and p2 - data2.t < pickup.KickLock
	then
		return nil, 0, 0, 0
	end

	local v64 = flat(vector3_4) -- inferred equivalent call
	local v65 = flat(vector3_5) -- inferred equivalent call
	local v66 = flat(vector3) -- inferred equivalent call
	local vector = v65 - v64
	local dot = vector:Dot(vector)
	local v67 = not (dot > 1e-9) and 1 or math.clamp((v66 - v64):Dot(vector) / dot, 0, 1)
	local v68

	if (v66 - (v64 + vector * v67)).Magnitude <= pickup.BodyReach + (Rules.ClosePass.BodyReach - pickup.BodyReach) * Contacts.closePass(model, data2, p2, vector3_5) then
		v68 = true
	else
		v68 = cushionedBy(data2, attribute, p2) and flat(vector3_5 - vector3).Magnitude <= pickup.CushionReach -- inferred equivalent call
	end

	if not v68 then
		for _, childName in v4 do
			local part = model:FindFirstChild(childName)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			local v70 = part.CFrame + vector3_3

			local v71 = not (flat(v70.Position - vector3).Magnitude > pickup.OutFrom) and 0 or pickup.OutSlack -- inferred equivalent call

			if (vector3_5 - Contacts.closestOnBox(v70, part.Size, vector3_5)).Magnitude - BALL_RADIUS - v71 <= pickup.FootReach then
				v68 = true
				v67 = 1
				break
			end
		end
	end

	if not v68 then
		return nil, 0, 0, 0
	end

	local v69, unit = spreadAcross(vector3_2, p, vector3_6) -- inferred equivalent call
	local v71 = across(vector3_4:Lerp(vector3_5, v67), vector3, unit) -- inferred equivalent call
	return unsure(v71, v69, pickup.BodyReach + pickup.FootReach) and "unsure" or "take", v67, v71, v69 -- inferred equivalent call
end

local function noteUnsure(id: number, p: number, how: string, rv: Vector3, across2: number, spread: number, lead: number)
	local v63 = now() -- inferred equivalent call
	local v64 = v42[id] or -1e999

	if v63 - 0.3 < v64 then
		return
	end

	v42[id] = v63
	noteGuess({
		id = id,
		ev = { t = p },
		how = how,
		speed = rv.Magnitude,
		across = across2,
		spread = spread,
		lead = lead
	}, "unsure")
end

local function wordLate() -- 4 equivalent calls inferred from this helper
	return (v50 or 0.05) + 0.1
end

local function spoken(p: number, p2: number): boolean -- 1 equivalent call inferred from this helper
	local v63 = p2 - p
	return wordLate() <= v63 -- inferred equivalent call
end

local function lookForBodies(p: number, p2: number, p3: number)
	local v63 = v9
	v45 = false
	local sample, v64, _ = v63:sample(p2)
	local v65 = v44
	v44 = sample
	local v66 = {}
	local event = v63:event()
	local flag

	if v65 == nil and event ~= nil and event.t < p2 then
		v65 = v63:sample((math.max(p, event.t)))
		flag = true
	else
		flag = false
	end

	local character = LocalPlayer.Character
	local v67 = now() -- inferred equivalent call
	local v68 = nil

	local v69 = contesting(sample, v64, event, p2)
	local v70

	if v65 == nil or v32 ~= nil or not (p < p2) then
		v70 = false
	else
		v70 = false
		local magnitude = (sample - v65).Magnitude
		local v71

		if oldGuesses() then -- inferred equivalent call
			v71 = Rules.Pickup.MaxSweep
		else
			v71 = math.max(Rules.Pickup.MaxSweep, v64.Magnitude * (p2 - p) * 1.25 + 1)
		end

		if magnitude < v71 then
			v70 = v64.Magnitude > 1
		end
	end

	local v71 = v17

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model ~= character and model:IsA("Model")) then
			continue
		end

		local root = model:FindFirstChild("Root")

		if not (root and root:IsA("BasePart")) then
			continue
		end

		local attribute = model:GetAttribute(Rules.ATTR_CHARACTER_ID)
		local isPlayer = Players:GetPlayerFromCharacter(model) ~= nil
		local rv = flat(root.AssemblyLinearVelocity) -- inferred equivalent call

		if rv.Magnitude > 40 then
			rv = rv.Unit * 40
		end

		local rp = root.Position
		local root2 = root.Position
		local lead, ahead, relayed

		if isPlayer and type(attribute) == "number" then
			rp, rv, lead, ahead, root2, relayed = ledBody(model, root, attribute, rv)
		else
			lead = 0
			ahead = Vector3.new(0, 0, 0)
			relayed = false
		end

		local vector = flat(rp - sample) -- inferred equivalent call

		if
			not isPlayer
			and model:GetAttribute("AIGoalie") ~= nil
			and (event == nil or event.by ~= attribute)
			and (vector.Magnitude <= 12 or vector.Magnitude <= 40 and vector:Dot(flat(v64)) > 0) -- inferred equivalent call
		then
			v45 = true
		end

		if vector.Magnitude > 12 then
			continue
		end

		if lead > 0 then
			local v79 = v51[attribute]

			if not v79 then
				v79 = {}
				v51[attribute] = v79
			end

			while v79[1] and v79[1].t < p2 - 1.5 do
				table.remove(v79, 1)
			end

			table.insert(v79, { t = p2, root = root2, rv = rv, lead = lead })
		end

		local bodyState = model:GetAttribute("BodyState")
		local down

		if bodyState == nil then
			down = false
		else
			down = bodyState ~= "Animated"
		end

		local v80 = not v70

		if not v80 then
			if type(attribute) == "number" and not (v67 < (v37[attribute] or -1e999)) then
				v80 = v71 ~= nil and v71.id == attribute and not v71.take

				if not v80 then
					if
						event == nil
						or event.by ~= attribute and event.poker ~= attribute
						or not (p2 - event.t < ((event.kind == "body" or event.kind == "knock" or event.kind == "guess") and 0.1 or 0.3))
					then
						if BallView.passThrough == nil or type(attribute) ~= "number" then
							v80 = false
						else
							v80 = BallView.passThrough(event, attribute, p2, sample)
						end
					else
						v80 = true
					end
				end
			else
				v80 = true
			end
		end

		local v81

		if v80 then
			v81 = v80
		elseif
			(event == nil or event.by ~= attribute or event.kind ~= "knock" or not (p2 - event.t < 0.25))
			and not (p2 < (v40[attribute] or -1e999))
		then
			if v38[attribute] == nil then
				v81 = false
			else
				v81 = p2 - v38[attribute] < Rules.Pickup.LostLock
			end
		else
			v81 = true
		end

		local v82

		if
			type(attribute) == "number"
			and event ~= nil
			and event.by == attribute
			and event.kind == "body"
			and typeof(event.spin) == "Vector3"
			and event.spin.Magnitude < 0.001
		then
			v82 = p2 - event.t < Rules.Pickup.CushionTime
		else
			v82 = false
		end

		local v83 = flat(sample - rp) -- inferred equivalent call
		local v84 = not (v83.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v83.Unit
		local v85

		if not (v80 or not isPlayer or down or not v65) then
			local v86, across2, spread
			v85, v86, across2, spread = wouldTake(model, attribute, rp, rv, lead, ahead, v65, sample, v64, event, p2)

			if v85 and not v69 and (not v68 or v86 < v68.a) then
				v68 = {
					a = v86,
					m = model,
					id = attribute,
					take = true,
					unsure = v85 == "unsure",
					rv = rv,
					rp = rp,
					lead = lead,
					across = across2,
					spread = spread,
					isPlayer = true,
					relayed = relayed
				}
			end
		end

		if not v85 and not v80 and isPlayer and not down and v65 and lead > 0 and rv.Magnitude > 6 and rollTakes() then -- inferred equivalent call
			local v86 = flat(drawnRoot(model, root)) -- inferred equivalent call
			local v87 = flat(v65) -- inferred equivalent call
			local vector2 = flat(sample) - v87 -- inferred equivalent call
			local dot = vector2:Dot(vector2)
			local v88 = not (dot > 1e-9) and 1 or math.clamp((v86 - v87):Dot(vector2) / dot, 0, 1)

			if (v86 - (v87 + vector2 * v88)).Magnitude <= Rules.Pickup.BodyReach then
				local v89 = flat(v64) -- inferred equivalent call

				for i = 1, 12 do
					local v90 = (i - 1) * 0.04
					local v91 = i * 0.04
					local v92, v93, across2, spread = wouldTake(
						model,
						attribute,
						rp + rv * v91,
						rv,
						lead + v91,
						ahead + rv * v91,
						sample + v89 * v90,
						sample + v89 * v91,
						v64,
						event,
						p2 + v91
					)

					if v92 == "take" then
						if not v69 and (not v68 or v88 < v68.a) then
							v68 = {
								a = v88,
								m = model,
								id = attribute,
								take = true,
								unsure = false,
								rv = rv,
								rp = rp,
								lead = lead,
								across = across2,
								spread = spread,
								isPlayer = true,
								relayed = relayed,
								onto = v90 + 0.04 * v93
							}
						end

						v85 = "take"
					end

					if v92 then
						break
					end
				end
			end
		end

		for _, childName in Contacts.bodyNames(down) do
			local part = model:FindFirstChild(childName)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			local cf = part.CFrame + ahead
			v66[part] = cf
			local prev

			if flag then
				prev = cf
			else
				prev = v43[part]
			end

			if v81 or not prev or v85 or not (not v82 or table.find(Contacts.limbNames(down), childName)) then
				continue
			end

			local v88 = math.clamp(math.ceil((sample - v65).Magnitude / 0.35), 4, 16)
			local v89

			if isPlayer then
				v89 = Contacts.hitSize(part.Size, part)
			else
				v89 = part.Size
			end

			local v90 = not isPlayer and 0 or Contacts.hitLift(part)
			local v91, v92 = Contacts.raise(cf, v89, v90)
			local sweep, at, v94, pv = Contacts.sweep(
				prev + Vector3.new(0, 1, 0) * (v90 / 2),
				v91,
				v92,
				v65,
				sample,
				p3,
				v88,
				v84
			)

			if not (sweep and at and v94 and pv) then
				continue
			end

			if not ((v64 - pv):Dot(v94) < -Rules.Body.MinSpeed and (not v68 or sweep < v68.a)) then
				continue
			end

			local v96 = p + (p2 - p) * sweep

			if not isPlayer and spoken(v96, v67) then -- inferred equivalent call
				if v67 - v46 > 0.3 then
					v46 = v67
					noteGuess({
						id = attribute,
						ev = { t = v96 }
					}, "spoken")
				end

				continue
			end

			v68 = {
				a = sweep,
				m = model,
				id = attribute,
				part = part,
				cf = cf,
				prev = prev,
				ahead = ahead,
				at = at,
				n = v94,
				pv = pv,
				down = down,
				isPlayer = isPlayer,
				rv = rv,
				rp = rp,
				lead = lead,
				relayed = relayed
			}
		end

		local function led(p4)
			return p4.CFrame + ahead
		end

		local v86

		if isPlayer then
			v86 = Contacts.hulls(model, led)
		end

		local v87 = object[model]
		object[model] = nil

		if not v86 then
			continue
		end

		local cfs = {}

		for _, v88 in v86 do
			cfs[v88.key] = v88.cf
			local v89

			if flag then
				v89 = v88.cf
			elseif v87 then
				v89 = v87[v88.key]
			end

			if v81 or v82 or v85 or not v89 then
				continue
			end

			local v90 = math.clamp(math.ceil((sample - v65).Magnitude / 0.35), 4, 16)
			local sweep, at, v92, pv = Contacts.sweep(v89, v88.cf, v88.size, v65, sample, p3, v90, v84)

			if not (sweep and at and v92 and pv) then
				continue
			end

			if not ((v64 - pv):Dot(v92) < -Rules.Body.MinSpeed and (not v68 or sweep < v68.a)) then
				continue
			end

			local nearestPart = Contacts.nearestPart(model, Contacts.bodyNames(down), at, led)

			if not nearestPart then
				continue
			end

			local cf = nearestPart.CFrame + ahead
			v68 = {
				a = sweep,
				m = model,
				id = attribute,
				part = nearestPart,
				cf = cf,
				prev = v43[nearestPart] or cf,
				ahead = ahead,
				at = at,
				n = v92,
				pv = pv,
				down = down,
				isPlayer = isPlayer,
				rv = rv,
				rp = rp,
				lead = lead,
				relayed = relayed
			}
		end

		object[model] = cfs
	end

	v43 = v66

	for k, v72 in v51 do
		local v73 = v72[#v72]

		if not v73 or v73.t < p2 - 1.5 then
			v51[k] = nil
		end
	end

	if not v68 or v12 then
		return
	end

	local v72 = p + (p2 - p) * v68.a
	local sample2, v73, v74 = v63:sample(v72)

	local at = v68.at or sample2

	local across2 = v68.across or 0
	local spread = v68.spread or 0
	local rollTo = nil
	local carried = false
	local onto = v68.onto or 0
	local vel, v80, how

	if v68.take then
		vel = Vector3.new(0, 0, 0)
		v80 = Vector3.new(0, 0, 0)
		how = v68.unsure and "take?" or "take"

		local root = v68.m:FindFirstChild("Root")

		if rollTakes() and root and root:IsA("BasePart") then -- inferred equivalent call
			local v82 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call

			if v82.Magnitude > 40 then
				v82 = v82.Unit * 40
			end

			local v83

			if v68.onto then
				v83 = 0
			else
				v83 = rollMeet(sample2, v73, drawnRoot(v68.m, root), v82, Rules.Pickup.BodyReach, 0.45) -- inferred equivalent call
			end

			if v83 == 0 then
				v80 = rollingSpin(v82) -- inferred equivalent call
				how ..= v68.onto and "^" or ""
				vel = v82
				carried = true
			elseif v83 then
				rollTo = v72 + v83

				how ..= ">"
				v80 = v74
				vel = v73
			end
		end
	else
		how = v68.part.Name

		if v68.isPlayer then
			local rv = v68.rv
			local lead = v68.lead
			local v82 = flat(v73 - rv) -- inferred equivalent call
			local unit

			if v82.Magnitude < 1 then
				spread = 0
			else
				unit = v82.Unit
				local vector = rv * (lead * 0.25 + 0.05)
				spread = (vector - unit * vector:Dot(unit)).Magnitude
			end

			across2 = across(v68.at, v68.rp, unit) -- inferred equivalent call
			local v83

			if spread > 0.3 then
				v83 = across2 + spread > 1.8
			else
				v83 = false
			end

			if v83 then
				noteUnsure(v68.id, v72, how, v68.rv, across2, spread, v68.lead)
				return
			end
		end

		local v82 = v68.isPlayer and Rules.blocked(event, v68.id, v72, v68.at, groundBallY(v68.at))
		vel, v80 = guessOff(
			v68.m,
			v68.part,
			v68.cf,
			v68.prev,
			v68.ahead,
			v68.at,
			v68.n,
			v68.pv,
			v73,
			v74,
			p3,
			v68.down,
			v68.isPlayer,
			v82,
			event
		)

		if v82 then
			v39[v68.id] = math.max(v39[v68.id] or -1e999, v72 + Rules.Block.Lock)
		end
	end

	if not vel then
		return
	end

	if vel.Magnitude > Rules.Report.MaxSpeed then
		vel = vel.Unit * Rules.Report.MaxSpeed
	end

	local v82, v83 = theirLate(v68.id)
	v56 = not v56 and "guess" or v56 .. "+guess"

	local v84 = {
		id = v68.id,
		ev = {
			seq = -2,
			t = v72,
			pos = at,
			vel = vel,
			spin = v80 or rollingSpin(vel), -- inferred equivalent call
			kind = "guess",
			by = v68.id,
			pid = not event and 0 or event.pid,
			n = 0
		},
		base = event,
		baseCheck = baseCheck,
		untilT = 0,
		t0 = 0,
		take = 0,
		carried = 0,
		rollTo = 0,
		m = 0,
		how = 0,
		speed = 0,
		across = 0,
		spread = 0,
		lead = 0,
		relayed = 0
	}
	local untilT

	if v68.isPlayer then
		untilT = v72 + onto + math.min(
			math.max(v82 + v83, v19[v68.id] or 0, v68.take and (oldGuesses() and 0 or v53[v68.id] or 0) or 0), -- inferred equivalent call
			1
		) + 0.15 + (v68.take and 0.1 or 0)
	else
		untilT = v72 + 0.1 + wordLate() -- inferred equivalent call
	end

	v84.untilT = untilT

	v84.t0 = v72 + onto
	v84.take = v68.take
	v84.carried = carried
	v84.rollTo = rollTo
	v84.m = v68.m
	v84.how = how
	v84.speed = v68.rv.Magnitude
	v84.across = across2
	v84.spread = spread
	v84.lead = v68.lead
	v84.relayed = v68.relayed
	v32 = v84

	noteGuess(v32, "start")
	runFrom(v32.ev, p2) -- inferred equivalent call
	v44 = v9:sample(p2)

	v23 = nil
end

local function expectTakes(p: number)
	local v63 = v17

	if v63 and not v63.take then
		return
	end

	if slowTakes() then -- inferred equivalent call
		local v64 = now() -- inferred equivalent call
		local v65 = nil

		if
			not Rules.classic()
			and (not RunService:IsStudio() or workspace:GetAttribute("PredictedBlocksTest") ~= "old")
			and v32 == nil
			and not v12
		then
			local sample, v66 = v9:sample(p)
			local v67 = flat(v66) -- inferred equivalent call
			local magnitude = v67.Magnitude
			local event = v9:event()
			local character = LocalPlayer.Character

			if magnitude > 5 and sample.Y - (groundBallY(sample) - BALL_RADIUS) <= Rules.Pickup.MaxHeight then
				local v68 = magnitude * 0.7 + 12

				for _, model in CollectionService:GetTagged("MannequinCharacter") do
					if not (model ~= character and model:IsA("Model") and Players:GetPlayerFromCharacter(model) ~= nil) then
						continue
					end

					local root = model:FindFirstChild("Root")
					local attribute = model:GetAttribute(Rules.ATTR_CHARACTER_ID)

					if not (root and root:IsA("BasePart") and type(attribute) == "number") then
						continue
					end

					local vector = flat(root.Position - sample) -- inferred equivalent call

					if v68 < vector.Magnitude or vector:Dot(v67) < -12 * magnitude then
						continue
					end

					local bodyState = model:GetAttribute("BodyState")

					if
						not (bodyState == nil or bodyState == "Animated")
						or v64 < (v37[attribute] or -1e999)
						or not (event == nil or event.by ~= attribute and event.poker ~= attribute or not (p - event.t < 0.3))
					then
						continue
					end

					if not (BallView.passThrough == nil or not BallView.passThrough(event, attribute, p, sample)) then
						continue
					end

					local v69 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call

					if v69.Magnitude > 40 then
						v69 = v69.Unit * 40
					end

					local v70, v71, v72, v73, _, relayed = ledBody(model, root, attribute, v69)

					if not relayed and sprinter(model) then -- inferred equivalent call
						continue
					end

					for i = 1, 18 do
						local v75 = (i - 1) * 0.04
						local v76 = i * 0.04

						if v65 and v65.tau <= v75 then
							break
						end

						local v77, v78 = wouldTake(
							model,
							attribute,
							v70 + v71 * v76,
							v71,
							v72 + v76,
							v73 + v71 * v76,
							sample + v67 * v75,
							sample + v67 * v76,
							v66,
							event,
							p + v76
						)

						if v77 then
							local tau = v75 + 0.04 * v78

							local v80 = v70 + v71 * tau
							local magnitude2 = v71.Magnitude
							local v81

							if magnitude2 > 2 then
								v81 = flat(v80 - drawnRoot(model, root)):Dot(v71 / magnitude2) / magnitude2 -- inferred equivalent call
							else
								v81 = 0
							end

							v65 = {
								id = attribute,
								tau = tau,
								gain = math.clamp(v81 - tau, 0, 0.4),
								relayed = relayed
							}
							break
						end
					end
				end
			end
		end

		if v65 and v65.gain > 0.03 then
			local shift2 = math.min(shift + v65.gain, 0.4)

			if v63 and v63.id == v65.id then
				v63.t = p + v65.tau
				v63.shift = shift2
				v63.seen = v64
			elseif shift < shift2 then
				if #v55 >= 400 then
					table.remove(v55, 1)
				end

				table.insert(v55, {
					t = v64,
					size = 0,
					from = "expect",
					to = "take",
					why = "-",
					by = v65.id,
					et = p + v65.tau,
					late = v65.gain,
					relay = v65.relayed
				})
				v17 = {
					id = v65.id,
					t = p + v65.tau,
					shift = shift2,
					at = v64,
					take = true,
					seen = v64
				}
			end
		elseif v63 and v64 - (v63.seen or v63.at) > 0.1 then
			v17 = nil
		end
	elseif v63 then
		v17 = nil
	end
end

local function placeAnswer(data2, p: number, p2: number)
	v56 = not v56 and "their word" or v56 .. "+their word"

	local v63 = v17

	if v63 and v63.id == data2.by then
		v17 = nil
	end

	local t2 = data2.t
	local v64 = math.min(math.max(data2.t, sim) + 0.3, p)
	local v65 = sim
	local v66 = math.clamp(sim, t2, (math.max(t2, v64)))

	if t2 < v64 and v23 then
		local v67 = probeFrom(data2, t2)
		local v68 = v21 + v24 * p2
		local v69 = 1e999

		for i = 0, 30 do
			local v70 = t2 + (v64 - t2) * i / 30
			v67:advance(v70)
			local magnitude = (v67:sample(v70) - v68).Magnitude

			if not (magnitude < v69 - 0.001) then
				continue
			end

			v66 = v70
			v69 = magnitude
		end
	end

	sim = math.max(v66, p - 0.4)
	shift = math.max(p - sim, 0)
	v15 = p
	v9:start(data2, sim)
	baseCheck = nil

	if data2.n == 0 then
		t = data2.t
	end

	heardOf(data2, false)
	return v65 - sim
end

local v63 = 0
local function pruneIds(p: number)
	if p - v63 < 30 then
		return
	end

	v63 = p
	local attributeSet = {}

	for _, v64 in CollectionService:GetTagged("MannequinCharacter") do
		local attribute = v64:GetAttribute(Rules.ATTR_CHARACTER_ID)

		if type(attribute) == "number" then
			attributeSet[attribute] = true
		end
	end

	for _, v64 in {
		v19,
		v28,
		v29,
		v37,
		v52,
		v51,
		v38,
		v42,
		v39,
		v40,
		v53
	} do
		for k in v64 do
			if not attributeSet[k] then
				v64[k] = nil
			end
		end
	end
end

local function step(dt: number)
	local v64 = ball
	local v65 = v7
	local v66 = v5

	if not (v64 and v65 and v66 and v9) then
		return
	end

	if dt <= 0 then
		return
	end

	local at = now() -- inferred equivalent call
	pruneIds(at)
	local params = BallPath.params(v64)
	local attribute = v64:GetAttribute(Rules.ATTR_POSSESSOR)
	local possessor = type(attribute) ~= "number" and 0 or attribute
	World.get()

	local v69 = source == "free" or source == "released" or source == "hold"
	local v70 = v17

	if v70 and (not v69 or at - v70.at > 1.5 or sim >= v70.t) then
		v17 = nil
		v70 = nil
	end

	if v70 then
		local v71 = math.max(v70.shift - shift, 0)
		local v72 = math.max(v70.t - sim, 0.001)
		local v73

		if v71 > 0 then
			local v74 = v72 / (v72 + v71)
			local _take = v70.take
			v73 = math.max(v74, 0.5)
		else
			v73 = 1
		end

		v16 += (v73 - v16) * math.min(1, dt / 0.06)
		shift = math.min(shift + (1 - v16) * dt, 0.4)
		v15 = at
	elseif v16 < 1 then
		v16 = math.min(1, v16 + (1 - v16) * math.min(1, dt / 0.06) + 0.001)
		shift = math.min(shift + (1 - v16) * dt, 0.4)
		v15 = at
	elseif shift > 0 then
		local v71 = math.clamp((at - v15) / 0.15, 0, 1)

		local v72 = not v45 and 0 or math.min(shift, wordLate()) -- inferred equivalent call
		shift = math.max(shift - v71 * 0.3 * math.sqrt((math.min(1, shift / 0.05))) * dt, v72)

		if shift < 0.0001 then
			shift = 0
		end
	end

	local v71 = sim
	local v72

	if v69 then
		v72 = math.max(sim, at - shift)
	else
		v72 = at - shift
	end

	sim = v72

	readEvents()

	local v73 = v32

	if v73 and v73.take and possessor == 0 and not v14 and v9:running() then
		local sample, v74 = v9:sample(sim)

		if contesting(sample, v74, v73.base, sim) then
			v73.untilT = at - 0.001
			v56 = not v56 and "contest" or v56 .. "+contest"
		end
	end

	local v74 = v32

	if v74 and v74.untilT < at then
		noteGuess(v74, "none")
		v32 = nil
		v37[v74.id] = at + 0.6

		if v74.take then
			v54 = { id = v74.id, t0 = v74.t0, at = at }
		end

		v56 = not v56 and "no word" or v56 .. "+no word"

		v47 = true

		if v74.base and v9:running() and possessor == 0 and not v12 then
			v71 -= startFresh(v74.base, at, dt)
			baseCheck = v74.baseCheck
		end
	end

	local v75 = v14

	if v75 and v3 < at - v75.at then
		dropPending() -- inferred equivalent call
		v75 = nil
	end

	if v75 or possessor == 0 then
		if v75 or not v12 or v12 ~= v48 then
			if not v75 and v12 then
				local ev = v12
				local v77

				if ev.n == 0 and v20 == nil then
					v77 = v9:running()

					if v77 then
						local t2 = ev.t

						if sim < t2 then
							v77 = ev.t - sim < 0.4
						else
							v77 = false
						end
					end
				else
					v77 = false
				end

				if v77 then
					v13 = ev
				else
					v12 = table.remove(values, 1)

					v71 -= startFresh(ev, at, dt)
				end
			end
		else
			local ev = v12
			v48 = nil
			v12 = table.remove(values, 1)
			v71 -= placeAnswer(ev, at, dt)
		end
	else
		if v32 then
			if
				v32.take
				and possessor == v32.id
				and not Rules.classic()
				and (not RunService:IsStudio() or workspace:GetAttribute("PredictedBlocksTest") ~= "old")
			then
				learnTakeWord(v32.id, at - v32.t0) -- inferred equivalent call
			end

			noteGuess(v32, "taken")
			v32 = nil
			v47 = true
		end

		local v76 = v54

		if
			v76
			and possessor == v76.id
			and at - v76.at < 0.6
			and not Rules.classic()
			and (not RunService:IsStudio() or workspace:GetAttribute("PredictedBlocksTest") ~= "old")
		then
			learnTakeWord(v76.id, at - v76.t0) -- inferred equivalent call
		end

		v54 = nil

		if v9:running() then
			v9:stop()
			v18 = nil
			baseCheck = nil
		end
	end

	local v76 = v32

	if v76 and v76.take and not v76.carried and v9:running() then
		local m = v76.m
		local mRoot = m and m:FindFirstChild("Root")

		if mRoot and mRoot:IsA("BasePart") then
			local sample = v9:sample(sim)
			local magnitude = flat(sample - drawnRoot(m, mRoot)).Magnitude -- inferred equivalent call

			if magnitude <= Rules.Pickup.BodyReach then
				v76.carried = true
				v76.rollTo = nil
				local vel = flat(mRoot.AssemblyLinearVelocity) -- inferred equivalent call

				if vel.Magnitude > 40 then
					vel = vel.Unit * 40
				end

				v76.ev = {
					seq = -2,
					t = sim,
					pos = sample,
					vel = vel,
					spin = rollingSpin(vel), -- inferred equivalent call
					kind = "guess",
					by = v76.id,
					pid = v76.ev.pid,
					n = 0
				}
				local ev = v76.ev
				v9:start(ev, sim)
				baseCheck = nil

				if ev.n == 0 then
					t = ev.t
				end
			elseif v76.rollTo and (sim > v76.rollTo + 0.1 or (v76.gapMin or 1e999) + 0.3 < magnitude) then
				v76.rollTo = nil
				v76.how = tostring(v76.how) .. "|"
				v76.ev = {
					seq = -2,
					t = sim,
					pos = sample,
					vel = Vector3.new(0, 0, 0),
					spin = Vector3.new(0, 0, 0),
					kind = "guess",
					by = v76.id,
					pid = v76.ev.pid,
					n = 0
				}
				local ev = v76.ev
				v9:start(ev, sim)
				baseCheck = nil

				if ev.n == 0 then
					t = ev.t
				end
			end

			v76.gapMin = math.min(v76.gapMin or magnitude, magnitude)
		end
	elseif v76 and v76.take and v76.carried and v9:running() and rollTakes() then -- inferred equivalent call
		local m = v76.m
		local mRoot = m and m:FindFirstChild("Root")

		if mRoot and mRoot:IsA("BasePart") then
			local sample, v77 = v9:sample(sim)
			local v78 = drawnRoot(m, mRoot) -- inferred equivalent call
			local v79 = flat(mRoot.AssemblyLinearVelocity) -- inferred equivalent call

			if v79.Magnitude > 40 then
				v79 = v79.Unit * 40
			end

			local off = v76.off

			if not off then
				off = flat(sample - v78) -- inferred equivalent call

				if off.Magnitude > Rules.Pickup.BodyReach then
					off = off.Unit * Rules.Pickup.BodyReach
				end

				v76.off = off
			end

			if v79.Magnitude > 4 then
				off = v79.Unit * 1.4
			end

			local vel = v79 + flat(v78 + off - sample) / 0.12 -- inferred equivalent call

			if vel.Magnitude > 60 then
				vel = vel.Unit * 40 * 1.5
			end

			if (flat(v77) - vel).Magnitude > 0.5 then -- inferred equivalent call
				v76.ev = {
					seq = -2,
					t = sim,
					pos = sample,
					vel = vel,
					spin = rollingSpin(vel), -- inferred equivalent call
					kind = "guess",
					by = v76.id,
					pid = v76.ev.pid,
					n = 0
				}
				local ev = v76.ev
				v9:start(ev, sim)
				baseCheck = nil

				if ev.n == 0 then
					t = ev.t
				end
			end
		end
	end

	if v9:running() then
		v9:advance(sim)
		checkDrift()
	end

	if v9:running() and (possessor == 0 or v75) and not (v8 or v18 and sim < v18.untilT) then
		lookForBodies(v71, sim, dt)
		expectTakes(sim)
	else
		v44 = nil
		v45 = false

		if v17 and v17.take then
			v17 = nil
		end
	end

	local v77 = nil

	local v78 = nil
	local v79, v80

	if BallView.heldAt and not v8 then
		v79, v80 = BallView.heldAt(possessor, at)
	end

	local to, v82, v83

	if v79 then
		to = "held"
		v82 = v80 or Vector3.new(0, 0, 0)
		v83 = Vector3.new(0, 0, 0)
		v30 = nil
	elseif v8 then
		to = "local"
		v79, v82 = BallPath.sample(v8, at, params)
		v83 = rollingSpin(v82) -- inferred equivalent call
		v30 = nil
	else
		local v84

		if v75 or possessor == 0 then
			if v9:running() then
				v30 = nil

				v84 = v18

				if v84 and sim < v84.untilT then
					v79, v82 = remoteSample(v84.seg, sim, params)
					v83 = rollingSpin(v82) -- inferred equivalent call
					to = "hold"
				else
					v18 = nil

					v79, v82, v83 = v9:sample(sim)
					to = v75 and "released" or "free"
				end
			else
				v30 = nil

				v79 = v64.Position
				v82 = v64.AssemblyLinearVelocity
				to = "server"
				v83 = Vector3.new(0, 0, 0)
			end
		elseif possessor == myId() then -- inferred equivalent call
			if v9:running() then
				v30 = nil

				v84 = v18

				if v84 and sim < v84.untilT then
					v79, v82 = remoteSample(v84.seg, sim, params)
					v83 = rollingSpin(v82) -- inferred equivalent call
					to = "hold"
				else
					v18 = nil

					v79, v82, v83 = v9:sample(sim)
					to = v75 and "released" or "free"
				end
			else
				v30 = nil

				v79 = v64.Position
				v82 = v64.AssemblyLinearVelocity
				to = "server"
				v83 = Vector3.new(0, 0, 0)
			end
		else
			local decoded = BallPath.decode(v64:GetAttribute(Rules.ATTR_PATH))

			watchDribbler(possessor)
			measureDelay(at, dt, decoded, params)

			if decoded then
				to = "remote"
				local v85 = v58
				local v86 = nil

				if v69 and (not v85 or v85.id ~= possessor or v85.pid ~= decoded.pid) then
					local t0 = decoded.t0
					v77 = decoded

					for _, v87 in data do
						if v87.pid == decoded.pid then
							t0 = math.min(t0, v87.t0)
						end
					end

					local v87 = v23
					local v88

					if v87 == nil then
						v88 = false
					else
						v88 = v87.Y - groundBallY(v87) < 0.6
					end

					if sim <= t0 then
						v86 = sim
						v57 = v88 and { pid = decoded.pid, vel = Vector3.new(v24.X, 0, v24.Z) } or nil
					else
						v57 = nil
					end
				else
					v77 = decoded
				end

				local v87, v88 = remoteClock(at, dt, possessor, decoded.pid, v86)
				local v89 = v20

				if v89 and (v89.seg.pid ~= decoded.pid or v89.seg.seq ~= decoded.seq) then
					v56 = not v56 and "their touch" or v56 .. "+their touch"

					if v89.seg.pid == decoded.pid and decoded.t0 < v87 then
						v47 = true
					end
				end

				local v90
				v79, v90 = remoteSample(decoded, v87, params)

				v82 = v90 * v88
				v83 = rollingSpin(v82) -- inferred equivalent call
				v78 = { seg = decoded, possessor = possessor }
			else
				v79 = v64.Position
				v82 = v64.AssemblyLinearVelocity
				v77 = decoded
				to = "server"
				v83 = Vector3.new(0, 0, 0)
			end
		end
	end

	v20 = v78
	local v84

	if v78 then
		v84 = at - remoteLate(v78.possessor, at) -- inferred equivalent call
	elseif to == "hold" or to == "free" or to == "released" then
		v84 = sim
	else
		v84 = at
	end

	v22 = v84

	local v85 = to == "free" or to == "released" or to == "hold"
	local adv

	if v85 and v69 then
		adv = math.max(sim - v71, 0)
	else
		adv = dt
	end

	local v87 = v23
	local v88 = false

	if v87 then
		local v89 = v79 - (v87 + v24 * adv)

		local v90 = t
		local v91

		if v90 and v85 then
			t = nil

			if to == "released" then
				v91 = math.clamp(sim - v90, adv, adv + 0.05)
			else
				v91 = adv
			end
		else
			v91 = adv
		end

		if (v82 - v24).Magnitude * v91 + 0.02 < v89.Magnitude then
			v25 -= v89
			local event = v9:event()
			local v92

			if source == "local" then
				if to == "remote" then
					v92 = true
				elseif to == "free" then
					if event then
						if event.by == 0 then
							v92 = false
						else
							v92 = event.by ~= myId() -- inferred equivalent call
						end
					else
						v92 = event
					end
				else
					v92 = false
				end
			else
				v92 = false
			end

			rate = v92 and 10 or v47 and 9 or 25

			if (v17 == nil or v17.take) and (not event or event.kind ~= "kick" or to == "hold") then
				rate = math.min(rate, (math.max(67.95704571147613 / v25.Magnitude, 4)))
			end

			if v25.Magnitude > 20 then
				if v85 and event and event.by ~= 0 then
					rate = math.max(rate, 8)
				else
					v88 = true
				end
			end

			if v47 and not v92 then
				v26 -= v82 - v24
			end

			if #v55 >= 400 then
				table.remove(v55, 1)
			end

			table.insert(v55, {
				t = at,
				size = v89.Magnitude,
				from = source,
				to = to,
				why = v56 or "-",
				kind = event and event.kind,
				by = event and event.by,
				rate = rate,
				speed = v82.Magnitude,
				seq = event and event.seq,
				et = event and event.t,
				sim = sim,
				shift = shift,
				adv = adv,
				dt = dt,
				offset = v25.Magnitude
			})
		end
	end

	v47 = false
	source = to
	v23 = v79
	v24 = v82
	v25, v26 = decay(v25, v26, rate, dt) -- inferred equivalent call

	if rate ~= 25 and v25.Magnitude < 0.2 and v26.Magnitude < 2 then
		rate = 25
	end

	if v25.Magnitude > 60 or v88 and v25.Magnitude > 20 then
		local event = v9:event()
		table.insert(v55, {
			t = at,
			size = v25.Magnitude,
			from = source,
			to = to,
			why = v56 or "-",
			kind = event and event.kind,
			by = event and event.by,
			snap = true,
			seq = event and event.seq,
			et = event and event.t,
			sim = sim,
			shift = shift,
			adv = adv,
			dt = dt,
			offset = v25.Magnitude
		})
		v25 = Vector3.new(0, 0, 0)
		v26 = Vector3.new(0, 0, 0)
	end

	v56 = nil
	v21 = v79 + v25
	local v89 = v25.Magnitude > 0.05
		and (source == "free" or source == "released" or source == "hold")
		and keepOut(v21, v79)

	if v89 then
		v25 = v89 - v79
		v21 = v89
	end

	local groundY = World.get().groundY

	if v25.Y < 0 and v21.Y < groundY then
		v25 = Vector3.new(v25.X, math.min(groundY - v79.Y, 0), v25.Z)
		v26 = Vector3.new(v26.X, math.max(v26.Y, 0), v26.Z)
		v21 = v79 + v25
	end

	local magnitude = v83.Magnitude

	if magnitude > 0.001 then
		v27 = CFrame.fromAxisAngle(v83 / magnitude, magnitude * adv) * v27
	end

	v65.CFrame = CFrame.new(v21) * v27 * v6
	v66.LocalTransparencyModifier = 1

	if v65:GetAttribute("Debug") then
		local event = v9:event()
		local v90 = v17
		local v91

		if v78 then
			v91 = remoteLate(v78.possessor, at) -- inferred equivalent call
		else
			v91 = 0
		end

		v65:SetAttribute(
			"State",
			string.format(
				"%s seq=%s shift=%.3f offset=%.2f expect=%s late=%.3f",
				source,
				not event and "-" or tostring(event.seq),
				shift,
				v25.Magnitude,
				not v90 and "-" or string.format("%d/%.2f/%.3f", v90.id, v90.t - sim, v90.shift),
				v91
			)
		)
	end

	if not v9:running() then
		World.idle(dt, v21, v82)
	end

	feedAnimators(at, dt, possessor, v77, params)
end

function BallView.getPosition()
	if v7 then
		return v21
	end

	return if ball then ball.Position else nil
end

function BallView.blendAhead(p: number)
	local v64 = math.exp(-rate * p)
	return (v25 + (v26 + v25 * rate) * p) * v64
end

function BallView.getSource()
	return source
end

function BallView.getBall()
	return ball
end

function BallView.freeState()
	if ball then
		return BallView.getPosition(), v24
	end

	return nil, Vector3.new(0, 0, 0)
end

function BallView.setLocal(p)
	because(p and "yours" or "not yours") -- inferred equivalent call
	v8 = p

	if p then
		v14 = nil
		v18 = nil
	end
end

function BallView.localRelease(pid: number, pos: Vector3, vel: Vector3, p: number, vector3: Vector3?, flag: boolean?, poker: number?, flag2: boolean?)
	local v64

	if (source == "free" or source == "released") and v9 ~= nil then
		v64 = v9:running()
	else
		v64 = false
	end

	local v65 = source == "remote"
	v56 = not v56 and "let go" or v56 .. "+let go"

	local v66 = v20

	if v65 and v66 then
		v38[v66.possessor] = p
	end

	v8 = nil
	v18 = nil
	v17 = nil

	if v32 then
		noteGuess(v32, "mine")
	end

	v32 = nil
	v48 = nil

	v12 = nil
	v13 = nil
	table.clear(values)

	if not v9 then
		return
	end

	local ev = {
		seq = -1,
		t = p,
		pos = pos,
		vel = vel,
		spin = vector3 or rollingSpin(vel), -- inferred equivalent call
		kind = "mine",
		by = myId(), -- inferred equivalent call
		pid = pid + 1,
		n = 0,
		poker = poker,
		kicked = flag2 == true or nil
	}

	if flag2 then
		v41 = ev
	end

	if poker then
		local v68 = math.clamp(BallView.lateFor(poker), 0, 0.4)
		v39[poker] = math.max(v39[poker] or -1e999, p + Rules.Pickup.KickLock + v68)

		v40[poker] = math.max(v40[poker] or -1e999, p + 0.25 + v68)
	end

	v14 = { ev = ev, pid = pid, at = now() } -- inferred equivalent call

	if v64 then
		sim = math.max(sim, p)
		shift = math.clamp(now() - sim, 0, 0.4) -- inferred equivalent call
	elseif v65 then
		shift = math.clamp(now() - p, 0, 0.4) -- inferred equivalent call
		v15 = now() -- inferred equivalent call
		sim = now() - shift -- inferred equivalent call
	else
		shift = 0
		sim = math.max(now(), p) -- inferred equivalent call
	end

	v9:start(ev, sim)
	baseCheck = nil

	if ev.n == 0 then
		t = ev.t
	end

	heardOf(ev, not (v64 or v65))

	if flag then
		v23 = nil
		t = nil
		v25 = Vector3.new(0, 0, 0)
		v26 = Vector3.new(0, 0, 0)
	end
end

function BallView.drawnTime()
	return v22
end

function BallView.freeSim()
	local v64 = v9

	if v64 and v64:running() and (source == "free" or source == "released") then
		return v64:state(), shift, v64:event(), v64:checkpoint()
	end

	return nil, 0, nil, nil
end

function BallView.freeSample(p: number)
	local v64 = v9

	if v64 then
		return v64:sample(p)
	end

	return Vector3.new(0, 0, 0), Vector3.new(0, 0, 0), Vector3.new(0, 0, 0)
end

function BallView.shiftWhen(p: number)
	local v64 = shift
	local v65 = sim
	local v66 = v15
	local v67 = now() -- inferred equivalent call

	for _ = 1, 480 do
		if p <= v65 or v64 <= 0 then
			break
		end

		v64 = math.max(
			v64 - math.clamp((v67 - v66) / 0.15, 0, 1) * 0.3 * math.sqrt((math.min(1, v64 / 0.05))) * (1 / 120),
			not v45 and 0 or math.min(v64, wordLate()) -- inferred equivalent call
		)
		v67 += 1 / 120
		v65 = v67 - v64
	end

	return v64
end

function BallView.expectStrike(id: number, p: number, value: number?)
	if not v9 or not v9:running() or source ~= "free" and source ~= "released" then
		return
	end

	local shift2 = math.clamp(BallView.lateFor(id) + (value or 0), 0, 0.4)

	if p <= sim or shift2 <= shift then
		return
	end

	v17 = { id = id, t = p, shift = shift2, at = now() } -- inferred equivalent call
end

function BallView.unexpectStrike(p: number)
	local v64 = v17

	if v64 and v64.id == p then
		v17 = nil
	end
end

function BallView.cancelRelease(p: number)
	if v14 and v14.pid == p then
		dropPending() -- inferred equivalent call
	end
end

function BallView.corrections()
	return v55
end

function BallView.guessing(): boolean
	return v32 ~= nil
end

function BallView.pendingPid()
	local v64 = v14
	return if v64 then v64.ev.pid else nil
end

BallView.groundBallY = groundBallY

function BallView.lateFor(p: number)
	if not v30 or v30.id ~= p then
		return v28[p] or 0.12
	end

	return remoteLate(p, now()) -- inferred equivalent call
end

function BallView.OnStart()
	World.drive()
	World.setDrawn(BallView.getPosition)
	v9 = World.runner()

	Observers.observeTag("SoccerBall", function(part)
		if not part:IsA("BasePart") then
			return nil
		end

		local ballMesh = part:WaitForChild("BallMesh", 10)

		if not (ballMesh and ballMesh:IsA("BasePart")) then
			warn("[BallView] the ball has no BallMesh; drawing the physical ball as it is")
			return nil
		end

		local ballView = ballMesh:Clone()

		for _, tag in ballView:GetTags() do
			ballView:RemoveTag(tag)
		end

		for _, child in ballView:GetChildren() do
			if not (child:IsA("JointInstance") or child:IsA("WeldConstraint") or child:IsA("Constraint") or child:IsA("Attachment")) then
				continue
			end

			child:Destroy()
		end

		ballView.Anchored = true
		ballView.CanCollide = false
		ballView.CanQuery = false
		ballView.CanTouch = false
		ballView.Massless = true
		ballView.Name = "BallView"
		ballView.CFrame = ballMesh.CFrame
		ballView.Parent = workspace
		ball = part
		v5 = ballMesh
		v7 = ballView
		v6 = part.CFrame:ToObjectSpace(ballMesh.CFrame)
		v27 = part.CFrame.Rotation
		v21 = part.Position
		v23 = nil
		v25 = Vector3.new(0, 0, 0)
		v26 = Vector3.new(0, 0, 0)
		v10 = nil
		sim = now() -- inferred equivalent call
		local connection = part:GetAttributeChangedSignal(Rules.ATTR_PATH):Connect(function()
			local decoded = BallPath.decode(part:GetAttribute(Rules.ATTR_PATH))

			if decoded then
				onPath(decoded)
			end
		end)
		return function()
			connection:Disconnect()
			ballView:Destroy()
			ballMesh.LocalTransparencyModifier = 0

			if ball == part then
				ball = nil
				v5 = nil
				v7 = nil
				v9:stop()
				v14 = nil
				v18 = nil
				baseCheck = nil
				v11 = nil
				v12 = nil
				table.clear(values)
			end
		end
	end)

	local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
	v = MannequinClient
	local bodyRelay = script.Parent:FindFirstChild("BodyRelay")

	if bodyRelay and bodyRelay:IsA("ModuleScript") then
		local success, result = pcall(require, bodyRelay)

		if not success then
			result = nil
		end

		v62 = result
	end

	task.spawn(function()
		local success, result = pcall(function()
			return Net:UnreliableRemoteEvent("DribbleBody")
		end)

		if success and result then
			result.OnClientEvent:Connect(function(pid, value, value2, value3)
				if
					type(pid) ~= "number"
					or type(value) ~= "number"
					or type(value2) ~= "number"
					or type(value3) ~= "number"
				then
					return
				end

				local v64 = v31

				if not v64 or v64.pid ~= pid then
					v64 = { pid = pid, pts = {} }
					v31 = v64
				end

				local pts = v64.pts

				local count = #pts

				while count >= 1 and value < pts[count].t do
					count -= 1
				end

				if count >= 1 and pts[count].t == value then
					return
				end

				table.insert(pts, count + 1, { t = value, pos = Vector3.new(value2, 0, value3) })

				while #pts > 2 and pts[#pts].t - pts[1].t > 1.5 do
					table.remove(pts, 1)
				end
			end)

			pcall(function()
				Net:RemoteEvent("DribbleBodyReady"):FireServer()
			end)
		end
	end)

	RunService:BindToRenderStep("BallView", Enum.RenderPriority.Input.Value + 3, step)
end

return BallView