local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require((Shared:WaitForChild("Net")))
local ClubKits = require((Game:WaitForChild("ClubKits")))
local Clubs = require((Game:WaitForChild("Clubs")))
local parent = script.Parent.Parent
local ui = parent:WaitForChild("UI")
local Window = require((ui:WaitForChild("Window")))
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))
local KitStage = require((script.Parent:WaitForChild("KitStage")))
local Painter = require((script.Parent:WaitForChild("Painter")))

local Help = script.Parent:FindFirstChild("Help")
local result

if Help and Help:IsA("ModuleScript") then
	local success
	success, result = pcall(require, Help)

	if not success then
		result = nil
	end
else
	result = nil
end

local gamepadCursor = parent:FindFirstChild("GamepadCursor")
local result2

if gamepadCursor and gamepadCursor:IsA("ModuleScript") then
	local success
	success, result2 = pcall(require, gamepadCursor)

	if not success then
		result2 = nil
	end
else
	result2 = nil
end

local Bank = {}
Bank.RESTRICTED = "GiftsRestricted"
Bank.DROP_ATTR = "ClubDropSeen"
Bank.COINS_ATTR = "Coins"
Bank.REFRESH_EVERY = 30
Bank.SMALL_SCREEN = 500
Bank.CHIP_IN = 500
local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("fff9eb")
Color3.fromHex("2bffac")
local color3 = Color3.fromHex("d9a93b")

local LocalPlayer = Players.LocalPlayer

local v = nil

local function child(instance, ...)
	for _, childName in { ... } do
		if not instance then
			return nil
		end

		instance = instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(guiObject, text: string) -- 34 equivalent calls inferred from this helper
	if guiObject and (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) and guiObject.Text ~= text then
		guiObject.Text = text
	end
end

local function show(guiObject, visible: boolean) -- 42 equivalent calls inferred from this helper
	if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible ~= visible then
		guiObject.Visible = visible
	end
end

local function comma(p: number) -- 42 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

function Bank.left(p: number)
	local v2 = math.max(0, (math.floor(p)))

	if v2 >= 86400 then
		return string.format("%dD %dH", v2 // 86400, v2 % 86400 // 3600)
	end

	if v2 >= 3600 then
		return string.format("%dH %dM", v2 // 3600, v2 % 3600 // 60)
	end

	return string.format("%dM", (math.max(1, v2 // 60)))
end

local function myCoins() -- 11 equivalent calls inferred from this helper
	return tonumber(LocalPlayer:GetAttribute(Bank.COINS_ATTR)) or 0
end

function Bank.restricted(): boolean
	return LocalPlayer:GetAttribute(Bank.RESTRICTED) ~= false
end

local function held() -- 1 equivalent call inferred from this helper
	local attribute = tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_ATTR)) or 0

	if attribute <= 0 then
		return 0, 0, 0
	end

	return
		attribute,
		tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_MIN_ATTR)) or 0,
		tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_NEED_ATTR)) or 30
end

local function canGive() -- 2 equivalent calls inferred from this helper
	local v2 = tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_ATTR)) or 0

	if v2 <= 0 then
		v2 = 0
	else
		local _attribute = tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_MIN_ATTR)) or 0
		local _attribute2 = tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_NEED_ATTR)) or 30
	end

	return (math.max(0, myCoins() - v2)) -- inferred equivalent call
end

local function heldStops(p: number): boolean -- 4 equivalent calls inferred from this helper
	local v2, v3, v4 = held() -- inferred equivalent call
	local v5 = canGive() -- inferred equivalent call

	if v2 <= 0 or myCoins() < p or p <= v5 then -- inferred equivalent call
		return false
	end

	Alert.show(ClubKits.heldLine(v5, v3, v4), ClubKits.HELD_SHOW)
	return true
end

local function chipAmount()
	local v2 = tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_ATTR)) or 0

	if v2 <= 0 then
		v2 = 0
	else
		local _attribute = tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_MIN_ATTR)) or 0
		local _attribute2 = tonumber(LocalPlayer:GetAttribute(ClubKits.HELD_NEED_ATTR)) or 30
	end

	for _, v3 in { math.max(0, myCoins() - v2), myCoins() } do -- inferred equivalent call
		for i = #ClubKits.DONATE, 1, -1 do
			local v4 = ClubKits.DONATE[i]

			if v4 <= Bank.CHIP_IN and v4 <= v3 then
				return v4
			end
		end
	end

	return nil
end

local function ask(p: string, ...)
	local v2 = table.pack(...)
	local success, result3, v3 = pcall(function()
		return Net:Invoke(Clubs.ASK, p, table.unpack(v2, 1, v2.n))
	end)

	if success then
		return result3 == true, v3
	end

	warn("[ClubKits] " .. p .. ": " .. tostring(result3))
	return false, "Couldn't reach the server. Try again in a moment."
end

local labelSet = {}
local function pair(guiObject, label)
	if
		not guiObject
		or not label
		or not guiObject:IsA("GuiObject")
		or not label:IsA("TextLabel")
		or labelSet[label]
	then
		return
	end

	labelSet[label] = true
	local parent2 = label.Parent

	if label:GetAttribute("PairX") == nil then
		label:SetAttribute("PairX", label.Position.X.Scale)
		label:SetAttribute("PairW", label.Size.X.Scale)
	end

	local pairX = tonumber(label:GetAttribute("PairX")) or 0
	local pairW = tonumber(label:GetAttribute("PairW")) or 1
	local function fit()
		local x = parent2.AbsoluteSize.X

		if x <= 0 then
			return
		end

		local x2 = label.AnchorPoint.X

		if guiObject.Visible then
			local v2 = guiObject.AbsoluteSize.X / x
			local v3 = v2 * 0.25

			local v4 = pairX - x2 * pairW
			local v5 = math.max(0.05, pairW - v2 - v3)
			label.Position = UDim2.new(pairX + (1 - x2) * (v2 + v3), 0, label.Position.Y.Scale, 0)
			label.Size = UDim2.new(v5, 0, label.Size.Y.Scale, 0)
			local v6 = math.min(label.TextBounds.X / x, v5)
			guiObject.AnchorPoint = Vector2.new(0, 0.5)
			local v7

			if label.TextXAlignment == Enum.TextXAlignment.Left then
				v7 = v4
			elseif label.TextXAlignment == Enum.TextXAlignment.Right then
				v7 = v4 + pairW - v6 - v3 - v2
			else
				v7 = v4 + pairW / 2 - (v2 + v3 + v6) / 2
			end

			guiObject.Position = UDim2.new(math.max(v4, v7), 0, guiObject.Position.Y.Scale, 0)
		else
			label.Position = UDim2.new(pairX, 0, label.Position.Y.Scale, 0)
			label.Size = UDim2.new(pairW, 0, label.Size.Y.Scale, 0)
		end
	end
	parent2:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	guiObject:GetPropertyChangedSignal("Visible"):Connect(fit)
	fit()
end

Bank.pair = pair

local function coinLine(p) -- 5 equivalent calls inferred from this helper
	if p then
		pair(child(p, "Coin"), child(p, "Amount"))
	end

	return p
end

local function label(p, text: string, p2)
	setText(child(p, "Fill", "Label"), text) -- inferred equivalent call
	local image = child(p, "Fill", "Coin")

	if image and image:IsA("ImageLabel") then
		if image:GetAttribute("CoinImage") == nil then
			image:SetAttribute("CoinImage", image.Image)
			image:SetAttribute("CoinTint", image.ImageColor3)
		end

		local v2 = p2 == "rbxasset://textures/ui/common/robux.png"
		image.Image = v2 and "rbxasset://textures/ui/common/robux.png" or tostring(image:GetAttribute("CoinImage"))
		local imageColor = image:GetAttribute("CoinTint")

		if v2 then
			imageColor = color
		elseif typeof(imageColor) ~= "Color3" then
			imageColor = Color3.new(1, 1, 1)
		end

		image.ImageColor3 = imageColor
	end

	show(image, p2 ~= false) -- inferred equivalent call
end

local function robuxSign(label2)
	if not (label2 and label2:IsA("TextLabel") and label2.Parent) then
		return
	end

	local name = label2.Name .. "Robux"

	if label2.Parent:FindFirstChild(name) then
		return
	end

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxasset://textures/ui/common/robux.png"
	imageLabel.ImageColor3 = label2.TextColor3
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.ZIndex = label2.ZIndex
	imageLabel.AnchorPoint = Vector2.new(0, 0.5)

	local scale = label2.Size.Y.Scale
	imageLabel.Position = UDim2.new(0, 0, label2.Position.Y.Scale + (0.5 - label2.AnchorPoint.Y) * scale, 0)
	imageLabel.Size = UDim2.new(1, 0, scale * 0.95, 0)
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = imageLabel
	imageLabel.Parent = label2.Parent
	pair(imageLabel, label2)
end

