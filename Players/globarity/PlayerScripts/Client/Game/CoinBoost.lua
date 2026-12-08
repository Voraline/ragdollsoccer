local CollectionService = game:GetService("CollectionService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color = Color3.fromRGB(23, 21, 18)

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 236, 140)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 205, 40)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 160, 0))
})

local colorSequence2 = ColorSequence.new(Color3.fromRGB(255, 226, 110), Color3.fromRGB(245, 170, 0))

local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local CoinBoost = {}

local function current() -- 1 equivalent call inferred from this helper
	local coinMultiplier = ReplicatedStorage:GetAttribute("CoinMultiplier")

	if
		type(coinMultiplier) ~= "number"
		or coinMultiplier ~= coinMultiplier
		or coinMultiplier <= 0
		or coinMultiplier == 1
	then
		return nil, nil
	end

	local coinMultiplierUntil = ReplicatedStorage:GetAttribute("CoinMultiplierUntil")

	if type(coinMultiplierUntil) == "number" then
		return coinMultiplier, coinMultiplierUntil
	end

	return coinMultiplier, nil
end

function CoinBoost.multText(p: number)
	if p == math.floor(p) then
		return (tostring((math.floor(p))))
	end

	return (string.format("%.2f", p):gsub("0+$", ""):gsub("%.$", ""))
end

