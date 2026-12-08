local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")

local MannequinAnimation = require(Shared:WaitForChild("Game"):WaitForChild("MannequinAnimation"))
local AirKnock = require((Shared:WaitForChild("Game"):WaitForChild("MannequinAnimation"):WaitForChild("AirKnock")))

local Net = require(Shared:WaitForChild("Net"))

local MatchLink = require((Shared:WaitForChild("Game"):WaitForChild("MatchLink")))
local Observers = require(Shared:WaitForChild("Observers"))
local Trove = require(Shared:WaitForChild("Trove"))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))

local KeeperDives = require((Shared:WaitForChild("Game"):WaitForChild("KeeperDives")))

local Tuning = MannequinAnimation.Tuning

local dribble = Shared:WaitForChild("Game"):WaitForChild("Dribble")
local Motion = require((dribble:WaitForChild("Motion")))
local Rules = require((dribble:WaitForChild("Rules")))

local MannequinClient = {}

local v = {}

local function ballPosition()
	local ballView = workspace:FindFirstChild("BallView")

	if ballView and ballView:IsA("BasePart") then
		return ballView.Position
	end

	local part = CollectionService:GetTagged("SoccerBall")[1]
	return if part and part:IsA("BasePart") then part.Position else nil
end

local function flat(vector3: Vector3) -- 21 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local v2 = { "CallLeft", "CallRight" }
local v3 = {
	{ kind = "Call", side = 1 },
	{ kind = "Call", side = 2 }
}
local function showCalls(instance, object)
	local call = instance:GetAttribute("Call")
	local v4 = type(call) ~= "number" and 0 or call

	object:setLayer(v2[1], bit32.btest(v4, 1) and 1 or 0, v3[1])
	object:setLayer(v2[2], bit32.btest(v4, 2) and 1 or 0, v3[2])
end

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local _ = {
	BallRange = 40,
	MeRange = 30,
	OffScreen = 0.05,
	Tiny = 1 / 30,
	TinyPixels = 40,
	Margin = 0.15,
	Height = 8.4
}

local function lodView()
	if workspace:GetAttribute("AnimLod") == false then
		return nil
	end

	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return nil
	end

	local viewportSize = currentCamera.ViewportSize
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local v4 = {
		cam = currentCamera,
		w = viewportSize.X,
		h = viewportSize.Y,
		mx = viewportSize.X * 0.15,
		my = viewportSize.Y * 0.15,
		scale = viewportSize.Y / (math.tan(math.rad(currentCamera.FieldOfView) / 2) * 2),
		me = 0,
		far = 0,
		lowWait = 0
	}
	local me

	if characterRoot and characterRoot:IsA("BasePart") then
		me = characterRoot.Position
	end

	v4.me = me
	v4.far = not module and 1e999 or module.bodyFar()
	v4.lowWait = not module and 0 or 1 / module.Config.BODY_RATE
	return v4
end

local function lodWait(instance, object, lookTarget: Vector3?, data)
	if
		object.physical
		or object.remote
		or object.blend
		or object.body
		or object.kick
		or object.poke
		or instance:GetAttribute("BodyState") ~= "Animated"
		or object._packets ~= nil and object:_packets(os.clock())
		or object.relayCopy ~= nil and not (object.relayOn or object:_relayStill())
	then
		return 0, false
	end

	local position = object.root.Position

	if lookTarget and (position - lookTarget).Magnitude < 40 or data.me and (position - data.me).Magnitude < 30 then
		return 0, false
	end

	local v4 = not ((position - (data.me or data.cam.Focus.Position)).Magnitude > data.far) and 0 or data.lowWait
	local worldToViewportPoint = data.cam:WorldToViewportPoint(position)

	if
		worldToViewportPoint.Z <= 0
		or worldToViewportPoint.X < -data.mx
		or worldToViewportPoint.X > data.w + data.mx
		or worldToViewportPoint.Y < -data.my
		or worldToViewportPoint.Y > data.h + data.my
	then
		return math.max(0.05, v4), true
	end

	return math.max(8.4 * data.scale / worldToViewportPoint.Z < 40 and 1 / 30 or 0, v4), false
end

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local function report(instance, p: string, result)
	local v4 = tostring(result)
	object2[instance] = p .. ": " .. (string.split(v4, "\n")[1] or v4)
	local now = os.clock()

	if now - (object[instance] or -1e999) < 5 then
		return
	end

	object[instance] = now
	warn(`MannequinClient: {p} {instance:GetFullName()} failed: {v4}`)
end

local function newAnimator(model)
	for _ = 1, 40 do
		local success, result = pcall(MannequinAnimation.new, model)

		if success then
			return result
		end

		report(model, "setting up", result)

		if not model.Parent then
			return nil
		end

		task.wait(0.25)
	end

	return nil
end

local v4 = { "LeftKnee", "RightKnee" }

local object3 = setmetatable({}, { __mode = "k" })
local v5 = 0

local function describe(folder, data)
	local function yes(p): string -- 13 equivalent calls inferred from this helper
		return if p then "y" else "n"
	end

	local root = data.root
	local leftShin = folder:FindFirstChild("LeftShin")
	local head = folder:FindFirstChild("Head")
	local leftKnee = data.skeleton and data.skeleton.byName.LeftKnee
	local constraint = leftKnee and leftKnee.constraint
	local assemblyLinearVelocity = root.AssemblyLinearVelocity
	return string.format(
		"state=%s physical=%s remote=%s glide=%s body=%s enabled=%s gait=%.1f stepped=%s lod=%.2f speed=%.1f age=%.2f kinematic=%s jointIn=%s shinJoined=%s shinRiding=%s headHidden=%.2f kick=%s poke=%s emote=%s error=%s",
		tostring(folder:GetAttribute("BodyState")),
		yes(data.physical), -- inferred equivalent call
		yes(data.remote), -- inferred equivalent call
		yes(data.glideCopy), -- inferred equivalent call
		yes(data.body), -- inferred equivalent call
		yes(data.enabled), -- inferred equivalent call
		data.gaitSpeed or -1,
		yes(data.stepped), -- inferred equivalent call
		data.lodSince or 0,
		Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude,
		root.ReceiveAge,
		yes(constraint and constraint.IsKinematic), -- inferred equivalent call
		yes(constraint and constraint:IsDescendantOf(folder)), -- inferred equivalent call
		yes(leftKnee and leftKnee.child == leftShin), -- inferred equivalent call
		yes(leftShin and leftShin:IsA("BasePart") and leftShin.AssemblyRootPart == root), -- inferred equivalent call
		not (head and head:IsA("BasePart")) and -1 or head.LocalTransparencyModifier,
		yes(data.kickS and not data.kickS.done), -- inferred equivalent call
		yes(data.pokeS and not data.pokeS.done), -- inferred equivalent call
		yes(folder:GetAttribute("Emote") ~= nil), -- inferred equivalent call
		object2[folder] or "none"
	)
