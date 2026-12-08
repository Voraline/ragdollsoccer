local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Locker = require((Game:WaitForChild("Locker")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local Emotes = require((Game:WaitForChild("Emotes")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))

local LocalPlayer = Players.LocalPlayer

local PackOpening = {}

local v = {
	Common = { color = Color3.fromHex("a8b0ba"), rank = 1 },
	Rare = { color = Color3.fromHex("1e80ff"), rank = 2 },
	Epic = { color = Color3.fromHex("a840ff"), rank = 3 },
	Legendary = { color = Color3.fromHex("ffb81c"), rank = 4 },
	Mythic = { color = Color3.fromHex("ff2640"), rank = 5 },
	Iconic = {
		color = Color3.fromRGB(16, 16, 19),
		rank = 6,
		light = Color3.fromRGB(240, 243, 255),
		text = Color3.fromRGB(255, 255, 255)
	}
}

local function lightOf(p) -- 3 equivalent calls inferred from this helper
	return p.light or p.color
end

local color = Color3.fromRGB(30, 30, 34)
local Metal = Enum.Material.Metal

local v2 = { 0.09, 0.12, 0.24 }

local color2 = Color3.fromRGB(16, 16, 19)
local color3 = Color3.fromRGB(236, 239, 246)

local v3 = {
	Accessory = { design = "Echo", rarity = "Epic" },
	Emote = { design = "PitchEmote", rarity = "Rare" },
	Hair = { design = "VelocityHair", rarity = "Mythic" },
	Face = { design = "Smiley", rarity = "Mint" },
	Daily = { design = "Daily", rarity = "SkyGold" },
	Match = { design = "Match", rarity = "Turf" },
	Regular = { design = "Volley", rarity = "Regular" },
	Premium = { design = "Crest", rarity = "Premium" },
	Iconic = { design = "Eclipse", rarity = "Iconic" }
}

local v4 = { Regular = true, Premium = true, Iconic = true }

local v5 = {
	Hat = "HAT",
	Face = "FACE ACCESSORY",
	Hair = "HAIRSTYLE",
	Emote = "EMOTE",
	Expression = "FACE",
	Coins = "COINS",
	Card = "PLAYER CARD"
}

local v6 = { id = 97800827560601, volume = 0.375 }

local v7 = {
	id = 1848358941,
	volume = 0.4,
	from = 0.85,
	fadeIn = 0.1,
	fadeOut = 0.4,
	limit = 5
}

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color4 = Color3.fromRGB(23, 21, 18)
local color5 = Color3.fromRGB(255, 249, 235)
local color6 = Color3.fromRGB(43, 255, 172)
local color7 = Color3.fromHex("fff0d2")

local v8 = {
	Player = true,
	Info = true,
	NameBar = true,
	Totals = true,
	Tier = true,
	Fx = true,
	Shine = true
}

local _ = { eye = Vector3.new(0, 4.9, 11.5), at = Vector3.new(0, 4.6, 0), fov = 40 }
local _ = { eye = Vector3.new(0, 5.6, 17), at = Vector3.new(0, 5.4, 0), fov = 45 }

local v9 = {
	Ambient = Color3.fromRGB(70, 66, 62),
	OutdoorAmbient = Color3.fromRGB(70, 66, 62),
	Brightness = 0,
	EnvironmentDiffuseScale = 0,
	EnvironmentSpecularScale = 0.25,
	ExposureCompensation = 0
}

local v10 = {
	{
		name = "Key",
		at = Vector3.new(-4, 9.5, 8),
		aim = Vector3.new(0, 4.6, 0),
		brightness = 1.6,
		range = 18,
		angle = 50,
		color = Color3.fromRGB(255, 244, 228)
	},
	{
		name = "Fill",
		at = Vector3.new(5, 4, 9.5),
		aim = Vector3.new(0, 4.6, 0),
		brightness = 0.75,
		range = 16,
		angle = 60,
		color = Color3.fromRGB(235, 240, 255)
	},
	{
		name = "Rim",
		at = Vector3.new(0, 10, -4.5),
		aim = Vector3.new(0, 4.8, 0),
		brightness = 1.4,
		range = 14,
		angle = 60,
		color = Color3.fromRGB(225, 235, 255)
	}
}

local flag = false
local v11 = nil
local v12 = nil
local v13 = nil
local count = 0
local v14 = nil

local function master()
	if v14 == nil then
		v14 = false
		local soundController = script.Parent:FindFirstChild("SoundController")
		local config = soundController and soundController:FindFirstChild("Config")

		if config and config:IsA("ModuleScript") then
			local success, result = pcall(require, config)

			if success and type(result) == "table" then
				v14 = result
			end
		end
	end

	local masterVolume = v14 and v14.MasterVolume
	return if type(masterVolume) == "number" then masterVolume else 1
end

local function jingle()
	if v12 and v12.Parent then
		return v12
	end

	local packReveal = Instance.new("Sound")
	packReveal.Name = "PackReveal"
	packReveal.SoundId = "rbxassetid://" .. 97800827560601
	packReveal.Volume = 0.375
	packReveal.Parent = SoundService
	v12 = packReveal
	return packReveal
end

local function playReveal()
	local volume = 0.375 * master()

	if volume <= 0 then
		return
	end

	local packReveal

	if v12 and v12.Parent then
		packReveal = v12
	else
		packReveal = Instance.new("Sound")
		packReveal.Name = "PackReveal"
		packReveal.SoundId = "rbxassetid://" .. v6.id
		packReveal.Volume = v6.volume
		packReveal.Parent = SoundService
		v12 = packReveal
	end

	packReveal.Volume = volume
	SoundService:PlayLocalSound(packReveal)
end

local function ease(value: number, p, p2) -- 18 equivalent calls inferred from this helper
	return TweenService:GetValue(math.clamp(value, 0, 1), p, p2 or Enum.EasingDirection.Out)
end

local function lerp(p: number, p2: number, p3: number) -- 5 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local function animate(p: number, fn)
	local lastTime = os.clock()

	while true do
		local v15 = not (p > 0) and 1 or math.min((os.clock() - lastTime) / p, 1)
		fn(v15)

		if v15 >= 1 then
			break
		end

		RunService.RenderStepped:Wait()
	end
end

local function spawnAnimate(fadeOut: number, fn) -- 6 equivalent calls inferred from this helper
	task.spawn(animate, fadeOut, fn)
end

local function drum()
	if v13 and v13.Parent then
		return v13
	end

	local packDrumroll = Instance.new("Sound")
	packDrumroll.Name = "PackDrumroll"
	packDrumroll.SoundId = "rbxassetid://" .. 1848358941
	packDrumroll.Volume = 0
	packDrumroll.Parent = SoundService
	v13 = packDrumroll
	return packDrumroll
end

local function stopDrumroll()
	local v15 = v13

	if not (v15 and v15.IsPlaying) then
		return
	end

	count += 1
	local v16 = count
	local volume = v15.Volume
	local function fn(p)
		if v16 == count then
			v15.Volume = volume * (1 - p)

			if p >= 1 then
				v15:Stop()
			end
		end
	end

	spawnAnimate(0.4, fn) -- inferred equivalent call
end

local function startDrumroll()
	local v15 = 0.4 * master()

	if v15 <= 0 then
		return
	end

	local packDrumroll

	if v13 and v13.Parent then
		packDrumroll = v13
	else
		packDrumroll = Instance.new("Sound")
		packDrumroll.Name = "PackDrumroll"
		packDrumroll.SoundId = "rbxassetid://" .. v7.id
		packDrumroll.Volume = 0
		packDrumroll.Parent = SoundService
		v13 = packDrumroll
	end

	count += 1
	local v16 = count
	packDrumroll.Volume = 0
	packDrumroll.TimePosition = 0.85
	packDrumroll:Play()
	local function fn(p)
		if v16 == count then
			packDrumroll.Volume = v15 * p
		end
	end

	spawnAnimate(0.1, fn) -- inferred equivalent call
	task.delay(5, function()
		local v17 = v16 == count and v13

		if v17 then
			if not v17.IsPlaying then
				return
			end

			count += 1
			local v18 = count
			local volume = v17.Volume
			local fadeOut = v7.fadeOut
			local function fn2(p)
				if v18 == count then
					v17.Volume = volume * (1 - p)

					if p >= 1 then
						v17:Stop()
					end
				end
			end

			spawnAnimate(fadeOut, fn2) -- inferred equivalent call
		end
	end)
end

local function newPart(name: string, size: Vector3, parent) -- 8 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Parent = parent
	return part
end

local function nice(name: string) -- 1 equivalent call inferred from this helper
	return (string.upper((string.gsub(name, "(%l)(%u)", "%1 %2"))))
end

local function cardModules()
	local function get(instance, childName: string)
		local moduleScript = instance:FindFirstChild(childName)

		if not (moduleScript and moduleScript:IsA("ModuleScript")) then
			return nil
		end

		local success, result = pcall(require, moduleScript)
		return if success then result else nil
	end

	local cardSkins = Game:FindFirstChild("CardSkins")
	local result

	if cardSkins and cardSkins:IsA("ModuleScript") then
		local success
		success, result = pcall(require, cardSkins)

		if not success then
			result = nil
		end
	end

	local cardSkins2 = script.Parent:FindFirstChild("CardSkins")

	if not (cardSkins2 and cardSkins2:IsA("ModuleScript")) then
		return result, nil
	end

	local success, result2 = pcall(require, cardSkins2)

	if success then
		return result, result2
	end

	return result, nil
end

local function itemName(data)
	if data.kind == "Card" then
		local function get(instance, childName: string)
			local moduleScript = instance:FindFirstChild(childName)

			if not (moduleScript and moduleScript:IsA("ModuleScript")) then
				return nil
			end

			local success, result = pcall(require, moduleScript)
			return if success then result else nil
		end

		local cardSkins = Game:FindFirstChild("CardSkins")
		local result

		if cardSkins and cardSkins:IsA("ModuleScript") then
			local success
			success, result = pcall(require, cardSkins)

			if not success then
				result = nil
			end
		end

		local cardSkins2 = script.Parent:FindFirstChild("CardSkins")

		if cardSkins2 and cardSkins2:IsA("ModuleScript") then
			local _, _ = pcall(require, cardSkins2)
		end

		local v15

		if result then
			v15 = result.get((tostring(data.name)))
		end

		if v15 then
			return v15.name
		end
	elseif data.kind == "Emote" then
		local success, result = pcall(Emotes.label, data.name)

		if success and type(result) == "string" and result ~= "" then
			return string.upper(result)
		end
	elseif data.kind == "Expression" then
		local face = Locker.face(data.name)
		local displayName = face and face:GetAttribute("DisplayName")

		if type(displayName) == "string" then
			return string.upper(displayName)
		end
	elseif data.kind == "Coins" then
		local coins = tostring((math.floor(tonumber(data.coins or data.name) or 0)))
		local v15 = string.reverse((string.gsub(string.reverse(coins), "(%d%d%d)", "%1,")))
		return "+" .. string.gsub(v15, "^,", "")
	end

	return nice(tostring(data.name)) -- inferred equivalent call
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

local function promptWord(): string
	if usingGamepad() then
		return "PRESS A"
	end

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "TAP"
	end

	return "CLICK"
end

local function bodyColors()
	local character = LocalPlayer.Character
	local attributes = {}

	for _, v15 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v15 .. "Color")

		if typeof(attribute) == "Color3" then
			attributes[v15] = attribute
		end
	end

	return attributes
end

local function buildItem(kind: string, name: string)
	if kind == "Coins" then
		local Shared2 = ReplicatedStorage:FindFirstChild("Shared")
		local dailyPack = Shared2 and Shared2:FindFirstChild("Game") and Shared2.Game:FindFirstChild("DailyPack")
		local success, result = pcall(function()
			if dailyPack and dailyPack:IsA("ModuleScript") then
				local module = require(dailyPack)
				return (module.coinPile(tonumber(name) or 0))
			end

			return nil
		end)

		if not success or typeof(result) ~= "Instance" or not result:IsA("Model") then
			return nil, 1
		end

		local _, v15 = result:GetBoundingBox()
		local v16 = 4.06 / math.max(v15.X, v15.Y, v15.Z, 0.1)
		result:ScaleTo(v16)
		return result, v16
	else
		local mannequin = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin")
		local head = mannequin:FindFirstChild("Head")
		local v15 = kind == "Expression"

		if not (head and head:IsA("BasePart")) then
			return nil, 1
		end

		local v16

		if v15 then
			v16 = Locker.face(name)
		else
			v16 = Locker.item(kind, name)
		end

		if not v16 then
			return nil, 1
		end

		local packItem = Instance.new("Model")
		packItem.Name = "PackItem"
		local clone = head:Clone()

		for _, child in clone:GetChildren() do
			if child:IsA("Constraint") or child:IsA("JointInstance") then
				child:Destroy()
			end
		end

		clone.CFrame = (mannequin:GetPivot():Inverse() * head.CFrame).Rotation
		clone.Anchored = true
		local skin

		if kind == "Hair" or v15 then
			skin = bodyColors().Skin
		end

		if skin then
			clone.Color = skin
		end

		clone.Parent = packItem
		local v17 = {}
		v17[kind] = name
		Locker.dress(packItem, v17)

		if kind == "Hair" or v15 then
			BodyLook.fitHead(clone)
		else
			clone:Destroy()
		end

		for _, descendant in packItem:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
			elseif descendant:IsA("WeldConstraint") then
				descendant:Destroy()
			end
		end

		if not packItem:FindFirstChildWhichIsA("BasePart", true) then
			packItem:Destroy()
			return nil, 1
		end

		local boundingBox, v18 = packItem:GetBoundingBox()
		packItem.WorldPivot = CFrame.new(boundingBox.Position)
		local v19 = 2.9 / math.max(v18.X, v18.Y, v18.Z, 0.1)
		packItem:ScaleTo(v19)
		return packItem, v19
	end
end

local function cardArt(p, p2: string): boolean
	local function get(instance, childName: string)
		local moduleScript = instance:FindFirstChild(childName)

		if not (moduleScript and moduleScript:IsA("ModuleScript")) then
			return nil
		end

		local success, result = pcall(require, moduleScript)
		return if success then result else nil
	end

	local cardSkins = Game:FindFirstChild("CardSkins")

	if cardSkins and cardSkins:IsA("ModuleScript") then
		local _, _ = pcall(require, cardSkins)
	end

	local cardSkins2 = script.Parent:FindFirstChild("CardSkins")
	local result

	if cardSkins2 and cardSkins2:IsA("ModuleScript") then
		local success
		success, result = pcall(require, cardSkins2)

		if not success then
			result = nil
		end
	end

	local v15

	if result then
		v15 = result.card(p2)
	end

	if not v15 then
		return false
	end

	for _, child in v15:GetChildren() do
		if v8[child.Name] then
			child:Destroy()
		end
	end

	result.fit(v15, p)
	return true
end

local function buildCard(name: string)
	local function get(instance, childName: string)
		local moduleScript = instance:FindFirstChild(childName)

		if not (moduleScript and moduleScript:IsA("ModuleScript")) then
			return nil
		end

		local success, result = pcall(require, moduleScript)
		return if success then result else nil
	end

	local cardSkins = Game:FindFirstChild("CardSkins")
	local result

	if cardSkins and cardSkins:IsA("ModuleScript") then
		local success
		success, result = pcall(require, cardSkins)

		if not success then
			result = nil
		end
	end

	local cardSkins2 = script.Parent:FindFirstChild("CardSkins")
	local result2

	if cardSkins2 and cardSkins2:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, cardSkins2)

		if not success then
			result2 = nil
		end
	end

	if not (result and result2 and result.get(name)) then
		return nil
	end

	local packItem = Instance.new("Model")
	packItem.Name = "PackItem"
	local parent = newPart("Card", Vector3.new(2.133891, 3.4, 0.05), packItem) -- inferred equivalent call
	parent.CFrame = CFrame.new()

	for _, name2 in { "Front", "Back" } do
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Name = name2
		surfaceGui.Face = Enum.NormalId[name2]
		surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		surfaceGui.CanvasSize = Vector2.new(600, 956)
		surfaceGui.LightInfluence = 0
		surfaceGui.ClipsDescendants = true
		surfaceGui.Enabled = false
		surfaceGui.Parent = parent
		local holder = Instance.new("Frame")
		holder.Name = "Holder"
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromScale(1, 1)
		holder.Parent = surfaceGui
		cardArt(holder, name)
	end

	packItem.WorldPivot = CFrame.new(0, 0.4, 0)
	return packItem
