local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Tutorial = require((Game:WaitForChild("Tutorial")))
local Placement = require(Game:WaitForChild("Placement"))
local MannequinRig = require(Game:WaitForChild("MannequinRig"))
local MannequinAnimation = require(Game:WaitForChild("MannequinAnimation"))
local parent = script.Parent
local GameCamera = require((parent:WaitForChild("GameCamera")))
local MannequinClient = require((parent:WaitForChild("MannequinClient")))
local KickUI = require((parent:WaitForChild("KickUI")))
local Button = require((parent:WaitForChild("UI"):WaitForChild("Button")))

local function piece(childName: string) -- 12 equivalent calls inferred from this helper
	local module = require((script:WaitForChild(childName)))
	return module
end

local Keys = piece("Keys") -- inferred equivalent call
local Prompt = piece("Prompt") -- inferred equivalent call
local Spotlight = piece("Spotlight") -- inferred equivalent call
local World = piece("World") -- inferred equivalent call
local Ball = piece("Ball") -- inferred equivalent call
local Dribble = piece("Dribble") -- inferred equivalent call
local Bots = piece("Bots") -- inferred equivalent call
local Kick = piece("Kick") -- inferred equivalent call
local Poke = piece("Poke") -- inferred equivalent call
local Controls = piece("Controls") -- inferred equivalent call
local Arrow = piece("Arrow") -- inferred equivalent call
local Hint = piece("Hint") -- inferred equivalent call
local tutorialTimer = parent:FindFirstChild("TutorialTimer")
local result

if tutorialTimer and tutorialTimer:IsA("ModuleScript") then
	local success
	success, result = pcall(require, tutorialTimer)

	if not success then
		result = nil
	end
else
	result = nil
end

local function timer(p: string, p2: string?) -- 11 equivalent calls inferred from this helper
	if result and result.mark then
		pcall(result.mark, p, p2)
	end
end

local LocalPlayer = Players.LocalPlayer
local Tuning = MannequinAnimation.Tuning

local Blue = MannequinRig.PRESETS.Blue
local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")

local vector2 = Vector2.new(12, 26)

local ButtonY = Enum.KeyCode.ButtonY

local v = { "HOLD", "Kick", "OR", "KickAlt" }

local v2 = {
	dribble = "Walk to the ball to begin dribbling",
	pass = "Hold, then let go to pass to your teammate",
	poke = "Get close and poke the ball off the opponent",
	chase = "Nice tackle! Sprint after the ball",
	chaseTouch = "Nice tackle! Push the stick all the way to sprint",
	sprintNudge = "Sprint to reach it faster",
	sprintNudgeTouch = "Push the stick right to the edge to run faster",
	shoot = "Hold, then let go to shoot into the goal",
	lobby = "Walk into the play zone to pick a team",
	PassMissed = "So close! Turn to your teammate and pass again",
	PokeMissed = "Get right up to the ball and poke again",
	ShotMissed = "Just wide! Point the view at the goal and shoot again",
	ShotSaved = "Hold longer for more power, then shoot again",
	WalkedIn = "Shoot it in from out here",
	skip = "SKIP TUTORIAL",
	skipAgain = "PRESS AGAIN TO SKIP"
}

local Tutorial2 = {}

local v3 = nil
local v4 = false
local count = 0

local function fn(_: boolean) end
local v5 = nil
local v6 = nil

local function flat(vector3: Vector3) -- 15 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function waitUntil(fn2, p: number?): boolean
	local v7

	if p then
		v7 = os.clock() + p
	else
		v7 = 1e999
	end

	while not fn2() do
		if v7 < os.clock() then
			return false
		end

		task.wait()
	end

	return true
end

local function try(p: string, callback) -- 7 equivalent calls inferred from this helper
	local success, result2 = pcall(callback)

	if not success then
		warn("[Tutorial] " .. p .. ": " .. tostring(result2))
	end
end

local function send(p: string, p2: string?) -- 10 equivalent calls inferred from this helper
	if v5 then
		v5:FireServer(p, p2)
	end
end

local function reach(state, p: string) -- 21 equivalent calls inferred from this helper
	if state.sent[p] then
		return
	end

	state.sent[p] = true
	send(p) -- inferred equivalent call
end

local function retry(_, p: string) -- 3 equivalent calls inferred from this helper
	send("Retry", p) -- inferred equivalent call
	Prompt.nudge(v2[p])
end

local v7 = nil
local function cover()
	local v8 = v7

	if v8 and v8.Parent and v8.Parent.Parent then
		return v8
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local tutorialFade = Instance.new("ScreenGui")
	tutorialFade.Name = "TutorialFade"
	tutorialFade.IgnoreGuiInset = true
	tutorialFade.ResetOnSpawn = false
	tutorialFade.ScreenInsets = Enum.ScreenInsets.None
	local gameUI = playerGui:FindFirstChild("GameUI")
	tutorialFade.DisplayOrder = (not (gameUI and gameUI:IsA("ScreenGui")) and 10 or gameUI.DisplayOrder) + 5
	local dark = Instance.new("Frame")
	dark.Name = "Dark"
	dark.Size = UDim2.fromScale(1, 1)
	dark.BackgroundColor3 = color
	dark.BackgroundTransparency = 1
	dark.BorderSizePixel = 0
	dark.Parent = tutorialFade
	tutorialFade.Parent = playerGui
	v7 = dark
	return dark
end

local function fade(flag: boolean, value: number?)
	local v8 = cover()
	local backgroundTransparency = flag and 0 or 1
	local v9 = value or 0.35

	if v9 > 0 and v8.BackgroundTransparency ~= backgroundTransparency then
		TweenService:Create(v8, TweenInfo.new(v9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			BackgroundTransparency = backgroundTransparency
		}):Play()
		task.wait(v9)
	end

	v8.BackgroundTransparency = backgroundTransparency
end

local v8 = nil
local function setting(p: string)
	if v8 == nil then
		local settings = parent:FindFirstChild("Settings")
		local success, result2 = pcall(function()
			if settings and settings:IsA("ModuleScript") then
				local module = require(settings)
				return module
			end

			return nil
		end)

		v8 = success and result2 or false
	end

	if not (v8 and v8.get) then
		return nil
	end

	local success, result2 = pcall(v8.get, p)
	return if success then result2 else nil
end

local function sensitivity() -- 1 equivalent call inferred from this helper
	local v9 = setting("Sensitivity")
	return if type(v9) == "number" and v9 > 0 then v9 else 1
end

