local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")

local v = nil
local function clubSides()
	if v ~= nil then
		return v or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage2:FindFirstChild("Shared")
	local Game2 = Shared and Shared:FindFirstChild("Game")
	local clubSides2 = Game2 and Game2:FindFirstChild("ClubSides")
	local v2

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v2 = require(clubSides2)
	else
		v2 = false
	end

	v = v2

	return v or nil
end

local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local GoalPopup = {
	["STYLE"] = nil,
	["STYLE"] = nil,
	["STYLE"] = nil,
	STYLE = "GoalPopup",
	POP = 0.26,
	HEAD_IN = 0.1,
	HEAD_TIME = 0.3,
	FOLD_IN = 0.42,
	FOLD_TIME = 0.6,
	TURN = 0.4188790204786391,
	DELAY = 0.3,
	WARM_EVERY = 2,
	ROLL_IN = 0.18,
	ROLL_TIME = 0.75,
	PUNCH_TIME = 0.22,
	NAME_TIME = 0.35,
	ASSIST_GAP = 0.3,
	BACK_TIME = 0.6,
	OUT_AT = 4.1,
	OUT_TIME = 0.28,
	SHINE_DELAY = 0.08,
	SHINE_TIME = 0.5,
	CARD_PAD = 0.04,
	OWN_GOAL_TEXT = "OWN GOAL",
	BALL_GAP = 0.012,
	CARD_HEIGHT = 1.5,
	CARD_SCREEN = 0.272,
	CARD_RAISE = 0.05,
	CARD_ABOVE = 0.065,
	CARD_NUDGE = 0.35,
	CARD_MARGIN = 0.024,
	CARD_GAP = 0.01,
	CARD_SLOT = "GoalPopup"
}

local v2 = {
	Blue = ColorSequence.new(Color3.fromHex("3454DA"), Color3.fromHex("9AAAED")),
	Red = ColorSequence.new(Color3.fromHex("EA979A"), Color3.fromHex("D42E34"))
}

GoalPopup.FOLDED = {
	RightShoulder = CFrame.Angles(0.368, 0, 0.17) * CFrame.Angles(0, 1.791, 0),
	RightElbow = CFrame.Angles(2.041, 0, 0),
	RightWrist = CFrame.Angles(-0.071, 0, 0),
	LeftShoulder = CFrame.Angles(0.549, 0, -0.15) * CFrame.Angles(0, -1.658, 0),
	LeftElbow = CFrame.Angles(2.039, 0, 0),
	LeftWrist = CFrame.Angles(0.014, 0, 0)
}

local v3 = {
	RightElbow = { 0, 0.5 },
	RightShoulder = { 0.08, 0.68 },
	RightWrist = { 0.2, 0.7 },
	LeftElbow = { 0.25, 0.75 },
	LeftShoulder = { 0.33, 0.95 },
	LeftWrist = { 0.45, 1 }
}

GoalPopup.PREROLL = 0.6

local v4 = {
	Head = true,
	Scorer = true,
	Assist = true,
	Ball = true,
	Minute = true
}

local v5 = {}
local v6 = nil

local function v7(): boolean
	return false
end

local function clamp01(value: number) -- 15 equivalent calls inferred from this helper
	return (math.clamp(value, 0, 1))
end

local v8 = nil
local function goalCardModules()
	if not v8 then
		local function load(instance, childName: string)
			local moduleScript = instance and instance:FindFirstChild(childName)

			if not (moduleScript and moduleScript:IsA("ModuleScript")) then
				return nil
			end

			local success, result = pcall(require, moduleScript)

			if success and type(result) == "table" then
				return result
			end

			return nil
		end

		local parent = script.Parent
		local playerStats = parent and parent:FindFirstChild("PlayerStats")
		local result

		if playerStats and playerStats:IsA("ModuleScript") then
			local success
			success, result = pcall(require, playerStats)

			if not success or type(result) ~= "table" then
				result = nil
			end
		end

		local cardSkins = Game and Game:FindFirstChild("CardSkins")
		local result2

		if cardSkins and cardSkins:IsA("ModuleScript") then
			local success
			success, result2 = pcall(require, cardSkins)

			if not success or type(result2) ~= "table" then
				result2 = nil
			end
		end

		local parent2 = script.Parent
		local cardSkins2 = parent2 and parent2:FindFirstChild("CardSkins")
		local result3

		if cardSkins2 and cardSkins2:IsA("ModuleScript") then
			local success
			success, result3 = pcall(require, cardSkins2)

			if not success or type(result3) ~= "table" then
				result3 = nil
			end
		end

		v8 = { stats = result, cards = result2, client = result3 }
	end

	local v9 = v8
	return v9.stats, v9.cards, v9.client
end

local function warmCards(p)
	local v9, v10, v11 = goalCardModules()

	if not (v9 and v10) then
		return
	end

	if not p and type(v9.warm) == "function" then
		pcall(v9.warm)
	end

	if not v11 or type(v11.preload) ~= "function" then
		return
	end

	for _, v12 in p and { p } or Players:GetPlayers() do
		local character = v12.Character

		if not (p or character and character:GetAttribute("Team") ~= nil) then
			continue
		end

		local success, result = pcall(v10.wornBy, v12)

		if success and type(result) == "string" and result ~= "" then
			v11.preload(result)
		end
	end
end

function GoalPopup.cardOn(): boolean
	local v9, v10 = goalCardModules()
	return v9 ~= nil and v10 ~= nil and ReplicatedStorage:GetAttribute(v10.GOAL_ON) == true
end

local function backOut(p: number) -- 4 equivalent calls inferred from this helper
	return (p - 1) ^ 3 * 3.2 + 1 + (p - 1) ^ 2 * 2.2
end

local function cubicOut(p: number) -- 6 equivalent calls inferred from this helper
	return 1 - (1 - p) ^ 3
end

local function quadIn(p: number) -- 3 equivalent calls inferred from this helper
	return p * p
end

local function escape(assistName: string)
	return (assistName:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("\"", "&quot;"):gsub("'", "&apos;"))
end

