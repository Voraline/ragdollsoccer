local LocalizationService = game:GetService("LocalizationService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local DailyFeatured = require((Game:WaitForChild("DailyFeatured")))
local Gifting = require((Game:WaitForChild("Gifting")))
local Passes = require((Game:WaitForChild("Passes")))
local Locker = require((Game:WaitForChild("Locker")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))
local Shop = require((script.Parent:WaitForChild("Shop")))
local Prices = require((script.Parent:WaitForChild("Prices")))
local Gifting2 = require((script.Parent:WaitForChild("Gifting")))
local Passes2 = require((script.Parent:WaitForChild("Passes")))

local LocalPlayer = Players.LocalPlayer

local function ownsItem(p): boolean
	return Shop.owns(p.kind, p.name) == true
end

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local v = { Epic = "Violet", Legendary = "Gold", Mythic = "Ruby", Iconic = "Onyx" }

local v2 = { spark = 0.2, gloss = 0.5 }
local v3 = { spark = 0.5, gloss = 0.6 }
local v4 = {
	Hair = "HAIR",
	Hat = "ACCESSORY",
	Face = "ACCESSORY",
	Emote = "EMOTE",
	Expression = "FACE"
}
local v5 = { "Hair", "Hat", "Face", "Expression" }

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

local function commas(p: number) -- 2 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function setAmount(instance, text: string) -- 2 equivalent calls inferred from this helper
	local amount = instance and instance:FindFirstChild("Amount")

	if not amount then
		return
	end

	amount.Text = text
	local uiAspectRatioConstraint = amount:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		uiAspectRatioConstraint.AspectRatio = math.max(1, #text * 0.5)
	end
end

local function canGift(): boolean -- 1 equivalent call inferred from this helper
	return LocalPlayer:GetAttribute(Gifting.RESTRICTED) ~= true and LocalPlayer:GetAttribute(Passes.RESTRICTED) == false
end

local function countdown(p: number) -- 1 equivalent call inferred from this helper
	local v6 = math.max(0, (math.floor(p)))
	return string.format("%02d:%02d:%02d", v6 // 3600, v6 // 60 % 60, v6 % 60)
end

local function kindLine(item) -- 2 equivalent calls inferred from this helper
	return string.upper(item.rarity) .. " " .. (v4[item.kind] or string.upper(item.kind))
end

local function setText(instance, childName: string, text: string, textColor: Color3?) -- 6 equivalent calls inferred from this helper
	local label = instance and instance:FindFirstChild(childName)

	if label and label:IsA("TextLabel") then
		label.Text = text

		if textColor then
			label.TextColor3 = textColor
		end
	end
end

return {
	OnStart = function()
		local shop = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild("Shop", 30)
		local canvas = shop and shop:WaitForChild("Canvas", 10)
		local featured = canvas and canvas:WaitForChild("Featured", 10)

		if not (shop and canvas and featured) then
			return
		end

		local views = Passes2.views
		local v6 = shopShine()
		local gift = shop:FindFirstChild("Gift")
		local gifts = gift and gift:FindFirstChild("Gifts")
		local kinds = gifts and gifts:FindFirstChild("Kinds")
		local items = kinds and kinds:FindFirstChild("Items")
		local items2 = gifts and gifts:FindFirstChild("Items")
		local size

		if kinds then
			size = kinds.Size
		else
			size = UDim2.new()
		end

		local sizesByGuiObject = {}

		if kinds then
			for _, guiObject in kinds:GetChildren() do
				if guiObject:IsA("GuiObject") then
					sizesByGuiObject[guiObject] = guiObject.Size
				end
			end
		end

		local v7 = {}
		local v8 = {}
		local v9 = nil
		task.spawn(function()
			local success, result = pcall(function()
				return Net:RemoteEvent(DailyFeatured.BUY)
			end)

			if not success then
				result = nil
			end

			v9 = result
		end)

		local function restyle(state, p, p2: string, p3)
			local style = v[p2] or "Gold"

			if state.style == style or not v6 then
				return
			end

			if state.shine then
				pcall(state.shine.destroy)
				state.shine = nil
			end

			local success, result = pcall(v6.apply, p, style, p3)

			if not success then
				result = nil
			end

			state.shine = result
			state.style = style
		end

		local function showPrice(p)
			local offer = p.offer
			local price = p.content:FindFirstChild("Price")
			local row = price and price:FindFirstChild("Row")
			local icon = row and row:FindFirstChild("Icon")
			local was = row and row:FindFirstChild("Was")
			local badge = p.content:FindFirstChild("Badge")

			if not offer then
				return
			end

			local item = offer.item
			local owns = Shop.owns(item.kind, item.name)
			local v10

			if offer.productId ~= 0 then
				v10 = Prices.get(offer.productId)
			end

			local v11 = "..."
			local visible = true

			if owns then
				visible = false
				v11 = "OWNED"
			elseif offer.productId == 0 then
				visible = false
				v11 = "COMING SOON"
			elseif v10 then
				v11 = commas(v10) -- inferred equivalent call
			end

			if icon then
				icon.Visible = visible
			end

			setAmount(row, v11) -- inferred equivalent call
			local v12 = DailyFeatured.WAS[item.rarity]
			local visible2 = not owns

			if visible2 then
				if v10 == nil or v12 == nil then
					visible2 = false
				else
					visible2 = v10 < v12
				end
			end

			if was then
				was.Visible = visible2

				if visible2 then
					local text = commas(v12) -- inferred equivalent call
					local inner = was:FindFirstChild("Inner")
					local amount = inner and inner:FindFirstChild("Amount")

					if amount and amount:IsA("TextLabel") then
						amount.Text = text
						local uiAspectRatioConstraint = amount:FindFirstChildOfClass("UIAspectRatioConstraint")

						if uiAspectRatioConstraint then
							uiAspectRatioConstraint.AspectRatio = #text * 0.5
						end
					end

					local uiAspectRatioConstraint = was:FindFirstChildOfClass("UIAspectRatioConstraint")

					if uiAspectRatioConstraint then
						uiAspectRatioConstraint.AspectRatio = (#text * 0.5 + 1) / 0.95
					end
				end
			end

			if badge then
				badge.Visible = visible2

				if visible2 then
					local text, textColor = string.format("SAVE %d%%", (math.floor((1 - v10 / v12) * 100 + 0.5)))
					setText(badge, "Label", text, textColor) -- inferred equivalent call
				end
			end
		end

		local function buy(state)
			local offer = state.offer

			if not offer then
				return
			end

			local item = offer.item

			if Shop.owns(item.kind, item.name) then
				Alert.show("You already have " .. Shop.label(item), 3)
				return
			end

			if offer.productId == 0 then
				Alert.show("Coming soon", 2)
				return
			end

			if os.clock() - state.lastBuy < 1 then
				return
			end

			state.lastBuy = os.clock()
			purchaseSound() -- inferred equivalent call

			if v9 then
				v9:FireServer(state.slot, item.name)
			end

			local success, result = pcall(function()
				MarketplaceService:PromptProductPurchase(LocalPlayer, offer.productId)
			end)

			if not success then
				warn("[FeaturedShop] couldn't open the purchase prompt: " .. tostring(result))
			end
		end

		local function giftItem(p) -- 1 equivalent call inferred from this helper
			Passes2.giftKind("Items")
			task.delay(0.15, Gifting2.shine, "Item_" .. p.slot)
		end

		for _, button in featured:GetChildren() do
			local fill = button:FindFirstChild("Fill")
			local content = fill and fill:FindFirstChild("Content")

			if not (button:IsA("GuiButton") and content and DailyFeatured.slotOf(button.Name)) then
				continue
			end

			local v10 = {
				slot = button.Name,
				button = button,
				content = content,
				shine = nil,
				style = nil,
				steps = {},
				offer = nil,
				built = nil,
				lastBuy = -1e999,
				unwatch = nil
			}

			restyle(v10, button, "Legendary", v2)
			table.insert(v7, v10)

			local timer = content:FindFirstChild("Timer")
			local label = timer and timer:FindFirstChild("Label")

			if label and label:IsA("TextLabel") then
				label.AutoLocalize = false
			end

			Button.bind(button, {
				onActivated = function()
					buy(v10)
				end
			})

			local gift2 = content:FindFirstChild("Gift")

			if gift2 and gift2:IsA("GuiButton") then
				Button.bind(gift2, {
					onActivated = function()
						giftItem(v10) -- inferred equivalent call
					end
				})
			end
		end

		local function paint(data)
			local offer = data.offer

			if not offer then
				return
			end

			local item = offer.item
			restyle(data, data.button, item.rarity, v2)
			local v10

			if data.shine and data.style ~= "Gold" then
				v10 = color2
			else
				v10 = color
			end

			setText(data.content, "Title", Shop.label(item), v10) -- inferred equivalent call
			setText(data.content, "Kind", kindLine(item), v10) -- inferred equivalent call
			showPrice(data)
		end

		local function showGiftPrice(p)
			local buy2 = p.frame:FindFirstChild("Buy")
			local price = buy2 and buy2:FindFirstChild("Price", true)
			local icon = price and price:FindFirstChild("Icon")
			local offer = p.offer

			if not offer then
				return
			end

			local featuredKey = Gifting.featuredKey(offer.item.kind, offer.item.rarity)
			local v10 = featuredKey and Gifting.gift(featuredKey)
			local v11 = not v10 and 0 or v10.productId

			if icon then
				icon.Visible = v11 ~= 0
			end

			setAmount(price, v11 == 0 and "COMING SOON" or Prices.text(v11)) -- inferred equivalent call
		end

		if items2 then
			for _, guiObject in items2:GetChildren() do
				if not (guiObject:IsA("GuiObject") and DailyFeatured.slotOf(guiObject.Name)) then
					continue
				end

				local v10 = {
					slot = guiObject.Name,
					frame = guiObject,
					swatch = guiObject:FindFirstChild("Swatch"),
					shine = nil,
					style = nil,
					steps = {},
					offer = nil,
					built = nil,
					unwatch = nil
				}

				table.insert(v8, v10)
				local buy2 = guiObject:FindFirstChild("Buy")

				if buy2 and buy2:IsA("GuiButton") then
					Gifting2.addButton(buy2, function()
						local offer = v10.offer

						if offer then
							return Gifting.featuredKey(offer.item.kind, offer.item.rarity), offer.item.name
						end

						return nil, nil
					end, "Item_" .. v10.slot)
				end
			end
		end

		local function paintRow(data)
			local offer = data.offer

			if not offer then
				return
			end

			if data.swatch then
				restyle(data, data.swatch, offer.item.rarity, v3)
			end

			local frame = data.frame
			local label, textColor = Shop.label(offer.item)
			setText(frame, "Amount", label, textColor) -- inferred equivalent call
			setText(data.frame, "Bonus", kindLine(offer.item), nil) -- inferred equivalent call
			showGiftPrice(data)
		end

		local v10 = {}
		local v11 = ""
		local function loadWorn() -- 3 equivalent calls inferred from this helper
			task.spawn(function()
				local success, result = pcall(function()
					return Net:Invoke(Locker.LOAD)
				end)

				if not success then
					return
				end

				local success2, result2 = pcall(Locker.clean, result)

				if not success2 or type(result2) ~= "table" then
					return
				end

				local v12 = {}
				local v13 = ""

				for _, kind in v5 do
					local name = result2[kind]

					if not (type(name) == "string" and name ~= "") then
						continue
					end

					table.insert(v12, { kind = kind, name = name })
					v13 ..= kind .. "=" .. name .. ";"
				end

				v10 = v12
				v11 = v13
			end)
		end

		local function itemView(instance, item, bodyColors, _: boolean)
			local views2 = instance:FindFirstChild("Views") or instance
			local head = views2:FindFirstChild("Head") or instance
			local emote = views2:FindFirstChild("Emote") or instance
			views.clearSlot(head)
			views.clearSlot(emote)
			local success, result = pcall(function()
				if item.kind == "Emote" then
					return views.emoteView(emote, item.name, v10, bodyColors)
				end

				return views.headView(head, { item }, bodyColors)
			end)

			if success then
				return result
			end

			warn("[FeaturedShop] " .. tostring(item.name) .. "'s view: " .. tostring(result))
			return nil
		end

		local function build()
			local bodyColors, v12 = views.bodyColors()
			local v13 = v12 .. "|" .. v11

			for _, v14 in v7 do
				local offer = v14.offer

				if not offer then
					continue
				end

				local built = v13 .. "|" .. offer.item.kind .. "/" .. offer.item.name

				if v14.built == built then
					continue
				end

				v14.built = built
				table.clear(v14.steps)
				local v15 = itemView(v14.content, offer.item, bodyColors, false)

				if v15 then
					table.insert(v14.steps, v15)
				end
			end

			for _, v14 in v8 do
				local offer = v14.offer

				if not (offer and v14.swatch) then
					continue
				end

				local built = v13 .. "|" .. offer.item.kind .. "/" .. offer.item.name

				if v14.built == built then
					continue
				end

				v14.built = built
				table.clear(v14.steps)
				local v15 = itemView(v14.swatch, offer.item, bodyColors, true)

				if v15 then
					table.insert(v14.steps, v15)
				end
			end
		end

		local v12 = 1e999
		local function showGiftButtons()
			local visible = canGift() -- inferred equivalent call

			for _, v13 in v7 do
				local gift2 = v13.content:FindFirstChild("Gift")

				if gift2 and gift2:IsA("GuiObject") then
					gift2.Visible = visible
				end
			end
		end

		local function showSwitch(visible: boolean)
			if not (kinds and items) then
				return
			end

			items.Visible = visible
			local uiListLayout = kinds:FindFirstChildOfClass("UIListLayout")
			local v13 = not uiListLayout and 0.03 or uiListLayout.Padding.Scale

			if visible then
				kinds.Size = UDim2.fromScale(0.56, size.Y.Scale)

				for k, v14 in sizesByGuiObject do
					k.Size = UDim2.fromScale((1 - 2 * v13) / 3, v14.Y.Scale)
				end
			else
				kinds.Size = size

				for k, size2 in sizesByGuiObject do
					k.Size = size2
				end
			end
		end

		local function refresh()
			local topOnly = DailyFeatured.topOnly()
			featured.Visible = topOnly
			showSwitch(topOnly)

			if topOnly then
				local serverTimeNow = workspace:GetServerTimeNow()
				local today, v13 = DailyFeatured.today(serverTimeNow)
				v12 = v13
				local v14 = {}

				for _, v15 in DailyFeatured.offers(today, ownsItem) do
					v14[v15.slot] = v15
				end

				for _, v15 in v7 do
					local offer2 = v14[v15.slot]
					local offer = v15.offer
					v15.offer = offer2

					if v15.unwatch then
						v15.unwatch()
						v15.unwatch = nil
					end

					if offer2 and offer2.productId ~= 0 then
						v15.unwatch = Prices.watch(offer2.productId, function()
							showPrice(v15)
						end)
					end

					v15.button.Visible = offer2 ~= nil

					if not offer or not offer2 or offer.item ~= offer2.item then
						v15.built = nil
					end

					paint(v15)
				end

				for _, v15 in v8 do
					local offer = v14[v15.slot]
					v15.offer = offer

					if v15.unwatch then
						v15.unwatch()
						v15.unwatch = nil
					end

					local v16 = offer and Gifting.featuredKey(offer.item.kind, offer.item.rarity)
					local v17 = v16 and Gifting.gift(v16)

					if v17 and v17.productId ~= 0 then
						v15.unwatch = Prices.watch(v17.productId, function()
							showGiftPrice(v15)
						end)
					end

					v15.frame.Visible = offer ~= nil
					paintRow(v15)
				end

				if shop.Visible then
					build()
				end
			else
				if items2 then
					if items2.Visible then
						Passes2.setGiftKind("Coins")
					end

					items2.Visible = false
				end

				v12 = 1e999
			end
		end

		workspace:GetAttributeChangedSignal(DailyFeatured.ATTR):Connect(refresh)
		workspace:GetAttributeChangedSignal(DailyFeatured.SWAP_ATTR):Connect(refresh)
		LocalPlayer:GetAttributeChangedSignal(Gifting.RESTRICTED):Connect(showGiftButtons)
		LocalPlayer:GetAttributeChangedSignal(Passes.RESTRICTED):Connect(showGiftButtons)
		showGiftButtons()
		refresh()
		loadWorn() -- inferred equivalent call
		local v13 = 0

		if Shop.changed then
			Shop.changed:Connect(function()
				for _, v14 in v7 do
					showPrice(v14)
				end

				if DailyFeatured.swapOn() then
					local now = os.clock()
					v13 = now
					task.delay(2.5, function()
						if v13 == now then
							refresh()
						end
					end)
				end
			end)
		end

		task.spawn(Net.Connect, Net, Gifting.SENT, function(p)
			local v14 = type(p) == "table"
				and type(p.item) == "table"
				and not p.kept
				and DailyFeatured.slotFor((tostring(p.item.kind)))

			if v14 then
				Gifting2.shine("Item_" .. v14.key)
			end
		end)

		shop:GetPropertyChangedSignal("Visible"):Connect(function()
			if shop.Visible and featured.Visible then
				loadWorn() -- inferred equivalent call
				build()
			end
		end)

		LocalPlayer.CharacterAdded:Connect(function()
			loadWorn() -- inferred equivalent call
		end)

		local function sectionOnScreen(): boolean -- 1 equivalent call inferred from this helper
			if not (shop.Visible and canvas.Visible and featured.Visible) then
				return false
			end

			local y = canvas.AbsolutePosition.Y
			local v14 = y + canvas.AbsoluteWindowSize.Y
			local y2 = featured.AbsolutePosition.Y
			return y < y2 + featured.AbsoluteSize.Y and y2 < v14
		end

		local v14 = -1

		local v15 = nil
		task.spawn(function()
			local success, result = pcall(function()
				return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
			end)

			if success then
				v15 = result
				v14 = -1
			end
		end)
		RunService.Heartbeat:Connect(function()
			if v12 == 1e999 then
				return
			end

			local serverTimeNow = workspace:GetServerTimeNow()

			if v12 <= serverTimeNow then
				refresh()
			end

			if not shop.Visible then
				return
			end

			local now = os.clock()

			if sectionOnScreen() then -- inferred equivalent call
				build()

				for _, v16 in v7 do
					if v16.shine then
						v16.shine.step(now)
					end

					for _, step in v16.steps do
						step(now)
					end
				end

				local v16 = math.floor(serverTimeNow)

				if v16 ~= v14 then
					v14 = v16
					local v17 = "ENDS IN " .. countdown(v12 - serverTimeNow) -- inferred equivalent call
					local v18 = v15

					if v18 then
						local success, result = pcall(function()
							return v18:Translate(featured, v17)
						end)

						if success and type(result) == "string" and result ~= "" then
							v17 = result
						end
					end

					for _, v19 in v7 do
						setText(v19.content:FindFirstChild("Timer"), "Label", v17) -- inferred equivalent call
					end
				end
			end

			if items2 and items2.Visible and gift and gift.Visible then
				build()

				for _, v16 in v8 do
					if v16.shine then
						v16.shine.step(now)
					end

					for _, step in v16.steps do
						step(now)
					end
				end
			end
		end)
	end
}