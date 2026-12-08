local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Game = script:FindFirstAncestor("Game")
local Client = script:FindFirstAncestor("Client")
local Button = require((Game:WaitForChild("UI"):WaitForChild("Button")))
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((Game:WaitForChild("GameCamera")))
local Keys = require((Game:WaitForChild("Tutorial"):WaitForChild("Keys")))
local Pictures = require((script.Parent:WaitForChild("Pictures")))

local Hud = {}

local color = Color3.fromHex("2BFFAC")

local v = { "KeeperScore", "DefendScore" }

local v2 = { "Notice", "KeeperPop", "DefendPop" }

local v3 = {
	{ short = 500, grow = 1.5 },
	{ short = 800, grow = 1.25 }
}

local v4 = nil
local v5 = nil
local v6 = false
local v7 = {}
local heartbeatConnection = nil
local lessonComplete = nil
local visible = false
local v8 = {}
local position = nil
local v9 = false
local v10 = nil
local v11 = nil
local v12 = nil
local v13 = nil
local v14 = nil

local function find(instance, items) -- 9 equivalent calls inferred from this helper
	for _, childName in items do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

function Hud.start(instance)
	v4 = instance
	local guiObject = instance:FindFirstChild("Lesson")

	if not (guiObject and guiObject:IsA("Frame")) then
		warn("[Lessons] GameUI.Practice has no Lesson frame (code/lessons/BuildLessonsUI.luau builds it)")
		return
	end

	v5 = guiObject
	local v15 = guiObject

	for _, childName in { "Complete", "Card" } do
		v15 = v15 and v15:FindFirstChild(childName)
	end

	for _, childName in { "Next", "Replay", "All" } do
		local button = v15 and v15:FindFirstChild(childName)

		if button and button:IsA("GuiButton") then
			Button.bind(button, {
				onActivated = function()
					local v16 = v8[childName]

					if v16 then
						v16()
					end
				end
			})
		end
	end

	local closeButton = v15 and v15:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		Button.bind(closeButton, {
			onActivated = function()
				Hud.hideComplete()
			end
		})
	end

	local button = guiObject

	for _, childName in { "Complete", "Shade" } do
		button = button and button:FindFirstChild(childName)
	end

	if button and button:IsA("GuiButton") then
		button.Activated:Connect(function()
			Hud.hideComplete()
		end)
	end

	lessonComplete = InputActions.new("LessonComplete", {
		Priority = 1000,
		Sink = true,
		Enabled = false
	})
	lessonComplete:Bind("Card", {
		Bindings = {
			Enum.KeyCode.MouseLeftButton,
			Enum.KeyCode.ButtonA,
			Enum.KeyCode.ButtonX,
			Enum.KeyCode.ButtonY,
			Enum.KeyCode.ButtonL2,
			Enum.KeyCode.ButtonR2,
			Enum.KeyCode.ButtonL3
		}
	})

	lessonComplete:Bind("Back", {
		Bindings = { Enum.KeyCode.ButtonB },
		Pressed = function()
			Hud.hideComplete()
		end
	})

	for _, childName in { "Header", "End" } do
		guiObject = guiObject and guiObject:FindFirstChild(childName)
	end

	if guiObject and guiObject:IsA("GuiButton") then
		Button.bind(guiObject, {
			onActivated = function()
				local v16 = v8.End

				if v16 then
					v16()
				end
			end
		})
	end
end

function Hud.on(p: string, callback)
	v8[p] = callback
end

