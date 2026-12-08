local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ClubKits = require((Game:WaitForChild("ClubKits")))
local Painter = require((script.Parent:WaitForChild("Painter")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local parent = script.Parent.Parent

local Home = {}
Home.__index = Home

Home.CARDS = { "Members", "Kits", "Bank" }

Home.CAMERAS = {
	Members = {
		fov = 17,
		target = Vector3.new(0, 6.3, 0),
		from = Vector3.new(0.35, 0.04, 1),
		dist = 23,
		at = Vector2.new(0.68, 0.48)
	},
	Kits = {
		fov = 20,
		target = Vector3.new(0, 6, 0.15),
		from = Vector3.new(0.3, 0.05, 1),
		dist = 14,
		at = Vector2.new(0.72, 0.5)
	},
	Bank = {
		fov = 18,
		target = Vector3.new(0.4, 2.4, -0.6),
		from = Vector3.new(0.22, 0.06, 1),
		dist = 22,
		at = Vector2.new(0.74, 0.62)
	}
}

Home.GAP = 0.035
Home.RIM = 0.03

local function sized(label, textSize: number)
	if label.TextSize ~= textSize then
		label.TextSize = textSize
	end

	local cap = label:FindFirstChild("Cap")

	if not (cap and cap:IsA("UITextSizeConstraint")) then
		cap = Instance.new("UITextSizeConstraint")
		cap.Name = "Cap"
		cap.MinTextSize = 1
		cap.Parent = label
	end

	if cap.MaxTextSize ~= textSize then
		cap.MaxTextSize = math.max(1, textSize)
	end
end

local v = {
	ambient = Color3.fromRGB(150, 138, 124),
	color = Color3.fromRGB(255, 244, 228),
	direction = Vector3.new(-0.3, -0.8, -0.5)
}

local set = {}
local v2 = {
	lockerZone = true,
	Squad = true,
	LockerLamps = true,
	FloorCollider = true,
	KeyLight = true,
	FillLight = true
}

local v3 = {
	{ 0, 0, 15 },
	{ 2.1, -0.4, 11 },
	{ -2.1, -0.5, 17 },
	{ 4.1, -0.9, 7 },
	{ -4.1, -1.1, 9 },
	{ 1, 1.7, 5 },
	{ -1.1, 1.8, 8 },
	{ 3.1, 1.3, 3 },
	{ -3.2, 1.2, 4 },
	{ 5.9, -0.5, 2 },
	{ -6, -0.3, 4 }
}

local v4 = {
	{ Vector3.new(1, 0.95, 0.75), Vector3.new(30, 10, 0) },
	{ Vector3.new(-1.05, 0.95, 0.7), Vector3.new(30, -15, 0) },
	{ Vector3.new(3.1, 0.85, 0.2), Vector3.new(35, 30, 0) }
}

local v5 = {
	Chest = true,
	LeftUpperArm = true,
	RightUpperArm = true,
	LeftForearm = true,
	RightForearm = true
}
local v6 = { LeftShin = true, RightShin = true }

for _, v7 in Painter.PARTS do
	set[v7] = true
end

local v7 = { SurfaceAppearance = true, Decal = true, Texture = true }

local function child(fill, ...)
	for _, childName in { ... } do
		if not fill then
			return nil
		end

		fill = fill:FindFirstChild(childName)
	end

	return fill
end

local v8 = {}
local function backdropOf(childName: string)
	local v9 = v8[childName]

	if v9 ~= nil then
		return v9 or nil
	end

	v9 = false
	local moduleScript = script:FindFirstChild(childName)

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local success, result = pcall(require, moduleScript)

		if success then
			success = type(result) == "table" and result.backdrop
		end

		if
			type(success) == "table"
			and type(success.image) == "string"
			and typeof(success.cframe) == "CFrame"
			and typeof(success.half) == "Vector2"
			and type(success.card) == "number"
			and typeof(success.anchor) == "Vector2"
		then
			v9 = success
		end
	end

	v8[childName] = v9

	return v9 or nil
end

local function scenes()
	local playMenu = parent:FindFirstChild("PlayMenu")
	local scenes2 = playMenu and playMenu:FindFirstChild("Scenes")

	if not (scenes2 and scenes2:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, scenes2)

	if success and type(result) == "table" and type(result.build) == "function" then
		return result
	end

	return nil
end

local function camera(data, p: number, p2: number)
	local selected = data.fov

	if p < p2 then
		selected = math.deg((math.atan(math.tan((math.rad(selected / 2))) * p2 / p))) * 2
	end

	local unit = data.from.Unit
	local v9 = data.target + unit * data.dist
	local vector = -unit
	local unit2 = vector:Cross(Vector3.new(0, 1, 0)).Unit
	local unit3 = unit2:Cross(vector).Unit
	local v10 = math.tan((math.rad(selected / 2)))
	local v11 = (data.at.X - 0.5) * 2 * v10 * p
	local v12 = (0.5 - data.at.Y) * 2 * v10
	return CFrame.lookAt(v9, data.target - unit2 * v11 * data.dist - unit3 * v12 * data.dist), selected
end

local function still(folder)
	folder.Anchored = true
	folder.CanCollide = false
	folder.CanQuery = false
	folder.CanTouch = false
	folder.CastShadow = false

	for _, instance in folder:GetDescendants() do
		for _, tag in CollectionService:GetTags(instance) do
			CollectionService:RemoveTag(instance, tag)
		end
	end

	for _, tag in CollectionService:GetTags(folder) do
		CollectionService:RemoveTag(folder, tag)
	end
end

local function copyPart(room, part, inverse: CFrame)
	local success, result = pcall(function()
		return part:Clone()
	end)

	if not (success and result and result:IsA("BasePart")) then
		return
	end

	for _, dataModelMesh in result:GetChildren() do
		if not (v7[dataModelMesh.ClassName] or dataModelMesh:IsA("DataModelMesh")) then
			dataModelMesh:Destroy()
		end
	end

	still(result)
	result.CFrame = inverse * part.CFrame
	result.Parent = room
end

local function meets(part, vector3: Vector3, vector3_2: Vector3): boolean
	local cframe = part.CFrame
	local size = part.Size
	local xVector = cframe.XVector
	local yVector = cframe.YVector
	local zVector = cframe.ZVector
	local v9 = Vector3.new(
		math.abs(xVector.X) * size.X + math.abs(yVector.X) * size.Y + math.abs(zVector.X) * size.Z,
		math.abs(xVector.Y) * size.X + math.abs(yVector.Y) * size.Y + math.abs(zVector.Y) * size.Z,
		math.abs(xVector.Z) * size.X + math.abs(yVector.Z) * size.Y + math.abs(zVector.Z) * size.Z
	) / 2

	local position = cframe.Position

	if
		position.X + v9.X >= vector3.X
		and position.X - v9.X <= vector3_2.X
		and position.Y + v9.Y >= vector3.Y
		and position.Y - v9.Y <= vector3_2.Y
		and position.Z + v9.Z >= vector3.Z
	then
		return position.Z - v9.Z <= vector3_2.Z
	end

	return false
end

local function addRoom(view)
	local parent2 = view.Parent
	local lobby = workspace:FindFirstChild("Lobby")
	local room = lobby and lobby:FindFirstChild("Room")
	local lockerZone = lobby and lobby:FindFirstChild("lockerZone")

	if not (parent2 and parent2:IsA("GuiObject") and room and room:IsA("PVInstance") and lockerZone and lockerZone:IsA("PVInstance")) then
		return nil
	end

	local pivot = room:GetPivot()
	local localPlayer = Players.LocalPlayer

	if workspace.StreamingEnabled and localPlayer then
		pcall(function()
			localPlayer:RequestStreamAroundAsync(pivot.Position, 8)
		end)
	end

	local v9 = (lockerZone:GetPivot().Position - pivot.Position) * Vector3.new(1, 0, 1)

	if v9.Magnitude < 0.01 then
		return nil
	end

	local v10 = pivot.Position - v9.Unit * 4
	local inverse = CFrame.lookAt(v10, v10 - v9):Inverse()
	local position

	if room:IsA("Model") then
		position = room:GetBoundingBox().Position
	else
		position = pivot.Position
	end

	local v11 = position - Vector3.new(30, 14, 30)
	local v12 = position + Vector3.new(30, 14, 30)
	local room2 = parent2:FindFirstChild("Room")

	if not (room2 and room2:IsA("ViewportFrame")) then
		room2 = Instance.new("ViewportFrame")
		room2.Name = "Room"
	end

	room2:ClearAllChildren()
	room2.Active = false
	room2.Selectable = false
	room2.BorderSizePixel = 0
	room2.BackgroundTransparency = 1
	room2.AnchorPoint = view.AnchorPoint
	room2.Position = view.Position
	room2.Size = view.Size
	room2.ZIndex = view.ZIndex - 1
	room2.Ambient = v.ambient
	room2.LightColor = v.color
	room2.LightDirection = v.direction
	local camera2 = Instance.new("Camera")
	camera2.Parent = room2
	room2.CurrentCamera = camera2
	room2.Parent = parent2

	for _, part in lobby:GetDescendants() do
		if not part:IsA("BasePart") or part.Transparency >= 0.99 or not meets(part, v11, v12) then
			continue
		end

		local v13 = part
		local v14 = false

		while v13 and v13 ~= lobby do
			if v2[v13.Name] then
				v14 = true
				break
			end

			v13 = v13.Parent
		end

		if not v14 then
			copyPart(room2, part, inverse)
		end
	end

	return room2
end

local function addCoins(view)
	local dailyPack = Game:FindFirstChild("DailyPack")
	local coin = dailyPack and dailyPack:FindFirstChild("Coin")

	if not (coin and coin:IsA("BasePart")) then
		return
	end

	local v9 = {}

	for k, v10 in v3 do
		local random = Random.new(k)

		for i = 0, v10[3] - 1 do
			table.insert(v9, {
				pos = Vector3.new(
					v10[1] + random:NextNumber(-0.07, 0.07),
					i * 0.27 + 0.135,
					v10[2] + random:NextNumber(-0.07, 0.07)
				),
				rot = Vector3.new(90, random:NextNumber(0, 360), 0)
			})
		end
	end

	local random = Random.new(42)

	for _ = 1, 14 do
		local number = random:NextNumber(0, 6.283185307179586)
		local number2 = random:NextNumber(2.5, 7.5)
		table.insert(v9, {
			pos = Vector3.new(math.cos(number) * number2, 0.135, math.sin(number) * number2 * 0.45 + 1.2),
			rot = Vector3.new(90, random:NextNumber(0, 360), 0)
		})
	end

	for _, v10 in v4 do
		table.insert(v9, { pos = v10[1], rot = v10[2] })
	end

	for _, v10 in v9 do
		local clone = coin:Clone()
		still(clone)
		clone.CFrame = CFrame.new(v10.pos) * CFrame.fromOrientation(
			math.rad(v10.rot.X),
			math.rad(v10.rot.Y),
			(math.rad(v10.rot.Z))
		)
		clone.Parent = view
	end
end

local function kitParts(body, p: string)
	local unpackKit = ClubKits.unpackKit(p)
	local partsByName = {}

	for _, part in body:GetChildren() do
		if not (part:IsA("BasePart") and set[part.Name]) then
			continue
		end

		if unpackKit then
			BodyLook.setColor(
				part,
				ClubKits.rgb(
					unpackKit,
					(v5[part.Name] or part.Name == "Pelvis" and BodyLook.kind(body) == "Bold") and "s" or v6[part.Name] and "k" or "h"
				)
			)
		end

		if Painter.fits(part) then
			partsByName[part.Name] = part
		end
	end

	return partsByName
end

function Home.new(guiObject, instance)
	if not (guiObject and guiObject:IsA("GuiObject")) then
		return nil
	end

	local object = setmetatable({}, Home)
	object.frame = guiObject
	object.cards = {}
	object.want = {}
	object.shown = false
	object.started = false
	object.ready = false
	object.bankOn = true

	for _, name in Home.CARDS do
		local button = guiObject:FindFirstChild(name .. "Card")
		local fill = button and button:FindFirstChild("Fill")
		local scene = fill and fill:FindFirstChild("Scene")

		if not (button and button:IsA("GuiButton") and fill and fill:IsA("GuiObject") and scene and scene:IsA("ViewportFrame")) then
			return nil
		end

		local v9 = {
			name = name,
			button = button,
			fill = fill,
			view = scene,
			bodies = {},
			worn = {},
			built = false,
			tags = {}
		}

		for _, childName in { "Title", "Sub" } do
			local guiObject2 = fill:FindFirstChild(childName)

			if guiObject2 and guiObject2:IsA("GuiObject") and guiObject2.Size.Y.Scale > 0 then
				v9.tags[childName] = {
					obj = guiObject2,
					x = guiObject2.Position.X,
					y = guiObject2.Position.Y.Scale,
					h = guiObject2.Size.Y.Scale
				}
			end
		end

		object.cards[name] = v9

		fill:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			object:_fit(v9)
		end)
		button:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			object:_rim(v9)
		end)
		object:_rim(v9)
		object:_fit(v9)
	end

	object:_lay()

	task.defer(function()
		local images = {}

		for _, v9 in Home.CARDS do
			local v10 = backdropOf(v9)

			if v10 then
				table.insert(images, v10.image)
			end
		end

		if #images > 0 then
			pcall(function()
				ContentProvider:PreloadAsync(images)
			end)
		end
	end)

	local title = instance and instance:FindFirstChild("Title")

	if title and title:IsA("GuiObject") then
		local function fitNav()
			local y = title.AbsoluteSize.Y
			local label = title:FindFirstChild("Label")
			local uiPadding = title:FindFirstChildOfClass("UIPadding")

			if label and label:IsA("TextLabel") then
				sized(label, math.max(6, (math.round(y * 0.72))))
			end

			if uiPadding then
				uiPadding.PaddingLeft = UDim.new(0, (math.round(y * 0.3)))
				uiPadding.PaddingRight = UDim.new(0, (math.round(y * 0.3)))
			end
		end
		title:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitNav)
		fitNav()
	end

	return object