local function turnView(instance, vector3: Vector3, flag: boolean, p: number)
	local currentCamera = workspace.CurrentCamera
	local cameraFocus = instance:FindFirstChild("CameraFocus") or instance:FindFirstChild("Root")

	if not (currentCamera and cameraFocus and cameraFocus:IsA("BasePart")) then
		return
	end

	local v9 = vector3 - cameraFocus.Position

	if flat(v9).Magnitude < 2 then -- inferred equivalent call
		return
	end

	local lookVector = currentCamera.CFrame.LookVector
	local v10 = sensitivity() * 0.0045 -- inferred equivalent call

	local v11 = (math.atan2(-v9.X, -v9.Z) - math.atan2(-lookVector.X, -lookVector.Z) + 3.141592653589793) % 6.283185307179586 - 3.141592653589793

	local v12 = not flag and 0
		or math.asin((math.clamp(v9.Unit.Y, -1, 1))) - math.asin((math.clamp(lookVector.Y, -1, 1)))

	GameCamera.turnBy(Vector2.new(-v11 * p / v10, -v12 * p / v10))
end

local function steerView(state, p: number)
	local aim = state.aim
	local v9 = nil
	local v10 = false
	local v11 = 7

	if aim and os.clock() < aim.untilT then
		v9 = aim.at()
		v10 = aim.pitch
		v11 = aim.ease
	else
		state.aim = nil

		if state.step == 2 and state.mate and (state.kick.charging or state.kick.armed) then
			v9 = state.mate.root.Position
		end
	end

	if v9 then
		turnView(state.model, v9, v10, v11 == 1e999 and 1 or 1 - math.exp(-v11 * p))
	end
end

local function dress(state)
	local colorsByPart = {}

	for _, part in state.model:GetDescendants() do
		if part:IsA("BasePart") then
			colorsByPart[part] = part.Color
		end
	end

	state.colors = colorsByPart

	for _, v9 in { "Kit", "Glove", "Boot" } do
		state.attrs[v9] = state.model:GetAttribute(v9 .. "Color")
	end

	MannequinRig.applyColors(state.model, { Kit = Blue.Kit, Glove = Blue.Glove, Boot = Blue.Boot })
end

local function undress(state)
	local colors = state.colors

	if not colors then
		return
	end

	state.colors = nil

	for k, color3 in colors do
		if k.Parent then
			k.Color = color3
		end
	end

	for k, attr in state.attrs do
		state.model:SetAttribute(k .. "Color", attr)
	end
end

local function put(state, model, vector3: Vector3, forward: Vector3)
	Placement.move(model, Placement.standCFrame(model, vector3, forward))
	local animator = MannequinClient.getAnimator(model)

	if animator then
		Placement.settle(animator)
	end

	if model == state.model then
		GameCamera.cut()
	end
end

local function inside(data, vector3: Vector3): boolean
	local walls = data.world.P.walls

	if not walls then
		return true
	end

	return vector3.X > walls.lo.X + 10
		and vector3.X < walls.hi.X - 10
		and vector3.Z > walls.lo.Z + 10
		and vector3.Z < walls.hi.Z - 10
end

local function mateBrain(data, mate)
	local v9 = flat(mate.root.Position) -- inferred equivalent call
	local v10 = flat(data.me.root.Position) - v9 -- inferred equivalent call
	local magnitude = v10.Magnitude
	local ball = data.ball
	local v11 = Vector3.new(0, 0, 0)
	local v12 = Tuning.Speed.Jog
	local v13

	if magnitude > 0.5 then
		v13 = v10.Unit
	end

	if mate:has() then
		v13 = nil
	elseif data.step == 2 and data.flags.passAt and ball.mode == "free" then
		local v14 = flat(ball.pos) -- inferred equivalent call
		local v15 = flat(ball.vel) -- inferred equivalent call
		local magnitude2 = v15.Magnitude

		if magnitude2 > 3 then
			local v16 = v15 / magnitude2
			local dot = (v9 - v14):Dot(v16)

			if dot > 0 then
				local v17 = v14 + v16 * dot - v9

				if v17.Magnitude > 1.5 and v17.Magnitude < 14 then
					v11 = v17.Unit
					v12 = Tuning.Speed.Sprint
				end
			end

			v13 = -v16
		else
			local v16 = v14 - v9

			if v16.Magnitude > 1.5 and v16.Magnitude < 25 then
				v11 = v16.Unit
				v13 = v16.Unit
			end
		end
	elseif data.step == 2 and not data.kick:busy() and not data.flags.passAt and magnitude > 0.5 then
		if magnitude > 36 then
			v11 = v10.Unit * math.clamp((magnitude - 36) / 6, 0.3, 1)
		elseif magnitude < 16 then
			v11 = -v10.Unit * math.clamp((16 - magnitude) / 6, 0.3, 1)
		end
	end

	local v14 = v11.Magnitude > 0 and not inside(data, v9 + v11.Unit * 3) and Vector3.new(0, 0, 0) or v11

	Bots.drive(mate.model, v14, v12, v13)
end

local function brains(state) -- 1 equivalent call inferred from this helper
	local mate = state.mate
	local opp = state.opp

	if mate and mate.model.Parent then
		mateBrain(state, mate)
	end

	if opp and opp.model.Parent then
		Bots.drive(opp.model, Vector3.new(0, 0, 0), Tuning.Speed.Jog, nil)
	end
end

local function stop(state, p: string) -- 3 equivalent calls inferred from this helper
	if state.leaving then
		return
	end

	warn("[Tutorial] stopped: " .. p)
	task.spawn(function()
		local v9 = LocalPlayer.Character == state.model and state.model.Parent ~= nil
		Tutorial2._leave(state, v9)
		Tutorial2._lobbyWay()
	end)
end

local function bind(state)
	local function guarded(p: string, fn2) -- 3 equivalent calls inferred from this helper
		return function(p2: number)
			if state.leaving then
				return
			end

			local success, result2 = pcall(fn2, p2)

			if not success then
				stop(state, p .. ": " .. tostring(result2)) -- inferred equivalent call
			end
		end
	end

	local function fn2(p)
		local now = os.clock()
		brains(state) -- inferred equivalent call
		state.poke:step()

		for _, v9 in Dribble.all() do
			v9:step(now, p)
		end
	end

	RunService:BindToRenderStep("TutorialMove", Enum.RenderPriority.Input.Value + 2, guarded("move", fn2)) -- inferred equivalent call

	local function fn3(p)
		state.kick:step(os.clock(), p)

		for _, v9 in Dribble.all() do
			v9:keepTurn()
		end
	end

	RunService:BindToRenderStep("TutorialKick", Enum.RenderPriority.Input.Value + 3, guarded("kick", fn3)) -- inferred equivalent call

	local function fn4(p)
		local now = os.clock()
		state.ball:update(p, now)
		World.draw()

		for _, v9 in Dribble.all() do
			v9:feed(now, p)
		end

		state.kick:meter()
		steerView(state, p)
	end

	RunService:BindToRenderStep("TutorialDraw", Enum.RenderPriority.Camera.Value - 2, guarded("draw", fn4)) -- inferred equivalent call

	state.bound = true
end

local function unbind(state)
	if not state.bound then
		return
	end

	state.bound = false

	for _, v9 in { "TutorialMove", "TutorialKick", "TutorialDraw" } do
		RunService:UnbindFromRenderStep(v9)
	end
end

