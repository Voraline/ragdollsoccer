local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local Kick = require(Game:WaitForChild("Kick"))
local Dribble = require(Game:WaitForChild("Dribble"))
local MannequinAnimation = require(Game:WaitForChild("MannequinAnimation"))
local Net = require(Shared:WaitForChild("Net"))

local MatchLink = require((Game:WaitForChild("MatchLink")))
local Trove = require(Shared:WaitForChild("Trove"))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local BallView = require((script.Parent:WaitForChild("BallView")))
local DribbleClient = require((script.Parent:WaitForChild("DribbleClient")))
local BallSide = require((script.Parent:WaitForChild("BallSide")))
local KickUI = require((script.Parent:WaitForChild("KickUI")))
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local Practice = require(Game:WaitForChild("Practice"))

local KickPreview = script.Parent:FindFirstChild("KickPreview")
local module

if KickPreview and KickPreview:IsA("ModuleScript") then
	module = require(KickPreview)
else
	module = nil
end

local KickCurve = script.Parent:FindFirstChild("KickCurve")
local module2

if KickCurve and KickCurve:IsA("ModuleScript") then
	module2 = require(KickCurve)
else
	module2 = nil
end

local Rules = Kick.Rules
local Families = Kick.Families
local Plan = Kick.Plan
local Select = Kick.Select
local Strike = Kick.Strike
local Flight = Kick.Flight
local Header = Kick.Header
local Bicycle = Kick.Bicycle
local Dive = Kick.Dive
local BallPath = Dribble.BallPath
local rules = Dribble.Rules
local Contacts = Dribble.Contacts
local Tuning = MannequinAnimation.Tuning

local v = { 0.10471975511965978, 0.5585053606381855 }

local isStudio = RunService:IsStudio()

local families = Header.FAMILIES

local clone = table.clone(families)
table.insert(clone, Bicycle.FAMILY)
table.insert(clone, Dive.FAMILY)
table.freeze(clone)

local function airFor(intent: string) -- 4 equivalent calls inferred from this helper
	return if intent == "Shoot" then clone else families
end

local KickClient = {}
KickClient.hands = nil
local v2 = false
function KickClient.cancellable()
	return v2
end

function KickClient.cancel(): boolean
	return false
end

local function flat(vector3: Vector3) -- 54 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function now() -- 11 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function unit(vector3: Vector3, vector3_2: Vector3) -- 10 equivalent calls inferred from this helper
	if vector3.Magnitude > 0.0001 then
		return vector3.Unit
	end

	return vector3_2
end

local v3 = nil

MatchLink.Changed:Connect(function()
	v3 = nil
end)
local function goalMouths()
	if v3 then
		return v3
	end

	local goalLines = Contacts.goalLines()

	if not goalLines then
		return {}
	end

	local CollectionService = game:GetService("CollectionService")
	local result = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		local v4

		if part.Position.X < (goalLines[1] + goalLines[2]) / 2 then
			v4 = goalLines[1]
		else
			v4 = goalLines[2]
		end

		local v5 = part.Size.Y / (64 / 7)
		local ground = part.Position.Y - part.Size.Y / 2
		table.insert(result, {
			x = v4,
			z = part.Position.Z,
			halfWidth = 183 / 14 * v5,
			top = ground + 61 / 7 * v5,
			ground = ground,
			out = v4 < 0 and -1 or 1
		})
	end

	if #result >= 2 then
		v3 = result
	end

	return result
end

local function attackedMouths(instance)
	local v4 = workspace:GetAttribute("BlueSide") == 1 and 1 or -1
	local v5 = goalMouths()
	local team = instance:GetAttribute("Team")

	if team ~= "Blue" and team ~= "Red" or Practice.isPractice() and not Practice.inGoal() then
		return v5
	end

	if team == "Blue" then
		v4 = -v4
	end

	local result = {}

	for _, v6 in v5 do
		if v6.out == v4 then
			table.insert(result, v6)
		end
	end

	return result
end

local v4 = false

local function aimView(p: string, vector3: Vector3, dir: Vector3, cframe: CFrame?)
	local v5 = cframe or workspace.CurrentCamera.CFrame
	local position = v5.Position
	local lookVector = v5.LookVector
	dir = unit(flat(lookVector), dir) -- inferred equivalent call

	if p == "Lob" then
		return {
			kind = "Loft",
			dir = dir,
			loft = 1,
			lob = true,
			atGoal = false,
			height = 1
		}
	end

	if p == "Shoot" then
		local v6 = Rules.Aim.GoalMargin[1]
		local v7 = Rules.Aim.GoalMargin[2]
		local maxUp

		if v4 then
			maxUp = Rules.KickButton.MaxUp
		else
			maxUp = Rules.Aim.MaxUp
		end

		for _, v8 in goalMouths() do
			if not (lookVector.X * v8.out > 0.001 and (v8.x - vector3.X) * v8.out > 0) then
				continue
			end

			local v9 = (v8.x - position.X) / lookVector.X

			if not (v9 > 0) then
				continue
			end

			local v10 = position + lookVector * v9

			local v11 = vector3.Z + dir.Z * (v8.x - vector3.X) / dir.X

			if math.abs(v11 - v8.z) < v8.halfWidth + v6 then
				local v12 = v8.top + v7
				local v13, height

				if v10.Y < v12 then
					v13 = math.max(v10.Y, v8.ground + rules.BALL_RADIUS)
					height = math.clamp((v13 - v8.ground) / (v12 - v8.ground), 0, 1) * 0.5
				else
					local y = v10.Y
					local y2 = position.Y
					v13 = math.max(math.min(y, y2 + flat(v10 - position).Magnitude * math.tan(maxUp)), v12) -- inferred equivalent call
					height = math.clamp((v13 - v12) / (v12 - v8.ground), 0, 1) * 0.5 + 0.5
				end

				return {
					kind = "Point",
					dir = dir,
					point = Vector3.new(v8.x, v13, v11),
					lineX = v8.x,
					atGoal = v10.Y < v12,
					height = height
				}
			end
		end
	end

	local v6 = v4 and p == "Shoot"
	local maxUp = if v6 then Rules.KickButton.MaxUp else Rules.Aim.MaxUp
	local rise = math.min(math.asin((math.clamp(lookVector.Y, -1, 1))), maxUp)

	local v7 = p == "Pass" and -0.06981317007977318 or 0

	if not (v7 < rise) or p == "Lead" then
		local v8 = position + lookVector * ((vector3.Y - rules.BALL_RADIUS - position.Y) / math.min(lookVector.Y, -0.001)) - vector3
		return {
			kind = "Ground",
			dir = dir,
			distance = math.min(flat(v8).Magnitude, Rules.Aim.MaxGround), -- inferred equivalent call
			atGoal = false,
			height = 0
		}
	end

	local loft = math.clamp((rise - v7) / (maxUp - v7), 0, 1)
	local height = loft * 0.5 + 0.5

	if p == "Pass" then
		return {
			kind = "Loft",
			dir = dir,
			loft = loft,
			launch = v[1] + (v[2] - v[1]) * loft,
			atGoal = false,
			height = height
		}
	end

	local loft2 = math.clamp(rise / Rules.Aim.LoftRange, 0, 1)

	if not v6 then
		rise = nil
	end

	return {
		kind = "Loft",
		dir = dir,
		loft = loft2,
		rise = rise,
		atGoal = false,
		height = height
	}
end

local function aimNow(intent: string, vector3: Vector3, vector3_2: Vector3, cframe: CFrame?)
	local v5 = aimView(intent, vector3, vector3_2, cframe)

	if intent ~= "Shoot" then
		return v5
	end

	local kickButton = Rules.KickButton
	local kickLaunch = math.clamp(
		(math.asin((math.clamp((cframe or workspace.CurrentCamera.CFrame).LookVector.Y, -1, 1))) - kickButton.LiftFrom) * kickButton.LiftRate,
		0,
		kickButton.MaxLaunch
	)
	v5.kickLaunch = kickLaunch
	v5.height = kickLaunch / kickButton.MaxLaunch

	return v5
end

local function drawZones()
	local v5 = goalMouths()

	if #v5 < 2 then
		return nil
	end

	local kickZones = Instance.new("Folder")
	kickZones.Name = "KickZones"
	local terrain = workspace.Terrain
	local v6 = {}
	local function path(items, color: Color3)
		local attachment = nil

		for _, item in items do
			local kickZonePoint = Instance.new("Attachment")
			kickZonePoint.Name = "KickZonePoint"
			kickZonePoint.Position = terrain.CFrame:PointToObjectSpace(item)
			kickZonePoint.Parent = terrain
			table.insert(v6, kickZonePoint)

			if attachment then
				local beam = Instance.new("Beam")
				beam.Attachment0 = attachment
				beam.Attachment1 = kickZonePoint
				beam.Width0 = 0.7
				beam.Width1 = 0.7
				beam.FaceCamera = true
				beam.Segments = 1
				beam.Color = ColorSequence.new(color)
				beam.LightEmission = 1
				beam.LightInfluence = 0
				beam.Parent = kickZones
			end

			attachment = kickZonePoint
		end
	end

	kickZones.Destroying:Connect(function()
		for _, v7 in v6 do
			v7:Destroy()
		end
	end)
	local color = Color3.fromRGB(255, 255, 255)
	local color2 = Color3.fromRGB(255, 140, 0)
	local color3 = Color3.fromRGB(0, 220, 255)

	for _, v7 in v5 do
		local v8 = v7.ground + 0.4

		local function at(p: number, p2: number) -- 5 equivalent calls inferred from this helper
			return (Vector3.new(v7.x - p * v7.out, v8, v7.z + p2))
		end

		local v9 = Rules.Header.ZoneRatio * v7.halfWidth
		local v10 = {}

		for i = 0, 48 do
			local v11 = 3.141592653589793 * i / 48 - 1.5707963267948966
			table.insert(v10, at(v9 * math.cos(v11), v9 * math.sin(v11))) -- inferred equivalent call
		end

		path(v10, color)

		local bicycle = Rules.Bicycle
		local v11 = bicycle.Near * v7.halfWidth
		local v12 = bicycle.Far * v7.halfWidth
		local v13 = bicycle.Across * v7.halfWidth
		local v14 = (v12 - v11) / 2
		local midpoint = (v11 + v12) / 2
		local v15 = v13 - v14
		local v16 = {}

		for i = 0, 24 do
			local v17 = 3.141592653589793 * i / 24 - 1.5707963267948966
			table.insert(v16, at(midpoint + v14 * math.sin(v17), v15 + v14 * math.cos(v17))) -- inferred equivalent call
		end

		for i = 0, 24 do
			local v17 = 3.141592653589793 * i / 24 + 1.5707963267948966
			table.insert(v16, at(midpoint + v14 * math.sin(v17), -v15 + v14 * math.cos(v17))) -- inferred equivalent call
		end

		table.insert(v16, v16[1])
		path(v16, color2)

		local divingHeader = Rules.DivingHeader
		local v17 = divingHeader.Out * v7.halfWidth
		local v18 = divingHeader.Across * v7.halfWidth
		local v19 = -v18
		local vector3 = Vector3.new(v7.x - v7.out * -1, v8, v7.z + v19)

		local v20 = at(v17, -v18) -- inferred equivalent call
		local v21 = at(v17, v18) -- inferred equivalent call
		local vector3_2 = Vector3.new(v7.x - v7.out * -1, v8, v7.z + v18)

		local v22 = -v18
		path({
			vector3,
			v20,
			v21,
			vector3_2,
			(Vector3.new(v7.x - v7.out * -1, v8, v7.z + v22))
		}, color3)
	end

	kickZones.Parent = workspace.CurrentCamera
	return kickZones
