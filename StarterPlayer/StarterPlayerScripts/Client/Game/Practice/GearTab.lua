local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Practice = require((Game:WaitForChild("Practice")))
local PracticeGear = require((Game:WaitForChild("PracticeGear")))

local v = { "Cone", "Pole", "Mannequin", "Ladder" }

local color = Color3.fromHex("5FA862")
local color2 = Color3.fromHex("CFE8F4")
local color3 = Color3.fromHex("4F9A55")
local color4 = Color3.fromHex("F4F4F2")

local v2 = {
	Cone = { from = Vector3.new(0.7, 0.6, -1), turn = 0, fov = 30, room = 1.15 },
	Pole = {
		from = Vector3.new(0.5, 0.2, -1),
		turn = 0,
		fov = 30,
		room = 1.08,
		thicken = 3
	},
	Mannequin = { from = Vector3.new(-0.4, 0.12, -1), turn = 0, fov = 30, room = 1 },
	Ladder = { from = Vector3.new(0.12, 1, -0.3), turn = 45, fov = 30, room = 0.5 }
}

local function labelOf(instance) -- 5 equivalent calls inferred from this helper
	local label = instance and instance:FindFirstChild("Label", true)
	return if label and label:IsA("TextLabel") then label else nil
end

local function stillCopy(instance)
	local clone = instance:Clone()

	for _, luaSourceContainer in clone:GetDescendants() do
		if luaSourceContainer:IsA("LuaSourceContainer") then
			luaSourceContainer:Destroy()
		end
	end

	return clone
end

local function picture(parent, p, p2: string)
	local v3 = v2[p2]
	local folder = stillCopy(p)
	local thicken = v3.thicken

	if thicken then
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") and part.Name:match("^Band") then
				part.Size *= Vector3.new(thicken, 1, thicken)
			end
		end
	end

	local cframe = CFrame.Angles(0, math.rad(v3.turn), 0)
	local cframe2, v4

	if folder:IsA("Model") then
		folder:PivotTo(cframe)
		cframe2, v4 = folder:GetBoundingBox()
	else
		folder.Anchored = true
		folder.CFrame = CFrame.new(0, folder.Size.Y / 2, 0) * cframe
		cframe2 = folder.CFrame
		v4 = folder.Size
	end

	folder.Parent = parent
	local position = cframe2.Position
	local unit = v3.from.Unit
	local cframe3 = CFrame.lookAt(Vector3.new(0, 0, 0), -unit)
	local rightVector = cframe3.RightVector
	local upVector = cframe3.UpVector
	local v5 = math.tan((math.rad(v3.fov / 2)))
	local maxValue = 0

	for _, v6 in { -0.5, 0.5 } do
		for _, v7 in { -0.5, 0.5 } do
			for _, v8 in { -0.5, 0.5 } do
				local vector = cframe2:PointToWorldSpace(v4 * Vector3.new(v6, v7, v8)) - position
				local v9 = math.max(math.abs((vector:Dot(rightVector))), (math.abs((vector:Dot(upVector)))))
				maxValue = math.max(maxValue, vector:Dot(unit) + v9 * v3.room / v5)
			end
		end
	end

	local camera = Instance.new("Camera")
	camera.FieldOfView = v3.fov
	camera.CFrame = CFrame.lookAt(position + unit * maxValue, position)
	camera.Parent = parent
	parent.CurrentCamera = camera
end

