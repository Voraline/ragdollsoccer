local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local ui = script.Parent:WaitForChild("UI")
local Window = require((ui:WaitForChild("Window")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local Alert = require((ui:WaitForChild("Alert")))

local MatchSummary = {}

local v = { Blue = Color3.fromRGB(52, 84, 218), Red = Color3.fromRGB(212, 46, 52) }

local function sideKit(value: string?)
	if type(value) ~= "string" then
		return nil
	end

	if workspace:GetAttribute("SideColors") == nil or workspace:GetAttribute("ClubSides") ~= true then
		return v[value]
	end

	local Players2 = game:GetService("Players")

	if Players2.LocalPlayer:GetAttribute("InTutorial") ~= true then
		local attribute = workspace:GetAttribute("Club" .. value .. "Color")

		if typeof(attribute) == "Color3" then
			return attribute
		end
	end

	return v[value]
end

local color = Color3.fromRGB(242, 178, 36)

local color2 = Color3.fromHex("2BFFAC")
local color3 = Color3.fromHex("FFF9EB")
local color4 = Color3.fromHex("F7A196")
local color5 = Color3.fromHex("FFE27A")

local v2 = {
	Goals = "goals",
	Assists = "assists",
	Shots = "shots",
	OnTarget = "onTarget",
	Passes = "passes",
	Dribbles = "dribbles",
	Tackles = "tackles",
	Turnovers = "turnovers",
	OwnGoals = "ownGoals"
}

local function cellSwaps(data)
	local v3 = {}

	if type(data.interceptions) ~= "number" then
		return v3
	end

	v3.Shots = { label = "INTERCEPTIONS", key = "interceptions" }

	if (data.ownGoals or 0) <= 0 then
		v3.OwnGoals = { label = "BLOCKS", key = "blocks" }
	end

	if data.keeper == true then
		v3.Dribbles = { label = "SAVES", key = "saves" }
	end

	return v3
end

local _ = { leftLine = 0.0602, rightLine = 0.9398, top = 0.0876, bottom = 0.9124 }

local v3 = {
	{ 1 },
	{ 1, 1 },
	{ 2, 1 },
	{ 1, 2, 1 },
	{ 2, 2, 1 },
	{ 2, 3, 1 },
	{ 3, 3, 1 },
	{ 3, 3, 2 },
	{ 3, 4, 2 },
	{ 4, 4, 2 },
	{ 4, 4, 3 }
}

local v4 = {
	{ 0.58 },
	{ 0.34, 0.8 },
	{ 0.27, 0.56, 0.85 },
	{ 0.24, 0.44, 0.645, 0.85 },
	{ 0.22, 0.375, 0.53, 0.69, 0.85 }
}

local v5 = { width = 0.5, height = 0.34 }

local _ = { width = 0.92, height = 0.74 }

MatchSummary.gate = nil

local matchSummary = nil
local v6 = nil
local heads = nil
local v7 = false
local v8 = nil
local v9 = nil
local v10 = nil
local v11 = {}

local function find(childName: string) -- 3 equivalent calls inferred from this helper
	return matchSummary:FindFirstChild(childName, true)
end

local function setText(instance, childName: string, text: string) -- 11 equivalent calls inferred from this helper
	local label = instance and instance:FindFirstChild(childName)

	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function ratingFill(rating: number) -- 2 equivalent calls inferred from this helper
	if rating >= 7 then
		return color2
	end

	return if rating >= 6 then color3 else color4
end

local function drawKit(clone)
	if clone:GetAttribute("ClubKit") == nil then
		return
	end

	local success, result = pcall(function()
		local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
		return (require((ReplicatedStorage2:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("MannequinRig"))))
	end)

	if success and result and result.kitPainter then
		pcall(result.kitPainter, clone)
	end
end

local function keeperColor(team: string)
	if type(team) == "string" then
		local Players2 = game:GetService("Players")

		if Players2.LocalPlayer:GetAttribute("InTutorial") ~= true then
			local attribute = workspace:GetAttribute("Club" .. team .. "KeeperColor")

			if typeof(attribute) == "Color3" then
				return attribute
			end
		end
	end

	local v12 = sideKit(team)
	local success, result = pcall(function()
		local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
		return (require((ReplicatedStorage2:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("MannequinRig"))))
	end)

	if v12 and success and result and result.keeperKit then
		return result.keeperKit(v12)
	end

	return color
end

local function drawHead(head, childName: string)
	head:ClearAllChildren()
	local model = heads:FindFirstChild(childName)

	if not (model and model:IsA("Model") and model.PrimaryPart) then
		return
	end

	local clone = model:Clone()
	drawKit(clone)
	local primaryPart = clone.PrimaryPart
	local faceFrontAttachment = primaryPart:FindFirstChild("FaceFrontAttachment")
	local v12 = primaryPart.CFrame.LookVector

	if faceFrontAttachment and faceFrontAttachment:IsA("Attachment") then
		local v13 = faceFrontAttachment.WorldPosition - primaryPart.Position

		if v13.Magnitude > 0.05 then
			v12 = v13.Unit
		end
	end

	local upVector = primaryPart.CFrame.UpVector
	local v13 = primaryPart.Position - upVector * 0.35
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(v13 + v12 * 5.2 + upVector * 0.05, v13, upVector)
	camera.Parent = head
	head.CurrentCamera = camera
	clone.Parent = head
end

local function fillRow(clone, data, best: number)
	clone.Name = tostring(data.userId)

	if data.userId == Players.LocalPlayer.UserId then
		clone.BackgroundColor3 = color5
	end

	setText(clone, "PlayerName", data.display or data.name or "Player") -- inferred equivalent call
	local rating = clone:FindFirstChild("Rating")
	setText(rating, "Label", string.format("%.1f", data.rating or 0)) -- inferred equivalent call
	local fill = rating and rating:FindFirstChild("Fill")

	if fill and fill:IsA("Frame") then
		fill.BackgroundColor3 = ratingFill(data.rating or 0) -- inferred equivalent call
	end

	local best2 = clone:FindFirstChild("Best")

	if best2 and best2:IsA("GuiObject") then
		best2.Visible = data.userId == best
	end

	local stats = clone:FindFirstChild("Stats")

	if stats then
		for childName, v12 in v2 do
			setText(stats:FindFirstChild(childName), "Value", tostring((math.floor(data[v12] or 0)))) -- inferred equivalent call
		end

		local goals = stats:FindFirstChild("Goals")

		for childName, v12 in cellSwaps(data) do
			local guiObject = stats:FindFirstChild(childName)
			setText(guiObject, "Label", v12.label) -- inferred equivalent call
			setText(guiObject, "Value", tostring((math.floor(data[v12.key] or 0)))) -- inferred equivalent call

			if not (guiObject and guiObject:IsA("GuiObject") and goals and goals:IsA("GuiObject")) then
				continue
			end

			guiObject.BackgroundColor3 = goals.BackgroundColor3
		end
	end

	local head = clone:FindFirstChild("Head")

	if head and head:IsA("ViewportFrame") then
		head.BackgroundColor3 = sideKit(data.team) or head.BackgroundColor3
		drawHead(head, tostring(data.userId))
	end
end

local function clear(markers)
	for _, guiObject in markers:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end
end

local function fillCards(result)
	local template = matchSummary:FindFirstChild("Template")
	local body = matchSummary:FindFirstChild("Body")
	local cards = body and body:FindFirstChild("Cards")

	if not (template and body and cards) then
		return
	end

	for _, child in body:GetChildren() do
		if child.Name == "CardRow" then
			child:Destroy()
		end
	end

	local v12 = { Blue = {}, Red = {} }

	for _, v13 in result.players or {} do
		if v12[v13.team] then
			table.insert(v12[v13.team], v13)
		end
	end

	local best = result.best or 0

	for _, list in v12 do
		table.sort(list, function(a, b): boolean
			if (a.userId == best) ~= (b.userId == best) then
				return a.userId == best
			end

			if (a.rating or 0) == (b.rating or 0) then
				return (a.userId or 0) < (b.userId or 0)
			end

			return (a.rating or 0) > (b.rating or 0)
		end)
	end

	local scale = cards.Size.X.Scale

	for i = 1, math.max(#v12.Blue, #v12.Red) do
		local cardRow = Instance.new("Frame")
		cardRow.Name = "CardRow"
		cardRow.BackgroundTransparency = 1
		cardRow.BorderSizePixel = 0
		cardRow.Size = UDim2.fromScale(scale, 0)
		cardRow.LayoutOrder = cards.LayoutOrder + i
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 5.204347160569418
		uiAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
		uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
		uiAspectRatioConstraint.Parent = cardRow

		for k, v13 in { "Blue", "Red" } do
			local v14 = v12[v13][i]

			if not v14 then
				continue
			end

			local clone = template:Clone()
			clone.Visible = true
			clone.AnchorPoint = Vector2.new(k - 1, 0)
			clone.Position = UDim2.fromScale(k - 1, 0)
			clone.Size = UDim2.fromScale(0.49, 0.9375478340731669)
			fillRow(clone, v14, best)
			clone.Parent = cardRow
		end

		cardRow.Parent = body
	end
end

local function percent(p: number, p2: number) -- 3 equivalent calls inferred from this helper
	return (math.floor(p / p2 * 100 + 0.5))
end

local function statRow(childName: string, text: string, text2: string, p: number?)
	local v12 = find("Hero") -- inferred equivalent call
	local stats = v12 and v12:FindFirstChild("Stats")
	local child = stats and stats:FindFirstChild(childName)

	if not child then
		return
	end

	setText(child, "Blue", text) -- inferred equivalent call
	setText(child, "Red", text2) -- inferred equivalent call
	local bar = child:FindFirstChild("Bar")

	if not bar then
		return
	end

	local v13 = p and p > 0 and p < 1 and 0.006 or 0

	for _, childName2 in { "BlueFill", "RedFill" } do
		local frame = bar:FindFirstChild(childName2)

		if not (frame and frame:IsA("Frame")) then
			continue
		end

		local v14

		if p then
			if childName2 == "BlueFill" then
				v14 = p
			else
				v14 = 1 - p
			end
		else
			v14 = 0
		end

		table.insert(v11, {
			fill = frame,
			size = UDim2.fromScale(math.max(0, v14 - v13), 1)
		})
		frame.Size = UDim2.fromScale(0, 1)
	end
end

local function fillStats(result)
	table.clear(v11)
	local teams = result.teams or {}
	local blue = teams.Blue or {}
	local red = teams.Red or {}
	local function share(p: number, p2: number) -- 3 equivalent calls inferred from this helper
		if p + p2 > 0 then
			return p / (p + p2)
		end

		return nil
	end

	local onTarget = blue.onTarget or 0
	local onTarget2 = red.onTarget or 0
	statRow("OnTarget", tostring(onTarget), tostring(onTarget2), share(onTarget, onTarget2)) -- inferred equivalent call
	local possession = blue.possession or 0
	local possession2 = red.possession or 0

	if possession + possession2 > 0 then
		local v12 = percent(possession, possession + possession2) -- inferred equivalent call
		statRow("Possession", v12 .. "%", 100 - v12 .. "%", v12 / 100)
	else
		statRow("Possession", "-", "-", nil)
	end

	local passes = blue.passes or 0
	local passes2 = red.passes or 0
	statRow("Passes", tostring(passes), tostring(passes2), share(passes, passes2)) -- inferred equivalent call
	local passTries = blue.passTries or 0
	local passTries2 = red.passTries or 0
	local v12

	if passTries > 0 then
		v12 = percent(passes, passTries) -- inferred equivalent call
	end

	local v13

	if passTries2 > 0 then
		v13 = percent(passes2, passTries2) -- inferred equivalent call
	end

	statRow("PassAccuracy", not v12 and "-" or v12 .. "%", not v13 and "-" or v13 .. "%", share(v12 or 0, v13 or 0)) -- inferred equivalent call
end

local function growBars()
	for k, v12 in v11 do
		local v13 = math.floor((k - 1) / 2) * 0.06 + 0.15
		local tweenInfo = TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, v13)
		TweenService:Create(v12.fill, tweenInfo, { Size = v12.size }):Play()
	end
end

local function formation(p: number)
	if v3[p] then
		return v3[p]
	end

	local v12 = math.ceil(p / 4)
	local result = {}

	for i = 1, v12 do
		local v13 = math.ceil(p / (v12 - i + 1))
		table.insert(result, v13)
		p -= v13
	end

	return result
end

local function spotOf(data, keeper: boolean, best: number)
	local display = data.display or data.name or "Player"
	return {
		key = tostring(data.userId),
		team = data.team,
		name = display,
		rating = data.rating or 0,
		keeper = keeper,
		best = data.userId == best
	}
end

local v12 = {}
local function nameWidth(name: string)
	local v13 = v12[name]

	if v13 then
		return v13
	end

	local success, result = pcall(function()
		return TextService:GetTextSize(name, 100, Enum.Font.RobotoCondensed, Vector2.new(1000000, 1000000))
	end)
	local v14

	if success then
		v14 = result.X / 100
	else
		v14 = #name * 0.5
	end

	local v15 = v14 * 1.12 * 0.74 * 0.27 / 0.92 + 0.06
	v12[name] = v15
	return v15
end

local function layOutNames(items)
	local v13 = {}

	for _, item in items do
		local width = item.width
		local x = item.x
		local v14 = item.y * 0.70703125
		table.insert(v13, {
			x0 = x - width / 4,
			x1 = x + width / 4,
			y0 = v14 - width / 4,
			y1 = v14 + width / 4
		})

		if not item.spot.rating then
			continue
		end

		local v15 = 0.5 * width / 2
		table.insert(v13, {
			x0 = x - v15,
			x1 = x + v15,
			y0 = v14 + width / 4,
			y1 = v14 + width * 0.5900000000000001
		})
	end

	local clone = table.clone(items)
	table.sort(clone, function(a, b): boolean
		if a.x == b.x then
			return a.y < b.y
		end

		return a.x < b.x
	end)

	for _, v14 in clone do
		local width = v14.width
		local x = v14.x
		local v15 = v14.y * 0.70703125
		local v16 = math.clamp(nameWidth(v14.spot.name), 0.6, 2) * width

		local v17 = v14.spot.rating and 0.5900000000000001 or 0.25
		local function room(flag: boolean)
			local v18

			if flag then
				v18 = v15 - width * 0.55
			else
				v18 = v15 + width * (v17 + 0.03)
			end

			local v19 = v18 + width * 0.27

			if v18 < 0 or v19 > 0.70703125 then
				return 0, 0, v18, v19
			end

			local v20 = x
			local v21 = 1 - x

			for _, v22 in v13 do
				if not (v18 < v22.y1 and v22.y0 < v19) then
					continue
				end

				if x <= v22.x0 then
					v21 = math.min(v21, v22.x0 - x - 0.008)
				elseif v22.x1 <= x then
					v20 = math.min(v20, x - v22.x1 - 0.008)
				else
					return 0, 0, v18, v19
				end
			end

			local v22 = math.clamp(v16 / 2, 0, (math.max(v20, 0)))
			local v23 = math.clamp(v16 / 2, 0, (math.max(v21, 0)))

			if v22 < v23 then
				v23 = math.min(v16, v22 + math.max(v21, 0), v22 / 0.3) - v22
			elseif v23 < v22 then
				v22 = math.min(v16, v23 + math.max(v20, 0), v23 / 0.3) - v23
			end

			return v22, v23, v18, v19
		end

		local v18, v19, y0, y1 = room(false)
		local v20, v21, v22, v23 = room(true)
		local function whole(p: number, p2: number): boolean -- 2 equivalent calls inferred from this helper
			local v24 = p + p2
			return v16 - 1e-6 <= v24 and math.abs(p - p2) < 1e-6
		end

		local v24 = whole(v18, v19) -- inferred equivalent call
		local above

		if v24 then
			above = false
		elseif whole(v20, v21) then -- inferred equivalent call
			above = true
		else
			local v25 = v20 + v21
			above = v18 + v19 < v25
		end

		if above then
			v18 = v20
		end

		if above then
			v19 = v21
		end

		if v18 + v19 < 0.6 * width then
			v18 = 0.6 * width / 2
			v19 = 0.6 * width / 2
		end

		v14.above = above
		v14.tag = (v18 + v19) / width
		v14.shift = (v19 - v18) / 2 / width
		local v25 = {
			x0 = x - v18,
			x1 = x + v19,
			y0 = 0,
			y1 = 0
		}

		if above then
			y0 = v22
		end

		v25.y0 = y0

		if above then
			y1 = v23
		end

		v25.y1 = y1
		table.insert(v13, v25)
	end
end

local function placeMarker(markers, marker, data)
	local spot = data.spot
	local x = data.x
	local y = data.y
	local width = data.width
	local key = spot.key
	local team = spot.team
	local rating = spot.rating
	local clone = marker:Clone()
	clone.Name = key
	clone.Visible = true
	clone.Position = UDim2.fromScale(x, y)
	clone.Size = UDim2.fromScale(width, 0)

	clone.AnchorPoint = Vector2.new(0.5, 0.5)
	local uiAspectRatioConstraint = clone:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		uiAspectRatioConstraint.AspectRatio = 2
	end

	local headBox = clone:FindFirstChild("HeadBox")
	local head = headBox and headBox:FindFirstChild("Head")

	if head and head:IsA("ViewportFrame") then
		local backgroundColor

		if spot.keeper then
			backgroundColor = keeperColor(team)
		else
			backgroundColor = sideKit(team) or head.BackgroundColor3
		end

		head.BackgroundColor3 = backgroundColor
		drawHead(head, key)
	end

	if headBox and headBox:IsA("Frame") then
		headBox.AnchorPoint = Vector2.new(0.5, 0.5)
		headBox.Position = UDim2.fromScale(0.5, 0.5)
		headBox.Size = UDim2.fromScale(0.5, 1)

		if spot.best then
			headBox.BackgroundColor3 = color2
		end
	end

	local rating2 = clone:FindFirstChild("Rating")

	if rating2 and rating2:IsA("GuiObject") then
		rating2.AnchorPoint = Vector2.new(0.5, 0)
		rating2.Position = UDim2.fromScale(0.5, 1)
		rating2.Size = UDim2.fromScale(0.5, 0.68)
		rating2.Visible = rating ~= nil

		if rating then
			setText(rating2, "Label", string.format("%.1f", rating)) -- inferred equivalent call
			local fill = rating2:FindFirstChild("Fill")

			if fill and fill:IsA("Frame") then
				fill.BackgroundColor3 = ratingFill(rating) -- inferred equivalent call
			end
		end
	end

	local nameTag = clone:FindFirstChild("NameTag")

	if nameTag and nameTag:IsA("GuiObject") then
		nameTag.AnchorPoint = Vector2.new(0.5, data.above and 1 or 0)
		nameTag.Position = UDim2.fromScale(
			data.shift + 0.5,
			data.above and -0.06 or (rating and 1.6800000000000002 or 1) + 0.06
		)
		nameTag.Size = UDim2.fromScale(data.tag, 0.54)
		local label = nameTag:FindFirstChild("Label")

		if label and label:IsA("GuiObject") then
			label.Size = UDim2.fromScale(0.92, 0.74)
		end
	end

	setText(nameTag, "Label", spot.name) -- inferred equivalent call
	local label = nameTag:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.AutoLocalize = string.sub(tostring(spot.key), 1, 3) == "AI_"
	end

	clone.Parent = markers
end

local function lineUp(p, list)
	local function deeper(p2, p3): boolean -- 2 equivalent calls inferred from this helper
		local depth = p2.depth or 1e999
		local depth2 = p3.depth or 1e999

		if depth == depth2 then
			return (p2.userId or 0) < (p3.userId or 0)
		end

		return depth < depth2
	end

	local function scorer(p2, p3)
		for _, v13 in { "goals", "onTarget", "shots" } do
			local v14 = p2[v13] or 0
			local v15 = p3[v13] or 0

			if v14 ~= v15 then
				return v15 < v14
			end
		end

		return deeper(p3, p2) -- inferred equivalent call
	end

	local function tackler(p2, p3)
		local tackles = p2.tackles or 0
		local tackles2 = p3.tackles or 0

		if tackles ~= tackles2 then
			return tackles2 < tackles
		end

		return deeper(p2, p3) -- inferred equivalent call
	end

	local clone = table.clone(p)

	local function take(p2: number, callback)
		table.sort(clone, callback)
		local result = {}

		for _ = 1, math.min(p2, #clone) do
			table.insert(result, table.remove(clone, 1))
		end

		return result
	end

	local result = {}

	if #list >= 2 then
		result[#list] = take(list[#list], scorer)

		if #list >= 3 then
			table.sort(clone, tackler)
			local clone2 = table.clone(clone)

			if clone2[1] and (clone2[1].tackles or 0) > 0 then
				table.remove(clone2, 1)
			end

			table.sort(clone2, function(a, b): boolean
				return (a.passes or 0) > (b.passes or 0)
			end)

			local v13 = clone2[1]
			local passes = v13 and v13.passes or 0

			if passes > 0 and (clone2[2] == nil or (clone2[2].passes or 0) < passes) then
				table.remove(clone, (table.find(clone, v13)))
			else
				v13 = nil
			end

			result[1] = take(list[1], tackler)

			if v13 then
				table.insert(clone, v13)
			end
		else
			result[1] = take(list[1], tackler)
		end
	end

	table.sort(clone, deeper)

	for i = 1, #list do
		result[i] = result[i] or take(list[i], deeper)
	end

	return result
end

local function fillPitch(result)
	local v13 = find("Pitch") -- inferred equivalent call
	local image = v13 and v13:FindFirstChild("Image")
	local markers = image and image:FindFirstChild("Markers")
	local marker = v13 and v13:FindFirstChild("Marker")

	if not (image and markers and marker and image:IsA("GuiObject")) then
		return
	end

	clear(markers)
	local teams = result.teams or {}
	local v14 = {}

	local function put(spot, p: number, p2: number, width: number)
		local v15 = p2 - 0.34 * width / 2 / 0.70703125
		table.insert(v14, {
			spot = spot,
			x = p,
			y = v15,
			width = width,
			above = false,
			tag = 1,
			shift = 0
		})
	end

	for _, team in { "Blue", "Red" } do
		local v15 = team == "Blue" and 0.0602 or 0.9398

		local v16 = team == "Blue" and 1 or -1
		local v17 = {}

		for _, v18 in result.players or {} do
			if v18.team == team then
				table.insert(v17, v18)
			end
		end

		local v18 = nil

		for _, v19 in v17 do
			if v19.keeper and (not v18 or (v19.keeperSeconds or 0) > (v18.keeperSeconds or 0)) then
				v18 = v19
			end
		end

		local v19 = {}

		for _, v20 in v17 do
			if v20 ~= v18 then
				table.insert(v19, v20)
			end
		end

		local v20 = formation(#v19)
		local v21 = lineUp(v19, v20)
		local v22 = v4[#v20]

		if not v22 then
			v22 = {}

			for i = 1, #v20 do
				v22[i] = (i - 1) * 0.6 / math.max(1, #v20 - 1) + 0.24
			end
		end

		local minValue = 0.115

		if #v20 > 1 then
			minValue = math.min(minValue, (v22[2] - v22[1]) * 0.43979999999999997 * 1.2)
		end

		for k, v23 in v20 do
			local v24 = v21[k]

			table.sort(v24, function(a, b): boolean
				local v25 = (a.side or 0) * v16
				local v26 = (b.side or 0) * v16

				if v25 == v26 then
					return (a.userId or 0) < (b.userId or 0)
				end

				return v25 < v26
			end)

			local v25 = not (v23 > 1) and 0 or math.min(0.34, 0.7048 / (v23 - 1))
			local v26 = v15 + v16 * 0.43979999999999997 * v22[k]

			for k2, v27 in v24 do
				local v28 = 0.5 + (k2 - (v23 + 1) / 2) * v25
				table.insert(v14, {
					spot = spotOf(v27, false, result.best),
					x = v26,
					y = v28 - v5.height * minValue / 2 / 0.70703125,
					width = minValue,
					above = false,
					tag = 1,
					shift = 0
				})
			end
		end

		local v23 = v15 + v16 * 0.003

		if v18 then
			table.insert(v14, {
				spot = spotOf(v18, true, result.best),
				x = v23,
				y = 0.5 - v5.height * minValue / 2 / 0.70703125,
				width = minValue,
				above = false,
				tag = 1,
				shift = 0
			})
		elseif (teams[team] or {}).aiKeeper then
			table.insert(v14, {
				spot = {
					key = "AI_" .. team,
					team = team,
					name = "AI Keeper",
					keeper = true,
					best = false
				},
				x = v23,
				y = 0.5 - v5.height * minValue / 2 / 0.70703125,
				width = minValue,
				above = false,
				tag = 1,
				shift = 0
			})
		end
	end

	layOutNames(v14)

	for _, v15 in v14 do
		placeMarker(markers, marker, v15)
	end
end

local function coins()
	if v10 ~= nil then
		return v10 or nil
	end

	local coins2 = script.Parent:FindFirstChild("Coins")
	local success, result

	if coins2 and coins2:IsA("ModuleScript") then
		success, result = pcall(require, coins2)
	else
		success = false
	end

	if not success or type(result) ~= "table" or type(result.hold) ~= "function" then
		result = false
	end

	v10 = result

	return v10 or nil
end

local function coinsIn(value: string)
	local success, result = pcall(HttpService.JSONDecode, HttpService, value)

	if not success or type(result) ~= "table" or type(result.players) ~= "table" then
		return nil
	end

	for _, player in result.players do
		if type(player) == "table" and player.userId == Players.LocalPlayer.UserId then
			local coins2 = tonumber(player.coins)
			return if coins2 and coins2 ~= 0 then coins2 else nil
		end
	end

	return nil
end

local function tellCoins()
	local v13 = v9
	v9 = nil
	local v14 = coins()

	if workspace:GetAttribute("ClubMatch") == true then
		return
	end

	if v13 then
		local v15 = math.abs(v13)
		local v16

		if v14 and type(v14.format) == "function" then
			v16 = v14.format(v15)
		else
			v16 = tostring(v15)
		end

		Alert.show(string.format("%s%s coins for that match", v13 > 0 and "+" or "-", v16), 3.5)
	end

	if v14 then
		v14.release("MatchSummary")
	end
end

local function open() -- 1 equivalent call inferred from this helper
	if v6:isOpen() then
		return
	end

	v6:open()
	v7 = GameCamera.isLocked()

	if v7 then
		GameCamera.setLocked(false)
	end
end

local function closed() -- 1 equivalent call inferred from this helper
	if v7 then
		v7 = false
		GameCamera.setLocked(true)
	end

	tellCoins()
end

local function finishers(players)
	local result = {}

	for _, v13 in players or {} do
		if v13.atEnd ~= false then
			table.insert(result, v13)
		end
	end

	return result
end

local v13 = nil
local function clubSides()
	if v13 ~= nil then
		return v13 or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage2:FindFirstChild("Shared")
	local Game = Shared and Shared:FindFirstChild("Game")
	local clubSides2 = Game and Game:FindFirstChild("ClubSides")
	local v14

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v14 = require(clubSides2)
	else
		v14 = false
	end

	v13 = v14

	return v13 or nil
end

local function show(p: string)
	local success, result = pcall(HttpService.JSONDecode, HttpService, p)

	if not success or type(result) ~= "table" then
		return
	end

	result.players = finishers(result.players)
	local v14 = find("Score") -- inferred equivalent call
	local blueScore = v14 and v14:FindFirstChild("BlueScore")
	setText(blueScore, "Label", tostring(result.blue or 0)) -- inferred equivalent call
	local redScore = v14 and v14:FindFirstChild("RedScore")
	setText(redScore, "Label", tostring(result.red or 0)) -- inferred equivalent call

	local v15 = clubSides()

	if v15 and v14 then
		for _, childName in { "Blue", "Red" } do
			local child = v14:FindFirstChild(childName)
			local fill = child and child:FindFirstChild("Fill")
			local label = child and child:FindFirstChild("Label")

			if not (fill and fill:IsA("GuiObject") and label and label:IsA("TextLabel")) then
				continue
			end

			v15.paintTag(fill, label, childName)
		end
	end

	fillStats(result)
	fillPitch(result)
	fillCards(result)
	local body = matchSummary:FindFirstChild("Body")

	if body and body:IsA("ScrollingFrame") then
		body.CanvasPosition = Vector2.zero
	end

	open() -- inferred equivalent call
	growBars()

	local v16 = coins()

	if v9 and v16 then
		v16.hold("MatchSummary")
	end
end

function MatchSummary.release()
	local v14 = v8
	v8 = nil

	if v14 and v6 then
		show(v14)
	end
end

function MatchSummary.showLocal(p, p2: number?)
	if not v6 then
		return
	end

	if not p2 or p2 == 0 then
		p2 = nil
	end

	v9 = p2
	show(HttpService:JSONEncode(p))
end

local function onTeam(): boolean -- 1 equivalent call inferred from this helper
	local character = Players.LocalPlayer.Character
	return character ~= nil and character:GetAttribute("Team") ~= nil
end

function MatchSummary.OnStart()
	local gameUI = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	matchSummary = gameUI:WaitForChild("MatchSummary")
	v6 = Window.new(matchSummary, { startOpen = false })

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and v6:isOpen() then
			v6:close()
		end
	end)
	matchSummary:GetPropertyChangedSignal("Visible"):Connect(function()
		if not matchSummary.Visible then
			closed() -- inferred equivalent call
		end
	end)
	local matchSummary2 = ReplicatedStorage:WaitForChild("MatchSummary")
	heads = matchSummary2:WaitForChild("Heads")
	matchSummary2:WaitForChild("Report").OnClientEvent:Connect(function(p: string, value: string?)
		if p == "report" and type(value) == "string" then
			local localPlayer = Players.LocalPlayer

			if localPlayer:GetAttribute("InTutorial") == true or localPlayer:GetAttribute("InBotMatch") == true then
				return
			end

			v9 = coinsIn(value)
			local v14 = coins()

			if v9 and v14 then
				v14.hold("MatchSummary", 60)
			end

			local gate = MatchSummary.gate

			if gate then
				local success, result = pcall(gate)

				if success and result then
					v8 = value
					return
				end
			end

			show(value)
		elseif p == "start" then
			if onTeam() and v6:isOpen() then -- inferred equivalent call
				v6:close()
			end
		elseif v6:isOpen() then
			v6:close()
		end
	end)

	Players.LocalPlayer.CharacterAdded:Connect(function(character)
		if character:GetAttribute("Team") ~= nil and v6:isOpen() then
			v6:close()
		end
	end)

	for _, childName in { "PlayMenu", "TeamSelect" } do
		local guiObject = gameUI:FindFirstChild(childName)

		if guiObject and guiObject:IsA("GuiObject") then
			guiObject:GetPropertyChangedSignal("Visible"):Connect(function()
				if guiObject.Visible and v6:isOpen() then
					v6:close()
				end
			end)
		end
	end
end

return MatchSummary