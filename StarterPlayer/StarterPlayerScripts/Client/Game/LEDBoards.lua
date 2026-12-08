local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LEDBoards = {
	STADIUM = "ProStadium",
	BOARD = "AdBoard",
	GOAL_REMOTE = "GoalPopup",
	LED_HEIGHT = 3.9,
	OUT = 0.04,
	BRIGHTNESS = 1.7,
	PICTURE = 1024,
	SWEEP = 1.8,
	ROLL = 0.45,
	FLASH = 0.45,
	SHINE_SPEED = 520,
	SHINE_WIDTH = 7,
	GOAL_SHOW = 7,
	MAX_DISTANCE = 1200
}

local v = { Blue = Color3.fromHex("3454DA"), Red = Color3.fromHex("D42E34") }
local color = Color3.fromHex("2BFFAC")
local color2 = Color3.new(1, 1, 1)

local v2 = {
	tumble = { size = Vector2.new(256, 256), frames = 8 },
	ball = { size = Vector2.new(256, 256), frames = 4 },
	plane = { size = Vector2.new(512, 256), at = Vector2.new(0, 768) },
	car = { size = Vector2.new(512, 256), at = Vector2.new(512, 768) }
}

local program = {
	{
		name = "Ragdoll",
		bg = "rs_bg",
		fg = { "rs_logo", "rs_tag" },
		swap = 5.5,
		len = 11,
		enter = "sweep",
		shine = 1.4,
		runner = { kind = "tumble", speed = 80, at = 0.6 }
	},
	{
		name = "Zapzo",
		bg = "zapzo_bg",
		fg = { "zapzo_logo", "zapzo_tag" },
		swap = 3.5,
		len = 7,
		enter = "roll",
		flicker = true
	},
	{
		name = "Ticker",
		bg = "rs_bg",
		fg = { "rs_ticker" },
		scroll = 26,
		len = 8,
		enter = "sweep"
	},
	{
		name = "Stridefox",
		bg = "stridefox_bg",
		fx = "streaks",
		fxSpeed = 150,
		fg = { "stridefox_logo", "stridefox_tag" },
		swap = 3.5,
		len = 7,
		enter = "flash"
	},
	{
		name = "Aerovela",
		bg = "aerovela_bg",
		fx = "clouds",
		fxSpeed = 7,
		fg = { "aerovela_logo", "aerovela_tag" },
		swap = 4,
		len = 8,
		enter = "sweep",
		runner = { kind = "plane", speed = 74, at = 0.4 }
	},
	{
		name = "Coinwell",
		bg = "coinwell_bg",
		fg = { "coinwell_logo", "coinwell_tag" },
		swap = 3.5,
		len = 7,
		enter = "roll",
		shine = 0.9
	},
	{
		name = "Crunchly",
		bg = "crunchly_bg",
		fg = { "crunchly_logo", "crunchly_tag" },
		swap = 3.5,
		len = 7,
		enter = "flash",
		bounce = true
	},
	{
		name = "Torqen",
		bg = "torqen_bg",
		fx = "streaks",
		fxSpeed = 280,
		fg = { "torqen_logo", "torqen_tag" },
		swap = 4,
		len = 8,
		enter = "sweep",
		runner = { kind = "car", speed = 150, at = 0.5, every = 4 }
	}
}

LEDBoards.PROGRAM = program

local function sideColor(p: string)
	if workspace:GetAttribute("SideColors") == nil or workspace:GetAttribute("ClubSides") ~= true then
		return v[p] or v.Blue
	end

	local Players2 = game:GetService("Players")

	if Players2.LocalPlayer:GetAttribute("InTutorial") ~= true then
		local attribute = workspace:GetAttribute("Club" .. p .. "Color")

		if typeof(attribute) == "Color3" then
			return attribute
		end
	end

	return v[p] or v.Blue
end

local function goalScene(p: string)
	return {
		name = "Goal",
		color = sideColor(p),
		fx = "goal_stripes",
		fxSpeed = 60,
		fg = { "goal_text" },
		scroll = 44,
		scrollAfter = 2.2,
		len = LEDBoards.GOAL_SHOW,
		enter = "flash",
		strobe = 1.5
	}
end

local total = 0

for _, v3 in program do
	total += v3.len