end

function KickClient.OnStart()
	local route = MatchLink.route(Net:RemoteEvent(Rules.REMOTE_PLAN))
	local route2 = MatchLink.route(Net:RemoteEvent(Rules.REMOTE_CANCEL))

	KickUI.waitReady()

	if isStudio then
		local v5 = nil
		local function zones()
			local showKickZones = workspace:GetAttribute("ShowKickZones") == true

			if showKickZones and not v5 then
				v5 = drawZones()

				if not v5 then
					task.delay(1, zones)
				end
			elseif not showKickZones and v5 then
				v5:Destroy()
				v5 = nil
			end
		end
		workspace:GetAttributeChangedSignal("ShowKickZones"):Connect(zones)
		task.spawn(zones)
	end

	pcall(function()
		local StarterGui = game:GetService("StarterGui")
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)

	local v5 = "Shoot"
	KickUI.setTool(v5)

	local v6 = nil

	local v7 = nil

	local v8 = nil

	local v9 = nil

	local v10 = 0
	local count = 0

	local random = Random.new()
	local v11 = 0

	local function press(intent: string, button: string, kick: boolean?)
		if v6 then
			return
		end

		if v8 then
			v9 = { intent = intent, button = button, kick = kick }
			return
		end

		v6 = {
			intent = intent,
			since = os.clock(),
			button = button,
			label = "SHOT",
			kick = kick
		}
		v4 = kick == true
		v11 = random:NextInteger(1, 1073741824)
		v7 = nil

		if module2 then
			module2.begin()
		end
	end
	local function release(p: string)
		if v9 and v9.button == p then
			v9 = nil
		end

		local v12 = v6

		if not v12 or v12.button ~= p then
			return
		end

		v6 = nil

		if module2 then
			module2.finish()
		end

		local v13 = math.max(os.clock() - v12.since, Rules.Charge.MinTap)
		local hands = KickClient.hands

		if hands and hands.release(v12.intent, Rules.charge(v13)) then
			v7 = nil
		else
			v7 = {
				intent = v12.intent,
				charge = Rules.charge(v13),
				untilT = now() + Rules.Kick.ArmedFor, -- inferred equivalent call
				since = now(), -- inferred equivalent call
				label = v12.label,
				view = workspace.CurrentCamera.CFrame
			}
		end
	end

	function KickClient.strikeNow(): boolean
		local v12 = v6

		if not v12 then
			return false
		end

		release(v12.button)
		return true
	end

	local function toolIntent(): string -- 2 equivalent calls inferred from this helper
		return if v5 == "Lob" then "Lob" else "Shoot"
	end

	local function chooseTool(p: string) -- 2 equivalent calls inferred from this helper
		v5 = p
		KickUI.setTool(p)
		local v12 = v6

		if v12 and v12.button == "mouse" then
			v12.intent = toolIntent() -- inferred equivalent call
			v12.kick = v5 ~= "Lob"
			v4 = v12.kick == true
		end
	end
	KickUI.onToolChosen(chooseTool)

	local kick = InputActions.new("Kick", { Priority = 110 })
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	kick:Bind("KickTool", {
		Bindings = { Enum.KeyCode.MouseLeftButton },
		Pressed = function()
			local mouseLocation = UserInputService:GetMouseLocation()
			local GuiService = game:GetService("GuiService")
			local v12 = mouseLocation - GuiService:GetGuiInset()

			for _, button in playerGui:GetGuiObjectsAtPosition(v12.X, v12.Y) do
				if button:IsA("GuiButton") and button.Visible then
					return
				end
			end

			press(toolIntent(), "mouse", v5 ~= "Lob") -- inferred equivalent call
		end,
		Released = function()
			release("mouse")
		end
	})

	kick:Bind("KickShoot", {
		Bindings = { Enum.KeyCode.ButtonB },
		Pressed = function()
			press("Shoot", "B", true)
		end,
		Released = function()
			release("B")
		end
	})

	kick:Bind("KickPass", {
		Bindings = { Enum.KeyCode.ButtonA },
		Pressed = function()
			if BallSide.get() ~= "Opponent" then
				press("Shoot", "A", true)
			end
		end,
		Released = function()
			release("A")
		end
	})

	kick:Bind("KickTrigger", {
		Bindings = { Enum.KeyCode.ButtonR2 },
		Pressed = function()
			if BallSide.get() ~= "Opponent" then
				press("Shoot", "RT", true)
			end
		end,
		Released = function()
			release("RT")
		end
	})

	kick:Bind("KickLead", {
		Bindings = {},
		Pressed = function()
			if BallSide.get() ~= "Opponent" then
				press("Lead", "Y")
			end
		end,
		Released = function()
			release("Y")
		end
	})

	kick:Bind("KickStrike", {
		Bindings = {},
		Pressed = function()
			press("Shoot", "Kick", true)
		end,
		Released = function()
			release("Kick")
		end
	})

	kick:Bind("KickLob", {
		Bindings = {},
		Pressed = function()
			if BallSide.get() ~= "Opponent" then
				press("Lob", "Lob")
			end
		end,
		Released = function()
			release("Lob")
		end
	})

	kick:Bind("ToolShoot", {
		Bindings = { Enum.KeyCode.One, Enum.KeyCode.KeypadOne },
		Pressed = function()
			chooseTool("Shoot") -- inferred equivalent call
		end
	})

	kick:Bind("ToolLob", {
		Bindings = { Enum.KeyCode.Two, Enum.KeyCode.KeypadTwo },
		Pressed = function()
			chooseTool("Lob") -- inferred equivalent call
		end
	})

	local function callOff() -- 1 equivalent call inferred from this helper
		local v12 = v6

		if not (v12 or v7) then
			return
		end

		if v12 and module2 then
			module2.finish()
		end

		v6 = nil
		v7 = nil
		v9 = nil
		KickUI.hideMeter()

		if module then
			module.hide()
		end
	end

	function KickClient.cancel()
		local v12 = v6 ~= nil or v7 ~= nil
		callOff() -- inferred equivalent call
		return v12
	end

	local kickCancel = InputActions.new("KickCancel", {
		Priority = 150,
		Sink = true,
		Enabled = false
	})
	kickCancel:Bind("Cancel", {
		Bindings = { Enum.KeyCode.R, Enum.KeyCode.ButtonL3 },
		Pressed = callOff
	})

	local cancel = kickCancel:Get("Cancel")
	local v12 = {
		MouseLeftButton = Enum.UserInputType.MouseButton1,
		MouseRightButton = Enum.UserInputType.MouseButton2,
		MouseMiddleButton = Enum.UserInputType.MouseButton3
	}

	local function cancelKeyDown(): boolean
		for _, inputBinding in cancel:GetChildren() do
			if not (inputBinding:IsA("InputBinding") and inputBinding.KeyCode ~= Enum.KeyCode.Unknown) then
				continue
			end

			local keyCode = inputBinding.KeyCode
			local v13 = v12[keyCode.Name]

			if v13 then
				if UserInputService:IsMouseButtonPressed(v13) then
					return true
				end
			elseif keyCode.Name:match("^Button") or keyCode.Name:match("^DPad") then
				if UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, keyCode) then
					return true
				end
			elseif UserInputService:IsKeyDown(keyCode) then
				return true
			end
		end

		return false
	end

	local v13 = false
	RunService.Heartbeat:Connect(function()
		v2 = v6 ~= nil or v7 ~= nil

		if v2 ~= v13 and not cancelKeyDown() then
			v13 = v2
			kickCancel:SetEnabled(v13)
		end
	end)

	local kickWithBall = InputActions.new("KickWithBall", {
		Priority = 120,
		Sink = true,
		Enabled = false
	})
	local v14 = false
	kickWithBall:Bind("KickCross", {
		Bindings = { Enum.KeyCode.ButtonX },
		Pressed = function()
			press("Lob", "X")
		end,
		Released = function()
			release("X")
		end
	})

	local kickCross = kickWithBall:Get("KickCross")
	local function crossButton()
		for _, inputBinding in kickCross:GetChildren() do
			if inputBinding:IsA("InputBinding") and inputBinding.KeyCode ~= Enum.KeyCode.Unknown then
				return inputBinding.KeyCode
			end
		end

		return Enum.KeyCode.ButtonX
	end

	local count2 = 0
	local function control(instance)
		local maid = Trove.new()
		count2 += 1
		local v15 = "#" .. count2
		local root = instance:WaitForChild("Root")
		local controllerManager = instance:WaitForChild("ControllerManager")
		local groundController = controllerManager:WaitForChild("GroundController")
		local v16 = MannequinClient.getAnimator(instance)

		while not v16 and instance.Parent do
			task.wait()
			v16 = MannequinClient.getAnimator(instance)
		end

		if not v16 or LocalPlayer.Character ~= instance then
			return maid
		end

		local v17 = nil
		local function stopHold(state, flag: boolean) -- 3 equivalent calls inferred from this helper
			if v16.kick and v16.kick.id == state.id then
				v16.kick = nil
			end

			if flag and state.holding and state.sent == state.id then
				route2:FireServer(state.id)
			end

			state.holding = false
		end
		local function endSet(flag: boolean) -- 5 equivalent calls inferred from this helper
			local v18 = v17
			v17 = nil

			if v18 then
				stopHold(v18, flag) -- inferred equivalent call
				DribbleClient.holdFree(0)
			end
		end

		local v18 = nil

		local v19 = nil
		local function startFall(data)
			local kickFall = MannequinClient.kickFall

			if data.family.dive then
				local v20 = now() - (data.at - Rules.DivingHeader.FallAfter) -- inferred equivalent call
				local fallMotion, v21 = Dive.fallMotion(
					data.plan,
					v20,
					Header.gravity(data.family),
					root.AssemblyLinearVelocity
				)

				if kickFall then
					kickFall(instance, fallMotion, v21, { front = true })
				end
			else
				local v20 = now() - (data.at - Rules.Bicycle.FallAfter) -- inferred equivalent call
				local fallMotion, v21 = Bicycle.fallMotion(
					data.plan,
					v20,
					Header.gravity(data.family),
					root.AssemblyLinearVelocity
				)

				if kickFall then
					kickFall(instance, fallMotion, v21)
				end
			end
		end

		local function cancel2(flag: boolean) -- 7 equivalent calls inferred from this helper
			endSet(flag) -- inferred equivalent call
			local v20 = v8
			v8 = nil
			v16.kick = nil

			if v20 and v20.free and not v20.struck then
				DribbleClient.holdFree(0)
			end

			if v20 and flag and not v20.struck then
				route2:FireServer(v20.id)
			end
		end
		maid:Add(function()
			cancel2(true) -- inferred equivalent call

			if v6 and module2 then
				module2.finish()
			end

			v6 = nil
			v9 = nil
			v7 = nil
			kickWithBall:SetEnabled(false)
			v14 = false
			KickUI.hideMeter()

			if module then
				module.hide()
			end
		end)

		local function situation(intent: string, data, charge: number, foot: number, vector3: Vector3, p: number, p2: number, atFeet: boolean?)
			local magnitude = vector3.Magnitude
			local facing = unit(flat(root.CFrame.LookVector), Vector3.new(0, 0, -1)) -- inferred equivalent call
			local sideStepping = GameCamera.isLocked()
			local v20 = flat(controllerManager.MovingDirection) -- inferred equivalent call
			local v21 = v20.Magnitude < 0.1 or v20.Unit:Dot(facing) >= 0.55
			local v22 = Tuning.Speed.Jog * (not DribbleClient.kickState() and 1 or rules.Move.SpeedFactor)
			local v23 = {
				intent = intent,
				aimKind = data.kind,
				loft = data.loft,
				atGoal = data.atGoal,
				charge = charge,
				foot = foot,
				strongFoot = 2,
				aimDir = data.dir,
				travel = 0,
				facing = 0,
				speed = 0,
				sprinting = 0,
				sideStepping = 0,
				ballHeight = 0,
				atFeet = 0,
				curve = 0
			}
			local travel

			if magnitude > 2 then
				travel = flat(vector3).Unit -- inferred equivalent call
			else
				travel = facing
			end

			v23.travel = travel
			v23.facing = facing
			v23.speed = magnitude
			v23.sprinting = v21 and v22 + 1.5 < magnitude

			if sideStepping then
				if v20.Magnitude > 0.1 then
					sideStepping = not v21
				else
					sideStepping = false
				end
			end

			v23.sideStepping = sideStepping
			v23.ballHeight = p - p2
			v23.atFeet = atFeet

			v23.curve = not module2 and 0 or module2.value()
			return v23
		end

		local function planKick(data, p, now2: number, p2: number)
			if not BallView.getBall() then
				return nil
			end

			local seg = p.seg
			local p3 = p.P
			local vel = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
			local pos = flat(root.Position) -- inferred equivalent call
			local facing = unit(flat(root.CFrame.LookVector), Vector3.new(0, 0, -1)) -- inferred equivalent call
			local sample = BallPath.sample(seg, now2, p3)
			local aim = aimNow(data.intent, sample, facing, data.view)
			local groundBallY = BallView.groundBallY(sample)
			local function ballAt(p4: number)
				return BallPath.sample(seg, p4, p3)
			end

			local function find(onlyFoot: number?, family)
				local find2 = Plan.find
				local v20 = {
					now = now2,
					pos = pos,
					vel = vel,
					facing = facing,
					target = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed, -- inferred equivalent call
					topSpeed = controllerManager.BaseMoveSpeed,
					accelTime = groundController.AccelerationTime,
					decelTime = groundController.DecelerationTime,
					turn = 0,
					gait = 0,
					feet = 0,
					ballAt = 0,
					aimDir = 0,
					family = 0,
					strongFoot = 2,
					onlyFoot = 0,
					prompt = true,
					promptTarget = 0
				}
				local turn

				if not GameCamera.isLocked() then
					turn = rules.Turn
				end

				v20.turn = turn

				local gait = {
					active = v16.gaitActive,
					phase = 0,
					freq = 0,
					beta = 0,
					legs = 0
				}
				local phase

				if v16.gaitActive then
					phase = (v16.phase + v16.freq * p2) % 1
				else
					phase = v16.phase
				end

				gait.phase = phase
				gait.freq = v16.freq
				gait.beta = v16.beta
				gait.legs = v16.legs
				v20.gait = gait

				v20.feet = {
					{ planted = v16.legs[1].planted, ground = v16.legs[1].ground },
					{ planted = v16.legs[2].planted, ground = v16.legs[2].ground }
				}

				v20.ballAt = ballAt
				v20.aimDir = aim.dir
				v20.family = family

				v20.onlyFoot = onlyFoot
				local promptTarget

				if data.intent ~= "Shoot" then
					promptTarget = Rules.Kick.Prompt.PassTarget
				end

				v20.promptTarget = promptTarget
				return find2(v20)
			end

			local pick = Select.pick(situation(data.intent, aim, data.charge, 2, vel, sample.Y, groundBallY, true))
			local v20

			if pick.foot then
				v20 = find(pick.foot, pick.family)
			end

			local plan = v20 or find(nil, pick.family)

			if not plan and pick.family.faceRun then
				local v21 = Select.pick(situation(data.intent, aim, data.charge, 1, vel, sample.Y, groundBallY, true))

				if v21.family.faceRun and v21.family ~= pick.family then
					plan = find(1, v21.family)
				else
					plan = nil
				end

				if plan then
					pick = v21
				else
					pick = Select.pick(situation(data.intent, aim, data.charge, 2, vel, sample.Y, groundBallY))
					plan = find(nil, pick.family)
				end
			end

			if plan and plan.leg ~= 2 and not pick.family.faceRun then
				local v21 = Select.pick(situation(
					data.intent,
					aim,
					data.charge,
					plan.leg,
					vel,
					plan.ball.Y,
					groundBallY
				))

				if v21.family ~= pick.family then
					local v22 = find(2, pick.family)

					if v22 then
						plan = v22
					else
						local v23 = find(plan.leg, v21.family)

						if v23 then
							pick = v21
							plan = v23
						end
					end
				end
			end

			if not plan then
				return nil
			end

			count += 1
			return {
				id = count,
				plan = plan,
				pick = pick,
				family = pick.family,
				intent = data.intent,
				charge = data.charge,
				aim = aim,
				view = data.view,
				seg = seg,
				struck = false,
				strikeAt = nil,
				replans = nil
			}
		end

		local function freeBall()
			local ball = BallView.getBall()
			local attribute = ball and ball:GetAttribute(rules.ATTR_POSSESSOR)

			if not ball or type(attribute) == "number" and attribute ~= 0 then
				return nil
			end

			local freeSim, shift, v20, cp = BallView.freeSim()

			if freeSim and v20 and cp then
				return { ball = ball, state = freeSim, shift = shift, cp = cp }
			end

			return nil
		end

		local function probeFrom(cp)
			local v20 = World.get()

			local frames = {}

			for _, frame in v20.frames do
				if frame.touched == nil then
					table.insert(frames, frame)
				elseif frame.IS_GOAL_FRAME then
					table.insert(frames, (setmetatable({ touched = false }, { __index = frame })))
				end
			end

			local v21 = BallSim.new(World.FLIGHT, {
				groundY = v20.groundY,
				frames = frames,
				bodies = {}
			}, World.params)
			v21:start(cp, cp.t)
			return v21
		end

		local function comingToBody(p: number): boolean
			local v20 = freeBall()

			if not v20 then
				return false
			end

			local v21 = p - v20.shift
			local v22 = probeFrom(v20.cp)
			v22:advance(v21 + 2)
			local v23 = flat(root.Position) -- inferred equivalent call
			local v24 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call

			for i = 0, 40 do
				local v25 = v21 + i * 2 / 40
				local sample = v22:sample(v25)

				if
					flat(sample - (v23 + v24 * (v25 - v21))).Magnitude < 4.5 -- inferred equivalent call
					and sample.Y - BallView.groundBallY(sample) < 12
				then
					return true
				end
			end

			return false
		end

		local function zoneMargin() -- 2 equivalent calls inferred from this helper
			local magnitude = flat(root.AssemblyLinearVelocity).Magnitude -- inferred equivalent call
			return math.max(
				magnitude,
				flat(controllerManager.MovingDirection).Magnitude * controllerManager.BaseMoveSpeed -- inferred equivalent call
			) * 1.2
		end

		local function inZone() -- 1 equivalent call inferred from this helper
			return Header.inZone(root.Position, goalMouths(), zoneMargin()) -- inferred equivalent call
		end

		local v20 = nil
		local function planFree(data, p: number, p2: number)
			local v21 = freeBall()

			if not v21 then
				return nil
			end

			local now2 = p - v21.shift
			local vel = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
			local pos = flat(root.Position) -- inferred equivalent call
			local v22 = false

			if data.families then
				for _, family in data.families do
					v22 = v22 or Families[family].header == true
				end
			elseif not (data.ground or data.noHeaders) then
				v22 = true
			end

			local state = v21.state
			local v23

			if v22 then
				v23 = math.max(data.maxLead or Rules.Kick.MaxLead, 1.45)
			else
				v23 = data.maxLead or Rules.Kick.MaxLead
			end

			local v24 = v23 + 0.05
			local magnitude = flat(state.pos - pos).Magnitude -- inferred equivalent call

			if 12 + (vel.Magnitude + flat(state.vel).Magnitude) * v24 < magnitude then -- inferred equivalent call
				return nil
			end

			local probe = probeFrom(v21.cp)
			probe:advance(now2 + v24)
			local function ballAt(p3: number)
				local sample, v25 = probe:sample(p3)
				return sample, v25
			end

			local facing = unit(flat(root.CFrame.LookVector), Vector3.new(0, 0, -1)) -- inferred equivalent call
			local sample = probe:sample(now2)
			local v25 = sample
			local v26 = 1e999

			for i = 0, 24 do
				local v27 = now2 + v24 * i / 24
				local sample2 = probe:sample(v27)
				local magnitude2 = flat(sample2 - (pos + vel * (v27 - now2))).Magnitude -- inferred equivalent call

				if not (magnitude2 < v26) then
					continue
				end

				v25 = sample2
				v26 = magnitude2
			end

			local v27 = aimNow(data.intent, v25, facing, data.view)

			local v28 = data.intent == "Shoot"
			local v29 = unit(flat((data.view or workspace.CurrentCamera.CFrame).LookVector), facing) -- inferred equivalent call
			local v30 = v27

			if v22 and v28 and not v27.atGoal and inZone() then -- inferred equivalent call
				local aimFor = Header.aimFor(v27, root.Position, v29, goalMouths())

				if aimFor.kind == "Loft" then
					v30 = aimFor
				end
			end

			local v31

			if v22 and v28 then
				v31 = Bicycle.goalBehind(root.Position, v29, attackedMouths(instance), zoneMargin()) -- inferred equivalent call
			end

			local v32

			if v31 then
				v32 = Bicycle.aimFor(root.Position, v29, v31)
			else
				v32 = nil
			end

			local groundBallY = BallView.groundBallY(sample)

			local v38 = vel.Magnitude < 6 and Vector3.new(0, 0, 0) or vel
			local gait = {
				active = v16.gaitActive,
				phase = 0,
				freq = 0,
				beta = 0,
				legs = 0
			}
			local phase

			if v16.gaitActive then
				phase = (v16.phase + v16.freq * p2) % 1
			else
				phase = v16.phase
			end

			gait.phase = phase
			gait.freq = v16.freq
			gait.beta = v16.beta
			gait.legs = v16.legs
			local function find(p3: number?, family)
				local find2 = Plan.find
				local v41 = {
					now = now2,
					pos = pos,
					vel = vel,
					facing = facing,
					target = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed, -- inferred equivalent call
					topSpeed = controllerManager.BaseMoveSpeed,
					accelTime = groundController.AccelerationTime,
					decelTime = groundController.DecelerationTime,
					turn = 0,
					gait = 0,
					feet = 0,
					ballAt = 0,
					groundY = 0,
					aimDir = 0,
					family = 0,
					strongFoot = 2,
					onlyFoot = 0,
					maxBallSpeed = 0,
					anyPlant = 0,
					minLead = 0,
					maxLead = 0,
					why = 0
				}
				local turn

				if not GameCamera.isLocked() then
					turn = rules.Turn
				end

				v41.turn = turn
				v41.gait = gait
				v41.feet = {
					{ planted = v16.legs[1].planted, ground = v16.legs[1].ground },
					{ planted = v16.legs[2].planted, ground = v16.legs[2].ground }
				}

				v41.ballAt = ballAt
				v41.groundY = groundBallY
				v41.aimDir = v27.dir
				v41.family = family

				v41.onlyFoot = p3 or data.foot
				v41.maxBallSpeed = math.max(110, family.maxBallSpeed or 0)
				v41.anyPlant = data.anyPlant
				v41.minLead = data.minLead
				v41.maxLead = data.maxLead
				v41.why = data.why
				return find2(v41)
			end

			local function groundPick(p3: number) -- 2 equivalent calls inferred from this helper
				return Select.pick(situation(data.intent, v27, data.charge, p3, v38, groundBallY, groundBallY))
			end

			local v41

			if data.families then
				v41 = data.families
			elseif data.ground then
				local foot = data.foot or 2
				v41 = { groundPick(foot).family.name } -- inferred equivalent call
			else
				v41 = Select.freeKicks(situation(data.intent, v27, data.charge, 2, v38, groundBallY, groundBallY))
			end

			if v22 and not data.families then
				v41 = table.clone(v41)
				local v42 = airFor(data.intent) -- inferred equivalent call

				for _, v43 in v42 do
					table.insert(v41, v43)
				end
			end

			local function findHeader(family)
				local find2 = Header.find
				local v42 = {
					now = now2,
					pos = pos,
					vel = vel,
					facing = facing,
					canTurn = not GameCamera.isLocked(),
					target = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed, -- inferred equivalent call
					topSpeed = controllerManager.BaseMoveSpeed,
					accelTime = groundController.AccelerationTime,
					decelTime = groundController.DecelerationTime,
					turn = 0,
					ballAt = 0,
					pitchY = 0,
					aimDir = 0,
					aimPoint = 0,
					outLaunch = 0,
					outSpeed = 0,
					family = 0,
					minLead = 0,
					maxLead = 1.2,
					maxBallSpeed = 0,
					why = 0
				}
				local turn

				if not GameCamera.isLocked() then
					turn = rules.Turn
				end

				v42.turn = turn
				v42.ballAt = ballAt
				v42.pitchY = groundBallY - rules.BALL_RADIUS
				v42.aimDir = v30.dir
				local aimPoint

				if v30.kind == "Point" then
					aimPoint = v30.point
				end

				v42.aimPoint = aimPoint
				v42.outLaunch = Header.outLaunch(family, v30)
				v42.outSpeed = Strike.speedFor(family, data.charge)
				v42.family = family
				v42.minLead = data.minLead

				v42.maxBallSpeed = family.maxBallSpeed

				v42.why = data.why
				return find2(v42)
			end

			local function findBicycle(family)
				if not v32 then
					return nil
				end

				local v42 = attackedMouths(instance)
				local find2 = Bicycle.find
				local v43 = {
					now = now2,
					pos = pos,
					vel = vel,
					facing = facing,
					canTurn = not GameCamera.isLocked(),
					target = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed, -- inferred equivalent call
					topSpeed = controllerManager.BaseMoveSpeed,
					accelTime = groundController.AccelerationTime,
					decelTime = groundController.DecelerationTime,
					turn = 0,
					ballAt = 0,
					pitchY = 0,
					aimDir = 0,
					aimPoint = 0,
					leg = 2,
					family = 0,
					minLead = 0,
					maxLead = 1.45,
					maxBallSpeed = 0,
					zone = 0,
					why = 0
				}
				local turn

				if not GameCamera.isLocked() then
					turn = rules.Turn
				end

				v43.turn = turn
				v43.ballAt = ballAt
				v43.pitchY = groundBallY - rules.BALL_RADIUS
				v43.aimDir = v32.dir
				v43.aimPoint = v32.point

				v43.family = family
				v43.minLead = data.minLead

				v43.maxBallSpeed = family.maxBallSpeed
				function v43.zone(vector3: Vector3)
					return Bicycle.inZone(vector3, v42)
				end

				v43.why = data.why
				return find2(v43)
			end

			local function findDive(family)
				if not v30.atGoal then
					return nil
				end

				local find2 = Dive.find
				local v42 = {
					now = now2,
					pos = pos,
					vel = vel,
					facing = facing,
					canTurn = not GameCamera.isLocked(),
					target = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed, -- inferred equivalent call
					topSpeed = controllerManager.BaseMoveSpeed,
					accelTime = groundController.AccelerationTime,
					decelTime = groundController.DecelerationTime,
					turn = 0,
					ballAt = 0,
					pitchY = 0,
					aimDir = 0,
					aimPoint = 0,
					outSpeed = 0,
					family = 0,
					minLead = 0,
					maxLead = 1.2,
					maxBallSpeed = 0,
					zone = 0,
					why = 0
				}
				local turn

				if not GameCamera.isLocked() then
					turn = rules.Turn
				end

				v42.turn = turn
				v42.ballAt = ballAt
				v42.pitchY = groundBallY - rules.BALL_RADIUS
				v42.aimDir = v30.dir
				local aimPoint

				if v30.kind == "Point" then
					aimPoint = v30.point
				end

				v42.aimPoint = aimPoint
				v42.outSpeed = Strike.speedFor(family, data.charge)
				v42.family = family
				v42.minLead = data.minLead

				v42.maxBallSpeed = family.maxBallSpeed
				function v42.zone(vector3: Vector3)
					return Dive.inZone(vector3, goalMouths())
				end

				v42.why = data.why
				return find2(v42)
			end

			local v42 = {}
			local plan = nil
			local flag = false
			local pick = nil
			local ground = false

			for k, v46 in v41 do
				local family = Families[v46]

				if family.bicycle then
					v42[v46] = findBicycle(family)
					flag = true
				elseif family.dive then
					v42[v46] = findDive(family)
					flag = true
				elseif family.header then
					v42[v46] = findHeader(family)
					flag = true
				else
					local v47 = find(nil, family)
					local v48

					if v47 then
						if k == 1 and not data.families then
							v48 = groundPick(v47.leg) -- inferred equivalent call

							if v48.family ~= family then
								local v49 = find(v47.leg, v48.family)

								if v49 then
									v47 = v49
								else
									v48 = Select.pick(
										situation(data.intent, v27, data.charge, v47.leg, v38, groundBallY, groundBallY),
										v46
									)
								end
							end
						else
							v48 = Select.pick(
								situation(data.intent, v27, data.charge, v47.leg, v38, v47.ball.Y, groundBallY),
								v46
							)
						end
					end

					if v47 and (not plan or v47.cost < plan.cost) then
						if k == 1 then
							ground = data.ground == true or not data.families
						else
							ground = false
						end

						pick = v48
						plan = v47
					end
				end
			end

			if flag then
				if data.keep and data.prefer and not v42[data.prefer] then
					local t = data.keep.t

					if now2 + 0.05 < t then
						v42[data.prefer] = data.keep
					end
				end

				local v46 = v42[Dive.FAMILY]
				local chosen = Header.choose(v42, data.prefer, now2)
				local v47

				if data.prefer == Dive.FAMILY then
					v47 = Rules.DivingHeader.Keep
				else
					v47 = not data.prefer and 0 or -Rules.DivingHeader.Keep
				end

				local v48 = v42[Bicycle.FAMILY]

				if not v48 then
					if v46 and Dive.over(v46, chosen, v47) then
						v48 = v46
					else
						v48 = chosen
					end
				end

				if isStudio then
					local v49 = {}

					for k, v50 in v42 do
						local cost = v50.cost
						local v51 = v50.t - now2
						local err = v50.err
						local lift = v50.lift
						table.insert(
							v49,
							string.format(
								"%s %.2f (in %.2f, off %.1f, lift %.1f, leaves at %.1f)",
								k,
								cost,
								v51,
								err,
								lift,
								flat(v50.vel).Magnitude -- inferred equivalent call
							)
						)
					end

					v20 = string.format("body at %.1f: %s", vel.Magnitude, table.concat(v49, "; "))
				end

				local v49

				if v48 then
					if v48.family.dive then
						v49 = Dive.over(v48, plan, v47)
					else
						v49 = not plan or v48.cost < plan.cost or v48.family.bicycle and v48.t <= plan.t + 0.15
					end
				else
					v49 = false
				end

				if v49 then
					if v48.family.bicycle then
						pick = {
							family = v48.family,
							label = v48.family.label,
							errorScale = Bicycle.errorScale(v48, vel.Magnitude)
						}
					elseif v48.family.dive then
						pick = {
							family = v48.family,
							label = v48.family.label,
							errorScale = Dive.errorScale(v48, vel.Magnitude),
							exact = true
						}
					else
						pick = {
							family = v48.family,
							label = Header.label(v48, data.intent),
							errorScale = Header.errorScale(v48, vel.Magnitude),
							exact = true
						}
					end

					plan = v48
					ground = false
				end
			end

			if not plan then
				return nil
			end

			count += 1
			local v46 = {
				id = count,
				plan = plan,
				pick = pick,
				family = pick.family,
				intent = data.intent,
				charge = data.charge,
				aim = 0,
				view = 0,
				free = true,
				ground = 0,
				probe = 0,
				struck = false,
				strikeAt = nil,
				replans = nil
			}
			local aim

			if plan.family.bicycle and v32 then
				aim = v32
			else
				aim = if plan.family.header then v30 else v27
			end

			v46.aim = aim
			v46.view = data.view

			v46.ground = ground
			v46.probe = probe
			return v46
		end

		local function paceOf(data)
			if MatchLink.isLocal() then
				return nil
			end

			local v21 = nil

			if isStudio then
				local shotPaceTest = workspace:GetAttribute("ShotPaceTest")

				if shotPaceTest == false then
					return nil
				end

				if type(shotPaceTest) == "number" then
					v21 = shotPaceTest
				end
			end

			local success, result = pcall(
				Strike.paceFor,
				data.intent,
				data.family,
				data.pick,
				data.aim,
				root.AssemblyLinearVelocity,
				v21
			)

			if success and type(result) == "number" then
				return result
			end

			return nil
		end

		local function solve(data, from: Vector3, ball, value: number?)
			local plan = data.plan
			local groundBallY = BallView.groundBallY(from)

			local aim = data.aim

			local v21 = aim.kickLaunch and not data.family.header and {
				kind = "Loft",
				dir = aim.dir,
				launch = aim.kickLaunch,
				atGoal = aim.atGoal,
				height = aim.height
			} or aim

			local dir = v21.dir
			local point = v21.point

			if v21.kind == "Point" and point and v21.lineX and math.abs(dir.X) > 0.001 then
				local v22 = (v21.lineX - from.X) / dir.X

				if v22 > 0 then
					point = Vector3.new(v21.lineX, point.Y, from.Z + dir.Z * v22)
				end
			elseif v21.kind == "Point" and point then
				dir = unit(flat(point - from), dir) -- inferred equivalent call
			end

			local charge = data.charge
			local launch

			if not data.family.header then
				launch = v21.launch
			end

			if v21.lob and not data.family.header then
				local _
				_, charge, launch = Select.lob(data.charge, data.family)
			end

			local solve2 = Strike.solve
			local v22 = {
				family = data.family,
				charge = charge,
				foot = plan.leg,
				from = from,
				groundY = groundBallY,
				aim = 0,
				P = 0,
				errorScale = 0,
				rng = 0,
				maxLaunch = 0,
				straight = 0,
				exact = 0,
				curve = 0,
				pace = 0
			}

			local aim2 = {
				kind = v21.kind,
				dir = dir,
				point = point,
				loft = v21.loft,
				distance = v21.distance,
				launch = launch,
				rise = 0
			}
			local rise

			if not data.family.header then
				rise = v21.rise
			end

			aim2.rise = rise
			v22.aim = aim2

			v22.P = Flight.params(ball)
			v22.errorScale = data.pick.errorScale
			v22.rng = Random.new(v11)
			v22.maxLaunch = data.pick.maxLaunch
			v22.straight = data.pick.straight
			v22.exact = data.pick.exact
			local curve

			if module2 and not data.family.header then
				curve = module2.spin() + (value or 0)
			end

			v22.curve = curve
			local pace

			if type(data.pace) == "number" then
				pace = data.pace
			end

			v22.pace = pace
			return solve2(v22)
		end

		local function previewOf(state, from: Vector3, follow: boolean, turn: boolean)
			local ball = BallView.getBall()

			if not ball then
				return nil
			end

			if state.pace == nil and state.intent then
				state.pace = paceOf(state) or false
			end

			local v21 = solve(state, from, ball)
			return {
				from = from,
				vel = v21.vel,
				spin = v21.spin,
				follow = follow,
				turn = turn
			}
		end

		local function reflash(data, ball: Vector3, vel: Vector3, spin: Vector3, flag: boolean): boolean
			local flash = data.flash

			if
				not flash
				or MatchLink.isLocal()
				or (ball - flash.from).Magnitude <= 0.05
				and (vel - flash.vel).Magnitude <= 0.01
				and (spin - flash.spin).Magnitude <= 0.01
			then
				return true
			end

			local now2 = os.clock()

			if not flag and now2 - flash.sentAt < 0.05 then
				return false
			end

			local net = Shared:FindFirstChild("Net")
			local reShotFlashUpdate = net and net:FindFirstChild("RE/ShotFlashUpdate")

			if not (reShotFlashUpdate and reShotFlashUpdate:IsA("RemoteEvent")) then
				return true
			end

			flash.from = ball
			flash.vel = vel
			flash.spin = spin
			flash.sentAt = now2
			reShotFlashUpdate:FireServer({ id = data.id, ball = ball, vel = vel, spin = spin })
			return true
		end

		local function flashCheck(data)
			local flash = data.flash

			if not flash then
				return
			end

			local curve

			if module2 and not data.family.header then
				curve = module2.spin()
			end

			if curve == flash.curve and data.plan.ball == flash.ball then
				return
			end

			local ball = BallView.getBall()

			if not ball then
				return
			end

			local success, result = pcall(solve, data, data.plan.ball, ball)

			if
				success
				and type(result) == "table"
				and typeof(result.vel) == "Vector3"
				and typeof(result.spin) == "Vector3"
				and reflash(data, data.plan.ball, result.vel, result.spin, false)
			then
				local ball2 = data.plan.ball
				flash.curve = curve
				flash.ball = ball2
			end
		end

		local function strike(p, p2, _: number)
			local ball = BallView.getBall()

			if not ball then
				return false
			end

			local plan = p.plan
			local sample = BallPath.sample(p2.seg, plan.t, p2.P)
			local v21 = solve(p, sample, ball)
			pcall(reflash, p, sample, v21.vel, v21.spin, true)
			return DribbleClient.strike(sample, v21.vel, v21.spin, p.family.name, plan.t)
		end

		local function strikeFree(data)
			local ball = BallView.getBall()

			if not ball then
				return false
			end

			local plan = data.plan
			local freeSim = BallView.freeSim()
			local v21

			if freeSim and freeSim.t >= plan.t then
				v21 = BallView.freeSample(plan.t)
			else
				v21 = data.probe:sample(plan.t)
			end

			local v22 = solve(data, v21, ball)
			pcall(reflash, data, v21, v22.vel, v22.spin, true)
			return DribbleClient.strikeFree(v21, v22.vel, v22.spin, data.family.name, plan.t)
		end

		local function stillOn(p, p2: number) -- 2 equivalent calls inferred from this helper
			local v21 = freeBall()

			if not v21 then
				return nil
			end

			local state = v21.state

			if (p.probe:sample(state.t) - state.pos).Magnitude > 0.15 then
				return nil
			end

			return p2 - v21.shift
		end

		local function begin(state)
			v8 = state
			local pace

			if state.paceAs == nil then
				pace = paceOf(state)
			else
				pace = state.paceAs
			end

			if type(pace) ~= "number" or not (pace > 0 and pace < 1) then
				pace = false
			end

			state.pace = pace
			local shift = 0

			if state.free then
				shift = select(2, BallView.freeSim()) or 0
				DribbleClient.holdFree(state.plan.t + shift + 0.12)

				if BallView.shiftWhen then
					shift = BallView.shiftWhen(state.plan.t)
				end
			else
				DribbleClient.holdTouches(state.plan.t + 0.12)
			end

			local vel = nil
			local spin = nil
			local ball = BallView.getBall()

			local ball2 = state.plan.ball
			local v21 = 0
			local shotFlashMoveTest

			if isStudio then
				shotFlashMoveTest = workspace:GetAttribute("ShotFlashMoveTest")
			end

			if typeof(shotFlashMoveTest) == "Vector3" and typeof(ball2) == "Vector3" then
				ball2 += Vector3.new(shotFlashMoveTest.X, 0, shotFlashMoveTest.Z)
				v21 = shotFlashMoveTest.Y
			end

			state.flash = nil

			if ball and typeof(ball2) == "Vector3" then
				local success, result = pcall(solve, state, ball2, ball, v21)

				if
					success
					and type(result) == "table"
					and typeof(result.vel) == "Vector3"
					and typeof(result.spin) == "Vector3"
				then
					vel = result.vel
					spin = result.spin

					local flash = {
						from = ball2,
						vel = result.vel,
						spin = result.spin,
						sentAt = -1e999,
						ball = state.plan.ball,
						curve = 0
					}
					local curve

					if module2 and not state.family.header then
						curve = module2.spin() + v21
					end

					flash.curve = curve
					state.flash = flash
				end
			end

			local v22 = {
				id = state.id,
				leg = state.plan.leg,
				t = state.plan.t,
				shift = shift,
				ball = ball2,
				dir = state.aim.dir,
				family = state.family.name,
				power = state.charge,
				plant = state.plan.plant,
				plantYaw = state.plan.plantYaw,
				plantAt = state.plan.plantAt,
				lift = 0,
				apex = 0,
				n = 0,
				ballVel = 0,
				from = 0,
				sent = 0,
				vel = 0,
				spin = 0,
				pace = 0
			}
			local lift

			if state.family.header then
				lift = state.plan.lift
			end

			v22.lift = lift
			local apex

			if state.family.header then
				apex = state.plan.apex
			end

			v22.apex = apex
			local v23

			if state.family.header then
				v23 = state.plan.n
			end

			v22.n = v23
			local ballVel

			if state.family.bicycle then
				ballVel = state.plan.ballVel
			end

			v22.ballVel = ballVel
			local from

			if state.family.header then
				from = root.Position
			end

			v22.from = from
			local sent

			if state.family.header then
				sent = now() -- inferred equivalent call
			end

			v22.sent = sent

			v22.vel = vel
			v22.spin = spin
			local pace2

			if state.pace then
				pace2 = state.pace
			end

			v22.pace = pace2
			route:FireServer(v22)
		end

		local function headerSpec(data, at: number)
			local plan = data.plan
			return {
				id = data.id,
				leg = plan.leg,
				at = at,
				ball = plan.ball,
				dir = plan.dir,
				family = data.family,
				power = data.charge,
				plant = plan.plant,
				plantYaw = plan.plantYaw,
				plantAt = plan.plantAt,
				lift = plan.lift,
				apex = plan.apex,
				n = plan.n,
				g = Header.gravity(data.family),
				ballVel = plan.ballVel
			}
		end

		local function coming(): boolean -- 2 equivalent calls inferred from this helper
			local freeState, v21 = BallView.freeState()

			if freeState then
				return freeState.Y - BallView.groundBallY(freeState) > 0.5
					or math.abs(v21.Y) > 3
					or flat(v21).Magnitude > 3 -- inferred equivalent call
			end

			return false
		end

		local function steerTo(vector3: Vector3, p: number) -- 10 equivalent calls inferred from this helper
			local magnitude = vector3.Magnitude

			if magnitude < 0.001 then
				controllerManager.MovingDirection = Vector3.new(0, 0, 0)
				return
			end

			if magnitude <= p then
				controllerManager.MovingDirection = vector3 / p
				return
			end

			controllerManager.BaseMoveSpeed = magnitude
			controllerManager.MovingDirection = vector3 / magnitude
		end

		local function settling() -- 3 equivalent calls inferred from this helper
			local v21 = v17
			local kickS = v16.kickS
			local v22

			if v21 == nil then
				return false
			end

			v22 = v21.holding

			if v22 then
				if kickS == nil or kickS.id ~= v21.id then
					return false
				end

				return not kickS.done and kickS.stageP ~= "planted"
			end

			return v22
		end

		local function updateSet(p, freshAt: number, p2: number, vector3: Vector3, baseMoveSpeed: number)
			local charge = Rules.charge((math.max(os.clock() - p.since, Rules.Charge.MinTap)))
			local v21 = v17
			local v22 = settling() -- inferred equivalent call
			local _, v23 = BallView.freeSim()
			local shift = v23 or 0
			local v24 = freshAt - shift

			local why = isStudio and {} or nil
			local lastK

			if v21 then
				if v21.header then
					local v25 = {
						intent = p.intent,
						charge = charge,
						families = airFor(p.intent), -- inferred equivalent call
						maxLead = 1.2,
						prefer = v21.family,
						keep = 0
					}
					local keep

					if v21.plan and freshAt - (v21.freshAt or 0) < 0.1 then
						keep = v21.plan
					end

					v25.keep = keep
					lastK = planFree(v25, freshAt, p2)
				else
					lastK = planFree({
						intent = p.intent,
						charge = charge,
						families = not v21.ground and { v21.family } or nil,
						ground = v21.ground,
						foot = v21.leg,
						anyPlant = true,
						maxLead = 1.2,
						why = why
					}, freshAt, p2)
				end

				if not lastK and not v21.header and v21.lastK and freshAt - (v21.freshAt or 0) < 0.1 then
					local t = v21.plan.t

					if v24 + 0.05 < t then
						lastK = v21.lastK
					end
				end
			end

			local kickS = v16.kickS
			local v25

			if v21 == nil then
				v25 = false
			else
				v25 = v21.holding

				if v25 then
					if kickS == nil or kickS.id ~= v21.id then
						v25 = false
					else
						v25 = not kickS.done and kickS.stageP == "planted"
					end
				end
			end

			if not v22 then
				local v26 = planFree({
					intent = p.intent,
					charge = charge,
					anyPlant = true,
					noHeaders = true,
					why = why
				}, freshAt, p2)
				local v27

				if v21 and v21.header then
					v27 = v26
				else
					v27 = planFree(
						{
							intent = p.intent,
							charge = charge,
							families = airFor(p.intent), -- inferred equivalent call
							maxLead = 1.2
						},
						freshAt,
						p2
					)

					if v27 then
						if v26 then
							local v28

							if v27.family.dive then
								v28 = Dive.over(v27.plan, v26.plan)
							else
								v28 = v27.plan.t <= v26.plan.t
							end

							if not v28 then
								v27 = v26
							end
						end
					else
						v27 = v26
					end
				end

				local keep = Rules.DivingHeader.Keep
				local v28

				if v27 == nil or lastK == nil then
					v28 = false
				elseif v27.family.dive and not lastK.family.dive then
					v28 = Dive.over(v27.plan, lastK.plan, -keep)
				elseif lastK.family.dive and not v27.family.dive then
					v28 = not Dive.over(lastK.plan, v27.plan, keep)
				else
					v28 = v27.plan.t < lastK.plan.t - 0.15
				end

				if not lastK or v27 and v28 and (not v25 or v27.plan.leg == v21.leg and not v27.family.header) then
					if isStudio and lastK and v27 then
						instance:SetAttribute(
							"KickDebugSwap",
							string.format(
								"%.2f %s leg %d in %.2f -> %s leg %d in %.2f",
								freshAt,
								lastK.family.name,
								lastK.plan.leg,
								lastK.plan.t - v24,
								v27.family.name,
								v27.plan.leg,
								v27.plan.t - v24
							)
						)
					end

					lastK = v27
				end
			end

			if lastK then
				local plan = lastK.plan
				local family = lastK.family
				local header = family.header == true
				local ground = lastK.ground == true

				if v21 then
					local v26

					if header then
						v26 = not v21.header
					else
						v26 = v21.header
							or v21.leg ~= plan.leg
							or (v21.ground == true) ~= ground
							or not ground and v21.family ~= family.name
					end

					if v26 then
						if isStudio then
							instance:SetAttribute(
								"KickDebug",
								string.format(
									"%.2f set started again: %s leg %d -> %s leg %d",
									freshAt,
									v21.family,
									v21.leg,
									family.name,
									plan.leg
								)
							)
						end

						stopHold(v21, true) -- inferred equivalent call
						v21 = nil
					end
				end

				if not v21 then
					v21 = {
						id = lastK.id,
						leg = plan.leg,
						family = family.name,
						label = lastK.pick.label,
						holding = false,
						header = header,
						ground = ground
					}
					v17 = v21

					if isStudio then
						instance:SetAttribute(
							"KickDebugSet",
							string.format(
								"%.2f set for %s leg %d, strike in %.2f%s",
								freshAt,
								family.name,
								plan.leg,
								plan.t - (freshAt - (select(2, BallView.freeSim()) or 0)),
								not header and "" or " | " .. tostring(v20)
							)
						)
					end
				end

				v21.family = family.name
				v21.label = lastK.pick.label

				if plan ~= v21.plan then
					v21.freshAt = freshAt
				end

				v21.plan = plan
				v21.lastK = lastK
				v21.aim = lastK.aim

				DribbleClient.holdFree(plan.t + shift + 0.12)

				if header then
					local turn

					if not GameCamera.isLocked() then
						turn = rules.Turn
					end

					steerTo( -- inferred equivalent call
						Header.assist(
							plan,
							v24,
							flat(root.Position), -- inferred equivalent call
							flat(root.AssemblyLinearVelocity), -- inferred equivalent call
							vector3,
							baseMoveSpeed,
							groundController.AccelerationTime,
							groundController.DecelerationTime,
							turn
						),
						baseMoveSpeed
					)

					if turn then
						controllerManager.FacingDirection = plan.face
					end
				else
					local v26 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
					local v27 = flat(root.Position) -- inferred equivalent call
					local turn

					if not GameCamera.isLocked() then
						turn = rules.Turn
					end

					local kickS2 = v16.kickS
					local keepPlant = Families[v21.holdFamily or family.name].keepPlant or 0.7
					local v28

					if
						v21.holding
						and kickS2
						and kickS2.id == v21.id
						and kickS2.stageP == "planted"
						and kickS2.plantAt
					then
						if flat(kickS2.plantAt - plan.plant).Magnitude <= keepPlant then -- inferred equivalent call
							if v21.stayFor ~= v21.id then
								v21.stayFor = v21.id
								v21.stayHip = plan.hip
							end

							v28 = { t = plan.t, hip = v21.stayHip, family = plan.family }
						else
							v28 = plan
						end
					else
						v28 = plan
					end

					steerTo( -- inferred equivalent call
						Plan.assist(
							v28,
							v24,
							v27,
							v26,
							vector3,
							baseMoveSpeed,
							groundController.AccelerationTime,
							groundController.DecelerationTime,
							turn
						),
						baseMoveSpeed
					)

					if turn then
						local v29

						if plan.face then
							v29 = plan.face
						elseif v26.Magnitude > 2 then
							v29 = v26.Unit + lastK.aim.dir
						else
							v29 = lastK.aim.dir
						end

						controllerManager.FacingDirection = unit(flat(v29), lastK.aim.dir) -- inferred equivalent call
					end

					local magnitude = flat(v27 - plan.hip).Magnitude -- inferred equivalent call

					if v21.holding then
						if magnitude > 2.4 or v26.Magnitude > 9 then
							stopHold(v21, true) -- inferred equivalent call
						elseif kickS2 and kickS2.id == v21.id and kickS2.stageP == "planted" and kickS2.plantAt then
							if keepPlant < flat(kickS2.plantAt - plan.plant).Magnitude then -- inferred equivalent call
								count += 1
								v21.id = count
								v21.holdFamily = family.name
							elseif v21.holdFamily ~= family.name then
								count += 1
								v21.id = count
								v21.holdFamily = family.name
							end
						elseif v21.holdFamily ~= family.name then
							count += 1
							v21.id = count
							v21.holdFamily = family.name
						end
					elseif magnitude < 1.2 and v26.Magnitude < 6 and (not ground or plan.t - v24 <= 0.6) then
						v21.holding = true
						count += 1
						v21.id = count
						v21.holdFamily = family.name
					end

					if not v21.holding then
						return
					end

					local family2 = Families[v21.holdFamily or family.name]
					v16.kick = {
						id = v21.id,
						hold = true,
						leg = plan.leg,
						at = plan.t - v24,
						ball = plan.ball,
						dir = lastK.aim.dir,
						family = family2,
						power = charge,
						plant = plan.plant,
						plantYaw = plan.plantYaw,
						plantAt = plan.plantAt
					}

					if v21.sent ~= v21.id then
						v21.sent = v21.id
						route:FireServer({
							id = v21.id,
							hold = true,
							leg = plan.leg,
							t = plan.t,
							shift = shift,
							ball = plan.ball,
							dir = lastK.aim.dir,
							family = family2.name,
							power = charge,
							plant = plan.plant,
							plantYaw = plan.plantYaw,
							plantAt = plan.plantAt
						})
					end
				end
			elseif not v22 then
				if isStudio and v21 then
					local v26 = {}

					for k, v27 in why do
						table.insert(v26, k .. " " .. v27)
					end

					instance:SetAttribute(
						"KickDebug",
						string.format("%.2f set ended, nothing fits: %s", freshAt, table.concat(v26, ", "))
					)
				end

				endSet(true) -- inferred equivalent call
			end
		end

		maid:BindToRenderStep("KickStrike" .. v15, Enum.RenderPriority.Input.Value + 1, function()
			local v21 = v8

			if not v21 or v21.struck then
				return
			end

			if v21.free then
				local _, v22 = BallView.freeSim()
				local bodyState = instance:GetAttribute("BodyState")

				if
					not (now() - v22 < v21.plan.t) -- inferred equivalent call
					and (bodyState == nil or bodyState == "Animated")
					and stillOn(v21, now()) -- inferred equivalent call
					and strikeFree(v21)
				then
					v21.struck = true
					v21.strikeAt = now() -- inferred equivalent call
					v16.kick = nil
				end
			else
				if now() < v21.plan.t then -- inferred equivalent call
					return
				end

				local bodyState = instance:GetAttribute("BodyState")
				local v22 = DribbleClient.kickState()

				if
					bodyState ~= nil and bodyState ~= "Animated"
					or not v22
					or v22.seg.pid ~= v21.seg.pid
					or v22.seg.seq ~= v21.seg.seq
				then
					return
				end

				if strike(v21, v22, now()) then
					v21.struck = true
					v21.strikeAt = v21.plan.t
					v16.kick = nil
				end
			end
		end)

		maid:BindToRenderStep("KickControl" .. v15, Enum.RenderPriority.Input.Value + 3, function(p: number)
			local v21 = now() -- inferred equivalent call
			local v22 = DribbleClient.kickState()

			local v23 = v9

			if v23 and not v8 then
				v9 = nil

				if
					v23.intent ~= "Pass"
					and v23.intent ~= "Lead"
					and v23.intent ~= "Lob"
					and v23.button ~= "A"
					and v23.button ~= "RT"
					or BallSide.get() ~= "Opponent"
				then
					press(v23.intent, v23.button, v23.kick)
				end
			end

			local baseMoveSpeed = controllerManager.BaseMoveSpeed
			local v24 = flat(controllerManager.MovingDirection) * baseMoveSpeed -- inferred equivalent call
			local v25 = v22 ~= nil or (v8 ~= nil and not v8.struck or BallSide.firstToBall())

			if v25 ~= v14 and not UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, crossButton()) then
				v14 = v25
				kickWithBall:SetEnabled(v25)
			end

			local bodyState = instance:GetAttribute("BodyState")
			local v26

			if bodyState == nil then
				v26 = false
			else
				v26 = bodyState ~= "Animated"
			end

			local v27 = v6

			if v27 then
				local charge = Rules.charge(os.clock() - v27.since)
				local label = "SHOT"
				local v28

				if v22 then
					v28 = BallPath.sample(v22.seg, v21, v22.P)
				else
					v28 = root.Position
				end

				local v29 = unit(flat(root.CFrame.LookVector), Vector3.new(0, 0, -1)) -- inferred equivalent call
				local aim = aimNow(v27.intent, v28, v29)
				v10 = aim.height
				local v30

				if module == nil then
					v30 = false
				else
					v30 = module.due()
				end

				local v31 = nil
				local charge2

				if v30 then
					charge2 = Rules.charge((math.max(os.clock() - v27.since + module.lead(), Rules.Charge.MinTap)))
				else
					charge2 = charge
				end

				if v22 then
					local v32 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
					local groundBallY = BallView.groundBallY(v28)
					local pick = Select.pick(situation(v27.intent, aim, charge, 2, v32, v28.Y, groundBallY, true))
					label = pick.label

					if v30 then
						if charge2 ~= charge then
							pick = Select.pick(situation(v27.intent, aim, charge2, 2, v32, v28.Y, groundBallY, true))
						end

						local foot = pick.foot or 2

						v31 = previewOf({
							plan = { leg = foot },
							aim = aim,
							family = pick.family,
							charge = charge2,
							pick = pick,
							intent = v27.intent
						}, v28, true, true)
					end
				elseif v17 then
					label = v17.label
					local lastK = v17.lastK

					if v30 and lastK then
						v31 = previewOf({
							plan = lastK.plan,
							aim = lastK.aim,
							family = lastK.family,
							charge = charge2,
							pick = lastK.pick,
							intent = v27.intent
						}, lastK.plan.ball, false, false)
					end
				else
					if v27.intent ~= "Shoot" then
						if v27.intent == "Lead" then
							label = "THROUGH"
						elseif v27.intent == "Lob" then
							label = Select.lob(charge) == "Chip" and "CHIP" or "LOB"
						else
							label = aim.kind == "Loft" and "HIGH PASS" or "PASS"
						end
					end

					if v30 then
						local v32 = root.Position + v29 * rules.Pickup.SettleAhead
						local vector3 = Vector3.new(v32.X, BallView.groundBallY(v32), v32.Z)
						local aim2 = aimNow(v27.intent, vector3, v29)
						local v37 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
						local v38 = situation(v27.intent, aim2, charge2, 2, v37, vector3.Y, vector3.Y, true)
						local pick = Select.pick(v38)
						v31 = previewOf({
							plan = {
								leg = pick.foot or 2
							},
							aim = aim2,
							family = pick.family,
							charge = charge2,
							pick = pick,
							intent = v27.intent
						}, vector3, false, true)

						if v31 then
							v31.root = root.Position
						end
					end
				end

				local hands = KickClient.hands
				local v32

				if hands then
					v32 = hands.label(v27.intent)
				end

				if v32 then
					if v30 and hands and hands.preview then
						v31 = hands.preview(v27.intent, charge2)
						label = v32
					else
						label = v32
						v31 = nil
					end
				end

				if v30 then
					module.show(v31)
				end

				v27.label = label
				KickUI.showMeter(charge, label, Rules.Charge.MaxBand <= charge, root.Position, v10)
			elseif v8 and not v8.struck then
				KickUI.showMeter(v8.charge, v8.pick.label, v8.charge >= Rules.Charge.MaxBand, root.Position, v10)
			elseif v7 then
				KickUI.showMeter(v7.charge, v7.label, v7.charge >= Rules.Charge.MaxBand, root.Position, v10)
			else
				KickUI.hideMeter()
			end

			if module and not v27 then
				module.hide()
			end

			if v26 then
				cancel2(true) -- inferred equivalent call
				v7 = nil
				v18 = nil
				v19 = nil
			else
				local v28 = v19

				if v28 and v28.at <= v21 then
					v19 = nil
					v18 = nil
					startFall(v28)
				end

				local v29

				if KickClient.hands == nil then
					v29 = false
				else
					v29 = KickClient.hands.holding()
				end

				if v29 then
					v7 = nil
				end

				local v30 = not (v8 or v22 or v29) and coming() -- inferred equivalent call

				if v27 and v30 then
					updateSet(v27, v21, p, v24, baseMoveSpeed)
				elseif v17 and not (v30 and v7) then
					if isStudio then
						instance:SetAttribute(
							"KickDebug",
							string.format(
								"%.2f set ended: held %s, kicking %s, ball at the feet %s, coming %s, armed %s",
								v21,
								tostring(v27 ~= nil),
								tostring(v8 ~= nil),
								tostring(v22 ~= nil),
								tostring(coming()), -- inferred equivalent call
								(tostring(v7 ~= nil))
							)
						)
					end

					endSet(true) -- inferred equivalent call
				end

				local v31 = v7

				if v31 and not (v8 or v18) then
					if v31.untilT < v21 and (not (v21 - v31.since < 2.5) or v22 == nil and not comingToBody(v21)) then
						v7 = nil
						endSet(true) -- inferred equivalent call
					elseif not settling() then -- inferred equivalent call
						local v32 = v17
						local v33 = nil
						local why = isStudio and {} or nil

						if v22 then
							v33 = planKick(v31, v22, v21, p)
						else
							if v32 and v32.header then
								v33 = planFree({
									intent = v31.intent,
									charge = v31.charge,
									view = v31.view,
									families = airFor(v31.intent), -- inferred equivalent call
									maxLead = 1.2,
									prefer = v32.family
								}, v21, p)
							elseif v32 then
								local kickS = v16.kickS
								local plantAt

								if
									v32.holding
									and kickS
									and kickS.id == v32.id
									and not kickS.done
									and kickS.stageP == "planted"
								then
									plantAt = kickS.plantAt
								end

								v33 = planFree({
									intent = v31.intent,
									charge = v31.charge,
									view = v31.view,
									families = not v32.ground and { v32.family } or nil,
									ground = v32.ground,
									foot = v32.leg,
									anyPlant = plantAt ~= nil,
									minLead = plantAt and 0.2 or nil,
									why = why
								}, v21, p)

								if not v33 and plantAt then
									v33 = planFree({
										intent = v31.intent,
										charge = v31.charge,
										view = v31.view,
										families = not v32.ground and { v32.family } or nil,
										ground = v32.ground,
										foot = v32.leg,
										anyPlant = true,
										why = why
									}, v21, p)
								end

								if
									v33
									and plantAt
									and flat(plantAt - v33.plan.plant).Magnitude > (v33.family.keepPlant or 0.7) -- inferred equivalent call
								then
									v33 = nil
								end
							end

							local v35 = planFree(v31, v21, p)
							local v36

							if v32 == nil then
								v36 = false
							else
								v36 = not v32.header and v32.holding

								if v36 then
									if v16.kickS == nil or v16.kickS.id ~= v32.id then
										v36 = false
									else
										v36 = v16.kickS.stageP == "planted"
									end
								end
							end

							if
								not v33
								or v35
								and v35.plan.t < v33.plan.t - 0.15
								and (not v36 or v35.plan.leg == v32.leg and not v35.family.header)
							then
								v33 = v35
							end
						end

						if v33 then
							v7 = nil
							v33.replans = v31.replans

							v33.paceAs = v31.pace

							v17 = nil
							begin(v33)
						elseif isStudio and v32 and why and next(why) then
							local v35 = {}

							for k, v36 in why do
								table.insert(v35, k .. " " .. v36)
							end

							v32.dbgWhy = string.format(
								"(%s leg %d, holding %s): %s",
								v32.family,
								v32.leg,
								tostring(v32.holding),
								table.concat(v35, ", ")
							)
						end
					end

					local v32 = v17

					if
						v7
						and v32
						and not v32.header
						and v32.plan
						and v32.plan.t < v21 - (select(2, BallView.freeSim()) or 0) + 0.2
					then
						if isStudio then
							instance:SetAttribute(
								"KickDebug",
								string.format(
									"%.2f let go too late for the set, settling %s %s",
									v21,
									tostring(settling()), -- inferred equivalent call
									(tostring(v32.dbgWhy))
								)
							)
						end

						endSet(true) -- inferred equivalent call
					end

					local v33 = v17

					if v33 and not v8 and v33.plan and not v33.header then
						local _, v34 = BallView.freeSim()
						local v35 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
						local assist = Plan.assist
						local plan = v33.plan
						local v36 = v21 - (v34 or 0)
						local v37 = flat(root.Position) -- inferred equivalent call
						local accelerationTime = groundController.AccelerationTime
						local decelerationTime = groundController.DecelerationTime
						local v38

						if not GameCamera.isLocked() then
							v38 = rules.Turn
						end

						steerTo( -- inferred equivalent call
							assist(plan, v36, v37, v35, v24, baseMoveSpeed, accelerationTime, decelerationTime, v38),
							baseMoveSpeed
						)
					end
				end

				local v32 = v8

				if not v32 then
					return
				end

				local function steer(vector3: Vector3)
					steerTo(vector3, baseMoveSpeed) -- inferred equivalent call
				end

				if v32.struck or not v32.free then
					if not v32.struck then
						if v22 and v22.seg.pid == v32.seg.pid then
							if v22.seg.seq ~= v32.seg.seq then
								local sample = BallPath.sample(v22.seg, v32.plan.t, v22.P)
								local magnitude = (sample - v32.plan.ball).Magnitude

								if isStudio then
									instance:SetAttribute(
										"KickDebug",
										string.format(
											"%.2f the dribble's path changed before the strike, the ball %.2f off: %s",
											v21,
											magnitude,
											magnitude <= 2.5 and "kept" or "planned again"
										)
									)
								end

								if magnitude > 2.5 then
									cancel2(true) -- inferred equivalent call
									v7 = {
										intent = v32.intent,
										charge = v32.charge,
										untilT = v21 + Rules.Kick.ArmedFor,
										since = v21,
										label = v32.pick.label,
										view = v32.view,
										pace = v32.pace or false
									}
									return
								else
									local clone2 = table.clone(v32.plan)
									clone2.hip += flat(sample - clone2.ball) -- inferred equivalent call
									clone2.ball = sample
									v32.plan = clone2
									v32.seg = v22.seg
									DribbleClient.holdTouches(v32.plan.t + 0.12)
								end
							end

							local plan = v32.plan
							pcall(flashCheck, v32)

							if plan.t <= v21 then
								if strike(v32, v22, v21) then
									v32.struck = true
									v32.strikeAt = plan.t
									v16.kick = nil
								else
									cancel2(true) -- inferred equivalent call
									return
								end
							else
								local v33 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
								local assist = Plan.assist
								local v34 = flat(root.Position) -- inferred equivalent call
								local accelerationTime = groundController.AccelerationTime
								local decelerationTime = groundController.DecelerationTime
								local v35

								if not GameCamera.isLocked() then
									v35 = rules.Turn
								end

								steerTo( -- inferred equivalent call
									assist(
										plan,
										v21,
										v34,
										v33,
										v24,
										baseMoveSpeed,
										accelerationTime,
										decelerationTime,
										v35,
										BallPath.sample(v22.seg, v21, v22.P)
									),
									baseMoveSpeed
								)

								if not GameCamera.isLocked() then
									local v36

									if plan.face then
										v36 = plan.face
									elseif v33.Magnitude > 2 then
										v36 = v33.Unit + v32.aim.dir
									else
										v36 = v32.aim.dir
									end

									controllerManager.FacingDirection = unit(flat(v36), v32.aim.dir) -- inferred equivalent call
								end

								v16.kick = {
									id = v32.id,
									leg = plan.leg,
									at = plan.t - v21,
									ball = plan.ball,
									dir = v32.aim.dir,
									family = v32.family,
									power = v32.charge,
									plant = plan.plant,
									plantYaw = plan.plantYaw,
									plantAt = plan.plantAt
								}
							end
						else
							cancel2(true) -- inferred equivalent call
							return
						end
					end
				else
					local v33 = stillOn(v32, v21) -- inferred equivalent call

					if v33 then
						local plan = v32.plan
						pcall(flashCheck, v32)

						if plan.t <= v33 then
							if strikeFree(v32) then
								v32.struck = true
								v32.strikeAt = v21
								v16.kick = nil
							else
								cancel2(true) -- inferred equivalent call
								return
							end
						elseif v32.family.header then
							local v34 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
							local locked = GameCamera.isLocked()

							if plan.rise > 0 and plan.takeoff <= v33 then
								if not v18 or v18.id ~= v32.id then
									local vel = Header.flightVel(plan, v33, flat(root.Position), v34) -- inferred equivalent call
									local v36 = { id = v32.id, vel = vel, face = 0, untilT = 0 }
									local face

									if not locked then
										face = plan.face
									end

									v36.face = face
									v36.untilT = v21 + (plan.takeoff + plan.air - v33)
									v18 = v36

									if v32.family.bicycle or v32.family.dive then
										local v38

										if v32.family.dive then
											v38 = Rules.DivingHeader.FallAfter
										else
											v38 = Rules.Bicycle.FallAfter
										end

										v19 = {
											plan = plan,
											family = v32.family,
											at = v21 + (plan.t - v33) + v38
										}
									end

									local assemblyLinearVelocity = root.AssemblyLinearVelocity
									root.AssemblyLinearVelocity = Vector3.new(vel.X, assemblyLinearVelocity.Y, vel.Z)
									local activeController = controllerManager.ActiveController
									controllerManager.ActiveController = nil
									controllerManager.ActiveController = activeController
									steerTo(vel, baseMoveSpeed) -- inferred equivalent call
								end
							else
								local assist = Header.assist
								local v35 = flat(root.Position) -- inferred equivalent call
								local accelerationTime = groundController.AccelerationTime
								local decelerationTime = groundController.DecelerationTime
								local v36

								if not locked then
									v36 = rules.Turn
								end

								steerTo( -- inferred equivalent call
									assist(
										plan,
										v33,
										v35,
										v34,
										v24,
										baseMoveSpeed,
										accelerationTime,
										decelerationTime,
										v36
									),
									baseMoveSpeed
								)
							end

							if not locked then
								controllerManager.FacingDirection = plan.face
							end

							v16.kick = headerSpec(v32, plan.t - v33)
						else
							local v34 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
							local assist = Plan.assist
							local v35 = flat(root.Position) -- inferred equivalent call
							local accelerationTime = groundController.AccelerationTime
							local decelerationTime = groundController.DecelerationTime
							local v36

							if not GameCamera.isLocked() then
								v36 = rules.Turn
							end

							steerTo( -- inferred equivalent call
								assist(plan, v33, v35, v34, v24, baseMoveSpeed, accelerationTime, decelerationTime, v36),
								baseMoveSpeed
							)

							if not GameCamera.isLocked() then
								local v37

								if plan.face then
									v37 = plan.face
								elseif v34.Magnitude > 2 then
									v37 = v34.Unit + v32.aim.dir
								else
									v37 = v32.aim.dir
								end

								controllerManager.FacingDirection = unit(flat(v37), v32.aim.dir) -- inferred equivalent call
							end

							v16.kick = {
								id = v32.id,
								leg = plan.leg,
								at = plan.t - v33,
								ball = plan.ball,
								dir = v32.aim.dir,
								family = v32.family,
								power = v32.charge,
								plant = plan.plant,
								plantYaw = plan.plantYaw,
								plantAt = plan.plantAt
							}
						end
					else
						cancel2(true) -- inferred equivalent call
						local replans = (v32.replans or 0) + 1

						if replans <= 3 and (not v18 or v18.id ~= v32.id) then
							v7 = {
								intent = v32.intent,
								charge = v32.charge,
								untilT = v21 + Rules.Kick.ArmedFor,
								since = v21,
								label = v32.pick.label,
								replans = replans,
								view = v32.view,
								pace = v32.pace or false
							}
						end

						return
					end
				end

				if v32.struck then
					local v33 = v21 - v32.strikeAt

					if v33 > 0.6 then
						v8 = nil
						return
					end

					steerTo(Plan.carry(v24, v32.family, v33, v32.plan.approach), baseMoveSpeed) -- inferred equivalent call
				end
			end
		end)

		maid:BindToRenderStep("KickAirLock" .. v15, Enum.RenderPriority.Input.Value + 4, function()
			local v21 = v18

			if not v21 then
				return
			end

			if now() >= v21.untilT then -- inferred equivalent call
				v18 = nil
				return
			end

			steerTo(v21.vel, controllerManager.BaseMoveSpeed) -- inferred equivalent call

			if v21.face and not GameCamera.isLocked() then
				controllerManager.FacingDirection = v21.face
			end
		end)
		return maid
	end

	local v15 = nil
	local function onCharacter(character)
		if v15 then
			v15:Destroy()
			v15 = nil
		end

		if character and character:HasTag("MannequinCharacter") then
			local v16 = control(character)

			if LocalPlayer.Character == character and not v15 then
				v15 = v16
			else
				v16:Destroy()
			end
		end
	end
	LocalPlayer:GetPropertyChangedSignal("Character"):Connect(function()
		onCharacter(LocalPlayer.Character)
	end)
	task.spawn(onCharacter, LocalPlayer.Character)

	local function onInputType(lastInputType) -- 1 equivalent call inferred from this helper
		local v16 = lastInputType.Name:sub(1, 7) == "Gamepad"
		KickUI.setToolsVisible(not v16)
	end
	UserInputService.LastInputTypeChanged:Connect(onInputType)
	onInputType(UserInputService:GetLastInputType()) -- inferred equivalent call
end

return KickClient