local function regive(data) -- 3 equivalent calls inferred from this helper
	fade(true, 0.2)
	data.kick:cancel()
	data.me:give()
	data.flags.lost = nil
	fade(false, 0.2)
end

local function keepBall(data)
	local me = data.me
	local lost = data.flags.lost

	if me:has() then
		data.flags.lost = nil
		return
	end

	if not lost or lost.reason == "pass" or data.ball.mode == "path" then
		return
	end

	if not lost.told then
		lost.told = true
		send("Retry", "DribbleLost") -- inferred equivalent call
	end

	if os.clock() - lost.t > 3.5 then
		regive(data) -- inferred equivalent call
	end
end

local function setUp(state): boolean
	local world = World.build()

	if not world then
		return false
	end

	state.world = world
	local out = world.mouth.out
	local centre = world.centre
	function state.spot(p: number, p2: number)
		return centre + Vector3.new(out * p, 0, p2)
	end

	state.forward = Vector3.new(out, 0, 0)
	dress(state)

	local ball = Ball.new(world)
	state.ball = ball
	local me = Dribble.new(state.model, ball, { player = true, team = "Blue", mouth = world.mouth })
	state.me = me
	me.canTake = true
	function me.onTaken()
		state.flags.taken = os.clock()
	end
	function me.onLost(reason: string)
		state.flags.lost = { reason = reason, t = os.clock() }
	end

	local kick = Kick.new(me)
	state.kick = kick
	function kick.onCharge(p: string)
		if state.step == 2 and p == "Pass" then
			reach(state, "PassCharge") -- inferred equivalent call
		elseif state.step == 4 and p == "Shoot" then
			reach(state, "ShootCharge") -- inferred equivalent call
		end
	end
	function kick.onKick(p: string)
		if state.step == 2 and p == "Pass" then
			state.flags.passAt = os.clock()
			state.flags.passFrom = flat(state.root.Position) -- inferred equivalent call
			reach(state, "PassKicked") -- inferred equivalent call
		elseif state.step == 4 and p == "Shoot" then
			state.flags.shotAt = os.clock()
			reach(state, "ShootKicked") -- inferred equivalent call
		end
	end
	state.poke = Poke.new(me, function()
		return state.opp
	end)

	local controls = Controls.new()
	state.controls = controls
	controls:set({})
	function controls.onPress(p: string)
		kick:press(p)
	end
	function controls.onRelease()
		kick:release()
	end
	function controls.onPoke()
		if state.step == 3 and state.poke:press() then
			state.flags.pokedAt = os.clock()
			reach(state, "PokeTried") -- inferred equivalent call
		end
	end
	function controls.onTool(p: string)
		if state.step == 2 and p == "Shoot" then
			reach(state, "PassTool") -- inferred equivalent call
		elseif state.step == 4 and p == "Shoot" then
			reach(state, "ShootTool") -- inferred equivalent call
		end
	end
	ball:onGoal(function()
		if state.step == 4 and state.flags.shotAt then
			state.flags.goal = true
		end
	end)

	put(state, state.model, state.spot(-14, 6), state.forward)
	ball:place(state.spot(0, 0))

	local spot = state.spot(vector2.X, vector2.Y)
	local v9 = Bots.build("Teammate", "Blue", spot, state.spot(0, 0) - spot, world.folder, "TEAMMATE")
	state.mate = Dribble.new(v9, ball, { team = "Blue" })
	function state.mate.onTaken()
		state.flags.mateTook = os.clock()
	end
	bind(state)

	local spot2 = state.spot(200, 6)
	state.aim = {
		at = function()
			return spot2
		end,
		pitch = false,
		untilT = os.clock() + 0.3,
		ease = 1e999
	}
	waitUntil(function(): boolean
		return MannequinClient.getAnimator(v9) ~= nil
	end, 2)

	return true
end

local function stepDribble(state)
	state.step = 1
	Prompt.show(1, 4, "Walk to the ball to begin dribbling", { "Move" })
	Spotlight.show(state.ball.part)
	Hint.show(state.ball.part, { "Move" })
	reach(state, "DribblePrompt") -- inferred equivalent call
	state.me.canTake = true
	local v9 = true
	waitUntil(function()
		if not state.sent.DribbleMoved and flat(state.cm.MovingDirection).Magnitude > 0.1 then -- inferred equivalent call
			reach(state, "DribbleMoved") -- inferred equivalent call
		end

		local magnitude = flat(state.root.Position - state.ball.pos).Magnitude -- inferred equivalent call

		if v9 and magnitude < 7 then
			Hint.hide()
			v9 = false
		elseif not v9 and magnitude > 11 then
			Hint.show(state.ball.part, { "Move" })
			v9 = true
		end

		return state.me:has()
	end)

	Hint.hide()
	reach(state, "DribbleMoved") -- inferred equivalent call
	reach(state, "DribbleDone") -- inferred equivalent call
	state.flags.lost = nil
	Spotlight.hide()
	Prompt.done()
end

local function stepPass(state)
	state.step = 2
	local me = state.me
	local mate = state.mate
	local kick = state.kick
	local ball = state.ball
	function kick.assistTo()
		local position = mate.root.Position
		local v9 = flat(me.root.Position - position) -- inferred equivalent call
		local v10 = not (v9.Magnitude > 0.001) and Vector3.new(0, 0, 0) or v9.Unit * 1.2
		return Vector3.new(position.X, state.world.groundY, position.Z) + v10
	end

	state.controls:set({ Pass = true, Tools = true })
	Prompt.show(2, 4, "Hold, then let go to pass to your teammate", v)
	reach(state, "PassPrompt") -- inferred equivalent call

	if Keys.device() == "Keyboard" and state.controls.tool == "Shoot" then
		reach(state, "PassTool") -- inferred equivalent call
	end

	state.aim = {
		at = function()
			return mate.root.Position
		end,
		pitch = false,
		untilT = os.clock() + 1.5,
		ease = 7
	}
	Spotlight.show(mate.model)

	local head = mate.model:FindFirstChild("Head")
	local function overMate()
		local v9

		if head and head:IsA("BasePart") then
			v9 = head.Position
		else
			v9 = mate.root.Position + Vector3.new(0, 4, 0)
		end

		return v9 + Vector3.new(0, 2.5, 0)
	end

	local lastTime = os.clock()

	while true do
		state.flags.passAt = nil
		state.flags.mateTook = nil
		me.canTake = true
		mate.canTake = false
		Hint.show(overMate, v)

		waitUntil(function(): boolean
			if lastTime and (os.clock() - lastTime > 2.5 or kick.charging) then
				Spotlight.hide()
				lastTime = nil
			end

			if state.flags.passAt then
				return true
			end

			keepBall(state)
			return false
		end)

		Hint.hide()

		if lastTime then
			Spotlight.hide()
			lastTime = nil
		end

		me.canTake = false
		mate.canTake = true
		local passAt = state.flags.passAt
		local passFrom = state.flags.passFrom
		waitUntil(function(): boolean
			if mate:has() then
				return true
			end

			local now = os.clock()

			if now - passAt > 5 or ball.mode == "free" and now - passAt > 0.5 and ball:resting() then
				return true
			end

			local v9 = flat(mate.root.Position) - passFrom -- inferred equivalent call
			return v9.Magnitude > 1 and (flat(ball.pos) - flat(mate.root.Position)):Dot(v9.Unit) > 20 -- inferred equivalent call
		end)

		if mate:has() then
			break
		end

		retry(nil, "PassMissed") -- inferred equivalent call
		mate.canTake = false
		regive(state) -- inferred equivalent call
	end

	reach(state, "PassDone") -- inferred equivalent call
	kick.assistTo = nil
	state.controls:set({})
	Prompt.done()