end

local function kneesOff(p)
	local maxValue = 0

	for _, v6 in v4 do
		local v7 = p.skeleton and p.skeleton.byName[v6]
		local constraint = v7 and v7.constraint

		if constraint and constraint.IsKinematic and constraint.Attachment0 and constraint.Attachment1 then
			local _, v8 = (constraint.Attachment0.WorldCFrame * constraint.Transform):ToObjectSpace(constraint.Attachment1.WorldCFrame):ToAxisAngle()
			maxValue = math.max(maxValue, (math.deg((math.abs(v8)))))
		else
			return 0
		end
	end

	return maxValue
end

local v6 = {}
local function rejoin(folder, root): boolean
	local cameraFocus = folder:FindFirstChild("CameraFocus")

	if v6[folder] or not (cameraFocus and cameraFocus:IsA("BasePart")) then
		return false
	end

	for _, weldConstraint in folder:GetDescendants() do
		if
			weldConstraint:IsA("WeldConstraint")
			and weldConstraint.Enabled
			and (weldConstraint.Part0 == cameraFocus or weldConstraint.Part1 == cameraFocus)
		then
			v6[folder] = { weld = weldConstraint, focus = cameraFocus, root = root }
			return true
		end
	end

	return false
end

local function stepRejoins()
	for k, v7 in v6 do
		if v7.offset then
			v6[k] = nil

			if v7.focus.Parent and v7.root.Parent then
				v7.focus.CFrame = v7.root.CFrame * v7.offset
			end

			v7.weld.Enabled = true
		else
			v7.offset = v7.root.CFrame:ToObjectSpace(v7.focus.CFrame)
			v7.weld.Enabled = false
		end
	end
end

local function remake(p, object4)
	if v[p] ~= object4 or not p.Parent then
		return
	end

	local success, result = pcall(MannequinAnimation.new, p)

	if not success then
		report(p, "making again", result)
		return
	end

	if v[p] ~= object4 then
		result:destroy()
		return
	end

	v[p] = result
	object4:destroy()
end

