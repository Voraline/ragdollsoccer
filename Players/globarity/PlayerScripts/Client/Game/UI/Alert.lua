local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo3 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v = {
	{ "GoalPopup" },
	{ "ReturnLobbyButton" },
	{ "Pro", "Banner" },
	{ "ClubMatch" }
}

local v2 = {}

local count = 0
local v3 = {}

local function card() -- 1 equivalent call inferred from this helper
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local alert = gameUI and gameUI:FindFirstChild("Alert")
	return if alert and alert:IsA("Frame") then alert else nil
end

local function homeOf(instance, uiAspectRatioConstraint, label)
	if typeof(instance:GetAttribute("HomeSize")) ~= "UDim2" then
		instance:SetAttribute("HomePosition", instance.Position)
		instance:SetAttribute("HomeSize", instance.Size)
		instance:SetAttribute("HomeRatio", not uiAspectRatioConstraint and 12 or uiAspectRatioConstraint.AspectRatio)
		instance:SetAttribute("HomeLabelSize", label.Size)
	end

	local position = instance:GetAttribute("HomePosition")
	local size = instance:GetAttribute("HomeSize")
	local homeRatio = instance:GetAttribute("HomeRatio")
	local label2 = instance:GetAttribute("HomeLabelSize")

	if typeof(position) ~= "UDim2" then
		position = instance.Position
	end

	if typeof(size) ~= "UDim2" then
		size = instance.Size
	end

	local v4 = {
		position = position,
		size = size,
		ratio = (type(homeRatio) ~= "number" or not (homeRatio > 0)) and 12 or homeRatio,
		label = 0
	}

	if typeof(label2) ~= "UDim2" then
		label2 = label.Size
	end

	v4.label = label2
	return v4
end

local v4 = nil
task.spawn(function()
	local success, result = pcall(function()
		return LocalizationService:GetTranslatorForPlayerAsync(Players.LocalPlayer)
	end)

	if success then
		v4 = result
	end
end)

local function localized(label, text: string)
	local guiBase2d = label

	while guiBase2d and guiBase2d:IsA("GuiBase2d") do
		if not guiBase2d.AutoLocalize then
			return text
		end

		guiBase2d = guiBase2d.Parent
	end

	local v5 = v4

	if v5 then
		local success, result = pcall(function()
			return v5:Translate(label, text)
		end)

		if success and type(result) == "string" and result ~= "" then
			return result
		end
	end

	return text
end

local function measurer(text: string, fontFace, p: number)
	local size = math.max(1, (math.floor(p)))
	local v5 = p / size
	local v6 = {}
	local function bounds(width: number)
		local v7 = width == 1e999 and -1 or math.floor(width)
		local v8 = v6[v7]

		if v8 then
			return v8
		end

		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Text = text
		getTextBoundsParams.Font = fontFace
		getTextBoundsParams.Size = size
		getTextBoundsParams.Width = width
		local success, result = pcall(function()
			return TextService:GetTextBoundsAsync(getTextBoundsParams)
		end)

		if not success then
			return nil
		end

		v6[v7] = result
		return result
	end

	local result = v6[-1]

	if not result then
		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Text = text
		getTextBoundsParams.Font = fontFace
		getTextBoundsParams.Size = size
		getTextBoundsParams.Width = 1e999
		local success
		success, result = pcall(function()
			return TextService:GetTextBoundsAsync(getTextBoundsParams)
		end)

		if success then
			v6[-1] = result
		else
			result = nil
		end
	end

	if not result or result.X <= 0 or result.Y <= 0 then
		return nil
	end

	local v7 = result.Y / size
	return {
		width = result.X / v7 * v5,
		lines = function(p2: number)
			local v8 = bounds(p2 / v5 * v7)

			if v8 then
				return (math.max(1, (math.round(v8.Y / result.Y))))
			end

			return 1e999
		end
	}
end

local function draws(instance): boolean
	if instance.BackgroundTransparency < 1 then
		return true
	end

	if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
		return instance.Image ~= "" and instance.ImageTransparency < 1
	elseif instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
		return instance.Text ~= "" and instance.TextTransparency < 1
	elseif instance:IsA("ViewportFrame") then
		return instance.ImageTransparency < 1
	else
		return false
	end
end

local function take(state, p)
	local absolutePosition = p.AbsolutePosition
	local absoluteSize = p.AbsoluteSize

	if absoluteSize.X > 0 and absoluteSize.Y > 0 then
		state.x0 = math.min(state.x0, absolutePosition.X)
		state.y0 = math.min(state.y0, absolutePosition.Y)
		state.x1 = math.max(state.x1, absolutePosition.X + absoluteSize.X)
		state.y1 = math.max(state.y1, absolutePosition.Y + absoluteSize.Y)
	end
