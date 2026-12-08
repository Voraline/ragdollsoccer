local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local DailyPack = require((Game:WaitForChild("DailyPack")))
local Shop = require((Game:WaitForChild("Shop")))
local InputActions = require((script.Parent.Parent:WaitForChild("InputActions")))
local Prices = require((script.Parent:WaitForChild("Prices")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))

local v = nil
local v2 = nil

local CardSkins = Game:FindFirstChild("CardSkins")
local cardSkins = script.Parent:FindFirstChild("CardSkins")

if CardSkins and CardSkins:IsA("ModuleScript") and cardSkins and cardSkins:IsA("ModuleScript") then
	local success, result = pcall(require, CardSkins)
	local success2, result2 = pcall(require, cardSkins)

	if success and success2 then
		v2 = result2
		v = result
	end
end

local color = Color3.fromHex("FF9AD5")

local v3 = {
	Player = true,
	Info = true,
	NameBar = true,
	Totals = true,
	Tier = true,
	Fx = true,
	Shine = true
}

local function prizes() -- 2 equivalent calls inferred from this helper
	if v then
		return (v.packOdds(DailyPack.ODDS, "daily"))
	end

	return DailyPack.ODDS
end

local function cardThumb(p, card: string)
	local v4 = v2 and v2.card(card)

	if not v4 then
		return
	end

	for _, child in v4:GetChildren() do
		if v3[child.Name] then
			child:Destroy()
		end
	end

	v4.ZIndex = 3
	v2.fit(v4, p)
end

local LocalPlayer = Players.LocalPlayer

local v4 = { Enum.KeyCode.E, Enum.KeyCode.ButtonX }
local tweenInfo = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local tweenInfo3 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local udim = UDim2.fromScale(0.025, 0.5)
local udim2 = UDim2.fromScale(0.19, 0.78)
local udim3 = UDim2.fromScale(0.24, 0.11)
local udim4 = UDim2.fromScale(0.735, 0.78)
local udim5 = UDim2.fromScale(0.025, 0.11)
local udim6 = UDim2.fromScale(0.95, 0.78)

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color2 = Color3.fromHex("171512")
local color3 = Color3.fromHex("fff9eb")
local color4 = Color3.fromHex("fff0d2")
local color5 = Color3.fromHex("2bffac")
local color6 = Color3.fromHex("e3d9c3")
local color7 = Color3.fromHex("ffc21c")
local color8 = Color3.fromHex("1a86ff")

local v5 = {
	Face = "RANDOM FACE",
	Hair = "RANDOM HAIRSTYLE",
	Accessory = "RANDOM ACCESSORY",
	Emote = "RANDOM EMOTE"
}

local function commas(p: number) -- 6 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function percent(chance: number) -- 3 equivalent calls inferred from this helper
	return string.format("%.3f", chance):gsub("0+$", ""):gsub("%.$", "") .. "%"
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

local function inLobby() -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and offPitch(character) and LocalPlayer:GetAttribute("InTutorial") ~= true
end

local function text(parent, name: string, text2: string, position: UDim2, size: UDim2, color9: Color3, p) -- 14 equivalent calls inferred from this helper
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.Position = position
	textLabel.Size = size
	textLabel.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	textLabel.TextScaled = true
	textLabel.TextColor3 = color9
	textLabel.TextXAlignment = p or Enum.TextXAlignment.Center
	textLabel.Text = text2
	textLabel.Parent = parent
	return textLabel
end

local function frame(parent, name: string, position: UDim2, size: UDim2, color9: Color3) -- 10 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = color9
	frame2.Position = position
	frame2.Size = size
	frame2.Parent = parent
	return frame2
end

local function lit(view) -- 1 equivalent call inferred from this helper
	view.Ambient = Color3.fromRGB(150, 150, 155)
	view.LightColor = Color3.fromRGB(255, 248, 235)
	view.LightDirection = Vector3.new(-0.5, -1, -0.8)
end

local function frameIn(parent, p: number, p2: number)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, p2, p * 0.62 / 0.2679491924311227), Vector3.new(0, 0, 0))
	camera.Parent = parent
	parent.CurrentCamera = camera
end

local function coinThumb(view, coins: number)
	local dailyPack = Game:FindFirstChild("DailyPack")
	local coin = dailyPack and dailyPack:FindFirstChild("Coin")

	if not (coin and coin:IsA("BasePart")) then
		return
	end

	local clone = coin:Clone()
	clone.Anchored = true

	clone.CFrame = CFrame.Angles(-0.20943951023931956, math.rad(coins * 0.004 + 18), 0)
	clone.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.15, 4.8591304), Vector3.new(0, 0, 0))
	camera.Parent = view
	view.CurrentCamera = camera
end