end

local LocalPlayer = Players.LocalPlayer
local v3 = {}
local total2 = 0
local parent = nil
local v4 = {}
local image2 = ""

local function image(p: string?) -- 5 equivalent calls inferred from this helper
	if p then
		return v4[p] or ""
	end

	return ""
end

local function readImages()
	for k, v5 in script:GetAttributes() do
		if string.sub(k, 1, 6) ~= "Image_" then
			continue
		end

		if typeof(v5) == "number" and v5 > 0 then
			v4[string.sub(k, 7)] = "rbxassetid://" .. tostring(v5)
		elseif typeof(v5) == "string" and v5 ~= "" then
			v4[string.sub(k, 7)] = v5
		end
	end

	image2 = v4.runners or ""
end

local function slot(inst) -- 4 equivalent calls inferred from this helper
	return { inst = inst }
end

local function setVisible(state, flag: boolean) -- 13 equivalent calls inferred from this helper
	if state.vis ~= flag then
		state.vis = flag
		state.inst.Visible = flag
	end
end

local function setImage(state, image3: string) -- 7 equivalent calls inferred from this helper
	if state.image ~= image3 then
		state.image = image3
		state.inst.Image = image3
	end
end

local function setPos(state, p: number, p2: number) -- 12 equivalent calls inferred from this helper
	local v5 = (math.round)(p)
	local v6 = (math.round)(p2)

	if state.x ~= v5 or state.y ~= v6 then
		state.x = v5
		state.y = v6
		state.inst.Position = UDim2.fromOffset(v5, v6)
	end
end

local function setWidth(state, p: number, p2: number) -- 6 equivalent calls inferred from this helper
	local v5 = math.max(0, (math.round(p)))

	if state.w ~= v5 then
		state.w = v5
		state.inst.Size = UDim2.fromOffset(v5, p2)
	end
end

local function setRect(state, vector2: Vector2, size: Vector2) -- 3 equivalent calls inferred from this helper
	local inst = state.inst

	if state.rect ~= vector2 then
		state.rect = vector2
		inst.ImageRectOffset = vector2
	end

	if state.rectSize ~= size then
		state.rectSize = size
		inst.ImageRectSize = size
	end
end

local function setColor(bg, color3: Color3?) -- 1 equivalent call inferred from this helper
	if bg.color ~= color3 then
		bg.color = color3
		bg.inst.BackgroundColor3 = color3 or Color3.new()
		bg.inst.BackgroundTransparency = color3 and 0 or 1
	end
end

local function setAlpha(state, value: number) -- 6 equivalent calls inferred from this helper
	local alpha = math.round((math.clamp)(value, 0, 1) * 100) / 100

	if state.alpha ~= alpha then
		state.alpha = alpha
		state.inst.BackgroundTransparency = 1 - alpha
	end

	setVisible(state, alpha > 0) -- inferred equivalent call
end

local function tiled(frame, name: string, zIndex: number, p, p2: number)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.BackgroundTransparency = 1
	imageLabel.BorderSizePixel = 0
	imageLabel.ScaleType = Enum.ScaleType.Tile
	imageLabel.TileSize = UDim2.fromOffset(LEDBoards.PICTURE, p.hpx)
	imageLabel.Size = UDim2.fromOffset(LEDBoards.PICTURE * p2, p.hpx)
	imageLabel.Position = UDim2.fromOffset(-p.lead, 0)
	imageLabel.ZIndex = zIndex
	imageLabel.Image = ""
	imageLabel.Parent = frame
	return slot(imageLabel) -- inferred equivalent call
end

local function sprite(frame, name: string, zIndex: number) -- 2 equivalent calls inferred from this helper
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.BackgroundTransparency = 1
	imageLabel.BorderSizePixel = 0
	imageLabel.ScaleType = Enum.ScaleType.Stretch
	imageLabel.Image = image2
	imageLabel.ZIndex = zIndex
	imageLabel.Visible = false
	imageLabel.Parent = frame
	local v5 = slot(imageLabel) -- inferred equivalent call
	v5.vis = false
	return v5
end