end

local function stepPoke(state)
	fade(true)
	state.step = 3
	state.controls:set({})
	state.kick:cancel()

	local mate = state.mate
	state.mate = nil

	if mate then
		mate:destroy()
		mate.model:Destroy()
	end

	local spot = state.spot(5, 0)
	local v9 = Bots.build("Opponent", "Red", spot, -state.forward, state.world.folder, "OPPONENT")
	local opp = Dribble.new(v9, state.ball, { team = "Red" })
	state.opp = opp
	opp.canTake = false

	function opp.legGate(p)
		return p == state.me and state.poke:active(os.clock())
	end

	waitUntil(function(): boolean
		return MannequinClient.getAnimator(v9) ~= nil
	end, 2)

	state.me.canTake = false
	put(state, state.model, state.spot(-5, 3.5), state.forward)
	opp:give()
	local spot2 = state.spot(200, 3.5)
	state.aim = {
		at = function()
			return spot2
		end,
		pitch = false,
		untilT = os.clock() + 0.35 + 0.2,
		ease = 1e999
	}
	Prompt.show(3, 4, "Get close and poke the ball off the opponent", { "Poke" })
	task.wait(0.15)
	fade(false)
	state.aim = nil
	state.controls:set({ Poke = true })
	reach(state, "PokePrompt") -- inferred equivalent call
	Spotlight.show(state.ball.part)
	Hint.show(state.ball.part, { "Poke" }, "right")
	local now = os.clock()
	local v10 = nil
	waitUntil(function(): boolean
		local now2 = os.clock()

		if now then
			if now2 - now > 3 then
				Spotlight.hide()
				now = nil
			elseif flat(state.root.Position - state.ball.pos).Magnitude < 8 then -- inferred equivalent call
				Spotlight.hide()
				now = nil
			end
		end

		if not opp:has() then
			return true
		end

		local pokedAt = state.flags.pokedAt

		if pokedAt and pokedAt ~= v10 and now2 - pokedAt > 0.6 then
			v10 = pokedAt
			retry(nil, "PokeMissed") -- inferred equivalent call
		end

		return false
	end)

	Hint.hide()
	state.controls:set({})

	Spotlight.show(state.ball.part)
	state.me.canTake = true

	local function chaseKeys()
		if setting("AutoSprint") == true then
			return {}
		end

		if not (Keys.device() ~= "Gamepad" and setting("ToggleSprint") ~= true) then
			return { "Sprint" }
		end

		return { "HOLD", "Sprint" }
	end

	local v11 = nil
	local function chasePrompt()
		v11 = Keys.device()
		local v12 = (v11 == "Touch" or v11 == "Gamepad") and setting("AutoSprint") ~= true
		Prompt.show(
			3,
			4,
			v12 and "Nice tackle! Push the stick all the way to sprint" or "Nice tackle! Sprint after the ball",
			chaseKeys()
		)
	end

	v11 = Keys.device()
	local v12

	if v11 == "Touch" or v11 == "Gamepad" then
		v12 = setting("AutoSprint") ~= true
	else
		v12 = false
	end

	local show = Prompt.show
	local v13 = if v12 then v2.chaseTouch else v2.chase
	show(3, 4, v13, chaseKeys())

	local v14 = false
	local v15 = os.clock()
	local v16 = false
	local v17 = nil
	local v18 = false
	waitUntil(function()
		local now2 = os.clock()
		local v19 = flat(state.cm.MovingDirection).Magnitude > 0.1 -- inferred equivalent call

		if v19 then
			v15 = now2
		end

		if Keys.device() ~= v11 then
			v11 = Keys.device()
			local v20

			if v11 == "Touch" or v11 == "Gamepad" then
				v20 = setting("AutoSprint") ~= true
			else
				v20 = false
			end

			local show2 = Prompt.show
			local v21 = if v20 then v2.chaseTouch else v2.chase
			show2(3, 4, v21, chaseKeys())
		end

		local magnitude = flat(state.root.Position - state.ball.pos).Magnitude -- inferred equivalent call

		if v16 or not (v19 and state.cm.BaseMoveSpeed > Tuning.Speed.Jog + 0.5) then
			if v16 or not (v19 and magnitude > 15) then
				v17 = nil
			else
				v17 = v17 or now2

				if not v18 and now2 - v17 > 1.5 then
					v18 = true
					Prompt.nudge((v11 == "Touch" or v11 == "Gamepad") and "Push the stick right to the edge to run faster" or "Sprint to reach it faster")
				end
			end
		else
			v16 = true
		end

		if v14 and magnitude < 7 then
			Hint.hide()
			v14 = false
		elseif not v14 and magnitude > 11 then
			Hint.show(state.ball.part, chaseKeys)
			v14 = true
		end

		return state.me:has() or now2 - v15 > 5
	end, 20)

	Hint.hide()
	Spotlight.hide()

	if not state.me:has() then
		regive(state) -- inferred equivalent call
	end

	send("Sprint", v16 and "Sprinted" or "Jogged") -- inferred equivalent call
	reach(state, "PokeDone") -- inferred equivalent call
	state.flags.lost = nil
	Prompt.done()
end

local function goalPoint(state) -- 2 equivalent calls inferred from this helper
	local mouth = state.world.mouth
	return (Vector3.new(mouth.x, mouth.ground + (mouth.top - mouth.ground) * 0.4, mouth.z))
end

local function setShot(state)
	local mouth = state.world.mouth
	state.kick:cancel()
	put(state, state.model, Vector3.new(mouth.x - mouth.out * 34, state.world.groundTop, mouth.z), state.forward)
	state.me.canTake = true
	state.me:give()
	state.flags.shotAt = nil
	state.flags.goal = nil
	state.flags.lost = nil
	state.aim = {
		at = function()
			return goalPoint(state) -- inferred equivalent call
		end,
		pitch = true,
		untilT = os.clock() + 0.35 + 0.3,
		ease = 1e999
	}
end

