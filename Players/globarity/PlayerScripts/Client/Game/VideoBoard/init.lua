local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local BodyLook = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("BodyLook")))

local VideoBoard = {
	STADIUM = "ProStadium",
	SCREEN_PART = "VideoBoard_Glow",
	YARD = { "StadiumBackground", "Scoreboard", "ScoreboardScreen" },
	HEIGHT_PX = 480,
	STATE = "StadiumBoard",
	PRO_STATE = "ProState",
	GOAL_REMOTE = "GoalPopup",
	OUT = 0.06,
	CHECK = 0.25,
	BANNER_SHOW = 4,
	TICKER_IDLE = "8V8 PRO MATCH",
	SCORER_AT = 3.35,
	SCORER_SHOW = 9,
	NO_SCORER_HOLD = 3,
	OWN_GOAL_TEXT = "OWN GOAL",
	BODY_FOV = 22,
	BODY_FROM = 0.48,
	BODY_TURN = 0.2792526803190927,
	BODY_PUSH = 0.07,
	FOLD_IN = 0.55,
	FOLD_TIME = 0.6
}

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")
local v = { Blue = Color3.fromHex("3454DA"), Red = Color3.fromHex("D42E34") }
local v2 = { x = color3, o = Color3.fromHex("E5484D"), ["-"] = Color3.fromHex("4A463E") }
local color4 = Color3.new(1, 1, 1)

local LocalPlayer = Players.LocalPlayer
local v3 = {}
local count = 0

local function find(instance, items) -- 10 equivalent calls inferred from this helper
	for _, childName in items do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(label, items, text: string) -- 10 equivalent calls inferred from this helper
	for _, childName in items do
		label = label and label:FindFirstChild(childName)
	end

	if label and label:IsA("TextLabel") and label.Text ~= text then
		label.Text = text
	end
end

local function tween(p, instance, duration: number, goal, p2, p3, value: number?, value2: number?, flag: boolean?)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(
			duration,
			p2 or Enum.EasingStyle.Quad,
			p3 or Enum.EasingDirection.Out,
			value or 0,
			flag == true,
			value2 or 0
		),
		goal
	)

	tween2:Play()
	table.insert(p.tweens, tween2)
	return tween2
end

local function stopTweens(p) -- 3 equivalent calls inferred from this helper
	for _, tween2 in p.tweens do
		tween2:Cancel()
	end

	table.clear(p.tweens)
end

local v4 = nil
local function clubSides()
	if v4 ~= nil then
		return v4 or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage2:FindFirstChild("Shared")
	local Game = Shared and Shared:FindFirstChild("Game")
	local clubSides2 = Game and Game:FindFirstChild("ClubSides")
	local v5

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v5 = require(clubSides2)
	else
		v5 = false
	end

	v4 = v5

	return v4 or nil
end

local function stateAttr(attributeName: string) -- 13 equivalent calls inferred from this helper
	local child = ReplicatedStorage:FindFirstChild(VideoBoard.STATE)
	return child and child:GetAttribute(attributeName)
end

local function proAttr(attributeName: string) -- 8 equivalent calls inferred from this helper
	local child = ReplicatedStorage:FindFirstChild(VideoBoard.PRO_STATE)
	return child and child:GetAttribute(attributeName)
end

local function scoreOf(p: string)
	local v5 = stateAttr(p .. "Score") -- inferred equivalent call

	if v5 == nil then
		return "0"
	end

	return (tostring(v5))
end

local function side(value: string)
	local v5 = clubSides()
	local v6

	if v5 and v5.nameOf then
		v6 = v5.nameOf(value)
	else
		v6 = workspace:GetAttribute("Club" .. value .. "Name")
	end

	local attribute = workspace:GetAttribute("Club" .. value .. "Color")
	local v7

	if type(v6) == "string" and v6 ~= "" then
		v7 = typeof(attribute) == "Color3"
	else
		v7 = false
	end

	if v7 then
		return string.upper(v6), attribute, true
	end

	return string.upper(value), v[value] or v.Blue, false
end

local function isLight(color5: Color3): boolean -- 2 equivalent calls inferred from this helper
	return 0.299 * color5.R + 0.587 * color5.G + 0.114 * color5.B > 0.62
end

local function backOf(team: string) -- 2 equivalent calls inferred from this helper
	local _, v5 = side(team)

	if isLight(v5) then -- inferred equivalent call
		return (v5:Lerp(color, 0.7))
	end

	return v5
end