local function baseOf(folder, instance)
	local v9 = v5[instance]

	if v9 then
		return v9
	end

	local result = {}

	if instance:IsA("GuiObject") then
		result.bg = instance.BackgroundTransparency
	end

	if instance:IsA("TextLabel") or instance:IsA("TextButton") then
		result.text = instance.TextTransparency
	end

	if instance:IsA("ImageLabel") or instance:IsA("ImageButton") or instance:IsA("ViewportFrame") then
		result.image = instance.ImageTransparency
	end

	if instance:IsA("UIStroke") then
		result.stroke = instance.Transparency
	end

	local v10 = instance

	while v10 and v10 ~= folder do
		if v10.Parent == folder and v4[v10.Name] then
			result.group = v10.Name
			break
		end

		v10 = v10.Parent
	end

	v5[instance] = result
	return result
end

local function fade(object, data, p: number)
	local function f(p2: number) -- 4 equivalent calls inferred from this helper
		return 1 - (1 - p2) * p
	end

	if data.bg then
		object.BackgroundTransparency = f(data.bg) -- inferred equivalent call
	end

	if data.text then
		object.TextTransparency = f(data.text) -- inferred equivalent call
	end

	if data.image then
		object.ImageTransparency = f(data.image) -- inferred equivalent call
	end

	if data.stroke then
		object.Transparency = f(data.stroke) -- inferred equivalent call
	end
end

local function scaleOf(parent, name: string)
	local uiScale = parent:FindFirstChild(name)

	if uiScale and uiScale:IsA("UIScale") then
		return uiScale
	end

	local uiScale2 = Instance.new("UIScale")
	uiScale2.Name = name
	uiScale2.Parent = parent
	return uiScale2
end

local function looks(folder)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("SurfaceAppearance") or descendant:IsA("Decal") or descendant:IsA("DataModelMesh") then
			continue
		end

		descendant:Destroy()
	end

	folder.Anchored = true
	folder.CanCollide = false
	folder.CanQuery = false
	folder.CanTouch = false
end

local function groundParams()
	local raycastParams = RaycastParams.new()
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local groundCollider = field_Roblox and field_Roblox:FindFirstChild("GroundCollider")

	if groundCollider then
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = { groundCollider }
	else
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = CollectionService:GetTagged("MannequinCharacter")
		raycastParams.RespectCanCollide = true
		pcall(function()
			raycastParams.CollisionGroup = "MannequinFootQuery"
		end)
	end

	raycastParams.IgnoreWater = true
	return raycastParams
end

local function standSpot(raycastParams) -- 1 equivalent call inferred from this helper
	local raycastResult = workspace:Raycast(Vector3.new(3, 300, 25), Vector3.new(0, -600, 0), raycastParams)

	if raycastResult then
		return raycastResult.Position
	end

	return Vector3.new(0, 0, 0)
end

function GoalPopup.bodyFrom(folder)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		return nil
	end

	local clone = mannequin:Clone()
	local pelvis = clone:FindFirstChild("Pelvis")

	if not (pelvis and pelvis:IsA("BasePart")) then
		clone:Destroy()
		return nil
	end

	local minValue = 1e999

	for _, v9 in { "Left", "Right" } do
		local part = clone:FindFirstChild(v9 .. "Foot")

		if part and part:IsA("BasePart") then
			minValue = math.min(minValue, part.Position.Y - part.Size.Y / 2)
		end
	end

	local v9 = pelvis.Position.Y - minValue
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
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

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("AnimationConstraint") then
			descendant.IsKinematic = true
		end
	end

	clone.PrimaryPart = root
	clone:SetAttribute("BodyState", "Animated")

	local worn = {}

	if folder then
		local attributes = {}

		for _, v10 in { "Kit", "Glove", "Boot", "Skin" } do
			local attribute = folder:GetAttribute(v10 .. "Color")

			if typeof(attribute) == "Color3" then
				attributes[v10] = attribute
			end
		end

		local clubKit = folder:GetAttribute("ClubKit")

		if type(clubKit) == "string" then
			attributes.ClubKit = clubKit
		end

		pcall(MannequinRig.applyColors, clone, attributes)

		local head = folder:FindFirstChild("Head")
		local surfaceAppearance = head and head:FindFirstChildOfClass("SurfaceAppearance")
		local head2 = clone:FindFirstChild("Head")

		if surfaceAppearance and head2 then
			for _, surfaceAppearance2 in head2:GetChildren() do
				if surfaceAppearance2:IsA("SurfaceAppearance") then
					surfaceAppearance2:Destroy()
				end
			end

			local clone_2 = surfaceAppearance:Clone()
			clone_2.Parent = head2

			head2:SetAttribute("LockerExpression", head:GetAttribute("LockerExpression"))
			local v10 = BodyLook.of(head2)

			if v10 and head2:IsA("BasePart") then
				BodyLook.syncFace(v10, head2)
			end
		end

		for _, part in folder:GetDescendants() do
			local v10 = part.Name == "ClubArmband" or part.Name == "KitNumber"

			if
				not part:IsA("BasePart")
				or part.Parent ~= folder
				or not (part.Name:sub(1, 6) == "Locker" or v10)
				or part.Transparency >= 1
			then
				continue
			end

			local v11 = part:FindFirstChildOfClass("WeldConstraint") or part:FindFirstChildOfClass("Weld")

			if v11 then
				v11 = if v11.Part0 == part then v11.Part1 else v11.Part0
			end

			local part2 = v11 and clone:FindFirstChild(v11.Name)

			if not (v11 and part2 and part2:IsA("BasePart")) then
				continue
			end

			local success, result = pcall(function()
				return part:Clone()
			end)

			if not (success and result) then
				continue
			end

			looks(result)
			result.Parent = clone
			table.insert(worn, {
				part = result,
				on = part2,
				offset = v11.CFrame:ToObjectSpace(part.CFrame)
			})
		end
	end

	local rayParams = groundParams()
	root.CFrame = CFrame.new(standSpot(rayParams) + Vector3.new(0, v9, 0)) -- inferred equivalent call
	local success, result = pcall(MannequinAnimation.new, clone, {
		root = root,
		rayParams = rayParams
	})

	if success then
		result:resetFeet(false)

		root.Parent = nil

		result.lookTarget = root.CFrame * Vector3.new(0, 2.6, -40)
		return { model = clone, root = root, anim = result, worn = worn }
	end

	warn("[GoalPopup] " .. tostring(result))
	clone:Destroy()
	return nil
end

function GoalPopup.bodyOf(player)
	local character = player and player.Character

	if character then
		return (GoalPopup.bodyFrom(character))
	end

	return nil
