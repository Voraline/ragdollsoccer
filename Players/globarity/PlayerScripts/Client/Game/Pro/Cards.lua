local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))

local LocalPlayer = Players.LocalPlayer

local Cards = {
	COLORS = { Yellow = Color3.fromRGB(255, 214, 10), Red = Color3.fromRGB(222, 32, 40) },
	["INK"] = Color3.fromRGB(23, 21, 18),
	SHAPE = 0.72,
	HEIGHT = 0.5,
	TUCK = 0.22,
	EDGE = 0.32,
	STEP = 0.46,
	TILT = 5,
	FADE = 0.45,
	OUT = 0.4,
	SLIDE = 0.35
}

local child = nil
local parent = nil
local v = {}
local set = {}

local function decode()
	local cards = child:GetAttribute("Cards")

	if type(cards) ~= "string" or cards == "" then
		return {}
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, cards)

	if not success or type(result) ~= "table" then
		return {}
	end

	local result2 = {}

	for k, v2 in result do
		if not (type(v2) == "table" and (v2.t == "Blue" or v2.t == "Red") and type(v2.c) == "string") then
			continue
		end

		local id = tonumber(v2.id) or 0
		table.insert(result2, {
			t = v2.t,
			id = id,
			c = v2.c,
			k = tonumber(v2.k) or -k
		})
	end

	return result2
end

local function face(name: string, frame, yellow: Color3)
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.AnchorPoint = Vector2.new(0.5, 0)
	frame2.Position = UDim2.fromScale(0.5, 0.5)
	frame2.Size = UDim2.fromScale(1, 0.5)
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = yellow
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.08, 0)
	uiCorner.Parent = frame2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 60
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(210, 210, 210))
	uiGradient.Parent = frame2
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Cards.INK
	uiStroke.Thickness = 1.5
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = frame2
	frame2.Parent = frame
	return frame2
end

local function newCard(p, p2)
	local frame = Instance.new("Frame")
	frame.Name = "ProCard" .. p.team
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = Cards.SHAPE / 2
	uiAspectRatioConstraint.AspectType = Enum.AspectType.FitWithinMaxSize
	uiAspectRatioConstraint.Parent = frame
	local under = face("Under", frame, Cards.COLORS.Yellow)
	under.Visible = false
	local card = face("Card", frame, Cards.COLORS.Yellow)
	frame.Parent = parent
	return {
		pivot = frame,
		card = card,
		under = under,
		color = p2.c,
		k = p2.k,
		placed = false,
		slide = nil
	}
end

