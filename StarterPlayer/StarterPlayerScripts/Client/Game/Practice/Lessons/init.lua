local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Game = script:FindFirstAncestor("Game")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game2 = Shared:WaitForChild("Game")
local Net = require((Shared:WaitForChild("Net")))
local Lessons = require((Game2:WaitForChild("Lessons")))
local Placement = require((Game2:WaitForChild("Placement")))
local Prompt = require((Game:WaitForChild("Tutorial"):WaitForChild("Prompt")))
local Controls = require((script:WaitForChild("Controls")))
local Watch = require((script:WaitForChild("Watch")))
local Props = require((script:WaitForChild("Props")))
local Hud = require((script:WaitForChild("Hud")))
local Tab = require((script:WaitForChild("Tab")))
local GameCamera = require((Game:WaitForChild("GameCamera")))

local Lessons2 = {}
Lessons2.REP_WAIT = 1.1
Lessons2.MISS_WAIT = 1.7
Lessons2.RETRY_WAIT = 0.8
Lessons2.START_WAIT = 6
local v = nil
local v2 = nil
local v3 = nil
local menu = nil
local v4 = nil
local v5 = false

local function send(...)
	if v then
		v.send(Lessons.ACTION, ...)
	end
end

local function notice(p: string) -- 1 equivalent call inferred from this helper
	if v then
		v.notice(p, 4)
	end
end

local function groundAt(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(Placement.groundY, (Vector3.new(vector3.X, vector3.Y + 50, vector3.Z)))
	local x = vector3.X

	if not success or type(result) ~= "number" then
		result = vector3.Y
	end

	return (Vector3.new(x, result, vector3.Z))
end

local function playable(lesson, device: string)
	local result = {}

	for k, step in lesson.steps do
		if Controls.plays(step, device) then
			table.insert(result, k)
		end
	end

	return result
end

local function where(data)
	return {
		at = function(p: number, p2: number)
			return groundAt(Lessons.world(data.side, data.mouth, p, p2)) -- inferred equivalent call
		end,
		mouth = data.mouth,
		into = Vector3.new(-data.side, 0, 0),
		halfWidth = data.halfWidth,
		height = data.height
	}
end

local function faceView(data, step, p: number)
	local setup = step.setup

	if not setup then
		return
	end

	local v6 = nil

	if type(setup.me) == "table" then
		local v7

		if step.mirror == true then
			v7 = p % 2 == 0
		else
			v7 = false
		end

		local point, v8 = Lessons.point(setup.me, v7)
		v6 = Lessons.world(data.side, data.mouth, point, v8)
	elseif not (setup.keeper or setup.defend or setup.keeperDrill) or p ~= 1 then
		return
	end

	local gen = data.gen
	task.spawn(function()
		local lastTime = os.clock()

		while os.clock() - lastTime < 1.5 do
			task.wait()

			if v2 ~= data or data.gen ~= gen then
				break
			end

			local root = Watch.root()
			local v7 = false

			if root and v6 then
				local v8 = root.Position - v6
				v7 = Vector3.new(v8.X, 0, v8.Z).Magnitude < 3
			elseif root then
				v7 = os.clock() - lastTime >= 0.4
			end

			if root and v7 then
				task.wait(0.05)

				if type(setup.me) == "table" and setup.me.view == "goal" then
					pcall(GameCamera.face, data.mouth)
					break
				end

				local lookVector = root.CFrame.LookVector
				local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)

				if vector3.Magnitude > 0.001 then
					pcall(GameCamera.face, root.Position + vector3.Unit * 60)
				end

				break
			end
		end
	end)
end

local function ctx(p) -- 2 equivalent calls inferred from this helper
	return {
		ring = Props.ring,
		gate = Props.gate,
		gates = Props.gates,
		goalHeight = function()
			return p.height
		end
	}
end

