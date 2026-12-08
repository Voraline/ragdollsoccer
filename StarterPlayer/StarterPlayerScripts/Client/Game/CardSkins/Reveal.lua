local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local CardSkins = require((Game:WaitForChild("CardSkins")))

local LocalPlayer = Players.LocalPlayer

local v = {
	"TeamSelect",
	"PlayMenu",
	"Shop",
	"Locker",
	"Settings",
	"Clubs",
	"Ranked",
	"Clips",
	"EmoteWheel",
	"EventSignup",
	"MatchSummary",
	"MatchPack",
	"PlayerStats",
	"DivisionPopup",
	"DivisionReward",
	"LeagueReward"
}

local v2 = {
	Player = true,
	Info = true,
	NameBar = true,
	Totals = true,
	Tier = true,
	Fx = true,
	Shine = true
}
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local rbxassetfontsfamiliesRobotoCondensedjson2 = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Medium
)
local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")
local color4 = Color3.fromHex("4A463F")

local v3 = {
	{ 0.84, 0.62, 0.035 },
	{ 0.9, 0.78, 0.045 },
	{ 0.96, 0.9, 0.055 }
}

local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v4 = nil

local function sibling(childName: string)
	local parent = script.Parent.Parent
	local moduleScript = parent and parent:FindFirstChild(childName)

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local success, result = pcall(require, moduleScript)

		if success and type(result) == "table" then
			return result
		end
	end

	return nil
end