end

local function cardShow(instance, enabled: boolean)
	local card = instance and instance:FindFirstChild("Card")

	if not card then
		return
	end

	for _, surfaceGui in card:GetChildren() do
		if surfaceGui:IsA("SurfaceGui") then
			surfaceGui.Enabled = enabled
		end
	end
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
	local packPerformer = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin"):Clone()
	packPerformer.Name = "PackPerformer"
	local pelvis = packPerformer:FindFirstChild("Pelvis")
	local rotation = packPerformer:GetPivot().Rotation
	local minValue = 1e999

	for _, v15 in { "Left", "Right" } do
		local child = packPerformer:FindFirstChild(v15 .. "Foot")
		minValue = math.min(minValue, child.Position.Y - child.Size.Y / 2)
	end

	local v15 = pelvis.Position.Y - minValue
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.new(pelvis.Position) * rotation
	root.Parent = packPerformer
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

	for _, descendant in packPerformer:GetDescendants() do
		if descendant:IsA("BasePart") and descendant ~= root then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("AnimationConstraint") then
			descendant.IsKinematic = true
		end
	end

	packPerformer.PrimaryPart = root
	packPerformer:SetAttribute("BodyState", "Animated")
	packPerformer:SetAttribute("PelvisHeight", v15)
	MannequinRig.applyColors(packPerformer, bodyColors())
	return packPerformer, root, v15, p
end

local function label(parent, name: string, position: UDim2, size: UDim2, textColor: Color3, zIndex: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.Position = position
	textLabel.Size = size
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	textLabel.TextScaled = true
	textLabel.TextColor3 = textColor
	textLabel.Text = ""
	textLabel.ZIndex = zIndex
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color4
	uiStroke.Thickness = 2.5
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

local function shade(packOpening, flag2: boolean)
	local frame = Instance.new("Frame")
	frame.Name = flag2 and "TopShade" or "BottomShade"
	frame.AnchorPoint = Vector2.new(0.5, flag2 and 0 or 1)
	frame.Position = UDim2.fromScale(0.5, flag2 and 0 or 1)
	frame.Size = UDim2.fromScale(1, 0.34)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BorderSizePixel = 0
	frame.ZIndex = 2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = flag2 and 90 or -90
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1)
	})

	uiGradient.Parent = frame
	frame.Parent = packOpening
	return frame
