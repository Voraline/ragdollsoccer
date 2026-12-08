local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Keys = require((script.Parent:WaitForChild("Keys")))
local Prompt = require((script.Parent:WaitForChild("Prompt")))

local color = Color3.fromHex("FFF0D2")
local color2 = Color3.fromHex("FFF9EB")

local Hint = {}

local v = nil

local function build(model, keys2, side: string)
	local tutorialHint = Instance.new("ScreenGui")
	tutorialHint.Name = "TutorialHint"
	tutorialHint.IgnoreGuiInset = true
	tutorialHint.ScreenInsets = Enum.ScreenInsets.None
	tutorialHint.ResetOnSpawn = false
	tutorialHint.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("GameUI")
	tutorialHint.DisplayOrder = (not (gameUI and gameUI:IsA("ScreenGui")) and 0 or gameUI.DisplayOrder) - 1
	local hint = Instance.new("Frame")
	hint.Name = "Hint"
	hint.Size = UDim2.fromScale(1, 0.085)
	hint.BackgroundTransparency = 1
	hint.BorderSizePixel = 0
	hint.Visible = false
	hint.Parent = tutorialHint
	local shape = Instance.new("UIAspectRatioConstraint")
	shape.Name = "Shape"
	shape.DominantAxis = Enum.DominantAxis.Height
	shape.Parent = hint
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0
	uiScale.Parent = hint

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = color
	card.BorderSizePixel = 0
	card.Parent = hint
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = 2
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = card
	local keys = Instance.new("Frame")
	keys.Name = "Keys"
	keys.AnchorPoint = Vector2.new(0.5, 0.5)
	keys.Position = UDim2.fromScale(0.5, 0.5)
	keys.Size = UDim2.fromScale(0.5, 0.62)
	keys.BackgroundTransparency = 1
	keys.Parent = card
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = keys

	local pointer = Instance.new("Frame")
	pointer.Name = "Pointer"
	pointer.AnchorPoint = Vector2.new(0.5, 0.5)
	pointer.Size = UDim2.fromScale(1, 0.7)
	pointer.BackgroundTransparency = 1
	pointer.Parent = hint
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = pointer

	local function bar(p: number, p2: number, p3: number, rotation: number)
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(p, p2)
		frame.Size = UDim2.fromScale(0.16, p3)
		frame.Rotation = rotation
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.Parent = pointer
	end

	bar(0.5, 0.48, 0.76, 0)

	for _, v2 in { -1, 1 } do
		bar(0.5 + v2 * 0.12727922061357855, 0.7195836943965738, 0.52, v2 * 45)
	end

	tutorialHint.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return {
		gui = tutorialHint,
		root = hint,
		shape = shape,
		scale = uiScale,
		holder = keys,
		list = uiListLayout,
		pointer = pointer,
		target = model,
		above = 0,
		keys = keys2,
		side = side,
		sig = nil,
		aspect = 0,
		flipX = false,
		level = 0,
		start = os.clock(),
		leaving = false
	}
end

local function fill(state, p)
	local fill2 = Prompt.fill(state.holder, p, false)

	if fill2 <= 0 then
		state.aspect = 0
		return
	end

	local count = 0

	for _, guiObject in state.holder:GetChildren() do
		if guiObject:IsA("GuiObject") then
			count += 1
		end
	end

	local v2 = fill2 + math.max(count - 1, 0) * 0.12
	local v3 = 0.62 * v2
	state.aspect = v3 + 0.38
	state.shape.AspectRatio = state.aspect
	state.holder.Size = UDim2.fromScale(v3 / state.aspect, 0.62)
	state.list.Padding = UDim.new(0.12 / v2, 0)
end

local function point(state)
	local target = state.target

	if typeof(target) == "function" then
		return target()
	end

	if typeof(target) ~= "Instance" or not target.Parent then
		return nil
	end

	if target:IsA("BasePart") then
		return target.Position + Vector3.new(0, target.Size.Y / 2, 0)
	end

	if target:IsA("Model") then
		return target:GetPivot().Position + Vector3.new(0, state.above, 0)
	end

	return nil
end

local function sign(p: number): number -- 2 equivalent calls inferred from this helper
	if p > 1e-6 then
		return 1
	end

	return if p < -1e-6 then -1 else 0
end