end

local function smoothstep(value: number) -- 1 equivalent call inferred from this helper
	local v9 = math.clamp(value, 0, 1)
	return v9 * v9 * (3 - v9 * 2)
end

local function poseBody(data, value: number, p: number)
	local anim = data.anim
	local v9 = (math.clamp)(value, 1 / 240, 0.05)
	anim.time += v9
	local v10 = anim:_animate(v9)

	for k, v11 in GoalPopup.FOLDED do
		local v12 = v3[k]
		local v13

		if v12 then
			v13 = smoothstep((p - v12[1]) / (v12[2] - v12[1])) -- inferred equivalent call
		else
			v13 = p
		end

		if v13 > 0 then
			v10.q[k] = (v10.q[k] or CFrame.identity):Lerp(v11, v13)
		end
	end

	local skeleton = anim.skeleton
	local solve = skeleton:solve(v10)
	local v11 = CFrame.Angles(0, -GoalPopup.TURN, 0) * data.root.CFrame:Inverse()

	for k, v12 in solve do
		local part = skeleton.parts[k]

		if part then
			part.CFrame = v11 * v12
		end
	end

	BodyLook.follow(data.model)

	for _, v12 in data.worn do
		v12.part.CFrame = v12.on.CFrame * v12.offset
	end
end

local function drawBody(view, body)
	view:ClearAllChildren()

	for _ = 1, math.floor(GoalPopup.PREROLL * 60) do
		poseBody(body, 1 / 60, 0)
	end

	poseBody(body, 1 / 240, 1)
	local boundingBox, v9 = body.model:GetBoundingBox()
	poseBody(body, 1 / 240, 0)
	local minValue = 1e999
	local maxValue = -1e999

	for _, part in body.model:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		minValue = math.min(minValue, part.Position.Y - part.Size.Y / 2)
		maxValue = math.max(maxValue, part.Position.Y + part.Size.Y / 2)
	end

	local v10 = (maxValue - minValue) * 1.08
	local v11 = math.max(v9.X, v9.Z) * 1.08
	local v12 = not (view.AbsoluteSize.Y > 0) and 1 or view.AbsoluteSize.X / view.AbsoluteSize.Y

	local v13 = math.max(v10 / 2 / 0.23086819112556312, v11 / 2 / (0.23086819112556312 * v12))
	local vector3 = Vector3.new(boundingBox.Position.X, (minValue + maxValue) / 2, boundingBox.Position.Z)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 26
	camera.CFrame = CFrame.lookAt(vector3 - Vector3.new(0, 0, 1) * v13, vector3)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Ambient = Color3.fromRGB(165, 165, 165)
	view.LightColor = Color3.fromRGB(255, 255, 255)
	view.LightDirection = Vector3.new(-0.5, -1, 0.7)
	body.model.Parent = view
end

local function ballModel()
	local v9 = nil

	for _, part in CollectionService:GetTagged("SoccerBall") do
		if part:IsA("BasePart") then
			v9 = part
			break
		end
	end

	local v10 = v9 or workspace:FindFirstChild("Ball")

	if not v10 then
		return nil
	end

	local part = v10:FindFirstChild("BallMesh")

	if part then
		if not part:IsA("BasePart") then
			part = v10
		end
	else
		part = v10
	end

	local success, result = pcall(function()
		return part:Clone()
	end)

	if not (success and result and result:IsA("BasePart")) then
		return nil
	end

	for _, descendant in result:GetDescendants() do
		if
			descendant:IsA("SurfaceAppearance")
			or descendant:IsA("Decal")
			or descendant:IsA("Texture")
			or descendant:IsA("DataModelMesh")
		then
			continue
		end

		descendant:Destroy()
	end

	result.Anchored = true
	result.Transparency = 0
	result.CFrame = CFrame.new()
	return result
end

local function drawBall(ball)
	ball:ClearAllChildren()
	local v9 = ballModel()

	if not v9 then
		return nil
	end

	local v10 = math.max(v9.Size.X, v9.Size.Y, v9.Size.Z) / 2
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0, v10 / 0.2679491924311227 / 0.96), Vector3.new(0, 0, 0))
	camera.Parent = ball
	ball.CurrentCamera = camera
	ball.Ambient = Color3.fromRGB(150, 150, 150)
	ball.LightColor = Color3.fromRGB(255, 255, 255)
	ball.LightDirection = Vector3.new(0.6, -1, -0.8)
	v9.Parent = ball
	return v9
end

local function cardShown(instance) -- 4 equivalent calls inferred from this helper
	local playerCard = instance:FindFirstChild("PlayerCard")

	if playerCard and playerCard:IsA("GuiObject") and playerCard.Visible and playerCard:FindFirstChild("StatsCard") then
		return playerCard
	end

	return nil
end

local function placeCard(parent, p: number)
	local playerCard = parent:FindFirstChild("PlayerCard")

	if not (playerCard and playerCard:IsA("GuiObject") and playerCard.Visible) then
		return 0
	end

	local header = parent:FindFirstChild("Header")
	local v9 = not (header and header:IsA("GuiObject")) and 0.265
		or header.Position.X.Scale - header.AnchorPoint.X * header.Size.X.Scale - GoalPopup.CARD_MARGIN

	local uiAspectRatioConstraint = parent:FindFirstChildOfClass("UIAspectRatioConstraint")
	local v10

	if uiAspectRatioConstraint then
		v10 = uiAspectRatioConstraint.AspectRatio
	else
		v10 = not (parent.AbsoluteSize.Y > 0) and 2.6 or parent.AbsoluteSize.X / parent.AbsoluteSize.Y
	end

	local CARD_HEIGHT = GoalPopup.CARD_HEIGHT
	local pop = parent:FindFirstChild("Pop")

	if pop and pop:IsA("UIScale") then
		pop.Scale = 1
	end

	local layerCollector = parent:FindFirstAncestorWhichIsA("LayerCollector")

	if layerCollector and parent.AbsoluteSize.Y > 0 then
		CARD_HEIGHT = math.max(
			CARD_HEIGHT,
			GoalPopup.CARD_SCREEN * layerCollector.AbsoluteSize.Y / parent.AbsoluteSize.Y
		)
	end

	local v11 = CARD_HEIGHT * (150 / 239) / v10
	playerCard.Size = UDim2.fromScale(v11, CARD_HEIGHT)
	playerCard.Position = UDim2.fromScale(v9 - GoalPopup.CARD_GAP - v11 / 2, p / 2 - GoalPopup.CARD_RAISE)

	local cardStand = playerCard:GetAttribute("CardStand")

	if typeof(cardStand) == "UDim2" then
		playerCard.Position = cardStand
	end

	return (math.max(0, v9))