local function watchBodies(character)
	local now = os.clock()

	if now - v5 < 0.5 then
		return
	end

	v5 = now

	for folder, v7 in v do
		local playerFromCharacter = Players:GetPlayerFromCharacter(folder)
		local root = v7.root
		local leftShin = folder:FindFirstChild("LeftShin")
		local head = folder:FindFirstChild("Head")

		if not (folder ~= character and playerFromCharacter and leftShin and leftShin:IsA("BasePart")) then
			continue
		end

		if not (head and head:IsA("BasePart")) then
			continue
		end

		if
			not v7.remote
			and not v7.glideCopy
			and not v7.relayCopy
			and playerFromCharacter:GetAttribute("InTutorial") ~= true
			and Players.LocalPlayer:GetAttribute("InBotMatch") ~= true
			and head.LocalTransparencyModifier > 0.99
		then
			warn(`MannequinClient: {folder:GetFullName()} was hidden here with nothing hiding it, shown again ({describe(folder, v7)})`)

			for _, descendant in folder:GetDescendants() do
				if not ((descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant.LocalTransparencyModifier ~= 0) then
					continue
				end

				descendant.LocalTransparencyModifier = 0
			end
		end

		local position = root.Position
		local objectSpace = root.CFrame:ToObjectSpace(leftShin.CFrame)
		local v8 = object3[folder]

		if v8 then
			local v9 = Vector3.new(position.X - v8.pos.X, 0, position.Z - v8.pos.Z).Magnitude / math.max(now - v8.at, 0.001)
			local v10

			if (objectSpace.Position - v8.shin.Position).Magnitude < 0.01 then
				v10 = objectSpace.LookVector:Dot(v8.shin.LookVector) > 0.9999
			else
				v10 = false
			end

			local v11

			if folder:GetAttribute("BodyState") == "Animated" then
				v11 = not (v7.physical or v7.remote)
			else
				v11 = false
			end

			v8.at = now
			v8.pos = position
			v8.shin = objectSpace
			local v12 = not (v11 and v10) and 0 or kneesOff(v7)

			if v12 >= 3 then
				v8.stiff += 1
			else
				v8.stiff = 0
			end

			if v8.stiff >= 2 and v8.rejoins < 3 and now - v8.rejoinedAt > 2 then
				v8.stiff = 0
				v8.still = 0
				v8.rejoins += 1
				v8.rejoinedAt = now

				if rejoin(folder, root) then
					warn(`MannequinClient: {folder:GetFullName()} had joints not taking their pose here (knee {string.format("%.1f", v12)} degrees off), rebuilt ({describe(folder, v7)})`)
				end
			else
				if v11 and v9 > 6 and v10 and folder:GetAttribute("Emote") == nil then
					v8.still += 1
				else
					v8.still = 0
				end

				if v8.still >= 3 and v8.remakes < 3 and now - v8.remadeAt > 5 then
					v8.still = 0
					v8.remakes += 1
					v8.remadeAt = now
					warn(`MannequinClient: {folder:GetFullName()} ran on with its legs still, its animation made again ({describe(folder, v7)})`)
					task.defer(remake, folder, v7)
				end
			end
		else
			object3[folder] = {
				at = now,
				pos = position,
				shin = objectSpace,
				still = 0,
				remakes = 0,
				remadeAt = -1e999,
				stiff = 0,
				rejoins = 0,
				rejoinedAt = -1e999
			}
		end
	end
end

function MannequinClient.getAnimator(p)
	return v[p]
end

MannequinClient.limitMove = nil

MannequinClient.keepSprint = nil

MannequinClient.shapeMove = nil

MannequinClient.keeperBusy = nil
MannequinClient.smother = nil

MannequinClient.keeperHere = nil

MannequinClient.keeperReady = nil
MannequinClient.keeperJump = nil
MannequinClient.keeperDiveTo = nil

local fn = nil

function MannequinClient:kickFall(vector3: Vector3, vector3_2: Vector3?, p)
	if
		self ~= LocalPlayer.Character
		or not fn
		or typeof(vector3) ~= "Vector3"
		or vector3.Magnitude ~= vector3.Magnitude
	then
		return false
	end

	if typeof(vector3_2) ~= "Vector3" or vector3_2.Magnitude ~= vector3_2.Magnitude then
		vector3_2 = nil
	end

	local v7

	if type(p) == "table" then
		v7 = p.front == true
	else
		v7 = false
	end

	local v8

	if v7 then
		if type(p) == "table" then
			v8 = p.spread == true
		else
			v8 = false
		end
	else
		v8 = v7
	end

	return fn(vector3, vector3_2, v7, v8)
end

function MannequinClient.OnStart()
	local remoteEvent = Net:RemoteEvent("MannequinFall")
	local remoteEvent2 = Net:RemoteEvent("MannequinDive")
	local remoteEvent3 = Net:RemoteEvent("MannequinRecovered")
	local remoteEvent4 = Net:RemoteEvent("MannequinDev")
	local remoteEvent5 = Net:RemoteEvent("MannequinSlide")
	local route = MatchLink.route(Net:RemoteEvent("MannequinTackle"))
	local remoteEvent6 = Net:RemoteEvent("MannequinCall")
	local remoteEvent7 = Net:RemoteEvent("MannequinKnocked")
	local remoteEvent8 = Net:RemoteEvent("MannequinKickFall")
	local remoteEvent9 = Net:RemoteEvent("MannequinLaunched")

	local function disableDefaultControls(moduleScript)
		if moduleScript.Name == "PlayerModule" and moduleScript:IsA("ModuleScript") then
			local success, result = pcall(function()
				return require(moduleScript)
			end)

			if success and result then
				result:GetControls():Disable()
			end
		end
	end
	local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")

	for _, child in playerScripts:GetChildren() do
		disableDefaultControls(child)
	end

	playerScripts.ChildAdded:Connect(disableDefaultControls)

	Observers.observeTag("MannequinCharacter", function(model)
		if not model:IsA("Model") then
			return nil
		end

		local v7 = newAnimator(model)

		if not v7 then
			return nil
		end

		v[model] = v7
		return function()
			local v8 = v[model]
			v[model] = nil

			if v8 then
				v8:destroy()
			end
		end
	end)

	local function animate(p, object4, p2, lookTarget: Vector3?, p3, p4: number)
		if p ~= p2 then
			showCalls(p, object4)
		end

		object4.lookTarget = lookTarget
		local lodSince = (object4.lodSince or 0) + p4
		local v7, v8

		if p3 and p ~= p2 then
			v7, v8 = lodWait(p, object4, lookTarget, p3)
		else
			v7 = 0
			v8 = false
		end

		if lodSince + p4 / 2 < v7 then
			object4.lodSince = lodSince
			object4.pendingPelvis = nil

			if object4.relayCopy and not v8 then
				object4:relayCarry()
			end
		else
			object4.lodSince = 0
			object4:step(lodSince)
		end
	end
	RunService:BindToRenderStep("MannequinAnimate", Enum.RenderPriority.Camera.Value - 1, function(p)
		local v7 = ballPosition()
		MannequinAnimation.updateShields(v)
		local character = LocalPlayer.Character
		local v8 = lodView()

		for k, v9 in v do
			local success, result = xpcall(animate, debug.traceback, k, v9, character, v7, v8, p)

			if not success then
				report(k, "posing", result)
			end
		end

		watchBodies(character)
	end)

	RunService.PreSimulation:Connect(function(dt)
		local success, result = pcall(stepRejoins)

		if not success then
			warn(`MannequinClient: rebuilding joints failed: {result}`)
		end

		for k, v7 in v do
			local success2, result2 = xpcall(v7.preSimulate, debug.traceback, v7, dt)

			if not success2 then
				report(k, "aiming", result2)
			end
		end
	end)
	RunService.PostSimulation:Connect(function()
		for k, v7 in v do
			local success, result = xpcall(v7.postSimulate, debug.traceback, v7)

			if not success then
				report(k, "following", result)
			end
		end
	end)
	GameCamera.setFocusOffset(function(p)
		local v7 = v[p]
		return if v7 then v7.visualOffset else nil
	end)

	local mannequin = InputActions.new("Mannequin", { Priority = 100 })
	local v7 = mannequin:Bind("Move", {
		Type = Enum.InputActionType.Direction2D,
		Bindings = {
			{
				Up = Enum.KeyCode.W,
				Down = Enum.KeyCode.S,
				Left = Enum.KeyCode.A,
				Right = Enum.KeyCode.D
			},
			{
				Up = Enum.KeyCode.Up,
				Down = Enum.KeyCode.Down,
				Left = Enum.KeyCode.Left,
				Right = Enum.KeyCode.Right
			},
			{ KeyCode = Enum.KeyCode.Thumbstick1 }
		}
	})

	local v8 = mannequin:Bind("Sprint", {
		Bindings = { Enum.KeyCode.LeftShift }
	})

	local v9 = { false, false }
	local function dev(p: string, p2) -- 5 equivalent calls inferred from this helper
		remoteEvent4:FireServer(p, p2)
	end
	mannequin:Bind("DevTripDummy", {
		Bindings = { Enum.KeyCode.Y },
		Pressed = function()
			dev("TripDummy") -- inferred equivalent call
		end
	})
	mannequin:Bind("DevDummy", {
		Bindings = { Enum.KeyCode.N },
		Pressed = function()
			dev("Dummy") -- inferred equivalent call
		end
	})
	mannequin:Bind("DevClearDummies", {
		Bindings = { Enum.KeyCode.M },
		Pressed = function()
			dev("ClearDummies") -- inferred equivalent call
		end
	})
	mannequin:Bind("DevKeeper", {
		Bindings = { Enum.KeyCode.K },
		Pressed = function()
			dev("ToggleKeeper") -- inferred equivalent call
		end
	})

	local function busy() -- 7 equivalent calls inferred from this helper
		return MannequinClient.keeperBusy ~= nil and MannequinClient.keeperBusy()
	end

	local function isKeeper() -- 7 equivalent calls inferred from this helper
		local character = LocalPlayer.Character

		return character ~= nil
			and character:GetAttribute("Role") == "Goalkeeper"
			and (MannequinClient.keeperHere == nil or MannequinClient.keeperHere(character))
	end

	local lastTime = -1e999
	local function jump() -- 2 equivalent calls inferred from this helper
		lastTime = os.clock()

		if isKeeper() and not busy() then -- inferred equivalent call
			dev("Jump") -- inferred equivalent call
		end
	end

	local v10 = mannequin:Bind("DiveJump", { Bindings = {}, Pressed = jump })

	local keeperJump = InputActions.new("KeeperJump", {
		Priority = 134,
		Sink = true,
		Enabled = false
	})
	local v11 = keeperJump:Bind("Jump", {
		Bindings = { Enum.KeyCode.ButtonA, Enum.KeyCode.Space },
		Pressed = jump
	})

	local function padJumpWanted(): boolean
		local character = LocalPlayer.Character

		if not (character and v10.Enabled and v11.Enabled) then
			return false
		end

		if isKeeper() and not busy() then -- inferred equivalent call
			local v12 = CollectionService:GetTagged("SoccerBall")[1]
			local attribute = character:GetAttribute(Rules.ATTR_CHARACTER_ID)

			if
				v12
				and type(attribute) == "number"
				and attribute ~= 0
				and v12:GetAttribute(Rules.ATTR_POSSESSOR) == attribute
			then
				return false
			end

			local playerScripts2 = LocalPlayer:FindFirstChild("PlayerScripts")
			local kickCurve = playerScripts2 and playerScripts2:FindFirstChild("KickCurve")
			return not (kickCurve and kickCurve:IsA("InputContext") and kickCurve.Enabled)
		end

		return false
	end

	local v12 = {
		[Enum.KeyCode.MouseLeftButton] = Enum.UserInputType.MouseButton1,
		[Enum.KeyCode.MouseRightButton] = Enum.UserInputType.MouseButton2,
		[Enum.KeyCode.MouseMiddleButton] = Enum.UserInputType.MouseButton3
	}

	local function keysDown(p): boolean
		for _, child in p.Instance:GetChildren() do
			for _, inputBinding in child:GetChildren() do
				if not (inputBinding:IsA("InputBinding") and inputBinding.KeyCode ~= Enum.KeyCode.Unknown) then
					continue
				end

				local keyCode = inputBinding.KeyCode

				if string.match(keyCode.Name, "^Button") or string.match(keyCode.Name, "^DPad") then
					for _, v13 in UserInputService:GetConnectedGamepads() do
						if UserInputService:IsGamepadButtonDown(v13, keyCode) then
							return true
						end
					end
				elseif v12[keyCode] then
					if UserInputService:IsMouseButtonPressed(v12[keyCode]) then
						return true
					end
				else
					local success, result = pcall(UserInputService.IsKeyDown, UserInputService, keyCode)

					if success and result then
						return true
					end
				end
			end
		end

		return false
	end

	RunService.Heartbeat:Connect(function()
		local v13 = padJumpWanted()

		if v13 ~= keeperJump.Instance.Enabled and not keysDown(keeperJump) then
			keeperJump:SetEnabled(v13)
		end
	end)

	local fn2 = nil
	local function jumpingNow(): boolean -- 1 equivalent call inferred from this helper
		return v10:GetState() == true or v11:GetState() == true or os.clock() - lastTime <= Tuning.Dive.JumpBuffer
	end

	local function keeperKeyDive(p: number, p2: string)
		local character = LocalPlayer.Character

		if character and not busy() and fn2 then -- inferred equivalent call
			local v13 = flat(workspace.CurrentCamera.CFrame.RightVector) -- inferred equivalent call

			if v13.Magnitude < 0.001 then
				return
			end

			local v14 = v13.Unit * p

			if MannequinClient.limitMove then
				v14 = MannequinClient.limitMove(character, v14, true)
			end

			if v14.Magnitude < 0.001 then
				return
			end

			fn2(p2, v14.Unit)
		end
	end

	local function ballSide(character)
		local part = CollectionService:GetTagged("SoccerBall")[1]
		local root = character:FindFirstChild("Root")

		if part and part:IsA("BasePart") and root and root:IsA("BasePart") then
			return flat(part.Position - root.Position) -- inferred equivalent call
		end

		return Vector3.new(0, 0, 0)
	end

	local function smotherAlong(vector2: Vector2)
		local character = LocalPlayer.Character

		if character and not busy() and fn2 then -- inferred equivalent call
			local cframe = workspace.CurrentCamera.CFrame
			local v13 = flat(cframe.RightVector) * vector2.X + flat(cframe.LookVector) * vector2.Y -- inferred equivalent call

			if v13.Magnitude < 0.001 then
				return
			end

			local unit = v13.Unit

			if MannequinClient.limitMove then
				unit = MannequinClient.limitMove(character, unit, true)
			end

			if unit.Magnitude > 0.001 then
				fn2("Smother", ballSide(character), unit.Unit)
			end
		end
	end

	local v13 = nil
	local function simpleDives(): boolean
		if v13 == nil then
			local settings = script.Parent:FindFirstChild("Settings")
			local v14

			if settings and settings:IsA("ModuleScript") then
				v14 = require(settings)
			else
				v14 = false
			end

			v13 = v14
		end

		return v13 ~= false and v13.get("SimpleKeeperDives") == true
	end

	local function simpleDive(p: string)
		local character = LocalPlayer.Character

		if character and isKeeper() and simpleDives() and not busy() and fn2 then -- inferred equivalent call
			local cframe = workspace.CurrentCamera.CFrame
			local v14 = flat(cframe.RightVector) -- inferred equivalent call
			local v15 = flat(cframe.LookVector) -- inferred equivalent call

			if v14.Magnitude < 0.001 or v15.Magnitude < 0.001 then
				return
			end

			local unit = v14.Unit
			local unit2 = v15.Unit
			p = p == "Mid"
				and (v10:GetState() == true or v11:GetState() == true or os.clock() - lastTime <= Tuning.Dive.JumpBuffer)
				and "High"
				or p

			local state = v7:GetState()
			local vector = ballSide(character)

			if state.Magnitude > 0.2 then
				unit = (unit * state.X + unit2 * state.Y).Unit
			elseif vector:Dot(unit) < 0 then
				unit = -unit
			end

			if MannequinClient.limitMove then
				unit = MannequinClient.limitMove(character, unit, true)
			end

			if unit.Magnitude < 0.001 then
				return
			end

			local unit3 = unit.Unit

			local vector3 = Vector3.new(-unit3.Z, 0, unit3.X)
			local v16 = vector3:Dot(unit2)

			if math.abs(v16) < 0.05 then
				v16 = vector3:Dot(vector)
			end

			local v17 = fn2

			if v16 < 0 then
				vector3 = -vector3
			end

			v17(p, unit3, vector3)
		end
	end

	local function sideDive(p: number)
		if not isKeeper() or simpleDives() then -- inferred equivalent call
			return
		end

		local state = v7:GetState()
		local v14 = jumpingNow() -- inferred equivalent call

		if v14 or not (state.Y > 0.2 and math.abs(state.X) < 0.4 * state.Y) then
			keeperKeyDive(p, v14 and "High" or "Mid")
		else
			smotherAlong(state)
		end
	end

	local function stickDive(vector2: Vector2, flag: boolean?)
		local v14, v15 = KeeperDives.fromStick(vector2)

		if v14 == nil then
			return nil
		end

		local v16 = flag == true
			or v10:GetState() == true
			or v11:GetState() == true
			or os.clock() - lastTime <= Tuning.Dive.JumpBuffer

		if v14 == "Jump" then
			if flag == true or not v10.Enabled then
				return nil
			end

			jump() -- inferred equivalent call
			return v14
		elseif v14 == "Smother" then
			if v16 then
				return nil
			end

			smotherAlong(Vector2.new(0, 1))
			return v14
		else
			local v17 = v16 and v14 == "Mid" and "High" or v14

			keeperKeyDive(v15 and 1 or -1, v17)
			return v17
		end
	end

	local fn3 = nil
	local fn4
	mannequin:Bind("Slide", {
		Bindings = { Enum.KeyCode.X, Enum.KeyCode.ButtonX },
		Pressed = function()
			if fn4 and fn4() then
				return
			end

			if fn3 then
				fn3()
			end
		end
	})

	local function sendCall() -- 2 equivalent calls inferred from this helper
		remoteEvent6:FireServer((v9[1] and 1 or 0) + (v9[2] and 2 or 0))
	end
	local function raiseArm(p: number, flag: boolean) -- 4 equivalent calls inferred from this helper
		if v9[p] ~= flag then
			v9[p] = flag
			sendCall() -- inferred equivalent call
		end
	end

	mannequin:Bind("CallLeft", {
		Bindings = {},
		Pressed = function()
			raiseArm(1, true) -- inferred equivalent call
		end,
		Released = function()
			raiseArm(1, false) -- inferred equivalent call
		end
	})

	mannequin:Bind("CallRight", {
		Bindings = { Enum.KeyCode.G, Enum.KeyCode.ButtonY },
		Pressed = function()
			raiseArm(2, true) -- inferred equivalent call
		end,
		Released = function()
			raiseArm(2, false) -- inferred equivalent call
		end
	})

	local v14 = mannequin:Bind("KeeperDive", {
		Bindings = {},
		Pressed = function()
			if isKeeper() then -- inferred equivalent call
				stickDive(v7:GetState())
			end
		end
	})

	local function keeperMovesOn() -- 7 equivalent calls inferred from this helper
		return mannequin.Instance.Enabled and v14.Enabled and isKeeper() and not busy() -- inferred equivalent call
	end

	MannequinClient.keeperReady = keeperMovesOn

	local function smotherKey() -- 1 equivalent call inferred from this helper
		if not keeperMovesOn() then -- inferred equivalent call
			return
		end

		local state = v7:GetState()

		if state.Magnitude > 0.25 then
			smotherAlong(state)
		end
	end

	fn4 = function(): boolean
		if not isKeeper() then -- inferred equivalent call
			return false
		end

		if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			smotherKey() -- inferred equivalent call
		end

		return true
	end

	function MannequinClient.keeperJump()
		if keeperMovesOn() and v10.Enabled then -- inferred equivalent call
			jump() -- inferred equivalent call
		end
	end
	function MannequinClient.keeperDiveTo(vector2: Vector2, flag: boolean?)
		if keeperMovesOn() then -- inferred equivalent call
			return stickDive(vector2, flag)
		end

		return nil
	end

	local keeperDives = InputActions.new("KeeperDives", {
		Priority = 135,
		Sink = true,
		Enabled = false
	})
	keeperDives:Bind("DiveLeft", {
		Bindings = { Enum.KeyCode.Q },
		Pressed = function()
			sideDive(-1)
		end
	})
	keeperDives:Bind("DiveRight", {
		Bindings = { Enum.KeyCode.E },
		Pressed = function()
			sideDive(1)
		end
	})
	keeperDives:Bind("LowDiveLeft", {
		Bindings = { Enum.KeyCode.Z },
		Pressed = function()
			if not simpleDives() then
				keeperKeyDive(-1, "Low")
			end
		end
	})

	keeperDives:Bind("LowDiveRight", {
		Bindings = { Enum.KeyCode.C },
		Pressed = function()
			if not simpleDives() then
				keeperKeyDive(1, "Low")
			end
		end
	})

	keeperDives:Bind("SimpleHigh", {
		Bindings = { Enum.KeyCode.E },
		Pressed = function()
			simpleDive("High")
		end
	})
	keeperDives:Bind("SimpleMedium", {
		Bindings = { Enum.KeyCode.F },
		Pressed = function()
			simpleDive("Mid")
		end
	})
	keeperDives:Bind("SimpleLow", {
		Bindings = { Enum.KeyCode.C },
		Pressed = function()
			simpleDive("Low")
		end
	})

	keeperDives:Bind("Smother", {
		Bindings = { Enum.KeyCode.X },
		Pressed = smotherKey
	})
	keeperDives:Bind("StickDive", {
		Bindings = { Enum.KeyCode.ButtonL1 },
		Pressed = function()
			if keeperMovesOn() then -- inferred equivalent call
				stickDive(v7:GetState())
			end
		end
	})

	local keeperSmother = InputActions.new("KeeperSmother", {
		Priority = 119,
		Sink = true,
		Enabled = false
	})
	keeperSmother:Bind("Smother", {
		Bindings = { Enum.KeyCode.ButtonX },
		Pressed = smotherKey
	})

	local v15 = false
	local function padDiveNow() -- 2 equivalent calls inferred from this helper
		local state = v7:GetState()

		if not v15 and state.Magnitude >= 0.5 then
			v15 = true

			if keeperMovesOn() then -- inferred equivalent call
				stickDive(state)
			end
		end
	end
	local v16 = keeperDives:Bind("PadDive", {
		Bindings = { Enum.KeyCode.ButtonL2 },
		Pressed = function()
			v15 = false
			padDiveNow() -- inferred equivalent call
		end
	})

	local function keeperKeysWanted(): boolean
		if not keeperMovesOn() then -- inferred equivalent call
			return false
		end

		local character = LocalPlayer.Character
		local v17 = CollectionService:GetTagged("SoccerBall")[1]
		local attribute = character and character:GetAttribute(Rules.ATTR_CHARACTER_ID)

		if v17 then
			if type(attribute) == "number" and attribute ~= 0 then
				v17 = v17:GetAttribute(Rules.ATTR_POSSESSOR) == attribute
			else
				v17 = false
			end
		end

		return not v17
	end

	RunService.Heartbeat:Connect(function()
		local v17 = keeperKeysWanted()

		for _, v18 in { keeperDives, keeperSmother } do
			if v17 == v18.Instance.Enabled or keysDown(v18) then
				continue
			end

			v18:SetEnabled(v17)
		end

		if keeperDives.Instance.Enabled and v16:GetState() == true then
			padDiveNow() -- inferred equivalent call
		end
	end)

	local count = 0
	local function control(instance)
		local maid = Trove.new()
		count += 1
		local v17 = "#" .. count
		local root = instance:WaitForChild("Root")
		local controllerManager = instance:WaitForChild("ControllerManager")
		local groundController = controllerManager:WaitForChild("GroundController")

		local accelerationTime = groundController.AccelerationTime
		local decelerationTime = groundController.DecelerationTime
		local airController = controllerManager:WaitForChild("AirController")
		local groundSensor = root:WaitForChild("GroundSensor")

		local v18 = v[instance]

		while not v18 and instance.Parent do
			task.wait()
			v18 = v[instance]
		end

		if not v18 or LocalPlayer.Character ~= instance then
			return maid
		end

		if v9[1] or v9[2] then
			sendCall() -- inferred equivalent call
		end

		local body = v18:getBody()

		local lastTime2 = nil
		local v19 = nil

		local now = nil
		local v20 = nil
		function body.onRecovered()
			lastTime2 = os.clock()
			remoteEvent3:FireServer()
		end

		local function standAgain() -- 1 equivalent call inferred from this helper
			RunService.PreSimulation:Once(function()
				if body.active or instance:GetAttribute("BodyState") ~= "Animated" or not instance.Parent then
					return
				end

				body:_goPhysical()

				body.seatPending = false
				RunService.PostSimulation:Once(function()
					if body.active and body.mode == nil and instance.Parent then
						body:standNow()
						v18:standNow()
					end
				end)
			end)
		end

		maid:Connect(remoteEvent3.OnClientEvent, function(p)
			lastTime2 = nil
			local v21 = v19
			v19 = nil

			if v21 and os.clock() - v21.at <= 0.3 and fn2 and keeperMovesOn() then -- inferred equivalent call
				fn2(v21.kind, v21.dir, v21.face)
			end

			local v22 = now
			now = nil

			if v22 and os.clock() - v22 <= 0.3 and fn3 then
				fn3()
			end

			if p == "ServerFall" then
				standAgain() -- inferred equivalent call
			end
		end)

		function body.onTackle(p, p2: string, _: Vector3, vector3: Vector3)
			route:FireServer(p, p2, vector3)
		end

		function body.onMoveDown()
			remoteEvent4:FireServer("KeeperDown")
		end

		fn3 = function()
			if
				not body.active
				and instance:GetAttribute("BodyState") == "Animated"
				and groundSensor.SensedPart
				and not busy() -- inferred equivalent call
			then
				local serverTimeNow = workspace:GetServerTimeNow()
				local slideReadyAt = LocalPlayer:GetAttribute("SlideReadyAt")

				if type(slideReadyAt) == "number" and serverTimeNow < slideReadyAt then
					return
				end

				if lastTime2 and os.clock() - lastTime2 < 1.5 then
					now = os.clock()
					return
				end

				local v21 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
				local unit

				if v21.Magnitude > 3 then
					unit = v21.Unit
				else
					unit = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
				end

				local legs = v18.legs
				body:slide(unit, (legs[1].planted or not legs[2].planted) and 2 or 1)

				LocalPlayer:SetAttribute("SlideCooldown", Tuning.Slide.Cooldown)
				LocalPlayer:SetAttribute("SlideReadyAt", serverTimeNow + Tuning.Slide.Cooldown)
				remoteEvent5:FireServer(unit)
			end
		end
		maid:Add(function()
			fn3 = nil
		end)

		local v21 = AirKnock.new(v18, v)
		maid:Add(function()
			v21:destroy()
		end)
		maid:Connect(RunService.PostSimulation, function()
			local v22 = v21:step()

			if v22 and not body.active then
				body:knock(v22.dv, v22.point, v22.carry, v22.lift, v22.spin, v22.front)
				remoteEvent7:FireServer(v22.by)
			elseif
				not body.active
				and instance:GetAttribute("BodyState") == "Animated"
				and MannequinAnimation.launched(root.AssemblyLinearVelocity)
			then
				body:fall()
				remoteEvent9:FireServer()
			end
		end)

		fn = function(vector3: Vector3, vector3_2: Vector3?, flag: boolean, flag2: boolean): boolean
			if
				body.active
				or instance:GetAttribute("BodyState") ~= "Animated"
				or not body:kickFall(vector3, vector3_2, flag, flag2 and { spread = true } or nil)
			then
				return false
			end

			remoteEvent8:FireServer()
			return true
		end

		maid:Add(function()
			fn = nil
		end)

		local constraint = v18.skeleton.joints[1].constraint
		maid:Connect(constraint:GetPropertyChangedSignal("IsKinematic"), function()
			if constraint.IsKinematic and body.active and body.mode == "HandBack" then
				body:finishHandBack()
			end
		end)

		local currentCamera = workspace.CurrentCamera

		maid:Connect(
			remoteEvent.OnClientEvent,
			function(vector3: Vector3?, vector3_2: Vector3?, p: string?, flag: boolean?)
				body:fall(vector3, vector3_2, p, flag == true)
			end
		)

		maid:Connect(
			remoteEvent2.OnClientEvent,
			function(vector3: Vector3, p: number, p2: number, vector3_2: Vector3?, value: string?)
				if type(value) == "string" then
					body:keyDive(value, vector3, flat(currentCamera.CFrame.LookVector)) -- inferred equivalent call
				else
					body:dive(vector3, p, p2, vector3_2, flat(currentCamera.CFrame.LookVector)) -- inferred equivalent call
				end
			end
		)

		fn2 = function(kind: string, dir: Vector3, face: Vector3?): boolean
			local v22 = body.active and body.mode == "Block"
			local v23 = kind == "Smother" or kind == "Block"

			if v22 and not v23 then
				if os.clock() - lastTime > Tuning.Dive.JumpBuffer + 0.25 then
					return false
				end

				kind = "High"
			else
				if body.active or instance:GetAttribute("BodyState") ~= "Animated" then
					return false
				end

				if lastTime2 and os.clock() - lastTime2 < 1.5 then
					v19 = { kind = kind, dir = dir, face = face, at = os.clock() }
					return false
				end
			end

			if not face then
				face = flat(currentCamera.CFrame.LookVector) -- inferred equivalent call
			end

			if not body:keyDive(kind, dir, face) then
				return false
			end

			local kdive = body.kdive
			local v24 = "Dive" .. kind
			local v25

			if kdive and kdive.animated then
				v25 = KeeperDives.encode(kdive.move)
			end

			remoteEvent4:FireServer(v24, dir, v25)
			return true
		end

		maid:Add(function()
			fn2 = nil
		end)

		local v22 = false
		maid:BindToRenderStep("MannequinSideStep" .. v17, Enum.RenderPriority.Input.Value + 4, function(p: number)
			if not v22 or controllerManager.ActiveController ~= groundController then
				return
			end

			local v23 = controllerManager.BaseMoveSpeed / math.max(groundController.AccelerationTime, 0.001)
			local assemblyLinearVelocity = root.AssemblyLinearVelocity
			local v24 = flat(assemblyLinearVelocity) -- inferred equivalent call
			local v25 = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed - v24 -- inferred equivalent call
			local magnitude = v25.Magnitude
			local v26 = v24 + v25 * math.min(1, v23 * p / math.max(magnitude, 1e-6))

			groundController.AccelerationTime = 10
			groundController.DecelerationTime = 10

			if magnitude > 0.001 then
				root.AssemblyLinearVelocity = Vector3.new(v26.X, assemblyLinearVelocity.Y, v26.Z)

				controllerManager.ActiveController = nil
				controllerManager.ActiveController = groundController
			end
		end)

		local function stepSpeed(dot: number, p: number, p2: number, p3: number) -- 4 equivalent calls inferred from this helper
			if dot >= 0 then
				return p2 + (p - p2) * dot * dot
			end

			return p2 + (p3 - p2) * dot * dot
		end

		local flag = false
		maid:BindToRenderStep("MannequinMove" .. v17, Enum.RenderPriority.Input.Value + 1, function()
			local state = v7:GetState()

			if MannequinClient.shapeMove then
				state = MannequinClient.shapeMove(state)
			end

			local cframe = currentCamera.CFrame
			local v23 = flat(cframe.LookVector) -- inferred equivalent call
			local v24 = flat(cframe.RightVector) -- inferred equivalent call
			local facingDirection = not (v23.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v23.Unit
			local v25 = (not (v24.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v24.Unit) * state.X + facingDirection * state.Y

			if v25.Magnitude > 1 then
				v25 = v25.Unit
			end

			if MannequinClient.limitMove then
				v25 = MannequinClient.limitMove(instance, v25)
			end

			v22 = false
			local bodyState = instance:GetAttribute("BodyState")
			local kdive = body.kdive

			if kdive and kdive.animated then
				body.wish = v25
				flag = true
			elseif body.active or bodyState ~= nil and bodyState ~= "Animated" then
				body.wish = v25
				controllerManager.MovingDirection = Vector3.new(0, 0, 0)
				flag = true

				if body.active then
					v20 = nil

					body:holdController()
				else
					local activeController

					if groundSensor.SensedPart then
						activeController = groundController
					else
						activeController = airController
					end

					controllerManager.ActiveController = activeController
					local now2 = os.clock()
					local v26 = v20 or now2
					v20 = v26

					if now2 - v26 > 0.3 and (not lastTime2 or now2 - lastTime2 > 1.5) and body.onRecovered then
						body.onRecovered()
					end
				end
			else
				v20 = nil
				body.wish = nil

				if flag then
					flag = false
					local v26 = flat(root.CFrame.LookVector) -- inferred equivalent call

					if v26.Magnitude > 0.001 then
						controllerManager.FacingDirection = v26.Unit
					end
				end

				local activeController

				if groundSensor.SensedPart then
					activeController = groundController
				else
					activeController = airController
				end

				controllerManager.ActiveController = activeController
				local v26

				if v8:GetState() == true then
					v26 = true
				elseif MannequinClient.keepSprint == nil then
					v26 = false
				else
					v26 = MannequinClient.keepSprint()
				end

				local speed = Tuning.Speed
				local baseMoveSpeed

				if v26 then
					baseMoveSpeed = speed.Sprint
				else
					baseMoveSpeed = speed.Jog
				end

				local accelerationTime2 = accelerationTime
				local decelerationTime2 = decelerationTime

				if GameCamera.isLocked() then
					controllerManager.FacingDirection = facingDirection

					if v25.Magnitude > 0.05 then
						local dot = v25.Unit:Dot(facingDirection)

						if (v18.dribbling or 0) > 0 then
							if v26 then
								baseMoveSpeed = stepSpeed(dot, baseMoveSpeed, speed.SideSprint, speed.BackSprint) -- inferred equivalent call
							else
								baseMoveSpeed = stepSpeed(dot, baseMoveSpeed, speed.Strafe, speed.StrafeBack) -- inferred equivalent call
							end
						elseif v26 then
							baseMoveSpeed = stepSpeed(dot, baseMoveSpeed, speed.SideStepSprint, speed.BackStepSprint) -- inferred equivalent call
						else
							baseMoveSpeed = stepSpeed(dot, baseMoveSpeed, speed.SideStep, speed.BackStep) -- inferred equivalent call
						end
					end

					accelerationTime2 = baseMoveSpeed / Motion.stepGrip(
						speed,
						v26,
						facingDirection,
						flat(root.AssemblyLinearVelocity), -- inferred equivalent call
						v25 * baseMoveSpeed
					)

					v22 = true
					decelerationTime2 = accelerationTime2
				elseif v25.Magnitude > 0.05 then
					local facingDirection2 = v25.Unit
					local v27 = flat(root.CFrame.LookVector) -- inferred equivalent call

					if v27.Magnitude > 0.001 and v27.Unit:Dot(facingDirection2) < -0.99 then
						local v28 = root.AssemblyAngularVelocity.Y < -0.1 and -1 or 1
						facingDirection2 = CFrame.Angles(0, v28 * 2.941592653589793, 0) * v27.Unit
					end

					controllerManager.FacingDirection = facingDirection2
				end

				controllerManager.BaseMoveSpeed = baseMoveSpeed
				groundController.AccelerationTime = accelerationTime2
				groundController.DecelerationTime = decelerationTime2
				controllerManager.MovingDirection = v25

				local magnitude = flat(root.AssemblyLinearVelocity).Magnitude -- inferred equivalent call
				controllerManager.BaseTurnSpeed = 10 - math.clamp(magnitude / Tuning.Speed.Sprint, 0, 1) * 5

				for i = 1, 2 do
					v18:setLayer(i == 1 and "CallLeft" or "CallRight", v9[i] and 1 or 0, {
						kind = "Call",
						side = i
					})
				end
			end
		end)

		maid:BindToRenderStep("MannequinSteer" .. v17, Enum.RenderPriority.Input.Value + 4, function(p: number)
			if controllerManager.ActiveController ~= groundController or GameCamera.isLocked() then
				return
			end

			local assemblyLinearVelocity = root.AssemblyLinearVelocity
			local vector = flat(assemblyLinearVelocity) -- inferred equivalent call
			local v23 = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed -- inferred equivalent call
			local ballTurn = v18.ballTurn or Rules.Turn
			local magnitude = vector.Magnitude

			if
				(v18.dribbling or 0) == 0
				and ballTurn.MinSpeed < magnitude
				and v23.Magnitude > 0.001
				and vector:Dot(v23) < math.cos(ballTurn.MaxAngle) * magnitude * v23.Magnitude
			then
				local speed = Tuning.Speed
				local v24 = math.clamp((v23.Magnitude - speed.Jog) / (speed.Sprint - speed.Jog), 0, 1)
				groundController.AccelerationTime *= ballTurn.Turnaround + (ballTurn.SprintTurnaround - ballTurn.Turnaround) * v24
			end

			local steer = Motion.steer(vector, v23, p, ballTurn)

			if steer ~= vector then
				root.AssemblyLinearVelocity = Vector3.new(steer.X, assemblyLinearVelocity.Y, steer.Z)

				controllerManager.ActiveController = nil
				controllerManager.ActiveController = groundController
			end
		end)
		return maid
	end

	local v17 = nil
	local function onCharacter(character)
		if v17 then
			v17:Destroy()
			v17 = nil
		end

		if character and CollectionService:HasTag(character, "MannequinCharacter") then
			local v18 = control(character)

			if LocalPlayer.Character == character and not v17 then
				v17 = v18
			else
				v18:Destroy()
			end
		end
	end
	LocalPlayer:GetPropertyChangedSignal("Character"):Connect(function()
		onCharacter(LocalPlayer.Character)
	end)
	onCharacter(LocalPlayer.Character)
end

return MannequinClient