local function minuteText()
	local v5 = stateAttr("ClockStart") -- inferred equivalent call
	local v6 = stateAttr("MinuteLength") -- inferred equivalent call
	local v7 = stateAttr("ClockEnd") -- inferred equivalent call

	if typeof(v5) ~= "number" or typeof(v6) ~= "number" or v6 <= 0 then
		return nil
	end

	if typeof(v7) ~= "number" then
		v7 = workspace:GetServerTimeNow()
	end

	local v8 = math.max(0, (math.floor((v7 - v5) / v6 * 60 + 0.01)))
	return string.format("%d'", v8 // 60)
end

local function halfText(): string -- 1 equivalent call inferred from this helper
	local v5 = proAttr("Phase") -- inferred equivalent call

	if v5 == "HalfTime" then
		return "HALF-TIME"
	elseif v5 == "FullTime" then
		return "FULL TIME"
	elseif v5 == "Shootout" then
		return "PENALTIES"
	elseif v5 == "Review" then
		return "VAR CHECK"
	end

	if typeof(v5) ~= "string" or v5 == "Off" then
		return ""
	end

	if proAttr("Half") == 2 then -- inferred equivalent call
		return "2ND HALF"
	end

	return "1ST HALF"
end

local function tickerText()
	local v5 = proAttr("Banner") -- inferred equivalent call
	local v6 = proAttr("BannerSub") -- inferred equivalent call
	local v7 = proAttr("BannerAt") -- inferred equivalent call

	if
		type(v5) == "string"
		and v5 ~= ""
		and type(v7) == "number"
		and workspace:GetServerTimeNow() - v7 < VideoBoard.BANNER_SHOW
	then
		local v8 = proAttr("BannerSubPattern") -- inferred equivalent call
		local v9

		if type(v8) == "string" and type(v6) == "string" and v6 ~= "" then
			v9 = clubSides()
		end

		if v9 then
			local Unpack, v10 = v9.unpack(v8)
			return v9.fill(v5, {}) .. " - " .. v9.fill(Unpack or "", v10), true
		end

		if type(v6) == "string" and v6 ~= "" then
			v5 ..= " - " .. v6
		end

		return v5, false
	else
		local v8 = stateAttr("Status") -- inferred equivalent call
		local v9 = stateAttr("StatusPattern") -- inferred equivalent call
		local v10

		if type(v9) == "string" and type(v8) == "string" and v8 ~= "" then
			v10 = clubSides()
		end

		if v10 then
			local Unpack, v11 = v10.unpack(v9)
			return v10.fill(Unpack or "", v11), true
		end

		if type(v8) ~= "string" or v8 == "" then
			v8 = VideoBoard.TICKER_IDLE
		end

		return v8, false
	end
end

local function showKicks(parent, value: string, flag: boolean)
	if not parent then
		return
	end

	local v5 = parent:FindFirstChildOfClass("UIListLayout")

	if not v5 then
		v5 = Instance.new("UIListLayout")
		v5.FillDirection = Enum.FillDirection.Horizontal
		v5.VerticalAlignment = Enum.VerticalAlignment.Center
		v5.Padding = UDim.new(0.02, 0)
		v5.SortOrder = Enum.SortOrder.LayoutOrder
		v5.Parent = parent
	end

	local horizontalAlignment

	if flag then
		horizontalAlignment = Enum.HorizontalAlignment.Right
	else
		horizontalAlignment = Enum.HorizontalAlignment.Left
	end

	v5.HorizontalAlignment = horizontalAlignment

	local v6 = math.max(5, #value)

	local v7 = {}

	for i = math.max(1, v6 - 4), v6 do
		v7[#v7 + 1] = not (i <= #value) and "-" or string.sub(value, i, i)
	end

	for _, frame in parent:GetChildren() do
		if not frame:IsA("Frame") or tonumber(frame.Name) then
			continue
		end

		frame:Destroy()
	end

	for k, v8 in v7 do
		local parent2 = parent:FindFirstChild((tostring(k)))

		if not parent2 then
			parent2 = Instance.new("Frame")

			parent2.Name = tostring(k)
			parent2.Size = UDim2.fromScale(0.85, 0.85)
			parent2.SizeConstraint = Enum.SizeConstraint.RelativeYY
			parent2.BorderSizePixel = 0
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Color = color2
			uiStroke.Thickness = 4
			uiStroke.Parent = parent2
			parent2.Parent = parent
		end

		if flag then
			k = -k
		end

		parent2.LayoutOrder = k
		parent2.BackgroundColor3 = v2[v8] or v2["-"]
	end

	for _, frame in parent:GetChildren() do
		local name = tonumber(frame.Name)

		if frame:IsA("Frame") and name and #v7 < name then
			frame:Destroy()
		end
	end
end

local v5 = nil
local v6 = {}
local function refresh(data)
	local v7 = data.gui:FindFirstChild("Score")

	if not v7 then
		return
	end

	local v8 = stateAttr("BlueScore") -- inferred equivalent call
	local blue = v8 == nil and "0" or tostring(v8)
	local v9 = stateAttr("RedScore") -- inferred equivalent call
	local red = v9 == nil and "0" or tostring(v9)

	if data.shown == "Score" then
		setText(v7, { "Board", "BlueScore", "Label" }, blue) -- inferred equivalent call
		setText(v7, { "Board", "RedScore", "Label" }, red) -- inferred equivalent call
		local scores = data.scores
		local scores2 = data.scores
		scores.Blue = blue
		scores2.Red = red
	end

	local v10 = clubSides()
	local v11 = v5

	if v10 and v11 and (v10.on() or v6[data]) then
		v6[data] = v10.on() or nil
		local v12 = v7

		for _, childName in { "Board", "Blue" } do
			v12 = v12 and v12:FindFirstChild(childName)
		end

		v11(v12, "Blue")
		local v13 = v7

		for _, childName in { "Board", "Red" } do
			v13 = v13 and v13:FindFirstChild(childName)
		end

		v11(v13, "Red")
	end

	local text = minuteText()

	if text then
		setText(v7, { "Clock", "Label" }, text) -- inferred equivalent call
	end

	local v12 = stateAttr("Stoppage") -- inferred equivalent call
	local v13 = v7

	for _, childName in { "Stoppage" } do
		v13 = v13 and v13:FindFirstChild(childName)
	end

	local v14 = proAttr("Phase") == "Shootout" -- inferred equivalent call

	if v13 then
		v13.Visible = typeof(v12) == "number" and v12 > 0 and not v14

		if v13.Visible then
			setText(v13, { "Label" }, "+" .. tostring(v12)) -- inferred equivalent call
		end
	end

	local v15 = v7

	for _, childName in { "Clock" } do
		v15 = v15 and v15:FindFirstChild(childName)
	end

	if v15 then
		v15.Visible = not v14
	end

	local v16 = v7

	for _, childName in { "Shootout" } do
		v16 = v16 and v16:FindFirstChild(childName)
	end

	if v16 then
		local v17 = proAttr("Shootout") -- inferred equivalent call
		v16.Visible = v14 and type(v17) == "string"

		if v16.Visible then
			local v18 = string.match(v17, "Blue:([xo%-]*)") or ""
			local v19 = string.match(v17, "Red:([xo%-]*)") or ""
			showKicks(v16:FindFirstChild("Blue"), v18, true)
			showKicks(v16:FindFirstChild("Red"), v19, false)
		end
	end

	local text2 = halfText() -- inferred equivalent call
	local v17 = v7

	for _, childName in { "Half" } do
		v17 = v17 and v17:FindFirstChild(childName)
	end

	if v17 then
		v17.Visible = text2 ~= ""
		setText(v17, { "Label" }, text2) -- inferred equivalent call
	end

	local text3, v18 = tickerText()

	for _, childName in { "Ticker" } do
		v7 = v7 and v7:FindFirstChild(childName)
	end

	if v7 then
		v7.Visible = text3 ~= ""
		local label = v7

		for _, childName in { "Label" } do
			label = label and label:FindFirstChild(childName)
		end

		if label and label:IsA("TextLabel") and (v18 or label:GetAttribute("ClubSidesOwn")) then
			label.AutoLocalize = not v18
			label:SetAttribute("ClubSidesOwn", v18 and true or nil)
		end

		setText(v7, { "Label" }, text3) -- inferred equivalent call
	end
end

local function refreshAll() -- 1 equivalent call inferred from this helper
	for _, v7 in v3 do
		refresh(v7)
	end
end

local function sheetLayout()
	local function fn(attributeName: string, vector2) -- 7 equivalent calls inferred from this helper
		local attribute = script:GetAttribute(attributeName)
		return if attribute == nil then vector2 else attribute
	end

	return {
		fps = fn("StingFps", 24), -- inferred equivalent call
		frames = fn("StingFrames", 72), -- inferred equivalent call
		cols = fn("StingCols", 2), -- inferred equivalent call
		rows = fn("StingRows", 4), -- inferred equivalent call
		cell = fn("StingCell", Vector2.new(512, 256)), -- inferred equivalent call
		size = fn("StingSize", Vector2.new(500, 230)), -- inferred equivalent call
		pad = fn("StingPad", Vector2.new(6, 13)) -- inferred equivalent call
	}
end

local function stingFrame(state, value: number)
	local v7 = sheetLayout()
	local v8 = v7.cols * v7.rows
	local v9 = math.clamp(value, 0, v7.frames - 1)
	local sheet3 = v9 // v8 + 1
	local v10 = v9 % v8
	local sheet = state.sheets[sheet3]

	if not sheet then
		return
	end

	if state.sheet ~= sheet3 then
		for k, sheet2 in state.sheets do
			sheet2.Visible = k == sheet3
		end

		state.sheet = sheet3
	end

	sheet.ImageRectOffset = Vector2.new(v10 % v7.cols * v7.cell.X + v7.pad.X, v10 // v7.cols * v7.cell.Y + v7.pad.Y)
	sheet.ImageRectSize = v7.size
end

local function hideSting(state) -- 3 equivalent calls inferred from this helper
	for _, sheet in state.sheets do
		sheet.Visible = false
	end

	state.sheet = 0
end

local function root(p) -- 6 equivalent calls inferred from this helper
	return p.gui
end

local function show(p, shown: string)
	for _, childName in { "Score", "Goal", "Scorer" } do
		local guiObject = root(p):FindFirstChild(childName) -- inferred equivalent call

		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		local visible

		if childName == shown then
			visible = not p.overlay or childName ~= "Score"
		else
			visible = false
		end

		guiObject.Visible = visible
	end

	p.shown = shown
end

local function wipe(state, team: string, fn, alive)
	local wipe2 = root(state):FindFirstChild("Wipe") -- inferred equivalent call

	if not wipe2 then
		fn()
		return
	end

	local band = wipe2:FindFirstChild("Band")

	if band then
		local _, backgroundColor = side(team)
		band.BackgroundColor3 = backgroundColor
	end

	wipe2.Visible = true
	wipe2.Position = UDim2.fromScale(-1.4, 0.5)
	tween(state, wipe2, 0.28, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()

	if not alive() then
		return
	end

	fn()
	tween(state, wipe2, 0.32, { Position = UDim2.fromScale(2.4, 0.5) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out).Completed:Wait()
	wipe2.Visible = false
end

local function bump(state, team: string)
	local v7 = root(state):FindFirstChild("Score") -- inferred equivalent call

	for _, childName in { "Board", team .. "Score" } do
		v7 = v7 and v7:FindFirstChild(childName)
	end

	local uiScale = v7 and v7:FindFirstChildOfClass("UIScale")

	if uiScale then
		uiScale.Scale = 1.3
		tween(state, uiScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	for _, childName in { "Fill" } do
		v7 = v7 and v7:FindFirstChild(childName)
	end

	if v7 then
		v7.BackgroundColor3 = color3
		tween(state, v7, 0.9, { BackgroundColor3 = color4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, 0.2)
	end
end

local function base(instance, attributeName: string, p) -- 7 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)

	if attribute ~= nil then
		return attribute
	end

	instance:SetAttribute(attributeName, p)
	return p
end

local v7 = nil
local function popup()
	if v7 ~= nil then
		return v7 or nil
	end

	local goalPopup = script.Parent and script.Parent:FindFirstChild("GoalPopup")
	local success, result

	if goalPopup and goalPopup:IsA("ModuleScript") then
		success, result = pcall(require, goalPopup)
	else
		success = false
	end

	if not success or type(result) ~= "table" then
		result = false
	end

	v7 = result

	return v7 or nil
end

local v8 = nil
local function rig()
	if v8 ~= nil then
		return v8 or nil
	end

	local moduleScript = find(ReplicatedStorage, { "Shared", "Game", "MannequinRig" }) -- inferred equivalent call
	local success, result

	if moduleScript and moduleScript:IsA("ModuleScript") then
		success, result = pcall(require, moduleScript)
	else
		success = false
	end

	if not success or type(result) ~= "table" then
		result = false
	end

	v8 = result

	return v8 or nil
end

local function smoothstep(value: number) -- 3 equivalent calls inferred from this helper
	local v9 = math.clamp(value, 0, 1)
	return v9 * v9 * (3 - v9 * 2)
end

local v9 = {
	RightElbow = { 0, 0.5 },
	RightShoulder = { 0.08, 0.68 },
	RightWrist = { 0.2, 0.7 },
	LeftElbow = { 0.25, 0.75 },
	LeftShoulder = { 0.33, 0.95 },
	LeftWrist = { 0.45, 1 }
}

local function poseBody(pending, value: number, value2: number)
	local v10 = popup()
	local anim = pending.anim
	local v11 = (math.clamp)(value, 1 / 240, 0.05)
	anim.time += v11
	local v12 = anim:_animate(v11)

	for k, v13 in (not v10 or type(v10.FOLDED) ~= "table") and {} or v10.FOLDED do
		local v14 = v9[k]
		local v15

		if v14 then
			v15 = smoothstep((value2 - v14[1]) / (v14[2] - v14[1])) -- inferred equivalent call
		else
			v15 = smoothstep(value2) -- inferred equivalent call
		end

		if v15 > 0 then
			v12.q[k] = (v12.q[k] or CFrame.identity):Lerp(v13, v15)
		end
	end

	local skeleton = anim.skeleton
	local v13 = CFrame.Angles(0, VideoBoard.BODY_TURN, 0) * pending.root.CFrame:Inverse()

	for k, v14 in skeleton:solve(v12) do
		local part = skeleton.parts[k]

		if part then
			part.CFrame = v13 * v14
		end
	end

	BodyLook.follow(pending.model)

	for _, v14 in pending.worn do
		v14.part.CFrame = v14.on.CFrame * v14.offset
	end
end

local function makeBody(data)
	local v10 = popup()

	if not v10 then
		return nil
	end

	local playerByUserId

	if data.scorer > 0 then
		playerByUserId = Players:GetPlayerByUserId(data.scorer)
	end

	if playerByUserId and v10.bodyOf then
		local success, result = pcall(v10.bodyOf, playerByUserId)

		if success and result then
			return result
		end
	end

	if not v10.bodyFrom then
		return nil
	end

	local success, result = pcall(v10.bodyFrom, nil)

	if not (success and result) then
		return nil
	end

	local v11 = rig()

	if v11 and v11.applyColors then
		local v12

		if data.ownGoal then
			v12 = data.team == "Blue" and "Red" or "Blue"
		else
			v12 = data.team
		end

		local _, kit = side(v12)
		pcall(v11.applyColors, result.model, { Kit = kit })
	end

	return result
end

local function dropPending(p) -- 2 equivalent calls inferred from this helper
	if p.pending then
		p.pending.model:Destroy()
		p.pending = nil
	end
end

local function clearBody(state)
	if state.bodyStep then
		state.bodyStep:Disconnect()
		state.bodyStep = nil
	end

	local v10 = find(state.gui, { "Scorer", "Photo", "Fill", "Body" }) -- inferred equivalent call

	if v10 then
		v10:ClearAllChildren()
	end

	state.body = nil
end

local function showBody(state, data)
	clearBody(state)
	local viewportFrame = find(state.gui, { "Scorer", "Photo", "Fill", "Body" }) -- inferred equivalent call
	local pending = state.pending or makeBody(data)
	state.pending = nil

	if not pending then
		return
	end

	if not (viewportFrame and viewportFrame:IsA("ViewportFrame")) then
		pending.model:Destroy()
		return
	end

	for _ = 1, 36 do
		poseBody(pending, 1 / 60, 0)
	end

	poseBody(pending, 1 / 240, 1)
	local boundingBox, v10 = pending.model:GetBoundingBox()
	local minValue = 1e999
	local maxValue = -1e999

	for _, part in pending.model:GetDescendants() do
		if not (part:IsA("BasePart") and BodyLook.drawn(part)) then
			continue
		end

		minValue = math.min(minValue, part.Position.Y - part.Size.Y / 2)
		maxValue = math.max(maxValue, part.Position.Y + part.Size.Y / 2)
	end

	poseBody(pending, 1 / 240, 0)

	if maxValue < minValue then
		pending.model:Destroy()
		return
	end

	local v11 = minValue + (maxValue - minValue) * VideoBoard.BODY_FROM
	local v12 = maxValue + (maxValue - minValue) * 0.05
	local v13 = v12 - v11
	local v14 = math.max(v10.X, v10.Z) * 1.1
	local absoluteSize = viewportFrame.AbsoluteSize
	local v15 = not (absoluteSize.Y > 0) and 1 or absoluteSize.X / absoluteSize.Y
	local v16 = math.tan((math.rad(VideoBoard.BODY_FOV / 2)))
	local v17 = math.max(v13 / 2 / v16, v14 / 2 / (v16 * v15))
	local vector3 = Vector3.new(boundingBox.Position.X, (v11 + v12) / 2, boundingBox.Position.Z)
	local camera = Instance.new("Camera")
	camera.FieldOfView = VideoBoard.BODY_FOV
	camera.Parent = viewportFrame
	viewportFrame.CurrentCamera = camera
	viewportFrame.Ambient = Color3.fromRGB(165, 165, 165)
	viewportFrame.LightColor = color4
	viewportFrame.LightDirection = Vector3.new(-0.5, -1, 0.7)
	pending.model.Parent = viewportFrame
	state.body = pending
	local lastTime = os.clock()
	local v18 = lastTime
	local function place()
		local v19 = 1 - VideoBoard.BODY_PUSH * smoothstep((os.clock() - lastTime) / VideoBoard.SCORER_SHOW) -- inferred equivalent call
		camera.CFrame = CFrame.lookAt(vector3 + Vector3.new(0, -v13 * 0.06, -v17 * v19), vector3)
	end
	place()
	state.bodyStep = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local v19 = now - v18
		v18 = now

		if state.gui.Enabled then
			poseBody(pending, v19, (now - lastTime - VideoBoard.FOLD_IN) / VideoBoard.FOLD_TIME)
			place()
		end
	end)
end

local v10 = {}
local function paintSide(instance, p: string)
	local text, backgroundColor, v11 = side(p)

	if not instance then
		return
	end

	local fill = instance:FindFirstChild("Fill")
	local uiGradient = fill and fill:FindFirstChildOfClass("UIGradient")
	local label = instance:FindFirstChild("Label")

	if v11 then
		if not v10[instance] then
			local grad

			if uiGradient then
				grad = uiGradient.Color
			end

			local fill2

			if fill and fill:IsA("GuiObject") then
				fill2 = fill.BackgroundColor3
			end

			local text2

			if label and label:IsA("TextLabel") then
				text2 = label.Text
			end

			local textColor

			if label and label:IsA("TextLabel") then
				textColor = label.TextColor3
			end

			local auto

			if label and label:IsA("TextLabel") then
				auto = label.AutoLocalize
			end

			v10[instance] = {
				grad = grad,
				fill = fill2,
				text = text2,
				textColor = textColor,
				auto = auto
			}

			instance.Destroying:Connect(function()
				v10[instance] = nil
			end)
		end

		local lerped = backgroundColor:Lerp(color4, 0.5)

		if uiGradient then
			local color5

			if p == "Blue" then
				color5 = ColorSequence.new(backgroundColor, lerped)
			else
				color5 = ColorSequence.new(lerped, backgroundColor)
			end

			uiGradient.Color = color5
		elseif fill and fill:IsA("GuiObject") then
			fill.BackgroundColor3 = backgroundColor
		end

		local label2 = instance:FindFirstChild("Label")

		if label2 and label2:IsA("TextLabel") then
			local v12 = clubSides()

			if v12 and v12.on() then
				label2.AutoLocalize = false
				label2.Text = v12.tileName(text)
			else
				label2.Text = text
			end

			local textColor

			if isLight(backgroundColor:Lerp(color4, 0.25)) then -- inferred equivalent call
				textColor = color
			else
				textColor = color2
			end

			label2.TextColor3 = textColor
		end
	else
		local v12 = v10[instance]

		if v12 then
			v10[instance] = nil

			if uiGradient and v12.grad then
				uiGradient.Color = v12.grad
			elseif fill and fill:IsA("GuiObject") and v12.fill then
				fill.BackgroundColor3 = v12.fill
			end

			if label and label:IsA("TextLabel") and v12.text then
				label.Text = v12.text
				label.TextColor3 = v12.textColor or label.TextColor3

				if v12.auto ~= nil then
					label.AutoLocalize = v12.auto
				end
			end
		end
	end
end

v5 = paintSide

local function playScorer(state, data)
	local scorer = root(state):FindFirstChild("Scorer") -- inferred equivalent call

	if not scorer then
		return
	end

	local backgroundColor = backOf(data.team) -- inferred equivalent call
	local back = scorer:FindFirstChild("Back")

	if back then
		back.BackgroundColor3 = backgroundColor
	end

	local rays = scorer:FindFirstChild("Rays")

	if rays then
		rays.ImageColor3 = backgroundColor:Lerp(color4, 0.6)
		rays.Rotation = 0
		tween(state, rays, VideoBoard.SCORER_SHOW + 1, { Rotation = 22 }, Enum.EasingStyle.Linear)
	end

	local stripes = scorer:FindFirstChild("Stripes")

	if stripes then
		stripes.Position = UDim2.fromOffset(-128, -128)
		tween(
			state,
			stripes,
			2.4,
			{ Position = UDim2.fromOffset(0, 0) },
			Enum.EasingStyle.Linear,
			Enum.EasingDirection.In,
			-1
		)
	end

	local photo = scorer:FindFirstChild("Photo")
	local v11 = find(photo, { "Fill", "UIGradient" }) -- inferred equivalent call

	if v11 then
		v11.Color = ColorSequence.new(backgroundColor, backgroundColor:Lerp(color, 0.55))
	end

	local v12 = find(photo, { "Fill", "Pattern" }) -- inferred equivalent call

	if v12 then
		v12.ImageColor3 = backgroundColor:Lerp(color4, 0.5)
		local v13 = base(v12, "BasePosition", v12.Position) -- inferred equivalent call
		v12.Position = v13 + UDim2.fromScale(0.045, 0)
		tween(state, v12, VideoBoard.SCORER_SHOW + 1, {
			Position = v13 - UDim2.fromScale(0.045, 0)
		}, Enum.EasingStyle.Linear)
	end

	showBody(state, data)
	local card = scorer:FindFirstChild("Card")
	local label = find(card, { "Header", "Clip", "Goal" }) -- inferred equivalent call

	if label and label:IsA("TextLabel") then
		local text = base(label, "BaseText", label.Text) -- inferred equivalent call

		if data.ownGoal then
			text = VideoBoard.OWN_GOAL_TEXT
		end

		label.Text = text
	end

	setText(card, { "Name" }, string.upper(data.scorerName or "")) -- inferred equivalent call
	local v13 = find(card, { "Assist" }) -- inferred equivalent call

	if v13 then
		v13.Visible = data.assistName ~= nil
		v13.Text = not data.assistName and "" or "ASSISTED BY " .. string.upper(data.assistName)
	end

	local v14 = find(card, { "Header", "Minute" }) -- inferred equivalent call

	if v14 then
		v14.Visible = data.minute ~= nil
		setText(v14, { "Label" }, string.format("%d'", data.minute or 0)) -- inferred equivalent call
	end

	if photo then
		local position = base(photo, "BasePosition", photo.Position) -- inferred equivalent call
		photo.Position = position - UDim2.fromScale(0.5, 0)
		tween(state, photo, 0.5, { Position = position }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	if card then
		local position = base(card, "BasePosition", card.Position) -- inferred equivalent call
		card.Position = position + UDim2.fromScale(0.62, 0)
		tween(state, card, 0.5, { Position = position }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, 0.08)
	end

	local v15 = find(card, { "Header", "Clip" }) -- inferred equivalent call

	if v15 then
		local size = base(v15, "BaseSize", v15.Size) -- inferred equivalent call
		v15.Size = UDim2.new(0, 0, size.Y.Scale, size.Y.Offset)
		tween(state, v15, 0.4, { Size = size }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, 0.45)
	end

	local uiScale = v14 and v14:FindFirstChildOfClass("UIScale")

	if uiScale then
		uiScale.Scale = 0
		tween(state, uiScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, 0.7)
	end

	for k, childName in { "Name", "Assist" } do
		local child = card and card:FindFirstChild(childName)

		if not child then
			continue
		end

		local position = base(child, "BasePosition", child.Position) -- inferred equivalent call
		child.Position = position + UDim2.fromScale(0, 0.08)
		child.TextTransparency = 1
		tween(
			state,
			child,
			0.35,
			{ Position = position, TextTransparency = 0 },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out,
			0,
			0.55 + 0.12 * k
		)
	end
end

local function playGoal(state, p, p2: number)
	local function alive(): boolean -- 3 equivalent calls inferred from this helper
		return count == p2 and state.gui.Parent ~= nil
	end

	local function waitUntil(lastTime: number, p3: number) -- 3 equivalent calls inferred from this helper
		local v11 = p3 - (os.clock() - lastTime)

		if v11 > 0 then
			task.wait(v11)
		end

		return alive() -- inferred equivalent call
	end

	stopTweens(state) -- inferred equivalent call
	clearBody(state)

	if state.stepper then
		state.stepper:Disconnect()
		state.stepper = nil
	end

	local v11 = sheetLayout()
	local backgroundColor = backOf(p.team) -- inferred equivalent call
	local goal = root(state):FindFirstChild("Goal") -- inferred equivalent call

	if not goal then
		return
	end

	local wipe2 = root(state):FindFirstChild("Wipe") -- inferred equivalent call

	if wipe2 then
		wipe2.Visible = false
	end

	show(state, "Goal")
	local back = goal:FindFirstChild("Back")

	if back then
		back.BackgroundColor3 = backgroundColor
	end

	local rays = goal:FindFirstChild("Rays")
	local glow = goal:FindFirstChild("Glow")
	local streaks = goal:FindFirstChild("Streaks")
	local flash = goal:FindFirstChild("Flash")
	local line = goal:FindFirstChild("Line")
	local glows = goal:FindFirstChild("Glows")

	if rays then
		rays.ImageColor3 = backgroundColor:Lerp(color4, 0.55)
		rays.ImageTransparency = 1
		rays.Rotation = -10
	end

	if glow then
		glow.ImageColor3 = backgroundColor:Lerp(color4, 0.7)
		glow.ImageTransparency = 1
	end

	if streaks then
		streaks.ImageTransparency = 0.25
		streaks.Size = UDim2.fromScale(1.1, 1.1)
		streaks.ImageColor3 = backgroundColor:Lerp(color4, 0.75)
		tween(
			state,
			streaks,
			v11.frames > 0 and 17 / v11.fps or 0.7,
			{ Size = UDim2.fromScale(2.6, 2.6), ImageTransparency = 0.7 },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		)
	end

	if flash then
		flash.BackgroundTransparency = 0
		tween(state, flash, 0.18, { BackgroundTransparency = 1 })
	end

	if line then
		line.Position = base(line, "BasePosition", line.Position) + UDim2.fromScale(0, 0.35) -- inferred equivalent call
		local v12 = stateAttr("BlueScore") -- inferred equivalent call
		local v13 = v12 == nil and "0" or tostring(v12)
		local v14 = stateAttr("RedScore") -- inferred equivalent call
		setText(line, { "Score", "Label" }, string.format("%s - %s", v13, v14 == nil and "0" or tostring(v14))) -- inferred equivalent call

		for _, v15 in { "Blue", "Red" } do
			local v16 = line

			for _, childName in { v15 } do
				v16 = v16 and v16:FindFirstChild(childName)
			end

			paintSide(v16, v15)
		end
	end

	if glows and glow then
		for _, child in glows:GetChildren() do
			child:Destroy()
		end

		local random = Random.new(p2)

		for i = 1, 9 do
			local clone = glow:Clone()
			clone.Name = "Dot" .. i
			local number = random:NextNumber(0.06, 0.16)
			clone.Size = UDim2.fromScale(number, number)
			clone.Position = UDim2.fromScale(random:NextNumber(0.05, 0.95), random:NextNumber(0.25, 1))
			clone.ImageColor3 = backgroundColor:Lerp(color4, random:NextNumber(0.6, 0.9))
			clone.ImageTransparency = 1
			clone.Parent = glows
		end
	end

	local lastTime = os.clock()
	hideSting(state) -- inferred equivalent call
	stingFrame(state, 0)
	state.stepper = RunService.RenderStepped:Connect(function()
		stingFrame(state, math.floor((os.clock() - lastTime) * v11.fps))
	end)

	if not waitUntil(lastTime, 17 / v11.fps) then -- inferred equivalent call
		return
	end

	if flash then
		flash.BackgroundTransparency = 0.05
		tween(state, flash, 0.32, { BackgroundTransparency = 1 })
	end

	if streaks then
		streaks.ImageTransparency = 1
	end

	if rays then
		tween(state, rays, 0.35, { ImageTransparency = 0.45 })
		tween(state, rays, 12, { Rotation = 30 }, Enum.EasingStyle.Linear)
	end

	if glow then
		tween(state, glow, 0.5, { ImageTransparency = 0.5 })
	end

	if glows then
		for _, image in glows:GetChildren() do
			if not image:IsA("ImageLabel") then
				continue
			end

			local position = image.Position
			tween(state, image, 0.6, { ImageTransparency = 0.55 })
			tween(state, image, 6, {
				Position = position - UDim2.fromScale(0, 0.35)
			}, Enum.EasingStyle.Linear)
		end
	end

	if not waitUntil(lastTime, 33 / v11.fps + 0.05) then -- inferred equivalent call
		return
	end

	if line then
		local v12 = stateAttr("BlueScore") -- inferred equivalent call
		local v13 = v12 == nil and "0" or tostring(v12)
		local v14 = stateAttr("RedScore") -- inferred equivalent call
		setText(line, { "Score", "Label" }, string.format("%s - %s", v13, v14 == nil and "0" or tostring(v14))) -- inferred equivalent call
		tween(
			state,
			line,
			0.45,
			{
				Position = line:GetAttribute("BasePosition")
			},
			Enum.EasingStyle.Back,
			Enum.EasingDirection.Out
		)
		local v15 = line

		for _, childName in { p.team } do
			v15 = v15 and v15:FindFirstChild(childName)
		end

		if v15 then
			v15 = line

			for _, childName in { p.team, "UIScale" } do
				v15 = v15 and v15:FindFirstChild(childName)
			end
		end

		if v15 then
			v15.Scale = 1
			tween(state, v15, 0.22, { Scale = 1.08 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 3, 0.5, true)
		end
	end

	local v12

	if p.scorerName == nil then
		v12 = false
	else
		v12 = p.scorerName ~= ""
	end

	local v13

	if v12 then
		v13 = VideoBoard.SCORER_AT
	else
		v13 = v11.frames / v11.fps + VideoBoard.NO_SCORER_HOLD
	end

	if not waitUntil(lastTime, v13) then -- inferred equivalent call
		return
	end

	if v12 then
		wipe(state, p.team, function()
			if state.stepper then
				state.stepper:Disconnect()
				state.stepper = nil
			end

			hideSting(state) -- inferred equivalent call
			show(state, "Scorer")
			playScorer(state, p)
		end, alive)

		if not alive() then -- inferred equivalent call
			return
		end

		task.wait(VideoBoard.SCORER_SHOW)

		if not alive() then -- inferred equivalent call
			return
		end
	end

	wipe(state, p.team, function()
		if state.stepper then
			state.stepper:Disconnect()
			state.stepper = nil
		end

		hideSting(state) -- inferred equivalent call
		stopTweens(state) -- inferred equivalent call
		clearBody(state)
		show(state, "Score")
		refresh(state)
		bump(state, p.team)
	end, alive)
end

local function onGoal(data)
	if type(data) ~= "table" then
		return
	end

	local team = data.team == "Red" and "Red" or "Blue"
	local scorerName

	if type(data.scorerName) == "string" and data.scorerName ~= "" then
		scorerName = data.scorerName
	end

	local ownGoalName

	if scorerName == nil and type(data.ownGoalName) == "string" and data.ownGoalName ~= "" then
		ownGoalName = data.ownGoalName
	end

	local scorer

	if ownGoalName then
		scorer = type(data.ownGoal) ~= "number" and 0 or data.ownGoal
	else
		scorer = type(data.scorer) ~= "number" and 0 or data.scorer
	end

	local v11 = {
		team = team,
		scorer = scorer,
		scorerName = scorerName or ownGoalName,
		assistName = 0,
		minute = 0,
		ownGoal = 0
	}
	local assistName

	if type(data.assistName) == "string" then
		assistName = data.assistName
	end

	v11.assistName = assistName
	local minute

	if type(data.minute) == "number" then
		minute = data.minute
	end

	v11.minute = minute
	v11.ownGoal = ownGoalName ~= nil
	local v12

	if v11.scorerName == nil then
		v12 = false
	else
		v12 = v11.scorerName ~= ""
	end

	for _, v13 in v3 do
		dropPending(v13) -- inferred equivalent call

		if v12 then
			v13.pending = makeBody(v11)
		end
	end

	count += 1
	local v13 = count

	for _, v14 in v3 do
		task.spawn(playGoal, v14, v11, v13)
	end
end

local function placeFor(instance, vector3: Vector3)
	local cframe = instance.CFrame
	local size = instance.Size
	local v11 = { cframe.RightVector, cframe.UpVector, cframe.LookVector }
	local v12 = { size.X, size.Y, size.Z }
	local v13 = 1

	local v14 = v12[2] < v12[v13] and 2 or v13
	local v15 = v12[3] < v12[v14] and 3 or v14
	local v16 = -1
	local v17 = 0

	for i = 1, 3 do
		if not (i ~= v15 and v16 < math.abs(v11[i].Y)) then
			continue
		end

		v16 = math.abs(v11[i].Y)
		v17 = i
	end

	local v18 = 6 - v15 - v17
	local vector = v11[v15]
	local v19 = vector3 - cframe.Position

	if vector:Dot((Vector3.new(v19.X, 0, v19.Z))) < 0 then
		vector = -vector
	end

	local v20 = cframe.Position + vector * (v12[v15] / 2 + VideoBoard.OUT)
	return CFrame.lookAt(v20, v20 + vector, Vector3.new(0, 1, 0)), (Vector3.new(v12[v18], v12[v17], 0.05))
end

local v11 = nil
local function surfaceFolder() -- 2 equivalent calls inferred from this helper
	local videoBoardSurfaces = v11

	if videoBoardSurfaces and videoBoardSurfaces.Parent == workspace then
		return videoBoardSurfaces
	end

	videoBoardSurfaces = Instance.new("Folder")

	videoBoardSurfaces.Name = "VideoBoardSurfaces"
	videoBoardSurfaces.Parent = workspace
	v11 = videoBoardSurfaces

	return videoBoardSurfaces
end

local function fitSting(p)
	local guiObject = find(p.gui, { "Goal", "Sting" }) -- inferred equivalent call

	if not (guiObject and guiObject:IsA("GuiObject")) then
		return
	end

	local v12 = sheetLayout()
	local v13 = p.surface.Size.X / p.surface.Size.Y
	local v14 = v12.size.X / v12.size.Y
	guiObject.AnchorPoint = Vector2.new(0.5, 0.5)
	guiObject.Position = UDim2.fromScale(0.5, 0.5)
	local size

	if v14 < v13 then
		size = UDim2.fromScale(1, v13 / v14)
	else
		size = UDim2.fromScale(v14 / v13, 1)
	end

	guiObject.Size = size
end

local function addBoard(part, vector3: Vector3, parent, flag: boolean?)
	local screen = script:FindFirstChild("Screen")
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not (screen and screen:IsA("SurfaceGui") and playerGui) then
		return
	end

	local cframe, size = placeFor(part, vector3)
	local videoBoardSurface = Instance.new("Part")
	videoBoardSurface.Name = "VideoBoardSurface"
	videoBoardSurface.Anchored = true
	videoBoardSurface.CanCollide = false
	videoBoardSurface.CanQuery = false
	videoBoardSurface.CanTouch = false
	videoBoardSurface.CastShadow = false
	videoBoardSurface.Transparency = 1
	videoBoardSurface.Size = size
	videoBoardSurface.CFrame = cframe
	videoBoardSurface.Parent = parent
	local videoBoardScreen = screen:Clone()
	videoBoardScreen.Name = "VideoBoardScreen"
	videoBoardScreen.Adornee = videoBoardSurface
	videoBoardScreen.Face = Enum.NormalId.Front
	videoBoardScreen.ResetOnSpawn = false
	videoBoardScreen.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	videoBoardScreen.PixelsPerStud = VideoBoard.HEIGHT_PX / size.Y
	local folder = videoBoardScreen
	local images = {}

	for _, childName in { "Goal", "Sting" } do
		videoBoardScreen = videoBoardScreen and videoBoardScreen:FindFirstChild(childName)
	end

	if videoBoardScreen then
		for i = 1, 64 do
			local image = videoBoardScreen:FindFirstChild("Sheet" .. i)

			if image and image:IsA("ImageLabel") then
				image.Visible = false
				images[i] = image
			else
				break
			end
		end
	end

	local v12 = {
		gui = folder,
		glow = part,
		surface = videoBoardSurface,
		sheets = images,
		sheet = 0,
		stepper = nil,
		tweens = {},
		shown = "Score",
		scores = { Blue = "0", Red = "0" },
		body = nil,
		bodyStep = nil,
		pending = nil,
		overlay = flag == true
	}

	fitSting(v12)
	show(v12, "Score")
	refresh(v12)
	folder.Enabled = part.LocalTransparencyModifier < 0.5
	folder.Parent = playerGui
	table.insert(v3, v12)
	part.AncestryChanged:Connect(function()
		if not part:IsDescendantOf(workspace) then
			local index = table.find(v3, v12)

			if index then
				table.remove(v3, index)
			end

			stopTweens(v12) -- inferred equivalent call
			clearBody(v12)
			dropPending(v12) -- inferred equivalent call

			if v12.stepper then
				v12.stepper:Disconnect()
			end

			folder:Destroy()
			videoBoardSurface:Destroy()
		end
	end)

	task.spawn(function()
		local images2 = {}

		for _, image in folder:GetDescendants() do
			if image:IsA("ImageLabel") and image.Image ~= "" then
				table.insert(images2, image)
			end
		end

		pcall(function()
			ContentProvider:PreloadAsync(images2)
		end)
	end)
end

local function watchStadium(model)
	if not model:IsA("Model") then
		return
	end

	local position = model:GetPivot().Position
	local function try(part)
		if part.Name == VideoBoard.SCREEN_PART and part:IsA("BasePart") then
			for _, v12 in v3 do
				if v12.glow == part then
					return
				end
			end

			addBoard(part, position, surfaceFolder()) -- inferred equivalent call
		end
	end

	for _, descendant in model:GetDescendants() do
		try(descendant)
	end

	model.DescendantAdded:Connect(try)
end

local function watchYard(model)
	local yard = VideoBoard.YARD
	local function try(part)
		local parent = part.Parent

		if
			part.Name ~= yard[3]
			or not part:IsA("BasePart")
			or not parent
			or parent.Name ~= yard[2]
			or parent.Parent ~= model
		then
			return
		end

		for _, v12 in v3 do
			if v12.glow == part then
				return
			end
		end

		local v12

		if model:IsA("Model") then
			v12 = model:GetPivot().Position
		else
			v12 = part.Position - part.CFrame.LookVector * 100
		end

		addBoard(part, v12, surfaceFolder(), true) -- inferred equivalent call
	end

	for _, descendant in model:GetDescendants() do
		try(descendant)
	end

	model.DescendantAdded:Connect(try)
end

function VideoBoard.OnStart()
	workspace.ChildAdded:Connect(function(child)
		if child.Name == VideoBoard.STADIUM then
			watchStadium(child)
		elseif child.Name == VideoBoard.YARD[1] then
			watchYard(child)
		end
	end)
	local child = workspace:FindFirstChild(VideoBoard.STADIUM)

	if child then
		task.spawn(watchStadium, child)
	end

	local child2 = workspace:FindFirstChild(VideoBoard.YARD[1])

	if child2 then
		task.spawn(watchYard, child2)
	end

	task.spawn(function()
		local remoteEvent = ReplicatedStorage:WaitForChild(VideoBoard.GOAL_REMOTE, 60)

		if remoteEvent and remoteEvent:IsA("RemoteEvent") then
			remoteEvent.OnClientEvent:Connect(onGoal)
		end
	end)

	local function watchFolder(childName: string) -- 2 equivalent calls inferred from this helper
		task.spawn(function()
			local child3 = ReplicatedStorage:WaitForChild(childName, 1e999)

			if child3 then
				child3.AttributeChanged:Connect(refreshAll)
				refreshAll() -- inferred equivalent call
			end
		end)
	end
	watchFolder(VideoBoard.STATE) -- inferred equivalent call
	watchFolder(VideoBoard.PRO_STATE) -- inferred equivalent call
	task.spawn(function()
		while true do
			task.wait(VideoBoard.CHECK)

			for _, v12 in v3 do
				local enabled = v12.glow.LocalTransparencyModifier < 0.5

				if v12.gui.Enabled ~= enabled then
					v12.gui.Enabled = enabled
				end

				refresh(v12)
			end
		end
	end)
end

return VideoBoard