local function stepShoot(state)
	fade(true)
	state.step = 4
	state.controls:set({})
	local opp = state.opp
	state.opp = nil

	if opp then
		opp:destroy()
		opp.model:Destroy()
	end

	setShot(state)
	Prompt.show(4, 4, "Hold, then let go to shoot into the goal", v)
	task.wait(0.15)
	fade(false)
	state.controls:set({ Shoot = true, Tools = true })
	reach(state, "ShootPrompt") -- inferred equivalent call

	if Keys.device() == "Keyboard" and state.controls.tool == "Shoot" then
		reach(state, "ShootTool") -- inferred equivalent call
	end

	local mouth = state.world.mouth
	Spotlight.show(function()
		return goalPoint(state), (mouth.top - mouth.ground) * 0.9 -- inferred equivalent call
	end)

	local function crossbar()
		return (Vector3.new(mouth.x, mouth.top, mouth.z))
	end

	local now = os.clock()

	while true do
		local v9 = nil
		Hint.show(crossbar, v)
		local v10 = true
		waitUntil(function(): boolean
			local now2 = os.clock()

			if now and (now2 - now > 2 or state.kick.charging) then
				Spotlight.hide()
				now = nil
			end

			if v10 and state.flags.shotAt then
				Hint.hide()
				v10 = false
			end

			if state.flags.goal then
				v9 = "Goal"
				return true
			end

			local lost = state.flags.lost

			if lost and lost.reason == "line" then
				v9 = "WalkedIn"
				return true
			end

			local shotAt = state.flags.shotAt
			local ball = state.ball

			if shotAt then
				local v11 = (ball.pos.X - mouth.x) * mouth.out

				if ball.R < v11 and not ball:inGoal(ball.pos) then
					v9 = "ShotMissed"
					return true
				end

				if now2 - shotAt > 4 or now2 - shotAt > 0.5 and ball:resting() then
					v9 = v11 > 0 and "ShotMissed" or "ShotSaved"
					return true
				end
			else
				keepBall(state)
			end

			return false
		end)

		Hint.hide()

		if v9 == "Goal" then
			break
		end

		retry(nil, v9) -- inferred equivalent call
		task.wait(1.2)

		if state.flags.goal then
			break
		end

		fade(true, 0.25)
		setShot(state)
		task.wait(0.1)
		fade(false, 0.25)
	end

	if now then
		Spotlight.hide()
	end

	reach(state, "ShootDone") -- inferred equivalent call
	state.controls:set({})

	Prompt.done()
end

local function tearDown(state, flag: boolean?)
	unbind(state)

	for _, conn in state.conns do
		conn:Disconnect()
	end

	table.clear(state.conns)

	for _, stop2 in state.stops do
		try("stop", stop2) -- inferred equivalent call
	end

	table.clear(state.stops)
	local success, result2 = pcall(function()
		if state.controls then
			state.controls:destroy()
		end
	end)

	if not success then
		warn("[Tutorial] " .. "controls" .. ": " .. tostring(result2))
	end

	local success2, result3 = pcall(function()
		if state.kick then
			state.kick:cancel()
		end

		KickUI.hideMeter()
	end)

	if not success2 then
		warn("[Tutorial] " .. "kick" .. ": " .. tostring(result3))
	end

	local success3, result4 = pcall(function()
		for _, v9 in table.clone(Dribble.all()) do
			v9:destroy()
		end

		for _, v9 in { state.mate, state.opp } do
			if v9 then
				v9.model:Destroy()
			end
		end

		state.mate = nil
		state.opp = nil
	end)

	if not success3 then
		warn("[Tutorial] " .. "players" .. ": " .. tostring(result4))
	end

	local success4, result5 = pcall(function()
		if state.ball then
			state.ball:destroy()
		end
	end)

	if not success4 then
		warn("[Tutorial] " .. "ball" .. ": " .. tostring(result5))
	end

	if not flag then
		try("world", World.destroy) -- inferred equivalent call
	end

	try("spotlight", Spotlight.destroy) -- inferred equivalent call
	try("hint", Hint.destroy) -- inferred equivalent call
	try("prompt", Prompt.hide) -- inferred equivalent call
	local success5, result6 = pcall(function()
		if state.skip then
			state.skip:Destroy()
		end
	end)

	if not success5 then
		warn("[Tutorial] " .. "skip" .. ": " .. tostring(result6))
	end

	if not flag then
		local success6, result7 = pcall(function()
			undress(state)
		end)

		if not success6 then
			warn("[Tutorial] " .. "kit" .. ": " .. tostring(result7))
		end
	end
end

local function backSpot(state)
	local lobby = workspace:FindFirstChild("Lobby")
	local floor = lobby and lobby:FindFirstChild("Floor")
	local queueZone = lobby and lobby:FindFirstChild("queueZone")
	local pelvisHeight = state.model:GetAttribute("PelvisHeight")

	if
		state.model:GetAttribute("Team") ~= nil
		or not floor
		or not floor:IsA("Model")
		or type(pelvisHeight) ~= "number"
	then
		return state.home
	end

	local boundingBox, v9 = floor:GetBoundingBox()
	local v10 = boundingBox.Position + Vector3.new(0, v9.Y / 2, 0)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { floor }
	local raycastResult = workspace:Raycast(v10 + Vector3.new(0, 3, 0), Vector3.new(0, -6 - v9.Y, 0), raycastParams)
	local x = v10.X
	local v11

	if raycastResult then
		v11 = raycastResult.Position.Y
	else
		v11 = v10.Y
	end

	local vector3 = Vector3.new(x, v11 + pelvisHeight, v10.Z)
	local v12

	if queueZone and queueZone:IsA("Model") then
		v12 = queueZone:GetBoundingBox().Position - vector3
	else
		v12 = state.home.LookVector
	end

	local vector3_2 = Vector3.new(v12.X, 0, v12.Z)

	if vector3_2.Magnitude < 0.001 then
		vector3_2 = Vector3.new(state.home.LookVector.X, 0, state.home.LookVector.Z)
	end

	if vector3_2.Magnitude > 0.001 then
		return (CFrame.lookAt(vector3, vector3 + vector3_2.Unit))
	end

	return (CFrame.new(vector3))
end

function Tutorial2:_leave(flag: boolean, flag2: boolean?)
	if self.leaving then
		return
	end

	self.leaving = true
	local thread = self.thread

	if thread and thread ~= coroutine.running() then
		pcall(task.cancel, thread)
	end

	fade(true)
	tearDown(self)

	if flag and LocalPlayer.Character == self.model and self.model.Parent then
		local success, result2 = pcall(function()
			local v9 = backSpot(self)
			pcall(function()
				LocalPlayer:RequestStreamAroundAsync(v9.Position, 5)
			end)
			Placement.move(self.model, v9)
			local animator = MannequinClient.getAnimator(self.model)

			if animator then
				Placement.settle(animator)
			end

			GameCamera.cut()
		end)

		if not success then
			warn("[Tutorial] " .. "back to the lobby" .. ": " .. tostring(result2))
		end
	end

	task.wait(0.5)
	send("Stop") -- inferred equivalent call

	if v3 == self then
		v3 = nil
	end

	if flag2 then
		return
	end

	local character = LocalPlayer.Character

	if flag and not v3 and character == self.model and character:GetAttribute("Team") == nil then
		Prompt.show(0, 4, "Walk into the play zone to pick a team", { "Move" })
		fn(true)
	end

	fade(false)