end

local function showCard(guiObject, player): boolean -- 1 equivalent call inferred from this helper
	local v9 = goalCardModules()
	local guiObject2 = guiObject:FindFirstChild("PlayerCard")
	local function hide() -- 2 equivalent calls inferred from this helper
		if v9 then
			pcall(v9.cardIn, GoalPopup.CARD_SLOT, nil)
		end

		if guiObject2 and guiObject2:IsA("GuiObject") then
			guiObject2.Visible = false
		end
	end

	if player and v9 then
		if not guiObject2 then
			local playerCard = Instance.new("Frame")
			playerCard.Name = "PlayerCard"
			playerCard.BackgroundTransparency = 1
			playerCard.BorderSizePixel = 0
			playerCard.AnchorPoint = Vector2.new(0.5, 0.5)
			playerCard.ZIndex = 2
			playerCard.Visible = false
			playerCard.Parent = guiObject
			guiObject2 = playerCard
		end

		local v10 = guiObject2
		v10.Visible = true
		v10:SetAttribute("CardStand", nil)
		local card = guiObject:FindFirstChild("Card")
		placeCard(guiObject, not (card and card:IsA("GuiObject")) and 1 or card.Size.Y.Scale)

		if
			pcall(v9.cardIn, GoalPopup.CARD_SLOT, v10, player, { quality = "full" })
			and v10:FindFirstChild("StatsCard")
		then
			return true
		end

		hide() -- inferred equivalent call
		return false
	end

	if guiObject2 then
		hide() -- inferred equivalent call
	end

	return false
end

local function fitCard(parent, flag: boolean)
	local card = parent:FindFirstChild("Card")

	if not card then
		card = Instance.new("Frame")
		card.Name = "Card"
		card.BackgroundColor3 = parent.BackgroundColor3
		card.BackgroundTransparency = parent.BackgroundTransparency
		card.BorderSizePixel = 0
		card.ZIndex = 0
		parent.BackgroundTransparency = 1
		card.Parent = parent
	end

	local scorer = parent:FindFirstChild("Scorer")
	local v9

	if flag or not (scorer and scorer:IsA("GuiObject")) then
		v9 = 1
	else
		local basePosition = scorer:GetAttribute("BasePosition")
		local v10

		if typeof(basePosition) == "UDim2" then
			v10 = basePosition.Y.Scale
		else
			v10 = scorer.Position.Y.Scale
		end

		v9 = math.min(1, v10 + scorer.Size.Y.Scale + GoalPopup.CARD_PAD)
	end

	local v10 = placeCard(parent, v9)

	card.Position = UDim2.fromScale(v10, 0)
	card.Size = UDim2.fromScale(1 - v10, v9)
	local head = parent:FindFirstChild("Head")

	if head and head:IsA("GuiObject") then
		head.Visible = cardShown(parent) == nil -- inferred equivalent call
		local v11 = head:GetAttribute("CardHome")

		if typeof(v11) ~= "UDim2" then
			v11 = head.Position
			head:SetAttribute("CardHome", v11)
		end

		head.Position = v11 - UDim2.fromScale(0, 1 - v9)
	end
end

local function shineOf(label)
	if not label:IsA("TextLabel") then
		return nil, nil
	end

	local shine = label:FindFirstChild("Shine")

	if not shine then
		shine = Instance.new("TextLabel")
		shine.Name = "Shine"
		shine.BackgroundTransparency = 1
		shine.BorderSizePixel = 0
		shine.Size = UDim2.fromScale(1, 1)
		shine.FontFace = label.FontFace
		shine.TextScaled = true
		shine.TextXAlignment = label.TextXAlignment
		shine.TextYAlignment = label.TextYAlignment
		shine.TextColor3 = Color3.new(1, 1, 1)
		shine.ZIndex = label.ZIndex + 1
		shine.Visible = false
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 20
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1)
		})

		uiGradient.Parent = shine
		shine.Parent = label
	end

	shine.Text = label.Text
	return shine, shine:FindFirstChildOfClass("UIGradient")
end

local function capTitle(label, p: number)
	for _, label2 in { label, label:FindFirstChild("Shine") } do
		if not (label2 and label2:IsA("TextLabel")) then
			continue
		end

		local ballRoom = label2:FindFirstChild("BallRoom")

		if not ballRoom then
			if p >= 100 then
				continue
			end

			ballRoom = Instance.new("UITextSizeConstraint")
			ballRoom.Name = "BallRoom"
			ballRoom.Parent = label2
		end

		if ballRoom:IsA("UITextSizeConstraint") then
			ballRoom.MaxTextSize = math.clamp((math.floor)(p), 1, 100)
		end
	end
end

local function setTitle(label, data)
	if not label:IsA("TextLabel") then
		return
	end

	local text = label:GetAttribute("BaseText")

	if type(text) ~= "string" then
		text = label.Text
		label:SetAttribute("BaseText", text)
	end

	if data.ownGoal then
		text = GoalPopup.OWN_GOAL_TEXT
	end

	label.Text = text
	capTitle(label, 100)
end

