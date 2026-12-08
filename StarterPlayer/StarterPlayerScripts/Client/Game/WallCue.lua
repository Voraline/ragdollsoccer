local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local PitchBounds = require((Game:WaitForChild("PitchBounds")))
local BallView = require((script.Parent:WaitForChild("BallView")))

local WallCue = {
	FAR = 12,
	NEAR = 0.3,
	WIDE = 5.5,
	TIGHT = 2.4,
	OPACITY = 0.85,
	LINE = 0.14,
	HIT_SPEED = 12,
	HIT_TIME = 0.5,
	HIT_GROW = 2.4,
	PIXELS = 50
}

local color = Color3.new(1, 1, 1)

local v = math.max(WallCue.WIDE, WallCue.TIGHT * WallCue.HIT_GROW) + 1

local function smooth(value: number) -- 5 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - v2 * 2)
end

local function circle(surfaceGui, name: string, zIndex: number)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = frame
	frame.Parent = surfaceGui
	return frame, uiStroke
end

local function newCue(name: string, wallCue)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(v, v, 0.02)
	part.Parent = wallCue
	local cue = { part = part, guis = {}, faces = {} }

	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Name = face.Name
		surfaceGui.Face = face
		surfaceGui.Adornee = part
		surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surfaceGui.PixelsPerStud = WallCue.PIXELS
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 1.2
		surfaceGui.AlwaysOnTop = false
		surfaceGui.Enabled = false

		local fill, v2 = circle(surfaceGui, "Fill", 1)
		v2.Enabled = false
		local glow, glowStroke = circle(surfaceGui, "Glow", 2)
		local ring, ringStroke = circle(surfaceGui, "Ring", 3)
		surfaceGui.Parent = part
		table.insert(cue.guis, surfaceGui)
		table.insert(cue.faces, {
			ring = ring,
			ringStroke = ringStroke,
			glow = glow,
			glowStroke = glowStroke,
			fill = fill
		})
	end

	return cue
end

local function draw(p, p2: number, alpha: number, flash: number)
	local enabled = alpha > 0.005

	for k, v2 in p.guis do
		v2.Enabled = enabled

		if not enabled then
			continue
		end

		local face = p.faces[k]
		local v3 = p2 / v
		local v4 = WallCue.LINE * WallCue.PIXELS
		face.ring.Size = UDim2.fromScale(v3, v3)
		face.ringStroke.Thickness = v4 * (1 - flash * 0.6 * (1 - alpha))
		face.ringStroke.Transparency = 1 - WallCue.OPACITY * alpha

		local v5 = math.max(v3 - 2.5 * WallCue.LINE / v, 0)
		face.glow.Size = UDim2.fromScale(v5, v5)
		face.glowStroke.Thickness = v4 * 3.5
		face.glowStroke.Transparency = 1 - alpha * 0.22
		face.fill.Size = UDim2.fromScale(v3, v3)
		face.fill.BackgroundTransparency = 1 - alpha * 0.12 * (1 - flash)
	end
end

local function spot(wall, position: Vector3, p: number, ground: number) -- 1 equivalent call inferred from this helper
	local v2 = math.max(position.Y, (wall.above or ground) + p / 2 + 1.75 * WallCue.LINE + 0.05)

	if wall.axis == "X" then
		return (Vector3.new(wall.at, v2, position.Z))
	end

	return (Vector3.new(position.X, v2, wall.at))
end

local function onWall(wall, position: Vector3, p: number)
	local v2 = if wall.axis == "X" then position.Z else position.X
	local v3 = math.min(smooth((v2 - wall.lo) / p + 0.5), smooth((wall.hi - v2) / p + 0.5)) -- inferred equivalent call

	for _, opening in wall.openings do
		local v4 = math.min(position.Z - opening.zLo, opening.zHi - position.Z)

		if -p < v4 then
			v3 = math.min(v3, smooth(0.5 - v4 / p)) -- inferred equivalent call
		end
	end

	if wall.above then
		return (math.min(v3, smooth((position.Y - wall.above) / 0.8))) -- inferred equivalent call
	end

	return v3