local function group(screen, name: string, zIndex: number, state)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.Size = UDim2.fromOffset(state.wpx, state.hpx)
	frame.ZIndex = zIndex
	frame.Parent = screen
	local v5 = math.ceil(state.wpx / LEDBoards.PICTURE) + 2
	local v6 = {
		frame = slot(frame), -- inferred equivalent call
		bg = tiled(frame, "Background", 1, state, v5),
		fx = tiled(frame, "Effect", 2, state, v5),
		fg1 = tiled(frame, "Line1", 3, state, v5),
		fg2 = tiled(frame, "Line2", 3, state, v5),
		r1 = sprite(frame, "Runner1", 4), -- inferred equivalent call
		r2 = sprite(frame, "Runner2", 5) -- inferred equivalent call
	}

	v6.bg.inst.BorderSizePixel = 0
	return v6
end

local function plainFrame(screen, name: string, zIndex: number, color3: Color3, p: number, hpx: number) -- 3 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = color3
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromOffset(p, hpx)
	frame.ZIndex = zIndex
	frame.Visible = false
	frame.Parent = screen
	local v5 = slot(frame) -- inferred equivalent call
	v5.vis = false
	v5.alpha = 0
	return v5
end

local function buildGui(state)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui then
		return
	end

	local ledBoardScreen = Instance.new("SurfaceGui")
	ledBoardScreen.Name = "LEDBoardScreen"
	ledBoardScreen.Adornee = state.part
	ledBoardScreen.Face = Enum.NormalId.Front
	ledBoardScreen.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	ledBoardScreen.PixelsPerStud = state.pps
	ledBoardScreen.LightInfluence = 0
	ledBoardScreen.Brightness = LEDBoards.BRIGHTNESS
	ledBoardScreen.MaxDistance = LEDBoards.MAX_DISTANCE
	ledBoardScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ledBoardScreen.ResetOnSpawn = false
	state.gui = ledBoardScreen
	local screen = Instance.new("Frame")
	screen.Name = "Screen"
	screen.BackgroundColor3 = Color3.new(0, 0, 0)
	screen.BorderSizePixel = 0
	screen.Size = UDim2.fromScale(1, 1)
	screen.ClipsDescendants = true
	screen.Parent = ledBoardScreen
	state.a = group(screen, "Old", 1, state)
	state.b = group(screen, "New", 2, state)

	state.shine = plainFrame(screen, "Shine", 3, color2, state.wpx, state.hpx) -- inferred equivalent call
	local uiGradient = Instance.new("UIGradient")
	local v5 = math.clamp(LEDBoards.SHINE_WIDTH / 2 / state.length, 0.0005, 0.2)
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(math.max(0.001, 0.5 - v5), 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(math.min(0.999, v5 + 0.5), 1),
		NumberSequenceKeypoint.new(1, 1)
	})

	uiGradient.Parent = state.shine.inst
	state.shineGrad = uiGradient

	local edgeW = math.round(state.pps * 2.4)
	state.edgeW = edgeW
	state.edge = plainFrame(screen, "SweepEdge", 4, color, edgeW, state.hpx) -- inferred equivalent call
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(0.8, color),
		ColorSequenceKeypoint.new(1, color2)
	})

	uiGradient2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.75, 0.55),
		NumberSequenceKeypoint.new(0.9, 0.1),
		NumberSequenceKeypoint.new(1, 0)
	})

	uiGradient2.Parent = state.edge.inst
	state.flash = plainFrame(screen, "Flash", 5, color2, state.wpx, state.hpx) -- inferred equivalent call

	local face = Instance.new("ImageLabel")
	face.Name = "Face"
	face.BackgroundTransparency = 1
	face.ScaleType = Enum.ScaleType.Tile
	face.TileSize = UDim2.fromOffset(LEDBoards.PICTURE, state.hpx)
	face.Size = UDim2.fromOffset(LEDBoards.PICTURE * (math.ceil(state.wpx / LEDBoards.PICTURE) + 2), state.hpx)
	face.Position = UDim2.fromOffset(-state.lead, 0)
	face.Image = image("overlay") -- inferred equivalent call
	face.ZIndex = 6
	face.Parent = screen
	ledBoardScreen.Enabled = false
	ledBoardScreen.Parent = playerGui
end