local function plusAfter(parent2, onActivated)
	local label2 = child(parent2, "Amount")

	if not (label2 and label2:IsA("TextLabel")) then
		return nil
	end

	local plus = parent2:FindFirstChild("Plus")

	if plus then
		return plus
	end

	local StarterGui = game:GetService("StarterGui")
	local button = child(StarterGui, "GameUI", "Coins", "Plus")
	local button2 = child(parent2:FindFirstAncestorOfClass("ScreenGui"), "Coins", "Plus")

	if button and button:IsA("GuiButton") then
		button2 = button
	end

	if not (button2 and button2:IsA("GuiButton")) then
		return nil
	end

	local plus2 = button2:Clone()

	if button2 ~= button then
		plus2.BackgroundTransparency = 0
		local guiObject = child(plus2, "Fill")

		if guiObject and guiObject:IsA("GuiObject") then
			guiObject.BackgroundTransparency = 0
		end

		local label3 = child(plus2, "Fill", "Label")

		if label3 and label3:IsA("TextLabel") then
			label3.TextTransparency = 0
		end

		local uiScale = child(plus2, "Scale")

		if uiScale and uiScale:IsA("UIScale") then
			uiScale.Scale = 1
		end
	end

	plus2.Name = "Plus"
	plus2.Visible = false
	plus2.AnchorPoint = Vector2.new(0, 0.5)
	plus2.Size = UDim2.fromScale(1, 0.9)

	local v2 = label2.ZIndex - button2.ZIndex

	for _, guiObject in { plus2, unpack(plus2:GetDescendants()) } do
		if guiObject:IsA("GuiObject") then
			guiObject.ZIndex += v2
		end
	end

	local uiAspectRatioConstraint = plus2:FindFirstChildOfClass("UIAspectRatioConstraint")
		or Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = plus2

	local scale = parent2.Position.X.Scale
	local function place()
		local x = parent2.AbsoluteSize.X
		local y = parent2.AbsoluteSize.Y

		if x <= 0 or y <= 0 then
			return
		end

		local v3 = y * 0.9
		local v4 = v3 * 0.3
		local v5

		if label2.TextXAlignment == Enum.TextXAlignment.Right then
			v5 = x + v4
			local parent3 = parent2.Parent
			local v6 = not (parent3 and parent3:IsA("GuiObject")) and 0 or parent3.AbsoluteSize.X

			if v6 > 0 then
				local v7 = scale - (v3 + v4) / v6

				if math.abs(parent2.Position.X.Scale - v7) > 0.0001 then
					parent2.Position = UDim2.new(v7, 0, parent2.Position.Y.Scale, parent2.Position.Y.Offset)
				end
			end
		else
			local v6 = math.min(label2.TextBounds.X, label2.AbsoluteSize.X)
			local v7 = label2.AbsolutePosition.X - parent2.AbsolutePosition.X
			local v8 = v7 + v6

			if label2.TextXAlignment == Enum.TextXAlignment.Center then
				v8 = v7 + (label2.AbsoluteSize.X + v6) / 2
			end

			v5 = math.max(0, (math.min(v8 + v4, x - v3)))
		end

		local udim = UDim2.fromScale(v5 / x, 0.5)

		if plus2.Position ~= udim then
			plus2.Position = udim
		end
	end
	plus2.Parent = parent2
	parent2:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	label2:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	label2:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	label2:GetPropertyChangedSignal("TextBounds"):Connect(place)
	place()
	Button.bind(plus2, { onActivated = onActivated })
	return plus2
end

Bank.plusAfter = plusAfter

local function grey(button, flag: boolean, object, flag2: boolean?)
	if button and button:IsA("GuiButton") then
		button.Interactable = not flag or flag2 == true
		local v2 = child(button, "Fill")
		local function rest(p, p2: string, p3: number) -- 3 equivalent calls inferred from this helper
			if not p then
				return
			end

			if object then
				object:setRest(p, p2, p3)
			else
				p[p2] = p3
			end
		end

		rest(v2, "BackgroundTransparency", flag and 0.45 or 0) -- inferred equivalent call
		rest(child(v2, "Label"), "TextTransparency", flag and 0.5 or 0) -- inferred equivalent call
		rest(child(v2, "Coin"), "ImageTransparency", flag and 0.5 or 0) -- inferred equivalent call
	end
end

local function itemKit(value: string, home)
	local v2, v3 = string.match(value, "^(%a+):(.+)$")
	local v4 = {
		p = home.p,
		s = home.s,
		a = home.a,
		h = home.h,
		k = home.k,
		t = 0,
		l = home.l
	}

	if v2 == "pat" or v2 == "drop" or v2 == "champ" then
		local v5 = nil

		if v2 == "drop" then
			v5 = ClubKits.DROPS[ClubKits.dropOf(value) or 0]
		elseif v2 == "champ" then
			for _, v6 in ClubKits.CHAMPIONS or {} do
				if v6.id == v3 then
					v5 = v6
				end
			end
		else
			v5 = ClubKits.patternById(v3)
		end

		if not v5 then
			return nil
		end

		v4.p = v5.n

		if v4.a ~= v4.s then
			return v4
		end

		v4.a = ClubKits.contrast(v4.s)
		return v4
	end

	if v2 == "sleeve" then
		v4.l = ClubKits.withStyle(v4, ClubKits.LONG_SLEEVES, true)
		return v4
	end

	if ClubKits.styleOf and ClubKits.styleOf(value) then
		v4.l = ClubKits.withStyle(v4, ClubKits.styleOf(value).bit, true)
		return v4
	end

	if value == ClubKits.KEEPER_ITEM and ClubKits.keeperStart then
		return ClubKits.keeperStart(v4)
	end

	return nil
end

local function itemCrest(value: string, data)
	local v2, v3 = string.match(value, "^(%a+):(.+)$")
	local result3 = {
		sh = data.sh,
		fi = data.fi,
		c1 = data.c1,
		c2 = data.c2,
		fr = data.fr,
		tx = data.tx or ""
	}
	local v4 = {
		shape = { ClubKits.SHAPES, "sh", 1 },
		fill = { ClubKits.FILLS, "fi", 1 },
		frame = { ClubKits.FRAMES, "fr", 0 }
	}
	local v5 = v2 and v4[v2]

	if not v5 then
		return nil
	end

	for k, v6 in v5[1] do
		if v6.id == v3 then
			result3[v5[2]] = k
		end
	end

	return result3
end

local function itemArm(value: string) -- 2 equivalent calls inferred from this helper
	local v2 = string.match(value, "^arm:(.+)$")

	for k, v3 in ClubKits.ARMBANDS do
		if v3.id == v2 then
			return k
		end
	end

	return nil
end