local function fitTitle(instance, label) -- 1 equivalent call inferred from this helper
	task.spawn(function()
		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Text = label.Text
		getTextBoundsParams.Font = label.FontFace
		getTextBoundsParams.Size = 100
		getTextBoundsParams.Width = 100000
		local success, result = pcall(function()
			return TextService:GetTextBoundsAsync(getTextBoundsParams)
		end)

		if not (success and result and result.Y > 0) then
			return
		end

		local absoluteSize = instance.Parent.AbsoluteSize

		if absoluteSize.X <= 0 then
			return
		end

		local v15 = label.Size.Y.Scale * instance.AbsoluteSize.Y
		local v16 = result.X / result.Y * v15 + 2 * (label.Position.X.Scale * instance.AbsoluteSize.X)
		local scale = instance.Position.X.Scale
		local v17 = math.clamp(v16 / absoluteSize.X, 0.15, 1 - scale)
		instance.Size = UDim2.fromScale(v17, instance.Size.Y.Scale)
		label.Size = UDim2.fromScale(1 - 2 * label.Position.X.Scale, label.Size.Y.Scale)
	end)
end

local function icons(p: number, p2: number)
	local guiObject = find(LocalPlayer:FindFirstChildOfClass("PlayerGui"), { "TopbarStandard", "Holders", "Left" }) -- inferred equivalent call
	local layerCollector = guiObject and guiObject:FindFirstAncestorWhichIsA("LayerCollector")

	if not (guiObject and guiObject:IsA("GuiObject") and guiObject.Visible and layerCollector and layerCollector:IsA("ScreenGui") and layerCollector.Enabled) then
		return nil, nil
	end

	local v15 = nil
	local v16 = nil

	for _, guiObject2 in guiObject:GetChildren() do
		if not (guiObject2:IsA("GuiObject") and guiObject2.Visible and guiObject2.AbsoluteSize.X > 0) then
			continue
		end

		local absolutePosition = guiObject2.AbsolutePosition
		local absoluteSize = guiObject2.AbsoluteSize

		if not (absolutePosition.X < p2 and p < absolutePosition.X + absoluteSize.X) then
			continue
		end

		v15 = math.max(v15 or -1e999, absolutePosition.Y + absoluteSize.Y)
		v16 = math.max(v16 or -1e999, absolutePosition.X + absoluteSize.X)
	end

	return v15, v16
end

local v15 = {
	{ "Practice", "Tab" },
	{ "PracticeInviteButton" }
}

local v16 = {
	{ "Music", "Player" }
}
local function buttonsBottom(x: number, p: number)
	local parent = v4 and v4.Parent

	local v17 = {}
	local v18 = nil

	for _, v19 in v15 do
		local guiButton = find(parent, v19) -- inferred equivalent call

		if guiButton and not guiButton:IsA("GuiButton") then
			guiButton = guiButton:FindFirstChildWhichIsA("GuiButton")
		end

		if guiButton then
			table.insert(v17, guiButton)
		end
	end

	for _, v19 in v16 do
		local guiObject = find(parent, v19) -- inferred equivalent call

		if not (guiObject and guiObject:IsA("GuiObject") and parent and parent:IsA("GuiBase2d")) then
			continue
		end

		if not (guiObject.AbsolutePosition.Y < parent.AbsoluteSize.Y / 2) then
			continue
		end

		table.insert(v17, guiObject)
	end

	for _, guiObject in v17 do
		local v19 = parent ~= nil
		local guiObject2 = guiObject

		while v19 and guiObject2 and guiObject2 ~= parent do
			if guiObject2:IsA("GuiObject") and not guiObject2.Visible then
				v19 = false
			end

			guiObject2 = guiObject2.Parent
		end

		if not (v19 and guiObject:IsA("GuiObject") and guiObject.AbsoluteSize.X > 0) then
			continue
		end

		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize = guiObject.AbsoluteSize

		if absolutePosition.X < p and x < absolutePosition.X + absoluteSize.X then
			v18 = math.max(v18 or -1e999, absolutePosition.Y + absoluteSize.Y)
		end
	end

	return v18
end

