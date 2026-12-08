local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Game = script:FindFirstAncestor("Game")
local Game2 = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Lessons = require((Game2:WaitForChild("Lessons")))
local Prompt = require((Game:WaitForChild("Tutorial"):WaitForChild("Prompt")))
local Controls = require((script.Parent:WaitForChild("Controls")))
local Pictures = require((script.Parent:WaitForChild("Pictures")))

local Tab = {}

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")

local function scaleOf(layerCollector)
	local v = 1

	while layerCollector and not layerCollector:IsA("LayerCollector") do
		local uiScale = layerCollector:FindFirstChildOfClass("UIScale")

		if uiScale then
			v *= uiScale.Scale
		end

		layerCollector = layerCollector.Parent
	end

	return if v > 0 then v else 1
end

local function textIn(label, items)
	for _, childName in items do
		label = label and label:FindFirstChild(childName)
	end

	return if label and label:IsA("TextLabel") then label else nil
end

local function setText(p, p2, text: string) -- 14 equivalent calls inferred from this helper
	local v = textIn(p, p2)

	if v then
		v.Text = text
	end
end

function Tab.meta(p, p2: string?)
	local count = 0

	for _, step in p.steps do
		if not Controls.plays(step, p2 or Controls.device()) then
			continue
		end

		count += 1
	end

	return `{count} {count == 1 and "STEP" or "STEPS"}, {p.minutes} MIN`
end

function Tab.number(p)
	return string.format("%02d", p.index)
end