local function packThumb(view, pack: string)
	local packAssets = ReplicatedStorage:FindFirstChild("PackAssets")
	local pack2 = packAssets and packAssets:FindFirstChild("Pack")
	local pack3 = Shop.pack(pack)

	if not (pack2 and pack2:IsA("Model") and pack3) then
		return
	end

	local packLook = Shop.packLook(pack3.skin[1], pack3.skin[2])
	local clone = pack2:Clone()

	if packLook then
		for _, childName in { "Body", "Top" } do
			local child = clone:FindFirstChild(childName)

			if not child then
				continue
			end

			local surfaceAppearance = child:FindFirstChildOfClass("SurfaceAppearance")

			if surfaceAppearance then
				surfaceAppearance:Destroy()
			end

			local clone_2 = packLook:Clone()
			clone_2.Parent = child
		end
	end

	for _, part in clone:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end

	clone:PivotTo(CFrame.Angles(0, 3.491592653589793, 0))
	clone.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.2, 9.718261), Vector3.new(0, 0, 0))
	camera.Parent = view
	view.CurrentCamera = camera
end

local function buildCard(buttons, p: number)
	local open = Instance.new("TextButton")
	open.Name = "Open"
	open.Text = ""
	open.AutoButtonColor = false
	open.BorderSizePixel = 0
	open.BackgroundColor3 = color4
	open.Position = UDim2.fromScale(0, p)
	open.Size = UDim2.fromScale(1, 0.445)
	local scale = Instance.new("UIScale")
	scale.Name = "Scale"
	scale.Parent = open
	local parent = frame(open, "Key", udim, udim2, color2) -- inferred equivalent call
	parent.AnchorPoint = Vector2.new(0, 0.5)
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = parent
	local keyText = text(parent, "Letter", "E", UDim2.fromScale(0.15, 0.12), UDim2.fromScale(0.7, 0.76), color3) -- inferred equivalent call
	local button = Instance.new("ImageLabel")
	button.Name = "Button"
	button.BackgroundTransparency = 1
	button.Position = UDim2.fromScale(0.1, 0.1)
	button.Size = UDim2.fromScale(0.8, 0.8)
	button.ScaleType = Enum.ScaleType.Fit
	button.Visible = false
	button.Parent = parent
	local v7 = frame(open, "Fill", udim3, udim4, color5) -- inferred equivalent call
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.918, 0.933, 0.925))
	uiGradient.Parent = v7
	local label = text( -- inferred equivalent call
		v7,
		"Label",
		"OPEN",
		UDim2.fromScale(0.06, 0.23),
		UDim2.fromScale(0.42, 0.54),
		color2,
		Enum.TextXAlignment.Left
	)
	local price = Instance.new("Frame")
	price.Name = "Price"
	price.BackgroundTransparency = 1
	price.Position = UDim2.fromScale(0.5, 0.25)
	price.Size = UDim2.fromScale(0.45, 0.5)
	price.Parent = v7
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
	icon.Image = "rbxasset://textures/ui/common/robux.png"
	icon.ImageColor3 = color2
	icon.Size = UDim2.fromScale(0.8, 0.8)
	icon.LayoutOrder = 1
	local uiAspectRatioConstraint2 = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint2.AspectRatio = 1
	uiAspectRatioConstraint2.Parent = icon
	icon.Parent = price
	local v8 = text(price, "Amount", "...", UDim2.new(), UDim2.fromScale(1, 1), color2, Enum.TextXAlignment.Right) -- inferred equivalent call
	v8.LayoutOrder = 2
	local uiAspectRatioConstraint3 = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint3.AspectRatio = 1
	uiAspectRatioConstraint3.Parent = v8
	open.Parent = buttons
	return {
		button = open,
		scale = scale,
		key = parent,
		keyText = keyText,
		keyImage = button,
		fill = v7,
		label = label,
		price = price,
		icon = icon,
		amount = v8,
		wide = uiAspectRatioConstraint3,
		pressed = false
	}
end

local function showKeys(card, p: string)
	local v7 = p == "Touch"
	local v8 = p == "Gamepad"
	card.key.Visible = not v7
	local fill = card.fill
	local position = if v7 then udim5 else udim3
	fill.Position = position
	local fill2 = card.fill
	local size = if v7 then udim6 else udim4
	fill2.Size = size

	if v7 then
		return
	end

	local v9

	if v8 then
		v9 = v4[2]
	else
		v9 = v4[1]
	end

	local image

	if v8 then
		local success, result = pcall(function()
			return UserInputService:GetImageForKeyCode(v9)
		end)

		image = (not success or type(result) ~= "string") and "" or result
	else
		image = ""
	end

	card.keyImage.Image = image
	card.keyImage.Visible = image ~= ""
	card.keyText.Visible = image == ""
	card.keyText.Text = v9.Name:gsub("^Button", "")
