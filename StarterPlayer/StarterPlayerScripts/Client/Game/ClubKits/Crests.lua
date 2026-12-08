local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ClubKits = require((Game:WaitForChild("ClubKits")))
local CrestArt = require((script.Parent:WaitForChild("CrestArt")))

local Crests = {}

local v = CrestArt.CREST_W / CrestArt.CREST_H
local color = Color3.fromHex("171512")
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)

function Crests.crestOf(value, p, p2)
	if type(value) ~= "string" then
		return nil
	end

	if value == "" then
		return ClubKits.defaultCrest(tostring(p), (tonumber(p2)))
	end

	return ClubKits.unpackCrest(value)
end

local function widget(parent, zIndex: number)
	local clubCrest = parent:FindFirstChild("ClubCrest")

	if clubCrest and clubCrest:IsA("Frame") then
		return clubCrest
	end

	local clubCrest2 = Instance.new("Frame")
	clubCrest2.Name = "ClubCrest"
	clubCrest2.BackgroundTransparency = 1
	clubCrest2.BorderSizePixel = 0
	clubCrest2.ZIndex = zIndex
	clubCrest2.Visible = false
	local image = Instance.new("ImageLabel")
	image.Name = "Image"
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.ScaleType = Enum.ScaleType.Stretch
	image.Size = UDim2.fromScale(1, 1)
	image.ZIndex = zIndex
	image.Parent = clubCrest2

	local letters = Instance.new("TextLabel")
	letters.Name = "Letters"
	letters.BackgroundTransparency = 1
	letters.BorderSizePixel = 0
	letters.AnchorPoint = Vector2.new(0.5, 0.5)
	letters.Position = UDim2.fromScale(0.5, 75 / 148)
	letters.Size = UDim2.fromScale(0.6, 13 / 74)
	letters.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	letters.TextScaled = true
	letters.TextColor3 = color
	letters.Text = ""
	letters.AutoLocalize = false
	letters.ZIndex = zIndex + 1
	letters.Parent = clubCrest2
	clubCrest2.Parent = parent
	return clubCrest2
end

local function onGone(instance, fn)
	local v2 = instance:IsDescendantOf(game)
	local flag = false
	local connections = {}
	local function check(flag2: boolean)
		if flag then
			return
		end

		if instance:IsDescendantOf(game) then
			v2 = true
		elseif flag2 or v2 then
			flag = true

			for _, connection in connections do
				connection:Disconnect()
			end

			fn()
		end
	end
	table.insert(connections, instance.Destroying:Connect(function()
		task.defer(check, true)
	end))
	table.insert(connections, instance.AncestryChanged:Connect(function()
		task.defer(check, false)
	end))
end

local function widthShare(p: number) -- 2 equivalent calls inferred from this helper
	return math.floor(p * 10000 + 0.5) / 10000
end

local function setIf(state, position: UDim2, size: UDim2) -- 8 equivalent calls inferred from this helper
	if state.Position ~= position then
		state.Position = position
	end

	if state.Size ~= size then
		state.Size = size
	end
end

