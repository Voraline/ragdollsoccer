local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))
local Pitch = require((Game:WaitForChild("ProMode"):WaitForChild("Pitch")))

local Marker = {
	["WHITE"] = Color3.fromRGB(255, 255, 255),
	CREAM = Color3.fromRGB(255, 249, 235),
	INK = Color3.fromRGB(23, 21, 18),
	MINT = Color3.fromRGB(43, 255, 172),
	LINE = 0.3,
	PIXELS = 40,
	RIPPLE = 1.15,
	RIPPLE_OUT = 0.45,
	HEIGHT = 11,
	SIZE = 3,
	MIN_PIXELS = 46,
	RING = 0.13,
	BEAT = 1.1,
	HURRY = 3,
	BREATH = 1.25,
	RIPPLE_IN = 0.18,
	FADE = 0.3,
	TEAM = { Blue = Color3.fromRGB(52, 84, 218), Red = Color3.fromRGB(212, 46, 52) },
	KINDS = {
		ThrowIn = "THROW-IN",
		Corner = "CORNER",
		GoalKick = "GOAL KICK",
		FreeKick = "FREE KICK",
		IndirectFreeKick = "INDIRECT FREE KICK",
		DropBall = "DROPPED BALL"
	},
	FONT = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold),
	WIDE = 3.4,
	CLUB_WIDE = 6.2,
	LABEL = 0.36,
	LABEL_GAP = 0.1,
	TEXT = 0.62,
	PAD = 0.42,
	STRIPE = 0.2,
	LIFT = 0.12
}

local child = nil
local v = nil
local v2 = nil
local v3 = {}
local flag = false
local v4 = ""
local v5 = 0
local v6 = { since = 0, length = 0, reach = 4.5, done = 0 }
local v7 = {}
local v8 = Marker.WIDE

local v9 = nil
local function clubSides()
	if v9 ~= nil then
		return v9 or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage2:FindFirstChild("Shared")
	local Game2 = Shared and Shared:FindFirstChild("Game")
	local clubSides2 = Game2 and Game2:FindFirstChild("ClubSides")
	local v10

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v10 = require(clubSides2)
	else
		v10 = false
	end

	v9 = v10

	return v9 or nil
end

local function disc(name: string, parent, p: number, backgroundColor: Color3, value: number?)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(p, p)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = backgroundColor
	frame.BackgroundTransparency = value or 0
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	frame.Parent = parent
	return frame
end

local function ringLine(name: string, canvas, p: number, thickness: number) -- 2 equivalent calls inferred from this helper
	local parent = disc(name, canvas, p, Marker.WHITE, 1)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Color = Marker.WHITE
	uiStroke.Thickness = thickness
	uiStroke.Parent = parent
	return parent, uiStroke
end

local function half(parent, flag2: boolean)
	local frame = Instance.new("Frame")
	frame.Name = flag2 and "FillRight" or "FillLeft"
	frame.BackgroundTransparency = 1
	frame.ClipsDescendants = true
	frame.Position = UDim2.fromScale(flag2 and 0.5 or 0, 0)
	frame.Size = UDim2.fromScale(0.5, 1)
	frame.Parent = parent
	local disc2 = Instance.new("Frame")
	disc2.Name = "Disc"
	disc2.BorderSizePixel = 0
	disc2.BackgroundColor3 = Marker.MINT
	disc2.Position = UDim2.fromScale(flag2 and -1 or 0, 0)
	disc2.Size = UDim2.fromScale(2, 1)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = disc2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.501, 1),
		NumberSequenceKeypoint.new(1, 1)
	})

	uiGradient.Parent = disc2
	disc2.Parent = frame
	return uiGradient
end