function GoalPopup.prepare(folder, data)
	fitCard(folder, data.assistName ~= nil)
	local label = folder:FindFirstChild("Title") and folder.Title:FindFirstChild("Label")

	if label then
		setTitle(label, data)
		shineOf(label)
	end

	if not folder:GetAttribute("GoalPopupWatched") then
		folder:SetAttribute("GoalPopupWatched", true)
		folder.Destroying:Connect(function()
			for k in v5 do
				if k == folder or k:IsDescendantOf(folder) then
					v5[k] = nil
				end
			end
		end)
	end

	local playerCard = folder:FindFirstChild("PlayerCard")
	local descendants = { folder }

	for _, descendant in folder:GetDescendants() do
		if not playerCard or descendant ~= playerCard and not descendant:IsDescendantOf(playerCard) then
			table.insert(descendants, descendant)
		end
	end

	for _, v9 in descendants do
		baseOf(folder, v9)
	end

	local aspect = 1
	local uiAspectRatioConstraint = folder:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		aspect = uiAspectRatioConstraint.AspectRatio
	elseif folder.AbsoluteSize.Y > 0 then
		aspect = folder.AbsoluteSize.X / folder.AbsoluteSize.Y
	end

	local v9

	if type(data.team) == "string" then
		v9 = clubSides()
	end

	local v10

	if v9 and v9.club(data.team) then
		v10 = v9.teamColor(data.team)
	end

	local colorSequence

	if v10 then
		if data.team == "Blue" then
			colorSequence = ColorSequence.new(v10, v10:Lerp(Color3.new(1, 1, 1), 0.5))
		else
			colorSequence = ColorSequence.new(v10:Lerp(Color3.new(1, 1, 1), 0.5), v10)
		end
	end

	for _, uiGradient in folder:GetDescendants() do
		if not (uiGradient:IsA("UIGradient") and uiGradient.Parent and uiGradient.Parent:GetAttribute("TeamGradient")) then
			continue
		end

		uiGradient.Color = colorSequence or v2[data.team or ""] or uiGradient.Color
	end

	local scorer = folder:FindFirstChild("Scorer")

	if scorer and scorer:IsA("TextLabel") then
		local v11

		if data.scorerName == nil and type(data.team) == "string" then
			v11 = clubSides()
		end

		local v12

		if v11 then
			v12 = v11.club(data.team)
		end

		if v12 and v11 then
			v11.fitName(scorer, data.team, string.upper(v12))
		else
			local v13 = clubSides()

			if v13 then
				v13.unfit(scorer)
			end

			local text

			if data.scorerName then
				text = data.scorerName:upper()
			else
				text = ((data.team or "") .. " TEAM"):upper()
			end

			scorer.Text = text
		end

		scorer.AutoLocalize = data.scorerName == nil and v12 == nil
	end

	local assist = folder:FindFirstChild("Assist")

	if assist and assist:IsA("TextLabel") then
		assist.RichText = true
		local nameColor = assist:GetAttribute("NameColor")
		assist.Text = not data.assistName and ""
			or string.format(
				"ASSISTED BY <font color=\"%s\">%s</font>",
				type(nameColor) ~= "string" and "#2BFFAC" or nameColor,
				escape(data.assistName:upper())
			)
	end

	local head = folder:FindFirstChild("Head")
	local view = head and head:FindFirstChild("View")

	if view and view:IsA("ViewportFrame") then
		if data.body then
			drawBody(view, data.body)
		else
			view:ClearAllChildren()
		end
	end

	local title = folder:FindFirstChild("Title")
	local label2 = title and title:FindFirstChild("Label")
	local ball = folder:FindFirstChild("Ball")
	local v11 = {
		frame = folder,
		data = data,
		objects = descendants,
		title = title,
		label = label2,
		ball = ball,
		ballPart = nil,
		titleLeft = 0,
		titleWidth = 1,
		textFrom = 0,
		textTo = 1,
		ballFrom = 0,
		ballTo = 1,
		ballRadius = 0.1,
		aspect = aspect,
		spin = CFrame.Angles(0.5, 0.3, 0),
		slides = {},
		hasAssist = data.assistName ~= nil,
		lastT = 0,
		ballW = 0.1,
		hasMinute = data.minute ~= nil,
		minuteAt = nil
	}

	if title and label2 then
		local size = title:GetAttribute("FullSize")

		if typeof(size) ~= "UDim2" then
			size = title.Size
			title:SetAttribute("FullSize", size)
		end

		local v12 = title:GetAttribute("FullPosition")

		if typeof(v12) ~= "UDim2" then
			v12 = title.Position
			title:SetAttribute("FullPosition", v12)
		end

		v11.titleWidth = size.X.Scale
		v11.titleLeft = v12.X.Scale - title.AnchorPoint.X * size.X.Scale
		title.AnchorPoint = Vector2.new(0, title.AnchorPoint.Y)
		title.Position = UDim2.new(v11.titleLeft, 0, v12.Y.Scale, v12.Y.Offset)
		title.Size = size
		title.ClipsDescendants = true
		label2.AnchorPoint = Vector2.zero
		label2.Position = UDim2.fromScale(0, 0)
		label2.Size = UDim2.fromScale(1, 1)
		local v13

		if label2:IsA("TextLabel") and label2.AbsoluteSize.X > 0 and label2.TextBounds.X > 0 then
			v13 = math.clamp(label2.TextBounds.X / label2.AbsoluteSize.X, 0.05, 1)

			local ball2 = folder:FindFirstChild("Ball")

			if
				ball2
				and ball2:IsA("GuiObject")
				and ball2:GetAttribute("RollTo") == nil
				and not ball2:GetAttribute("RollOff")
				and label2.TextXAlignment == Enum.TextXAlignment.Left
			then
				local v14 = 1 - GoalPopup.BALL_GAP
				local minute = folder:FindFirstChild("Minute")

				if data.minute ~= nil and minute and minute:IsA("GuiObject") then
					local v15 = minute.Position.Y.Scale - minute.AnchorPoint.Y * minute.Size.Y.Scale
					local v16 = ball2.Position.Y.Scale - ball2.AnchorPoint.Y * ball2.Size.Y.Scale

					if v16 < v15 + minute.Size.Y.Scale and v15 < v16 + ball2.Size.Y.Scale then
						v14 = math.min(
							v14,
							minute.Position.X.Scale - minute.AnchorPoint.X * minute.Size.X.Scale - GoalPopup.BALL_GAP
						)
					end
				end

				local v15 = (v14 - 1.2 * (ball2.Size.Y.Scale / aspect) - v11.titleLeft) / v11.titleWidth
				local y = label2.TextBounds.Y

				if v15 > 0.05 and v15 < v13 and y > 0 then
					local v16 = math.floor(y * v15 / v13)
					capTitle(label2, v16)
					v13 = v13 * v16 / y
				end
			end

			if label2.TextXAlignment == Enum.TextXAlignment.Center then
				v11.textFrom = (1 - v13) / 2
			elseif label2.TextXAlignment == Enum.TextXAlignment.Right then
				v11.textFrom = 1 - v13
			end
		else
			v13 = 1
		end

		v11.textTo = v11.textFrom + v13
	end

	if ball and ball:IsA("ViewportFrame") then
		v11.ballPart = drawBall(ball)
		local ballW = ball.Size.Y.Scale / aspect
		v11.ballRadius = ball.Size.Y.Scale / 2
		ball.AnchorPoint = Vector2.new(0.5, ball.AnchorPoint.Y)
		local v12 = v11.titleLeft + v11.titleWidth * v11.textFrom
		local v13 = v11.titleLeft + v11.titleWidth * v11.textTo
		v11.ballFrom = v12 - ballW * 0.35
		v11.ballTo = v13 + ballW * 0.7
		v11.ballW = ballW
		local rollTo = ball:GetAttribute("RollTo")

		if type(rollTo) == "number" then
			v11.ballTo = rollTo
		end

		if ball:GetAttribute("RollOff") then
			v11.ballTo = math.max(v13 + ballW * 2.5, v11.titleLeft + v11.titleWidth + ballW * 0.5)
			v11.fadeFrom = v13 + ballW * 0.4
		end
	end

	for _, childName in { "Scorer", "Assist" } do
		local guiObject = folder:FindFirstChild(childName)

		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		local pos = guiObject:GetAttribute("BasePosition")

		if typeof(pos) ~= "UDim2" then
			pos = guiObject.Position
			guiObject:SetAttribute("BasePosition", pos)
		end

		v11.slides[childName] = { obj = guiObject, pos = pos }
	end

	local minute = folder:FindFirstChild("Minute")

	if minute and minute:IsA("GuiObject") then
		local v12 = minute:IsA("TextLabel") and minute or minute:FindFirstChildWhichIsA("TextLabel", true)

		if v12 then
			v12.Text = not data.minute and "" or string.format("%d'", data.minute)
		end

		minute.Visible = data.minute ~= nil

		if ball and minute.AbsoluteSize.Y > 0 then
			local y = minute.AbsolutePosition.Y
			local v13 = minute.AbsolutePosition.Y + minute.AbsoluteSize.Y
			local y2 = ball.AbsolutePosition.Y
			local v14 = ball.AbsolutePosition.Y + ball.AbsoluteSize.Y
			local v15 = minute.Position.X.Scale + (0.5 - minute.AnchorPoint.X) * minute.Size.X.Scale

			if y2 < v13 and y < v14 and v15 < v11.ballTo then
				v11.minuteAt = v15 - minute.Size.X.Scale * 0.3
			end
		end
	end

	GoalPopup.pose(v11, 0)
	return v11
