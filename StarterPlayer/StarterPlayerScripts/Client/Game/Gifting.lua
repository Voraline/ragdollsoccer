local MarketplaceService = game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Gifting = require((Shared:WaitForChild("Game"):WaitForChild("Gifting")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))
local Shop = require((script.Parent:WaitForChild("Shop")))
local Prices = require((script.Parent:WaitForChild("Prices")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("E2DBCB")

local commas = Gifting.commas

local function purchaseSound()
	local uiSounds = script.Parent:FindFirstChild("UISounds")

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success, result = pcall(require, uiSounds)

		if success and type(result) == "table" and type(result.play) == "function" then
			pcall(result.play, "Purchase")
		end
	end
end

local function headshot(value: number?) -- 3 equivalent calls inferred from this helper
	if type(value) == "number" and not (value <= 0) then
		return string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", value)
	end

	return ""
end

local v = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v = result
	end

	local benched

	if v then
		benched = v.benched
	end

	return benched ~= nil and benched() == true
end

local function inLobby() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	return (character == nil or offPitch(character)) and LocalPlayer:GetAttribute("InTutorial") ~= true
end

local function shine(parent)
	local shine2 = parent:FindFirstChild("Shine")

	if shine2 then
		shine2:Destroy()
	end

	local shine3 = Instance.new("Frame")
	shine3.Name = "Shine"
	shine3.Size = UDim2.fromScale(1, 1)
	shine3.BackgroundColor3 = Color3.new(1, 1, 1)
	shine3.BorderSizePixel = 0
	shine3.ZIndex = parent.ZIndex + 2

	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 20
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(0.7, 1),
		NumberSequenceKeypoint.new(1, 1)
	})

	uiGradient.Offset = Vector2.new(-1, 0)
	uiGradient.Parent = shine3
	shine3.Parent = parent
	local tween = TweenService:Create(
		uiGradient,
		TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ Offset = Vector2.new(1, 0) }
	)
	tween.Completed:Once(function()
		shine3:Destroy()
	end)
	tween:Play()
end

local function paintable(instance, onActivated)
	local fill = instance:FindFirstChild("Fill") or instance
	local v2 = Button.bind(instance, { onActivated = onActivated })
	local v3 = fill.BackgroundColor3
	local count = 0
	return function(backgroundColor: Color3, flag: boolean, flag2: boolean?)
		if backgroundColor == v3 then
			return
		end

		v3 = backgroundColor
		count += 1
		local v4 = count
		v2()

		if flag then
			local tween = TweenService:Create(
				fill,
				TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundColor3 = backgroundColor }
			)
			tween.Completed:Once(function()
				if v4 == count then
					v2 = Button.bind(instance, { onActivated = onActivated })
				end
			end)
			tween:Play()

			if flag2 then
				shine(fill)
			end
		else
			fill.BackgroundColor3 = backgroundColor
			v2 = Button.bind(instance, { onActivated = onActivated })
		end
	end
end

local function setAmount(price, text: string) -- 1 equivalent call inferred from this helper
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

local function showRobux(instance, productId: number) -- 2 equivalent calls inferred from this helper
	local price = instance:FindFirstChild("Price", true)
	Prices.watch(productId, function()
		setAmount(price, Prices.text(productId)) -- inferred equivalent call
	end)
end

local function fn() end

local Gifting2 = {}

function Gifting2.open(p: number?)
	fn(p)
end

local shineEntries = {}
local fn2
function Gifting2.addButton(button, p, shineKey: string?)
	if fn2 then
		fn2(button, p, shineKey)
	else
		table.insert(shineEntries, { button = button, key = p, shineKey = shineKey })
	end
end

local function fn3() end
function Gifting2.shine(p: string)
	fn3(p)
end