local function build()
	local proWalkUpMarker = Instance.new("Part")
	proWalkUpMarker.Name = "ProWalkUpMarker"
	proWalkUpMarker.Anchored = true
	proWalkUpMarker.CanCollide = false
	proWalkUpMarker.CanQuery = false
	proWalkUpMarker.CanTouch = false
	proWalkUpMarker.CastShadow = false
	proWalkUpMarker.Transparency = 1
	proWalkUpMarker.Size = Vector3.new(4, 0.05, 4)
	local circle = Instance.new("SurfaceGui")
	circle.Name = "Circle"
	circle.Face = Enum.NormalId.Top
	circle.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	circle.PixelsPerStud = Marker.PIXELS
	circle.LightInfluence = 0
	circle.Brightness = 1.4
	circle.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	circle.Parent = proWalkUpMarker
	local canvas = Instance.new("Frame")
	canvas.Name = "Canvas"
	canvas.BackgroundTransparency = 1
	canvas.Size = UDim2.fromScale(1, 1)
	canvas.Parent = circle
	local inside = disc("Inside", canvas, 1, Marker.WHITE, 0.85)
	local ring, ringStroke = ringLine("Ring", canvas, 1, 10) -- inferred equivalent call
	local ripple, rippleStroke = ringLine("Ripple", canvas, 1, 6) -- inferred equivalent call
	v3.circle = {
		part = proWalkUpMarker,
		gui = circle,
		canvas = canvas,
		inside = inside,
		ring = ring,
		ringStroke = ringStroke,
		ripple = ripple,
		rippleStroke = rippleStroke
	}

	local v10 = 1 + Marker.LABEL_GAP + Marker.LABEL
	local proWalkUpTimer = Instance.new("BillboardGui")
	proWalkUpTimer.Name = "ProWalkUpTimer"
	proWalkUpTimer.AlwaysOnTop = true
	proWalkUpTimer.LightInfluence = 0
	proWalkUpTimer.MaxDistance = 1e999
	proWalkUpTimer.Size = UDim2.new(
		Marker.SIZE * Marker.WIDE,
		Marker.MIN_PIXELS * Marker.WIDE,
		Marker.SIZE * v10,
		Marker.MIN_PIXELS * v10
	)

	proWalkUpTimer.StudsOffsetWorldSpace = Vector3.new(0, Marker.HEIGHT, 0)
	proWalkUpTimer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local timer = Instance.new("CanvasGroup")
	timer.Name = "Timer"
	timer.AnchorPoint = Vector2.new(0.5, 0.5)
	timer.Position = UDim2.fromScale(0.5, 0.5 / v10)
	timer.Size = UDim2.fromScale(1 / Marker.WIDE, 1 / v10)
	timer.BackgroundTransparency = 1
	timer.Parent = proWalkUpTimer
	local label = Instance.new("Frame")
	label.Name = "Label"
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.fromScale(0.5, 1)
	label.Size = UDim2.fromScale(0.5, Marker.LABEL / v10)
	label.BorderSizePixel = 0
	label.BackgroundColor3 = Marker.CREAM
	label.BackgroundTransparency = 1
	local team = Instance.new("Frame")
	team.Name = "Team"
	team.Size = UDim2.fromScale(0.05, 1)
	team.BorderSizePixel = 0
	team.BackgroundColor3 = Marker.INK
	team.BackgroundTransparency = 1
	team.Parent = label
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.Position = UDim2.fromScale(0.5, 0.52)
	text.Size = UDim2.fromScale(0.8, Marker.TEXT)
	text.BackgroundTransparency = 1
	text.FontFace = Marker.FONT
	text.Text = ""
	text.TextColor3 = Marker.INK
	text.RichText = true
	text.TextTransparency = 1

	text.TextScaled = true
	text.Parent = label
	label.Parent = proWalkUpTimer
	proWalkUpTimer.Parent = proWalkUpMarker
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = timer

	disc("Shadow", timer, 1, Marker.INK, 0.55)
	local parent = disc("Ring", timer, 0.92, Marker.INK, 0.2)
	disc("Track", parent, 1, Marker.CREAM, 0.72)
	local right = half(parent, true)
	local left = half(parent, false)
	local parent2 = disc("Face", parent, 1 - 2 * Marker.RING / 0.92, Marker.INK, 0)

	local stopwatch = Instance.new("Frame")
	stopwatch.Name = "Stopwatch"
	stopwatch.AnchorPoint = Vector2.new(0.5, 0.5)
	stopwatch.Position = UDim2.fromScale(0.5, 0.53)
	stopwatch.Size = UDim2.fromScale(0.62, 0.62)
	stopwatch.BackgroundTransparency = 1
	stopwatch.Parent = parent2
	local function bar(name: string, p: number, p2: number, p3: number, p4: number, rotation: number)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(p, p2)
		frame.Size = UDim2.fromScale(p3, p4)
		frame.Rotation = rotation
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Marker.CREAM
		frame.Parent = stopwatch
		return frame
	end

	bar("Stem", 0.5, 0.06, 0.1, 0.14, 0)
	bar("Crown", 0.5, -0.02, 0.26, 0.08, 0)
	bar("Button", 0.83, 0.17, 0.09, 0.12, 45)
	local parent3 = disc("Body", stopwatch, 0.86, Marker.CREAM, 0)
	parent3.Position = UDim2.fromScale(0.5, 0.56)
	disc("Dial", parent3, 0.78, Marker.INK, 0)

	local hand = Instance.new("Frame")
	hand.Name = "Hand"
	hand.AnchorPoint = Vector2.new(0.5, 0.5)
	hand.Position = UDim2.fromScale(0.5, 0.5)
	hand.Size = UDim2.fromScale(1, 1)
	hand.BackgroundTransparency = 1
	hand.Parent = parent3
	local needle = Instance.new("Frame")
	needle.Name = "Needle"
	needle.AnchorPoint = Vector2.new(0.5, 1)
	needle.Position = UDim2.fromScale(0.5, 0.5)
	needle.Size = UDim2.fromScale(0.09, 0.34)
	needle.BorderSizePixel = 0
	needle.BackgroundColor3 = Marker.MINT
	needle.Parent = hand
	disc("Pin", parent3, 0.16, Marker.CREAM, 0)
	v3.timer = {
		gui = proWalkUpTimer,
		group = timer,
		scale = uiScale,
		right = right,
		left = left,
		hand = hand,
		label = label,
		stripe = team,
		text = text
	}

	v = proWalkUpMarker
	v2 = proWalkUpTimer