end

local flag = false

function WallCue.OnStart()
	if flag then
		return
	end

	flag = true
	local wallCue = Instance.new("Folder")
	wallCue.Name = "WallCue"
	wallCue.Parent = workspace

	local v2 = {}
	local v3 = {}
	local v4 = {}
	local v5 = {}
	local v6 = nil
	local v7 = {}

	RunService:BindToRenderStep("WallCue", Enum.RenderPriority.Camera.Value + 1, function(p: number)
		local v8 = PitchBounds.get()
		local ball = BallView.getBall()
		local position = BallView.getPosition()

		if v8 and ball and position then
			local v9 = ball.Size.X / 2
			local vector

			if v6 and p > 0 and (position - v6).Magnitude < 15 then
				vector = (position - v6) / p
			end

			v6 = position

			for _, v10 in v3 do
				v10.weight = 0
				v10.at = Vector3.new(0, 0, 0)
				v10.d = 0
				v10.alpha = 0
				v10.flash = 0
			end

			for _, wall in v8.walls do
				local gap = PitchBounds.gap(wall, position, v9)
				local v10 = 1 - smooth((gap - WallCue.NEAR) / (WallCue.FAR - WallCue.NEAR)) -- inferred equivalent call

				local v11 = gap < -v9 and 0 or v10

				local v12 = WallCue.WIDE + (WallCue.TIGHT - WallCue.WIDE) * v11
				local v13 = v11 * onWall(wall, position, v12 / 2)

				local v14 = not vector and 0 or -vector:Dot(wall.normal)
				local v15 = v7[wall] or 0
				v7[wall] = v14

				if
					WallCue.HIT_SPEED < v15
					and v14 < 0
					and gap < 1
					and onWall(wall, position, WallCue.TIGHT / 2) > 0.5
				then
					v5[wall] = 0
				end

				local v16 = 0
				local v17 = v5[wall]

				if v17 then
					local v18 = v17 / WallCue.HIT_TIME

					if v18 >= 1 then
						v5[wall] = nil
					else
						v5[wall] = v17 + p
						v16 = (1 - v18) ^ 1.5
						v12 += (WallCue.TIGHT * (1 + (WallCue.HIT_GROW - 1) * (1 - (1 - v18) ^ 3)) - v12) * v16
						v13 = math.max(v13, v16 * onWall(wall, position, WallCue.TIGHT / 2))
					end
				end

				if not (v13 > 0.005) then
					continue
				end

				local v18 = v4[wall]

				if not v18 then
					v18 = wall.axis .. wall.sign
					v4[wall] = v18
				end

				local v19 = v3[v18]

				if not v19 then
					v19 = {
						weight = 0,
						at = Vector3.new(0, 0, 0),
						d = 0,
						alpha = 0,
						flash = 0,
						normal = wall.normal
					}
					v3[v18] = v19
				end

				v19.weight += v13
				v19.at += spot(wall, position, v12, v8.ground) * v13 -- inferred equivalent call
				v19.d += v12 * v13
				v19.alpha = math.max(v19.alpha, v13)
				v19.flash = math.max(v19.flash, v16)
			end

			for k, v10 in v3 do
				local v11 = v2[k]

				if v10.weight > 0 then
					if not v11 then
						v11 = newCue("Wall", wallCue)
						v2[k] = v11
					end

					local v12 = v10.at / v10.weight
					v11.part.CFrame = CFrame.lookAt(v12, v12 + v10.normal)
					draw(v11, v10.d / v10.weight, v10.alpha, v10.flash)
				elseif v11 then
					for _, v12 in v11.guis do
						v12.Enabled = false
					end
				end
			end
		else
			for _, v9 in v2 do
				for _, v10 in v9.guis do
					v10.Enabled = false
				end
			end

			table.clear(v5)
			v6 = nil
		end
	end)
end

return WallCue