end

local function rootOf() -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if characterRoot and characterRoot:IsA("BasePart") then
		return characterRoot
	end

	return nil
end

local function inLobby(): boolean -- 6 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and character.Parent ~= nil and character:GetAttribute("Team") == nil
end

local function zoneBox(part)
	if part:IsA("BasePart") then
		return part.CFrame, part.Size
	end

	return part:GetBoundingBox()
end

local function onZone(part, p): boolean
	local cframe, v9

	if part:IsA("BasePart") then
		cframe = part.CFrame
		v9 = part.Size
	else
		cframe, v9 = part:GetBoundingBox()
	end

	local pointToObjectSpace = cframe:PointToObjectSpace(p.Position)
	local v10 = pointToObjectSpace.Y + v9.Y / 2
	return math.abs(pointToObjectSpace.X) <= v9.X / 2
		and math.abs(pointToObjectSpace.Z) <= v9.Z / 2
		and v10 > -2
		and v10 < 12
end

local function pickerOpen() -- 2 equivalent calls inferred from this helper
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local teamSelect = gameUI and gameUI:FindFirstChild("TeamSelect")
	return teamSelect ~= nil and teamSelect:IsA("GuiObject") and teamSelect.Visible
end

local function atPicker(queueZone) -- 1 equivalent call inferred from this helper
	if pickerOpen() then -- inferred equivalent call
		return true
	end

	local characterRoot = rootOf() -- inferred equivalent call
	return characterRoot ~= nil and onZone(queueZone, characterRoot)
end

function Tutorial2._lobbyWay()
	count += 1
	local v9 = count
	local lobby = workspace:FindFirstChild("Lobby")
	local queueZone = lobby and lobby:WaitForChild("queueZone", 10)

	if v9 == count and not v3 and queueZone and inLobby() then -- inferred equivalent call
		Arrow.show(queueZone, function()
			local characterRoot = rootOf() -- inferred equivalent call

			if characterRoot then
				return characterRoot.Position
			end

			return nil
		end)
		local cframe, size

		if queueZone:IsA("BasePart") then
			cframe = queueZone.CFrame
			size = queueZone.Size
		else
			cframe, size = queueZone:GetBoundingBox()
		end

		Spotlight.show({ cframe = cframe, size = size })
		Prompt.show(0, 4, "Walk into the play zone to pick a team", { "Move" })
		send("LobbyArrow") -- inferred equivalent call
		local character = LocalPlayer.Character
		local v10 = os.clock() + 1.4
		RunService:BindToRenderStep("TutorialLobbyView", Enum.RenderPriority.Camera.Value - 2, function(p: number)
			if v10 < os.clock() or v9 ~= count or LocalPlayer.Character ~= character then
				RunService:UnbindFromRenderStep("TutorialLobbyView")
				return
			end

			local part = queueZone
			local v11

			if part:IsA("BasePart") then
				v11 = part.CFrame
				local _size = part.Size
			else
				v11 = part:GetBoundingBox()
			end

			turnView(character, v11.Position, false, 1 - math.exp(p * -7))
		end)
		waitUntil(function()
			if v9 ~= count or v3 then
				return true
			end

			if not inLobby() then -- inferred equivalent call
				return true
			end

			if pickerOpen() then -- inferred equivalent call
				return true
			end

			local characterRoot = rootOf() -- inferred equivalent call
			return characterRoot ~= nil and onZone(queueZone, characterRoot)
		end)

		if v9 ~= count or v3 then
			return
		end

		if inLobby() and atPicker(queueZone) then -- inferred equivalent call
			send("LobbyPicker") -- inferred equivalent call
		end

		Arrow.hide()
		Spotlight.hide()
		Prompt.hide()
		fn(false)
	elseif v9 == count and not v3 then
		Arrow.hide()
		Spotlight.hide()
		Prompt.hide()
		fn(false)
	end
end

local v9 = nil
local function onboardingTest() -- 1 equivalent call inferred from this helper
	if v9 == nil then
		local onboarding = parent:FindFirstChild("Onboarding")
		local success, result2 = pcall(function()
			if onboarding and onboarding:IsA("ModuleScript") then
				local module = require(onboarding)
				return module
			end

			return nil
		end)

		v9 = success and result2 or false
	end

	return v9 or nil
end

local v10 = nil
local function botMatchModule() -- 2 equivalent calls inferred from this helper
	if v10 == nil then
		local botMatch = parent:FindFirstChild("BotMatch")
		local success, result2 = pcall(function()
			if botMatch and botMatch:IsA("ModuleScript") then
				local module = require(botMatch)
				return module
			end

			return nil
		end)

		v10 = success and result2 or false
	end

	return v10 or nil
end

function Tutorial2:_toBotMatch(): boolean
	local v11 = botMatchModule() -- inferred equivalent call

	if self.leaving or not v11 then
		return false
	end

	self.leaving = true
	local thread = self.thread

	if thread and thread ~= coroutine.running() then
		pcall(task.cancel, thread)
	end

	fade(true)
	tearDown(self, true)

	if v3 == self then
		v3 = nil
	end

	local v12 = false
	local success, result2 = pcall(function()
		v12 = v11.begin({
			lobbySpot = function()
				return backSpot(self)
			end,
			fade = fade,
			send = send,
			restore = function()
				undress(self)
			end
		})
	end)

	if not success then
		warn("[Tutorial] " .. "bot match" .. ": " .. tostring(result2))
	end

	if v12 then
		fade(false)
		return true
	end

	try("world", World.destroy) -- inferred equivalent call
	local success2, result3 = pcall(function()
		undress(self)
	end)

	if not success2 then
		warn("[Tutorial] " .. "kit" .. ": " .. tostring(result3))
	end

	if LocalPlayer.Character == self.model and self.model.Parent then
		local success3, result4 = pcall(function()
			local v13 = backSpot(self)
			pcall(function()
				LocalPlayer:RequestStreamAroundAsync(v13.Position, 5)
			end)
			Placement.move(self.model, v13)
			local animator = MannequinClient.getAnimator(self.model)

			if animator then
				Placement.settle(animator)
			end

			GameCamera.cut()
		end)

		if not success3 then
			warn("[Tutorial] " .. "back to the lobby" .. ": " .. tostring(result4))
		end
	end

	task.wait(0.5)
	send("Stop") -- inferred equivalent call
	return false
end