local function popIn(p, scale: number, value: number?)
	p.scale.Scale = scale
	local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, value or 0)
	TweenService:Create(p.scale, tweenInfo, { Scale = 1 }):Play()
end

local function update(state)
	local v2

	if typeof(state.keys) == "function" then
		v2 = state.keys()
	else
		v2 = state.keys
	end

	local sig = table.concat(v2, " ") .. "|" .. Keys.device()

	if sig ~= state.sig then
		local v3 = state.sig == nil
		state.sig = sig
		fill(state, v2)

		if not (v3 or state.leaving) then
			popIn(state, 0.8)
		end
	end

	local currentCamera = workspace.CurrentCamera
	local v3 = point(state)
	local viewportSize = currentCamera.ViewportSize
	local v4

	if v3 then
		v4 = currentCamera:WorldToViewportPoint(v3)
	end

	if
		state.aspect <= 0
		or not v4
		or v4.Z <= 0
		or v4.X < 0
		or v4.X > viewportSize.X
		or v4.Y < 0
		or v4.Y > viewportSize.Y
	then
		state.root.Visible = false
		return
	end

	local v5 = 0.085 * viewportSize.Y
	local v6 = v5 * state.aspect

	local v7 = 0.912 * v5
	local v8 = 0.4 * v5
	local vector2

	if state.side == "right" then
		vector2 = Vector2.new(0.7071067811865476, -0.7071067811865476)
	else
		vector2 = Vector2.new(0, -1)
	end

	local level = 2

	for k, v9 in { v4.Y + vector2.Y * v7 - v5, v4.Y - v5 / 2 } do
		if 0.22 * viewportSize.Y + (not (k - 1 < state.level) and 0 or v8) <= v9 then
			level = k - 1
			break
		end
	end

	state.level = level

	if level ~= 0 then
		if level == 1 then
			vector2 = Vector2.new(1, 0)
		else
			vector2 = Vector2.new(vector2.X, -vector2.Y)
		end
	end

	if vector2.X > 0 then
		local v9 = v4.X + vector2.X * v7 + v6
		local v10 = 0.98 * viewportSize.X
		local flipX

		if state.flipX then
			flipX = v10 - v8 < v9
		else
			flipX = v10 < v9
		end

		state.flipX = flipX

		if state.flipX then
			vector2 = Vector2.new(-vector2.X, vector2.Y)
		end
	end

	local vector2_2 = Vector2.new(0.5 - sign(vector2.X) * 0.5, 0.5 - sign(vector2.Y) * 0.5) -- inferred equivalent call
	local v9 = (math.sin((os.clock() - state.start) * 1.4 * 2 * 3.141592653589793) * 0.5 + 0.5) * 0.12
	local v10 = Vector2.new(v4.X, v4.Y) + vector2 * (v9 + 0.792) * v5
	state.root.AnchorPoint = vector2_2
	state.root.Position = UDim2.fromScale(v10.X / viewportSize.X, v10.Y / viewportSize.Y)

	state.pointer.Position = UDim2.fromScale(
		vector2_2.X - vector2.X * 0.37 / state.aspect,
		vector2_2.Y - vector2.Y * 0.37
	)
	state.pointer.Rotation = math.deg((math.atan2(-vector2.Y, -vector2.X))) - 90
	state.root.Visible = true
end

function Hint.destroy()
	local v2 = v
	v = nil
	pcall(RunService.UnbindFromRenderStep, RunService, "TutorialHint")

	if v2 then
		v2.gui:Destroy()
	end
end

function Hint.show(model, keys, value: string?)
	Hint.destroy()
	local v2 = build(model, keys, value or "up")

	if typeof(model) == "Instance" and model:IsA("Model") then
		local boundingBox, v3 = model:GetBoundingBox()
		v2.above = boundingBox.Position.Y + v3.Y / 2 - model:GetPivot().Position.Y
	end

	v = v2

	RunService:BindToRenderStep("TutorialHint", Enum.RenderPriority.Camera.Value + 1, function()
		if v == v2 then
			update(v2)
		end
	end)
	update(v2)
	popIn(v2, 0, 0.1)
end

function Hint.hide()
	local v2 = v

	if not v2 or v2.leaving then
		return
	end

	v2.leaving = true
	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	TweenService:Create(v2.scale, tweenInfo, { Scale = 0 }):Play()
	task.delay(0.16, function()
		if v == v2 then
			Hint.destroy()
		end
	end)
end

return Hint