local function lockHint(header)
	local guiObject = header:FindFirstChild("End")
	local visible2 = not visible

	if visible2 then
		if GameCamera.isLocked() == true then
			visible2 = Keys.device() == "Keyboard"
		else
			visible2 = false
		end
	end

	if not v11 and visible2 and guiObject and guiObject:IsA("GuiObject") then
		local guiObject2 = v4 and v4.Parent

		for _, childName in { "Tutorial", "Templates", "Key" } do
			guiObject2 = guiObject2 and guiObject2:FindFirstChild(childName)
		end

		if guiObject2 and guiObject2:IsA("GuiObject") then
			local lockKey = Instance.new("Frame")
			lockKey.Name = "LockKey"
			lockKey.BackgroundTransparency = 1
			lockKey.Position = UDim2.fromScale(
				guiObject.Position.X.Scale + guiObject.Size.X.Scale + 0.015,
				guiObject.Position.Y.Scale + guiObject.Size.Y.Scale * 0.15
			)

			lockKey.Size = UDim2.fromScale(0.25, guiObject.Size.Y.Scale * 0.7)
			local key = guiObject2:Clone()
			key.Name = "Key"
			key.Visible = true
			key.Parent = lockKey
			lockKey.Parent = header
			v11 = lockKey
		end
	end

	local uiAspectRatioConstraint = v11

	if not uiAspectRatioConstraint then
		return
	end

	uiAspectRatioConstraint.Visible = visible2

	if visible2 then
		local keys = Keys.keys("ShiftLock", "Keyboard")
		local text = not (keys and keys[1]) and "" or Keys.label(keys[1])
		local label = uiAspectRatioConstraint

		for _, childName in { "Key", "Text" } do
			label = label and label:FindFirstChild(childName)
		end

		if label and label:IsA("TextLabel") and label.Text ~= text then
			label.Text = text

			for _, childName in { "Key", "Shape" } do
				uiAspectRatioConstraint = uiAspectRatioConstraint and uiAspectRatioConstraint:FindFirstChild(childName)
			end

			if uiAspectRatioConstraint and uiAspectRatioConstraint:IsA("UIAspectRatioConstraint") then
				uiAspectRatioConstraint.AspectRatio = #text > 1 and 1.6 or 1
			end
		end
	end
end