end

local function fit(p: number, flag2: boolean)
	local timer = v3.timer
	local label = Marker.LABEL
	local v10 = not flag2 and 0 or Marker.STRIPE * label
	local v11 = label * Marker.TEXT * p * 1.04
	local v12 = math.min(v10 + v11 + 2 * Marker.PAD * label, v8)
	timer.label.Size = UDim2.new(v12 / v8, 0, timer.label.Size.Y.Scale, 0)
	timer.stripe.Size = UDim2.fromScale(v10 / v12, 1)
	timer.text.Position = UDim2.fromScale((v10 + (v12 - v10) / 2) / v12, 0.52)
	timer.text.Size = UDim2.fromScale(math.min(v11 / v12, 1), Marker.TEXT)
end

local function setWide(p: number)
	if p == v8 then
		return
	end

	v8 = p
	local timer = v3.timer

	if not timer then
		return
	end

	local v10 = 1 + Marker.LABEL_GAP + Marker.LABEL
	timer.gui.Size = UDim2.new(Marker.SIZE * p, Marker.MIN_PIXELS * p, Marker.SIZE * v10, Marker.MIN_PIXELS * v10)
	timer.group.Size = UDim2.fromScale(1 / p, 1 / v10)
end

local function setLabel()
	local timer = v3.timer
	local restart = child:GetAttribute("Restart")
	local restartTeam = child:GetAttribute("RestartTeam")
	local text2 = Marker.KINDS[restart] or type(restart) ~= "string" and "" or string.upper(restart)
	local v10

	if type(restartTeam) == "string" and restart ~= "DropBall" then
		v10 = Marker.TEAM[restartTeam]
	end

	local v11

	if v10 then
		v11 = clubSides()
	end

	local v12

	if v11 then
		v12 = v11.club(restartTeam)
	end

	if v11 and v12 then
		local v13 = string.upper(v12)
		local backgroundColor = v11.onCream(v11.teamColor(restartTeam) or v10)
		setWide(Marker.CLUB_WIDE)
		timer.stripe.BackgroundColor3 = backgroundColor
		timer.text.AutoLocalize = false
		timer.text.Text = v11.fill("{1} " .. text2, {
			string.format("<font color=\"#%s\">%s</font>", backgroundColor:ToHex(), v11.escape(v13))
		})
		local fill = v11.fill("{1} " .. text2, { v13 })
		local v14 = v7[fill]
		fit(v14 or #fill * 0.46, true)

		if not v14 then
			task.spawn(function()
				local getTextBoundsParams = Instance.new("GetTextBoundsParams")
				getTextBoundsParams.Text = fill
				getTextBoundsParams.Font = Marker.FONT
				getTextBoundsParams.Size = 100
				getTextBoundsParams.Width = 100000
				local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)

				if success and textBoundsAsync.Y > 0 then
					v7[fill] = textBoundsAsync.X / 100

					if timer.text.ContentText == fill then
						fit(v7[fill], true)
					end
				end
			end)
		end
	else
		if v8 ~= Marker.WIDE then
			setWide(Marker.WIDE)
			timer.text.AutoLocalize = true
		end

		local text3

		if v10 then
			text3 = string.upper(restartTeam) .. " " .. text2
		else
			text3 = text2
		end

		timer.stripe.BackgroundColor3 = v10 or Marker.INK
		local text = timer.text

		if v10 then
			text2 = string.format("<font color=\"#%s\">%s</font> %s", v10:ToHex(), string.upper(restartTeam), text2)
		end

		text.Text = text2
		local v13 = v10 ~= nil
		local v14 = v7[text3]
		fit(v14 or #text3 * 0.46, v13)

		if not v14 then
			task.spawn(function()
				local getTextBoundsParams = Instance.new("GetTextBoundsParams")
				getTextBoundsParams.Text = text3
				getTextBoundsParams.Font = Marker.FONT
				getTextBoundsParams.Size = 100
				getTextBoundsParams.Width = 100000
				local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)

				if success and textBoundsAsync.Y > 0 then
					v7[text3] = textBoundsAsync.X / 100

					if timer.text.ContentText == text3 then
						fit(v7[text3], v13)
					end
				end
			end)
		end
	end
