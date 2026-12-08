local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local KeepUps = require((script.Parent:WaitForChild("KeepUps")))

local Screen = {}
Screen.NAME = "PracticeLoading"
Screen.CLOSE_TIME = 0.5
Screen.OPEN_TIME = 0.55
Screen.FADE_TIME = 0.4
Screen.SPEED = 1.2
Screen.SIZE = 0.24
Screen.ASPECT = 0.8
Screen.EDGE = 0.035
Screen.BLACK = Color3.fromRGB(0, 0, 0)

Screen.KIT = Color3.fromRGB(51, 84, 217)
Screen.KIT_PARTS = {
	Chest = true,
	Pelvis = true,
	LeftUpperArm = true,
	RightUpperArm = true,
	LeftForearm = true,
	RightForearm = true,
	LeftThigh = true,
	RightThigh = true,
	LeftShin = true,
	RightShin = true
}
Screen.EYE = Vector3.new(-5.2, 4.6, -14.6)
Screen.AT = Vector3.new(0.1, 3.9, -0.9)
Screen.FOV = 36
Screen.PROBE = "PracticeLoadingSafeArea"
local tweenInfo = TweenInfo.new(Screen.CLOSE_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(Screen.OPEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
local tweenInfo3 = TweenInfo.new(Screen.FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v = {}

local function untag(clone) -- 1 equivalent call inferred from this helper
	for _, tag in CollectionService:GetTags(clone) do
		CollectionService:RemoveTag(clone, tag)
	end
end

local v2 = { Decal = true, Texture = true, SurfaceAppearance = true, SpecialMesh = true }
local function copyPart(instance)
	local archivable = instance.Archivable
	instance.Archivable = true
	local clone = instance:Clone()
	instance.Archivable = archivable

	for _, child in clone:GetChildren() do
		if not v2[child.ClassName] then
			child:Destroy()
		end
	end

	untag(clone) -- inferred equivalent call
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = false
	return clone
end

local function carrierOf(folder, part)
	for _, descendant in folder:GetDescendants() do
		if not (descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint")) then
			continue
		end

		local part2 = descendant.Part0
		local part1 = descendant.Part1

		if part2 == part then
			part2 = part1
		elseif part1 ~= part then
			part2 = nil
		end

		if part2 and part2:IsA("BasePart") and KeepUps.parts[part2.Name] then
			return part2
		end
	end

	local v3 = 1e999
	local v4 = nil

	for _, part2 in folder:GetDescendants() do
		if not (part2:IsA("BasePart") and KeepUps.parts[part2.Name]) then
			continue
		end

		local magnitude = (part2.Position - part.Position).Magnitude

		if not (magnitude < v3) then
			continue
		end

		v4 = part2
		v3 = magnitude
	end

	return v4
end

local function makeKid(p)
	local kid = Instance.new("Model")
	kid.Name = "Kid"
	local model

	if p then
		model = p
	else
		model = script:FindFirstChild("Kid")

		if not (model and model:IsA("Model")) then
			model = nil
		end
	end

	if not model then
		return kid
	end

	for _, part in model:GetDescendants() do
		if not part:IsA("BasePart") or part.Transparency >= 1 then
			continue
		end

		local v3 = copyPart(part)

		if KeepUps.parts[part.Name] then
			v3.Name = part.Name

			if p and Screen.KIT_PARTS[part.Name] then
				v3.Color = Screen.KIT
			end
		else
			v3.Name = "Rider"
			local v4 = carrierOf(model, part)

			if v4 then
				v3:SetAttribute("On", v4.Name)
				v3:SetAttribute("Offset", v4.CFrame:ToObjectSpace(part.CFrame))

				if p and part.Name == "Look" and Screen.KIT_PARTS[v4.Name] then
					v3.Color = Screen.KIT
				end
			end
		end

		v3.Parent = kid
	end

	return kid
end

local function ballCopy()
	local ball = script:FindFirstChild("Ball")

	if ball and ball:IsA("BasePart") then
		local ball2 = copyPart(ball)
		ball2.Name = "Ball"
		return ball2
	else
		local ball2 = Instance.new("Part")
		ball2.Name = "Ball"
		ball2.Shape = Enum.PartType.Ball
		ball2.Size = Vector3.new(1.68, 1.68, 1.68)
		ball2.Color = Color3.fromRGB(240, 240, 240)
		ball2.Anchored = true
		ball2.CanCollide = false
		return ball2
	end
end

local function frameAt(p: number)
	local count = KeepUps.count
	local v3 = p * KeepUps.fps % count
	local v4 = math.floor(v3)
	local v5 = v3 - v4
	local v6 = (v4 + 1) % count
	local function cf(p2, p3: number) -- 4 equivalent calls inferred from this helper
		local v7 = p3 * 7
		return CFrame.new(p2[v7 + 1], p2[v7 + 2], p2[v7 + 3], p2[v7 + 4], p2[v7 + 5], p2[v7 + 6], p2[v7 + 7])
	end

	local result = {}

	for k, part in KeepUps.parts do
		result[k] = cf(part, v4):Lerp(cf(part, v6), v5) -- inferred equivalent call
	end

	return result, cf(KeepUps.ball, v4):Lerp(cf(KeepUps.ball, v6), v5) -- inferred equivalent call
end

local function pose(worldModel, p: number)
	local v3, cframe = frameAt(p)
	local kid = worldModel:FindFirstChild("Kid")

	if kid then
		for _, part in kid:GetChildren() do
			if part:IsA("BasePart") and v3[part.Name] then
				part.CFrame = v3[part.Name]
			end
		end

		for _, part in kid:GetChildren() do
			local on = part:GetAttribute("On")
			local offset = part:GetAttribute("Offset")
			local v4

			if type(on) == "string" then
				v4 = v3[on]
			end

			if not (part:IsA("BasePart") and v4 and typeof(offset) == "CFrame") then
				continue
			end

			part.CFrame = v4 * offset
		end
	end

	local ball = worldModel:FindFirstChild("Ball")

	if ball and ball:IsA("BasePart") then
		ball.CFrame = cframe
	end
end

local function panel(name: string, p: number)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = Screen.BLACK
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 0.505)
	frame.AnchorPoint = Vector2.new(0, name == "Top" and 0 or 1)
	frame.Position = UDim2.fromScale(0, p)
	frame.ZIndex = 1
	return frame
end

local object = setmetatable({}, { __mode = "k" })
local function fit(instance)
	if object[instance] then
		return
	end

	local v3 = nil

	object[instance] = function()
		if v3 then
			v3:Destroy()
			v3 = nil
		end
	end
	local function place()
		local player = instance:FindFirstChild("Player")
		local absoluteSize = instance.AbsoluteSize

		if not player or not player:IsA("GuiObject") or absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local v4 = absoluteSize.X
		local v5 = absoluteSize.Y
		local v6 = v3

		if v6 and v6.Parent and v6.AbsoluteSize.X > 0 then
			local absolutePosition = instance.AbsolutePosition
			v4 = v6.AbsolutePosition.X + v6.AbsoluteSize.X - absolutePosition.X
			v5 = v6.AbsolutePosition.Y + v6.AbsoluteSize.Y - absolutePosition.Y
		end

		local v7 = Screen.EDGE * absoluteSize.Y
		player.Position = UDim2.fromScale((v4 - v7) / absoluteSize.X, (v5 - v7) / absoluteSize.Y)
	end
	local function onParent()
		local parent = instance.Parent

		if parent and parent:IsA("PlayerGui") then
			if not v3 or v3.Parent ~= parent then
				if v3 then
					v3:Destroy()
				end

				local screenGui = Instance.new("ScreenGui")
				screenGui.Name = Screen.PROBE
				screenGui.IgnoreGuiInset = true
				screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
				screenGui.ResetOnSpawn = false
				screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
				screenGui:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
				screenGui.Parent = parent
				v3 = screenGui
			end
		elseif v3 then
			v3:Destroy()
			v3 = nil
		end

		place()
	end
	instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	instance:GetPropertyChangedSignal("Parent"):Connect(onParent)
	onParent()
end

local object2 = setmetatable({}, { __mode = "k" })
local function hideChat(instance) -- 2 equivalent calls inferred from this helper
	local success, coreGuiEnabled = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat)

	if
		success
		and coreGuiEnabled
		and not object2[instance]
		and pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, false)
	then
		object2[instance] = true
	end
end
local function showChat(instance) -- 1 equivalent call inferred from this helper
	if object2[instance] then
		object2[instance] = nil
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, true)
	end
