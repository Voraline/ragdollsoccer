local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local BallSim = require((Game:WaitForChild("BallSim")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))

local AIGoalie = require((Game:WaitForChild("AIGoalie")))

local KeeperHands = require((Game:WaitForChild("KeeperHands")))
local Config = require((script.Parent:WaitForChild("Config")))

local Services = require((script.Parent:WaitForChild("Services")))

local v = nil

local keeperPassThrough = Game:FindFirstChild("KeeperPassThrough")

if keeperPassThrough and keeperPassThrough:IsA("ModuleScript") then
	local success, result = pcall(require, keeperPassThrough)

	if success and type(result) == "table" and type(result.near) == "function" then
		v = result
	end
end

local v2 = 0.12
local v3 = 10

local dribble = Game:FindFirstChild("Dribble")
local rules = dribble and dribble:FindFirstChild("Rules")

if rules and rules:IsA("ModuleScript") then
	local success, result = pcall(require, rules)
	local block

	if success and type(result) == "table" then
		block = result.Block
	end

	if type(block) == "table" and type(block.Time) == "number" and type(block.Range) == "number" then
		v2 = block.Time
		v3 = block.Range
	end
end

local Distribute = {}

local function flat(vector3: Vector3) -- 59 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function rootOf(instance) -- 5 equivalent calls inferred from this helper
	local root = instance:FindFirstChild("Root")
	return if root and root:IsA("BasePart") then root else nil
end

local function standing(instance): boolean -- 4 equivalent calls inferred from this helper
	local bodyState = instance:GetAttribute("BodyState")
	return bodyState == nil or bodyState == "Animated"
end

local function goneThrough(vector3: Vector3?, p) -- 2 equivalent calls inferred from this helper
	return vector3 ~= nil and v ~= nil and v.near(vector3, nil, p.Position, -2)
end

local function opponents(p: string, p2: number, vector3: Vector3?)
	local v4 = p2 + Config.SafeReact
	local result = {}

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not model:IsA("Model") then
			continue
		end

		local team = model:GetAttribute("Team")
		local root = rootOf(model) -- inferred equivalent call

		if not root or type(team) ~= "string" or team == p or goneThrough(vector3, root) then -- inferred equivalent call
			continue
		end

		local v5 = {
			at = flat(root.Position + root.AssemblyLinearVelocity * v4), -- inferred equivalent call
			late = v4 + (standing(model) and 0 or Config.SafeDown) -- inferred equivalent call
		}
		table.insert(result, v5)
	end

	return result
end

local function bodies(p: string, vector3: Vector3?)
	local result = {}

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model:IsA("Model") and (not model:GetAttribute("AIGoalie") or model:GetAttribute("Team") ~= p)) then
			continue
		end

		local root = rootOf(model) -- inferred equivalent call

		if not root or goneThrough(vector3, root) then -- inferred equivalent call
			continue
		end

		local v4 = {
			at = flat(root.Position), -- inferred equivalent call
			vel = flat(root.AssemblyLinearVelocity), -- inferred equivalent call
			high = 0
		}
		local high

		if standing(model) then -- inferred equivalent call
			high = Config.BlockHigh[1]
		else
			high = Config.BlockHigh[2]
		end

		v4.high = high
		table.insert(result, v4)
	end

	return result
end

local function firstThere(items, vector3: Vector3)
	local v4 = 1e999

	for _, item in items do
		local v5 = item.late + math.max(flat(vector3 - item.at).Magnitude - Config.RivalReach, 0) / Config.RivalSpeed -- inferred equivalent call

		if v5 < v4 then
			v4 = v5
		end
	end

	return v4
end

local function openness(vector3: Vector3, items)
	local openCap = Config.OpenCap

	for _, item in items do
		openCap = math.min(openCap, flat(item.at - vector3).Magnitude) -- inferred equivalent call
	end

	return openCap
end

local function mateAt(instance, vector3: Vector3, p: number) -- 1 equivalent call inferred from this helper
	local v4 = p + Config.MateReact
	return v4 + math.max(
		flat(vector3 - flat(instance.Position + instance.AssemblyLinearVelocity * v4)).Magnitude - Config.RivalReach, -- inferred equivalent call
		0
	) / Config.RivalSpeed
end

local function toPlay(p: number, p2: number)
	if Config.StandHigh < p2 then
		return p + Config.JumpSet
	end

	return p
end