end

local function waiting()
	local restartAt = child:GetAttribute("RestartAt")
	local walkUpAt = child:GetAttribute("WalkUpAt")
	local walkUpFor = child:GetAttribute("WalkUpFor")
	local walkUpReach = child:GetAttribute("WalkUpReach")
	local taker = child:GetAttribute("Taker")

	if
		typeof(restartAt) ~= "Vector3"
		or type(walkUpAt) ~= "number"
		or walkUpAt <= 0
		or type(walkUpFor) ~= "number"
		or walkUpFor <= 0
	then
		return nil, 0, 0, 0
	end

	if type(taker) == "number" and taker ~= 0 or child:GetAttribute("Restart") == "" then
		return nil, 0, 0, 0
	end

	if type(walkUpReach) == "number" then
		return restartAt, walkUpAt, walkUpFor, walkUpReach
	end

	return restartAt, walkUpAt, walkUpFor, 4.5
end

local function show()
	local v10, since, _, reach = waiting()
	local v11 = Pitch.get()

	if not (v10 and v11 and v and v2) then
		flag = false
		return
	end

	local v12 = string.format("%.2f,%.2f;%.3f;%s", v10.X, v10.Z, since, (tostring(child:GetAttribute("RestartTeam"))))

	if flag and v12 == v4 then
		return
	end

	v4 = v12
	v6.since = since
	v6.reach = reach
	v6.done = 0
	setLabel()

	local v13 = reach * (1 + Marker.RIPPLE_OUT) + Marker.LINE * 2
	local v14 = v
	v14.Size = Vector3.new(v13 * 2, 0.05, v13 * 2)
	v14.CFrame = CFrame.new(v10.X, v11.groundY + Marker.LIFT, v10.Z)
	local circle = v3.circle
	local v15 = reach / v13
	circle.inside.Size = UDim2.fromScale(v15, v15)
	circle.ring.Size = UDim2.fromScale(v15, v15)
	circle.ringStroke.Thickness = Marker.LINE * Marker.PIXELS
	circle.rippleStroke.Thickness = Marker.LINE * 0.7 * Marker.PIXELS

	if v14.Parent == nil then
		v5 = 0
		circle.inside.BackgroundTransparency = 1
		circle.ringStroke.Transparency = 1
		circle.rippleStroke.Transparency = 1
		v3.timer.group.GroupTransparency = 1
		v3.timer.label.BackgroundTransparency = 1
		v3.timer.stripe.BackgroundTransparency = 1
		v3.timer.text.TextTransparency = 1
	end

	v14.Parent = workspace
	flag = true
