local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Shop = require((Game:WaitForChild("Shop")))
local Emotes = require((Game:WaitForChild("Emotes")))
local Locker = require((Game:WaitForChild("Locker")))
local Client = script:FindFirstAncestor("Client")
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Prices = require((script.Parent:WaitForChild("Prices")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("fff9eb")
local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local color3 = Color3.fromRGB(196, 200, 212)

local function addRarityChips(chances, data)
	local uiListLayout = chances:FindFirstChildOfClass("UIListLayout")
	local clone = nil
	local v = false

	for _, v2 in Shop.RARITIES do
		local frame = chances:FindFirstChild(v2.name)

		if frame and frame:IsA("Frame") then
			clone = frame
		elseif clone and Shop.chance(data, v2.name) > 0 then
			clone = clone:Clone()
			clone.Name = v2.name
			local bar = clone:FindFirstChild("Bar")

			if bar and bar:IsA("GuiObject") then
				bar.BackgroundColor3 = v2.color
			end

			local name = clone:FindFirstChild("Name")

			if name and name:IsA("TextLabel") then
				local text = name.Text
				local text2

				if text == string.upper(text) then
					text2 = string.upper(v2.name)
				else
					text2 = v2.name
				end

				name.Text = text2
			end

			clone.Parent = chances
			v = true
		end
	end

	if not v then
		return
	end

	local guiObjects = {}

	for k, v2 in Shop.RARITIES do
		local guiObject = chances:FindFirstChild(v2.name)

		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		guiObject.LayoutOrder = k
		table.insert(guiObjects, guiObject)
	end

	if uiListLayout then
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder

		local count = #guiObjects
		local padding = uiListLayout.Padding
		local v2 = uiListLayout.FillDirection == Enum.FillDirection.Horizontal

		for _, v3 in guiObjects do
			local size = v3.Size

			if v2 then
				local x = size.X
				v3.Size = UDim2.new(
					((count - 1) * x.Scale - padding.Scale) / count,
					((count - 1) * x.Offset - padding.Offset) / count,
					size.Y.Scale,
					size.Y.Offset
				)
			else
				local y = size.Y
				v3.Size = UDim2.new(
					size.X.Scale,
					size.X.Offset,
					((count - 1) * y.Scale - padding.Scale) / count,
					((count - 1) * y.Offset - padding.Offset) / count
				)
			end
		end
	end
end

local function rarityChips(chances, data)
	local uiListLayout = chances:FindFirstChildOfClass("UIListLayout")
	local v = uiListLayout == nil or uiListLayout.FillDirection == Enum.FillDirection.Horizontal
	local v2

	if uiListLayout then
		v2 = uiListLayout.Padding
	else
		v2 = UDim.new()
	end

	local guiObjects = {}

	for _, guiObject in chances:GetChildren() do
		if guiObject:IsA("GuiObject") then
			table.insert(guiObjects, guiObject)
		end
	end

	if #guiObjects == 0 then
		return
	end

	local v3 = if v then guiObjects[1].Size.X else guiObjects[1].Size.Y
	local count = #guiObjects
	local v4 = count * v3.Scale + (count - 1) * v2.Scale
	local v5 = count * v3.Offset + (count - 1) * v2.Offset
	local v6 = nil
	local guiObjects2 = {}

	for k, v7 in Shop.RARITIES do
		local guiObject = chances:FindFirstChild(v7.name)

		if not (guiObject and guiObject:IsA("GuiObject")) then
			guiObject = nil
		end

		if not guiObject and v6 then
			guiObject = v6:Clone()
			guiObject.Name = v7.name
			local bar = guiObject:FindFirstChild("Bar")

			if bar and bar:IsA("GuiObject") then
				bar.BackgroundColor3 = v7.color
			end

			local name = guiObject:FindFirstChild("Name")

			if name and name:IsA("TextLabel") then
				local text = name.Text
				local text2

				if text == string.upper(text) then
					text2 = string.upper(v7.name)
				else
					text2 = v7.name
				end

				name.Text = text2
			end

			guiObject.Parent = chances
		end

		if not guiObject then
			continue
		end

		guiObject.LayoutOrder = k
		guiObject.Visible = Shop.chance(data, v7.name) > 0

		if guiObject.Visible then
			table.insert(guiObjects2, guiObject)
		end

		v6 = guiObject
	end

	if uiListLayout then
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	end

	local count2 = #guiObjects2

	if count2 == 0 then
		return
	end

	local udim = UDim.new((v4 - (count2 - 1) * v2.Scale) / count2, (v5 - (count2 - 1) * v2.Offset) / count2)

	for _, v7 in guiObjects2 do
		local size = v7.Size
		local size2

		if v then
			size2 = UDim2.new(udim, size.Y)
		else
			size2 = UDim2.new(size.X, udim)
		end

		v7.Size = size2
	end
end

local function skinPreview(instance, skin)
	local preview = instance:FindFirstChild("Preview")
	local view = preview and preview:FindFirstChild("View")
	local pack = view and view:FindFirstChild("Pack")
	local v

	if type(skin) == "table" then
		v = Shop.packLook(skin[1], skin[2])
	end

	if not (pack and v) then
		return
	end

	for _, childName in { "Body", "Top" } do
		local child = pack:FindFirstChild(childName)

		if not child then
			continue
		end

		local surfaceAppearance = child:FindFirstChildOfClass("SurfaceAppearance")

		if surfaceAppearance then
			surfaceAppearance:Destroy()
		end

		local clone = v:Clone()
		clone.Parent = child
	end
end

local v = nil
local function cardName(name: string)
	if v == nil then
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

		v = result
	end

	local v2

	if v then
		v2 = v.get(name)
	end

	if v2 then
		return v2.name
	end

	return (string.upper(name))
end

local bindableEvent = Instance.new("BindableEvent")
local Shop2 = {}

Shop2.changed = bindableEvent.Event

local v2 = {}
local v3 = nil
local function fn() end
local v4 = nil

local v5 = {}
local function fn2() end

local function purchaseSound()
	local uiSounds = script.Parent:FindFirstChild("UISounds")

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success, result = pcall(require, uiSounds)

		if success and type(result) == "table" and type(result.play) == "function" then
			pcall(result.play, "Purchase")
		end
	end
end

function Shop2.owns(p: string, p2: string?)
	return Shop.has(v2, p, p2)
end

function Shop2:open()
	fn(self)
end

function Shop2.close()
	if v3 then
		v3:close()
	end
end

function Shop2.addPage(p: string, p2)
	v5[p] = p2
	p2.Visible = false
	fn2(p)
end

local function commas(p: number) -- 5 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function percent(p: number) -- 3 equivalent calls inferred from this helper
	return string.format("%.3f", p):gsub("0+$", ""):gsub("%.$", "") .. "%"
end

local function labelOf(item)
	if item.kind == "Card" then
		return cardName(item.name)
	end

	if item.kind == "Emote" then
		return string.upper(Emotes.label(item.name))
	end

	if item.kind == "Expression" then
		local face = Locker.face(item.name)
		local displayName = face and face:GetAttribute("DisplayName")

		if type(displayName) == "string" then
			return string.upper(displayName)
		end
	end

	return Shop.label(item)
end

Shop2.label = labelOf

local function setAmount(price, text: string) -- 4 equivalent calls inferred from this helper
	local amount = price and price:FindFirstChild("Amount")

	if not amount then
		return
	end

	amount.Text = text
	local uiAspectRatioConstraint = amount:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		uiAspectRatioConstraint.AspectRatio = math.max(1, #text * 0.5)
	end
end

local function bust(p)
	local mannequin = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Mannequin")
	local model = Instance.new("Model")
	local clone = mannequin:FindFirstChild("Head"):Clone()

	for _, child in clone:GetChildren() do
		if child:IsA("Constraint") or child:IsA("JointInstance") then
			child:Destroy()
		end
	end

	clone.Anchored = true
	local skinColor = LocalPlayer.Character and LocalPlayer.Character:GetAttribute("SkinColor")

	if typeof(skinColor) == "Color3" then
		clone.Color = skinColor
	end

	clone.Parent = model
	model.PrimaryPart = clone
	local namesByKind = {}
	namesByKind[p.kind] = p.name
	Locker.dress(model, namesByKind)

	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end

	return model
end

local function showItem(view, item)
	for _, model in view:GetChildren() do
		if model:IsA("Model") then
			model:Destroy()
		end
	end

	if item.kind == "Emote" then
		local emotes = script.Parent:FindFirstChild("Emotes")
		local thumbs = emotes and emotes:FindFirstChild("Thumbs")

		if thumbs then
			view:SetAttribute("Emote", nil)
			local module = require(thumbs)
			module.show(view, item.name)
		end
	else
		local v6 = bust(item)
		v6.Parent = view
		local boundingBox, v7 = v6:GetBoundingBox()
		local currentCamera = view.CurrentCamera or Instance.new("Camera")
		currentCamera.FieldOfView = 30

		local v8 = item.kind == "Expression"
		local v9 = v7.Magnitude / 2 / 0.2679491924311227 * (v8 and 0.8 or 0.95)

		currentCamera.CFrame = CFrame.lookAt(
			boundingBox.Position + (v8 and Vector3.new(0, 0.12, -1) or Vector3.new(-0.55, 0.25, -1)).Unit * v9,
			boundingBox.Position
		)
		currentCamera.Parent = view
		view.CurrentCamera = currentCamera
	end
end

function Shop2.OnStart()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local shop = gameUI:WaitForChild("Shop", 30)

	if not shop then
		warn("[Shop] no GameUI.Shop: the shop can't open")
		return
	end

	local canvas = shop:WaitForChild("Canvas")
	local packs = canvas:WaitForChild("Packs")
	local daily = canvas:WaitForChild("Daily")
	local coins = canvas:WaitForChild("Coins")
	local passes = canvas:FindFirstChild("Passes")
	local featured = canvas:FindFirstChild("Featured")
	local odds = shop:WaitForChild("Odds")
	local tabs = shop:WaitForChild("Tabs")
	local header = shop:FindFirstChild("Header")
	local title = header and header:FindFirstChild("Title")
	local text2 = not title and "SHOP" or title.Text
	v3 = Window.new(shop, { startOpen = false })

	local count = 0
	local function notice(text: string) -- 9 equivalent calls inferred from this helper
		if not title then
			return
		end

		count += 1
		local v6 = count
		title.Text = text
		task.delay(2.2, function()
			if v6 == count and title then
				title.Text = text2
			end
		end)
	end

	local v6 = LocalPlayer:GetAttribute(Shop.RESTRICTED) ~= false
	local v7 = 1e999
	local v8 = 0
	local function fn3() end
	Net:Connect(Shop.OWNED, function(p)
		if type(p) == "table" then
			v2 = p
			bindableEvent:Fire()
			fn3()
		end
	end)
	task.spawn(function()
		local success, result = pcall(function()
			return Net:Invoke(Shop.LOAD)
		end)

		if success and type(result) == "table" then
			v2 = result.owned or v2
			local day = result.day or 0
			local nextDay = result.nextDay or 1e999
			v8 = day
			v7 = nextDay
			bindableEvent:Fire()
			fn3()
		end
	end)

	local function maxScroll() -- 5 equivalent calls inferred from this helper
		return (math.max(0, canvas.AbsoluteCanvasSize.Y - canvas.AbsoluteWindowSize.Y))
	end

	local v9 = 0
	local v10 = -1
	local v11 = 0
	local function setShare(value: number) -- 1 equivalent call inferred from this helper
		v9 = math.clamp(value, 0, 1)
		v11 = maxScroll() -- inferred equivalent call
		v10 = v9 * v11
		canvas.CanvasPosition = Vector2.new(0, v10)
	end
	local function keepShare()
		local v12 = maxScroll() -- inferred equivalent call

		if math.abs(v12 - v11) > 0.01 then
			v9 = math.clamp(v9, 0, 1)
			v11 = maxScroll() -- inferred equivalent call
			v10 = v9 * v11
			canvas.CanvasPosition = Vector2.new(0, v10)
		else
			local y = canvas.CanvasPosition.Y

			if math.abs(y - v10) > 0.5 then
				v9 = not (v12 > 0) and 0 or math.clamp(y / v12, 0, 1)
				v10 = y
			end
		end
	end
	canvas:GetPropertyChangedSignal("CanvasPosition"):Connect(keepShare)
	canvas:GetPropertyChangedSignal("CanvasSize"):Connect(keepShare)
	canvas:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(keepShare)
	canvas:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(keepShare)

	local scale = shop:FindFirstChild("Scale")

	if scale and scale:IsA("UIScale") then
		scale:GetPropertyChangedSignal("Scale"):Connect(keepShare)
	end

	local numberValue = Instance.new("NumberValue")
	numberValue.Changed:Connect(setShare)
	local v12 = nil
	local function targetOf(p) -- 2 equivalent calls inferred from this helper
		return (math.clamp(p.AbsolutePosition.Y - canvas.AbsolutePosition.Y + canvas.CanvasPosition.Y, 0, maxScroll())) -- inferred equivalent call
	end

	local function shareOf(p) -- 1 equivalent call inferred from this helper
		if p == coins then
			return 1
		end

		local v13 = maxScroll() -- inferred equivalent call

		if v13 > 0 then
			return targetOf(p) / v13 -- inferred equivalent call
		end

		return 0
	end

	local function scrollTo(p, flag: boolean?)
		if v12 then
			v12:Cancel()
			v12 = nil
		end

		local v13 = shareOf(p) -- inferred equivalent call

		if flag then
			setShare(v13) -- inferred equivalent call
		else
			numberValue.Value = v9
			v12 = TweenService:Create(numberValue, tweenInfo, { Value = v13 })
			v12:Play()
		end
	end
	local function topSection() -- 2 equivalent calls inferred from this helper
		return packs
	end

	local function sectionNamed(p: string?) -- 2 equivalent calls inferred from this helper
		if p == "Coins" and not v6 then
			return coins
		end

		if (p == nil or p == "Passes") and passes and passes.Visible then
			return passes
		end

		return topSection() -- inferred equivalent call
	end

	local buttonsByChildName = {}
	local v13 = nil
	local function markTabs()
		local v14 = not v6 and canvas.CanvasPosition.Y >= targetOf(coins) - 8 -- inferred equivalent call

		for k, v15 in buttonsByChildName do
			local plate = v15:FindFirstChild("Plate")
			local label = plate and plate:FindFirstChild("Label")
			local v16

			if v13 then
				v16 = k == v13
			elseif v5[k] then
				v16 = false
			else
				v16 = (k == "Coins") == v14
			end

			if not (plate and label) then
				continue
			end

			local backgroundColor = if v16 then color else color2
			plate.BackgroundColor3 = backgroundColor
			local textColor = if v16 then color2 else color
			label.TextColor3 = textColor
		end
	end
	local function showPage(p: string?) -- 2 equivalent calls inferred from this helper
		if not (p and v5[p]) then
			p = nil
		end

		v13 = p

		for k, v14 in v5 do
			v14.Visible = k == v13
		end

		canvas.Visible = v13 == nil
		markTabs()
	end

	for _, childName in { "Packs", "Coins" } do
		local button = tabs:FindFirstChild(childName)

		if not (button and button:IsA("GuiButton")) then
			continue
		end

		buttonsByChildName[childName] = button
		Button.bind(button, {
			onActivated = function()
				odds.Visible = false
				v13 = nil

				for k, v14 in v5 do
					v14.Visible = k == v13
				end

				canvas.Visible = v13 == nil
				markTabs()

				scrollTo(sectionNamed(childName)) -- inferred equivalent call
			end
		})
	end

	canvas:GetPropertyChangedSignal("CanvasPosition"):Connect(markTabs)

	fn2 = function(childName: string)
		local button = tabs:FindFirstChild(childName)

		if button and button:IsA("GuiButton") and not buttonsByChildName[childName] then
			buttonsByChildName[childName] = button
			Button.bind(button, {
				onActivated = function()
					odds.Visible = false
					showPage(childName) -- inferred equivalent call
				end
			})
		end

		showPage(v13) -- inferred equivalent call
	end

	for k in v5 do
		fn2(k)
	end

	local scale2 = canvas.CanvasSize.Y.Scale
	local v14 = {
		[packs] = packs.Size.Y.Scale * scale2,
		[daily] = daily.Size.Y.Scale * scale2
	}

	local v15 = coins.Size.Y.Scale * scale2
	local v16 = (coins.Position.Y.Scale - packs.Position.Y.Scale - packs.Size.Y.Scale) * scale2
	local v17 = scale2 - (coins.Position.Y.Scale + coins.Size.Y.Scale) * scale2
	local v18 = not passes and 0 or passes.Size.Y.Scale * scale2

	local v19 = not passes and 0 or (packs.Position.Y.Scale - passes.Position.Y.Scale - passes.Size.Y.Scale) * scale2

	local v20 = not featured and 0 or featured.Size.Y.Scale * scale2
	local v21

	if passes then
		v21 = v19
	else
		v21 = v16
	end

	local function layoutCanvas()
		local packs2 = topSection() -- inferred equivalent call
		local visible = not v6
		coins.Visible = visible
		local v22 = not (passes and passes.Visible) and 0 or v18 + v19
		local v23 = v22 + (not (featured and featured.Visible) and 0 or v20 + v21)
		local v24 = v23 + v14[packs2] + (not visible and 0 or v16 + v15) + v17
		canvas.CanvasSize = UDim2.fromScale(canvas.CanvasSize.X.Scale, v24)

		if passes then
			passes.Position = UDim2.fromScale(passes.Position.X.Scale, 0)
			passes.Size = UDim2.fromScale(passes.Size.X.Scale, v18 / v24)
		end

		if featured then
			featured.Position = UDim2.fromScale(featured.Position.X.Scale, v22 / v24)
			featured.Size = UDim2.fromScale(featured.Size.X.Scale, v20 / v24)
		end

		for k, v25 in v14 do
			k.Position = UDim2.fromScale(k.Position.X.Scale, v23 / v24)
			k.Size = UDim2.fromScale(k.Size.X.Scale, v25 / v24)
		end

		coins.Position = UDim2.fromScale(coins.Position.X.Scale, (v23 + v14[packs2] + v16) / v24)
		coins.Size = UDim2.fromScale(coins.Size.X.Scale, v15 / v24)
	end

	if passes then
		passes:GetPropertyChangedSignal("Visible"):Connect(layoutCanvas)
	end

	if featured then
		featured:GetPropertyChangedSignal("Visible"):Connect(layoutCanvas)
	end

	local guiObjects = {}
	local v22 = {}

	local guiObjectSet = {}
	local function showRestricted()
		v6 = LocalPlayer:GetAttribute(Shop.RESTRICTED) ~= false
		packs.Visible = true
		daily.Visible = false
		layoutCanvas()
		local packs2 = buttonsByChildName.Packs
		local label = packs2 and packs2:FindFirstChild("Label", true)

		if label then
			label.Text = "PACKS"
		end

		local coins2 = buttonsByChildName.Coins

		if coins2 then
			coins2.Visible = not v6
		end

		for _, v23 in guiObjects do
			v23.Visible = not (v6 or guiObjectSet[v23])
		end

		for k, v23 in v22 do
			local position

			if v6 or guiObjectSet[k] then
				position = v23.alone
			else
				position = v23.home
			end

			k.Position = position
		end

		markTabs()
		fn3()
	end
	LocalPlayer:GetAttributeChangedSignal(Shop.RESTRICTED):Connect(showRestricted)

	fn = function(p: string?)
		odds.Visible = false
		Prices.refresh()
		local open = v3:isOpen()
		v3:open()

		if v4 and not v4.isSelected then
			v4:select()
		end

		if p and v5[p] then
			if not (p and v5[p]) then
				p = nil
			end

			v13 = p

			for k, v23 in v5 do
				v23.Visible = k == v13
			end

			canvas.Visible = v13 == nil
			markTabs()
		else
			v13 = nil

			for k, v23 in v5 do
				v23.Visible = k == v13
			end

			canvas.Visible = v13 == nil
			markTabs()

			task.defer(function()
				scrollTo(sectionNamed(p), not open) -- inferred equivalent call
				markTabs()
			end)
		end
	end

	local balance = shop:FindFirstChild("Balance")
	local function showBalance() -- 1 equivalent call inferred from this helper
		local price = balance and balance:FindFirstChild("Price", true)
		setAmount(price, commas(LocalPlayer:GetAttribute("Coins") or 0)) -- inferred equivalent call
	end
	LocalPlayer:GetAttributeChangedSignal("Coins"):Connect(showBalance)
	showBalance() -- inferred equivalent call

	local function coins2() -- 2 equivalent calls inferred from this helper
		local coins3 = LocalPlayer:GetAttribute("Coins")
		return if type(coins3) == "number" then coins3 else 0
	end

	local list = odds:WaitForChild("List")
	local title2 = odds:FindFirstChild("Title")
	local note = odds:FindFirstChild("Note")
	local frame = list:FindFirstChildWhichIsA("Frame")
	assert(frame, "[Shop] GameUI.Shop.Odds.List has no rarity section to copy")
	local clone = frame:Clone()
	local item = clone:FindFirstChild("Item", true)
	assert(item, "[Shop] the odds section has no Item tile to copy")
	item.Parent = nil
	local v23 = not note and "" or note.Text

	local add = nil
	local pictures = script:FindFirstChild("Pictures")

	if pictures and pictures:IsA("ModuleScript") then
		local success, result = pcall(require, pictures)

		if success and type(result) == "table" and type(result.add) == "function" then
			add = result.add
		end
	end

	local function fillList(items)
		for _, guiObject in list:GetChildren() do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end

		local total = 0

		for _, item2 in items do
			total += math.ceil(#item2.tiles / 4) * 72 + 40 + 14
		end

		local v24 = math.max(
			total,
			list.AbsoluteSize.Y > 0 and list.AbsoluteSize.Y / list.Parent.AbsoluteSize.Y * 647 or 563
		)

		list.CanvasSize = UDim2.fromScale(0, v24 / 647)
		list.CanvasPosition = Vector2.zero
		local total2 = 0

		for k, item2 in items do
			local v25 = math.ceil(#item2.tiles / 4)
			local v26 = v25 * 72 + 40
			local clone2 = clone:Clone()
			clone2.Name = item2.name
			clone2.LayoutOrder = k
			clone2.Position = UDim2.fromScale(0, total2 / v24)
			clone2.Size = UDim2.fromScale(clone2.Size.X.Scale, v26 / v24)
			local head = clone2:FindFirstChild("Head")
			head.Size = UDim2.fromScale(1, 34 / v26)
			local bar = head:FindFirstChild("Bar")
			bar.BackgroundColor3 = item2.color
			local name = head:FindFirstChild("Name")
			name.Text = string.upper(item2.name)
			local chance = head:FindFirstChild("Chance")
			chance.Text = item2.chance
			local items2 = clone2:FindFirstChild("Items")
			local v27 = v25 * 72
			items2.Position = UDim2.fromScale(0, 40 / v26)
			items2.Size = UDim2.fromScale(1, v27 / v26)
			local uiGridLayout = items2:FindFirstChildOfClass("UIGridLayout")
			uiGridLayout.CellSize = UDim2.fromScale(uiGridLayout.CellSize.X.Scale, 64 / v27)
			uiGridLayout.CellPadding = UDim2.fromScale(uiGridLayout.CellPadding.X.Scale, 8 / v27)

			for _, guiObject in items2:GetChildren() do
				if guiObject:IsA("GuiObject") then
					guiObject:Destroy()
				end
			end

			for k2, tile in item2.tiles do
				local clone3 = item:Clone()
				clone3.LayoutOrder = k2
				local bar_2 = clone3:FindFirstChild("Bar")
				bar_2.BackgroundColor3 = tile.color
				local itemName = clone3:FindFirstChild("ItemName")
				itemName.Text = tile.title
				local chance_2 = clone3:FindFirstChild("Chance")
				chance_2.Text = tile.sub
				clone3.Parent = items2

				if tile.item and add then
					pcall(add, clone3, tile.item, tile.glow or tile.color)
				end
			end

			clone2.Parent = list
			total2 += v26 + 14
		end
	end

	local function showOdds(data)
		local v24 = {}
		local v25

		if data.odds then
			v25 = Shop.rarityOdds(data, v2)
		else
			v25 = Shop.odds(data)
		end

		for _, v26 in v25 do
			local v27 = v24[v26.item.rarity] or {}
			v24[v26.item.rarity] = v27
			local has = Shop.has(v2, v26.item.kind, v26.item.name)
			local v28 = {
				color = Shop.rarity(v26.item.rarity).color,
				glow = 0,
				title = 0,
				sub = 0,
				item = 0
			}
			local glow

			if Shop.exclusive(v26.item.rarity) then
				glow = color3
			end

			v28.glow = glow
			v28.title = labelOf(v26.item)
			v28.sub = percent(v26.chance) .. (has and " - OWNED" or "") -- inferred equivalent call
			v28.item = v26.item
			table.insert(v27, v28)
		end

		local v26 = {}

		for i = #Shop.RARITIES, 1, -1 do
			local v27 = Shop.RARITIES[i]

			if not v24[v27.name] then
				continue
			end

			local v28 = {
				name = v27.name,
				color = v27.color,
				chance = percent(Shop.chance(data, v27.name)) .. " CHANCE", -- inferred equivalent call
				tiles = v24[v27.name]
			}
			table.insert(v26, v28)
		end

		if title2 then
			title2.Text = data.title .. " ODDS"
		end

		if note then
			note.Text = data.fresh
				and "Your chance of each item from one pack. Items you own are skipped until you own their whole rarity. Chances are rounded."
				or data.odds
				and "Chance of each item from one pack. Every pack gives exactly one item. Chances are rounded."
				or v23
		end

		fillList(v26)
		odds.Visible = true
	end

	local function showResults(list2)
		local tiles = {}

		for _, item2 in list2 do
			local rarity = Shop.rarity(item2.rarity)

			local color4 = if rarity then rarity.color else color
			local v24 = {
				color = color4,
				title = labelOf(item2),
				sub = string.upper(item2.rarity) .. " - " .. (not item2.duplicate and "NEW" or "DUPLICATE +" .. commas(item2.refund) .. " COINS"), -- inferred equivalent call
				item = item2
			}
			table.insert(tiles, v24)
		end

		if title2 then
			title2.Text = #list2 == 1 and "YOU GOT" or "YOU GOT " .. #list2 .. " ITEMS"
		end

		if note then
			note.Text = "New items are in the locker room."
		end

		fillList({
			{ name = "Results", color = color, chance = "", tiles = tiles }
		})
		odds.Visible = true
	end

	local back = odds:FindFirstChild("Back")

	if back and back:IsA("GuiButton") then
		Button.bind(back, {
			onActivated = function()
				odds.Visible = false
			end
		})
	end

	local function reveal(pack: string, skin, results)
		local packOpening = script.Parent:FindFirstChild("PackOpening")

		if packOpening and packOpening:IsA("ModuleScript") then
			local success, result = pcall(require, packOpening)

			if success and type(result) == "table" and result.play then
				v3:close()

				if pcall(result.play, { pack = pack, skin = skin, results = results }) then
					return
				end

				v3:open()
			end
		end

		if not v3:isOpen() then
			fn(nil)
		end

		showResults(results)
	end

	Net:Connect(Shop.PACK_BOUGHT, function(data)
		if type(data) == "table" and type(data.results) == "table" then
			reveal(data.pack, data.skin, data.results)
		end
	end)

	local function showRobux(instance, productId: number) -- 2 equivalent calls inferred from this helper
		local price = instance:FindFirstChild("Price", true)
		Prices.watch(productId, function()
			setAmount(price, Prices.text(productId)) -- inferred equivalent call
		end)
	end

	local flag = false
	local function handleRefusal(p: string?) -- 2 equivalent calls inferred from this helper
		if p == "coins" then
			if not v6 then
				odds.Visible = false
				v13 = nil

				for k, v24 in v5 do
					v24.Visible = k == v13
				end

				canvas.Visible = v13 == nil
				markTabs()

				scrollTo(coins)
			end

			notice("NOT ENOUGH COINS") -- inferred equivalent call
		elseif p == "restricted" or p == "off" then
			notice("PACKS AREN'T AVAILABLE") -- inferred equivalent call
		elseif p == "owned" then
			notice("ALREADY OWNED") -- inferred equivalent call
		elseif p == "loading" then
			notice("LOADING YOUR DATA...") -- inferred equivalent call
		elseif p ~= "busy" then
			notice("TRY AGAIN") -- inferred equivalent call
		end
	end

	local guiObject = packs:FindFirstChild(Shop.PACKS[1].key)
	local clone2

	if guiObject and guiObject:IsA("GuiObject") then
		clone2 = guiObject:Clone()
	end

	local v24 = {}

	for _, guiObject2 in packs:GetChildren() do
		if guiObject2:IsA("GuiObject") then
			v24[guiObject2] = { pos = guiObject2.Position, size = guiObject2.Size }
		end
	end

	local function bindRow(instance, data, p)
		local title3 = instance:FindFirstChild("Title")

		if title3 then
			title3.Text = data.title
		end

		local desc = instance:FindFirstChild("Desc")

		if desc then
			desc.Text = data.desc
		end

		local chances = instance:FindFirstChild("Chances")

		if chances and data.odds then
			rarityChips(chances, data)
		elseif chances then
			addRarityChips(chances, data)
		end

		for _, v25 in Shop.RARITIES do
			local child = chances and chances:FindFirstChild(v25.name)
			local chance = child and child:FindFirstChild("Chance")

			if chance then
				chance.Text = percent(Shop.chance(data, v25.name)) -- inferred equivalent call
			end
		end

		local index = instance:FindFirstChild("Index")

		if index and index:IsA("GuiButton") then
			Button.bind(index, {
				onActivated = function()
					showOdds(data)
				end
			})
		end

		for _, v25 in Shop.OPEN_COUNTS do
			local button = instance:FindFirstChild("Open" .. v25)

			if not (button and button:IsA("GuiButton")) then
				continue
			end

			local price = Shop.price(data, v25)
			setAmount(button:FindFirstChild("Price", true), commas(price)) -- inferred equivalent call
			Button.bind(button, {
				onActivated = function()
					if flag then
						return
					end

					if coins2() < price then -- inferred equivalent call
						handleRefusal("coins") -- inferred equivalent call
					else
						flag = true
						local success, result = pcall(function()
							return Net:Invoke(Shop.OPEN_PACK, data.key, v25)
						end)

						flag = false

						if success and type(result) == "table" and result.ok then
							reveal(data.key, result.skin or data.skin, result.results)
							return
						end

						local v26

						if success and type(result) == "table" then
							v26 = result.reason
						end

						handleRefusal(v26)
					end
				end
			})
		end

		local v25 = false

		for _, v26 in Shop.OPEN_COUNTS do
			local button = instance:FindFirstChild("Robux" .. v26)
			local v27 = p and p[v26]

			if not (button and button:IsA("GuiButton") and v27) then
				continue
			end

			v25 = v27.productId ~= 0 or v25

			if not data.odds or v27.productId ~= 0 then
				showRobux(button, v27.productId) -- inferred equivalent call
			end

			Button.bind(button, {
				onActivated = function()
					if v27.productId == 0 then
						notice("COMING SOON") -- inferred equivalent call
					elseif v6 then
						notice("PACKS AREN'T AVAILABLE") -- inferred equivalent call
					else
						purchaseSound()
						MarketplaceService:PromptProductPurchase(LocalPlayer, v27.productId)
					end
				end
			})
		end

		for _, v26 in Shop.OPEN_COUNTS do
			local guiObject2 = instance:FindFirstChild("Open" .. v26)
			local guiObject3 = instance:FindFirstChild("Robux" .. v26)

			if not (guiObject2 and guiObject3 and guiObject2:IsA("GuiObject") and guiObject3:IsA("GuiObject")) then
				continue
			end

			table.insert(guiObjects, guiObject3)

			if data.odds and not v25 then
				guiObjectSet[guiObject3] = true
				guiObjectSet[guiObject2] = true
			end

			local scale3 = guiObject3.Position.Y.Scale
			local v27 = guiObject2.Position.Y.Scale + guiObject2.Size.Y.Scale
			v22[guiObject2] = {
				home = guiObject2.Position,
				alone = UDim2.new(guiObject2.Position.X, UDim.new((scale3 + v27 - guiObject2.Size.Y.Scale) / 2, 0))
			}
		end
	end

	for _, v25 in Shop.PACKS do
		local child = packs:FindFirstChild(v25.key)

		if child then
			bindRow(child, v25, Shop.PACK_PRODUCTS[v25.key])
		end
	end

	local guiObjects2 = {}

	for _, v25 in Shop.PACKS do
		local guiObject2 = packs:FindFirstChild(v25.key)

		if guiObject2 and guiObject2:IsA("GuiObject") then
			table.insert(guiObjects2, guiObject2)
		end
	end

	local clones = {}

	if clone2 and #guiObjects2 >= #Shop.RARITY_PACKS then
		for k, v25 in Shop.RARITY_PACKS do
			local clone3 = clone2:Clone()
			clone3.Name = v25.key
			local v26 = v24[guiObjects2[k]]
			local pos = v26.pos
			local size = v26.size
			clone3.Position = pos
			clone3.Size = size
			v24[clone3] = v26
			clone3.Visible = false
			clone3.Parent = packs
			skinPreview(clone3, v25.skin)
			local index = clone3:FindFirstChild("Index")
			local label = index and index:FindFirstChild("Label", true)

			if label and label:IsA("TextLabel") then
				label.Text = "ODDS"
			end

			bindRow(clone3, v25, Shop.RARITY_PRODUCTS[v25.key])
			table.insert(clones, clone3)
		end

		Shop.onArtChanged(function()
			for k, v25 in clones do
				local v26 = Shop.RARITY_PACKS[k]

				if v26 then
					skinPreview(v25, v26.skin)
				end
			end
		end)
	end

	local v25 = v14[packs]
	local v26 = false
	local function showRarity()
		local visible = Shop.rarityOn() and #clones > 0

		if visible == v26 then
			return
		end

		v26 = visible
		odds.Visible = false

		local v27 = v24[clones[#clones]]
		local v28 = not visible and 1 or v27.pos.Y.Scale + v27.size.Y.Scale
		v14[packs] = v25 * v28

		for k, v29 in v24 do
			k.Position = UDim2.new(v29.pos.X, UDim.new(v29.pos.Y.Scale / v28, v29.pos.Y.Offset))
			k.Size = UDim2.new(v29.size.X, UDim.new(v29.size.Y.Scale / v28, v29.size.Y.Offset))
		end

		for _, v29 in guiObjects2 do
			v29.Visible = not visible
		end

		for _, v29 in clones do
			v29.Visible = visible
		end

		layoutCanvas()
	end
	ReplicatedStorage:GetAttributeChangedSignal(Shop.RARITY_ON):Connect(showRarity)

	Players.LocalPlayer:GetAttributeChangedSignal(Shop.RARITY_PLAYER):Connect(showRarity)
	showRarity()

	local timer = daily:FindFirstChild("Timer")
	local v27 = -1
	local v28 = {}
	fn3 = function()
		if v8 == 0 then
			return
		end

		if v8 ~= v27 then
			v27 = v8

			for _, v29 in Shop.daily(v8) do
				v28[v29.slot] = v29
				local child = daily:FindFirstChild(v29.slot)

				if not child then
					continue
				end

				local rarity = Shop.rarity(v29.item.rarity)
				local itemName = child:FindFirstChild("ItemName")

				if itemName then
					itemName.Text = labelOf(v29.item)
				end

				local kind = child:FindFirstChild("Kind")

				if kind then
					kind.Text = string.upper(v29.slot)
				end

				local rarity2 = child:FindFirstChild("Rarity")

				if rarity2 then
					rarity2.BackgroundColor3 = rarity.color
					local label = rarity2:FindFirstChild("Label")

					if label then
						label.Text = string.upper(rarity.name)
					end
				end

				local preview = child:FindFirstChild("Preview")

				if not preview then
					continue
				end

				local rarityBar = preview:FindFirstChild("RarityBar")

				if rarityBar then
					rarityBar.BackgroundColor3 = rarity.color
				end

				local icon = preview:FindFirstChild("Icon")

				if icon then
					icon.Visible = false
				end

				local view = preview:FindFirstChild("View")

				if not view then
					view = Instance.new("ViewportFrame")
					view.Name = "View"
					view.Size = UDim2.fromScale(1, 1)
					view.BackgroundTransparency = 1
					view.Ambient = Color3.fromRGB(170, 170, 170)
					view.LightDirection = Vector3.new(-0.4, -0.6, -1)
					view.Parent = preview
				end

				showItem(view, v29.item)
			end
		end

		for childName, v29 in v28 do
			local child = daily:FindFirstChild(childName)
			local buy = child and child:FindFirstChild("Buy")

			if not buy then
				continue
			end

			local has = Shop.has(v2, v29.item.kind, v29.item.name)
			setAmount(buy:FindFirstChild("Price", true), has and "OWNED" or commas(v29.price)) -- inferred equivalent call
			local icon = buy:FindFirstChild("Icon", true)

			if icon then
				icon.Visible = not has
			end
		end
	end

	for _, childName in { "Hair", "Accessory", "Emote", "Face" } do
		local child = daily:FindFirstChild(childName)
		local buy = child and child:FindFirstChild("Buy")

		if buy and buy:IsA("GuiButton") then
			Button.bind(buy, {
				onActivated = function()
					local v29 = v28[childName]

					if flag or not v29 then
						return
					end

					if Shop.has(v2, v29.item.kind, v29.item.name) then
						notice("ALREADY OWNED") -- inferred equivalent call
					elseif coins2() < v29.price then -- inferred equivalent call
						handleRefusal("coins") -- inferred equivalent call
					else
						flag = true
						local success, result = pcall(function()
							return Net:Invoke(Shop.BUY_DAILY, childName)
						end)

						flag = false

						if success and type(result) == "table" and result.ok then
							local pack = Shop.pack(result.pack)
							local pack2 = result.pack
							local v30

							if pack then
								v30 = pack.skin
							end

							reveal(pack2, v30, { result.result })
						else
							local v30

							if success and type(result) == "table" then
								v30 = result.reason
							end

							handleRefusal(v30)
						end
					end
				end
			})
		end
	end

	task.spawn(function()
		while true do
			local v29 = v7 - workspace:GetServerTimeNow()

			if v29 <= 0 and v7 ~= 1e999 then
				v8 += 1
				v7 += 86400
				fn3()
				v29 = v7 - workspace:GetServerTimeNow()
			end

			if timer then
				if v7 == 1e999 then
					timer.Text = ""
				else
					local v30 = math.max(0, (math.floor(v29)))
					timer.Text = string.format("NEW ITEMS IN %02d:%02d:%02d", v30 // 3600, v30 // 60 % 60, v30 % 60)
				end
			end

			task.wait(1)
		end
	end)

	for _, v29 in Shop.BUNDLES do
		local child = coins:FindFirstChild(v29.key)

		if not child then
			continue
		end

		local amount = child:FindFirstChild("Amount")

		if amount then
			amount.Text = commas(v29.coins) .. (v29.key == "BestValue" and "" or " COINS") -- inferred equivalent call
		end

		local bonus = child:FindFirstChild("Bonus")

		if not (bonus and bonus:IsA("TextLabel")) then
			if bonus then
				bonus = bonus:FindFirstChild("Label")
			else
				bonus = nil
			end
		end

		if bonus and v29.bonus then
			bonus.Text = v29.bonus
		end

		local buy = child:FindFirstChild("Buy")

		if not (buy and buy:IsA("GuiButton")) then
			continue
		end

		showRobux(buy, v29.productId) -- inferred equivalent call
		Button.bind(buy, {
			onActivated = function()
				if v29.productId == 0 then
					notice("COMING SOON") -- inferred equivalent call
				else
					if v6 then
						return
					end

					purchaseSound()
					MarketplaceService:PromptProductPurchase(LocalPlayer, v29.productId)
				end
			end
		})
	end

	local topbarPlus = Client:FindFirstChild("TopbarPlus")

	if topbarPlus then
		local success, result = pcall(require, topbarPlus)

		if success then
			v4 = result.new()
			v4:setName("Shop")
			v4:setLabel("Shop")
			v4:setOrder(3)
			v4.selected:Connect(function()
				if not v3:isOpen() then
					fn(nil)
				end
			end)
			v4.deselected:Connect(function()
				v3:close()
			end)
		end
	end

	shop:GetPropertyChangedSignal("Visible"):Connect(function()
		if not shop.Visible and v4 and v4.isSelected and not v3:isOpen() then
			v4:deselect()
		end
	end)

	local locker = gameUI:FindFirstChild("Locker")

	if locker and locker:IsA("GuiObject") then
		locker:GetPropertyChangedSignal("Visible"):Connect(function()
			if locker.Visible and v3:isOpen() then
				v3:close()
			end
		end)
	end

	showRestricted()
end

return Shop2