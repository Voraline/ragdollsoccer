local CollectionService = game:GetService("CollectionService")
local LocalizationService = game:GetService("LocalizationService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Shop = require((Game:WaitForChild("Shop")))
local DailyFeatured = require((Game:WaitForChild("DailyFeatured")))
local Emotes = require((Game:WaitForChild("Emotes")))
local Locker = require((Game:WaitForChild("Locker")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local InputActions = require((script.Parent.Parent:WaitForChild("InputActions")))
local Prices = require((script.Parent:WaitForChild("Prices")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local LocalPlayer = Players.LocalPlayer

local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo3 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo5 = TweenInfo.new(1.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local color = Color3.new(1, 1, 1)

local v = {
	AirGuitar = { 0, 0, 0.3 },
	ChaCha = { 0, 0, 1.1 },
	Cold = { 0, 0, 0.4 },
	Dab = { 0, 0, 1.1 },
	DefaultDance = { 0, 0, 0.3 },
	FistPump = { 0, 0, 0.2 },
	Floss = { 0, 0, 1 },
	HeelClick = { 0, 0, 0.7 },
	Knockout = { 90, -2.6, 0 },
	Photo = { 0, 0, 0.6 },
	RideThePony = { 0, 0, 1.1 },
	Shrug = { 0, 0, 0.2 },
	Silencer = { 0, 0, 0.7 },
	SkyPoint = { 0, 0, 0.6 },
	Sleep = { 0, 0, 0.4 },
	Sniper = { 0, 0, 0.4 },
	StirThePot = { 0, 0, 0.7 },
	Swagger = { 0, 0, 0.1 },
	TheWave = { 0, 0, 0.1 },
	Worm = { 90, 4, 0 },
	Yoga = { 0, 0, 0.3 }
}

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color2 = Color3.fromHex("171512")
local color3 = Color3.fromHex("fff9eb")
local color4 = Color3.fromHex("2bffac")

local object = setmetatable({}, { __mode = "k" })

local function commas(refund: number) -- 2 equivalent calls inferred from this helper
	return (tostring((math.floor(refund))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function labelOf(p)
	if p.kind == "Emote" then
		return string.upper(Emotes.label(p.name))
	end

	if p.kind == "Expression" then
		local face = Locker.face(p.name)
		local displayName = face and face:GetAttribute("DisplayName")

		if type(displayName) == "string" then
			return string.upper(displayName)
		end
	end

	return Shop.label(p)
end

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local success, result = pcall(require, moduleScript)

		if success and type(result) == "table" then
			return result
		end
	end

	return nil
end

local function purchaseSound() -- 1 equivalent call inferred from this helper
	local uiSounds = script.Parent:FindFirstChild("UISounds")
	local result

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success
		success, result = pcall(require, uiSounds)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	if result and result.play then
		result.play("Purchase")
	end
end

local function owns(item): boolean -- 3 equivalent calls inferred from this helper
	local shop = script.Parent:FindFirstChild("Shop")
	local result

	if shop and shop:IsA("ModuleScript") then
		local success
		success, result = pcall(require, shop)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	return result ~= nil and result.owns ~= nil and result.owns(item.kind, item.name) == true
end

local v2 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v2 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v2 = result
	end

	local benched

	if v2 then
		benched = v2.benched
	end

	return benched ~= nil and benched() == true
end

local function inLobby() -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and offPitch(character) and LocalPlayer:GetAttribute("InTutorial") ~= true
end

local function onScreen(currentCamera, at: Vector3, radius: number): boolean
	local pointToObjectSpace = currentCamera.CFrame:PointToObjectSpace(at)
	local v3 = -pointToObjectSpace.Z

	if v3 < -radius then
		return false
	end

	local viewportSize = currentCamera.ViewportSize
	local v4 = math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local v5 = v4 * viewportSize.X / math.max(viewportSize.Y, 1)
	local v6 = math.max(v3, 0)
	return math.abs(pointToObjectSpace.X) <= v5 * v6 + radius * math.sqrt(1 + v5 * v5)
		and math.abs(pointToObjectSpace.Y) <= v4 * v6 + radius * math.sqrt(v4 * v4 + 1)
end

local function rarityColor(item) -- 2 equivalent calls inferred from this helper
	local rarity = Shop.rarity(item and item.rarity)

	if rarity then
		return rarity.color
	end

	return (Color3.fromRGB(168, 176, 186))
end

local function wordsOn(color5: Color3) -- 1 equivalent call inferred from this helper
	if 0.299 * color5.R + 0.587 * color5.G + 0.114 * color5.B > 0.55 then
		return color2
	end

	return color3
end

local function countdown(p: number) -- 1 equivalent call inferred from this helper
	local v3 = math.max(0, (math.floor(p)))
	return string.format("%02d:%02d:%02d", v3 // 3600, v3 // 60 % 60, v3 % 60)
end

local function text(parent, name: string, text2: string, position: UDim2, size: UDim2, color5: Color3, p) -- 2 equivalent calls inferred from this helper
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.Position = position
	textLabel.Size = size
	textLabel.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	textLabel.TextScaled = true
	textLabel.TextColor3 = color5
	textLabel.TextXAlignment = p or Enum.TextXAlignment.Center
	textLabel.Text = text2
	textLabel.Parent = parent
	return textLabel
end

local function frame(parent, name: string, position: UDim2, size: UDim2, color5: Color3) -- 2 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = color5
	frame2.Position = position
	frame2.Size = size
	frame2.Parent = parent
	return frame2
end

local function untag(folder)
	for _, instance in folder:GetDescendants() do
		for _, tag in CollectionService:GetTags(instance) do
			CollectionService:RemoveTag(instance, tag)
		end
	end
end

local function bodyColors()
	local character = LocalPlayer.Character
	local attributes = {}

	for _, v3 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v3 .. "Color")

		if typeof(attribute) == "Color3" then
			attributes[v3] = attribute
		end
	end

	return attributes
end

local function skinColor()
	local skinColor2 = LocalPlayer.Character and LocalPlayer.Character:GetAttribute("SkinColor")

	if typeof(skinColor2) == "Color3" then
		return skinColor2
	end

	if Locker.skin then
		return (Locker.skin({}))
	end

	return (Color3.fromHex("FAECE2"))
end

local function paintSkin(instance, color5: Color3)
	if Locker.dressSkin then
		Locker.dressSkin(instance, { Skin = color5:ToHex() })
	else
		local head = instance:FindFirstChild("Head")

		if head and head:IsA("BasePart") then
			head.Color = color5
		end
	end

	local head = instance:FindFirstChild("Head")

	if head and head:IsA("BasePart") then
		BodyLook.setColor(head, head.Color)
		local v3 = BodyLook.of(head)

		if v3 then
			BodyLook.syncFace(v3, head)
		end
	end
end

local function buildHead(p: string, p2: string)
	local mannequin = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin")
	local head = mannequin:FindFirstChild("Head")
	local v3 = p == "Expression"

	if not (head and head:IsA("BasePart")) then
		return nil
	end

	local v4

	if v3 then
		v4 = Locker.face(p2)
	else
		v4 = Locker.item(p, p2)
	end

	if not v4 then
		return nil
	end

	local featuredHead = Instance.new("Model")
	featuredHead.Name = "FeaturedHead"
	local clone = head:Clone()

	for _, child in clone:GetChildren() do
		if child:IsA("Constraint") or child:IsA("JointInstance") then
			child:Destroy()
		end
	end

	clone.CFrame = (mannequin:GetPivot():Inverse() * head.CFrame).Rotation
	clone.Anchored = true
	clone.Parent = featuredHead
	local v5 = {}
	v5[p] = p2
	local color5 = skinColor()
	paintSkin(featuredHead, color5)
	Locker.dress(featuredHead, v5)
	paintSkin(featuredHead, color5)
	BodyLook.fitHead(clone)

	for _, descendant in featuredHead:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		end
	end

	untag(featuredHead)
	local boundingBox, v6 = featuredHead:GetBoundingBox()
	featuredHead.WorldPivot = CFrame.new(boundingBox.Position)
	featuredHead:ScaleTo(4 / math.max(v6.X, v6.Y, v6.Z, 0.1))
	return featuredHead
end

local function holdWorn(folder)
	for _, weldConstraint in folder:GetDescendants() do
		if not weldConstraint:IsA("WeldConstraint") then
			continue
		end

		local part0 = weldConstraint.Part0
		local part1 = weldConstraint.Part1

		if not (part0 and part1) then
			continue
		end

		local weld = Instance.new("Weld")
		weld.Name = weldConstraint.Name
		weld.Part0 = part0
		weld.Part1 = part1
		weld.C0 = part0.CFrame:ToObjectSpace(part1.CFrame)
		weld.Parent = weldConstraint.Parent
		weldConstraint:Destroy()
	end
end

local function buildPerformer(p)
	local featuredPerformer = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin"):Clone()
	featuredPerformer.Name = "FeaturedPerformer"
	local pelvis = featuredPerformer:FindFirstChild("Pelvis")
	local rotation = featuredPerformer:GetPivot().Rotation
	local minValue = 1e999

	for _, v3 in { "Left", "Right" } do
		local child = featuredPerformer:FindFirstChild(v3 .. "Foot")
		minValue = math.min(minValue, child.Position.Y - child.Size.Y / 2)
	end

	local v3 = pelvis.Position.Y - minValue
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.new(pelvis.Position) * rotation
	root.Parent = featuredPerformer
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

	for _, descendant in featuredPerformer:GetDescendants() do
		if descendant:IsA("BasePart") and descendant ~= root then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("AnimationConstraint") then
			descendant.IsKinematic = true
		end
	end

	featuredPerformer.PrimaryPart = root
	featuredPerformer:SetAttribute("BodyState", "Animated")
	featuredPerformer:SetAttribute("PelvisHeight", v3)
	MannequinRig.applyColors(featuredPerformer, bodyColors())
	local color5 = skinColor()
	paintSkin(featuredPerformer, color5)
	Locker.dress(featuredPerformer, p)
	paintSkin(featuredPerformer, color5)
	holdWorn(featuredPerformer)
	untag(featuredPerformer)
	return featuredPerformer, root, v3
end

local function buildEmote(p, p2: string, p3, parent)
	local performer, root, v3 = buildPerformer(p3)
	local v4 = v[p2]
	local v5

	if v4 then
		v5 = p.display * CFrame.new(v4[2], 0, v4[3]) * CFrame.Angles(0, math.rad(v4[1]), 0)
	else
		v5 = p.display
	end

	local position = v5.Position
	local lookVector = v5.LookVector
	local vector3 = Vector3.new(position.X, position.Y + v3, position.Z)
	root.CFrame = CFrame.lookAt(vector3, vector3 + lookVector)
	performer.Parent = parent

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = p.top and { p.top } or {}
	local v6 = MannequinAnimation.new(performer, { root = root, rayParams = raycastParams })
	local skeleton = MannequinAnimation.Skeleton
	local lastTime = os.clock()
	local flag = false
	function v6.poseHook(object2, p4, data, _: number)
		if flag then
			return p4
		end

		local success, result = pcall(Emotes.track, p2)

		if not success or type(result) ~= "table" then
			return p4
		end

		local v7 = os.clock() - lastTime

		if result.duration + 0.35 + 2.2 <= v7 then
			lastTime = os.clock()
			v7 = 0
		end

		if result.duration + 0.35 < v7 then
			return p4
		end

		local v8 = math.clamp(v7, 0, result.duration)
		local anchor = Emotes.anchorOf(Vector3.new(data.pos.X, data.groundY, data.pos.Z), Emotes.yawOf(data.rootCF))

		if result.travel then
			local sample = Emotes.sample(result, v8)
			anchor *= CFrame.new(-sample.X, 0, -sample.Z)
		end

		local lerped = Emotes.pose(object2.skeleton, result, v8, anchor)
		local v9 = math.clamp(math.min(v7 / 0.35, 1 - (v7 - result.duration) / 0.35), 0, 1)

		if v9 < 1 then
			lerped = skeleton.lerp(p4, lerped, v9 * v9 * (3 - v9 * 2), data.rootCF)
		end

		local underGround = object2:_underGround(lerped, data.groundY)

		if underGround > 0 then
			lerped.pelvis += Vector3.new(0, underGround, 0)
		end

		return lerped
	end

	local function step(p4: number, _: number) -- 1 equivalent call inferred from this helper
		if flag then
			flag = false
			lastTime = os.clock()
		end

		root.CFrame = CFrame.lookAt(vector3, vector3 + lookVector)
		v6:step(p4)
	end

	step(1 / 60) -- inferred equivalent call
	return {
		at = vector3,
		radius = 6,
		model = performer,
		step = step,
		still = function()
			flag = true
			root.CFrame = CFrame.lookAt(vector3, vector3 + lookVector)
			v6:step(1 / 60)
		end,
		destroy = function()
			v6:destroy()
			performer:Destroy()
		end
	}
end

local function buildHeadDisplay(p, p2: string, p3: string, parent)
	local head = buildHead(p2, p3)

	if not head then
		return nil
	end

	local v3 = p2 == "Expression"
	local display = p.display
	local function place(p4: number)
		local v4 = math.sin(p4 * 2 * 3.141592653589793 / 3.4) * 0.25
		local v5

		if v3 then
			v5 = math.sin(p4 * 2 * 3.141592653589793 / 5) * 0.4886921905584123
		else
			v5 = p4 * 0.6
		end

		head:PivotTo(display * CFrame.new(0, v4, 0) * CFrame.Angles(0, v5, 0))
	end

	head:PivotTo(display * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0))

	head.Parent = parent
	return {
		at = display.Position,
		radius = 4,
		model = head,
		step = function(self: number, p4: number)
			place(p4)
		end,
		still = function()
			head:PivotTo(display * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0))
		end,
		destroy = function()
			head:Destroy()
		end
	}
end

local function buildCard(p, playerGui, fn)
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "DailyFeatured_" .. p.slot
	billboardGui.Adornee = p.cardAt
	billboardGui.Size = UDim2.fromScale(5.699999999999999, 1.9)
	billboardGui.LightInfluence = 0
	billboardGui.AlwaysOnTop = true
	billboardGui.ResetOnSpawn = false
	billboardGui.Active = true
	billboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	billboardGui.ClipsDescendants = false
	billboardGui.Enabled = false

	local parent = frame(billboardGui, "Panel", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1), color3) -- inferred equivalent call
	parent.AnchorPoint = Vector2.new(0.5, 0.5)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.6
	uiScale.Parent = parent

	local parent2 = frame(parent, "Key", UDim2.fromScale(0.03, 0.14), UDim2.fromScale(0.22, 0.72), color2) -- inferred equivalent call
	local keyText = text(parent2, "Letter", "E", UDim2.fromScale(0.15, 0.12), UDim2.fromScale(0.7, 0.76), color3) -- inferred equivalent call
	local button = Instance.new("ImageLabel")
	button.Name = "Button"
	button.BackgroundTransparency = 1
	button.Position = UDim2.fromScale(0.1, 0.1)
	button.Size = UDim2.fromScale(0.8, 0.8)
	button.ScaleType = Enum.ScaleType.Fit
	button.Visible = false
	button.Parent = parent2

	local buy = Instance.new("TextButton")
	buy.Name = "Buy"
	buy.Text = ""
	buy.AutoButtonColor = false
	buy.BorderSizePixel = 0
	buy.BackgroundColor3 = color4
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.918, 0.933, 0.925))
	uiGradient.Parent = buy
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.BackgroundTransparency = 1
	icon.Image = "rbxasset://textures/ui/common/robux.png"
	icon.ImageColor3 = color2
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = buy
	local amount = text(buy, "Amount", "", UDim2.new(), UDim2.new(), color2) -- inferred equivalent call
	buy.Parent = parent
	Button.bind(buy, {
		onActivated = function()
			fn()
		end
	})

	billboardGui.Parent = playerGui
	return {
		gui = billboardGui,
		scale = uiScale,
		key = parent2,
		keyText = keyText,
		keyImage = button,
		buy = buy,
		icon = icon,
		amount = amount,
		shown = false,
		pressed = false,
		height = 0,
		units = 3
	}
end

local function fitCard(state, currentCamera)
	local adornee = state.gui.Adornee

	if not (adornee and adornee:IsA("BasePart")) then
		return
	end

	local v3 = 2 * (adornee.Position - currentCamera.CFrame.Position).Magnitude * math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local height = math.clamp(1.9, 0.065 * v3, 0.086 * v3)

	if math.abs(height - state.height) <= height * 0.005 then
		return
	end

	state.height = height
	state.gui.Size = UDim2.fromScale(state.units * height, height)
	state.gui.StudsOffsetWorldSpace = Vector3.new(0, (1.9 - height) / 2, 0)
end

local v3 = {}
local function priceWidth(text2: string)
	local v4 = v3[text2]

	if v4 then
		return v4
	end

	local total = 0

	for k in text2:gmatch(".") do
		total += k:match("%d") and 0.44 or 0.25
	end

	return (math.max(total, 0.25))
end

local function measurePrice(text2: string): boolean
	if v3[text2] then
		return true
	end

	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Text = text2
	getTextBoundsParams.Font = rbxassetfontsfamiliesRobotoCondensedjson
	getTextBoundsParams.Size = 100
	getTextBoundsParams.Width = 100000
	local success, result = pcall(function()
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)

	if not success or typeof(result) ~= "Vector2" or not (result.Y > 0) then
		return false
	end

	v3[text2] = result.X / result.Y
	return true
end

local function layoutCard(state)
	local v4 = priceWidth(state.amount.Text) * 0.68
	local v5 = (v4 + 0.9 + 0.26) * 0.76
	local v6 = (state.key.Visible and 0.88 or 0) + 0.12
	local units = v6 + v5 + 0.12
	state.key.Position = UDim2.fromScale(0.12 / units, 0.12)
	state.key.Size = UDim2.fromScale(0.76 / units, 0.76)
	state.buy.Position = UDim2.fromScale(v6 / units, 0.12)
	state.buy.Size = UDim2.fromScale(v5 / units, 0.76)
	local v7 = 0.76 / v5
	state.icon.Position = UDim2.fromScale(v7 * 0.26, 0.21999999999999997)
	state.icon.Size = UDim2.fromScale(v7 * 0.56, 0.56)
	state.amount.Position = UDim2.fromScale(v7 * 0.9, 0.15999999999999998)
	state.amount.Size = UDim2.fromScale(v4 * v7, 0.68)

	if math.abs(units - state.units) > 0.001 then
		state.units = units
		state.height = 0
		local currentCamera = workspace.CurrentCamera

		if currentCamera and state.gui.Enabled then
			fitCard(state, currentCamera)
		end
	end
end

local function setPrice(card, text2: string) -- 1 equivalent call inferred from this helper
	card.amount.Text = text2
	layoutCard(card)

	if not v3[text2] then
		task.spawn(function()
			if measurePrice(text2) and card.amount.Text == text2 then
				layoutCard(card)
			end
		end)
	end
end

local function pressCard(card, pressed: boolean)
	if card.pressed == pressed or not card.shown then
		return
	end

	card.pressed = pressed
	local scale = card.scale
	local v4 = if pressed then tweenInfo3 else tweenInfo4
	TweenService:Create(scale, v4, {
		Scale = pressed and 0.88 or 1
	}):Play()
end

local function showCard(card, shown: boolean, p, prompt)
	if shown then
		local v4 = p == Enum.ProximityPromptInputType.Touch
		local v5 = p == Enum.ProximityPromptInputType.Gamepad
		card.key.Visible = not v4
		layoutCard(card)
		local image

		if v5 and prompt then
			local success, result = pcall(function()
				return UserInputService:GetImageForKeyCode(prompt.GamepadKeyCode)
			end)

			image = (not success or type(result) ~= "string") and "" or result
		else
			image = ""
		end

		card.keyImage.Image = image
		card.keyImage.Visible = image ~= ""
		card.keyText.Visible = image == ""
		local keyText = card.keyText
		local text2

		if prompt then
			if v5 then
				text2 = prompt.GamepadKeyCode.Name:gsub("^Button", "")
			else
				text2 = prompt.KeyboardKeyCode.Name
			end
		else
			text2 = "E"
		end

		keyText.Text = text2
	end

	if card.shown == shown then
		return
	end

	card.shown = shown
	card.pressed = false

	if shown then
		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			fitCard(card, currentCamera)
		end

		card.scale.Scale = 0.6
		card.gui.Enabled = true
		TweenService:Create(card.scale, tweenInfo, { Scale = 1 }):Play()
	else
		local tween = TweenService:Create(card.scale, tweenInfo2, { Scale = 0.6 })
		tween.Completed:Connect(function(p2)
			if p2 == Enum.PlaybackState.Completed and not card.shown then
				card.gui.Enabled = false
			end
		end)
		tween:Play()
	end
end

local function paint(data)
	local offer = data.offer

	if not offer then
		return
	end

	local backgroundColor = rarityColor(offer.item) -- inferred equivalent call

	if data.card then
		setPrice(data.card, Prices.text(offer.productId)) -- inferred equivalent call
	end

	local panel = data.placard and data.placard:FindFirstChild("Panel")

	if not panel then
		return
	end

	local function find(childName: string) -- 5 equivalent calls inferred from this helper
		return panel:FindFirstChild(childName, true)
	end

	local v4 = find("Rarity") -- inferred equivalent call

	if v4 then
		v4.BackgroundColor3 = backgroundColor
		local name = v4:FindFirstChild("Name")

		if name then
			name.Text = string.upper((tostring(offer.item.rarity)))
			name.TextColor3 = wordsOn(backgroundColor) -- inferred equivalent call
		end
	end

	local v5 = find("Stripe") -- inferred equivalent call

	if v5 then
		v5.BackgroundColor3 = backgroundColor
	end

	local v6 = find("ItemName") -- inferred equivalent call

	if v6 then
		v6.Text = labelOf(offer.item)
	end

	local v7 = find("Price") -- inferred equivalent call
	local row = v7 and v7:FindFirstChild("Row")
	local amount = row and row:FindFirstChild("Amount")
	local owned = v7 and v7:FindFirstChild("Owned")
	local v8 = find("Hint") -- inferred equivalent call
	local v9 = owns(offer.item) -- inferred equivalent call
	local v10 = offer.productId == 0

	if v7 then
		local backgroundColor2 = if v9 or v10 then color2 else color4
		v7.BackgroundColor3 = backgroundColor2
	end

	if row then
		row.Visible = not (v9 or v10)
	end

	if amount then
		amount.Text = Prices.text(offer.productId)
	end

	if owned then
		owned.Visible = v9 or v10
		owned.Text = v9 and "OWNED" or "COMING SOON"
	end

	if v8 then
		v8.Text = v9 and "IN YOUR LOCKER" or v10 and "NEW ITEMS DAILY" or "WALK UP TO BUY"
	end
end

local function burst(data)
	local offer = data.offer
	local item = offer and offer.item
	local color5 = rarityColor(item) -- inferred equivalent call

	if data.ring then
		data.ring.Color = color5
		TweenService:Create(data.ring, tweenInfo5, { Color = color }):Play()
	end

	if data.glow then
		local transparency = data.glow.Transparency
		data.glow.Color3 = color5
		data.glow.Transparency = 0
		TweenService:Create(data.glow, tweenInfo5, { Color3 = color, Transparency = transparency }):Play()
	end
end

local function standOf(model, dailyFeaturedDisplays)
	if not model:IsA("Model") then
		return nil
	end

	local slot = model:GetAttribute("Slot")
	local display = model:GetAttribute("Display")

	if type(slot) ~= "string" or typeof(display) ~= "CFrame" then
		return nil
	end

	local ring = model:FindFirstChild("Ring")
	local top = model:FindFirstChild("Top")
	local halo = model:FindFirstChild("Halo")
	local light = model:FindFirstChild("Light")
	local sign = model:FindFirstChild("Sign")
	local screen = sign and sign:FindFirstChild("Screen")
	local prompt = model:FindFirstChild("Prompt")
	local proximityPrompt = prompt and prompt:FindFirstChildWhichIsA("ProximityPrompt")

	local part = Instance.new("Part")
	part.Name = slot .. "Card"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	local top2 = model:FindFirstChild("Top") or model:FindFirstChild("Body")
	local lookVector = display.LookVector
	local v4 = display.Position + lookVector * 3

	if top2 and top2:IsA("BasePart") then
		local cframe = top2.CFrame
		local midpoint = (math.abs((lookVector:Dot(cframe.RightVector))) * top2.Size.X + math.abs((lookVector:Dot(cframe.UpVector))) * top2.Size.Y + math.abs((lookVector:Dot(cframe.LookVector))) * top2.Size.Z) / 2
		local v5 = top2.Position.Y + top2.Size.Y / 2
		local v6 = top2.Position.Y - top2.Size.Y / 2
		local v7

		if slot == "Emote" then
			v7 = v5 + 3.5
		else
			v7 = math.max(v5 - 0.95 + 0.3, v6 + 0.95 + 0.15)
		end

		local v8 = top2.Position + lookVector * (midpoint + 0.9)
		local vector3 = Vector3.new(display.Position.X, v7, display.Position.Z)
		v4 = vector3 + lookVector * (v8 - vector3):Dot(lookVector)
	end

	part.CFrame = CFrame.new(v4)
	part.Parent = dailyFeaturedDisplays

	if not (ring and ring:IsA("BasePart")) then
		ring = nil
	end

	if not (top and top:IsA("BasePart")) then
		top = nil
	end

	local glow

	if halo then
		glow = halo:FindFirstChildWhichIsA("Decal")
	end

	local spot

	if light then
		spot = light:FindFirstChildWhichIsA("SpotLight")
	end

	local placard

	if screen then
		placard = screen:FindFirstChild("Placard")
	end

	return {
		slot = slot,
		model = model,
		display = display,
		ring = ring,
		top = top,
		glow = glow,
		spot = spot,
		placard = placard,
		prompt = proximityPrompt,
		cardAt = part,
		card = nil,
		offer = nil,
		shown = nil,
		dirty = true
	}
end

return {
	OnStart = function()
		task.spawn(function()
			local lobby = workspace:WaitForChild("Lobby", 60)
			local featuredShop = lobby and lobby:WaitForChild("FeaturedShop", 60)

			if not featuredShop then
				return
			end

			local playerGui = LocalPlayer:WaitForChild("PlayerGui")
			local dailyFeaturedDisplays = Instance.new("Folder")
			dailyFeaturedDisplays.Name = "DailyFeaturedDisplays"
			dailyFeaturedDisplays.Parent = workspace

			local v4 = {}
			local lastTime = -1e999
			local v5 = nil
			task.spawn(function()
				local success, result = pcall(function()
					return Net:RemoteEvent(DailyFeatured.BUY)
				end)

				if not success then
					result = nil
				end

				v5 = result
			end)

			local function buy(p)
				local offer = p.offer

				if offer and offer.productId ~= 0 and inLobby() then -- inferred equivalent call
					if owns(offer.item) then -- inferred equivalent call
						Alert.show("YOU OWN " .. labelOf(offer.item) .. " ALREADY")
						return
					end

					if os.clock() - lastTime < 1 then
						return
					end

					lastTime = os.clock()
					purchaseSound() -- inferred equivalent call

					if v5 then
						v5:FireServer(p.slot, offer.item.name)
					end

					MarketplaceService:PromptProductPurchase(LocalPlayer, offer.productId)
				end
			end

			Prices.changed:Connect(function(p: number)
				for _, v6 in v4 do
					if v6.offer and v6.offer.productId == p then
						paint(v6)
					end
				end
			end)

			local v6 = -1
			local v7 = 0
			local function newDay()
				local serverTimeNow = workspace:GetServerTimeNow()
				local today, v8 = DailyFeatured.today(serverTimeNow)
				v6 = today
				v7 = v8
				local offers = DailyFeatured.offers(today, owns)

				for _, v9 in v4 do
					local offer2 = nil

					for _, offer in offers do
						if offer.slot == v9.slot then
							offer2 = offer
						end
					end

					local v10 = v9.offer and offer2 and v9.offer.item == offer2.item
					v9.offer = offer2

					if not v10 then
						v9.dirty = true
					end

					paint(v9)
				end
			end

			local v8 = nil
			local function myLoadout()
				local success, result = pcall(function()
					return Net:Invoke(Locker.LOAD)
				end)

				if success then
					local success2, result2 = pcall(Locker.clean, result)

					if success2 then
						return result2
					end
				end

				return v8 or {}
			end

			local v9 = false
			local function rebuild(state)
				state.dirty = false

				if state.shown then
					state.shown.destroy()
					state.shown = nil
				end

				local offer = state.offer

				if not offer then
					return
				end

				local item = offer.item
				local success, result

				if item.kind == "Emote" then
					v8 = myLoadout()
					success, result = pcall(buildEmote, state, item.name, v8, dailyFeaturedDisplays)
				else
					success, result = pcall(buildHeadDisplay, state, item.kind, item.name, dailyFeaturedDisplays)
				end

				if not success then
					warn("[DailyFeatured] couldn't show " .. tostring(item.name) .. ": " .. tostring(result))
				elseif state.offer == offer and not state.dirty then
					state.shown = result
				elseif result then
					result.destroy()
				end
			end

			local v10 = nil
			local featuredBuy = InputActions.new("FeaturedBuy", {
				Priority = 135,
				Sink = true,
				Enabled = false
			})
			featuredBuy:Bind("FeaturedBuy", {
				Bindings = { Enum.KeyCode.ButtonX },
				Pressed = function()
					if v10 then
						if v10.card then
							local card = v10.card

							if card.pressed ~= true and card.shown then
								card.pressed = true
								TweenService:Create(card.scale, tweenInfo3, { Scale = 0.88 }):Play()
							end
						end

						buy(v10)
					end
				end,
				Released = function()
					if v10 and v10.card then
						local card = v10.card

						if card.pressed ~= false then
							if not card.shown then
								return
							end

							card.pressed = false
							TweenService:Create(card.scale, tweenInfo4, { Scale = 1 }):Play()
						end
					end
				end
			})

			for _, child in featuredShop:GetChildren() do
				local v11 = standOf(child, dailyFeaturedDisplays)

				if not v11 then
					continue
				end

				table.insert(v4, v11)

				local card = buildCard(v11, playerGui, function()
					buy(v11)
				end)
				v11.card = card

				card.buy:GetPropertyChangedSignal("GuiState"):Connect(function()
					pressCard(card, card.buy.GuiState == Enum.GuiState.Press)
				end)
				local prompt = v11.prompt

				if not prompt then
					continue
				end

				prompt.Enabled = false
				prompt.MaxActivationDistance = v11.slot == "Emote" and 17 or 14
				prompt.PromptShown:Connect(function(p)
					v10 = v11
					featuredBuy:SetEnabled(true)
					Prices.refresh()

					if v11.card then
						showCard(v11.card, true, p, prompt)
					end
				end)
				prompt.PromptHidden:Connect(function()
					if v10 == v11 then
						v10 = nil
						featuredBuy:SetEnabled(false)
					end

					if v11.card then
						local card2 = v11.card

						if card2.shown == false then
							return
						end

						card2.shown = false
						card2.pressed = false

						local tween = TweenService:Create(card2.scale, tweenInfo2, { Scale = 0.6 })
						tween.Completed:Connect(function(p)
							if p == Enum.PlaybackState.Completed and not card2.shown then
								card2.gui.Enabled = false
							end
						end)
						tween:Play()
					end
				end)

				prompt.Triggered:Connect(function()
					if v11.card then
						local card2 = v11.card

						if card2.pressed ~= true and card2.shown then
							card2.pressed = true
							TweenService:Create(card2.scale, tweenInfo3, { Scale = 0.88 }):Play()
						end
					end

					buy(v11)
				end)
				prompt.TriggerEnded:Connect(function()
					if v11.card then
						local card2 = v11.card

						if card2.pressed ~= false then
							if not card2.shown then
								return
							end

							card2.pressed = false
							TweenService:Create(card2.scale, tweenInfo4, { Scale = 1 }):Play()
						end
					end
				end)
			end

			newDay()

			workspace:GetAttributeChangedSignal(DailyFeatured.ATTR):Connect(newDay)

			workspace:GetAttributeChangedSignal(DailyFeatured.SWAP_ATTR):Connect(newDay)

			local v11 = 0
			task.defer(function()
				local shop = script.Parent:FindFirstChild("Shop")
				local result

				if shop and shop:IsA("ModuleScript") then
					local success
					success, result = pcall(require, shop)

					if not success or type(result) ~= "table" then
						result = nil
					end
				end

				if result and result.changed then
					result.changed:Connect(function()
						for _, v12 in v4 do
							paint(v12)
						end

						if DailyFeatured.swapOn() then
							local now = os.clock()
							v11 = now
							task.delay(2.5, function()
								if v11 == now then
									newDay()
								end
							end)
						end
					end)
				end
			end)

			Net:Connect(DailyFeatured.BOUGHT, function(data)
				if type(data) ~= "table" then
					return
				end

				if type(data.name) ~= "string" then
					Alert.show(string.format("THAT ITEM HAS CHANGED: +%s COINS", commas(tonumber(data.refund) or 0)), 4) -- inferred equivalent call
					return
				end

				local v12 = labelOf(Shop.item(data.kind, data.name) or data)

				if data.duplicate then
					Alert.show(
						string.format("YOU HAD %s ALREADY: +%s COINS", v12, commas(tonumber(data.refund) or 0)), -- inferred equivalent call
						4
					)
				else
					Alert.show(v12 .. " IS IN YOUR LOCKER", 4)
				end

				for _, v13 in v4 do
					if not (v13.offer and v13.offer.item.kind == data.kind and v13.offer.item.name == data.name) then
						continue
					end

					paint(v13)
					burst(v13)
				end
			end)

			LocalPlayer.CharacterAdded:Connect(function()
				for _, v12 in v4 do
					if v12.offer and v12.offer.item.kind == "Emote" then
						v12.dirty = true
					end
				end
			end)

			local function reskin()
				local color5 = skinColor()

				for _, v12 in v4 do
					if v12.shown then
						paintSkin(v12.shown.model, color5)
					end
				end
			end
			local skinColorChangedConnection = nil
			local function watchSkin(character) -- 1 equivalent call inferred from this helper
				if skinColorChangedConnection then
					skinColorChangedConnection:Disconnect()
					skinColorChangedConnection = nil
				end

				if character then
					skinColorChangedConnection = character:GetAttributeChangedSignal("SkinColor"):Connect(reskin)
					reskin()
				end
			end
			watchSkin(LocalPlayer.Character) -- inferred equivalent call
			LocalPlayer.CharacterAdded:Connect(watchSkin)

			local header = featuredShop:FindFirstChild("Header")
			local timer = header and header:FindFirstChild("Timer", true)
			local v12 = 0
			local v13 = -1

			local v14 = nil

			if timer and timer:IsA("TextLabel") then
				timer.AutoLocalize = false
				task.spawn(function()
					local success, result = pcall(function()
						return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
					end)

					if success then
						v14 = result
						v13 = -1
					end
				end)
			end

			RunService.Heartbeat:Connect(function()
				local now = os.clock()

				if now - v12 < 0.25 then
					return
				end

				v12 = now
				local serverTimeNow = workspace:GetServerTimeNow()

				if v7 <= serverTimeNow then
					newDay()
				end

				local v15 = math.floor(v7 - serverTimeNow)

				if timer and timer:IsA("TextLabel") and v15 ~= v13 then
					v13 = v15
					local text2 = "NEW ITEMS IN " .. countdown(v7 - serverTimeNow) -- inferred equivalent call
					local v16 = v14

					if v16 then
						local success, result = pcall(function()
							return v16:Translate(timer, text2)
						end)

						if success and type(result) == "string" and result ~= "" then
							text2 = result
						end
					end

					timer.Text = text2
				end

				local v16 = inLobby() -- inferred equivalent call

				for _, v17 in v4 do
					local offer = v17.offer

					if v17.prompt then
						local prompt = v17.prompt
						local enabled

						if v16 then
							if offer == nil or offer.productId == 0 then
								enabled = false
							else
								enabled = not owns(offer.item) -- inferred equivalent call
							end
						else
							enabled = v16
						end

						prompt.Enabled = enabled
					end

					if not v16 or not v17.dirty or v9 then
						continue
					end

					v9 = true
					task.spawn(function()
						rebuild(v17)
						v9 = false
					end)
				end
			end)

			local lastTime2 = os.clock()
			RunService.RenderStepped:Connect(function(dt)
				if not inLobby() then -- inferred equivalent call
					return
				end

				local currentCamera = workspace.CurrentCamera

				if not currentCamera then
					return
				end

				local v15 = os.clock() - lastTime2
				local position = currentCamera.CFrame.Position
				local v16

				if module == nil then
					v16 = false
				else
					v16 = module.on()
				end

				for _, v17 in v4 do
					if v17.card and v17.card.gui.Enabled then
						fitCard(v17.card, currentCamera)
					end

					local shown = v17.shown

					if shown and v16 then
						if not object[shown] then
							object[shown] = true

							if not pcall(shown.still) then
								shown.destroy()
								v17.shown = nil
							end
						end
					elseif
						shown
						and (position - shown.at).Magnitude < 140
						and onScreen(currentCamera, shown.at, shown.radius)
					then
						object[shown] = nil

						if not pcall(shown.step, dt, v15) then
							shown.destroy()
							v17.shown = nil
						end
					end
				end
			end)
		end)
	end
}