end

local function step(p: number)
	local v10 = v

	if not (v10 and v10.Parent) then
		return
	end

	local v11

	if flag then
		v11 = math.min(v5 + p / Marker.FADE, 1)
	else
		v11 = math.max(v5 - p / Marker.FADE, 0)
	end

	v5 = v11

	if v5 <= 0 and not flag then
		v10.Parent = nil
		return
	end

	local v12 = v5 * v5 * (3 - v5 * 2)
	local serverTimeNow = workspace:GetServerTimeNow()

	if flag then
		local _, since, length, reach = waiting()

		if length > 0 then
			v6.since = since
			v6.length = length
			v6.reach = reach
			v6.done = math.clamp((serverTimeNow - since) / length, 0, 1)
		end
	end

	local length = v6.length
	local reach = v6.reach
	local rotation = 360 * v6.done
	local timer = v3.timer
	timer.right.Rotation = math.min(rotation, 180)
	timer.left.Rotation = math.max(rotation, 180)
	timer.hand.Rotation = rotation
	local v13

	if length - (serverTimeNow - v6.since) <= Marker.HURRY then
		v13 = Marker.BEAT * 2
	else
		v13 = Marker.BEAT
	end

	local v14 = math.max(math.sin(serverTimeNow * v13 * 3.141592653589793 * 2), 0) ^ 3
	timer.scale.Scale = v14 * 0.08 + 1
	timer.group.GroupTransparency = 1 - v12
	timer.label.BackgroundTransparency = 1 - v12
	timer.stripe.BackgroundTransparency = not (timer.stripe.Size.X.Scale > 0) and 1 or 1 - v12
	timer.text.TextTransparency = 1 - v12

	local function faded(p2: number) -- 3 equivalent calls inferred from this helper
		return 1 - (1 - p2) * v12
	end

	local circle = v3.circle
	local v15 = v10.Size.X / 2
	local v16 = 0.5 - math.cos(serverTimeNow / Marker.BREATH * 3.141592653589793 * 2) * 0.5
	local v17 = serverTimeNow % Marker.RIPPLE / Marker.RIPPLE
	local v18 = reach * (1 + Marker.RIPPLE_OUT * v17)
	local v19 = math.min(v17 / Marker.RIPPLE_IN, 1)
	circle.ripple.Size = UDim2.fromScale(v18 / v15, v18 / v15)
	circle.rippleStroke.Transparency = faded(1 - 0.75 * (1 - v17) * v19 * v19 * (3 - v19 * 2)) -- inferred equivalent call
	circle.inside.BackgroundTransparency = faded(0.88 - v16 * 0.06) -- inferred equivalent call
	circle.ringStroke.Transparency = faded((1 - v16) * 0.12 + 0.06) -- inferred equivalent call
end

function Marker.start()
	child = ReplicatedStorage:WaitForChild(ProMode.STATE)
	build()

	for _, v10 in {
		"WalkUpAt",
		"WalkUpFor",
		"WalkUpReach",
		"Taker",
		"Restart",
		"RestartAt",
		"Phase"
	} do
		child:GetAttributeChangedSignal(v10):Connect(show)
	end

	show()
	RunService.RenderStepped:Connect(step)
end

return Marker