end

function GoalPopup:pose(lastT: number)
	local frame = self.frame

	local v9 = clamp01(lastT / GoalPopup.POP) -- inferred equivalent call
	local v10 = clamp01((lastT - GoalPopup.OUT_AT) / GoalPopup.OUT_TIME) -- inferred equivalent call
	local v11 = clamp01(v9 * 3) * (1 - quadIn(v10)) -- inferred equivalent call
	local pop = frame:FindFirstChild("Pop")

	if not (pop and pop:IsA("UIScale")) then
		pop = Instance.new("UIScale")
		pop.Name = "Pop"
		pop.Parent = frame
	end

	pop.Scale = (backOut(v9) * 0.45 + 0.55) * (1 - quadIn(v10) * 0.12) -- inferred equivalent call

	local v12 = clamp01((lastT - GoalPopup.HEAD_IN) / GoalPopup.HEAD_TIME) -- inferred equivalent call
	local v13 = clamp01((lastT - GoalPopup.ROLL_IN) / GoalPopup.ROLL_TIME) -- inferred equivalent call
	local v14 = GoalPopup.ROLL_IN + GoalPopup.ROLL_TIME
	local v15 = clamp01((lastT - v14 + 0.12) / GoalPopup.NAME_TIME) -- inferred equivalent call
	local v16 = clamp01((lastT - v14 + 0.12 - GoalPopup.ASSIST_GAP) / GoalPopup.NAME_TIME) -- inferred equivalent call
	local v17 = self.ballFrom + (self.ballTo - self.ballFrom) * cubicOut(v13) -- inferred equivalent call

	local v18 = clamp01((lastT - (GoalPopup.OUT_AT - GoalPopup.BACK_TIME)) / GoalPopup.BACK_TIME) -- inferred equivalent call

	if v18 > 0 then
		local v19 = v18 * v18 * (3 - v18 * 2)
		v17 = self.ballTo + (self.ballFrom - self.ballTo) * v19
	end

	local v19 = {
		Head = clamp01(v12 * 2.5), -- inferred equivalent call
		Scorer = cubicOut(v15), -- inferred equivalent call
		Assist = not self.hasAssist and 0 or cubicOut(v16), -- inferred equivalent call
		Minute = 0,
		Ball = 0
	}
	local minute2

	if self.hasMinute then
		if self.minuteAt then
			minute2 = clamp01((v17 - self.minuteAt) / self.ballW) -- inferred equivalent call
		else
			minute2 = cubicOut(v15) -- inferred equivalent call
		end
	else
		minute2 = 0
	end

	v19.Minute = minute2
	v19.Ball = clamp01((lastT - GoalPopup.ROLL_IN) / 0.08) * (not self.fadeFrom and 1 or 1 - clamp01((v17 - self.fadeFrom) / (self.ballTo - self.fadeFrom))) -- inferred equivalent call

	for _, object in self.objects do
		local v20 = v5[object]

		if v20 then
			fade(object, v20, v11 * (not v20.group and 1 or v19[v20.group]))
		end
	end

	local head = frame:FindFirstChild("Head")

	if head and head:IsA("GuiObject") then
		local pop2 = head:FindFirstChild("Pop")

		if not (pop2 and pop2:IsA("UIScale")) then
			pop2 = Instance.new("UIScale")
			pop2.Name = "Pop"
			pop2.Parent = head
		end

		pop2.Scale = backOut(v12) -- inferred equivalent call
	end

	local parent = cardShown(frame) -- inferred equivalent call

	if parent then
		local pop2 = parent:FindFirstChild("Pop")

		if not (pop2 and pop2:IsA("UIScale")) then
			pop2 = Instance.new("UIScale")
			pop2.Name = "Pop"
			pop2.Parent = parent
		end

		pop2.Scale = math.max(0, backOut(v12)) * (1 - quadIn(v10)) -- inferred equivalent call
	end

	local minute = frame:FindFirstChild("Minute")

	if minute and minute:IsA("GuiObject") then
		local pop2 = minute:FindFirstChild("Pop")

		if not (pop2 and pop2:IsA("UIScale")) then
			pop2 = Instance.new("UIScale")
			pop2.Name = "Pop"
			pop2.Parent = minute
		end

		pop2.Scale = backOut(v19.Minute) * 0.4 + 0.6 -- inferred equivalent call
	end

	if self.data.body then
		poseBody(self.data.body, lastT - self.lastT, clamp01((lastT - GoalPopup.FOLD_IN) / GoalPopup.FOLD_TIME)) -- inferred equivalent call
	end

	self.lastT = lastT

	for k, slide in self.slides do
		local v20 = if k == "Scorer" then v15 else v16
		slide.obj.Position = slide.pos + UDim2.fromScale(0, (1 - cubicOut(v20)) * 0.06) -- inferred equivalent call
	end

	local ball = self.ball

	if ball then
		ball.Position = UDim2.new(v17, 0, ball.Position.Y.Scale, ball.Position.Y.Offset)

		if self.ballPart then
			local v20 = (v17 - self.ballFrom) * self.aspect / self.ballRadius
			self.ballPart.CFrame = CFrame.Angles(0, 0, -v20) * self.spin
		end
	end

	local title = self.title
	local label = self.label

	if title and label then
		local v20 = math.max(clamp01((v17 - self.titleLeft) / self.titleWidth), 0.001) -- inferred equivalent call
		local v21 = v13 >= 1 and v18 <= 0 and 1 or v20

		local fullSize = title:GetAttribute("FullSize")
		title.Size = UDim2.new(self.titleWidth * v21, 0, fullSize.Y.Scale, fullSize.Y.Offset)
		label.Size = UDim2.fromScale(1 / v21, 1)
		local v22 = clamp01((lastT - v14) / GoalPopup.PUNCH_TIME) -- inferred equivalent call
		local punch = title:FindFirstChild("Punch")

		if not (punch and punch:IsA("UIScale")) then
			punch = Instance.new("UIScale")
			punch.Name = "Punch"
			punch.Parent = title
		end

		punch.Scale = lastT < v14 and 1 or (1 - cubicOut(v22)) * 0.14 + 1 -- inferred equivalent call
		local v23, v24 = shineOf(label)

		if v23 and v24 then
			local v25 = (lastT - v14 - GoalPopup.SHINE_DELAY) / GoalPopup.SHINE_TIME
			v23.Visible = v25 > 0 and v25 < 1
			v24.Offset = Vector2.new(-1 + 2 * (v25 * v25 * (3 - 2 * v25)), 0)
		end
	end