local function build(folder)
	for _, v5 in v3 do
		if v5.gui then
			v5.gui:Destroy()
		end

		v5.part:Destroy()
	end

	table.clear(v3)

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if playerGui then
		for _, child in playerGui:GetChildren() do
			if child.Name == "LEDBoardScreen" then
				child:Destroy()
			end
		end
	end

	local parts = {}
	local total3 = Vector3.new(0, 0, 0)

	for _, part in folder:GetDescendants() do
		if not (part.Name == LEDBoards.BOARD and part:IsA("BasePart")) then
			continue
		end

		table.insert(parts, part)
		total3 += part.Position
	end

	if #parts == 0 or not parent then
		return
	end

	local average = total3 / #parts
	local v5 = {}

	for _, v6 in parts do
		local cframe = v6.CFrame
		local size = v6.Size
		local v7

		if size.X < size.Z then
			v7 = cframe.RightVector
		else
			v7 = cframe.LookVector
		end

		local unit = Vector3.new(v7.X, 0, v7.Z).Unit
		local v8 = average - v6.Position

		if unit:Dot((Vector3.new(v8.X, 0, v8.Z))) < 0 then
			unit = -unit
		end

		local v9 = string.format("%d,%d", math.round(unit.X * 4), (math.round(unit.Z * 4)))
		local v10 = v5[v9]

		if not v10 then
			v10 = { boards = {}, normal = unit }
			v5[v9] = v10
		end

		table.insert(v10.boards, v6)
	end

	for _, v6 in v5 do
		local normal = v6.normal
		local unit = (-normal):Cross(Vector3.new(0, 1, 0)).Unit
		table.sort(v6.boards, function(a, b): boolean
			return a.Position:Dot(unit) < b.Position:Dot(unit)
		end)

		local board = v6.boards[1]
		local board2 = v6.boards[#v6.boards]
		local function longOf(board3) -- 4 equivalent calls inferred from this helper
			return (math.max(board3.Size.X, board3.Size.Z))
		end

		local function deepOf(board3) -- 1 equivalent call inferred from this helper
			return (math.min(board3.Size.X, board3.Size.Z))
		end

		local v7 = board.Position:Dot(unit) - longOf(board) / 2 -- inferred equivalent call
		local v8 = board2.Position:Dot(unit) + longOf(board2) / 2 -- inferred equivalent call
		local length = v8 - v7
		local tile = longOf(board) + 0.2 -- inferred equivalent call

		if #v6.boards > 1 then
			local v9 = {}

			for i = 2, #v6.boards do
				table.insert(v9, v6.boards[i].Position:Dot(unit) - v6.boards[i - 1].Position:Dot(unit))
			end

			table.sort(v9)
			tile = v9[(#v9 + 1) // 2]
		end

		local maxValue = -1e999
		local total4 = 0

		for _, board3 in v6.boards do
			local v9 = board3.Position:Dot(normal) + deepOf(board3) / 2 -- inferred equivalent call
			maxValue = math.max(maxValue, v9)
			total4 += board3.Position.Y
		end

		local average2 = total4 / #v6.boards

		local function at(p: number) -- 3 equivalent calls inferred from this helper
			return unit * p + normal * (maxValue + LEDBoards.OUT) + Vector3.new(0, average2, 0)
		end

		local centre = at((v7 + v8) / 2) -- inferred equivalent call

		local ledBoardSurface = Instance.new("Part")
		ledBoardSurface.Name = "LEDBoardSurface"
		ledBoardSurface.Anchored = true
		ledBoardSurface.CanCollide = false
		ledBoardSurface.CanQuery = false
		ledBoardSurface.CanTouch = false
		ledBoardSurface.CastShadow = false
		ledBoardSurface.Transparency = 1
		ledBoardSurface.Size = Vector3.new(length, LEDBoards.LED_HEIGHT, 0.05)
		ledBoardSurface.CFrame = CFrame.lookAt(centre, centre + normal, Vector3.new(0, 1, 0))
		ledBoardSurface.Parent = parent
		local pps = LEDBoards.PICTURE / tile
		local v9 = {
			boards = v6.boards,
			look = v6.boards[(#v6.boards + 1) // 2],
			part = ledBoardSurface,
			gui = nil,
			length = length,
			tile = tile,
			pps = pps,
			lead = (tile - longOf(board)) / 2 * pps, -- inferred equivalent call
			hpx = math.round(LEDBoards.LED_HEIGHT * pps),
			wpx = math.round(length * pps),
			s0 = 0,
			centre = centre,
			normal = normal,
			ends = { at(v7), centre, at(v8) }, -- inferred equivalent call
			a = nil,
			b = nil,
			shine = nil,
			shineGrad = nil,
			edge = nil,
			edgeW = 0,
			flash = nil
		}

		table.insert(v3, v9)
	end

	local v6 = {}
	local clone = table.clone(v3)
	table.sort(clone, function(a, b): boolean
		return a.length > b.length
	end)

	local v7 = table.remove(clone, 1)
	total2 = 0

	while v7 do
		v7.s0 = total2
		total2 += v7.length
		table.insert(v6, v7)
		local v8 = v7.ends[3]
		local v9 = 1e999
		local v10 = nil

		for k, v11 in clone do
			local magnitude = (v11.ends[1] - v8).Magnitude

			if not (magnitude < v9) then
				continue
			end

			v10 = k
			v9 = magnitude
		end

		if v10 then
			total2 += v9
			v7 = table.remove(clone, v10)
		else
			total2 += (v6[1].ends[1] - v8).Magnitude
			v7 = nil
		end
	end

	v3 = v6

	for _, v8 in v3 do
		buildGui(v8)
	end
end

local v5 = nil
local v6 = nil
local v7 = 0
local v8 = "Blue"

local function ease(value: number) -- 2 equivalent calls inferred from this helper
	local v9 = math.clamp(value, 0, 1)
	return v9 * v9 * (3 - v9 * 2)
end

local v9 = nil
local v10 = nil
local v11 = 0
local v12 = -1e999

local function programClock(p: number)
	local serverTimeNow = workspace:GetServerTimeNow()

	if serverTimeNow > 1000000000 then
		local v13 = serverTimeNow - p

		if v9 then
			if math.abs(v13 - v9) < 0.5 then
				v9 += (v13 - v9) * 0.02
				v10 = nil
			elseif v10 and math.abs(v13 - v10) < 0.25 then
				if p - v11 > 1 then
					v9 = v13
					v10 = nil
				end
			else
				v10 = v13
				v11 = p
			end
		else
			v9 = v13
		end
	end

	local v13 = p + (v9 or 0)

	if v13 < v12 and v12 - v13 < 5 then
		v13 = v12
	end

	v12 = v13
	return v13
end

local function scheduled(p: number)
	local v13 = programClock(p) % total

	for k, v14 in program do
		if v13 < v14.len then
			return k, v13
		end

		v13 -= v14.len
	end

	return 1, 0
end

local function elapsed(p, now: number) -- 2 equivalent calls inferred from this helper
	return now - p.t0
end

local function bounceY(p: number) -- 2 equivalent calls inferred from this helper
	if p < 0.32 then
		local v13 = p / 0.32
		return -(1 - v13 * v13)
	end

	local v13 = p - 0.32
	return math.abs((math.sin(v13 * 3.141592653589793 / 0.22))) * -0.2 * math.exp(-v13 * 7)
end

local v13 = {
	0.7,
	0.82,
	2.3,
	2.38,
	4.4,
	4.5,
	4.62,
	6.1,
	6.2
}
local function flicker(p: number) -- 1 equivalent call inferred from this helper
	for _, v14 in v13 do
		local v15 = p - v14

		if v15 >= 0 and v15 < 0.07 then
			return 1 - v15 / 0.07
		end
	end

	return 0
end

local function showScene(data, data2, scene, p: number, now: number)
	setImage(data2.bg, image(scene.bg)) -- inferred equivalent call
	setColor(data2.bg, scene.color) -- inferred equivalent call

	if scene.fx then
		setVisible(data2.fx, true) -- inferred equivalent call
		setImage(data2.fx, image(scene.fx)) -- inferred equivalent call
		local v14 = (scene.fxSpeed or 0) * now % data.tile
		setPos(data2.fx, -data.lead - v14 * data.pps, 0) -- inferred equivalent call
	else
		setVisible(data2.fx, false) -- inferred equivalent call
	end

	local count = #scene.fg
	local v14 = 1
	local v15 = nil
	local v16 = 0
	local v17 = 0
	local v18 = math.min(p, scene.len - 0.5)

	if count > 1 and scene.swap then
		local v19 = math.floor(v18 / scene.swap)
		local v20 = p - v19 * scene.swap
		v14 = v19 % count + 1

		if scene.bounce then
			v16 = bounceY(v20) -- inferred equivalent call
		elseif v19 > 0 and v20 < LEDBoards.ROLL then
			local v21 = ease(v20 / LEDBoards.ROLL) -- inferred equivalent call
			v15 = (v19 - 1) % count + 1
			v16 = 1 - v21
			v17 = -v21
		end
	elseif scene.bounce then
		v16 = bounceY(p) -- inferred equivalent call
	end

	local v19 = not scene.scroll and 0 or scene.scroll * math.max(0, p - (scene.scrollAfter or 0)) % data.tile

	setVisible(data2.fg1, count > 0) -- inferred equivalent call

	if count > 0 then
		setImage(data2.fg1, image(scene.fg[v14])) -- inferred equivalent call
		setPos(data2.fg1, -data.lead - v19 * data.pps, v16 * data.hpx) -- inferred equivalent call
	end

	if v15 then
		setVisible(data2.fg2, true) -- inferred equivalent call
		setImage(data2.fg2, image(scene.fg[v15])) -- inferred equivalent call
		setPos(data2.fg2, -data.lead - v19 * data.pps, v17 * data.hpx) -- inferred equivalent call
	else
		setVisible(data2.fg2, false) -- inferred equivalent call
	end

	local runner = scene.runner
	local v20 = false
	local v21 = false

	if runner then
		local v22

		if runner.kind == "tumble" then
			v22 = LEDBoards.LED_HEIGHT
		else
			v22 = LEDBoards.LED_HEIGHT * 2
		end

		local v23 = (data.length + v22 * 2 + 8) / runner.speed
		local v24 = math.max(runner.every or v23, v23)
		local v25 = p - runner.at

		if v25 >= 0 then
			local v26 = math.floor(v25 / v24)
			local v27 = v25 - v26 * v24

			if v27 < v23 and runner.at + v26 * v24 + v23 * 0.6 <= scene.len then
				local v28 = -v22 + v27 * runner.speed
				local hpx = data.hpx

				if runner.kind == "tumble" then
					local v29 = math.floor(now * 14) % 8
					setVisible(data2.r1, true) -- inferred equivalent call
					setImage(data2.r1, image2) -- inferred equivalent call
					setRect(data2.r1, Vector2.new(v29 % 4 * 256, v29 // 4 * 256), v2.tumble.size) -- inferred equivalent call
					setWidth(data2.r1, hpx, hpx) -- inferred equivalent call
					setPos(data2.r1, v28 * data.pps, 0) -- inferred equivalent call
					v20 = true

					local v30 = v28 + v22 + 1.6
					local v31 = math.round(hpx * 0.42)
					local v32 = math.abs((math.sin(v27 * 5.2))) * 0.45
					local v36 = math.floor(math.deg(v30 / (0.42 * LEDBoards.LED_HEIGHT / 2)) % 72 / 18)
					setVisible(data2.r2, true) -- inferred equivalent call
					setImage(data2.r2, image2) -- inferred equivalent call
					setRect(data2.r2, Vector2.new(v36 * 256, 512), v2.ball.size) -- inferred equivalent call
					setWidth(data2.r2, v31, v31) -- inferred equivalent call
					setPos(data2.r2, v30 * data.pps, hpx - v31 - v32 * hpx) -- inferred equivalent call
					v21 = true
				else
					local v29

					if runner.kind == "plane" then
						v29 = v2.plane
					else
						v29 = v2.car
					end

					local v30 = runner.kind ~= "plane" and 0 or math.sin(v27 * 2.4) * 0.06
					setVisible(data2.r1, true) -- inferred equivalent call
					setImage(data2.r1, image2) -- inferred equivalent call
					setRect(data2.r1, v29.at, v29.size) -- inferred equivalent call
					setWidth(data2.r1, hpx * 2, hpx) -- inferred equivalent call
					setPos(data2.r1, v28 * data.pps, v30 * hpx) -- inferred equivalent call
					v20 = true
				end
			end
		end
	end

	if not v20 then
		setVisible(data2.r1, false) -- inferred equivalent call
	end

	if not v21 then
		setVisible(data2.r2, false) -- inferred equivalent call
	end
end

local function switchTo(scene, p: number, p2: string, now: number) -- 2 equivalent calls inferred from this helper
	v6 = v5
	v5 = {
		scene = scene,
		t0 = now - p,
		switched = now,
		key = p2
	}
end

local function shineAt(scene, p: number) -- 1 equivalent call inferred from this helper
	if not scene.shine then
		return nil
	end

	local v14 = (p - scene.shine) * LEDBoards.SHINE_SPEED

	if v14 < -LEDBoards.SHINE_WIDTH or total2 + LEDBoards.SHINE_WIDTH < v14 then
		return nil
	end

	return v14
end

local function visible(data, cframe: CFrame): boolean
	if data.look.LocalTransparencyModifier > 0.5 or not data.look.Parent then
		return false
	end

	local position = cframe.Position

	if (position - data.centre):Dot(data.normal) < 0 then
		return false
	end

	local lookVector = cframe.LookVector

	for _, v14 in data.ends do
		if (v14 - position):Dot(lookVector) > 0 then
			return true
		end
	end

	return false
end

local function step()
	if #v3 == 0 then
		return
	end

	local now = os.clock()

	if now < v7 then
		local v14 = "Goal" .. v8 .. tostring(v7)

		if not v5 or v5.key ~= v14 then
			switchTo(goalScene(v8), 0, v14, now) -- inferred equivalent call
		end
	else
		local v14 = programClock(now) % total
		local v15 = nil
		local flag = true

		for k, v16 in program do
			if v14 < v16.len then
				v15 = k
				flag = false
				break
			end

			v14 -= v16.len
		end

		if flag then
			v15 = 1
			v14 = 0
		end

		local v16 = "P" .. v15

		if v5 then
			if v5.key ~= v16 then
				switchTo(program[v15], v14, v16, now) -- inferred equivalent call
			end
		else
			v5 = {
				scene = program[v15],
				t0 = now - v14,
				switched = -1e999,
				key = v16
			}
		end
	end

	local v14 = v5
	local scene = v14.scene
	local v15 = elapsed(v14, now) -- inferred equivalent call
	local v16 = now - v14.switched
	local enter = scene.enter
	local v17

	if enter == "sweep" then
		v17 = LEDBoards.SWEEP
	elseif enter == "roll" then
		v17 = LEDBoards.ROLL
	else
		v17 = LEDBoards.FLASH
	end

	local v18

	if v6 == nil then
		v18 = false
	else
		v18 = v16 < v17
	end

	local v19 = enter ~= "sweep" and 0 or v16 / LEDBoards.SWEEP * (total2 + 2)
	local v20

	if enter == "roll" then
		v20 = ease(v16 / LEDBoards.ROLL) -- inferred equivalent call
	else
		v20 = 1
	end

	local v21 = (enter ~= "flash" or not (v16 < LEDBoards.FLASH)) and 0 or 0.95 * (1 - v16 / LEDBoards.FLASH)

	if scene.flicker then
		v21 = math.max(v21, flicker(v15) * 0.55) -- inferred equivalent call
	end

	if scene.strobe and v15 < scene.strobe then
		v21 = math.max(v21, math.floor(v15 / 0.11) % 2 == 0 and 0.7 or 0)
	end

	local v22 = shineAt(scene, v15) -- inferred equivalent call
	local currentCamera = workspace.CurrentCamera
	local cframe

	if currentCamera then
		cframe = currentCamera.CFrame
	end

	local v23 = not v18 or enter == "flash"

	for _, v24 in v3 do
		local enabled

		if cframe == nil then
			enabled = false
		else
			enabled = visible(v24, cframe)
		end

		if v24.gui.Enabled ~= enabled then
			v24.gui.Enabled = enabled
		end

		if not enabled then
			continue
		end

		local hpx = v24.hpx
		local wpx = v24.wpx

		showScene(v24, v24.b, scene, v15, now)

		if v23 or not v6 then
			setVisible(v24.a.frame, false) -- inferred equivalent call
		else
			setVisible(v24.a.frame, true) -- inferred equivalent call
			showScene(v24, v24.a, v6.scene, elapsed(v6, now), now) -- inferred equivalent call
		end

		if v18 and enter == "sweep" then
			local v25 = math.clamp(v19 - v24.s0, 0, v24.length)
			setWidth(v24.b.frame, v25 * v24.pps, hpx) -- inferred equivalent call
			setPos(v24.b.frame, 0, 0) -- inferred equivalent call
			setPos(v24.a.frame, 0, 0) -- inferred equivalent call
			local v26

			if v25 > 0 then
				v26 = v25 < v24.length
			else
				v26 = false
			end

			if v26 then
				setAlpha(v24.edge, 1) -- inferred equivalent call
				setPos(v24.edge, v25 * v24.pps - v24.edgeW, 0) -- inferred equivalent call
			else
				setAlpha(v24.edge, 0) -- inferred equivalent call
			end
		else
			if v18 and enter == "roll" then
				setWidth(v24.b.frame, wpx, hpx) -- inferred equivalent call
				setPos(v24.b.frame, 0, (1 - v20) * hpx) -- inferred equivalent call
				setPos(v24.a.frame, 0, -v20 * hpx) -- inferred equivalent call
			else
				setWidth(v24.b.frame, wpx, hpx) -- inferred equivalent call
				setPos(v24.b.frame, 0, 0) -- inferred equivalent call
			end

			setAlpha(v24.edge, 0) -- inferred equivalent call
		end

		setAlpha(v24.flash, v21) -- inferred equivalent call
		local offset

		if v22 then
			offset = (v22 - v24.s0) / v24.length
		end

		if offset and offset > -0.05 and offset < 1.05 then
			setAlpha(v24.shine, 1) -- inferred equivalent call

			if v24.shine.offset ~= offset then
				v24.shine.offset = offset
				v24.shineGrad.Offset = Vector2.new(offset - 0.5, 0)
			end
		else
			setAlpha(v24.shine, 0) -- inferred equivalent call
		end
	end
end

local function preload()
	local v14 = {}

	for _, image3 in v4 do
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Image = image3
		table.insert(v14, imageLabel)
	end

	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(v14)
		end)

		for _, v15 in v14 do
			v15:Destroy()
		end
	end)
end

local function watchStadium(model)
	if not model:IsA("Model") then
		return
	end

	if parent then
		parent:Destroy()
	end

	for _, child in workspace:GetChildren() do
		if child.Name == "LEDBoardSurfaces" then
			child:Destroy()
		end
	end

	local ledBoardSurfaces = Instance.new("Folder")
	ledBoardSurfaces.Name = "LEDBoardSurfaces"
	ledBoardSurfaces.Parent = workspace
	parent = ledBoardSurfaces
	preload()
	build(model)

	local v14 = false
	model.DescendantAdded:Connect(function(descendant)
		if descendant.Name ~= LEDBoards.BOARD or v14 then
			return
		end

		v14 = true
		task.delay(1, function()
			v14 = false

			if model:IsDescendantOf(workspace) then
				build(model)
			end
		end)
	end)
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then
			for _, v15 in v3 do
				if v15.gui then
					v15.gui:Destroy()
				end
			end

			table.clear(v3)
			ledBoardSurfaces:Destroy()

			if parent == ledBoardSurfaces then
				parent = nil
			end
		end
	end)
end

function LEDBoards.OnStart()
	readImages()
	workspace.ChildAdded:Connect(function(child)
		if child.Name == LEDBoards.STADIUM then
			task.defer(watchStadium, child)
		end
	end)
	local child = workspace:FindFirstChild(LEDBoards.STADIUM)

	if child then
		task.spawn(watchStadium, child)
	end

	task.spawn(function()
		local remoteEvent = ReplicatedStorage:WaitForChild(LEDBoards.GOAL_REMOTE, 60)

		if remoteEvent and remoteEvent:IsA("RemoteEvent") then
			remoteEvent.OnClientEvent:Connect(function(p)
				if #v3 == 0 then
					return
				end

				v8 = type(p) == "table" and p.team == "Red" and "Red" or "Blue"
				v7 = os.clock() + LEDBoards.GOAL_SHOW
			end)
		end
	end)

	RunService:BindToRenderStep("LEDBoards", Enum.RenderPriority.Last.Value + 11, step)
end

return LEDBoards