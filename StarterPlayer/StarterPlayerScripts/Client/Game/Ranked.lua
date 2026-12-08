local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Ranked = require((Shared:WaitForChild("Game"):WaitForChild("Ranked")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local Ranked2 = {}

Color3.fromHex("171512")
local color = Color3.fromHex("fff9eb")
local color2 = Color3.fromHex("2bffac")
local color3 = Color3.fromHex("1d2a1f")
local color4 = Color3.fromHex("ff8f84")
local color5 = Color3.fromHex("6b675e")

local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local color6 = Color3.fromHex("c9c2b2")

local v = { [1] = true, [4] = true, [5] = true }

local set = { [game.PlaceId] = true }

local testPlace = Shared:WaitForChild("Game"):FindFirstChild("TestPlace")
local result

if testPlace and testPlace:IsA("ModuleScript") then
	local success
	success, result = pcall(require, testPlace)

	if not success or type(result) ~= "table" then
		result = nil
	end
end

for _, v2 in { 106931373443671, 76989843787467, 134415766792804 } do
	set[v2] = true

	if not (result and type(result.place) == "function") then
		continue
	end

	local success, result2 = pcall(result.place, v2)

	if success and type(result2) == "number" then
		set[result2] = true
	end
end

local v2 = nil
task.spawn(function()
	local success, result2 = pcall(function()
		local LocalizationService = game:GetService("LocalizationService")
		return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
	end)

	if success then
		v2 = result2
	end
end)
local function rankColumnText(label) -- 1 equivalent call inferred from this helper
	local v3 = v2

	if not v3 then
		return "RANK"
	end

	local success, result2 = pcall(function()
		return v3:Translate(label, "RANK (RANKED TIER)")
	end)

	if success and type(result2) == "string" and result2 ~= "" and result2 ~= "RANK (RANKED TIER)" then
		return result2
	end

	return "RANK"
end

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("f4fdff")),
	ColorSequenceKeypoint.new(0.3, Color3.fromHex("bdeffa")),
	ColorSequenceKeypoint.new(0.52, Color3.fromHex("6cc8e6")),
	ColorSequenceKeypoint.new(0.7, Color3.fromHex("b6ecf7")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("3b8fb0"))
})

local v3 = {
	{
		art = "bronze",
		num = Color3.fromHex("4a2412"),
		name = Color3.fromHex("e9a77c"),
		level = { 0.508, 0.47, 0.72 }
	},
	{
		art = "silver",
		num = Color3.fromHex("2f3740"),
		name = Color3.fromHex("d9dfe6"),
		level = { 0.513, 0.44, 0.66 }
	},
	{
		art = "gold",
		num = Color3.fromHex("7a5110"),
		name = Color3.fromHex("f6d36c"),
		level = { 0.573, 0.42, 0.62 }
	},
	{
		art = "gold",
		num = Color3.fromHex("0e3b52"),
		name = Color3.fromHex("8fe3f7"),
		look = {
			key = "diamond",
			metal = colorSequence,
			rim = Color3.fromHex("1d5a73"),
			line = Color3.fromHex("e6fbff")
		},
		level = { 0.573, 0.42, 0.62 }
	},
	{
		art = "top",
		num = Color3.fromHex("f2c95c"),
		name = Color3.fromHex("f2c95c"),
		level = { 0.605, 0.35, 0.5 }
	}
}

local function child(instance, ...)
	for _, childName in { ... } do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(guiObject, text: string) -- 54 equivalent calls inferred from this helper
	if guiObject and (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) and guiObject.Text ~= text then
		guiObject.Text = text
	end
end

local function show(guiObject, visible: boolean) -- 42 equivalent calls inferred from this helper
	if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible ~= visible then
		guiObject.Visible = visible
	end
end

local function queueText(p) -- 2 equivalent calls inferred from this helper
	if not p then
		return nil
	end

	if p.more then
		return string.format("%d+ PLAYERS IN QUEUE", p.n)
	end

	if p.n == 1 then
		return "1 PLAYER IN QUEUE"
	end

	return (string.format("%d PLAYERS IN QUEUE", p.n))
end

local function plural(p: number, formatString: string, p2: string)
	if p ~= 1 then
		formatString = p2
	end

	return string.format(formatString, p)
end

local function usingGamepad(): boolean
	local success, result2 = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and result2 then
		return result2 == Enum.PreferredInput.Gamepad
	end

	return string.find(UserInputService:GetLastInputType().Name, "Gamepad") ~= nil
end

