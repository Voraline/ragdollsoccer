local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ClubKits = require((Game:WaitForChild("ClubKits")))
local Clubs = require((Game:WaitForChild("Clubs")))
local Painter = require((script.Parent:WaitForChild("Painter")))
local KitIcon = require((script.Parent:WaitForChild("KitIcon")))
local CrestArt = require((script.Parent:WaitForChild("CrestArt")))
local KitStage = require((script.Parent:WaitForChild("KitStage")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local Crests = require((script.Parent:WaitForChild("Crests")))

local Help = script.Parent:FindFirstChild("Help")
local result

if Help and Help:IsA("ModuleScript") then
	local success
	success, result = pcall(require, Help)

	if not success then
		result = nil
	end
else
	result = nil
end

local Bank = script.Parent:FindFirstChild("Bank")
local v

if Bank and Bank:IsA("ModuleScript") then
	local success, result2 = pcall(require, Bank)
	v = if success then result2 else nil

	if not success then
		warn("[ClubKits] club bank screens: " .. tostring(result2))
	end
else
	v = nil
end

local Home = script.Parent:FindFirstChild("Home")
local v2

if Home and Home:IsA("ModuleScript") then
	local success, result2 = pcall(require, Home)
	v2 = if success then result2 else nil

	if not success then
		warn("[ClubKits] club page cards: " .. tostring(result2))
	end
else
	v2 = nil
end

KitIcon.MESHES = Painter.MESHES

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("fff9eb")
local color3 = Color3.fromHex("2bffac")
local color4 = Color3.fromHex("d9a93b")
local color5 = Color3.fromHex("1d2a1f")
local color6 = Color3.fromRGB(230, 57, 70)
local v3 = {
	[0] = Color3.fromHex("3a4a3d"),
	[1] = Color3.fromHex("c9ced6"),
	[2] = Color3.fromHex("d9a93b")
}

local budget = Painter.BUDGET

local v4 = {
	{ key = "s", name = "SHIRT" },
	{ key = "a", name = "TRIM" },
	{ key = "h", name = "SHORTS" },
	{ key = "k", name = "SOCKS" },
	{ key = "g", name = "GLOVES", keeper = true }
}

local v5 = {
	{ key = "c1", name = "MAIN" },
	{ key = "c2", name = "SECOND" }
}

local v6 = { top = 0.383, height = 0.082, gap = 0.02, title = 0.27 }

local v7 = { top = 0.374, height = 0.185, gap = 0.012, title = 0.2 }

local v8 = {
	{ flag = ClubKits.LONG_SLEEVES, item = "sleeve:long", name = "LONG SLEEVES", sleeves = true },
	{ flag = ClubKits.LONG_SHORTS, item = "shorts:long", name = "LONGER SHORTS" },
	{ flag = ClubKits.LOW_SOCKS, item = "socks:low", name = "LOWER SOCKS" },
	{ flag = ClubKits.PATTERN_SOCKS, item = "socks:pattern", name = "PATTERN SOCKS" }
}

local color7 = Color3.fromHex("1f7a52")
local color8 = Color3.fromHex("8a857a")

local function child(instance, ...)
	for _, childName in { ... } do
		if not instance then
			return nil
		end

		instance = instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(instance, text: string) -- 29 equivalent calls inferred from this helper
	if
		instance
		and (instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox"))
		and instance.Text ~= text
	then
		instance.Text = text
	end
end

local function show(guiObject, visible: boolean) -- 50 equivalent calls inferred from this helper
	if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible ~= visible then
		guiObject.Visible = visible
	end
end

local function comma(p: number) -- 5 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function tint(instance, p: string, color9: Color3, flag: boolean?)
	if not instance or instance[p] == color9 then
		return
	end

	if flag then
		instance[p] = color9
	else
		TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			[p] = color9
		}):Play()
	end
end

local function copyKit(data) -- 10 equivalent calls inferred from this helper
	return {
		p = data.p,
		s = data.s,
		a = data.a,
		h = data.h,
		k = data.k,
		t = data.t,
		l = data.l
	}
end

local function sameKit(data, data2): boolean
	if
		data == nil
		or data2 == nil
		or data.p ~= data2.p
		or data.s ~= data2.s
		or data.a ~= data2.a
		or data.h ~= data2.h
		or data.k ~= data2.k
		or data.t ~= data2.t
	then
		return false
	end

	return data.l == data2.l
end

local function timeLeft(p: number)
	local v9 = math.max(0, (math.floor(p)))

	if v9 >= 86400 then
		return string.format("%dD %dH", v9 // 86400, v9 % 86400 // 3600)
	end

	if v9 >= 3600 then
		return string.format("%dH %dM", v9 // 3600, v9 % 3600 // 60)
	end

	return string.format("%dM", (math.max(1, v9 // 60)))
end

local function copyCrest(crest) -- 4 equivalent calls inferred from this helper
	return {
		sh = crest.sh,
		fi = crest.fi,
		c1 = crest.c1,
		c2 = crest.c2,
		fr = crest.fr,
		tx = crest.tx or ""
	}
end

local function sameCrest(crest, crest2): boolean
	if
		crest == nil
		or crest2 == nil
		or crest.sh ~= crest2.sh
		or crest.fi ~= crest2.fi
		or crest.c1 ~= crest2.c1
		or crest.c2 ~= crest2.c2
		or crest.fr ~= crest2.fr
	then
		return false
	end

	return (crest.tx or "") == (crest2.tx or "")
end

local v9 = {}
local v10 = {}
local flag = false
local flag2 = false

local lastTime = 0
local function pictureTick() -- 1 equivalent call inferred from this helper
	if os.clock() - lastTime > 0.005 then
		task.wait()
		lastTime = os.clock()
	end
end

local function sizeOf(p)
	if p.kind == "kit" then
		return KitIcon.W, KitIcon.H
	end

	if p.kind == "crest" then
		return CrestArt.CREST_W * p.scale, CrestArt.CREST_H * p.scale
	end

	return CrestArt.ARM_W * p.scale, CrestArt.ARM_H * p.scale
end

local function nextPic()
	local pic = nil

	for _, v11 in v9 do
		if not (v11.want and v11.want ~= v11.shown and v11.make and (not pic or v11.order < pic.order)) then
			continue
		end

		pic = v11
	end

	return pic
end

local function paintPics() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true

	task.defer(function()
		lastTime = os.clock()
		local v11 = lastTime
		local count = 0

		while true do
			pictureTick() -- inferred equivalent call
			local v12 = nextPic()

			if not v12 then
				break
			end

			local want, success, result2, v13, v14, img, img2

			if v12.img then
				want = v12.want
				success, result2 = pcall(v12.make)

				if not success then
					warn("[ClubKits] couldn't paint a picture: " .. tostring(result2))
				end

				if v10[v12.label] == v12 and v12.want == want then
					v12.shown = want

					if success and result2 then
						if v12.kind == "kit" then
							v13 = KitIcon.W
							v14 = KitIcon.H
						elseif v12.kind == "crest" then
							v13 = CrestArt.CREST_W * v12.scale
							v14 = CrestArt.CREST_H * v12.scale
						else
							v13 = CrestArt.ARM_W * v12.scale
							v14 = CrestArt.ARM_H * v12.scale
						end

						img = v12.img

						if img and (img.Size.X ~= v13 or img.Size.Y ~= v14) then
							v12.img = nil
						end

						if not v12.img then
							v12.img = CrestArt.newImage(v13, v14)

							if v12.img then
								v12.label.ImageContent = Content.fromObject(v12.img)
							end
						end

						img2 = v12.img

						if img2 then
							local v15 = img2
							local v16 = result2
							pcall(function()
								v15:WritePixelsBuffer(Vector2.zero, v15.Size, v16)
							end)
						end
					end
				end
			else
				if v11 ~= lastTime then
					v11 = lastTime
					count = 0
				end

				if count >= 4 then
					task.wait()
					lastTime = os.clock()
					v11 = lastTime
					count = 0
				else
					count += 1

					want = v12.want
					success, result2 = pcall(v12.make)

					if not success then
						warn("[ClubKits] couldn't paint a picture: " .. tostring(result2))
					end

					if v10[v12.label] == v12 and v12.want == want then
						v12.shown = want

						if success and result2 then
							if v12.kind == "kit" then
								v13 = KitIcon.W
								v14 = KitIcon.H
							elseif v12.kind == "crest" then
								v13 = CrestArt.CREST_W * v12.scale
								v14 = CrestArt.CREST_H * v12.scale
							else
								v13 = CrestArt.ARM_W * v12.scale
								v14 = CrestArt.ARM_H * v12.scale
							end

							img = v12.img

							if img and (img.Size.X ~= v13 or img.Size.Y ~= v14) then
								v12.img = nil
							end

							if not v12.img then
								v12.img = CrestArt.newImage(v13, v14)

								if v12.img then
									v12.label.ImageContent = Content.fromObject(v12.img)
								end
							end

							img2 = v12.img

							if img2 then
								local v15 = img2
								local v16 = result2
								pcall(function()
									v15:WritePixelsBuffer(Vector2.zero, v15.Size, v16)
								end)
							end
						end
					end
				end
			end
		end

		flag = false
	end)
end

local function dropPic(state)
	if v10[state.label] == state then
		v10[state.label] = nil
	end

	for _, conn in state.conns do
		conn:Disconnect()
	end

	table.clear(state.conns)

	if state.label.Parent then
		state.label.ImageContent = Content.none
	end

	if state.img then
		state.img:Destroy()
		state.img = nil
	end
end

local function picture(image, kind: string, scale: number, group: string, order: number, want: string, fn)
	if not (image and image:IsA("ImageLabel")) then
		return
	end

	if image.ScaleType == Enum.ScaleType.Stretch then
		image.ScaleType = Enum.ScaleType.Fit
	end

	local v11 = v10[image]

	if not v11 then
		v11 = {
			label = image,
			kind = kind,
			scale = scale,
			img = nil,
			want = nil,
			shown = nil,
			make = nil,
			order = order,
			group = group,
			conns = {}
		}

		v10[image] = v11
		table.insert(v9, v11)

		local v12 = image:IsDescendantOf(game)
		local function letGo(flag3: boolean)
			if v10[image] ~= v11 then
				return
			end

			if image:IsDescendantOf(game) then
				v12 = true
			elseif flag3 or v12 then
				local index = table.find(v9, v11)

				if index then
					table.remove(v9, index)
				end

				dropPic(v11)
			end
		end
		table.insert(v11.conns, image.Destroying:Connect(function()
			task.defer(letGo, true)
		end))
		table.insert(v11.conns, image.AncestryChanged:Connect(function()
			task.defer(letGo, false)
		end))
	end

	v11.order = order

	if v11.want == want then
		return
	end

	v11.want = want
	v11.make = fn
	v11.kind = kind
	v11.scale = scale
	paintPics() -- inferred equivalent call
end

local function freeGroup(p: string)
	for i = #v9, 1, -1 do
		local v11 = v9[i]

		if v11.group ~= p then
			continue
		end

		table.remove(v9, i)
		dropPic(v11)
	end
end

local fn
local Editor = {}

function Editor.studioTab(p: string)
	if fn then
		fn(p)
	end
end

function Editor.stats()
	local count = 0
	local v11 = {}
	local count2 = 0
	local total = 0
	local count3 = 0

	for _, v12 in v9 do
		count += 1
		v11[v12.group] = (v11[v12.group] or 0) + 1

		if v12.img then
			count2 += 1
			total += v12.img.Size.X * v12.img.Size.Y * 4
		end

		if v12.want and v12.want ~= v12.shown then
			count3 += 1
		end
	end

	return {
		pictures = count,
		images = count2,
		kB = total // 1024,
		waiting = count3,
		painting = flag,
		edit = v11.edit or 0,
		club = v11.club or 0,
		list = v11.list or 0,
		match = v11.match or 0,
		popup = v11.popup or 0
	}
end

local function kitPicture(label, p, group: string, order: number)
	local packKit = ClubKits.packKit(p)
	local v11 = Painter.paintOf(p)
	picture(label, "kit", 1, group, order, packKit, function()
		if flag2 then
			return nil
		end

		local front = KitIcon.front()

		if front then
			return KitIcon.paint(v11, front, pictureTick)
		end

		flag2 = true
		return nil
	end)
end

local function autoPicture(label, color9: Color3, group: string, order: number)
	local white = ClubKits.WHITE
	local v11 = Painter.paintOf({
		p = 0,
		s = white,
		a = white,
		h = white,
		k = white,
		t = 0
	})
	v11.shirt = color9
	v11.shorts = color9
	v11.socks = color9
	v11.accent = color9
	v11.trimColor = color9
	picture(label, "kit", 1, group, order, "auto:" .. color9:ToHex(), function()
		if flag2 then
			return nil
		end

		local front = KitIcon.front()

		if front then
			return KitIcon.paint(v11, front, pictureTick)
		end

		flag2 = true
		return nil
	end)
end

local function crestPicture(label, data, flag3: boolean, scale: number, group: string, order: number)
	local want = string.format("%d.%d.%d.%d.%d.%s", data.sh, data.fi, data.c1, data.c2, data.fr, flag3 and "b" or "")
	local v11 = {
		sh = data.sh,
		fi = data.fi,
		c1 = Clubs.color(data.c1),
		c2 = Clubs.color(data.c2),
		fr = data.fr
	}
	picture(label, "crest", scale, group, order, want, function()
		return CrestArt.crestPixels(v11, scale, flag3, pictureTick)
	end)
end

local function armPicture(label, p: number, p2: number, scale: number, group: string, order: number)
	local color9 = Clubs.color(p2)
	picture(label, "arm", scale, group, order, p .. "." .. p2, function()
		return CrestArt.armPixels(p, color9, scale, pictureTick)
	end)
end

local v11 = nil
local v12 = false
local function lockContent()
	if not v12 then
		v12 = true
		local image = CrestArt.newImage(CrestArt.LOCK_W, CrestArt.LOCK_H)

		if image then
			if pcall(function()
				image:WritePixelsBuffer(Vector2.zero, image.Size, CrestArt.lockPixels())
			end) then
				v11 = image
			else
				image:Destroy()
			end
		end
	end

	if v11 then
		return (Content.fromObject(v11))
	end

	return nil
end

function Editor.attach(data)
	local window = data.window
	local v13 = data.clubPage
	local pages = data.pages
	local header = data.header
	local v14 = child(v13, "Roster", "Fill")
	v13 = pages:FindFirstChild("Look")

	if not (v14 and v13 and child(v14, "Kits")) then
		return function() end
	end

	local result2

	if result then
		local success
		success, result2 = pcall(result.new, data)

		if not success then
			result2 = nil
		end
	else
		result2 = nil
	end

	local v15

	if v then
		local success, result3 = pcall(v.attach, data, {
			kit = kitPicture,
			crest = crestPicture,
			arm = armPicture,
			free = freeGroup
		})
		v15 = if success then result3 else nil

		if not success then
			warn("[ClubKits] club bank screens: " .. tostring(result3))
		end
	else
		v15 = nil
	end

	local function club() -- 4 equivalent calls inferred from this helper
		local state = data.state()
		return state and state.club
	end

	local function lookNow() -- 16 equivalent calls inferred from this helper
		local v16 = club() -- inferred equivalent call
		return v16 and v16.look
	end

	local function owned(p: string): boolean -- 16 equivalent calls inferred from this helper
		if ClubKits.isFree(p) then
			return true
		end

		local v16 = lookNow() -- inferred equivalent call
		return v16 ~= nil and type(v16.own) == "table" and table.find(v16.own, p) ~= nil
	end

	local function priceOf(p: number) -- 4 equivalent calls inferred from this helper
		local v16 = lookNow() -- inferred equivalent call

		if v16 then
			if type(v16.prices) == "table" then
				v16 = v16.prices[p]
			else
				v16 = false
			end
		end

		if type(v16) == "number" then
			return v16
		end

		return ClubKits.TIER_PRICE[p] or 0
	end

	local function lockedTier(items)
		for _, item in items do
			if not owned(item) then -- inferred equivalent call
				return ClubKits.tierOf(item)
			end
		end

		return nil
	end

	local function lockedItem(items) -- 2 equivalent calls inferred from this helper
		for _, item in items do
			if not owned(item) then -- inferred equivalent call
				return item
			end
		end

		return nil
	end

	local function clubColor(p) -- 3 equivalent calls inferred from this helper
		return if Clubs.validColor(p.color) then p.color else 1
	end

	local function makeRows(parent, p: number, fn2)
		local v16 = child(parent, "Template")
		local clones = {}

		if not v16 then
			return clones
		end

		for i = 1, p do
			local clone = v16:Clone()
			clone.Name = "Item" .. i
			clone.LayoutOrder = i
			window:adopt(clone, v16)
			clone.Visible = true
			clone.Parent = parent
			data.bind(clone, function()
				fn2(i)
			end)
			local card = clone:FindFirstChild("Card") or clone:FindFirstChild("Rim")
			local scale = clone:FindFirstChild("Scale")

			if card and scale then
				scale.Parent = card
			end

			clones[i] = clone
		end

		v16:Destroy()
		return clones
	end

	local function pickChip(p, flag3: boolean) -- 1 equivalent call inferred from this helper
		local v16 = child(p, "Chip")
		local v17 = if flag3 then color3 else color2
		tint(v16, "BackgroundColor3", v17)
	end

	local v16 = {}
	local function fitSwatches(instance, p: number)
		local v17 = instance and v16[instance]
		local uiGridLayout = v17 and instance:FindFirstChildOfClass("UIGridLayout")

		if not uiGridLayout then
			return
		end

		if not v17.base then
			local positions = {}

			for _, v18 in v17.below or {} do
				positions[v18] = v18.Position
			end

			v17.base = {
				cell = uiGridLayout.CellSize,
				pad = uiGridLayout.CellPadding,
				size = instance.Size,
				below = positions
			}
		end

		local base = v17.base
		local v18 = base.cell.X.Scale
		local scale = base.cell.Y.Scale
		local scale2 = base.pad.X.Scale
		local scale3 = base.pad.Y.Scale
		local scale4 = base.size.Y.Scale
		local v19 = (Clubs.BASE_COLORS or 12) < p
		local v20

		if v19 and v17.perRow then
			v20 = v17.perRow
		else
			v20 = math.max(1, (math.floor((1 + scale2) / (v18 + scale2) + 1e-6)))
		end

		local rows = not v19 and 0 or math.ceil(p / v20)

		if v17.rows == rows then
			return
		end

		v17.rows = rows
		local cell = base.cell
		local pad = base.pad
		local size = base.size
		uiGridLayout.CellSize = cell
		uiGridLayout.CellPadding = pad
		instance.Size = size

		for k, position in base.below do
			k.Position = position
		end

		if not v19 then
			return
		end

		if v17.perRow then
			local v21 = (1 - (v20 - 1) * scale2) / v20
			scale *= v21 / v18
			v18 = v21
		end

		local v21 = scale * scale4
		local v22 = math.min(scale3 * scale4, v21 * 0.2)
		local v23 = math.max(scale4, rows * v21 + (rows - 1) * v22)

		for k, v24 in base.below do
			k.Position = v24 + UDim2.fromScale(0, v23 - scale4)
		end

		uiGridLayout.CellSize = UDim2.new(v18, 0, v21 / v23, 0)
		uiGridLayout.CellPadding = UDim2.new(scale2, 0, v22 / v23, 0)
		instance.Size = UDim2.new(base.size.X.Scale, base.size.X.Offset, v23, base.size.Y.Offset)
	end

	local v17 = {}
	local function paintSwatches(rows, p: number)
		local v18 = tonumber(p) or 0
		v17[rows] = v18

		local pickable = Clubs.pickable()

		for k, item in rows do
			item.Visible = k <= pickable or k == v18
		end

		local item = rows[1]
		local parent = item and item.Parent

		if pickable < v18 then
			pickable += 1
		end

		fitSwatches(parent, pickable)

		for k, item2 in rows do
			local v19 = child(item2, "Rim", "Fill")

			if v19 then
				v19.BackgroundColor3 = Clubs.color(k)
			end

			local v20 = child(item2, "Rim")
			local v21 = if k == p then color3 else color2
			tint(v20, "BackgroundColor3", v21)
		end
	end

	local function paintTile(row, value: string, flag3: boolean, p: number, flag4: boolean)
		local v18 = child(row, "Card")
		setText(child(v18, "Name"), string.upper(value)) -- inferred equivalent call
		local v19 = if flag3 then color3 else color2
		tint(v18, "BackgroundColor3", v19)
		local visible = not flag4
		show(child(v18, "Head", "Dim"), visible) -- inferred equivalent call
		show(child(v18, "Head", "Lock"), visible) -- inferred equivalent call
		show(child(v18, "Price"), visible) -- inferred equivalent call

		if visible then
			setText( -- inferred equivalent call
				child(v18, "Price", "Amount"),
				tostring((math.floor(priceOf(p)))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") -- inferred equivalent call
			)
		end

		show(child(v18, "Owned"), flag4 and p > 0) -- inferred equivalent call
	end

	local function paintOption(p, text: string, flag3: boolean, visible: boolean, backgroundColor: Color3)
		local v18 = child(p, "Card")
		local v19 = if flag3 then color3 else color2
		tint(v18, "BackgroundColor3", v19)
		setText(child(v18, "Label"), text) -- inferred equivalent call
		show(child(v18, "Lock"), visible) -- inferred equivalent call
		local v20 = child(v18, "Chip", "Color")

		if v20 then
			v20.BackgroundColor3 = backgroundColor
		end
	end

	local function paintPrice(row, p: number?) -- 1 equivalent call inferred from this helper
		local v18 = child(row, "Price")
		show(v18, p ~= nil) -- inferred equivalent call

		if p then
			setText( -- inferred equivalent call
				child(v18, "Amount"),
				tostring((math.floor(priceOf(p)))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") -- inferred equivalent call
			)
		end
	end

	local function paintBar(p, text: string, visible: boolean) -- 13 equivalent calls inferred from this helper
		local v18 = child(p, "Save")
		local v19 = child(p, "Status")

		if visible then
			setText(child(v18, "Content", "Label"), text) -- inferred equivalent call
		else
			setText(child(v19, "Label"), text) -- inferred equivalent call
		end

		show(v18, visible) -- inferred equivalent call
		show(v19, not visible) -- inferred equivalent call
	end

	local v18 = {}
	local function capSize(parent, textSize: number?)
		local cap = parent:FindFirstChild("Cap")

		if textSize == nil then
			if cap then
				cap:Destroy()
			end
		else
			parent.TextSize = textSize

			if not (cap and cap:IsA("UITextSizeConstraint")) then
				cap = Instance.new("UITextSizeConstraint")
				cap.Name = "Cap"
				cap.MinTextSize = 1
				cap.Parent = parent
			end

			cap.MaxTextSize = math.max(1, textSize)
		end
	end
	local function barPrice(p, p2: number?)
		local parent = child(p, "Save", "Content")
		local label = child(parent, "Label")

		if not (parent and label and label:IsA("TextLabel")) then
			return
		end

		if label:GetAttribute("BarW") == nil then
			label:SetAttribute("BarW", label.Size.X.Scale)
		end

		local priceCoin = parent:FindFirstChild("PriceCoin")
		local priceAmount = parent:FindFirstChild("PriceAmount")
		local image = child(p, "Bank", "Coin")
		local function fit(flag3: boolean?)
			local priceCoin2 = parent:FindFirstChild("PriceCoin")
			local priceAmount2 = parent:FindFirstChild("PriceAmount")

			if not (priceCoin2 and priceCoin2:IsA("GuiObject") and priceAmount2 and priceAmount2:IsA("TextLabel") and (flag3 or priceAmount2.Visible)) then
				return
			end

			local absoluteSize = parent.AbsoluteSize
			local v19 = absoluteSize.Y * label.Size.Y.Scale
			local udim = UDim2.fromScale(1, label.Size.Y.Scale * 1.1)

			if priceCoin2.Size ~= udim then
				priceCoin2.Size = udim
			end

			local textSize2 = math.clamp(math.floor(v19 / 1.2), 1, 100)
			capSize(priceAmount2, textSize2)
			capSize(label, textSize2)

			local uiListLayout = parent:FindFirstChildOfClass("UIListLayout")
			local v20 = not uiListLayout and 0
				or uiListLayout.Padding.Scale * absoluteSize.X + uiListLayout.Padding.Offset
			local v21 = v19 * 1.1
			local v22 = 3

			for _, guiObject in parent:GetChildren() do
				if not (guiObject:IsA("GuiObject") and guiObject.Visible and guiObject ~= label and guiObject ~= priceAmount2) then
					continue
				end

				if guiObject == priceCoin2 then
					continue
				end

				v21 += guiObject.AbsoluteSize.X
				v22 += 1
			end

			local v23 = v21 + (v22 - 1) * v20
			local v24 = absoluteSize.X * 0.88 - v23
			local function shrink(): boolean
				local v25 = label.TextBounds.X + priceAmount2.TextBounds.X

				if not (v24 < v25 and v25 > 0 and v24 > 0) then
					return false
				end

				local textSize = priceAmount2.TextSize
				local textSize3 = math.clamp(math.min(math.floor(textSize * v24 / v25), textSize - 1), 1, 100)
				capSize(priceAmount2, textSize3)
				capSize(label, textSize3)
				return true
			end

			shrink()

			local v25 = {}
			v18[parent] = v25
			task.spawn(function()
				for _ = 1, 4 do
					local RunService = game:GetService("RunService")
					RunService.Heartbeat:Wait()

					if v18[parent] ~= v25 or not shrink() then
						break
					end
				end

				if v18[parent] == v25 then
					v18[parent] = nil
				end
			end)
		end

		if p2 and not (priceCoin and priceAmount) and image and image:IsA("ImageLabel") then
			priceCoin = image:Clone()
			priceAmount = label:Clone()

			if data.window and data.window.adopt then
				data.window:adopt(priceCoin, image)
				data.window:adopt(priceAmount, label)
			end

			priceCoin.Name = "PriceCoin"
			priceCoin.Visible = false
			priceCoin.AnchorPoint = Vector2.zero
			priceCoin.Position = UDim2.new()
			priceCoin.Size = UDim2.fromScale(1, label.Size.Y.Scale * 1.1)
			priceCoin.LayoutOrder = label.LayoutOrder + 1
			local uiAspectRatioConstraint = priceCoin:FindFirstChildOfClass("UIAspectRatioConstraint")
				or Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
			uiAspectRatioConstraint.Parent = priceCoin
			priceAmount.Name = "PriceAmount"
			priceAmount.Visible = false
			priceAmount.LayoutOrder = label.LayoutOrder + 2
			priceAmount.TextScaled = false
			priceAmount.AutomaticSize = Enum.AutomaticSize.X
			priceAmount.Size = UDim2.fromScale(0, label.Size.Y.Scale)
			priceCoin.Parent = parent
			priceAmount.Parent = parent

			parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				fit()
			end)
		end

		local v19

		if p2 == nil or priceCoin == nil then
			v19 = false
		else
			v19 = priceAmount ~= nil
		end

		if v19 then
			setText(priceAmount, comma(p2)) -- inferred equivalent call
			label.TextScaled = false
			label.AutomaticSize = Enum.AutomaticSize.X
			label.Size = UDim2.fromScale(0, label.Size.Y.Scale)
		elseif label.AutomaticSize ~= Enum.AutomaticSize.None then
			local cap = label:FindFirstChild("Cap")

			if cap then
				cap:Destroy()
			end

			label.AutomaticSize = Enum.AutomaticSize.None
			label.TextScaled = true
			label.Size = UDim2.fromScale(tonumber(label:GetAttribute("BarW")) or 0.9, label.Size.Y.Scale)
		end

		show(priceCoin, v19) -- inferred equivalent call
		show(priceAmount, v19) -- inferred equivalent call

		if v19 then
			fit(true)
		end
	end
	local function barReady(p) -- 3 equivalent calls inferred from this helper
		local v19 = child(p, "Save")
		return v19 ~= nil and v19.Visible
	end

	local v19 = {}
	local function paintUnlockNow(guiObject, p: string?)
		local v20, v21, image2

		if p and v15 and type(v15.quickUnlock) == "function" then
			v20, v21, image2 = v15.quickUnlock(p, guiObject)
		end

		show(guiObject, v20 ~= nil and v21 ~= nil) -- inferred equivalent call

		if guiObject and v20 and v21 then
			local label = child(guiObject, "Content", "Label")
			setText(label, v20) -- inferred equivalent call
			local image = child(guiObject, "Content", "Icon")

			if image and image:IsA("ImageLabel") and label and label:IsA("TextLabel") then
				if label:GetAttribute("FullW") == nil then
					label:SetAttribute("FullW", label.Size.X.Scale)
				end

				local fullW = tonumber(label:GetAttribute("FullW")) or 0.9

				if image2 then
					image.Image = image2
					image.ImageColor3 = label.TextColor3

					local uiAspectRatioConstraint = image:FindFirstChildOfClass("UIAspectRatioConstraint")

					if uiAspectRatioConstraint then
						uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
					end

					image.Size = UDim2.fromScale(0.12, label.Size.Y.Scale)
				end

				show(image, image2 ~= nil) -- inferred equivalent call

				if image2 then
					fullW -= 0.06
				end

				label.Size = UDim2.new(fullW, 0, label.Size.Y.Scale, 0)
			end

			v19[guiObject] = v21
		end
	end
	local function bindUnlockNow(button)
		if button and button:IsA("GuiButton") then
			data.bind(button, function()
				local v20 = v19[button]

				if v20 and button.Visible then
					v20()
				end
			end)
		end
	end

	local function paintLockLine(guiObject, p: number?)
		show(guiObject, p ~= nil) -- inferred equivalent call

		if p then
			if v and v.pair then
				v.pair(child(guiObject, "Coin"), child(guiObject, "Text"))
			end

			setText( -- inferred equivalent call
				child(guiObject, "Text"),
				tostring((math.floor(priceOf(p)))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") -- inferred equivalent call
			)
		end
	end

	local v20 = child(v14, "Crest")
	local v21 = child(v14, "KitsTab")
	local v22 = child(v14, "MembersHeading")
	local v23 = child(v22, "Tab")
	local members = child(v14, "Members")
	local kits = child(v14, "Kits")
	local v24 = child(v14, "BankTab")
	local bank = child(v14, "Bank")
	local v25 = child(kits, "Side")
	local v26 = child(v14, "Edit")
	local v27 = {}

	for _, v28 in { "Team", "Info", "Record" } do
		local guiObject = child(v14, v28)

		if guiObject and guiObject:IsA("GuiObject") then
			v27[guiObject] = { p = guiObject.Position, s = guiObject.Size }
		end
	end

	local v28

	if v22 then
		v28 = v22.BackgroundColor3
	else
		v28 = color2
	end

	local v29 = child(v22, "Label")
	local v30

	if v29 then
		v30 = v29.TextColor3
	else
		v30 = color
	end

	local v31 = { KitsTab = color3, BankTab = color4 }

	local v32 = {}
	local instance = "members"

	for _, guiObject in { v22, v21, v24, members, kits, bank } do
		if guiObject and guiObject:IsA("GuiObject") then
			v32[guiObject] = {
				p = guiObject.Position,
				s = guiObject.Size,
				a = guiObject.AnchorPoint
			}
		end
	end

	local v36 = { members, kits, bank }
	local v37 = ""
	local function layTabs(flag3: boolean, flag4: boolean)
		local v38 = tostring(flag3) .. tostring(flag4)

		if v38 == v37 then
			return
		end

		v37 = v38
		local v39 = { v22 }

		if flag3 then
			table.insert(v39, v21)
		end

		if flag4 then
			table.insert(v39, v24)
		end

		local v40 = child(v14, "Open")
		local v41

		if #v39 > 1 and members ~= nil then
			v41 = v40 ~= nil
		else
			v41 = false
		end

		local v42, v43, v44, v45, v46

		if v41 then
			local v47 = v32[members]
			local p = v47.p
			local s = v47.s
			local a = v47.a
			local position = v40.Position
			local size = v40.Size
			local anchorPoint = v40.AnchorPoint
			local v48 = v32[v22]
			v42 = p.X.Scale - a.X * s.X.Scale
			v43 = s.X.Scale
			v44 = position.Y.Scale + (1 - anchorPoint.Y) * size.Y.Scale + 0.02
			v45 = not v48 and 0.063 or v48.s.Y.Scale
			v46 = v44 + 0.115 + 0.009
		else
			v42 = 0
			v43 = 0
			v44 = 0
			v45 = 0
			v46 = 0
		end

		for k, v47 in v32 do
			local index = table.find(v39, k)

			if v41 and index then
				k.AnchorPoint = Vector2.zero

				if index == 1 then
					k.Position = UDim2.fromScale(v42, v44 + 0.115 - v45)
					k.Size = UDim2.fromScale(v43 - (#v39 - 1) * 0.15200000000000002, v45)
				else
					k.Position = UDim2.fromScale(v42 + v43 - (#v39 - index + 1) * 0.14 - (#v39 - index) * 0.012, v44)
					k.Size = UDim2.fromScale(0.14, 0.115)
				end
			elseif v41 and table.find(v36, k) then
				local p = v47.p
				local s = v47.s
				local v48 = math.max(0, v46 - (p.Y.Scale - v47.a.Y * s.Y.Scale))
				local v49 = math.max(0.1, s.Y.Scale - v48)
				local v50

				if k == members then
					v50 = s.X.Scale * v49 / s.Y.Scale
				else
					v50 = s.X.Scale
				end

				k.AnchorPoint = v47.a
				k.Position = UDim2.new(
					p.X.Scale + (0.5 - v47.a.X) * (s.X.Scale - v50),
					p.X.Offset,
					p.Y.Scale + (1 - v47.a.Y) * v48,
					p.Y.Offset
				)
				k.Size = UDim2.new(v50, s.X.Offset, v49, s.Y.Offset)
			else
				local a = v47.a
				local position = v47.p
				local s = v47.s
				k.AnchorPoint = a
				k.Position = position
				k.Size = s
			end
		end
	end

	local sleeves = child(kits, "Stage", "View")
	local v38

	if sleeves and sleeves:IsA("ViewportFrame") then
		v38 = KitStage.new(sleeves, 1)
	else
		v38 = nil
	end

	local guiObject = child(v14, "Cards")
	local parent2 = child(v14, "Nav")
	local v40 = child(parent2, "Title", "Label")
	local v41

	if v2 and guiObject and parent2 then
		local success, result3 = pcall(v2.new, guiObject, parent2)
		v41 = if success then result3 else nil

		if not success then
			warn("[ClubKits] club page cards: " .. tostring(result3))
		end
	else
		v41 = nil
	end

	local v42 = { members = "Members", kits = "Kits", bank = "Bank" }
	local v43 = { members = members, kits = kits, bank = bank }

	local v44 = false

	sleeves = child(parent2, "Back")
	local slots

	if v41 and v15 and v15.openSlots and sleeves and sleeves:IsA("GuiButton") then
		slots = sleeves:Clone()
		slots.Name = "Slots"
		slots.Visible = false
		slots.AnchorPoint = Vector2.new(1, 0)
		slots.Position = UDim2.new(
			1 - sleeves.Size.X.Scale - 0.012,
			0,
			sleeves.Position.Y.Scale,
			sleeves.Position.Y.Offset
		)
		slots.Size = UDim2.new(0.36, 0, sleeves.Size.Y.Scale, sleeves.Size.Y.Offset)
		local guiObject2 = child(slots, "Fill")

		if guiObject2 and guiObject2:IsA("GuiObject") then
			guiObject2.BackgroundColor3 = color3

			local v45 = guiObject2.Position.X.Scale * sleeves.Size.X.Scale / slots.Size.X.Scale
			guiObject2.Position = UDim2.new(
				v45,
				guiObject2.Position.X.Offset,
				guiObject2.Position.Y.Scale,
				guiObject2.Position.Y.Offset
			)
			guiObject2.Size = UDim2.new(
				1 - 2 * v45,
				guiObject2.Size.X.Offset,
				guiObject2.Size.Y.Scale,
				guiObject2.Size.Y.Offset
			)
		end

		guiObject2 = child(slots, "Fill", "Label")
		setText(guiObject2, "+5 MEMBER SLOTS") -- inferred equivalent call
		slots.Parent = parent2
		data.bind(slots, function()
			v15.openSlots()
		end)
	else
		slots = nil
	end

	local v45 = v41 and "home" or instance

	local function layUnderNav(state)
		local v46 = v32[state]

		if not (v46 and parent2) then
			return
		end

		local p = v46.p
		local s = v46.s
		local a = v46.a
		local v47 = parent2.Position.Y.Scale + parent2.Size.Y.Scale + 0.018
		local v48 = math.max(0.1, p.Y.Scale - a.Y * s.Y.Scale + s.Y.Scale - v47)
		local v49

		if state == members then
			v49 = math.min(parent2.Size.X.Scale, s.X.Scale * v48 / s.Y.Scale)
		else
			v49 = s.X.Scale
		end

		local udim = UDim2.fromScale(p.X.Scale - a.X * s.X.Scale + (s.X.Scale - v49) / 2, v47)
		local udim2 = UDim2.fromScale(v49, v48)

		if state.AnchorPoint ~= Vector2.zero then
			state.AnchorPoint = Vector2.zero
		end

		if state.Position ~= udim then
			state.Position = udim
		end

		if state.Size ~= udim2 then
			state.Size = udim2
		end
	end
	local function gamepad(): boolean -- 2 equivalent calls inferred from this helper
		return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
	end

	local function toCards() -- 1 equivalent call inferred from this helper
		local v46 = v42[v45]
		v45 = "home"
		data.render()
		local guiObject2 = v46 and child(guiObject, v46 .. "Card")

		if guiObject2 and guiObject2:IsA("GuiObject") and guiObject2.Visible and gamepad() then -- inferred equivalent call
			GuiService.SelectedObject = guiObject2
		end
	end

	if v41 then
		for k, v46 in v42 do
			data.bind(child(guiObject, v46 .. "Card"), function()
				v45 = k
				data.render()
				local guiObject2 = child(parent2, "Back")

				if guiObject2 and guiObject2:IsA("GuiObject") and gamepad() then -- inferred equivalent call
					GuiService.SelectedObject = guiObject2
				end
			end)
		end

		local parent = guiObject.Parent
		local uiListLayout = guiObject:FindFirstChildOfClass("UIListLayout")

		if uiListLayout then
			uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		end

		local v46 = nil
		local function fitGrow()
			if not (parent and parent:IsA("GuiObject") and guiObject:IsA("GuiObject")) then
				return
			end

			local x = guiObject.AbsoluteSize.X

			if x <= 0 or parent.AbsoluteSize.X <= 0 then
				return
			end

			local v47 = math.max(
				0,
				(math.min(
					guiObject.AbsolutePosition.X - parent.AbsolutePosition.X,
					parent.AbsolutePosition.X + parent.AbsoluteSize.X - (guiObject.AbsolutePosition.X + x)
				))
			)
			local v49

			if uiListLayout then
				v49 = v47 / x
			else
				v49 = v47 / 2 / x
			end

			local v50 = math.floor((1 + v49) * 10000) / 10000

			if v50 == v46 then
				return
			end

			v46 = v50

			for _, v51 in v42 do
				local v52 = child(guiObject, v51 .. "Card")

				if v52 then
					v52:SetAttribute("ClubTileGrow", v50)
				end
			end
		end
		guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitGrow)
		fitGrow()

		data.bind(child(parent2, "Back"), toCards)

		if type(data.onBack) == "function" then
			data.onBack(function(): boolean
				if not v44 or v45 == "home" or data.page() ~= "Club" then
					return false
				end

				toCards() -- inferred equivalent call
				return true
			end)
		end
	end

	local v46 = { "Home", "Arm" }

	local v47 = {}

	for _, v48 in v46 do
		local guiObject2 = child(v25, v48)

		if guiObject2 and guiObject2:IsA("GuiObject") then
			v47[v48] = { p = guiObject2.Position, s = guiObject2.Size }
		end
	end

	local v48 = nil
	local function spreadRows(flag3: boolean)
		if flag3 == v48 then
			return
		end

		v48 = flag3
		local home = v47.Home
		local guiObject2 = child(v25, "EditKit")

		if not (home and v47.Arm and guiObject2 and guiObject2:IsA("GuiObject")) then
			return
		end

		local v49 = home.s.Y.Scale * 1.2
		local v50 = guiObject2.Position.Y.Scale - guiObject2.AnchorPoint.Y * guiObject2.Size.Y.Scale
		local v51

		if flag3 then
			v51 = v50 + guiObject2.Size.Y.Scale
		else
			v51 = v50 - 0.06
		end

		local v52 = math.max(0, (v51 - (#v46 * v49 + (#v46 - 1) * 0.06)) / 2)

		for k, v53 in v46 do
			local v54 = child(v25, v53)
			local v55 = v47[v53]

			if not (v54 and v55) then
				continue
			end

			v54.Position = UDim2.new(v55.p.X.Scale, v55.p.X.Offset, v52 + (k - 1) * (v49 + 0.06), 0)
			v54.Size = UDim2.new(v55.s.X.Scale, v55.s.X.Offset, v49, 0)
		end
	end

	local function shiftForCrest(flag3: boolean)
		local v49 = not v20 and 0 or v20.Position.X.Scale
		local v50 = not v20 and 0 or v49 + v20.Size.X.Scale + 0.012
		local v51 = not v26 and 1 or v26.Position.X.Scale - 0.01

		for k, v52 in v27 do
			local position = v52.p
			local size = v52.s

			if flag3 and v20 then
				local v55 = position.X.Scale - v49 + v50
				local v56

				if k.Name == "Team" then
					v56 = math.min(size.X.Scale, v51 - v55)
				else
					v56 = math.max(0.1, size.X.Scale - (v55 - position.X.Scale))
				end

				position = UDim2.new(v55, position.X.Offset, position.Y.Scale, position.Y.Offset)
				size = UDim2.new(v56, size.X.Offset, size.Y.Scale, size.Y.Offset)
			end

			if k.Position ~= position then
				k.Position = position
			end

			if k.Size ~= size then
				k.Size = size
			end
		end
	end

	data.bind(v23, function()
		v45 = "members"
		data.render()
	end)
	data.bind(v21, function()
		v45 = "kits"
		data.render()
	end)
	data.bind(v24, function()
		v45 = "bank"
		data.render()
	end)
	local RunService = game:GetService("RunService")

	if RunService:IsStudio() then
		fn = function(p: string)
			v45 = p
			data.render()
		end
	end

	local function bankLine(p, _) -- 2 equivalent calls inferred from this helper
		show(child(p, "Bank"), false) -- inferred equivalent call
	end

	local v49 = child(header, "EditTabs")
	local v50 = "kit"
	local v51 = nil
	local v52 = "home"
	local v53 = "s"
	local v54 = "c1"

	local v55 = { kit = child(v13, "Kit"), crest = child(v13, "Crest"), arm = child(v13, "Arm") }

	local function startWork()
		local v56 = lookNow() -- inferred equivalent call

		if not v56 then
			v51 = nil
			return
		end

		local v57 = {
			home = copyKit(v56.home), -- inferred equivalent call
			crest = copyCrest(v56.crest), -- inferred equivalent call
			arm = v56.arm,
			gk = 0,
			gkAuto = 0,
			gg = 0
		}
		local v58

		if type(v56.gk) == "table" then
			v58 = v56.gk
		else
			v58 = ClubKits.keeperStart(v56.home)
		end

		v57.gk = copyKit(v58) -- inferred equivalent call
		v57.gkAuto = type(v56.gk) ~= "table"
		v57.gg = v56.gg
		v51 = v57

		v52 = "home"
		v53 = "s"
		v54 = "c1"
	end

	local function openLook(p: string)
		if not (lookNow() and data.amOwner()) then -- inferred equivalent call
			return
		end

		if data.page() ~= "Look" then
			startWork()
		end

		v50 = p
		data.goTo("Look")
	end

	local name = { Name = "name", Kit = "kit", Crest = "crest", Arm = "arm" }
	local v56 = false

	for k, v57 in name do
		data.bind(child(v49, k), function()
			if v57 == "name" then
				if data.page() ~= "Create" or not data.editing() then
					data.startEdit()
				end
			elseif data.page() == "Look" then
				v50 = v57
				data.render()
			else
				local v58 = v57

				if lookNow() then -- inferred equivalent call
					if not data.amOwner() then
						return
					end

					if data.page() ~= "Look" then
						startWork()
					end

					v50 = v58
					data.goTo("Look")
				end
			end
		end)
	end

	data.bind(child(v25, "EditKit"), function()
		if lookNow() then -- inferred equivalent call
			if not data.amOwner() then
				return
			end

			if data.page() ~= "Look" then
				startWork()
			end

			v50 = "kit"
			data.goTo("Look")
		end
	end)
	data.bind(child(v25, "EditCrest"), function()
		if lookNow() then -- inferred equivalent call
			if not data.amOwner() then
				return
			end

			if data.page() ~= "Look" then
				startWork()
			end

			v50 = "crest"
			data.goTo("Look")
		end
	end)

	if v15 then
		function v15.onEdit(p: string)
			if data.isOpen() and lookNow() then -- inferred equivalent call
				if not data.amOwner() then
					return
				end

				if data.page() ~= "Look" then
					startWork()
				end

				v50 = p
				data.goTo("Look")
			end
		end
	end

	instance = v55.kit
	local parent = child(instance, "Stage", "Fill")
	local parent3 = child(instance, "Picks", "Fill")
	local parent4 = child(instance, "Side", "Fill")

	local v60 = parent3 and parent3:FindFirstChild("Bank")

	instance = child(parent4, "Bank")

	if not v60 and parent3 and instance and instance:IsA("GuiObject") then
		v60 = instance:Clone()
		v60.AnchorPoint = Vector2.new(1, 0.5)
		v60.Position = UDim2.fromScale(0.97, 0.067)
		v60.Size = UDim2.fromScale(0.3, 0.054)
		v60.Visible = false
		v60.Parent = parent3

		if v and v.pair then
			v.pair(child(v60, "Coin"), child(v60, "Amount"))
		end
	end

	local v61

	if v60 and v and v.plusAfter then
		v61 = v.plusAfter(v60, function()
			if v15 then
				v15.openBank()
			end
		end)
	else
		v61 = nil
	end

	instance = child(parent, "View")
	local v62

	if instance and instance:IsA("ViewportFrame") then
		v62 = KitStage.new(instance, 1)
	else
		v62 = nil
	end

	local function fn2() end
	local function kitNow() -- 6 equivalent calls inferred from this helper
		return v51[v52]
	end

	local function keeperOffered(p): boolean -- 2 equivalent calls inferred from this helper
		return p ~= nil and p.keeper == true
	end

	local function autoColour() -- 3 equivalent calls inferred from this helper
		return MannequinRig.keeperKit(ClubKits.rgb(v51.home, "s"))
	end

	local function gloveColour() -- 2 equivalent calls inferred from this helper
		if v51.gg then
			return (Clubs.color(v51.gg))
		end

		return MannequinRig.PRESETS.Keeper.Glove
	end

	local function keeperChangedNow(p): boolean
		local gk

		if type(p.gk) == "table" then
			gk = p.gk
		end

		return v51.gkAuto ~= (gk == nil) or not (v51.gkAuto or sameKit(v51.gk, gk)) or v51.gg ~= p.gg
	end

	local guiObject2 = child(parent, "Title")

	local clones = {}
	local keeperSwitch

	if guiObject2 and guiObject2:IsA("GuiObject") then
		keeperSwitch = Instance.new("Frame")
		keeperSwitch.Name = "KeeperSwitch"
		keeperSwitch.BackgroundTransparency = 1
		keeperSwitch.Position = UDim2.new(0, 0, guiObject2.Position.Y.Scale, guiObject2.Position.Y.Offset)
		keeperSwitch.Size = UDim2.new(1, 0, guiObject2.Size.Y.Scale, guiObject2.Size.Y.Offset)
		keeperSwitch.ZIndex = guiObject2.ZIndex
		keeperSwitch.Visible = false

		for k, v63 in {
			{ "home", "OUTFIELD" },
			{ "gk", "GOALKEEPER" }
		} do
			local clone = guiObject2:Clone()
			clone.Name = v63[1] == "home" and "Outfield" or "Goalkeeper"
			clone.AnchorPoint = Vector2.zero
			clone.Position = UDim2.fromScale((k - 1) * 0.518, 0)
			clone.Size = UDim2.fromScale(0.482, 1)
			clone.Visible = true
			local hit = child(clone, "Label")
			setText(hit, v63[2]) -- inferred equivalent call
			hit = Instance.new("TextButton")
			hit.Name = "Hit"
			hit.BackgroundTransparency = 1
			hit.Text = ""
			hit.Size = UDim2.fromScale(1, 1)
			hit.ZIndex = clone.ZIndex + 2
			hit.Parent = clone
			clone.Parent = keeperSwitch
			clones[v63[1]] = clone
			data.bind(hit, function()
				if v51 and v52 ~= v63[1] then
					v52 = v63[1]

					if v52 == "home" and v53 == "g" then
						v53 = "s"
					end

					fn2()
				end
			end)
		end

		keeperSwitch.Parent = parent
	else
		keeperSwitch = nil
	end

	local count = #ClubKits.PATTERNS
	local count2 = #ClubKits.DROPS

	local WON_KITS = ClubKits.WON_KITS or ClubKits.CHAMPIONS or {}

	local v63 = count + count2 + #WON_KITS + 1
	local rows = makeRows(child(parent3, "Grid"), v63, function(p: number)
		if v51 then
			if p == v63 then
				v51.gkAuto = true
			else
				local v64 = kitNow() -- inferred equivalent call
				local n

				if count + count2 < p then
					n = WON_KITS[p - count - count2].n
				elseif count < p then
					n = ClubKits.DROPS[p - count].n
				else
					n = ClubKits.PATTERNS[p].n
				end

				v64.p = n

				if v52 == "gk" then
					v51.gkAuto = false
				end
			end

			fn2()
		end
	end)

	if rows[v63] then
		rows[v63].LayoutOrder = 0
		rows[v63].Visible = false
	end

	local scrollingFrame = child(parent3, "Grid")
	local uiGridLayout = scrollingFrame and scrollingFrame:FindFirstChildOfClass("UIGridLayout")
	local content = data.content or data.frame

	if uiGridLayout and content and scrollingFrame:IsA("ScrollingFrame") then
		local function fit()
			local y = content.AbsoluteSize.Y
			local v64 = y > 0 and y < 400 and 4 or 6
			local v65 = v64 == 4 and 0.02 or 0.0156
			local v66 = (1 - v65 * (v64 - 1)) / v64 - 0.0004
			local v67 = (scrollingFrame.AbsoluteSize.X - (v64 ~= 4 and 0 or scrollingFrame.ScrollBarThickness)) * v66
			local udim = UDim2.new(v66, 0, 0, (math.max(1, (math.floor(v67 / 0.816 + 0.5)))))

			if uiGridLayout.CellSize ~= udim then
				uiGridLayout.CellSize = udim
				uiGridLayout.CellPadding = UDim2.new(v65, 0, 0, uiGridLayout.CellPadding.Y.Offset)
			end
		end
		scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		content:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
	end

	instance = child(parent4, "Slots")
	local sleevesRow

	if parent4 and instance and instance:IsA("GuiObject") and child(instance, "Template") then
		sleevesRow = Instance.new("Frame")
		sleevesRow.Name = "SleevesRow"
		sleevesRow.BackgroundTransparency = 1
		sleevesRow.Position = UDim2.fromScale(instance.Position.X.Scale, v6.top)
		sleevesRow.Size = UDim2.fromScale(instance.Size.X.Scale, v6.height)
		sleevesRow.ZIndex = instance.ZIndex
		sleevesRow.Visible = false
		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.AnchorPoint = Vector2.new(0, 0.5)
		title.Position = UDim2.fromScale(0, 0.5)
		title.Size = UDim2.fromScale(v6.title - 0.02, 0.9)
		title.TextScaled = true
		title.TextWrapped = true
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = color2
		title.ZIndex = instance.ZIndex
		local label = child(parent4, "Heading", "Label")

		if label and label:IsA("TextLabel") then
			title.FontFace = label.FontFace
		end

		title.Text = "SLEEVE LENGTH"
		title.Parent = sleevesRow
		sleeves = instance:Clone()

		for _, button in sleeves:GetChildren() do
			if button:IsA("GuiButton") and button.Name ~= "Template" then
				button:Destroy()
			end
		end

		sleeves.Name = "Sleeves"
		sleeves.Position = UDim2.fromScale(v6.title, 0)
		sleeves.Size = UDim2.fromScale(1 - v6.title, 1)
		title = sleeves:FindFirstChildOfClass("UIGridLayout")

		if title then
			title.CellSize = UDim2.fromScale(0.485, 1)
			title.CellPadding = UDim2.fromScale(0.03, 0)
		end

		sleeves.Parent = sleevesRow
		sleevesRow.Parent = parent4
	else
		sleeves = nil
		sleevesRow = nil
	end

	local v64 = not sleeves and {} or makeRows(sleeves, 2, function(p: number)
		if v51 then
			local kitNow_2 = kitNow() -- inferred equivalent call
			kitNow_2.l = ClubKits.withStyle(kitNow(), ClubKits.LONG_SLEEVES, p == 2) -- inferred equivalent call

			if v52 == "gk" then
				v51.gkAuto = false
			end

			fn2()
		end
	end)

	for _, v65 in v64 do
		local label = child(v65, "Card", "Chip")
		show(label, false) -- inferred equivalent call
		label = child(v65, "Card", "Label")

		if not (label and label:IsA("TextLabel")) then
			continue
		end

		label.Position = UDim2.new(0.08, 0, label.Position.Y.Scale, label.Position.Y.Offset)
		label.Size = UDim2.new(0.66, 0, label.Size.Y.Scale, label.Size.Y.Offset)
		label.TextXAlignment = Enum.TextXAlignment.Center
	end

	instance = child(parent4, "Slots")
	sleeves = child(parent4, "Bank")
	local stylesRow, styles

	if parent4 and instance and instance:IsA("GuiObject") and child(instance, "Template") and sleeves then
		stylesRow = Instance.new("Frame")
		stylesRow.Name = "StylesRow"
		stylesRow.BackgroundTransparency = 1
		stylesRow.Position = UDim2.fromScale(instance.Position.X.Scale, v7.top)
		stylesRow.Size = UDim2.fromScale(instance.Size.X.Scale, v7.height)
		stylesRow.ZIndex = instance.ZIndex
		stylesRow.Visible = false
		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.AnchorPoint = Vector2.new(0, 0)
		title.Position = UDim2.fromScale(0, 0)
		title.Size = UDim2.fromScale(1, v7.title - 0.03)
		title.TextScaled = true
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = color2
		title.ZIndex = instance.ZIndex
		local label = child(parent4, "Heading", "Label")

		if label and label:IsA("TextLabel") then
			title.FontFace = label.FontFace
		end

		title.Text = "STYLE"
		title.Parent = stylesRow
		styles = instance:Clone()

		for _, button in styles:GetChildren() do
			if button:IsA("GuiButton") and button.Name ~= "Template" then
				button:Destroy()
			end
		end

		styles.Name = "Styles"
		styles.Position = UDim2.fromScale(0, v7.title)
		styles.Size = UDim2.fromScale(1, 1 - v7.title)
		title = styles:FindFirstChildOfClass("UIGridLayout")

		if title then
			title.CellSize = UDim2.fromScale(0.485, 0.47)
			title.CellPadding = UDim2.fromScale(0.03, 0.06)
		end

		title = child(styles, "Template", "Card")
		label = child(title, "Label")

		if title and label and label:IsA("TextLabel") then
			local parent5 = child(title, "Chip")
			show(parent5, false) -- inferred equivalent call
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5, 0.34)
			label.Size = UDim2.fromScale(0.88, 0.4)
			label.TextXAlignment = Enum.TextXAlignment.Center
			parent5 = label:Clone()
			parent5.Name = "State"
			parent5.Position = UDim2.fromScale(0.5, 0.73)
			parent5.Size = UDim2.fromScale(0.88, 0.3)
			parent5.Parent = title
			parent5 = sleeves:Clone()
			parent5.Name = "Price"
			parent5.AnchorPoint = Vector2.new(0.5, 0.5)
			parent5.Position = UDim2.fromScale(0.5, 0.73)
			parent5.Size = UDim2.fromScale(0.88, 0.3)
			parent5.Visible = false
			local guiObject3 = child(parent5, "Amount")

			if guiObject3 and guiObject3:IsA("TextLabel") then
				guiObject3.TextColor3 = color
				guiObject3.TextScaled = true
				guiObject3.FontFace = label.FontFace
				guiObject3.TextXAlignment = Enum.TextXAlignment.Center
			end

			guiObject3 = child(title, "Lock")

			if guiObject3 and guiObject3:IsA("GuiObject") then
				guiObject3.AnchorPoint = Vector2.new(1, 0.5)
				guiObject3.Size = UDim2.fromScale(1, 0.9)
				guiObject3.Visible = true
				guiObject3.Parent = parent5
			end

			parent5.Parent = title
		end

		styles.Parent = stylesRow
		stylesRow.Parent = parent4
	else
		stylesRow = nil
	end

	local v65 = not styles and {} or makeRows(styles, #v8, function(p: number)
		if v51 then
			local v66 = kitNow() -- inferred equivalent call
			local flag3 = v8[p].flag
			v66.l = ClubKits.withStyle(v66, flag3, not ClubKits.has(v66, flag3))

			if v52 == "gk" then
				v51.gkAuto = false
			end

			fn2()
		end
	end)

	for _, v66 in v65 do
		local v67 = child(v66, "Card", "Price")
		local v68 = child(v67, "Coin")
		local v69 = child(v67, "Amount")
		local v70 = child(v67, "Lock")

		if v and v.pair then
			v.pair(v68, v69)
		end

		if not (v68 and v70) then
			continue
		end

		local function besideCoin() -- 1 equivalent call inferred from this helper
			v70.Position = UDim2.new(v68.Position.X.Scale - 0.03, 0, 0.5, 0)
		end
		v68:GetPropertyChangedSignal("Position"):Connect(besideCoin)
		besideCoin() -- inferred equivalent call
	end

	local function paintStyle(p, p2, flag3: boolean)
		local v66 = child(p, "Card")
		local v69 = if flag3 then color3 else color2
		tint(v66, "BackgroundColor3", v69)
		setText(child(v66, "Label"), p2.name) -- inferred equivalent call
		local visible = not owned(p2.item) -- inferred equivalent call
		local v71 = child(v66, "State")
		show(v71, not visible) -- inferred equivalent call

		if v71 and not visible then
			setText(v71, flag3 and "ON" or "OFF") -- inferred equivalent call
			local textColor = if flag3 then color7 else color8
			v71.TextColor3 = textColor
		end

		local v72 = child(v66, "Price")
		show(v72, visible) -- inferred equivalent call

		if visible then
			setText( -- inferred equivalent call
				child(v72, "Amount"),
				tostring((math.floor(priceOf(ClubKits.tierOf(p2.item) or 1)))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub( -- inferred equivalent call
					"^,",
					""
				)
			)
		end
	end

	local v66 = nil
	local function layRows(p: string?)
		show(sleevesRow, p == "sleeves") -- inferred equivalent call
		show(stylesRow, p == "styles") -- inferred equivalent call
		local guiObject3 = child(parent4, "Swatches")

		if not (guiObject3 and guiObject3:IsA("GuiObject")) then
			return
		end

		local position = v66 or guiObject3.Position
		v66 = position
		local sleevesScale = guiObject3:FindFirstChild("SleevesScale")
		local v68

		if p == "sleeves" then
			v68 = v6
		elseif p == "styles" then
			v68 = v7
		end

		if v68 then
			local scale = p == "styles" and 0.65 or 0.82

			if not sleevesScale then
				sleevesScale = Instance.new("UIScale")
				sleevesScale.Name = "SleevesScale"
				sleevesScale.Parent = guiObject3
			end

			sleevesScale.Scale = scale
			local udim = UDim2.new(
				position.X.Scale + guiObject3.Size.X.Scale * (1 - scale) / 2,
				position.X.Offset,
				v68.top + v68.height + v68.gap,
				position.Y.Offset
			)

			if guiObject3.Position ~= udim then
				guiObject3.Position = udim
			end
		else
			if sleevesScale then
				sleevesScale.Scale = 1
			end

			if guiObject3.Position ~= position then
				guiObject3.Position = position
			end
		end
	end

	local v67 = child(parent4, "Slots")
	local uiGridLayout2 = v67 and v67:FindFirstChildOfClass("UIGridLayout")
	local cellSize

	if uiGridLayout2 then
		cellSize = uiGridLayout2.CellSize
	else
		cellSize = nil
	end

	local function laySlots(flag3: boolean) -- 1 equivalent call inferred from this helper
		local cellSize2 = cellSize

		if not (uiGridLayout2 and cellSize2) then
			return
		end

		if flag3 then
			local scale = uiGridLayout2.CellPadding.X.Scale
			cellSize2 = UDim2.new((1 - 2 * scale) / 3, 0, cellSize2.Y.Scale, cellSize2.Y.Offset)
		end

		if uiGridLayout2.CellSize ~= cellSize2 then
			uiGridLayout2.CellSize = cellSize2
		end
	end

	local v68 = {}
	local function fitSlotLabel(row, flag3: boolean)
		local guiObject3 = child(row, "Card", "Label")

		if not (guiObject3 and guiObject3:IsA("GuiObject")) then
			return
		end

		local v69 = v68[guiObject3]

		if not v69 then
			v69 = { guiObject3.Position, guiObject3.Size }
			v68[guiObject3] = v69
		end

		local position = v69[1]
		local size = v69[2]

		if flag3 then
			position = UDim2.new(0.39, 0, position.Y.Scale, position.Y.Offset)
			size = UDim2.new(0.55, 0, size.Y.Scale, size.Y.Offset)
		end

		if guiObject3.Position ~= position then
			guiObject3.Position = position
		end

		if guiObject3.Size ~= size then
			guiObject3.Size = size
		end
	end
	local rows2 = makeRows(child(parent4, "Slots"), #v4, function(p: number)
		v53 = v4[p].key
		fn2()
	end)

	local function crossedNow(p: number): boolean
		if not v51 then
			return false
		end

		if not (keeperOffered(lookNow()) and (v53 == "s" or v53 == "a")) then -- inferred equivalent call
			return false
		end

		if v52 == "gk" then
			local v69 = copyKit(v51.gk) -- inferred equivalent call
			v69[v53] = p
			return not ClubKits.keeperOk(v51.home, v69)
		else
			if v51.gkAuto then
				return false
			end

			local v69 = copyKit(v51.home) -- inferred equivalent call
			v69[v53] = p
			return not ClubKits.keeperOk(v69, v51.gk)
		end

		return false
	end

	local function paintCross(row, visible: boolean, color9: Color3)
		local guiObject3 = child(row, "Rim", "Fill")

		if not (guiObject3 and guiObject3:IsA("GuiObject")) then
			return
		end

		local cross = guiObject3:FindFirstChild("Cross")

		if not cross then
			if not visible then
				return
			end

			cross = Instance.new("Frame")
			cross.Name = "Cross"
			cross.BackgroundTransparency = 1
			cross.Size = UDim2.fromScale(1, 1)
			cross.ZIndex = guiObject3.ZIndex + 1

			for _, rotation in { 45, -45 } do
				local bar = Instance.new("Frame")
				bar.Name = "Bar"
				bar.AnchorPoint = Vector2.new(0.5, 0.5)
				bar.Position = UDim2.fromScale(0.5, 0.5)
				bar.Size = UDim2.fromScale(1.05, 0.12)
				bar.Rotation = rotation
				bar.BorderSizePixel = 0
				bar.ZIndex = guiObject3.ZIndex + 1
				bar.Parent = cross
			end

			cross.Parent = guiObject3
		end

		cross.Visible = visible

		if visible then
			local backgroundColor

			if Clubs.isLight(color9) then
				backgroundColor = color
			else
				backgroundColor = color2
			end

			for _, frame in cross:GetChildren() do
				if frame:IsA("Frame") then
					frame.BackgroundColor3 = backgroundColor
				end
			end
		end
	end
	local rows3 = makeRows(child(parent4, "Swatches"), #Clubs.COLORS, function(gg: number)
		if v51 then
			if v53 == "g" then
				v51.gg = gg
			else
				if crossedNow(gg) then
					return
				end

				local kitNow_2 = kitNow() -- inferred equivalent call
				kitNow_2[v53] = gg

				if v52 == "gk" then
					v51.gkAuto = false
				end
			end

			fn2()
		end
	end)

	local function kitLocked(p)
		local pattern = ClubKits.pattern(p.p)
		local v69 = pattern and ClubKits.patternItem(pattern)

		if pattern and v69 and not owned(v69) then -- inferred equivalent call
			return pattern.tier, pattern.name, v69
		end

		if ClubKits.has(p, ClubKits.LONG_SLEEVES) and not owned("sleeve:long") then -- inferred equivalent call
			return ClubKits.tierOf("sleeve:long"), ClubKits.itemName("sleeve:long"), "sleeve:long"
		end

		for _, v70 in ClubKits.STYLES or {} do
			if ClubKits.has(p, v70.bit) and not owned(v70.id) then -- inferred equivalent call
				return ClubKits.tierOf(v70.id), ClubKits.itemName(v70.id), v70.id
			end
		end

		return nil, nil, nil
	end

	local function keeperLocked()
		if v51.gkAuto and v51.gg == nil then
			return nil, nil, nil
		end

		if not owned(ClubKits.KEEPER_ITEM) then -- inferred equivalent call
			return ClubKits.tierOf(ClubKits.KEEPER_ITEM), ClubKits.itemName(ClubKits.KEEPER_ITEM), ClubKits.KEEPER_ITEM
		end

		if v51.gkAuto then
			return nil, nil, nil
		end

		return kitLocked(v51.gk)
	end

	local v69 = nil
	local v70 = nil
	local v71 = nil

	local v72 = nil
	local lastTime2 = 0
	local v73 = nil
	local v74 = 0

	local function windowLeft(p) -- 2 equivalent calls inferred from this helper
		if type(p.freeFor) ~= "number" then
			return nil
		end

		if p ~= v72 then
			v72 = p
			lastTime2 = os.clock()
		end

		return p.freeFor - (os.clock() - lastTime2)
	end

	local function freeNow(p): boolean -- 3 equivalent calls inferred from this helper
		if not p.freeChange then
			return false
		end

		local v75 = windowLeft(p) -- inferred equivalent call
		return v75 == nil or v75 > 0
	end

	local function feeDue(p) -- 2 equivalent calls inferred from this helper
		local fee = tonumber(p.fee) or 0

		if p.bank and not freeNow(p) and fee > 0 then -- inferred equivalent call
			return fee
		end

		return 0
	end

	data.bind(child(parent4, "Save"), function()
		local v75 = lookNow() -- inferred equivalent call

		if v51 and v75 and barReady(parent4) then -- inferred equivalent call
			if v69 and v15 then
				v15.openUnlock(v69)
				return
			end

			local v76 = feeDue(v75) -- inferred equivalent call

			if v76 ~= v74 then
				fn2()
				return
			end

			local gk

			if type(v75.gk) == "table" then
				gk = v75.gk
			end

			local v77 = v51.gkAuto ~= (gk == nil) or not (v51.gkAuto or sameKit(v51.gk, gk)) or v51.gg ~= v75.gg

			if sameKit(v51.home, v75.home) and not v77 then
				return
			end

			local v78

			if v77 then
				v78 = { nil, nil, nil }
				local v80 = { home = copyKit(v51.home), gk = 0, gg = 0 } -- inferred equivalent call
				local gk2

				if v51.gkAuto then
					gk2 = "auto"
				else
					gk2 = copyKit(v51.gk) -- inferred equivalent call
				end

				v80.gk = gk2
				v80.gg = v51.gg
				v78[1], v78[2], v78[3] = "both", v80, v76
			else
				v78 = { "home", copyKit(v51.home), v76 } -- inferred equivalent call
			end

			data.act(ClubKits.KIT_SAVE, v78, true, function()
				data.notice("Kit saved")
			end, nil, { button = child(parent4, "Save"), text = "SAVING..." })
		end
	end)

	fn2 = function()
		local v75 = lookNow() -- inferred equivalent call

		if not (v51 and v75) then
			return
		end

		local visible = keeperOffered(v75) and keeperSwitch ~= nil -- inferred equivalent call

		if v52 == "gk" and not visible then
			v52 = "home"
		end

		if v52 == "home" and v53 == "g" then
			v53 = "s"
		end

		show(keeperSwitch, visible) -- inferred equivalent call
		show(guiObject2, not visible) -- inferred equivalent call

		for k, v77 in clones do
			local v80 = if k == v52 then color3 else color2
			tint(v77, "BackgroundColor3", v80)
		end

		local v77 = kitNow() -- inferred equivalent call
		local v78

		if v52 == "gk" then
			v78 = v51.gkAuto == true
		else
			v78 = false
		end

		local pattern = ClubKits.pattern(v77.p)
		setText(child(parent, "Title", "Label"), "CLUB KIT") -- inferred equivalent call
		setText(child(parent, "Pattern"), v78 and "AUTO" or string.upper(not pattern and "" or pattern.name)) -- inferred equivalent call
		local v79

		if v52 == "gk" then
			v79 = keeperLocked()
		else
			v79 = kitLocked(v77)
		end

		paintLockLine(child(parent, "Locked"), v79)

		if v62 then
			if v78 then
				v62:plain(1, autoColour(), true) -- inferred equivalent call
			else
				v62:set(1, ClubKits.packKit(v77), true)
			end

			local v82

			if v52 == "gk" then
				v82 = gloveColour() -- inferred equivalent call
			end

			v62:gloves(1, v82)
		end

		local v80 = { v77.p }

		for _, v81 in ClubKits.PATTERNS do
			table.insert(v80, v81.n)
		end

		for _, v81 in ClubKits.DROPS do
			table.insert(v80, v81.n)
		end

		for _, v81 in WON_KITS do
			if owned(v81.item or "champ:" .. v81.id) then -- inferred equivalent call
				table.insert(v80, v81.n)
			end
		end

		Painter.prepareMasks(v80, false)
		local count3 = 0
		local count4 = 0

		for k, v81 in ClubKits.PATTERNS do
			local v82 = owned("pat:" .. v81.id) -- inferred equivalent call

			if v81.tier == 0 then
				count4 += 1
			elseif v82 then
				count3 += 1
			end

			local row = rows[k]

			if not row then
				continue
			end

			local v83

			if v81.n == v77.p then
				v83 = not v78
			else
				v83 = false
			end

			paintTile(row, v81.name, v83, v81.tier, v82)
			show(child(row, "Card", "Drop"), false) -- inferred equivalent call
			local v84 = copyKit(v77) -- inferred equivalent call
			v84.p = v81.n
			kitPicture(child(row, "Card", "Head", "Icon"), v84, "edit", v83 and 0 or 10 + k)
		end

		local drop

		if v15 and v75.bank and type(v75.drop) == "table" then
			drop = v75.drop
		end

		local v81 = not drop and 0 or (tonumber(drop.ends) or 0) - workspace:GetServerTimeNow()

		for k, v82 in ClubKits.DROPS do
			local row = rows[count + k]

			if not row then
				continue
			end

			local v83 = owned("drop:" .. v82.id) -- inferred equivalent call
			local v84

			if drop == nil or drop.n ~= k then
				v84 = false
			else
				v84 = v81 > 0
			end

			if v83 then
				count3 += 1
			end

			local v85

			if v77.p == v82.n then
				v85 = not v78
			else
				v85 = false
			end

			local visible2 = v83 or v84 or v85
			show(row, visible2) -- inferred equivalent call

			if not visible2 then
				continue
			end

			paintTile(row, v82.name, v85, ClubKits.DROP_TIER, v83)

			show(child(row, "Card", "Drop"), false) -- inferred equivalent call
			local v87 = copyKit(v77) -- inferred equivalent call
			v87.p = v82.n
			kitPicture(child(row, "Card", "Head", "Icon"), v87, "edit", v85 and 0 or 40 + k)
		end

		for k, v82 in WON_KITS do
			local row = rows[count + count2 + k]

			if not row then
				continue
			end

			local v83 = owned(v82.item or "champ:" .. v82.id) -- inferred equivalent call
			local v84

			if v77.p == v82.n then
				v84 = not v78
			else
				v84 = false
			end

			local visible2 = v83 or v84
			show(row, visible2) -- inferred equivalent call

			if not visible2 then
				continue
			end

			paintTile(row, v82.name, v84, v82.tier or ClubKits.CHAMP_TIER, v83)
			show(child(row, "Card", "Drop"), false) -- inferred equivalent call
			local v86 = copyKit(v77) -- inferred equivalent call
			v86.p = v82.n
			kitPicture(child(row, "Card", "Head", "Icon"), v86, "edit", v84 and 0 or 60 + k)
		end

		local row = rows[v63]

		if row then
			show(row, v52 == "gk") -- inferred equivalent call

			if v52 == "gk" then
				paintTile(row, "AUTO", v78, 0, true)
				show(child(row, "Card", "Drop"), false) -- inferred equivalent call

				setText(child(row, "Card", "Owned"), "DARKER SHADE") -- inferred equivalent call
				show(child(row, "Card", "Owned"), true) -- inferred equivalent call
				autoPicture(child(row, "Card", "Head", "Icon"), autoColour(), "edit", v78 and 0 or 9) -- inferred equivalent call
			end
		end

		show(child(parent3, "Count"), false) -- inferred equivalent call

		for k, v82 in v4 do
			local row2 = rows2[k]

			if not row2 then
				continue
			end

			local visible2 = not v82.keeper or v52 == "gk"
			show(row2, visible2) -- inferred equivalent call

			if not visible2 then
				continue
			end

			local v84

			if v82.key == "g" then
				v84 = gloveColour() -- inferred equivalent call
			elseif v78 then
				v84 = autoColour() -- inferred equivalent call
			else
				v84 = ClubKits.rgb(v77, v82.key)
			end

			paintOption(row2, v82.name, v53 == v82.key, false, v84)
			fitSlotLabel(row2, v52 == "gk")
		end

		laySlots(v52 == "gk") -- inferred equivalent call
		local v84

		if v53 == "g" then
			v84 = v51.gg or 0
		else
			v84 = v78 and 0 or v77[v53]
		end

		paintSwatches(rows3, v84)

		for k, row2 in rows3 do
			paintCross(row2, crossedNow(k), Clubs.color(k))
		end

		local v85

		if v52 == "gk" then
			v85 = if type(v75.gk) == "table" then v75.gk else nil
		else
			v85 = if type(v75.home) == "table" then v75.home else nil
		end

		local function wears(p: number) -- 4 equivalent calls inferred from this helper
			return ClubKits.has(v77, p) or ClubKits.has(v85, p)
		end

		local v86

		if v75.sleeves == true then
			v86 = true
		else
			v86 = wears(ClubKits.LONG_SLEEVES) -- inferred equivalent call
		end

		local v87

		if v75.styles == true then
			v87 = true
		else
			v87 = wears(ClubKits.LONG_SHORTS) -- inferred equivalent call

			if not v87 then
				v87 = wears(ClubKits.LOW_SOCKS) or wears(ClubKits.PATTERN_SOCKS) -- inferred equivalent call
			end
		end

		local v88 = stylesRow ~= nil and v87 and "styles" or sleevesRow ~= nil and v86 and "sleeves" or nil
		layRows(v88)

		if v88 == "sleeves" then
			local v89 = owned("sleeve:long") -- inferred equivalent call
			local has = ClubKits.has(v77, ClubKits.LONG_SLEEVES)

			for k, v90 in v64 do
				local v91 = k == 2
				paintOption(v90, v91 and "LONG" or "SHORT", has == v91, v91 and not v89, color2)
			end
		elseif v88 == "styles" then
			for k, v89 in v65 do
				local v90 = v8[k]
				local visible2 = not v90.sleeves or v86
				show(v89, visible2) -- inferred equivalent call

				if visible2 then
					paintStyle(v89, v90, ClubKits.has(v77, v90.flag))
				end
			end
		end

		local gk

		if type(v75.gk) == "table" then
			gk = v75.gk
		end

		local v89 = v51.gkAuto ~= (gk == nil) or not (v51.gkAuto or sameKit(v51.gk, gk)) or v51.gg ~= v75.gg

		local v90 = not sameKit(v51.home, v75.home) or v89
		local v91, v92, v93 = kitLocked(v51.home)

		if not v91 and v89 then
			v91, v92, v93 = keeperLocked()
		end

		local v94 = visible and not (v51.gkAuto or ClubKits.keeperOk(v51.home, v51.gk))
		v69 = nil
		bankLine(parent4) -- inferred equivalent call
		local bk

		if v15 and v75.bank == true and type(v75.bk) == "table" then
			bk = v75.bk
		end

		show(v60, bk ~= nil) -- inferred equivalent call
		local v96

		if bk == nil then
			v96 = false
		else
			v96 = not (v and v.restricted and v.restricted())
		end

		show(v61, v96) -- inferred equivalent call

		if bk then
			setText(child(v60, "Amount"), comma(tonumber(bk.coins) or 0)) -- inferred equivalent call
		end

		local v97 = feeDue(v75) -- inferred equivalent call
		v74 = v97
		v73 = nil
		local v98 = ""

		if v91 then
			v98 = ""
		elseif v75.bank and (tonumber(v75.fee) or 0) > 0 then
			local v99 = windowLeft(v75) -- inferred equivalent call

			if freeNow(v75) and v99 then -- inferred equivalent call
				v73 = os.clock() + v99
				local v100 = math.max(1, (math.ceil(v99 / 60)))
				v98 = string.format("FREE KIT CHANGES FOR %d MORE MINUTE%s", v100, v100 == 1 and "" or "S")
			elseif freeNow(v75) then -- inferred equivalent call
				v98 = "YOUR CLUB'S FIRST KIT CHANGE IS FREE"
			elseif v97 > 0 then
				v98 = string.format("A KIT CHANGE COSTS %s CLUB COINS", comma(v97)) -- inferred equivalent call
			end
		end

		setText(child(parent4, "Note"), v98) -- inferred equivalent call
		local v101

		if v90 and not v94 and not v91 and v97 > 0 then
			v101 = v97
		end

		barPrice(parent4, v101)

		if v90 then
			if v94 then
				paintBar(parent4, "TOO CLOSE TO CLUB KIT", false) -- inferred equivalent call
			elseif v91 then
				if v15 and v75.bank and v93 then
					v69 = v93
					paintBar(parent4, "UNLOCK " .. string.upper((tostring(v92))), true) -- inferred equivalent call
				else
					paintBar(parent4, "LOCKED", false) -- inferred equivalent call
				end
			else
				if v97 > 0 then
				end

				paintBar(parent4, "SAVE KIT", true) -- inferred equivalent call
			end
		else
			paintBar(parent4, "SAVED", false) -- inferred equivalent call
		end
	end

	instance = v55.crest
	local v75 = child(instance, "Stage", "Fill")
	bindUnlockNow(child(v75, "Unlock"))
	sleeves = child(instance, "Picks", "Fill")
	local v76 = child(instance, "Side", "Fill")
	local function fn3() end
	local rows4 = makeRows(child(sleeves, "Shapes"), #ClubKits.SHAPES, function(sh: number)
		if v51 then
			v51.crest.sh = sh
			fn3()
		end
	end)
	local rows5 = makeRows(child(sleeves, "Fills"), #ClubKits.FILLS, function(fi: number)
		if v51 then
			v51.crest.fi = fi
			fn3()
		end
	end)
	local rows6 = makeRows(child(sleeves, "Frames"), 3, function(p: number)
		if v51 then
			v51.crest.fr = p - 1
			fn3()
		end
	end)

	if v and v.pair then
		for _, row in rows6 do
			local v77 = child(row, "Price")
			v.pair(child(v77, "Coin"), child(v77, "Amount"))
		end
	end

	local rows7 = makeRows(child(v76, "Slots"), #v5, function(p: number)
		v54 = v5[p].key
		fn3()
	end)
	local rows8 = makeRows(child(v76, "Swatches"), #Clubs.COLORS, function(p: number)
		if v51 then
			v51.crest[v54] = p
			fn3()
		end
	end)

	instance = child(parent4, "Swatches")
	sleeves = child(v76, "Swatches")

	if instance then
		v16[instance] = { perRow = 6 }
	end

	if sleeves then
		v16[sleeves] = {
			below = { child(v76, "LettersHeading"), child(v76, "Letters") }
		}
	end

	ReplicatedStorage:GetAttributeChangedSignal(Clubs.COLORS_ATTR):Connect(function()
		paintSwatches(rows3, v17[rows3] or 0)
		paintSwatches(rows8, v17[rows8] or 0)
	end)

	local v77 = child(v76, "Letters")
	local textBox = child(v77, "Inner", "Box")
	local backgroundColor

	if v77 then
		backgroundColor = v77.BackgroundColor3
	else
		backgroundColor = color2
	end

	if textBox and textBox:IsA("TextBox") then
		textBox:GetPropertyChangedSignal("Text"):Connect(function()
			local v79 = string.upper(textBox.Text):gsub("[^A-Z]", ""):sub(1, ClubKits.LETTERS_MAX)

			if v79 ~= textBox.Text then
				textBox.Text = v79
			elseif v51 and v51.crest.tx ~= v79 then
				v51.crest.tx = v79
				fn3()
			end
		end)
	end

	local count3 = 0
	local function flashLetters() -- 1 equivalent call inferred from this helper
		if not v77 then
			return
		end

		count3 += 1
		local v79 = count3
		v77.BackgroundColor3 = color6
		task.delay(2.6, function()
			if v79 == count3 then
				TweenService:Create(v77, TweenInfo.new(0.3), { BackgroundColor3 = backgroundColor }):Play()
			end
		end)
	end

	data.bind(child(v76, "Save"), function()
		if v51 and lookNow() and barReady(v76) then -- inferred equivalent call
			if v70 and v15 then
				v15.openUnlock(v70)
				return
			end

			data.act(ClubKits.CREST_SAVE, { copyCrest(v51.crest) }, true, function() -- inferred equivalent call
				data.notice("Crest saved")
			end, function(value)
				if type(value) == "string" and value:lower():find("letters") then
					flashLetters() -- inferred equivalent call
				end
			end, { button = child(v76, "Save"), text = "SAVING..." })
		end
	end)

	fn3 = function()
		local v79 = lookNow() -- inferred equivalent call
		local v80 = club() -- inferred equivalent call

		if not (v51 and v79 and v80) then
			return
		end

		local crest = v51.crest
		local v81 = crest.tx ~= ""
		local v82 = child(v75, "Big")
		crestPicture(child(v82, "Image"), crest, v81, 2, "edit", 0)
		setText(child(v82, "Letters"), crest.tx) -- inferred equivalent call
		local v83 = child(v75, "Mini")
		crestPicture(child(v83, "Crest", "Image"), crest, v81, 1, "edit", 1)
		setText(child(v83, "Crest", "Letters"), crest.tx) -- inferred equivalent call
		data.paintTeam(child(v83, "Team"), Clubs.color(clubColor(v80)), (tostring(v80.name))) -- inferred equivalent call
		local v84 = lockedTier(ClubKits.crestItems(crest))
		local item = lockedItem(ClubKits.crestItems(crest)) -- inferred equivalent call
		v70 = nil
		bankLine(v76) -- inferred equivalent call
		paintLockLine(child(v75, "Locked"), v84)
		paintUnlockNow(child(v75, "Unlock"), item)

		for k, v86 in ClubKits.SHAPES do
			local row = rows4[k]

			if not row then
				continue
			end

			paintTile(row, v86.name, crest.sh == k, v86.tier, owned("shape:" .. v86.id)) -- inferred equivalent call
			local v89 = copyCrest(crest) -- inferred equivalent call
			v89.sh = k
			crestPicture(child(row, "Card", "Head", "Icon"), v89, false, 1, "edit", 10 + k)
		end

		for k, v86 in ClubKits.FILLS do
			local row = rows5[k]

			if not row then
				continue
			end

			paintTile(row, v86.name, crest.fi == k, v86.tier, owned("fill:" .. v86.id)) -- inferred equivalent call
			local v89 = copyCrest(crest) -- inferred equivalent call
			v89.fi = k
			crestPicture(child(row, "Card", "Head", "Icon"), v89, false, 1, "edit", 20 + k)
		end

		for k, row in rows6 do
			local v86 = ClubKits.FRAMES[k - 1]
			local v87 = "frame:" .. v86.id
			local visible = not owned(v87) -- inferred equivalent call

			paintOption(row, string.upper(v86.name), crest.fr == k - 1, visible, v3[k - 1])
			local v89

			if visible then
				v89 = ClubKits.tierOf(v87) or v86.tier
			end

			paintPrice(row, v89) -- inferred equivalent call
		end

		for k, v86 in v5 do
			local row = rows7[k]

			if row then
				paintOption(row, v86.name, v54 == v86.key, false, Clubs.color(crest[v86.key]))
			end
		end

		paintSwatches(rows8, crest[v54])

		if textBox and textBox.Text ~= crest.tx and not textBox:IsFocused() then
			textBox.Text = crest.tx
		end

		setText(child(v76, "Note"), "") -- inferred equivalent call

		if sameCrest(crest, v79.crest) then
			paintBar(v76, "SAVED", false) -- inferred equivalent call
		elseif v84 then
			if v15 and v79.bank and item then
				v70 = item
				paintBar(v76, "UNLOCK " .. string.upper(ClubKits.itemName(item)), true) -- inferred equivalent call
			else
				paintBar(v76, "LOCKED", false) -- inferred equivalent call
			end
		else
			paintBar(v76, "SAVE CREST", true) -- inferred equivalent call
		end
	end

	instance = v55.arm
	local v79 = child(instance, "Stage", "Fill")
	bindUnlockNow(child(v79, "Unlock"))
	sleeves = child(instance, "Picks", "Fill")
	local v80 = child(instance, "Side", "Fill")
	local function fn4() end
	local rows9 = makeRows(child(sleeves, "Styles"), #ClubKits.ARMBANDS, function(arm: number)
		if v51 then
			v51.arm = arm
			fn4()
		end
	end)
	data.bind(child(v80, "Save"), function()
		if v51 and lookNow() and barReady(v80) then -- inferred equivalent call
			if v71 and v15 then
				v15.openUnlock(v71)
			else
				data.act(ClubKits.ARM_SAVE, { v51.arm }, true, function()
					data.notice("Armband saved")
				end, nil, { button = child(v80, "Save"), text = "SAVING..." })
			end
		end
	end)
	fn4 = function()
		local v81 = lookNow() -- inferred equivalent call
		local v82 = club() -- inferred equivalent call

		if not (v51 and v81 and v82) then
			return
		end

		local v83 = clubColor(v82) -- inferred equivalent call
		local v84 = ClubKits.ARMBANDS[v51.arm]
		setText(child(v79, "Name"), string.upper(not v84 and "" or v84.name)) -- inferred equivalent call
		local label = child(v79, "Big", "Image")
		local arm = v51.arm
		local color9 = Clubs.color(v83)
		local v86 = 2
		picture(label, "arm", 2, "edit", 0, arm .. "." .. v83, function()
			return CrestArt.armPixels(arm, color9, v86, pictureTick)
		end)

		local v87 = lockedTier(ClubKits.armItems(v51.arm))
		local item = lockedItem(ClubKits.armItems(v51.arm)) -- inferred equivalent call
		v71 = nil
		paintLockLine(child(v79, "Locked"), v87)
		paintUnlockNow(child(v79, "Unlock"), item)

		for k, v89 in ClubKits.ARMBANDS do
			local row = rows9[k]

			if not row then
				continue
			end

			paintTile(row, v89.name, v51.arm == k, v89.tier, owned("arm:" .. v89.id)) -- inferred equivalent call
			local label2 = child(row, "Card", "Head", "Icon")
			local color10 = Clubs.color(v83)
			local v93 = 1
			picture(label2, "arm", 1, "edit", k, k .. "." .. v83, function()
				return CrestArt.armPixels(k, color10, v93, pictureTick)
			end)
		end

		setText(child(v80, "Note"), "") -- inferred equivalent call

		if v51.arm == v81.arm then
			paintBar(v80, "SAVED", false) -- inferred equivalent call
		elseif v87 then
			if v15 and v81.bank and item then
				v71 = item
				paintBar(v80, "UNLOCK " .. string.upper(ClubKits.itemName(item)), true) -- inferred equivalent call
			else
				paintBar(v80, "LOCKED", false) -- inferred equivalent call
			end
		else
			paintBar(v80, "SAVE ARMBAND", true) -- inferred equivalent call
		end
	end

	local imageContent = lockContent()

	if imageContent then
		for _, folder in { v13, kits } do
			for _, image in folder:GetDescendants() do
				if image.Name == "Lock" and image:IsA("ImageLabel") then
					image.ImageContent = imageContent
				end
			end
		end
	end

	local count4 = 0
	local function leftLook()
		if not v56 then
			return
		end

		v56 = false
		Painter.BUDGET = budget
		Painter.prepareMasks({}, false)

		if v62 then
			v62:clear()
		end

		count4 += 1
		local v82 = count4
		task.delay(30, function()
			if v82 == count4 and not v56 then
				freeGroup("edit")
			end
		end)
	end

	local function renderCards(data2, p, flag3: boolean, flag4: boolean)
		v37 = ""
		local v82 = v43[v45]

		if v82 then
			layUnderNav(v82)
		end

		local v83 = type(p.members) ~= "table" and {} or p.members
		local count5 = 0

		for _, v84 in v83 do
			if v84.where ~= nil then
				count5 += 1
			end
		end

		local state = data.state()
		local v84

		if state and type(state.max) == "number" then
			v84 = state.max
		else
			v84 = #v83
		end

		local bk

		if flag4 and type(data2.bk) == "table" then
			bk = data2.bk
		end

		local v86 = string.format("%d/%d, %d ONLINE", #v83, v84, count5)
		local v87

		if bk then
			v87 = comma(tonumber(bk.coins) or 0) -- inferred equivalent call
		end

		v41:words(v86, v87)

		if type(data2.home) == "table" then
			local packKit = ClubKits.packKit(data2.home)
			v41:kits(packKit, packKit)
		end

		v41:show(flag3, flag4)
		local v88 = v42[v45]

		if v88 then
			setText(v40, v41:title(v88) or "") -- inferred equivalent call
		end

		if slots then
			show(slots, v45 == "members" and not flag3 and v15.canBuySlots(data2)) -- inferred equivalent call
		end
	end

	local function renderClubPage(data2, p)
		local visible = data2 ~= nil
		show(v20, visible) -- inferred equivalent call
		shiftForCrest(visible)
		local v83

		if visible then
			if data2.bank == true and v15 ~= nil then
				v83 = bank ~= nil
			else
				v83 = false
			end
		else
			v83 = visible
		end

		local v84 = visible and v41 ~= nil

		if v84 then
			if v45 == "bank" and not v83 then
				v45 = "home"
			end
		elseif not visible or v45 == "home" or v45 == "bank" and not v83 then
			v45 = "members"
		end

		v44 = v84
		local visible2 = v84 and v45 == "home"
		show(v21, visible and not v84) -- inferred equivalent call
		show(v23, visible and not v84) -- inferred equivalent call
		show(v24, v83 and not v84) -- inferred equivalent call
		show(v22, not v84) -- inferred equivalent call
		show(guiObject, visible2) -- inferred equivalent call
		show(parent2, v84 and not visible2) -- inferred equivalent call
		local visible3 = visible and v45 == "kits"
		local visible4 = v83 and v45 == "bank"
		show(members, not (visible2 or visible3 or visible4)) -- inferred equivalent call
		show(kits, visible3) -- inferred equivalent call
		show(bank, visible4) -- inferred equivalent call

		if v84 then
			renderCards(data2, p, visible2, v83)
		else
			if v41 then
				v41:show(false, false)
			end

			layTabs(visible, v83)
		end

		local v96 = v22
		local backgroundColor2

		if visible3 or visible4 then
			backgroundColor2 = color5
		else
			backgroundColor2 = v28
		end

		if v96 and v96.BackgroundColor3 ~= backgroundColor2 then
			v96.BackgroundColor3 = backgroundColor2
		end

		if v29 then
			local v98 = v29
			local textColor

			if visible3 or visible4 then
				textColor = color2
			else
				textColor = v30
			end

			v98.TextColor3 = textColor
		end

		for _, v98 in {
			{ v21, visible3 },
			{ v24, visible4 }
		} do
			local v99

			if v98[1] then
				v99 = v31[v98[1].Name] or color5
			else
				v99 = color5
			end

			local v100 = child(v98[1], "Chip")
			local backgroundColor3 = if v98[2] then v28 else v99

			if v100 and v100.BackgroundColor3 ~= backgroundColor3 then
				v100.BackgroundColor3 = backgroundColor3
			end

			local v102 = child(v98[1], "Chip", "Label")

			if not v102 then
				continue
			end

			local textColor

			if v98[2] or v99 ~= color5 then
				textColor = v30
			else
				textColor = color2
			end

			v102.TextColor3 = textColor
		end

		local bk

		if v83 and type(data2.bk) == "table" then
			bk = data2.bk
		end

		setText(child(v24, "Chip", "Sub"), not bk and "" or comma(tonumber(bk.coins) or 0)) -- inferred equivalent call
		local v98 = child(v24, "Chip", "Sub")

		if v98 then
			local textColor = if visible4 then v30 else color
			v98.TextColor3 = textColor
		end

		if visible then
			Painter.warm()
			local crest = data2.crest
			crestPicture(child(v20, "Image"), crest, crest.tx ~= "", 1, "club", 0)
			setText(child(v20, "Letters"), crest.tx) -- inferred equivalent call

			if visible4 then
				v15.renderTab(bank, data2, p)
			end

			if visible3 then
				local pattern = ClubKits.pattern(data2.home.p)
				local v99 = ClubKits.ARMBANDS[data2.arm]
				setText(child(v25, "Home", "Name"), string.upper(not pattern and "" or pattern.name)) -- inferred equivalent call
				setText(child(v25, "Arm", "Name"), string.upper(not v99 and "" or v99.name)) -- inferred equivalent call
				kitPicture(child(v25, "Home", "Icon"), data2.home, "club", 1)
				local label = child(v25, "Arm", "Icon")
				local arm = data2.arm
				local v101 = clubColor(p) -- inferred equivalent call
				local color9 = Clubs.color(v101)
				local v102 = 1
				picture(label, "arm", 1, "club", 3, arm .. "." .. v101, function()
					return CrestArt.armPixels(arm, color9, v102, pictureTick)
				end)

				local amOwner = data.amOwner()
				show(child(v25, "EditKit"), amOwner) -- inferred equivalent call
				show(child(v25, "EditCrest"), amOwner) -- inferred equivalent call
				spreadRows(not amOwner)

				if v38 then
					v38:set(1, ClubKits.packKit(data2.home), true)
				end

				return
			end
		end

		if v38 then
			v38:clear()
		end
	end

	local count5 = 0
	local v82 = false
	local v83 = nil
	local v84 = false
	local function render()
		local open = data.isOpen()
		local page = data.page()
		local v85 = lookNow() -- inferred equivalent call
		local v86 = club() -- inferred equivalent call
		local amOwner = data.amOwner()
		local v87 = open and not v82

		if open ~= v82 then
			v82 = open
			count5 += 1

			if not open then
				local v88 = count5
				task.delay(30, function()
					if v88 == count5 then
						freeGroup("club")
						freeGroup("edit")
						freeGroup("list")

						if v41 then
							v41:free()
						end
					end
				end)
			end
		end

		if
			v41
			and open
			and page == "Club"
			and (v87 or v83 ~= "Club" and v83 ~= "Look" and (v83 ~= "Create" or not v84))
		then
			v45 = "home"
		end

		local v88

		if open then
			v88 = page
		end

		v83 = v88
		v84 = data.editing() == true

		if open and v86 and v85 ~= nil and page ~= "Club" then
			Painter.warm()

			if v41 then
				local v90

				if type(v85.home) == "table" then
					v90 = ClubKits.packKit(v85.home)
				end

				v41:prepare(v90)
			end
		end

		if open and page == "Club" and v86 then
			renderClubPage(v85, v86)
		elseif v38 then
			v38:clear()
		end

		local v89

		if page == "Create" then
			v89 = data.editing()
		else
			v89 = false
		end

		local v91

		if open then
			if v85 == nil then
				v91 = false
			else
				v91 = amOwner and (v89 or page == "Look")
			end
		else
			v91 = open
		end

		show(v49, v91) -- inferred equivalent call

		for k, v92 in name do
			local v93 = child(v49, k)
			local v94

			if v92 == "name" then
				v94 = v89
			elseif page == "Look" then
				v94 = v50 == v92
			else
				v94 = false
			end

			pickChip(v93, v94) -- inferred equivalent call
		end

		if result2 then
			result2:show(open and v85 ~= nil and amOwner and page == "Look" and v50 == "arm" and "arm" or open and v85 ~= nil and v85.bank and page == "Club" and v45 == "bank" and "bank" or nil)
		end

		if v15 then
			v15.stateChanged()
		end

		if page ~= "Look" or not open then
			leftLook()
		elseif v85 and amOwner and v86 then
			if not v51 then
				startWork()
			end

			v56 = true
			count4 += 1
			Painter.BUDGET = 0.006

			for k, v92 in v55 do
				show(v92, k == v50) -- inferred equivalent call
			end

			if v50 == "kit" then
				fn2()
			elseif v62 then
				v62:clear()
			end

			if v50 == "crest" then
				fn3()
			elseif v50 == "arm" then
				fn4()
			end
		else
			leftLook()

			if v86 then
				data.goTo("Club")
			end
		end
	end

	local frame = data.frame

	if frame and frame:IsA("GuiObject") then
		frame:GetPropertyChangedSignal("Visible"):Connect(function()
			if not frame.Visible then
				task.defer(render)
			end
		end)
	end

	task.spawn(function()
		while true do
			local v85 = v73
			task.wait(not v85 and 20 or math.clamp(v85 - os.clock() + 0.05, 0.05, 20))

			if v73 then
				local now = os.clock()

				if v73 <= now then
					v73 = nil
				end
			end

			if v56 and v50 == "kit" and data.isOpen() then
				fn2()
			end
		end
	end)

	return render, (Crests.new(function(label, p, flag3: boolean, scale: number, group: string, order: number)
		crestPicture(label, p, flag3, scale, group, order)
	end, function()
		return data.isOpen()
	end))
end

return Editor