local function keep()
	local v17 = v5

	if not (v17 and v6) then
		return
	end

	local absoluteSize = v17.AbsoluteSize

	if absoluteSize.Y <= 0 then
		return
	end

	local v18 = math.max(
		0.02,
		(GuiService.TopbarInset.Max.Y + 8 - (v17.AbsolutePosition.Y + GuiService:GetGuiInset().Y)) / absoluteSize.Y
	)

	local function under(p)
		local x = p.AbsolutePosition.X
		local v19 = p.AbsolutePosition.X + p.AbsoluteSize.X
		local v20 = math.max(icons(x, v19) or -1e999, buttonsBottom(x, v19) or -1e999)

		if v20 > -1e999 then
			return (math.max(v18, (v20 + 8 - v17.AbsolutePosition.Y) / absoluteSize.Y))
		end

		return v18
	end

	local guiObject = v4 and v4.Parent

	for _, childName in { "Tutorial" } do
		guiObject = guiObject and guiObject:FindFirstChild(childName)
	end

	if guiObject and guiObject:IsA("GuiObject") then
		position = position or guiObject.Position
		local v19 = position
		local v20 = math.max(v19.Y.Scale, under(guiObject))

		if math.abs(guiObject.Position.Y.Scale - v20) > 0.001 or guiObject.Position.X ~= v19.X then
			guiObject.Position = UDim2.new(v19.X, UDim.new(v20, 0))
		end
	end

	local header = v17:FindFirstChild("Header")

	if header and header:IsA("GuiObject") then
		local v19 = under(header)

		if math.abs(header.Position.Y.Scale - v19) > 0.001 then
			header.Position = UDim2.fromScale(header.Position.X.Scale, v19)
		end

		local title = header:FindFirstChild("Title")

		if
			title
			and title:IsA("GuiObject")
			and guiObject
			and guiObject:IsA("GuiObject")
			and guiObject.Visible
			and header.AbsoluteSize.X > 0
		then
			local v20 = (guiObject.AbsolutePosition.X - 8 - title.AbsolutePosition.X) / header.AbsoluteSize.X

			if v20 > 0.1 then
				local scale = title.Size.X.Scale

				if v20 + 0.001 < scale then
					title.Size = UDim2.fromScale(v20, title.Size.Y.Scale)
				end
			end
		end

		lockHint(header)
	end

	local reps = v17:FindFirstChild("Reps")

	if reps and reps:IsA("GuiObject") and guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
		local v19 = (guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y - v17.AbsolutePosition.Y) / absoluteSize.Y + 0.012

		if math.abs(reps.Position.Y.Scale - v19) > 0.001 then
			reps.Position = UDim2.fromScale(0.5, v19)
		end
	end

	local v19 = not (guiObject and guiObject:IsA("GuiObject") and guiObject.Visible) and 0
		or (guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y - v17.AbsolutePosition.Y) / absoluteSize.Y

	if reps and reps:IsA("GuiObject") and reps.Visible then
		v19 = math.max(v19, (reps.AbsolutePosition.Y + reps.AbsoluteSize.Y - v17.AbsolutePosition.Y) / absoluteSize.Y)
	end

	local v20 = v19 + 0.015

	for _, childName in v2 do
		local guiObject2 = v4 and v4:FindFirstChild(childName)

		if not (guiObject2 and guiObject2:IsA("GuiObject")) then
			continue
		end

		local v21 = v7[guiObject2] or guiObject2.Position
		v7[guiObject2] = v21
		local v22 = math.max(v21.Y.Scale, v20 + guiObject2.AnchorPoint.Y * guiObject2.Size.Y.Scale)

		if math.abs(guiObject2.Position.Y.Scale - v22) > 0.001 then
			guiObject2.Position = UDim2.new(v21.X, UDim.new(v22, v21.Y.Offset))
		end
	end

	for _, childName in v do
		local guiObject2 = v4 and v4:FindFirstChild(childName)

		if guiObject2 and guiObject2:IsA("GuiObject") and guiObject2.Visible then
			guiObject2.Visible = false
		end
	end
end

function Hud.show(p, text: string)
	local v17 = v5

	if not v17 then
		return
	end

	v6 = true
	local v18 = find(v17, { "Header", "Tag", "Label" }) -- inferred equivalent call

	if v18 then
		v18.Text = text
	end

	local v19 = find(v17, { "Header", "Title" }) -- inferred equivalent call
	local label = v19 and v19:FindFirstChild("Label")

	if v19 and label and label:IsA("TextLabel") then
		label.Text = p.title
		fitTitle(v19, label) -- inferred equivalent call
	end

	local reps = v17:FindFirstChild("Reps")

	if reps and reps:IsA("GuiObject") then
		reps.Visible = false
	end

	v17.Visible = true

	if not heartbeatConnection then
		heartbeatConnection = RunService.Heartbeat:Connect(keep)
	end

	keep()
end

function Hud.hide()
	v6 = false
	local v17 = v5

	if v17 then
		local reps = v17:FindFirstChild("Reps")

		if reps and reps:IsA("GuiObject") then
			reps.Visible = false
		end

		local complete = v17:FindFirstChild("Complete")
		v17.Visible = visible
		local header = v17:FindFirstChild("Header")

		if header and header:IsA("GuiObject") then
			header.Visible = true
		end

		if complete and complete:IsA("GuiObject") then
			complete.Visible = visible
		end
	end

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	for k, position2 in v7 do
		k.Position = position2
	end

	table.clear(v7)
	local guiObject = v4 and v4.Parent

	for _, childName in { "Tutorial" } do
		guiObject = guiObject and guiObject:FindFirstChild(childName)
	end

	if guiObject and guiObject:IsA("GuiObject") and position then
		guiObject.Position = position
	end
