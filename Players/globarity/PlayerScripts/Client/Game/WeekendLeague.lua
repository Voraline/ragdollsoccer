local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local WeekendLeague = require((Game:WaitForChild("WeekendLeague")))
local Clubs = require((Game:WaitForChild("Clubs")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local WeekendLeague2 = {}
WeekendLeague2.VIEW_EVERY = 30
WeekendLeague2.SHOW_BEFORE = 86400
WeekendLeague2.SHOW_AFTER = 86400
WeekendLeague2.RETRY = 5
WeekendLeague2.TICK = 0.5
WeekendLeague2.RESULT_AFTER = 4.5
WeekendLeague2.RESULT_SHOW = 4
WeekendLeague2.REWARD_AFTER = 1.2
local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("fff9eb")
local color3 = Color3.fromHex("2bffac")
local color4 = Color3.fromHex("c9c2b2")
local color5 = Color3.fromHex("5c4a22")
local color6 = Color3.new(1, 1, 1)

local v = { Color3.fromHex("f2c95c"), Color3.fromHex("dfe3e8"), Color3.fromHex("e9b98f") }

local fromHex = Color3.fromHex
local b = ({
	A = {
		rim = fromHex("e8b84a"),
		box = { fromHex("2e2616"), fromHex("15130f") },
		clockBox = { fromHex("2e2616"), fromHex("15130f") },
		score = fromHex("f2c95c"),
		clock = fromHex("fff9eb"),
		extraRim = fromHex("15130f"),
		extra = fromHex("f2c95c"),
		card = fromHex("1d1a12"),
		head = fromHex("e8b84a"),
		header = fromHex("0b0a08"),
		goal = fromHex("f2c95c"),
		scorer = fromHex("fff9eb"),
		assist = fromHex("c9c2b2"),
		assistName = "#F2C95C",
		minute = fromHex("e8b84a")
	},
	B = {
		rim = fromHex("0d0d0d"),
		box = { fromHex("2b2b2b"), fromHex("101010") },
		clockBox = { fromHex("2b2b2b"), fromHex("101010") },
		score = fromHex("f2c95c"),
		clock = fromHex("ffffff"),
		extraRim = fromHex("0d0d0d"),
		extra = fromHex("f2c95c"),
		card = fromHex("141414"),
		head = fromHex("f2c95c"),
		header = fromHex("000000"),
		goal = fromHex("f2c95c"),
		scorer = fromHex("ffffff"),
		assist = fromHex("9a9a9a"),
		assistName = "#F2C95C",
		minute = fromHex("f2c95c")
	},
	C = {
		rim = fromHex("15130f"),
		box = { fromHex("f9dc7a"), fromHex("cf9d32") },
		clockBox = { fromHex("2e2616"), fromHex("15130f") },
		score = fromHex("1d1a12"),
		clock = fromHex("f2c95c"),
		extraRim = fromHex("15130f"),
		extra = fromHex("f2c95c"),
		card = fromHex("1d1a12"),
		head = fromHex("f2c95c"),
		header = fromHex("d9a93a"),
		goal = fromHex("1d1a12"),
		scorer = fromHex("fff9eb"),
		assist = fromHex("c9c2b2"),
		assistName = "#F2C95C",
		minute = fromHex("f2c95c")
	}
}).B

local crests = nil

local leagueSelection = Instance.new("Frame")
leagueSelection.Name = "LeagueSelection"
leagueSelection.BackgroundTransparency = 1

local function child(instance, ...)
	for _, childName in { ... } do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(guiObject, text: string) -- 24 equivalent calls inferred from this helper
	if guiObject and (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) and guiObject.Text ~= text then
		guiObject.Text = text
	end
end

local function show(guiObject, visible: boolean) -- 35 equivalent calls inferred from this helper
	if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible ~= visible then
		guiObject.Visible = visible
	end
end

local function usingGamepad(): boolean -- 2 equivalent calls inferred from this helper
	return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
end

local function countdown(p: number)
	local v2 = math.max(0, (math.floor(p)))
	local v3 = v2 // 86400
	local v4 = v2 % 86400 // 3600
	local v5 = v2 % 3600 // 60

	if v3 > 0 then
		return string.format("%dD %02dH %02dM", v3, v4, v5)
	end

	return string.format("%02d:%02d:%02d", v4, v5, v2 % 60)
end

local function localTime(p: number, flag: boolean?) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return DateTime.fromUnixTimestamp(p):FormatLocalTime(
			flag and "MMM D" or "ddd LT",
			LocalizationService.RobloxLocaleId
		)
	end)

	if success then
		return (string.upper(result))
	end

	return ""
end

local function phaseOf(data, p: number): string -- 4 equivalent calls inferred from this helper
	if p < data.starts then
		return "soon"
	end

	if p < data.ends then
		return "live"
	end

	return if p < data.finalAt then "closing" else "final"
end

local function window(data, p: number): (boolean, boolean)
	if
		data.starts - WeekendLeague2.SHOW_BEFORE <= p
		and p < math.max(data.ends + WeekendLeague2.SHOW_AFTER, data.finalAt)
	then
		return true, false
	end

	local nextStarts = tonumber(data.nextStarts)
	return false, data.ends <= p and nextStarts ~= nil and nextStarts - WeekendLeague2.SHOW_BEFORE <= p
end

local v2 = {
	starts = WeekendLeague.FIRST_START,
	length = WeekendLeague.LENGTH,
	every = WeekendLeague.EVERY,
	final = WeekendLeague.FINAL_AFTER
}

local function tierSpan(tiers, i: number) -- 1 equivalent call inferred from this helper
	local selected = not (i > 1) and 1 or (tonumber(tiers[i - 1].top) or 0) + 1
	return selected, tonumber(tiers[i].top) or selected
end

local function spanText(p: number, p2: number) -- 1 equivalent call inferred from this helper
	if p2 <= p then
		return (WeekendLeague.ordinal(p))
	end

	return WeekendLeague.ordinal(p) .. "-" .. WeekendLeague.ordinal(p2)
end

local function bindScale(button, onActivated)
	local scale = button:FindFirstChild("Scale")

	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "Scale"
		scale.Parent = button
	end

	local v3 = false
	local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	button.SelectionImageObject = leagueSelection
	local function look()
		local guiState = button.GuiState
		local v4 = guiState == Enum.GuiState.Press
		local v5 = v3 or guiState == Enum.GuiState.Hover
		local v6 = if v4 then tweenInfo else tweenInfo2
		TweenService:Create(scale, v6, {
			Scale = v4 and 0.96 or v5 and 1.03 or 1
		}):Play()
	end
	button:GetPropertyChangedSignal("GuiState"):Connect(look)
	button.SelectionGained:Connect(function()
		v3 = true
		look()
	end)
	button.SelectionLost:Connect(function()
		v3 = false
		look()
	end)
	button.Activated:Connect(onActivated)
end

local function popIn(instance)
	local pop = instance and instance:FindFirstChild("Pop")

	if pop and pop:IsA("UIScale") then
		pop.Scale = 0.86
		TweenService:Create(pop, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end
end

function WeekendLeague2.attach(data)
	local gameUI = data.gameUI
	local home = data.home
	local v3 = child(home, "Board", "Fill")
	local v4 = child(v3, "LeagueTabs")
	local v5 = child(v3, "League")
	local leagueHelp = gameUI:FindFirstChild("LeagueHelp")

	if not (v3 and v4 and v5 and leagueHelp) then
		warn("[WeekendLeague] the Weekend League's GameUI pieces aren't there: the leaderboard stays as it is")
		return function() end
	end

	crests = data.crests
	local leagueReward = gameUI:FindFirstChild("LeagueReward")
	local v6 = child(v3, "Heading")
	local v7 = child(v3, "Note")
	local v8 = child(v3, "Columns")
	local v9 = child(v3, "List")
	local v10 = child(v3, "Empty")
	local v11 = child(v5, "Ad")
	local v12 = child(v5, "LeagueColumns")
	local v13 = child(v5, "LeagueList")
	local v14 = child(v5, "LeagueMine")
	local v15 = child(v5, "LeagueEmpty")

	local v16 = data.take(v13, "Template")

	local v17 = data.take(v13, "Spacer")

	if v13 and v17 and data.spacers then
		data.spacers[v13] = v17
	end

	data.fitCanvas(v13)

	show(child(v4, "Winners"), false) -- inferred equivalent call
	show(child(v3, "Winners"), false) -- inferred equivalent call
	local v18 = child(home, "HasClub", "Club", "Fill", "LeagueTag")
	local v19 = child(home, "HasClub", "Match", "Fill", "LeagueTag")
	local v20 = { league = child(v4, "League"), all = child(v4, "AllTime") }

	local v21 = child(v20.league, "Live")
	local v22 = child(v21, "Dot")
	local v23 = child(v11, "Timer")
	local button = child(v11, "Notify")
	local v24 = child(v11, "Actions", "Help")
	local v25 = child(leagueHelp, "Card")

	local v26 = nil
	local v27 = -1e999
	local v28 = false
	local v29 = "league"
	local v30 = false
	local v31 = nil
	local flag = false
	local v32 = {}

	local function nowTime() -- 2 equivalent calls inferred from this helper
		return workspace:GetServerTimeNow()
	end

	local function loadView(flag2: boolean?) -- 1 equivalent call inferred from this helper
		if v28 or not flag2 and os.clock() - v27 < WeekendLeague2.VIEW_EVERY then
			return
		end

		v28 = true
		v27 = os.clock()
		task.spawn(function()
			local ask, v33 = data.ask(WeekendLeague.VIEW)
			v28 = false

			if ask then
				if type(v33) ~= "table" or not v33.on then
					v33 = false
				end

				v26 = v33
			else
				v27 = os.clock() - WeekendLeague2.VIEW_EVERY + WeekendLeague2.RETRY
			end

			data.render()
		end)
	end

	local v33 = nil
	local function upcoming(data2)
		if v33 and v33.from == data2 then
			return v33.value
		end

		local nextStarts = tonumber(data2.nextStarts)
		local v34 = data2.ends - data2.starts
		local v35 = data2.finalAt - data2.ends
		local clone = table.clone(data2)
		clone.no = (tonumber(data2.no) or 1) + 1
		local ends = nextStarts + v34
		local finalAt = nextStarts + v34 + v35
		clone.starts = nextStarts
		clone.ends = ends
		clone.finalAt = finalAt
		clone.nextStarts = nextStarts + (nextStarts - data2.starts)
		clone.phase = "soon"
		clone.rows = {}
		clone.mine = nil
		v33 = { from = data2, value = clone }
		return clone
	end

	local function shownAt(data2, p: number)
		local flag2, v34

		if
			data2.starts - WeekendLeague2.SHOW_BEFORE <= p
			and p < math.max(data2.ends + WeekendLeague2.SHOW_AFTER, data2.finalAt)
		then
			flag2 = true
			v34 = false
		else
			local nextStarts = tonumber(data2.nextStarts)
			flag2 = false

			if data2.ends <= p and nextStarts ~= nil then
				v34 = nextStarts - WeekendLeague2.SHOW_BEFORE <= p
			else
				v34 = false
			end
		end

		if flag2 then
			if p < data2.starts then
				return data2, "soon"
			end

			if p < data2.ends then
				return data2, "live"
			end

			if p < data2.finalAt then
				return data2, "closing"
			end

			return data2, "final"
		else
			if not v34 then
				return nil, nil
			end

			local v35 = upcoming(data2)

			if p < v35.starts then
				return v35, "soon"
			end

			if p < v35.ends then
				return v35, "live"
			end

			if p < v35.finalAt then
				return v35, "closing"
			end

			return v35, "final"
		end
	end

	local function rsvpOf(p: string)
		local v34 = v32[p]

		if v34 == nil then
			v32[p] = "asking"
			task.spawn(function()
				local success, result = pcall(function()
					return SocialService:GetEventRsvpStatusAsync(p)
				end)

				v32[p] = success and result == Enum.RsvpStatus.Going and "going" or "not"
				data.render()
			end)
			return nil
		else
			return if v34 ~= "asking" then v34 else nil
		end
	end

	local v34 = child(v23, "Fill")
	local v35 = child(v23, "Caption")
	local v36 = child(v23, "Value")
	local v37 = not v23 and 0 or v23.Size.X.Scale
	local v38 = not v34 and 0 or v34.Position.X.Scale * v37
	local v39

	if v23 and button then
		local v40 = v23.Position.X.Scale - v23.AnchorPoint.X * v37
		local v41 = button.Position.X.Scale - button.AnchorPoint.X * button.Size.X.Scale
		v37 = v41 + button.Size.X.Scale - v40
		v39 = v41 - 0.0145 - v40
	else
		v39 = v37
	end

	local function centreTimer()
		if not (v23 and v35 and v36) then
			return
		end

		local absoluteSize = v23.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local x = v35.TextBounds.X
		local x2 = v36.TextBounds.X
		local v40 = absoluteSize.Y * 0.25
		local v41 = math.max(0, (absoluteSize.X - (x + v40 + x2)) / 2)
		local v42 = (v41 + x) / absoluteSize.X
		local v43 = (v41 + x + v40) / absoluteSize.X

		if math.abs(v35.Position.X.Scale - v42) > 0.0001 then
			v35.Position = UDim2.new(v42, 0, v35.Position.Y.Scale, 0)
		end

		if math.abs(v36.Position.X.Scale - v43) > 0.0001 then
			v36.Position = UDim2.new(v43, 0, v36.Position.Y.Scale, 0)
		end
	end
	local function fitTimer(flag2: boolean)
		if not v23 then
			return
		end

		local v40 = if flag2 then v39 else v37

		if math.abs(v23.Size.X.Scale - v40) > 0.0001 and v40 > 0 then
			v23.Size = UDim2.new(v40, 0, v23.Size.Y.Scale, 0)

			if v34 then
				local v41 = v38 / v40
				v34.Position = UDim2.new(v41, 0, v34.Position.Y.Scale, 0)
				v34.Size = UDim2.new(1 - 2 * v41, 0, v34.Size.Y.Scale, 0)
			end
		end

		centreTimer()
	end

	if v23 and v35 and v36 then
		v35:GetPropertyChangedSignal("TextBounds"):Connect(centreTimer)
		v36:GetPropertyChangedSignal("TextBounds"):Connect(centreTimer)
		v23:GetPropertyChangedSignal("AbsoluteSize"):Connect(centreTimer)
	end

	local function paintTabs(p: string?)
		for k, v40 in v20 do
			if not v40 then
				continue
			end

			local v41 = k == v29
			local v42 = child(v40, "Face")

			if v42 then
				local backgroundColor = if v41 then color2 else color
				v42.BackgroundColor3 = backgroundColor
			end

			local backgroundColor = if v41 then color2 else color
			v40.BackgroundColor3 = backgroundColor
			local v44 = child(v40, "Label")

			if not v44 then
				continue
			end

			local textColor = if v41 then color else color4
			v44.TextColor3 = textColor
		end

		show(v21, p == "live") -- inferred equivalent call
	end

	local function paintTimer(data2, p: string, p2: number)
		local v40, v41

		if p == "soon" then
			v40 = data2.starts
			v41 = "STARTS IN"
		elseif p == "live" then
			v40 = data2.ends
			v41 = "ENDS IN"
		elseif p == "closing" then
			v40 = data2.finalAt
			v41 = "FINAL IN"
		else
			v40 = data2.nextStarts
			v41 = "NEXT ONE IN"
		end

		show(v23, v40 ~= nil) -- inferred equivalent call

		if v40 then
			setText(v35, v41) -- inferred equivalent call
			setText(v36, countdown(v40 - p2)) -- inferred equivalent call
		end
	end

	local function paintAd(p, p2: string, p3: number)
		setText( -- inferred equivalent call
			child(v11, "Title"),
			string.format("WEEKEND LEAGUE <font color=\"#F2C95C\">#%d</font>", tonumber(p.no) or 1)
		)
		local event

		if type(p.event) == "string" and p.event ~= "" then
			event = p.event
		else
			event = nil
		end

		local v40

		if event then
			v40 = v32[event]

			if v40 == nil then
				v32[event] = "asking"
				task.spawn(function()
					local success, result = pcall(function()
						return SocialService:GetEventRsvpStatusAsync(event)
					end)

					v32[event] = success and result == Enum.RsvpStatus.Going and "going" or "not"
					data.render()
				end)
				v40 = nil
			elseif v40 == "asking" then
				v40 = nil
			end
		end

		local v41

		if event == nil or p2 == "live" then
			v41 = false
		else
			v41 = v40 ~= nil
		end

		show(button, v41) -- inferred equivalent call

		if button and v40 then
			local v42 = v40 == "going"
			local backgroundColor = if v42 then color5 else color2
			button.BackgroundColor3 = backgroundColor
			local v44 = child(button, "Fill")

			if v44 then
				local backgroundColor2 = if v42 then color else color2
				v44.BackgroundColor3 = backgroundColor2
			end

			local v45 = child(button, "Label")

			if v45 then
				setText(v45, v42 and "REGISTERED" or "REGISTER") -- inferred equivalent call
				local textColor = if v42 then color2 else color
				v45.TextColor3 = textColor
			end
		end

		fitTimer(v41)
		paintTimer(p, p2, p3)
	end

	local function tierFill(rank: number, tiers) -- 1 equivalent call inferred from this helper
		local tier = WeekendLeague.tierOf(rank, tiers)

		if tier and v[tier] then
			return v[tier]
		end

		return color2
	end

	local function paintRows(p)
		local club = data.club()
		local id = club and club.id
		local v40 = type(p.rows) ~= "table" and {} or p.rows
		local tiers

		if type(p.tiers) == "table" then
			tiers = p.tiers
		else
			tiers = WeekendLeague.TIERS
		end

		data.sync(v13, v40, function(p2)
			return (tostring(p2.id))
		end, function()
			return v16
		end, function(p2, data2)
			local v41 = child(p2, "Card")
			local rank = tonumber(data2.rank) or table.find(v40, data2) or 0
			local v42 = child(v41, "Rank", "Fill")

			if v42 then
				local backgroundColor

				if data2.id == id then
					backgroundColor = color3
				else
					backgroundColor = tierFill(rank, tiers) -- inferred equivalent call
				end

				v42.BackgroundColor3 = backgroundColor
			end

			setText(child(v41, "Rank", "Label"), tostring(rank)) -- inferred equivalent call
			data.paintTeam(child(v41, "Team"), Clubs.color(data2.c), (tostring(data2.n)))

			if data.crests then
				data.crests.row(child(v41, "Team"), {
					id = data2.id,
					color = data2.c,
					cr = data2.cr
				}, rank)
			end

			setText(child(v41, "W", "Label"), tostring(data2.w or 0)) -- inferred equivalent call
			setText(child(v41, "D", "Label"), tostring(data2.d or 0)) -- inferred equivalent call
			setText(child(v41, "L", "Label"), tostring(data2.l or 0)) -- inferred equivalent call
			setText(child(v41, "Pts", "Label"), tostring(data2.pts or 0)) -- inferred equivalent call
		end, function()
			data.render()
		end)
		show(v15, #v40 == 0) -- inferred equivalent call
	end

	local function mineLine(p, p2: string)
		if not data.club() then
			return "JOIN A CLUB TO PLAY IN THE WEEKEND LEAGUE"
		end

		local mine = p.mine

		if p2 == "soon" then
			return "NO SIGN-UP: YOUR CLUB IS IN FROM ITS FIRST CLUB MATCH"
		end

		if type(mine) == "table" and (tonumber(mine.p) or 0) ~= 0 then
			local v40

			if mine.rank then
				v40 = string.format("#%d", mine.rank)
			else
				v40 = "OUTSIDE THE TOP " .. WeekendLeague.SHOWN
			end

			if p2 == "final" then
				return string.format("YOUR CLUB FINISHED %s WITH %d PTS", v40, mine.pts or 0)
			end

			if mine.state == "run" then
				return string.format("YOUR CLUB: %s, %d PTS, ALL WON, PLAYING ON", v40, mine.pts or 0)
			end

			return string.format(
				"YOUR CLUB: %s, %d PTS, %d OF %d PLAYED",
				v40,
				mine.pts or 0,
				mine.p or 0,
				tonumber(p.matches) or WeekendLeague.MATCHES
			)
		elseif p2 == "live" then
			return "YOUR CLUB HASN'T PLAYED A LEAGUE MATCH YET"
		else
			return "YOUR CLUB DIDN'T PLAY THIS WEEKEND"
		end
	end

	local function paintTags(p, p2: string?)
		local mine

		if p then
			mine = p.mine
		end

		local v40

		if type(mine) == "table" then
			v40 = (tonumber(mine.p) or 0) > 0
		else
			v40 = false
		end

		show(v18, p ~= nil and v40 and p2 ~= "soon") -- inferred equivalent call

		if v40 then
			local v43 = child(v18, "Label")
			local v44

			if mine.rank then
				v44 = string.format("#%d IN WEEKEND LEAGUE, %d PTS", mine.rank, mine.pts or 0)
			else
				v44 = string.format("WEEKEND LEAGUE, %d PTS", mine.pts or 0)
			end

			setText(v43, v44) -- inferred equivalent call
		end

		show(v19, p ~= nil and p2 == "live" and (type(mine) ~= "table" or mine.state ~= "done")) -- inferred equivalent call
	end

	local function tick(): boolean
		if not data.isOpen() or data.page() ~= "Home" then
			return false
		end

		local v40 = v26

		if type(v40) ~= "table" then
			return true
		end

		local v41 = nowTime() -- inferred equivalent call
		local v42 = phaseOf(v40, v41) -- inferred equivalent call

		if
			(v42 ~= v40.phase or v42 == "final" and v40.nextStarts and v40.nextStarts <= v41)
			and os.clock() - v27 > WeekendLeague2.RETRY
		then
			loadView(true) -- inferred equivalent call
		end

		local flag2, flag3

		if
			v40.starts - WeekendLeague2.SHOW_BEFORE <= v41
			and v41 < math.max(v40.ends + WeekendLeague2.SHOW_AFTER, v40.finalAt)
		then
			flag2 = true
			flag3 = false
		else
			local nextStarts = tonumber(v40.nextStarts)
			flag2 = false

			if v40.ends <= v41 and nextStarts ~= nil then
				flag3 = nextStarts - WeekendLeague2.SHOW_BEFORE <= v41
			else
				flag3 = false
			end
		end

		local v43

		if flag2 then
			v43 = phaseOf(v40, v41) -- inferred equivalent call
		elseif flag3 then
			v40 = upcoming(v40)
			v43 = phaseOf(v40, v41) -- inferred equivalent call
		else
			v40 = nil
		end

		if (v40 or false) == v30 and v43 == v31 then
			if v40 and v43 and v29 == "league" then
				paintTimer(v40, v43, v41)
			end
		else
			data.render()
		end

		if v22 and v43 == "live" then
			v22.BackgroundTransparency = math.floor(os.clock() / 0.6) % 2 == 0 and 0 or 0.6
		end

		return true
	end

	local function startTicking() -- 1 equivalent call inferred from this helper
		if flag then
			return
		end

		flag = true
		task.spawn(function()
			while tick() do
				task.wait(WeekendLeague2.TICK)
			end

			flag = false
		end)
	end

	local function plainBoard()
		show(v4, false) -- inferred equivalent call
		show(v5, false) -- inferred equivalent call
		show(v6, true) -- inferred equivalent call
		show(v7, true) -- inferred equivalent call
		show(v8, true) -- inferred equivalent call
		show(v9, true) -- inferred equivalent call
	end

	local function render()
		if data.page() ~= "Home" then
			return
		end

		if data.isOpen() then
			loadView(false)
			startTicking() -- inferred equivalent call
		end

		local from = v26
		local v41 = nowTime() -- inferred equivalent call
		local v42, v43

		if type(from) == "table" then
			local flag2, flag3

			if
				from.starts - WeekendLeague2.SHOW_BEFORE <= v41
				and v41 < math.max(from.ends + WeekendLeague2.SHOW_AFTER, from.finalAt)
			then
				flag2 = true
				flag3 = false
			else
				local nextStarts = tonumber(from.nextStarts)
				flag2 = false

				if from.ends <= v41 and nextStarts ~= nil then
					if nextStarts - WeekendLeague2.SHOW_BEFORE <= v41 then
						flag3 = true
					else
						flag3 = false
					end
				else
					flag3 = false
				end
			end

			if flag2 then
				if v41 < from.starts then
					v42 = from
					v43 = "soon"
				elseif v41 < from.ends then
					v42 = from
					v43 = "live"
				elseif v41 < from.finalAt then
					v42 = from
					v43 = "closing"
				else
					v42 = from
					v43 = "final"
				end
			elseif flag3 then
				v42 = upcoming(from)
				v43 = phaseOf(v42, v41) -- inferred equivalent call
			end
		end

		if v42 and not v30 then
			v29 = "league"
		end

		v30 = v42 or false
		v31 = v43
		local v44 = v42 ~= nil

		if from == nil then
			local v45 = WeekendLeague.schedule(v2, v41)
			local v46

			if
				v45.starts - WeekendLeague2.SHOW_BEFORE <= v41
				and v41 < math.max(v45.ends + WeekendLeague2.SHOW_AFTER, v45.finalAt)
			then
				v46 = true
				v44 = false
			else
				local nextStarts = tonumber(v45.nextStarts)
				v46 = false

				if v45.ends <= v41 and nextStarts ~= nil then
					v44 = nextStarts - WeekendLeague2.SHOW_BEFORE <= v41
				else
					v44 = false
				end
			end

			if v46 or v44 then
				v44 = workspace:GetAttribute(WeekendLeague.ATTR) == true
			end
		end

		v4:SetAttribute("LeagueNear", v44)
		local v46

		if from ~= nil then
			v46 = v43 == "live"
		end

		v4:SetAttribute("LeagueLive", v46)
		local leagueTabWanted = v4:GetAttribute("LeagueTabWanted")

		if leagueTabWanted == "league" or leagueTabWanted == "all" then
			v4:SetAttribute("LeagueTabWanted", nil)
			v29 = leagueTabWanted
		end

		if v44 then
			show(v4, true) -- inferred equivalent call
			show(v6, false) -- inferred equivalent call
			paintTabs(v43)
			local visible = v29 == "all"
			show(v7, visible) -- inferred equivalent call
			show(v8, visible) -- inferred equivalent call
			show(v9, visible) -- inferred equivalent call

			if not visible then
				show(v10, false) -- inferred equivalent call
			end

			show(v5, not visible) -- inferred equivalent call
			paintTags(v42, v43)

			if not visible then
				show(v11, true) -- inferred equivalent call
				show(v12, v42 ~= nil) -- inferred equivalent call

				if v42 and v43 then
					paintAd(v42, v43, v41)
					paintRows(v42)
					show(v14, true) -- inferred equivalent call
					setText(child(v14, "Label"), mineLine(v42, v43)) -- inferred equivalent call
				else
					show(v14, false) -- inferred equivalent call
					show(v15, false) -- inferred equivalent call
					setText(child(v11, "Title"), "WEEKEND LEAGUE") -- inferred equivalent call
					show(button, false) -- inferred equivalent call
					show(v23, false) -- inferred equivalent call
				end
			end
		else
			plainBoard()
			show(v18, false) -- inferred equivalent call
			show(v19, false) -- inferred equivalent call
		end
	end

	for k, button2 in v20 do
		if button2 and button2:IsA("GuiButton") then
			bindScale(button2, function()
				if v29 ~= k then
					v29 = k
					data.render()
				end
			end)
		end
	end

	if button and button:IsA("GuiButton") then
		bindScale(button, function()
			local v40 = v26
			local event

			if type(v40) == "table" and type(v40.event) == "string" then
				event = v40.event
			else
				event = nil
			end

			if not event or v32[event] == "asking" then
				return
			end

			v32[event] = "asking"
			task.spawn(function()
				local success, result = pcall(function()
					return SocialService:PromptRsvpToEventAsync(event)
				end)

				if success then
					v32[event] = result == Enum.RsvpStatus.Going and "going" or "not"
				else
					warn("[WeekendLeague] event sign-up: " .. tostring(result))
					v32[event] = "not"
				end

				data.render()
			end)
		end)
	end

	local function fillHelp()
		local v40

		if type(v26) == "table" then
			v40 = v26
		end

		local v41 = child(v25, "Left")
		local v42 = child(v25, "Right")
		local v43

		if v40 then
			v43 = tonumber(v40.starts)
		end

		local v44

		if v40 then
			v44 = tonumber(v40.ends)
		end

		if v40 and v40.phase == "final" and v40.nextStarts then
			local v45 = (v44 or 0) - (v43 or 0)
			v43 = tonumber(v40.nextStarts)

			if v43 then
				v44 = v43 + v45
			else
				v44 = nil
			end
		end

		local v45 = child(v41, "WhenTimes")
		show(v45, v43 ~= nil and v44 ~= nil) -- inferred equivalent call

		if v43 and v44 then
			setText(v45, localTime(v43) .. " - " .. localTime(v44)) -- inferred equivalent call
		end

		local matches

		if v40 then
			matches = tonumber(v40.matches) or WeekendLeague.MATCHES
		else
			matches = WeekendLeague.MATCHES
		end

		setText( -- inferred equivalent call
			child(v41, "WhenText"),
			string.format("Every weekend, Friday to Sunday. Each club has %d league matches.", matches)
		)

		setText( -- inferred equivalent call
			child(v41, "RunText"),
			string.format("Only a club that wins all %d plays on, until it draws or loses.", matches)
		)
		local tiers

		if v40 and type(v40.tiers) == "table" then
			tiers = v40.tiers
		else
			tiers = WeekendLeague.TIERS
		end

		local v47

		if v40 then
			v47 = tonumber(v40.kitTop) or 0
		else
			v47 = WeekendLeague.KIT_TOP
		end

		local v48

		if v40 then
			v48 = tonumber(v40.emoteTop) or 0
		else
			v48 = WeekendLeague.EMOTE_TOP
		end

		for i = 1, 4 do
			local v49 = child(v42, "Row" .. i)
			local tier = tiers[i]
			show(v49, tier ~= nil) -- inferred equivalent call

			if not (v49 and tier) then
				continue
			end

			local v50, v51 = tierSpan(tiers, i) -- inferred equivalent call
			setText(child(v49, "Chip", "Label"), spanText(v50, v51)) -- inferred equivalent call
			local v52

			if v50 <= v47 and v50 <= v48 then
				v52 = "KIT + TROPHY EMOTE"
			elseif v50 <= v47 then
				v52 = "CHAMPIONS KIT"
			else
				v52 = if v50 <= v48 then "TROPHY EMOTE" else "COINS"
			end

			setText(child(v49, "Items"), v52) -- inferred equivalent call
			setText( -- inferred equivalent call
				child(v49, "Bank"),
				string.format("+%s TO THE CLUB BANK", WeekendLeague.comma(tonumber(tier.bank) or 0))
			)
			setText(child(v49, "Coins"), WeekendLeague.comma(tonumber(tier.player) or 0)) -- inferred equivalent call
		end
	end

	local function shutHelp() -- 3 equivalent calls inferred from this helper
		show(leagueHelp, false) -- inferred equivalent call
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(leagueHelp) then
			GuiService.SelectedObject = nil
		end
	end
	local function openHelp()
		fillHelp()
		show(leagueHelp, true) -- inferred equivalent call
		popIn(v25)

		if usingGamepad() then -- inferred equivalent call
			GuiService.SelectedObject = child(v25, "Head", "Close")
		end

		task.spawn(function()
			while leagueHelp.Visible do
				task.wait(0.25)

				if not data.isOpen() then
					shutHelp() -- inferred equivalent call
				end
			end
		end)
	end

	if v24 then
		data.bind(v24, openHelp)
	end

	data.bind(child(v25, "Head", "Close"), shutHelp)

	if leagueHelp:IsA("GuiObject") then
		leagueHelp.InputBegan:Connect(function(input)
			local v40 = (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
				and v25

			if v40 then
				local absolutePosition = v40.AbsolutePosition
				local absoluteSize = v40.AbsoluteSize
				local x = input.Position.X
				local y = input.Position.Y

				if
					x < absolutePosition.X
					or y < absolutePosition.Y
					or absolutePosition.X + absoluteSize.X < x
					or absolutePosition.Y + absoluteSize.Y < y
				then
					shutHelp() -- inferred equivalent call
				end
			end
		end)
	end

	UserInputService.InputBegan:Connect(function(input)
		if
			input.KeyCode == Enum.KeyCode.ButtonB
			and leagueHelp.Visible
			and not (leagueReward and leagueReward.Visible)
		then
			shutHelp() -- inferred equivalent call
		end
	end)

	return render
end

local v3 = {}
local flag = false

local function startRewards(gameUI)
	local leagueReward = gameUI:FindFirstChild("LeagueReward")
	local v4 = child(leagueReward, "Card")

	if not (leagueReward and leagueReward:IsA("GuiObject") and v4) then
		return
	end

	local v5 = child(v4, "Rewards")
	local v6 = { 0.25, 0.44, 0.63, 0.82 }
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")

	local function paintTeam(instance, color7: Color3, n: string)
		local fill = instance and instance:FindFirstChild("Fill")
		local uiGradient = fill and fill:FindFirstChildOfClass("UIGradient")

		if uiGradient then
			uiGradient.Color = ColorSequence.new(color7, color7:Lerp(color6, 0.5))
		end

		local name = instance and instance:FindFirstChild("Name")

		if name and name:IsA("TextLabel") then
			name.Text = string.upper(n)
			local textColor

			if Clubs.isLight(color7:Lerp(color6, 0.25)) then
				textColor = color
			else
				textColor = color2
			end

			name.TextColor3 = textColor
		end
	end

	local function fill(data)
		local rank = tonumber(data.rank) or 0
		setText(child(v4, "Head", "Title"), string.format("WEEKEND LEAGUE #%d RESULTS", tonumber(data.no) or 1)) -- inferred equivalent call
		setText(child(v4, "Left", "Place"), WeekendLeague.ordinal(rank)) -- inferred equivalent call
		setText(child(v4, "Headline"), rank == 1 and "YOUR CLUB WON" or string.format("YOUR CLUB FINISHED #%d", rank)) -- inferred equivalent call
		paintTeam(child(v4, "Team"), Clubs.color(data.c), tostring(data.n or "CLUB"))

		if crests then
			pcall(function()
				crests.row(child(v4, "Team"), { id = data.id, color = data.c, cr = data.cr }, 0, "popup")
			end)
		end

		setText( -- inferred equivalent call
			child(v4, "Line"),
			string.format(
				"%d PTS, W %d, D %d, L %d",
				tonumber(data.pts) or 0,
				tonumber(data.w) or 0,
				tonumber(data.d) or 0,
				tonumber(data.l) or 0
			)
		)
		local count = 0

		for _, v7 in {
			{
				name = "Coins",
				on = (tonumber(data.coins) or 0) > 0,
				value = "+" .. WeekendLeague.comma(tonumber(data.coins) or 0)
			},
			{
				name = "Bank",
				on = (tonumber(data.bank) or 0) > 0,
				value = "+" .. WeekendLeague.comma(tonumber(data.bank) or 0)
			},
			{
				name = "Emote",
				on = data.emote == true
			},
			{
				name = "Kit",
				on = data.kit == true
			}
		} do
			local v8 = child(v5, v7.name)
			show(v8, v7.on) -- inferred equivalent call

			if not (v8 and v7.on) then
				continue
			end

			count += 1
			v8.Position = UDim2.fromScale(v8.Position.X.Scale, v6[count])

			if v7.value then
				setText(child(v8, "Value"), v7.value) -- inferred equivalent call
			end
		end
	end

	local function shut() -- 1 equivalent call inferred from this helper
		leagueReward.Visible = false
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(leagueReward) then
			GuiService.SelectedObject = nil
		end
	end

	local function v7(): boolean
		return true
	end

	local lobby = script.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.isIn) == "function" then
			v7 = result.isIn
		end
	end

	local function showNext() -- 1 equivalent call inferred from this helper
		if flag then
			return
		end

		flag = true
		task.spawn(function()
			while #v3 > 0 do
				while
					playerGui:FindFirstChild("PracticeLoading")
					or LocalPlayer:GetAttribute("InTutorial")
					or not (LocalPlayer.Character and v7())
				do
					task.wait(0.5)
				end

				task.wait(WeekendLeague2.REWARD_AFTER)
				fill(table.remove(v3, 1))
				leagueReward.Visible = true
				popIn(v4)

				if usingGamepad() then -- inferred equivalent call
					GuiService.SelectedObject = child(v4, "Ok")
				end

				while leagueReward.Visible do
					task.wait(0.2)
				end
			end

			flag = false
		end)
	end

	Button.bind(child(v4, "Ok"), { onActivated = shut })
	local button = child(v4, "Head", "Close")

	if button and button:IsA("GuiButton") then
		Button.bind(button, { onActivated = shut })
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and leagueReward.Visible then
			shut() -- inferred equivalent call
		end
	end)
	task.spawn(function()
		for _ = 1, 12 do
			if pcall(function()
				Net:Connect(WeekendLeague.REWARD, function(p)
					if type(p) == "table" then
						table.insert(v3, p)
						showNext() -- inferred equivalent call
					end
				end)
			end) then
				break
			end

			task.wait(1)
		end
	end)
end

local v4 = {}

local function setProp(instance, p: string, p2)
	if not instance then
		return
	end

	local v5 = v4[instance]

	if not v5 then
		v5 = {}
		v4[instance] = v5
		instance.Destroying:Once(function()
			v4[instance] = nil
		end)
	end

	if v5[p] == nil then
		v5[p] = instance[p]
	end

	instance[p] = p2
end

local function restore(ancestor)
	for k, v5 in v4 do
		if not (k == ancestor or k:IsDescendantOf(ancestor)) then
			continue
		end

		for k2, v6 in v5 do
			if string.sub(k2, 1, 1) == "@" then
				local v7 = string.sub(k2, 2)

				if v6 == false then
					v6 = nil
				end

				k:SetAttribute(v7, v6)
			else
				k[k2] = v6
			end
		end

		v4[k] = nil
	end
end

local function darkBox(instance, list, color7: Color3)
	if not instance then
		return
	end

	setProp(instance, "BackgroundColor3", b.rim)
	local fill = instance:FindFirstChild("Fill")

	if fill then
		setProp(fill, "BackgroundColor3", color6)
		local uiGradient = fill:FindFirstChildOfClass("UIGradient")

		if uiGradient then
			setProp(uiGradient, "Color", ColorSequence.new(list[1], list[2]))
		end
	end

	setProp(instance:FindFirstChild("Label"), "TextColor3", color7)
end

local function leagueStrip(board, flag2: boolean)
	local clock = board:FindFirstChild("Clock")

	if not (clock and clock:IsA("GuiObject")) then
		return
	end

	local leagueStrip2 = clock:FindFirstChild("LeagueStrip")

	if flag2 then
		if leagueStrip2 then
			return
		end

		local fill = clock:FindFirstChild("Fill")
		local label = clock:FindFirstChild("Label")
		local stoppage = board:FindFirstChild("Stoppage")
		local fill2 = stoppage and stoppage:FindFirstChild("Fill")
		local label2 = stoppage and stoppage:FindFirstChild("Label")
		local zIndex = clock.ZIndex

		local leagueStrip3 = Instance.new("Frame")
		leagueStrip3.Name = "LeagueStrip"
		leagueStrip3.Archivable = false
		leagueStrip3.BorderSizePixel = 0
		leagueStrip3.BackgroundColor3 = b.extraRim
		leagueStrip3.Position = UDim2.fromScale(0, 27 / 31)
		leagueStrip3.Size = UDim2.fromScale(1, 18 / 31)
		leagueStrip3.ZIndex = zIndex + 2

		local leagueFill = Instance.new("Frame")
		leagueFill.Name = "LeagueFill"
		leagueFill.BorderSizePixel = 0
		leagueFill.BackgroundColor3 = b.extra
		local v5

		if fill and fill:IsA("GuiObject") then
			v5 = fill.Position.X
		else
			v5 = UDim.new(0, 4)
		end

		local v6

		if fill and fill:IsA("GuiObject") then
			v6 = fill.Size.X
		else
			v6 = UDim.new(1, -8)
		end

		leagueFill.Position = UDim2.new(v5, UDim.new(1 / 6, 0))
		leagueFill.Size = UDim2.new(v6, UDim.new(2 / 3, 0))
		leagueFill.ZIndex = zIndex + 3
		local uiGradient = fill2 and fill2:FindFirstChildOfClass("UIGradient")

		if uiGradient then
			local clone = uiGradient:Clone()
			clone.Parent = leagueFill
		end

		leagueFill.Parent = leagueStrip3

		local leagueText = Instance.new("TextLabel")
		leagueText.Name = "LeagueText"
		leagueText.BackgroundTransparency = 1
		leagueText.AnchorPoint = Vector2.new(0.5, 0.5)
		leagueText.Position = UDim2.fromScale(0.5, 0.5)
		leagueText.Size = UDim2.fromScale(0.94, 0.92)
		leagueText.ZIndex = zIndex + 4

		if label and label:IsA("TextLabel") then
			leagueText.FontFace = label.FontFace
		else
			leagueText.FontFace = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
		end

		leagueText.TextScaled = true
		local textColor

		if label2 and label2:IsA("TextLabel") then
			textColor = label2.TextColor3
		else
			textColor = b.rim
		end

		leagueText.TextColor3 = textColor
		leagueText.Text = "WEEKEND LEAGUE"
		leagueText.Parent = leagueFill

		leagueStrip3.Parent = clock
	elseif leagueStrip2 then
		leagueStrip2:Destroy()
	end
end

local function themeScoreboard(child2, flag2: boolean)
	local board = child2:FindFirstChild("Board")

	if not board then
		return
	end

	leagueStrip(board, flag2)

	if not flag2 then
		restore(board)
		return
	end

	for _, childName in { "Blue", "Red" } do
		setProp(board:FindFirstChild(childName), "BackgroundColor3", b.rim)
	end

	darkBox(board:FindFirstChild("BlueScore"), b.box, b.score)
	darkBox(board:FindFirstChild("RedScore"), b.box, b.score)
	darkBox(board:FindFirstChild("Clock"), b.clockBox, b.clock)
	local stoppage = board:FindFirstChild("Stoppage")

	if stoppage then
		setProp(stoppage, "BackgroundColor3", b.extraRim)
		setProp(stoppage:FindFirstChild("Fill"), "BackgroundColor3", b.extra)
	end
end

local function themeGoalPopup(goalPopup, flag2: boolean)
	if not flag2 then
		restore(goalPopup)
		return
	end

	setProp(goalPopup, "BackgroundColor3", b.card)
	setProp(goalPopup:FindFirstChild("Card"), "BackgroundColor3", b.card)
	setProp(goalPopup:FindFirstChild("Head"), "BackgroundColor3", b.head)
	setProp(goalPopup:FindFirstChild("Header"), "BackgroundColor3", b.header)
	setProp(child(goalPopup, "Title", "Label"), "TextColor3", b.goal)
	setProp(goalPopup:FindFirstChild("Scorer"), "TextColor3", b.scorer)
	local assist = goalPopup:FindFirstChild("Assist")

	if assist then
		setProp(assist, "TextColor3", b.assist)
		local v5 = v4[assist]

		if v5 and v5["@NameColor"] == nil then
			v5["@NameColor"] = assist:GetAttribute("NameColor") or false
		end

		assist:SetAttribute("NameColor", b.assistName)
	end

	setProp(goalPopup:FindFirstChild("Minute"), "BackgroundColor3", b.minute)
end

local function startMatch(gameUI)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local goalPopup = gameUI:FindFirstChild("GoalPopup")
	local function leagueOn(): boolean -- 3 equivalent calls inferred from this helper
		return workspace:GetAttribute(WeekendLeague.ATTR) == true
	end

	local function apply()
		local v5 = leagueOn() -- inferred equivalent call

		for _, child2 in playerGui:GetChildren() do
			if child2.Name == "Scoreboard" then
				themeScoreboard(child2, v5)
			end
		end

		if goalPopup then
			themeGoalPopup(goalPopup, v5)
		end
	end
	apply()
	workspace:GetAttributeChangedSignal(WeekendLeague.ATTR):Connect(apply)
	playerGui.ChildAdded:Connect(function(child2)
		if child2.Name == "Scoreboard" then
			task.defer(function()
				themeScoreboard(child2, leagueOn()) -- inferred equivalent call
			end)
		end
	end)

	if goalPopup then
		goalPopup.ChildAdded:Connect(function(child2)
			if child2.Name == "Card" and leagueOn() then -- inferred equivalent call
				task.defer(function()
					setProp(child2, "BackgroundColor3", b.card)

					local v5 = v4[goalPopup]
					local v6 = v4[child2]

					if v5 and v6 and v5.BackgroundColor3 then
						v6.BackgroundColor3 = v5.BackgroundColor3
					end
				end)
			end
		end)
	end

	for _, v5 in { "Blue", "Red" } do
		local v6 = WeekendLeague.RESULT[v5]
		workspace:GetAttributeChangedSignal(v6):Connect(function()
			local attribute = workspace:GetAttribute(v6)
			local character = LocalPlayer.Character

			if type(attribute) ~= "string" or not character or character:GetAttribute("Team") ~= v5 then
				return
			end

			if workspace:GetAttribute("ClubDivisions") == true and script.Parent:FindFirstChild("ClubDivisions") then
				return
			end

			local v7, v8, v9 = string.match(attribute, "^(%d+)|(%d+)|(%d+)|")

			if not v7 then
				return
			end

			local v10 = tonumber(v7) or 0
			local v11 = tonumber(v8) or 0
			local v12 = tonumber(v9) or 0
			local v13

			if v12 == 1 then
				if v10 == 0 then
					v13 = string.format("NO WEEKEND LEAGUE POINTS, %d PTS FROM 1 MATCH", v11)
				elseif v10 == 1 then
					v13 = string.format("+1 WEEKEND LEAGUE POINT, %d PTS FROM 1 MATCH", v11)
				else
					v13 = string.format("+%d WEEKEND LEAGUE POINTS, %d PTS FROM 1 MATCH", v10, v11)
				end
			elseif v10 == 0 then
				v13 = string.format("NO WEEKEND LEAGUE POINTS, %d PTS FROM %d MATCHES", v11, v12)
			elseif v10 == 1 then
				v13 = string.format("+1 WEEKEND LEAGUE POINT, %d PTS FROM %d MATCHES", v11, v12)
			else
				v13 = string.format("+%d WEEKEND LEAGUE POINTS, %d PTS FROM %d MATCHES", v10, v11, v12)
			end

			task.delay(WeekendLeague2.RESULT_AFTER, function()
				Alert.show(v13, WeekendLeague2.RESULT_SHOW)
			end)
		end)
	end
end

function WeekendLeague2.OnStart()
	task.spawn(function()
		local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI", 30)

		if not gameUI then
			return
		end

		if not game:IsLoaded() then
			game.Loaded:Wait()
		end

		if Clubs.isMatch() then
			startMatch(gameUI)
			return
		end

		startRewards(gameUI)
		local v5 = false
		workspace:GetAttributeChangedSignal(Clubs.MATCH):Connect(function()
			if Clubs.isMatch() and not v5 then
				v5 = true
				startMatch(gameUI)
			end
		end)
	end)
end

function WeekendLeague2.stats()
	local count = 0

	for _ in v4 do
		count += 1
	end

	return {
		themed = count,
		queued = #v3
	}
end

return WeekendLeague2