end

local function plain(parent, name: string, position: UDim2, size: UDim2, textColor: Color3, zIndex: number) -- 4 equivalent calls inferred from this helper
	local parent2 = label(parent, name, position, size, textColor, zIndex)
	local uiStroke = parent2:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke:Destroy()
	end

	return parent2
end

local function emoteThumb(view, name: string)
	local emotes = script.Parent:FindFirstChild("Emotes")
	local thumbs = emotes and emotes:FindFirstChild("Thumbs")

	if thumbs and thumbs:IsA("ModuleScript") then
		pcall(function()
			local module = require(thumbs)
			module.show(view, name)
		end)
	end
end

local function card(gui, data, instance, layoutOrder: number, p: number)
	local v15 = v[data.rarity] or v.Common

	local v16 = data.rarity == "Iconic"
	local v17 = if v16 then color5 else color4
	local frame = Instance.new("Frame")
	frame.Name = "Card" .. layoutOrder
	frame.LayoutOrder = layoutOrder
	frame.Size = UDim2.fromScale(math.min(0.18, 0.92 / p), 1)
	local backgroundColor = if v16 then color2 else color5
	frame.BackgroundColor3 = backgroundColor
	frame.BorderSizePixel = 0
	frame.ZIndex = 6
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 0.68
	uiAspectRatioConstraint.Parent = frame
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Size = UDim2.fromScale(1, 0.035)
	local backgroundColor2 = if v16 then color3 else v15.color
	bar.BackgroundColor3 = backgroundColor2
	bar.BorderSizePixel = 0
	bar.ZIndex = 7
	bar.Parent = frame
	local preview = Instance.new("Frame")
	preview.Name = "Preview"
	preview.Position = UDim2.fromScale(0.06, 0.075)
	preview.Size = UDim2.fromScale(0.88, 0.6)
	preview.BackgroundColor3 = color4
	preview.BorderSizePixel = 0
	preview.ClipsDescendants = true
	preview.ZIndex = 7
	preview.Parent = frame
	local glow = Instance.new("Frame")
	glow.Name = "Glow"
	glow.Size = UDim2.fromScale(1, 1)
	glow.BackgroundColor3 = lightOf(v15) -- inferred equivalent call
	glow.BorderSizePixel = 0
	glow.ZIndex = 7
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.6)
	})

	uiGradient.Parent = glow
	glow.Parent = preview

	if v16 then
		local rim = Instance.new("UIStroke")
		rim.Name = "Rim"
		rim.Color = color3
		rim.Thickness = 1.5
		rim.Transparency = 0.2
		rim.Parent = preview
		local sheen = Instance.new("Frame")
		sheen.Name = "Sheen"
		sheen.Size = UDim2.fromScale(1, 1)
		sheen.BackgroundColor3 = color3
		sheen.BorderSizePixel = 0
		sheen.ZIndex = 7
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 35
		uiGradient2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 1),
			NumberSequenceKeypoint.new(0.36, 0.84),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.46, 0.9),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 1)
		})

		uiGradient2.Parent = sheen
		sheen.Parent = preview
	end

	local view = Instance.new("ViewportFrame")
	view.Name = "View"
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(150, 150, 155)
	view.LightColor = Color3.fromRGB(255, 248, 235)
	view.LightDirection = Vector3.new(-0.5, -1, -0.8)
	view.ZIndex = 8
	view.Parent = preview

	if data.kind == "Card" then
		cardArt(view, tostring(data.name))
	elseif instance then
		local clone = instance:Clone()

		clone:PivotTo(CFrame.Angles(0, 3.141592653589793 + (data.kind == "Expression" and 0.15 or 0.45), 0))
		clone.Parent = view
		local camera = Instance.new("Camera")
		camera.FieldOfView = 30

		camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.35, 6.7102275), Vector3.new(0, 0, 0))
		camera.Parent = view
		view.CurrentCamera = camera
	elseif data.kind == "Emote" then
		emoteThumb(view, data.name)
	end

	local v18 = plain(frame, "ItemName", UDim2.fromScale(0.5, 0.735), UDim2.fromScale(0.88, 0.085), v17, 7) -- inferred equivalent call
	v18.Text = itemName(data)
	local rarity = Instance.new("Frame")
	rarity.Name = "Rarity"
	rarity.Position = UDim2.fromScale(0.06, 0.79)
	rarity.Size = UDim2.fromScale(0.88, 0.1)
	rarity.BackgroundColor3 = color7
	rarity.BorderSizePixel = 0
	rarity.ZIndex = 7
	rarity.Parent = frame
	local bar2 = Instance.new("Frame")
	bar2.Name = "Bar"
	bar2.Size = UDim2.fromScale(1, 0.12)
	bar2.BackgroundColor3 = v15.color
	bar2.BorderSizePixel = 0
	bar2.ZIndex = 8
	bar2.Parent = rarity
	local v19 = plain(rarity, "Name", UDim2.fromScale(0.5, 0.56), UDim2.fromScale(0.84, 0.6), color4, 8) -- inferred equivalent call
	v19.Text = string.upper((tostring(data.rarity)))

	if data.duplicate then
		local v20 = plain(frame, "Note", UDim2.fromScale(0.5, 0.945), UDim2.fromScale(0.86, 0.05), v17, 7) -- inferred equivalent call
		v20.Text = ("DUPLICATE +%d COINS"):format(tonumber(data.refund) or 0)
	end

	frame.Parent = gui.summary
	return frame
end

local function buildGui()
	local packOpening = Instance.new("ScreenGui")
	packOpening.Name = "PackOpening"
	packOpening.IgnoreGuiInset = true
	packOpening.ScreenInsets = Enum.ScreenInsets.None
	packOpening.ResetOnSpawn = false
	packOpening.DisplayOrder = 60
	packOpening.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	packOpening.Enabled = true

	local gui = { gui = packOpening }

	local safe = Instance.new("Frame")
	safe.Name = "Safe"
	safe.BackgroundTransparency = 1
	safe.Size = UDim2.fromScale(1, 1)
	safe.ZIndex = 6
	safe.Parent = packOpening
	local packOpeningSafeArea = Instance.new("ScreenGui")
	packOpeningSafeArea.Name = "PackOpeningSafeArea"
	packOpeningSafeArea.IgnoreGuiInset = true
	packOpeningSafeArea.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	packOpeningSafeArea.ResetOnSpawn = false
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Size = UDim2.fromScale(1, 1)
	area.Parent = packOpeningSafeArea
	local function fit()
		local absoluteSize = packOpening.AbsoluteSize

		if absoluteSize.X < 1 or absoluteSize.Y < 1 then
			return
		end

		local v15 = area.AbsolutePosition - packOpening.AbsolutePosition
		local absoluteSize2 = area.AbsoluteSize
		safe.Position = UDim2.fromScale(v15.X / absoluteSize.X, v15.Y / absoluteSize.Y)
		safe.Size = UDim2.fromScale(absoluteSize2.X / absoluteSize.X, absoluteSize2.Y / absoluteSize.Y)
	end
	area:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	area:GetPropertyChangedSignal("AbsolutePosition"):Connect(fit)
	packOpening:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	packOpening.AncestryChanged:Connect(function()
		packOpeningSafeArea.Parent = packOpening.Parent
		task.defer(fit)
	end)
	packOpening.Destroying:Connect(function()
		packOpeningSafeArea:Destroy()
	end)
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.Size = UDim2.fromScale(1, 1)
	tap.BackgroundTransparency = 1
	tap.Text = ""
	tap.AutoButtonColor = false
	tap.Selectable = false
	tap.ZIndex = 1
	tap.Parent = packOpening
	gui.tap = tap
	gui.topShade = shade(packOpening, true)
	gui.bottomShade = shade(packOpening, false)

	local banner = Instance.new("CanvasGroup")
	banner.Name = "Banner"
	banner.Size = UDim2.fromScale(1, 1)
	banner.BackgroundTransparency = 1
	banner.GroupTransparency = 1
	banner.ZIndex = 5
	banner.Parent = packOpening
	gui.banner = banner
	gui.rarity = label(banner, "Rarity", UDim2.fromScale(0.5, 0.075), UDim2.fromScale(0.5, 0.06), color5, 5)
	gui.name = label(banner, "ItemName", UDim2.fromScale(0.5, 0.155), UDim2.fromScale(0.8, 0.1), color5, 5)
	gui.kind = label(banner, "Kind", UDim2.fromScale(0.5, 0.228), UDim2.fromScale(0.5, 0.036), color5, 5)
	gui.kind.TextTransparency = 0.2
	gui.note = label(banner, "Note", UDim2.fromScale(0.5, 0.815), UDim2.fromScale(0.7, 0.048), color6, 5)

	gui.prompt = label(packOpening, "Prompt", UDim2.fromScale(0.5, 0.905), UDim2.fromScale(0.5, 0.042), color5, 6)
	gui.counter = label(safe, "Counter", UDim2.fromScale(0.955, 0.06), UDim2.fromScale(0.14, 0.045), color5, 6)
	gui.counter.AnchorPoint = Vector2.new(1, 0.5)
	gui.counter.TextXAlignment = Enum.TextXAlignment.Right

	local skip = Instance.new("TextButton")
	skip.Name = "Skip"
	skip.AnchorPoint = Vector2.new(1, 0.5)
	skip.Position = UDim2.fromScale(0.955, 0.905)
	skip.Size = UDim2.fromScale(0.09, 0.06)
	skip.BackgroundColor3 = color5
	skip.BorderSizePixel = 0
	skip.Text = ""
	skip.AutoButtonColor = false
	skip.Visible = false
	skip.ZIndex = 7
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Position = UDim2.fromScale(0.0114, 0.0313)
	fill.Size = UDim2.fromScale(0.977, 0.9375)
	fill.BackgroundColor3 = color6
	fill.BorderSizePixel = 0
	fill.ZIndex = 7
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.918, 0.933, 0.925))
	uiGradient.Parent = fill
	fill.Parent = skip
	local v15 = plain(fill, "Label", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.8, 0.6), color4, 8) -- inferred equivalent call
	v15.Text = "SKIP"
	skip.Parent = safe
	gui.skip = skip

	local summary = Instance.new("Frame")
	summary.Name = "Summary"
	summary.AnchorPoint = Vector2.new(0.5, 0.5)
	summary.Position = UDim2.fromScale(0.5, 0.52)
	summary.Size = UDim2.fromScale(0.92, 0.5)
	summary.BackgroundTransparency = 1
	summary.Visible = false
	summary.ZIndex = 6
	summary.Parent = packOpening
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0.012, 0)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = summary
	gui.summary = summary

	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.ZIndex = 20
	flash.Parent = packOpening
	gui.flash = flash

	local fade = Instance.new("Frame")
	fade.Name = "Fade"
	fade.Size = UDim2.fromScale(1, 1)
	fade.BackgroundColor3 = Color3.new(0, 0, 0)
	fade.BackgroundTransparency = 1
	fade.BorderSizePixel = 0
	fade.ZIndex = 30
	fade.Parent = packOpening
	gui.fade = fade
	return gui