function Tutorial2._afterwards(p, flag: boolean?)
	local v11

	if p.replay then
		v11 = nil
	else
		v11 = onboardingTest() -- inferred equivalent call
	end

	local v12 = false
	local v13 = false

	if v11 then
		local success, result2 = pcall(function()
			v12 = v11.straightIn() == true
			v13 = v11.botMatch ~= nil and v11.botMatch() == true
			local v14

			if v13 and flag and v11.botSpec then
				v14 = v11.botSpec()
			end

			if v14 and v14.skipped == "Team" then
				v13 = false
				v12 = true
			end
		end)

		if not success then
			warn("[Tutorial] " .. "onboarding test" .. ": " .. tostring(result2))
		end
	end

	if v13 then
		local v14 = botMatchModule() -- inferred equivalent call

		if v14 and v14.available() then
			if Tutorial2._toBotMatch(p) then
				return
			end

			if inLobby() then -- inferred equivalent call
				Prompt.show(0, 4, "Walk into the play zone to pick a team", { "Move" })
				fn(true)
			end

			fade(false)
			Tutorial2._lobbyWay()
			return
		elseif v14 then
			local success, result2 = pcall(function()
				v14.tell("Fallback", "No pitch to copy")
			end)

			if not success then
				warn("[Tutorial] " .. "bot match" .. ": " .. tostring(result2))
			end
		end
	end

	if v12 then
		Tutorial2._leave(p, true, true)

		fn(true)
		local v14 = nil
		local success, result2 = pcall(function()
			v14 = v11.playNow()
		end)

		if not success then
			warn("[Tutorial] " .. "straight into the match" .. ": " .. tostring(result2))
		end

		fn(false)

		if v3 then
			return
		end

		if v14 then
			waitUntil(function(): boolean
				local character = LocalPlayer.Character
				return character ~= nil and MannequinClient.getAnimator(character) ~= nil
			end, 2)

			task.wait(0.2)
			GameCamera.cut()
			fade(false)
			local success2, result3 = pcall(function()
				v11.arrived(v14)
			end)

			if not success2 then
				warn("[Tutorial] " .. "arrived" .. ": " .. tostring(result3))
			end
		else
			if inLobby() then -- inferred equivalent call
				Prompt.show(0, 4, "Walk into the play zone to pick a team", { "Move" })
				fn(true)
			end

			fade(false)
			Tutorial2._lobbyWay()
		end
	else
		Tutorial2._leave(p, true)
		Tutorial2._lobbyWay()
	end
end

local v11 = { "Emotes", "Shop" }
local v12 = nil
local function putIconsAway(list)
	if v12 == nil then
		local topbarPlus = parent.Parent and parent.Parent:FindFirstChild("TopbarPlus")
		local success, result2 = pcall(function()
			return require(topbarPlus)
		end)

		v12 = success and result2 or false
	end

	for _, v13 in v11 do
		local v14 = v12 and v12.getIcon(v13)

		if not (v14 and v14.isEnabled ~= false) then
			continue
		end

		if v14.isSelected then
			v14:deselect()
		end

		v14:setEnabled(false)
		table.insert(list, function()
			v14:setEnabled(true)
		end)
	end
end
local function putAway(state)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local coins = gameUI and gameUI:FindFirstChild("Coins")

	if coins and coins:IsA("GuiObject") and coins.Visible then
		coins.Visible = false
		table.insert(state.stops, function()
			coins.Visible = true
		end)
	end

	putIconsAway(state.stops)
end

local v13 = nil
fn = function(flag: boolean)
	if flag == (v13 ~= nil) then
		return
	end

	if flag then
		local v14 = {}
		v13 = v14
		LocalPlayer:SetAttribute("QuietLobby", true)
		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
		local controls = gameUI and gameUI:FindFirstChild("Controls")

		if controls and controls:IsA("GuiObject") and controls.Visible then
			controls.Visible = false
			table.insert(v14, function()
				controls.Visible = true
			end)
		end

		local success, result2 = pcall(function()
			putIconsAway(v14)
		end)

		if not success then
			warn("[Tutorial] " .. "lobby UI away" .. ": " .. tostring(result2))
		end
	else
		local v14 = v13
		v13 = nil
		LocalPlayer:SetAttribute("QuietLobby", nil)

		for _, v15 in v14 do
			try("lobby UI back", v15) -- inferred equivalent call
		end
	end
end

local function skipButton(state)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local tutorial = gameUI and gameUI:FindFirstChild("Tutorial")
	local sampleButton = gameUI and gameUI:FindFirstChild("SampleButton")

	if not (tutorial and sampleButton and sampleButton:IsA("GuiButton")) then
		warn("[Tutorial] no GameUI.SampleButton to make the skip button from")
		return
	end

	local skip = sampleButton:Clone()

	for _, luaSourceContainer in skip:GetDescendants() do
		if luaSourceContainer:IsA("LuaSourceContainer") then
			luaSourceContainer:Destroy()
		end
	end

	skip.Name = "Skip"
	skip.AnchorPoint = Vector2.new(1, 0)
	skip.Position = UDim2.fromScale(1, 1.08)
	skip.Size = UDim2.fromScale(0.3, 0.3)
	skip.Visible = true
	local uiAspectRatioConstraint = skip:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		uiAspectRatioConstraint.AspectRatio = 3.6
	end

	local fill = skip:FindFirstChild("Fill")

	if fill and fill:IsA("GuiObject") then
		fill.BackgroundColor3 = color
	end

	local content = fill and fill:FindFirstChild("Content")
	local label = content and content:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = "SKIP TUTORIAL"
		label.TextColor3 = color2
		label.Size = UDim2.fromScale(0.72, 0.46)
		state.skipLabel = label
	end

	local icon = content and content:FindFirstChild("Icon")

	if icon and icon:IsA("ImageLabel") then
		icon.Image = Keys.glyph(ButtonY.Name)
		icon.ImageColor3 = color2
		icon.Size = UDim2.fromScale(0.13, 0.62)
		local function showIcon() -- 1 equivalent call inferred from this helper
			icon.Visible = Keys.device() == "Gamepad" and icon.Image ~= ""
		end

		showIcon() -- inferred equivalent call
		table.insert(state.stops, Keys.onDeviceChanged(showIcon))
	end

	for _, guiObject in skip:GetDescendants() do
		if guiObject:IsA("GuiObject") then
			guiObject.ZIndex = 6
		end
	end

	skip.ZIndex = 6
	skip.Parent = tutorial
	state.skip = skip

	local function press()
		if state.leaving or not state.started then
			return
		end

		local now = os.clock()

		if state.skipAsked and now - state.skipAsked < 3 then
			state.skipAsked = nil
			task.spawn(function()
				send("Skipped") -- inferred equivalent call
				Tutorial2._afterwards(state, true)
			end)
		else
			state.skipAsked = now

			if state.skipLabel then
				state.skipLabel.Text = "PRESS AGAIN TO SKIP"
			end

			task.delay(3, function()
				if state.skipAsked == now then
					state.skipAsked = nil

					if state.skipLabel then
						state.skipLabel.Text = "SKIP TUTORIAL"
					end
				end
			end)
		end
	end
	table.insert(state.stops, Button.bind(skip, { onActivated = press }))
	table.insert(state.conns, UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == ButtonY then
			press()
		end
	end))
end