local function setupPage(gift)
	local players = gift:WaitForChild("Players")
	local list = players:WaitForChild("List")
	local grid = list:WaitForChild("Grid")
	local card = list:WaitForChild("Card")
	card.Visible = false
	card.Parent = nil
	local empty = players:WaitForChild("Empty")
	local box = players:WaitForChild("Search"):WaitForChild("Box")
	local gifts = gift:WaitForChild("Gifts")
	local v2 = gifts:WaitForChild("For")
	local label = v2:WaitForChild("Label")
	local icon = v2:FindFirstChild("Icon")
	local headshot2 = v2:FindFirstChild("Headshot")
	local head = players:FindFirstChild("Head")
	local step = head and head:FindFirstChild("Step")

	local v3 = {}
	local v4 = {}
	local v5 = {}
	local v6 = nil

	local v7 = {}

	local function canGet(instance): boolean -- 2 equivalent calls inferred from this helper
		return instance ~= LocalPlayer
			and instance.Parent == Players
			and instance:GetAttribute(Gifting.RESTRICTED) == false
	end

	local function meRestricted(): boolean -- 5 equivalent calls inferred from this helper
		return LocalPlayer:GetAttribute(Gifting.RESTRICTED) == true
			or LocalPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false
	end

	local function layout()
		local x = list.AbsoluteWindowSize.X
		local y = list.AbsoluteSize.Y
		local y2 = players.AbsoluteSize.Y

		if x <= 0 or y <= 0 or y2 <= 0 then
			return
		end

		local count = 0

		for _, v8 in v3 do
			if v8.Visible then
				count += 1
			end
		end

		local v8 = x * 0.485 / 3.4
		local v9 = x * 0.03
		local v10 = math.ceil(count / 2)
		local v11 = math.max(v10 * v8 + math.max(v10 - 1, 0) * v9, y)
		list.CanvasSize = UDim2.fromScale(0, v11 / y2)
		grid.CellSize = UDim2.fromScale(0.485, v8 / v11)
		grid.CellPadding = UDim2.fromScale(0.03, v9 / v11)
	end

	local function arrange()
		local text = string.lower(box.Text)
		local v8 = {}

		for k in v3 do
			table.insert(v8, k)
		end

		table.sort(v8, function(a, b)
			local v9 = v5[a.UserId] == true

			if v9 == (v5[b.UserId] == true) then
				return string.lower(a.DisplayName) < string.lower(b.DisplayName)
			end

			return v9
		end)
		local count = 0

		for k, v9 in v8 do
			local v10 = v3[v9]
			v10.LayoutOrder = k

			local visible = text == ""
				or string.find(string.lower(v9.DisplayName), text, 1, true) ~= nil
				or string.find(string.lower(v9.Name), text, 1, true) ~= nil
			v10.Visible = visible

			if visible then
				count += 1
			end
		end

		if meRestricted() then -- inferred equivalent call
			empty.Text = "GIFTS AREN'T AVAILABLE FOR YOUR ACCOUNT"
		elseif next(v3) == nil then
			empty.Text = "NOBODY ELSE IS IN THIS SERVER YET"
		else
			empty.Text = "NOBODY BY THAT NAME"
		end

		empty.Visible = count == 0
			or LocalPlayer:GetAttribute(Gifting.RESTRICTED) == true
			or LocalPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false
		list.Visible = LocalPlayer:GetAttribute(Gifting.RESTRICTED) ~= true
			and LocalPlayer:GetAttribute("PaidRandomItemsRestricted") == false
		layout()
	end

	local function showFor() -- 2 equivalent calls inferred from this helper
		local v8 = v6

		if v8 then
			label.Text = "FOR " .. string.upper(v8.DisplayName)

			if headshot2 then
				headshot2.Image = headshot(v8.UserId) -- inferred equivalent call
				headshot2.Visible = true
			end

			if icon then
				icon.Visible = false
			end
		else
			label.Text = "PICK A PLAYER FIRST"

			if headshot2 then
				headshot2.Visible = false
			end

			if icon then
				icon.Visible = true
			end
		end
	end

	local function showButtons(flag: boolean) -- 4 equivalent calls inferred from this helper
		local v8

		if v6 == nil then
			v8 = false
		else
			v8 = not meRestricted() -- inferred equivalent call
		end

		for _, v9 in v7 do
			local v10 = if v8 then color else color3
			v9(v10, flag)
		end
	end

	local function pick(p, flag: boolean)
		if p and not v3[p] then
			p = nil
		end

		if p == v6 then
			return
		end

		local v8 = v6
		v6 = p

		if v8 and v4[v8] then
			v4[v8](color2, flag)
		end

		if p and v4[p] then
			v4[p](color, flag, true)
		end

		showFor() -- inferred equivalent call
		showButtons(flag) -- inferred equivalent call
	end

	local function addCard(player)
		if not v3[player] and canGet(player) then -- inferred equivalent call
			local clone = card:Clone()
			clone.Name = "Player_" .. player.UserId
			local fill = clone:WaitForChild("Fill")
			local displayName = fill:WaitForChild("DisplayName")
			displayName.Text = player.DisplayName
			local userName = fill:WaitForChild("UserName")
			userName.Text = "@" .. player.Name
			local headshot_2 = fill:WaitForChild("Headshot")
			headshot_2.Image = headshot(player.UserId) -- inferred equivalent call
			clone.Visible = true
			v3[player] = clone
			v4[player] = paintable(clone, function()
				local v8

				if v6 ~= player then
					v8 = player
				end

				pick(v8, true)
			end)
			clone.Parent = list

			if v5[player.UserId] == nil then
				v5[player.UserId] = false
				task.spawn(function()
					local success, result = pcall(function()
						return LocalPlayer:IsFriendsWith(player.UserId)
					end)

					if success and result then
						v5[player.UserId] = true

						if v3[player] then
							arrange()
						end
					end
				end)
			end

			arrange()
		end
	end

	local function onScreen(): boolean
		local guiObject = gift

		while guiObject and guiObject:IsA("GuiObject") do
			if not guiObject.Visible then
				return false
			end

			guiObject = guiObject.Parent
		end

		return true
	end

	local function removeCard(object)
		local v8 = v3[object]

		if not v8 then
			return
		end

		v3[object] = nil
		v4[object] = nil

		if v6 == object then
			pick(nil, true)

			if onScreen() then
				Alert.show(object.DisplayName .. " left the server")
			end
		end

		v8:Destroy()
		arrange()
	end

	local function watchPlayer(object) -- 1 equivalent call inferred from this helper
		if object == LocalPlayer then
			return
		end

		object:GetAttributeChangedSignal(Gifting.RESTRICTED):Connect(function()
			if canGet(object) then -- inferred equivalent call
				addCard(object)
			else
				removeCard(object)
			end
		end)
		addCard(object)
	end

	local flag = false
	local fills = {}

	for _, v8 in Players:GetPlayers() do
		watchPlayer(v8) -- inferred equivalent call
	end

	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(removeCard)
	LocalPlayer:GetAttributeChangedSignal(Gifting.RESTRICTED):Connect(function()
		arrange()
		showButtons(false) -- inferred equivalent call
	end)
	box:GetPropertyChangedSignal("Text"):Connect(arrange)
	list:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(layout)
	players:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

	local function nudge() -- 1 equivalent call inferred from this helper
		Alert.show("Pick a player first")

		if step then
			shine(step)
		end
	end

	local function refused(p: string?, p2)
		local v8 = not p2 and "That player" or p2.DisplayName

		if p == "soon" then
			Alert.show("Coming soon")
		elseif p == "gone" then
			Alert.show(v8 .. " left the server")
		elseif p == "restricted" then
			Alert.show(meRestricted() and "Gifts aren't available for your account" or v8 .. " can't get gifts") -- inferred equivalent call
		elseif p == "loading" then
			Alert.show("Loading your data...")
		elseif p == "owned" then
			Alert.show(v8 .. " already has that")
		elseif p == "changed" then
			Alert.show("The featured items just changed. Pick again!")
		elseif p ~= "busy" then
			Alert.show("Couldn't start that gift. Try again in a moment.")
		end
	end

	local function give(p, p2: string?)
		if flag then
			return
		end

		local v8 = v6

		if meRestricted() then -- inferred equivalent call
			Alert.show(meRestricted() and "Gifts aren't available for your account" or "That player can't get gifts") -- inferred equivalent call
		elseif v8 and v3[v8] then
			if p.productId == 0 then
				if v8 then
					local _displayName = v8.DisplayName
				end

				Alert.show("Coming soon")
			else
				purchaseSound()
				flag = true

				local v9 = false
				local promptProductPurchaseFinishedConnection = MarketplaceService.PromptProductPurchaseFinished:Connect(function(p3, p4)
					if (p3 == LocalPlayer.UserId or p3 == LocalPlayer) and p4 == p.productId then
						v9 = true
					end
				end)
				local connection = Net:Connect(Gifting.CLOSED, function(p3)
					if type(p3) == "table" and p3.productId == p.productId then
						v9 = true
					end
				end)
				local success, result = pcall(function()
					return Net:Invoke(Gifting.START, v8.UserId, p.key, p2)
				end)

				if success and type(result) == "table" and result.ok then
					local lastTime = os.clock()

					while not v9 and os.clock() - lastTime < 180 do
						task.wait(0.1)
					end

					promptProductPurchaseFinishedConnection:Disconnect()
					connection:Disconnect()
					flag = false
				else
					promptProductPurchaseFinishedConnection:Disconnect()
					connection:Disconnect()
					flag = false
					local v10

					if success and type(result) == "table" then
						v10 = result.reason
					end

					refused(v10, v8)
				end
			end
		else
			nudge() -- inferred equivalent call
		end
	end

	for _, v8 in Gifting.gifts() do
		local child = gifts:FindFirstChild(v8.key)

		if not child then
			continue
		end

		local amount = child:FindFirstChild("Amount")

		if amount then
			amount.Text = commas(v8.coins) .. " COINS"
		end

		local bonus = child:FindFirstChild("Bonus")

		if bonus then
			bonus.Visible = v8.bonus ~= nil

			if v8.bonus then
				bonus.Text = v8.bonus
			end
		end

		local buy = child:FindFirstChild("Buy")

		if not (buy and buy:IsA("GuiButton")) then
			continue
		end

		showRobux(buy, v8.productId) -- inferred equivalent call
		local fill = buy:FindFirstChild("Fill")

		if fill then
			fills[v8.key] = fill
		end

		table.insert(v7, paintable(buy, function()
			task.spawn(give, v8)
		end))
	end

	fn2 = function(instance, callback, p: string?)
		local fill = instance:FindFirstChild("Fill")
		local fn4

		if type(callback) == "function" then
			if fill and p then
				fills[p] = fill
			end

			fn4 = function()
				local v8, v9 = callback()
				local v10

				if v8 then
					v10 = Gifting.gift(v8)
				end

				if v10 then
					task.spawn(give, v10, v9)
				else
					Alert.show("Coming soon")
				end
			end
		else
			local gift2 = Gifting.gift(callback)

			if not gift2 then
				return
			end

			showRobux(instance, gift2.productId) -- inferred equivalent call

			if fill then
				fills[gift2.key] = fill
			end

			fn4 = function()
				task.spawn(give, gift2)
			end
		end

		local v8 = paintable(instance, fn4)
		table.insert(v7, v8)
		local v9

		if
			v6 == nil
			or LocalPlayer:GetAttribute(Gifting.RESTRICTED) == true
			or LocalPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false
		then
			v9 = color3
		else
			v9 = color
		end

		v8(v9, false)
	end

	for _, v8 in shineEntries do
		fn2(v8.button, v8.key, v8.shineKey)
	end

	table.clear(shineEntries)
	fn3 = function(p: string)
		local parent = fills[p]

		if parent then
			shine(parent)
		end
	end

	task.spawn(Net.Connect, Net, Gifting.SENT, function(data)
		if type(data) ~= "table" then
			return
		end

		if type(data.item) == "table" then
			local v8 = type(data.item.name) ~= "string" and "the item"
				or Shop.label({ kind = data.item.kind, name = data.item.name })

			if data.kept then
				Alert.show(string.format("Your gift couldn't be sent, so %s is yours", v8), 4)
				return
			end

			local v9 = type(data.toName) ~= "string" and "them" or data.toName
			Alert.show(string.format("Sent %s to %s!", v8, v9), 4)
		elseif type(data.pass) == "string" then
			local gift2 = Gifting.gift(data.pass)
			local v8 = not gift2 and "pass" or string.gsub(gift2.name, "^Gift ", "")

			if data.kept then
				Alert.show(string.format("Your gift couldn't be sent, so the %s is yours", v8), 4)
				return
			end

			local v9 = type(data.toName) ~= "string" and "them" or data.toName
			Alert.show(string.format("Sent the %s to %s!", v8, v9), 4)

			if fills[data.pass] and gift.Visible then
				shine(fills[data.pass])
			end
		else
			local v8 = commas(tonumber(data.coins) or 0)

			if data.kept then
				Alert.show(string.format("Your gift couldn't be sent, so the %s coins are yours", v8), 4)
				return
			end

			local v9 = type(data.toName) ~= "string" and "them" or data.toName
			Alert.show(string.format("Sent %s coins to %s!", v8, v9), 4)

			for _, v10 in Gifting.gifts() do
				if not (v10.coins == tonumber(data.coins) and fills[v10.key] and gift.Visible) then
					continue
				end

				shine(fills[v10.key])
			end
		end
	end)
	showFor() -- inferred equivalent call
	showButtons(false) -- inferred equivalent call
	arrange()

	fn = function(p: number?)
		Shop.open("Gift")

		local playerByUserId = p and Players:GetPlayerByUserId(p)

		if playerByUserId then
			pick(playerByUserId, true)
		end
	end

	if type(Shop.addPage) == "function" then
		Shop.addPage("Gift", gift)
	else
		warn("[Gifting] Client.Game.Shop has no addPage: the GIFT tab is hidden")
		local tabs = gift.Parent and gift.Parent:FindFirstChild("Tabs")
		local gift2 = tabs and tabs:FindFirstChild("Gift")

		if gift2 and gift2:IsA("GuiObject") then
			gift2.Visible = false
		end
	end

	gift:GetPropertyChangedSignal("Visible"):Connect(function()
		if gift.Visible then
			layout()
		end
	end)

	local canvas = gift.Parent and gift.Parent:FindFirstChild("Canvas")
	local coins = canvas and canvas:FindFirstChild("Coins")
	local gifts2 = {}

	for _, v8 in Gifting.gifts() do
		local child = coins and coins:FindFirstChild(v8.key)
		local gift2 = child and child:FindFirstChild("Gift")

		if not (gift2 and gift2:IsA("GuiButton")) then
			continue
		end

		table.insert(gifts2, gift2)
		Button.bind(gift2, {
			onActivated = function()
				fn(nil)
				local v9 = fills[v8.key]

				if v9 then
					task.delay(0.15, shine, v9)
				end
			end
		})
	end

	local function showShortcuts() -- 2 equivalent calls inferred from this helper
		local visible = LocalPlayer:GetAttribute(Gifting.RESTRICTED) ~= true
			and LocalPlayer:GetAttribute("PaidRandomItemsRestricted") == false
			and type(Shop.addPage) == "function"

		for _, v8 in gifts2 do
			v8.Visible = visible
		end
	end

	showShortcuts() -- inferred equivalent call
	LocalPlayer:GetAttributeChangedSignal(Gifting.RESTRICTED):Connect(showShortcuts)
	LocalPlayer:GetAttributeChangedSignal("PaidRandomItemsRestricted"):Connect(function()
		arrange()
		showButtons(false) -- inferred equivalent call
		showShortcuts() -- inferred equivalent call
	end)