local function commas(goal: number) -- 1 equivalent call inferred from this helper
	return (tostring((math.floor(goal))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function new(className: string, items, parent) -- 14 equivalent calls inferred from this helper
	local instance = Instance.new(className)

	for k, item in items do
		instance[k] = item
	end

	instance.Parent = parent
	return instance
end

local function text(name: string, rbxassetfontsfamiliesRobotoCondensedjson3, textColor: Color3, position: UDim2, size: UDim2, parent, p)
	return new("TextLabel", { -- inferred equivalent call
		Name = name,
		Text = "",
		FontFace = rbxassetfontsfamiliesRobotoCondensedjson3,
		TextColor3 = textColor,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = p or Enum.TextXAlignment.Center,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = size,
		ZIndex = 5
	}, parent)
end

local function free(): boolean
	local character = LocalPlayer.Character

	if not character or character:GetAttribute("Team") ~= nil or LocalPlayer:GetAttribute("InTutorial") == true then
		return false
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui or playerGui:FindFirstChild("FullTimeLoading") then
		return false
	end

	local gameUI = playerGui:FindFirstChild("GameUI")

	if not gameUI then
		return false
	end

	for _, childName in v do
		local guiObject = gameUI:FindFirstChild(childName)

		if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
			return false
		end
	end

	local parent = script.Parent.Parent
	local packOpening = parent and parent:FindFirstChild("PackOpening")
	local result

	if packOpening and packOpening:IsA("ModuleScript") then
		local success
		success, result = pcall(require, packOpening)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	if result then
		if type(result.isOpen) == "function" then
			result = result.isOpen() == true
		else
			result = false
		end
	end

	return not result
end

local set = {}
local function nextMoment()
	local mine = v4.mine()

	local v5 = {
		Common = 1,
		Rare = 2,
		Epic = 3,
		Legendary = 4,
		Mythic = 5,
		Iconic = 6
	}
	local v6 = -1
	local ids = {}
	local id = nil

	for _, v7 in type(mine.u) ~= "table" and {} or mine.u do
		local v8 = CardSkins.get(v7)

		if not v8 or set[v8.id] or not v4.owns(v8.id) then
			continue
		end

		if v8.source == "country" then
			table.insert(ids, v8.id)
		elseif v6 < (v5[v8.rarity] or 0) then
			id = v8.id
			v6 = v5[v8.rarity] or 0
		end
	end

	if id then
		return { id }
	end

	if #ids > 0 then
		table.sort(ids)
		return ids
	end

	return nil
end

local function countryOrder(list)
	local countryRegionForPlayerAsync = nil
	pcall(function()
		countryRegionForPlayerAsync = LocalizationService:GetCountryRegionForPlayerAsync(LocalPlayer)
	end)
	local result = {}
	local v5

	if countryRegionForPlayerAsync then
		v5 = "Country" .. string.upper(countryRegionForPlayerAsync)
	end

	if v5 and table.find(list, v5) then
		table.insert(result, v5)
	end

	for _, item in list do
		if item ~= v5 then
			table.insert(result, item)
		end
	end

	return result
end

local v5 = nil

local function build()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gui = new("ScreenGui", { -- inferred equivalent call
		Name = "CardReveal",
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 40,
		Enabled = false
	}, playerGui)

	local shade = new("Frame", { -- inferred equivalent call
		Name = "Shade",
		BackgroundColor3 = color,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Active = true
	}, gui)

	local stage = new("Frame", { -- inferred equivalent call
		Name = "Stage",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2
	}, gui)

	local scale = new("UIScale", { Scale = 1 }, stage) -- inferred equivalent call

	local shadows = {}
	local holders = {}

	for _, v6 in {
		{ "Left", 0.36, 0.56, -8, 3 },
		{ "Right", 0.64, 0.56, 8, 3 },
		{ "Middle", 0.5, 0.535, 0, 5 }
	} do
		local function cardShaped(name: string, zIndex: number)
			local parent = new("Frame", { -- inferred equivalent call
				Name = name,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v6[2], v6[3]),
				Size = UDim2.fromScale(1, v6[1] == "Middle" and 0.52 or 0.42),
				Rotation = v6[4],
				ZIndex = zIndex
			}, stage)

			new("UIAspectRatioConstraint", { -- inferred equivalent call
				AspectRatio = 150 / 239,
				DominantAxis = Enum.DominantAxis.Height
			}, parent)
			return parent
		end

		local parent = cardShaped("Shadow" .. v6[1], v6[5] - 1)

		for k, v7 in v3 do
			local parent2 = new("Frame", { -- inferred equivalent call
				Name = "Layer" .. k,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5 + v7[3]),
				Size = UDim2.fromScale(v7[1], v7[1]),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = v7[2],
				BorderSizePixel = 0,
				ZIndex = v6[5] - 1
			}, parent)

			new("UICorner", { CornerRadius = UDim.new(0.2, 0) }, parent2) -- inferred equivalent call
		end

		shadows[v6[1]] = parent
		holders[v6[1]] = cardShaped(v6[1], v6[5])
	end

	local title = text(
		"Title",
		rbxassetfontsfamiliesRobotoCondensedjson,
		color3,
		UDim2.fromScale(0.5, 0.13),
		UDim2.fromScale(0.8, 0.04),
		stage
	)
	local name = text(
		"CardName",
		rbxassetfontsfamiliesRobotoCondensedjson,
		color2,
		UDim2.fromScale(0.5, 0.195),
		UDim2.fromScale(0.86, 0.07),
		stage
	)
	local how = text(
		"How",
		rbxassetfontsfamiliesRobotoCondensedjson2,
		color2,
		UDim2.fromScale(0.5, 0.835),
		UDim2.fromScale(0.86, 0.035),
		stage
	)
	how.TextTransparency = 0.15
	local function button(name2: string, text2: string, p: number, color5: Color3)
		local parent = new("TextButton", { -- inferred equivalent call
			Name = name2,
			Text = "",
			AutoButtonColor = true,
			BackgroundColor3 = color5,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(p, 0.92),
			Size = UDim2.fromScale(0.5, 0.075),
			ZIndex = 5,
			Selectable = true
		}, stage)

		new("UIAspectRatioConstraint", { -- inferred equivalent call
			AspectRatio = 3.4,
			DominantAxis = Enum.DominantAxis.Height
		}, parent)
		local v6 = text(
			"Label",
			rbxassetfontsfamiliesRobotoCondensedjson,
			color,
			UDim2.fromScale(0.5, 0.5),
			UDim2.fromScale(0.8, 0.56),
			parent
		)
		v6.Text = text2
		v6.ZIndex = 6
		return parent
	end

	return {
		gui = gui,
		shade = shade,
		stage = stage,
		scale = scale,
		shadows = shadows,
		holders = holders,
		title = title,
		name = name,
		how = how,
		equip = button("Equip", CardSkins.LINES.equip, 0.43, color3),
		close = button("Close", CardSkins.LINES.close, 0.57, color2)
	}
