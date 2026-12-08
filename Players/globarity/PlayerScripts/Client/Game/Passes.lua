local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Passes = require((Game:WaitForChild("Passes")))
local Gifting = require((Game:WaitForChild("Gifting")))
local Emotes = require((Game:WaitForChild("Emotes")))
local Locker = require((Game:WaitForChild("Locker")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local Skeleton = require((Game:WaitForChild("MannequinAnimation"):WaitForChild("Skeleton")))
local DailyPack = require((Game:WaitForChild("DailyPack")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))
local Shop = require((script.Parent:WaitForChild("Shop")))
local Gifting2 = require((script.Parent:WaitForChild("Gifting")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")

local v = { spark = 0.2, gloss = 0.5 }
local v2 = { spark = 0.5, gloss = 0.6 }

local unit = (Vector3.new(-0.42, 0.2, -1)).Unit

local unit2 = (Vector3.new(-0.3, 0.22, -1)).Unit

local unit3 = (Vector3.new(0, 0.42, -1)).Unit

local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local Passes2 = {}

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function shopShine()
	local lobbyMenu = script.Parent:FindFirstChild("LobbyMenu")
	local shopShine2 = lobbyMenu and lobbyMenu:FindFirstChild("ShopShine")

	if not (shopShine2 and shopShine2:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, shopShine2)

	if success and type(result) == "table" and type(result.apply) == "function" then
		return result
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

	if result and type(result.play) == "function" then
		pcall(result.play, "Purchase")
	end
end

local function commas(p: number) -- 4 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function smooth(value: number) -- 3 equivalent calls inferred from this helper
	local v3 = math.clamp(value, 0, 1)
	return v3 * v3 * (3 - v3 * 2)
end

local function setAmount(row, text: string) -- 1 equivalent call inferred from this helper
	local amount = row and row:FindFirstChild("Amount")

	if not amount then
		return
	end

	amount.Text = text
	local uiAspectRatioConstraint = amount:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		uiAspectRatioConstraint.AspectRatio = math.max(1, #text * 0.5)
	end
end

local v3 = nil
local function offPitch(character): boolean -- 1 equivalent call inferred from this helper
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v3 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local result

		if lobby and lobby:IsA("ModuleScript") then
			local success
			success, result = pcall(require, lobby)

			if not success or type(result) ~= "table" then
				result = nil
			end
		end

		v3 = result or false
	end

	local benched

	if v3 then
		benched = v3.benched
	end

	return benched ~= nil and benched() == true
end

local function inLobby() -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character

	if character == nil then
		return LocalPlayer:GetAttribute("InTutorial") ~= true
	end

	return offPitch(character) and LocalPlayer:GetAttribute("InTutorial") ~= true -- inferred equivalent call
end

local function canGift(): boolean -- 1 equivalent call inferred from this helper
	return LocalPlayer:GetAttribute(Gifting.RESTRICTED) ~= true and LocalPlayer:GetAttribute(Passes.RESTRICTED) == false
end

local function nameOf(p)
	local label = Shop.label({ kind = p.kind, name = p.name })

	if p.kind == "Emote" then
		return label .. " EMOTE"
	end

	if p.kind == "Expression" and not string.find(label, "FACE", 1, true) then
		return label .. " FACE"
	end

	return label
end

local function joined(items)
	local v4 = {}

	for _, item in items do
		table.insert(v4, nameOf(item))
	end

	return table.concat(v4, " + ")
end

local function emoteOf(p) -- 3 equivalent calls inferred from this helper
	for _, item in p.items do
		if item.kind == "Emote" then
			return item
		end
	end

	return nil
end

local function headItems(p)
	local result = {}

	for _, item in p.items do
		if item.kind ~= "Emote" then
			table.insert(result, item)
		end
	end

	return result
end

local function summary(p)
	local v4 = {}

	if p.coins > 0 then
		table.insert(v4, commas(p.coins) .. " COINS") -- inferred equivalent call
	end

	local count = #p.items
	local rarity

	if count > 0 then
		rarity = p.items[1].rarity
	end

	for _, item in p.items do
		if item.rarity ~= rarity then
			rarity = nil
			break
		end
	end

	local item = emoteOf(p) -- inferred equivalent call

	if rarity or not item then
		table.insert(
			v4,
			count .. " " .. (not rarity and "" or string.upper(rarity) .. " ") .. (count == 1 and "ITEM" or "ITEMS")
		)
	else
		table.insert(v4, nameOf(item))

		if count > 1 then
			table.insert(v4, count - 1 .. (count == 2 and " ITEM" or " ITEMS"))
		end
	end

	return table.concat(v4, " + ")
end

local function bodyColors()
	local character = LocalPlayer.Character
	local attributes = {}
	local v4 = ""

	for _, v5 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v5 .. "Color")

		if typeof(attribute) ~= "Color3" then
			continue
		end

		attributes[v5] = attribute
		v4 ..= attribute:ToHex()
	end

	return attributes, v4
end

local function untag(folder)
	for _, v4 in { folder, unpack(folder:GetDescendants()) } do
		for _, tag in v4:GetTags() do
			CollectionService:RemoveTag(v4, tag)
		end
	end
end

local function settle(folder)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("Constraint") or descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end

	untag(folder)
end

local function newView(parent, name: string, p: number)
	local viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.Name = name
	viewportFrame.Size = UDim2.fromScale(1, 1)
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.Ambient = Color3.fromRGB(150, 150, 155)
	viewportFrame.LightColor = Color3.fromRGB(255, 248, 235)
	viewportFrame.LightDirection = CFrame.Angles(0, p, 0) * Vector3.new(-0.4, -0.7, 1)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.Parent = viewportFrame
	viewportFrame.CurrentCamera = camera
	viewportFrame.Parent = parent
	return viewportFrame
end

local function aim(p, vector3: Vector3, vector3_2: Vector3, p2: number, p3: number, p4: number, value: number?)
	local currentCamera = p.CurrentCamera

	if not currentCamera then
		return
	end

	local absoluteSize = p.AbsoluteSize
	local v4 = math.max(
		p2,
		p3 / math.max(not (absoluteSize.X > 0 and absoluteSize.Y > 0) and 1 or absoluteSize.X / absoluteSize.Y, 0.2)
	) / 0.2679491924311227 / p4 + p3 * (value or 0.5)
	currentCamera.CFrame = CFrame.lookAt(vector3 + vector3_2 * v4, vector3)
end

local function buildHead(items, p)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")
	local head = mannequin and mannequin:FindFirstChild("Head")

	if not (mannequin and mannequin:IsA("Model") and head and head:IsA("BasePart")) then
		return nil
	end

	local passHead = Instance.new("Model")
	passHead.Name = "PassHead"
	local clone = head:Clone()

	for _, child in clone:GetChildren() do
		if child:IsA("Constraint") or child:IsA("JointInstance") then
			child:Destroy()
		end
	end

	clone.CFrame = (mannequin:GetPivot():Inverse() * head.CFrame).Rotation
	clone.Anchored = true

	if p.Skin then
		clone.Color = p.Skin
	end

	clone.Parent = passHead
	passHead.PrimaryPart = clone
	local namesByKind = {}

	for _, item in items do
		namesByKind[item.kind] = item.name
	end

	Locker.dress(passHead, namesByKind)
	BodyLook.fitHead(clone)
	settle(passHead)
	return passHead
end

local function headView(swatch, p, p2, zIndex: number?)
	local head = buildHead(p, p2)

	if not head then
		return nil
	end

	local parent = newView(swatch, "View", 0)

	if zIndex then
		parent.ZIndex = zIndex
	end

	head.Parent = parent
	local pivot = head:GetPivot()
	local boundingBox, v4 = head:GetBoundingBox()
	local halfMagnitude = v4.Magnitude / 2
	local function fit() -- 1 equivalent call inferred from this helper
		aim(parent, boundingBox.Position, unit2, halfMagnitude, halfMagnitude, 1.05)
	end

	fit() -- inferred equivalent call
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local v5 = math.random() * 10
	return function(p3: number)
		local v6 = p3 + v5
		local v7 = math.sin(v6 * 2 * 3.141592653589793 / 5) * 0.5934119456780721
		local v8 = math.sin(v6 * 2 * 3.141592653589793 / 3.7) * 0.12217304763960307
		local v9 = 0.05 * v4.Y * math.sin(v6 * 2 * 3.141592653589793 / 3.4)
		head:PivotTo(CFrame.new(boundingBox.Position + Vector3.new(0, v9, 0)) * CFrame.Angles(v8, v7, 0) * CFrame.new(-boundingBox.Position) * pivot)
	end
end

local function coinView(swatch, coins: number)
	local coinPile = DailyPack.coinPile(coins)

	if not coinPile then
		return nil
	end

	untag(coinPile)
	local parent = newView(swatch, "View", 0)
	coinPile.Parent = parent
	local pivot = coinPile:GetPivot()
	local boundingBox, v4 = coinPile:GetBoundingBox()

	local halfMagnitude = Vector2.new(v4.X, v4.Z).Magnitude / 2
	local function fit() -- 1 equivalent call inferred from this helper
		aim(parent, boundingBox.Position, unit3, v4.Y / 2 + 0.2, halfMagnitude, 1.2)
	end

	fit() -- inferred equivalent call
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	return function(p: number)
		local v5 = 0.06 * v4.Y * math.sin(p * 2 * 3.141592653589793 / 3.4)
		coinPile:PivotTo(CFrame.new(boundingBox.Position + Vector3.new(0, v5, 0)) * CFrame.Angles(0, p * 0.75, 0) * CFrame.new(-boundingBox.Position) * pivot)
	end
end

local function partnerOf(folder, part, p)
	for _, descendant in folder:GetDescendants() do
		local part2 = nil
		local part3 = nil

		if descendant:IsA("WeldConstraint") then
			part2 = descendant.Part0
			part3 = descendant.Part1
		elseif descendant:IsA("JointInstance") then
			part2 = descendant.Part0
			part3 = descendant.Part1
		elseif descendant:IsA("RigidConstraint") then
			part2 = descendant.Attachment0 and descendant.Attachment0.Parent
			part3 = descendant.Attachment1 and descendant.Attachment1.Parent
		end

		if part2 == part and part3 and part3:IsA("BasePart") and p[part3] then
			return part3
		end

		if part3 == part and part2 and part2:IsA("BasePart") and p[part2] then
			return part2
		end
	end

	return nil
end

local function emoteView(parent, p: string, items, p2)
	local track = Emotes.track(p)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (track and mannequin and mannequin:IsA("Model")) then
		return nil
	end

	local passPerformer = mannequin:Clone()
	passPerformer.Name = "PassPerformer"
	local pelvis = passPerformer:FindFirstChild("Pelvis")

	if not (pelvis and pelvis:IsA("BasePart")) then
		passPerformer:Destroy()
		return nil
	end

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored = true
	root.CFrame = CFrame.new(pelvis.Position)
	root.Parent = passPerformer
	local attachment = Instance.new("Attachment")
	attachment.Parent = root
	local attachment2 = Instance.new("Attachment")
	attachment2.CFrame = pelvis.CFrame:ToObjectSpace(root.CFrame)
	attachment2.Parent = pelvis
	local animationConstraint = Instance.new("AnimationConstraint")
	animationConstraint.Attachment0 = attachment
	animationConstraint.Attachment1 = attachment2
	animationConstraint.Parent = pelvis
	local success, result = pcall(Skeleton.new, passPerformer, root)

	if not success then
		passPerformer:Destroy()
		return nil
	end

	MannequinRig.applyColors(passPerformer, p2)
	local namesByKind = {}

	for _, item in items do
		namesByKind[item.kind] = item.name
	end

	Locker.dress(passPerformer, namesByKind)

	local head = passPerformer:FindFirstChild("Head")
	local v4 = head and head:IsA("BasePart") and BodyLook.of(head)

	if v4 then
		BodyLook.syncFace(v4, head)
	end

	local parts = {}
	local v5 = {}

	for k, part in result.parts do
		if part == root then
			continue
		end

		parts[k] = part
		v5[part] = k
	end

	local head2 = passPerformer:FindFirstChild("Head")

	local v6 = {}

	for _, part in passPerformer:GetDescendants() do
		if not part:IsA("BasePart") or part == root or v5[part] then
			continue
		end

		local v7 = partnerOf(passPerformer, part, v5)

		if not v7 then
			v7 = if head2 and head2:IsA("BasePart") then head2 else nil
		end

		if v7 then
			table.insert(v6, {
				part = part,
				on = v5[v7],
				offset = v7.CFrame:Inverse() * part.CFrame
			})
		end
	end

	root:Destroy()
	settle(passPerformer)

	local function poseAt(p3: number)
		local v7 = CFrame.identity

		if track.travel then
			local sample = Emotes.sample(track, p3)
			v7 = CFrame.new(-sample.X, 0, -sample.Z)
		end

		return Emotes.pose(result, track, p3, v7)
	end

	local v7 = nil
	local function place(p3)
		if p3 == v7 then
			return
		end

		v7 = p3
		local solve = result:solve(p3)

		for k, cframe in solve do
			local v8 = parts[k]

			if v8 then
				v8.CFrame = cframe
			end
		end

		for _, v8 in v6 do
			local v9 = solve[v8.on]

			if v9 then
				v8.part.CFrame = v9 * v8.offset
			end
		end
	end

	local v8 = Vector3.new(1, 1, 1) * 1e999
	local v9 = Vector3.new(-1, -1, -1) * 1e999

	for i = 0, 23 do
		for _, v10 in result:solve(poseAt(track.duration * i / 23)) do
			v8 = v8:Min(v10.Position)
			v9 = v9:Max(v10.Position)
		end
	end

	local v10 = v8 - Vector3.new(0.9, 0.9, 0.9)
	local v11 = v9 + Vector3.new(0.9, 0.9, 0.9)
	local midpoint = (v10 + v11) / 2
	local v12 = (v11.Y - v10.Y) / 2
	local halfMagnitude = Vector2.new(v11.X - v10.X, v11.Z - v10.Z).Magnitude / 2
	local _, v13 = Emotes.sample(track, track.peak)
	local lookVector = v13.LookVector
	local v14 = not (Vector2.new(lookVector.X, lookVector.Z).Magnitude > 0.3) and 0
		or math.atan2(-lookVector.X, -lookVector.Z)
	local parent2 = newView(parent, "View", v14)
	passPerformer.Parent = parent2
	local v15 = CFrame.Angles(0, v14, 0) * unit
	local function fit() -- 1 equivalent call inferred from this helper
		aim(parent2, midpoint, v15, v12, halfMagnitude, 1.4, 0.3)
	end

	fit() -- inferred equivalent call
	parent2:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local v16 = poseAt(0)
	local v17 = poseAt(track.duration)
	local travel = track.travel or math.abs(track.turn) > 0.5

	local v18 = 0.3 + track.duration + 0.9 + (travel and 0.4 or 0.45)
	place(v16)
	local now = os.clock()
	return function(p3: number)
		local v19 = (p3 - now) % v18
		local imageTransparency = 0

		if v19 < 0.3 then
			place(v16)
		elseif v19 < 0.3 + track.duration then
			place(poseAt(v19 - 0.3))
		elseif v19 < 0.3 + track.duration + 0.9 then
			place(v17)
		else
			local v20 = v19 - 0.3 - track.duration - 0.9

			if travel then
				if v20 < 0.2 then
					place(v17)
					imageTransparency = smooth(v20 / 0.2) -- inferred equivalent call
				else
					place(v16)
					imageTransparency = 1 - smooth((v20 - 0.2) / 0.2) -- inferred equivalent call
				end
			else
				place(Skeleton.lerp(v17, v16, smooth(v20 / 0.45), CFrame.identity)) -- inferred equivalent call
			end
		end

		parent2.ImageTransparency = imageTransparency
	end
end

local function clearSlot(instance)
	if instance then
		for _, viewportFrame in instance:GetChildren() do
			if viewportFrame:IsA("ViewportFrame") then
				viewportFrame:Destroy()
			end
		end
	end
end

Passes2.views = {
	headView = headView,
	emoteView = emoteView,
	clearSlot = clearSlot,
	bodyColors = bodyColors
}

function Passes2.giftKind(_: string) end

function Passes2.setGiftKind(_: string) end

function Passes2.OnStart()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local shop = gameUI:WaitForChild("Shop", 30)
	local canvas = shop and shop:WaitForChild("Canvas", 10)
	local passes = canvas and canvas:FindFirstChild("Passes")

	if not (shop and canvas and passes) then
		return
	end

	local v4 = shopShine()
	local set = {}
	local v5 = {}
	local v6 = {}

	local function showPrice(data)
		local price = data.content:FindFirstChild("Price")
		local row = price and price:FindFirstChild("Row")
		local icon = row and row:FindFirstChild("Icon")
		local pass = data.pass
		local v7 = "..."
		local visible = true

		if set[pass.key] then
			visible = false
			v7 = "OWNED"
		elseif pass.passId == 0 then
			visible = false
			v7 = "COMING SOON"
		elseif data.price then
			v7 = commas(data.price) -- inferred equivalent call
		end

		if icon then
			icon.Visible = visible
		end

		setAmount(row, v7) -- inferred equivalent call
	end

	local function lookUp(state)
		local pass = state.pass

		if pass.passId == 0 or state.price or os.clock() - state.asked < 60 then
			return
		end

		state.asked = os.clock()
		task.spawn(function()
			local success, result = pcall(function()
				return MarketplaceService:GetProductInfoAsync(pass.passId, Enum.InfoType.GamePass)
			end)

			if success and type(result) == "table" and type(result.PriceInRobux) == "number" then
				state.price = result.PriceInRobux
				showPrice(state)
			end
		end)
	end

	local function buy(p)
		local pass = p.pass

		if set[pass.key] then
			Alert.show("You already have the " .. pass.name, 3)
			return
		end

		if pass.passId == 0 then
			Alert.show("Coming soon", 2)
			return
		end

		purchaseSound() -- inferred equivalent call
		local success, result = pcall(function()
			MarketplaceService:PromptGamePassPurchase(LocalPlayer, pass.passId)
		end)

		if not success then
			warn("[Passes] couldn't open the purchase prompt: " .. tostring(result))
		end
	end

	local gift = shop:FindFirstChild("Gift")
	local gifts = gift and gift:FindFirstChild("Gifts")
	local kinds = gifts and gifts:FindFirstChild("Kinds")
	local passes2 = gifts and gifts:FindFirstChild("Passes")
	local note = gifts and gifts:FindFirstChild("Note")
	local v7 = not note and "" or note.Text
	local steps = {}
	local lastTime = -1e999
	local function setKind(p: string)
		if not (gifts and passes2) then
			return
		end

		local visible = p == "Passes"
		local visible2 = p == "Coins"
		passes2.Visible = visible
		local items = gifts:FindFirstChild("Items")

		if items and items:IsA("GuiObject") then
			items.Visible = p == "Items"
		end

		if note then
			note.Text = visible and "The pass reaches them even if they leave the server."
				or p == "Items" and "The item reaches them even if they leave the server."
				or v7
		end

		for _, v8 in Gifting.gifts() do
			if v8.pass ~= nil then
				continue
			end

			local guiObject = gifts:FindFirstChild(v8.key)

			if guiObject and guiObject:IsA("GuiObject") then
				guiObject.Visible = visible2
			end
		end

		if kinds then
			for _, button in kinds:GetChildren() do
				if not button:IsA("GuiButton") then
					continue
				end

				local plate = button:FindFirstChild("Plate")
				local label = plate and plate:FindFirstChild("Label")
				local v8 = button.Name == p

				if not (plate and label) then
					continue
				end

				local backgroundColor = if v8 then color else color2
				plate.BackgroundColor3 = backgroundColor
				local textColor = if v8 then color2 else color
				label.TextColor3 = textColor
			end
		end
	end

	if kinds and passes2 then
		for _, button in kinds:GetChildren() do
			if button:IsA("GuiButton") then
				Button.bind(button, {
					onActivated = function()
						setKind(button.Name)
					end
				})
			end
		end

		setKind("Coins")

		if gift and gift:IsA("GuiObject") then
			gift:GetPropertyChangedSignal("Visible"):Connect(function()
				if gift.Visible and os.clock() - lastTime > 0.6 then
					setKind("Coins")
				end
			end)
		end
	end

	local function giftPass(data) -- 1 equivalent call inferred from this helper
		lastTime = os.clock()
		Gifting2.open(nil)
		setKind("Passes")
		task.delay(0.15, Gifting2.shine, data.key)
	end
	function Passes2.giftKind(p: string)
		lastTime = os.clock()
		Gifting2.open(nil)
		setKind(p)
	end
	Passes2.setGiftKind = setKind

	local function addCard(button, pass, offer: boolean)
		local fill = button and button:FindFirstChild("Fill")
		local content = fill and fill:FindFirstChild("Content")

		if not (button and button:IsA("GuiButton") and content) then
			return nil
		end

		local textColor = if pass.style == "Ruby" then color2 else color
		local result

		if v4 then
			local success
			success, result = pcall(v4.apply, button, pass.style, v)

			if not success then
				result = nil
			end
		end

		local title = content:FindFirstChild("Title")

		if title then
			title.Text = pass.title
			title.TextColor3 = textColor
		end

		local eyebrow = content:FindFirstChild("Eyebrow")

		if eyebrow then
			eyebrow.TextColor3 = textColor
		end

		local badge = content:FindFirstChild("Badge")
		local label = badge and badge:FindFirstChild("Label")

		if label then
			label.Text = pass.badge
		end

		local tag = content:FindFirstChild("Tag")
		local label2 = tag and tag:FindFirstChild("Label")

		if tag then
			tag.Visible = pass.tag ~= nil
		end

		if label2 and pass.tag then
			label2.Text = pass.tag
		end

		local items = content:FindFirstChild("Items")

		if items then
			items.Text = joined(pass.items)
			items.TextColor3 = textColor
		end

		local captions = content:FindFirstChild("Captions")

		if captions then
			for _, label3 in captions:GetChildren() do
				if label3:IsA("TextLabel") then
					label3.TextColor3 = textColor
				end
			end

			local coins = captions:FindFirstChild("Coins")
			local head = captions:FindFirstChild("Head")
			local emote = captions:FindFirstChild("Emote")

			if coins then
				coins.Text = commas(pass.coins) .. " COINS" -- inferred equivalent call
			end

			if head then
				head.Text = joined(headItems(pass))
			end

			local item = emoteOf(pass) -- inferred equivalent call

			if emote and item then
				emote.Text = nameOf(item)
			end
		end

		local v8 = {
			pass = pass,
			button = button,
			content = content,
			shine = result,
			steps = {},
			price = nil,
			asked = -1e999,
			offer = offer,
			built = nil
		}

		table.insert(v5, v8)

		if not offer then
			v6[pass.key] = v8
		end

		Button.bind(button, {
			onActivated = function()
				buy(v8)
			end
		})

		local gift2 = content:FindFirstChild("Gift")

		if gift2 and gift2:IsA("GuiButton") then
			Button.bind(gift2, {
				onActivated = function()
					giftPass(pass) -- inferred equivalent call
				end
			})
		end

		showPrice(v8)
		return v8
	end

	for _, v8 in Passes.list() do
		addCard(passes:FindFirstChild(v8.key), v8, false)
	end

	local locker = gameUI:FindFirstChild("Locker")
	local pass = Passes.pass("Starter")
	local v8

	if locker and pass then
		v8 = addCard(locker:FindFirstChild("StarterOffer"), pass, true)
	else
		v8 = nil
	end

	local size

	if v8 then
		size = v8.button.Size
	else
		size = UDim2.new()
	end

	local function hideOffer() -- 5 equivalent calls inferred from this helper
		if v8 then
			v8.button.Visible = false
		end
	end

	if passes2 then
		for _, v9 in Passes.list() do
			local child = passes2:FindFirstChild(v9.key)

			if not child then
				continue
			end

			local amount = child:FindFirstChild("Amount")

			if amount then
				amount.Text = v9.title
			end

			local bonus = child:FindFirstChild("Bonus")

			if bonus then
				bonus.Text = summary(v9)
				bonus.Visible = true
			end

			local swatch = child:FindFirstChild("Swatch")

			if swatch and v4 then
				local success, result = pcall(v4.apply, swatch, v9.style, v2)

				if success and result then
					table.insert(steps, result.step)
				end
			end

			local buy2 = child:FindFirstChild("Buy")

			if buy2 and buy2:IsA("GuiButton") then
				Gifting2.addButton(buy2, v9.key)
			end
		end
	end

	local function showGiftButtons()
		local visible = canGift() -- inferred equivalent call

		for _, v9 in v5 do
			local gift2 = v9.content:FindFirstChild("Gift")

			if gift2 and gift2:IsA("GuiObject") then
				gift2.Visible = visible
			end
		end

		if kinds and kinds:IsA("GuiObject") then
			kinds.Visible = visible
		end
	end
	showGiftButtons()
	LocalPlayer:GetAttributeChangedSignal(Gifting.RESTRICTED):Connect(showGiftButtons)

	local function spotsOf(instance)
		local result = {}

		if instance then
			for _, guiObject in instance:GetChildren() do
				if guiObject:IsA("GuiObject") then
					table.insert(result, {
						thing = guiObject,
						pos = guiObject.Position,
						size = guiObject.Size
					})
				end
			end
		end

		table.sort(result, function(a, b): boolean
			return a.pos.X.Scale < b.pos.X.Scale
		end)

		return result
	end

	local v9 = {}

	for _, v10 in v5 do
		v9[v10] = {
			views = spotsOf(v10.content:FindFirstChild("Views")),
			captions = spotsOf(v10.content:FindFirstChild("Captions"))
		}
	end

	local function share(list, p: number, flag: boolean)
		local v10 = {}

		for _, item in list do
			local visible = flag or item.thing.Name ~= "Coins"
			item.thing.Visible = visible

			if visible then
				table.insert(v10, item)
			end
		end

		for k, v11 in v10 do
			if #v10 == #list then
				v11.thing.Position = v11.pos
				v11.thing.Size = v11.size
			else
				v11.thing.Position = UDim2.new(UDim.new((k - 1) / #v10 + p, 0), v11.pos.Y)
				v11.thing.Size = UDim2.new(UDim.new(1 / #v10 - p * 2, 0), v11.size.Y)
			end
		end
	end

	local function arrangeOffer(p, views, visible: boolean)
		for _, item in views do
			item.thing.Position = item.pos
			item.thing.Size = item.size

			if item.thing.Name == "Coins" then
				item.thing.Visible = visible
			elseif item.thing.Name == "Head" and not visible then
				item.thing.Position = UDim2.new(item.pos.X, UDim.new(0.5 - item.size.Y.Scale / 2, 0))
			end
		end

		local items = p.content:FindFirstChild("Items")

		if items then
			local text = joined(p.pass.items)

			if visible then
				text = commas(p.pass.coins) .. " COINS + " .. text -- inferred equivalent call
			end

			items.Text = text
		end
	end
	local function arrange()
		for _, v10 in v5 do
			local visible = Passes.coinsFor(v10.pass, LocalPlayer) > 0
			local v11 = v9[v10]

			if v10.offer then
				arrangeOffer(v10, v11.views, visible)
			else
				share(v11.views, 0, visible)
				share(v11.captions, 0.01, visible)
			end
		end

		showGiftButtons()
	end
	arrange()

	local function setOwned(result)
		if type(result) ~= "table" then
			return
		end

		set = {}

		for k, item in result do
			if item == true then
				set[k] = true
			end
		end

		for _, v10 in v5 do
			showPrice(v10)
		end

		if set.Starter then
			hideOffer() -- inferred equivalent call
		end
	end
	task.spawn(Net.Connect, Net, Passes.OWNED, setOwned)
	task.spawn(function()
		local success, result = pcall(function()
			return Net:Invoke(Passes.LOAD)
		end)

		if success then
			setOwned(result)
		end
	end)

	local function viewKey() -- 1 equivalent call inferred from this helper
		local v10, v11 = bodyColors()
		return v10, v11 .. (LocalPlayer:GetAttribute(Passes.RESTRICTED) == false and "|coins" or "|no coins")
	end

	local function buildCard(state, p, built: string)
		if state.built == built then
			return
		end

		state.built = built
		table.clear(state.steps)
		local views = state.content:FindFirstChild("Views")

		if views then
			local pass2 = state.pass
			local item = emoteOf(pass2) -- inferred equivalent call
			local v10 = headItems(pass2)
			local coins = views:FindFirstChild("Coins")
			local head = views:FindFirstChild("Head")
			local emote = views:FindFirstChild("Emote")
			clearSlot(coins)
			clearSlot(head)
			clearSlot(emote)

			if head and head:IsA("GuiObject") then
				head.ZIndex = 2
			end

			local v11 = {}
			local coinsFor = Passes.coinsFor(pass2, LocalPlayer)

			if coins and coinsFor > 0 then
				local success, result = pcall(coinView, coins, coinsFor)

				if not success then
					result = nil
				end

				table.insert(v11, result)
			end

			if head and #v10 > 0 then
				local success, result = pcall(headView, head, v10, p)

				if not success then
					result = nil
				end

				table.insert(v11, result)
			end

			if emote and item then
				local success, result = pcall(emoteView, emote, item.name, v10, p)

				if success then
					table.insert(v11, result)
				else
					warn("[Passes] " .. pass2.key .. "'s emote view: " .. tostring(result))
				end
			end

			for _, v12 in v11 do
				if v12 then
					table.insert(state.steps, v12)
				end
			end
		end
	end

	local v10 = nil
	local function build()
		local v11, built = viewKey() -- inferred equivalent call

		for _, v12 in v5 do
			if not v12.offer then
				buildCard(v12, v11, built)
			end
		end

		if built == v10 then
			return
		end

		v10 = built

		if passes2 then
			for _, v12 in Passes.list() do
				local child = passes2:FindFirstChild(v12.key)
				local swatch = child and child:FindFirstChild("Swatch")

				if not swatch then
					continue
				end

				clearSlot(swatch)
				local v13 = headItems(v12)
				pcall(function()
					if v12.coins > 0 then
						coinView(swatch, v12.coins)
					elseif #v13 > 0 then
						headView(swatch, v13, v11)
					end
				end)
			end
		end
	end

	local function onScreen(): boolean -- 1 equivalent call inferred from this helper
		if not (shop.Visible and canvas.Visible and passes.Visible) then
			return false
		end

		local y = canvas.AbsolutePosition.Y
		local v11 = y + canvas.AbsoluteWindowSize.Y
		local y2 = passes.AbsolutePosition.Y
		return y < y2 + passes.AbsoluteSize.Y and y2 < v11
	end

	shop:GetPropertyChangedSignal("Visible"):Connect(function()
		if shop.Visible then
			build()

			for _, v11 in v5 do
				lookUp(v11)
			end
		end
	end)

	if shop.Visible then
		build()
	end

	for _, v11 in v5 do
		lookUp(v11)
	end

	LocalPlayer:GetAttributeChangedSignal(Passes.RESTRICTED):Connect(function()
		arrange()

		if shop.Visible then
			build()
		end

		if v8 and v8.button.Visible then
			buildCard(v8, viewKey())
		end
	end)

	local v11 = nil
	local count = 0
	local function showOffer()
		if not v8 or not locker or not locker.Visible or v8.button.Visible then
			return
		end

		if v11 == false and not set.Starter and v8.pass.passId ~= 0 and inLobby() then -- inferred equivalent call
			buildCard(v8, viewKey())
			lookUp(v8)
			showPrice(v8)
			local button = v8.button
			button.Size = UDim2.fromScale(size.X.Scale * 0.55, size.Y.Scale * 0.55)
			button.Visible = true
			TweenService:Create(button, tweenInfo, { Size = size }):Play()
		end
	end

	if v8 and locker then
		local close = v8.content:FindFirstChild("Close")

		if close and close:IsA("GuiButton") then
			Button.bind(close, {
				onActivated = function()
					v11 = true
					hideOffer() -- inferred equivalent call
					Net:RemoteEvent(Passes.OFFER_CLOSED):FireServer("Starter")
				end
			})
		end

		locker:GetPropertyChangedSignal("Visible"):Connect(function()
			count += 1

			local offerAway = Passes2.offerAway

			if offerAway then
				offerAway(nil)
			end

			if locker.Visible then
				local v12 = count
				task.delay(5, function()
					if count == v12 then
						showOffer()
					end
				end)
			else
				hideOffer() -- inferred equivalent call
			end
		end)
		task.spawn(function()
			local success, result = pcall(function()
				return Net:Invoke(Passes.OFFERS_LOAD)
			end)

			v11 = not success or type(result) ~= "table" or result.Starter == true
		end)
	end

	local parent

	if v8 then
		parent = v8.button.Parent
	else
		parent = nil
	end

	local flag = false
	function Passes2.offerAway(parent2): boolean
		if not (v8 and parent) then
			return false
		end

		local button = v8.button

		if parent2 == nil then
			if flag then
				flag = false
				hideOffer() -- inferred equivalent call
				button.Parent = parent
			end
		else
			if flag or button.Visible or locker and locker.Visible then
				return false
			end

			if v11 == false and not set.Starter and v8.pass.passId ~= 0 and inLobby() then -- inferred equivalent call
				flag = true
				button.Parent = parent2
				buildCard(v8, viewKey())
				lookUp(v8)
				showPrice(v8)
				button.Size = UDim2.fromScale(size.X.Scale * 0.55, size.Y.Scale * 0.55)
				button.Visible = true
				TweenService:Create(button, tweenInfo, { Size = size }):Play()
				return true
			end
		end

		return false
	end

	RunService.Heartbeat:Connect(function()
		local now = os.clock()

		if v8 and v8.button.Visible and (locker and locker.Visible or v8.button.Parent ~= locker) then
			if v8.shine then
				v8.shine.step(now)
			end

			for _, step in v8.steps do
				step(now)
			end
		end

		if not shop.Visible then
			return
		end

		if onScreen() then -- inferred equivalent call
			for _, v12 in v5 do
				if not v12.button.Visible or v12.offer then
					continue
				end

				if v12.shine then
					v12.shine.step(now)
				end

				for _, step in v12.steps do
					step(now)
				end
			end
		end

		if passes2 and passes2.Visible and gift and gift.Visible then
			for _, v12 in steps do
				v12(now)
			end
		end
	end)

	task.spawn(Net.Connect, Net, Passes.GRANTED, function(data)
		if type(data) ~= "table" then
			return
		end

		local pass2 = Passes.pass(data.key)

		if not pass2 then
			return
		end

		set[pass2.key] = true
		local v12 = v6[pass2.key]

		if v12 then
			showPrice(v12)
		end

		if pass2.key == "Starter" then
			hideOffer() -- inferred equivalent call
		end

		local fromName

		if type(data.fromName) == "string" then
			fromName = data.fromName
		end

		if data.how == "join" then
			Alert.show("Your " .. pass2.name .. " is in! Find it in your locker", 5)
			return
		end

		if data.how == "gift" then
			Alert.show((fromName or "Someone") .. " sent you the " .. pass2.name .. "!", 4)
		end

		local packOpening = script.Parent:FindFirstChild("PackOpening")
		local result

		if packOpening and packOpening:IsA("ModuleScript") then
			local success
			success, result = pcall(require, packOpening)

			if not success or type(result) ~= "table" then
				result = nil
			end
		else
			result = nil
		end

		local v13 = not (locker == nil) and locker.Visible

		if result and type(result.play) == "function" and inLobby() and not v13 and type(data.results) == "table" then -- inferred equivalent call
			task.spawn(function()
				pcall(Shop.close)

				if not pcall(result.play, {
					pack = "Daily",
					skin = { design = pass2.skin[1], rarity = pass2.skin[2] },
					results = data.results
				}) then
					Alert.show("Got the " .. pass2.name .. "! Find it in your locker", 4)
				end
			end)
		elseif data.how ~= "gift" then
			Alert.show("Got the " .. pass2.name .. "! Find it in your locker", 4)
		end
	end)
end

return Passes2