local function showStep(data)
	local step = data.lesson.steps[data.step]

	if not step or menu and menu.isOpen() then
		return
	end

	local device = Controls.device()
	local v6 = playable(data.lesson, device)
	local index = table.find(v6, data.step) or 1
	Prompt.show(index, #v6, Controls.textFor(step.text, device), Controls.keysFor(step.keys or {}, device))
	Hud.reps(data.repsDone, step.reps or 1)
end

local function cleanup() -- 4 equivalent calls inferred from this helper
	v2 = nil
	Watch.active = false
	Props.clear()
	Prompt.hide()
	Hud.hide()
end

local fn

local function advance(state)
	local steps = state.lesson.steps
	local device = Controls.device()

	for i = state.step + 1, #steps do
		if Controls.plays(steps[i], device) then
			state.busy = true
			send("step", state.step + 1, 1)
			return
		end
	end

	fn(state)
end

local function nextAfter(id: string, decoded)
	for i = (Lessons.BY_ID[id] and Lessons.BY_ID[id].index or 0) + 1, #Lessons.LIST do
		local v6 = Lessons.LIST[i]

		if not decoded[v6.id] then
			return v6
		end
	end

	for _, v6 in Lessons.LIST do
		if not decoded[v6.id] and v6.id ~= id then
			return v6
		end
	end

	return nil
end

fn = function(data)
	local secs = os.clock() - data.started
	local device = Controls.device()
	send("done", data.id, secs, device)
	local decoded = Lessons.decode(LocalPlayer:GetAttribute(Lessons.ATTR_DONE))
	local best = decoded[data.id]
	decoded[data.id] = math.min(best or 1e999, (math.floor(secs + 0.5)))
	local count = 0
	local count2 = 0

	for _, v6 in Lessons.inGroup(data.lesson.group) do
		count += 1

		if decoded[v6.id] then
			count2 += 1
		end
	end

	local shorts = {}

	for _, v6 in playable(data.lesson, device) do
		table.insert(shorts, data.lesson.steps[v6].short)
	end

	local nextLesson = nextAfter(data.id, decoded)
	local nextMeta

	if nextLesson then
		nextMeta = Tab.meta(nextLesson, device)
	end

	cleanup() -- inferred equivalent call
	local id = data.id
	Hud.on("Next", function()
		Hud.hideComplete()

		if nextLesson then
			Lessons2.begin(nextLesson.id)
		end
	end)
	Hud.on("Replay", function()
		Hud.hideComplete()
		Lessons2.begin(id)
	end)
	Hud.on("All", function()
		Hud.hideComplete()

		if menu then
			menu.showTab("Lessons")
			menu.open(Controls.device() == "Gamepad")
		end
	end)
	Hud.complete({
		lesson = data.lesson,
		groupLabel = Lessons.groupLabel(data.lesson.group),
		secs = secs,
		best = best,
		steps = shorts,
		groupDone = count2,
		groupTotal = count,
		nextLesson = nextLesson,
		nextMeta = nextMeta,
		number = Tab.number(data.lesson)
	})
end

local function handle(state, data)
	if state.busy or v2 ~= state then
		return
	end

	local step = state.lesson.steps[state.step]
	local kind = step and step.judge and step.judge.kind

	local v6 = kind == "defend" or kind == "drill"
	local gen = state.gen
	local function again(duration: number, p: number) -- 3 equivalent calls inferred from this helper
		task.delay(duration, function()
			if v2 ~= state or state.gen ~= gen then
				return
			end

			if not v6 then
				send("rep", state.step, p)

				return
			end

			state.judge = Watch.judge(step.judge, ctx(state)) -- inferred equivalent call
			state.busy = false
		end)
	end

	if data.ok then
		state.busy = true
		state.repsDone += 1
		local reps = step.reps or 1
		Hud.reps(state.repsDone, reps)

		if not (state.repsDone < reps) then
			task.spawn(function()
				Prompt.done()

				if v2 == state and state.gen == gen then
					advance(state)
				end
			end)
			return
		end

		Prompt.nudge(reps - state.repsDone == 1 and "Nice! One more." or "Nice! Again.")
		again(Lessons2.REP_WAIT, state.rep + 1) -- inferred equivalent call
	elseif data.miss then
		state.busy = true
		Prompt.nudge(data.miss)
		again(Lessons2.MISS_WAIT, state.rep) -- inferred equivalent call
	elseif data.retry then
		state.busy = true
		again(Lessons2.RETRY_WAIT, state.rep) -- inferred equivalent call
	end
end

local function onServer(p: string, value, p2, value2, value3, _)
	if p == "started" then
		local lesson = Lessons.BY_ID[value]

		if not lesson then
			return
		end

		v3 = nil

		if v2 then
			cleanup() -- inferred equivalent call
		end

		Hud.hideComplete()
		local side = p2 ~= 1 and p2 ~= -1 and 1 or p2
		local mouth = Lessons.mouth(side)
		local v6 = {
			id = lesson.id,
			lesson = lesson,
			side = side,
			halfWidth = type(value2) ~= "number" and 0 or value2,
			height = type(value3) ~= "number" and 0 or value3,
			mouth = 0,
			step = 0,
			rep = 1,
			repsDone = 0,
			judge = nil,
			busy = true,
			gen = 0,
			started = 0
		}
		local mouth2

		if mouth then
			mouth2 = groundAt(mouth) -- inferred equivalent call
		else
			mouth2 = Vector3.new(0, 0, 0)
		end

		v6.mouth = mouth2

		v6.started = os.clock()
		v2 = v6

		Controls.install()
		Watch.install()
		Watch.active = true
		Watch.groundY = v2.mouth.Y
		Hud.show(lesson, Lessons.groupLabel(lesson.group))
		send("device", Controls.device())

		if menu then
			menu.showTab("Lessons")
		end
	elseif p == "ready" then
		local v6 = v2
		local step2 = tonumber(value)
		local rep = tonumber(p2)

		if not (v6 and step2 and rep) then
			return
		end

		local step = v6.lesson.steps[step2]

		if not step then
			return
		end

		if step2 ~= v6.step then
			v6.repsDone = 0
		end

		v6.step = step2
		v6.rep = rep
		v6.gen += 1

		if not Controls.plays(step, Controls.device()) then
			advance(v6)
			return
		end

		Props.draw(step, step.mirror == true and rep % 2 == 0, where(v6))
		v6.judge = Watch.judge(step.judge or {}, ctx(v6)) -- inferred equivalent call
		v6.busy = false
		showStep(v6)
		faceView(v6, step, rep)
	elseif p == "shot" then
		Watch.push("shot", {})
	elseif p == "goal" then
		local v6 = v2

		if v6 and value == v6.side then
			Watch.push("goal", {
				height = tonumber(p2) or 0,
				across = tonumber(value2) or 0,
				goalHeight = tonumber(value3) or v6.height
			})
		end
	elseif p == "note" then
		if type(value) == "string" then
			Prompt.nudge(value)
		end
	elseif p == "refused" then
		v3 = nil

		if v2 then
			cleanup() -- inferred equivalent call
		end

		if type(value) == "string" and v then
			v.notice(value, 4)
		end
	elseif p == "ended" and v2 and value ~= "restart" then
		cleanup() -- inferred equivalent call
	end
end

function Lessons2.begin(id: string)
	if not Lessons.BY_ID[id] then
		return
	end

	Hud.hideComplete()
	v3 = { id = id, at = os.clock() }
	send("start", id)
	task.delay(Lessons2.START_WAIT, function()
		if v3 and v3.id == id and os.clock() - v3.at >= Lessons2.START_WAIT - 0.1 then
			v3 = nil
			notice("That lesson didn't start. Try again in a moment.") -- inferred equivalent call
		end
	end)
end

function Lessons2.stop()
	send("stop")
end

function Lessons2.current()
	return if v2 then v2.id else nil
end

function Lessons2:mountTab()
	menu = self.menu
	self.runner = Lessons2
	v4 = Tab.mount(self)
	return v4
end

local flag = false
function Lessons2.start(p)
	if flag then
		return
	end

	flag = true
	v = p
	Controls.install()
	Hud.start(p.gui)
	Hud.on("End", function()
		Lessons2.stop()
	end)
	function Watch.on(p2)
		local v6 = v2
		local v7 = v6 and v6.judge and not v6.busy and v6.judge.event(p2)

		if v7 then
			handle(v6, v7)
		end
	end
	task.spawn(function()
		local success, result = pcall(function()
			return Net:RemoteEvent(Lessons.REMOTE)
		end)

		if success and result then
			result.OnClientEvent:Connect(function(...)
				local success2, result2 = pcall(onServer, ...)

				if not success2 then
					warn("[Lessons] " .. tostring(result2))
				end
			end)
		else
			warn("[Lessons] no lessons remote: " .. tostring(result))
		end
	end)
	RunService.Heartbeat:Connect(function(dt: number)
		local v6

		if menu == nil then
			v6 = false
		else
			v6 = menu.isOpen()
		end

		if v6 ~= v5 then
			v5 = v6
			Props.hideMark(v6)

			if v2 then
				if v6 then
					Prompt.hide()
				else
					showStep(v2)
				end
			end
		end

		local v7 = v2

		if not v7 or not v7.judge or v7.busy or v6 then
			return
		end

		local success, result = pcall(v7.judge.step, dt)

		if success then
			if result then
				handle(v7, result)
			end
		else
			warn("[Lessons] " .. tostring(result))
			v7.busy = true
		end

		local judge = v7.judge

		if judge and type(judge.progress) == "number" then
			Props.passed(judge.progress)
		end
	end)
	Controls.onDeviceChanged(function(p2: string)
		if v2 then
			send("device", p2)
			showStep(v2)
		end
	end)
end

return Lessons2