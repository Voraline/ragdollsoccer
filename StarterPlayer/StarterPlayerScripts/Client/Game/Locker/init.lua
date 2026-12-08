local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Locker = require((Game:WaitForChild("Locker")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Shop = require((script.Parent:WaitForChild("Shop")))

local Emotes = script.Parent:FindFirstChild("Emotes")
local playback

if Emotes then
	playback = Emotes:FindFirstChild("Playback")
end

local module

if playback and playback:IsA("ModuleScript") then
	module = require(playback)
else
	module = nil
end

local Emotes2

if module then
	Emotes2 = require((Game:WaitForChild("Emotes")))
else
	Emotes2 = nil
end

local LocalPlayer = Players.LocalPlayer

local Locker2 = {}
Locker2.preview = nil
Locker2.firstOnPage = {}

local function fn() end

function Locker2.open()
	fn()
end

local v = { "Controls", "Mobile", "KickTools", "KickMeter" }

local v2 = {
	Ambient = Color3.fromRGB(70, 66, 62),
	OutdoorAmbient = Color3.fromRGB(70, 66, 62),
	Brightness = 0,
	EnvironmentDiffuseScale = 0,
	EnvironmentSpecularScale = 0.25,
	ExposureCompensation = 0
}

local v3 = {
	{
		at = Vector3.new(-3.5, 10, 8),
		aim = Vector3.new(0, 5.5, 0),
		brightness = 1.5,
		range = 18,
		angle = 55,
		color = Color3.fromRGB(255, 244, 228)
	},
	{
		at = Vector3.new(5, 4.5, 10),
		aim = Vector3.new(0, 4.5, 0),
		brightness = 0.8,
		range = 16,
		angle = 60,
		color = Color3.fromRGB(235, 240, 255)
	},
	{
		at = Vector3.new(3, 11, -4.5),
		aim = Vector3.new(0, 6, 0),
		brightness = 1.4,
		range = 13,
		angle = 55,
		color = Color3.fromRGB(225, 235, 255)
	}
}

local pages2 = { "Hair", "Accessories", "Face", "Boots" }

local v4 = {
	{ slot = "Hat", label = "HEAD" },
	{ slot = "Face", label = "FACE" }
}

local v5 = { MannequinRig.PRESETS.Red.Kit, MannequinRig.PRESETS.Blue.Kit }

local v6 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v6 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v6 = result
	end

	local benched

	if v6 then
		benched = v6.benched
	end

	return benched ~= nil and benched() == true
end

local function usingGamepad(): boolean
	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and result then
		return result == Enum.PreferredInput.Gamepad
	end

	return string.find(UserInputService:GetLastInputType().Name, "Gamepad") ~= nil
end

local function zoneBox(part)
	if part:IsA("BasePart") then
		return part.CFrame, part.Size
	end

	return part:GetBoundingBox()
end

local function onZone(lockerZone, cframe: CFrame, vector3: Vector3, characterRoot): boolean
	local v7 = lockerZone:GetAttribute("Radius")

	if type(v7) == "number" then
		local depth = lockerZone:GetAttribute("Depth")
		local pointToObjectSpace = lockerZone:GetPivot():PointToObjectSpace(characterRoot.Position)
		local v8 = pointToObjectSpace.X / v7
		local z = pointToObjectSpace.Z

		if type(depth) == "number" then
			v7 = depth
		end

		local v9 = z / v7
		return v8 * v8 + v9 * v9 <= 1
			and pointToObjectSpace.Z <= 0.5
			and pointToObjectSpace.Y > -2
			and pointToObjectSpace.Y < 12
	else
		local pointToObjectSpace = cframe:PointToObjectSpace(characterRoot.Position)
		local v8 = pointToObjectSpace.Y + vector3.Y / 2
		return math.abs(pointToObjectSpace.X) <= vector3.X / 2
			and math.abs(pointToObjectSpace.Z) <= vector3.Z / 2
			and v8 > -2
			and v8 < 12
	end
end

local function buildPreview()
	local lockerPlayer = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin"):Clone()
	lockerPlayer.Name = "LockerPlayer"
	local pelvis = lockerPlayer:FindFirstChild("Pelvis")
	local rotation = lockerPlayer:GetPivot().Rotation
	local minValue = 1e999

	for _, v7 in { "Left", "Right" } do
		local child = lockerPlayer:FindFirstChild(v7 .. "Foot")
		minValue = math.min(minValue, child.Position.Y - child.Size.Y / 2)
	end

	local v7 = pelvis.Position.Y - minValue

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.new(pelvis.Position) * rotation
	root.Parent = lockerPlayer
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

	for _, descendant in lockerPlayer:GetDescendants() do
		if descendant:IsA("BasePart") and descendant ~= root then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("AnimationConstraint") then
			descendant.IsKinematic = true
		end
	end

	lockerPlayer.PrimaryPart = root
	lockerPlayer:SetAttribute("BodyState", "Animated")
	lockerPlayer:SetAttribute("PelvisHeight", v7)
	return lockerPlayer, root, v7
end

local function bodyColors()
	local character = LocalPlayer.Character
	local attributes = {}

	for _, v7 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v7 .. "Color")

		if typeof(attribute) == "Color3" then
			attributes[v7] = attribute
		end
	end

	return attributes
end

local function fitCamera(view, instance, vector3: Vector3, value: number?)
	local boundingBox, v7 = instance:GetBoundingBox()
	local currentCamera = view.CurrentCamera or Instance.new("Camera")
	currentCamera.FieldOfView = 30
	local v8 = v7.Magnitude / 2 / 0.2679491924311227 * (value or 1)
	currentCamera.CFrame = CFrame.lookAt(boundingBox.Position + vector3.Unit * v8, boundingBox.Position)
	currentCamera.Parent = view
	view.CurrentCamera = currentCamera
end

local function bust(p: string, p2: string?, p3: string?, color: Color3?, expression: string?)
	local mannequin = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin")
	local model = Instance.new("Model")
	local clone = mannequin:FindFirstChild("Head"):Clone()

	for _, child in clone:GetChildren() do
		if child:IsA("Constraint") or child:IsA("JointInstance") then
			child:Destroy()
		end
	end

	clone.Anchored = true

	if color then
		clone.Color = color
	end

	clone.Parent = model
	model.PrimaryPart = clone

	model:SetAttribute(Locker.TEAM_COLOR, v5[1])

	if not (p2 or expression) then
		return model
	end

	local v7 = { Expression = expression }

	if p2 then
		v7[p] = p2
		v7[p .. "Color"] = p3
	end

	Locker.dress(model, v7)

	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end

	return model
end

local function boot(k: string?, color: Color3, patternColor: string?)
	local mannequin = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin")
	local model = Instance.new("Model")
	local leftFoot = mannequin:FindFirstChild("LeftFoot"):Clone()

	for _, child in leftFoot:GetChildren() do
		if child:IsA("Constraint") or child:IsA("JointInstance") then
			child:Destroy()
		end
	end

	leftFoot.Name = "LeftFoot"
	leftFoot.Anchored = true
	leftFoot.Color = color

	local look = leftFoot:FindFirstChild("Look")

	if look and look:IsA("BasePart") then
		look.Anchored = true
	end

	MannequinRig.fitSole(leftFoot)
	leftFoot.Parent = model
	model.PrimaryPart = leftFoot

	if not k then
		return model
	end

	model:SetAttribute(Locker.TEAM_COLOR, v5[1])
	Locker.dressBoots(model, { Pattern = k, PatternColor = patternColor })
	local lockerBootLeft = model:FindFirstChild("LockerBootLeft")

	if lockerBootLeft and lockerBootLeft:IsA("BasePart") then
		lockerBootLeft.Anchored = true
	end

	return model
end

function Locker2.OnStart()
	local v7 = Locker.assets() or ReplicatedStorage:WaitForChild("LockerAssets", 30)

	if v7 then
		for _, childName in { "Cosmetics", "BootShells", "BootPatterns", "Faces" } do
			task.spawn(function()
				local child = v7:WaitForChild(childName, 30)

				if child then
					pcall(function()
						ContentProvider:PreloadAsync({ child })
					end)
				end
			end)
		end
	end

	local lobby = workspace:WaitForChild("Lobby", 60)

	if not (v7 and lobby) then
		return
	end

	local lockerZone = lobby:WaitForChild("lockerZone", 30)

	if not (lockerZone and (lockerZone:IsA("BasePart") or lockerZone:IsA("Model"))) then
		warn("[Locker] no Workspace.Lobby.lockerZone: the locker room can't open")
		return
	end

	local v8, v9

	if lockerZone:IsA("BasePart") then
		v8 = lockerZone.CFrame
		v9 = lockerZone.Size
	else
		v8, v9 = lockerZone:GetBoundingBox()
	end

	lockerZone.DescendantAdded:Connect(function()
		local part = lockerZone
		local v10, v11

		if part:IsA("BasePart") then
			v10 = part.CFrame
			v11 = part.Size
		else
			v10, v11 = part:GetBoundingBox()
		end

		v8 = v10
		v9 = v11
	end)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI = playerGui:WaitForChild("GameUI")
	local locker = gameUI:WaitForChild("Locker", 30)

	if not locker then
		warn("[Locker] no GameUI.Locker: the locker room can't open")
		return
	end

	v7:WaitForChild("Cosmetics", 30)

	local v10 = {}
	task.spawn(function()
		local success, result = pcall(function()
			return Net:Invoke(Locker.LOAD)
		end)

		if success and type(result) == "table" then
			v10 = Locker.clean(result)
		end
	end)

	local v11 = Window.new(locker, { startOpen = false })
	local lockerMenu = InputActions.new("LockerMenu", {
		Priority = 200,
		Sink = true,
		Enabled = false
	})

	lockerMenu.Instance:SetAttribute("WorksInLobby", true)
	local v12 = nil
	local flag = false
	local v13 = false
	local flag2 = false

	for _ = 1, 300 do
		local room = lobby:FindFirstChild("Room") or workspace:FindFirstChild("Room")

		if room and room:IsA("Model") then
			v12 = room
			break
		end

		task.wait(0.1)
	end

	if not v12 then
		warn("[Locker] no Room in Workspace.Lobby or the Workspace: the locker room can't open")
		return
	end

	local function viewFrame() -- 2 equivalent calls inferred from this helper
		local pivot = v12:GetPivot()
		local v14 = (lockerZone:GetPivot().Position - pivot.Position) * Vector3.new(1, 0, 1)

		if v14.Magnitude < 0.001 then
			return pivot
		end

		local v15 = pivot.Position - v14.Unit * 4
		return CFrame.lookAt(v15, v15 - v14)
	end

	local v14 = viewFrame() -- inferred equivalent call
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ v12 })
		end)
	end)

	local lockerFade = Instance.new("ScreenGui")
	lockerFade.Name = "LockerFade"
	lockerFade.IgnoreGuiInset = true
	lockerFade.DisplayOrder = 50
	lockerFade.ResetOnSpawn = false
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Parent = lockerFade
	lockerFade.Parent = playerGui
	local v15 = nil
	local function fadeIn()
		if v15 then
			v15:Cancel()
		end

		frame.BackgroundTransparency = 0
		v15 = TweenService:Create(
			frame,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.08),
			{ BackgroundTransparency = 1 }
		)

		v15:Play()
	end
	local v16 = nil
	local v17 = nil
	local v18 = 0
	local preview2 = nil
	local v19 = 0
	local v20 = 0
	local v21 = 0
	local v22 = 14.5
	local v23 = nil
	local v24 = false
	local v25 = 0
	local visibility = {}
	local v26 = {}
	local childSet = {}
	local billboardGuiSet = {}
	local v27 = nil
	local fieldOfView = 70
	local v28 = false
	local function fn2() end
	local function fn3() end
	local v29 = nil

	local v30 = nil
	local v31 = false
	local total = 0
	local total2 = 0
	local v32 = 0
	local v36 = 0
	local v37 = 0
	local v38 = 1
	local kit3 = nil
	local scrollingFrames = {}

	local function usesTeam(): boolean
		if v10.BootColor == Locker.TEAM or v10.PatternColor == Locker.TEAM then
			return true
		end

		for _, v40 in v4 do
			if v10[v40.slot .. "Color"] == Locker.TEAM then
				return true
			end
		end

		return false
	end

	local function teamShown()
		local v40 = os.clock() % 3.2
		local v41

		if v40 < 1.3 then
			v41 = 0
		elseif v40 < 1.6 then
			v41 = (v40 - 1.3) / 0.3
		else
			v41 = v40 < 2.9 and 1 or 1 - (v40 - 2.6 - 0.3) / 0.3
		end

		local v42 = v41 * v41 * (3 - 2 * v41)
		return v5[1]:Lerp(v5[2], v42)
	end

	local count = 0
	local function changed()
		if v16 then
			local boot2 = v10.BootColor == nil and bodyColors().Boot

			if boot2 then
				MannequinRig.applyColors(v16, { Boot = boot2 })
			end

			Locker.dressSkin(v16, v10)
			Locker.dress(v16, v10)

			if v30 then
				v30.dress(v16)
			end
		end

		fn2()
		count += 1
		local v40 = count
		task.delay(0.35, function()
			if v40 == count then
				Net:RemoteEvent(Locker.SAVE):FireServer(v10)
			end
		end)
	end

	local function setMovement(enabled: boolean)
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

		for childName, v40 in {
			Mannequin = { "Move", "Sprint" },
			Camera = { "ShiftLock" }
		} do
			local child = playerScripts and playerScripts:FindFirstChild(childName)

			for _, childName2 in v40 do
				local inputAction = child and child:FindFirstChild(childName2)

				if inputAction and inputAction:IsA("InputAction") then
					inputAction.Enabled = enabled
				end
			end
		end
	end

	local function placePreview() -- 2 equivalent calls inferred from this helper
		if v17 and v12 then
			v17.CFrame = v14 * CFrame.new(0, v18, 0) * CFrame.Angles(0, 3.141592653589793 + v19, 0)
		end
	end

	local function enter()
		if flag then
			return
		end

		flag = true
		fadeIn()
		v14 = viewFrame() -- inferred equivalent call
		local preview, root, v41 = buildPreview()
		v16 = preview
		v17 = root
		v18 = v41
		MannequinRig.applyColors(preview, bodyColors())
		v19 = 0
		v20 = 0
		v21 = 0
		v22 = 14.5
		total2 = 0
		placePreview() -- inferred equivalent call
		preview.Parent = workspace
		preview:SetAttribute(Locker.TEAM_COLOR, teamShown())

		Locker.dressSkin(preview, v10)
		Locker.dress(preview, v10)
		local v42 = preview:GetAttribute("KitColor")
		local chest = preview:FindFirstChild("Chest")

		if typeof(v42) ~= "Color3" then
			if chest and chest:IsA("BasePart") then
				v42 = chest.Color
			else
				v42 = nil
			end
		end

		kit3 = v42
		v31 = false
		total = 0
		v38 = 1

		if v30 then
			v30.dress(preview)
		end

		preview2 = MannequinAnimation.new(preview, { root = root })
		Locker2.preview = preview2

		for k, v43 in v2 do
			v26[k] = Lighting[k]
			Lighting[k] = v43
		end

		local lockerLamps = Instance.new("Folder")
		lockerLamps.Name = "LockerLamps"

		for _, v43 in v3 do
			local lamp = Instance.new("Part")
			lamp.Name = "Lamp"
			lamp.Anchored = true
			lamp.CanCollide = false
			lamp.CanQuery = false
			lamp.CanTouch = false
			lamp.CastShadow = false
			lamp.Transparency = 1
			lamp.Size = Vector3.new(0.2, 0.2, 0.2)
			lamp.CFrame = CFrame.lookAt(v14 * v43.at, v14 * v43.aim)
			local spotLight = Instance.new("SpotLight")
			spotLight.Face = Enum.NormalId.Front
			local brightness = v43.brightness
			local range = v43.range
			local angle = v43.angle
			local color = v43.color
			spotLight.Brightness = brightness
			spotLight.Range = range
			spotLight.Angle = angle
			spotLight.Color = color
			spotLight.Shadows = false
			spotLight.Parent = lamp
			lamp.Parent = lockerLamps
		end

		lockerLamps.Parent = workspace
		v27 = lockerLamps

		for _, child in Lighting:GetChildren() do
			if not ((child:IsA("DepthOfFieldEffect") or child:IsA("SunRaysEffect")) and child.Enabled) then
				continue
			end

			childSet[child] = true
			child.Enabled = false
		end

		for _, billboardGui in lockerZone:GetDescendants() do
			if not (billboardGui:IsA("BillboardGui") and billboardGui.Enabled) then
				continue
			end

			billboardGuiSet[billboardGui] = true
			billboardGui.Enabled = false
		end

		fieldOfView = workspace.CurrentCamera.FieldOfView

		for _, childName in v do
			local instance = gameUI:FindFirstChild(childName)

			if instance and instance:IsA("GuiObject") and visibility[instance] == nil then
				visibility[instance] = instance.Visible
				instance.Visible = false
			elseif instance and instance:IsA("Folder") then
				for _, guiObject in instance:GetChildren() do
					if not (guiObject:IsA("GuiObject") and visibility[guiObject] == nil) then
						continue
					end

					visibility[guiObject] = guiObject.Visible
					guiObject.Visible = false
				end
			end
		end

		setMovement(false)
		v28 = GameCamera.isLocked()

		if v28 then
			GameCamera.setLocked(false)
		end

		lockerMenu:SetEnabled(true)
		fn2()

		for _, v43 in scrollingFrames do
			v43.CanvasPosition = Vector2.zero
		end

		if v29 then
			v29.showHome()
		end

		v11:open()

		if usingGamepad() then
			fn3()
		end
	end

	local function leave()
		if not flag then
			return
		end

		flag = false
		v13 = true
		v11:close()
		lockerMenu:SetEnabled(false)

		if v30 and v31 then
			v30.shown(false, nil)
		end

		v31 = false
		total = 0
		v38 = 1

		if preview2 then
			preview2:destroy()
			preview2 = nil
		end

		Locker2.preview = nil

		if v16 then
			v16:Destroy()
			v16 = nil
			v17 = nil
		end

		if v27 then
			v27:Destroy()
			v27 = nil
		end

		for k, v40 in v26 do
			Lighting[k] = v40
		end

		table.clear(v26)

		for k in childSet do
			if k.Parent then
				k.Enabled = true
			end
		end

		table.clear(childSet)

		for k in billboardGuiSet do
			k.Enabled = true
		end

		table.clear(billboardGuiSet)
		workspace.CurrentCamera.FieldOfView = fieldOfView

		for k, visible in visibility do
			k.Visible = visible
		end

		table.clear(visibility)
		setMovement(true)

		if v28 and not GameCamera.isLocked() then
			GameCamera.setLocked(true)
		end

		v28 = false
		v23 = nil
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(locker) then
			GuiService.SelectedObject = nil
		end

		GameCamera.cut()
	end

	local templates = locker:FindFirstChild("Templates")
	local tile = templates and templates:FindFirstChild("Tile")
	local swatch = templates and templates:FindFirstChild("Swatch")
	local tabs = locker:FindFirstChild("Tabs")
	local pages = locker:FindFirstChild("Pages")
	assert(tile and swatch and tabs and pages, "[Locker] GameUI.Locker is missing its Tabs, Pages or Templates")

	local color = Color3.fromRGB(23, 21, 18)
	local color2 = Color3.fromRGB(255, 249, 235)
	local v40 = "Hair"
	local buttonsByChildName = {}

	local v41 = {}

	local v42 = {}
	local firstOnPage = Locker2.firstOnPage

	if tabs:FindFirstChild("Emotes") and pages:FindFirstChild("Emotes") and not table.find(pages2, "Emotes") then
		table.insert(pages2, 1, "Emotes")
	end

	local function showPage(p: string)
		v40 = p

		for _, childName in pages2 do
			local guiObject = pages:FindFirstChild(childName)

			if guiObject and guiObject:IsA("GuiObject") then
				guiObject.Visible = childName == p
			end

			local v43 = buttonsByChildName[childName]
			local plate = v43 and v43:FindFirstChild("Plate")
			local label = plate and plate:FindFirstChild("Label")

			if not (plate and label) then
				continue
			end

			local backgroundColor

			if childName == p then
				backgroundColor = color
			else
				backgroundColor = color2
			end

			plate.BackgroundColor3 = backgroundColor
			local textColor = if childName == p then color2 else color
			label.TextColor3 = textColor
		end

		if v29 then
			v29.titled(p)
		end
	end

	for _, childName in pages2 do
		local button = tabs:FindFirstChild(childName)

		if not (button and button:IsA("GuiButton")) then
			continue
		end

		buttonsByChildName[childName] = button
		Button.bind(button, {
			onActivated = function()
				showPage(childName)
			end
		})
	end

	local function mark(instance, visible: boolean) -- 3 equivalent calls inferred from this helper
		local mark2 = instance:FindFirstChild("Mark")

		if mark2 and mark2:IsA("GuiObject") then
			mark2.Visible = visible
		end
	end

	local function newTile(parent, name: string, text: string, layoutOrder: number, onActivated)
		local clone = tile:Clone()
		clone.Name = name
		clone.LayoutOrder = layoutOrder
		clone.Visible = true
		local label = clone:FindFirstChild("Label", true)

		if label and label:IsA("TextLabel") then
			label.Text = text
		end

		Button.bind(clone, { onActivated = onActivated })
		clone.Parent = parent
		return clone
	end

	local function nice(name: string) -- 3 equivalent calls inferred from this helper
		return (string.upper((name:gsub("(%l)(%u)", "%1 %2"))))
	end

	local hint = locker:FindFirstChild("Hint")
	local text2 = not hint and "" or hint.Text
	local count2 = 0
	local function showHint(text: string, duration: number) -- 4 equivalent calls inferred from this helper
		if not hint then
			return
		end

		count2 += 1
		local v44 = count2
		hint.Text = text
		task.delay(duration, function()
			if v44 == count2 and hint then
				hint.Text = text2
			end
		end)
	end
	local function lockedHint()
		showHint("Locked: get it from a pack in the shop", 2.5) -- inferred equivalent call
	end
	local function lock(tile2, visible: boolean)
		local locked = tile2:FindFirstChild("Locked", true)

		if not locked and visible then
			locked = Instance.new("Frame")
			locked.Name = "Locked"
			locked.Size = UDim2.fromScale(1, 1)
			locked.BackgroundColor3 = color
			locked.BackgroundTransparency = 0.45
			locked.BorderSizePixel = 0
			locked.ZIndex = 4
			local icon = Instance.new("ImageLabel")
			icon.Name = "Icon"
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.42)
			icon.Size = UDim2.fromScale(0.34, 0.34)
			icon.BackgroundTransparency = 1
			icon.Image = "rbxassetid://132743056452450"
			icon.ImageColor3 = Color3.new(1, 1, 1)
			icon.ScaleType = Enum.ScaleType.Fit
			icon.ZIndex = 5
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.Parent = icon
			icon.Parent = locked
			locked.Parent = tile2:FindFirstChild("Fill") or tile2
		end

		if locked then
			locked.Visible = visible
		end
	end

	local function itemTiles(parent, slot: string, page: string)
		local v44 = {
			slot = slot,
			tiles = {},
			order = { None = 0 },
			kind = "item",
			page = page
		}
		local none = newTile(parent, "None", "NONE", 0, function()
			v10[slot] = nil
			changed()
		end)
		local view = none:FindFirstChild("View", true)

		if view then
			view.Visible = false
		end

		local noneText = none:FindFirstChild("NoneText", true)

		if noneText and noneText:IsA("GuiObject") then
			noneText.Visible = true
		end

		v44.tiles.None = none

		for k, v46 in Locker.items(slot) do
			v44.order[v46.name] = k
			local tiles = v44.tiles
			local name = v46.name
			tiles[name] = newTile(parent, v46.name, nice(v46.name), k, function() -- inferred equivalent call
				if Shop.owns(slot, v46.name) then
					v10[slot] = v46.name
					changed()
				else
					showHint("Locked: get it from a pack in the shop", 2.5) -- inferred equivalent call
				end
			end)
		end

		table.insert(v41, v44)
		return v44
	end

	local hair = pages:FindFirstChild("Hair")
	local items = hair and hair:FindFirstChild("Items")

	if items then
		firstOnPage.Hair = itemTiles(items, "Hair", "Hair").tiles.None
	end

	local slot = v4[1].slot
	local labelsBySlot = {}
	local v44 = {}
	local accessories = pages:FindFirstChild("Accessories")
	local styleHeading = accessories and accessories:FindFirstChild("StyleHeading")

	local colorHeading = accessories and accessories:FindFirstChild("ColorHeading")
	local v45

	if colorHeading == nil then
		v45 = false
	else
		v45 = colorHeading.Visible
	end

	local items2 = accessories and accessories:FindFirstChild("Items")
	local slots = accessories and accessories:FindFirstChild("Slots")

	if items2 and slots then
		for k, v46 in v4 do
			labelsBySlot[v46.slot] = v46.label
			itemTiles(items2, v46.slot, "Accessories")
			v44[v46.slot] = newTile(slots, "Slot" .. v46.slot, v46.label, k, function()
				slot = v46.slot
				fn2()
			end)
		end

		firstOnPage.Accessories = v44[v4[1].slot]
	end

	local face = pages:FindFirstChild("Face")
	local items3 = face and face:FindFirstChild("Items")

	if items3 then
		v7:WaitForChild("Faces", 10)
		local v46 = {
			slot = "Expression",
			tiles = {},
			order = {},
			kind = "face",
			page = "Face"
		}

		for k, v47 in Locker.faces() do
			local displayName = v47.look:GetAttribute("DisplayName")
			local v48

			if type(displayName) == "string" then
				v48 = string.upper(displayName)
			else
				v48 = nice(v47.name) -- inferred equivalent call
			end

			v46.order[v47.name] = k
			v46.tiles[v47.name] = newTile(items3, v47.name, v48, k, function()
				if v47.name == Locker.DEFAULT_FACE or Shop.owns("Expression", v47.name) then
					local v49 = v10
					local expression

					if v47.name ~= Locker.DEFAULT_FACE then
						expression = v47.name
					end

					v49.Expression = expression
					changed()
				else
					showHint("Locked: get it from a pack in the shop", 2.5) -- inferred equivalent call
				end
			end)
		end

		table.insert(v41, v46)
		firstOnPage.Face = v46.tiles[Locker.DEFAULT_FACE]
	end

	local boots = pages:FindFirstChild("Boots")
	local patterns = boots and boots:FindFirstChild("Patterns")

	if patterns then
		local v46 = {
			slot = "Pattern",
			tiles = {},
			order = { None = 0 },
			kind = "pattern",
			page = "Boots"
		}
		v46.tiles.None = newTile(patterns, "None", "NONE", 0, function()
			v10.Pattern = nil
			changed()
		end)

		for k, v47 in Locker.patterns() do
			v46.order[v47.name] = k
			local tiles = v46.tiles
			local name = v47.name
			tiles[name] = newTile(patterns, v47.name, nice(v47.name), k, function() -- inferred equivalent call
				v10.Pattern = v47.name
				changed()
			end)
		end

		table.insert(v41, v46)
	end

	local v46 = {
		{ "Hair", "Colors", "HairColor", Locker.HAIR_COLORS },
		{ "Accessories", "Colors", "AccessoryColor", Locker.COLORS },
		{ "Boots", "BootColors", "BootColor", Locker.BOOT_COLORS },
		{ "Boots", "PatternColors", "PatternColor", Locker.BOOT_COLORS }
	}

	local function swatchKey(p: string) -- 3 equivalent calls inferred from this helper
		if p == "AccessoryColor" then
			return slot .. "Color"
		end

		return p
	end

	local function newSwatch(parent, name: string, layoutOrder: number, onActivated)
		local clone = swatch:Clone()
		clone.Name = name
		clone.LayoutOrder = layoutOrder
		clone.Visible = true
		local fill = clone:FindFirstChild("Fill")

		if fill and fill:IsA("GuiObject") then
			fill.BackgroundColor3 = Color3.fromHex(name)
		end

		Button.bind(clone, { onActivated = onActivated })
		clone.Parent = parent
		return clone
	end

	for _, v47 in v46 do
		local child = pages:FindFirstChild(v47[1])
		local child2 = child and child:FindFirstChild(v47[2])

		if not child2 then
			continue
		end

		local v48 = { key = v47[3], swatches = {} }

		for k, v49 in v47[4] do
			local v50 = v49
			v48.swatches[v49] = newSwatch(child2, v49, k, function()
				local v51 = swatchKey(v47[3]) -- inferred equivalent call
				local v52 = v10
				local v53

				if v10[v51] ~= v50 then
					v53 = v50
				end

				v52[v51] = v53
				changed()
			end)
		end

		if v47[1] == "Boots" or v47[3] == "AccessoryColor" then
			local clone = swatch:Clone()
			clone.Name = Locker.TEAM
			clone.LayoutOrder = 0
			clone.Visible = true
			local fill = clone:FindFirstChild("Fill")

			if fill and fill:IsA("GuiObject") then
				fill.BackgroundColor3 = Color3.new(1, 1, 1)
				local uiGradient = Instance.new("UIGradient")
				uiGradient.Rotation = 45
				uiGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, v5[1]),
					ColorSequenceKeypoint.new(0.5, v5[1]),
					ColorSequenceKeypoint.new(0.501, v5[2]),
					ColorSequenceKeypoint.new(1, v5[2])
				})

				uiGradient.Parent = fill
				local teamLabel = Instance.new("TextLabel")
				teamLabel.Name = "TeamLabel"
				teamLabel.AnchorPoint = Vector2.new(0.5, 0.5)
				teamLabel.Position = UDim2.fromScale(0.5, 0.5)
				teamLabel.Size = UDim2.fromScale(0.86, 0.4)
				teamLabel.BackgroundTransparency = 1
				teamLabel.Text = "TEAM"
				teamLabel.TextColor3 = color2
				teamLabel.TextScaled = true
				teamLabel.FontFace = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
				teamLabel.ZIndex = fill.ZIndex + 1
				local uiStroke = Instance.new("UIStroke")
				uiStroke.Color = color
				uiStroke.Transparency = 0.55
				uiStroke.Parent = teamLabel
				teamLabel.Parent = fill
			end

			Button.bind(clone, {
				onActivated = function()
					local v49 = swatchKey(v47[3]) -- inferred equivalent call
					local v50 = v10
					local v51

					if v10[v49] ~= Locker.TEAM then
						v51 = Locker.TEAM
					end

					v50[v49] = v51

					if v10[v49] then
						showHint("Team colour: red or blue, or your club's colour", 3.5) -- inferred equivalent call
					end

					changed()
				end
			})

			clone.Parent = child2
			v48.swatches[Locker.TEAM] = clone

			local uiGridLayout = child2:FindFirstChildOfClass("UIGridLayout")
			local v49 = not uiGridLayout and 0 or uiGridLayout.FillDirectionMaxCells
			local v50 = #v47[4] + 1

			if uiGridLayout and v49 > 0 and v50 % v49 ~= 0 and v50 % (v49 + 1) == 0 then
				local cellSize = uiGridLayout.CellSize
				local v51 = (1 - v49 * uiGridLayout.CellPadding.X.Scale) / (v49 + 1)
				uiGridLayout.CellSize = UDim2.new(
					v51,
					cellSize.X.Offset,
					cellSize.Y.Scale * v51 / cellSize.X.Scale,
					cellSize.Y.Offset
				)
				uiGridLayout.FillDirectionMaxCells = v49 + 1
			end
		end

		table.insert(v42, v48)

		if v47[1] == "Boots" and v47[3] == "BootColor" then
			firstOnPage.Boots = v48.swatches[Locker.TEAM]
		end
	end

	local face2 = pages:FindFirstChild("Face")
	local skinTones = face2 and face2:FindFirstChild("SkinTones")

	if skinTones then
		local v47 = { key = "Skin", swatches = {}, default = Locker.DEFAULT_SKIN }

		for k, v48 in Locker.SKIN_TONES do
			v47.swatches[v48] = newSwatch(skinTones, v48, k, function()
				local skin = v48

				if v10.Skin ~= skin then
					v10.Skin = skin
					changed()
				end
			end)
		end

		table.insert(v42, v47)
		firstOnPage.Face = v47.swatches[Locker.DEFAULT_SKIN]
	end

	local v47 = {}
	local function clearView(view)
		for _, model in view:GetChildren() do
			if model:IsA("Model") then
				model:Destroy()
			end
		end
	end
	fn2 = function()
		local skin = Locker.skin(v10)
		local expression = v10.Expression
		local v48

		if v10.BootColor == Locker.TEAM then
			v48 = v5[1]
		else
			v48 = Locker.toColor(v10.BootColor) or bodyColors().Boot or MannequinRig.PRESETS.Blue.Boot
		end

		for _, v49 in v41 do
			local v50 = v10[v49.slot] or v49.kind ~= "face" and "None" or Locker.DEFAULT_FACE

			local visible = v49.page ~= "Accessories" or v49.slot == slot

			for k, tile2 in v49.tiles do
				tile2.Visible = visible
				mark(tile2, k == v50) -- inferred equivalent call
				local v52 = v49.kind == "item" and k ~= "None" and not Shop.owns(v49.slot, k)

				if not v52 then
					if v49.kind == "face" and k ~= Locker.DEFAULT_FACE then
						v52 = not Shop.owns("Expression", k)
					else
						v52 = false
					end
				end

				lock(tile2, v52)

				tile2.LayoutOrder = v49.order[k] + (v52 and 10000 or 0)
				local view = tile2:FindFirstChild("View", true)

				if not (visible and view and view:IsA("ViewportFrame") and k ~= "None") then
					continue
				end

				local v53

				if v49.kind == "item" then
					v53 = k .. "|" .. tostring(v10[v49.slot .. "Color"]) .. "|" .. tostring(skin) .. "|" .. tostring(expression)
				elseif v49.kind == "face" then
					v53 = k .. "|" .. tostring(skin)
				else
					v53 = k .. "|" .. v48:ToHex() .. "|" .. tostring(v10.PatternColor)
				end

				if v47[tile2] == v53 then
					continue
				end

				v47[tile2] = v53
				clearView(view)

				if v49.kind == "item" then
					local v54 = bust(v49.slot, k, v10[v49.slot .. "Color"], skin, expression)
					v54.Parent = view

					fitCamera(view, v54, Vector3.new(-0.55, 0.25, -1), 0.95)
				elseif v49.kind == "face" then
					local v54 = bust("Expression", k, nil, skin)
					v54.Parent = view

					view.LightDirection = Vector3.new(-0.4, -0.7, 1)
					fitCamera(view, v54, Vector3.new(0, 0.12, -1), 0.62)
				else
					local v54 = boot(k, v48, v10.PatternColor)
					v54.Parent = view

					fitCamera(view, v54, Vector3.new(-1, 0.3, -0.2), 0.6)
				end
			end
		end

		for k, v49 in v44 do
			mark(v49, k == slot) -- inferred equivalent call
			local v50 = v10[k]
			local v51 = v10[k .. "Color"]
			local noneText = v49:FindFirstChild("NoneText", true)

			if noneText and noneText:IsA("GuiObject") then
				noneText.Visible = v50 == nil
			end

			local view = v49:FindFirstChild("View", true)

			if not (view and view:IsA("ViewportFrame")) then
				continue
			end

			view.Visible = v50 ~= nil
			local v52 = tostring(v50) .. "|" .. tostring(v51) .. "|" .. tostring(skin) .. "|" .. tostring(expression)

			if v47[v49] == v52 then
				continue
			end

			v47[v49] = v52
			clearView(view)

			if not v50 then
				continue
			end

			local v53 = bust(k, v50, v51, skin, expression)
			v53.Parent = view
			fitCamera(view, v53, Vector3.new(-0.55, 0.25, -1), 0.95)
		end

		if styleHeading then
			styleHeading.Text = (labelsBySlot[slot] or "") .. " ACCESSORIES"
		end

		local item = Locker.item(slot, v10[slot])
		local v49

		if item == nil then
			v49 = false
		else
			v49 = item:GetAttribute("FixedColor") == true
		end

		if colorHeading then
			colorHeading.Visible = v45 and not v49
		end

		for _, v50 in v42 do
			local v52 = v10[swatchKey(v50.key)] or v50.default -- inferred equivalent call
			local v53 = v49 and v50.key == "AccessoryColor"

			for k, swatch2 in v50.swatches do
				mark(swatch2, k == v52) -- inferred equivalent call

				if swatch2.Visible == v53 then
					swatch2.Visible = not v53
				end
			end
		end
	end

	Shop.changed:Connect(function()
		fn2()
	end)

	for _, child in pages:GetChildren() do
		for _, scrollingFrame in child:GetChildren() do
			local uiGridLayout = scrollingFrame:FindFirstChildWhichIsA("UIGridLayout")

			if not (scrollingFrame:IsA("ScrollingFrame") and uiGridLayout) then
				continue
			end

			local cellSize = uiGridLayout.CellSize
			local cellPadding = uiGridLayout.CellPadding
			scrollingFrame.CanvasSize = UDim2.new()
			scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
			scrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.Always
			local v48 = scrollingFrame

			local function fit()
				local absoluteSize = v48.AbsoluteSize
				local scrollBarThickness = math.max(4, (math.round(absoluteSize.X * 0.014)))
				v48.ScrollBarThickness = scrollBarThickness

				local v50 = absoluteSize.X - scrollBarThickness
				local y = absoluteSize.Y
				uiGridLayout.CellSize = UDim2.fromOffset(
					math.floor(cellSize.X.Scale * v50 + cellSize.X.Offset),
					(math.floor(cellSize.Y.Scale * y + cellSize.Y.Offset))
				)

				uiGridLayout.CellPadding = UDim2.fromOffset(
					math.floor(cellPadding.X.Scale * v50 + cellPadding.X.Offset),
					(math.floor(cellPadding.Y.Scale * y + cellPadding.Y.Offset))
				)
			end
			scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
			fit()
			table.insert(scrollingFrames, scrollingFrame)
		end
	end

	fn3 = function()
		local selectedObject

		if v29 and v29.atHome() then
			selectedObject = v29.first()
		else
			selectedObject = firstOnPage[v40]
		end

		if selectedObject then
			GuiService.SelectedObject = selectedObject
		end
	end

	local done = locker:FindFirstChild("Done", true)

	if done and done:IsA("GuiButton") then
		Button.bind(done, { onActivated = leave })
	end

	local closeButton = locker:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(leave)
	end

	lockerMenu:Bind("CloseLocker", {
		Bindings = { Enum.KeyCode.ButtonB },
		Pressed = function()
			if v29 and not v29.atHome() then
				v29.back()
			else
				leave()
			end
		end
	})

	local function stepPage(p: number)
		if v29 and v29.atHome() then
			return
		end

		local v48 = table.find(pages2, v40) or 1

		for _ = 1, #pages2 do
			v48 = (v48 - 1 + p) % #pages2 + 1
			local child = pages:FindFirstChild(pages2[v48])

			if not child or child:GetAttribute("Off") ~= true then
				break
			end
		end

		showPage(pages2[v48])

		if usingGamepad() then
			fn3()
		end
	end
	lockerMenu:Bind("PrevPage", {
		Bindings = { Enum.KeyCode.ButtonL1 },
		Pressed = function()
			stepPage(-1)
		end
	})

	lockerMenu:Bind("NextPage", {
		Bindings = { Enum.KeyCode.ButtonR1 },
		Pressed = function()
			stepPage(1)
		end
	})

	local kit = script:FindFirstChild("Kit")
	local kit2 = pages:FindFirstChild("Kit")

	if kit and kit:IsA("ModuleScript") and kit2 and kit2:IsA("Frame") then
		local success, result = pcall(require, kit)
		local success2, result2

		if success and type(result) == "table" and type(result.start) == "function" then
			success2, result2 = pcall(result.start, {
				page = kit2,
				number = function()
					return v10.Number
				end,
				setNumber = function(number: string?)
					v10.Number = number
					changed()
				end,
				leave = leave,
				teamColor = teamShown
			})
		else
			success2 = false
		end

		if success2 and result2 then
			v30 = result2
			table.insert(pages2, table.find(pages2, "Boots") or #pages2 + 1, "Kit")
			local first = result2.first()

			if first then
				firstOnPage.Kit = first
			end
		else
			if success then
				result = result2
			end

			warn("[Locker] KIT page: " .. tostring(result))
		end
	end

	local playerCards = script:FindFirstChild("PlayerCards")
	local playerCards2 = pages:FindFirstChild("PlayerCards")

	if
		playerCards
		and playerCards:IsA("ModuleScript")
		and playerCards2
		and playerCards2:IsA("GuiObject")
		and templates
	then
		local success, result = pcall(require, playerCards)
		local success2, result2

		if success and type(result) == "table" and type(result.start) == "function" then
			success2, result2 = pcall(result.start, {
				frame = locker,
				page = playerCards2,
				templates = templates,
				back = function()
					if v29 and not v29.atHome() and v40 == "PlayerCards" then
						v29.back()
					end
				end,
				setFirst = function(playerCards3)
					firstOnPage.PlayerCards = playerCards3
				end
			})
		else
			success2 = false
		end

		if success2 and result2 then
			local index = table.find(pages2, "Face")
			local v48

			if index then
				v48 = index + 1
			else
				v48 = #pages2 + 1
			end

			table.insert(pages2, v48, "PlayerCards")
			local first = result2.first()

			if first then
				firstOnPage.PlayerCards = first
			end
		else
			if success then
				result = result2
			end

			warn("[Locker] PLAYER CARDS page: " .. tostring(result))
		end
	end

	showPage("Hair")

	local function cardLook()
		local skin

		if type(v10.Skin) == "string" then
			skin = v10.Skin
		else
			skin = Locker.NEW_PLAYER_SKIN or Locker.SKIN_TONES[5]
		end

		local v49

		if v30 and type(v30.look) == "function" then
			v49 = v30.look()
		end

		local packed

		if type(v49) == "table" then
			packed = v49.packed
		end

		local plain

		if type(v49) == "table" then
			plain = v49.plain
		end

		return { skin = skin, packed = packed, plain = plain }
	end

	local home = script:FindFirstChild("Home")
	local success, result = pcall(require, home)

	if success and type(result) == "table" and type(result.start) == "function" then
		local success2, result2 = pcall(result.start, {
			frame = locker,
			pages = pages2,
			open = function(self: string)
				showPage(self)

				if usingGamepad() then
					fn3()
				end
			end,
			gamepad = usingGamepad,
			look = cardLook
		})

		if success2 then
			v29 = result2
		else
			warn("[Locker] home page: " .. tostring(result2))
		end
	elseif home then
		warn("[Locker] home page: " .. tostring(result))
	end

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not flag or gameProcessed or v23 then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			v23 = input
			v25 = input.Position.X
			v24 = false
			v20 = 0
		end
	end)
	UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if not flag then
			return
		end

		if
			v23
			and (input == v23 or v23.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		then
			local x = input.Position.X
			local v48

			if input.Delta.X == 0 or UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
				v48 = x - v25
			else
				v48 = input.Delta.X
			end

			v25 = x
			v19 += v48 * 0.011

			v20 = v48 * 0.011 * 60
			v24 = true
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and not gameProcessed then
			v22 = math.clamp(v22 * (1 - 0.08 * input.Position.Z), 10, 14.5)
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			local x = input.Position.X
			v21 = not (math.abs(x) > 0.18) and 0 or x
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if v23 and (input == v23 or input.UserInputType == v23.UserInputType) then
			v23 = nil

			if not v24 then
				v20 = 0
			end
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v21 = 0
		end
	end)

	UserInputService.TouchPinch:Connect(function(_, p, _, p2, p3)
		if flag and not p3 and p2 == Enum.UserInputState.Change then
			v22 = math.clamp(14.5 / math.max(p, 0.01), 10, 14.5)
		end
	end)

	RunService:BindToRenderStep("LockerCamera", Enum.RenderPriority.Camera.Value + 5, function(p)
		if not (flag and v16 and preview2) then
			return
		end

		local v48

		if v30 == nil then
			v48 = false
		else
			v48 = pages.Visible and v40 == "Kit"
		end

		if v48 ~= v31 then
			v31 = v48
			v30.shown(v48, v16)

			if not v48 then
				if kit3 then
					MannequinRig.applyColors(v16, { Kit = kit3 })
				end

				v30.dress(v16)
			end

			local v49 = v19
			local v50 = v19 + (((v48 and 3.141592653589793 or 0) - v19 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793)
			v36 = v49
			v37 = v50
			v38 = 0
			v20 = 0
		end

		if v31 then
			v30.step(v16)
		end

		if v38 < 1 then
			if v23 then
				v38 = 1
			else
				v38 = math.min(1, v38 + p / 0.55)
				local v49 = v38 * v38 * (3 - v38 * 2)
				v19 = v36 + (v37 - v36) * v49
			end
		end

		total += ((v31 and 1 or 0) - total) * (1 - math.exp(-7 * p))

		if not v23 and v38 >= 1 then
			v19 += v20 * p
			v20 *= math.exp(-6 * p)
			v19 += v21 * 3.2 * p
		end

		placePreview() -- inferred equivalent call
		local currentCamera = workspace.CurrentCamera
		local viewportSize = currentCamera.ViewportSize
		local v49 = not (viewportSize.Y > 0) and 16 / 9 or viewportSize.X / viewportSize.Y
		local v50 = v22 + (7.6 - v22) * total
		local v51

		if module and not v31 then
			v51 = module.playing(preview2)
		end

		local v52

		if v51 then
			v52 = Emotes2.PROPS[v51]
		end

		if v52 and v52.lift then
			v32 = v52.lift
		end

		total2 += ((v52 and v52.lift and 1 or 0) - total2) * (1 - math.exp(-4 * p))
		local v53 = v50 + (14.5 - v50) * total2
		local v54 = v32 * total2
		local v55 = 2.4 * v49 * v53 / 14.5
		local lookTarget = v14 * Vector3.new(v55, total * 1 + 5 + v54, v53)
		local v57 = v14 * Vector3.new(v55, total * 1.6000000000000005 + 4.1 + v54, 0)
		currentCamera.CFrame = CFrame.lookAt(lookTarget, v57)
		currentCamera.FieldOfView = 45

		local v58 = preview2

		if v31 and v17 then
			lookTarget = v17.CFrame * Vector3.new(0, 2.6, -40)
		end

		v58.lookTarget = lookTarget
		preview2:step(p)

		if usesTeam() then
			local v59 = teamShown()

			if v16:GetAttribute(Locker.TEAM_COLOR) ~= v59 then
				v16:SetAttribute(Locker.TEAM_COLOR, v59)
				Locker.dressBoots(v16, v10)
				Locker.dressTeam(v16, v10)
			end
		end
	end)

	fn = function()
		local character = LocalPlayer.Character

		if character == nil or not offPitch(character) then
			return
		end

		flag2 = true
		v13 = false
		enter()
	end

	RunService.Heartbeat:Connect(function()
		local character = LocalPlayer.Character

		if flag2 then
			if flag then
				if not character or offPitch(character) then
					return
				end

				flag2 = false
				leave()
				v13 = false
				return
			end

			flag2 = false
		end

		local characterRoot = character and character:FindFirstChild("Root")
		local v48

		if character == nil or characterRoot == nil then
			v48 = false
		else
			v48 = characterRoot:IsA("BasePart") and offPitch(character) and onZone(lockerZone, v8, v9, characterRoot)
		end

		if v48 then
			if not (flag or v13) then
				enter()
			end
		else
			v13 = false

			if flag then
				leave()
				v13 = false
			end
		end
	end)
end

return Locker2