end

function Home:_rim(p)
	local y = p.button.AbsoluteSize.Y

	if y < 1 then
		return
	end

	local v9 = math.max(1, (math.round(y * Home.RIM)))
	p.fill.Position = UDim2.fromOffset(v9, v9)
	p.fill.Size = UDim2.new(1, v9 * -2, 1, v9 * -2)
end

function Home:_fit(data)
	local absoluteSize = data.fill.AbsoluteSize

	if absoluteSize.X < 1 or absoluteSize.Y < 1 then
		return
	end

	local v9 = absoluteSize.Y
	local y = self.frame.AbsoluteSize.Y

	if y > 0 then
		local v10 = y * (1 - 2 * Home.GAP) / 3
		v9 = math.clamp(v10 - math.max(1, (math.round(v10 * Home.RIM))) * 2, 1, absoluteSize.Y)
	end

	local v10 = Home.CAMERAS[data.name]
	local v11 = backdropOf(data.name)

	if v11 then
		self:_picture(data, v11, v10, absoluteSize, v9)
	else
		local cframe, fieldOfView = camera(v10, absoluteSize.X / absoluteSize.Y, absoluteSize.X / v9)

		for _, viewportFrame in { data.view, data.fill:FindFirstChild("SceneStill"), data.fill:FindFirstChild("Room") } do
			local currentCamera = viewportFrame and viewportFrame:IsA("ViewportFrame") and viewportFrame.CurrentCamera

			if not currentCamera then
				continue
			end

			currentCamera.FieldOfView = fieldOfView
			currentCamera.CFrame = cframe
		end
	end

	local v12 = {}

	for k, tag in data.tags do
		local v13 = math.max(1, (math.round(tag.h * v9)))
		v12[k] = v13
		local udim = UDim2.new(tag.x, UDim.new(0, (math.round(tag.y * v9))))
		local udim2 = UDim2.fromOffset(0, v13)

		if tag.obj.Position ~= udim then
			tag.obj.Position = udim
		end

		if tag.obj.Size ~= udim2 then
			tag.obj.Size = udim2
		end
	end

	local title = data.fill:FindFirstChild("Title")

	if title and title:IsA("GuiObject") then
		local title2 = v12.Title or title.AbsoluteSize.Y
		local label = title:FindFirstChild("Label")
		local uiPadding = title:FindFirstChildOfClass("UIPadding")

		if label and label:IsA("TextLabel") then
			sized(label, math.max(6, (math.round(title2 * 0.74))))
		end

		if uiPadding then
			uiPadding.PaddingLeft = UDim.new(0, (math.round(title2 * 0.3)))
			uiPadding.PaddingRight = UDim.new(0, (math.round(title2 * 0.3)))
		end
	end

	local sub = data.fill:FindFirstChild("Sub")

	if sub and sub:IsA("GuiObject") then
		local sub2 = v12.Sub or sub.AbsoluteSize.Y
		local label = sub:FindFirstChild("Label")
		local icon = sub:FindFirstChild("Icon")
		local uiPadding = sub:FindFirstChildOfClass("UIPadding")
		local uiListLayout = sub:FindFirstChildOfClass("UIListLayout")

		if label and label:IsA("TextLabel") then
			sized(label, math.max(6, (math.round(sub2 * 0.64))))
		end

		if icon and icon:IsA("GuiObject") then
			local v13 = math.round(sub2 * 0.69)
			icon.Size = UDim2.fromOffset(v13, v13)
		end

		if uiPadding then
			uiPadding.PaddingLeft = UDim.new(0, (math.round(sub2 * 0.3)))
			uiPadding.PaddingRight = UDim.new(0, (math.round(sub2 * 0.3)))
		end

		if uiListLayout then
			uiListLayout.Padding = UDim.new(0, (math.round(sub2 * 0.16)))
		end
	end