end

function Screen.build(p)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = Screen.NAME
	screenGui.IgnoreGuiInset = true
	screenGui.ScreenInsets = Enum.ScreenInsets.None
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 1000
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local panel_2 = panel("Top", -0.505)
	panel_2.Parent = screenGui
	local panel_3 = panel("Bottom", 1.505)
	panel_3.Parent = screenGui
	local player = Instance.new("ViewportFrame")
	player.Name = "Player"
	player.BackgroundTransparency = 1
	player.AnchorPoint = Vector2.new(1, 1)
	player.Size = UDim2.fromScale(Screen.SIZE, Screen.SIZE)
	player.Position = UDim2.new(1, 0, 1 - Screen.EDGE, 0)
	player.ImageTransparency = 1
	player.Ambient = Color3.fromRGB(150, 150, 150)
	player.LightColor = Color3.fromRGB(255, 248, 235)
	player.LightDirection = Vector3.new(-0.5, -1, 0.6)
	player.ZIndex = 2
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = Screen.ASPECT
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = player
	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = player
	local kid = makeKid(p)
	kid.Parent = worldModel
	local ballCopy_2 = ballCopy()
	ballCopy_2.Parent = worldModel
	local camera = Instance.new("Camera")
	camera.FieldOfView = Screen.FOV
	camera.CFrame = CFrame.lookAt(Screen.EYE, Screen.AT)
	camera.Parent = player
	player.CurrentCamera = camera
	player.Parent = screenGui
	pose(worldModel, 0)
	fit(screenGui)
	return screenGui
