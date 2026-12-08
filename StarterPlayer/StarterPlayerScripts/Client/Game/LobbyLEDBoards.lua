local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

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

local v3 = { Ragdoll = true, Ticker = true }
local LobbyLEDBoards = {}
LobbyLEDBoards.STADIUM = "ProStadium"
LobbyLEDBoards.BOARD = "AdBoard"
LobbyLEDBoards.RIBBON = "LEDRibbon"
LobbyLEDBoards.GOAL_REMOTE = "GoalPopup"
LobbyLEDBoards.LED_HEIGHT = 2.72
LobbyLEDBoards.OUT = 0.04
LobbyLEDBoards.BRIGHTNESS = 1.7
LobbyLEDBoards.PICTURE = 1024
LobbyLEDBoards.SWEEP = 1.8
LobbyLEDBoards.ROLL = 0.45
LobbyLEDBoards.FLASH = 0.45
LobbyLEDBoards.SHINE_SPEED = 520
LobbyLEDBoards.SHINE_WIDTH = 7
LobbyLEDBoards.GOAL_SHOW = 7
LobbyLEDBoards.MAX_DISTANCE = 300

for i = #program, 1, -1 do
	if not v3[program[i].name] then
		table.remove(program, i)
	end
end

LobbyLEDBoards.PROGRAM = program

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
		len = LobbyLEDBoards.GOAL_SHOW,
		enter = "flash",
		strobe = 1.5
	}
end

local total = 0

for _, v4 in program do
	total += v4.len
end

local LocalPlayer = Players.LocalPlayer
local v4 = {}
local total2 = 0
local parent = nil
local v5 = {}
local image2 = ""

local function image(p: string?) -- 5 equivalent calls inferred from this helper
	if p then
		return v5[p] or ""
	end

	return ""
end

local function imageSource() -- 1 equivalent call inferred from this helper
	return script.Parent:FindFirstChild("LEDBoards") or script
end

local function readImages()
	for k, v6 in imageSource():GetAttributes() do -- inferred equivalent call
		if string.sub(k, 1, 6) ~= "Image_" then
			continue
		end

		if typeof(v6) == "number" and v6 > 0 then
			v5[string.sub(k, 7)] = "rbxassetid://" .. tostring(v6)
		elseif typeof(v6) == "string" and v6 ~= "" then
			v5[string.sub(k, 7)] = v6
		end
	end

	image2 = v5.runners or ""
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
	local v6 = (math.round)(p)
	local v7 = (math.round)(p2)

	if state.x ~= v6 or state.y ~= v7 then
		state.x = v6
		state.y = v7
		state.inst.Position = UDim2.fromOffset(v6, v7)
	end
end

local function setWidth(state, p: number, p2: number) -- 6 equivalent calls inferred from this helper
	local v6 = math.max(0, (math.round(p)))

	if state.w ~= v6 then
		state.w = v6
		state.inst.Size = UDim2.fromOffset(v6, p2)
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
	imageLabel.TileSize = UDim2.fromOffset(LobbyLEDBoards.PICTURE, p.hpx)
	imageLabel.Size = UDim2.fromOffset(LobbyLEDBoards.PICTURE * p2, p.hpx)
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
	local v6 = slot(imageLabel) -- inferred equivalent call
	v6.vis = false
	return v6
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
	local v6 = math.ceil(state.wpx / LobbyLEDBoards.PICTURE) + 2
	local v7 = {
		frame = slot(frame), -- inferred equivalent call
		bg = tiled(frame, "Background", 1, state, v6),
		fx = tiled(frame, "Effect", 2, state, v6),
		fg1 = tiled(frame, "Line1", 3, state, v6),
		fg2 = tiled(frame, "Line2", 3, state, v6),
		r1 = sprite(frame, "Runner1", 4), -- inferred equivalent call
		r2 = sprite(frame, "Runner2", 5) -- inferred equivalent call
	}

	v7.bg.inst.BorderSizePixel = 0
	return v7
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
	local v6 = slot(frame) -- inferred equivalent call
	v6.vis = false
	v6.alpha = 0
	return v6
