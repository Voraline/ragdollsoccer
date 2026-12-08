local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Shop = require((Game:WaitForChild("Shop")))
local Emotes = require((Game:WaitForChild("Emotes")))
local Locker = require((Game:WaitForChild("Locker")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local InputActions = require((script.Parent.Parent:WaitForChild("InputActions")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("14b866")

local tweenInfo = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local v = {
	{ Enum.KeyCode.E, Enum.KeyCode.ButtonX },
	{ Enum.KeyCode.F, Enum.KeyCode.ButtonY }
}

local tweenInfo3 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color2 = Color3.fromHex("171512")
local color3 = Color3.fromHex("fff9eb")
local color4 = Color3.fromHex("fff0d2")
local color5 = Color3.fromHex("2bffac")

local v2 = {
	FacePack = "Regular",
	EmotePack = "Premium",
	AccessoryPack = "Iconic",
	HairPack = false
}

local v3 = {
	Player = true,
	Info = true,
	NameBar = true,
	Totals = true,
	Tier = true,
	Fx = true,
	Shine = true
}

local fn
local PackIndex = {}

function PackIndex.open(p: string, p2: number)
	if fn then
		fn(p, p2)
	end
end

local function preferredInput()
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		local name = result.Name
		return if name == "MicroGamepad" then "Gamepad" else name
	elseif UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Touch"
	else
		return "KeyboardAndMouse"
	end
end

local function commas(p: number) -- 3 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local color6 = Color3.fromRGB(196, 200, 212)

local function percent(p: number) -- 3 equivalent calls inferred from this helper
	return string.format("%.3f", p):gsub("0+$", ""):gsub("%.$", "") .. "%"
end

local v4 = nil
local function labelOf(p)
	if p.kind == "Card" then
		if v4 == nil then
			local cardSkins = Game:FindFirstChild("CardSkins")
			local success, result

			if cardSkins and cardSkins:IsA("ModuleScript") then
				success, result = pcall(require, cardSkins)
			else
				success = false
			end

			if not success or type(result) ~= "table" then
				result = false
			end

			v4 = result
		end

		local v5

		if v4 then
			v5 = v4.get(p.name)
		end

		if v5 then
			return v5.name
		end

		return (string.upper(p.name))
	end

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

local function click() -- 3 equivalent calls inferred from this helper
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
		result.play("Click")
	end
end

local function text(parent, name: string, text2: string, position: UDim2, size: UDim2, color7: Color3, p) -- 18 equivalent calls inferred from this helper
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.Position = position
	textLabel.Size = size
	textLabel.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	textLabel.TextScaled = true
	textLabel.TextColor3 = color7
	textLabel.TextXAlignment = p or Enum.TextXAlignment.Center
	textLabel.Text = text2
	textLabel.Parent = parent
	return textLabel
end

local function frame(parent, name: string, position: UDim2, size: UDim2, backgroundColor: Color3) -- 16 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = backgroundColor
	frame2.Position = position
	frame2.Size = size
	frame2.Parent = parent
	return frame2
end

local function openButton(buttons, name: string, text2: string, p: number, p2: number)
	local textButton = Instance.new("TextButton")
	textButton.Name = name
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.BorderSizePixel = 0
	textButton.BackgroundColor3 = color3
	textButton.Position = UDim2.fromScale(p2, 0.08)
	textButton.Size = UDim2.fromScale(0.43, 0.84)
	local parent = frame(textButton, "Fill", UDim2.fromScale(0.0114, 0.0313), UDim2.fromScale(0.977, 0.9375), color5) -- inferred equivalent call
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.918, 0.933, 0.925))
	uiGradient.Parent = parent
	text(parent, "Label", text2, UDim2.fromScale(0, 0.1), UDim2.fromScale(1, 0.4), color2) -- inferred equivalent call
	local price = Instance.new("Frame")
	price.Name = "Price"
	price.BackgroundTransparency = 1
	price.Position = UDim2.fromScale(0, 0.52)
	price.Size = UDim2.fromScale(1, 0.36)
	price.Parent = parent
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0.03, 0)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = price
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.BackgroundTransparency = 1
	icon.Image = "rbxassetid://73491417420718"
	icon.Size = UDim2.fromScale(1, 1)
	icon.LayoutOrder = 1
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = icon
	icon.Parent = price
	local parent2 = text(price, "Amount", commas(p), UDim2.new(), UDim2.fromScale(1, 1), color2) -- inferred equivalent call
	parent2.LayoutOrder = 2
	local uiAspectRatioConstraint2 = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint2.AspectRatio = math.max(1, #parent2.Text * 0.5)
	uiAspectRatioConstraint2.Parent = parent2
	textButton.Parent = buttons
	return textButton
end

local function setPrice(buy, price: number)
	local amount = buy:FindFirstChild("Amount", true)

	if amount and amount:IsA("TextLabel") then
		amount.Text = commas(price) -- inferred equivalent call
		local uiAspectRatioConstraint = amount:FindFirstChildOfClass("UIAspectRatioConstraint")

		if uiAspectRatioConstraint then
			uiAspectRatioConstraint.AspectRatio = math.max(1, #amount.Text * 0.5)
		end
	end
end

local function bodyColors()
	local character = LocalPlayer.Character
	local attributes = {}

	for _, v5 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v5 .. "Color")

		if typeof(attribute) == "Color3" then
			attributes[v5] = attribute
		end
	end

	return attributes
end

local function buildHead(kind: string, name: string)
	local mannequin = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin")
	local head = mannequin:FindFirstChild("Head")
	local v5 = kind == "Expression"

	if not (head and head:IsA("BasePart")) then
		return nil
	end

	local v6

	if v5 then
		v6 = Locker.face(name)
	else
		v6 = Locker.item(kind, name)
	end

	if not v6 then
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

	local skin = bodyColors().Skin

	if skin then
		clone.Color = skin
	end

	clone.Parent = featuredHead
	local v7 = {}
	v7[kind] = name
	Locker.dress(featuredHead, v7)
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

	local boundingBox, v8 = featuredHead:GetBoundingBox()
	featuredHead.WorldPivot = CFrame.new(boundingBox.Position)
	featuredHead:ScaleTo(4.2 / math.max(v8.X, v8.Y, v8.Z, 0.1))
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

	for _, v5 in { "Left", "Right" } do
		local child = featuredPerformer:FindFirstChild(v5 .. "Foot")
		minValue = math.min(minValue, child.Position.Y - child.Size.Y / 2)
	end

	local v5 = pelvis.Position.Y - minValue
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
	featuredPerformer:SetAttribute("PelvisHeight", v5)
	MannequinRig.applyColors(featuredPerformer, bodyColors())
	Locker.dress(featuredPerformer, p)
	holdWorn(featuredPerformer)
	return featuredPerformer, root, v5
end

local function buildDisplay(p, vector3: Vector3, vector3_2: Vector3, p2: number, p3, parent)
	local cframe = CFrame.lookAt(vector3, vector3 + vector3_2)

	if p.kind == "Emote" then
		local performer, root, v5 = buildPerformer(p3)
		local vector3_3 = Vector3.new(vector3.X, p2 + v5, vector3.Z)
		root.CFrame = CFrame.lookAt(vector3_3, vector3_3 + vector3_2)
		performer.Parent = parent
		local v6 = MannequinAnimation.new(performer, { root = root })
		local skeleton = MannequinAnimation.Skeleton
		local lastTime = os.clock()
		function v6.poseHook(object, p4, data, _: number)
			local success, result = pcall(Emotes.track, p.name)

			if not success or type(result) ~= "table" then
				return p4
			end

			local v7 = os.clock() - lastTime

			if result.duration + 0.8 <= v7 then
				lastTime = os.clock()
				v7 = 0
			end

			local v8 = math.clamp(v7, 0, result.duration)
			local anchor = Emotes.anchorOf(Vector3.new(data.pos.X, data.groundY, data.pos.Z), Emotes.yawOf(data.rootCF))

			if result.travel then
				local sample = Emotes.sample(result, v8)
				anchor *= CFrame.new(-sample.X, 0, -sample.Z)
			end

			local lerped = Emotes.pose(object.skeleton, result, v8, anchor)

			local v9 = math.clamp(math.min(v7 / 0.35, 1 - (v7 - result.duration) / 0.35), 0, 1)

			if v9 < 1 then
				lerped = skeleton.lerp(p4, lerped, v9 * v9 * (3 - v9 * 2), data.rootCF)
			end

			local underGround = object:_underGround(lerped, data.groundY)

			if underGround > 0 then
				lerped.pelvis += Vector3.new(0, underGround, 0)
			end

			return lerped
		end

		return {
			step = function(self: number, _: number)
				root.CFrame = CFrame.lookAt(vector3_3, vector3_3 + vector3_2)
				v6:step(self)
			end,
			destroy = function()
				v6:destroy()
				performer:Destroy()
			end
		}
	else
		local head = buildHead(p.kind, p.name)

		if not head then
			return nil
		end

		local v5 = p.kind == "Expression"
		local function place(p4: number)
			local v6 = math.sin(p4 * 2 * 3.141592653589793 / 3.4) * 0.4
			local v7

			if v5 then
				v7 = math.sin(p4 * 2 * 3.141592653589793 / 5) * 0.4886921905584123
			else
				v7 = p4 * 0.6
			end

			head:PivotTo(cframe * CFrame.new(0, v6, 0) * CFrame.Angles(0, v7, 0))
		end

		head:PivotTo(cframe * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0))

		head.Parent = parent
		return {
			step = function(self: number, p4: number)
				place(p4)
			end,
			destroy = function()
				head:Destroy()
			end
		}
	end
end

local function buildOffer(model, pack, part, playerGui, buy)
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "Featured_" .. pack.key
	billboardGui.Adornee = part
	billboardGui.Size = UDim2.fromScale(8.5, 5.6)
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

	local parent2 = frame(parent, "Header", UDim2.new(), UDim2.fromScale(1, 0.2), color2) -- inferred equivalent call
	local title = text( -- inferred equivalent call
		parent2,
		"Title",
		"FEATURED " .. string.upper(pack.key),
		UDim2.fromScale(0.05, 0.18),
		UDim2.fromScale(0.62, 0.64),
		color3,
		Enum.TextXAlignment.Left
	)
	text( -- inferred equivalent call
		parent2,
		"Tag",
		"NO PACK",
		UDim2.fromScale(0.7, 0.26),
		UDim2.fromScale(0.25, 0.48),
		color5,
		Enum.TextXAlignment.Right
	)

	local itemName = text(parent, "ItemName", "", UDim2.fromScale(0.05, 0.25), UDim2.fromScale(0.9, 0.17), color2) -- inferred equivalent call
	local chip = frame(parent, "Rarity", UDim2.fromScale(0.3, 0.45), UDim2.fromScale(0.4, 0.12), color4) -- inferred equivalent call
	frame(chip, "Bar", UDim2.new(), UDim2.fromScale(1, 0.14), color2) -- inferred equivalent call
	text(chip, "Name", "", UDim2.fromScale(0.06, 0.26), UDim2.fromScale(0.88, 0.62), color2) -- inferred equivalent call
	local hint = text( -- inferred equivalent call
		parent,
		"Hint",
		"A NEW ONE AFTER EVERY BUY",
		UDim2.fromScale(0.05, 0.6),
		UDim2.fromScale(0.9, 0.065),
		color2
	)
	local note = text(parent, "Note", "", UDim2.fromScale(0.05, 0.68), UDim2.fromScale(0.9, 0.065), color2) -- inferred equivalent call

	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.BackgroundTransparency = 1
	buttons.Position = UDim2.fromScale(0.2, 0.745)
	buttons.Size = UDim2.fromScale(1.4, 0.25)
	buttons.Parent = parent
	local buy2 = openButton(buttons, "Buy", "BUY", 0, 0)

	local offer = {
		gui = billboardGui,
		scale = uiScale,
		note = note,
		title = title,
		itemName = itemName,
		chip = chip,
		hint = hint,
		buy = buy2,
		zone = model,
		pack = pack,
		home = Vector3.new(0, 0, 0),
		out = Vector3.new(0, 0, 1),
		groundY = 0,
		pick = nil,
		display = nil,
		shown = false,
		reset = function()
			note.Text = ""
		end,
		size = Vector2.new(8.5, 5.6),
		least = 0.3,
		most = 0.5,
		height = 0,
		floorY = nil
	}

	Button.bind(buy2, {
		onActivated = function()
			click() -- inferred equivalent call
			buy(offer)
		end
	})

	billboardGui.Parent = playerGui
	return offer
end

local function showPick(data)
	local pick = data.pick
	local visible = type(pick) == "table"
	data.chip.Visible = visible
	data.buy.Visible = visible
	data.hint.Visible = visible

	if not visible then
		data.itemName.Text = "YOU OWN EVERY " .. string.upper(data.pack.key)
		return
	end

	local v5 = Shop.item(pick.kind, pick.name) or pick
	data.itemName.Text = labelOf(v5)
	local rarity = Shop.rarity(pick.rarity)
	local bar = data.chip:FindFirstChild("Bar")
	local backgroundColor = if rarity then rarity.color else color2
	bar.BackgroundColor3 = backgroundColor
	local name = data.chip:FindFirstChild("Name")
	name.Text = string.upper((tostring(pick.rarity)))
	setPrice(data.buy, tonumber(pick.price) or 0)
end

local udim = UDim2.fromScale(0.025, 0.5)
local udim2 = UDim2.fromScale(0.19, 0.78)
local udim3 = UDim2.fromScale(0.24, 0.11)
local udim4 = UDim2.fromScale(0.735, 0.78)
local udim5 = UDim2.fromScale(0.025, 0.11)
local udim6 = UDim2.fromScale(0.95, 0.78)

local function promptCard(buttons, name: string, text2: string, p: number, p2: number, keys)
	local textButton = Instance.new("TextButton")
	textButton.Name = name
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.BorderSizePixel = 0
	textButton.BackgroundColor3 = color4
	textButton.Position = UDim2.fromScale(0, p2)
	textButton.Size = UDim2.fromScale(1, 0.445)
	local scale = Instance.new("UIScale")
	scale.Name = "Scale"
	scale.Parent = textButton
	local parent = frame(textButton, "Key", udim, udim2, color2) -- inferred equivalent call
	parent.AnchorPoint = Vector2.new(0, 0.5)
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = parent
	local keyText = text( -- inferred equivalent call
		parent,
		"Letter",
		not keys[1] and "" or keys[1].Name,
		UDim2.fromScale(0.15, 0.12),
		UDim2.fromScale(0.7, 0.76),
		color3
	)
	local button = Instance.new("ImageLabel")
	button.Name = "Button"
	button.BackgroundTransparency = 1
	button.Position = UDim2.fromScale(0.1, 0.1)
	button.Size = UDim2.fromScale(0.8, 0.8)
	button.ScaleType = Enum.ScaleType.Fit
	button.Visible = false
	button.Parent = parent
	local v5 = frame(textButton, "Fill", udim3, udim4, color5) -- inferred equivalent call
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.918, 0.933, 0.925))
	uiGradient.Parent = v5
	text(v5, "Label", text2, UDim2.fromScale(0.06, 0.23), UDim2.fromScale(0.42, 0.54), color2, Enum.TextXAlignment.Left) -- inferred equivalent call
	local price = Instance.new("Frame")
	price.Name = "Price"
	price.BackgroundTransparency = 1
	price.Position = UDim2.fromScale(0.5, 0.25)
	price.Size = UDim2.fromScale(0.45, 0.5)
	price.Parent = v5
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0.03, 0)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = price
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.BackgroundTransparency = 1
	icon.Image = "rbxassetid://73491417420718"
	icon.Size = UDim2.fromScale(1, 1)
	icon.LayoutOrder = 1
	local uiAspectRatioConstraint2 = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint2.AspectRatio = 1
	uiAspectRatioConstraint2.Parent = icon
	icon.Parent = price
	local parent2 = text( -- inferred equivalent call
		price,
		"Amount",
		commas(p), -- inferred equivalent call
		UDim2.new(),
		UDim2.fromScale(1, 1),
		color2,
		Enum.TextXAlignment.Right
	)
	parent2.LayoutOrder = 2
	local uiAspectRatioConstraint3 = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint3.AspectRatio = math.max(1, #parent2.Text * 0.42)
	uiAspectRatioConstraint3.Parent = parent2
	textButton.Parent = buttons
	return {
		button = textButton,
		scale = scale,
		key = parent,
		keyText = keyText,
		keyImage = button,
		fill = v5,
		keys = keys,
		pressed = false
	}
end

local function showKeys(data, p: string)
	local v5 = p == "Touch" or #data.keys == 0
	local v6 = p == "Gamepad"
	data.key.Visible = not v5
	local fill = data.fill
	local position = if v5 then udim5 else udim3
	fill.Position = position
	local fill2 = data.fill
	local size = if v5 then udim6 else udim4
	fill2.Size = size

	if v5 then
		return
	end

	local v7

	if v6 then
		v7 = data.keys[2] or data.keys[1]
	else
		v7 = data.keys[1]
	end

	local image

	if v6 then
		local success, result = pcall(function()
			return UserInputService:GetImageForKeyCode(v7)
		end)

		image = (not success or type(result) ~= "string") and "" or result
	else
		image = ""
	end

	data.keyImage.Image = image
	data.keyImage.Visible = image ~= ""
	data.keyText.Visible = image == ""
	data.keyText.Text = v7.Name:gsub("^Button", "")
end

local function pressPrompt(state, pressed: boolean)
	if state.pressed == pressed then
		return
	end

	state.pressed = pressed
	local scale = state.scale
	local v5 = if pressed then tweenInfo3 else tweenInfo4
	TweenService:Create(scale, v5, {
		Scale = pressed and 0.9 or 1
	}):Play()
end

local function check(parent, position: UDim2, size: UDim2)
	local owned = Instance.new("Frame")
	owned.Name = "Owned"
	owned.BackgroundTransparency = 1
	owned.Position = position
	owned.Size = size
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = owned

	local function bar(name: string, vector2: Vector2, vector2_2: Vector2)
		local v5 = vector2_2 - vector2
		local midpoint = (vector2 + vector2_2) / 2
		local frame2 = frame( -- inferred equivalent call
			owned,
			name,
			UDim2.fromScale(midpoint.X, midpoint.Y),
			UDim2.fromScale(v5.Magnitude + 0.08, 0.17),
			color
		)
		frame2.AnchorPoint = Vector2.new(0.5, 0.5)
		frame2.Rotation = math.deg((math.atan2(v5.Y, v5.X)))
	end
	bar("Short", Vector2.new(0.12, 0.55), Vector2.new(0.4, 0.82))
	bar("Long", Vector2.new(0.4, 0.82), Vector2.new(0.9, 0.22))
	owned.Parent = parent
	return owned
end

local function thumb(view, item)
	if item.kind == "Card" then
		local cardSkins = script.Parent:FindFirstChild("CardSkins")
		local result

		if cardSkins and cardSkins:IsA("ModuleScript") then
			local success
			success, result = pcall(require, cardSkins)

			if not success or type(result) ~= "table" then
				result = nil
			end
		else
			result = nil
		end

		local parent = view.Parent
		local success, result2 = pcall(function()
			return result and result.card and result.card(item.name)
		end)

		if success and result2 and parent then
			for _, child in result2:GetChildren() do
				if v3[child.Name] then
					child:Destroy()
				end
			end

			result2.ZIndex = 3
			pcall(result.fit, result2, parent)
		end
	elseif item.kind == "Emote" then
		local emotes = script.Parent:FindFirstChild("Emotes")
		local thumbs = emotes and emotes:FindFirstChild("Thumbs")

		if thumbs and thumbs:IsA("ModuleScript") then
			pcall(function()
				local module = require(thumbs)
				module.show(view, item.name)
			end)
		end
	else
		local success, result = pcall(buildHead, item.kind, item.name)

		if not (success and result) then
			return
		end

		result:PivotTo(CFrame.Angles(0, 3.141592653589793 + (item.kind == "Expression" and 0.15 or 0.5), 0))
		result.Parent = view
		local camera = Instance.new("Camera")
		camera.FieldOfView = 30
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.6, 9.404768), Vector3.new(0, 0, 0))
		camera.Parent = view
		view.CurrentCamera = camera
	end