end

function GoalPopup.total()
	return GoalPopup.OUT_AT + GoalPopup.OUT_TIME
end

GoalPopup.BOARD_GAP = 0.015

local function boardBottom(parent)
	local scoreboard = parent:FindFirstChild("Scoreboard")

	if not (scoreboard and scoreboard:IsA("ScreenGui") and scoreboard.Enabled) then
		return nil
	end

	local v9 = nil

	for _, guiObject in scoreboard:GetDescendants() do
		if not (guiObject:IsA("GuiObject") and guiObject.Visible) then
			continue
		end

		local parent2 = guiObject.Parent
		local flag = true

		while parent2 and parent2 ~= scoreboard do
			if parent2:IsA("GuiObject") and not parent2.Visible then
				flag = false
				break
			end

			parent2 = parent2.Parent
		end

		if not flag then
			continue
		end

		local v10 = scoreboard.AbsolutePosition.Y + guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
		v9 = math.max(v9 or v10, v10)
	end

	return v9
end

local function boardPieces(parent)
	local result = {}
	local scoreboard = parent:FindFirstChild("Scoreboard")

	if not (scoreboard and scoreboard:IsA("ScreenGui") and scoreboard.Enabled) then
		return result
	end

	for _, guiObject in scoreboard:GetDescendants() do
		if not (guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.X > 0) then
			continue
		end

		local parent2 = guiObject.Parent
		local flag = true

		while parent2 and parent2 ~= scoreboard do
			if parent2:IsA("GuiObject") and not parent2.Visible then
				flag = false
				break
			end

			parent2 = parent2.Parent
		end

		if flag then
			table.insert(result, {
				x0 = guiObject.AbsolutePosition.X,
				x1 = guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X,
				bottom = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
			})
		end
	end

	return result
end

local function standCard(folder, data, instance, p: number)
	local x = folder.AbsoluteSize.X
	local y = folder.AbsoluteSize.Y
	local x2 = instance.AbsoluteSize.X
	local y2 = instance.AbsoluteSize.Y

	if x <= 0 or y <= 0 or x2 <= 0 or y2 <= 0 then
		return
	end

	local y3 = data.AbsoluteSize.Y
	local v9 = GoalPopup.BOARD_GAP * y3
	local y4 = data.AbsolutePosition.Y
	local v10 = instance.AbsolutePosition.X + x2
	local v11 = p - GoalPopup.CARD_ABOVE * y3
	local v12 = boardPieces(data.Parent)

	for _, v13 in v12 do
		if not (v11 < v13.bottom + v9 and v13.x0 < v10) then
			continue
		end

		local x1 = v13.x1

		if v10 - x2 < x1 and v13.x0 > v10 - x2 * GoalPopup.CARD_NUDGE then
			v10 = v13.x0 - v9
		end
	end

	for _, v13 in v12 do
		if not (v13.x0 < v10) then
			continue
		end

		local x1 = v13.x1

		if v10 - x2 < x1 then
			v11 = math.max(v11, v13.bottom + v9)
		end
	end

	local v13 = math.max(v11, y4 + v9)
	local udim = UDim2.fromScale(
		(v10 - x2 / 2 - folder.AbsolutePosition.X) / x,
		(v13 + y2 / 2 - folder.AbsolutePosition.Y) / y
	)

	instance:SetAttribute("CardStand", udim)
	instance.Position = udim
end