end

local function grow(p, instance)
	for _, child in instance:GetChildren() do
		if child:IsA("GuiObject") then
			if child.Visible then
				if draws(child) then
					take(p, child)
				end

				if not child:IsA("ViewportFrame") then
					grow(p, child)
				end
			end
		elseif child:IsA("Folder") then
			grow(p, child)
		end
	end
end

local function shownBox(instance)
	local instance2 = instance

	while instance2 and not instance2:IsA("LayerCollector") do
		if instance2:IsA("GuiObject") and not instance2.Visible then
			return nil
		end

		instance2 = instance2.Parent
	end

	if not (instance2 and instance2.Enabled) then
		return nil
	end

	local v5 = { x0 = 1e999, y0 = 1e999, x1 = -1e999, y1 = -1e999 }

	if instance:IsA("GuiObject") and draws(instance) then
		take(v5, instance)
	end

	if not instance:IsA("ViewportFrame") then
		grow(v5, instance)
	end

	if v5.x0 < v5.x1 and v5.y0 < v5.y1 then
		return (Rect.new(v5.x0, v5.y0, v5.x1, v5.y1))
	end

	return nil
end

local function inTheWay(screenGui)
	local v5 = {}
	local function add(rect: Rect?) -- 7 equivalent calls inferred from this helper
		if rect then
			table.insert(v5, rect)
		end
	end
	local parent = screenGui.Parent

	local topbarInset = GuiService.TopbarInset

	if topbarInset.Height > 0 then
		local guiInset = GuiService:GetGuiInset()
		local currentCamera = workspace.CurrentCamera
		local x

		if currentCamera then
			x = currentCamera.ViewportSize.X
		else
			x = topbarInset.Max.X
		end

		local v6 = topbarInset.Min.Y - guiInset.Y
		local v7 = topbarInset.Max.Y - guiInset.Y
		local rect = topbarInset.Min.X > 1 and Rect.new(-100000, v6, topbarInset.Min.X - guiInset.X, v7)
		add(rect) -- inferred equivalent call
		local rect2 = topbarInset.Max.X < x - 1 and Rect.new(topbarInset.Max.X - guiInset.X, v6, 100000, v7)
		add(rect2) -- inferred equivalent call
	end

	for _, childName in { "TopbarStandard", "TopbarCentered" } do
		local child = parent:FindFirstChild(childName)
		local holders = child and child:FindFirstChild("Holders")

		if not holders then
			continue
		end

		for _, child2 in holders:GetChildren() do
			for _, guiObject in child2:GetChildren() do
				if guiObject:IsA("GuiObject") then
					add(shownBox(guiObject)) -- inferred equivalent call
				end
			end
		end
	end

	local scoreboard = parent:FindFirstChild("Scoreboard")
	add(scoreboard and scoreboard:IsA("ScreenGui") and shownBox(scoreboard)) -- inferred equivalent call

	local privateAnnouncement = parent:FindFirstChild("PrivateAnnouncement")
	add(privateAnnouncement and privateAnnouncement:IsA("ScreenGui") and shownBox(privateAnnouncement)) -- inferred equivalent call

	for _, v6 in v do
		local v7 = screenGui

		for _, childName in v6 do
			v7 = v7 and v7:FindFirstChild(childName)
		end

		if v7 then
			add(shownBox(v7)) -- inferred equivalent call
		end
	end

	local mobile = screenGui:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")

	if buttons then
		for _, guiObject in buttons:GetChildren() do
			if guiObject:IsA("GuiObject") then
				add(shownBox(guiObject)) -- inferred equivalent call
			end
		end
	end

	return v5
end