local function onPitch(vector3: Vector3): boolean
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local fieldLines = field_Roblox and field_Roblox:FindFirstChild("FieldLines")

	if not (fieldLines and fieldLines:IsA("BasePart")) then
		return true
	end

	local pointToObjectSpace = fieldLines.CFrame:PointToObjectSpace(vector3)
	return math.abs(pointToObjectSpace.X) <= fieldLines.Size.X / 2 - Config.LineInset
		and math.abs(pointToObjectSpace.Z) <= fieldLines.Size.Z / 2 - Config.LineInset
end

local function toHalfway(vector3: Vector3, vector3_2: Vector3)
	local total = Vector3.new(0, 0, 0)
	local count = 0

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		total += part.Position
		count += 1
	end

	if count < 2 then
		return nil
	end

	return flat(total / count - vector3):Dot(vector3_2) -- inferred equivalent call
end

local v4 = BallSim.STEP * 4
local v5 = nil
local function rollProfile()
	if v5 then
		return v5
	end

	local v6 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local v7 = { groundY = v6.groundY, frames = {}, bodies = {} }
	local v8 = Config.RollSpeed[2]
	local vector3 = Vector3.new(0, v6.groundY + 0.05, 0)
	local v9 = {
		t = 0,
		pos = vector3,
		vel = Vector3.new(v8, Config.RollDown, 0),
		spin = Vector3.new(0, 0, -v8 / params.radius),
		kind = "kick",
		n = 0
	}
	local v10 = BallSim.fromEvent(flight, v9, v6.groundY)

	local step = BallSim.STEP
	local result = { 0 }

	for i = 1, math.ceil(20 / step) do
		v10 = BallSim.step(flight, v10, step, params, v7, false, step * BallSim.BODY_EVERY, nil)

		if i % 4 ~= 0 then
			continue
		end

		table.insert(result, v10.pos.X - vector3.X)

		if BallSim.resting(v10, flight) then
			break
		end
	end

	v5 = result
	return result
end