end

function Home:_picture(p, data, p2, vector2: Vector2, p3: number)
	local v9 = p3 / (2 * data.card)
	local x = data.half.X
	local y = data.half.Y
	local x2 = data.anchor.X
	local y2 = data.anchor.Y
	local v10 = p2.at.X * vector2.X
	local v11 = p2.at.Y * vector2.Y
	local v12 = v9 * math.max(
		1,
		v10 / ((x + x2) * v9),
		(vector2.X - v10) / ((x - x2) * v9),
		v11 / ((y - y2) * v9),
		(vector2.Y - v11) / ((y + y2) * v9)
	)
	local v13 = math.floor(v10 - (x + x2) * v12)
	local v14 = math.floor(v11 - (y - y2) * v12)
	local udim = UDim2.fromOffset(v13, v14)
	local udim2 = UDim2.fromOffset(math.ceil(v10 + (x - x2) * v12) - v13, math.ceil(v11 + (y + y2) * v12) - v14)
	local backdrop = p.fill:FindFirstChild("Backdrop")

	for _, guiObject in { p.view, backdrop } do
		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		if guiObject.AnchorPoint ~= Vector2.zero then
			guiObject.AnchorPoint = Vector2.zero
		end

		if guiObject.Position ~= udim then
			guiObject.Position = udim
		end

		if guiObject.Size ~= udim2 then
			guiObject.Size = udim2
		end
	end

	if backdrop and backdrop:IsA("ImageLabel") and backdrop.ScaleType ~= Enum.ScaleType.Stretch then
		backdrop.ScaleType = Enum.ScaleType.Stretch
	end

	local currentCamera = p.view.CurrentCamera

	if currentCamera then
		local fieldOfView = math.deg(math.atan(y) * 2)

		if math.abs(currentCamera.FieldOfView - fieldOfView) > 0.0001 then
			currentCamera.FieldOfView = fieldOfView
		end

		if currentCamera.CFrame ~= data.cframe then
			currentCamera.CFrame = data.cframe
		end
	end