function Crests.new(callback, callback2)
	local v3 = {}
	local v4 = {}
	local v5 = {}

	local function originOf(state)
		local v2 = v3[state]

		if not v2 then
			v2 = { p = state.Position, s = state.Size }

			v3[state] = v2
			onGone(state, function()
				if v3[state] == v2 then
					v3[state] = nil
					setIf(state, v2.p, v2.s) -- inferred equivalent call
				end
			end)
		end

		return v2
	end

	local function laidOut(instance, fn)
		v5[instance] = fn

		if not v4[instance] then
			v4[instance] = true
			local absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				local v2 = v5[instance]

				if v2 then
					v2()
				end
			end)
			onGone(instance, function()
				absoluteSizeChangedConnection:Disconnect()
				v4[instance] = nil
				v5[instance] = nil
			end)
		end

		fn()
	end

	local function lettered(label, image, p, p2: string, p3: number, p4: number, p5: string, p6: number)
		local v2

		if p2 == "" then
			v2 = false
		else
			v2 = p3 * (13 / 74) >= 7
		end

		if label and label:IsA("TextLabel") then
			local text = not v2 and "" or p2

			if label.Text ~= text then
				label.Text = text
			end
		end

		if image and image:IsA("ImageLabel") then
			callback(image, p, v2, p4, p5, p6)
		end
	end

	local function beside(guiObject, p, p2: string, p3: string, p4: number, p5: number, guiObject2, options)
		if not (guiObject and guiObject:IsA("GuiObject")) then
			return
		end

		local parent = guiObject.Parent

		if not (parent and parent:IsA("GuiObject")) then
			return
		end

		local guiObjects = { guiObject }

		for _, guiObject3 in options or {} do
			if guiObject3 and guiObject3:IsA("GuiObject") then
				table.insert(guiObjects, guiObject3)
			end
		end

		for _, v2 in guiObjects do
			originOf(v2)
		end

		local v2 = guiObject2 and guiObject2:IsA("GuiObject")

		if v2 then
			originOf(guiObject2)
		end

		local v6 = widget(parent, guiObject.ZIndex)

		if p then
			local letters = v6:FindFirstChild("Letters")
			local image = v6:FindFirstChild("Image")
			laidOut(parent, function()
				local absoluteSize = parent.AbsoluteSize

				if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
					return
				end

				local v7 = v3[guiObject]
				local scale = v7.p.Y.Scale
				local v8 = scale + v7.s.Y.Scale

				if v2 then
					local v9 = v3[guiObject2]
					v8 = math.max(v8, v9.p.Y.Scale + v9.s.Y.Scale)
				end

				local v9 = (v8 - scale) * absoluteSize.Y
				lettered(letters, image, p, p2, v9, p5, p3, p4)
				local v10 = widthShare(v9 * v / absoluteSize.X) -- inferred equivalent call
				local v11 = widthShare(v9 * (v + 0.14) / absoluteSize.X) -- inferred equivalent call
				setIf( -- inferred equivalent call
					v6,
					UDim2.new(v7.p.X.Scale, v7.p.X.Offset, scale, v7.p.Y.Offset),
					UDim2.new(v10, 0, v8 - scale, 0)
				)

				for _, v12 in guiObjects do
					local v13 = v3[v12]
					setIf(v12, v13.p + UDim2.fromScale(v11, 0), v13.s - UDim2.fromScale(v11, 0)) -- inferred equivalent call
				end

				if not v6.Visible then
					v6.Visible = true
				end
			end)
		else
			v6.Visible = false

			for _, v7 in guiObjects do
				local v8 = v3[v7]
				setIf(v7, v8.p, v8.s) -- inferred equivalent call
			end

			v5[parent] = nil
		end
	end

	local function inside(guiObject, guiObject2, unpackCrest, p: string, flag: boolean, p2: string, p3: number, p4: number)
		if not (guiObject and guiObject:IsA("GuiObject") and guiObject2 and guiObject2:IsA("GuiObject")) then
			return
		end

		local v2 = originOf(guiObject2)
		local v6 = widget(guiObject, math.max(guiObject2.ZIndex, guiObject.ZIndex + 1))

		if unpackCrest then
			local letters = v6:FindFirstChild("Letters")
			local image = v6:FindFirstChild("Image")
			laidOut(guiObject, function()
				local absoluteSize = guiObject.AbsoluteSize

				if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
					return
				end

				local v7 = 0.8
				local v8 = 0.5
				local fill = guiObject:FindFirstChild("Fill")
				local band = fill and fill:FindFirstChild("Band")

				if fill and band and fill:IsA("GuiObject") and band:IsA("GuiObject") and band.Visible then
					local v9 = fill.Position.Y.Scale - fill.AnchorPoint.Y * fill.Size.Y.Scale
					local v10 = fill.Size.Y.Scale * (band.Position.Y.Scale - band.AnchorPoint.Y * band.Size.Y.Scale)

					if v10 > 0.3 then
						v7 = v10 * 0.84
						v8 = v9 + v10 / 2
					end
				end

				local v9 = absoluteSize.Y * v7
				lettered(letters, image, unpackCrest, p, v9, p4, p2, p3)
				local v10 = math.floor(v9 * v + 0.5)
				local v11 = absoluteSize.Y * 0.12
				local v12 = v11 / absoluteSize.X

				if flag then
					v12 = 1 - v12
				end

				setIf(v6, UDim2.new(v12, 0, v8, 0), UDim2.new(0, v10, v7, 0)) -- inferred equivalent call
				v6.AnchorPoint = Vector2.new(flag and 1 or 0, 0.5)

				local v13 = v2.p.X.Scale - v2.s.X.Scale * guiObject2.AnchorPoint.X
				local v14 = v13 + v2.s.X.Scale
				local v15 = (v11 * 2 + v10) / absoluteSize.X
				local v16

				if flag then
					local v17 = math.min(v13, 1 - v14)
					v16 = 1 - v15
					v15 = v17
				else
					v16 = math.max(v14, 1 - v13)
				end

				if v16 - v15 < 0.2 then
					v15 = v13
					v16 = v14
				end

				setIf( -- inferred equivalent call
					guiObject2,
					UDim2.new(v15 + (v16 - v15) * guiObject2.AnchorPoint.X, 0, v2.p.Y.Scale, v2.p.Y.Offset),
					UDim2.new(v16 - v15, 0, v2.s.Y.Scale, v2.s.Y.Offset)
				)

				if not v6.Visible then
					v6.Visible = true
				end
			end)
		else
			v6.Visible = false
			setIf(guiObject2, v2.p, v2.s) -- inferred equivalent call
			v5[guiObject] = nil
		end
	end

	local v2 = {}

	function v2.row(p, data, value: number?, value2: string?)
		if value2 == nil and not callback2() then
			return
		end

		local v6

		if type(data) == "table" then
			v6 = Crests.crestOf(data.cr, data.id, data.color)
		end

		beside(p, v6, "", value2 or "list", 100 + (value or 0), 0.5)
	end

	function v2.rebase(guiObject, position: UDim2, size: UDim2)
		if not (guiObject and guiObject:IsA("GuiObject")) then
			return
		end

		local v6 = originOf(guiObject)
		v6.p = position
		v6.s = size
		setIf(guiObject, position, size) -- inferred equivalent call
	end

	function v2.mine(instance, p)
		if not callback2() then
			return
		end

		local look

		if type(p) == "table" then
			look = p.look
		end

		local crest

		if type(look) == "table" then
			crest = look.crest
		end

		local v6 = (not crest or type(crest.tx) ~= "string") and "" or crest.tx
		local team = instance and instance:FindFirstChild("Team")
		local info = instance and instance:FindFirstChild("Info")
		local record = instance and instance:FindFirstChild("Record")
		local division

		if instance and instance:GetAttribute("DivisionCard") == true then
			division = instance:FindFirstChild("Division")
		end

		if division and info then
			beside(info, crest, v6, "list", 1, 1, division, { record })
		else
			beside(team, crest, v6, "list", 1, 1, record, { info, record })
		end
	end

	local v6 = {}
	local function paintSide(instance, p, p2: string, p3: string)
		local attribute = workspace:GetAttribute(ClubKits.attr(p2, "Crest"))
		local unpackCrest = ClubKits.unpackCrest(attribute)
		local v7 = (not unpackCrest or type(unpackCrest.tx) ~= "string") and "" or unpackCrest.tx

		local v8 = p3 == "intro" or instance:FindFirstAncestorOfClass("SurfaceGui") ~= nil
		inside(instance, p, unpackCrest, v7, p2 == "Red" and p3 ~= "intro", "match", 0, v8 and 1 or 0.5)
	end
	function v2.side(guiObject, guiObject2, side: string, kind: string)
		if not (guiObject and guiObject:IsA("GuiObject") and guiObject2 and guiObject2:IsA("GuiObject")) then
			return
		end

		if not v6[guiObject] then
			onGone(guiObject, function()
				v6[guiObject] = nil
			end)
		end

		v6[guiObject] = { label = guiObject2, side = side, kind = kind }
		paintSide(guiObject, guiObject2, side, kind)
	end

	for _, v7 in { "Blue", "Red" } do
		workspace:GetAttributeChangedSignal(ClubKits.attr(v7, "Crest")):Connect(function()
			for k, v8 in v6 do
				if v8.side == v7 and k.Parent then
					paintSide(k, v8.label, v8.side, v8.kind)
				end
			end
		end)
	end

	function v2.stats()
		local count = 0
		local count2 = 0
		local count3 = 0

		for _ in v3 do
			count += 1
		end

		for _ in v5 do
			count2 += 1
		end

		for _ in v6 do
			count3 += 1
		end

		return { moved = count, holders = count2, sides = count3 }
	end

	return v2
end

return Crests