end

local function viewFrame()
	local lobby = workspace:FindFirstChild("Lobby")
	local room = lobby and lobby:FindFirstChild("Room") or workspace:FindFirstChild("Room")
	local lockerZone = lobby and lobby:FindFirstChild("lockerZone")

	if not (room and room:IsA("Model")) then
		return nil
	end

	local pivot = room:GetPivot()

	if not (lockerZone and lockerZone:IsA("PVInstance")) then
		return pivot
	end

	local v15 = (lockerZone:GetPivot().Position - pivot.Position) * Vector3.new(1, 0, 1)

	if v15.Magnitude < 0.001 then
		return pivot
	end

	local v16 = pivot.Position - v15.Unit * 4
	return CFrame.lookAt(v16, v16 - v15)
end

local v15 = nil
local function packLook(design, rarity)
	if v15 == nil then
		local shop = Game:FindFirstChild("Shop")
		local success, result

		if shop and shop:IsA("ModuleScript") then
			success, result = pcall(require, shop)
		else
			success = false
		end

		if not success or type(result) ~= "table" or not result.packLook then
			result = false
		end

		v15 = result
	end

	if v15 then
		return v15.packLook(design, rarity)
	end

	local packAssets = ReplicatedStorage:FindFirstChild("PackAssets")
	local skins = packAssets and packAssets:FindFirstChild("Skins")
	local child = skins and skins:FindFirstChild((tostring(design)))
	return child and child:FindFirstChild((tostring(rarity)))
end

local function packModel(pack: string, skin)
	local packAssets = ReplicatedStorage:FindFirstChild("PackAssets")
	local pack2 = packAssets and packAssets:FindFirstChild("Pack")

	if not (pack2 and pack2:IsA("Model")) then
		return nil
	end

	local v16 = v3[pack] or v3.Accessory
	local design = type(skin) == "table" and (skin.design or skin[1]) or v16.design
	local rarity = type(skin) == "table" and (skin.rarity or skin[2]) or v16.rarity
	local v17 = packLook(design, rarity) or packLook(v16.design, v16.rarity)
	local openingPack = pack2:Clone()
	openingPack.Name = "OpeningPack"

	if v17 then
		for _, childName in { "Body", "Top" } do
			local child = openingPack:FindFirstChild(childName)

			if not child then
				continue
			end

			local surfaceAppearance = child:FindFirstChildOfClass("SurfaceAppearance")

			if surfaceAppearance then
				surfaceAppearance:Destroy()
			end

			local clone = v17:Clone()
			clone.Parent = child
		end
	end

	for _, part in openingPack:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end

	openingPack:ScaleTo(1.2)
	local v18 = {}

	for _, attributeName in { "A", "B", "Base", "Ink" } do
		local v19 = v17 and v17:GetAttribute(attributeName)

		if typeof(v19) ~= "Color3" then
			v19 = Color3.fromRGB(170, 70, 255)
		end

		v18[attributeName] = v19
	end

	openingPack:SetAttribute("GlowA", v18.A)
	openingPack:SetAttribute("GlowB", v18.B)
	openingPack:SetAttribute("GlowBase", v18.Base)
	return openingPack
end

local function emitter(parent, items) -- 4 equivalent calls inferred from this helper
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.LightEmission = 1
	particleEmitter.Rate = 0
	particleEmitter.Enabled = true

	for k, item in items do
		particleEmitter[k] = item
	end

	particleEmitter.Parent = parent
	return particleEmitter
end