end

function Home:_lay()
	local cards = {}

	for _, v9 in Home.CARDS do
		local card = self.cards[v9]
		local visible = v9 ~= "Bank" or self.bankOn

		if card.button.Visible ~= visible then
			card.button.Visible = visible
		end

		if visible then
			table.insert(cards, card)
		end
	end

	local v9 = (1 - (#cards - 1) * Home.GAP) / math.max(1, #cards)

	for _, v10 in cards do
		local udim = UDim2.fromScale(1, v9)

		if v10.button.Size ~= udim then
			v10.button.Size = udim
		end
	end
end

function Home:_build()
	if self.started then
		return
	end

	self.started = true
	local v9 = scenes()

	if not v9 then
		return
	end

	task.spawn(function()
		local lastTime = os.clock()
		local function step()
			if os.clock() - lastTime > 0.003 then
				task.wait()
				lastTime = os.clock()
			end
		end

		for _, v10 in Home.CARDS do
			local card = self.cards[v10]
			local success, result = pcall(function()
				if not v9.build(v10, card.view, script, step) then
					return
				end

				for _, model in card.view:GetChildren() do
					if model:IsA("Model") then
						table.insert(card.bodies, model)
					end
				end

				if backdropOf(v10) then
					card.view.Visible = #card.bodies > 0
				elseif v10 == "Kits" then
					addRoom(card.view)
				elseif v10 == "Bank" then
					addCoins(card.view)
				end
			end)

			if not success then
				warn("[ClubKits] club card " .. v10 .. ": " .. tostring(result))
			end

			card.built = true
			self:_fit(card)
			self:_dress(card, step)
			task.wait(0.05)
			lastTime = os.clock()
		end
	end)
end

function Home:_dress(data, callback)
	if not ((self.shown or self.ready) and data.built) then
		return
	end

	for k, body in data.bodies do
		local v9

		if data.name == "Kits" and k == 2 then
			v9 = self.want.away
		else
			v9 = self.want.home
		end

		if not (v9 and data.worn[body] ~= v9 and body.Parent) then
			continue
		end

		data.worn[body] = v9
		Painter.wear(body, kitParts(body, v9), v9, { near = true })

		if callback then
			callback()
		end
	end
end

function Home:show(shown: boolean, bankOn: boolean)
	if self.bankOn ~= bankOn then
		self.bankOn = bankOn
		self:_lay()
	end

	self.shown = shown

	if not shown then
		return
	end

	self:_build()

	for _, card in self.cards do
		self:_dress(card)
	end
end

function Home:prepare(p: string?)
	if p then
		Painter.prepare(p)
		self.ready = true
		local want = self.want
		local want2 = self.want
		want.home = p
		want2.away = p

		for _, card in self.cards do
			self:_dress(card)
		end
	end

	if self.started or self.prepping then
		return
	end

	self.prepping = true
	task.delay(0.6, function()
		self.prepping = false
		self:_build()
	end)
end

function Home:kits(home: string?, away: string?)
	if self.want.home == home and self.want.away == away then
		return
	end

	local want = self.want
	local want2 = self.want
	want.home = home
	want2.away = away

	for _, card in self.cards do
		self:_dress(card)
	end
end

function Home.words(p, p2: string?, p3: string?)
	for k, text in {
		Members = p2 or false,
		Bank = p3 or false
	} do
		local guiObject = child(p.cards[k].fill, "Sub")

		if not (guiObject and guiObject:IsA("GuiObject")) then
			continue
		end

		local visible = text ~= false

		if guiObject.Visible ~= visible then
			guiObject.Visible = visible
		end

		local label = guiObject:FindFirstChild("Label")

		if visible and label and label:IsA("TextLabel") and label.Text ~= text then
			label.Text = text
		end
	end
end

function Home.title(p, p2: string)
	local card = p.cards[p2]
	local label = card and child(card.fill, "Title", "Label")

	if label and label:IsA("TextLabel") and label.Text ~= "" then
		return label.Text
	end

	return nil
end

function Home:free()
	self.ready = false

	for _, card in self.cards do
		for k in card.worn do
			Painter.forget(k)
		end

		table.clear(card.worn)
	end
end

return Home