local function clock(p: number) -- 2 equivalent calls inferred from this helper
	local v4 = math.max(0, (math.floor(p)))
	return string.format("%d:%02d", v4 // 60, v4 % 60)
end

local v4 = nil
local function crestArt() -- 1 equivalent call inferred from this helper
	if v4 ~= nil then
		return v4 or nil
	end

	local clubDivisions = script.Parent:FindFirstChild("ClubDivisions")
	local success, result2 = pcall(require, clubDivisions)

	if not success or type(result2) ~= "table" or type(result2.dressCrest) ~= "function" then
		result2 = false
	end

	v4 = result2

	return v4 or nil
end

local function paintCrest(guiObject, p: number)
	if not (guiObject and guiObject:IsA("GuiObject")) then
		return
	end

	local tier, v5 = Ranked.tierOf(p)
	local v6 = v3[tier] or v3[1]
	local v7 = crestArt() -- inferred equivalent call

	if v7 then
		pcall(v7.dressCrest, guiObject, v6.art, v6.look)
	end

	local num = guiObject:FindFirstChild("Num") or guiObject:FindFirstChild("Level")

	if num and num:IsA("TextLabel") then
		num.Text = not (v5 > 0) and "" or tostring(v5)
		num.TextColor3 = v6.num
		num.AutoLocalize = false

		if num.Name == "Level" then
			local level = v6.level
			num.AnchorPoint = Vector2.new(0.5, 0.5)
			num.Position = UDim2.fromScale(0.5, level[1])
			num.Size = UDim2.fromScale(level[3], level[2])
		end
	end
end

local function nameColor(p: number) -- 4 equivalent calls inferred from this helper
	return (v3[Ranked.tierOf(p)] or v3[1]).name
end

function Ranked2.OnStart()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI = playerGui:WaitForChild("GameUI")
	local ranked = gameUI:WaitForChild("Ranked", 30)

	if not ranked then
		warn("[Ranked] no GameUI.Ranked: the Ranked window can't open")
		return
	end

	local pop2 = child(ranked, "Content")
	local v5 = Window.new(ranked, { startOpen = false, pop = pop2 })
	local v6 = child(pop2, "Header")
	local v7 = child(pop2, "Pages", "Rank", "Fill")
	local v8 = child(pop2, "Pages", "Play")
	local parent = child(v7, "Board")
	local v9 = child(parent, "Row")

	local v10 = child(v8, "Party", "Fill")

	local selectedObject2 = child(v8, "Find")
	local v11 = child(selectedObject2, "Content", "Label")
	local v12

	if v11 then
		v12 = v11.Size
	else
		v12 = UDim2.new()
	end

	local v13 = child(v8, "Locked")
	local v14 = child(pop2, "Shade")
	local v15 = child(pop2, "InviteList")
	local parent2 = child(v15, "Fill", "List")
	local v16 = child(parent2, "Row")
	local rankedInvite = gameUI:WaitForChild("RankedInvite", 10)
	local rankedResult = gameUI:WaitForChild("RankedResult", 10)
	local rankedStrip = gameUI:WaitForChild("RankedStrip", 10)
	local clubMatch = gameUI:FindFirstChild("ClubMatch")
	local position2

	if rankedStrip then
		position2 = rankedStrip.Position
	else
		position2 = UDim2.new()
	end

	local v17 = child(gameUI, "PlayMenu", "Content", "Tiles", "Right", "Ranked")

	local v18 = child(v6, "Back")
	local v19 = child(v6, "Season")
	local v20 = child(v19, "Help")
	local rankedHelp = gameUI:FindFirstChild("RankedHelp")
	local v21 = child(rankedHelp, "Card")
	local rankedReward = gameUI:WaitForChild("RankedReward", 10)

	for _, v22 in { rankedInvite, rankedResult, rankedStrip, rankedHelp, rankedReward } do
		show(v22, false) -- inferred equivalent call
	end

	local v22 = nil
	local v23 = 0
	local v24 = {}
	local lastTime = -1e999
	local flag = false
	local flag2 = false
	local v25 = false
	local v26 = false
	local v27 = {}

	local v28 = {}
	local v29 = {}
	local v30 = false

	local function ask(p: string, ...)
		local v31 = table.pack(...)
		local success, result2, v32 = pcall(function()
			return Net:Invoke(Ranked.ASK, p, table.unpack(v31, 1, v31.n))
		end)

		if success then
			return result2 == true, v32
		end

		return false, "Ranked isn't answering right now. Try again in a moment."
	end

	local function fn() end

	local function fn2() end
	local function fn3() end

	local function setState(p) -- 9 equivalent calls inferred from this helper
		if type(p) == "table" then
			if (v22 and v22.search ~= nil) ~= (p.search ~= nil) then
				table.clear(v29)
			end

			v22 = p
			v23 = os.clock()
			fn()
			fn3()
		end
	end

	local function act(p: string, ...)
		if flag then
			return
		end

		flag = true
		local v31 = table.pack(...)
		task.spawn(function()
			local v32, v38 = ask(p, table.unpack(v31, 1, v31.n))
			flag = false

			if v32 then
				setState(v38) -- inferred equivalent call
			else
				Alert.show(type(v38) ~= "string" and "That didn't work." or v38)
			end
		end)
	end

	local function loadBoard(flag3: boolean?, renderBoard)
		if not flag3 and os.clock() - lastTime < 30 then
			return
		end

		lastTime = os.clock()
		task.spawn(function()
			local v31, v32 = ask("board")

			if not v31 then
				lastTime = -1e999
			end

			if v31 and type(v32) == "table" and type(v32.rows) == "table" then
				v24 = v32.rows
				fn()

				if renderBoard and flag2 then
					renderBoard()
				end
			end
		end)
	end

	local function on(): boolean -- 8 equivalent calls inferred from this helper
		return ReplicatedStorage:GetAttribute(Ranked.ON_ATTR) == true and type(v22) == "table" and v22.on == true
	end

	local function amLeader(): boolean -- 4 equivalent calls inferred from this helper
		return v22 ~= nil and v22.party ~= nil and v22.party.leader == LocalPlayer.UserId
	end

	local function renderTile()
		if not v17 then
			return
		end

		local v31 = if v22 then v22.r else Ranked.START
		paintCrest(child(v17, "Fill", "Crest"), v31)
		local v32 = child(v17, "Fill", "RankChip")
		setText(child(v32, "Label"), Ranked.name(v31)) -- inferred equivalent call
		local v38 = nameColor(v31) -- inferred equivalent call
		local v39 = child(v32, "Label")

		if v39 then
			v39.TextColor3 = v38
		end

		local uiStroke = v32 and v32:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Color = v38
		end

		local attribute = ReplicatedStorage:GetAttribute(Ranked.NEW_ATTR)
		show(child(v17, "Fill", "New"), type(attribute) == "number" and workspace:GetServerTimeNow() < attribute) -- inferred equivalent call
	end

	local function fitRows(guiObject, p: number)
		if not (guiObject and guiObject:IsA("GuiObject")) then
			return
		end

		local x = guiObject.AbsoluteSize.X
		local uiPadding = guiObject:FindFirstChildOfClass("UIPadding")
		local v31

		if guiObject:IsA("ScrollingFrame") then
			v31 = guiObject
		end

		local v32, v38

		if uiPadding then
			v32 = uiPadding.PaddingLeft.Offset + uiPadding.PaddingRight.Offset + x * (uiPadding.PaddingLeft.Scale + uiPadding.PaddingRight.Scale)
			v38 = uiPadding.PaddingTop.Offset + uiPadding.PaddingBottom.Offset
		else
			v32 = 8
			v38 = 0
		end

		local v39 = (not uiPadding or not v31 or v31.VerticalScrollBarInset == Enum.ScrollBarInset.None) and 0
			or v31.ScrollBarThickness

		local v40 = math.max(math.floor((x - v32 - v39) / p), 1)

		if v31 then
			x = v31.AbsoluteWindowSize.X
		end

		local v41 = x - v32
		local aspectRatio

		if uiPadding and v41 > 0 then
			aspectRatio = v41 / v40
		end

		local count = 0

		for _, frame in guiObject:GetChildren() do
			if not frame:IsA("Frame") then
				continue
			end

			local size

			if uiPadding then
				size = UDim2.new(1, 0, 0, v40)
			else
				size = UDim2.new(1, -8, 0, v40)
			end

			frame.Size = size
			local uiAspectRatioConstraint = frame:FindFirstChildOfClass("UIAspectRatioConstraint")

			if
				aspectRatio
				and uiAspectRatioConstraint
				and math.abs(uiAspectRatioConstraint.AspectRatio - aspectRatio) > 0.0001
			then
				uiAspectRatioConstraint.AspectRatio = aspectRatio
			end

			if frame.Visible then
				count += 1
			end
		end

		if v31 then
			local uiListLayout = guiObject:FindFirstChildOfClass("UIListLayout")
			local v43 = not uiListLayout and 0 or uiListLayout.Padding.Offset
			local v44 = count * v40 + math.max(count - 1, 0) * v43 + v38

			if v31.AutomaticCanvasSize ~= Enum.AutomaticSize.None then
				v31.AutomaticCanvasSize = Enum.AutomaticSize.None
			end

			if v31.CanvasSize ~= UDim2.fromOffset(0, v44) then
				v31.CanvasSize = UDim2.fromOffset(0, v44)
			end
		end
	end

	local function fn4(_: boolean?) end

	for _, v31 in {
		{ parent, 9 },
		{ parent2, 6 }
	} do
		local guiObject = v31[1]
		local v32 = v31[2]

		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			fitRows(guiObject, v32)
		end)

		if guiObject:IsA("ScrollingFrame") then
			guiObject:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
				fitRows(guiObject, v32)
			end)
		end
	end

	local function renderBoard()
		if not (parent and v9) then
			return
		end

		for _, guiObject in parent:GetChildren() do
			if guiObject:IsA("GuiObject") and guiObject ~= v9 then
				guiObject:Destroy()
			end
		end

		for k, v31 in v24 do
			local clone = v9:Clone()
			clone.Name = "R" .. k
			clone.LayoutOrder = k
			clone.Visible = true
			setText(child(clone, "Pos"), tostring(k)) -- inferred equivalent call
			local v32 = child(clone, "Head")

			if v32 then
				v32.Image = Ranked.headshot(tonumber(v31.u) or 0)
			end

			setText(child(clone, "PlayerName"), type(v31.name) ~= "string" and "" or v31.name) -- inferred equivalent call
			local v38 = child(clone, "RankText")
			setText(v38, Ranked.name(v31.r)) -- inferred equivalent call

			if v38 then
				v38.TextColor3 = nameColor(v31.r) -- inferred equivalent call
			end

			setText(child(clone, "Wins"), tostring(tonumber(v31.sw) or 0)) -- inferred equivalent call
			local me = clone:FindFirstChild("Me")

			if me and me:IsA("UIStroke") then
				me.Enabled = v31.u == LocalPlayer.UserId
			end

			v5:adopt(clone, v9)
			clone.Parent = parent
		end

		fitRows(parent, 9)
		show(child(v7, "BoardEmpty"), #v24 == 0) -- inferred equivalent call
		local label = child(v7, "Columns", "Rank")

		if label and label:IsA("TextLabel") then
			label.AutoLocalize = false
			label.Text = rankColumnText(label) -- inferred equivalent call
		end
	end

	local v31 = {}
	local function paintPosition(p: string, backgroundColor: Color3)
		local v32 = child(v10, p)
		local v38 = child(v32, "Fill")

		if not (v32 and v38) then
			return
		end

		local v39 = v31[p]

		if v39 and v39.color == backgroundColor then
			return
		end

		if v39 then
			v39.unbind()
		end

		v38.BackgroundColor3 = backgroundColor
		v31[p] = {
			color = backgroundColor,
			unbind = Button.bind(v32, {
				onActivated = function()
					if v22 and v22.pos ~= p then
						act("pos", p)
					end
				end
			})
		}
	end

	local function layOutSlots(partyCap: number)
		local v32 = child(v10, "Slots")

		for i = 1, Ranked.PARTY_MAX do
			local v38 = child(v32, "Slot" .. i)

			if not v38 then
				continue
			end

			v38.Visible = i <= partyCap
			v38.Size = UDim2.fromScale(5 / 44, 1)
			v38.Position = UDim2.fromScale(((i - 1) * 78 + 35) / 616, 0)
		end
	end

	local function renderWindow()
		if not v22 then
			return
		end

		local r = v22.r or Ranked.START

		local v32 = child(v6, "Season")
		setText(child(v32, "Chip", "Label"), string.format("SEASON %d", v22.season or 1)) -- inferred equivalent call
		local v38 = math.max(0, (tonumber(v22.seasonEnd) or 0) - workspace:GetServerTimeNow())
		local v39 = math.floor(v38 / 86400)
		local v40 = math.floor(v38 % 86400 / 3600)
		local v41 = child(v32, "Time")
		local v42

		if v39 > 0 then
			v42 = string.format("%dD %dH", v39, v40)
		else
			v42 = string.format("%dH %dM", v40, (math.floor(v38 % 3600 / 60)))
		end

		setText(v41, v42) -- inferred equivalent call
		paintCrest(child(v7, "Crest"), r)
		local v43 = child(v7, "RankName")
		setText(v43, Ranked.name(r)) -- inferred equivalent call

		if v43 then
			v43.TextColor3 = nameColor(r) -- inferred equivalent call
		end

		local w = v22.w or 0
		local n = v22.n or 0

		for i = 1, Ranked.RUN do
			local v44 = child(v7, "Pips", "Pip" .. i)

			if not v44 then
				continue
			end

			local backgroundColor

			if i <= w then
				backgroundColor = color2
			else
				backgroundColor = if i <= n then color4 else color3
			end

			v44.BackgroundColor3 = backgroundColor
		end

		local v44 = child(v7, "RunLine")
		local v45 = Ranked.RUN - n
		setText(v44, string.format(v45 == 1 and "%d MATCH LEFT" or "%d MATCHES LEFT", v45)) -- inferred equivalent call

		local text = string.format("%d WINS TO HOLD YOUR RANK", Ranked.HOLD_WINS)
		local v47 = child(v7, "RunHelp")
		local v48

		if Ranked.LEGEND <= r then
			v48 = text
		else
			v48 = string.format("%d WINS TO RANK UP", Ranked.UP_WINS)
		end

		setText(v47, v48) -- inferred equivalent call
		setText(child(v7, "RunHold"), text) -- inferred equivalent call
		show(child(v7, "RunHold"), Ranked.START < r and r < Ranked.LEGEND) -- inferred equivalent call
		fn2()

		local party = v22.party or { members = {}, mode = "4v4", leader = LocalPlayer.UserId }
		local mode = party.mode or "4v4"
		local partyCap = Ranked.partyCap(mode)
		local v51 = v22.search ~= nil
		local members = party.members or {}

		for _, v52 in {
			{ "Mode4", "4v4" },
			{ "Mode8", "8v8" }
		} do
			local v53 = child(v8, v52[1])

			if not v53 then
				continue
			end

			local visible = mode == v52[2]

			local v55 = not visible and #members > Ranked.partyCap(v52[2])
			local backgroundColor

			if visible then
				backgroundColor = color2
			else
				backgroundColor = if v55 then color5 else color
			end

			v53.BackgroundColor3 = backgroundColor
			local v57 = child(v53, "Fill", "Title")

			if v57 then
				v57.BackgroundColor3 = backgroundColor
			end

			show(child(v53, "Fill", "Selected"), visible) -- inferred equivalent call
		end

		for _, v52 in { "Outfield", "Keeper", "Either" } do
			local v53 = if v22.pos == v52 then color2 else color
			paintPosition(v52, v53)
		end

		setText(child(v10, "Heading"), string.format("PARTY %d/%d", #members, partyCap)) -- inferred equivalent call

		local v52 = queueText(v28[mode]) -- inferred equivalent call
		show(child(v10, "Queue"), v52 ~= nil) -- inferred equivalent call
		setText(child(v10, "Queue", "Label"), v52 or "") -- inferred equivalent call
		layOutSlots(partyCap)

		for i = 1, Ranked.PARTY_MAX do
			local v53 = child(v10, "Slots", "Slot" .. i)
			local member = members[i]
			local v54 = child(v53, "Box", "Image")

			if v54 then
				v54.Image = not member and "" or Ranked.headshot(member.u)
			end

			show(child(v54, "Bot"), false) -- inferred equivalent call
			local v55 = child(v53, "Box")

			if v55 then
				local backgroundColor

				if member and member.leader then
					backgroundColor = color2
				else
					backgroundColor = color
				end

				v55.BackgroundColor3 = backgroundColor
			end

			local v56 = member and v27[member.u] and os.clock() - v27[member.u] < 3
			setText(child(v53, "Role"), v56 and "REMOVE?" or not member and "" or tostring(member.name)) -- inferred equivalent call
			local v57 = child(v53, "Role")

			if v57 then
				v57.AutoLocalize = v56 == true
			end
		end

		local v53 = amLeader() -- inferred equivalent call
		show(child(v10, "Invite"), v53 and not v51 and #members < partyCap) -- inferred equivalent call
		local v56 = child(v10, "Leave")
		local v57

		if #members > 1 then
			local found = v22.search and v22.search.found
			v57 = not found
		else
			v57 = false
		end

		show(v56, v57) -- inferred equivalent call
		local unlocked = v22.unlocked == true
		show(v13, not unlocked) -- inferred equivalent call

		for _, v58 in {
			{ "Matches", v22.played, v22.need or Ranked.UNLOCK },
			{ "Goals", v22.goals, v22.needGoals or Ranked.UNLOCK_GOALS },
			{ "Assists", v22.assists, v22.needAssists or Ranked.UNLOCK_ASSISTS }
		} do
			local v59 = child(v13, v58[1])
			local v60 = math.max(tonumber(v58[3]) or 1, 1)
			local v61 = math.clamp(math.floor(tonumber(v58[2]) or 0), 0, v60)
			local v62 = child(v59, "Bar", "Fill")

			if v62 then
				v62.Size = UDim2.fromScale(v61 / v60, 1)
				v62.Visible = v61 > 0
			end

			local v63 = child(v59, "Value")
			setText(v63, string.format("%d / %d", v61, v60)) -- inferred equivalent call

			if not v63 then
				continue
			end

			local textColor = if v60 <= v61 then color2 else color
			v63.TextColor3 = textColor
		end

		show(selectedObject2, unlocked) -- inferred equivalent call
		local v58 = child(selectedObject2, "Content", "Label")
		local v59 = child(selectedObject2, "Sub")

		if v22.search and v22.search.found then
			setText(v58, "MATCH FOUND") -- inferred equivalent call
			setText(v59, "SENDING YOUR PARTY") -- inferred equivalent call
		elseif v51 then
			setText(v58, v53 and "STOP SEARCH" or "SEARCHING") -- inferred equivalent call
			setText(v59, "SEARCHING " .. clock((v22.search.since or 0) + os.clock() - v23)) -- inferred equivalent call
		elseif v53 then
			setText(v58, "FIND MATCH") -- inferred equivalent call
			setText(v59, string.format(#members == 1 and "%s, SOLO" or "%s, PARTY OF %d", string.upper(mode), #members)) -- inferred equivalent call
		else
			setText(v58, "ONLY THE LEADER CAN BEGIN A SEARCH") -- inferred equivalent call
			setText(v59, string.format("%s, PARTY OF %d", string.upper(mode), #members)) -- inferred equivalent call
		end

		local v60 = not (v53 or v51)

		if v58 then
			local size

			if v60 then
				size = UDim2.new(0.78, 0, v12.Y.Scale, v12.Y.Offset)
			else
				size = v12
			end

			if v58.Size ~= size then
				v58.Size = size
			end
		end

		show(v59, not v60) -- inferred equivalent call
	end

	local set2 = {}
	local v32 = {}
	local v38 = -1e999
	local v39 = false
	local v40 = false
	local v41 = child(v15, "Fill", "More")

	local v42 = not parent2 and 0.8 or parent2.Size.Y.Scale
	local function friendsOn(): boolean -- 2 equivalent calls inferred from this helper
		return v22 ~= nil and v22.friends == true
	end

	local function inviteRow(p: number, text: string, layoutOrder: number, p2: string)
		local clone = v16:Clone()
		clone.Name = (p2 == "friend" and "F" or "P") .. p
		clone.LayoutOrder = layoutOrder
		clone.Visible = true
		local v43 = child(clone, "Head")

		if v43 then
			v43.Image = Ranked.headshot(p)
		end

		local label = child(clone, "PlayerName")
		setText(label, text) -- inferred equivalent call

		if p2 == "friend" and label and label:IsA("TextLabel") then
			local where = label:Clone()
			where.Name = "Where"
			where.AutoLocalize = true
			where.Text = "IN ANOTHER SERVER"
			where.TextColor3 = color6
			where.Size = UDim2.fromScale(label.Size.X.Scale, label.Size.Y.Scale * 0.62)
			where.Position = UDim2.fromScale(label.Position.X.Scale, 0.71)
			label.Position = UDim2.fromScale(label.Position.X.Scale, 0.37)
			where.Parent = clone
		end

		local v44 = child(clone, "Send")
		setText(child(v44, "Fill", "Label"), set2[p] and "SENT" or "INVITE") -- inferred equivalent call

		if v44 then
			Button.bind(v44, {
				onActivated = function()
					if flag then
						return
					end

					flag = true
					task.spawn(function()
						local v45, v46 = ask(p2, p)
						flag = false

						if v45 then
							set2[p] = true
							setText(child(v44, "Fill", "Label"), "SENT") -- inferred equivalent call
							setState(v46) -- inferred equivalent call
						else
							Alert.show(type(v46) ~= "string" and "That didn't work." or v46)
						end
					end)
				end
			})
		end

		v5:adopt(clone, v16)
		clone.Parent = parent2
	end
	local function renderInvites()
		if not (parent2 and v16) then
			return
		end

		for _, guiObject in parent2:GetChildren() do
			if guiObject:IsA("GuiObject") and guiObject ~= v16 then
				guiObject:Destroy()
			end
		end

		local uSet = {}

		for _, v43 in not (v22 and v22.party) and {} or v22.party.members do
			uSet[v43.u] = true
		end

		local count = 0

		for _, v43 in Players:GetPlayers() do
			if v43 == LocalPlayer or uSet[v43.UserId] then
				continue
			end

			count += 1
			inviteRow(v43.UserId, v43.DisplayName, count, "invite")
		end

		local visible = friendsOn() -- inferred equivalent call

		if visible then
			for _, v44 in v32 do
				if uSet[v44.id] or Players:GetPlayerByUserId(v44.id) then
					continue
				end

				count += 1
				inviteRow(v44.id, v44.name, count, "friend")
			end
		end

		show(v41, visible) -- inferred equivalent call
		local v44 = not (visible and v41) and 0.8 or v42

		if parent2.Size.Y.Scale ~= v44 then
			parent2.Size = UDim2.new(parent2.Size.X, UDim.new(v44, 0))
		end

		fitRows(parent2, 6)
		show(child(v15, "Fill", "Empty"), count == 0) -- inferred equivalent call
	end

	local function readFriends() -- 2 equivalent calls inferred from this helper
		if not (v39 or v40) and friendsOn() then -- inferred equivalent call
			v39 = true
			task.spawn(function()
				local v43 = {}
				local success, result2 = pcall(function()
					return LocalPlayer:GetFriendsOnline(200)
				end)

				if success and type(result2) == "table" then
					for _, v44 in result2 do
						local visitorId = tonumber(v44.VisitorId)

						if not (visitorId and visitorId ~= LocalPlayer.UserId and v[tonumber(v44.LocationType) or -1] and set[tonumber(v44.PlaceId) or 0]) then
							continue
						end

						table.insert(v43, {
							id = visitorId,
							name = tostring(v44.DisplayName or v44.UserName or "")
						})
					end
				elseif not success then
					warn("[Ranked] friends online: " .. tostring(result2))
				end

				table.sort(v43, function(a, b): boolean
					return string.lower(a.name) < string.lower(b.name)
				end)

				if success then
					v32 = v43
				end

				v38 = os.clock()
				v39 = false

				if v25 then
					renderInvites()
				end
			end)
		end
	end

	if v41 then
		Button.bind(v41, {
			onActivated = function()
				if flag then
					return
				end

				flag = true
				task.spawn(function()
					local v43, v44 = ask("link")
					flag = false

					if not v43 or type(v44) ~= "table" or type(v44.launch) ~= "string" then
						Alert.show(type(v44) ~= "string" and "That didn't work." or v44)
						return
					end

					local success, result2 = pcall(function()
						return SocialService:CanSendGameInviteAsync(LocalPlayer)
					end)

					if not (success and result2) then
						Alert.show("Roblox invites can't be sent from here.")
						return
					end

					local experienceInviteOptions = Instance.new("ExperienceInviteOptions")
					experienceInviteOptions.LaunchData = v44.launch
					local success2, result3 = pcall(function()
						SocialService:PromptGameInvite(LocalPlayer, experienceInviteOptions)
					end)

					if not success2 then
						warn("[Ranked] invite prompt: " .. tostring(result3))
						Alert.show("Roblox invites can't be sent from here.")
					end
				end)
			end
		})
	end

	local function setList(visible: boolean) -- 7 equivalent calls inferred from this helper
		v25 = visible
		show(v14, visible) -- inferred equivalent call
		show(v15, visible) -- inferred equivalent call

		if visible then
			renderInvites()
			readFriends() -- inferred equivalent call
		end
	end

	function Ranked2.showInvites(flag3: boolean)
		if flag2 then
			setList(flag3 == true) -- inferred equivalent call
		end
	end
	function Ranked2.testFriends(p)
		if RunService:IsStudio() and type(p) == "table" then
			v40 = true
			v32 = p
			v38 = os.clock()

			if v25 then
				renderInvites()
			end
		end
	end

	local function renderStrip()
		if not rankedStrip then
			return
		end

		local search

		if v22 and on() then -- inferred equivalent call
			search = v22.search
		end

		local v43

		if search == nil then
			v43 = false
		else
			v43 = not flag2
		end

		show(rankedStrip, v43) -- inferred equivalent call

		if not (search and v43) then
			return
		end

		local v44 = child(rankedStrip, "Status", "Label")
		local v45

		if search.found then
			v45 = "RANKED MATCH FOUND"
		else
			v45 = "SEARCHING FOR A RANKED MATCH " .. clock((search.since or 0) + os.clock() - v23) -- inferred equivalent call
		end

		setText(v44, v45) -- inferred equivalent call
		show(child(rankedStrip, "Cancel"), amLeader() and not search.found) -- inferred equivalent call
		local v48

		if not search.found then
			v48 = queueText(v28[search.mode or "4v4"]) -- inferred equivalent call
		end

		show(child(rankedStrip, "Queue"), v48 ~= nil) -- inferred equivalent call
		setText(child(rankedStrip, "Queue", "Label"), v48 or "") -- inferred equivalent call

		if clubMatch and clubMatch.Visible then
			local absolutePosition = gameUI.AbsolutePosition
			local absoluteSize = gameUI.AbsoluteSize
			local v49 = clubMatch.AbsolutePosition.Y + clubMatch.AbsoluteSize.Y
			local queue = clubMatch:FindFirstChild("Queue")

			if queue and queue:IsA("GuiObject") and queue.Visible then
				v49 = math.max(v49, queue.AbsolutePosition.Y + queue.AbsoluteSize.Y)
			end

			local v50 = v49 - absolutePosition.Y + 6

			if absoluteSize.Y > 0 then
				rankedStrip.Position = UDim2.new(clubMatch.Position.X, UDim.new(v50 / absoluteSize.Y, 0))
			end
		else
			rankedStrip.Position = position2
		end
	end

	fn = function()
		renderTile()
		renderStrip()

		if flag2 then
			renderWindow()

			if v25 then
				show(child(v10, "Invite"), false) -- inferred equivalent call
			end
		end

		if flag2 and not on() then -- inferred equivalent call
			v5:close()
		end
	end

	local flag3 = false
	local function buildScenes() -- 1 equivalent call inferred from this helper
		if flag3 then
			return
		end

		flag3 = true
		task.spawn(function()
			local playMenu = script.Parent:FindFirstChild("PlayMenu")
			local scenes = playMenu and playMenu:FindFirstChild("Scenes")
			local success, result2 = pcall(require, scenes)

			if not success or type(result2) ~= "table" or type(result2.build) ~= "function" then
				return
			end

			for _, v43 in {
				{ "Mode4", "QuickPlay" },
				{ "Mode8", "ProServers" }
			} do
				local viewportFrame = child(v8, v43[1], "Fill", "Scene")

				if not (viewportFrame and viewportFrame:IsA("ViewportFrame")) then
					continue
				end

				local success2, result3 = pcall(result2.build, v43[2], viewportFrame, nil, nil, {
					randomSkins = true
				})

				if not (success2 and result3) then
					continue
				end

				pcall(result3.pose, result3.duration)

				v5:setRest(viewportFrame, "BackgroundTransparency", viewportFrame.BackgroundTransparency)
			end
		end)
	end

	local function moveAction() -- 2 equivalent calls inferred from this helper
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
		local move = mannequin and mannequin:FindFirstChild("Move")
		return if move and move:IsA("InputAction") then move else nil
	end

	local v43 = nil
	local function camera() -- 2 equivalent calls inferred from this helper
		if v43 ~= nil then
			return v43 or nil
		end

		local success, gameCamera = pcall(require, (script.Parent:FindFirstChild("GameCamera")))

		if not success or type(gameCamera) ~= "table" then
			gameCamera = false
		end

		v43 = gameCamera

		return v43 or nil
	end

	local function helpOpen() -- 3 equivalent calls inferred from this helper
		return rankedHelp ~= nil and rankedHelp.Visible
	end

	local function shutHelp() -- 3 equivalent calls inferred from this helper
		if not helpOpen() then -- inferred equivalent call
			return
		end

		show(rankedHelp, false) -- inferred equivalent call
		local selectedObject = GuiService.SelectedObject

		if selectedObject and rankedHelp and selectedObject:IsDescendantOf(rankedHelp) then
			local selectedObject3

			if flag2 then
				selectedObject3 = v20
			end

			GuiService.SelectedObject = selectedObject3
		end
	end
	local function openHelp()
		if rankedHelp and v21 and not helpOpen() and flag2 then -- inferred equivalent call
			for i = 1, Ranked.LEGEND do
				paintCrest(child(v21, "Ladder", "R" .. i, "Badge"), i)
			end

			show(rankedHelp, true) -- inferred equivalent call
			local pop = v21:FindFirstChild("Pop")

			if pop and pop:IsA("UIScale") then
				pop.Scale = 0.9
				TweenService:Create(pop, tweenInfo, { Scale = 1 }):Play()
			end

			if usingGamepad() then
				GuiService.SelectedObject = child(v21, "GotIt") or child(v21, "Head", "Close")
			end
		end
	end

	local function onClosed()
		flag2 = false
		setList(false) -- inferred equivalent call
		shutHelp() -- inferred equivalent call
		fn4(true)
		local move = moveAction() -- inferred equivalent call

		if move then
			move.Enabled = true
		end

		local v45 = camera() -- inferred equivalent call

		if v26 and v45 and not v45.isLocked() then
			v45.setLocked(true)
		end

		v26 = false
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(ranked) then
			GuiService.SelectedObject = nil
		end

		renderStrip()
	end

	function Ranked2.open()
		if flag2 or ReplicatedStorage:GetAttribute(Ranked.ON_ATTR) ~= true then
			return
		end

		flag2 = true
		buildScenes() -- inferred equivalent call
		setList(false) -- inferred equivalent call
		v5:open()
		local move = moveAction() -- inferred equivalent call

		if move then
			move.Enabled = false
		end

		local v45 = camera() -- inferred equivalent call
		v26 = v45 ~= nil and v45.isLocked()

		if v26 then
			v45.setLocked(false)
		end

		fn()
		task.spawn(function()
			local v47, v48 = ask("state")

			if v47 then
				setState(v48) -- inferred equivalent call
			end

			if flag2 and on() then -- inferred equivalent call
				loadBoard(false, renderBoard)
				renderBoard()
			end
		end)

		if usingGamepad() and selectedObject2 then
			GuiService.SelectedObject = selectedObject2
		end
	end

	function Ranked2.close()
		if flag2 then
			v5:close()
		end
	end

	function Ranked2.isOpen()
		return flag2
	end

	function Ranked2.back()
		if v25 then
			setList(false) -- inferred equivalent call
		else
			if not flag2 then
				return
			end

			v5:close()

			onClosed()
			local playMenu = script.Parent:FindFirstChild("PlayMenu")
			local success, result2 = pcall(require, playMenu)

			if success and type(result2) == "table" and type(result2.open) == "function" then
				result2.open()
			end
		end
	end

	if v18 then
		show(v18, true) -- inferred equivalent call
		Button.bind(v18, { onActivated = Ranked2.back })
	end

	function Ranked2.openHelp()
		openHelp()
	end

	if v20 then
		Button.bind(v20, { onActivated = openHelp })
	end

	for _, v44 in { child(v21, "GotIt"), child(v21, "Head", "Close") } do
		Button.bind(v44, { onActivated = shutHelp })
	end

	if rankedHelp and v21 then
		rankedHelp.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				local absolutePosition = v21.AbsolutePosition
				local absoluteSize = v21.AbsoluteSize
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

	local v44 = child(rankedReward, "Card")
	local v45 = child(v44, "Left")
	local v46 = child(v7, "Rewards")
	local button = child(v46, "Open")
	local count = #Ranked.TIERS
	local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local v47 = {
		Player = true,
		Info = true,
		NameBar = true,
		Totals = true,
		Tier = true,
		Fx = true,
		Shine = true
	}
	local v48 = nil
	local v49 = 2
	local set3 = {}
	local v50 = {}
	local v51 = false

	local function comma(p: number)
		local v52 = tostring((math.floor((math.max(0, p)))))
		local v53 = string.reverse((string.gsub(string.reverse(v52), "(%d%d%d)", "%1,")))
		return (string.gsub(v53, "^,", ""))
	end

	local v52 = nil
	local function cardModules()
		if v52 ~= nil then
			return v52
		end

		local function load(moduleScript)
			if moduleScript and moduleScript:IsA("ModuleScript") then
				local success, result2 = pcall(require, moduleScript)

				if success and type(result2) == "table" then
					return result2
				end
			end

			return nil
		end

		local Game = Shared:WaitForChild("Game")
		local cardSkins = Game:FindFirstChild("CardSkins")
		local result2

		if cardSkins and cardSkins:IsA("ModuleScript") then
			local success
			success, result2 = pcall(require, cardSkins)

			if not success or type(result2) ~= "table" then
				result2 = nil
			end
		end

		local shop = Game:FindFirstChild("Shop")
		local result3

		if shop and shop:IsA("ModuleScript") then
			local success
			success, result3 = pcall(require, shop)

			if not success or type(result3) ~= "table" then
				result3 = nil
			end
		end

		local cardSkins2 = script.Parent:FindFirstChild("CardSkins")
		local result4

		if cardSkins2 and cardSkins2:IsA("ModuleScript") then
			local success
			success, result4 = pcall(require, cardSkins2)

			if not success or type(result4) ~= "table" then
				result4 = nil
			end
		end

		v52 = { ["cards"] = result2, shop = result3, skins = result4 }

		return v52
	end

	local function cardName(card: string) -- 2 equivalent calls inferred from this helper
		local v53 = cardModules()
		local v54

		if v53.cards then
			v54 = v53.cards.get(card)
		end

		if v54 then
			return v54.name
		end

		return (string.upper(card))
	end

	local function cardRefund(card: string)
		local v53 = cardModules()
		local v54

		if v53.cards then
			v54 = v53.cards.get(card)
		end

		local v55

		if v54 and v53.shop then
			v55 = v53.shop.rarity(v54.rarity)
		end

		if v55 then
			return (math.max(0, (math.floor(tonumber(v55.refund) or 0))))
		end

		return 0
	end

	local v53 = {}
	local function paintCard(guiObject, card: string)
		if not guiObject or not guiObject:IsA("GuiObject") or guiObject:GetAttribute("CardId") == card then
			return
		end

		guiObject:SetAttribute("CardId", card)

		if v53[guiObject] then
			v53[guiObject]:Disconnect()
			v53[guiObject] = nil
		end

		for _, uiAspectRatioConstraint in guiObject:GetChildren() do
			if not uiAspectRatioConstraint:IsA("UIAspectRatioConstraint") then
				uiAspectRatioConstraint:Destroy()
			end
		end

		local v54 = cardModules()
		local success, result2 = pcall(function()
			if v54.skins then
				return (v54.skins.card(card))
			end

			return nil
		end)

		if success and result2 then
			for _, child2 in result2:GetChildren() do
				if v47[child2.Name] then
					child2:Destroy()
				end
			end

			local success2, result3 = pcall(v54.skins.fit, result2, guiObject)

			if success2 and result3 then
				v53[guiObject] = result3
			end
		end
	end

	local function tierWord(p: number) -- 5 equivalent calls inferred from this helper
		return Ranked.TIERS[p] or ""
	end

	local function earnedTier() -- 3 equivalent calls inferred from this helper
		if type(v22) == "table" then
			return (math.floor(tonumber(v22.rt) or 1))
		end

		return 1
	end

	local function inList(list, p: string): boolean -- 8 equivalent calls inferred from this helper
		return type(list) == "table" and table.find(list, p) ~= nil
	end

	local function given(card: string) -- 3 equivalent calls inferred from this helper
		return type(v22) == "table" and inList(v22.rc, card) -- inferred equivalent call
	end

	local function owns(p: string)
		return type(v22) == "table" and inList(v22.own, p) -- inferred equivalent call
	end

	local function fillRows(list)
		local v54 = child(v44, "Rewards")

		for i = 1, 3 do
			local parent3 = child(v54, "Row" .. i)
			local item = list[i]
			show(parent3, item ~= nil) -- inferred equivalent call

			if not (parent3 and item) then
				continue
			end

			local v56 = child(parent3, "Icon")
			local shot = parent3:FindFirstChild("Shot")

			if item.card and v56 and not shot then
				shot = Instance.new("Frame")
				shot.Name = "Shot"
				shot.BackgroundTransparency = 1
				shot.AnchorPoint = v56.AnchorPoint
				shot.Position = v56.Position
				shot.Size = UDim2.fromScale(v56.Size.X.Scale, 0.92)
				shot.ZIndex = v56.ZIndex
				local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
				uiAspectRatioConstraint.AspectRatio = 30 / 47
				uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
				uiAspectRatioConstraint.Parent = shot
				shot.Parent = parent3
			end

			show(v56, item.card == nil) -- inferred equivalent call
			show(shot, item.card ~= nil) -- inferred equivalent call

			if item.card then
				paintCard(shot, item.card)
			end

			setText(child(parent3, "Label"), item.label) -- inferred equivalent call
			show(child(parent3, "Value"), item.value ~= nil and item.new ~= true) -- inferred equivalent call

			if item.value then
				setText(child(parent3, "Value"), item.value) -- inferred equivalent call
			end

			show(child(parent3, "New"), item.new == true) -- inferred equivalent call
		end
	end

	local function paintLeft(p: number, visible: boolean)
		local v54 = child(v45, "Big")
		local v55 = child(v45, "Small")
		local v56 = child(v45, "Arrow")
		local tierStart = Ranked.tierStart(p)

		if v54 then
			local anchorPoint

			if visible then
				anchorPoint = Vector2.new(0.5, 0)
			else
				anchorPoint = Vector2.new(0.5, 0.5)
			end

			v54.AnchorPoint = anchorPoint
			local position

			if visible then
				position = UDim2.fromScale(0.5, 0.12)
			else
				position = UDim2.fromScale(0.5, 0.46)
			end

			v54.Position = position
			v54.Size = UDim2.fromScale(1, visible and 0.4 or 0.5)
		end

		paintCrest(v54, tierStart)
		show(v55, visible) -- inferred equivalent call
		show(v56, visible) -- inferred equivalent call

		if visible then
			paintCrest(v55, tierStart - 1)
		end

		for _, v57 in {
			{ "Prev", p <= 2 },
			{ "Next", count <= p }
		} do
			local v58 = child(v45, v57[1])
			show(v58, not visible) -- inferred equivalent call

			if not v58 then
				continue
			end

			v58.BackgroundTransparency = v57[2] and 0.6 or 0
			local v59 = child(v58, "Arrow")

			if v59 then
				v59.ImageTransparency = v57[2] and 0.6 or 0
			end
		end
	end

	local function paintBrowse(value: number)
		v49 = math.clamp(value, 2, count)
		local v54 = Ranked.REWARDS[v49]
		local v55 = earnedTier() -- inferred equivalent call
		local v56 = v49 <= v55
		setText(child(v44, "Head", "Title"), "RANK REWARDS") -- inferred equivalent call
		paintLeft(v49, false)
		setText(child(v44, "Headline"), tierWord(v49)) -- inferred equivalent call
		setText( -- inferred equivalent call
			child(v44, "Line"),
			v56 and "You've earned these rewards this season." or "Reach this tier for the first time this season to earn these rewards."
		)

		setText(child(v44, "Rewards", "BoxHead"), string.format("REWARDS FOR %s", tierWord(v49))) -- inferred equivalent call
		local v57 = {}

		if v54 then
			table.insert(v57, {
				label = "YOUR COINS",
				value = "+" .. comma(v54.coins)
			})
			local card = v54.card

			if card then
				local own, v58, v59, v60, v61, label, rc, v63

				if v56 then
					if type(v22) == "table" then
						own = v22.own
						v58 = inList(own, card) -- inferred equivalent call
					else
						v58 = false
					end

					v59 = { card = card, label = 0, value = 0 }
					v60 = cardModules()

					if v60.cards then
						v61 = v60.cards.get(card)
					end

					if v61 then
						label = v61.name
					else
						label = string.upper(card)
					end

					v59.label = label
					v59.value = v58 and "OWNED" or "PLAYER CARD"
					table.insert(v57, v59)

					if v58 and not v56 then
						if type(v22) == "table" then
							rc = v22.rc
							v63 = inList(rc, card) -- inferred equivalent call
						else
							v63 = false
						end

						if not v63 and cardRefund(card) > 0 then
							table.insert(v57, {
								label = string.format("DUPLICATE +%s COINS", comma(cardRefund(card)))
							})
						end
					end
				elseif not given(card) then -- inferred equivalent call
					if type(v22) == "table" then
						own = v22.own
						v58 = inList(own, card) -- inferred equivalent call
					else
						v58 = false
					end

					v59 = { card = card, label = 0, value = 0 }
					v60 = cardModules()

					if v60.cards then
						v61 = v60.cards.get(card)
					end

					if v61 then
						label = v61.name
					else
						label = string.upper(card)
					end

					v59.label = label
					v59.value = v58 and "OWNED" or "PLAYER CARD"
					table.insert(v57, v59)

					if v58 and not v56 then
						if type(v22) == "table" then
							rc = v22.rc
							v63 = inList(rc, card) -- inferred equivalent call
						else
							v63 = false
						end

						if not v63 and cardRefund(card) > 0 then
							table.insert(v57, {
								label = string.format("DUPLICATE +%s COINS", comma(cardRefund(card)))
							})
						end
					end
				end
			end
		end

		fillRows(v57)
	end

	local function paintPopup(data)
		local v54 = math.clamp(math.floor(tonumber(data.t) or 2), 2, count)
		setText(child(v44, "Head", "Title"), string.format("UP TO %s!", Ranked.name(Ranked.tierStart(v54)))) -- inferred equivalent call
		paintLeft(v54, true)
		setText(child(v44, "Headline"), string.format("YOU REACHED %s!", tierWord(v54))) -- inferred equivalent call
		setText(child(v44, "Line"), "Your rewards for reaching a new tier this season.") -- inferred equivalent call
		setText(child(v44, "Rewards", "BoxHead"), string.format("REWARDS FOR %s", tierWord(v54))) -- inferred equivalent call
		local v55 = {}
		local c = math.floor(tonumber(data.c) or 0)

		if c > 0 then
			table.insert(v55, {
				label = "YOUR COINS",
				value = "+" .. comma(c)
			})
		end

		if type(data.card) == "string" then
			local v56 = {
				card = data.card,
				label = cardName(data.card), -- inferred equivalent call
				value = "OWNED",
				new = data.new == true
			}
			table.insert(v55, v56)
			local dup = math.floor(tonumber(data.dup) or 0)

			if data.new ~= true and dup > 0 then
				table.insert(v55, {
					label = string.format("DUPLICATE +%s COINS", comma(dup))
				})
			end
		end

		fillRows(v55)
	end

	local function popCard()
		if not (rankedReward and v44) then
			return
		end

		show(rankedReward, true) -- inferred equivalent call
		local pop = v44:FindFirstChild("Pop")

		if pop and pop:IsA("UIScale") then
			pop.Scale = 0.6
			TweenService:Create(pop, tweenInfo2, { Scale = 1 }):Play()
		end

		if usingGamepad() then
			GuiService.SelectedObject = child(v44, "View") or child(v44, "Head", "Close")
		end
	end

	local function fn5()
		return v48 ~= nil and rankedReward ~= nil and rankedReward.Visible
	end

	fn4 = function(flag4: boolean?)
		if v48 == nil or flag4 and v48 ~= "browse" then
			return
		end

		v48 = nil
		show(rankedReward, false) -- inferred equivalent call
		local selectedObject = GuiService.SelectedObject

		if selectedObject and rankedReward and selectedObject:IsDescendantOf(rankedReward) then
			local selectedObject3

			if flag2 and usingGamepad() then
				selectedObject3 = button
			end

			GuiService.SelectedObject = selectedObject3
		end
	end

	local function openBrowse()
		if rankedReward and v44 and v48 == nil and flag2 and on() then -- inferred equivalent call
			v48 = "browse"
			paintBrowse(earnedTier() + 1) -- inferred equivalent call
			popCard()
		end
	end

	fn2 = function()
		if not (v46 and v22) then
			return
		end

		local v54 = earnedTier() + 1 -- inferred equivalent call

		local v55 = Ranked.REWARDS[v54]
		local visible = v55 == nil
		show(child(v46, "Done"), visible) -- inferred equivalent call
		show(child(v46, "Tier"), not visible) -- inferred equivalent call
		show(child(v46, "Coins"), not visible) -- inferred equivalent call
		local card

		if v55 then
			card = v55.card
		end

		show(child(v46, "Item"), card ~= nil and not given(card)) -- inferred equivalent call

		if not v55 then
			return
		end

		local tierStart = Ranked.tierStart(v54)
		paintCrest(child(v46, "Tier", "Crest"), tierStart)
		local v59 = child(v46, "Tier", "Name")
		setText(v59, tierWord(v54)) -- inferred equivalent call

		if v59 then
			v59.TextColor3 = nameColor(tierStart) -- inferred equivalent call
		end

		setText(child(v46, "Coins", "Value"), "+" .. comma(v55.coins)) -- inferred equivalent call

		if card and not given(card) then -- inferred equivalent call
			paintCard(child(v46, "Item", "Card"), card)
			setText(child(v46, "Item", "Name"), cardName(card)) -- inferred equivalent call
		end
	end

	if v46 and button and button:IsA("GuiButton") then
		Button.bind(button, { onActivated = openBrowse })

		local function light()
			local guiState = button.GuiState
			v46.BackgroundTransparency = (guiState == Enum.GuiState.Hover or guiState == Enum.GuiState.Press or GuiService.SelectedObject == button)
				and 0
				or 1
		end
		button:GetPropertyChangedSignal("GuiState"):Connect(light)
		GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(light)

		if UserInputService.TouchEnabled then
			local size = button.Size
			local position = button.Position
			local function tapArea()
				local v54 = math.floor(math.max(0, 28 - (v46.AbsoluteSize.Y * size.Y.Scale + size.Y.Offset)) + 0.5)
				button.Size = UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale, size.Y.Offset + v54)
				button.Position = UDim2.new(
					position.X.Scale,
					position.X.Offset,
					position.Y.Scale,
					position.Y.Offset - math.floor(v54 / 2)
				)
			end
			v46:GetPropertyChangedSignal("AbsoluteSize"):Connect(tapArea)
			tapArea()
		end
	end

	if rankedReward and v44 then
		for k, v54 in { "Prev", "Next" } do
			local v55 = child(v45, v54)

			if v55 then
				Button.bind(v55, {
					onActivated = function()
						if v48 == "browse" then
							paintBrowse(v49 + (k == 1 and -1 or 1))
						end
					end
				})
			end
		end

		for _, v54 in { child(v44, "View"), child(v44, "Head", "Close") } do
			if v54 then
				Button.bind(v54, {
					onActivated = function()
						fn4()
					end
				})
			end
		end

		rankedReward.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				local absolutePosition = v44.AbsolutePosition
				local absoluteSize = v44.AbsoluteSize
				local x = input.Position.X
				local y = input.Position.Y

				if
					x < absolutePosition.X
					or y < absolutePosition.Y
					or absolutePosition.X + absoluteSize.X < x
					or absolutePosition.Y + absoluteSize.Y < y
				then
					fn4()
				end
			end
		end)
	end

	local function v54(): boolean
		return true
	end

	local lobby = script.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result2 = pcall(require, lobby)

		if success and type(result2) == "table" and type(result2.isIn) == "function" then
			v54 = result2.isIn
		end
	end

	local v55 = { "DivisionPopup", "DivisionReward", "LeagueReward", "MatchSummary", "MatchPack" }

	local function cardMomentDue(p)
		if p.new ~= true or type(p.card) ~= "string" then
			return false
		end

		local v56 = cardModules()

		if not (v56.cards and v56.cards.isOn()) then
			return false
		end

		local attribute = LocalPlayer:GetAttribute(v56.cards.MINE)
		local success, result2 = pcall(function()
			return HttpService:JSONDecode(attribute)
		end)

		if not success or type(result2) ~= "table" then
			return true
		end

		return not inList(result2.o, p.card) or inList(result2.u, p.card) -- inferred equivalent call
	end

	local function popupBlocked(p, p2: number)
		if
			not on() -- inferred equivalent call
			or v48 ~= nil
			or (playerGui:FindFirstChild("PracticeLoading") or playerGui:FindFirstChild("FullTimeLoading"))
		then
			return true
		end

		if LocalPlayer:GetAttribute("InTutorial") == true or not (LocalPlayer.Character and v54()) then
			return true
		end

		if workspace:GetAttribute(Ranked.MATCH_ATTR) ~= nil or rankedResult and rankedResult.Visible then
			return true
		end

		for _, childName in v55 do
			local guiObject = gameUI:FindFirstChild(childName)

			if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
				return true
			end
		end

		for _, childName in { "CardReveal", "PackOpening" } do
			local screenGui = playerGui:FindFirstChild(childName)

			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
				return true
			end
		end

		return p2 < 45 and cardMomentDue(p)
	end

	local function runPopups()
		if v51 or not (rankedReward and v44) then
			return
		end

		v51 = true
		task.spawn(function()
			while #v50 > 0 do
				local v56 = v50[1]
				local total = 0

				while popupBlocked(v56, total) do
					task.wait(0.5)
					total += 0.5
				end

				task.wait(1.2)

				if popupBlocked(v56, total + 1.2) then
					continue
				end

				table.remove(v50, 1)
				v48 = "popup"
				paintPopup(v56)
				popCard()

				task.spawn(function()
					for _ = 1, 4 do
						local v57, v58 = ask("seen", v56.k)

						if v57 then
							setState(v58) -- inferred equivalent call
							break
						end

						task.wait(1)
					end
				end)

				while v48 == "popup" and rankedReward.Visible do
					task.wait(0.2)
				end
			end

			v51 = false
		end)
	end
	fn3 = function()
		if type(v22) == "table" and type(v22.sh) == "table" and on() then -- inferred equivalent call
			for _, v56 in v22.sh do
				if type(v56) ~= "table" or type(v56.k) ~= "number" or set3[v56.k] then
					continue
				end

				set3[v56.k] = true
				table.insert(v50, v56)
			end

			if #v50 > 0 and not v51 and rankedReward then
				if not v44 then
					return
				end

				v51 = true
				task.spawn(function()
					while #v50 > 0 do
						local v56 = v50[1]
						local total = 0

						while popupBlocked(v56, total) do
							task.wait(0.5)
							total += 0.5
						end

						task.wait(1.2)

						if popupBlocked(v56, total + 1.2) then
							continue
						end

						table.remove(v50, 1)
						v48 = "popup"
						paintPopup(v56)
						popCard()

						task.spawn(function()
							for _ = 1, 4 do
								local v57, v58 = ask("seen", v56.k)

								if v57 then
									setState(v58) -- inferred equivalent call
									break
								end

								task.wait(1)
							end
						end)

						while v48 == "popup" and rankedReward.Visible do
							task.wait(0.2)
						end
					end

					v51 = false
				end)
			end
		end
	end

	local v56 = false
	local maxValue = 0
	local function laySeason()
		v56 = false
		local v57 = child(v19, "Chip")
		local v58 = child(v19, "Chip", "Label")
		local v59 = child(v19, "Clock")
		local v60 = child(v19, "Ends")
		local v61 = child(v19, "Time")

		if not (v19 and v57 and v58 and v59 and v60 and v61) then
			return
		end

		local x = v19.AbsoluteSize.X
		local y = v19.AbsoluteSize.Y
		local x2 = v58.TextBounds.X
		local x3 = v60.TextBounds.X
		local x4 = v61.TextBounds.X

		if x < 1 or y < 1 or x2 <= 0 or x3 <= 0 or x4 <= 0 then
			return
		end

		maxValue = math.max(maxValue, x4)
		local v62 = x2 + 0.7 * y
		local v63 = {
			{ v57, v62, 0.42 * y },
			{ v59, v59.AbsoluteSize.X, 0.2 * y },
			{ v60, x3, 0.18 * y },
			{ v61, maxValue, not v20 and 0 or 0.32 * y }
		}

		if v20 then
			table.insert(v63, { v20, v20.AbsoluteSize.X, 0 })
		end

		local total = 0

		for _, v64 in v63 do
			total += v64[2] + v64[3]
		end

		local v64 = math.max(0, (x - total) / 2)

		for _, v65 in v63 do
			v65[1].Position = UDim2.fromScale(v64 / x, v65[1].Position.Y.Scale)
			v64 += v65[2] + v65[3]
		end

		v57.Size = UDim2.fromScale(v62 / x, v57.Size.Y.Scale)
	end
	local function queueSeason() -- 1 equivalent call inferred from this helper
		if not v56 then
			v56 = true
			task.defer(laySeason)
		end
	end

	for _, label in { child(v19, "Chip", "Label"), child(v19, "Ends"), child(v19, "Time") } do
		if label and label:IsA("TextLabel") then
			label:GetPropertyChangedSignal("TextBounds"):Connect(queueSeason)
		end
	end

	if v19 then
		v19:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			maxValue = 0
			queueSeason() -- inferred equivalent call
		end)
	end

	for _, v57 in {
		{ "Mode4", "4v4" },
		{ "Mode8", "8v8" }
	} do
		local v58 = child(v8, v57[1])

		if not v58 then
			continue
		end

		local v59 = v57[2]
		Button.bind(v58, {
			onActivated = function()
				if not v22 or not v22.party or v22.party.mode == v59 then
					return
				end

				if #(v22.party.members or {}) > Ranked.partyCap(v59) then
					Alert.show("Your party is too big for " .. v59 .. ".")
				else
					act("mode", v59)
				end
			end
		})
	end

	for _, v57 in { "Outfield", "Keeper", "Either" } do
		paintPosition(v57, color)
	end

	local v57 = child(v10, "Invite")

	if v57 then
		Button.bind(v57, {
			onActivated = function()
				setList(true) -- inferred equivalent call
			end
		})
	end

	local v58 = child(v10, "Leave")

	if v58 then
		Button.bind(v58, {
			onActivated = function()
				act("leave")
			end
		})
	end

	local v59 = child(v15, "Fill", "Shut")

	if v59 then
		Button.bind(v59, {
			onActivated = function()
				setList(false) -- inferred equivalent call
			end
		})
	end

	for i = 1, Ranked.PARTY_MAX do
		local v60 = child(v10, "Slots", "Slot" .. i, "Press")

		if v60 then
			v60.Activated:Connect(function()
				local v61 = v22 and v22.party and v22.party.members[i]

				if v61 and amLeader() and v61.u ~= LocalPlayer.UserId then -- inferred equivalent call
					local v62 = v27[v61.u]

					if v62 and os.clock() - v62 < 3 then
						v27[v61.u] = nil
						act("kick", v61.u)
					else
						v27[v61.u] = os.clock()
						fn()
					end
				end
			end)
		end
	end

	if selectedObject2 then
		Button.bind(selectedObject2, {
			onActivated = function()
				if v22 and amLeader() then -- inferred equivalent call
					if v22.search then
						if not v22.search.found then
							act("cancel")
						end
					else
						act("find")
					end
				end
			end
		})
	end

	local v60 = child(rankedStrip, "Cancel")

	if v60 then
		Button.bind(v60, {
			onActivated = function()
				act("cancel")
			end
		})
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and fn5() then
			fn4()
		elseif flag2 and input.KeyCode == Enum.KeyCode.ButtonB then
			if helpOpen() then -- inferred equivalent call
				shutHelp() -- inferred equivalent call
			elseif v25 then
				setList(false) -- inferred equivalent call
			else
				v5:close()
			end
		end
	end)

	local u = nil
	local count2 = 0
	local v61

	if rankedInvite then
		v61 = Window.new(rankedInvite, { startOpen = false })
	else
		v61 = nil
	end

	local v62 = child(rankedInvite, "Timer", "Bar")

	local guiObjects = {}
	local v63 = nil
	local heartbeatConnection = nil

	for _, childName in { "ClubInvite", "PracticeInviteCard" } do
		local guiObject = gameUI:FindFirstChild(childName)

		if guiObject and guiObject:IsA("GuiObject") then
			table.insert(guiObjects, guiObject)
		end
	end

	local function placeInvite()
		local v64 = rankedInvite
		local absoluteSize = gameUI.AbsoluteSize

		if not v64 or absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local absolutePosition = gameUI.AbsolutePosition
		local absoluteSize2 = v64.AbsoluteSize
		local v65 = 0.985 * absoluteSize.X + absolutePosition.X
		local v66 = 0.17 * absoluteSize.Y + absolutePosition.Y
		local v67 = v65 - absoluteSize2.X

		for _ = 1, #guiObjects do
			local v68 = false

			for _, v69 in guiObjects do
				if not v69.Visible then
					continue
				end

				local absolutePosition2 = v69.AbsolutePosition
				local absoluteSize3 = v69.AbsoluteSize

				if not (v67 < absolutePosition2.X + absoluteSize3.X and absolutePosition2.X < v65 and v66 < absolutePosition2.Y + absoluteSize3.Y and absolutePosition2.Y < v66 + absoluteSize2.Y) then
					continue
				end

				v66 = absolutePosition2.Y + absoluteSize3.Y + 0.012 * absoluteSize.Y
				v68 = true
			end

			if not v68 then
				break
			end
		end

		v64.AnchorPoint = Vector2.new(1, 0)
		v64.Position = UDim2.fromScale(
			(v65 - absolutePosition.X) / absoluteSize.X,
			(v66 - absolutePosition.Y) / absoluteSize.Y
		)
	end
	local function hideInvite() -- 4 equivalent calls inferred from this helper
		count2 += 1
		u = nil

		if v63 then
			v63:Cancel()
			v63 = nil
		end

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end

		if v61 then
			v61:close()
			return
		end

		show(rankedInvite, false) -- inferred equivalent call
	end
	local function popIn(instance)
		local pop = instance:FindFirstChild("Pop")

		if pop and pop:IsA("UIScale") then
			pop.Scale = 0.6
			TweenService:Create(pop, tweenInfo, { Scale = 1 }):Play()
		end

		instance.Visible = true
	end

	if rankedInvite then
		local v64 = child(rankedInvite, "Join")
		local v65 = child(rankedInvite, "No")

		local button2 = child(rankedInvite, "Header", "CloseButton")

		if button2 and button2:IsA("GuiButton") then
			button2.Activated:Connect(function()
				local v66 = u
				hideInvite() -- inferred equivalent call

				if v66 then
					task.spawn(ask, "decline", v66)
				end
			end)
		end

		if v64 then
			Button.bind(v64, {
				onActivated = function()
					local v66 = u
					hideInvite() -- inferred equivalent call

					if v66 then
						task.spawn(function()
							local v67, v68 = ask("accept", v66)

							if not v67 then
								Alert.show(type(v68) ~= "string" and "That didn't work." or v68)

								return
							end

							if type(v68) == "table" and v68.going then
								return
							end

							setState(v68) -- inferred equivalent call
							Ranked2.open()
						end)
					end
				end
			})
		end

		if v65 then
			Button.bind(v65, {
				onActivated = function()
					local v66 = u
					hideInvite() -- inferred equivalent call

					if v66 then
						task.spawn(ask, "decline", v66)
					end
				end
			})
		end
	end

	Net:Connect(Ranked.INVITE, function(data)
		if type(data) == "table" and rankedInvite and on() then -- inferred equivalent call
			if data.joined then
				if LocalPlayer:GetAttribute("InTutorial") ~= true then
					Ranked2.open()
				end
			else
				count2 += 1
				local v64 = count2
				u = tonumber(data.u)
				setText(child(rankedInvite, "Name"), tostring(data.name or "")) -- inferred equivalent call
				setText( -- inferred equivalent call
					child(rankedInvite, "Line"),
					data.mode == "8v8" and "INVITED YOU TO AN 8V8 RANKED PARTY" or "INVITED YOU TO A 4V4 RANKED PARTY"
				)

				local image = child(rankedInvite, "Headshot")

				if image and image:IsA("ImageLabel") then
					image.Image = not u and "" or Ranked.headshot(u)
				end

				placeInvite()

				if not heartbeatConnection then
					local v65 = 0
					heartbeatConnection = RunService.Heartbeat:Connect(function()
						local now = os.clock()

						if now - v65 >= 0.2 then
							v65 = now
							placeInvite()
						end
					end)
				end

				if v61 then
					v61:open()
				else
					popIn(rankedInvite)
				end

				if v62 then
					if v63 then
						v63:Cancel()
					end

					v62.Size = UDim2.fromScale(1, 1)
					local tween = TweenService:Create(v62, TweenInfo.new(30, Enum.EasingStyle.Linear), {
						Size = UDim2.fromScale(0, 1)
					})
					v63 = tween
					tween:Play()
				end

				task.delay(30, function()
					if count2 == v64 then
						hideInvite() -- inferred equivalent call
					end
				end)
			end
		end
	end)

	local count3 = 0
	Net:Connect(Ranked.RESULT, function(data)
		if type(data) ~= "table" or not rankedResult then
			return
		end

		local v64 = Ranked.clean(data.after)
		local v65 = child(rankedResult, "Line")
		local v66 = child(v65, "Points")
		setText(v66, data.won and "WIN" or data.draw and "DRAW" or "LOSS") -- inferred equivalent call

		if v66 then
			local color7

			if data.won then
				color7 = Color3.fromHex("128a55")
			elseif data.draw or data.spared then
				color7 = Color3.fromHex("6b655a")
			else
				color7 = Color3.fromHex("c0392b")
			end

			v66.TextColor3 = color7
		end

		paintCrest(child(v65, "Badge"), v64.r)
		local v67 = child(v65, "Bar")
		show(child(v67, "Up"), false) -- inferred equivalent call
		show(child(v67, "Down"), false) -- inferred equivalent call
		local v68

		if data.change == "up" then
			v68 = Ranked.UP_WINS
		else
			v68 = v64.w
		end

		local v69 = child(v67, "Fill")

		if v69 then
			v69.Size = UDim2.fromScale(math.clamp(v68 / Ranked.UP_WINS, 0, 1), 1)
		end

		setText(child(v65, "Value"), string.format("%d/%d", v68, Ranked.UP_WINS)) -- inferred equivalent call
		local name = Ranked.name(v64.r)

		local v70 = child(v65, "Left")
		local v71

		if data.change == nil then
			if data.spared == true then
				v71 = not data.won
			else
				v71 = false
			end
		else
			v71 = true
		end

		show(v70, v71) -- inferred equivalent call

		if data.spared and not data.won then
			setText(v70, "NOT COUNTED") -- inferred equivalent call
			setText(child(rankedResult, "League"), "YOUR TEAM HAD FEWER PLAYERS") -- inferred equivalent call
		elseif data.change == "up" then
			setText(v70, "RANKED UP") -- inferred equivalent call
			setText(child(rankedResult, "League"), string.format("UP TO %s!", name)) -- inferred equivalent call
		elseif data.change == "down" then
			setText(v70, "NEW RUN") -- inferred equivalent call
			setText(child(rankedResult, "League"), string.format("DOWN TO %s", name)) -- inferred equivalent call
		elseif data.change == "hold" then
			setText(v70, "NEW RUN") -- inferred equivalent call
			setText(child(rankedResult, "League"), string.format("%s HELD, A NEW RUN OF 6 STARTS", name)) -- inferred equivalent call
		else
			local v72 = child(rankedResult, "League")
			local v73 = Ranked.RUN - v64.n
			setText(v72, string.format(v73 == 1 and "%d MATCH LEFT" or "%d MATCHES LEFT", v73)) -- inferred equivalent call
		end

		local v72 = math.clamp(
			math.floor((not rankedResult.Parent and 720 or rankedResult.Parent.AbsoluteSize.Y) * 0.042),
			24,
			40
		)
		rankedResult.Size = UDim2.fromOffset(v72 * 17, (math.floor(v72 * 2.5)))
		rankedResult.Position = UDim2.fromScale(
			0.5,
			workspace:GetAttribute(Ranked.MATCH_ATTR) == "8v8" and 0.345 or 0.2
		)
		count3 += 1
		local v73 = count3
		popIn(rankedResult)
		task.delay(9, function()
			if count3 == v73 and rankedResult then
				rankedResult.Visible = false
			end
		end)
	end)

	Net:Connect(Ranked.STATE, function(p)
		setState(p) -- inferred equivalent call

		if v25 then
			renderInvites()
		end
	end)

	for _, v64 in { Ranked.ON_ATTR, Ranked.NEW_ATTR } do
		ReplicatedStorage:GetAttributeChangedSignal(v64):Connect(function()
			if ReplicatedStorage:GetAttribute(Ranked.ON_ATTR) == true and not v22 then
				task.spawn(function()
					local v65, v66 = ask("state")

					if v65 then
						setState(v66) -- inferred equivalent call
					end
				end)
			end

			fn()
		end)
	end

	Players.PlayerAdded:Connect(function()
		if v25 then
			renderInvites()
		end
	end)
	Players.PlayerRemoving:Connect(function()
		if v25 then
			task.defer(renderInvites)
		end
	end)

	local function pollQueue(now: number)
		if not v30 and v22 and on() then -- inferred equivalent call
			local search = v22.search

			if not flag2 and (not search or search.found) then
				return
			end

			local mode

			if search and search.mode then
				mode = search.mode
			else
				mode = v22.party and v22.party.mode or "4v4"
			end

			if now - (v29[mode] or -1e999) < 10 then
				return
			end

			v30 = true
			v29[mode] = now
			task.spawn(function()
				local v64, v65 = ask("queue", mode)
				v30 = false

				if v64 and type(v65) == "table" and type(v65.n) == "number" then
					v28[mode] = {
						n = math.max(0, (math.floor(v65.n))),
						more = v65.more == true
					}
					fn()
				elseif not v64 then
					v29[mode] = os.clock() - 10 + 2.5
				end
			end)
		end
	end

	local v64 = 0
	RunService.Heartbeat:Connect(function()
		if flag2 and not v5:isOpen() then
			onClosed()
		end

		local now = os.clock()

		if now - v64 < 0.25 then
			return
		end

		v64 = now
		pollQueue(now)

		if v22 and (v22.search or flag2) then
			if flag2 then
				renderWindow()

				if v25 then
					show(child(v10, "Invite"), false) -- inferred equivalent call

					if now - v38 > 20 then
						readFriends() -- inferred equivalent call
					end
				end
			end

			renderStrip()
		end
	end)

	task.spawn(function()
		if ReplicatedStorage:GetAttribute(Ranked.ON_ATTR) == true then
			local v65, v66 = ask("state")

			if v65 then
				setState(v66) -- inferred equivalent call
			end
		end

		renderTile()
	end)
end

return Ranked2