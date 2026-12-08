local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("2BFFAC")

local Spotlight = {}

local v = nil
local v2 = nil
local renderSteppedConnection = nil
local v3 = nil
local v4 = Vector2.zero
local v5 = 1
local v6 = 1

local function frame(name: string, tutorialSpotlight) -- 4 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BackgroundColor3 = color
	frame2.BackgroundTransparency = 1
	frame2.BorderSizePixel = 0
	frame2.Parent = tutorialSpotlight
	return frame2
end

local function circle(name: string, color3: Color3, tutorialSpotlight)
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.BackgroundTransparency = 1
	frame2.BorderSizePixel = 0
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame2
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color3
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = frame2
	frame2.Parent = tutorialSpotlight
	return frame2, uiStroke
end

local function build()
	local tutorialSpotlight = Instance.new("ScreenGui")
	tutorialSpotlight.Name = "TutorialSpotlight"
	tutorialSpotlight.IgnoreGuiInset = true

	tutorialSpotlight.ScreenInsets = Enum.ScreenInsets.None
	tutorialSpotlight.ResetOnSpawn = false
	tutorialSpotlight.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("GameUI")
	tutorialSpotlight.DisplayOrder = (not (gameUI and gameUI:IsA("ScreenGui")) and 0 or gameUI.DisplayOrder) - 2
	local frame2 = frame("Top", tutorialSpotlight) -- inferred equivalent call
	local frame3 = frame("Bottom", tutorialSpotlight) -- inferred equivalent call
	local frame4 = frame("Left", tutorialSpotlight) -- inferred equivalent call
	local frame5 = frame("Right", tutorialSpotlight) -- inferred equivalent call
	local box = Instance.new("ImageLabel")
	box.Name = "Box"
	box.Image = "rbxassetid://123187692333914"
	box.ImageColor3 = color
	box.ImageTransparency = 1
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Parent = tutorialSpotlight
	local ring, ringStroke = circle("Ring", color2, tutorialSpotlight)
	ringStroke.Transparency = 1
	local oval = Instance.new("Path2D")
	oval.Name = "Oval"
	oval.Color3 = color2
	oval.Closed = true
	oval.Visible = false
	oval.ZIndex = 2
	oval.Parent = tutorialSpotlight
	tutorialSpotlight.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return {
		gui = tutorialSpotlight,
		sides = { frame2, frame3, frame4, frame5 },
		box = box,
		ring = ring,
		ringStroke = ringStroke,
		oval = oval
	}
end

local function locate(instance)
	if typeof(instance) == "function" then
		return instance()
	end

	if not (typeof(instance) == "Instance" and instance.Parent) then
		return nil, 0
	end

	if instance:IsA("BasePart") then
		return instance.Position, instance.Size.Magnitude / 2
	end

	if instance:IsA("Model") then
		local boundingBox, v7 = instance:GetBoundingBox()
		return boundingBox.Position, v7.Magnitude / 2
	end

	return nil, 0
end

local function fit(currentCamera, viewportSize: Vector2, p)
	local halfSize = p.size / 2
	local vector2 = Vector2.new(1e999, 1e999)
	local v7 = -vector2
	local count = 0

	for i = 0, 7 do
		local v8

		if i % 2 == 0 then
			v8 = -halfSize.X
		else
			v8 = halfSize.X
		end

		local v9

		if i // 2 % 2 == 0 then
			v9 = -halfSize.Y
		else
			v9 = halfSize.Y
		end

		local v10

		if i // 4 == 0 then
			v10 = -halfSize.Z
		else
			v10 = halfSize.Z
		end

		local worldToViewportPoint = currentCamera:WorldToViewportPoint(p.cframe * Vector3.new(v8, v9, v10))

		if worldToViewportPoint.Z > 0 then
			local vector2_2 = Vector2.new(worldToViewportPoint.X, worldToViewportPoint.Y)
			vector2 = vector2:Min(vector2_2)
			v7 = v7:Max(vector2_2)
		else
			count += 1
		end
	end

	if count == 8 then
		return nil, Vector2.zero
	end

	if count > 0 then
		return viewportSize / 2, viewportSize * 0.7071067811865476
	end

	local v8 = viewportSize.Y * 0.07
	local v9 = (v7 - vector2) * 0.7071067811865476
	return (vector2 + v7) / 2, Vector2.new(math.max(v9.X, v8), (math.max(v9.Y, v8)))
end

