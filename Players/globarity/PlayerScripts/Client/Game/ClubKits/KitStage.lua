local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ClubKits = require((Game:WaitForChild("ClubKits")))
require((Game:WaitForChild("Clubs")))
local Painter = require((script.Parent:WaitForChild("Painter")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local KitStage = {}
KitStage.__index = KitStage

local LocalPlayer = Players.LocalPlayer

local set = {}
local v = { Decal = true, Texture = true, SurfaceAppearance = true, SpecialMesh = true }

for _, v2 in Painter.PARTS do
	set[v2] = true
end

local v2 = {
	Chest = true,
	LeftUpperArm = true,
	RightUpperArm = true,
	LeftForearm = true,
	RightForearm = true
}
local v3 = { LeftShin = true, RightShin = true }

local v4 = nil
local v5 = {}
local v6 = -4.7
local v7 = 3.42
local function getTemplate()
	if v4 then
		return v4
	end

	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		return nil
	end

	v4 = mannequin
	local pivot = mannequin:GetPivot()
	local minValue = 1e999
	local maxValue = -1e999

	for _, part in mannequin:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		v5[part.Name] = pivot:ToObjectSpace(part.CFrame)
		local y = v5[part.Name].Y
		minValue = math.min(minValue, y - part.Size.Y / 2)
		maxValue = math.max(maxValue, y + part.Size.Y / 2)
	end

	if minValue < maxValue then
		v6 = minValue
		v7 = maxValue
	end

	return mannequin
end

local function lookOf(instance)
	local archivable = instance.Archivable
	instance.Archivable = true
	local clone = instance:Clone()
	instance.Archivable = archivable

	for _, child in clone:GetChildren() do
		if not v[child.ClassName] then
			child:Destroy()
		end
	end

	for _, tag in CollectionService:GetTags(clone) do
		CollectionService:RemoveTag(clone, tag)
	end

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

		if part2 and part2:IsA("BasePart") and v5[part2.Name] and part2.Parent == folder then
			return part2
		end
	end

	local v8 = 1e999
	local v9 = nil

	for _, part2 in folder:GetChildren() do
		if not (part2:IsA("BasePart") and v5[part2.Name]) then
			continue
		end

		local magnitude = (part2.Position - part.Position).Magnitude

		if not (magnitude < v8) then
			continue
		end

		v9 = part2
		v8 = magnitude
	end

	return v9
end

local function copyLooks(part, parent)
	for _, v8 in BodyLook.looks(part) do
		local v9 = lookOf(v8)
		v9.CFrame = v5[part.Name] * BodyLook.offset(part, v8)
		v9.Parent = parent
	end
end

local function makeBody(folder)
	local template = getTemplate()

	if not template then
		return nil
	end

	local body = Instance.new("Model")
	body.Name = "Body"

	for _, part in template:GetChildren() do
		if not (part:IsA("BasePart") and (set[part.Name] or not folder)) then
			continue
		end

		local parent = lookOf(part)
		parent.CFrame = v5[part.Name]
		copyLooks(part, parent)
		parent.Parent = body
	end

	if folder then
		for _, part in folder:GetDescendants() do
			if not part:IsA("BasePart") or not BodyLook.shown(part) or (set[part.Name] or BodyLook.isLook(part)) then
				continue
			end

			if v5[part.Name] and part.Parent == folder then
				local parent = lookOf(part)
				parent.CFrame = v5[part.Name]
				copyLooks(part, parent)
				parent.Parent = body
			else
				local v8 = carrierOf(folder, part)

				if v8 then
					local rider = lookOf(part)
					rider.Name = "Rider"
					rider.CFrame = v5[v8.Name] * v8.CFrame:ToObjectSpace(part.CFrame)
					rider.Parent = body
				end
			end
		end
	end

	for _, part in body:GetChildren() do
		local v8

		if part:IsA("BasePart") then
			v8 = BodyLook.skinOf(part)
		end

		local color

		if v8 then
			color = BodyLook.skinColor(part)
		end

		if v8 and color then
			v8.Color = color
		end
	end

	body.PrimaryPart = body:FindFirstChild("Pelvis")
	return body
end

local function usable(character): boolean -- 1 equivalent call inferred from this helper
	return character ~= nil and character:FindFirstChild("Head") ~= nil and character:FindFirstChild("Chest") ~= nil
end

function KitStage:new(count: number)
	local worldModel = self:FindFirstChildOfClass("WorldModel")
	local camera = self:FindFirstChildOfClass("Camera") or Instance.new("Camera")
	camera.FieldOfView = 26
	camera.Parent = self
	self.CurrentCamera = camera
	local object = setmetatable({
		viewport = self,
		root = worldModel or self,
		cam = camera,
		count = count,
		slots = {},
		yaw = 0,
		dragging = nil,
		lastX = 0,
		letGo = 0,
		conns = {},
		easing = nil,
		ownFrom = nil
	}, KitStage)

	for i = 1, count do
		object.slots[i] = { body = nil, packed = nil, own = false, parts = {} }
	end

	table.insert(object.conns, self:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		object:_frame()
	end))
	table.insert(object.conns, self.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			object.dragging = input
			object.lastX = input.Position.X
			object:_run()
		end
	end))
	table.insert(object.conns, UserInputService.InputChanged:Connect(function(input)
		local dragging = object.dragging

		if not dragging then
			return
		end

		local v8

		if dragging.UserInputType == Enum.UserInputType.Touch and input == dragging then
			v8 = true
		elseif dragging.UserInputType == Enum.UserInputType.MouseButton1 then
			v8 = input.UserInputType == Enum.UserInputType.MouseMovement
		else
			v8 = false
		end

		if v8 then
			object.yaw += (input.Position.X - object.lastX) * 0.011
			object.lastX = input.Position.X
			object:_place()
		end
	end))
	table.insert(object.conns, UserInputService.InputEnded:Connect(function(input)
		local dragging = object.dragging

		if
			dragging
			and (input == dragging or dragging.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
		then
			object.dragging = nil
			object.letGo = os.clock()
		end
	end))
	return object
end

function KitStage:_spot(p: number, p2: number)
	local v8 = (p - (p2 + 1) / 2) * 3.1
	local v9 = p2 == 1 and 0.1466076571675237 or v8 < 0 and 0.24434609527920614 or -0.24434609527920614

	return CFrame.new(-v8, 0, 0) * CFrame.Angles(0, v9 + self.yaw, 0)
end

function KitStage:_place()
	local count = 0

	for _, slot in self.slots do
		if slot.body then
			count += 1
		end
	end

	local count2 = 0

	for _, slot in self.slots do
		if not slot.body then
			continue
		end

		count2 += 1
		slot.body:PivotTo(self:_spot(count2, count))
	end
end

function KitStage:_frame()
	local count = 0

	for _, slot in self.slots do
		if slot.body then
			count += 1
		end
	end

	local v8 = math.max(count, 1)
	local absoluteSize = self.viewport.AbsoluteSize
	local v9 = not (absoluteSize.Y > 0) and 1 or absoluteSize.X / absoluteSize.Y
	local v10 = (v7 - v6) * 1.12
	local v11 = ((v8 - 1) * 3.1 + 2.6) * 1.12

	local v12 = math.max(v10 / 2 / 0.23086819112556312, v11 / 2 / (0.23086819112556312 * v9))
	local midpoint = (v7 + v6) / 2
	self.cam.CFrame = CFrame.lookAt(Vector3.new(0, midpoint, -v12), (Vector3.new(0, midpoint, 0)))
end

function KitStage:_run()
	if self.easing then
		return
	end

	self.easing = RunService.RenderStepped:Connect(function(dt: number)
		if self.dragging or os.clock() - self.letGo < 2.2 then
			return
		end

		local v8 = math.min(1, dt / 0.6 * 3)
		self.yaw -= self.yaw * v8

		if not (math.abs(self.yaw) < 0.002) then
			self:_place()
			return
		end

		self.yaw = 0
		self:_place()

		if self.easing then
			self.easing:Disconnect()
			self.easing = nil
		end
	end)
end

local function kitColors(instance, packed: string)
	local unpackKit = ClubKits.unpackKit(packed)

	if not unpackKit then
		return
	end

	for _, part in instance:GetChildren() do
		if not (part:IsA("BasePart") and set[part.Name]) then
			continue
		end

		local v8 = (v2[part.Name] or part.Name == "Pelvis" and BodyLook.kind(instance) == "Bold") and "s"
			or v3[part.Name] and "k"
			or "h"
		BodyLook.setColor(part, ClubKits.rgb(unpackKit, v8))
	end
end

local function dropBody(state) -- 3 equivalent calls inferred from this helper
	local body = state.body

	if body then
		state.body = nil
		Painter.drop(body)
		body:Destroy()
	end

	state.packed = nil
	state.plain = nil
	table.clear(state.parts)
end

local function ensure(object, slot, flag: boolean?)
	local own = flag == true
	local character

	if own then
		character = LocalPlayer.Character
	end

	if own and not usable(character) then -- inferred equivalent call
		character = nil
	end

	if slot.body and (slot.own ~= own or own and object.ownFrom ~= character) then
		dropBody(slot) -- inferred equivalent call
	end

	if slot.body then
		return slot.body, false
	end

	local body = makeBody(character)

	if not body then
		return nil, false
	end

	slot.body = body
	slot.own = own

	if own then
		object.ownFrom = character
	end

	for _, part in body:GetChildren() do
		if not (part:IsA("BasePart") and set[part.Name] and Painter.fits(part)) then
			continue
		end

		slot.parts[part.Name] = part
	end

	body.Parent = object.root
	return body, true
end

function KitStage:set(p: number, packed: string?, flag: boolean?)
	local slot = self.slots[p]

	if not slot then
		return
	end

	if packed then
		local v8, v9 = ensure(self, slot, flag)

		if not v8 then
			return
		end

		if slot.packed ~= packed then
			slot.packed = packed

			if v9 or slot.plain then
				kitColors(v8, packed)
			end

			slot.plain = nil
			Painter.wear(v8, slot.parts, packed, { near = true, keep = true })
		end

		if v9 then
			self:_frame()
			self:_place()
		end
	elseif slot.body then
		dropBody(slot) -- inferred equivalent call
		self:_frame()
		self:_place()
	end
end

function KitStage:plain(p: number, color: Color3, flag: boolean?)
	local slot = self.slots[p]

	if not slot then
		return
	end

	local v8, v9 = ensure(self, slot, flag)

	if not v8 then
		return
	end

	local packed = "plain:" .. color:ToHex()

	if slot.packed ~= packed then
		if not v9 then
			Painter.forget(v8)
		end

		slot.packed = packed
		slot.plain = true

		for _, part in v8:GetChildren() do
			if part:IsA("BasePart") and set[part.Name] then
				BodyLook.setColor(part, color)
			end
		end
	end

	if v9 then
		self:_frame()
		self:_place()
	end
end

function KitStage.gloves(p, p2: number, color: Color3?)
	local slot = p.slots[p2]
	local body = slot and slot.body

	if not body then
		return
	end

	for _, childName in { "LeftHand", "RightHand" } do
		local part = body:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local v8 = part:GetAttribute("StageHands")

		if typeof(v8) ~= "Color3" then
			v8 = part.Color
			part:SetAttribute("StageHands", v8)
		end

		local v9 = color or v8

		if part.Color ~= v9 then
			BodyLook.setColor(part, v9)
		end
	end
end

function KitStage:clear()
	local flag = false

	for _, slot in self.slots do
		if not slot.body then
			continue
		end

		dropBody(slot) -- inferred equivalent call
		flag = true
	end

	self.ownFrom = nil

	if flag then
		self:_frame()
	end
end

function KitStage:destroy()
	self:clear()

	for _, conn in self.conns do
		conn:Disconnect()
	end

	table.clear(self.conns)

	if self.easing then
		self.easing:Disconnect()
		self.easing = nil
	end
end

return KitStage