end

local function pressCard(card, pressed: boolean)
	if card.pressed == pressed then
		return
	end

	card.pressed = pressed
	local scale = card.scale
	local v7 = if pressed then tweenInfo3 else tweenInfo4
	TweenService:Create(scale, v7, {
		Scale = pressed and 0.9 or 1
	}):Play()
end

local function paintCard(card)
	local serverTimeNow = workspace:GetServerTimeNow()
	local today, v7 = DailyPack.today(serverTimeNow)
	local v8 = LocalPlayer:GetAttribute(DailyPack.DAY) == today
	local v9 = LocalPlayer:GetAttribute(Shop.RESTRICTED) ~= false

	if v8 then
		card.fill.BackgroundColor3 = color6
		card.label.Size = UDim2.fromScale(0.88, 0.54)
		card.label.TextXAlignment = Enum.TextXAlignment.Center
		card.label.Text = "NEW IN " .. DailyPack.countdown(v7 - serverTimeNow)
		card.price.Visible = false
	elseif DailyPack.PRODUCT_ID == 0 and not v9 then
		card.fill.BackgroundColor3 = color6
		card.label.Size = UDim2.fromScale(0.88, 0.54)
		card.label.TextXAlignment = Enum.TextXAlignment.Center
		card.label.Text = "COMING SOON"
		card.price.Visible = false
	else
		card.fill.BackgroundColor3 = color5
		card.label.Size = UDim2.fromScale(0.42, 0.54)
		card.label.TextXAlignment = Enum.TextXAlignment.Left
		card.label.Text = "OPEN"
		card.price.Visible = true
		card.icon.Image = v9 and "rbxassetid://73491417420718" or "rbxasset://textures/ui/common/robux.png"
		local icon = card.icon
		local imageColor

		if v9 then
			imageColor = Color3.new(1, 1, 1)
		else
			imageColor = color2
		end

		icon.ImageColor3 = imageColor
		local icon2 = card.icon
		local size

		if v9 then
			size = UDim2.fromScale(1, 1)
		else
			size = UDim2.fromScale(0.8, 0.8)
		end

		icon2.Size = size
		local amount = card.amount
		local text2

		if v9 then
			text2 = commas(DailyPack.COIN_PRICE) -- inferred equivalent call
		else
			text2 = Prices.text(DailyPack.PRODUCT_ID)
		end

		amount.Text = text2
		card.wide.AspectRatio = math.max(1, #card.amount.Text * 0.42)
	end
end

local function build(board, floorY: number, playerGui, open)
	local dailyPackIndex = Instance.new("BillboardGui")
	dailyPackIndex.Name = "DailyPackIndex"
	dailyPackIndex.Adornee = board
	dailyPackIndex.Size = UDim2.fromScale(19, 12.3)
	dailyPackIndex.LightInfluence = 0
	dailyPackIndex.AlwaysOnTop = true
	dailyPackIndex.ResetOnSpawn = false
	dailyPackIndex.Active = true
	dailyPackIndex.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	dailyPackIndex.ClipsDescendants = false
	dailyPackIndex.Enabled = false

	local parent = frame(dailyPackIndex, "Panel", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1), color3) -- inferred equivalent call
	parent.AnchorPoint = Vector2.new(0.5, 0.5)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.6
	uiScale.Parent = parent

	local parent2 = frame(parent, "Header", UDim2.new(), UDim2.fromScale(1, 0.1), color2) -- inferred equivalent call
	text( -- inferred equivalent call
		parent2,
		"Title",
		"DAILY PACK",
		UDim2.fromScale(0.03, 0.2),
		UDim2.fromScale(0.6, 0.6),
		color3,
		Enum.TextXAlignment.Left
	)
	text( -- inferred equivalent call
		parent2,
		"Index",
		"INDEX",
		UDim2.fromScale(0.75, 0.27),
		UDim2.fromScale(0.22, 0.46),
		color5,
		Enum.TextXAlignment.Right
	)

	text( -- inferred equivalent call
		parent,
		"RarityTitle",
		"IF IT'S AN ITEM",
		UDim2.fromScale(0.61, 0.125),
		UDim2.fromScale(0.36, 0.045),
		color2,
		Enum.TextXAlignment.Left
	)
	local chances = Instance.new("Frame")
	chances.Name = "Chances"
	chances.BackgroundTransparency = 1
	chances.Position = UDim2.fromScale(0.61, 0.18)
	chances.Size = UDim2.fromScale(0.36, 0.39)
	chances.Parent = parent
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0.03, 0)
	uiListLayout.Parent = chances

	local v7 = {}
	local total = 0
	local v8 = prizes() -- inferred equivalent call

	for _, v9 in v8 do
		local v10

		if v9.pack then
			v10 = Shop.pack(v9.pack)
		end

		if not v10 then
			continue
		end

		total += v9.chance

		for _, v11 in Shop.RARITIES do
			v7[v11.name] = (v7[v11.name] or 0) + v9.chance * Shop.chance(v10, v11.name)
		end
	end

	local v9 = {}

	for _, v10 in Shop.RARITIES do
		local v11

		if total > 0 then
			v11 = (v7[v10.name] or 0) / total
		else
			v11 = v10.chance
		end

		local chance = math.round(v11 * 10000) / 10000

		if chance > 0 or not Shop.exclusive(v10.name) then
			table.insert(v9, { r = v10, chance = chance })
		end
	end

	local v10 = (1 - (#v9 - 1) * 0.03) / #v9

	for k, v11 in v9 do
		local r = v11.r
		local parent3 = frame(chances, r.name, UDim2.new(), UDim2.fromScale(1, v10), color4) -- inferred equivalent call
		parent3.LayoutOrder = k
		frame(parent3, "Bar", UDim2.new(), UDim2.fromScale(0.022, 1), r.color) -- inferred equivalent call
		text( -- inferred equivalent call
			parent3,
			"Name",
			string.upper(r.name),
			UDim2.fromScale(0.07, 0.17),
			UDim2.fromScale(0.55, 0.66),
			color2,
			Enum.TextXAlignment.Left
		)
		text( -- inferred equivalent call
			parent3,
			"Chance",
			percent(v11.chance), -- inferred equivalent call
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
	local v11 = prizes() -- inferred equivalent call
	local total2 = 0
	local total3 = 0
	local total4 = 0

	for _, v12 in v11 do
		if v12.coins then
			total2 += v12.chance
		elseif v12.card then
			total3 += v12.chance
		else
			total4 += v12.chance
		end
	end

	local v12 = {
		{
			key = "Coins",
			title = "COINS",
			color = color7,
			chance = total2,
			prizes = {}
		},
		{
			key = "Items",
			title = "ITEMS",
			color = color8,
			chance = total4,
			prizes = {}
		}
	}

	local v13 = {
		key = "Cards",
		title = "PLAYER CARDS",
		color = color,
		chance = total3,
		prizes = {}
	}

	if total3 > 0 then
		table.insert(v12, v13)
	end

	local minCoins = 1e999
	local maxCoins = 0

	for _, v14 in v11 do
		if v14.coins then
			minCoins = math.min(minCoins, v14.coins)
			maxCoins = math.max(maxCoins, v14.coins)
		elseif v14.card then
			table.insert(v13.prizes, v14)
		else
			table.insert(v12[2].prizes, v14)
		end
	end

	table.sort(v13.prizes, function(a, b): boolean
		return a.chance < b.chance
	end)

	if maxCoins > 0 then
		table.insert(v12[1].prizes, {
			key = "CoinRange",
			chance = total2,
			coins = maxCoins,
			least = minCoins
		})
	end

	local total5 = 0

	for _, v14 in v12 do
		total5 += #v14.prizes * 0.16 + 0.08499999999999999
	end

	list.CanvasSize = UDim2.fromScale(0, total5 * 0.835)

	if total5 <= 1 then
		list.ScrollingEnabled = false
		list.ScrollBarThickness = 0
	end

	local uiListLayout2 = Instance.new("UIListLayout")
	uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout2.Padding = UDim.new(0.01 / total5, 0)
	uiListLayout2.Parent = list
	local count = 0
	local function row(key: string, p: number) -- 2 equivalent calls inferred from this helper
		count += 1
		local frame2 = Instance.new("Frame")
		frame2.Name = key
		frame2.BorderSizePixel = 0
		frame2.BackgroundTransparency = 1
		frame2.Size = UDim2.fromScale(0.985, p / total5)
		frame2.LayoutOrder = count
		frame2.Parent = list
		return frame2
	end

	local pictures = {}

	for _, v14 in v12 do
		local parent3 = row(v14.key, 0.075) -- inferred equivalent call
		frame(parent3, "Bar", UDim2.fromScale(0, 0.2), UDim2.fromScale(0.018, 0.7), v14.color) -- inferred equivalent call
		text( -- inferred equivalent call
			parent3,
			"Name",
			v14.title,
			UDim2.fromScale(0.04, 0.18),
			UDim2.fromScale(0.6, 0.7),
			color2,
			Enum.TextXAlignment.Left
		)
		text( -- inferred equivalent call
			parent3,
			"Chance",
			percent(v14.chance) .. " CHANCE", -- inferred equivalent call
			UDim2.fromScale(0.5, 0.26),
			UDim2.fromScale(0.48, 0.54),
			color2,
			Enum.TextXAlignment.Right
		)

		for _, priz in v14.prizes do
			local v15 = priz.rarity and Shop.rarity(priz.rarity)
			local color9 = if v15 then v15.color else v14.color
			local parent4 = row(priz.key, 0.15) -- inferred equivalent call
			parent4.BackgroundTransparency = 0
			parent4.BackgroundColor3 = color4
			frame(parent4, "Bar", UDim2.new(), UDim2.fromScale(0.014, 1), color9) -- inferred equivalent call
			local prize = Instance.new("Frame")
			prize.Name = "Prize"
			prize.BackgroundTransparency = 1
			prize.Position = UDim2.fromScale(0.03, 0)
			prize.Size = UDim2.fromScale(0.7, 1)
			prize.Parent = parent4
			local uiListLayout3 = Instance.new("UIListLayout")
			uiListLayout3.FillDirection = Enum.FillDirection.Horizontal
			uiListLayout3.VerticalAlignment = Enum.VerticalAlignment.Center
			uiListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
			uiListLayout3.Padding = UDim.new(0.03, 0)
			uiListLayout3.Parent = prize

			local parent5 = frame(prize, "Picture", UDim2.new(), UDim2.fromScale(1, 0.84), color2) -- inferred equivalent call
			parent5.LayoutOrder = 1
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.Parent = parent5
			local parent6 = frame(parent5, "Glow", UDim2.new(), UDim2.fromScale(1, 1), color9) -- inferred equivalent call
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Rotation = 90
			uiGradient.Transparency = NumberSequence.new(1, 0.55)
			uiGradient.Parent = parent6
			local view = Instance.new("ViewportFrame")
			view.Name = "View"
			view.Size = UDim2.fromScale(1, 1)
			view.BackgroundTransparency = 1
			lit(view) -- inferred equivalent call
			view.Parent = parent5
			local v16

			if priz.least and priz.least < priz.coins then
				v16 = string.format("%s - %s COINS", commas(priz.least), commas(priz.coins)) -- inferred equivalent call
			elseif priz.coins then
				v16 = commas(priz.coins) .. " COINS" -- inferred equivalent call
			elseif priz.card and v then
				v16 = string.format(v.CARD_NAME, (v.get(priz.card) or { name = "" }).name)
			else
				v16 = v5[priz.pack] or "RANDOM ITEM"
			end

			local parent7 = text( -- inferred equivalent call
				prize,
				"PrizeName",
				v16,
				UDim2.new(),
				UDim2.fromScale(0, 0.34),
				color2,
				Enum.TextXAlignment.Left
			)
			parent7.LayoutOrder = 2
			local uiFlexItem = Instance.new("UIFlexItem")
			uiFlexItem.FlexMode = Enum.UIFlexMode.Fill
			uiFlexItem.Parent = parent7
			text( -- inferred equivalent call
				parent4,
				"Chance",
				percent(priz.chance), -- inferred equivalent call
				UDim2.fromScale(0.74, 0.33999999999999997),
				UDim2.fromScale(0.23, 0.32),
				color2,
				Enum.TextXAlignment.Right
			)
			local v17 = priz
			table.insert(pictures, function()
				if v17.coins then
					coinThumb(view, v17.coins)
				elseif v17.card then
					cardThumb(parent5, v17.card)
				else
					packThumb(view, v17.pack)
				end
			end)
		end
	end

	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.BackgroundTransparency = 1
	buttons.Position = UDim2.fromScale(0.61, 0.665)
	buttons.Size = UDim2.fromScale(0.36, 0.305)
	buttons.Parent = parent
	local note = text(parent, "Note", "", UDim2.fromScale(0.61, 0.6), UDim2.fromScale(0.36, 0.05), color2) -- inferred equivalent call
	text(buttons, "Daily", "ONE PACK A DAY", UDim2.fromScale(0, 0.12), UDim2.fromScale(1, 0.26), color2) -- inferred equivalent call
	local card = buildCard(buttons, 0.5549999999999999)
	Button.bind(card.button, {
		onActivated = function()
			open()
		end
	})

	card.button:GetPropertyChangedSignal("GuiState"):Connect(function()
		pressCard(card, card.button.GuiState == Enum.GuiState.Press)
	end)

	dailyPackIndex.Parent = playerGui
	return {
		gui = dailyPackIndex,
		scale = uiScale,
		note = note,
		card = card,
		pictures = pictures,
		size = Vector2.new(19, 12.3),
		height = 0,
		floorY = floorY,
		shown = false
	}
end

local function fit(state, currentCamera)
	local adornee = state.gui.Adornee

	if not (adornee and adornee:IsA("BasePart")) then
		return
	end

	local position = adornee.Position
	local v7 = 2 * (position - currentCamera.CFrame.Position).Magnitude * math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local height = math.clamp(state.size.Y, 0.47 * v7, 0.67 * v7)

	if math.abs(height - state.height) <= height * 0.005 then
		return
	end

	state.height = height
	state.gui.Size = UDim2.fromScale(height * state.size.X / state.size.Y, height)

	if state.floorY then
		state.gui.StudsOffsetWorldSpace = Vector3.new(0, math.max(0, state.floorY + 1 + height / 2 - position.Y), 0)
	end
end

local function onPlayZone(lobby, position: Vector3): boolean
	local queueZone = lobby:FindFirstChild("queueZone")

	if not (queueZone and queueZone:IsA("Model")) then
		return false
	end

	local boundingBox, v7 = queueZone:GetBoundingBox()
	local pointToObjectSpace = boundingBox:PointToObjectSpace(position)
	return math.abs(pointToObjectSpace.X) <= v7.X / 2 and math.abs(pointToObjectSpace.Z) <= v7.Z / 2
end

return {
	OnStart = function()
		Net:Connect(DailyPack.OPENED, function(data)
			if type(data) ~= "table" then
				return
			end

			if data.spent then
				local serverTimeNow = workspace:GetServerTimeNow()
				local _, v7 = DailyPack.today(serverTimeNow)
				Alert.show("NEW PACK IN " .. DailyPack.countdown(v7 - serverTimeNow), 3)
			elseif type(data.needCoins) == "number" then
				Alert.show("NOT ENOUGH COINS", 3)
			elseif type(data.results) == "table" then
				local packOpening = script.Parent:FindFirstChild("PackOpening")
				local result

				if packOpening and packOpening:IsA("ModuleScript") then
					local success
					success, result = pcall(require, packOpening)

					if not success or type(result) ~= "table" then
						result = nil
					end
				end

				local v7

				if result and result.play then
					v7 = pcall(result.play, {
						pack = data.pack,
						skin = data.skin,
						results = data.results
					})
				else
					v7 = false
				end

				if not v7 then
					local result2 = data.results[1]
					Alert.show(
						(not result2 or result2.kind ~= "Coins") and "NEW ITEM IN YOUR LOCKER" or "+" .. commas(tonumber(result2.coins) or 0) .. " COINS", -- inferred equivalent call
						4
					)
				end
			elseif type(data.coins) == "number" then
				Alert.show("+" .. commas(data.coins) .. " COINS", 4) -- inferred equivalent call
			end
		end)

		task.spawn(function()
			local lobby = workspace:WaitForChild("Lobby", 60)
			local packZones = lobby and lobby:WaitForChild("PackZones", 60)
			local model = packZones and packZones:WaitForChild(DailyPack.ZONE, 60)

			if not (lobby and packZones and model and model:IsA("Model")) then
				return
			end

			if LocalPlayer:GetAttribute(Shop.RESTRICTED) == nil then
				model.Parent = nil
			end

			local playerGui = LocalPlayer:WaitForChild("PlayerGui")
			local pack = model:WaitForChild("Pack", 10)

			local v7 = {}
			local function dressPack()
				if not (pack and pack:IsA("Model")) then
					return
				end

				local packLook = Shop.packLook(DailyPack.SKIN.design, DailyPack.SKIN.rarity)
				local name

				if packLook and packLook.Parent then
					name = packLook.Parent.Name
				end

				if name == DailyPack.SKIN.design then
					name = nil
				end

				for _, childName in { "Top", "Body" } do
					local part = pack:FindFirstChild(childName)

					if not (part and part:IsA("BasePart")) then
						continue
					end

					local v8 = nil

					for _, surfaceAppearance in part:GetChildren() do
						if not (surfaceAppearance:IsA("SurfaceAppearance") and surfaceAppearance:GetAttribute("ArtLook") ~= nil) then
							continue
						end

						if v8 == nil and surfaceAppearance:GetAttribute("ArtLook") == name then
							v8 = surfaceAppearance
						else
							surfaceAppearance:Destroy()
						end
					end

					if name and packLook then
						for _, surfaceAppearance in part:GetChildren() do
							if not (surfaceAppearance:IsA("SurfaceAppearance") and surfaceAppearance:GetAttribute("ArtLook") == nil) then
								continue
							end

							v7[part] = surfaceAppearance
							surfaceAppearance.Parent = nil
						end

						if v8 == nil then
							local clone = packLook:Clone()
							clone:SetAttribute("ArtLook", name)
							clone.Parent = part
						end
					else
						local v9 = v7[part]
						v7[part] = nil

						if v9 and v9.Parent == nil and part:FindFirstChildWhichIsA("SurfaceAppearance") == nil then
							v9.Parent = part
						end
					end
				end
			end
			dressPack()
			Shop.onArtChanged(dressPack)
			local position

			if pack and pack:IsA("Model") then
				position = pack:GetPivot().Position
			else
				position = model:GetPivot().Position
			end

			local lookVector = model:GetPivot().LookVector
			local neonFloor = model:FindFirstChild("NeonFloor")
			local v8

			if neonFloor and neonFloor:IsA("BasePart") then
				v8 = neonFloor.Position.Y + math.min(neonFloor.Size.X, neonFloor.Size.Y, neonFloor.Size.Z) / 2
			else
				v8 = model:GetPivot().Position.Y
			end

			local dailyPackAnchors = Instance.new("Folder")
			dailyPackAnchors.Name = "DailyPackAnchors"
			dailyPackAnchors.Parent = workspace
			local board = Instance.new("Part")
			board.Name = "Board"
			board.Anchored = true
			board.CanCollide = false
			board.CanQuery = false
			board.CanTouch = false
			board.Transparency = 1
			board.Size = Vector3.new(0.2, 0.2, 0.2)
			board.CFrame = CFrame.new(position + lookVector * 2.6)
			board.Parent = dailyPackAnchors

			local objectSpace = model:GetPivot():ToObjectSpace(board.CFrame)
			local dailyPackPrompt = Instance.new("ProximityPrompt")
			dailyPackPrompt.Name = "DailyPackPrompt"
			dailyPackPrompt.Style = Enum.ProximityPromptStyle.Custom
			dailyPackPrompt.KeyboardKeyCode = v4[1]
			dailyPackPrompt.GamepadKeyCode = v4[2]
			dailyPackPrompt.HoldDuration = 0
			dailyPackPrompt.MaxActivationDistance = 11
			dailyPackPrompt.RequiresLineOfSight = false
			dailyPackPrompt.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
			dailyPackPrompt.ActionText = "OPEN"
			dailyPackPrompt.ObjectText = "DAILY PACK"
			dailyPackPrompt.Enabled = false
			dailyPackPrompt.Parent = board

			local lastTime = -1e999
			local v9 = 0
			local v10 = nil
			task.spawn(function()
				local success, result = pcall(function()
					return Net:RemoteEvent(DailyPack.BUY)
				end)

				if not success then
					result = nil
				end

				v10 = result
			end)
			local v11 = nil
			local function notice(text2: string) -- 3 equivalent calls inferred from this helper
				v9 = os.clock()
				local v12 = v9
				v11.note.Text = text2
				task.delay(2.2, function()
					if v9 == v12 then
						v11.note.Text = ""
					end
				end)
			end
			local function open()
				local attribute = LocalPlayer:GetAttribute(Shop.RESTRICTED)

				if not inLobby() or attribute == nil or os.clock() - lastTime < 1 then -- inferred equivalent call
					return
				end

				lastTime = os.clock()
				local serverTimeNow = workspace:GetServerTimeNow()
				local today, v12 = DailyPack.today(serverTimeNow)

				if LocalPlayer:GetAttribute(DailyPack.DAY) == today then
					notice("NEW PACK IN " .. DailyPack.countdown(v12 - serverTimeNow)) -- inferred equivalent call
				else
					if attribute == false then
						if DailyPack.PRODUCT_ID == 0 then
							notice("COMING SOON") -- inferred equivalent call
							return
						end
					elseif (tonumber(LocalPlayer:GetAttribute("Coins")) or 0) < DailyPack.COIN_PRICE then
						notice("NOT ENOUGH COINS") -- inferred equivalent call
						return
					end

					purchaseSound() -- inferred equivalent call

					if v10 then
						v10:FireServer()
					end
				end
			end
			v11 = build(board, v8, playerGui, open)
			local card = v11.card

			local flag = false
			local function remake() -- 1 equivalent call inferred from this helper
				if v11.shown then
					flag = true
					return
				end

				flag = false
				local v12 = v11
				v11 = build(board, v8, playerGui, open)
				card = v11.card
				v12.gui:Destroy()
			end

			if v then
				ReplicatedStorage:GetAttributeChangedSignal(v.ON):Connect(remake)
				ReplicatedStorage:GetAttributeChangedSignal(v.PACKS):Connect(remake)
			end

			local dailyPackOpen = InputActions.new("DailyPackOpen", {
				Priority = 135,
				Sink = true,
				Enabled = false
			})
			dailyPackOpen.Instance:SetAttribute("WorksInLobby", true)
			dailyPackOpen:Bind("DailyPackOpen", {
				Bindings = { v4[2] },
				Pressed = function()
					if v11.shown then
						local v12 = card

						if v12.pressed ~= true then
							v12.pressed = true
							TweenService:Create(v12.scale, tweenInfo3, { Scale = 0.9 }):Play()
						end

						open()
					end
				end,
				Released = function()
					local v12 = card

					if v12.pressed == false then
						return
					end

					v12.pressed = false
					TweenService:Create(v12.scale, tweenInfo4, { Scale = 1 }):Play()
				end
			})

			local function setShown(shown: boolean)
				if v11.shown == shown then
					return
				end

				v11.shown = shown
				dailyPackOpen:SetEnabled(shown)
				local sign = model:FindFirstChild("Sign")
				local billboardGui = sign and sign:FindFirstChildWhichIsA("BillboardGui", true)

				if billboardGui then
					billboardGui.Enabled = not shown
				end

				if shown then
					Prices.refresh()
					v11.note.Text = ""
					card.pressed = false
					card.scale.Scale = 1
					showKeys(card, preferredInput())
					paintCard(card)

					for _, callback in v11.pictures do
						pcall(callback)
					end

					table.clear(v11.pictures)
					local currentCamera = workspace.CurrentCamera

					if currentCamera then
						fit(v11, currentCamera)
					end

					v11.scale.Scale = 0.6
					v11.gui.Enabled = true
					TweenService:Create(v11.scale, tweenInfo, { Scale = 1 }):Play()
				else
					local v12 = card

					if v12.pressed ~= false then
						v12.pressed = false
						TweenService:Create(v12.scale, tweenInfo4, { Scale = 1 }):Play()
					end

					local tween = TweenService:Create(v11.scale, tweenInfo2, { Scale = 0.6 })
					tween.Completed:Connect(function(p)
						if p == Enum.PlaybackState.Completed and not v11.shown then
							v11.gui.Enabled = false

							if flag then
								remake() -- inferred equivalent call
							end
						end
					end)
					tween:Play()
				end
			end
			dailyPackPrompt.PromptShown:Connect(function()
				setShown(true)
			end)
			dailyPackPrompt.PromptHidden:Connect(function()
				setShown(false)
			end)

			dailyPackPrompt.Triggered:Connect(function()
				local v12 = card

				if v12.pressed ~= true then
					v12.pressed = true
					TweenService:Create(v12.scale, tweenInfo3, { Scale = 0.9 }):Play()
				end

				open()
			end)
			dailyPackPrompt.TriggerEnded:Connect(function()
				local v12 = card

				if v12.pressed == false then
					return
				end

				v12.pressed = false
				TweenService:Create(v12.scale, tweenInfo4, { Scale = 1 }):Play()
			end)
			UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
				if v11.shown then
					showKeys(card, preferredInput())
				end
			end)
			Prices.changed:Connect(function(p: number)
				if p == DailyPack.PRODUCT_ID and v11.shown then
					paintCard(card)
				end
			end)
			LocalPlayer:GetAttributeChangedSignal(DailyPack.DAY):Connect(function()
				if v11.shown then
					paintCard(card)
				end
			end)

			local function follow()
				local parent

				if LocalPlayer:GetAttribute(Shop.RESTRICTED) ~= nil then
					parent = packZones
				end

				model.Parent = parent

				if v11.shown then
					paintCard(card)
				end
			end
			LocalPlayer:GetAttributeChangedSignal(Shop.RESTRICTED):Connect(follow)
			local parent

			if LocalPlayer:GetAttribute(Shop.RESTRICTED) ~= nil then
				parent = packZones
			end

			model.Parent = parent

			if v11.shown then
				paintCard(card)
			end

			local v12 = 0
			RunService.Heartbeat:Connect(function()
				local now = os.clock()

				if now - v12 < 0.25 then
					return
				end

				v12 = now
				local cframe = model:GetPivot() * objectSpace

				if (cframe.Position - board.Position).Magnitude > 0.05 then
					board.CFrame = cframe
				end

				local packOpening = script.Parent:FindFirstChild("PackOpening")
				local result

				if packOpening and packOpening:IsA("ModuleScript") then
					local success
					success, result = pcall(require, packOpening)

					if not success or type(result) ~= "table" then
						result = nil
					end
				end

				local primaryPart = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart
				local enabled = inLobby() -- inferred equivalent call

				if enabled then
					if LocalPlayer:GetAttribute(Shop.RESTRICTED) == nil or model.Parent == nil then
						enabled = false
					else
						enabled = not (result and result.isOpen and result.isOpen())

						if enabled then
							if primaryPart == nil then
								enabled = false
							else
								enabled = not onPlayZone(lobby, primaryPart.Position)
							end
						end
					end
				end

				if dailyPackPrompt.Enabled ~= enabled then
					dailyPackPrompt.Enabled = enabled
				end

				if v11.shown then
					local today = DailyPack.today(workspace:GetServerTimeNow())

					if LocalPlayer:GetAttribute(DailyPack.DAY) == today then
						paintCard(card)
					end
				end
			end)

			RunService.RenderStepped:Connect(function()
				local currentCamera = workspace.CurrentCamera

				if currentCamera and v11.gui.Enabled then
					fit(v11, currentCamera)
				end
			end)
		end)
	end
}