end

local function setupCard(giftReceived)
	local v2

	if giftReceived then
		v2 = Window.new(giftReceived, { startOpen = false })
	else
		v2 = nil
	end

	local fill = giftReceived and giftReceived:FindFirstChild("Fill")
	local headshot2 = fill and fill:FindFirstChild("Headshot")
	local text = fill and fill:FindFirstChild("Text")
	local reward = fill and fill:FindFirstChild("Reward")
	local amount = reward and reward:FindFirstChild("Amount")
	local coin = reward and reward:FindFirstChild("Coin")
	local v3

	if amount then
		v3 = amount.Size
	else
		v3 = UDim2.new()
	end

	local v4

	if amount then
		v4 = amount.TextXAlignment
	else
		v4 = Enum.TextXAlignment.Left
	end

	local thanks = fill and fill:FindFirstChild("Thanks")

	local data = {}
	local v5 = false
	local function showNext()
		if #data == 0 or v2 and v2:isOpen() then
			return
		end

		local v6 = {}

		if data[1].title then
			v6 = { table.remove(data, 1) }
		else
			local v7 = {}

			for _, v8 in data do
				local v9 = if v8.title then v7 else v6
				table.insert(v9, v8)
			end

			data = v7
		end

		local total = 0

		for _, v7 in v6 do
			total += tonumber(v7.coins) or 0
		end

		local v7 = v6[1]
		local title = v7.title
		local v8 = type(v7.fromName) ~= "string" and "Someone" or v7.fromName
		local v9

		if #v6 == 1 then
			v9 = v8
		else
			v9 = string.format("%s and %d more", v8, #v6 - 1)
		end

		if v2 and inLobby() then -- inferred equivalent call
			if headshot2 then
				headshot2.Image = headshot(v7.from) -- inferred equivalent call
			end

			if text then
				local text2

				if #v6 == 1 then
					text2 = v8 .. " sent you a gift!"
				else
					text2 = v9 .. " sent you gifts!"
				end

				text.Text = text2
			end

			if amount then
				amount.Text = title or "+" .. commas(total)
				local size

				if title then
					size = UDim2.fromScale(1, v3.Y.Scale)
				else
					size = v3
				end

				amount.Size = size
				local textXAlignment

				if title then
					textXAlignment = Enum.TextXAlignment.Center
				else
					textXAlignment = v4
				end

				amount.TextXAlignment = textXAlignment
			end

			if coin then
				coin.Visible = title == nil
			end

			v2:open()

			if
				thanks
				and GuiService.SelectedObject == nil
				and UserInputService:GetLastInputType().Name:find("Gamepad")
			then
				GuiService.SelectedObject = thanks
			end

			return
		end

		if title then
			Alert.show(string.format("%s sent you the %s!", v8, (tostring(v7.what))), 4)
		else
			Alert.show(string.format("%s sent you %s coins!", v9, commas(total)), 4)
		end

		if #data > 0 then
			task.delay(4, showNext)
		end
	end

	if thanks and v2 then
		Button.bind(thanks, {
			onActivated = function()
				v2:close()
			end
		})
	end

	if v2 then
		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.ButtonB and v2:isOpen() then
				v2:close()
			end
		end)
	end

	if giftReceived then
		giftReceived:GetPropertyChangedSignal("Visible"):Connect(function()
			if not giftReceived.Visible then
				if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(giftReceived) then
					GuiService.SelectedObject = nil
				end

				task.defer(showNext)
			end
		end)
	end

	Net:Connect(Gifting.RECEIVED, function(data2)
		if type(data2) ~= "table" then
			return
		end

		if type(data2.item) == "table" then
			local item = data2.item

			if item.duplicate then
				data2 = {
					from = data2.from,
					fromName = data2.fromName,
					coins = tonumber(item.refund) or 0
				}
			else
				local label = Shop.label({ kind = item.kind, name = item.name })
				data2 = {
					from = data2.from,
					fromName = data2.fromName,
					coins = 0,
					title = label,
					what = label
				}
			end
		elseif data2.pass == nil then
			if not tonumber(data2.coins) then
				return
			end
		else
			local gift = Gifting.gift(data2.pass)

			if gift and gift.card then
				data2 = {
					from = data2.from,
					fromName = data2.fromName,
					coins = 0,
					title = gift.title or string.upper((string.gsub(gift.name, "^Gift ", ""))),
					what = string.gsub(gift.name, "^Gift ", "")
				}
			else
				return
			end
		end

		table.insert(data, data2)

		if not v5 then
			v5 = true
			task.delay(0.8, function()
				v5 = false
				showNext()
			end)
		end
	end)
end

function Gifting2.OnStart()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	task.spawn(function()
		local giftReceived = gameUI:WaitForChild("GiftReceived", 30)

		if not giftReceived then
			warn("[Gifting] no GameUI.GiftReceived: gifts you get show as a line only")
		end

		setupCard(giftReceived)
	end)
	local shop = gameUI:WaitForChild("Shop", 30)
	local gift = shop and shop:WaitForChild("Gift", 30)

	if gift then
		setupPage(gift)
	else
		warn("[Gifting] no GameUI.Shop.Gift: gifts can't be sent from this screen")
	end
end

return Gifting2