local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local CardSkins = require((Game:WaitForChild("CardSkins")))
local parent = script.Parent.Parent
local Button = require((parent:WaitForChild("UI"):WaitForChild("Button")))
local CardSkins2 = require((parent:WaitForChild("CardSkins")))
local PlayerStats = require((parent:WaitForChild("PlayerStats")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")

local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v = { Left = "Blossom", Middle = "Spotlight", Right = "Magma" }
local v2 = { PlayerCards = 5, Boots = 6, Kit = 7 }

local v3 = {
	Player = true,
	Info = true,
	NameBar = true,
	Totals = true,
	Tier = true,
	Fx = true,
	Shine = true
}

local function at(instance, ...)
	for _, childName in { ... } do
		if not instance then
			return nil
		end

		instance = instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(p, text: string, ...)
	local label = at(p, ...)

	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function pct(p: number) -- 2 equivalent calls inferred from this helper
	return string.format("%.2f", p):gsub("0+$", ""):gsub("%.$", "") .. "%"
end

local function artCard(p: string)
	if p == "" then
		local skinCard = Instance.new("ImageLabel")
		skinCard.Name = "SkinCard"
		skinCard.BackgroundTransparency = 1
		skinCard.Size = UDim2.fromScale(1, 1)
		skinCard.Image = PlayerStats.classicArt()
		return skinCard
	else
		local card = CardSkins2.card(p)

		if not card then
			return nil
		end

		for _, child in card:GetChildren() do
			if v3[child.Name] then
				child:Destroy()
			end
		end

		return card
	end
end

local function chances(id: string)
	local chance = nil
	local chance2 = nil

	for _, v4 in CardSkins.packCards("daily") do
		if v4.id == id then
			chance = v4.chance
		end
	end

	for _, v4 in CardSkins.packCards("match") do
		if v4.id == id then
			chance2 = v4.chance
		end
	end

	return chance, chance2
end

local function howText(skin)
	local lines = CardSkins.LINES

	if skin.source == "pack" or skin.source == "event" then
		local v4, v5 = chances(skin.id)

		if v4 or v5 then
			local v6

			if skin.source == "event" then
				v6 = lines.event
			else
				v6 = lines.pack
			end

			return string.format(v6, pct(v4 or 0), pct(v5 or 0)) -- inferred equivalent call
		elseif skin.source == "event" then
			return lines.eventOff
		else
			return lines.locked
		end
	else
		if skin.source == "earned" then
			return string.format(lines[skin.stat] or lines.locked, CardSkins2.commas(skin.goal or 0))
		end

		if skin.source == "club" then
			return lines.club
		end

		if skin.source == "country" then
			return lines.country
		end

		return lines.locked
	end
end

return {
	start = function(data)
		local frame = data.frame
		local page = data.page
		local templates = data.templates
		local list = page:FindFirstChild("List")
		local cardRow = templates:FindFirstChild("CardRow")
		local cardHeading = templates:FindFirstChild("CardHeading")
		local cardStand = frame:FindFirstChild("CardStand")

		if not (list and list:IsA("ScrollingFrame") and cardRow and cardRow:IsA("GuiButton") and cardHeading and cardHeading:IsA("GuiObject")) then
			return nil
		end

		local pages = frame:FindFirstChild("Pages")
		local home = frame:FindFirstChild("Home")
		local playerCards = home and home:FindFirstChild("PlayerCards")
		local uiListLayout = list:FindFirstChildWhichIsA("UIListLayout")

		local layoutOrdersByChildName = {}

		if home then
			for childName in v2 do
				local guiObject = home:FindFirstChild(childName)

				if guiObject and guiObject:IsA("GuiObject") then
					layoutOrdersByChildName[childName] = guiObject.LayoutOrder
				end
			end
		end

		local rows = {}
		local rows2 = {}
		local countryHeading = cardHeading:Clone()
		countryHeading.Name = "CountryHeading"
		countryHeading.Visible = true
		countryHeading.Parent = list

		local function shade(data2, flag: boolean?)
			local v4 = data2.locked and not data2.lit

			for instance, color4 in data2.images do
				if v4 then
					color4 = Color3.new(color4.R * 0.3, color4.G * 0.3, color4.B * 0.3)
				end

				if flag then
					instance.ImageColor3 = color4
				else
					TweenService:Create(instance, tweenInfo, { ImageColor3 = color4 }):Play()
				end
			end

			local lock = data2.lock

			if lock then
				local imageTransparency = v4 and 0 or 1

				if flag then
					lock.ImageTransparency = imageTransparency
				else
					TweenService:Create(lock, tweenInfo, { ImageTransparency = imageTransparency }):Play()
				end
			end
		end

		local v4 = nil
		local function light(row, lit: boolean) -- 3 equivalent calls inferred from this helper
			if row.lit == lit then
				return
			end

			row.lit = lit

			if lit and v4 and v4 ~= row then
				v4.lit = false
				shade(v4)
			end

			local v5

			if lit then
				v5 = row
			elseif v4 ~= row then
				v5 = v4
			end

			v4 = v5
			shade(row)
		end

		local function picture(state)
			if state.card then
				state.card:Destroy()
				state.card = nil
			end

			table.clear(state.images)
			local folder = artCard(state.id)

			if not folder then
				return
			end

			folder.ZIndex = 2

			if state.id == "" then
				folder.Parent = state.holder
			else
				CardSkins2.fit(folder, state.holder)
			end

			state.card = folder
			local function keep(image) -- 2 equivalent calls inferred from this helper
				if image:IsA("ImageLabel") then
					state.images[image] = image.ImageColor3
				end
			end

			keep(folder) -- inferred equivalent call

			for _, descendant in folder:GetDescendants() do
				keep(descendant) -- inferred equivalent call
			end

			local v5 = state.locked and not state.lit

			for k, color4 in state.images do
				if v5 then
					color4 = Color3.new(color4.R * 0.3, color4.G * 0.3, color4.B * 0.3)
				end

				k.ImageColor3 = color4
			end

			local lock = state.lock

			if lock then
				lock.ImageTransparency = v5 and 0 or 1
			end
		end

		local function fn() end
		local function newRow(id: string, skin)
			local clone = cardRow:Clone()
			clone.Name = id == "" and "Classic" or id
			clone.Visible = true
			local thumb = clone:FindFirstChild("Thumb")
			local image = at(clone, "Thumb", "Lock")
			local row = {
				id = id,
				skin = skin,
				button = clone,
				holder = thumb,
				card = nil,
				images = {},
				lock = 0,
				locked = false,
				lit = false
			}

			if not (image and image:IsA("ImageLabel")) then
				image = nil
			end

			row.lock = image

			local label = at(clone, "Name")

			if label and label:IsA("TextLabel") then
				local text

				if skin then
					text = skin.name
				else
					text = CardSkins.CLASSIC
				end

				label.Text = text
			end

			clone.MouseEnter:Connect(function()
				if row.locked then
					local v5 = row

					if v5.lit == true then
						return
					end

					v5.lit = true

					if v4 and v4 ~= v5 then
						v4.lit = false
						shade(v4)
					end

					v4 = v5
					shade(v5)
				end
			end)
			clone.MouseLeave:Connect(function()
				if row.locked then
					light(row, false) -- inferred equivalent call
				end
			end)
			clone.SelectionGained:Connect(function()
				if row.locked then
					local v5 = row

					if v5.lit == true then
						return
					end

					v5.lit = true

					if v4 and v4 ~= v5 then
						v4.lit = false
						shade(v4)
					end

					v4 = v5
					shade(v5)
				end
			end)
			clone.SelectionLost:Connect(function()
				if row.locked then
					light(row, false) -- inferred equivalent call
				end
			end)
			Button.bind(clone, {
				onActivated = function()
					if not row.locked then
						fn(row)
					elseif UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
						light(row, not row.lit) -- inferred equivalent call
					end
				end
			})

			clone.Parent = list
			table.insert(rows, row)
			rows2[id] = row
			picture(row)
			return row
		end

		newRow("", nil)

		for _, v5 in CardSkins.SKINS do
			newRow(v5.id, v5)
		end

		local function fit()
			local x = list.AbsoluteSize.X
			local scrollBarThickness = math.max(4, (math.round(x * 0.014)))
			list.ScrollBarThickness = scrollBarThickness
			local v5 = x - scrollBarThickness - 2

			for _, v6 in rows do
				v6.button.Size = UDim2.new(1, -scrollBarThickness - 2, 0, (math.floor(v5 * 0.24)))
			end

			countryHeading.Size = UDim2.new(1, -scrollBarThickness - 2, 0, (math.floor(v5 * 0.22)))

			if uiListLayout then
				uiListLayout.Padding = UDim.new(0, (math.max(2, (math.floor(v5 * 0.018)))))
			end
		end
		list.CanvasSize = UDim2.new()
		list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		list.ScrollingDirection = Enum.ScrollingDirection.Y
		list.VerticalScrollBarInset = Enum.ScrollBarInset.None
		list:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()

		local v5 = ""
		local function refresh()
			local on = CardSkins.isOn()
			local mine = CardSkins2.mine()
			local worn = CardSkins2.worn()
			local v6 = type(mine.c) ~= "number" and 0 or mine.c
			local v7 = true

			for _, v8 in CardSkins.COUNTRIES do
				if not CardSkins2.owns("Country" .. v8[1]) then
					v7 = false
					break
				end
			end

			local count = 0
			local button = nil
			local function place(p) -- 4 equivalent calls inferred from this helper
				count += 1
				p.button.LayoutOrder = count

				if not button then
					button = p.button
				end
			end

			for _, v8 in rows do
				if not (v8.skin and v8.skin.source ~= "country" and CardSkins2.owns(v8.id)) then
					continue
				end

				place(v8) -- inferred equivalent call
			end

			place(rows2[""]) -- inferred equivalent call

			for _, v8 in rows do
				if not v8.skin or v8.skin.source == "country" or CardSkins2.owns(v8.id) then
					continue
				end

				place(v8) -- inferred equivalent call
			end

			count += 1
			countryHeading.LayoutOrder = count

			for _, v8 in rows do
				if v8.skin and v8.skin.source == "country" then
					place(v8) -- inferred equivalent call
				end
			end

			data.setFirst(button)

			local v8 = rows2[""]
			local classicArt = PlayerStats.classicArt()

			if classicArt ~= v5 then
				v5 = classicArt
				picture(v8)
			end

			for _, v9 in rows do
				local skin = v9.skin
				local visible = v9.id == "" or CardSkins2.owns(v9.id)
				local enabled = worn == v9.id
				local locked = v9.locked
				v9.locked = not visible

				if v9.locked ~= locked then
					v9.lit = false
					local v10 = v9.locked and not v9.lit

					for k, color4 in v9.images do
						if v10 then
							color4 = Color3.new(color4.R * 0.3, color4.G * 0.3, color4.B * 0.3)
						end

						k.ImageColor3 = color4
					end

					local lock = v9.lock

					if lock then
						lock.ImageTransparency = v10 and 0 or 1
					end
				end

				local button2 = v9.button
				local v10

				if skin then
					v10 = howText(skin)
				else
					v10 = CardSkins.LINES.classic
				end

				if skin and skin.source == "country" and visible then
					v10 = CardSkins.LINES.countryOwned
				end

				setText(button2, v10, "How")
				local guiObject = at(button2, "Bar")
				local guiObject2 = at(button2, "Progress")
				local visible2

				if skin == nil or skin.source ~= "earned" then
					visible2 = false
				else
					visible2 = not visible
				end

				if guiObject and guiObject:IsA("GuiObject") then
					guiObject.Visible = visible2
				end

				if guiObject2 and guiObject2:IsA("GuiObject") then
					guiObject2.Visible = visible2
				end

				if visible2 and skin then
					local count2 = CardSkins.count(mine, skin.stat)
					local goal = skin.goal or 1
					local guiObject3 = at(button2, "Bar", "Fill")

					if guiObject3 and guiObject3:IsA("GuiObject") then
						guiObject3.Size = UDim2.fromScale(math.clamp(count2 / goal, 0, 1), 1)
					end

					local v11 = CardSkins.LINES.progress[skin.stat] or "%s / %s"
					setText(
						button2,
						string.format(v11, CardSkins2.commas((math.min(count2, goal))), CardSkins2.commas(goal)),
						"Progress"
					)
				end

				for _, v11 in { "Name", "How" } do
					local guiObject3 = at(button2, v11)

					if guiObject3 and guiObject3:IsA("GuiObject") then
						guiObject3.Size = UDim2.new(visible and 0.5 or 0.74, 0, guiObject3.Size.Y.Scale, 0)
					end
				end

				local guiObject3 = at(button2, "Pill")

				if guiObject3 and guiObject3:IsA("GuiObject") then
					guiObject3.Visible = visible

					if visible then
						local v11

						if enabled then
							v11 = CardSkins.LINES.equipped
						else
							v11 = CardSkins.LINES.equip
						end

						setText(guiObject3, v11, "Label")
						local backgroundColor

						if enabled then
							backgroundColor = color
						else
							backgroundColor = color3
						end

						guiObject3.BackgroundColor3 = backgroundColor
						local label = at(guiObject3, "Label")

						if label and label:IsA("TextLabel") then
							local textColor

							if enabled then
								textColor = color2
							else
								textColor = color
							end

							label.TextColor3 = textColor
						end
					end
				end

				local picked = button2:FindFirstChild("Picked")

				if picked and picked:IsA("UIStroke") then
					picked.Enabled = enabled
				end
			end

			setText(countryHeading, CardSkins.LINES.countryTitle, "Title")
			setText(countryHeading, CardSkins.LINES.countryHow, "How")

			for _, guiObject in { at(countryHeading, "Bar"), at(countryHeading, "Count"), at(countryHeading, "How") } do
				if guiObject and guiObject:IsA("GuiObject") then
					guiObject.Visible = not v7
				end
			end

			local guiObject = at(countryHeading, "Bar", "Fill")

			if guiObject and guiObject:IsA("GuiObject") then
				guiObject.Size = UDim2.fromScale(math.clamp(v6 / CardSkins.COUNTRY_GOAL, 0, 1), 1)
			end

			setText(
				countryHeading,
				string.format(
					CardSkins.LINES.countryBar,
					tostring((math.min(v6, CardSkins.COUNTRY_GOAL))),
					(tostring(CardSkins.COUNTRY_GOAL))
				),
				"Count"
			)

			page:SetAttribute("Off", not on)

			if playerCards and playerCards:IsA("GuiObject") then
				playerCards.Visible = on
			end

			if home then
				for childName, layoutOrder in v2 do
					local guiObject2 = home:FindFirstChild(childName)

					if not (guiObject2 and guiObject2:IsA("GuiObject")) then
						continue
					end

					if not on then
						layoutOrder = layoutOrdersByChildName[childName] or guiObject2.LayoutOrder
					end

					guiObject2.LayoutOrder = layoutOrder
				end
			end

			if not on and page.Visible then
				data.back()
			end
		end

		fn = function(p)
			if not (CardSkins.isOn() and CardSkins2.worn() ~= p.id) then
				return
			end

			CardSkins2.equip(p.id)
		end

		local function shown() -- 1 equivalent call inferred from this helper
			return frame.Visible and page.Visible and (pages == nil or pages.Visible)
		end

		local v6 = false

		local function clearTop()
			if not (cardStand and cardStand:IsA("GuiObject")) then
				return
			end

			local position = cardStand:GetAttribute("BuiltPosition")

			if typeof(position) ~= "UDim2" then
				position = cardStand.Position
				cardStand:SetAttribute("BuiltPosition", position)
			end

			cardStand.Position = position
			local screenGui = cardStand:FindFirstAncestorWhichIsA("ScreenGui")

			if not screenGui then
				return
			end

			local v7 = cardStand.AbsolutePosition.Y - screenGui.AbsolutePosition.Y
			local v8 = GuiService:GetGuiInset().Y + 4 - v7

			if v8 > 0 then
				cardStand.Position = position + UDim2.fromOffset(0, (math.ceil(v8)))
			end
		end
		local function updateStand()
			if not (cardStand and cardStand:IsA("GuiObject")) then
				return
			end

			local visible = shown() and CardSkins.isOn() -- inferred equivalent call
			cardStand.Visible = visible

			if visible then
				clearTop()
				PlayerStats.cardIn("LockerStand", cardStand, LocalPlayer, {
					skin = CardSkins2.worn()
				})
			elseif v6 then
				PlayerStats.cardIn("LockerStand", nil, nil)
			end

			v6 = visible
		end
		page:GetPropertyChangedSignal("Visible"):Connect(updateStand)
		frame:GetPropertyChangedSignal("Visible"):Connect(updateStand)
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if v6 then
				clearTop()
			end
		end)

		if pages and pages:IsA("GuiObject") then
			pages:GetPropertyChangedSignal("Visible"):Connect(updateStand)
		end

		local fan = playerCards and playerCards:FindFirstChild("Fan", true)
		local v7 = false
		local function makeFan()
			if not (fan and CardSkins.isOn()) then
				return
			end

			for childName, skin in v do
				local guiObject = fan:FindFirstChild(childName)

				if not (guiObject and guiObject:IsA("GuiObject")) then
					continue
				end

				if childName == "Middle" then
					if not guiObject:FindFirstChild("StatsCard") then
						PlayerStats.cardIn("LockerBanner", guiObject, LocalPlayer, {
							skin = skin,
							quality = "rim",
							bare = true
						})
					end
				elseif not v7 then
					local v8 = artCard(skin)

					if v8 then
						CardSkins2.fit(v8, guiObject)
					end
				end
			end

			v7 = true
		end
		frame:GetPropertyChangedSignal("Visible"):Connect(makeFan)

		CardSkins2.changed:Connect(function()
			refresh()
			updateStand()
			makeFan()
		end)

		page:GetPropertyChangedSignal("Visible"):Connect(function()
			if page.Visible and PlayerStats.classicArt() ~= v5 then
				refresh()
			end
		end)
		refresh()
		updateStand()
		makeFan()

		return {
			first = function()
				local button = nil

				for _, v8 in rows do
					if v8.button.Visible and (button == nil or v8.button.LayoutOrder < button.LayoutOrder) then
						button = v8.button
					end
				end

				return button
			end
		}
	end
}