local function plan(data, p, label, data2, callback)
	local x = data.size.X
	local y = data.size.Y
	local parent = label.Parent
	local scale = data2.label.Y.Scale
	local scale2 = data2.label.X.Scale

	if x <= 0 or y <= 0 or parent.Size.Y.Scale <= 0 or parent.Size.X.Scale <= 0 or scale <= 0 or scale2 <= 0 then
		return nil
	end

	local origin = data.origin

	local function cardHeight(p2: number) -- 4 equivalent calls inferred from this helper
		return (p2 - parent.Size.Y.Offset) / parent.Size.Y.Scale
	end

	local function cardWidth(p2: number) -- 2 equivalent calls inferred from this helper
		return (p2 * 1.06 / scale2 - parent.Size.X.Offset) / parent.Size.X.Scale
	end

	local function textRoom(p2: number) -- 1 equivalent call inferred from this helper
		return (p2 * parent.Size.X.Scale + parent.Size.X.Offset) * scale2 / 1.06
	end

	local v5 = math.max(y * data2.size.Y.Scale + data2.size.Y.Offset, cardHeight(15 / scale)) -- inferred equivalent call
	local v6 = v5 * parent.Size.Y.Scale + parent.Size.Y.Offset
	local v7 = v6 * scale
	local v8 = v6 - v7
	local v9 = data2.ratio * v5
	local v10 = callback(v7)

	local anchorPoint = p.AnchorPoint
	local v11 = origin.X + x * data2.position.X.Scale + data2.position.X.Offset + (0.5 - anchorPoint.X) * v9
	local top = origin.Y + y * data2.position.Y.Scale + data2.position.Y.Offset - anchorPoint.Y * v5
	local things = data.things
	local v12 = y * 0.015
	local v13 = y * 0.02
	local v14 = x * 0.9 / 2
	local v15 = x * 0.3 / 2

	local function room(p2: number, p3: number)
		local v16 = v14
		local v17 = nil

		for _, thing in things do
			if not (p2 < thing.Max.Y and thing.Min.Y < p3) then
				continue
			end

			local v18

			if v11 <= thing.Min.X then
				v18 = thing.Min.X - v11 - v13
			else
				v18 = not (thing.Max.X <= v11) and -1 or v11 - thing.Max.X - v13
			end

			if v18 < v15 then
				v17 = math.max(v17 or thing.Max.Y, thing.Max.Y)
			else
				v16 = math.min(v16, v18)
			end
		end

		return v16, v17
	end

	local function fit(p2: number)
		local v16 = p2 * 2

		if not v10 then
			return 1, (math.min(v16, v9))
		end

		local v17 = cardWidth(v10.width) -- inferred equivalent call

		if v17 <= v16 then
			return 1, (math.min(v16, (math.max(v17, v9))))
		end

		local v18 = textRoom(v16) -- inferred equivalent call

		for i = 2, 3 do
			local v19 = v10.width / i

			while v19 < v18 do
				if v10.lines(v19) <= i then
					return i, (math.min(v16, cardWidth(v19))) -- inferred equivalent call
				end

				v19 *= 1.08
			end

			if v10.lines(v18) <= i then
				return i, v16
			end
		end

		return 3, v16
	end

	local function made(top2: number, lines: number, width: number) -- 3 equivalent calls inferred from this helper
		return {
			x = v11,
			top = top2,
			width = width,
			height = cardHeight(lines * v7 + v8), -- inferred equivalent call
			lines = lines,
			share = lines * v7 / (lines * v7 + v8),
			screen = data.size
		}
	end

	local function at(top2: number)
		local v16 = 1

		for _ = 1, 3 do
			local v17, v18 = room(top2, top2 + cardHeight(v16 * v7 + v8)) -- inferred equivalent call

			if v18 then
				return nil, v18
			end

			local v19, width = fit(v17)

			if v19 <= v16 then
				return made(top2, v16, width), nil -- inferred equivalent call
			end

			v16 = v19
		end

		local _, width = fit(room(top2, top2 + cardHeight(v16 * v7 + v8))) -- inferred equivalent call
		return made(top2, v16, width), nil -- inferred equivalent call
	end

	local v16 = top

	for _ = 1, 8 do
		local v17, v18 = at(v16)

		if v17 then
			return v17
		end

		v16 = math.max(v16 + 1, v18 + v12)

		if origin.Y + y * 0.6 < v16 then
			break
		end
	end

	local lines, width = fit(v14)
	return made(top, lines, width) -- inferred equivalent call
end

local function differs(data, data2): boolean
	return data.lines ~= data2.lines
		or data.screen ~= data2.screen
		or math.abs(data.x - data2.x) > 1
		or math.abs(data.top - data2.top) > 1
		or math.abs(data.width - data2.width) > 1
		or math.abs(data.height - data2.height) > 1
end