local function main(state)
	fade(true)
	Arrow.hide()
	Spotlight.hide()
	Prompt.hide()
	send("Start") -- inferred equivalent call

	if waitUntil(function(): boolean
		return LocalPlayer:GetAttribute("InTutorial") == true
	end, 3) and not state.replay then
		timer("Confirmed") -- inferred equivalent call
	end

	task.wait(0.2)

	if not setUp(state) then
		error("the tutorial's pitch isn't there")
	end

	if not state.replay then
		timer("World") -- inferred equivalent call
	end

	table.insert(state.conns, RunService.Heartbeat:Connect(function()
		if state.leaving then
			return
		end

		if LocalPlayer.Character == state.model and state.model.Parent then
			if (state.root.Position - state.world.centre).Magnitude > 600 then
				stop(state, "the body was moved off the tutorial's pitch") -- inferred equivalent call
			end
		else
			stop(state, "the body changed") -- inferred equivalent call
		end
	end))
	skipButton(state)
	local success, result2 = pcall(function()
		putAway(state)
	end)

	if not success then
		warn("[Tutorial] " .. "put away" .. ": " .. tostring(result2))
	end

	task.wait(0.2)
	reach(state, "Loaded") -- inferred equivalent call

	if not state.replay then
		timer("Shown") -- inferred equivalent call
	end

	state.started = true

	Prompt.show(1, 4, "Walk to the ball to begin dribbling", { "Move" })
	fade(false)
	stepDribble(state)
	stepPass(state)
	stepPoke(state)
	stepShoot(state)
	reach(state, "Finished") -- inferred equivalent call
	Tutorial2._afterwards(state)
end

local function play(replay: boolean)
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local controllerManager = character and character:FindFirstChildOfClass("ControllerManager")

	if v3 or not (character and characterRoot and characterRoot:IsA("BasePart") and controllerManager) then
		if not (v3 or replay) then
			timer("GiveUp", "Controller") -- inferred equivalent call
		end
	else
		count += 1
		local v14 = {
			replay = replay,
			thread = nil,
			model = character,
			root = characterRoot,
			cm = controllerManager,
			home = characterRoot.CFrame,
			colors = nil,
			attrs = {},
			world = nil,
			ball = nil,
			me = nil,
			kick = nil,
			poke = nil,
			controls = nil,
			mate = nil,
			opp = nil,
			spot = function(_: number, _: number)
				return Vector3.new(0, 0, 0)
			end,
			forward = Vector3.new(1, 0, 0),
			step = 0,
			sent = {},
			flags = {},
			aim = nil,
			skip = nil,
			skipLabel = nil,
			skipAsked = nil,
			conns = {},
			stops = {},
			bound = false,
			started = false,
			leaving = false
		}

		v3 = v14
		local thread = coroutine.create(function()
			local success, result2 = xpcall(main, debug.traceback, v14)

			if not success then
				warn("[Tutorial] stopped: " .. tostring(result2))

				if not (v14.replay or v14.started) then
					timer("GiveUp", "Error") -- inferred equivalent call
				end

				if not v14.leaving then
					Tutorial2._leave(v14, LocalPlayer.Character == v14.model)
					Tutorial2._lobbyWay()
				end
			end
		end)
		v14.thread = thread
		task.spawn(thread)
	end
end

local function begin(replay: boolean)
	if v3 or v4 then
		return
	end

	v4 = true
	local v14 = waitUntil(function(): boolean
		local character = LocalPlayer.Character
		return character ~= nil
			and character:FindFirstChild("Root") ~= nil
			and character:GetAttribute("Team") == nil
			and MannequinClient.getAnimator(character) ~= nil
	end, 15)

	if v14 then
		if not replay then
			timer("Body") -- inferred equivalent call
		end

		task.wait(0.4)
	end

	v4 = false

	if v14 and not v3 and inLobby() then -- inferred equivalent call
		play(replay)
	elseif not v3 then
		if not replay then
			timer("GiveUp", v14 and "Lobby" or "Body") -- inferred equivalent call
		end

		fade(false)
	end
end

local function hideOthers()
	local v14 = {}
	local function show(p, flag: boolean) -- 2 equivalent calls inferred from this helper
		local localTransparencyModifier = flag and 0 or 1

		local function set(folder)
			for _, descendant in folder:GetDescendants() do
				if not ((descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant.LocalTransparencyModifier ~= localTransparencyModifier) then
					continue
				end

				descendant.LocalTransparencyModifier = localTransparencyModifier
			end
		end
		set(p)

		local child = workspace:FindFirstChild(p.Name .. " (drawn)")

		if child then
			set(child)
		end
	end
	RunService.Heartbeat:Connect(function()
		for k, v15 in v14 do
			if not (k.Parent ~= Players or k.Character ~= v15 or k:GetAttribute("InTutorial") ~= true) then
				continue
			end

			v14[k] = nil

			if v15.Parent then
				show(v15, true) -- inferred equivalent call
			end
		end

		for _, v15 in Players:GetPlayers() do
			if not (v15 ~= LocalPlayer and v15:GetAttribute("InTutorial") == true) then
				continue
			end

			local character = v15.Character

			if not character then
				continue
			end

			v14[v15] = character
			show(character, false) -- inferred equivalent call
		end
	end)
end

function Tutorial2.replay()
	if v3 or v4 or not v6 then
		return
	end

	v6:FireServer()
end

function Tutorial2.isRunning(): boolean
	return v3 ~= nil
end

function Tutorial2.OnStart()
	timer("Modules") -- inferred equivalent call
	task.spawn(function()
		if LocalPlayer:GetAttribute("TutorialDone") ~= true then
			local cover_2 = cover()

			cover_2.BackgroundTransparency = 0
		end

		local success, result2 = pcall(function()
			v5 = Net:RemoteEvent(Tutorial.REMOTE_STEP)
			v6 = Net:RemoteEvent("TutorialReplay")
		end)

		if success then
			hideOthers()
			v6.OnClientEvent:Connect(function()
				begin(true)
			end)
			local v14 = os.clock() + 4

			while LocalPlayer:GetAttribute("TutorialDone") == nil and os.clock() < v14 do
				task.wait()
			end

			local tutorialDone = LocalPlayer:GetAttribute("TutorialDone")

			if tutorialDone == false then
				timer("Needed") -- inferred equivalent call
				begin(false)
			else
				if not (v3 or v4) then
					fade(false)
				end

				if tutorialDone == nil then
					timer("LobbyFirst") -- inferred equivalent call

					local function arrived()
						if LocalPlayer:GetAttribute("TutorialDone") == false then
							if result and result.mark then
								pcall(result.mark, "Needed", nil)
							end

							fade(true)
							begin(false)
						end
					end

					if LocalPlayer:GetAttribute("TutorialDone") == nil then
						LocalPlayer:GetAttributeChangedSignal("TutorialDone"):Once(arrived)
					elseif LocalPlayer:GetAttribute("TutorialDone") == false then
						timer("Needed") -- inferred equivalent call
						fade(true)
						begin(false)
					end
				end
			end
		else
			warn("[Tutorial] " .. tostring(result2))
			local cover_2 = cover()

			cover_2.BackgroundTransparency = 1
		end
	end)
end

return Tutorial2