local function run(data)
	local v16 = {}

	for _, v17 in type(data.results) == "table" and data.results or {} do
		if not (type(v17) == "table" and type(v17.name) == "string") then
			continue
		end

		table.insert(v16, v17)
	end

	if #v16 == 0 then
		return
	end

	local best = v.Common

	for _, v17 in v16 do
		local v18 = v[v17.rarity]

		if v18 and v18.rank > best.rank then
			best = v18
		end
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local v17 = {}
	local gui = buildGui()
	gui.gui.Parent = playerGui
	local currentCamera = workspace.CurrentCamera

	animate(0.35, function(value)
		gui.fade.BackgroundTransparency = 1 - ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In) -- inferred equivalent call
	end)

	local success, result = pcall(function()
		local cframe = viewFrame()

		if not cframe then
			warn("[PackOpening] no Room in Workspace.Lobby: the pack opens in the sky")
			cframe = CFrame.new(currentCamera.CFrame.Position + Vector3.new(0, 400, 0))
		end

		local packOpeningScene = Instance.new("Folder")
		packOpeningScene.Name = "PackOpeningScene"
		table.insert(v17, function()
			packOpeningScene:Destroy()
		end)

		for _, screenGui in playerGui:GetChildren() do
			if not (screenGui:IsA("ScreenGui") and screenGui ~= gui.gui and screenGui.Enabled) then
				continue
			end

			screenGui.Enabled = false
			table.insert(v17, function()
				screenGui.Enabled = true
			end)
		end

		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

		if playerScripts then
			for _, inputContext in playerScripts:GetDescendants() do
				if not (inputContext:IsA("InputContext") and inputContext.Enabled) then
					continue
				end

				inputContext.Enabled = false
				table.insert(v17, function()
					if inputContext.Parent then
						inputContext.Enabled = true
					end
				end)
			end
		end

		if GameCamera.isLocked() then
			GameCamera.setLocked(false)
			table.insert(v17, function()
				if not GameCamera.isLocked() then
					GameCamera.setLocked(true)
				end
			end)
		end

		GuiService.SelectedObject = nil
		local v18 = {}

		for k, v19 in v9 do
			v18[k] = Lighting[k]
			Lighting[k] = v19
		end

		table.insert(v17, function()
			for k, v19 in v18 do
				Lighting[k] = v19
			end
		end)

		for _, child in Lighting:GetChildren() do
			if not ((child:IsA("DepthOfFieldEffect") or child:IsA("SunRaysEffect")) and child.Enabled) then
				continue
			end

			child.Enabled = false
			table.insert(v17, function()
				if child.Parent then
					child.Enabled = true
				end
			end)
		end

		local lobby = workspace:FindFirstChild("Lobby")
		local lockerZone = lobby and lobby:FindFirstChild("lockerZone")

		if lockerZone then
			for _, billboardGui in lockerZone:GetDescendants() do
				if not (billboardGui:IsA("BillboardGui") and billboardGui.Enabled) then
					continue
				end

				billboardGui.Enabled = false
				table.insert(v17, function()
					billboardGui.Enabled = true
				end)
			end
		end

		local fieldOfView = currentCamera.FieldOfView
		table.insert(v17, function()
			currentCamera.FieldOfView = fieldOfView
		end)

		local folder = packModel(tostring(data.pack), data.skin)
		assert(folder, "no ReplicatedStorage.PackAssets.Pack")
		local glowA = folder:GetAttribute("GlowA")
		local glowB = folder:GetAttribute("GlowB")
		local glowBase = folder:GetAttribute("GlowBase")
		folder:PivotTo(cframe * CFrame.new(0, 4.45, 0) * CFrame.Angles(0, 3.141592653589793, 0))
		folder.Parent = packOpeningScene
		local body = folder:FindFirstChild("Body")
		local opening = body:FindFirstChild("Opening")
		local itemStart = body:FindFirstChild("ItemStart")
		local v19 = {}
		local brightnessesByName = {}

		for _, v20 in v10 do
			local parent = newPart("Lamp" .. v20.name, Vector3.new(0.2, 0.2, 0.2), packOpeningScene) -- inferred equivalent call
			parent.CFrame = CFrame.lookAt(cframe * v20.at, cframe * v20.aim)
			local spotLight = Instance.new("SpotLight")
			spotLight.Face = Enum.NormalId.Front
			local brightness = v20.brightness
			local range = v20.range
			local angle = v20.angle
			local color8 = v20.color
			spotLight.Brightness = brightness
			spotLight.Range = range
			spotLight.Angle = angle
			spotLight.Color = color8
			spotLight.Shadows = false
			spotLight.Parent = parent
			v19[v20.name] = spotLight
			brightnessesByName[v20.name] = v20.brightness
		end

		local iconicCoat = Instance.new("Model")
		iconicCoat.Name = "IconicCoat"
		local v20 = {}

		for _, part in folder:GetDescendants() do
			if not (part:IsA("BasePart") and part.Transparency < 0.99) then
				continue
			end

			local clone = part:Clone()
			clone:ClearAllChildren()
			clone.Name = part.Name .. "Coat"
			clone.Material = Metal
			clone.Color = color
			clone.Reflectance = 0.06
			clone.Transparency = 1
			clone.CastShadow = false

			if clone:IsA("MeshPart") then
				pcall(function()
					clone.TextureID = ""
				end)
			end

			clone.Size = part.Size * 1.012
			clone.Parent = iconicCoat
			table.insert(v20, { part = part, coat = clone, hidden = false })
		end

		local highlight = Instance.new("Highlight")
		highlight.Adornee = iconicCoat
		highlight.FillTransparency = 1
		highlight.OutlineColor = color3
		highlight.OutlineTransparency = 1
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Enabled = false
		highlight.Parent = iconicCoat
		iconicCoat.Parent = packOpeningScene
		local parent = newPart("Glow", Vector3.new(0.2, 0.2, 0.2), packOpeningScene) -- inferred equivalent call
		local pointLight = Instance.new("PointLight")
		pointLight.Color = glowA
		pointLight.Brightness = 1.2
		pointLight.Range = 12
		pointLight.Shadows = false
		pointLight.Parent = parent
		local parent2 = newPart("Aura", Vector3.new(3.8, 5.4, 1.4), packOpeningScene) -- inferred equivalent call
		local auraFx = emitter(parent2, { -- inferred equivalent call
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			Rate = 7,
			Lifetime = NumberRange.new(0.9, 1.8),
			Speed = NumberRange.new(0.2, 0.8),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.3, 0.32),
				NumberSequenceKeypoint.new(1, 0)
			}),
			Color = ColorSequence.new(Color3.new(1, 1, 1), glowA),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-90, 90)
		})
		local parent3 = newPart("Burst", Vector3.new(0.6, 0.2, 0.3), packOpeningScene) -- inferred equivalent call
		local particleEmitter = emitter(parent3, { -- inferred equivalent call
			EmissionDirection = Enum.NormalId.Top,
			SpreadAngle = Vector2.new(65, 65),
			Lifetime = NumberRange.new(0.7, 1.5),
			Speed = NumberRange.new(12, 28),
			Drag = 2.6,
			Acceleration = Vector3.new(0, -26, 0),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) }),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-200, 200)
		})

		local particleEmitter2 = emitter(parent3, { -- inferred equivalent call
			EmissionDirection = Enum.NormalId.Top,
			SpreadAngle = Vector2.new(25, 25),
			Lifetime = NumberRange.new(0.35, 0.6),
			Speed = NumberRange.new(2, 6),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.2),
				NumberSequenceKeypoint.new(0.2, 3.2),
				NumberSequenceKeypoint.new(1, 0)
			}),
			Transparency = NumberSequence.new(0.2, 1),
			Color = ColorSequence.new(Color3.new(1, 1, 1))
		})
		local parent4 = newPart("Halo", Vector3.new(0.2, 0.2, 0.2), packOpeningScene) -- inferred equivalent call
		local pointLight2 = Instance.new("PointLight")
		pointLight2.Brightness = 0
		pointLight2.Range = 12
		pointLight2.Shadows = false
		pointLight2.Parent = parent4
		local particleEmitter3 = emitter(parent4, { -- inferred equivalent call
			LockedToPart = true,
			Lifetime = NumberRange.new(1.2, 1.6),
			Speed = NumberRange.new(0, 0),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5), NumberSequenceKeypoint.new(1, 4.5) }),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 0.82),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-30, 30)
		})
		local flag2 = false
		local v21 = {}

		for _, v22 in v16 do
			if v22.kind == "Emote" then
				flag2 = true
			end
		end

		local v22, root, v23, v24

		if flag2 then
			local success, result = pcall(function()
				return Net:Invoke(Locker.LOAD)
			end)

			if success then
				local success2, result2 = pcall(Locker.clean, result)

				if success2 then
					v21 = result2
				end
			end

			v22, root, v23 = buildPerformer(v21)

			root.CFrame = cframe * CFrame.new(Vector3.new(0, -60, 0) + Vector3.new(0, v23, 0))
			v22.Parent = packOpeningScene
			Locker.dress(v22, v21)
			holdWorn(v22)
			v24 = MannequinAnimation.new(v22, { root = root })
			table.insert(v17, function()
				if v24 then
					v24:destroy()
				end
			end)
		else
			v24 = nil
			v22 = nil
			root = nil
			v23 = 0
		end

		local models = {}
		local v25 = {}

		for k, v26 in v16 do
			if v26.kind == "Card" then
				local card2 = buildCard(tostring(v26.name))

				if card2 then
					card2:PivotTo(cframe * CFrame.new(Vector3.new(0, -60, 0)))
					card2.Parent = packOpeningScene
					models[k] = card2
					v25[k] = 1
				end
			elseif v26.kind ~= "Emote" then
				local item, v27 = buildItem(tostring(v26.kind), v26.name)

				if item then
					item:PivotTo(cframe * CFrame.new(Vector3.new(0, -60, 0)))
					item.Parent = packOpeningScene
					models[k] = item
					v25[k] = v27
				end
			end
		end

		packOpeningScene.Parent = workspace
		task.spawn(function()
			pcall(function()
				local v26 = { folder }

				for _, v27 in models do
					table.insert(v26, v27)
				end

				ContentProvider:PreloadAsync(v26)
			end)
		end)

		local v26 = {
			t = 0,
			idle = 1,
			packY = 4.45,
			push = 0,
			shake = 0,
			lean = 0,
			glow = 1.2,
			glowColor = glowA,
			dark = 0,
			dim = 0,
			darkShown = 0,
			cut = 0,
			lampShown = 1,
			camShake = 0,
			view = 0,
			viewGoal = 0,
			item = nil,
			itemScale = 1,
			itemGrow = 1,
			itemY = 5.35,
			itemX = 0,
			itemSpin = 0,
			spinSpeed = 0.9,
			itemFace = false,
			faceTurn = 0,
			showPerformer = false,
			emote = nil,
			emoteAt = 0,
			prompt = false,
			promptAt = 0,
			waiting = false,
			skip = false
		}

		if v24 then
			local skeleton = MannequinAnimation.Skeleton
			function v24.poseHook(object, p, data2, _: number)
				local emote = v26.emote
				local success, result = pcall(Emotes.track, emote)

				if not emote or not success or type(result) ~= "table" then
					return p
				end

				local v27 = os.clock() - v26.emoteAt

				if result.duration + 0.8 <= v27 then
					v26.emoteAt = os.clock()
					v27 = 0
				end

				local v28 = math.clamp(v27, 0, result.duration)
				local anchor = Emotes.anchorOf(
					Vector3.new(data2.pos.X, data2.groundY, data2.pos.Z),
					Emotes.yawOf(data2.rootCF)
				)

				if result.travel then
					local sample = Emotes.sample(result, v28)
					anchor *= CFrame.new(-sample.X, 0, -sample.Z)
				end

				local lerped = Emotes.pose(object.skeleton, result, v28, anchor)

				local v29 = math.clamp(math.min(v27 / 0.35, 1 - (v27 - result.duration) / 0.35), 0, 1)

				if v29 < 1 then
					lerped = skeleton.lerp(p, lerped, v29 * v29 * (3 - v29 * 2), data2.rootCF)
				end

				local underGround = object:_underGround(lerped, data2.groundY)

				if underGround > 0 then
					lerped.pelvis += Vector3.new(0, underGround, 0)
				end

				return lerped
			end
		end

		local bindableEvent = Instance.new("BindableEvent")
		table.insert(v17, function()
			bindableEvent:Destroy()
		end)
		local v27 = 0
		local function onTap() -- 3 equivalent calls inferred from this helper
			if v26.waiting then
				local now = os.clock()

				if v27 <= now then
					v26.waiting = false
					bindableEvent:Fire()
				end
			end
		end
		gui.tap.Activated:Connect(onTap)
		v11 = onTap
		table.insert(v17, function()
			v11 = nil
		end)
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			local keyCode = input.KeyCode

			if
				keyCode == Enum.KeyCode.ButtonA
				or keyCode == Enum.KeyCode.Space
				or keyCode == Enum.KeyCode.Return
				or keyCode == Enum.KeyCode.ButtonR2
			then
				onTap() -- inferred equivalent call
			elseif keyCode == Enum.KeyCode.ButtonY and gui.skip.Visible then
				v26.skip = true
				onTap() -- inferred equivalent call
			end
		end)
		table.insert(v17, function()
			inputBeganConnection:Disconnect()
		end)
		gui.skip.Activated:Connect(function()
			v26.skip = true
			gui.skip.Visible = false
			onTap() -- inferred equivalent call
		end)
		local function waitTap(p: string)
			gui.prompt.Text = (usingGamepad() and "PRESS A" or UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "TAP" or "CLICK") .. " " .. p
			v26.prompt = true
			v26.promptAt = os.clock()
			v27 = os.clock() + 0.3
			v26.waiting = true
			bindableEvent.Event:Wait()
			v26.prompt = false
		end

		local top = folder:FindFirstChild("Top")
		local topInner = folder:FindFirstChild("TopInner")
		local lookTarget = cframe * Vector3.new(0, 4.9, 11.5)
		local random = Random.new()
		local function frame(p: number)
			v26.t += p
			local t = v26.t

			local v28 = math.sin(t * 2 * 3.141592653589793 / 3.2) * 0.2 * v26.idle
			local v29 = math.sin(t * 2 * 3.141592653589793 / 5.6) * 0.15707963267948966 * v26.idle
			local v30 = math.sin(t * 2 * 3.141592653589793 / 7.672) * 0.05235987755982989 * v26.idle
			local v31 = math.noise(t * 31, 0.5) * 2 * v26.shake
			local v32 = math.noise(0.5, t * 29) * 2 * v26.shake
			local v46 = math.noise(t * 27, 7.3) * 2 * v26.shake * 0.5
			local cframe2 = cframe * CFrame.new(v31, v26.packY + v28 + v32, v26.push) * CFrame.Angles(v30 + v26.lean, 3.141592653589793 + v29, v46)
			folder:PivotTo(cframe2)
			parent2.CFrame = cframe2
			parent.CFrame = cframe * CFrame.new(0, v26.packY + 0.4, -1.8)
			pointLight.Brightness = v26.glow * (1 - v26.cut)
			pointLight.Color = v26.glowColor

			if v26.dark > 0 or v26.darkShown > 0 then
				v26.darkShown = v26.dark
				local hidden = v26.dark >= 1

				for _, v49 in v20 do
					local v50 = v26.dark * (1 - v49.part.Transparency)
					v49.coat.Transparency = 1 - v50

					if v50 > 0 then
						v49.coat.CFrame = v49.part.CFrame
					end

					if v49.hidden == hidden then
						continue
					end

					v49.hidden = hidden
					v49.part.LocalTransparencyModifier = hidden and 1 or 0
				end

				highlight.Enabled = v26.dark > 0
				highlight.OutlineTransparency = 1 - 0.55 * v26.dark
			end

			local lampShown = (1 - 0.6 * v26.dim) * (1 - 0.94 * v26.cut)

			if lampShown ~= v26.lampShown then
				v26.lampShown = lampShown

				for k, v49 in v19 do
					v49.Brightness = brightnessesByName[k] * lampShown
				end
			end

			parent3.CFrame = CFrame.new(opening.WorldPosition) * cframe2.Rotation

			if v26.item then
				local v49

				if v26.itemFace then
					v49 = v26.faceTurn + math.sin(t * 2 * 3.141592653589793 / 4.4) * 0.24434609527920614
				else
					v49 = v26.itemSpin
				end

				local v50 = cframe * CFrame.new(v26.itemX, v26.itemY + math.sin(t * 1.9) * 0.08, 0.3) * CFrame.Angles(0.17453292519943295, 0, 0) * CFrame.Angles(0, 3.141592653589793 + v49, 0)
				v26.itemSpin += v26.spinSpeed * p
				local v52 = v26.itemScale * math.max(v26.itemGrow, 0.02)
				local item = v26.item

				if math.abs(item:GetScale() - v52) > 0.001 then
					item:ScaleTo(v52)
				end

				item:PivotTo(v50)
			end

			if v22 and root and v24 then
				local v49

				if v26.showPerformer then
					v49 = Vector3.new(0, v23, 0)
				else
					v49 = Vector3.new(0, -60, 0) + Vector3.new(0, v23, 0)
				end

				root.CFrame = cframe * CFrame.new(v49) * CFrame.Angles(0, 3.141592653589793, 0)

				if v26.showPerformer then
					v24.lookTarget = lookTarget
					v24:step(p)
				end
			end

			local v49 = cframe * Vector3.new(v26.itemX, v26.itemY, 0.3)
			local head

			if v26.showPerformer and v22 then
				head = v22:FindFirstChild("Head")
			end

			if head and head:IsA("BasePart") then
				local magnitude = (v49 - head.Position).Magnitude

				if magnitude < 2.6 then
					local v50 = 1 - magnitude / 2.6
					local lerped = (v49 - head.Position):Lerp(cframe.LookVector * 2.6, v50 * v50 * (3 - 2 * v50))
					local position = head.Position
					local v51

					if lerped.Magnitude > 0.001 then
						v51 = lerped.Unit
					else
						v51 = cframe.LookVector
					end

					v49 = position + v51 * 2.6
				end
			end

			parent4.CFrame = CFrame.new(v49)

			if v26.prompt then
				local v50 = os.clock() - v26.promptAt
				local v51 = math.clamp(v50 / 0.25, 0, 1)
				gui.prompt.TextTransparency = 1 - v51 * (math.sin(v50 * 4.5) * 0.25 + 0.75)
				gui.prompt.Visible = true
			else
				gui.prompt.Visible = false
			end

			v26.view += (v26.viewGoal - v26.view) * (1 - math.exp(-p * 4.5))
			local v51 = ease(v26.view, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) -- inferred equivalent call
			local v52 = cframe * (Vector3.new(0, 4.9, 11.5)):Lerp(Vector3.new(0, 5.6, 17), v51)
			local v53 = cframe * (Vector3.new(0, 4.6, 0)):Lerp(Vector3.new(0, 5.4, 0), v51)
			v26.camShake *= math.exp(-p * 7)
			local v55 = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), 0) * v26.camShake * 0.18
			lookTarget = v52
			currentCamera.CFrame = CFrame.lookAt(v52, v53) * CFrame.new(v55)
			currentCamera.FieldOfView = v51 * 5 + 40
		end
		RunService:BindToRenderStep("PackOpeningCamera", Enum.RenderPriority.Camera.Value + 20, frame)
		table.insert(v17, function()
			RunService:UnbindFromRenderStep("PackOpeningCamera")
		end)

		local function flash(p: number) -- 2 equivalent calls inferred from this helper
			local function fn(p2)
				local v28

				if p2 < 0.12 then
					v28 = p2 / 0.12
				else
					local v29 = (p2 - 0.12) / 0.88
					local quad = Enum.EasingStyle.Quad
					v28 = 1 - TweenService:GetValue(math.clamp(v29, 0, 1), quad, Enum.EasingDirection.Out)
				end

				gui.flash.BackgroundTransparency = 1 - p * v28
			end

			spawnAnimate(0.45, fn) -- inferred equivalent call
		end

		local function shards(worldPosition: Vector3, p: number)
			local v28 = {}
			local v29

			if v26.dark > 0.5 then
				v29 = { color, color, Color3.fromRGB(58, 58, 66), color3 }
			else
				v29 = { glowA, glowB, glowBase, Color3.fromRGB(220, 224, 232) }
			end

			for i = 1, p do
				local part = newPart( -- inferred equivalent call
					"Shard",
					Vector3.new(random:NextNumber(0.18, 0.4), random:NextNumber(0.22, 0.5), 0.03),
					packOpeningScene
				)
				part.Transparency = 0
				part.Material = Enum.Material.Foil
				part.Color = v29[(i - 1) % #v29 + 1]
				part.CFrame = CFrame.new(worldPosition) * CFrame.Angles(
					random:NextNumber(0, 6.3),
					random:NextNumber(0, 6.3),
					0
				)
				table.insert(v28, {
					part = part,
					vel = cframe:VectorToWorldSpace((Vector3.new(
						random:NextNumber(-10, 10),
						random:NextNumber(8, 19),
						random:NextNumber(-3, 7)
					))),
					spin = Vector3.new(
						random:NextNumber(-14, 14),
						random:NextNumber(-14, 14),
						random:NextNumber(-14, 14)
					)
				})
			end

			task.spawn(animate, 1.5, function(p2)
				for _, v30 in v28 do
					v30.vel += Vector3.new(0, -0.5666667, 0)
					v30.vel *= 0.985
					local cframe2 = v30.part.CFrame
					v30.part.CFrame = CFrame.new(cframe2.Position + v30.vel * (1 / 60)) * cframe2.Rotation * CFrame.Angles(
						v30.spin.X * (1 / 60),
						v30.spin.Y * (1 / 60),
						v30.spin.Z * (1 / 60)
					)
					v30.part.Transparency = math.clamp((p2 - 0.55) / 0.45, 0, 1)
				end

				if p2 >= 1 then
					for _, v30 in v28 do
						v30.part:Destroy()
					end
				end
			end)
		end

		local function beam(worldPosition: Vector3, color8: Color3, rank: number)
			local part = newPart("Beam", Vector3.new(1, 1, 1), packOpeningScene) -- inferred equivalent call
			part.Shape = Enum.PartType.Cylinder
			part.Material = Enum.Material.Neon
			part.Color = color8:Lerp(Color3.new(1, 1, 1), 0.35)
			local clone = part:Clone()
			clone.Color = color8
			clone.Parent = packOpeningScene
			local v28 = rank * 0.3 + 0.5
			task.spawn(animate, 0.95, function(value)
				local v29 = math.min(value * 3, 1)
				local quad = Enum.EasingStyle.Quad
				local v30 = TweenService:GetValue(math.clamp(v29, 0, 1), quad, Enum.EasingDirection.Out) * 34
				local v31 = v28 * (1 - ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 0.6) -- inferred equivalent call
				local cframe2 = CFrame.new(worldPosition + Vector3.new(0, v30 / 2, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)
				part.Size = Vector3.new(math.max(v30, 0.05), v31, v31)
				part.CFrame = cframe2
				part.Transparency = ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 0.9 + 0.1 -- inferred equivalent call
				clone.Size = Vector3.new(math.max(v30, 0.05), v31 * 2.4, v31 * 2.4)
				clone.CFrame = cframe2
				clone.Transparency = ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 0.3 + 0.7 -- inferred equivalent call

				if value >= 1 then
					part:Destroy()
					clone:Destroy()
				end
			end)
		end

		local function burst(color8: Color3, rank: number)
			particleEmitter.Color = ColorSequence.new(color8:Lerp(Color3.new(1, 1, 1), 0.5), color8)
			particleEmitter:Emit(rank * 12 + 18)
			particleEmitter2.Color = ColorSequence.new(color8:Lerp(Color3.new(1, 1, 1), 0.6))
			particleEmitter2:Emit(rank + 2)
		end

		local transparenciesByTopInner = { [top] = top.Transparency }

		if topInner then
			transparenciesByTopInner[topInner] = topInner.Transparency
		end

		local function seal() -- 1 equivalent call inferred from this helper
			for k, transparency in transparenciesByTopInner do
				k.Transparency = transparency
			end
		end

		local function tearOff()
			local tearLeft = top:FindFirstChild("TearLeft")
			local tearRight = top:FindFirstChild("TearRight")

			if not (tearLeft and tearRight) then
				return
			end

			local worldPosition = tearLeft.WorldPosition
			local v28 = tearRight.WorldPosition - worldPosition
			local lookVector = folder:GetPivot().LookVector
			local v29 = (CFrame.fromAxisAngle(lookVector, 0.3) * v28).Y > v28.Y and 1 or -1

			local clones = {}

			for k, transparency in transparenciesByTopInner do
				local clone = k:Clone()
				clone:ClearAllChildren()
				clone.Transparency = transparency
				clone.LocalTransparencyModifier = 0

				if v26.dark > 0.5 then
					clone.Material = Metal
					clone.Color = color
					clone.Reflectance = 0.06

					if clone:IsA("MeshPart") then
						pcall(function()
							clone.TextureID = ""
						end)
					end
				end

				clone.Parent = packOpeningScene
				table.insert(clones, clone)
				k.Transparency = 1
			end

			local v30 = {}

			for _, v31 in clones do
				v30[v31] = CFrame.new(worldPosition):ToObjectSpace(v31.CFrame)
			end

			task.spawn(function()
				animate(0.5, function(value)
					local v31 = ease(value, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) + math.sin(value * 3.141592653589793 * 6) * 0.035 * (1 - value) -- inferred equivalent call
					local cframe2 = CFrame.fromAxisAngle(lookVector, v29 * 1.3962634015954636 * v31)

					for _, v32 in clones do
						v32.CFrame = CFrame.new(worldPosition) * cframe2 * v30[v32]
					end
				end)
				local v31 = worldPosition
				local cframe2 = CFrame.fromAxisAngle(lookVector, v29 * 1.3962634015954636)
				local v32 = v28.Unit * 8 + Vector3.new(0, 5, 0) + lookVector * 2
				local unit = (lookVector + Vector3.new(0, 0.6, 0)).Unit
				local total = 0
				animate(1.1, function(p)
					v32 += Vector3.new(0, -0.5, 0)
					v31 += v32 * (1 / 60)
					total += v29 * 6 * (1 / 60)
					local v45 = CFrame.fromAxisAngle(unit, total) * cframe2

					for _, v46 in clones do
						v46.CFrame = CFrame.new(v31) * v45 * v30[v46]
						v46.Transparency = math.clamp((p - 0.35) / 0.55, 0, 1)
					end
				end)

				for _, v45 in clones do
					v45:Destroy()
				end
			end)
		end

		local v28 = nil
		local function reveal(p: number, flag3: boolean)
			local v29 = v16[p]
			local v30 = v[v29.rarity] or v.Common
			local color8 = lightOf(v30) -- inferred equivalent call
			local v31 = v29.kind == "Emote"
			v26.idle = 0
			v19.Rim.Color = color8
			pointLight2.Color = color8
			particleEmitter3.Color = ColorSequence.new(color8)
			local worldPosition = opening.WorldPosition

			if flag3 then
				local v32 = v13

				if v32 and v32.IsPlaying then
					count += 1
					local v46 = count
					local volume = v32.Volume
					local fadeOut = v7.fadeOut
					local function fn(p2)
						if v46 == count then
							v32.Volume = volume * (1 - p2)

							if p2 >= 1 then
								v32:Stop()
							end
						end
					end

					spawnAnimate(fadeOut, fn) -- inferred equivalent call
				end

				tearOff()
				task.wait(0.425)
				shards(worldPosition, 6 + v30.rank * 2)
				task.wait(0.4)
			end

			local volume = v6.volume * master()

			if not (volume <= 0) then
				local packReveal

				if v12 and v12.Parent then
					packReveal = v12
				else
					packReveal = Instance.new("Sound")
					packReveal.Name = "PackReveal"
					packReveal.SoundId = "rbxassetid://" .. v6.id
					packReveal.Volume = v6.volume
					packReveal.Parent = SoundService
					v12 = packReveal
				end

				packReveal.Volume = volume
				SoundService:PlayLocalSound(packReveal)
			end

			burst(color8, v30.rank)
			beam(worldPosition, color8, v30.rank)
			flash(v31 and 0.95 or math.min(0.35 + 0.12 * v30.rank, 0.95)) -- inferred equivalent call
			v26.camShake = 0.6 + 0.25 * v30.rank

			if v26.dim > 0 then
				local dim = v26.dim
				task.spawn(animate, 0.5, function(value)
					local quad = Enum.EasingStyle.Quad
					v26.dim = dim * (1 - TweenService:GetValue(math.clamp(value, 0, 1), quad, Enum.EasingDirection.Out))
				end)
			end

			auraFx.Rate = 0

			if v31 then
				local packY = v26.packY
				task.spawn(animate, 0.5, function(value)
					v26.packY = lerp(packY, -6, ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In)) -- inferred equivalent call
				end)
				task.wait(0.06)
				v26.viewGoal = 1
				v26.showPerformer = true
				v26.item = nil
				v26.itemY = 4.5
				v26.itemX = 0
				pointLight2.Range = 16
				v26.emote = v29.name
				v26.emoteAt = os.clock()
			else
				v26.viewGoal = 0
				local v32 = models[p]
				v26.item = v32
				cardShow(v32, true)
				v26.itemScale = v25[p] or 1
				pointLight2.Range = 12
				local packY = v26.packY

				if math.abs(packY - 1.15) > 0.05 then
					task.spawn(animate, 0.55, function(value)
						v26.packY = lerp(packY, 1.15, ease(value, Enum.EasingStyle.Quad)) -- inferred equivalent call
					end)
				end

				local y = cframe:PointToObjectSpace(itemStart.WorldPosition).Y
				v26.itemX = 0
				v26.spinSpeed = 16
				v26.itemFace = v29.kind == "Expression" or v29.kind == "Card"
				v26.faceTurn = -12.566370614359172
				task.spawn(animate, 0.8, function(value)
					local v47 = y
					local v48 = ease(value, Enum.EasingStyle.Back) -- inferred equivalent call
					v26.itemY = v47 + (5.35 - v47) * v48
					local quad = Enum.EasingStyle.Quad
					v26.itemGrow = TweenService:GetValue(math.clamp(value, 0, 1), quad, Enum.EasingDirection.Out) * 0.88 + 0.12
					local quad2 = Enum.EasingStyle.Quad
					v26.spinSpeed = TweenService:GetValue(math.clamp(value, 0, 1), quad2, Enum.EasingDirection.Out) * -15.1 + 16
					local quart = Enum.EasingStyle.Quart
					v26.faceTurn = -12.566370614359172 * (1 - TweenService:GetValue(
						math.clamp(value, 0, 1),
						quart,
						Enum.EasingDirection.Out
					))
				end)
			end

			task.spawn(animate, 0.6, function(p2)
				pointLight2.Brightness = (1.6 + 0.3 * v30.rank - 4) * p2 + 4
				local glow = v26.glow
				v26.glow = glow + (0.6 - glow) * p2
			end)
			particleEmitter3.Rate = 1.5

			gui.rarity.Text = string.upper((tostring(v29.rarity)))
			gui.rarity.TextColor3 = v30.text or v30.color
			gui.name.Text = itemName(v29)
			gui.kind.Text = v5[v29.kind] or ""
			gui.note.Text = not v29.duplicate and "" or ("DUPLICATE  +%d COINS"):format(tonumber(v29.refund) or 0)
			gui.counter.Text = not (#v16 > 1) and "" or ("%d / %d"):format(p, #v16)
			task.delay(0.25, function()
				local name = gui.name
				animate(0.35, function(value)
					gui.banner.GroupTransparency = 1 - value
					local v32 = ease(value, Enum.EasingStyle.Back) -- inferred equivalent call
					name.Size = UDim2.fromScale((v32 * 0.4 + 0.6) * 0.8, (v32 * 0.4 + 0.6) * 0.1)
				end)
			end)
			v28 = p
		end

		local function dismiss()
			local v29 = v28

			if not v29 then
				return
			end

			v28 = nil
			local v30 = v16[v29]
			animate(0.18, function(groupTransparency)
				gui.banner.GroupTransparency = groupTransparency
			end)

			if v30.kind == "Emote" then
				flash(0.8) -- inferred equivalent call
				task.wait(0.07)
				v26.showPerformer = false
				v26.emote = nil
				v26.viewGoal = 0
			else
				local item = v26.item
				local itemY = v26.itemY
				animate(0.28, function(value)
					v26.itemY = itemY + ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 7 -- inferred equivalent call
					v26.itemGrow = value * -0.5 + 1
					pointLight2.Brightness *= 0.9
				end)

				if item and v26.item == item then
					v26.item = nil
					item:ScaleTo(v26.itemScale)
					item:PivotTo(cframe * CFrame.new(Vector3.new(0, -60, 0)))
					cardShow(item, false)
				end
			end

			particleEmitter3.Rate = 0
		end

		local function nextUp()
			if v26.packY > -5.95 then
				local packY = v26.packY
				animate(0.3, function(value)
					v26.packY = lerp(packY, -6, ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In)) -- inferred equivalent call
				end)
			end

			seal() -- inferred equivalent call
			v26.push = 0
			v26.lean = 0
			v26.shake = 0
			v26.glowColor = glowA
			v26.dark = 0
			v26.dim = 0
			v26.cut = 0
			animate(0.55, function(idle)
				local back = Enum.EasingStyle.Back
				v26.packY = TweenService:GetValue(math.clamp(idle, 0, 1), back, Enum.EasingDirection.Out) * 10.45 + -6
				v26.idle = idle
				v26.glow = idle * 0.6 + 0.6
			end)
		end

		return {
			S = v26,
			ui = gui,
			waitTap = waitTap,
			reveal = reveal,
			dismiss = dismiss,
			nextUp = nextUp,
			models = models,
			best = best,
			packColor = glowA,
			auraFx = auraFx
		}
	end)
	local v18

	if success then
		v18 = result
	else
		v18 = nil
	end

	if not success then
		warn("[PackOpening] couldn't set the scene: " .. tostring(result))
	end

	if v18 then
		local s = v18.S

		task.wait(0.1)
		animate(0.45, function(value)
			local fade = gui.fade
			local quad = Enum.EasingStyle.Quad
			fade.BackgroundTransparency = TweenService:GetValue(math.clamp(value, 0, 1), quad, Enum.EasingDirection.Out)
		end)
		local success2, result2 = pcall(function()
			local function charge(p: number, color8: Color3)
				local packY = s.packY

				startDrumroll()
				animate(p, function(value)
					s.idle = 1 - value
					local packY2 = packY
					local v19 = ease(value, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) -- inferred equivalent call
					s.packY = packY2 + (2.75 - packY2) * v19
					s.shake = 0.14 * value * value
					s.push = ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 1.1 -- inferred equivalent call
					s.lean = -0.10471975511965978 * value
					s.glow = value * value * 4.8 + 1.2
					s.glowColor = v18.packColor:Lerp(color8, value)
					v18.auraFx.Rate = 7 + 40 * value
					s.camShake = math.max(s.camShake, 0.25 * value)
				end)
				s.shake = 0
				s.lean = 0
				task.spawn(animate, 0.35, function(value)
					local quad = Enum.EasingStyle.Quad
					s.push = (1 - TweenService:GetValue(math.clamp(value, 0, 1), quad, Enum.EasingDirection.Out)) * 1.1
				end)
			end
			v18.waitTap("TO OPEN")

			for i = 1, #v16 do
				if i > 1 and s.skip then
					break
				end

				if i > 1 then
					v18.dismiss()
					v18.nextUp()
				end

				local v19 = v[v16[i].rarity] or v.Common
				local v20 = v16[i].rarity == "Iconic"

				if v20 then
					local v21 = i == 1 and 1 or 0.55
					local dim = s.dim
					task.spawn(animate, v21, function(value)
						s.dim = lerp(dim, 1, ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In)) -- inferred equivalent call
					end)
					task.delay(v21 * 0.45, function()
						animate(v2[1], function(cut)
							s.cut = cut
							gui.fade.BackgroundTransparency = 1 - 0.6 * cut
						end)
						animate(v2[2], function(dark)
							s.dark = dark
						end)
						animate(v2[3], function(value)
							local quad = Enum.EasingStyle.Quad
							local cut = 1 - TweenService:GetValue(
								math.clamp(value, 0, 1),
								quad,
								Enum.EasingDirection.Out
							)

							s.cut = cut
							gui.fade.BackgroundTransparency = 1 - cut * 0.6
						end)
					end)
				end

				local v21

				if v4[tostring(data.pack)] and not v20 then
					v21 = v18.packColor
				else
					v21 = lightOf(v19) -- inferred equivalent call
				end

				charge(i == 1 and 1 or 0.55, v21)

				if v20 then
					s.dark = 1
					s.dim = 1
					animate(0.8, function(value)
						local quad = Enum.EasingStyle.Quad
						s.glow = TweenService:GetValue(math.clamp(value, 0, 1), quad, Enum.EasingDirection.Out) * -5.2 + 6
					end)
				end

				v18.reveal(i, true)
				local skip = gui.skip
				skip.Visible = #v16 > 1 and i < #v16 and not s.skip
				task.wait(0.6)
				local v22 = i == #v16
				v18.waitTap(v22 and (#v16 > 1 and "TO SEE ALL" or "TO FINISH") or "FOR THE NEXT ONE")
			end

			gui.skip.Visible = false

			if #v16 > 1 then
				v18.dismiss()
				s.viewGoal = 0
				local packY = s.packY
				task.spawn(animate, 0.5, function(value)
					s.packY = lerp(packY, -6, ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In)) -- inferred equivalent call
				end)
				gui.rarity.Text = "YOU GOT"
				gui.rarity.TextColor3 = color5
				gui.name.Text = ""
				gui.kind.Text = ""
				gui.note.Text = ""
				gui.counter.Text = ""
				gui.summary.Visible = true
				local v19 = {}

				for k, v20 in v16 do
					local v21 = card(gui, v20, v18.models[k], k, #v16)
					v21.Visible = false
					v19[k] = v21
				end

				animate(0.2, function(p)
					gui.banner.GroupTransparency = 1 - p
				end)

				for _, v20 in v19 do
					v20.Visible = true
					local size = v20.Size
					animate(0.12, function(value)
						local v21 = ease(value, Enum.EasingStyle.Back) -- inferred equivalent call
						v20.Size = UDim2.fromScale(size.X.Scale * (v21 * 0.5 + 0.5), size.Y.Scale * (v21 * 0.5 + 0.5))
					end)
				end

				v18.waitTap("TO FINISH")
			end
		end)

		if not success2 then
			warn("[PackOpening] " .. tostring(result2))
		end
	end

	local v19 = v13

	if v19 and v19.IsPlaying then
		count += 1
		local v20 = count
		local volume = v19.Volume
		local fadeOut = v7.fadeOut
		local function fn(p)
			if v20 == count then
				v19.Volume = volume * (1 - p)

				if p >= 1 then
					v19:Stop()
				end
			end
		end

		spawnAnimate(fadeOut, fn) -- inferred equivalent call
	end

	animate(0.35, function(value)
		gui.fade.BackgroundTransparency = 1 - ease(value, Enum.EasingStyle.Quad, Enum.EasingDirection.In) -- inferred equivalent call
	end)

	for i = #v17, 1, -1 do
		local success2, result2 = pcall(v17[i])

		if not success2 then
			warn("[PackOpening] " .. tostring(result2))
		end
	end

	GameCamera.cut()
	gui.summary.Visible = false
	gui.banner.Visible = false
	gui.prompt.Visible = false
	gui.skip.Visible = false
	task.spawn(function()
		task.wait(0.05)
		animate(0.4, function(value)
			local fade = gui.fade
			local quad = Enum.EasingStyle.Quad
			fade.BackgroundTransparency = TweenService:GetValue(math.clamp(value, 0, 1), quad, Enum.EasingDirection.Out)
		end)
		gui.gui:Destroy()
	end)
end

function PackOpening.play(p)
	if type(p) ~= "table" then
		return
	end

	while flag do
		task.wait(0.1)
	end

	flag = true
	local success, result = pcall(run, p)
	flag = false

	if not success then
		warn("[PackOpening] " .. tostring(result))
	end
end

function PackOpening.isOpen()
	return flag
end

function PackOpening.advance()
	if v11 then
		v11()
	end
end

function PackOpening.OnStart()
	task.spawn(function()
		pcall(function()
			local packReveal

			if v12 and v12.Parent then
				packReveal = v12
			else
				packReveal = Instance.new("Sound")
				packReveal.Name = "PackReveal"
				packReveal.SoundId = "rbxassetid://" .. v6.id
				packReveal.Volume = v6.volume
				packReveal.Parent = SoundService
				v12 = packReveal
			end

			local packDrumroll

			if v13 and v13.Parent then
				packDrumroll = v13
			else
				packDrumroll = Instance.new("Sound")
				packDrumroll.Name = "PackDrumroll"
				packDrumroll.SoundId = "rbxassetid://" .. v7.id
				packDrumroll.Volume = 0
				packDrumroll.Parent = SoundService
				v13 = packDrumroll
			end

			ContentProvider:PreloadAsync({ packReveal, packDrumroll })
		end)
	end)

	if RunService:IsStudio() then
		LocalPlayer:GetAttributeChangedSignal("PackOpeningTest"):Connect(PackOpening.advance)
	end
end

return PackOpening