local function apply(p, instance, uiAspectRatioConstraint, label, p2, data, flag: boolean)
	for _, v5 in v3 do
		v5:Cancel()
	end

	table.clear(v3)
	local x = p.size.X
	local y = p.size.Y
	local origin = p.origin
	local anchorPoint = instance.AnchorPoint
	local udim = UDim2.fromScale(data.width / x, data.height / y)
	local udim2 = UDim2.fromScale(
		(data.x - origin.X + (anchorPoint.X - 0.5) * data.width) / x,
		(data.top - origin.Y + anchorPoint.Y * data.height) / y
	)
	local size

	if data.lines == 1 then
		size = p2.label
	else
		size = UDim2.new(p2.label.X.Scale, p2.label.X.Offset, data.share, 0)
	end

	label.Size = size

	if flag then
		table.insert(v3, TweenService:Create(instance, tweenInfo3, { Size = udim, Position = udim2 }))

		if uiAspectRatioConstraint then
			table.insert(v3, TweenService:Create(uiAspectRatioConstraint, tweenInfo3, {
				AspectRatio = data.width / data.height
			}))
		end

		for _, v5 in v3 do
			v5:Play()
		end
	else
		instance.Size = udim
		instance.Position = udim2

		if uiAspectRatioConstraint then
			uiAspectRatioConstraint.AspectRatio = data.width / data.height
		end
	end
end

function v2.show(text: string, value: number?)
	local alert = card() -- inferred equivalent call
	local label = alert and alert:FindFirstChild("Label", true)

	if not (alert and label and label:IsA("TextLabel")) then
		warn("[Alert] " .. text)
		return
	end

	local screenGui = alert:FindFirstAncestorOfClass("ScreenGui")

	if screenGui and screenGui:GetAttribute("CleanView") == true then
		return
	end

	count += 1
	local v5 = count
	task.spawn(function()
		local screenGui2 = alert:FindFirstAncestorOfClass("ScreenGui")
		local uiAspectRatioConstraint = alert:FindFirstChildOfClass("UIAspectRatioConstraint")
		local v6 = homeOf(alert, uiAspectRatioConstraint, label)
		local text2 = localized(label, text)
		local v7 = {}
		local function measure(p: number)
			local v8 = math.round(p * 100)
			local v9 = v7[v8]

			if v9 == nil then
				v9 = measurer(text2, label.FontFace, p) or false
				v7[v8] = v9
			end

			return v9 or nil
		end

		local function look()
			if not screenGui2 then
				return nil, nil
			end

			local v8 = {
				size = screenGui2.AbsoluteSize,
				origin = screenGui2.AbsolutePosition,
				things = inTheWay(screenGui2)
			}
			return v8, (plan(v8, alert, label, v6, measure))
		end

		local v8, v9 = look()

		if v5 ~= count then
			return
		end

		if v8 and v9 then
			apply(v8, alert, uiAspectRatioConstraint, label, v6, v9, false)
		end

		label.Text = text
		local uiScale = alert:FindFirstChildOfClass("UIScale")
		alert.Visible = true

		if uiScale then
			uiScale.Scale = 0.85
			TweenService:Create(uiScale, tweenInfo, { Scale = 1 }):Play()
		end

		local v10 = os.clock() + (value or 2.6)

		while os.clock() < v10 do
			task.wait((math.clamp(v10 - os.clock(), 0, 0.1)))

			if v5 ~= count then
				return
			end

			if screenGui2 and screenGui2:GetAttribute("CleanView") == true then
				break
			end

			local v11, v12 = look()

			if v5 ~= count then
				return
			end

			if not (v11 and v12 and (not v9 or differs(v12, v9))) then
				continue
			end

			apply(v11, alert, uiAspectRatioConstraint, label, v6, v12, v9 ~= nil and v9.screen == v12.screen)
			v9 = v12
		end

		if uiScale then
			local tween = TweenService:Create(uiScale, tweenInfo2, { Scale = 0 })
			tween:Play()
			tween.Completed:Wait()
		end

		if v5 == count then
			alert.Visible = false
		end
	end)
end

function v2.layOut(instance, text: string, size: Vector2, origin: Vector2, things)
	local label = instance:FindFirstChild("Label", true)

	if not (label and label:IsA("TextLabel")) then
		return nil
	end

	local uiAspectRatioConstraint = instance:FindFirstChildOfClass("UIAspectRatioConstraint")
	local v5 = homeOf(instance, uiAspectRatioConstraint, label)
	local v6 = { size = size, origin = origin, things = things }
	local v7 = plan(v6, instance, label, v5, function(p: number)
		return measurer(text, label.FontFace, p)
	end)

	if v7 then
		apply(v6, instance, uiAspectRatioConstraint, label, v5, v7, false)
		label.Text = text
	end

	return v7
end

return table.freeze(v2)