function CoinBoost.endsText(p: number)
	if p <= 0 then
		return nil
	end

	if p >= 86400 then
		return string.format("ENDS IN %dD %dH", p // 86400, p % 86400 // 3600)
	end

	local v = math.max(1, (math.ceil(p / 60)))
	return string.format("ENDS IN %dH %dM", v // 60, v % 60)
end

local function untag(coinBoostTag) -- 1 equivalent call inferred from this helper
	for _, tag in CollectionService:GetTags(coinBoostTag) do
		CollectionService:RemoveTag(coinBoostTag, tag)
	end
end

local function label(name: string, parent) -- 3 equivalent calls inferred from this helper
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	textLabel.TextScaled = true
	textLabel.AutoLocalize = false
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Parent = parent
	return textLabel
end

local v = nil
local v2 = false

local function translate(p, p2: string)
	local v3 = v

	if v3 then
		local success, result = pcall(function()
			return v3:Translate(p, p2)
		end)

		if success and type(result) == "string" and result ~= "" then
			return result
		end
	end

	return p2
end

local function sign()
	local lobby = workspace:WaitForChild("Lobby", 60)
	local queueZone = lobby and lobby:WaitForChild("queueZone", 60)
	local text = queueZone and queueZone:WaitForChild("Text", 30)
	local billboardGui = text and text:FindFirstChildWhichIsA("BillboardGui", true)
	local adornee = billboardGui and (billboardGui.Adornee or billboardGui.Parent)

	if not (billboardGui and adornee and (adornee:IsA("Attachment") or adornee:IsA("BasePart"))) then
		return
	end

	local coinBoost = Instance.new("BillboardGui")
	coinBoost.Name = "CoinBoost"
	coinBoost.Adornee = adornee
	coinBoost.Size = UDim2.fromScale(24, 8.5)
	coinBoost.StudsOffset = billboardGui.StudsOffset
	coinBoost.StudsOffsetWorldSpace = billboardGui.StudsOffsetWorldSpace + Vector3.new(0, 2.43, 0)
	coinBoost.LightInfluence = billboardGui.LightInfluence
	coinBoost.Brightness = billboardGui.Brightness
	coinBoost.MaxDistance = billboardGui.MaxDistance
	coinBoost.AlwaysOnTop = billboardGui.AlwaysOnTop
	coinBoost.ClipsDescendants = false
	coinBoost.ResetOnSpawn = false
	coinBoost.AutoLocalize = false
	coinBoost.Active = false
	coinBoost.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	coinBoost.Enabled = false

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromScale(1, 1)
	body.Parent = coinBoost
	local pop = Instance.new("UIScale")
	pop.Name = "Pop"
	pop.Parent = body

	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.fromScale(0.5, 0)
	row.Size = UDim2.fromScale(1, 0.64)
	row.Parent = body
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0.035, 0)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = row
	local function coin(layoutOrder: number)
		local coin2 = Instance.new("ImageLabel")
		coin2.Name = "Coin"
		coin2.BackgroundTransparency = 1
		coin2.Image = "rbxassetid://73491417420718"
		coin2.Size = UDim2.fromScale(0.8, 0.8)
		coin2.LayoutOrder = layoutOrder
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
		uiAspectRatioConstraint.Parent = coin2
		coin2.Parent = row
	end
	coin(1)
	local parent = label("Title", row) -- inferred equivalent call
	parent.LayoutOrder = 2
	parent.Size = UDim2.fromScale(0.5, 1)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = colorSequence
	uiGradient.Rotation = 90
	uiGradient.Parent = parent
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 2
	uiStroke.Parent = parent
	coin(3)
	local parent2 = label("Ends", body) -- inferred equivalent call
	parent2.AnchorPoint = Vector2.new(0.5, 0)
	parent2.Position = UDim2.fromScale(0.5, 0.67)
	parent2.Size = UDim2.fromScale(0.7, 0.27)
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = color
	uiStroke2.Thickness = 1.5
	uiStroke2.Parent = parent2

	coinBoost.Parent = LocalPlayer:WaitForChild("PlayerGui")

	local function fitTitle(text2: string)
		local success, result = pcall(function()
			local getTextBoundsParams = Instance.new("GetTextBoundsParams")
			getTextBoundsParams.Text = text2
			getTextBoundsParams.Font = rbxassetfontsfamiliesRobotoCondensedjson
			getTextBoundsParams.Size = 100
			getTextBoundsParams.Width = 100000
			return TextService:GetTextBoundsAsync(getTextBoundsParams)
		end)

		local v3 = not (success and result.Y > 0) and 4 or result.X / result.Y
		parent.Size = UDim2.fromScale(math.min(0.74, v3 * 8.5 * 0.64 / 24 + 0.02), 1)
	end

	local v3 = false
	local v4 = ""
	local function paint()
		local coinMultiplier, coinMultiplierUntil = current() -- inferred equivalent call
		local v5

		if coinMultiplier == nil then
			v5 = false
		else
			v5 = v2

			if v5 then
				if LocalPlayer:GetAttribute("QuietLobby") == true then
					v5 = false
				else
					v5 = billboardGui.Enabled
				end
			end
		end

		if v5 and coinMultiplier then
			local parent3 = parent
			local v6 = CoinBoost.multText(coinMultiplier) .. "X COINS"
			local v7 = v
			local result

			if v7 then
				local success
				success, result = pcall(function()
					return v7:Translate(parent3, v6)
				end)

				if not success or type(result) ~= "string" or result == "" then
					result = v6
				end
			else
				result = v6
			end

			if result ~= v4 then
				v4 = result
				parent.Text = result
				task.spawn(fitTitle, result)
			end

			local v8

			if coinMultiplierUntil then
				v8 = CoinBoost.endsText(coinMultiplierUntil - workspace:GetServerTimeNow())
			else
				v8 = nil
			end

			parent2.Visible = v8 ~= nil

			if v8 then
				local parent4 = parent2
				local v9 = v
				local result2

				if v9 then
					local success
					success, result2 = pcall(function()
						return v9:Translate(parent4, v8)
					end)

					if not success or type(result2) ~= "string" or result2 == "" then
						result2 = v8
					end
				else
					result2 = v8
				end

				if parent2.Text ~= result2 then
					parent2.Text = result2
				end
			end

			if not v3 then
				v3 = true
				pop.Scale = 0.75
				TweenService:Create(pop, tweenInfo, { Scale = 1 }):Play()
			end

			coinBoost.Enabled = true
		else
			coinBoost.Enabled = false
			v3 = false
		end
	end

	ReplicatedStorage:GetAttributeChangedSignal("CoinMultiplier"):Connect(paint)
	ReplicatedStorage:GetAttributeChangedSignal("CoinMultiplierUntil"):Connect(paint)
	LocalPlayer:GetAttributeChangedSignal("QuietLobby"):Connect(paint)
	billboardGui:GetPropertyChangedSignal("Enabled"):Connect(paint)
	task.spawn(function()
		while not v2 do
			task.wait(0.25)
		end

		paint()
	end)

	while coinBoost.Parent do
		if ReplicatedStorage:GetAttribute("CoinMultiplier") ~= nil then
			local currentCamera = workspace.CurrentCamera
			local v5

			if adornee:IsA("Attachment") then
				v5 = adornee.WorldPosition
			else
				v5 = adornee.Position
			end

			if not currentCamera or (currentCamera.CFrame.Position - v5).Magnitude <= coinBoost.MaxDistance + 10 then
				paint()
			end
		end

		task.wait(1)
	end
end

local function tagBoard(instance)
	local panel = instance:WaitForChild("Panel", 30)
	local columns = panel and panel:WaitForChild("Columns", 30)
	local reward = columns and columns:WaitForChild("Reward", 30)

	if not (columns and columns:IsA("GuiObject") and reward and reward:IsA("TextLabel")) then
		return
	end

	local coinBoostTag = columns:FindFirstChild("CoinBoostTag")

	if coinBoostTag then
		coinBoostTag:Destroy()
	end

	local coinBoostTag2 = Instance.new("Frame")
	coinBoostTag2.Name = "CoinBoostTag"
	coinBoostTag2.AnchorPoint = Vector2.new(0, 0.5)
	coinBoostTag2.Size = UDim2.fromScale(0.07, 0.8)
	coinBoostTag2.BackgroundColor3 = Color3.fromRGB(255, 205, 40)
	coinBoostTag2.Visible = false
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = coinBoostTag2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = colorSequence2
	uiGradient.Rotation = 90
	uiGradient.Parent = coinBoostTag2
	local parent = label("Label", coinBoostTag2) -- inferred equivalent call
	parent.Size = UDim2.fromScale(1, 1)
	parent.TextColor3 = color
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingTop = UDim.new(0.1, 0)
	uiPadding.PaddingBottom = UDim.new(0.1, 0)
	uiPadding.PaddingLeft = UDim.new(0.08, 0)
	uiPadding.PaddingRight = UDim.new(0.08, 0)
	uiPadding.Parent = parent
	untag(coinBoostTag2) -- inferred equivalent call
	coinBoostTag2.Parent = columns

	local function place()
		local coinMultiplier = ReplicatedStorage:GetAttribute("CoinMultiplier")

		if
			type(coinMultiplier) == "number"
			and coinMultiplier == coinMultiplier
			and not (coinMultiplier <= 0)
			and coinMultiplier ~= 1
		then
			local _ = type((ReplicatedStorage:GetAttribute("CoinMultiplierUntil"))) == "number"
		else
			coinMultiplier = nil
		end

		coinBoostTag2.Visible = coinMultiplier ~= nil

		if not coinMultiplier then
			return
		end

		local text = CoinBoost.multText(coinMultiplier) .. "X"
		parent.Text = text
		local v3 = #text <= 2 and 0.07 or (#text - 2) * 0.018 + 0.07
		local x = columns.AbsoluteSize.X

		local v4 = not (x > 0) and 0.755
			or (reward.AbsolutePosition.X + reward.TextBounds.X - columns.AbsolutePosition.X) / x + 0.012

		coinBoostTag2.Size = UDim2.fromScale(v3, 0.8)
		coinBoostTag2.Position = UDim2.fromScale(math.min(v4, 0.86 - v3), 0.5)
	end
	ReplicatedStorage:GetAttributeChangedSignal("CoinMultiplier"):Connect(place)
	reward:GetPropertyChangedSignal("TextBounds"):Connect(place)
	columns:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	place()
end

function CoinBoost.OnStart()
	task.spawn(function()
		local success, result = pcall(function()
			return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
		end)

		if success then
			v = result
		end

		v2 = true
	end)
	task.delay(10, function()
		v2 = true
	end)
	task.spawn(sign)
	task.spawn(function()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local lobbyQuestBoard = playerGui:FindFirstChild("LobbyQuestBoard")

		if lobbyQuestBoard then
			task.spawn(tagBoard, lobbyQuestBoard)
		end

		playerGui.ChildAdded:Connect(function(child)
			if child.Name == "LobbyQuestBoard" then
				task.spawn(tagBoard, child)
			end
		end)
	end)
end

return CoinBoost