end

local function artIn(p, p2: string)
	local card = v4.card(p2)

	if not card then
		return
	end

	for _, child in card:GetChildren() do
		if v2[child.Name] then
			child:Destroy()
		end
	end

	v4.fit(card, p)
end

local function clearHolder(instance)
	for _, uiAspectRatioConstraint in instance:GetChildren() do
		if not uiAspectRatioConstraint:IsA("UIAspectRatioConstraint") then
			uiAspectRatioConstraint:Destroy()
		end
	end
end

local v6 = false
local v7 = nil

local function show(list): boolean
	local v8 = CardSkins.get(list[1])

	if not v8 then
		return true
	end

	v5 = v5 or build()
	local parent = script.Parent.Parent
	local playerStats = parent and parent:FindFirstChild("PlayerStats")
	local result

	if playerStats and playerStats:IsA("ModuleScript") then
		local success
		success, result = pcall(require, playerStats)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	local middle = v5.holders.Middle
	clearHolder(middle)

	if result and type(result.cardIn) == "function" then
		pcall(result.cardIn, "CardReveal", middle, LocalPlayer, { skin = v8.id, quality = "full" })
	end

	if not middle:FindFirstChild("StatsCard") then
		local now = os.clock()
		v7 = v7 or now

		if result and now - v7 < 60 then
			return false
		end

		artIn(middle, v8.id)
	end

	v7 = nil
	v6 = true

	for _, item in list do
		set[item] = true
	end

	local v9 = #list > 1
	local lines = CardSkins.LINES

	v5.title.TextColor3 = color3

	if v9 then
		v5.title.Text = string.format(lines.newCards, (tostring(#list)))
		v5.name.Text = lines.countryTitle
		local how = v5.how
		local text2

		if #list >= #CardSkins.COUNTRIES then
			text2 = string.format(lines.countryAll, (tostring(#list)))
		else
			text2 = lines.countryOwned
		end

		how.Text = text2
	else
		v5.title.Text = lines.newCard
		v5.name.Text = v8.name

		if v8.source == "earned" and v8.stat and v8.goal and lines[v8.stat] then
			v5.how.Text = string.format(lines[v8.stat], commas(v8.goal)) -- inferred equivalent call
		elseif v8.source == "club" then
			v5.how.Text = lines.club
		elseif v8.source == "country" then
			v5.how.Text = lines.countryOwned
		else
			v5.how.Text = ""
		end
	end

	for k, v10 in { "Left", "Right" } do
		local holder = v5.holders[v10]
		clearHolder(holder)
		holder.Visible = v9 and list[k + 1] ~= nil
		v5.shadows[v10].Visible = holder.Visible

		if holder.Visible then
			artIn(holder, list[k + 1])
		end
	end

	for _, item in list do
		pcall(v4.seen, item)
	end

	local y = GuiService:GetGuiInset().Y
	v5.stage.Position = UDim2.new(0.5, 0, 0.5, y / 2)
	v5.stage.Size = UDim2.new(1, 0, 1, -y)

	local v10 = v5.gui.AbsoluteSize

	if v10.Y <= 0 then
		v10 = workspace.CurrentCamera.ViewportSize
	end

	local v11 = (v10.Y - y) * 0.075
	local v12 = not UserInputService.TouchEnabled and 0 or math.max(0, 40 - v11)
	local v13 = math.max(0, v10.X * 0.14 - (v11 + v12) * 3.4)

	for k, v14 in { v5.equip, v5.close } do
		v14.AnchorPoint = Vector2.new(k == 1 and 1 or 0, 0.5)
		local v15

		if k == 1 then
			v15 = -v13 / 2
		else
			v15 = v13 / 2
		end

		v14.Position = UDim2.new(0.5, v15, 0.92, -v12 / 2)
		v14.Size = UDim2.new(0.5, 0, 0.075, v12)
	end

	v5.how.Position = UDim2.new(0.5, 0, 0.835, -v12)

	for _, v14 in { v5.holders, v5.shadows } do
		for _, v15 in v14 do
			local v16 = v15:GetAttribute("BuiltPosition")
			local v17 = v15:GetAttribute("BuiltSize")

			if typeof(v16) ~= "UDim2" or typeof(v17) ~= "UDim2" then
				v16 = v15.Position
				v17 = v15.Size
				v15:SetAttribute("BuiltPosition", v16)
				v15:SetAttribute("BuiltSize", v17)
			end

			v15.Position = v16 + UDim2.fromOffset(0, -v12 / 2)
			v15.Size = v17 + UDim2.fromOffset(0, -v12)
		end
	end

	v5.shade.BackgroundTransparency = 1
	v5.scale.Scale = 0.6
	v5.gui.Enabled = true
	TweenService:Create(v5.shade, tweenInfo2, { BackgroundTransparency = 0.12 }):Play()
	TweenService:Create(v5.scale, tweenInfo, { Scale = 1 }):Play()
	local parent2 = script.Parent.Parent
	local uiSounds = parent2 and parent2:FindFirstChild("UISounds")
	local result2

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, uiSounds)

		if not success or type(result2) ~= "table" then
			result2 = nil
		end
	end

	if result2 and type(result2.play) == "function" then
		pcall(result2.play, "Reward")
	end

	local bindableEvent = Instance.new("BindableEvent")
	local v14 = false
	local function finish() -- 3 equivalent calls inferred from this helper
		if not v14 then
			v14 = true
			bindableEvent:Fire()
		end
	end
	local connections = {
		v5.equip.Activated:Connect(function()
			pcall(v4.equip, v8.id)
			finish() -- inferred equivalent call
		end),
		v5.close.Activated:Connect(finish),
		ReplicatedStorage:GetAttributeChangedSignal(CardSkins.ON):Connect(function()
			if not (CardSkins.isOn() or v14) then
				v14 = true
				bindableEvent:Fire()
			end
		end)
	}

	if RunService:IsStudio() then
		table.insert(connections, LocalPlayer:GetAttributeChangedSignal("CardRevealTest"):Connect(function()
			if LocalPlayer:GetAttribute("CardRevealTest") == "equip" then
				pcall(v4.equip, v8.id)
			end

			finish() -- inferred equivalent call
		end))
	end

	ContextActionService:BindActionAtPriority("CardRevealClose", function(_, p)
		if p == Enum.UserInputState.Begin then
			finish() -- inferred equivalent call
		end

		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 10, Enum.KeyCode.ButtonB)

	if UserInputService.GamepadEnabled and string.find(UserInputService:GetLastInputType().Name, "Gamepad") then
		GuiService.SelectedObject = v5.equip
	end

	if not v14 then
		bindableEvent.Event:Wait()
	end

	for _, connection in connections do
		connection:Disconnect()
	end

	ContextActionService:UnbindAction("CardRevealClose")

	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(v5.gui) then
		GuiService.SelectedObject = nil
	end

	local tween = TweenService:Create(v5.shade, tweenInfo2, { BackgroundTransparency = 1 })
	TweenService:Create(v5.scale, tweenInfo2, { Scale = 0.85 }):Play()
	tween:Play()
	tween.Completed:Wait()
	v5.gui.Enabled = false

	if result and type(result.cardIn) == "function" then
		pcall(result.cardIn, "CardReveal", nil)
	end

	clearHolder(middle)
	clearHolder(v5.holders.Left)
	clearHolder(v5.holders.Right)
	bindableEvent:Destroy()
	v6 = false
	return true
end

local at = nil

local function chip(matchSummary, lastPoints)
	local header = matchSummary:FindFirstChild("Header")

	if not header then
		return
	end

	local cardSkinsPoints = header:FindFirstChild("CardSkinsPoints")

	if cardSkinsPoints then
		cardSkinsPoints:Destroy()
	end

	local COUNTRY_GOAL = CardSkins.COUNTRY_GOAL
	local v8 = math.clamp(tonumber(lastPoints.total) or 0, 0, COUNTRY_GOAL)
	local v9 = math.max(tonumber(lastPoints.add) or 0, 0)
	local title = header:FindFirstChild("Title")
	local v10

	if title and title:IsA("TextLabel") then
		v10 = title.TextColor3
	else
		v10 = color2
	end

	local parent = new("Frame", { -- inferred equivalent call
		Name = "CardSkinsPoints",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.92, 0.5),
		Size = UDim2.fromScale(0.28, 0.72),
		ZIndex = 5
	}, header)

	local v11 = COUNTRY_GOAL <= v8
	local v12 = text(
		"Points",
		rbxassetfontsfamiliesRobotoCondensedjson,
		color3,
		UDim2.fromScale(0.5, 0.3),
		UDim2.fromScale(1, 0.5),
		parent,
		Enum.TextXAlignment.Right
	)
	local text2

	if v11 then
		text2 = CardSkins.LINES.newCountries
	else
		text2 = string.format(CardSkins.LINES.countryPoints, (tostring(v9)))
	end

	v12.Text = text2
	local parent2 = new("Frame", { -- inferred equivalent call
		Name = "Bar",
		BackgroundColor3 = color4,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.2, 0.8),
		Size = UDim2.fromScale(0.56, 0.14),
		ZIndex = 5
	}, parent)

	local v13 = math.clamp((v8 - v9) / COUNTRY_GOAL, 0, 1)
	local frame = new("Frame", { -- inferred equivalent call
		Name = "Fill",
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(v13, 1),
		ZIndex = 6
	}, parent2)

	local text_2 = text(
		"Count",
		rbxassetfontsfamiliesRobotoCondensedjson,
		v10,
		UDim2.fromScale(0.89, 0.8),
		UDim2.fromScale(0.22, 0.34),
		parent,
		Enum.TextXAlignment.Right
	)
	text_2.Text = string.format(CardSkins.LINES.countryBar, tostring(v8), (tostring(COUNTRY_GOAL)))
	task.delay(0.5, function()
		if frame.Parent then
			TweenService:Create(frame, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromScale(v8 / COUNTRY_GOAL, 1)
			}):Play()
		end
	end)
end

local function watchSummary()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI", 60)
	local matchSummary = gameUI and gameUI:WaitForChild("MatchSummary", 60)

	if not (matchSummary and matchSummary:IsA("GuiObject")) then
		return
	end

	local function check()
		local lastPoints = v4.lastPoints

		if matchSummary.Visible then
			if CardSkins.isOn() and lastPoints and lastPoints.at ~= at and os.clock() - lastPoints.at < 180 then
				at = lastPoints.at
				chip(matchSummary, lastPoints)
			end
		else
			local header = matchSummary:FindFirstChild("Header")
			local cardSkinsPoints = header and header:FindFirstChild("CardSkinsPoints")

			if cardSkinsPoints then
				cardSkinsPoints:Destroy()
			end
		end
	end
	matchSummary:GetPropertyChangedSignal("Visible"):Connect(check)
	v4.points:Connect(check)
	check()
end

return {
	start = function(p)
		v4 = p
		task.spawn(watchSummary)
		local v8 = nil

		while true do
			task.wait(0.5)

			if v6 or not CardSkins.isOn() then
				v8 = nil
			else
				local success, result = pcall(free)

				if success and result then
					local now = os.clock()
					v8 = v8 or now

					if not (now - v8 < 2) then
						local v9 = nextMoment()

						if v9 then
							if #v9 > 1 then
								v9 = countryOrder(v9)
							end

							local success2, result2 = pcall(show, v9)

							if not success2 then
								warn("[CardSkins] reveal: " .. tostring(result2))
								v6 = false

								if v5 then
									v5.gui.Enabled = false
								end
							end

							v8 = nil
						end
					end
				else
					v8 = nil
				end
			end
		end
	end
}