function Bank.attach(data, data2)
	local v2 = child(LocalPlayer:FindFirstChildOfClass("PlayerGui"), "GameUI")

	if not v2 then
		local playerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
		v2 = playerGui and playerGui:WaitForChild("GameUI", 10)
	end

	local root = child(v2, "ClubBank")
	local root2 = child(v2, "ClubUnlock")
	local root3 = child(v2, "ClubDrop")

	if not (root and root2 and root3 and child(root, "Content", "Giving")) then
		return nil
	end

	local function club() -- 17 equivalent calls inferred from this helper
		local state = data.state()
		return state and state.club
	end

	local function lookNow() -- 11 equivalent calls inferred from this helper
		local v3 = club() -- inferred equivalent call
		return v3 and v3.look
	end

	local function owns(p: string): boolean -- 7 equivalent calls inferred from this helper
		if ClubKits.isFree(p) then
			return true
		end

		local v3 = lookNow() -- inferred equivalent call
		return v3 ~= nil and type(v3.own) == "table" and table.find(v3.own, p) ~= nil
	end

	local function priceOf(p: string) -- 4 equivalent calls inferred from this helper
		local v3 = ClubKits.tierOf(p) or 1
		local v4 = lookNow() -- inferred equivalent call

		if v4 then
			if type(v4.prices) == "table" then
				v4 = v4.prices[v3]
			else
				v4 = false
			end
		end

		return type(v4) ~= "number" and (ClubKits.TIER_PRICE[v3] or 0) or v4, v3
	end

	local function crestOf(p) -- 1 equivalent call inferred from this helper
		local look = p and p.look
		return look and look.crest
	end

	local function setup(folder, udim: UDim2, udim2: UDim2)
		local window = Window.new(folder, { startOpen = false, pop = child(folder, "Content") })

		if result2 and result2.addMenu then
			pcall(result2.addMenu, folder)
		end

		local content = child(folder, "Content")
		local result3

		if result then
			local success
			success, result3 = pcall(result.new, {
				header = child(content, "Header"),
				content = content,
				window = window,
				bind = function(button, onActivated)
					if button and button:IsA("GuiButton") then
						Button.bind(button, { onActivated = onActivated })
					end
				end
			})

			if not success then
				result3 = nil
			end
		end

		local function fit()
			local y = v2.AbsoluteSize.Y
			local size

			if y > 0 and y < Bank.SMALL_SCREEN then
				size = udim2
			else
				size = udim
			end

			if content.Size ~= size then
				content.Size = size
			end
		end
		v2:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		local y = v2.AbsoluteSize.Y
		local size

		if y > 0 then
			size = if y < Bank.SMALL_SCREEN then udim2 else udim
		else
			size = udim
		end

		if content.Size ~= size then
			content.Size = size
		end

		for _, image in folder:GetDescendants() do
			if not (image.Name == "Coin" and image:IsA("ImageLabel")) then
				continue
			end

			local amount = image.Parent
				and (image.Parent:FindFirstChild("Amount") or image.Parent:FindFirstChild("Label"))
			pair(image, amount)
		end

		return window, result3
	end

	local function bindButton(button, onActivated) -- 12 equivalent calls inferred from this helper
		if button and button:IsA("GuiButton") then
			Button.bind(button, { onActivated = onActivated })
		end
	end

	local win, help2 = setup(root, UDim2.fromScale(0.8, 0.78), UDim2.fromScale(0.97, 0.9))
	local v3 = child(root, "Content")
	local v4 = child(v3, "Header")
	local v5 = child(v4, "Title")
	local v6 = not v5 and 0.02 or v5.Position.X.Scale
	local v7 = child(v3, "Top")
	local v8 = child(v7, "Goal")
	local v9 = child(v3, "Giving")
	local v10 = {}

	for k in ClubKits.FUNDS do
		robuxSign(child(v9, "Fund" .. k, "Fill", "Price", "Label"))
	end

	local v11 = child(v3, "TopBackers")
	local parent2 = child(v11, "List")
	local v12 = child(parent2, "Template")
	local clones = {}

	if v12 then
		v12.Visible = false

		for i = 1, ClubKits.BACKERS_SHOWN do
			local clone = v12:Clone()
			clone.Name = "Row" .. i
			clone.LayoutOrder = i
			win:adopt(clone, v12)
			clone.Visible = false
			clone.Parent = parent2
			coinLine(child(clone, "Given")) -- inferred equivalent call
			clones[i] = clone
		end
	end

	local v13 = {
		mode = "bank",
		id = nil,
		view = nil,
		token = 0,
		busy = false,
		readAt = 0
	}

	local function paintBackers(clones2, p, guiObject)
		local v14 = type(p) ~= "table" and {} or p

		for k, item in clones2 do
			local v15 = v14[k]
			show(item, v15 ~= nil) -- inferred equivalent call

			if not v15 then
				continue
			end

			local v16 = child(item, "Rank")

			if k <= ClubKits.STARS then
				setText(v16, "★") -- inferred equivalent call

				if v16 then
					v16.TextColor3 = color3
				end
			else
				setText(v16, tostring(k)) -- inferred equivalent call

				if v16 then
					local textColor

					if clones2 == clones then
						textColor = color
					else
						textColor = color2
					end

					v16.TextColor3 = textColor
				end
			end

			local v17 = child(item, "Head")
			local u = tonumber(v15.u)

			if v17 and u then
				local image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", u)

				if v17.Image ~= image then
					v17.Image = image
				end
			end

			local v18 = (type(v15.d) ~= "string" or v15.d == "") and "Player" or v15.d
			setText(child(item, "Name"), string.upper(v18)) -- inferred equivalent call
			show(child(item, "Fan"), v15.f == true) -- inferred equivalent call
			setText(child(item, "Given", "Amount"), comma(tonumber(v15.c) or 0)) -- inferred equivalent call
		end

		show(guiObject, #v14 == 0) -- inferred equivalent call
	end

	local function paintGoal(p, goal: string?, coins: number, p2: number, p3, p4: string)
		local visible = goal ~= nil

		for _, v14 in { "IconBox", "Label", "Name", "Kind", "Bar", "Count" } do
			show(child(p, v14), visible) -- inferred equivalent call
		end

		if not goal then
			return
		end

		local visible2 = goal == ClubKits.SLOTS_GOAL
		setText(child(p, "Name"), visible2 and "+5 MEMBER SLOTS" or string.upper(ClubKits.itemName(goal))) -- inferred equivalent call
		setText(child(p, "Kind"), visible2 and "MEMBERS" or string.upper(ClubKits.itemKind(goal))) -- inferred equivalent call
		local v14 = child(p, "Bar", "Fill")

		if v14 then
			v14.Size = UDim2.fromScale(not (p2 > 0) and 1 or math.clamp(coins / p2, 0, 1), 1)
		end

		setText(child(p, "Count"), string.format("%s / %s", comma(math.min(coins, p2)), comma(p2))) -- inferred equivalent call

		local v15 = child(p, "IconBox", "Icon")
		local slotsIcon = child(p, "IconBox", "SlotsIcon")

		if visible2 and not slotsIcon and v15 then
			slotsIcon = Instance.new("ImageLabel")
			slotsIcon.Name = "SlotsIcon"
			slotsIcon.BackgroundTransparency = 1
			slotsIcon.AnchorPoint = v15.AnchorPoint
			slotsIcon.Position = v15.Position
			slotsIcon.Size = v15.Size
			slotsIcon.ZIndex = v15.ZIndex
			slotsIcon.ScaleType = Enum.ScaleType.Fit
			slotsIcon.Image = "rbxassetid://99922678597187"
			slotsIcon.Parent = v15.Parent
		end

		show(slotsIcon, visible2) -- inferred equivalent call
		show(v15, not visible2) -- inferred equivalent call

		if visible2 then
			return
		end

		local look = p3 and p3.look
		local home = look and look.home
		local v16 = home and itemKit(goal, home)

		if v16 then
			data2.kit(v15, v16, p4, 0)
			return
		end

		local v17 = crestOf(p3) -- inferred equivalent call
		local v18 = v17 and itemCrest(goal, v17)
		local k = itemArm(goal) -- inferred equivalent call

		if v18 then
			data2.crest(v15, v18, false, 1, p4, 0)
		elseif k then
			data2.arm(v15, k, not (p3 and Clubs.validColor(p3.color)) and 1 or p3.color, 1, p4, 0)
		end
	end

	local function paintBank()
		local view = v13.view
		local visible = view == nil
		show(child(v3, "Loading"), visible) -- inferred equivalent call
		show(v7, not visible) -- inferred equivalent call
		show(v11, not visible) -- inferred equivalent call
		local v14 = v13.mode == "donate"

		if help2 then
			help2:show(not visible and (v14 and "donate" or "bankwin") or nil)
		end

		if visible then
			show(v9, false) -- inferred equivalent call
			show(child(v3, "Blocked"), false) -- inferred equivalent call
			show(child(v3, "Owner"), false) -- inferred equivalent call
			setText(child(v3, "Note"), "") -- inferred equivalent call
		else
			local name = string.upper((tostring(view.name or "")))
			setText(v5, not v14 and "CLUB BANK" or "DONATE TO " .. name) -- inferred equivalent call

			local v15 = child(v4, "Crest")
			local v16

			if v14 then
				v16 = ClubKits.unpackCrest(view.crest)
			end

			show(v15, v16 ~= nil) -- inferred equivalent call

			if v16 and v15 then
				data2.crest(v15, v16, (v16.tx or "") ~= "", 1, "bank", 0)
				setText(child(v15, "Letters"), v16.tx or "") -- inferred equivalent call
			end

			if v5 then
				local v17 = v6

				if v16 and v15 and v4.AbsoluteSize.X > 0 then
					v17 = (v15.AbsolutePosition.X + v15.AbsoluteSize.X - v4.AbsolutePosition.X) / v4.AbsoluteSize.X + 0.01
				end

				v5.Position = UDim2.new(v17, 0, v5.Position.Y.Scale, 0)
			end

			setText(child(v7, "Kicker"), "IN THE BANK") -- inferred equivalent call
			setText(child(v7, "Balance", "Amount"), comma(view.coins or 0)) -- inferred equivalent call
			local state = data.state()
			local club2

			if state and state.club and state.club.id == view.id then
				club2 = state.club
			end

			local v17 = not (club2 and club2.look) and {
				color = view.color,
				look = {
					home = view.home,
					crest = ClubKits.unpackCrest(view.crest)
				}
			} or club2

			paintGoal(v8, view.goal, view.coins or 0, view.price or 0, v17, "bank")

			show(child(v7, "None"), false) -- inferred equivalent call

			local visible2 = view.restricted == true or Bank.restricted()
			show(v9, not visible2) -- inferred equivalent call
			show(child(v3, "Blocked"), visible2) -- inferred equivalent call
			setText(child(v3, "Blocked"), "GIVING TO CLUBS ISN'T AVAILABLE ON YOUR ACCOUNT") -- inferred equivalent call

			if not visible2 then
				local v18 = myCoins() -- inferred equivalent call
				setText(child(v9, "Have"), "YOU HAVE " .. comma(v18)) -- inferred equivalent call

				for k, v19 in ClubKits.DONATE do
					local v20 = child(v9, "Give" .. k)
					label(v20, comma(v19), true) -- inferred equivalent call

					local v21 = v13.busy

					if not v21 then
						if v18 < v19 then
							v21 = true
						else
							v21 = canGive() < v19 -- inferred equivalent call
						end
					end

					grey(v20, v21, win, not v13.busy)
				end

				for k, v19 in ClubKits.FUNDS do
					local v20 = child(v9, "Fund" .. k)
					setText(child(v20, "Fill", "Amount"), comma(v19.coins)) -- inferred equivalent call
					setText(child(v20, "Fill", "Price", "Label"), comma(v19.robux)) -- inferred equivalent call
				end
			end

			setText( -- inferred equivalent call
				child(v3, "Note"),
				not v14 and "ONLY THE OWNER SPENDS THE BANK, AND COINS CAN'T BE TAKEN OUT" or string.format(
					"COINS GO TO %s'S CLUB BANK, AND ONLY ITS OWNER CAN SPEND THEM",
					name
				)
			)

			show(child(v3, "Owner"), not v14 and view.owner == true) -- inferred equivalent call

			setText(child(v11, "Resets"), "RESETS IN " .. Bank.left((view.resets or 0) - (os.clock() - v13.readAt))) -- inferred equivalent call
			paintBackers(clones, view.top, child(v11, "Empty"))
		end
	end

	local function readBank(id: string) -- 4 equivalent calls inferred from this helper
		v13.token += 1
		local token = v13.token
		task.spawn(function()
			local v14, view = ask(ClubKits.BANK_OPEN, id)

			if token ~= v13.token or not win:isOpen() then
				return
			end

			if v14 and type(view) == "table" then
				v13.view = view
				v13.readAt = os.clock()
				paintBank()
			elseif v13.view == nil then
				Alert.show(type(view) ~= "string" and "Couldn't reach the server. Try again in a moment." or view)
				win:close()
			end
		end)
	end

	local function openBankWindow(mode: string, id: string) -- 5 equivalent calls inferred from this helper
		if v13.id ~= id or v13.mode ~= mode then
			v13.view = nil
		end

		v13.mode = mode
		v13.id = id
		paintBank()

		if not win:isOpen() then
			win:open()
		end

		readBank(id) -- inferred equivalent call
	end

	local root4 = child(v2, "ClubGive")
	local win2 = nil
	local v14 = nil

	if root4 and child(root4, "Content", "Fill", "Give") then
		win2 = setup(root4, UDim2.fromScale(0.3, 0.34), UDim2.fromScale(0.5, 0.56))
		local v15 = child(root4, "Content", "Fill")
		local v16 = child(v15, "Give")
		local function fn()
			local v17 = v14
			v14 = nil
			win2:close()

			if v17 then
				v17()
			end
		end

		bindButton(v16, fn) -- inferred equivalent call
		local v17 = child(v15, "Cancel")
		local function fn2()
			v14 = nil
			win2:close()
		end

		bindButton(v17, fn2) -- inferred equivalent call
		local button = child(root4, "Content", "Header", "CloseButton")

		if button and button:IsA("GuiButton") then
			button.Activated:Connect(function()
				v14 = nil
			end)
		end
	end

	local function confirmGive(p: number, p2: string, p3: string?, fn)
		if not win2 then
			fn()
			return
		end

		local v15 = club() -- inferred equivalent call
		local v16

		if v15 and v15.id == p2 then
			v16 = string.format("Give %s coins to your club's bank? You can't take them back.", comma(p)) -- inferred equivalent call
		elseif p3 and p3 ~= "" then
			v16 = string.format("Give %s coins to %s? You can't take them back.", comma(p), p3) -- inferred equivalent call
		else
			v16 = string.format("Give %s coins to this club? You can't take them back.", comma(p)) -- inferred equivalent call
		end

		setText(child(root4, "Content", "Fill", "Text"), v16) -- inferred equivalent call
		setText(child(root4, "Content", "Fill", "Give", "Fill", "Label"), "GIVE " .. comma(p)) -- inferred equivalent call
		v14 = fn

		if not win2:isOpen() then
			win2:open()
		end
	end

	for k, v15 in ClubKits.DONATE do
		local v16 = child(v9, "Give" .. k)
		local function fn()
			local id = v13.id

			if not id or not v13.view or v13.busy then
				return
			end

			if myCoins() < v15 then -- inferred equivalent call
				Alert.show("You don't have enough coins.")
				return
			end

			if heldStops(v15) then -- inferred equivalent call
				return
			end

			confirmGive(v15, id, string.upper((tostring(v13.view.name or ""))), function()
				if v13.id ~= id or v13.busy or not win:isOpen() then
					return
				end

				if myCoins() < v15 then -- inferred equivalent call
					Alert.show("You don't have enough coins.")
					return
				end

				if heldStops(v15) then -- inferred equivalent call
					return
				end

				v13.busy = true
				paintBank()
				task.spawn(function()
					local v17, view = ask(ClubKits.BANK_DONATE, id, v15)
					v13.busy = false

					if v17 and type(view) == "table" then
						v13.view = view
						v13.readAt = os.clock()
						Alert.show(string.format("You gave %s coins to the club.", comma(v15))) -- inferred equivalent call
					else
						Alert.show(type(view) ~= "string" and "Couldn't reach the server. Try again in a moment." or view)
					end

					if win:isOpen() then
						paintBank()
					end
				end)
			end)
		end

		bindButton(v16, fn) -- inferred equivalent call
	end

	for k in ClubKits.FUNDS do
		local v15 = child(v9, "Fund" .. k)
		local function fn()
			local id = v13.id

			if id and v13.view then
				task.spawn(function()
					local v16, v17 = ask(ClubKits.BANK_BUY, id, "funds", k)

					if not v16 then
						Alert.show(type(v17) ~= "string" and "Couldn't reach the server. Try again in a moment." or v17)
					end
				end)
			end
		end

		bindButton(v15, fn) -- inferred equivalent call
	end

	local win3, help3 = setup(root2, UDim2.fromScale(0.5, 0.56), UDim2.fromScale(0.8, 0.86))
	local v15 = child(root2, "Content")
	local viewportFrame = child(v15, "Picture", "View")
	local v16

	if viewportFrame and viewportFrame:IsA("ViewportFrame") then
		v16 = KitStage.new(viewportFrame, 1)
	else
		v16 = nil
	end

	local v17 = child(v15, "Rows")

	local v18 = v17 and { Position = v17.Position, Size = v17.Size } or nil

	local v19 = v17
		and {
			Position = UDim2.new(v17.Position.X.Scale, 0, 0.24, 0),
			Size = UDim2.new(v17.Size.X.Scale, 0, 0.5, 0)
		}
		or nil

	for i = 1, 4 do
		coinLine(child(v17, "R" .. i, "Value")) -- inferred equivalent call
	end

	local v20 = {
		item = nil,
		fresh = nil,
		token = 0,
		left = nil,
		right = nil,
		slots = nil
	}

	local function row(p: number, value: string?, p2: number?, value2: number?)
		local v21 = child(v17, "R" .. p)
		show(v21, value ~= nil or value2 ~= nil) -- inferred equivalent call
		setText(child(v21, "Label"), value or "") -- inferred equivalent call
		show(child(v21, "Label"), value2 == nil) -- inferred equivalent call
		show(child(v21, "Value"), p2 ~= nil and value2 == nil) -- inferred equivalent call

		if p2 then
			setText(child(v21, "Value", "Amount"), comma(p2)) -- inferred equivalent call
		end

		local v22 = child(v21, "Bar")
		show(v22, value2 ~= nil) -- inferred equivalent call
		local v23 = value2 and child(v22, "Fill")

		if v23 then
			v23.Size = UDim2.fromScale(math.clamp(value2, 0, 1), 1)
		end
	end

	local function setButton(p: string, text: string?, p2, fn) -- 23 equivalent calls inferred from this helper
		local v21 = child(v15, "Buttons", p)
		show(v21, text ~= nil) -- inferred equivalent call

		if text then
			label(v21, text, p2)
			grey(v21, false, win3)
		end

		if p == "Left" then
			v20.left = fn
		else
			v20.right = fn
		end
	end

	local function bankNow() -- 3 equivalent calls inferred from this helper
		local v21 = club() -- inferred equivalent call
		local fresh = v20.fresh

		if fresh and v21 and fresh.id == v21.id then
			return fresh.coins or 0, fresh.goal
		end

		local bk = v21 and v21.look and v21.look.bk

		if type(bk) == "table" then
			return bk.coins or 0, bk.goal
		end

		return 0, nil
	end

	local function fn() end
	local function fn2() end

	local function buy(p: string, p2: string) -- 11 equivalent calls inferred from this helper
		local v21 = club() -- inferred equivalent call

		if not v21 then
			return
		end

		task.spawn(function()
			local v22, v23 = ask(ClubKits.BANK_BUY, v21.id, p, p2)

			if not v22 then
				Alert.show(type(v23) ~= "string" and "Couldn't reach the server. Try again in a moment." or v23)
			end
		end)
	end

	local function chipIn(id: string)
		local v21 = chipAmount()

		if not v21 then
			Alert.show("You don't have enough coins.")
			return
		end

		if heldStops(v21) then -- inferred equivalent call
			return
		end

		confirmGive(v21, id, nil, function()
			if myCoins() < v21 then -- inferred equivalent call
				Alert.show("You don't have enough coins.")
				return
			end

			if heldStops(v21) then -- inferred equivalent call
				return
			end

			task.spawn(function()
				local v22, v23 = ask(ClubKits.BANK_DONATE, id, v21)

				if v22 and type(v23) == "table" then
					v20.fresh = v23
					Alert.show(string.format("You gave %s coins to the club.", comma(v21))) -- inferred equivalent call

					if v13.id == id and win:isOpen() then
						v13.view = v23
						v13.readAt = os.clock()
						paintBank()
					end
				else
					Alert.show(type(v23) ~= "string" and "Couldn't reach the server. Try again in a moment." or v23)
				end

				if win3:isOpen() then
					fn2()
				end
			end)
		end)
	end

	local function nextSlots(p) -- 2 equivalent calls inferred from this helper
		local ms = p and p.ms

		if type(ms) ~= "table" or ms.on ~= true or not p.bank then
			return nil, nil
		end

		local v21 = (tonumber(ms.n) or 0) + 1
		local v22 = ClubKits.SLOTS and ClubKits.SLOTS[v21]

		if not v22 then
			v21 = nil
		end

		return v21, v22
	end

	local function paintSlots()
		local v21 = club() -- inferred equivalent call
		local v22 = lookNow() -- inferred equivalent call
		local slots, v23 = nextSlots(v22) -- inferred equivalent call

		if not v21 or not slots or not v23 or slots ~= v20.slots then
			fn()
			return
		end

		local amOwner = data.amOwner()
		local v24

		if v23.id == 0 then
			v24 = false
		else
			v24 = not Bank.restricted()
		end

		local v25 = club() -- inferred equivalent call
		local fresh = v20.fresh
		local v26

		if fresh and v25 and fresh.id == v25.id then
			v26 = fresh.coins or 0
			local _goal = fresh.goal
		else
			local bk = v25 and v25.look and v25.look.bk

			if type(bk) == "table" then
				v26 = bk.coins or 0
				local _goal = bk.goal
			else
				v26 = 0
			end
		end

		setText(child(v15, "Header", "Title"), "+5 MEMBER SLOTS") -- inferred equivalent call

		if help3 then
			help3:show(nil)
		end

		setText( -- inferred equivalent call
			child(v15, "Text"),
			amOwner and "Room for 5 more members in the club." or "Room for 5 more members. Only the owner can spend the bank. Chip in, or gift it to the club."
		)

		show(child(v15, "Text"), true) -- inferred equivalent call

		if v17 and v18 then
			v17.Position = v18.Position
			v17.Size = v18.Size
		end

		local coins = v23.coins
		local v27 = club() -- inferred equivalent call
		local fresh2 = v20.fresh
		local goal

		if fresh2 and v27 and fresh2.id == v27.id then
			local _coins = fresh2.coins or 0
			goal = fresh2.goal
		else
			local bk = v27 and v27.look and v27.look.bk

			if type(bk) == "table" then
				local _coins = bk.coins or 0
				goal = bk.goal
			end
		end

		local v28

		if goal == nil then
			v28 = false
		else
			v28 = goal == ClubKits.SLOTS_GOAL
		end

		row(1, string.format("UP TO %d MEMBERS", Clubs.maxFor(slots)), nil)
		row(2, "PRICE", coins)
		row(3, nil, nil, not (coins > 0) and 1 or v26 / coins)

		if amOwner then
			row(4, "CLUB BANK", v26)
		else
			row(4, not Bank.restricted() and "YOU HAVE" or nil, myCoins()) -- inferred equivalent call
		end

		local id = v21.id
		local v29 = chipAmount()
		local function robuxButton(p: string) -- 3 equivalent calls inferred from this helper
			local function fn3()
				buy("slots", slots) -- inferred equivalent call
			end

			setButton("Right", p .. " " .. comma(v23.robux), "rbxasset://textures/ui/common/robux.png", fn3) -- inferred equivalent call
		end
		local function chipOrNot()
			if v29 and not Bank.restricted() then
				local function fn3()
					chipIn(id)
				end

				setButton("Left", "CHIP IN " .. comma(v29), true, fn3) -- inferred equivalent call
			else
				setButton("Left", "NOT NOW", false, fn) -- inferred equivalent call
			end
		end

		if amOwner then
			if coins <= v26 then
				setButton("Left", "NOT NOW", false, fn) -- inferred equivalent call
				local text = "BUY FOR " .. comma(coins) -- inferred equivalent call

				local function fn3()
					data.act(ClubKits.BANK_SLOTS, { slots }, true, function()
						data.notice(string.format("The club can have %d members now.", Clubs.maxFor(slots)))
						fn()
					end, nil, { button = child(v15, "Buttons", "Right"), text = "BUYING..." })
				end

				setButton("Right", text, true, fn3) -- inferred equivalent call
			elseif v28 then
				chipOrNot()

				if v24 then
					robuxButton("BUY NOW") -- inferred equivalent call
				else
					show(child(v15, "Buttons", "Right"), false) -- inferred equivalent call

					v20.right = nil
				end
			else
				local function fn3()
					data.act(ClubKits.BANK_GOAL, { ClubKits.SLOTS_GOAL }, true, function()
						data.notice("The club is saving for +5 member slots.")
						v20.fresh = nil
						fn2()
					end)
				end

				setButton("Left", "SAVE FOR IT", false, fn3) -- inferred equivalent call

				if v24 then
					robuxButton("BUY NOW") -- inferred equivalent call
				else
					setButton("Right", "NOT NOW", false, fn) -- inferred equivalent call
				end
			end
		elseif Bank.restricted() then
			show(child(v15, "Buttons", "Left"), false) -- inferred equivalent call

			v20.left = nil
			setButton("Right", "OK", false, fn) -- inferred equivalent call
		else
			chipOrNot()

			if v24 then
				robuxButton("GIFT IT") -- inferred equivalent call
			else
				show(child(v15, "Buttons", "Right"), false) -- inferred equivalent call

				v20.right = nil
			end
		end

		show(child(v15, "Picture", "Icon"), false) -- inferred equivalent call
		show(viewportFrame, v22.home ~= nil) -- inferred equivalent call

		if v16 then
			if v22.home then
				v16:set(1, ClubKits.packKit(v22.home), true)
			else
				v16:clear()
			end
		end
	end

	fn2 = function()
		if v20.slots then
			paintSlots()
			return
		end

		local item = v20.item
		local v21 = club() -- inferred equivalent call
		local v22 = lookNow() -- inferred equivalent call

		if not (item and v21 and v22 and v22.bank) then
			fn()
			return
		end

		if owns(item) then -- inferred equivalent call
			fn()
			return
		end

		local amOwner = data.amOwner()
		local restricted = Bank.restricted()
		local v23, v24 = priceOf(item) -- inferred equivalent call
		local v25, v26 = bankNow() -- inferred equivalent call
		local v27 = v26 == item
		local v28 = string.upper(ClubKits.itemName(item))
		local v29 = child(v15, "Header", "Title")
		local v30

		if amOwner then
			v30 = "UNLOCK " .. v28
		else
			v30 = v28 .. " IS LOCKED"
		end

		setText(v29, v30) -- inferred equivalent call

		if help3 then
			help3:show("unlock")
		end

		local v31 = not amOwner
			and (restricted and "Only the owner can spend the bank." or v27 and "Only the owner can spend the bank. Chip in, or finish it for the club now." or "Only the owner can spend the bank. Chip in, or gift it to the club now.")
			or nil
		setText(child(v15, "Text"), v31 or "") -- inferred equivalent call
		show(child(v15, "Text"), v31 ~= nil) -- inferred equivalent call

		if v17 and v18 and v19 then
			local position = if v31 then v18.Position else v19.Position
			v17.Position = position
			local size = if v31 then v18.Size else v19.Size
			v17.Size = size
		end

		if amOwner or not v27 then
			row(1, "PRICE", v23)
			row(2, "CLUB BANK", v25)
			row(3, nil, nil, not (v23 > 0) and 1 or v25 / v23)
			row(4, v25 < v23 and "STILL NEEDED" or nil, v23 - v25)

			if not (amOwner or restricted) then
				row(4, "YOU HAVE", myCoins()) -- inferred equivalent call
			end
		else
			row(1, "SAVING FOR " .. v28, nil)
			row(2, nil, nil, not (v23 > 0) and 1 or v25 / v23)
			row(3, string.format("%s / %s", comma(math.min(v25, v23)), comma(v23)), nil) -- inferred equivalent call
			row(4, not restricted and "YOU HAVE" or nil, myCoins()) -- inferred equivalent call
		end

		local v32 = ClubKits.UNLOCK[v24]
		local v43

		if v27 then
			local _
			_, v43 = ClubKits.finishPrice(v24, v23, v25)
		end

		local id = v21.id
		local v44 = chipAmount()

		if amOwner then
			if v23 <= v25 then
				setButton("Left", "NOT NOW", false, fn) -- inferred equivalent call
				local text = "UNLOCK FOR " .. comma(v23) -- inferred equivalent call

				local function fn3()
					data.act(ClubKits.BANK_UNLOCK, { item }, true, function()
						fn()
					end, nil, { button = child(v15, "Buttons", "Right"), text = "UNLOCKING..." })
				end

				setButton("Right", text, true, fn3) -- inferred equivalent call
			elseif restricted then
				setButton("Left", "NOT NOW", false, fn) -- inferred equivalent call

				if v27 then
					show(child(v15, "Buttons", "Right"), false) -- inferred equivalent call

					v20.right = nil
				else
					local function fn3()
						data.act(ClubKits.BANK_GOAL, { item }, true, function()
							data.notice("The club is saving for " .. ClubKits.itemName(item) .. ".")
							fn()
						end)
					end

					setButton("Right", "SAVE FOR IT", false, fn3) -- inferred equivalent call
				end
			elseif v27 then
				if v44 then
					local function fn3()
						chipIn(id)
					end

					setButton("Left", "CHIP IN " .. comma(v44), true, fn3) -- inferred equivalent call
				else
					setButton("Left", "NOT NOW", false, fn) -- inferred equivalent call
				end

				if v43 then
					local function fn3()
						buy("finish", item) -- inferred equivalent call
					end

					setButton("Right", "FINISH NOW " .. comma(v43), "rbxasset://textures/ui/common/robux.png", fn3) -- inferred equivalent call
				else
					local function fn3()
						buy("unlock", item) -- inferred equivalent call
					end

					setButton( -- inferred equivalent call
						"Right",
						"UNLOCK NOW " .. comma(v32 and v32.robux or 0), -- inferred equivalent call
						"rbxasset://textures/ui/common/robux.png",
						fn3
					)
				end
			else
				local function fn3()
					data.act(ClubKits.BANK_GOAL, { item }, true, function()
						data.notice("The club is saving for " .. ClubKits.itemName(item) .. ".")
						v20.fresh = nil
						fn2()
					end)
				end

				setButton("Left", "SAVE FOR IT", false, fn3) -- inferred equivalent call

				local function fn4()
					buy("unlock", item) -- inferred equivalent call
				end

				setButton( -- inferred equivalent call
					"Right",
					"UNLOCK NOW " .. comma(v32 and v32.robux or 0), -- inferred equivalent call
					"rbxasset://textures/ui/common/robux.png",
					fn4
				)
			end
		elseif restricted then
			show(child(v15, "Buttons", "Left"), false) -- inferred equivalent call

			v20.left = nil
			setButton("Right", "OK", false, fn) -- inferred equivalent call
		else
			if v44 then
				local function fn3()
					chipIn(id)
				end

				setButton("Left", "CHIP IN " .. comma(v44), true, fn3) -- inferred equivalent call
			else
				setButton("Left", "NOT NOW", false, fn) -- inferred equivalent call
			end

			if v27 and v43 then
				local function fn3()
					buy("finish", item) -- inferred equivalent call
				end

				setButton("Right", "FINISH IT " .. comma(v43), "rbxasset://textures/ui/common/robux.png", fn3) -- inferred equivalent call
			else
				local function fn3()
					buy("unlock", item) -- inferred equivalent call
				end

				setButton( -- inferred equivalent call
					"Right",
					"GIFT IT " .. comma(v32 and v32.robux or 0), -- inferred equivalent call
					"rbxasset://textures/ui/common/robux.png",
					fn3
				)
			end
		end

		local parent3 = child(v15, "Picture", "Icon")
		local v46 = v22.home and itemKit(item, v22.home)
		show(viewportFrame, v46 ~= nil) -- inferred equivalent call
		show(parent3, v46 == nil) -- inferred equivalent call

		if v46 then
			if v16 then
				v16:set(1, ClubKits.packKit(v46), true)
			end
		else
			if v16 then
				v16:clear()
			end

			local v47 = v22.crest and itemCrest(item, v22.crest)
			local k = itemArm(item) -- inferred equivalent call

			if parent3 then
				local v49 = parent3:FindFirstChildOfClass("UIAspectRatioConstraint")

				if not v49 then
					v49 = Instance.new("UIAspectRatioConstraint")
					v49.Parent = parent3
				end

				v49.AspectRatio = v47 and 32 / 37 or 2
			end

			if v47 then
				data2.crest(parent3, v47, (v47.tx or "") ~= "", 2, "bank", 0)
			elseif k then
				data2.arm(parent3, k, not Clubs.validColor(v21.color) and 1 or v21.color, 2, "bank", 0)
			end
		end
	end

	fn = function()
		v20.item = nil
		v20.slots = nil
		v20.token += 1

		if v16 then
			v16:clear()
		end

		if win3:isOpen() then
			win3:close()
		end
	end

	local function openUnlock(goal: string)
		local v21 = club() -- inferred equivalent call
		local v22 = lookNow() -- inferred equivalent call

		if v21 and v22 and v22.bank and ClubKits.isItem(goal) and not owns(goal) then -- inferred equivalent call
			v20.item = goal
			v20.slots = nil
			v20.fresh = nil
			v20.token += 1
			local token = v20.token
			fn2()

			if not win3:isOpen() then
				win3:open()
			end

			task.spawn(function()
				local v23, fresh = ask(ClubKits.BANK_OPEN, v21.id)

				if token == v20.token and v23 and type(fresh) == "table" then
					v20.fresh = fresh
					fn2()
				end
			end)
		end
	end

	local function fn3()
		if v20.left then
			v20.left()
		end
	end

	bindButton(child(v15, "Buttons", "Left"), fn3) -- inferred equivalent call

	local function fn4()
		if v20.right then
			v20.right()
		end
	end

	bindButton(child(v15, "Buttons", "Right"), fn4) -- inferred equivalent call

	local button = child(v15, "Header", "CloseButton")

	if button and button:IsA("GuiButton") then
		button.Activated:Connect(function()
			task.defer(fn)
		end)
	end

	local win4 = setup(root3, UDim2.fromScale(0.7, 0.62), UDim2.fromScale(0.95, 0.88))
	local v21 = child(root3, "Content")
	local viewportFrame2 = child(v21, "Stage", "View")
	local v22

	if viewportFrame2 and viewportFrame2:IsA("ViewportFrame") then
		v22 = KitStage.new(viewportFrame2, 2)
	else
		v22 = nil
	end

	local v23 = { n = nil, ends = 0, left = nil, right = nil }
	coinLine(child(v21, "Price", "Coins")) -- inferred equivalent call
	robuxSign(child(v21, "Price", "Robux"))

	local function fn5() end

	local function dropButton(p: string, text: string?, p2, fn6) -- 12 equivalent calls inferred from this helper
		local v24 = child(v21, "Buttons", p)
		show(v24, text ~= nil) -- inferred equivalent call

		if text then
			label(v24, text, p2)
		end

		if p == "Left" then
			v23.left = fn6
		else
			v23.right = fn6
		end
	end

	local function paintDrop()
		local n = v23.n
		local v24 = n and ClubKits.DROPS[n]
		local v25 = club() -- inferred equivalent call
		local v26 = lookNow() -- inferred equivalent call

		if not (v24 and v25 and v26 and v26.bank) then
			fn5()
			return
		end

		local v27 = "drop:" .. v24.id
		local v28 = priceOf(v27) -- inferred equivalent call
		local v29 = ClubKits.UNLOCK[ClubKits.DROP_TIER]
		setText(child(v21, "Name"), string.upper(v24.name)) -- inferred equivalent call
		setText(child(v21, "Text"), v24.text) -- inferred equivalent call
		local v30 = v23.ends - workspace:GetServerTimeNow()
		setText(child(v21, "Ends", "Label"), "ENDS IN " .. Bank.left(v30)) -- inferred equivalent call
		setText(child(v21, "Price", "Coins", "Amount"), comma(v28)) -- inferred equivalent call
		setText(child(v21, "Price", "Robux"), comma(v29.robux)) -- inferred equivalent call
		local amOwner = data.amOwner()
		local restricted = Bank.restricted()
		local v31, v32 = bankNow() -- inferred equivalent call
		local id = v25.id

		if owns(v27) then -- inferred equivalent call
			show(child(v21, "Buttons", "Left"), false) -- inferred equivalent call

			v23.left = nil
			dropButton("Right", "OK", false, fn5) -- inferred equivalent call
		elseif amOwner then
			if v28 <= v31 then
				dropButton("Left", "NOT NOW", false, fn5) -- inferred equivalent call
				local text = "UNLOCK FOR " .. comma(v28) -- inferred equivalent call

				local function fn6()
					data.act(ClubKits.BANK_UNLOCK, { v27 }, true, function()
						fn5()
					end)
				end

				dropButton("Right", text, true, fn6) -- inferred equivalent call
			elseif v32 == v27 then
				local v46 = chipAmount()

				if v46 and not restricted then
					local function fn6()
						chipIn(id)
					end

					dropButton("Left", "CHIP IN " .. comma(v46), true, fn6) -- inferred equivalent call
				else
					dropButton("Left", "NOT NOW", false, fn5) -- inferred equivalent call
				end

				if restricted then
					show(child(v21, "Buttons", "Right"), false) -- inferred equivalent call

					v23.right = nil
				else
					local _, v47 = ClubKits.finishPrice(ClubKits.DROP_TIER, v28, v31)
					local function fn6()
						buy(v47 and "finish" or "unlock", v27) -- inferred equivalent call
					end

					dropButton( -- inferred equivalent call
						"Right",
						"FINISH NOW " .. comma(v47 or v29.robux), -- inferred equivalent call
						"rbxasset://textures/ui/common/robux.png",
						fn6
					)
				end
			else
				local function fn6()
					data.act(ClubKits.BANK_GOAL, { v27 }, true, function()
						data.notice("The club is saving for " .. v24.name .. ".")
						fn5()
					end)
				end

				dropButton("Left", "SAVE FOR IT", false, fn6) -- inferred equivalent call

				if restricted then
					show(child(v21, "Buttons", "Right"), false) -- inferred equivalent call

					v23.right = nil
				else
					local function fn7()
						buy("unlock", v27) -- inferred equivalent call
					end

					dropButton( -- inferred equivalent call
						"Right",
						"UNLOCK NOW " .. comma(v29.robux), -- inferred equivalent call
						"rbxasset://textures/ui/common/robux.png",
						fn7
					)
				end
			end
		elseif restricted then
			show(child(v21, "Buttons", "Left"), false) -- inferred equivalent call

			v23.left = nil
			dropButton("Right", "OK", false, fn5) -- inferred equivalent call
		else
			local v46 = chipAmount()

			if v46 then
				local function fn6()
					chipIn(id)
				end

				dropButton("Left", "CHIP IN " .. comma(v46), true, fn6) -- inferred equivalent call
			else
				dropButton("Left", "NOT NOW", false, fn5) -- inferred equivalent call
			end

			local function fn6()
				buy("unlock", v27) -- inferred equivalent call
			end

			dropButton("Right", "GIFT IT " .. comma(v29.robux), "rbxasset://textures/ui/common/robux.png", fn6) -- inferred equivalent call
		end

		local v46 = v22 and v26.home and itemKit(v27, v26.home)

		if v46 then
			local packKit = ClubKits.packKit(v46)
			v22:set(1, packKit, true)
			v22:set(2, packKit, false)
		end
	end

	fn5 = function()
		v23.n = nil

		if v22 then
			v22:clear()
		end

		if win4:isOpen() then
			win4:close()
		end
	end

	local function fn6()
		if v23.left then
			v23.left()
		end
	end

	bindButton(child(v21, "Buttons", "Left"), fn6) -- inferred equivalent call

	local function fn7()
		if v23.right then
			v23.right()
		end
	end

	bindButton(child(v21, "Buttons", "Right"), fn7) -- inferred equivalent call

	local button2 = child(v21, "Header", "CloseButton")

	if button2 and button2:IsA("GuiButton") then
		button2.Activated:Connect(function()
			task.defer(fn5)
		end)
	end

	local v24 = {}
	local function mayOffer(data3): boolean
		if
			not v24[data3.id]
			and LocalPlayer:GetAttribute(Bank.DROP_ATTR) ~= data3.id
			and not owns("drop:" .. data3.id) -- inferred equivalent call
		then
			return not (win4:isOpen() or win3:isOpen() or win:isOpen())
		end

		return false
	end

	function v10.offerDrop(data3)
		if
			type(data3) ~= "table"
			or type(data3.id) ~= "string"
			or not ClubKits.DROPS[data3.n]
			or not mayOffer(data3)
		then
			return
		end

		v24[data3.id] = true
		local v25 = lookNow() -- inferred equivalent call
		local v26 = v25 and v25.home and itemKit("drop:" .. ClubKits.DROPS[data3.n].id, v25.home)
		local v27

		if v26 then
			v27 = ClubKits.packKit(v26)
		else
			v27 = nil
		end

		if v27 then
			Painter.prepare(v27)
		end

		task.spawn(function()
			local lastTime = os.clock()

			while v27 and os.clock() - lastTime < 8 do
				local state = Painter.state(v27)

				if state ~= "queued" and state ~= "painting" then
					break
				end

				task.wait(0.1)
			end

			v24[data3.id] = nil

			if not mayOffer(data3) then
				return
			end

			v24[data3.id] = true
			v23.n = data3.n
			v23.ends = tonumber(data3.ends) or 0
			paintDrop()
			win4:open()
			task.spawn(ask, ClubKits.DROP_SEEN, data3.id)
		end)
	end

	local clones2 = {}
	local v25 = nil
	local lastTime = 0
	local v26 = nil
	local v27 = nil
	local v28 = { "ChipIn", "OpenBank", "Note" }

	local function closeUp(p, p2, flag: boolean)
		local v29 = child(p, "ChipIn")

		if not (p2 and v29) then
			return
		end

		for _, v30 in v28 do
			local v31 = child(p, v30)

			if v31 and v31:GetAttribute("HomeY") == nil then
				v31:SetAttribute("HomeY", v31.Position.Y.Scale)
			end
		end

		local v30 = not flag and 0 or math.max(0, (tonumber(v29:GetAttribute("HomeY")) or 0) - p2.Position.Y.Scale)

		for _, v31 in v28 do
			local v32 = child(p, v31)

			if not v32 then
				continue
			end

			local v48 = (tonumber(v32:GetAttribute("HomeY")) or v32.Position.Y.Scale) - v30

			if v32.Position.Y.Scale ~= v48 then
				v32.Position = UDim2.new(v32.Position.X.Scale, v32.Position.X.Offset, v48, v32.Position.Y.Offset)
			end
		end
	end

	function v10.renderTab(p, p2, p3)
		if not p then
			return
		end

		if v25 ~= p then
			v25 = p
			local parent3 = child(p, "Top")
			local v29 = child(parent3, "Template")

			if v29 then
				v29.Visible = false

				for i = 1, 5 do
					local clone = v29:Clone()
					clone.Name = "Row" .. i
					clone.LayoutOrder = i

					if data.window and data.window.adopt then
						data.window:adopt(clone, v29)
					end

					clone.Visible = false
					clone.Parent = parent3
					coinLine(child(clone, "Given")) -- inferred equivalent call
					clones2[i] = clone
				end
			end

			coinLine(child(p, "Balance")) -- inferred equivalent call

			v27 = plusAfter(child(p, "Balance"), function()
				local v30 = club() -- inferred equivalent call

				if v30 then
					openBankWindow("bank", v30.id) -- inferred equivalent call
				end
			end)
			local function fn8()
				local v30 = club() -- inferred equivalent call

				if v30 then
					openBankWindow("bank", v30.id) -- inferred equivalent call
				end
			end

			bindButton(child(p, "OpenBank"), fn8) -- inferred equivalent call

			local function fn9()
				local v30 = club() -- inferred equivalent call
				local bk = v30 and v30.look and v30.look.bk

				if not v30 or type(bk) == "table" and bk.goal == ClubKits.SLOTS_GOAL and v10.openSlots() then
					return
				end

				if type(bk) == "table" and bk.goal and bk.goal ~= ClubKits.SLOTS_GOAL and not owns(bk.goal) then -- inferred equivalent call
					openUnlock(bk.goal)
					return
				end

				openBankWindow("bank", v30.id) -- inferred equivalent call
			end

			bindButton(child(p, "ChipIn"), fn9) -- inferred equivalent call
		end

		local bk

		if type(p2.bk) == "table" then
			bk = p2.bk
		end

		if bk ~= v26 then
			v26 = bk
			lastTime = os.clock()
		end

		setText(child(p, "Balance", "Amount"), not bk and "..." or comma(bk.coins or 0)) -- inferred equivalent call

		show(v27, bk ~= nil and not Bank.restricted()) -- inferred equivalent call
		local goal

		if bk and bk.goal then
			if not owns(bk.goal) then -- inferred equivalent call
				goal = bk.goal
			end
		end

		local v29

		if goal == ClubKits.SLOTS_GOAL then
			v29 = tonumber(bk and bk.gp) or 0
		elseif goal then
			v29 = priceOf(goal) -- inferred equivalent call
		else
			v29 = 0
		end

		local v30 = child(p, "Goal")
		paintGoal(v30, goal, bk and bk.coins or 0, v29, p3, "club")
		show(child(v30, "None"), false) -- inferred equivalent call
		show(v30, goal ~= nil) -- inferred equivalent call
		closeUp(p, v30, goal == nil)
		local v31

		if bk then
			v31 = bk.top
		end

		paintBackers(clones2, v31, child(p, "Empty"))
		setText( -- inferred equivalent call
			child(p, "Resets"),
			not bk and "" or "RESETS IN " .. Bank.left((bk.resets or 0) - (os.clock() - lastTime))
		)
		grey(child(p, "ChipIn"), Bank.restricted() and goal == nil, data.window)
	end

	function v10.openBank()
		local v29 = club() -- inferred equivalent call

		if v29 and lookNow() and lookNow().bank then -- inferred equivalent call
			openBankWindow("bank", v29.id) -- inferred equivalent call
		end
	end
	function v10.openDonate(id: string)
		if type(id) == "string" and id ~= "" then
			openBankWindow("donate", id) -- inferred equivalent call
		end
	end
	v10.openUnlock = openUnlock

	function v10.canBuySlots(p)
		local slots, v29 = nextSlots(p) -- inferred equivalent call

		if slots and v29 then
			return data.amOwner() or not Bank.restricted()
		end

		return false
	end

	function v10.openSlots(): boolean
		local v29 = club() -- inferred equivalent call
		local v30 = lookNow() -- inferred equivalent call
		local ms = v30 and v30.ms
		local slots

		if type(ms) == "table" and ms.on == true and v30.bank then
			slots = (tonumber(ms.n) or 0) + 1

			if not (ClubKits.SLOTS and ClubKits.SLOTS[slots]) then
				slots = nil
			end
		end

		if not (v29 and slots) then
			return false
		end

		v20.item = nil
		v20.slots = slots
		v20.fresh = nil
		v20.token += 1
		local token = v20.token
		fn2()

		if not win3:isOpen() then
			win3:open()
		end

		task.spawn(function()
			local v31, fresh = ask(ClubKits.BANK_OPEN, v29.id)

			if token == v20.token and v31 and type(fresh) == "table" then
				v20.fresh = fresh
				fn2()
			end
		end)
		return true
	end

	function v10.quickUnlock(value: string, button3)
		local v29 = club() -- inferred equivalent call
		local v30 = lookNow() -- inferred equivalent call

		if type(value) ~= "string" or not (v29 and v30 and v30.bank) then
			return nil, nil
		end

		if not (not owns(value) and data.amOwner()) then -- inferred equivalent call
			return nil, nil
		end

		local v31, v32 = priceOf(value) -- inferred equivalent call
		local v48, v49 = bankNow() -- inferred equivalent call

		if v31 <= v48 then
			return "UNLOCK FOR " .. comma(v31), function() -- inferred equivalent call
				data.act(
					ClubKits.BANK_UNLOCK,
					{ value },
					true,
					function() end,
					nil,
					button3 and { button = button3, text = "UNLOCKING..." } or nil
				)
			end
		end

		if Bank.restricted() then
			return nil, nil
		end

		if v49 == value then
			local _, v50 = ClubKits.finishPrice(v32, v31, v48)

			if v50 then
				return "FINISH NOW " .. comma(v50), function() -- inferred equivalent call
					buy("finish", value) -- inferred equivalent call
				end, "rbxasset://textures/ui/common/robux.png"
			end
		end

		local v50 = ClubKits.UNLOCK[v32]

		if v50 then
			return "UNLOCK NOW " .. comma(v50.robux), function() -- inferred equivalent call
				buy("unlock", value) -- inferred equivalent call
			end, "rbxasset://textures/ui/common/robux.png"
		end

		return nil, nil
	end

	function v10.isOpen()
		return win:isOpen() or win3:isOpen() or win4:isOpen()
	end

	v10.onEdit = nil

	local function tabOf(value: string?): string
		local v29 = value and string.match(value, "^(%a+):") or ""

		if v29 == "shape" or v29 == "fill" or v29 == "frame" then
			return "crest"
		end

		return if v29 == "arm" then "arm" else "kit"
	end

	local function fn8()
		local view = v13.view
		win:close()

		if v10.onEdit then
			local onEdit = v10.onEdit
			local goal = view and view.goal
			local v29 = goal and string.match(goal, "^(%a+):") or ""
			onEdit((v29 == "shape" or v29 == "fill" or v29 == "frame") and "crest" or v29 == "arm" and "arm" or "kit")
		end
	end

	bindButton(child(v3, "Owner", "ChangeGoal"), fn8) -- inferred equivalent call

	local function fn9()
		local view = v13.view
		win:close()

		if view and view.goal == ClubKits.SLOTS_GOAL and v10.openSlots() then
			return
		end

		if view and view.goal and view.goal ~= ClubKits.SLOTS_GOAL and (view.coins or 0) >= (view.price or 1e999) then
			openUnlock(view.goal)
		elseif v10.onEdit then
			local onEdit = v10.onEdit
			local goal = view and view.goal
			local v29 = goal and string.match(goal, "^(%a+):") or ""
			onEdit((v29 == "shape" or v29 == "fill" or v29 == "frame") and "crest" or v29 == "arm" and "arm" or "kit")
		end
	end

	bindButton(child(v3, "Owner", "Spend"), fn9) -- inferred equivalent call

	function v10.stateChanged()
		if win3:isOpen() then
			fn2()
		end

		if win4:isOpen() then
			paintDrop()
		end
	end

	Net:Connect(ClubKits.BANK_TOAST, function(data3)
		if type(data3) ~= "table" then
			return
		end

		if tonumber(data3.slots) then
			Alert.show(string.format(
				"The club got +5 member slots. It can have %d members now.",
				(tonumber(data3.slots))
			))
		elseif type(data3.item) == "string" then
			local show2 = Alert.show
			local v29

			if data3.mine then
				v29 = string.format("You unlocked %s for the club.", data3.item)
			else
				v29 = string.format("The club unlocked %s.", data3.item)
			end

			show2(v29)
		elseif type(data3.who) == "string" and tonumber(data3.n) then
			local others = tonumber(data3.others) or 0

			if others > 0 then
				Alert.show(string.format(
					"%s and %d other%s gave %s to the club",
					data3.who,
					others,
					others == 1 and "" or "s",
					comma(tonumber(data3.n)) -- inferred equivalent call
				))
			else
				Alert.show(string.format("%s gave %s to the club", data3.who, comma(tonumber(data3.n)))) -- inferred equivalent call
			end
		end

		if win:isOpen() and v13.id then
			readBank(v13.id) -- inferred equivalent call
		end
	end)
	Net:Connect(ClubKits.BANK_DONE, function(p)
		if type(p) ~= "table" then
			return
		end

		if type(p.text) == "string" then
			Alert.show(p.text)
		end

		if win:isOpen() and v13.id then
			readBank(v13.id) -- inferred equivalent call
		end

		if win3:isOpen() then
			v20.fresh = nil
			local v29 = club() -- inferred equivalent call

			if v29 then
				local token = v20.token
				task.spawn(function()
					local v30, fresh = ask(ClubKits.BANK_OPEN, v29.id)

					if token == v20.token and v30 and type(fresh) == "table" then
						v20.fresh = fresh
						fn2()
					end
				end)
			end
		end
	end)

	for _, v29 in { Bank.COINS_ATTR, ClubKits.HELD_ATTR } do
		LocalPlayer:GetAttributeChangedSignal(v29):Connect(function()
			if win:isOpen() and v13.view then
				paintBank()
			end

			if win3:isOpen() then
				fn2()
			end

			if win4:isOpen() then
				paintDrop()
			end
		end)
	end

	LocalPlayer:GetAttributeChangedSignal(Bank.RESTRICTED):Connect(function()
		if win:isOpen() and v13.view then
			paintBank()
		end

		if win3:isOpen() then
			fn2()
		end

		if win4:isOpen() then
			paintDrop()
		end
	end)

	task.spawn(function()
		local count = 0

		while true do
			task.wait(Bank.REFRESH_EVERY)

			if win:isOpen() and v13.id and v13.view then
				readBank(v13.id) -- inferred equivalent call
			end

			if win4:isOpen() then
				paintDrop()
			end

			if v10.isOpen() then
				count = 0
			else
				count += 1

				if count == 1 and data2.free then
					data2.free("bank")
				end
			end
		end
	end)

	local frame = data.frame

	if frame and frame:IsA("GuiObject") then
		frame:GetPropertyChangedSignal("Visible"):Connect(function()
			if not frame.Visible then
				fn()
				fn5()

				if v13.mode == "bank" and win:isOpen() then
					win:close()
				end
			end
		end)
	end

	local UserInputService = game:GetService("UserInputService")

	local function card(root5, win5, help, shut)
		return {
			root = root5,
			win = win5,
			help = help,
			shut = shut,
			at = 0
		}
	end
	local v29 = {
		{
			root = root,
			win = win,
			help = help2,
			shut = function()
				win:close()
			end,
			at = 0
		},
		{
			root = root2,
			win = win3,
			help = help3,
			shut = function()
				fn()
			end,
			at = 0
		},
		{
			root = root3,
			win = win4,
			help = nil,
			shut = function()
				fn5()
			end,
			at = 0
		}
	}

	if root4 and win2 then
		table.insert(v29, {
			root = root4,
			win = win2,
			help = nil,
			shut = function()
				v14 = nil
				win2:close()
			end,
			at = 0
		})
	end

	local clubBankBack = nil
	local inputActions = parent.Parent and parent.Parent:FindFirstChild("InputActions")

	if inputActions and inputActions:IsA("ModuleScript") then
		local success, result3 = pcall(require, inputActions)

		if success and type(result3) == "table" then
			clubBankBack = result3.new("ClubBankBack", {
				Priority = 1100,
				Sink = true,
				Enabled = false
			})

			clubBankBack.Instance:SetAttribute("WorksInLobby", true)
			clubBankBack:Bind("Back", {
				Bindings = { Enum.KeyCode.ButtonB }
			})
		end
	end

	local function follow()
		local v30 = false

		for _, v31 in v29 do
			if v31.root.Visible then
				v30 = true

				if v31.at == 0 then
					v31.at = os.clock()
				end
			else
				v31.at = 0
			end
		end

		if clubBankBack and clubBankBack.Instance.Enabled ~= v30 then
			clubBankBack:SetEnabled(v30)
		end

		if win2 and win2:isOpen() and not (root.Visible or root2.Visible or root3.Visible) then
			v14 = nil
			win2:close()
		end
	end

	for _, v30 in v29 do
		v30.root:GetPropertyChangedSignal("Visible"):Connect(follow)
	end

	follow()
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode ~= Enum.KeyCode.ButtonB then
			return
		end

		local v30 = nil

		for _, v31 in v29 do
			if v31.win:isOpen() and (v30 == nil or v31.at > v30.at) then
				v30 = v31
			end
		end

		if not v30 then
			return
		end

		task.defer(function()
			local help = v30.help
			local success, result3 = pcall(function()
				return help and help:stats()
			end)

			if success and type(result3) == "table" and result3.open then
				help:close()
			elseif v30.win:isOpen() then
				v30.shut()
			end
		end)
	end)

	function v10.stats()
		local v30 = {
			bankOpen = win:isOpen(),
			mode = v13.mode,
			club = v13.id,
			view = v13.view ~= nil,
			unlockOpen = win3:isOpen(),
			item = v20.item,
			dropOpen = win4:isOpen(),
			drop = v23.n,
			paired = 0
		}
		local count = 0

		for _ in labelSet do
			count += 1
		end

		v30.paired = count
		return v30
	end

	if RunService:IsStudio() then
		v10._paint = {
			bank = paintBank,
			unlock = fn2,
			drop = paintDrop,
			close = function()
				fn()
			end
		}
	end

	local idSet = {}

	for _, v30 in {
		ClubKits.FUNDS,
		ClubKits.UNLOCK,
		ClubKits.FINISH,
		ClubKits.SLOTS or {}
	} do
		for _, v31 in v30 do
			idSet[v31.id] = true
		end
	end

	MarketplaceService.PromptProductPurchaseFinished:Connect(function(p: number, p2: number, flag: boolean)
		if p == LocalPlayer.UserId and flag and idSet[p2] then
			Alert.show("Thanks! Adding it to the club...")
		end
	end)
	v = v10
	return v10
end

function Bank.openDonate(p: string)
	if v then
		v.openDonate(p)
	end
end

function Bank.studio()
	return if RunService:IsStudio() then v else nil
end

function Bank.ready(): boolean
	return v ~= nil
end

return Bank