end

local function build(zone, pack, adornee, floorY: number, playerGui, openPack)
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "PackIndex_" .. pack.key
	billboardGui.Adornee = adornee
	billboardGui.Size = UDim2.fromScale(17, 11)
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

	local parent2 = frame(parent, "Header", UDim2.new(), UDim2.fromScale(1, 0.1), color2) -- inferred equivalent call
	text( -- inferred equivalent call
		parent2,
		"Title",
		pack.title,
		UDim2.fromScale(0.03, 0.2),
		UDim2.fromScale(0.6, 0.6),
		color3,
		Enum.TextXAlignment.Left
	)
	text( -- inferred equivalent call
		parent2,
		"Index",
		pack.fresh and "YOUR ODDS" or pack.odds and "ODDS" or "INDEX",
		UDim2.fromScale(0.75, 0.27),
		UDim2.fromScale(0.22, 0.46),
		color5,
		Enum.TextXAlignment.Right
	)

	local chances = Instance.new("Frame")
	chances.Name = "Chances"
	chances.BackgroundTransparency = 1
	chances.Position = UDim2.fromScale(0.61, 0.135)
	chances.Size = UDim2.fromScale(0.36, 0.45)
	chances.Parent = parent
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0.03, 0)
	uiListLayout.Parent = chances

	local v5 = {}

	for _, v6 in Shop.RARITIES do
		if not (Shop.chance(pack, v6.name) > 0 or not (pack.odds or Shop.exclusive(v6.name))) then
			continue
		end

		table.insert(v5, v6)
	end

	local v6 = (1 - (#v5 - 1) * 0.03) / #v5

	for k, v7 in v5 do
		local parent3 = frame(chances, v7.name, UDim2.new(), UDim2.fromScale(1, v6), color4) -- inferred equivalent call
		parent3.LayoutOrder = k
		frame(parent3, "Bar", UDim2.new(), UDim2.fromScale(0.022, 1), v7.color) -- inferred equivalent call
		text( -- inferred equivalent call
			parent3,
			"Name",
			string.upper(v7.name),
			UDim2.fromScale(0.07, 0.17),
			UDim2.fromScale(0.55, 0.66),
			color2,
			Enum.TextXAlignment.Left
		)
		text( -- inferred equivalent call
			parent3,
			"Chance",
			percent(Shop.chance(pack, v7.name)), -- inferred equivalent call
			UDim2.fromScale(0.6, 0.17),
			UDim2.fromScale(0.34, 0.66),
			color2,
			Enum.TextXAlignment.Right
		)
	end

	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromScale(0.03, 0.135)

	list.Size = UDim2.fromScale(0.555, 0.835)
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = 6
	list.ScrollBarImageColor3 = color2
	list.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	list.Active = true
	list.Parent = parent

	local marks = {}
	local chances2 = {}
	local v7 = {}
	local v8 = {}
	local v9

	if pack.odds then
		v9 = Shop.rarityOdds(pack, nil)
	else
		v9 = Shop.odds(pack)
	end

	for _, v10 in v9 do
		local v11 = v8[v10.item.rarity] or {}
		v8[v10.item.rarity] = v11
		table.insert(v11, v10)
	end

	local v10 = {}

	for i = #Shop.RARITIES, 1, -1 do
		local v11 = Shop.RARITIES[i]

		for _, v12 in v8[v11.name] or {} do
			table.insert(v10, { o = v12, r = v11 })
		end
	end

	local v11 = math.max(1, (math.ceil(#v10 / 4)))
	local v12 = v11 * 0.2395 + (v11 - 1) * 0.014

	list.CanvasSize = UDim2.fromScale(0, v12 * 0.835)

	for k, v13 in v10 do
		local o = v13.o
		local r = v13.r
		local v14 = (k - 1) % 4
		local v15 = (k - 1) // 4
		local parent3 = frame( -- inferred equivalent call
			list,
			o.item.name,
			UDim2.fromScale(v14 * 0.24965726020137785, v15 * 0.2535 / v12),
			UDim2.fromScale(0.23602821939586646, 0.2395 / v12),
			color4
		)
		parent3.LayoutOrder = k

		frame(parent3, "Bar", UDim2.new(), UDim2.fromScale(1, 0.035), r.color) -- inferred equivalent call

		local parent4 = frame(parent3, "Picture", UDim2.fromScale(0.06, 0.08), UDim2.fromScale(0.88, 0.66), color2) -- inferred equivalent call

		local udim7 = UDim2.new()
		local udim8 = UDim2.fromScale(1, 1)
		local v16 = if Shop.exclusive(r.name) then color6 else r.color
		local parent5 = frame(parent4, "Glow", udim7, udim8, v16) -- inferred equivalent call
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Transparency = NumberSequence.new(1, 0.55)
		uiGradient.Parent = parent5
		local view = Instance.new("ViewportFrame")
		view.Name = "View"
		view.Size = UDim2.fromScale(1, 1)
		view.BackgroundTransparency = 1
		view.Ambient = Color3.fromRGB(150, 150, 155)
		view.LightColor = Color3.fromRGB(255, 248, 235)
		view.LightDirection = Vector3.new(-0.5, -1, -0.8)
		view.Parent = parent4
		table.insert(v7, { view = view, item = o.item })

		local v17 = o.item.kind .. ":" .. o.item.name
		chances2[v17] = text( -- inferred equivalent call
			parent4,
			"Chance",
			percent(o.chance), -- inferred equivalent call
			UDim2.fromScale(0.06, 0.75),
			UDim2.fromScale(0.6, 0.2),
			color3,
			Enum.TextXAlignment.Left
		)
		local label = check(parent4, UDim2.fromScale(0.95, 0.05), UDim2.fromScale(1, 0.26))
		label.AnchorPoint = Vector2.new(1, 0)
		label.Visible = false
		table.insert(marks, { label = label, item = o.item })

		text(parent3, "ItemName", labelOf(o.item), UDim2.fromScale(0.05, 0.765), UDim2.fromScale(0.9, 0.19), color2) -- inferred equivalent call
	end

	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.BackgroundTransparency = 1
	buttons.Position = UDim2.fromScale(0.61, 0.665)
	buttons.Size = UDim2.fromScale(0.36, 0.305)
	buttons.Parent = parent

	local v13 = pack.fresh and "OWNED ITEMS ARE SKIPPED. CHANCES ARE ROUNDED."
		or pack.odds and "CHANCES ARE ROUNDED."
		or ""

	local note = text(parent, "Note", v13, UDim2.fromScale(0.61, 0.6), UDim2.fromScale(0.36, 0.05), color2) -- inferred equivalent call
	local prompts = {}

	for k, v14 in Shop.OPEN_COUNTS do
		local v15 = promptCard(
			buttons,
			"Open" .. v14,
			"OPEN " .. v14,
			Shop.price(pack, v14),
			k == 1 and 0 or 0.5549999999999999,
			v[k] or {}
		)
		Button.bind(v15.button, {
			onActivated = function()
				click() -- inferred equivalent call
				openPack(pack, v14)
			end
		})

		table.insert(prompts, v15)
	end

	billboardGui.Parent = playerGui
	return {
		gui = billboardGui,
		scale = uiScale,
		list = list,
		note = note,
		prompts = prompts,
		marks = marks,
		chances = chances2,
		idle = v13,
		active = true,
		pack = pack,
		zone = zone,
		shown = false,
		size = Vector2.new(17, 11),
		least = 0.42,
		most = 0.6,
		height = 0,
		floorY = floorY,
		reset = function()
			list.CanvasPosition = Vector2.zero
			note.Text = v13
			local v14 = preferredInput()

			for _, v15 in prompts do
				v15.pressed = false
				v15.scale.Scale = 1
				showKeys(v15, v14)
			end

			for _, v15 in v7 do
				thumb(v15.view, v15.item)
			end

			table.clear(v7)
		end
	}
end

local function fit(state, currentCamera)
	local adornee = state.gui.Adornee

	if not (adornee and adornee:IsA("BasePart")) then
		return
	end

	local position = adornee.Position

	local v5 = 2 * (position - currentCamera.CFrame.Position).Magnitude * math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local height = math.clamp(state.size.Y, state.least * v5, state.most * v5)

	if math.abs(height - state.height) <= height * 0.005 then
		return
	end

	state.height = height
	state.gui.Size = UDim2.fromScale(height * state.size.X / state.size.Y, height)

	if state.floorY then
		state.gui.StudsOffsetWorldSpace = Vector3.new(0, math.max(0, state.floorY + 1 + height / 2 - position.Y), 0)
	end
end

function PackIndex.OnStart()
	task.spawn(function()
		local lobby = workspace:WaitForChild("Lobby", 60)
		local packZones = lobby and lobby:WaitForChild("PackZones", 60)

		if not packZones then
			return
		end

		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local packIndexAnchors = Instance.new("Folder")
		packIndexAnchors.Name = "PackIndexAnchors"
		packIndexAnchors.Parent = workspace
		local featured = Game:WaitForChild("Featured", 10)
		local v5 = nil

		if featured and featured:IsA("ModuleScript") then
			local success, result = pcall(require, featured)

			if success and type(result) == "table" then
				v5 = result
			end
		end

		local v6 = {}
		local offers = {}
		local v7 = false
		local v8 = 0
		local function notice(p, text2: string) -- 6 equivalent calls inferred from this helper
			v8 = os.clock()
			local v9 = v8
			p.note.Text = text2
			task.delay(2.2, function()
				if v8 == v9 then
					p.note.Text = p.idle or ""
				end
			end)
		end
		local function coins() -- 2 equivalent calls inferred from this helper
			local coins2 = LocalPlayer:GetAttribute("Coins")
			return if type(coins2) == "number" then coins2 else 0
		end

		local function boardOf(p) -- 2 equivalent calls inferred from this helper
			for _, v9 in v6 do
				if v9.pack == p then
					return v9
				end
			end

			return nil
		end

		local function toCoins(p)
			notice(p, "NOT ENOUGH COINS") -- inferred equivalent call
			local shop = script.Parent:FindFirstChild("Shop")
			local result

			if shop and shop:IsA("ModuleScript") then
				local success
				success, result = pcall(require, shop)

				if not success or type(result) ~= "table" then
					result = nil
				end
			else
				result = nil
			end

			if result and result.open and LocalPlayer:GetAttribute(Shop.RESTRICTED) == false then
				task.delay(0.5, function()
					result.open("Coins")
				end)
			end
		end

		local function openPack(p, p2: number)
			local v9 = boardOf(p) -- inferred equivalent call

			if v7 or not v9 then
				return
			end

			local price = Shop.price(p, p2)

			if coins() < price then -- inferred equivalent call
				toCoins(v9)
				return
			end

			v7 = true
			local success, result = pcall(function()
				return Net:Invoke(Shop.OPEN_PACK, p.key, p2)
			end)

			if success and type(result) == "table" and result.ok then
				local packOpening = script.Parent:FindFirstChild("PackOpening")
				local result2

				if packOpening and packOpening:IsA("ModuleScript") then
					local success2
					success2, result2 = pcall(require, packOpening)

					if not success2 or type(result2) ~= "table" then
						result2 = nil
					end
				end

				if result2 and result2.play then
					if not pcall(result2.play, {
						pack = p.key,
						skin = result.skin or p.skin,
						results = result.results
					}) then
						notice(v9, "NEW ITEMS ARE IN YOUR LOCKER") -- inferred equivalent call
					end
				else
					notice(v9, "NEW ITEMS ARE IN YOUR LOCKER") -- inferred equivalent call
				end
			else
				local reason

				if success and type(result) == "table" then
					reason = result.reason
				end

				notice( -- inferred equivalent call
					v9,
					reason == "coins" and "NOT ENOUGH COINS" or reason == "loading" and "LOADING YOUR DATA..." or (reason == "restricted" or reason == "off") and "PACKS AREN'T AVAILABLE" or "TRY AGAIN"
				)
			end

			v7 = false
		end

		fn = function(p: string, p2: number)
			local anyPack = Shop.anyPack(p)

			if anyPack then
				openPack(anyPack, p2)
			end
		end

		local v9 = false
		local v10 = nil
		local function myLoadout()
			if v10 ~= nil then
				return v10
			end

			v10 = {}
			local success, result = pcall(function()
				return Net:Invoke(Locker.LOAD)
			end)

			if success then
				local success2, result2 = pcall(Locker.clean, result)

				if success2 then
					v10 = result2
				end
			end

			return v10
		end

		local function redraw(state)
			if state.display then
				state.display.destroy()
				state.display = nil
			end

			if v9 and type(state.pick) == "table" then
				local pick = state.pick
				local home = state.home
				local out = state.out
				local groundY = state.groundY
				local v11

				if pick.kind == "Emote" then
					v11 = myLoadout()
				end

				local success, result = pcall(buildDisplay, pick, home, out, groundY, v11, packIndexAnchors)

				if success and result and state.pick == pick and v9 then
					state.display = result
				elseif success and result then
					result.destroy()
				end
			end
		end
		local function samePick(pick, data): boolean -- 1 equivalent call inferred from this helper
			if type(pick) ~= "table" or type(data) ~= "table" then
				return pick == data
			end

			return pick.kind == data.kind and pick.name == data.name and pick.price == data.price
		end

		local function applyPicks(picks)
			if type(picks) ~= "table" then
				return
			end

			for _, v11 in offers do
				local pick = picks[v11.pack.key]

				if pick == nil then
					pick = false
				end

				if samePick(v11.pick, pick) then -- inferred equivalent call
					continue
				end

				v11.pick = pick
				showPick(v11)
				task.spawn(redraw, v11)
			end
		end
		local v11 = false
		local lastTime = -1e999
		local function loadPicks()
			if not v5 or v11 or not v9 then
				return
			end

			v11 = true
			local v12 = 1 - (os.clock() - lastTime)

			if v12 > 0 then
				task.wait(v12)
			end

			lastTime = os.clock()
			local success, result = pcall(function()
				return Net:Invoke(v5.LOAD)
			end)

			v11 = false

			if success and type(result) == "table" and result.ok and v9 then
				applyPicks(result.picks)
			end
		end
		local function buy(p)
			local pick = p.pick

			if v7 or not v5 or type(pick) ~= "table" then
				return
			end

			if coins() < (tonumber(pick.price) or 0) then -- inferred equivalent call
				toCoins(p)
				return
			end

			v7 = true
			local success, result = pcall(function()
				return Net:Invoke(v5.BUY, p.pack.key)
			end)

			if success and type(result) == "table" and result.ok then
				notice(p, "ADDED TO YOUR LOCKER") -- inferred equivalent call
				applyPicks(result.picks)
			else
				local reason

				if success and type(result) == "table" then
					reason = result.reason
				end

				if success and type(result) == "table" then
					applyPicks(result.picks)
				end

				notice( -- inferred equivalent call
					p,
					reason == "coins" and "NOT ENOUGH COINS" or reason == "loading" and "LOADING YOUR DATA..." or reason == "owned" and "YOU OWN IT ALREADY" or "TRY AGAIN"
				)
			end

			v7 = false
		end

		local function hidePack(instance, flag: boolean)
			local pack = instance:FindFirstChild("Pack")

			if pack then
				for _, part in pack:GetDescendants() do
					if part:IsA("BasePart") then
						part.LocalTransparencyModifier = flag and 1 or 0
					end
				end
			end

			local sign = instance:FindFirstChild("Sign")
			local textLabel = sign and sign:FindFirstChildWhichIsA("TextLabel", true)

			if textLabel then
				if textLabel:GetAttribute("PackName") == nil then
					textLabel:SetAttribute("PackName", textLabel.Text)
				end

				local v12 = tostring(instance:GetAttribute("PackType")):gsub("Pack$", "")
				local text2

				if flag then
					text2 = string.upper(v12)
				else
					text2 = textLabel:GetAttribute("PackName")
				end

				textLabel.Text = text2
			end
		end
		local function setFeatured(flag: boolean)
			if v9 == flag or not v5 then
				return
			end

			v9 = flag

			for _, v12 in offers do
				hidePack(v12.zone, flag)

				if flag then
					continue
				end

				v12.pick = nil
				task.spawn(redraw, v12)
			end

			if flag then
				task.spawn(loadPicks)
			end
		end

		local v12 = {}
		local function fn2() end
		local function add(model)
			if not model:IsA("Model") or model:GetAttribute("PackType") == nil then
				return
			end

			local v13 = tostring(model:GetAttribute("PackType")):gsub("Pack$", "")
			local pack = Shop.pack(v13)

			if pack and not boardOf(pack) then -- inferred equivalent call
				local pack2 = model:WaitForChild("Pack", 10)

				if not (pack2 and pack2:IsA("Model")) then
					return
				end

				local position = pack2:GetPivot().Position
				local lookVector = model:GetPivot().LookVector
				local neonFloor = model:FindFirstChild("NeonFloor")
				local v14

				if neonFloor and neonFloor:IsA("BasePart") then
					v14 = neonFloor.Position.Y + math.min(neonFloor.Size.X, neonFloor.Size.Y, neonFloor.Size.Z) / 2
				else
					v14 = model:GetPivot().Position.Y
				end

				local part = Instance.new("Part")
				part.Name = pack.key
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.Transparency = 1
				part.Size = Vector3.new(0.2, 0.2, 0.2)
				part.CFrame = CFrame.new(position + lookVector * 2.6)
				part.Parent = packIndexAnchors
				table.insert(v6, build(model, pack, part, v14, playerGui, openPack))
				v12[model] = { anchor = part, floorY = v14 }
				fn2(model)

				if v5 then
					local sign = model:FindFirstChild("Sign")
					local part2 = Instance.new("Part")
					part2.Name = pack.key .. "Featured"
					part2.Anchored = true
					part2.CanCollide = false
					part2.CanQuery = false
					part2.CanTouch = false
					part2.Transparency = 1
					part2.Size = Vector3.new(0.2, 0.2, 0.2)
					local v15

					if sign and sign:IsA("BasePart") then
						v15 = sign.Position + Vector3.new(0, 1.3, 0)
					else
						v15 = position + lookVector * 2.6 + Vector3.new(0, 7, 0)
					end

					part2.CFrame = CFrame.new(v15)

					part2.Parent = packIndexAnchors
					local offer = buildOffer(model, pack, part2, playerGui, buy)
					offer.home = position
					offer.out = lookVector
					offer.groundY = v14
					table.insert(offers, offer)

					if v9 then
						hidePack(model, true)
						task.spawn(loadPicks)
					end
				end
			end
		end
		packZones.ChildAdded:Connect(add)

		for _, child in packZones:GetChildren() do
			task.spawn(add, child)
		end

		local function refreshOwned()
			local shop = script.Parent:FindFirstChild("Shop")
			local result

			if shop and shop:IsA("ModuleScript") then
				local success
				success, result = pcall(require, shop)

				if not success or type(result) ~= "table" then
					result = nil
				end
			end

			for _, v13 in v6 do
				if v13.active == false then
					continue
				end

				local v14 = {}

				for _, mark in v13.marks do
					local visible

					if result == nil or result.owns == nil then
						visible = false
					else
						visible = result.owns(mark.item.kind, mark.item.name)
					end

					mark.label.Visible = visible

					if not visible then
						continue
					end

					v14[mark.item.kind] = v14[mark.item.kind] or {}
					v14[mark.item.kind][mark.item.name] = true
				end

				if not (v13.pack.odds and v13.chances) then
					continue
				end

				local v15 = {}

				for _, mark in v13.marks do
					if mark.item.kind == "Card" then
						table.insert(v15, { id = mark.item.name, rarity = mark.item.rarity })
					end
				end

				for _, v16 in Shop.rarityOdds(v13.pack, v14, v15) do
					local chance = v13.chances[v16.item.kind .. ":" .. v16.item.name]

					if chance then
						chance.Text = percent(v16.chance) -- inferred equivalent call
					end
				end
			end

			if v9 and result and result.owns then
				for _, v13 in offers do
					if type(v13.pick) == "table" and result.owns(v13.pick.kind, v13.pick.name) then
						task.spawn(loadPicks)
						return
					end
				end
			end
		end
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
				result.changed:Connect(refreshOwned)
			end
		end)

		local function follow() -- 1 equivalent call inferred from this helper
			setFeatured(false)
		end
		LocalPlayer:GetAttributeChangedSignal(Shop.RESTRICTED):Connect(follow)
		follow() -- inferred equivalent call
		local packOpen = InputActions.new("PackOpen", {
			Priority = 135,
			Sink = true,
			Enabled = false
		})
		packOpen.Instance:SetAttribute("WorksInLobby", true)
		local v13 = nil

		for k, v14 in Shop.OPEN_COUNTS do
			local bindings = v[k]

			if bindings then
				packOpen:Bind("PackOpen" .. v14, {
					Bindings = bindings,
					Pressed = function()
						local v15 = v13
						local v16 = v15 and v15.prompts[k]

						if v15 and v16 then
							if v16.pressed ~= true then
								v16.pressed = true
								TweenService:Create(v16.scale, tweenInfo3, { Scale = 0.9 }):Play()
							end

							click() -- inferred equivalent call
							openPack(v15.pack, v14)
						end
					end,
					Released = function()
						for _, v15 in v6 do
							local prompt = v15.prompts[k]

							if not (prompt and prompt.pressed ~= false) then
								continue
							end

							prompt.pressed = false
							TweenService:Create(prompt.scale, tweenInfo4, { Scale = 1 }):Play()
						end
					end
				})
			end
		end

		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			local v14 = v13

			if v14 then
				local v15 = preferredInput()

				for _, prompt in v14.prompts do
					showKeys(prompt, v15)
				end
			end
		end)

		local v14 = {}
		local function onOpenKeys(p): boolean
			for _, list in v do
				if table.find(list, p.KeyboardKeyCode) or table.find(list, p.GamepadKeyCode) then
					return true
				end
			end

			return false
		end

		ProximityPromptService.PromptShown:Connect(function(p)
			if onOpenKeys(p) then
				v14[p] = true
			end
		end)
		ProximityPromptService.PromptHidden:Connect(function(p)
			v14[p] = nil
		end)
		local function promptShowing(): boolean -- 1 equivalent call inferred from this helper
			for k in v14 do
				if k.Parent and k.Enabled then
					return true
				end

				v14[k] = nil
			end

			return false
		end

		local function setShown(state, shown: boolean)
			if state.shown == shown then
				return
			end

			state.shown = shown

			if state.prompts then
				if shown then
					v13 = state
					packOpen:SetEnabled(true)
				elseif v13 == state then
					v13 = nil
					packOpen:SetEnabled(false)
				end
			end

			local sign = state.zone:FindFirstChild("Sign")
			local billboardGui = sign and sign:FindFirstChildWhichIsA("BillboardGui", true)

			if billboardGui then
				billboardGui.Enabled = not shown
			end

			if shown then
				if state.marks then
					refreshOwned()
				end

				state.reset()
				local currentCamera = workspace.CurrentCamera

				if currentCamera then
					fit(state, currentCamera)
				end

				state.scale.Scale = 0.6
				state.gui.Enabled = true
				TweenService:Create(state.scale, tweenInfo, { Scale = 1 }):Play()
			else
				local tween = TweenService:Create(state.scale, tweenInfo2, { Scale = 0.6 })
				tween.Completed:Connect(function(p)
					if p == Enum.PlaybackState.Completed and not state.shown then
						state.gui.Enabled = false
					end
				end)
				tween:Play()
			end
		end

		local v15 = false
		local v16 = {}
		local v17 = {}

		local v18 = {}
		local instanceSet = {}
		local v19 = {}

		local function lookFor(skin) -- 1 equivalent call inferred from this helper
			if type(skin) == "table" then
				return (Shop.packLook(skin[1], skin[2]))
			end

			return nil
		end

		local v20 = {}
		local function lobbyPivot() -- 2 equivalent calls inferred from this helper
			local parent = packZones.Parent

			if parent and parent:IsA("PVInstance") then
				return (parent:GetPivot())
			end

			return CFrame.identity
		end

		local function fn3() end
		local function watch(instance)
			if v20[instance] == nil then
				v20[instance] = lobbyPivot():ToObjectSpace(instance:GetPivot()) -- inferred equivalent call
			end

			if instanceSet[instance] then
				return
			end

			instanceSet[instance] = true

			instance.DescendantAdded:Connect(function(descendant)
				if v19[instance] or descendant:GetAttribute("RarityLook") ~= nil then
					return
				end

				v19[instance] = true
				task.defer(function()
					v19[instance] = nil
					fn3(instance)
				end)
			end)
		end
		fn3 = function(instance)
			local v21 = v2[tostring(instance:GetAttribute("PackType"))]

			if v21 == nil then
				return
			end

			watch(instance)

			if v21 == false then
				if v15 and instance.Parent ~= nil then
					v17[instance] = instance.Parent
					instance.Parent = nil
				elseif not v15 and v17[instance] then
					instance.Parent = v17[instance]
					v17[instance] = nil
				end
			else
				for k in v18 do
					if k.Parent == nil then
						v18[k] = nil
					end
				end

				local v22

				if v15 then
					v22 = Shop.rarityPack(v21)
				end

				local v23

				if v22 then
					v23 = lookFor(v22.skin) -- inferred equivalent call
				end

				local v24

				if v22 and v23 then
					v24 = `{v22.key}/{not v23.Parent and "" or v23.Parent.Name}`
				end

				local pack = instance:FindFirstChild("Pack")

				for _, childName in { "Top", "Body" } do
					local part = pack and pack:FindFirstChild(childName)

					if not (part and part:IsA("BasePart")) then
						continue
					end

					local v25 = nil

					for _, surfaceAppearance in part:GetChildren() do
						if not (surfaceAppearance:IsA("SurfaceAppearance") and surfaceAppearance:GetAttribute("RarityLook") ~= nil) then
							continue
						end

						if v25 == nil and surfaceAppearance:GetAttribute("RarityLook") == v24 then
							v25 = surfaceAppearance
						else
							surfaceAppearance:Destroy()
						end
					end

					if v24 and v23 then
						for _, surfaceAppearance in part:GetChildren() do
							if not (surfaceAppearance:IsA("SurfaceAppearance") and surfaceAppearance:GetAttribute("RarityLook") == nil) then
								continue
							end

							v18[part] = surfaceAppearance
							surfaceAppearance.Parent = nil
						end

						if v25 == nil then
							local clone = v23:Clone()
							clone:SetAttribute("RarityLook", v24)
							clone.Parent = part
						end
					else
						local v26 = v18[part]
						v18[part] = nil

						if v26 and v26.Parent == nil and part:FindFirstChildWhichIsA("SurfaceAppearance") == nil then
							v26.Parent = part
						end
					end
				end

				local sign = instance:FindFirstChild("Sign")
				local textLabel = sign and sign:FindFirstChildWhichIsA("TextLabel", true)

				if textLabel then
					if textLabel:GetAttribute("BuiltName") == nil then
						textLabel:SetAttribute("BuiltName", textLabel.Text)
					end

					local text2

					if v22 then
						text2 = v22.title
					else
						text2 = textLabel:GetAttribute("BuiltName")
					end

					if type(text2) == "string" and textLabel.Text ~= text2 then
						textLabel.Text = text2
					end
				end
			end
		end

		local function moveZone(instance, cframe: CFrame)
			local pivot = instance:GetPivot()

			if (pivot.Position - cframe.Position).Magnitude < 0.001 then
				return
			end

			local v21 = cframe * pivot:Inverse()
			instance:PivotTo(cframe)
			local v22 = v12[instance]

			if v22 then
				v22.anchor.CFrame = v21 * v22.anchor.CFrame
			end

			for _, v23 in offers do
				if v23.zone ~= instance then
					continue
				end

				local adornee = v23.gui.Adornee

				if adornee and adornee:IsA("BasePart") then
					adornee.CFrame = v21 * adornee.CFrame
				end

				v23.home = v21 * v23.home
			end
		end

		local function arrange()
			local v21 = lobbyPivot() -- inferred equivalent call
			local count = 0

			for _ in v2 do
				count += 1
			end

			local v22 = {}

			for k, v23 in v20 do
				if v2[tostring(k:GetAttribute("PackType"))] ~= nil then
					table.insert(v22, v21 * v23)
				end
			end

			local v23 = {}

			if v15 and #v22 == count and #v22 >= 2 and packZones:GetAttribute("RarityBuilt") ~= true then
				local cross = (-v22[1].LookVector):Cross(Vector3.new(0, 1, 0))
				table.sort(v22, function(a: CFrame, b: CFrame): boolean
					return a.Position:Dot(cross) < b.Position:Dot(cross)
				end)

				local position = v22[1].Position
				local position2 = v22[#v22].Position
				local v24 = (position2 - position) / (#v22 - 1)
				local lerped = position:Lerp(position2, 0.5)
				local v25 = #Shop.RARITY_PACKS

				for k, v26 in Shop.RARITY_PACKS do
					v23[v26.key] = lerped + v24 * (k - (v25 + 1) / 2)
				end
			end

			for k, v24 in v20 do
				local v25 = v2[tostring(k:GetAttribute("PackType"))]

				if v25 == nil then
					continue
				end

				local v26 = v21 * v24
				local v27

				if type(v25) == "string" then
					v27 = v23[v25]
				end

				if v27 then
					v26 = CFrame.new(v27.X, v26.Y, v27.Z) * v26.Rotation
				end

				moveZone(k, v26)
			end
		end

		local function placeBoards(instance)
			local v21 = v2[tostring(instance:GetAttribute("PackType"))]
			local v22 = v12[instance]

			if v21 == nil or not v22 then
				return
			end

			for _, v23 in v6 do
				if v23.zone == instance and v23 ~= v16[instance] then
					v23.active = not v15
				end
			end

			local v23

			if v15 and v21 then
				v23 = Shop.rarityPack(v21)
			end

			if v23 and not v16[instance] then
				local v24 = build(instance, v23, v22.anchor, v22.floorY, playerGui, openPack)
				v16[instance] = v24
				table.insert(v6, v24)
			end
		end

		local function rebuildRarity()
			for k, v21 in v16 do
				setShown(v21, false)
				v21.gui:Destroy()
				local index = table.find(v6, v21)

				if index then
					table.remove(v6, index)
				end

				v16[k] = nil
			end

			for k in v12 do
				placeBoards(k)
			end

			refreshOwned()
		end
		fn2 = function(zone)
			fn3(zone)
			placeBoards(zone)
			arrange()
		end
		local function followRarity()
			v15 = Shop.rarityOn()

			for _, model in packZones:GetChildren() do
				if model:IsA("Model") then
					fn3(model)
				end
			end

			for k in v17 do
				fn3(k)
			end

			arrange()
			rebuildRarity()
		end
		ReplicatedStorage:GetAttributeChangedSignal(Shop.RARITY_ON):Connect(followRarity)

		Players.LocalPlayer:GetAttributeChangedSignal(Shop.RARITY_PLAYER):Connect(followRarity)

		for _, v21 in { "CardSkinsPacks", "CardSkinsOn" } do
			ReplicatedStorage:GetAttributeChangedSignal(v21):Connect(followRarity)
		end

		followRarity()

		Shop.onArtChanged(function()
			for _, model in packZones:GetChildren() do
				if model:IsA("Model") then
					fn3(model)
				end
			end
		end)

		local v21 = 0
		RunService.Heartbeat:Connect(function()
			local now = os.clock()

			if now - v21 < 0.1 then
				return
			end

			v21 = now
			local primaryPart = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart
			local packOpening = script.Parent:FindFirstChild("PackOpening")
			local result

			if packOpening and packOpening:IsA("ModuleScript") then
				local success
				success, result = pcall(require, packOpening)

				if not success or type(result) ~= "table" then
					result = nil
				end
			end

			local v22 = promptShowing() and {} or v6 -- inferred equivalent call

			local v23 = nil

			if
				(result == nil or result.isOpen == nil or not result.isOpen())
				and primaryPart ~= nil
				and primaryPart
			then
				local v24 = 1e999

				for _, v25 in v22 do
					if v25.active == false then
						continue
					end

					local position = v25.zone:GetPivot().Position
					local magnitude = Vector3.new(
						primaryPart.Position.X - position.X,
						0,
						primaryPart.Position.Z - position.Z
					).Magnitude

					if not (magnitude - (v25.zone:GetAttribute("Radius") or 6) < (v25.shown and 15 or 12)) then
						continue
					end

					if not (math.abs(primaryPart.Position.Y - position.Y) < 12 and magnitude < v24) then
						continue
					end

					v23 = v25
					v24 = magnitude
				end
			end

			for _, v24 in v6 do
				setShown(v24, v24 == v23)
			end

			for _, v24 in offers do
				setShown(v24, v24 == v23)
			end
		end)

		RunService.RenderStepped:Connect(function()
			local currentCamera = workspace.CurrentCamera

			if not currentCamera then
				return
			end

			for _, v22 in v6 do
				if v22.gui.Enabled then
					fit(v22, currentCamera)
				end
			end

			for _, v22 in offers do
				if v22.gui.Enabled then
					fit(v22, currentCamera)
				end
			end
		end)

		local lastTime2 = os.clock()
		RunService.RenderStepped:Connect(function(dt)
			if not v9 then
				return
			end

			local currentCamera = workspace.CurrentCamera
			local v22 = os.clock() - lastTime2

			for _, v23 in offers do
				local display = v23.display

				if
					not display
					or not currentCamera
					or not ((currentCamera.CFrame.Position - v23.home).Magnitude < 160)
					or pcall(display.step, dt, v22)
				then
					continue
				end

				display.destroy()
				v23.display = nil
			end
		end)
	end)
end

return PackIndex