function Tab.mount(data)
	local page = data.page
	local chips = page:FindFirstChild("Chips")
	local chipTemplate = chips and chips:FindFirstChild("ChipTemplate")
	local grid = page:FindFirstChild("Grid")
	local cardTemplate = grid and grid:FindFirstChild("CardTemplate")
	local aside = page:FindFirstChild("Aside")
	local progress = page:FindFirstChild("Progress")
	local start = aside and aside:FindFirstChild("Start")
	local v = "All"
	local v2 = nil
	local clonesById = {}
	local clonesById2 = {}

	local v3 = color
	local v4 = 1.5
	local v5 = 0.6

	if cardTemplate then
		local fill = cardTemplate:FindFirstChild("Fill")
		local uiStroke = fill and fill:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			v3 = uiStroke.Color
			v4 = uiStroke.Thickness
			v5 = uiStroke.Transparency
		end
	end

	local function adopt(clone, p) -- 2 equivalent calls inferred from this helper
		if data.adopt then
			data.adopt(clone, p)
		end
	end

	local function done() -- 3 equivalent calls inferred from this helper
		return Lessons.decode(LocalPlayer:GetAttribute(Lessons.ATTR_DONE))
	end

	local function upNext(p) -- 2 equivalent calls inferred from this helper
		for _, v6 in Lessons.LIST do
			if not p[v6.id] then
				return v6
			end
		end

		return nil
	end

	local function inGroup() -- 1 equivalent call inferred from this helper
		if v == "All" then
			return Lessons.LIST
		end

		return (Lessons.inGroup(v))
	end

	if chips and chipTemplate and chipTemplate:IsA("GuiButton") then
		local v6 = {
			{
				id = "All",
				label = "ALL",
				n = #Lessons.LIST
			}
		}

		for _, v7 in Lessons.GROUPS do
			table.insert(v6, {
				id = v7.id,
				label = v7.label,
				n = #Lessons.inGroup(v7.id)
			})
		end

		for k, v7 in v6 do
			local clone = chipTemplate:Clone()
			clone.Name = "Chip" .. v7.id
			clone.LayoutOrder = k
			clone.Visible = true
			setText(clone, { "Fill", "Content", "Label" }, `{v7.label} {v7.n}`) -- inferred equivalent call
			clone.Parent = chips
			clonesById[v7.id] = clone
		end
	end

	local function paintChips(flag: boolean)
		for k, v6 in clonesById do
			local paint = data.paint
			local v7 = if k == v then color else color2
			local v8 = if k == v then color2 else color
			paint(v6, v7, v8, flag)
		end
	end

	local fn
	local fn2

	for k, v6 in clonesById do
		data.bind(v6, function()
			if v ~= k then
				v = k
				paintChips(true)
				fn()

				if grid then
					grid.CanvasPosition = Vector2.zero
				end
			end
		end)
	end

	local function sizeTitles()
		for _, v6 in clonesById2 do
			local v7 = textIn(v6, { "Fill", "Content", "Label" })

			if not v7 or v7.TextScaled then
				continue
			end

			local v8 = v7.AbsoluteSize.Y / scaleOf(v7)

			if v8 > 0 then
				v7.TextSize = math.max(8, (math.floor(v8 / 2 * 0.84)))
			end
		end
	end

	if grid then
		grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeTitles)
	end

	local function paintCards()
		for k, v6 in clonesById2 do
			local fill = v6:FindFirstChild("Fill")
			local uiStroke = fill and fill:FindFirstChildOfClass("UIStroke")

			if not uiStroke then
				continue
			end

			local v7 = k == v2
			local color4 = if v7 then color else v3
			uiStroke.Color = color4
			uiStroke.Thickness = v7 and 3 or v4
			local transparency = v7 and 0 or v5

			if data.rest then
				data.rest(uiStroke, "Transparency", transparency)
			else
				uiStroke.Transparency = transparency
			end
		end
	end

	fn = function()
		if not (grid and cardTemplate and cardTemplate:IsA("GuiButton")) then
			return
		end

		for _, v6 in clonesById2 do
			data.drop(v6)
		end

		table.clear(clonesById2)
		local v6 = done() -- inferred equivalent call
		local v7 = upNext(v6) -- inferred equivalent call
		local v8 = inGroup() -- inferred equivalent call
		local v9 = math.ceil(#v8 / 3)
		local v10 = v9 * 170 + 32 + math.max(0, v9 - 1) * 20
		local v11 = math.max(434, v10)
		local v12 = 752 - (v10 > 434 and 6 or 0)
		local v13 = (v12 - 32 - 40) / 3

		grid.CanvasSize = UDim2.fromScale(0, v11 / 434 * grid.Size.Y.Scale)

		for k, v14 in v8 do
			local v15 = (k - 1) % 3
			local v16 = (k - 1) // 3
			local clone = cardTemplate:Clone()
			adopt(clone, cardTemplate) -- inferred equivalent call
			clone.Name = "Card" .. v14.id
			clone.Visible = true
			clone.AnchorPoint = Vector2.new(0.5, 0.5)
			clone.Position = UDim2.fromScale((v15 * (v13 + 20) + 16 + v13 / 2) / v12, (v16 * 190 + 16 + 85) / v11)

			clone.Size = UDim2.fromScale(v13 / v12, 170 / v11)
			setText(clone, { "Fill", "Content", "Label" }, v14.title) -- inferred equivalent call
			setText(clone, { "Fill", "Content", "Sub" }, Tab.meta(v14)) -- inferred equivalent call
			setText(clone, { "Fill", "Preview", "Number" }, Tab.number(v14)) -- inferred equivalent call
			local preview = clone:FindFirstChild("Fill") and clone.Fill:FindFirstChild("Preview")
			Pictures.show(preview, v14.id)
			local done2 = preview and preview:FindFirstChild("Done")

			if done2 and done2:IsA("GuiObject") then
				done2.Visible = v6[v14.id] ~= nil
			end

			local upNext2 = preview and preview:FindFirstChild("UpNext")

			if upNext2 and upNext2:IsA("GuiObject") then
				upNext2.Visible = v7 == v14
			end

			clone.Parent = grid
			clonesById2[v14.id] = clone
			data.bind(clone, function()
				if v2 ~= v14.id or Controls.device() ~= "Gamepad" or data.runner.current() == v14.id then
					fn2(v14.id, true)
					return
				end

				data.menu.close()
				data.runner.begin(v14.id)
			end)
		end

		paintCards()
		sizeTitles()
	end

	local function showAside()
		local v6 = v2 and Lessons.BY_ID[v2]

		if not (aside and v6) then
			return
		end

		local v7 = done() -- inferred equivalent call
		local device = Controls.device()
		setText(aside, { "Preview", "Group", "Label" }, Lessons.groupLabel(v6.group)) -- inferred equivalent call
		setText(aside, { "Preview", "Number" }, Tab.number(v6)) -- inferred equivalent call
		Pictures.show(aside:FindFirstChild("Preview"), v6.id)
		setText(aside, { "Title" }, v6.title) -- inferred equivalent call
		setText(aside, { "Meta" }, Tab.meta(v6, device)) -- inferred equivalent call
		setText( -- inferred equivalent call
			aside,
			{ "Best" },
			not v7[v6.id] and "" or "BEST " .. string.format("%d:%02d", v7[v6.id] // 60, v7[v6.id] % 60)
		)
		local line = v6.line or ""
		setText(aside, { "Line" }, line) -- inferred equivalent call

		local steps = aside:FindFirstChild("Steps")
		local rowTemplate = steps and steps:FindFirstChild("RowTemplate")

		if steps and rowTemplate and rowTemplate:IsA("GuiObject") then
			for _, guiObject in steps:GetChildren() do
				if guiObject:IsA("GuiObject") and guiObject ~= rowTemplate then
					guiObject:Destroy()
				end
			end

			local count = 0

			for _, step in v6.steps do
				if not Controls.plays(step, device) then
					continue
				end

				count += 1
				local clone = rowTemplate:Clone()
				adopt(clone, rowTemplate) -- inferred equivalent call
				clone.Name = "Row" .. count
				clone.LayoutOrder = count
				clone.Visible = true
				setText(clone, { "Square", "Label" }, tostring(count)) -- inferred equivalent call
				setText(clone, { "Text" }, step.short) -- inferred equivalent call
				clone.Parent = steps
			end
		end

		local keys = aside:FindFirstChild("Keys")

		if keys and keys:IsA("Frame") then
			Controls.install()
			pcall(Prompt.fill, keys, Controls.keysFor(v6.keys or {}, device), false)
		end

		if start then
			local v8 = data.runner.current() == v6.id
			setText( -- inferred equivalent call
				start,
				{ "Fill", "Content", "Label" },
				v8 and "END LESSON" or v7[v6.id] and "PLAY AGAIN" or "START LESSON"
			)
			local paint = data.paint
			local v9 = if v8 then color else color3
			local v10 = if v8 then color2 else color
			paint(start, v9, v10, false)
		end
	end

	fn2 = function(p: string, _: boolean?)
		if not Lessons.BY_ID[p] then
			return
		end

		v2 = p
		paintCards()
		showAside()
	end

	data.bind(start, function()
		local v6 = v2

		if not v6 then
			return
		end

		if data.runner.current() == v6 then
			data.runner.stop()
		else
			data.runner.begin(v6)
		end

		data.menu.close()
	end)

	local function refresh()
		local v6 = done() -- inferred equivalent call
		local count = 0

		for _ in v6 do
			count += 1
		end

		setText(progress, { "Label" }, `{count} OF {#Lessons.LIST} DONE`) -- inferred equivalent call
		local fill = progress and progress:FindFirstChild("Bar") and progress.Bar:FindFirstChild("Fill")

		if fill and fill:IsA("GuiObject") then
			fill.Size = UDim2.fromScale(count / #Lessons.LIST, 1)
		end

		local current = data.runner.current()

		if current then
			v2 = current
		elseif not v2 then
			local v7 = upNext(v6) -- inferred equivalent call
			local v8 = if v7 then v7.id else Lessons.LIST[1].id
			v2 = v8
		end

		paintChips(false)
		fn()
		showAside()
	end

	LocalPlayer:GetAttributeChangedSignal(Lessons.ATTR_DONE):Connect(function()
		if page.Visible then
			refresh()
		end
	end)
	LocalPlayer:GetAttributeChangedSignal(Lessons.ATTR_ON):Connect(function()
		if page.Visible then
			refresh()
		end
	end)
	Controls.onDeviceChanged(function()
		if page.Visible then
			showAside()
		end
	end)

	return {
		refresh = refresh,
		select = function(p: string)
			fn2(p)
		end
	}
end

return Tab