local function clearBoard(folder, gameUI)
	local position = folder:GetAttribute("HomePosition")

	if typeof(position) ~= "UDim2" then
		position = folder.Position
		folder:SetAttribute("HomePosition", position)
	end

	folder.Position = position
	local playerCard2 = cardShown(folder) -- inferred equivalent call
	local playerCard = folder:FindFirstChild("PlayerCard")
	local v9 = 0

	if playerCard2 then
		local pop = playerCard2:FindFirstChild("Pop")

		if pop and pop:IsA("UIScale") then
			pop.Scale = 1
		end

		local pop2 = folder:FindFirstChild("Pop")

		if pop2 and pop2:IsA("UIScale") then
			pop2.Scale = 1
		end

		local v10 = playerCard2.Position.X.Scale - playerCard2.AnchorPoint.X * playerCard2.Size.X.Scale

		if v10 < 0 then
			v9 = math.floor(-v10 / 2 * folder.AbsoluteSize.X + 0.5)
		end
	end

	local v10 = boardBottom(gameUI.Parent)

	if not (v10 or playerCard2) then
		folder.Position = position + UDim2.fromOffset(v9, 0)
		return
	end

	for _, uiScale in folder:GetDescendants() do
		if not (uiScale:IsA("UIScale") and (not playerCard or uiScale.Parent == playerCard or not uiScale:IsDescendantOf(playerCard))) then
			continue
		end

		uiScale.Scale = 1
	end

	local minY = 1e999

	for _, guiObject in folder:GetDescendants() do
		if not (guiObject:IsA("GuiObject") and guiObject.Parent == folder and guiObject ~= playerCard and (not playerCard2 or guiObject.Name ~= "Head")) then
			continue
		end

		minY = math.min(minY, guiObject.AbsolutePosition.Y)
	end

	local v11 = math.min(minY, folder.AbsolutePosition.Y)
	local v12 = gameUI.AbsolutePosition.Y + v11
	local v13 = not v10 and 0 or v10 + GoalPopup.BOARD_GAP * gameUI.AbsoluteSize.Y - v12
	local v14 = not (v13 > 0) and 0 or math.ceil(v13)
	folder.Position = position + UDim2.fromOffset(v9, v14)

	if playerCard2 then
		standCard(folder, gameUI, playerCard2, v11 + v14)
	end
end

function GoalPopup:play(p: string?, flag: boolean?)
	local gameUI = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("GameUI")
	local guiObject = gameUI and gameUI:FindFirstChild(p or GoalPopup.STYLE)

	if not (guiObject and guiObject:IsA("GuiObject")) then
		return
	end

	if v6 then
		if v6.conn then
			v6.conn:Disconnect()
		end

		v6.frame.Visible = false
	end

	guiObject.Visible = true
	fitCard(guiObject, self.assistName ~= nil)

	if not showCard(guiObject, self.player) and self.player and not self.body then
		self.body = GoalPopup.bodyOf(self.player)
	end

	fitCard(guiObject, self.assistName ~= nil)
	clearBoard(guiObject, gameUI)
	local v9 = GoalPopup.prepare(guiObject, self)
	local lastTime = os.clock()
	local v10 = { frame = guiObject, conn = nil }
	v6 = v10
	v10.conn = RunService.RenderStepped:Connect(function()
		local v11 = os.clock() - lastTime

		if not (GoalPopup.total() <= v11 or flag and v7()) then
			GoalPopup.pose(v9, v11)
			return
		end

		if v10.conn then
			v10.conn:Disconnect()
		end

		guiObject.Visible = false

		for _, object in v9.objects do
			local v12 = v5[object]

			if v12 then
				fade(object, v12, 1)
			end
		end

		if v6 == v10 then
			v6 = nil

			if cardShown(guiObject) then -- inferred equivalent call
				showCard(guiObject) -- inferred equivalent call
				local head = guiObject:FindFirstChild("Head")

				if head and head:IsA("GuiObject") then
					head.Visible = true
				end
			end
		end
	end)
end

local function playerById(value) -- 3 equivalent calls inferred from this helper
	if type(value) == "number" and value ~= 0 then
		return Players:GetPlayerByUserId(value)
	end

	return nil
end

function GoalPopup.OnStart()
	local lobby = script.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.isIn) == "function" then
			v7 = result.isIn
		end
	end

	task.spawn(function()
		while true do
			if GoalPopup.cardOn() then
				warmCards(nil)
			end

			task.wait(GoalPopup.WARM_EVERY)
		end
	end)
	ReplicatedStorage:WaitForChild("GoalPopup").OnClientEvent:Connect(function(data)
		if type(data) ~= "table" or Players.LocalPlayer:GetAttribute("InTutorial") or v7() then
			return
		end

		local v9 = playerById(data.scorer) -- inferred equivalent call
		local v10 = playerById(data.assist) -- inferred equivalent call
		local v11

		if v9 then
			v11 = v9.DisplayName
		elseif type(data.scorerName) == "string" then
			v11 = data.scorerName
		end

		local v12

		if not v11 then
			v12 = playerById(data.ownGoal) -- inferred equivalent call
		end

		local v13

		if not v11 then
			if v12 then
				v13 = v12.DisplayName
			elseif type(data.ownGoalName) == "string" and data.ownGoalName ~= "" then
				v13 = data.ownGoalName
			end
		end

		local player = v9 or v12
		local v14

		if player == nil then
			v14 = false
		else
			v14 = GoalPopup.cardOn()
		end

		if v14 then
			warmCards(player)
		end

		local v15 = {
			team = 0,
			scorerName = 0,
			ownGoal = 0,
			assistName = 0,
			minute = 0,
			body = 0,
			player = 0
		}
		local team

		if type(data.team) == "string" then
			team = data.team
		end

		v15.team = team
		v15.scorerName = v11 or v13
		v15.ownGoal = v13 ~= nil
		local assistName

		if v10 then
			assistName = v10.DisplayName
		elseif type(data.assistName) == "string" then
			assistName = data.assistName
		end

		v15.assistName = assistName
		local minute

		if type(data.minute) == "number" then
			minute = data.minute
		end

		v15.minute = minute
		local body

		if not v14 then
			body = GoalPopup.bodyOf(player)
		end

		v15.body = body

		if not v14 then
			player = nil
		end

		v15.player = player
		local style

		if type(data.style) == "string" then
			style = data.style
		else
			style = nil
		end

		task.delay(GoalPopup.DELAY, function()
			if not v7() then
				GoalPopup.play(v15, style, true)
			elseif v15.body then
				v15.body.model:Destroy()
			end
		end)
	end)
end

return GoalPopup