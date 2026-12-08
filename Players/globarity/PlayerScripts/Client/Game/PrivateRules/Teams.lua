local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Teams = {}
Teams.KIT_SEND = 0.35
Teams.CHECKING_FOR = 8
Teams.GAP = 6
local v = { "Blue", "Red" }
local v2 = { Blue = 22, Red = 408 }

function Teams.build(data)
	local rules = data.Rules
	local w = data.W
	local tr = data.tr
	local state = data.state
	local colors = data.colors
	local page = data.PAGE
	local teams = data.pages.TEAMS
	local label = data.label
	local frame = data.frame
	local button = data.button
	local stroke = data.stroke
	local paint = data.paint
	local bind = data.bind
	local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
	local Clubs = require((Game:WaitForChild("Clubs")))
	local ClubKits = require((Game:WaitForChild("ClubKits")))
	local MannequinRig = require((Game:WaitForChild("MannequinRig")))
	local teams2 = data.extras.teams == true
	local v3 = { Blue = colors.BLUE, Red = colors.RED }
	local v4 = { Blue = w.BLUE, Red = w.RED }

	local function attr(SIDE_ATTR: string, p: string) -- 4 equivalent calls inferred from this helper
		return state:GetAttribute(string.format(SIDE_ATTR, p))
	end

	local function kindOf(p: string) -- 7 equivalent calls inferred from this helper
		local v5 = attr(rules.SIDE_KIND_ATTR, p) -- inferred equivalent call

		if v5 == "Club" or v5 == "Custom" then
			return v5
		end

		if type(attr(rules.SIDE_ATTR, p)) == "string" then
			return "Club"
		end

		return "Own"
	end

	local function serverKit(p: string) -- 2 equivalent calls inferred from this helper
		local v5 = attr(rules.SIDE_KIT_ATTR, p) -- inferred equivalent call

		if type(v5) ~= "string" then
			return nil, nil
		end

		local v6, v7 = string.match(v5, "^(%d+),(%d+)$")
		return tonumber(v6), (tonumber(v7))
	end

	local function serverName(p: string) -- 4 equivalent calls inferred from this helper
		local v5 = attr(rules.SIDE_NAME_ATTR, p) -- inferred equivalent call
		return if type(v5) == "string" and v5 ~= "" then v5 else nil
	end

	local function canEdit() -- 5 equivalent calls inferred from this helper
		local stage = data.stage()
		return data.isHost() and (stage == data.STAGES.Warmup or stage == data.STAGES.Locked)
	end

	local function nearest(color: Color3)
		local v5 = 1e999
		local v6 = 1

		for i = 1, Clubs.pickable() do
			local distance = ClubKits.distance(Clubs.COLORS[i].color, color)

			if not (distance < v5) then
				continue
			end

			v6 = i
			v5 = distance
		end

		return v6
	end

	local function shirtOf(p: string)
		local attribute = workspace:GetAttribute("Club" .. p .. "Color")

		if kindOf(p) ~= "Own" and typeof(attribute) == "Color3" then -- inferred equivalent call
			return attribute
		end

		local v5 = MannequinRig.PRESETS[p]
		local v6

		if v5 and typeof(v5.Kit) == "Color3" then
			v6 = v5.Kit
		else
			v6 = v3[p]
		end

		return Clubs.COLORS[nearest(v6)].color
	end

	local function clashes(p: number, p2: string): boolean -- 4 equivalent calls inferred from this helper
		local v5 = p2 == "Blue" and "Red" or "Blue"
		return ClubKits.distance(Clubs.COLORS[p].color, shirtOf(v5)) < ClubKits.CLASH
	end

	local v5 = {}

	local function draftOf(p: string)
		local v6 = v5[p]

		if v6 then
			return v6
		end

		local v7, v8 = serverKit(p) -- inferred equivalent call
		local v9

		if kindOf(p) == "Custom" then -- inferred equivalent call
			v9 = attr(rules.SIDE_NAME_ATTR, p) -- inferred equivalent call

			if type(v9) ~= "string" or v9 == "" then
				v9 = nil
			end
		end

		if not v7 then
			v7 = nearest(v3[p])

			if clashes(v7, p) then -- inferred equivalent call
				for i = 1, Clubs.pickable() do
					if not clashes(i, p) then -- inferred equivalent call
						v7 = i
						break
					end
				end
			end
		end

		local v10 = {
			n = v9 or "",
			s = v7,
			h = v8 or ClubKits.WHITE,
			typed = false
		}
		v5[p] = v10
		return v10
	end

	local v6 = { Blue = 0, Red = 0 }

	local function sendCustom(p: string, data2) -- 2 equivalent calls inferred from this helper
		data.remote:FireServer("custom", p, { n = data2.n, s = data2.s, h = data2.h })
	end

	local function kitSoon(p: string) -- 1 equivalent call inferred from this helper
		v6[p] = os.clock() + Teams.KIT_SEND
		task.delay(Teams.KIT_SEND + 0.02, function()
			if os.clock() >= v6[p] and v6[p] ~= 0 then
				v6[p] = 0
				local v7 = v5[p]

				if v7 and kindOf(p) == "Custom" and serverName(p) == v7.n and canEdit() then -- inferred equivalent call
					sendCustom(p, v7) -- inferred equivalent call
				end
			end
		end)
	end

	local v7 = {}
	local fn
	local v8 = { Blue = 0, Red = 0 }

	local v9 = {}

	for _, v10 in v do
		local v11 = v2[v10]
		local v12 = "Heading" .. v10
		local v13 = if v10 == "Blue" then w.BLUE_SIDE else w.RED_SIDE
		label(teams, v12, page, v11, 4, 370, 16, v13, v3[v10])

		local v14 = teams2 and { "Own", "Club", "Custom" } or { "Own", "Club" }
		local v15 = frame(teams, "Choice" .. v10, page, v11, 24, 370, 48, colors.CREAM)
		stroke(v15, colors.INK, 2, data.win, data.WIN.h)

		local v16 = (360 - (#v14 - 1) * 6) / #v14
		local v17 = { w = 370, h = 48 }

		local choice = {}

		for k, v18 in v14 do
			local v19

			if v18 == "Own" then
				v19 = v4[v10]
			else
				v19 = if v18 == "Club" then w.CLUB else w.CUSTOM
			end

			local v20 = v18
			choice[v18] = button(
				v15,
				v18,
				v17,
				5 + (k - 1) * (v16 + 6),
				5,
				v16,
				38,
				v19,
				18,
				colors.CREAM,
				colors.INK,
				function()
					if not canEdit() then -- inferred equivalent call
						return
					end

					if v20 == "Own" then
						v7[v10] = nil
						v5[v10] = nil

						if kindOf(v10) ~= "Own" then -- inferred equivalent call
							data.ask("side", v10, nil)
						end
					else
						v7[v10] = v20

						if v20 == "Custom" then
							draftOf(v10)
						end
					end

					fn()
				end
			)
			data.onPhone(choice[v18]:FindFirstChild("Label"), { w = v16, h = 38 }, 6, 6, v16 - 12, 26)
		end

		local own = frame(teams, "Own" .. v10, page, v11, 84, 370, 56, colors.CREAM)
		local ownChip = frame(own, "Chip", { w = 370, h = 56 }, 14, 15, 26, 26, v3[v10])
		local v18 = if v10 == "Blue" then w.OWN_BLUE else w.OWN_RED
		label(own, "Line", { w = 370, h = 56 }, 52, 19, 304, 18, v18, colors.INK)

		local clubLine = label(teams, "ClubLine" .. v10, page, v11 + 4, 132, 362, 36, w.CLUB_LINE, colors.MUTED)
		data.capWrap(clubLine, 17.5, data.win, data.SUB_PC)

		local custom = frame(teams, "Custom" .. v10, page, v11, 84, 370, page.h - 84 - 100)
		local v19 = {
			w = 370,
			h = page.h - 84 - 100
		}
		local function y(p: number) -- 8 equivalent calls inferred from this helper
			return p - 84
		end

		local v20 = label(custom, "NameHeading", v19, 0, 0, 200, 16, w.TEAM_NAME, colors.MUTED)
		local parent = frame(custom, "Name", v19, 0, y(104), 262, 44, colors.CREAM) -- inferred equivalent call
		stroke(parent, colors.INK, 2, data.win, data.WIN.h)
		local box = Instance.new("TextBox")
		box.Name = "Box"
		box.BackgroundTransparency = 1
		box.ClearTextOnFocus = false
		box.MultiLine = false
		box.TextScaled = true
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.FontFace = data.FONT
		box.TextColor3 = colors.INK
		box.PlaceholderColor3 = colors.DIM_TEXT
		box.PlaceholderText = tr(w.NAME_HINT)
		box.AutoLocalize = false
		box.Text = ""
		box.Position = UDim2.fromScale(6 / 131, 5 / 22)
		box.Size = UDim2.fromScale(119 / 131, 6 / 11)
		box.Parent = parent

		local save = button(custom, "Save", v19, 270, y(104), 100, 44, w.SAVE, 18, colors.INK, colors.CREAM, function() -- inferred equivalent call
			local v21 = v5[v10]

			if v21 and canEdit() then -- inferred equivalent call
				local text = Clubs.cleanName(v21.n)

				if not text then
					data.say(tr(rules.LINES.TeamNameRule))
					return
				end

				v21.n = text
				box.Text = text

				if text == serverName(v10) then -- inferred equivalent call
					if kindOf(v10) ~= "Custom" then -- inferred equivalent call
						v8[v10] = os.clock()
					end
				else
					v8[v10] = os.clock()
				end

				sendCustom(v10, v21) -- inferred equivalent call
				fn()
			end
		end)
		local status = label(
			custom,
			"Status",
			v19,
			0,
			y(154), -- inferred equivalent call
			370,
			16,
			"",
			colors.MUTED,
			Enum.TextXAlignment.Left,
			false
		)
		label(custom, "ShirtHeading", v19, 0, y(178), 200, 16, w.SHIRT, colors.MUTED) -- inferred equivalent call
		local shirtGrid = frame(custom, "Shirts", v19, 0, y(198), 370, 102) -- inferred equivalent call
		local shortsHead = label(custom, "ShortsHeading", v19, 0, y(314), 200, 16, w.SHORTS, colors.MUTED) -- inferred equivalent call
		local shortsGrid = frame(custom, "Shorts", v19, 0, y(334), 370, 102) -- inferred equivalent call
		data.onPhone(v20, v19, 0, 0 - 3, 300, 19)
		data.onPhone(custom:FindFirstChild("ShirtHeading"), v19, 0, y(178) - 3, 300, 19) -- inferred equivalent call
		data.onPhone(save:FindFirstChild("Label"), { w = 100, h = 44 }, 6, 8, 88, 28)
		local v21 = {
			choice = choice,
			own = own,
			ownChip = ownChip,
			clubRow = teams:FindFirstChild("Side" .. v10),
			clubLine = clubLine,
			custom = custom,
			box = box,
			save = save,
			status = status,
			shirts = {},
			shorts = {},
			marks = {},
			shirtGrid = shirtGrid,
			shortsHead = shortsHead,
			shortsGrid = shortsGrid
		}

		v9[v10] = v21

		for _, v22 in { "s", "h" } do
			local parent2 = if v22 == "s" then shirtGrid else shortsGrid
			local v23 = if v22 == "s" then v21.shirts else v21.shorts

			for k, v24 in Clubs.COLORS do
				local textButton = Instance.new("TextButton")
				textButton.Name = "Color" .. k
				textButton.Text = ""
				textButton.AutoButtonColor = false
				textButton.BorderSizePixel = 0
				textButton.BackgroundColor3 = v24.color
				textButton.AnchorPoint = Vector2.new(0.5, 0.5)
				textButton.Parent = parent2
				stroke(textButton, colors.DIM_LINE, 2, data.win, data.WIN.h)
				local picked = Instance.new("Frame")
				picked.Name = "Picked"
				picked.BorderSizePixel = 0
				picked.AnchorPoint = Vector2.new(0.5, 0.5)
				picked.Position = UDim2.fromScale(0.5, 0.5)
				picked.Size = UDim2.fromScale(0.3, 0.38)
				local backgroundColor

				if Clubs.isLight(v24.color) then
					backgroundColor = colors.INK
				else
					backgroundColor = colors.CREAM
				end

				picked.BackgroundColor3 = backgroundColor
				picked.Visible = false
				picked.Parent = textButton
				v21.marks[textButton] = picked
				local v25 = k
				local v26 = v22
				bind(textButton, function()
					if not canEdit() or v25 > Clubs.pickable() or v26 == "s" and clashes(v25, v10) then -- inferred equivalent call
						return
					end

					local v27 = draftOf(v10)

					if v26 == "s" then
						v27.s = v25
					else
						v27.h = v25
					end

					if kindOf(v10) == "Custom" and serverName(v10) == v27.n then -- inferred equivalent call
						kitSoon(v10) -- inferred equivalent call
					end

					fn()
				end)
				table.insert(v23, textButton)
			end
		end

		box:GetPropertyChangedSignal("Text"):Connect(function()
			local text = box.Text
			local text2 = string.gsub(text, "[^%w %-']", "")

			if #text2 > Clubs.NAME_MAX then
				text2 = string.sub(text2, 1, Clubs.NAME_MAX)
			end

			if text2 ~= text then
				box.Text = text2
				return
			end

			local v22 = draftOf(v10)

			if v22.n ~= text2 then
				v22.n = text2
				v22.typed = true
				fn()
			end
		end)
		box.FocusLost:Connect(function(flag: boolean)
			if flag then
				local v22 = data.onPress[save]

				if v22 then
					v22()
				end
			end
		end)
	end

	label(teams, "Between", page, 22, page.h - 21 - 44, 756, 18, rules.LINES.TeamsBetween, colors.MUTED)

	if teams2 then
		data.subtext(
			label(teams, "Foot", page, 22, page.h - 21, 756, 16, w.TEAMS_FOOT, colors.MUTED),
			data.FOOT_PC,
			data.win
		)
	end

	data.onPhone(teams:FindFirstChild("Foot"))

	local v10 = -1
	local function layGrids()
		local pickable = Clubs.pickable()

		if pickable == v10 then
			return
		end

		v10 = pickable
		local v11 = pickable > 12 and 8 or 6
		local v12 = math.ceil(pickable / v11)
		local gap = Teams.GAP
		local v13 = (370 - gap * (v11 - 1)) / v11

		local v14 = v12 * 30 + (v12 - 1) * gap

		for _, v15 in v do
			local v16 = v9[v15]
			local v17 = {
				w = 370,
				h = page.h - 84 - 100
			}

			for _, v18 in { v16.shirtGrid, v16.shortsGrid } do
				v18.Size = UDim2.fromScale(1, v14 / v17.h)
			end

			v16.shortsHead.Position = UDim2.fromScale(0, (198 + v14 + 14 - 84) / v17.h)
			v16.shortsGrid.Position = UDim2.fromScale(0, (198 + v14 + 34 - 84) / v17.h)

			for _, v18 in { v16.shirts, v16.shorts } do
				for k, v19 in v18 do
					v19.Visible = k <= pickable

					if not (k <= pickable) then
						continue
					end

					local v20 = (k - 1) // v11
					local v21 = (k - 1) % v11
					v19.Position = UDim2.fromScale((v21 * (v13 + gap) + v13 / 2) / 370, (v20 * (30 + gap) + 15) / v14)
					v19.Size = UDim2.fromScale(v13 / 370, 30 / v14)
				end
			end
		end
	end
	ReplicatedStorage:GetAttributeChangedSignal(Clubs.COLORS_ATTR):Connect(function()
		layGrids()
		fn()
	end)

	fn = function()
		layGrids()
		local v11 = canEdit() -- inferred equivalent call

		for _, v12 in v do
			local v13 = v9[v12]
			local v14 = kindOf(v12) -- inferred equivalent call

			if not v11 then
				v5[v12] = nil
				v7[v12] = nil
				v8[v12] = 0
			end

			if v7[v12] == v14 then
				v7[v12] = nil
			end

			if v14 ~= "Custom" and v7[v12] ~= "Custom" then
				v5[v12] = nil
			end

			local v15 = v7[v12] or v14
			local v16 = not teams2 and v15 == "Custom" and "Own" or v15

			for k, v17 in v13.choice do
				local v18 = k == v16
				local v19

				if v18 then
					v19 = colors.INK
				else
					v19 = if v11 then colors.CREAM else colors.TAB
				end

				local v20

				if v18 then
					v20 = colors.CREAM
				else
					v20 = if v11 then colors.INK else colors.DIM_TEXT
				end

				paint(v17, v19, v20)
			end

			v13.own.Visible = v16 == "Own"
			v13.ownChip.BackgroundColor3 = v3[v12]

			if v13.clubRow and v13.clubRow:IsA("GuiObject") then
				v13.clubRow.Visible = v16 == "Club"
			end

			v13.clubLine.Visible = v16 == "Club"
			v13.custom.Visible = v16 == "Custom"

			if v16 ~= "Custom" then
				continue
			end

			local v17 = draftOf(v12)
			local v18 = serverName(v12) -- inferred equivalent call

			if v14 == "Custom" and v18 and not (v17.typed or v13.box:IsFocused()) then
				v17.n = v18
			end

			if not v13.box:IsFocused() and v13.box.Text ~= v17.n then
				v13.box.Text = v17.n
			end

			v13.box.TextEditable = v11
			local box = v13.box
			local textColor

			if v11 then
				textColor = colors.INK
			else
				textColor = colors.DIM_TEXT
			end

			box.TextColor3 = textColor
			local v19, v20 = serverKit(v12) -- inferred equivalent call

			if v14 == "Custom" and v19 and v20 and v6[v12] == 0 and not v17.typed and v8[v12] == 0 then
				v17.s = v19
				v17.h = v20
			end

			local v21

			if v8[v12] == 0 then
				v21 = false
			else
				v21 = os.clock() - v8[v12] < Teams.CHECKING_FOR
			end

			if v8[v12] ~= 0 and (not v21 or v14 == "Custom" and v18 == v17.n) then
				v8[v12] = 0
				v21 = false

				if v14 == "Custom" and v18 == v17.n then
					v17.typed = false
				end
			end

			v13.status.Text = not v21 and "" or tr(w.CHECKING)
			local v22 = Clubs.cleanName(v17.n)
			local v23 = v14 ~= "Custom" or v22 ~= v18 or v19 ~= v17.s or v20 ~= v17.h
			local v24

			if v11 then
				if v22 == nil then
					v24 = false
				else
					v24 = v23 and not v21
				end
			else
				v24 = v11
			end

			local save = v13.save
			local v25 = if v24 then colors.INK else colors.TAB
			local v26 = if v24 then colors.CREAM else colors.DIM_TEXT
			paint(save, v25, v26)
			local pickable = Clubs.pickable()

			for k, shirt in v13.shirts do
				local v27

				if k <= pickable then
					v27 = clashes(k, v12) -- inferred equivalent call
				else
					v27 = false
				end

				shirt.BackgroundTransparency = v27 and 0.75 or v11 and 0 or 0.5
				local mark = v13.marks[shirt]
				mark.Visible = k == v17.s and not v27
				shirt.Interactable = v11 and not v27
			end

			for k, short in v13.shorts do
				v13.marks[short].Visible = k == v17.h
				short.BackgroundTransparency = v11 and 0 or 0.5
				short.Interactable = v11
			end
		end

		local between = teams:FindFirstChild("Between")

		if between and between:IsA("GuiObject") then
			between.Visible = data.isHost() and not v11
		end
	end

	data.remote.OnClientEvent:Connect(function(p, value)
		if
			p == "line"
			and type(value) == "string"
			and (string.sub(value, 1, 8) == "TeamName" or value == "ShirtClash" or value == "TeamsBetween" or value == "Busy" or value == "NotHost")
		then
			for _, v11 in v do
				v8[v11] = 0
			end

			if data.win.Visible then
				fn()
			end
		end
	end)

	for _, v11 in v do
		for _, formatString in { rules.SIDE_KIND_ATTR, rules.SIDE_KIT_ATTR } do
			state:GetAttributeChangedSignal(string.format(formatString, v11)):Connect(function()
				if data.win.Visible then
					fn()
				end
			end)
		end
	end

	layGrids()
	return fn
end

function Teams.summary(data)
	local w = data.W
	local state = data.state
	local rules = data.Rules
	local colors = data.colors
	local page = data.PAGE
	local matchPage = data.matchPage

	data.label(matchPage, "TeamsHeading", page, 408, 252, 300, 16, w.TAB_TEAMS, colors.MUTED)
	local v3 = {}

	for k, v4 in v do
		local frame = data.frame(matchPage, "Team" .. v4, page, 408, 274 + (k - 1) * 44, 370, 40, colors.CREAM)
		local v5 = { w = 370, h = 40 }
		local frame2 = data.frame
		local v6 = if v4 == "Blue" then colors.BLUE else colors.RED
		local chip = frame2(frame, "Chip", v5, 12, 11, 18, 18, v6)
		local label = data.label(frame, "Name", v5, 40, 11, 318, 18, "", colors.INK, Enum.TextXAlignment.Left, false)
		v3[v4] = { chip = chip, name = label }
		data.onPhone(label, v5, 40, 6, 318, 28)
	end

	data.button(matchPage, "EditTeams", page, 628, 362, 150, 40, w.EDIT_TEAMS, 18, colors.INK, colors.CREAM, function()
		data.showTab("TEAMS")
	end)
	data.onPhone(matchPage:FindFirstChild("TeamsHeading"), page, 408, 243, 300, 19)
	return function()
		for _, v4 in v do
			local v5 = v3[v4]
			local attribute = state:GetAttribute(string.format(rules.SIDE_NAME_ATTR, v4))
			local name = v5.name
			local text

			if type(attribute) == "string" and attribute ~= "" then
				text = string.upper(attribute)
			else
				local tr = data.tr
				local v6 = if v4 == "Blue" then w.BLUE else w.RED
				text = tr(v6)
			end

			name.Text = text
			local backgroundColor = workspace:GetAttribute("Club" .. v4 .. "Color")
			local chip = v5.chip

			if type(attribute) ~= "string" or typeof(backgroundColor) ~= "Color3" then
				if v4 == "Blue" then
					backgroundColor = colors.BLUE
				else
					backgroundColor = colors.RED
				end
			end

			chip.BackgroundColor3 = backgroundColor
		end
	end
end

return Teams