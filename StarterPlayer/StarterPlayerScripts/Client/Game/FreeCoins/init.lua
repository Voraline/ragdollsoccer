local GroupService = game:GetService("GroupService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local FreeCoins = require((Game:WaitForChild("FreeCoins")))
local Emotes = require((Game:WaitForChild("Emotes")))
local Skeleton = require((Game:WaitForChild("MannequinAnimation"):WaitForChild("Skeleton")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local LocalPlayer = Players.LocalPlayer

local FreeCoins2 = {}
FreeCoins2.BOOK_IN = 0.22
FreeCoins2.BOOK_OUT = 0.4
FreeCoins2.TURN_MAX = 0.8726646259971648
FreeCoins2.TURN_IN = 0.35
FreeCoins2.TURN_OUT = 0.6
FreeCoins2.WHISTLE = { id = "rbxassetid://9117261163", volume = 1.5 }
FreeCoins2.WHISTLE_FALLOFF = { [0] = 1, [40] = 1, [120] = 0.5, [220] = 0 }

local parts = MannequinRig.PARTS

local function newSkeleton()
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		return nil
	end

	local clone = mannequin:Clone()
	local pelvis = clone:FindFirstChild("Pelvis")

	if not (pelvis and pelvis:IsA("BasePart")) then
		return nil
	end

	local root = Instance.new("Part")
	root.Name = "Root"
	root.CFrame = CFrame.new(pelvis.Position) * clone:GetPivot().Rotation
	root.Parent = clone
	local rootJointAttachment = Instance.new("Attachment")
	rootJointAttachment.Name = "RootJointAttachment"
	rootJointAttachment.Parent = root
	local rootJointAttachment2 = Instance.new("Attachment")
	rootJointAttachment2.Name = "RootJointAttachment"
	rootJointAttachment2.CFrame = pelvis.CFrame:ToObjectSpace(root.CFrame)
	rootJointAttachment2.Parent = pelvis
	local root2 = Instance.new("AnimationConstraint")
	root2.Name = "Root"
	root2.Attachment0 = rootJointAttachment
	root2.Attachment1 = rootJointAttachment2
	root2.IsKinematic = true
	root2.Parent = pelvis
	local success, result = pcall(Skeleton.new, clone, root)

	if success then
		return result
	end

	warn("[FreeCoins] " .. tostring(result))
	return nil
end

local function loadTrack(p: string)
	local tracks = script:FindFirstChild("Tracks")

	if not (tracks and tracks:IsA("ModuleScript")) then
		return nil, nil
	end

	local success, result = pcall(require, tracks)

	if success then
		return result.get(p)
	end

	return nil, nil
end

local function smoothstep(value: number) -- 4 equivalent calls inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v * v * (3 - v * 2)
end

local v = nil
local v2 = nil
local v3 = nil
local v4 = nil
local v5 = nil
local v6 = {}
local v7 = nil
local now = os.clock()

local v8 = nil

local v9 = nil
local v10 = nil

local function solvePose(vector3: Vector3, cframe: CFrame, p)
	local solve = v:solve({ pelvis = v:pelvisFrom(vector3, cframe), q = p })
	local result = table.create(#parts, CFrame.identity)

	for k, part in parts do
		result[k] = solve[part] or CFrame.identity
	end

	return result
end

local function idleAt(p: number) -- 2 equivalent calls inferred from this helper
	return Emotes.sample(v2, v3.pad + p % v3.period)
end

local function idleFrame(p: number) -- 2 equivalent calls inferred from this helper
	local v11 = v6[p]

	if not v11 then
		local v12, v13, v14 = idleAt(p / 20) -- inferred equivalent call
		v11 = solvePose(v12, v13, v14)
		v6[p] = v11
	end

	return v11
end

local function setShown(items, flag: boolean) -- 6 equivalent calls inferred from this helper
	for _, item in items do
		item.LocalTransparencyModifier = flag and 0 or 1
	end
end

local function refereeOf(folder)
	local anchor = folder:GetAttribute("Anchor")

	if typeof(anchor) ~= "CFrame" then
		return nil
	end

	local parts2 = {}
	local slots = {}
	local v11 = {}

	for k, childName in parts do
		local part = folder:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		table.insert(parts2, part)
		table.insert(slots, k)
		v11[childName] = #parts2
	end

	local riders = {}
	local parts3 = {}
	local parts4 = {}

	for _, part in folder:GetDescendants() do
		local on = part:GetAttribute("On")
		local offset = part:GetAttribute("Offset")
		local on2

		if type(on) == "string" then
			on2 = v11[on]
		end

		if not (part:IsA("BasePart") and on2 and typeof(offset) == "CFrame") then
			continue
		end

		table.insert(parts2, part)
		table.insert(riders, {
			at = #parts2,
			on = on2,
			offset = offset
		})
		local prop = part:GetAttribute("Prop")

		if prop == "Whistle" then
			table.insert(parts4, part)
		elseif prop == "Card" then
			table.insert(parts3, part)
			part.Transparency = 0
			part.LocalTransparencyModifier = 1
		end
	end

	local head = folder:FindFirstChild("Head")
	local v12 = {
		model = folder,
		anchor = anchor,
		middle = anchor * Vector3.new(0, 4.5, 0),
		head = 0,
		parts = 0,
		slots = 0,
		riders = 0,
		whistle = 0,
		card = 0,
		cframes = 0,
		posedAt = -1e999,
		still = false
	}

	if not (head and head:IsA("BasePart")) then
		head = nil
	end

	v12.head = head
	v12.parts = parts2
	v12.slots = slots
	v12.riders = riders
	v12.whistle = parts4
	v12.card = parts3
	v12.cframes = table.create(#parts2, CFrame.identity)
	return v12
end

local function blowWhistle(p)
	if not v9 then
		local refereeWhistle = Instance.new("AudioPlayer")
		refereeWhistle.Name = "RefereeWhistle"
		refereeWhistle.Asset = FreeCoins2.WHISTLE.id
		refereeWhistle.Parent = script
		v9 = refereeWhistle
	end

	local v11 = (not v10 or type(v10.MasterVolume) ~= "number") and 1 or math.clamp(v10.MasterVolume, 0, 1)
	local clone = v9:Clone()
	clone.Volume = FreeCoins2.WHISTLE.volume * v11
	local refereeWhistle

	if p.head then
		refereeWhistle = Instance.new("AudioEmitter")
		refereeWhistle.Name = "RefereeWhistle"
		refereeWhistle:SetDistanceAttenuation(FreeCoins2.WHISTLE_FALLOFF)
		refereeWhistle.Parent = p.head
	else
		refereeWhistle = Instance.new("AudioDeviceOutput")
		refereeWhistle.Parent = script
	end

	clone.Parent = refereeWhistle
	local wire = Instance.new("Wire")
	wire.SourceInstance = clone
	wire.TargetInstance = refereeWhistle
	wire.Parent = clone
	clone:Play()
	task.delay(4, function()
		refereeWhistle:Destroy()
	end)
end

local function pose(data, p: number, now2: number)
	local anchor = data.anchor
	local v11 = v8
	local v12

	if v11 and v4 then
		local v13 = now2 - v11.t0
		local duration = v5.duration
		local v14 = smoothstep(v13 / FreeCoins2.BOOK_IN) * (1 - smoothstep((v13 - (duration - FreeCoins2.BOOK_OUT)) / FreeCoins2.BOOK_OUT)) -- inferred equivalent call
		local v15, v16, v17 = idleAt(p) -- inferred equivalent call

		local sample, v18, v19 = Emotes.sample(v4, (math.clamp(v13, 0, duration)))
		local v20 = {}

		for k, v21 in v17 do
			local v22 = v19[k]

			if v22 then
				v21 = v21:Lerp(v22, v14)
			end

			v20[k] = v21
		end

		v12 = solvePose(v15:Lerp(sample, v14), v16:Lerp(v18, v14), v20)
		local v21 = smoothstep(v13 / FreeCoins2.TURN_IN) * (1 - smoothstep((v13 - (duration - FreeCoins2.TURN_OUT)) / FreeCoins2.TURN_OUT)) -- inferred equivalent call
		anchor *= CFrame.Angles(0, v11.yaw * v21, 0)
	else
		local v13 = p * 20 % (v3.period * 20)
		local v14 = math.max(1, (math.round(v3.period * 20)))
		local v15 = math.floor(v13)
		local v16 = v13 - v15
		local v17 = idleFrame(v15 % v14) -- inferred equivalent call
		local v18 = idleFrame((v15 + 1) % v14) -- inferred equivalent call
		v12 = table.create(#parts, CFrame.identity)

		for i = 1, #parts do
			v12[i] = v17[i]:Lerp(v18[i], v16)
		end
	end

	local cframes = data.cframes

	for k, slot in data.slots do
		cframes[k] = anchor * v12[slot]
	end

	for _, rider in data.riders do
		cframes[rider.at] = cframes[rider.on] * rider.offset
	end
end

local function bookEvents(p, now2: number)
	local v11 = v8

	if not v11 then
		return
	end

	local v12 = now2 - v11.t0

	if not v11.blown and v5.blow <= v12 then
		v11.blown = true
		blowWhistle(p)
	end

	local cardShown

	if v5.cardOn <= v12 then
		cardShown = v12 < v5.cardOff
	else
		cardShown = false
	end

	if cardShown ~= v11.cardShown then
		v11.cardShown = cardShown
		setShown(p.card, cardShown) -- inferred equivalent call
		setShown(p.whistle, not cardShown) -- inferred equivalent call
	end

	if v5.duration <= v12 then
		v8 = nil
		setShown(p.card, false) -- inferred equivalent call
		setShown(p.whistle, true) -- inferred equivalent call
	end
end

local v11 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v11 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v11 = result
	end

	local benched

	if v11 then
		benched = v11.benched
	end

	return benched ~= nil and benched() == true
end

local function inLobby() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and offPitch(character) and LocalPlayer:GetAttribute("InTutorial") ~= true
end

local function watchLobby(fn)
	local v12 = nil
	local function check() -- 1 equivalent call inferred from this helper
		local v13 = inLobby() -- inferred equivalent call

		if v13 ~= v12 then
			v12 = v13
			fn(v13)
		end
	end
	local teamChangedConnection = nil
	local function body(character) -- 1 equivalent call inferred from this helper
		if teamChangedConnection then
			teamChangedConnection:Disconnect()
			teamChangedConnection = nil
		end

		if character then
			teamChangedConnection = character:GetAttributeChangedSignal("Team"):Connect(check)
		end

		check() -- inferred equivalent call
	end
	LocalPlayer.CharacterAdded:Connect(body)
	LocalPlayer.CharacterRemoving:Connect(function()
		task.defer(check)
	end)

	LocalPlayer.AttributeChanged:Connect(check)
	body(LocalPlayer.Character) -- inferred equivalent call
end

local function onScreen(currentCamera, middle: Vector3, p: number): boolean
	local pointToObjectSpace = currentCamera.CFrame:PointToObjectSpace(middle)
	local v12 = -pointToObjectSpace.Z

	if v12 < -p then
		return false
	end

	local viewportSize = currentCamera.ViewportSize
	local v13 = math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local v14 = v13 * viewportSize.X / math.max(viewportSize.Y, 1)
	local v15 = math.max(v12, 0)
	return math.abs(pointToObjectSpace.X) <= v14 * v15 + p * math.sqrt(1 + v14 * v14)
		and math.abs(pointToObjectSpace.Y) <= v13 * v15 + p * math.sqrt(v13 * v13 + 1)
end

local function runReferee(model)
	local v12 = refereeOf(model)

	if not v12 then
		warn("[FreeCoins] the referee has no Anchor: he stands still")
		return
	end

	v7 = v12
	local function step()
		local now2 = os.clock()
		bookEvents(v12, now2)
		local currentCamera = workspace.CurrentCamera

		if not currentCamera then
			return
		end

		local magnitude = (v12.middle - currentCamera.CFrame.Position).Magnitude

		if
			magnitude > 200
			or not onScreen(currentCamera, v12.middle, 6)
			or magnitude > 90 and now2 - v12.posedAt < 1 / 30
		then
			return
		end

		v12.posedAt = now2
		v12.still = false
		pose(v12, now2 - now, now2)
		workspace:BulkMoveTo(v12.parts, v12.cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end

	local heartbeatConnection = nil
	local v13 = false
	local function follow()
		local v14

		if module == nil then
			v14 = false
		else
			v14 = module.on()
		end

		local v15 = v13 and not v14

		if v15 and not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(step)
		elseif not v15 and heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil

			if v8 then
				v8 = nil
				setShown(v12.card, false) -- inferred equivalent call
				setShown(v12.whistle, true) -- inferred equivalent call
			end
		end

		if v13 and v14 and not v12.still then
			v12.still = true
			pose(v12, 0, os.clock())
			workspace:BulkMoveTo(v12.parts, v12.cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	watchLobby(function(flag: boolean)
		v13 = flag
		follow()
	end)

	if module then
		module.changed:Connect(follow)
	end
end

function FreeCoins2.book()
	local v12 = v7

	if not v12 or not v4 or v8 or module and module.on() then
		return
	end

	local yaw = 0
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if characterRoot and characterRoot:IsA("BasePart") then
		local pointToObjectSpace = v12.anchor:PointToObjectSpace(characterRoot.Position)

		if Vector2.new(pointToObjectSpace.X, pointToObjectSpace.Z).Magnitude > 1 then
			yaw = math.clamp(
				math.atan2(-pointToObjectSpace.X, -pointToObjectSpace.Z),
				-FreeCoins2.TURN_MAX,
				FreeCoins2.TURN_MAX
			)
		end
	end

	v8 = { t0 = os.clock(), yaw = yaw, blown = false, cardShown = nil }
end

local function moveAction() -- 1 equivalent call inferred from this helper
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
	local move = mannequin and mannequin:FindFirstChild("Move")
	return if move and move:IsA("InputAction") then move else nil
end

local function preferredInput()
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if not success or typeof(result) ~= "EnumItem" then
		return "KeyboardAndMouse"
	end

	local name = result.Name
	return if name == "MicroGamepad" then "Gamepad" else name
end

local function inGroup()
	local success, result = pcall(function()
		return LocalPlayer:IsInGroupAsync(FreeCoins.GROUP_ID)
	end)

	if not success then
		success, result = pcall(LocalPlayer.IsInGroup, LocalPlayer, FreeCoins.GROUP_ID)
	end

	return if success and type(result) == "boolean" then result else nil
end

local v12 = nil

local function runCard(freeCoins)
	local remoteEvent = Net:RemoteEvent(FreeCoins.REMOTE)
	local v13 = Window.new(freeCoins, { startOpen = false })
	local join = freeCoins:FindFirstChild("Join", true)
	local label = join and join:FindFirstChild("Label", true)
	local text = freeCoins:FindFirstChild("Text", true)
	local amount = freeCoins:FindFirstChild("Amount", true)

	if text then
		text.Text = string.format("Join the group and like the game for %d free coins!", FreeCoins.REWARD)
	end

	if amount then
		amount.Text = tostring(FreeCoins.REWARD)
	end

	local flag = false
	local v14 = nil
	local v15 = false
	local v16 = false
	local count = 0
	local v17 = false
	local v18 = nil

	local function label2(text2: string) -- 3 equivalent calls inferred from this helper
		if label then
			label.Text = text2
		end
	end
	local function resetLabel() -- 5 equivalent calls inferred from this helper
		label2(v14 and "CLAIM" or "JOIN GROUP") -- inferred equivalent call
	end

	local function hide(flag2: boolean?)
		if not flag then
			return
		end

		flag = false
		v13:close()

		if v18 then
			v18.Enabled = true
			v18 = nil
		end

		if v17 and not GameCamera.isLocked() then
			GameCamera.setLocked(true)
		end

		v17 = false
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(freeCoins) then
			GuiService.SelectedObject = nil
		end

		if flag2 ~= false and not v16 and v14 ~= true and LocalPlayer:GetAttribute(FreeCoins.CLAIMED) ~= true then
			FreeCoins2.book()
		end
	end

	local function show()
		if flag then
			return
		end

		flag = true
		v16 = false
		v15 = false
		count += 1
		local v19 = count
		resetLabel() -- inferred equivalent call
		v13:open()
		local move = moveAction() -- inferred equivalent call

		if move and move.Enabled then
			move.Enabled = false
			v18 = move
		end

		v17 = GameCamera.isLocked()

		if v17 then
			GameCamera.setLocked(false)
		end

		if preferredInput() == "Gamepad" and join then
			GuiService.SelectedObject = join
		end

		task.spawn(function()
			local v20 = inGroup()

			if count == v19 and v20 ~= nil then
				v14 = v20

				if flag and not v15 then
					resetLabel() -- inferred equivalent call
				end
			end
		end)
	end

	local function claim() -- 2 equivalent calls inferred from this helper
		label2("CLAIMING...") -- inferred equivalent call
		remoteEvent:FireServer("claim")
	end

	if join then
		Button.bind(join, {
			onActivated = function()
				if not flag or v15 then
					return
				end

				v15 = true

				if v14 then
					claim() -- inferred equivalent call
				else
					label2("JOINING...") -- inferred equivalent call
					local v19 = count
					local success, result = pcall(GroupService.PromptJoinAsync, GroupService, FreeCoins.GROUP_ID)

					if
						success
						and (result == Enum.GroupMembershipStatus.Joined or result == Enum.GroupMembershipStatus.AlreadyMember)
					then
						v14 = true
						claim() -- inferred equivalent call
					elseif count == v19 and flag then
						v15 = false
						resetLabel() -- inferred equivalent call

						if success and result == Enum.GroupMembershipStatus.JoinRequestPending then
							Alert.show("Your request to join the group is waiting to be accepted.", 4)
						elseif not success then
							warn("[FreeCoins] join prompt: " .. tostring(result))
							Alert.show("Couldn't open the group prompt. Try again in a moment.", 4)
						end
					end
				end
			end
		})
	end

	local closeButton = freeCoins:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(function()
			hide()
		end)
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and flag then
			hide()
		end
	end)

	remoteEvent.OnClientEvent:Connect(function(p, value)
		if p == "claimed" then
			v16 = true
			v15 = false

			if flag then
				flag = false
				v13:close()

				if v18 then
					v18.Enabled = true
					v18 = nil
				end

				if v17 and not GameCamera.isLocked() then
					GameCamera.setLocked(true)
				end

				v17 = false
				local selectedObject = GuiService.SelectedObject

				if selectedObject and selectedObject:IsDescendantOf(freeCoins) then
					GuiService.SelectedObject = nil
				end
			end

			Alert.show(
				string.format("+%d coins! Thanks for joining the group.", tonumber(value) or FreeCoins.REWARD),
				4
			)
		elseif p == "notMember" then
			v15 = false
			v14 = false
			resetLabel() -- inferred equivalent call
			Alert.show("You're not in the group yet. Join it to get your coins.", 4)
		elseif p == "error" then
			v15 = false
			resetLabel() -- inferred equivalent call

			if type(value) == "string" then
				Alert.show(value, 4)
			end

			if LocalPlayer:GetAttribute(FreeCoins.CLAIMED) == true then
				if not flag then
					return
				end

				flag = false
				v13:close()

				if v18 then
					v18.Enabled = true
					v18 = nil
				end

				if v17 and not GameCamera.isLocked() then
					GameCamera.setLocked(true)
				end

				v17 = false
				local selectedObject = GuiService.SelectedObject

				if selectedObject and selectedObject:IsDescendantOf(freeCoins) then
					GuiService.SelectedObject = nil
				end
			end
		end
	end)

	v12 = {
		open = function()
			if LocalPlayer:GetAttribute(FreeCoins.CLAIMED) == true then
				Alert.show("You've already claimed your free coins. Thanks for joining!", 3)
			else
				show()
			end
		end,
		isOpen = function()
			return flag
		end
	}

	watchLobby(function(flag2: boolean)
		if not flag2 then
			if not flag then
				return
			end

			flag = false
			v13:close()

			if v18 then
				v18.Enabled = true
				v18 = nil
			end

			if v17 and not GameCamera.isLocked() then
				GameCamera.setLocked(true)
			end

			v17 = false
			local selectedObject = GuiService.SelectedObject

			if selectedObject and selectedObject:IsDescendantOf(freeCoins) then
				GuiService.SelectedObject = nil
			end
		end
	end)
end

local function zoneBox(part)
	local neonFloor = part:FindFirstChild("NeonFloor")

	if neonFloor and neonFloor:IsA("BasePart") then
		return neonFloor.CFrame, neonFloor.Size
	end

	if part:IsA("BasePart") then
		return part.CFrame, part.Size
	end

	return part:GetBoundingBox()
end

local function zoneTest(part)
	local center = part:GetAttribute("Center")
	local radius = part:GetAttribute("Radius")

	if typeof(center) == "CFrame" and type(radius) == "number" then
		return function(vector3: Vector3): boolean
			local pointToObjectSpace = center:PointToObjectSpace(vector3)
			return pointToObjectSpace.Z <= 0
				and pointToObjectSpace.X * pointToObjectSpace.X + pointToObjectSpace.Z * pointToObjectSpace.Z <= radius * radius
				and pointToObjectSpace.Y > -2
				and pointToObjectSpace.Y < 12
		end
	end

	local neonFloor = part:FindFirstChild("NeonFloor")
	local cframe, v13

	if neonFloor and neonFloor:IsA("BasePart") then
		cframe = neonFloor.CFrame
		v13 = neonFloor.Size
	elseif part:IsA("BasePart") then
		cframe = part.CFrame
		v13 = part.Size
	else
		cframe, v13 = part:GetBoundingBox()
	end

	return function(vector3: Vector3): boolean
		local pointToObjectSpace = cframe:PointToObjectSpace(vector3)
		local v14 = pointToObjectSpace.Y + v13.Y / 2
		return math.abs(pointToObjectSpace.X) <= v13.X / 2
			and math.abs(pointToObjectSpace.Z) <= v13.Z / 2
			and v14 > -2
			and v14 < 12
	end
end

local function runZone(folder)
	local v13 = zoneTest(folder)
	folder.DescendantAdded:Connect(function()
		v13 = zoneTest(folder)
	end)
	folder.AttributeChanged:Connect(function()
		v13 = zoneTest(folder)
	end)
	local v14 = false
	local function step()
		local character = LocalPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")
		local v15

		if characterRoot == nil then
			v15 = false
		else
			v15 = characterRoot:IsA("BasePart") and v13(characterRoot.Position)
		end

		if v15 and not v14 and v12 and not v12.isOpen() then
			v12.open()
		end

		v14 = v15
	end
	local heartbeatConnection = nil
	local v15 = false

	local function sparkle()
		local enabled = v15

		if enabled then
			enabled = module == nil or not module.on()
		end

		for _, emitter in folder:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end
	end

	if module then
		module.changed:Connect(sparkle)
	end

	watchLobby(function(flag: boolean)
		v15 = flag
		sparkle()

		if flag and not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(step)
		elseif not flag and heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
			v14 = false
		end
	end)
end

function FreeCoins2.OnStart()
	v = newSkeleton()
	local tracks = script:FindFirstChild("Tracks")
	local refIdle, v13

	if tracks and tracks:IsA("ModuleScript") then
		local success, result = pcall(require, tracks)

		if success then
			refIdle, v13 = result.get("RefIdle")
		end
	end

	v2 = refIdle
	v3 = v13
	local tracks2 = script:FindFirstChild("Tracks")
	local refBook, v14

	if tracks2 and tracks2:IsA("ModuleScript") then
		local success, result = pcall(require, tracks2)

		if success then
			refBook, v14 = result.get("RefBook")
		end
	end

	v4 = refBook
	v5 = v14

	if not (v and v2) then
		warn("[FreeCoins] no skeleton or RefIdle track: the referee stands still")
	end

	local soundController = script.Parent:FindFirstChild("SoundController")
	local config = soundController and soundController:FindFirstChild("Config")

	if config and config:IsA("ModuleScript") then
		local success, result = pcall(require, config)

		if not success then
			result = nil
		end

		v10 = result
	end

	task.spawn(function()
		local freeCoins = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild("FreeCoins", 30)

		if freeCoins and freeCoins:IsA("GuiObject") then
			runCard(freeCoins)
		else
			warn("[FreeCoins] no GameUI.FreeCoins: the free coins zone can't open its card")
		end
	end)
	task.spawn(function()
		local lobby = workspace:WaitForChild("Lobby", 60)
		local freeCoins = lobby and lobby:WaitForChild("FreeCoins", 60)

		if not freeCoins then
			return
		end

		task.spawn(function()
			local zone = freeCoins:WaitForChild("Zone", 30)

			if zone then
				runZone(zone)
			end
		end)
		local referee = freeCoins:WaitForChild("Referee", 30)

		if referee and referee:IsA("Model") and v and v2 then
			task.defer(runReferee, referee)
		end
	end)
end

return FreeCoins2