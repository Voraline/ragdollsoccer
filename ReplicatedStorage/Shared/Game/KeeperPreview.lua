local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local BallSim = require((Game:WaitForChild("BallSim")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local Kick = require((Game:WaitForChild("Kick")))
local AIGoalie = require((Game:WaitForChild("AIGoalie")))
local KeeperHands = require((Game:WaitForChild("KeeperHands")))

local KeeperPreview = {}

local v = { 8, 80, 2 }

local function flat(vector3: Vector3) -- 7 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function now() -- 1 equivalent call inferred from this helper
	return workspace:GetServerTimeNow()
end

local v2 = {}
local v3 = {}

local function rollLength(p: number, i: number)
	local v4 = World.get()
	local params = World.params()
	local flight = World.FLIGHT
	local v5 = { groundY = v4.groundY, frames = {}, bodies = {} }
	local vector3 = Vector3.new(0, v4.groundY + p, 0)
	local v6 = BallSim.fromEvent(flight, {
		t = 0,
		pos = vector3,
		vel = Vector3.new(i, KeeperHands.ROLL_DOWN, 0),
		spin = Vector3.new(0, 0, -i / params.radius),
		kind = "kick",
		n = 0
	}, v4.groundY)
	local step = BallSim.STEP

	for _ = 1, math.ceil(20 / step) do
		if BallSim.resting(v6, flight) then
			break
		end

		v6 = BallSim.step(flight, v6, step, params, v5, false, step * BallSim.BODY_EVERY, nil)
	end

	return v6.pos.X - vector3.X
end

local function heightKey(p: number) -- 2 equivalent calls inferred from this helper
	return math.max(math.floor(p / 0.05 + 0.5), 1) * 0.05
end

local function tableFor(p: number) -- 1 equivalent call inferred from this helper
	local v4 = heightKey(p) -- inferred equivalent call
	local v5 = v2[v4]

	if v5 or v3[v4] then
		return v5
	end

	v3[v4] = true
	task.spawn(function()
		local v6 = {}

		for i = v[1], v[2], v[3] do
			table.insert(v6, rollLength(v4, i))
			task.wait()
		end

		v2[v4] = v6
		v3[v4] = nil
	end)
	return nil
end

function KeeperPreview.warm(vector3: Vector3)
	local v4 = heightKey(math.max( -- inferred equivalent call
		(vector3 + AIGoalie.ballAt(AIGoalie.ROLL, AIGoalie.ROLL.release, World.params().radius)).Y - World.get().groundY,
		0.05
	))

	if not v2[v4] then
		if v3[v4] then
			return
		end

		v3[v4] = true
		task.spawn(function()
			local v5 = {}

			for i = v[1], v[2], v[3] do
				table.insert(v5, rollLength(v4, i))
				task.wait()
			end

			v2[v4] = v5
			v3[v4] = nil
		end)
	end
end

function KeeperPreview.rollTo(vector3: Vector3, vector3_2: Vector3, p: number)
	local v4 = World.get()
	local v5 = tableFor(vector3.Y - v4.groundY) -- inferred equivalent call

	if not v5 then
		return nil, nil
	end

	local v6 = flat(vector3_2 - vector3) -- inferred equivalent call
	local v7 = not (v6.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v6.Unit
	local v8 = v6.Magnitude + p
	local count = #v5
	local v9 = v[1]

	if v5[count] <= v8 then
		v9 = v[1] + (count - 1) * v[3]
	elseif v5[1] < v8 then
		for i = 1, count - 1 do
			if v8 <= v5[i + 1] then
				local v10 = (v8 - v5[i]) / math.max(v5[i + 1] - v5[i], 1e-6)
				v9 = v[1] + (i - 1 + v10) * v[3]
				break
			end
		end
	end

	local radius = World.params().radius
	return v7 * v9 + Vector3.new(0, KeeperHands.ROLL_DOWN, 0), Vector3.new(v7.Z, 0, -v7.X) * (v9 / radius)
end

function KeeperPreview.launch(p: string, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number)
	if p ~= "roll" then
		return KeeperHands.launch(p, vector3, vector3_2, vector3_3, p2)
	end

	local v4 = flat(vector3_2) + vector3_3 * p2 -- inferred equivalent call
	local dot = flat(v4 - vector3):Dot(vector3_3) -- inferred equivalent call
	local mostRolled = KeeperHands.mostRolled(vector3, vector3_3)

	if mostRolled then
		v4 = flat(vector3) + vector3_3 * math.clamp(dot, 0.1, (math.max(mostRolled, 0.1))) -- inferred equivalent call
	end

	return KeeperPreview.rollTo(vector3, v4, KeeperHands.ROLL_PAST)
end

local object = setmetatable({}, { __mode = "k" })

local function sendFrom(object2, p, data, pass, vector3: Vector3)
	local selected = Vector3.new(0, 0, 0)
	local v4

	if pass.kind == "roll" then
		v4, selected = KeeperPreview.rollTo(vector3, pass.to, data.RollPast)
	else
		v4 = p.solve(vector3, pass.to, pass.T, Vector3.new(0, 0, 0))
	end

	if not (v4 and p.intoGoal(object2.goal, vector3, v4)) then
		return v4, selected
	end

	if pass.kind == "roll" then
		local rollTo, v5 = KeeperPreview.rollTo(vector3, flat(vector3) + object2.out * data.PassMin, data.RollPast) -- inferred equivalent call
		return rollTo, v5
	end

	if pass.kind == "throw" then
		return
			p.solve(vector3, flat(vector3) + object2.out * data.PassMin, data.ThrowTime[1], Vector3.new(0, 0, 0)), -- inferred equivalent call
			selected
	end

	v4 = p.solve(vector3, flat(vector3) + object2.out * data.ClearRange[1], data.PuntTime[1], Vector3.new(0, 0, 0)) -- inferred equivalent call

	return v4, selected
end

function KeeperPreview.computer(object2, p, p2)
	local act = object2.act
	local pass = act and act.pass
	local mode = object2.mode
	local root = object2.root

	if mode == "hold" and root then
		KeeperPreview.warm(root.Position)
	end

	if not pass or typeof(pass.dir) ~= "Vector3" or not (root and root.Parent) then
		object[object2] = nil
		return nil, nil, nil
	end

	if mode == "punt" then
		if typeof(act.ball) == "Vector3" and typeof(act.vel) == "Vector3" then
			return act.ball, act.vel, Vector3.new(0, 0, 0)
		end

		return nil, nil, nil
	else
		if mode ~= "hold" and mode ~= "move" then
			object[object2] = nil
			return nil, nil, nil
		end

		local dir = pass.dir
		local v4 = World.get()
		local from

		if pass.kind == "punt" then
			if mode ~= "hold" then
				return nil, nil, nil
			end

			local position = root.Position
			local cframe = CFrame.lookAt(position, position + dir)
			local reach, v5 = Kick.Plan.reach(Kick.Families.Volley, AIGoalie.PUNT_H)
			from = AIGoalie.punt(cframe, v4.groundY, World.params().gravity, reach, v5)
		else
			local v5

			if pass.kind == "roll" then
				v5 = AIGoalie.ROLL
			else
				v5 = AIGoalie.THROW
			end

			local v6 = (mode ~= "move" or type(act.start) ~= "number") and 0
				or (now() - act.start) * (type(act.rate) ~= "number" and 1 or act.rate) -- inferred equivalent call

			local v7 = root.Position + dir * math.max(AIGoalie.travel(v5, v5.release) - AIGoalie.travel(v5, v6), 0)
			local v8 = object2:_outOfGoal(CFrame.lookAt(v7, v7 + dir) * AIGoalie.ballAt(v5, v5.release, World.params().radius))
			from = Vector3.new(v8.X, math.max(v8.Y, v4.groundY + 0.05), v8.Z)
		end

		local v5 = object[object2]

		if v5 and v5.pass == pass and (v5.from - from).Magnitude < 0.25 then
			return v5.from, v5.vel, v5.spin
		end

		local vel, v6 = sendFrom(object2, p, p2, pass, from)

		if not vel then
			return nil, nil, nil
		end

		object[object2] = {
			pass = pass,
			from = from,
			vel = vel,
			spin = v6 or Vector3.new(0, 0, 0)
		}
		return from, vel, v6 or Vector3.new(0, 0, 0)
	end
end

return KeeperPreview