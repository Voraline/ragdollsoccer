local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Practice = require((Game:WaitForChild("Practice")))

local defend = Practice.DEFEND

local DefendDrill = {
	ROWS = {
		"DefendTitle",
		"DefendKinds",
		"LevelTitle",
		"DefendLevel",
		"DefendKeeper",
		"DefendScoreTitle",
		"DefendScore",
		"DefendStreak",
		"DefendTip"
	},
	POP_IN = 0.22,
	POP_HOLD = 1.25,
	POP_OUT = 0.35,
	SHINE_TIME = 0.5,
	BUMP = 1.3,
	BUMP_TIME = 0.35
}

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("171512")
local color4 = Color3.fromHex("FF6B5B")
local color5 = Color3.fromHex("B9B2A6")
local color6 = Color3.fromHex("FFF0D2")

local colorSequence = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("EAEEEC"))
local colorSequence2 = ColorSequence.new(Color3.fromHex("EA979A"), Color3.fromHex("D42E34"))

local function me() -- 8 equivalent calls inferred from this helper
	return Players.LocalPlayer
end

local function kindsOn()
	local attribute = me():GetAttribute(defend.Kinds) -- inferred equivalent call
	local result = {}
	local v = false

	if type(attribute) == "string" then
		for k in string.gmatch(attribute, "[^,]+") do
			if not Practice.DEFEND_LABEL[k] then
				continue
			end

			result[k] = true
			v = true
		end
	end

	if not v then
		for _, v2 in Practice.DEFEND_KINDS do
			result[v2] = true
		end
	end

	return result
end

local function levelOf() -- 2 equivalent calls inferred from this helper
	local attribute = me():GetAttribute(defend.Level) -- inferred equivalent call

	if type(attribute) == "string" and Practice.LEVEL_LABEL[attribute] then
		return attribute
	end

	return "Medium"
end

local function count(attributeName: string) -- 3 equivalent calls inferred from this helper
	local attribute = me():GetAttribute(attributeName) -- inferred equivalent call
	return if type(attribute) == "number" then attribute else 0
end

local function lastResult()
	local attribute = me():GetAttribute(defend.Result) -- inferred equivalent call

	if type(attribute) ~= "string" then
		return nil, nil, nil
	end

	local v, v2, v3 = string.match(attribute, "^(%d+)|(%a+)|(.+)$")
	return tonumber(v), v2, v3
end