local function place(data, viewportSize: Vector2, vector2: Vector2, vector2_2: Vector2, flag: boolean)
	local function set(p, p2: number, p3: number, p4: number, p5: number) -- 5 equivalent calls inferred from this helper
		p.Position = UDim2.fromScale(p2 / viewportSize.X, p3 / viewportSize.Y)
		p.Size = UDim2.fromScale(math.max(p4 - p2, 0) / viewportSize.X, math.max(p5 - p3, 0) / viewportSize.Y)
	end

	local v7 = math.max(math.floor(vector2_2.X / 0.8 + 0.5), 0)
	local v8 = math.max(math.floor(vector2_2.Y / 0.8 + 0.5), 0)
	local v9 = math.floor(vector2.X + 0.5)
	local v10 = math.floor(vector2.Y + 0.5)
	local v11 = v9 - v7
	local v12 = v9 + v7
	local v13 = v10 - v8
	local v14 = v10 + v8
	set(data.sides[1], 0, 0, viewportSize.X, v13) -- inferred equivalent call
	set(data.sides[2], 0, v14, viewportSize.X, viewportSize.Y) -- inferred equivalent call
	set(data.sides[3], 0, v13, v11, v14) -- inferred equivalent call
	set(data.sides[4], v12, v13, viewportSize.X, v14) -- inferred equivalent call
	set(data.box, v11, v13, v12, v14) -- inferred equivalent call
	local box = data.box
	box.Visible = v7 > 0 and v8 > 0

	for _, side in data.sides do
		side.BackgroundTransparency = v5
	end

	data.box.ImageTransparency = v5

	local midpoint = (math.sin(os.clock() * 4) + 1) / 2
	local thickness = math.max(2, viewportSize.Y * 0.004) * (midpoint * 0.5 + 1)
	data.ringStroke.Thickness = thickness
	data.ring.Visible = not flag and vector2_2.X > 1

	if flag then
		local v15 = 1 - data.ringStroke.Transparency
		local oval = data.oval
		oval.Visible = v15 > 0.02 and vector2_2.X > 1 and vector2_2.Y > 1

		if not data.oval.Visible then
			return
		end

		data.oval.Thickness = thickness * v15

		local function point(p: number, p2: number, p3: number, p4: number)
			return Path2DControlPoint.new(
				UDim2.fromScale(p / viewportSize.X, p2 / viewportSize.Y),
				UDim2.fromOffset(-p3, -p4),
				UDim2.fromOffset(p3, p4)
			)
		end

		local v16 = vector2_2.X * 0.5523
		local v17 = vector2_2.Y * 0.5523
		data.oval:SetControlPoints({
			point(vector2.X, vector2.Y - vector2_2.Y, v16, 0),
			point(vector2.X + vector2_2.X, vector2.Y, 0, v17),
			point(vector2.X, vector2.Y + vector2_2.Y, -v16, 0),
			point(vector2.X - vector2_2.X, vector2.Y, 0, -v17)
		})
	else
		local v15 = vector2_2.X * 2
		data.ring.Position = UDim2.fromScale(vector2.X / viewportSize.X, vector2.Y / viewportSize.Y)
		data.ring.Size = UDim2.fromScale(v15 / viewportSize.X, v15 / viewportSize.Y)
		data.oval.Visible = false
	end
end

local function update(p: number)
	local v7 = v
	local currentCamera = workspace.CurrentCamera

	if not (v7 and currentCamera and v2) then
		return
	end

	local viewportSize = currentCamera.ViewportSize
	local v8 = typeof(v2) == "table"
	local v9 = nil
	local v10 = Vector2.zero

	if v8 then
		v9, v10 = fit(currentCamera, viewportSize, v2)
	else
		local v11, v12 = locate(v2)

		if v11 then
			local worldToViewportPoint = currentCamera:WorldToViewportPoint(v11)

			if worldToViewportPoint.Z > 0 then
				v9 = Vector2.new(worldToViewportPoint.X, worldToViewportPoint.Y)

				local worldToViewportPoint2 = currentCamera:WorldToViewportPoint(v11 + currentCamera.CFrame.UpVector * v12)
				local v13 = math.max(
					(Vector2.new(worldToViewportPoint2.X, worldToViewportPoint2.Y) - v9).Magnitude * 1.6,
					viewportSize.Y * 0.07
				)
				v10 = Vector2.new(v13, v13)
			end
		end
	end

	local v11 = 1 - (math.exp)(p * -18)

	local v12 = p / 0.35
	local v13

	if v5 < v6 then
		v13 = math.min(v5 + v12, v6)
	else
		v13 = math.max(v5 - v12, v6)
	end

	v5 = v13

	if v9 then
		if v3 then
			v9 = v3:Lerp(v9, v11)
		end

		v3 = v9

		if v4.X > 0 then
			v10 = v4:Lerp(v10, v11)
		end

		v4 = v10
	else
		v4 = v4:Lerp(Vector2.zero, v11)
	end

	place(v7, viewportSize, v3 or viewportSize / 2, v4:Max(Vector2.zero), v8)
end

function Spotlight.show(p)
	if not v then
		v = build()
	end

	local v7 = v
	v2 = p
	v3 = nil
	v4 = Vector2.zero

	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(update)
	end

	v6 = 0.38
	update(0)
	local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(v7.ringStroke, tweenInfo, { Transparency = 0.15 }):Play()
end

function Spotlight.retarget(p)
	if renderSteppedConnection then
		v2 = p
	else
		Spotlight.show(p)
	end
end

function Spotlight.hide()
	local v7 = v

	if not v7 then
		return
	end

	local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	v6 = 1
	local tween = TweenService:Create(v7.ringStroke, tweenInfo, { Transparency = 1 })
	tween:Play()
	tween.Completed:Once(function(p)
		if p == Enum.PlaybackState.Completed and renderSteppedConnection and v6 >= 1 then
			v5 = 1

			for _, side in v7.sides do
				side.BackgroundTransparency = 1
			end

			v7.box.ImageTransparency = 1
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
			v2 = nil
		end
	end)
end

function Spotlight.destroy()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v then
		v.gui:Destroy()
	end

	v = nil
	v2 = nil
end

return Spotlight