end

function Hud.isShowing()
	return v6
end

function Hud.reps(p: number, p2: number)
	local reps = v5 and v5:FindFirstChild("Reps")

	if not (reps and reps:IsA("GuiObject")) then
		return
	end

	if p2 <= 1 or not v6 then
		reps.Visible = false
		return
	end

	local boxes = reps:FindFirstChild("Boxes")
	local boxTemplate = boxes and boxes:FindFirstChild("BoxTemplate")

	if not (boxes and boxTemplate and boxTemplate:IsA("GuiObject")) then
		return
	end

	for _, guiObject in boxes:GetChildren() do
		if guiObject:IsA("GuiObject") and guiObject ~= boxTemplate then
			guiObject:Destroy()
		end
	end

	for i = 1, p2 do
		local clone = boxTemplate:Clone()
		clone.Name = "Box" .. i
		clone.LayoutOrder = i
		clone.Visible = true
		clone.BackgroundTransparency = i <= p and 0 or 1
		clone.BackgroundColor3 = color
		clone.Parent = boxes

		if i ~= p then
			continue
		end

		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 1.5
		uiScale.Parent = clone
		TweenService:Create(uiScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end

	local count = reps:FindFirstChild("Count")

	if count and count:IsA("TextLabel") then
		count.Text = `{math.min(p + 1, p2)}/{p2}`

		if p2 <= p then
			count.Text = `{p2}/{p2}`
		end
	end

	reps.Visible = true
	keep()
end

local function clock(p: number) -- 2 equivalent calls inferred from this helper
	local v17 = math.max(0, (math.floor(p + 0.5)))
	return string.format("%d:%02d", v17 // 60, v17 % 60)
end

Hud.clock = clock

local function fitCard(card)
	v10 = v10 or card.Position
	local position2 = v10
	local parent = card.Parent
	local v17

	if parent and parent:IsA("GuiObject") then
		v17 = parent.AbsoluteSize
	else
		v17 = Vector2.zero
	end

	local v18 = 1

	for _, v19 in v3 do
		if v17.Y > 0 and v17.Y <= v19.short then
			v18 = v19.grow
			break
		end
	end

	if not (parent and parent:IsA("GuiObject") and v18 > 1) then
		card.Position = position2
		return 1
	end

	local absolutePosition = parent.AbsolutePosition
	local v19 = card.Size.X.Scale * v17.X + card.Size.X.Offset
	local v20 = card.Size.Y.Scale * v17.Y + card.Size.Y.Offset
	local uiAspectRatioConstraint = card:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > 0 then
		v19 = math.min(v19, v20 * uiAspectRatioConstraint.AspectRatio)
		v20 = v19 / uiAspectRatioConstraint.AspectRatio
	end

	if v19 <= 0 or v20 <= 0 then
		card.Position = position2
		return 1
	end

	local v21 = math.max(0, GuiService.TopbarInset.Max.Y + 8 - (absolutePosition.Y + GuiService:GetGuiInset().Y))
	local function growFor(p: number) -- 2 equivalent calls inferred from this helper
		return (math.clamp(math.min((v17.Y - p - 8) / v20, 0.94 * v17.X / v19), 1, v18))
	end

	local v22 = growFor(v21) -- inferred equivalent call

	local function middleFor(p: number) -- 2 equivalent calls inferred from this helper
		return position2.X.Scale * v17.X + position2.X.Offset + (0.5 - card.AnchorPoint.X) * v19 * p
	end

	local v23 = middleFor(v22) -- inferred equivalent call
	local v24 = absolutePosition.X + v23 - v19 * v22 / 2
	local v25, v26 = icons(v24, v24 + v19 * v22)

	if v25 and v26 and v21 < v25 + 8 - absolutePosition.Y then
		local v27 = v26 + 8 - v24

		if v24 + v27 + v19 * v22 <= absolutePosition.X + v17.X - 8 then
			v23 += v27
		else
			v21 = v25 + 8 - absolutePosition.Y
			v22 = growFor(v21) -- inferred equivalent call
			v23 = middleFor(v22) -- inferred equivalent call
		end
	end

	if v22 <= 1 then
		card.Position = position2
		return 1
	end

	local v27 = v21 + (v17.Y - v21 - 8) / 2
	card.Position = UDim2.fromScale(
		(v23 + (card.AnchorPoint.X - 0.5) * v19 * v22) / v17.X,
		(v27 + (card.AnchorPoint.Y - 0.5) * v20 * v22) / v17.Y
	)

	return v22
end

function Hud.complete(data)
	local v17 = v5
	local complete = v17 and v17:FindFirstChild("Complete")
	local card = complete and complete:FindFirstChild("Card")

	if not (v17 and complete and complete:IsA("GuiObject") and card) then
		return
	end

	local function set(items, text: string) -- 9 equivalent calls inferred from this helper
		local label = find(card, items) -- inferred equivalent call

		if label and label:IsA("TextLabel") then
			label.Text = text
		end
	end
	local v18 = clock(data.secs) -- inferred equivalent call
	local v19

	if data.best and data.best < data.secs then
		v19 = "   BEST " .. clock(data.best) -- inferred equivalent call
	else
		v19 = ""
	end

	set({ "Header", "Time" }, "TIME " .. v18 .. v19) -- inferred equivalent call
	set({ "Group" }, data.groupLabel) -- inferred equivalent call
	set({ "LessonTitle" }, data.lesson.title) -- inferred equivalent call
	set({ "Preview", "Number" }, data.number) -- inferred equivalent call
	Pictures.show(card:FindFirstChild("Preview"), data.lesson.id, 22 / 15)
	set({ "GroupProgress" }, `{data.groupLabel}: {data.groupDone} OF {data.groupTotal} DONE`) -- inferred equivalent call
	local guiObject = find(card, { "GroupBar", "Fill" }) -- inferred equivalent call

	if guiObject and guiObject:IsA("GuiObject") then
		guiObject.Size = UDim2.fromScale(not (data.groupTotal > 0) and 0 or data.groupDone / data.groupTotal, 1)
	end

	local steps = card:FindFirstChild("Steps")
	local rowTemplate = steps and steps:FindFirstChild("RowTemplate")

	if steps and rowTemplate and rowTemplate:IsA("GuiObject") then
		for _, guiObject2 in steps:GetChildren() do
			if guiObject2:IsA("GuiObject") and guiObject2 ~= rowTemplate then
				guiObject2:Destroy()
			end
		end

		for k, step in data.steps do
			local clone = rowTemplate:Clone()
			clone.Name = "Row" .. k
			clone.LayoutOrder = k
			clone.Visible = true
			local v20 = find(clone, { "Square", "Label" }) -- inferred equivalent call

			if v20 then
				v20.Text = ""
			end

			local text = clone:FindFirstChild("Text")

			if text and text:IsA("TextLabel") then
				text.Text = step
			end

			clone.Parent = steps
		end
	end

	local upNext = card:FindFirstChild("UpNext")
	local guiObject2 = card:FindFirstChild("Next")

	if upNext and upNext:IsA("GuiObject") then
		upNext.Visible = true
		local label = find(upNext, { "Tag", "Label" }) -- inferred equivalent call

		if label and label:IsA("TextLabel") then
			v12 = v12 or label.Text
			label.Text = not data.nextLesson and "ALL DONE" or v12
		end

		if data.nextLesson then
			set({ "UpNext", "LessonName" }, data.nextLesson.title) -- inferred equivalent call
			local nextMeta = data.nextMeta or ""
			set({ "UpNext", "Meta" }, nextMeta) -- inferred equivalent call
		else
			set({ "UpNext", "LessonName" }, "EVERY LESSON FINISHED") -- inferred equivalent call
			set({ "UpNext", "Meta" }, "") -- inferred equivalent call
		end

		local lessonName = upNext:FindFirstChild("LessonName")

		if lessonName and lessonName:IsA("GuiObject") then
			v13 = v13 or lessonName.Position
			local position2 = v13

			if not data.nextLesson then
				position2 = UDim2.new(
					position2.X,
					UDim.new(0.5 - (0.5 - lessonName.AnchorPoint.Y) * lessonName.Size.Y.Scale, 0)
				)
			end

			lessonName.Position = position2
		end
	end

	if guiObject2 and guiObject2:IsA("GuiObject") then
		guiObject2.Visible = data.nextLesson ~= nil

		local replay = card:FindFirstChild("Replay")
		local all = card:FindFirstChild("All")

		if replay and replay:IsA("GuiObject") and all and all:IsA("GuiObject") then
			if not v14 then
				v14 = {
					[replay] = { replay.Position, replay.Size },
					[all] = { all.Position, all.Size }
				}
			end

			local v20 = v14
			local position2 = v20[replay][1]
			local size = v20[replay][2]
			local position3 = v20[all][1]
			local size2 = v20[all][2]

			if data.nextLesson then
				replay.Position = position2
				replay.Size = size
				all.Position = position3
				all.Size = size2
			else
				local scale = guiObject2.Position.X.Scale
				local v21 = position2.X.Scale - (scale + guiObject2.Size.X.Scale)
				local v22 = (position3.X.Scale + size2.X.Scale - scale - v21) / 2
				replay.Position = UDim2.new(UDim.new(scale, 0), position2.Y)
				replay.Size = UDim2.new(UDim.new(v22, 0), size.Y)
				all.Position = UDim2.new(UDim.new(scale + v22 + v21, 0), position3.Y)
				all.Size = UDim2.new(UDim.new(v22, 0), size2.Y)
			end
		end
	end

	if not visible then
		v9 = GameCamera.isLocked()

		if v9 then
			GameCamera.setLocked(false)
		end
	end

	visible = true
	v17.Visible = true

	if card:IsA("GuiObject") then
		card.Active = true
	end

	local header = v17:FindFirstChild("Header")

	if header and header:IsA("GuiObject") then
		header.Visible = false
	end

	complete.Visible = true

	if lessonComplete then
		lessonComplete:SetEnabled(true)
	end

	local scale = card:FindFirstChild("Scale")
	local scale2 = not card:IsA("GuiObject") and 1 or fitCard(card)

	if scale and scale:IsA("UIScale") then
		scale.Scale = scale2 * 0.9
		TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = scale2
		}):Play()
	end

	if UserInputService.GamepadEnabled then
		if not data.nextLesson then
			guiObject2 = card:FindFirstChild("Replay")
		end

		if guiObject2 and guiObject2:IsA("GuiObject") then
			GuiService.SelectedObject = guiObject2
		end
	end
end

function Hud.hideComplete()
	if not visible then
		return
	end

	visible = false

	if lessonComplete then
		lessonComplete:SetEnabled(false)
	end

	if v9 and not GameCamera.isLocked() then
		GameCamera.setLocked(true)
	end

	v9 = false
	local v17 = v5
	local complete = v17 and v17:FindFirstChild("Complete")

	if complete and complete:IsA("GuiObject") then
		complete.Visible = false
	end

	local header = v17 and v17:FindFirstChild("Header")

	if header and header:IsA("GuiObject") then
		header.Visible = true
	end

	if v17 and not v6 then
		v17.Visible = false
	end

	local selectedObject = GuiService.SelectedObject

	if selectedObject and v17 and selectedObject:IsDescendantOf(v17) then
		GuiService.SelectedObject = nil
	end
end

function Hud.completeOpen()
	return visible
end

return Hud