local function startHud(gui, notice)
	local localPlayer = me() -- inferred equivalent call
	local defendPop = gui:FindFirstChild("DefendPop")
	local defendScore = gui:FindFirstChild("DefendScore")
	local label = defendPop and defendPop:FindFirstChild("Label", true)
	local fill = defendPop and defendPop:FindFirstChild("Fill", true)
	local uiGradient = fill and fill:FindFirstChildOfClass("UIGradient")
	local shine = defendPop and defendPop:FindFirstChild("Shine", true)
	local uiGradient2 = shine and shine:FindFirstChildOfClass("UIGradient")
	local uiScale = defendPop and defendPop:FindFirstChildOfClass("UIScale")
	local stopsValue = defendScore and defendScore:FindFirstChild("StopsValue", true)
	local goalsValue = defendScore and defendScore:FindFirstChild("GoalsValue", true)

	local function bump(instance)
		local uiScale2 = instance and instance:FindFirstChildOfClass("UIScale")

		if uiScale2 then
			uiScale2.Scale = DefendDrill.BUMP
			TweenService:Create(
				uiScale2,
				TweenInfo.new(DefendDrill.BUMP_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()
		end
	end
	local v = {}
	local function showValue(p, attributeName: string) -- 2 equivalent calls inferred from this helper
		local v2 = count(attributeName) -- inferred equivalent call

		if p then
			p.Text = tostring(v2)

			if v[attributeName] and v[attributeName] < v2 then
				bump(p)
			end
		end

		v[attributeName] = v2
	end
	local function showBoard() -- 1 equivalent call inferred from this helper
		if defendScore then
			defendScore.Visible = Practice.defending()
		end

		showValue(stopsValue, defend.Stops) -- inferred equivalent call
		showValue(goalsValue, defend.Goals) -- inferred equivalent call
	end

	for _, v2 in { defend.Stops, defend.Goals, defend.On } do
		localPlayer:GetAttributeChangedSignal(v2):Connect(showBoard)
	end

	showBoard() -- inferred equivalent call
	local count2 = 0
	local function showPop(p: string, text: string)
		if not (defendPop and label) then
			notice(text, 1.6)
			return
		end

		local canvasGroup = defendPop
		count2 += 1
		local v2 = count2
		label.Text = text

		local v3 = p == "goal" or p == "foul"
		local textColor = if v3 then color2 else color3
		label.TextColor3 = textColor

		if fill then
			local backgroundColor

			if p == "stop" then
				backgroundColor = color
			elseif v3 then
				backgroundColor = Color3.new(1, 1, 1)
			else
				backgroundColor = color2
			end

			fill.BackgroundColor3 = backgroundColor
		end

		if uiGradient then
			local color7 = if v3 then colorSequence2 else colorSequence
			uiGradient.Color = color7
			uiGradient.Rotation = v3 and 0 or 90
		end

		if uiGradient2 then
			uiGradient2.Offset = Vector2.new(-1, 0)
			TweenService:Create(
				uiGradient2,
				TweenInfo.new(
					DefendDrill.SHINE_TIME,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.InOut,
					0,
					false,
					DefendDrill.POP_IN * 0.5
				),
				{ Offset = Vector2.new(1, 0) }
			):Play()
		end

		local v4

		if canvasGroup:IsA("CanvasGroup") then
			v4 = canvasGroup
		else
			v4 = nil
		end

		if v4 then
			v4.GroupTransparency = 1
		end

		if uiScale then
			uiScale.Scale = 0.7
			TweenService:Create(
				uiScale,
				TweenInfo.new(DefendDrill.POP_IN, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()
		end

		if v4 then
			TweenService:Create(
				v4,
				TweenInfo.new(DefendDrill.POP_IN * 0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ GroupTransparency = 0 }
			):Play()
		end

		canvasGroup.Visible = true
		task.delay(DefendDrill.POP_IN + DefendDrill.POP_HOLD, function()
			if v2 ~= count2 then
				return
			end

			if not v4 then
				canvasGroup.Visible = false

				return
			end

			local tween = TweenService:Create(
				v4,
				TweenInfo.new(DefendDrill.POP_OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ GroupTransparency = 1 }
			)
			tween.Completed:Once(function()
				if v2 == count2 then
					canvasGroup.Visible = false
				end
			end)
			tween:Play()
		end)
	end

	local v2 = nil
	local function onResult(flag: boolean)
		local attribute = me():GetAttribute(defend.Result) -- inferred equivalent call
		local v3, v4, v5

		if type(attribute) == "string" then
			local v6
			v6, v3, v4 = string.match(attribute, "^(%d+)|(%a+)|(.+)$")
			v5 = tonumber(v6)
		end

		if not (v5 and v3 and v4) then
			v2 = 0
			return
		end

		local v6 = v2
		v2 = v5

		if flag or v6 and v5 <= v6 or not Practice.defending() then
			return
		end

		showPop(v3, v4)
	end
	localPlayer:GetAttributeChangedSignal(defend.Result):Connect(function()
		local attribute = Players.LocalPlayer:GetAttribute(defend.Result)
		local v3, v4, v5

		if type(attribute) == "string" then
			local v6
			v6, v3, v4 = string.match(attribute, "^(%d+)|(%a+)|(.+)$")
			v5 = tonumber(v6)
		end

		if not (v5 and v3 and v4) then
			v2 = 0
			return
		end

		local v6 = v2
		v2 = v5

		if not (v6 and v5 <= v6) then
			if not Practice.defending() then
				return
			end

			showPop(v3, v4)
		end
	end)
	local attribute = Players.LocalPlayer:GetAttribute(defend.Result)
	local v3, v4, v5

	if type(attribute) == "string" then
		local v6
		v6, v3, v4 = string.match(attribute, "^(%d+)|(%a+)|(.+)$")
		v5 = tonumber(v6)
	end

	v2 = if v5 and v3 and v4 then v5 else 0
end

function DefendDrill.start(data)
	local localPlayer = me() -- inferred equivalent call
	local body = data.body
	startHud(data.gui, data.notice)

	local defendKinds = body:FindFirstChild("DefendKinds")
	local chipsByChildName = {}

	for _, childName in Practice.DEFEND_KINDS do
		local chip = data.chip(defendKinds and defendKinds:FindFirstChild(childName), function()
			local v = kindsOn()
			local count2 = 0

			for _ in v do
				count2 += 1
			end

			if v[childName] and count2 <= 1 then
				data.notice("Keep at least one kind of attack on.")
				return
			end

			data.paint(chipsByChildName[childName], not v[childName], true)
			data.send("DefendKind", childName, not v[childName])
		end)

		if chip then
			chipsByChildName[childName] = chip
		end
	end

	local function showKinds(flag: boolean)
		local v = kindsOn()

		for k, v2 in chipsByChildName do
			data.paint(v2, v[k] == true, flag)
		end
	end
	localPlayer:GetAttributeChangedSignal(defend.Kinds):Connect(function()
		showKinds(true)
	end)
	showKinds(false)

	local defendLevel = body:FindFirstChild("DefendLevel")
	local chipsByChildName2 = {}

	for _, childName in Practice.DEFEND_LEVELS do
		local chip = data.chip(defendLevel and defendLevel:FindFirstChild(childName), function()
			if levelOf() ~= childName then -- inferred equivalent call
				for k, v in chipsByChildName2 do
					data.paint(v, k == childName, true)
				end

				data.send("DefendLevel", childName)
			end
		end)

		if chip then
			chipsByChildName2[childName] = chip
		end
	end

	local function showLevel(flag: boolean) -- 2 equivalent calls inferred from this helper
		local v = levelOf() -- inferred equivalent call

		for k, v2 in chipsByChildName2 do
			data.paint(v2, k == v, flag)
		end
	end
	localPlayer:GetAttributeChangedSignal(defend.Level):Connect(function()
		showLevel(true) -- inferred equivalent call
	end)
	showLevel(false) -- inferred equivalent call
	local defendKeeper = body:FindFirstChild("DefendKeeper")
	local toggle = defendKeeper and defendKeeper:FindFirstChild("Toggle")

	if toggle and toggle:IsA("GuiButton") then
		local knob = toggle:FindFirstChild("Knob")
		local state = toggle:FindFirstChild("State")
		local v

		if knob then
			v = knob.BackgroundColor3
		else
			v = color2
		end

		local function show(flag: boolean)
			if knob then
				knob.Position = UDim2.fromScale(flag and 0.5 or 0.04, knob.Position.Y.Scale)
				local backgroundColor = if flag then color else v
				knob.BackgroundColor3 = backgroundColor
			end

			if state then
				state.Text = flag and "ON" or "OFF"
				state.Position = UDim2.fromScale(flag and 0.25 or 0.75, state.Position.Y.Scale)
			end
		end
		data.bind(toggle, function()
			local v2 = localPlayer:GetAttribute(defend.Keeper) ~= false
			show(not v2)
			data.send("DefendKeeper", not v2)
		end)
		localPlayer:GetAttributeChangedSignal(defend.Keeper):Connect(function()
			show(localPlayer:GetAttribute(defend.Keeper) ~= false)
		end)
		show(localPlayer:GetAttribute(defend.Keeper) ~= false)
	end

	local defendScore = body:FindFirstChild("DefendScore")
	local stopsValue = defendScore and defendScore:FindFirstChild("StopsValue", true)
	local goalsValue = defendScore and defendScore:FindFirstChild("GoalsValue", true)
	data.bind(defendScore and defendScore:FindFirstChild("Clear"), function()
		data.send("DefendScore")
	end)
	local function showScore() -- 1 equivalent call inferred from this helper
		if stopsValue then
			stopsValue.Text = tostring(count(defend.Stops)) -- inferred equivalent call
		end

		if goalsValue then
			goalsValue.Text = tostring(count(defend.Goals)) -- inferred equivalent call
		end
	end
	localPlayer:GetAttributeChangedSignal(defend.Stops):Connect(showScore)
	localPlayer:GetAttributeChangedSignal(defend.Goals):Connect(showScore)
	showScore() -- inferred equivalent call
	local defendStreak = body:FindFirstChild("DefendStreak")
	local guiObjects = {}

	for i = 1, 20 do
		local guiObject = defendStreak and defendStreak:FindFirstChild("Dot" .. i, true)

		if guiObject and guiObject:IsA("GuiObject") then
			table.insert(guiObjects, guiObject)
		else
			break
		end
	end

	local v = {}
	local v2 = nil
	local function showStreak()
		for k, v3 in guiObjects do
			local v4 = v[#v - #guiObjects + k]
			local backgroundColor

			if v4 == "stop" then
				backgroundColor = color
			elseif v4 == "goal" or v4 == "foul" then
				backgroundColor = color4
			elseif v4 == "save" or v4 == "miss" then
				backgroundColor = color5
			else
				backgroundColor = color6
			end

			v3.BackgroundColor3 = backgroundColor
		end
	end
	local function onResult(flag: boolean) -- 1 equivalent call inferred from this helper
		local attribute = me():GetAttribute(defend.Result) -- inferred equivalent call
		local v3, v4

		if type(attribute) == "string" then
			local v5, _
			v5, v3, _ = string.match(attribute, "^(%d+)|(%a+)|(.+)$")
			v4 = tonumber(v5)
		end

		if v4 and v3 then
			if not flag and v2 and v2 < v4 then
				table.insert(v, v3)

				while #v > #guiObjects do
					table.remove(v, 1)
				end

				showStreak()
			end

			v2 = v4
		else
			table.clear(v)
			v2 = 0
			showStreak()
		end
	end
	localPlayer:GetAttributeChangedSignal(defend.Result):Connect(function()
		onResult(false)
	end)
	onResult(true) -- inferred equivalent call
	showStreak()

	local defendTip = body:FindFirstChild("DefendTip")
	local hint = defendTip and defendTip:FindFirstChild("Hint")
	return {
		refresh = function(p: string)
			if hint then
				hint.Text = p == "Touch" and "Tap RESET for a new attack"
					or p == "Gamepad" and "Press D-pad right for a new attack"
					or "Press R for a new attack"
			end
		end
	}
end

return DefendDrill