local function layout(data, flag: boolean?)
	local v2 = parent

	if not v2 or v2.AbsoluteSize.X <= 0 or v2.AbsoluteSize.Y <= 0 then
		return
	end

	local panel = data.panel
	local absoluteSize = v2.AbsoluteSize
	local absolutePosition = v2.AbsolutePosition
	local absoluteSize2 = panel.AbsoluteSize
	local absolutePosition2 = panel.AbsolutePosition

	if absoluteSize2.Y <= 0 then
		return
	end

	local y = absoluteSize2.Y
	local v3 = Cards.HEIGHT * y
	local v4 = absolutePosition2.Y + absoluteSize2.Y - Cards.TUCK * v3
	local count = #data.cards
	local v5 = absoluteSize2.X - 2 * Cards.EDGE * y
	local v6 = Cards.STEP * y

	if count > 1 and v5 < v6 * (count - 1) then
		v6 = v5 / (count - 1)
	end

	local v7 = data.team == "Red" and -1 or 1
	local v8

	if data.team == "Red" then
		v8 = absolutePosition2.X + absoluteSize2.X - Cards.EDGE * y
	else
		v8 = absolutePosition2.X + Cards.EDGE * y
	end

	local zIndex = panel.ZIndex - 1
	local tweenInfo = TweenInfo.new(Cards.SLIDE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	for k, card in data.cards do
		local v9 = v8 + v7 * v6 * (k - 1)
		local udim = UDim2.fromScale(
			(v9 - absolutePosition.X) / absoluteSize.X,
			(v4 - absolutePosition.Y) / absoluteSize.Y
		)
		local rotation = -v7 * Cards.TILT * (k % 2 == 0 and 0.5 or 1)
		card.pivot.Size = UDim2.fromScale(1, 2 * v3 / absoluteSize.Y)
		card.pivot.ZIndex = zIndex
		card.card.ZIndex = zIndex
		card.under.ZIndex = zIndex
		local card2 = card.card
		local backgroundColor

		if card.color == "Yellow" then
			backgroundColor = Cards.COLORS.Yellow
		else
			backgroundColor = Cards.COLORS.Red
		end

		card2.BackgroundColor3 = backgroundColor
		card.under.Visible = card.color == "YellowRed"

		card.under.Position = UDim2.fromScale(0.5 - v7 * 0.2, 0.47)
		card.under.Rotation = v7 * 9

		if card.slide then
			card.slide:Cancel()
			card.slide = nil
		end

		if flag and card.placed and (card.pivot.Position ~= udim or card.pivot.Rotation ~= rotation) then
			local tween = TweenService:Create(card.pivot, tweenInfo, {
				Position = udim,
				Rotation = rotation
			})
			card.slide = tween
			tween:Play()
		else
			card.pivot.Position = udim
			card.pivot.Rotation = rotation
		end

		card.placed = true
	end
end

local function comeIn(p)
	local rotation = p.pivot.Rotation
	p.card.Position = UDim2.fromScale(0.5, 0.12)
	p.pivot.Rotation = rotation - math.sign(rotation) * 18
	local tweenInfo = TweenInfo.new(Cards.FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(p.card, tweenInfo, { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	local tweenInfo2 = TweenInfo.new(Cards.FADE * 2.4, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
	TweenService:Create(p.pivot, tweenInfo2, { Rotation = rotation }):Play()
end

local function turnRed(p)
	p.card.Position = UDim2.fromScale(0.5, 0.12)
	local tweenInfo = TweenInfo.new(Cards.FADE, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(p.card, tweenInfo, { Position = UDim2.fromScale(0.5, 0.5) }):Play()
end

local function goOut(card)
	if card.slide then
		card.slide:Cancel()
		card.slide = nil
	end

	local tweenInfo = TweenInfo.new(Cards.OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

	for _, v2 in { card.card, card.under } do
		TweenService:Create(v2, tweenInfo, {
			Position = UDim2.new(v2.Position.X.Scale, 0, v2.Position.Y.Scale - 0.5, 0),
			BackgroundTransparency = 1
		}):Play()
		local uiStroke = v2:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			TweenService:Create(uiStroke, tweenInfo, { Transparency = 1 }):Play()
		end
	end

	local pivot = card.pivot
	task.delay(Cards.OUT + 0.05, function()
		pivot:Destroy()
	end)
end

local function refresh()
	if not (parent and parent:IsDescendantOf(game)) then
		return
	end

	local v2 = decode()

	if #v2 == 0 then
		table.clear(set)
	end

	for k, v3 in v do
		local v4 = {}
		local set2 = {}

		for _, v5 in v2 do
			if v5.t ~= k then
				continue
			end

			table.insert(v4, v5)
			set2[v5.k] = true
		end

		local cards = {}

		for _, card in v3.cards do
			if set2[card.k] then
				cards[card.k] = card
			else
				goOut(card)
			end
		end

		local v5 = {}
		local cards2 = {}
		local v6 = {}

		for _, v7 in v4 do
			local v8 = k .. ":" .. v7.k
			local v9 = cards[v7.k]

			if v9 then
				if v9.color ~= v7.c then
					v9.color = v7.c

					if v7.c ~= "Yellow" and not set[v8 .. ":red"] then
						table.insert(v5, v9)
					end
				end
			else
				v9 = newCard(v3, v7)

				if not set[v8] then
					table.insert(v6, v9)
				end
			end

			set[v8] = true

			if v7.c ~= "Yellow" then
				set[v8 .. ":red"] = true
			end

			table.insert(cards2, v9)
		end

		v3.cards = cards2

		layout(v3, true)

		for _, v7 in v6 do
			comeIn(v7)
		end

		for _, v7 in v5 do
			turnRed(v7)
		end
	end
end

local function attach(child2)
	local board = child2:WaitForChild("Board", 10)

	if not (board and board:IsA("Frame")) then
		return
	end

	parent = board
	v = {}

	for _, child3 in board:GetChildren() do
		if child3.Name == "ProCardBlue" or child3.Name == "ProCardRed" then
			child3:Destroy()
		end
	end

	for _, childName in { "Blue", "Red" } do
		local guiObject = board:FindFirstChild(childName)

		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		local v2 = { team = childName, panel = guiObject, cards = {} }
		v[childName] = v2
		local function again()
			if v[childName] == v2 then
				layout(v2)
			end
		end
		guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(again)
		guiObject:GetPropertyChangedSignal("AbsolutePosition"):Connect(again)
	end

	refresh()
end

function Cards.start()
	child = ReplicatedStorage:WaitForChild(ProMode.STATE)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	child:GetAttributeChangedSignal("Cards"):Connect(refresh)
	playerGui.ChildAdded:Connect(function(child2)
		if child2.Name == "Scoreboard" then
			attach(child2)
		end
	end)
	local scoreboard = playerGui:FindFirstChild("Scoreboard")

	if scoreboard then
		task.spawn(attach, scoreboard)
	end
end

return Cards