local function wallPicture(parent, p, p2: number)
	local v3 = stillCopy(p)
	v3:PivotTo(CFrame.new())
	v3.Parent = parent
	local x = PracticeGear.WALL_SIZE.X
	local y = PracticeGear.WALL_SIZE.Y
	local function part(name: string, size: Vector3, cframe: CFrame, color5: Color3, flag: boolean) -- 3 equivalent calls inferred from this helper
		local part2 = Instance.new("Part")
		part2.Name = name
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.Material = Enum.Material.SmoothPlastic
		part2.Color = color5
		part2.Size = size
		part2.CFrame = cframe

		if flag then
			part2.Shape = Enum.PartType.Cylinder
		end

		part2.Parent = parent
	end

	for _, v4 in { -x / 2, x / 2 } do
		part( -- inferred equivalent call
			"Post",
			Vector3.new(y + 0.3, 0.6, 0.6),
			CFrame.new(v4, (y + 0.3) / 2, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
			color4,
			true
		)
	end

	part("Crossbar", Vector3.new(x + 0.6, 0.6, 0.6), CFrame.new(0, y, 0), color4, true) -- inferred equivalent call
	part("Grass", Vector3.new(x * 3, 0.2, 60), CFrame.new(0, -0.1, -10), color3) -- inferred equivalent call

	local v4 = (x / 2 + 3) / (p2 * 0.19438030913771848)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 22
	local vector3 = Vector3.new(0, y * 0.5, 0)
	camera.CFrame = CFrame.lookAt(vector3 + (Vector3.new(-0.12, 0.1, -1)).Unit * v4, vector3)
	camera.Parent = parent
	parent.CurrentCamera = camera
end

local function viewport(name: string, zIndex: number)
	local viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.Name = name
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.Size = UDim2.fromScale(1, 1)
	viewportFrame.Ambient = Color3.fromRGB(190, 190, 190)
	viewportFrame.LightColor = Color3.fromRGB(255, 250, 240)
	viewportFrame.LightDirection = Vector3.new(-0.45, -1, 0.55)
	viewportFrame.ZIndex = zIndex
	return viewportFrame
end

local GearTab = {}

function GearTab.build(parent)
	local free = parent:FindFirstChild("Free")
	local tabs = parent:FindFirstChild("Tabs")
	local practiceAssets = ReplicatedStorage:FindFirstChild("PracticeAssets")
	local conesTitle = free and free:FindFirstChild("ConesTitle")
	local cones = free and free:FindFirstChild("Cones")
	local move = free and free:FindFirstChild("Move")
	local goalie = free and free:FindFirstChild("Goalie")
	local asOutfield = free and free:FindFirstChild("AsOutfield")
	local line = asOutfield and asOutfield:FindFirstChild("Line")
	local drills = tabs and tabs:FindFirstChild("Drills")

	if not (free and free:IsA("GuiObject") and tabs and practiceAssets and conesTitle and cones and move and goalie and line and line:IsA("TextLabel") and drills and drills:IsA("GuiObject")) then
		return nil
	end

	local gear = Instance.new("Frame")
	gear.Name = "Gear"
	gear.BackgroundTransparency = 1
	gear.BorderSizePixel = 0
	gear.AnchorPoint = free.AnchorPoint
	gear.Position = free.Position
	gear.Size = free.Size
	gear.ZIndex = free.ZIndex
	gear.Visible = false

	local function title(name: string, text: string, p: number) -- 2 equivalent calls inferred from this helper
		local clone = conesTitle:Clone()
		clone.Name = name
		clone.Position = UDim2.fromScale(p, 0.186)
		local label = labelOf(clone) -- inferred equivalent call

		if label then
			label.Text = text
		end

		clone.Parent = gear
	end
	local function line2(name: string, text: string, p: number, p2: number) -- 3 equivalent calls inferred from this helper
		local clone = line:Clone()
		clone.Name = name
		clone.Text = text
		clone.Position = UDim2.fromScale(p, p2)
		clone.Visible = true
		clone.Parent = gear
		return clone
	end

	title("GearTitle", "TRAINING GEAR", 0.02) -- inferred equivalent call

	for k, name in v do
		local clone = cones:Clone()
		clone.Name = name
		clone.Position = UDim2.fromScale(0.02, 0.227 + (k - 1) * 0.075)
		local add = clone:FindFirstChild("Add")

		if add then
			add.Position = UDim2.fromScale(0.105, add.Position.Y.Scale)
			add.Size = UDim2.fromScale(0.46, add.Size.Y.Scale)
			local label = labelOf(add) -- inferred equivalent call

			if label then
				label.Text = "ADD " .. (name == "Cone" and "CONE" or PracticeGear.LABEL[name])
			end
		end

		local count = clone:FindFirstChild("Count")

		if count then
			count.Position = UDim2.fromScale(0.665, count.Position.Y.Scale)
			count.Size = UDim2.fromScale(0.17, count.Size.Y.Scale)
		end

		local picture2 = Instance.new("Frame")
		picture2.Name = "Picture"
		picture2.AnchorPoint = Vector2.new(0, 0.5)
		picture2.Position = UDim2.fromScale(0, 0.5)
		picture2.Size = UDim2.fromScale(1, 1)
		picture2.SizeConstraint = Enum.SizeConstraint.RelativeYY
		picture2.BackgroundColor3 = color
		picture2.BorderSizePixel = 0
		picture2.ZIndex = clone.ZIndex
		local v3 = viewport("View", clone.ZIndex)
		v3.Parent = picture2
		local child = practiceAssets:FindFirstChild(name == "Cone" and "Cone" or PracticeGear.ASSET[name])

		if child then
			local success, result = pcall(picture, v3, child, name)

			if not success then
				warn("[Practice] the " .. name .. " picture: " .. tostring(result))
			end
		end

		picture2.Parent = clone
		clone.Parent = gear
	end

	local v3 = #v * 0.075 + 0.227
	local move2 = move:Clone()
	move2.Name = "Move"
	move2.Position = UDim2.fromScale(0.02, v3)
	local label2 = labelOf(move2:FindFirstChild("Button")) -- inferred equivalent call

	if label2 then
		label2.Text = "MOVE GEAR"
	end

	local hint = move2:FindFirstChild("Hint")

	if hint and hint:IsA("TextLabel") then
		hint.Text = "Drag any of them with the mouse to move it"
	end

	move2.Parent = gear
	line2( -- inferred equivalent call
		"TurnLine",
		"Q and E, or the wheel, turn a mannequin or ladder you hold.",
		0.02,
		v3 + move2.Size.Y.Scale + 0.018
	)
	title("WallTitle", "TARGET WALL", 0.512) -- inferred equivalent call
	local wall = goalie:Clone()
	wall.Name = "Wall"
	wall.Position = UDim2.fromScale(0.512, 0.227)
	local label = wall:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = "Target wall"
	end

	local note = wall:FindFirstChild("Note")

	if note and note:IsA("TextLabel") then
		note.Text = "Takes the AI goalkeeper's place"
	end

	wall.Parent = gear
	local preview = Instance.new("Frame")
	preview.Name = "Preview"
	preview.Position = UDim2.fromScale(0.512, 0.312)
	preview.Size = UDim2.fromScale(wall.Size.X.Scale, 0.29)
	preview.BackgroundColor3 = color2
	preview.BorderSizePixel = 0
	preview.ClipsDescendants = true
	preview.ZIndex = wall.ZIndex
	local v4 = viewport("View", wall.ZIndex)
	v4.Parent = preview
	local child = practiceAssets:FindFirstChild(PracticeGear.ASSET.Wall)

	if child then
		local uiAspectRatioConstraint = parent:FindFirstChildOfClass("UIAspectRatioConstraint")
		local v5 = not uiAspectRatioConstraint and 1.6 or uiAspectRatioConstraint.AspectRatio
		local success, result = pcall(wallPicture, v4, child, v5 * preview.Size.X.Scale / 0.29)

		if not success then
			warn("[Practice] the target wall picture: " .. tostring(result))
		end
	end

	preview.Parent = gear
	line2("Line", "Shots through the holes score.", 0.512, 0.618) -- inferred equivalent call
	line2("Line2", "Everything else bounces off it.", 0.512, 0.652) -- inferred equivalent call
	local gear2 = drills:Clone()
	gear2.Name = "Gear"
	local label3 = labelOf(gear2) -- inferred equivalent call

	if label3 then
		label3.Text = "GEAR"
	end

	local free2 = tabs:FindFirstChild("Free")
	local layoutOrder = not free2 and 2 or free2.LayoutOrder + 1

	for _, guiObject in tabs:GetChildren() do
		if guiObject:IsA("GuiObject") and layoutOrder <= guiObject.LayoutOrder then
			guiObject.LayoutOrder += 1
		end
	end

	gear2.LayoutOrder = layoutOrder
	gear2.Visible = true
	gear2.Parent = tabs
	gear.Parent = parent
	return gear
end

function GearTab.mount(data)
	local page = data.page
	local folder = data.folder
	local attr = Practice.ATTR
	local function attrOf(p: string) -- 2 equivalent calls inferred from this helper
		if p == "Cone" then
			return attr.Cones
		end

		return PracticeGear.COUNT[p]
	end

	local function maxOf(p: string) -- 2 equivalent calls inferred from this helper
		if p == "Cone" then
			return Practice.MAX_CONES
		end

		return PracticeGear.MAX[p]
	end

	local function countOf(p: string) -- 2 equivalent calls inferred from this helper
		local attribute = folder:GetAttribute(attrOf(p)) -- inferred equivalent call
		return if type(attribute) == "number" then attribute else 0
	end

	local countsByChildName = {}
	local v3 = {}
	local function showCount(p: string)
		local v4 = countOf(p) -- inferred equivalent call
		local v5 = maxOf(p) -- inferred equivalent call
		local v6 = countsByChildName[p]

		if v6 then
			v6.Text = `{v4}/{v5}`
		end

		local v7 = v3[p]

		if v7 then
			data.rest(
				v7,
				"TextTransparency",
				(v5 <= v4 or PracticeGear.outCount(folder) >= PracticeGear.MAX_OUT) and 0.55 or 0
			)
		end
	end

	for _, childName in v do
		local child = page:FindFirstChild(childName)

		if not child then
			continue
		end

		local add = child:FindFirstChild("Add")
		data.bind(add, function()
			local v4 = maxOf(childName) -- inferred equivalent call

			if v4 <= countOf(childName) then -- inferred equivalent call
				if v4 == 1 and childName == "Ladder" then
					data.notice("The ladder is already out. Drag it where you want it.")
					return
				end

				local v5 = childName == "Cone" and "cones" or PracticeGear.PLURAL[childName]
				data.notice(`That's all {v4} {v5} out. Drag them where you want them.`)
			elseif PracticeGear.outCount(folder) >= PracticeGear.MAX_OUT then
				data.notice(`Only {PracticeGear.MAX_OUT} cones and gear can be out at once. Clear some to add more.`)
			elseif childName == "Cone" then
				data.send("AddCone", data.look())
			else
				data.send("AddGear", childName, data.look())
			end
		end)
		data.bind(child:FindFirstChild("Clear"), function()
			if childName == "Cone" then
				data.send("ClearCones")
			else
				data.send("ClearGear", childName)
			end
		end)
		local count = child:FindFirstChild("Count")

		if count and count:IsA("TextLabel") then
			countsByChildName[childName] = count
		end

		local label = labelOf(add) -- inferred equivalent call

		if label then
			v3[childName] = label
		end

		folder:GetAttributeChangedSignal(attrOf(childName)):Connect(function() -- inferred equivalent call
			for _, v4 in v do
				showCount(v4)
			end
		end)
	end

	local move = page:FindFirstChild("Move")
	local hint = move and move:FindFirstChild("Hint")
	local button = move and move:FindFirstChild("Button")
	local turnLine = page:FindFirstChild("TurnLine")
	data.bind(button, function()
		data.menu.close()

		if data.preferredInput() == "Gamepad" then
			data.drag.padMode(true)
		else
			data.drag.touchMode(true)
		end
	end)

	local wall = page:FindFirstChild("Wall")
	data.switch(wall, PracticeGear.WALL, folder, "TargetWall")
	local note = wall and wall:FindFirstChild("Note")
	local function showWall()
		if not note then
			return
		end

		if folder:GetAttribute(PracticeGear.WALL) ~= true then
			note.Text = "Takes the AI goalkeeper's place"
			return
		end

		local attributeSet = {}
		local child = folder:FindFirstChild(PracticeGear.FOLDER)

		if child then
			for _, child2 in child:GetChildren() do
				local attribute = child2:GetAttribute(PracticeGear.SIDE)

				if child2:GetAttribute(PracticeGear.KIND) == "Wall" and (attribute == -1 or attribute == 1) then
					attributeSet[attribute] = true
				end
			end
		end

		note.Text = attributeSet[-1] and attributeSet[1] and "Up in both goals"
			or attributeSet[-1] and "Up in the left goal"
			or attributeSet[1] and "Up in the right goal"
			or "Up in any goal nobody is in"
	end
	folder:GetAttributeChangedSignal(PracticeGear.WALL):Connect(showWall)
	task.spawn(function()
		local child = folder:WaitForChild(PracticeGear.FOLDER, 60)

		if child then
			child.ChildAdded:Connect(function()
				task.defer(showWall)
			end)
			child.ChildRemoved:Connect(showWall)
			showWall()
		end
	end)

	local function refresh(p: string)
		local v4 = p == "Touch"
		local v5 = p == "Gamepad"

		if hint then
			hint.Visible = not (v4 or v5)
		end

		if button then
			button.Visible = v4 or v5
		end

		if turnLine then
			turnLine.Text = v4 and "Tap TURN to turn a mannequin or ladder you hold."
				or v5 and "LT and RT turn a mannequin or ladder you carry."
				or "Q and E, or the wheel, turn a mannequin or ladder you hold."
		end
	end
	local function showState() -- 1 equivalent call inferred from this helper
		for _, v4 in v do
			showCount(v4)
		end

		showWall()
	end

	showState() -- inferred equivalent call
	return { refresh = refresh, showState = showState }
end

return GearTab