end

local function loop(instance)
	if v[instance] then
		return
	end

	local player = instance:FindFirstChild("Player")
	local worldModel = player and player:FindFirstChildOfClass("WorldModel")

	if not worldModel then
		return
	end

	local lastTime = os.clock()
	v[instance] = RunService.RenderStepped:Connect(function()
		if instance.Parent then
			pose(worldModel, (os.clock() - lastTime) * Screen.SPEED)
			return
		end

		local connection = v[instance]
		v[instance] = nil

		if connection then
			connection:Disconnect()
		end
	end)
end

local function stop(instance) -- 1 equivalent call inferred from this helper
	local connection = v[instance]
	v[instance] = nil

	if connection then
		connection:Disconnect()
	end
end

function Screen.close(instance)
	local top = instance:FindFirstChild("Top")
	local bottom = instance:FindFirstChild("Bottom")
	local player = instance:FindFirstChild("Player")
	hideChat(instance) -- inferred equivalent call

	if top then
		TweenService:Create(top, tweenInfo, { Position = UDim2.fromScale(0, 0) }):Play()
	end

	if bottom then
		TweenService:Create(bottom, tweenInfo, { Position = UDim2.fromScale(0, 1) }):Play()
	end

	task.wait(Screen.CLOSE_TIME)
	loop(instance)

	if player then
		TweenService:Create(player, tweenInfo3, { ImageTransparency = 0 }):Play()
	end
end

function Screen:adopt()
	local top = self:FindFirstChild("Top")
	local bottom = self:FindFirstChild("Bottom")
	local player = self:FindFirstChild("Player")
	self.IgnoreGuiInset = true
	self.ScreenInsets = Enum.ScreenInsets.None
	fit(self)
	hideChat(self) -- inferred equivalent call

	if top and top:IsA("GuiObject") then
		top.Position = UDim2.fromScale(0, 0)
	end

	if bottom and bottom:IsA("GuiObject") then
		bottom.Position = UDim2.fromScale(0, 1)
	end

	local worldModel = player and player:FindFirstChildOfClass("WorldModel")

	if worldModel and not worldModel:FindFirstChild("Kid") then
		local kid = makeKid(nil)
		kid.Parent = worldModel
	end

	if worldModel and not worldModel:FindFirstChild("Ball") then
		local ballCopy_2 = ballCopy()
		ballCopy_2.Parent = worldModel
	end

	if player and player:IsA("ViewportFrame") then
		player.ImageTransparency = 0
	end

	loop(self)
end

function Screen.open(instance)
	local top = instance:FindFirstChild("Top")
	local bottom = instance:FindFirstChild("Bottom")
	local player = instance:FindFirstChild("Player")

	if player then
		TweenService:Create(player, tweenInfo3, { ImageTransparency = 1 }):Play()
		task.wait(Screen.FADE_TIME * 0.8)
	end

	if top then
		TweenService:Create(top, tweenInfo2, { Position = UDim2.fromScale(0, -0.505) }):Play()
	end

	if bottom then
		TweenService:Create(bottom, tweenInfo2, { Position = UDim2.fromScale(0, 1.505) }):Play()
	end

	task.wait(Screen.OPEN_TIME)
	stop(instance) -- inferred equivalent call
	showChat(instance) -- inferred equivalent call
	local v3 = object[instance]

	if v3 then
		v3()
	end

	instance:Destroy()
end

return Screen