end

local function buildGui(state)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui then
		return
	end

	local lobbyLEDBoardScreen = Instance.new("SurfaceGui")
	lobbyLEDBoardScreen.Name = "LobbyLEDBoardScreen"
	lobbyLEDBoardScreen.Adornee = state.part
	lobbyLEDBoardScreen.Face = Enum.NormalId.Front
	lobbyLEDBoardScreen.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	lobbyLEDBoardScreen.PixelsPerStud = state.pps
	lobbyLEDBoardScreen.LightInfluence = 0
	lobbyLEDBoardScreen.Brightness = LobbyLEDBoards.BRIGHTNESS
	lobbyLEDBoardScreen.MaxDistance = LobbyLEDBoards.MAX_DISTANCE
	lobbyLEDBoardScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	lobbyLEDBoardScreen.ResetOnSpawn = false
	state.gui = lobbyLEDBoardScreen
	local screen = Instance.new("Frame")
	screen.Name = "Screen"
	screen.BackgroundColor3 = Color3.new(0, 0, 0)
	screen.BorderSizePixel = 0
	screen.Size = UDim2.fromScale(1, 1)
	screen.ClipsDescendants = true
	screen.Parent = lobbyLEDBoardScreen
	state.a = group(screen, "Old", 1, state)
	state.b = group(screen, "New", 2, state)

	state.shine = plainFrame(screen, "Shine", 3, color2, state.wpx, state.hpx) -- inferred equivalent call
	local uiGradient = Instance.new("UIGradient")
	local v6 = math.clamp(LobbyLEDBoards.SHINE_WIDTH / 2 / state.length, 0.0005, 0.2)
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(math.max(0.001, 0.5 - v6), 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(math.min(0.999, v6 + 0.5), 1),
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
	face.TileSize = UDim2.fromOffset(LobbyLEDBoards.PICTURE, state.hpx)
	face.Size = UDim2.fromOffset(
		LobbyLEDBoards.PICTURE * (math.ceil(state.wpx / LobbyLEDBoards.PICTURE) + 2),
		state.hpx
	)
	face.Position = UDim2.fromOffset(-state.lead, 0)
	face.Image = image("overlay") -- inferred equivalent call
	face.ZIndex = 6
	face.Parent = screen
	lobbyLEDBoardScreen.Enabled = false
	lobbyLEDBoardScreen.Parent = playerGui
end

local function build(folder)
	for _, v6 in v4 do
		if v6.gui then
			v6.gui:Destroy()
		end

		v6.part:Destroy()
	end

	table.clear(v4)

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if playerGui then
		for _, child in playerGui:GetChildren() do
			if child.Name == "LobbyLEDBoardScreen" then
				child:Destroy()
			end
		end
	end

	local parts = {}
	local total3 = Vector3.new(0, 0, 0)

	for _, part in folder:GetDescendants() do
		if not (part.Name == LobbyLEDBoards.BOARD and part:IsA("BasePart")) then
			continue
		end

		table.insert(parts, part)
		total3 += part.Position
	end

	if #parts == 0 or not parent then
		return
	end

	local average = total3 / #parts
	local v6 = {}

	for _, v7 in parts do
		local cframe = v7.CFrame
		local size = v7.Size
		local v8

		if size.X < size.Z then
			v8 = cframe.RightVector
		else
			v8 = cframe.LookVector
		end

		local unit = Vector3.new(v8.X, 0, v8.Z).Unit
		local v9 = average - v7.Position

		if unit:Dot((Vector3.new(v9.X, 0, v9.Z))) < 0 then
			unit = -unit
		end

		local v10 = string.format("%d,%d", math.round(unit.X * 4), (math.round(unit.Z * 4)))
		local v11 = v6[v10]

		if not v11 then
			v11 = { boards = {}, normal = unit }
			v6[v10] = v11
		end

		table.insert(v11.boards, v7)
	end

	for _, v7 in v6 do
		local normal = v7.normal
		local unit = (-normal):Cross(Vector3.new(0, 1, 0)).Unit
		table.sort(v7.boards, function(a, b): boolean
			return a.Position:Dot(unit) < b.Position:Dot(unit)
		end)

		local board = v7.boards[1]
		local board2 = v7.boards[#v7.boards]
		local function longOf(board3) -- 4 equivalent calls inferred from this helper
			return (math.max(board3.Size.X, board3.Size.Z))
		end

		local function deepOf(board3) -- 1 equivalent call inferred from this helper
			return (math.min(board3.Size.X, board3.Size.Z))
		end

		local v8 = board.Position:Dot(unit) - longOf(board) / 2 -- inferred equivalent call
		local v9 = board2.Position:Dot(unit) + longOf(board2) / 2 -- inferred equivalent call
		local length = v9 - v8
		local tile = longOf(board) + 0.2 -- inferred equivalent call

		if #v7.boards > 1 then
			local v10 = {}

			for i = 2, #v7.boards do
				table.insert(v10, v7.boards[i].Position:Dot(unit) - v7.boards[i - 1].Position:Dot(unit))
			end

			table.sort(v10)
			tile = v10[(#v10 + 1) // 2]
		end

		local maxValue = -1e999
		local total4 = 0

		for _, board3 in v7.boards do
			local v10 = board3.Position:Dot(normal) + deepOf(board3) / 2 -- inferred equivalent call
			maxValue = math.max(maxValue, v10)
			total4 += board3.Position.Y
		end

		local average2 = total4 / #v7.boards

		local function at(p: number) -- 3 equivalent calls inferred from this helper
			return unit * p + normal * (maxValue + LobbyLEDBoards.OUT) + Vector3.new(0, average2, 0)
		end

		local centre = at((v8 + v9) / 2) -- inferred equivalent call

		local ledBoardSurface = Instance.new("Part")
		ledBoardSurface.Name = "LEDBoardSurface"
		ledBoardSurface.Anchored = true
		ledBoardSurface.CanCollide = false
		ledBoardSurface.CanQuery = false
		ledBoardSurface.CanTouch = false
		ledBoardSurface.CastShadow = false
		ledBoardSurface.Transparency = 1
		ledBoardSurface.Size = Vector3.new(length, LobbyLEDBoards.LED_HEIGHT, 0.05)
		ledBoardSurface.CFrame = CFrame.lookAt(centre, centre + normal, Vector3.new(0, 1, 0))
		ledBoardSurface.Parent = parent
		local pps = LobbyLEDBoards.PICTURE / tile
		local v10 = {
			boards = v7.boards,
			look = v7.boards[(#v7.boards + 1) // 2],
			part = ledBoardSurface,
			gui = nil,
			length = length,
			tile = tile,
			pps = pps,
			lead = (tile - longOf(board)) / 2 * pps, -- inferred equivalent call
			hpx = math.round(LobbyLEDBoards.LED_HEIGHT * pps),
			wpx = math.round(length * pps),
			s0 = 0,
			centre = centre,
			normal = normal,
			ends = { at(v8), centre, at(v9) }, -- inferred equivalent call
			a = nil,
			b = nil,
			shine = nil,
			shineGrad = nil,
			edge = nil,
			edgeW = 0,
			flash = nil
		}

		table.insert(v4, v10)
	end

	local v7 = {}
	local clone = table.clone(v4)
	table.sort(clone, function(a, b): boolean
		return a.length > b.length
	end)

	local v8 = table.remove(clone, 1)
	total2 = 0

	while v8 do
		v8.s0 = total2
		total2 += v8.length
		table.insert(v7, v8)
		local v9 = v8.ends[3]
		local v10 = 1e999
		local v11 = nil

		for k, v12 in clone do
			local magnitude = (v12.ends[1] - v9).Magnitude

			if not (magnitude < v10) then
				continue
			end

			v11 = k
			v10 = magnitude
		end

		if v11 then
			total2 += v10
			v8 = table.remove(clone, v11)
		else
			total2 += (v7[1].ends[1] - v9).Magnitude
			v8 = nil
		end
	end

	v4 = v7

	for _, v9 in v4 do
		buildGui(v9)
	end
end

local v6 = nil
local v7 = nil
local v8 = 0
local v9 = "Blue"

local function ease(value: number) -- 2 equivalent calls inferred from this helper
	local v10 = math.clamp(value, 0, 1)
	return v10 * v10 * (3 - v10 * 2)
end

local v10 = nil
local v11 = nil
local v12 = 0
local v13 = -1e999

local function programClock(p: number)
	local serverTimeNow = workspace:GetServerTimeNow()

	if serverTimeNow > 1000000000 then
		local v14 = serverTimeNow - p

		if v10 then
			if math.abs(v14 - v10) < 0.5 then
				v10 += (v14 - v10) * 0.02
				v11 = nil
			elseif v11 and math.abs(v14 - v11) < 0.25 then
				if p - v12 > 1 then
					v10 = v14
					v11 = nil
				end
			else
				v11 = v14
				v12 = p
			end
		else
			v10 = v14
		end
	end

	local v14 = p + (v10 or 0)

	if v14 < v13 and v13 - v14 < 5 then
		v14 = v13
	end

	v13 = v14
	return v14
end

local function scheduled(p: number)
	local v14 = programClock(p) % total

	for k, v15 in program do
		if v14 < v15.len then
			return k, v14
		end

		v14 -= v15.len
	end

	return 1, 0
end

local function elapsed(p, now: number) -- 2 equivalent calls inferred from this helper
	return now - p.t0
end

local function bounceY(p: number) -- 2 equivalent calls inferred from this helper
	if p < 0.32 then
		local v14 = p / 0.32
		return -(1 - v14 * v14)
	end

	local v14 = p - 0.32
	return math.abs((math.sin(v14 * 3.141592653589793 / 0.22))) * -0.2 * math.exp(-v14 * 7)
end

local v14 = {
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
	for _, v15 in v14 do
		local v16 = p - v15

		if v16 >= 0 and v16 < 0.07 then
			return 1 - v16 / 0.07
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
		local v15 = (scene.fxSpeed or 0) * now % data.tile
		setPos(data2.fx, -data.lead - v15 * data.pps, 0) -- inferred equivalent call
	else
		setVisible(data2.fx, false) -- inferred equivalent call
	end

	local count = #scene.fg
	local v15 = 1
	local v16 = nil
	local v17 = 0
	local v18 = 0
	local v19 = math.min(p, scene.len - 0.5)

	if count > 1 and scene.swap then
		local v20 = math.floor(v19 / scene.swap)
		local v21 = p - v20 * scene.swap
		v15 = v20 % count + 1

		if scene.bounce then
			v17 = bounceY(v21) -- inferred equivalent call
		elseif v20 > 0 and v21 < LobbyLEDBoards.ROLL then
			local v22 = ease(v21 / LobbyLEDBoards.ROLL) -- inferred equivalent call
			v16 = (v20 - 1) % count + 1
			v17 = 1 - v22
			v18 = -v22
		end
	elseif scene.bounce then
		v17 = bounceY(p) -- inferred equivalent call
	end

	local v20 = not scene.scroll and 0 or scene.scroll * math.max(0, p - (scene.scrollAfter or 0)) % data.tile

	setVisible(data2.fg1, count > 0) -- inferred equivalent call

	if count > 0 then
		setImage(data2.fg1, image(scene.fg[v15])) -- inferred equivalent call
		setPos(data2.fg1, -data.lead - v20 * data.pps, v17 * data.hpx) -- inferred equivalent call
	end

	if v16 then
		setVisible(data2.fg2, true) -- inferred equivalent call
		setImage(data2.fg2, image(scene.fg[v16])) -- inferred equivalent call
		setPos(data2.fg2, -data.lead - v20 * data.pps, v18 * data.hpx) -- inferred equivalent call
	else
		setVisible(data2.fg2, false) -- inferred equivalent call
	end

	local runner = scene.runner
	local v21 = false
	local v22 = false

	if runner then
		local v23

		if runner.kind == "tumble" then
			v23 = LobbyLEDBoards.LED_HEIGHT
		else
			v23 = LobbyLEDBoards.LED_HEIGHT * 2
		end

		local v24 = (data.length + v23 * 2 + 8) / runner.speed
		local v25 = math.max(runner.every or v24, v24)
		local v26 = p - runner.at

		if v26 >= 0 then
			local v27 = math.floor(v26 / v25)
			local v28 = v26 - v27 * v25

			if v28 < v24 and runner.at + v27 * v25 + v24 * 0.6 <= scene.len then
				local v29 = -v23 + v28 * runner.speed
				local hpx = data.hpx

				if runner.kind == "tumble" then
					local v30 = math.floor(now * 14) % 8
					setVisible(data2.r1, true) -- inferred equivalent call
					setImage(data2.r1, image2) -- inferred equivalent call
					setRect(data2.r1, Vector2.new(v30 % 4 * 256, v30 // 4 * 256), v2.tumble.size) -- inferred equivalent call
					setWidth(data2.r1, hpx, hpx) -- inferred equivalent call
					setPos(data2.r1, v29 * data.pps, 0) -- inferred equivalent call
					v21 = true

					local v31 = v29 + v23 + 1.6
					local v32 = math.round(hpx * 0.42)
					local v36 = math.abs((math.sin(v28 * 5.2))) * 0.45
					local v37 = math.floor(math.deg(v31 / (0.42 * LobbyLEDBoards.LED_HEIGHT / 2)) % 72 / 18)
					setVisible(data2.r2, true) -- inferred equivalent call
					setImage(data2.r2, image2) -- inferred equivalent call
					setRect(data2.r2, Vector2.new(v37 * 256, 512), v2.ball.size) -- inferred equivalent call
					setWidth(data2.r2, v32, v32) -- inferred equivalent call
					setPos(data2.r2, v31 * data.pps, hpx - v32 - v36 * hpx) -- inferred equivalent call
					v22 = true
				else
					local v30

					if runner.kind == "plane" then
						v30 = v2.plane
					else
						v30 = v2.car
					end

					local v31 = runner.kind ~= "plane" and 0 or math.sin(v28 * 2.4) * 0.06
					setVisible(data2.r1, true) -- inferred equivalent call
					setImage(data2.r1, image2) -- inferred equivalent call
					setRect(data2.r1, v30.at, v30.size) -- inferred equivalent call
					setWidth(data2.r1, hpx * 2, hpx) -- inferred equivalent call
					setPos(data2.r1, v29 * data.pps, v31 * hpx) -- inferred equivalent call
					v21 = true
				end
			end
		end
	end

	if not v21 then
		setVisible(data2.r1, false) -- inferred equivalent call
	end

	if not v22 then
		setVisible(data2.r2, false) -- inferred equivalent call
	end
end

local function switchTo(scene, p: number, p2: string, now: number) -- 2 equivalent calls inferred from this helper
	v7 = v6
	v6 = {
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

	local v15 = (p - scene.shine) * LobbyLEDBoards.SHINE_SPEED

	if v15 < -LobbyLEDBoards.SHINE_WIDTH or total2 + LobbyLEDBoards.SHINE_WIDTH < v15 then
		return nil
	end

	return v15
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

	for _, v15 in data.ends do
		if (v15 - position):Dot(lookVector) > 0 then
			return true
		end
	end

	return false
end

local function step()
	if #v4 == 0 then
		return
	end

	local now = os.clock()

	if now < v8 then
		local v15 = "Goal" .. v9 .. tostring(v8)

		if not v6 or v6.key ~= v15 then
			switchTo(goalScene(v9), 0, v15, now) -- inferred equivalent call
		end
	else
		local v15 = programClock(now) % total
		local v16 = nil
		local flag = true

		for k, v17 in program do
			if v15 < v17.len then
				v16 = k
				flag = false
				break
			end

			v15 -= v17.len
		end

		if flag then
			v16 = 1
			v15 = 0
		end

		local v17 = "P" .. v16

		if v6 then
			if v6.key ~= v17 then
				switchTo(program[v16], v15, v17, now) -- inferred equivalent call
			end
		else
			v6 = {
				scene = program[v16],
				t0 = now - v15,
				switched = -1e999,
				key = v17
			}
		end
	end

	local v15 = v6
	local scene = v15.scene
	local v16 = elapsed(v15, now) -- inferred equivalent call
	local v17 = now - v15.switched
	local enter = scene.enter
	local v18

	if enter == "sweep" then
		v18 = LobbyLEDBoards.SWEEP
	elseif enter == "roll" then
		v18 = LobbyLEDBoards.ROLL
	else
		v18 = LobbyLEDBoards.FLASH
	end

	local v19

	if v7 == nil then
		v19 = false
	else
		v19 = v17 < v18
	end

	local v20 = enter ~= "sweep" and 0 or v17 / LobbyLEDBoards.SWEEP * (total2 + 2)
	local v21

	if enter == "roll" then
		v21 = ease(v17 / LobbyLEDBoards.ROLL) -- inferred equivalent call
	else
		v21 = 1
	end

	local v22 = (enter ~= "flash" or not (v17 < LobbyLEDBoards.FLASH)) and 0 or 0.95 * (1 - v17 / LobbyLEDBoards.FLASH)

	if scene.flicker then
		v22 = math.max(v22, flicker(v16) * 0.55) -- inferred equivalent call
	end

	if scene.strobe and v16 < scene.strobe then
		v22 = math.max(v22, math.floor(v16 / 0.11) % 2 == 0 and 0.7 or 0)
	end

	local v23 = shineAt(scene, v16) -- inferred equivalent call
	local currentCamera = workspace.CurrentCamera
	local cframe

	if currentCamera then
		cframe = currentCamera.CFrame
	end

	local v24 = not v19 or enter == "flash"

	for _, v25 in v4 do
		local enabled

		if cframe == nil then
			enabled = false
		else
			enabled = visible(v25, cframe)
		end

		if v25.gui.Enabled ~= enabled then
			v25.gui.Enabled = enabled
		end

		if not enabled then
			continue
		end

		local hpx = v25.hpx
		local wpx = v25.wpx

		showScene(v25, v25.b, scene, v16, now)

		if v24 or not v7 then
			setVisible(v25.a.frame, false) -- inferred equivalent call
		else
			setVisible(v25.a.frame, true) -- inferred equivalent call
			showScene(v25, v25.a, v7.scene, elapsed(v7, now), now) -- inferred equivalent call
		end

		if v19 and enter == "sweep" then
			local v26 = math.clamp(v20 - v25.s0, 0, v25.length)
			setWidth(v25.b.frame, v26 * v25.pps, hpx) -- inferred equivalent call
			setPos(v25.b.frame, 0, 0) -- inferred equivalent call
			setPos(v25.a.frame, 0, 0) -- inferred equivalent call
			local v27

			if v26 > 0 then
				v27 = v26 < v25.length
			else
				v27 = false
			end

			if v27 then
				setAlpha(v25.edge, 1) -- inferred equivalent call
				setPos(v25.edge, v26 * v25.pps - v25.edgeW, 0) -- inferred equivalent call
			else
				setAlpha(v25.edge, 0) -- inferred equivalent call
			end
		else
			if v19 and enter == "roll" then
				setWidth(v25.b.frame, wpx, hpx) -- inferred equivalent call
				setPos(v25.b.frame, 0, (1 - v21) * hpx) -- inferred equivalent call
				setPos(v25.a.frame, 0, -v21 * hpx) -- inferred equivalent call
			else
				setWidth(v25.b.frame, wpx, hpx) -- inferred equivalent call
				setPos(v25.b.frame, 0, 0) -- inferred equivalent call
			end

			setAlpha(v25.edge, 0) -- inferred equivalent call
		end

		setAlpha(v25.flash, v22) -- inferred equivalent call
		local offset

		if v23 then
			offset = (v23 - v25.s0) / v25.length
		end

		if offset and offset > -0.05 and offset < 1.05 then
			setAlpha(v25.shine, 1) -- inferred equivalent call

			if v25.shine.offset ~= offset then
				v25.shine.offset = offset
				v25.shineGrad.Offset = Vector2.new(offset - 0.5, 0)
			end
		else
			setAlpha(v25.shine, 0) -- inferred equivalent call
		end
	end
end

local function preload()
	local v15 = {}

	for _, image3 in v5 do
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Image = image3
		table.insert(v15, imageLabel)
	end

	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(v15)
		end)

		for _, v16 in v15 do
			v16:Destroy()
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
		if child.Name == "LobbyLEDBoardSurfaces" then
			child:Destroy()
		end
	end

	local lobbyLEDBoardSurfaces = Instance.new("Folder")
	lobbyLEDBoardSurfaces.Name = "LobbyLEDBoardSurfaces"
	lobbyLEDBoardSurfaces.Parent = workspace
	parent = lobbyLEDBoardSurfaces
	preload()
	build(model)

	local v15 = false
	model.DescendantAdded:Connect(function(descendant)
		if descendant.Name ~= LobbyLEDBoards.BOARD or v15 then
			return
		end

		v15 = true
		task.delay(1, function()
			v15 = false

			if model:IsDescendantOf(workspace) then
				build(model)
			end
		end)
	end)
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then
			for _, v16 in v4 do
				if v16.gui then
					v16.gui:Destroy()
				end
			end

			table.clear(v4)
			lobbyLEDBoardSurfaces:Destroy()

			if parent == lobbyLEDBoardSurfaces then
				parent = nil
			end
		end
	end)
end

function LobbyLEDBoards.OnStart()
	readImages()
	task.spawn(function()
		local lobby = workspace:WaitForChild("Lobby", 120)

		if not lobby then
			return
		end

		local v15 = lobby:FindFirstChild(LobbyLEDBoards.RIBBON, true)
		local total3 = 0

		while not v15 and total3 < 120 do
			total3 += task.wait(1)
			v15 = lobby:FindFirstChild(LobbyLEDBoards.RIBBON, true)
		end

		if not v15 then
			return
		end

		watchStadium(v15)

		local part = v15:FindFirstChild(LobbyLEDBoards.BOARD)

		if part and part:IsA("BasePart") then
			local flag = false
			part:GetPropertyChangedSignal("CFrame"):Connect(function()
				if flag then
					return
				end

				flag = true
				task.delay(1, function()
					flag = false

					if v15:IsDescendantOf(workspace) then
						build(v15)
					end
				end)
			end)
		end
	end)
	task.spawn(function()
		local remoteEvent = ReplicatedStorage:WaitForChild(LobbyLEDBoards.GOAL_REMOTE, 60)

		if remoteEvent and remoteEvent:IsA("RemoteEvent") then
			remoteEvent.OnClientEvent:Connect(function(p)
				if #v4 == 0 then
					return
				end

				v9 = type(p) == "table" and p.team == "Red" and "Red" or "Blue"
				v8 = os.clock() + LobbyLEDBoards.GOAL_SHOW
			end)
		end
	end)

	RunService:BindToRenderStep("LobbyLEDBoards", Enum.RenderPriority.Last.Value + 11, step)
end

return LobbyLEDBoards