local function rollTimes(p: number, items)
	local v6 = rollProfile()
	local v7 = v6[#v6]
	local v8 = 1

	while v8 < #v6 and p <= v7 - v6[v8 + 1] do
		v8 += 1
	end

	local v9 = v6[v8]
	local v10 = v8
	local result = {}

	for _, item in items do
		while v10 < #v6 and v6[v10 + 1] - v9 < item do
			v10 += 1
		end

		local v11

		if v10 < #v6 then
			local v12 = v6[v10] - v9
			local v13 = v6[v10 + 1] - v9
			v11 = not (v12 < v13) and 0 or math.clamp((item - v12) / (v13 - v12), 0, 1)
		else
			v11 = 0
		end

		table.insert(result, (v10 - v8 + v11) * v4)
	end

	return result
end

local function release(p: string, vector3: Vector3, vector3_2: Vector3)
	local radius = World.params().radius

	if p == "roll" then
		return flat(vector3) + vector3_2 * 1.5, radius, AIGoalie.ROLL.release / Config.MovePace -- inferred equivalent call
	elseif p == "throw" then
		return flat(vector3) + vector3_2, Config.ThrowUp, AIGoalie.THROW.release / Config.MovePace -- inferred equivalent call
	end

	return flat(vector3) + vector3_2 * 2, AIGoalie.PUNT_H + radius, AIGoalie.PUNT_EXTEND + Config.PuntDrop -- inferred equivalent call
end

local function keptIn(p: string, vector3: Vector3, unit: Vector3, vector3_2: Vector3, p2: number)
	local v6 = release(p, vector3, unit)
	local v7

	if p == "roll" then
		v7 = KeeperHands.mostRolled(v6, unit)
	else
		v7 = KeeperHands.mostSent(v6, unit, p2)
	end

	if not v7 then
		return vector3_2
	end

	if not (flat(vector3_2 - v6):Dot(unit) <= v7) then -- inferred equivalent call
		if p == "roll" then
			return nil
		end

		return v6 + unit * v7
	end

	return vector3_2
end

local v6 = {}
local function onAfter(p: string, magnitude: number, p2: number)
	local v7 = math.floor(magnitude + 0.5)
	local v8 = math.floor(math.max(p2, 0.05) * 20 + 0.5) / 20
	local v9 = p .. ":" .. v7 .. ":" .. v8
	local v10 = v6[v9]

	if v10 then
		return v10
	end

	local v11 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local gravity = params.gravity
	local _, v12 = release(p, Vector3.new(0, 0, 0), Vector3.new(1, 0, 0))
	local vector3 = Vector3.new(0, v11.groundY - params.radius + v12, 0)
	local v13 = (v11.groundY - vector3.Y) / v8 + 0.5 * gravity * v8
	local v14 = { groundY = v11.groundY, frames = {}, bodies = {} }
	local step = BallSim.STEP
	local v15 = BallSim.fromEvent(flight, {
		t = 0,
		pos = vector3,
		vel = Vector3.new(v7 / v8, v13, 0),
		spin = Vector3.new(0, 0, 0),
		kind = "kick",
		n = 0
	}, v11.groundY)
	local x = nil

	for _ = 1, math.ceil((v8 + 15) / step) do
		local v16 = BallSim.step(flight, v15, step, params, v14, false, step * BallSim.BODY_EVERY, nil)

		if not x and v15.vel.Y < 0 and v16.vel.Y >= 0 then
			x = v16.pos.X
		end

		if BallSim.resting(v16, flight) then
			v15 = v16
			break
		end

		v15 = v16
	end

	local v16 = math.max(v15.pos.X - (x or v15.pos.X), 0)
	v6[v9] = v16
	return v16
end

local function wayOf(p: string, vector3: Vector3, vector3_2: Vector3, p2: number, vector3_3: Vector3)
	local params = World.params()
	local radius = params.radius
	local gravity = params.gravity
	local v7 = flat(vector3_2 - vector3) -- inferred equivalent call
	local v8 = not (v7.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v7.Unit
	local v9, v10, v11 = release(p, vector3, v8)
	local result = {}

	if p == "roll" then
		local dot = flat(vector3_3 - v9):Dot(v8) -- inferred equivalent call
		local total = 0
		local v12 = {}

		while total < dot do
			table.insert(v12, total)
			total += 2.5
		end

		table.insert(v12, (math.max(dot, 0)))
		local v13 = rollTimes(dot + Config.RollPast, v12)

		for i = 1, #v12 - 1 do
			table.insert(result, {
				t = v11 + v13[i],
				p = v9 + v8 * v12[i],
				h = radius,
				air = false
			})
		end

		return result, v11 + v13[#v12]
	else
		local v12 = flat(vector3_2 - v9) -- inferred equivalent call
		local v13 = (radius - v10) / p2 + 0.5 * gravity * p2
		local v14 = math.max(math.ceil(p2 / 0.05), 1)

		for i = 0, v14 - 1 do
			local v15 = p2 * i / v14
			table.insert(result, {
				t = v11 + v15,
				p = v9 + v12 * (i / v14),
				h = v10 + v13 * v15 - 0.5 * gravity * v15 * v15,
				air = true
			})
		end

		local dot = flat(vector3_3 - vector3_2):Dot(v8) -- inferred equivalent call

		if dot <= 0.5 then
			return result, v11 + p2
		end

		local v15 = math.max(Config.BounceOn * v12.Magnitude / p2, 5)
		local total = 0

		while total < dot do
			table.insert(result, {
				t = v11 + p2 + total / v15,
				p = vector3_2 + v8 * total,
				h = radius,
				air = false
			})
			total += 2.5
		end

		return result, v11 + p2 + dot / v15
	end
end

local function laneGap(list, p: number, items, p2: number, p3: number)
	local item = list[1]
	local minValue = 1e999

	if not item then
		return minValue
	end

	for _, item2 in list do
		if p2 < item2.t - item.t or p3 < flat(item2.p - item.p).Magnitude then -- inferred equivalent call
			break
		end

		for _, item3 in items do
			if not (item2.h <= item3.high) then
				continue
			end

			local vector = item3.vel * (p + item2.t)
			local vector2 = item2.p - item3.at
			local dot = vector:Dot(vector)
			local v7 = (vector2 - vector * (not (dot > 1e-6) and 0 or math.clamp(vector2:Dot(vector) / dot, 0, 1))).Magnitude

			if item2.h > Config.HeadHigh then
				v7 = v7 + Config.BlockClear - Config.HeadClear
			end

			minValue = math.min(minValue, v7)
		end
	end

	return minValue
end

local function awayFromGoal(data, p: string, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number, vector3_4: Vector3): boolean
	if not data then
		return true
	end

	local v7 = vector3_2.X * data.side

	if v7 <= 0.001 then
		return true
	end

	local v8 = release(p, vector3, vector3_2)
	local v9 = (data.lineX - v8.X) * data.side

	if v9 <= 0 or math.abs(v8.Z + vector3_2.Z * (v9 / v7) - data.z) < data.halfWidth + Config.MouthClear then
		return false
	end

	local v10

	if p == "roll" then
		v10 = flat(vector3_4 - v8):Dot(vector3_2) + Config.RollPast * Config.RestSlack -- inferred equivalent call
	else
		local vector = flat(vector3_3 - v8) -- inferred equivalent call
		v10 = vector:Dot(vector3_2) + onAfter(p, vector.Magnitude, p2) * Config.RestSlack
	end

	return v9 - v10 * v7 >= Config.LineKeep
end

local function getsPast(p: string, p2, p3: number, list): boolean
	if #list == 0 then
		return true
	end

	if
		p == "punt"
		and laneGap(p2, p3, list, v2 + Config.BlockRoom[1], v3 + Config.BlockRoom[2]) < Config.BlockClear
	then
		return false
	end

	return laneGap(p2, p3, list, 1e999, Config.FreeNear) >= Config.BlockClear
end

local function margin(p, list, vector3: Vector3, p2: number, instance, p3: number, p4: number)
	local item = list[1]
	local minValue = 1e999

	for _, item2 in list do
		if item2.h > Config.RivalHigh then
			continue
		end

		local v7, v8, p5, v9, v10, v11, v12, v13

		if item then
			if not (flat(item2.p - item.p).Magnitude < Config.FreeNear) then -- inferred equivalent call
				v7 = p3 + item2.t
				v8 = firstThere(p, item2.p)

				if item2.h > Config.StandHigh then
					v8 += Config.JumpSet
				end

				if instance then
					if item2.air then
						p5 = item2.p
						v9 = p3 + Config.MateReact
						v10 = instance.Position + instance.AssemblyLinearVelocity * v9
						v11 = p5 - flat(v10) -- inferred equivalent call
						v12 = v9 + math.max(flat(v11).Magnitude - Config.RivalReach, 0) / Config.RivalSpeed -- inferred equivalent call

						if item2.h > Config.StandHigh then
							v12 += Config.JumpSet
						end

						if v12 <= v7 and p4 <= v8 - v12 then
							return (math.min(minValue, v8 - v12))
						end
					else
						v13 = vector3 - item2.p

						if flat(v13).Magnitude <= Config.MateStep then -- inferred equivalent call
							p5 = item2.p
							v9 = p3 + Config.MateReact
							v10 = instance.Position + instance.AssemblyLinearVelocity * v9
							v11 = p5 - flat(v10) -- inferred equivalent call
							v12 = v9 + math.max(flat(v11).Magnitude - Config.RivalReach, 0) / Config.RivalSpeed -- inferred equivalent call

							if item2.h > Config.StandHigh then
								v12 += Config.JumpSet
							end

							if v12 <= v7 and p4 <= v8 - v12 then
								return (math.min(minValue, v8 - v12))
							end
						end
					end
				end

				minValue = math.min(minValue, v8 - v7)

				if instance and minValue < p4 then
					return minValue
				end
			end
		else
			v7 = p3 + item2.t
			v8 = firstThere(p, item2.p)

			if item2.h > Config.StandHigh then
				v8 += Config.JumpSet
			end

			if instance then
				if item2.air then
					p5 = item2.p
					v9 = p3 + Config.MateReact
					v10 = instance.Position + instance.AssemblyLinearVelocity * v9
					v11 = p5 - flat(v10) -- inferred equivalent call
					v12 = v9 + math.max(flat(v11).Magnitude - Config.RivalReach, 0) / Config.RivalSpeed -- inferred equivalent call

					if item2.h > Config.StandHigh then
						v12 += Config.JumpSet
					end

					if v12 <= v7 and p4 <= v8 - v12 then
						return (math.min(minValue, v8 - v12))
					end
				else
					v13 = vector3 - item2.p

					if flat(v13).Magnitude <= Config.MateStep then -- inferred equivalent call
						p5 = item2.p
						v9 = p3 + Config.MateReact
						v10 = instance.Position + instance.AssemblyLinearVelocity * v9
						v11 = p5 - flat(v10) -- inferred equivalent call
						v12 = v9 + math.max(flat(v11).Magnitude - Config.RivalReach, 0) / Config.RivalSpeed -- inferred equivalent call

						if item2.h > Config.StandHigh then
							v12 += Config.JumpSet
						end

						if v12 <= v7 and p4 <= v8 - v12 then
							return (math.min(minValue, v8 - v12))
						end
					end
				end
			end

			minValue = math.min(minValue, v8 - v7)

			if instance and minValue < p4 then
				return minValue
			end
		end
	end

	local v7 = firstThere(p, vector3)

	if not instance then
		return (math.min(minValue, v7 - (p3 + p2)))
	end

	return (math.min(minValue, v7 - mateAt(instance, vector3, p3))) -- inferred equivalent call
end

local function landing(kind: string, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number, short: boolean, lo: number)
	local vector = flat(vector3_3 - vector3) -- inferred equivalent call

	if kind == "throw" and short then
		return vector3_3 - vector.Unit * math.min(Config.ThrowShort, vector.Magnitude * 0.3), p
	end

	if kind ~= "punt" then
		return vector3_3, p
	end

	local dot = vector:Dot(vector3_2)
	local v7 = toHalfway(vector3, vector3_2)

	if v7 and v7 > 0 and v7 < dot then
		local v8 = flat(vector3) + vector * (v7 / dot) -- inferred equivalent call
		return v8, (math.clamp(flat(v8 - vector3).Magnitude / Config.PuntPace, lo, (math.max(lo, Config.PuntTime[2])))) -- inferred equivalent call
	end

	return vector3_3, p
end

local function timeFor(data, p: number) -- 4 equivalent calls inferred from this helper
	return (math.clamp(p / data.pace, data.lo, (math.max(data.lo, data.hi))))
end

local function waysFor(p: number)
	local v7 = p <= Config.RollRange and "roll" or p <= Config.ThrowRange and "throw" or "punt"
	local v8 = {}

	if p <= Config.RollRange then
		table.insert(v8, {
			kind = "roll",
			pace = Config.RollPace,
			lo = 0,
			hi = 1e999,
			usual = v7 == "roll",
			short = false
		})
	end

	if p <= Config.ThrowRange then
		local v9 = {
			kind = "throw",
			pace = Config.ThrowPace,
			lo = Config.ThrowTime[1],
			hi = Config.ThrowTime[2],
			usual = v7 == "throw",
			short = true
		}
		table.insert(v8, v9)

		if p <= Config.LobRange and Config.LobTime > timeFor(v9, p) then -- inferred equivalent call
			table.insert(v8, {
				kind = "throw",
				pace = 1e999,
				lo = Config.LobTime,
				hi = Config.LobTime,
				usual = false,
				short = false
			})
		end
	end

	if not (Config.PuntMin <= p) then
		return v8
	end

	local lo

	if v7 == "punt" then
		lo = Config.PuntTime[1]
	else
		lo = math.max(Config.PuntTime[1], Config.LobTime)
	end

	local v9 = {
		kind = "punt",
		pace = Config.PuntPace,
		lo = lo,
		hi = Config.PuntTime[2],
		usual = v7 == "punt",
		short = false
	}
	table.insert(v8, v9)

	if Config.PuntHigh > timeFor(v9, p) then -- inferred equivalent call
		table.insert(v8, {
			kind = "punt",
			pace = 1e999,
			lo = Config.PuntHigh,
			hi = Config.PuntHigh,
			usual = false,
			short = false
		})
	end

	return v8
end

local function wayAt(p, magnitude: number)
	for _, v7 in waysFor(magnitude) do
		if v7.kind == p.kind and (v7.pace == 1e999) == (p.pace == 1e999) then
			return v7
		end
	end

	return nil
end

local function ledTo(p, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2, turnTime: number)
	local v7 = flat(p.Position) -- inferred equivalent call

	if vector3.Magnitude > 0.5 then
		local v8 = v7

		for _ = 1, 4 do
			local magnitude = flat(v7 - vector3_2).Magnitude -- inferred equivalent call
			local v9 = wayAt(p2, magnitude)

			if not v9 or magnitude < 1 then
				break
			end

			local v10, v11 = landing(v9.kind, vector3_2, vector3_3, v7, timeFor(v9, magnitude), v9.short, v9.lo) -- inferred equivalent call
			local _, v12 = wayOf(v9.kind, vector3_2, v10, v11, v7)
			local v13 = vector3 * (turnTime + v12)

			if v13.Magnitude > Config.LeadMax then
				v13 = v13.Unit * Config.LeadMax
			end

			v7 = v8 + v13
		end
	end

	local magnitude = flat(v7 - vector3_2).Magnitude -- inferred equivalent call
	local v8 = wayAt(p2, magnitude)

	if v8 then
		return v7, v8, timeFor(v8, magnitude) -- inferred equivalent call
	end

	return v7, v8, 0
end

local function clearance(vector3: Vector3, vector3_2: Vector3, p, turnTime: number, p2, p3)
	local v7 = toHalfway(vector3, vector3_2)
	local v8 = -1e999
	local v9 = nil

	for _, v10 in { Config.ClearAngles, Config.ClearWide } do
		for _, v11 in v10 do
			for _, v12 in v11 == 0 and { 0 } or { v11, -v11 } do
				local unit = flat(CFrame.fromAxisAngle(Vector3.new(0, 1, 0), v12) * vector3_2).Unit -- inferred equivalent call

				for _, v13 in Config.ClearRange do
					if v7 and v7 > 0 and v7 < v13 * unit:Dot(vector3_2) then
						v13 = v7 / unit:Dot(vector3_2)
					end

					local v14 = math.clamp(v13 / Config.PuntPace, Config.PuntTime[1], Config.PuntTime[2])
					local v15 = keptIn("punt", vector3, unit, flat(vector3) + unit * v13, v14) -- inferred equivalent call
					local magnitude = flat(v15 - vector3).Magnitude -- inferred equivalent call

					if not (onPitch(v15) and awayFromGoal(p3, "punt", vector3, unit, v15, v14, v15)) then
						continue
					end

					local v16, v17 = wayOf("punt", vector3, v15, v14, v15)

					if not getsPast("punt", v16, turnTime, p2) then
						continue
					end

					local v18 = math.min(margin(p, v16, v15, v17, nil, turnTime, 0), 3) + Config.ClearUp * magnitude * unit:Dot(vector3_2)

					if not (v8 < v18) then
						continue
					end

					v8 = v18
					v9 = {
						kind = "punt",
						dir = unit,
						to = v15,
						T = v14,
						target = nil,
						recv = v15,
						forced = true
					}
				end
			end
		end

		if v9 then
			return v9
		end
	end

	return nil
end

local function escape(vector3: Vector3, dir: Vector3, p, turnTime: number, p2, p3)
	local v7 = -1e999
	local v8 = nil

	for i = -16, 16 do
		local v9 = Config.EscapeTurn * i / 16
		local unit = flat(CFrame.fromAxisAngle(Vector3.new(0, 1, 0), v9) * dir).Unit -- inferred equivalent call

		for _, v10 in { Config.StraightThrow, Config.StraightThrow * 0.6, Config.PassMin } do
			local v11 = flat(vector3) + unit * v10 -- inferred equivalent call

			if not onPitch(v11) then
				continue
			end

			local flag = false

			for _, v12 in {
				math.clamp(v10 / Config.ThrowPace, Config.ThrowTime[1], Config.ThrowTime[2]),
				Config.LobTime
			} do
				local v13 = keptIn("throw", vector3, unit, v11, v12)

				if not awayFromGoal(p3, "throw", vector3, unit, v13, v12, v13) then
					continue
				end

				flag = true
				local v14, v15 = wayOf("throw", vector3, v13, v12, v13)

				local v16 = laneGap(v14, turnTime, p2, 1e999, Config.FreeNear)
				local v17 = math.min(v16, Config.BlockClear) * 10 + math.clamp(
					v16 - Config.BlockClear,
					0,
					Config.BlockClear * 0.5
				) * 2 + math.min(margin(p, v14, v11, v15, nil, turnTime, 0), 3) - Config.EscapeBend * math.abs(v9) + Config.ClearUp * v10 * unit:Dot(dir)

				if not (v7 < v17) then
					continue
				end

				v7 = v17
				v8 = {
					kind = "throw",
					dir = unit,
					to = v13,
					T = v12,
					target = nil,
					recv = v13,
					forced = true
				}
			end

			if flag then
				break
			end
		end
	end

	if v8 then
		return v8
	end

	local passMin = Config.PassMin
	return {
		kind = "throw",
		dir = dir,
		to = flat(vector3) + dir * passMin, -- inferred equivalent call
		T = Config.ThrowTime[1],
		target = nil,
		recv = flat(vector3) + dir * passMin, -- inferred equivalent call
		forced = true
	}
end

function Distribute.mates(p, p2: string)
	local result = {}

	for _, v7 in Services.bodies() do
		if not (v7 ~= p and v7:GetAttribute("Team") == p2 and standing(v7)) then -- inferred equivalent call
			continue
		end

		table.insert(result, v7)
	end

	return result
end

function Distribute.pressed(p: string, vector3: Vector3): boolean
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not model:IsA("Model") then
			continue
		end

		local team = model:GetAttribute("Team")
		local root = rootOf(model) -- inferred equivalent call

		if
			root
			and type(team) == "string"
			and team ~= p
			and flat(root.Position - vector3).Magnitude < Config.PressRange -- inferred equivalent call
		then
			return true
		end
	end

	return false
end

function Distribute.choose(p, p2: string, vector3: Vector3, dir: Vector3, object, flag: boolean?, p3)
	local turnTime = Config.TurnTime
	local v7 = opponents(p2, turnTime, vector3)
	local v8 = bodies(p2, vector3)
	local v9 = -1e999
	local v10 = -1e999
	local v11 = nil
	local flag2 = false
	local v12 = nil

	for _, target in Distribute.mates(p, p2) do
		local root = rootOf(target) -- inferred equivalent call

		if not root then
			continue
		end

		local vector = flat(root.Position - vector3) -- inferred equivalent call
		local magnitude = vector.Magnitude

		if magnitude < Config.PassMin or vector:Dot(dir) < -Config.PassMin then
			continue
		end

		local v13 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
		flag2 = true

		for _, v14 in waysFor(magnitude) do
			local v15, v16, v17 = ledTo(root, v13, vector3, dir, v14, turnTime)

			if not v16 or flat(v15 - vector3).Magnitude < 1 then -- inferred equivalent call
				continue
			end

			local v18 = nil
			local v19 = { v15 }

			for _, v20 in v7 do
				if v18 and not (flat(v20.at - v15).Magnitude < flat(v18.at - v15).Magnitude) then -- inferred equivalent call
					continue
				end

				v18 = v20
			end

			local v20

			if v18 == nil then
				v20 = false
			else
				v20 = flat(v18.at - v15).Magnitude < Config.LeadNear -- inferred equivalent call
			end

			if v18 and v20 then
				local v21 = flat(v15 - v18.at) -- inferred equivalent call
				local vector2

				if v21.Magnitude > 0.001 then
					vector2 = v21.Unit
				else
					vector2 = dir
				end

				if v13.Magnitude > Config.RunLead and vector2:Dot(v13.Unit) < 0 then
					local unit = v13.Unit
					local v22 = vector2 - unit * vector2:Dot(unit)

					if v22.Magnitude > 0.2 then
						vector2 = v22.Unit
					else
						vector2 = unit
					end
				end

				for _, v22 in { 0, Config.SafeTurn, -Config.SafeTurn } do
					local v23 = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), v22) * vector2

					for _, v24 in Config.SafeLead do
						table.insert(v19, v15 + v23 * v24)
					end
				end
			end

			for k, recv in v19 do
				local vector2 = flat(recv - vector3) -- inferred equivalent call

				if vector2.Magnitude < Config.PassMin or vector2:Dot(dir) < -Config.PassMin or not onPitch(recv) then
					continue
				end

				local v21, v22 = landing(v16.kind, vector3, dir, recv, v17, v16.short, v16.lo)
				local to = keptIn(v16.kind, vector3, vector2.Unit, v21, v22)

				if not (to and awayFromGoal(p3, v16.kind, vector3, vector2.Unit, to, v22, recv)) then
					continue
				end

				local v23, v24 = wayOf(v16.kind, vector3, to, v22, recv)

				if not (getsPast(v16.kind, v23, turnTime, v8) and (k ~= 1 or not (v20 and firstThere(v7, recv) - (turnTime + v24) < Config.SafeMargin))) then
					continue
				end

				local v25 = margin(v7, v23, recv, v24, root, turnTime, Config.SafeMargin)
				local v26 = if k > 1 then recv else v15
				local v27 = openness(v26, v7) + Config.UpPitch * vector2:Dot(dir) + Config.SafeBonus * math.min(v25, 1) + (not v16.usual and 0 or Config.NativeBonus) - (not (k > 1) and 0 or Config.LeadCost) - Config.SlowCost * v24

				if v25 < Config.SafeMargin then
					if v9 < v27 then
						v12 = {
							kind = v16.kind,
							dir = vector2.Unit,
							to = to,
							T = v22,
							target = target,
							recv = recv,
							forced = true
						}
						v9 = v27
					end
				elseif v10 < v27 then
					v11 = {
						kind = v16.kind,
						dir = vector2.Unit,
						to = to,
						T = v22,
						target = target,
						recv = recv
					}
					v10 = v27
				end
			end
		end
	end

	if v11 then
		return v11
	end

	if flag2 then
		if flag then
			return clearance(vector3, dir, v7, turnTime, v8, p3) or v12 or escape(vector3, dir, v7, turnTime, v8, p3)
		end

		return nil
	else
		local number = object:NextNumber(-Config.StraightSpread, Config.StraightSpread)
		local unit = (CFrame.fromAxisAngle(Vector3.new(0, 1, 0), number) * dir).Unit
		local straightThrow = Config.StraightThrow
		local v13 = math.clamp(straightThrow / Config.ThrowPace, Config.ThrowTime[1], Config.ThrowTime[2])
		local v14 = {
			kind = "throw",
			dir = unit,
			to = keptIn("throw", vector3, unit, flat(vector3) + unit * straightThrow, v13), -- inferred equivalent call
			T = v13,
			target = nil
		}

		local v15 = wayOf("throw", vector3, v14.to, v14.T, v14.to)

		if
			(#v8 == 0 or laneGap(v15, turnTime, v8, 1e999, Config.FreeNear) >= Config.BlockClear)
			and awayFromGoal(p3, "throw", vector3, unit, v14.to, v14.T, v14.to)
		then
			return v14
		end

		return escape(vector3, dir, v7, turnTime, v8, p3)
	end
end

function Distribute.awayFromGoal(p, vector3: Vector3, data)
	return awayFromGoal(p, data.kind, vector3, data.dir, data.to, data.T, data.recv or data.to)
end

function Distribute.intoGoal(data, vector3: Vector3, vector3_2: Vector3): boolean
	if not data then
		return false
	end

	local v7 = flat(vector3_2) -- inferred equivalent call
	local v8 = v7.X * data.side
	local v9 = (data.lineX - vector3.X) * data.side

	if v8 <= 0.001 or v9 <= 0 then
		return false
	end

	return math.abs(vector3.Z + v7.Z * (v9 / v8) - data.z) < data.halfWidth + Config.MouthClear
end

function Distribute.stillSafe(p: string, vector3: Vector3, data): boolean
	local target = data.target
	local recv = data.recv
	local v7, v8 = wayOf(data.kind, vector3, data.to, data.T, recv or data.to)

	if not getsPast(data.kind, v7, 0, bodies(p, vector3)) then
		return false
	end

	if data.forced or not (target and recv) then
		return true
	end

	local root = rootOf(target) -- inferred equivalent call

	if root and target.Parent and standing(target) then -- inferred equivalent call
		local v9 = Config.SafeMargin * 0.5
		return v9 <= margin(opponents(p, 0, vector3), v7, recv, v8, root, 0, v9)
	end

	return false
end

function Distribute.solve(pos2: Vector3, vector3: Vector3, p: number, spin: Vector3)
	local v7 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local v8 = { groundY = v7.groundY, frames = {}, bodies = {} }
	local gravity = params.gravity
	local vector3_2 = Vector3.new(vector3.X, v7.groundY, vector3.Z)
	local vel = flat(vector3_2 - pos2) / p + Vector3.new(0, (vector3_2.Y - pos2.Y) / p + 0.5 * gravity * p, 0) -- inferred equivalent call
	local step = BallSim.STEP

	for _ = 1, Config.SolveRounds do
		local v9 = BallSim.fromEvent(flight, {
			t = 0,
			pos = pos2,
			vel = vel,
			spin = spin,
			kind = "kick",
			n = 0
		}, v7.groundY)
		local pos = nil

		for _ = 1, math.ceil((p + 1.5) / step) do
			local v10 = BallSim.step(flight, v9, step, params, v8, false, step * BallSim.BODY_EVERY, nil)

			if v9.vel.Y < 0 and v10.vel.Y >= 0 then
				pos = v10.pos
				break
			end

			if BallSim.resting(v10, flight) then
				pos = v10.pos
				break
			end

			v9 = v10
		end

		local v10 = flat(vector3_2 - (pos or v9.pos)) -- inferred equivalent call

		if v10.Magnitude < 0.3 then
			break
		end

		vel += v10 / p
	end

	return vel
end

function Distribute.solveRoll(pos: Vector3, vector3: Vector3)
	local v7 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local v8 = { groundY = v7.groundY, frames = {}, bodies = {} }
	local step = BallSim.STEP
	local v9 = flat(vector3 - pos) -- inferred equivalent call
	local v10 = not (v9.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v9.Unit
	local v11 = v9.Magnitude + Config.RollPast
	local function launch(p: number) -- 1 equivalent call inferred from this helper
		return v10 * p + Vector3.new(0, Config.RollDown, 0), Vector3.new(v10.Z, 0, -v10.X) * (p / params.radius)
	end

	local function reach(p: number)
		local vel, spin = launch(p) -- inferred equivalent call
		local v12 = BallSim.fromEvent(flight, {
			t = 0,
			pos = pos,
			vel = vel,
			spin = spin,
			kind = "kick",
			n = 0
		}, v7.groundY)

		for _ = 1, math.ceil(8 / step) do
			if BallSim.resting(v12, flight) then
				break
			end

			v12 = BallSim.step(flight, v12, step, params, v8, false, step * BallSim.BODY_EVERY, nil)
			local dot = flat(v12.pos - pos):Dot(v10) -- inferred equivalent call

			if v11 < dot then
				return dot
			end
		end

		return flat(v12.pos - pos):Dot(v10) -- inferred equivalent call
	end

	local v12 = Config.RollSpeed[1]
	local v13 = Config.RollSpeed[2]

	for _ = 1, 12 do
		local midpoint = (v12 + v13) / 2

		if reach(midpoint) < v11 then
			v12 = midpoint
		else
			v13 = midpoint
		end
	end

	return launch((v12 + v13) / 2)
end

return Distribute