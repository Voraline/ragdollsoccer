local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Locker = require((Game:WaitForChild("Locker")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("171512")

local numberSequence = NumberSequence.new(1, 0.5)

local unit = (Vector3.new(0.12, 0.1, -1)).Unit
local unit2 = (Vector3.new(-0.55, 0.38, -1)).Unit

local v = {}
local flag = false
local v2 = {}
local v3 = ""

local function skinColor() -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local skinColor2 = character and character:GetAttribute("SkinColor")
	return if typeof(skinColor2) == "Color3" then skinColor2 else nil
end

local function untag(folder)
	for _, v4 in { folder, unpack(folder:GetDescendants()) } do
		for _, tag in v4:GetTags() do
			CollectionService:RemoveTag(v4, tag)
		end
	end
end

local function buildHead(p)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")
	local head = mannequin and mannequin:FindFirstChild("Head")

	if not (mannequin and mannequin:IsA("Model") and head and head:IsA("BasePart")) then
		return nil
	end

	local v4

	if p.kind == "Expression" then
		v4 = Locker.face(p.name)
	else
		v4 = Locker.item(p.kind, p.name)
	end

	if not v4 then
		return nil
	end

	local picture = Instance.new("Model")
	picture.Name = "Picture"
	local clone = head:Clone()

	for _, child in clone:GetChildren() do
		if child:IsA("Constraint") or child:IsA("JointInstance") then
			child:Destroy()
		end
	end

	clone.CFrame = (mannequin:GetPivot():Inverse() * head.CFrame).Rotation
	clone.Anchored = true
	local color2 = skinColor() -- inferred equivalent call

	if color2 then
		clone.Color = color2
	end

	clone.Parent = picture
	picture.PrimaryPart = clone
	local namesByKind = {}
	namesByKind[p.kind] = p.name
	Locker.dress(picture, namesByKind)
	BodyLook.fitHead(clone)

	for _, descendant in picture:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("WeldConstraint") or descendant:IsA("JointInstance") then
			descendant:Destroy()
		end
	end

	untag(picture)
	return picture
end

local function headFor(item)
	local skinColor2 = skinColor() -- inferred equivalent call
	local v4 = not skinColor2 and "" or skinColor2:ToHex()

	if v4 ~= v3 then
		v3 = v4

		for _, v5 in v2 do
			v5:Destroy()
		end

		table.clear(v2)
	end

	local v5 = item.kind .. "/" .. item.name
	local v6 = v2[v5]

	if not v6 then
		v6 = buildHead(item)

		if not v6 then
			return nil
		end

		v2[v5] = v6
	end

	return v6:Clone()
end

local function thumbs()
	local emotes = script.Parent.Parent:FindFirstChild("Emotes")
	local thumbs2 = emotes and emotes:FindFirstChild("Thumbs")

	if not (thumbs2 and thumbs2:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, thumbs2)

	if success and type(result) == "table" and type(result.show) == "function" then
		return result
	end

	return nil
end

local function fill(p)
	local view = p.view
	local item = p.item

	if item.kind == "Emote" then
		local v4 = thumbs()

		if v4 then
			if type(v4.refreshColors) == "function" then
				pcall(v4.refreshColors)
			end

			pcall(v4.show, view, item.name)
			untag(view)
		end
	else
		local v4 = headFor(item)

		if not v4 then
			return
		end

		v4.Parent = view

		local boundingBox, v5 = v4:GetBoundingBox()
		local v6 = item.kind == "Expression"
		local v7 = v5.Magnitude / 2 / 0.2679491924311227 / (v6 and 1.5 or 1.3)
		local camera = Instance.new("Camera")
		camera.FieldOfView = 30
		local position = boundingBox.Position
		local unit3 = if v6 then unit else unit2
		camera.CFrame = CFrame.lookAt(position + unit3 * v7, boundingBox.Position)
		camera.Parent = view
		view.CurrentCamera = camera
	end
end

local function inSight(view): boolean -- 1 equivalent call inferred from this helper
	local scrollingFrame = view:FindFirstAncestorWhichIsA("ScrollingFrame")

	if not scrollingFrame then
		return true
	end

	local y = scrollingFrame.AbsoluteWindowSize.Y
	local v4 = scrollingFrame.AbsolutePosition.Y - y * 0.5
	local v5 = scrollingFrame.AbsolutePosition.Y + y * 1.5
	local y2 = view.AbsolutePosition.Y
	return v4 <= y2 + view.AbsoluteSize.Y and y2 <= v5
end

local function pump() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true

	task.defer(function()
		while #v > 0 do
			local count = 0

			for i = 1, 2 do
				local v4 = 1

				while v4 <= #v and count < 4 do
					local v5 = v[v4]

					if v5.view.Parent == nil or v5.waited > 300 then
						table.remove(v, v4)
					elseif v5.view:IsDescendantOf(game) then
						local success, result

						if i == 2 then
							table.remove(v, v4)
							success, result = pcall(fill, v5)

							if not success then
								warn("[Shop.Pictures] " .. tostring(result))
							end

							count += 1
						elseif inSight(v5.view) then -- inferred equivalent call
							table.remove(v, v4)
							success, result = pcall(fill, v5)

							if not success then
								warn("[Shop.Pictures] " .. tostring(result))
							end

							count += 1
						else
							v4 += 1
						end
					else
						if i == 1 then
							v5.waited += 1
						end

						v4 += 1
					end
				end
			end

			RunService.Heartbeat:Wait()
		end

		flag = false
	end)
end

local function narrow(parent, picture)
	local guiObjects = {}

	for _, childName in { "ItemName", "Chance" } do
		local guiObject = parent:FindFirstChild(childName)

		if guiObject and guiObject:IsA("GuiObject") then
			table.insert(guiObjects, guiObject)
		end
	end

	local function apply()
		local absoluteSize = parent.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local v4 = absoluteSize.Y / absoluteSize.X
		picture.Position = UDim2.fromScale(1 - 0.08 * v4, 0.5)
		local v5 = 1 - 1.04 * v4

		for _, v6 in guiObjects do
			v6.Size = UDim2.fromScale(math.max(0.05, v5 - v6.Position.X.Scale), v6.Size.Y.Scale)
		end
	end
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(apply)
	apply()
end

local v4 = {
	Player = true,
	Info = true,
	NameBar = true,
	Totals = true,
	Tier = true,
	Fx = true,
	Shine = true
}
local v5 = nil
local function cardSkins()
	if v5 ~= nil then
		return v5 or nil
	end

	local parent = script.Parent and script.Parent.Parent
	local cardSkins2 = parent and parent:FindFirstChild("CardSkins")
	local success, result

	if cardSkins2 and cardSkins2:IsA("ModuleScript") then
		success, result = pcall(require, cardSkins2)
	else
		success = false
	end

	if not success or type(result) ~= "table" or type(result.card) ~= "function" then
		result = false
	end

	v5 = result

	return v5 or nil
end

return {
	add = function(parent, p, backgroundColor: Color3?)
		if type(p) ~= "table" or type(p.kind) ~= "string" or type(p.name) ~= "string" then
			return
		end

		local picture = Instance.new("Frame")
		picture.Name = "Picture"
		picture.AnchorPoint = Vector2.new(1, 0.5)
		picture.Position = UDim2.fromScale(0.97, 0.5)
		picture.Size = UDim2.fromScale(1, 0.84)
		picture.BackgroundColor3 = color
		picture.BorderSizePixel = 0
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
		uiAspectRatioConstraint.Parent = picture

		if backgroundColor then
			local glow = Instance.new("Frame")
			glow.Name = "Glow"
			glow.Size = UDim2.fromScale(1, 1)
			glow.BackgroundColor3 = backgroundColor
			glow.BorderSizePixel = 0
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Rotation = 90
			uiGradient.Transparency = numberSequence
			uiGradient.Parent = glow
			glow.Parent = picture
		end

		if p.kind == "Card" then
			picture.Parent = parent
			narrow(parent, picture)
			local v6 = cardSkins()
			local success, result = pcall(function()
				return v6 and v6.card(p.name)
			end)

			if success and result then
				for _, child in result:GetChildren() do
					if v4[child.Name] then
						child:Destroy()
					end
				end

				result.ZIndex = 3
				pcall(v6.fit, result, picture)
			end
		else
			local view = Instance.new("ViewportFrame")
			view.Name = "View"
			view.Size = UDim2.fromScale(1, 1)
			view.BackgroundTransparency = 1
			view.ZIndex = 2
			view.Ambient = Color3.fromRGB(150, 150, 155)
			view.LightColor = Color3.fromRGB(255, 248, 235)

			view.LightDirection = Vector3.new(-0.4, -0.7, 1)
			view.Parent = picture
			picture.Parent = parent
			narrow(parent, picture)
			table.insert(v, { view = view, item = p, waited = 0 })
			pump() -- inferred equivalent call
		end
	end
}