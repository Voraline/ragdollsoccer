local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ClubKits = require((Game:WaitForChild("ClubKits")))
require((Game:WaitForChild("Clubs")))
local KitSheet = require((script.Parent:WaitForChild("KitSheet")))
local KitAnim = require((script.Parent:WaitForChild("KitAnim")))
local KitBody = require((script.Parent:WaitForChild("KitBody")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local Painter = {}
Painter.SHEET = 256
Painter.MESHES = {
	Pelvis = 129645702170973,
	Chest = 89930877288067,
	LeftUpperArm = 79286385590130,
	RightUpperArm = 111971861214169,
	LeftForearm = 117247870793062,
	RightForearm = 105560917418777,
	LeftThigh = 104036261093291,
	RightThigh = 72965567353348,
	LeftShin = 125816447322202,
	RightShin = 80375376633884
}

Painter.PARTS = KitSheet.PARTS
Painter.MATERIAL = Enum.Material.Plastic
Painter.KEEP = 60
Painter.MAX_DESIGNS = 32
Painter.MAX_MOVING = 4
Painter.MOVE_NEAR = 70
Painter.BUDGET = 0.003
Painter.NEAR_BUDGET = 0.006
Painter.PREP_BUDGET = 0.003
Painter.MAX_MASKS = 24
Painter.MAX_SLEEVE_MASKS = 8
Painter.MAX_SHORTS_MASKS = 4
Painter.MASK_KEEP = 300
Painter.MAP_BUDGET = 0.004
Painter.RETRY = 30
Painter.OUT_FOR = 20
Painter.DRESS_BUDGET = 0.002
Painter.onPainted = nil
local v = {}
local v2 = {}
local v3 = {}

for k, mesh in Painter.MESHES do
	v[k] = "rbxassetid://" .. mesh
end

local v4 = {}
local v5 = nil
local v6 = {}
local v7 = {}
local v8 = {}
local v9 = nil
local v10 = {
	map = 0,
	sleeveMap = 0,
	shortsMap = 0,
	bakes = 0,
	bakeTotal = 0,
	animTotal = 0,
	masks = 0,
	maskTotal = 0,
	paints = 0,
	paintTotal = 0,
	prepped = 0
}
local v11 = nil
local v12 = nil
local status = "idle"
local broken = nil
local fn
local result = {}
local result2 = {}
local result3 = {}
local fn2
local v13 = 0
local fn3
local flag = false
local v14 = {}
local flag2 = false

for k, v15 in KitSheet.PATTERNS do
	v4[v15] = k
end

local v15 = nil
local function template() -- 2 equivalent calls inferred from this helper
	if v15 then
		return v15
	end

	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		mannequin = nil
	end

	v15 = mannequin

	return v15
end

local function templatePart(childName: string) -- 3 equivalent calls inferred from this helper
	local v16 = template() -- inferred equivalent call
	local part = v16 and v16:FindFirstChild(childName)
	return if part and part:IsA("MeshPart") then part else nil
end

local function templateOf(parent)
	if parent.Name == BodyLook.NAME or parent.Name == BodyLook.SKIN then
		local parent2 = parent.Parent
		local part

		if parent2 and parent2:IsA("BasePart") then
			local name = parent2.Name
			local v16 = template() -- inferred equivalent call
			part = v16 and v16:FindFirstChild(name)

			if not (part and part:IsA("MeshPart")) then
				part = nil
			end
		end

		if not part then
			return nil
		end

		if parent.Name == BodyLook.SKIN then
			return (BodyLook.skinOf(part))
		end

		return (BodyLook.of(part))
	end

	return templatePart(parent.Name) -- inferred equivalent call
end

local fn4
function Painter.fits(part, p: string?)
	local v16 = p or part.Name

	local v17, v18 = string.match(v16, "^(.-)/(Kit%a+)$")

	if v17 and v18 then
		local v19 = fn4(v17, v18)
		local v20

		if v19 == nil then
			return false
		end

		v20 = part:IsA("MeshPart")

		if v20 then
			if part.Name == v18 and part.MeshId == v19.MeshId then
				return (v19.Size - part.Size).Magnitude < 0.01
			end

			return false
		end

		return v20
	else
		local v19 = string.match(v16, "^(.-)/skin$")

		if v19 then
			local part2 = templatePart(v19) -- inferred equivalent call
			local v20

			if part2 then
				v20 = BodyLook.skinOf(part2)
			end

			local v21

			if v20 == nil then
				return false
			end

			v21 = part:IsA("MeshPart")

			if v21 then
				if part.Name == BodyLook.SKIN and part.MeshId == v20.MeshId then
					return (v20.Size - part.Size).Magnitude < 0.01
				end

				return false
			end

			return v21
		else
			if not (part:IsA("MeshPart") and Painter.MESHES[v16]) then
				return false
			end

			local part2 = templatePart(v16) -- inferred equivalent call

			if part.Name == BodyLook.NAME then
				local v20

				if part2 then
					v20 = BodyLook.of(part2)
				end

				return v20 ~= nil and part.MeshId == v20.MeshId and (v20.Size - part.Size).Magnitude < 0.01
			end

			return part.MeshId == v[v16] and part2 ~= nil and (part2.Size - part.Size).Magnitude < 0.01
		end
	end
end

local function canvas(p: string, part)
	if not v5 then
		return nil
	end

	if v5.meshes then
		if part.Name ~= BodyLook.NAME then
			part = BodyLook.of(part)
		end

		if part and part:IsA("MeshPart") and (part.MeshId == v6[p] or part.MeshId == v7[p]) then
			return part
		end

		return nil
	elseif part:IsA("MeshPart") and part.MeshId == v[p] then
		return part
	else
		return nil
	end
end

local function skinCanvas(value: string, part)
	local v16 = v8[string.match(value, "^(.-)/skin$") or value]

	if not v16 then
		return nil
	end

	if part.Name ~= BodyLook.SKIN then
		part = BodyLook.skinOf(part)
	end

	if part and part:IsA("MeshPart") and part.MeshId == v16 then
		return part
	end

	return nil
end

local v16 = {
	LeftThigh = BodyLook.LONG_SHORTS,
	RightThigh = BodyLook.LONG_SHORTS,
	LeftShin = BodyLook.SOCK_SKIN,
	RightShin = BodyLook.SOCK_SKIN
}

local v17 = {
	["LeftThigh/" .. BodyLook.LONG_SHORTS] = "LeftLongShorts",
	["RightThigh/" .. BodyLook.LONG_SHORTS] = "RightLongShorts",
	["LeftShin/" .. BodyLook.SOCK_SKIN] = "LeftSockSkin",
	["RightShin/" .. BodyLook.SOCK_SKIN] = "RightSockSkin"
}

fn4 = function(p: string, p2: string)
	local v18 = v17[p .. "/" .. p2]
	local clubKitAssets

	if v18 then
		clubKitAssets = ReplicatedStorage:FindFirstChild("ClubKitAssets")
	end

	local kitStyles = clubKitAssets and clubKitAssets:FindFirstChild("KitStyles")
	local part = kitStyles and kitStyles:FindFirstChild(v18)

	if
		part
		and part:IsA("MeshPart")
		and part:GetAttribute("Part") == p
		and typeof(part:GetAttribute("Offset")) == "Vector3"
	then
		return part
	end

	return nil
end

local function piecesHere(p: string): boolean
	if not (v5 and v5.sockTop) then
		return false
	end

	for k, v18 in v16 do
		if v18 == p and not fn4(k, p) then
			return false
		end
	end

	return true
end

local function pieceGone(instance, instance2)
	for _, weld in instance:GetChildren() do
		if weld:IsA("Weld") and weld.Part1 == instance2 then
			weld:Destroy()
		end
	end

	instance2:Destroy()
end

local function stylePiece(instance, name: string)
	local v18 = fn4(instance.Name, name)

	if not v18 then
		return nil
	end

	local part = instance:FindFirstChild(name)

	if part and part:IsA("MeshPart") and part.MeshId == v18.MeshId then
		return part
	end

	if part then
		pieceGone(instance, part)
	end

	local offset = v18:GetAttribute("Offset")
	local success, result4 = pcall(function()
		local clone = v18:Clone()

		for k in clone:GetAttributes() do
			clone:SetAttribute(k, nil)
		end

		clone.Name = name
		clone:SetAttribute(BodyLook.OFFSET_ATTR, offset)
		clone:SetAttribute(BodyLook.KIND_ATTR, "Kit")
		clone.Massless = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.EnableFluidForces = false
		clone.Anchored = instance.Anchored
		local v19 = BodyLook.of(instance)
		v19 = name == BodyLook.SOCK_SKIN and BodyLook.skinOf(instance) or v19

		if v19 then
			clone.Transparency = v19.Transparency
			clone.CastShadow = v19.CastShadow
		end

		clone.LocalTransparencyModifier = instance.LocalTransparencyModifier

		if name == BodyLook.SOCK_SKIN then
			local surfaceAppearance = v19 and v19:FindFirstChildOfClass("SurfaceAppearance")

			if surfaceAppearance then
				local clone_2 = surfaceAppearance:Clone()
				clone_2.Parent = clone
			end

			if v19 then
				clone.Material = v19.Material
			end

			local color = BodyLook.skinColor(instance)

			if not color then
				color = if v19 then v19.Color else clone.Color
			end

			clone.Color = color
		else
			clone.Material = Painter.MATERIAL
			clone.Color = instance.Color
		end

		clone.CFrame = instance.CFrame * CFrame.new(offset)
		local weld = Instance.new("Weld")
		weld.Name = name .. "Weld"
		weld.Part0 = instance
		weld.Part1 = clone
		weld.C0 = CFrame.new(offset)
		weld.Parent = instance
		clone.Parent = instance
		clone:AddTag(BodyLook.TAG)
		return clone
	end)

	if success then
		return result4
	end

	warn("[ClubKits] couldn't put " .. name .. " on " .. instance.Name .. ": " .. tostring(result4))
	return nil
end

local function load()
	local lastTime = os.clock()

	local layout = KitBody.layout()
	local meshes = layout.meshes or Painter.MESHES
	local editableMeshAsyncs = {}
	local success, result4 = pcall(function()
		return KitSheet.buildMap(function(p: string, flag3: boolean?)
			if flag3 then
				return nil
			end

			local editableMeshAsync = AssetService:CreateEditableMeshAsync(Content.fromUri("rbxassetid://" .. meshes[p]))
			table.insert(editableMeshAsyncs, editableMeshAsync)
			return editableMeshAsync
		end, Painter.SHEET, Painter.MAP_BUDGET, layout)
	end)

	for _, v18 in editableMeshAsyncs do
		v18:Destroy()
	end

	if not success then
		error(result4)
	end

	v9 = result4
	table.clear(v6)

	for k, v18 in layout.meshes or {} do
		v6[k] = "rbxassetid://" .. v18
	end

	table.clear(v7)

	for k, v18 in layout.oldMeshes or {} do
		v7[k] = "rbxassetid://" .. v18
	end

	table.clear(v8)
	v5 = layout
	v10.map = os.clock() - lastTime
end

local v18 = { sleeves = "idle", longShorts = "idle" }
local v19 = { sleeves = "long sleeves", longShorts = "longer shorts" }
local function loadSheet(p: string)
	while v18[p] == "loading" do
		task.wait(0.1)
	end

	if v18[p] ~= "idle" then
		return
	end

	v18[p] = "loading"
	local lastTime = os.clock()
	local v20 = v5 and v5[p]
	local v21 = nil
	local set = {}

	if v20 and v20.skin then
		local v22 = {}
		local success, result4 = pcall(function()
			return KitSheet.buildMap(function(p2: string, flag3: boolean?)
				if not flag3 then
					return nil
				end

				local success, result4 = pcall(function()
					return AssetService:CreateEditableMeshAsync(Content.fromUri("rbxassetid://" .. v20.skin[p2]))
				end)

				if success and result4 then
					table.insert(v22, result4)
					return result4
				end

				set[p2] = true
				warn("[ClubKits] " .. v19[p] .. " can't be drawn on " .. p2 .. ": " .. tostring(result4))
				return nil
			end, v20.sheet, Painter.MAP_BUDGET, v20)
		end)

		for _, v23 in v22 do
			v23:Destroy()
		end

		if success then
			v21 = result4
		else
			warn("[ClubKits] " .. v19[p] .. " can't be drawn on this screen: " .. tostring(result4))
		end
	end

	if p == "sleeves" then
		v11 = v21

		if v21 then
			for k, v22 in v20.skin do
				if not set[k] then
					v8[k] = "rbxassetid://" .. v22
				end
			end
		end

		v10.sleeveMap = os.clock() - lastTime
	else
		if next(set) ~= nil then
			v21 = nil
		end

		v12 = v21
		v10.shortsMap = os.clock() - lastTime
	end

	v18[p] = v21 and "ready" or "none"
end

local function ensure(): boolean
	while status == "loading" do
		task.wait(0.1)
	end

	if status == "ready" then
		return true
	elseif status == "broken" then
		return false
	end

	status = "loading"
	local success, result4 = pcall(load)

	if success then
		status = "ready"
		return true
	end

	status = "broken"
	broken = tostring(result4)
	warn("[ClubKits] kits can't be drawn on this screen: " .. broken)
	return false
end

local function textured(p, textureContent) -- 2 equivalent calls inferred from this helper
	p.TextureContent = textureContent
end

local fn5

local function paintOn(data, p: string, instance, instance2, p2)
	if data.shown[instance2] == p2 or not instance.Parent and typeof(data.key) == "Instance" then
		return
	end

	local v20 = data.own[instance2]

	if not v20 then
		v20 = {
			sa = instance2:FindFirstChildOfClass("SurfaceAppearance") or false,
			material = instance2.Material
		}
		data.own[instance2] = v20
	end

	local success, result4 = pcall(function()
		textured(instance2, Content.fromObject(p2)) -- inferred equivalent call
		instance2.Material = Painter.MATERIAL

		if v20.sa then
			v20.sa.Parent = nil
		end

		data.shown[instance2] = p2
	end)

	if not success then
		warn("[ClubKits] couldn't put a kit on " .. p .. ": " .. tostring(result4))
	end
end

local function sleeveOff(p, p2) -- 2 equivalent calls inferred from this helper
	p.shown[p2] = nil
	fn5(p2, p.own[p2])
	p.own[p2] = nil
end

local function pieceOff(data, instance, childName: string) -- 2 equivalent calls inferred from this helper
	local part = instance:FindFirstChild(childName)

	if part and part:IsA("BasePart") then
		data.shown[part] = nil
		data.own[part] = nil
		data.pieces[part] = nil
		pieceGone(instance, part)
	end
end

local function wearPart(data, k: string, part, data2)
	local img = data2.img

	if not img then
		return
	end

	if BodyLook.isPiece(part) then
		if part.Name == BodyLook.LONG_SHORTS and data2.shorts and data2.shortsImg then
			paintOn(data, k, part, part, data2.shortsImg)
		end
	else
		local v20 = canvas(k, part)

		if v20 then
			paintOn(data, k, part, v20, img)
		end

		local name = v16[k]

		if name and v20 and part.Name == k then
			local v21

			if name == BodyLook.LONG_SHORTS then
				if data2.shorts == true then
					v21 = data2.shortsImg ~= nil
				else
					v21 = false
				end
			else
				v21 = data2.lowSocks == true
			end

			if v21 then
				local v22 = stylePiece(part, name)

				if v22 then
					data.pieces[v22] = true

					if name == BodyLook.LONG_SHORTS then
						paintOn(data, k, part, v22, data2.shortsImg)
					end
				end
			elseif part:FindFirstChild(name) then
				pieceOff(data, part, name) -- inferred equivalent call
			end
		end

		local v21 = skinCanvas(k, part)

		if v21 then
			if data2.long and data2.sleeve then
				paintOn(data, k, part, v21, data2.sleeve)
			elseif data.own[v21] then
				sleeveOff(data, v21) -- inferred equivalent call
			end
		end
	end
end

local function showOn(p, p2) -- 2 equivalent calls inferred from this helper
	for k, part in p.parts do
		wearPart(p, k, part, p2)
	end
end

fn5 = function(parent, p)
	if parent.Parent then
		pcall(function()
			local v20 = templateOf(parent)
			textured(parent, Content.none) -- inferred equivalent call

			if p and p.sa then
				p.sa.Parent = parent
			else
				local surfaceAppearance = not parent:FindFirstChildOfClass("SurfaceAppearance")
					and v20
					and v20:FindFirstChildOfClass("SurfaceAppearance")

				if surfaceAppearance then
					local clone = surfaceAppearance:Clone()
					clone.Parent = parent
				end
			end

			local parent2 = parent
			local material

			if p then
				material = p.material
			else
				material = if v20 then v20.Material else parent.Material
			end

			parent2.Material = material
		end)
	elseif p and p.sa then
		p.sa:Destroy()
	end
end

local function takeOff(data)
	table.clear(data.shown)

	for k, v20 in data.own do
		if not data.pieces[k] then
			fn5(k, v20)
		end
	end

	table.clear(data.own)

	for k in data.pieces do
		local parent = k.Parent

		if parent and parent:IsA("BasePart") then
			pieceGone(parent, k)
		end
	end

	table.clear(data.pieces)
end

local function prune(data)
	local set = {}

	for k, part in data.parts do
		local v20 = canvas(k, part)

		if v20 then
			set[v20] = true
		end

		local v21 = skinCanvas(k, part)

		if v21 then
			set[v21] = true
		end

		local v22 = v16[k]
		local part2

		if v22 then
			part2 = part:FindFirstChild(v22)
		end

		if part2 and part2:IsA("BasePart") and data.pieces[part2] then
			set[part2] = true
		end

		if BodyLook.isPiece(part) then
			set[part] = true
		end
	end

	for k, v20 in data.own do
		if set[k] then
			continue
		end

		data.shown[k] = nil

		if not data.pieces[k] then
			fn5(k, v20)
		end

		data.own[k] = nil
	end

	for k in data.pieces do
		if set[k] then
			continue
		end

		data.pieces[k] = nil
		data.shown[k] = nil
		local parent = k.Parent

		if parent and parent:IsA("BasePart") then
			pieceGone(parent, k)
		end
	end
end

local function paintOf(unpackKit)
	local rgb = ClubKits.rgb(unpackKit, "a")
	local jointColor

	if ClubKits.champGold then
		jointColor = ClubKits.champGold(unpackKit.p) or nil
	end

	return {
		pattern = v4[unpackKit.p] or "plain",
		shirt = ClubKits.rgb(unpackKit, "s"),
		accent = rgb,
		shorts = ClubKits.rgb(unpackKit, "h"),
		socks = ClubKits.rgb(unpackKit, "k"),
		long = ClubKits.has(unpackKit, ClubKits.LONG_SLEEVES),
		sockStyle = type(unpackKit.l) ~= "number" and 0 or bit32.band(
			unpackKit.l,
			ClubKits.LOW_SOCKS + ClubKits.PATTERN_SOCKS
		),
		trim = false,
		trimColor = jointColor or rgb,
		jointColor = jointColor
	}
end

Painter.paintOf = paintOf

local function designFor(design: string)
	local v20 = v2[design]

	if v20 then
		return v20
	end

	local unpackKit = ClubKits.unpackKit(design)
	local v21 = unpackKit and ClubKits.pattern(unpackKit.p)
	local paint

	if unpackKit then
		paint = paintOf(unpackKit)
	end

	local v22 = {
		key = design,
		paint = paint,
		moving = v21 ~= nil and v21.moving == true,
		state = unpackKit and "queued" or "bad",
		img = nil,
		anim = nil,
		sets = {},
		users = 0,
		lastUsed = os.clock(),
		failedAt = 0,
		long = unpackKit ~= nil and ClubKits.has(unpackKit, ClubKits.LONG_SLEEVES),
		styles = (not unpackKit or type(unpackKit.l) ~= "number") and 0 or bit32.band(unpackKit.l, ClubKits.STYLE_FLAGS)
	}

	v2[design] = v22
	return v22
end

local function countWhere(p: string) -- 6 equivalent calls inferred from this helper
	local count = 0

	for _, v20 in v2 do
		if v20.state == p then
			count += 1
		end
	end

	return count
end

local function camPos() -- 2 equivalent calls inferred from this helper
	local currentCamera = workspace.CurrentCamera
	return if currentCamera then currentCamera.CFrame.Position else nil
end

local function nearest(p)
	local v20 = camPos() -- inferred equivalent call

	if not v20 then
		return 0
	end

	local minMagnitude = 1e999

	for k in p.sets do
		local v21 = v3[k]

		if v21 and v21.near then
			return 0
		end

		local chest = v21 and (v21.parts.Chest or v21.parts.Pelvis)

		if chest and chest.Parent then
			minMagnitude = math.min(minMagnitude, (chest.Position - v20).Magnitude)
		end
	end

	return minMagnitude
end

local v20 = -1
local total = 0
local v21 = {}
local flag3 = false

local function budgetLeft(): boolean -- 3 equivalent calls inferred from this helper
	local v22 = time()

	if v22 ~= v20 then
		v20 = v22
		total = 0
	end

	return total < Painter.DRESS_BUDGET
end

local function dressNow(p, p2) -- 3 equivalent calls inferred from this helper
	local lastTime = os.clock()
	v21[p.key] = nil
	showOn(p, p2) -- inferred equivalent call
	fn(p)
	local _ = budgetLeft() -- inferred equivalent call
	total += os.clock() - lastTime
end

local function setDist(p) -- 1 equivalent call inferred from this helper
	if p.near then
		return 0
	end

	local v22 = camPos() -- inferred equivalent call
	local chest = p.parts.Chest or p.parts.Pelvis

	if v22 and chest and chest.Parent then
		return (chest.Position - v22).Magnitude
	end

	return 1e999
end

local function runWaiting() -- 2 equivalent calls inferred from this helper
	if flag3 then
		return
	end

	flag3 = true
	task.spawn(function()
		while next(v21) ~= nil do
			task.wait()
			local v22 = {}

			for k in v21 do
				local set = v3[k]
				local v23 = set and set.design and v2[set.design]

				if set and v23 and v23.state == "ready" and v23.img then
					local v24 = { set = set, d = v23, dist = setDist(set) } -- inferred equivalent call
					table.insert(v22, v24)
				else
					v21[k] = nil
				end
			end

			table.sort(v22, function(a, b): boolean
				return a.dist < b.dist
			end)

			for k, v23 in v22 do
				if k > 1 and not budgetLeft() then -- inferred equivalent call
					break
				end

				dressNow(v23.set, v23.d) -- inferred equivalent call
			end
		end

		flag3 = false
	end)
end

local function dress(p, p2) -- 1 equivalent call inferred from this helper
	if budgetLeft() then -- inferred equivalent call
		dressNow(p, p2) -- inferred equivalent call
	else
		v21[p.key] = true
		runWaiting() -- inferred equivalent call
	end
end

local function freeDesign(p) -- 4 equivalent calls inferred from this helper
	p.img = nil
	p.sleeve = nil
	p.shortsImg = nil
	p.anim = nil
	v2[p.key] = nil
end

local function freeIdle(flag4: boolean?)
	local now = os.clock()

	for _, v22 in v2 do
		if v22.users <= 0 and (flag4 or now - v22.lastUsed > Painter.KEEP) then
			freeDesign(v22) -- inferred equivalent call
		end
	end
end

local function maskKey(p: string, flag4: boolean) -- 4 equivalent calls inferred from this helper
	if flag4 then
		return p .. "+trim"
	end

	return p
end

local function storeOf(p: string?) -- 2 equivalent calls inferred from this helper
	if p == "sleeves" then
		return result
	elseif p == "longShorts" then
		return result2
	end

	return result3
end

local function keepMask(p: string, buf: buffer, p2: string?)
	local v22 = storeOf(p2) -- inferred equivalent call
	v22[p] = { buf = buf, used = os.clock() }
	local count = 0
	local v23 = 1e999
	local v24 = nil

	for k, v25 in v22 do
		count += 1

		if not (v25.used < v23) then
			continue
		end

		v23 = v25.used
		v24 = k
	end

	local v25

	if p2 == "sleeves" then
		v25 = Painter.MAX_SLEEVE_MASKS
	elseif p2 == "longShorts" then
		v25 = Painter.MAX_SHORTS_MASKS
	else
		v25 = Painter.MAX_MASKS
	end

	if v25 < count and v24 then
		v22[v24] = nil
	end

	fn2()
end

local function maskFor(paint, p: number, p2: string?)
	local trim = paint.trim ~= false
	local v22 = (p2 ~= nil or type(paint.sockStyle) ~= "number") and 0 or paint.sockStyle
	local v23 = maskKey(paint.pattern, trim) .. (v22 == 0 and "" or "+socks" .. v22) -- inferred equivalent call
	local v24 = storeOf(p2) -- inferred equivalent call
	local v25 = v24[v23]

	if v25 then
		v25.used = os.clock()
		return v25.buf
	end

	local v26

	if v22 ~= 0 then
		v26 = maskFor({ pattern = paint.pattern, trim = paint.trim }, p)
	end

	local lastTime = os.clock()
	local mask = KitSheet.mask
	local pattern = paint.pattern
	local v27

	if p2 == "sleeves" then
		v27 = v11
	else
		v27 = if p2 == "longShorts" then v12 else v9
	end

	local buf = mask(pattern, trim, v27, p, nil, v22, v26)

	v10.masks += 1
	v10.maskTotal += os.clock() - lastTime
	local v28 = v24[v23]

	if v28 then
		v28.used = os.clock()
		return v28.buf
	end

	keepMask(v23, buf, p2)
	return buf
end

local function forPreview(p): boolean -- 3 equivalent calls inferred from this helper
	for k in p.sets do
		local v22 = v3[k]

		if v22 and v22.near then
			return true
		end
	end

	return false
end

local function animRoom(state): boolean
	local count = 0
	local v22 = nil
	local v23 = -1
	local v24 = nil
	local v25 = forPreview(state) -- inferred equivalent call

	for _, v26 in v2 do
		if not (v26 ~= state and (v26.anim or v26.building)) then
			continue
		end

		count += 1

		if not v26.anim then
			continue
		end

		if v26.users <= 0 then
			if not v22 or v26.lastUsed < v22.lastUsed then
				v22 = v26
			end
		elseif v25 and not forPreview(v26) then -- inferred equivalent call
			local v27 = nearest(v26)

			if v23 < v27 then
				v24 = v26
				v23 = v27
			end
		end
	end

	if count < Painter.MAX_MOVING then
		return true
	end

	local v26 = v22 or v24

	if not v26 then
		return false
	end

	v26.anim = nil
	return true
end

local function needAnim(state, result4: buffer?)
	if not state.moving or state.anim or state.building or state.state ~= "ready" or not animRoom(state) then
		return
	end

	state.building = true
	v13 += 1
	local lastTime = os.clock()
	local success, result5 = pcall(function()
		local v22 = result4 or KitSheet.paint(state.paint, maskFor(state.paint, Painter.BUDGET), v9, Painter.BUDGET)
		return KitAnim.build(state.paint, v9, v22, Painter.BUDGET)
	end)

	v13 -= 1
	state.building = nil
	v10.animTotal += os.clock() - lastTime

	if not success then
		warn("[ClubKits] couldn't make the frames of " .. state.key .. ": " .. tostring(result5))
	elseif v2[state.key] == state and state.img then
		state.anim = result5
		fn3()
	end
end

local function paintDesign(state)
	state.state = "painting"

	if state.long then
		loadSheet("sleeves")
	end

	local styles = state.styles or 0
	state.shorts = bit32.btest(styles, ClubKits.LONG_SHORTS) and piecesHere(BodyLook.LONG_SHORTS)

	if state.shorts then
		loadSheet("longShorts")
		state.shorts = v12 ~= nil
	end

	state.lowSocks = bit32.btest(styles, ClubKits.LOW_SOCKS) and piecesHere(BodyLook.SOCK_SKIN)

	if state.paint then
		state.paint.sockStyle = (not state.lowSocks and 0 or ClubKits.LOW_SOCKS) + (not (bit32.btest(styles, ClubKits.PATTERN_SOCKS) and v5 and v5.sockTop) and 0 or ClubKits.PATTERN_SOCKS)
	end

	local lastTime = os.clock()
	local v22 = forPreview(state) -- inferred equivalent call
	local v23

	if v22 then
		v23 = math.max(Painter.NEAR_BUDGET, Painter.BUDGET)
	else
		v23 = Painter.BUDGET
	end

	local v24 = nil
	local v25 = nil
	local success, result4 = pcall(function()
		local v26 = maskFor(state.paint, v23)
		local lastTime2 = os.clock()
		local v27 = KitSheet.paint(state.paint, v26, v9, v23)
		v10.paints += 1
		v10.paintTotal += os.clock() - lastTime2

		if state.long and v11 then
			v24 = KitSheet.paint(state.paint, maskFor(state.paint, v23, "sleeves"), v11, v23)
		end

		if state.shorts and v12 then
			v25 = KitSheet.paint(state.paint, maskFor(state.paint, v23, "longShorts"), v12, v23)
		end

		return v27
	end)

	if success then
		local success2, result5 = pcall(function()
			return AssetService:CreateEditableImage({ Size = Vector2.new(v9.N, v9.N) })
		end)

		if success2 and result5 then
			result5:WritePixelsBuffer(Vector2.zero, result5.Size, result4)

			local sleeve = nil

			if v24 then
				local success3, result6 = pcall(function()
					return AssetService:CreateEditableImage({ Size = Vector2.new(v11.N, v11.N) })
				end)

				if success3 and result6 then
					result6:WritePixelsBuffer(Vector2.zero, result6.Size, v24)
					sleeve = result6
				end
			end

			local shortsImg = nil

			if v25 then
				local success3, result6 = pcall(function()
					return AssetService:CreateEditableImage({ Size = Vector2.new(v12.N, v12.N) })
				end)

				if success3 and result6 then
					result6:WritePixelsBuffer(Vector2.zero, result6.Size, v25)
					shortsImg = result6
				end
			end

			v10.bakes += 1
			v10.bakeTotal += os.clock() - lastTime

			if v2[state.key] == state then
				state.img = result5
				state.sleeve = sleeve
				state.shortsImg = shortsImg
				state.freshAt = os.clock()
				state.state = "ready"

				for k in state.sets do
					local v26 = v3[k]

					if v26 and v26.design == state.key then
						v21[k] = true
					end
				end

				runWaiting() -- inferred equivalent call

				if Painter.onPainted then
					task.spawn(Painter.onPainted, state.key)
				end

				needAnim(state, result4)
			else
				result5:Destroy()

				if sleeve then
					sleeve:Destroy()
				end

				if shortsImg then
					shortsImg:Destroy()
				end
			end
		else
			local now = os.clock()
			state.state = "failed"
			state.failedAt = now
		end
	else
		warn("[ClubKits] couldn't paint " .. state.key .. ": " .. tostring(result4))
		local now = os.clock()
		state.state = "failed"
		state.failedAt = now
	end
end

local function nextDesign()
	local now = os.clock()
	local v22 = 1e999
	local design = nil

	for _, v23 in v2 do
		if v23.state == "failed" and v23.users > 0 and now - v23.failedAt > Painter.RETRY then
			v23.state = "queued"
		end

		if not (v23.state == "queued" and v23.users > 0) then
			continue
		end

		local v24 = nearest(v23)

		if not (v24 < v22 or not design) then
			continue
		end

		design = v23
		v22 = v24
	end

	return design
end

local function work() -- 3 equivalent calls inferred from this helper
	if flag then
		return
	end

	flag = true
	task.spawn(function()
		local slicer = KitSheet.slicer(Painter.BUDGET)

		while true do
			local v22 = nextDesign()

			if not (v22 and ensure()) then
				break
			end

			local count = countWhere("ready") -- inferred equivalent call

			if Painter.MAX_DESIGNS <= count then
				os.clock()

				for _, v23 in v2 do
					if v23.users <= 0 then
						freeDesign(v23) -- inferred equivalent call
					end
				end

				local count2 = countWhere("ready") -- inferred equivalent call

				if Painter.MAX_DESIGNS <= count2 then
					break
				end
			end

			paintDesign(v22)
			slicer()
		end

		flag = false
	end)
end

local function busy(): boolean -- 2 equivalent calls inferred from this helper
	if flag or v13 > 0 then
		return true
	end

	for _, v22 in v2 do
		if v22.state == "queued" and v22.users > 0 then
			return true
		end
	end

	return false
end

local function listed(p: string): boolean -- 3 equivalent calls inferred from this helper
	for _, v22 in v14 do
		if maskKey(v22.pattern, v22.trim) == p then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function prep() -- 1 equivalent call inferred from this helper
	if flag2 then
		return
	end

	flag2 = true
	task.spawn(function()
		while v14[1] do
			if status == "broken" then
				table.clear(v14)
				break
			end

			if status == "ready" and not busy() then -- inferred equivalent call
				local v22 = v14[1]
				local v23 = maskKey(v22.pattern, v22.trim) -- inferred equivalent call

				if result3[v23] then
					table.remove(v14, 1)
				else
					local success, result4 = pcall(
						KitSheet.mask,
						v22.pattern,
						v22.trim,
						v9,
						Painter.PREP_BUDGET,
						function(): boolean
							while busy() do -- inferred equivalent call
								task.wait()
							end

							return not listed(v23) -- inferred equivalent call
						end
					)

					local index = table.find(v14, v22)

					if success then
						if result4 then
							if index then
								table.remove(v14, index)
							end

							if result3[v23] then
								result3[v23].used = os.clock()
							else
								v10.prepped += 1
								keepMask(v23, result4)
							end
						end
					else
						warn("[ClubKits] couldn't make the mask of " .. v23 .. ": " .. tostring(result4))

						if index then
							table.remove(v14, index)
						end
					end
				end

				continue
			end

			if status == "idle" then
				task.spawn(ensure)
			end

			task.wait(0.2)
		end

		flag2 = false
	end)
end

local function unuse(p, p2: string?) -- 3 equivalent calls inferred from this helper
	local v22 = p2 and v2[p2]

	if v22 and v22.sets[p.key] then
		v22.sets[p.key] = nil
		v22.users -= 1
		v22.lastUsed = os.clock()
	end
end

fn = function(state)
	local hold = state.hold
	state.hold = nil

	if hold and hold ~= state.design then
		unuse(state, hold) -- inferred equivalent call
	end
end

local function leave(p) -- 2 equivalent calls inferred from this helper
	local design = p.design
	p.design = nil
	unuse(p, design) -- inferred equivalent call
	fn(p)
end

local function drop(p) -- 2 equivalent calls inferred from this helper
	local v22 = v3[p]

	if not v22 then
		return
	end

	v3[p] = nil
	v21[p] = nil

	if v22.gone then
		v22.gone:Disconnect()
		v22.gone = nil
	end

	leave(v22) -- inferred equivalent call
end

function Painter.wear(instance, parts, design: string, p)
	local v22 = v3[instance]

	if not v22 then
		v22 = {
			key = instance,
			design = nil,
			parts = parts,
			own = {},
			shown = {},
			pieces = {}
		}
		v3[instance] = v22

		if typeof(instance) == "Instance" then
			v22.gone = instance.Destroying:Connect(function()
				drop(instance) -- inferred equivalent call
			end)
		end

		fn2()
	end

	v22.parts = parts
	v22.near = p and p.near and true or nil
	prune(v22)

	if v22.design == design and v2[design] then
		local v23 = v2[design]

		if v23 and v23.state == "ready" then
			for k, part in parts do
				wearPart(v22, k, part, v23)
			end
		end
	else
		local v23 = v22.design and v2[v22.design]

		if p and p.keep and v23 and v23.state == "ready" and next(v22.shown) ~= nil then
			fn(v22)
			v22.hold = v22.design
			v22.design = nil
		elseif p and p.keep and v22.hold and v2[v22.hold] then
			local design2 = v22.design
			v22.design = nil
			unuse(v22, design2) -- inferred equivalent call
		else
			leave(v22) -- inferred equivalent call
		end

		local v24 = designFor(design)
		v22.design = design

		if not v24.sets[instance] then
			v24.sets[instance] = true
			v24.users += 1
		end

		v24.lastUsed = os.clock()

		if v24.state == "ready" then
			if next(v22.shown) == nil then
				dress(v22, v24) -- inferred equivalent call
			else
				dressNow(v22, v24) -- inferred equivalent call
			end

			if v24.moving and not (v24.anim or v24.building) then
				task.spawn(needAnim, v24, nil)
			end
		else
			if not v22.hold then
				takeOff(v22)
			end

			if v24.state == "queued" then
				work() -- inferred equivalent call
			end
		end
	end
end

Painter.drop = drop

function Painter.warm()
	if status == "idle" then
		task.spawn(ensure)
	end
end

function Painter.prepare(p: string)
	Painter.wear("prepare:" .. p, {}, p, { near = true })
end

function Painter.state(p: string)
	if status == "broken" then
		return "broken"
	end

	local v22 = v2[p]
	return if v22 then v22.state else nil
end

function Painter.prepareMasks(items, trim: boolean, p: number?)
	table.clear(v14)
	local function add(p2: number, trim2: boolean) -- 2 equivalent calls inferred from this helper
		local pattern = v4[p2]

		if pattern and not listed(maskKey(pattern, trim2)) then -- inferred equivalent call
			table.insert(v14, { pattern = pattern, trim = trim2 })
		end
	end

	for k, item in items do
		add(item, trim) -- inferred equivalent call

		if k == 1 and p then
			add(p, not trim) -- inferred equivalent call
		end
	end

	if v14[1] then
		prep() -- inferred equivalent call
	end
end

function Painter.forget(p)
	local v22 = v3[p]

	if not v22 then
		return
	end

	drop(p) -- inferred equivalent call
	takeOff(v22)
end

function Painter.wearing(p): boolean
	return v3[p] ~= nil
end

local function painted(part) -- 3 equivalent calls inferred from this helper
	return part ~= nil and part:IsA("MeshPart") and part.TextureContent.SourceType == Enum.ContentSourceType.Object
end

function Painter.shows(part)
	return Painter.MESHES[part.Name] ~= nil and (painted(part) or painted(BodyLook.of(part))) -- inferred equivalent call
end

function Painter.addPieces(instance, p: string)
	local unpackKit = ClubKits.unpackKit(p)

	if not unpackKit or BodyLook.kind(instance) ~= "Kit" then
		return 0
	end

	local count = 0

	for childName, v22 in v16 do
		local v23

		if v22 == BodyLook.LONG_SHORTS then
			v23 = ClubKits.LONG_SHORTS
		else
			v23 = ClubKits.LOW_SOCKS
		end

		local part = instance:FindFirstChild(childName)

		if not (ClubKits.has(unpackKit, v23) and part and part:IsA("BasePart") and BodyLook.of(part)) then
			continue
		end

		if not stylePiece(part, v22) then
			continue
		end

		count += 1
	end

	return count
end

function Painter.sweep(instance)
	local count = 0

	for _, childName in Painter.PARTS do
		local part = instance:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		for _, childName2 in BodyLook.PIECES do
			local child = part:FindFirstChild(childName2)

			if not child then
				continue
			end

			pieceGone(part, child)
			count += 1
		end

		local v22 = { part }

		for _, v23 in { BodyLook.of(part), BodyLook.skinOf(part) } do
			if v23 then
				table.insert(v22, v23)
			end
		end

		for _, v23 in v22 do
			if not painted(v23) then -- inferred equivalent call
				continue
			end

			fn5(v23, nil)
			count += 1
		end
	end

	return count
end

function Painter.designOf(p)
	local v22 = v3[p]
	return if v22 then v22.design else nil
end

local function away(p): boolean
	if typeof(p.key) == "Instance" then
		return not p.key:IsDescendantOf(game)
	end

	for _, part in p.parts do
		if part:IsDescendantOf(game) then
			return false
		end
	end

	return true
end

local flag4 = false
fn2 = function()
	if flag4 then
		return
	end

	flag4 = true
	task.spawn(function()
		while
			next(v3) ~= nil
			or next(v2) ~= nil
			or next(result3) ~= nil
			or next(result) ~= nil
			or next(result2) ~= nil
		do
			task.wait(5)
			local now = os.clock()

			for k, v22 in result3 do
				if not (now - v22.used > Painter.MASK_KEEP) or listed(k) then -- inferred equivalent call
					continue
				end

				result3[k] = nil
			end

			for k, v22 in result do
				if now - v22.used > Painter.MASK_KEEP then
					result[k] = nil
				end
			end

			for k, v22 in result2 do
				if now - v22.used > Painter.MASK_KEEP then
					result2[k] = nil
				end
			end

			for k, v22 in v3 do
				if away(v22) then
					v22.outSince = v22.outSince or now

					if now - v22.outSince > Painter.OUT_FOR then
						Painter.forget(k)
					end
				else
					v22.outSince = nil
				end
			end

			freeIdle(false)

			if nextDesign() then
				work() -- inferred equivalent call
			end

			for _, v22 in v2 do
				if not v22.moving or (v22.anim or v22.building) or v22.state ~= "ready" then
					continue
				end

				if not (v22.users > 0 and nearest(v22) <= Painter.MOVE_NEAR) then
					continue
				end

				task.spawn(needAnim, v22, nil)
			end
		end

		flag4 = false
	end)
end

local v22 = 0
local v23 = 0
local heartbeatConnection = nil
local function animate(p: number)
	v23 += p
	local v24 = 1 / KitAnim.FPS

	if v23 < v24 then
		return
	end

	v23 %= v24
	v22 = v22 % KitAnim.FRAMES + 1
	local v25 = {}
	local v26 = false

	for _, v27 in v2 do
		if not (v27.anim and v27.img) then
			continue
		end

		v26 = true

		if not (v27.users > 0) then
			continue
		end

		local dist = nearest(v27)

		if dist <= Painter.MOVE_NEAR then
			table.insert(v25, { d = v27, dist = dist })
		end
	end

	if v26 or not heartbeatConnection then
		if #v25 == 0 then
			return
		end

		table.sort(v25, function(a, b): boolean
			return a.dist < b.dist
		end)

		for i = 1, math.min(#v25, Painter.MAX_MOVING) do
			local d = v25[i].d
			pcall(KitAnim.show, d.img, d.anim, v22)
		end
	else
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end
fn3 = function()
	if not heartbeatConnection then
		heartbeatConnection = RunService.Heartbeat:Connect(animate)
	end
end

local function gone(p): boolean -- 6 equivalent calls inferred from this helper
	if p == nil then
		return true
	end

	local success, result4 = pcall(function()
		return p.Size
	end)

	return not success or typeof(result4) ~= "Vector2" or result4.X <= 1
end

local function showing(p) -- 1 equivalent call inferred from this helper
	local success, result4 = pcall(function()
		return p.TextureContent.Object
	end)
	return if success then result4 else nil
end

local function repaint(p)
	p.img = nil
	p.sleeve = nil
	p.shortsImg = nil
	p.anim = nil
	p.state = "queued"

	for k in p.sets do
		local v24 = v3[k]

		if not v24 then
			continue
		end

		v21[k] = nil
		takeOff(v24)
		fn(v24)
	end

	work() -- inferred equivalent call
end

function Painter.heal()
	local v24 = {}
	local function note(p: string) -- 7 equivalent calls inferred from this helper
		v24[p] = (v24[p] or 0) + 1
	end

	if status ~= "ready" then
		return v24
	end

	local v25 = {}

	for _, v26 in v2 do
		if v26.state ~= "ready" then
			continue
		end

		if gone(v26.img) then -- inferred equivalent call
			table.insert(v25, v26)
		else
			local shortsImg, v27, success, result4

			if v26.sleeve == nil then
				if v26.shortsImg ~= nil then
					shortsImg = v26.shortsImg

					if shortsImg == nil then
						v27 = true
					else
						local v28 = shortsImg
						success, result4 = pcall(function()
							return v28.Size
						end)

						v27 = not success or typeof(result4) ~= "Vector2" or result4.X <= 1
					end

					if v27 then
						table.insert(v25, v26)
					end
				end
			elseif gone(v26.sleeve) then -- inferred equivalent call
				table.insert(v25, v26)
			elseif v26.shortsImg ~= nil then
				shortsImg = v26.shortsImg

				if shortsImg == nil then
					v27 = true
				else
					local v28 = shortsImg
					success, result4 = pcall(function()
						return v28.Size
					end)

					v27 = not success or typeof(result4) ~= "Vector2" or result4.X <= 1
				end

				if v27 then
					table.insert(v25, v26)
				end
			end
		end
	end

	for _, v26 in v25 do
		note("sheet gone") -- inferred equivalent call

		if v2[v26.key] ~= v26 then
			continue
		end

		if v26.users > 0 then
			repaint(v26)
		else
			freeDesign(v26) -- inferred equivalent call
		end
	end

	local v26 = {}

	for k, v27 in v3 do
		if v21[k] or away(v27) then
			continue
		end

		local v28

		if v27.design then
			v28 = v2[v27.design]
		end

		if v27.design and not v28 then
			table.insert(v26, v27)
		else
			local v29

			if v27.hold then
				v29 = v2[v27.hold]
			end

			local v30 = nil

			if v28 and v28.state == "ready" and v28.img then
				v30 = v28
			elseif v29 and v29.state == "ready" and v29.img then
				v30 = v29
			end

			for k2, part in v27.parts do
				local v31 = {}
				local v32 = canvas(k2, part)

				if v32 then
					table.insert(v31, v32)
				end

				local v35 = skinCanvas(k2, part)

				if v35 and (v27.shown[v35] or v30 and v30.long and v30.sleeve) then
					table.insert(v31, v35)
				end

				local v36 = nil
				local v37 = v16[k2]

				if v37 and v32 and v30 and part.Parent and part.Name == k2 then
					local part2 = part:FindFirstChild(v37)
					local v38

					if part2 == nil then
						v38 = false
					else
						v38 = part2:IsA("BasePart")
					end

					local v39

					if v37 == BodyLook.LONG_SHORTS then
						if v30.shorts == true then
							v39 = v30.shortsImg ~= nil
						else
							v39 = false
						end
					else
						v39 = v30.lowSocks == true
					end

					if v39 and not v38 then
						wearPart(v27, k2, part, v30)
						note("style piece missing") -- inferred equivalent call
					elseif v38 and not v39 then
						pieceOff(v27, part, v37) -- inferred equivalent call
						note("style piece off") -- inferred equivalent call
					elseif v38 and v37 == BodyLook.LONG_SHORTS then
						table.insert(v31, part2)
						v36 = part2
					end
				end

				for _, v38 in v31 do
					if not (part.Parent and v38.Parent) then
						continue
					end

					local v39 = v27.shown[v38]

					if v30 then
						if v38 == v35 and not (v30.long and v30.sleeve) then
							sleeveOff(v27, v38) -- inferred equivalent call
							note("sleeve off") -- inferred equivalent call
						else
							local v40

							if v38 == v35 then
								v40 = v30.sleeve
							elseif v38 == v36 then
								v40 = v30.shortsImg
							else
								v40 = v30.img
							end

							local v41 = nil
							local v42

							if v39 == nil then
								v42 = "part undressed"
							elseif v39 == v40 then
								local result4 = showing(v38) -- inferred equivalent call

								if result4 == nil or result4 ~= v40 then
									v42 = "texture replaced"
								elseif v38:FindFirstChildOfClass("SurfaceAppearance") then
									v42 = "own look back"
								elseif v38.Material ~= Painter.MATERIAL then
									v42 = "material changed"
								else
									v42 = v41
								end
							else
								v42 = "old sheet"
							end

							if v42 then
								v27.shown[v38] = nil
								local v43 = v27.own[v38]
								local surfaceAppearance = v38:FindFirstChildOfClass("SurfaceAppearance")

								if v43 and surfaceAppearance and v43.sa ~= surfaceAppearance then
									v43.sa = surfaceAppearance
								end

								wearPart(v27, k2, part, v30)
								note(v42) -- inferred equivalent call
							end
						end
					elseif v39 and gone(v39) then -- inferred equivalent call
						v27.shown[v38] = nil
						fn5(v38, v27.own[v38])
						v27.own[v38] = nil
						note("gone sheet off") -- inferred equivalent call
					end
				end
			end
		end
	end

	for _, v27 in v26 do
		local design = v27.design

		if not (design and v3[v27.key] == v27) then
			continue
		end

		note("design let go") -- inferred equivalent call
		Painter.wear(v27.key, v27.parts, design, v27.near and { near = true } or nil)
	end

	return v24
end

local function refresh(state): boolean
	local img = state.img

	if state.state ~= "ready" or not img then
		return false
	end

	if gone(img) then -- inferred equivalent call
		return false
	end

	local function copy(object)
		local pixelsBuffer = object:ReadPixelsBuffer(Vector2.zero, object.Size)
		local editableImage = AssetService:CreateEditableImage({ Size = object.Size })
		editableImage:WritePixelsBuffer(Vector2.zero, editableImage.Size, pixelsBuffer)
		return editableImage
	end

	local success, result4 = pcall(copy, img)

	if not (success and result4) then
		return false
	end

	local sleeve = state.sleeve

	if sleeve and not gone(sleeve) then -- inferred equivalent call
		local success2, result5 = pcall(copy, sleeve)

		if success2 and result5 then
			state.sleeve = result5
		end
	end

	local shortsImg = state.shortsImg

	if shortsImg and not gone(shortsImg) then -- inferred equivalent call
		local success2, result5 = pcall(copy, shortsImg)

		if success2 and result5 then
			state.shortsImg = result5
		end
	end

	state.img = result4
	state.freshAt = os.clock()

	for k in state.sets do
		local v24 = v3[k]

		if not v24 or v21[k] then
			continue
		end

		local flag5 = false

		for k2, v25 in v24.shown do
			if not (v25 == img or sleeve ~= nil and v25 == sleeve or shortsImg ~= nil and v25 == shortsImg) then
				continue
			end

			v24.shown[k2] = nil
			flag5 = true
		end

		if flag5 then
			showOn(v24, state) -- inferred equivalent call
		end
	end

	return true
end

function Painter.refreshDue(p: number)
	if status ~= "ready" or p <= 0 then
		return nil
	end

	local now = os.clock()
	local v24 = nil

	for _, v25 in v2 do
		if not (v25.state == "ready" and v25.img and v25.users > 0 and p <= now - (v25.freshAt or 0)) then
			continue
		end

		if not (not v24 or (v25.freshAt or 0) < (v24.freshAt or 0)) then
			continue
		end

		v24 = v25
	end

	return if v24 and refresh(v24) then v24.key else nil
end

function Painter.refresh(p: string)
	local v24 = v2[p]
	return v24 ~= nil and refresh(v24)
end

function Painter.freeAll()
	os.clock()

	for _, v24 in v2 do
		if v24.users <= 0 then
			freeDesign(v24) -- inferred equivalent call
		end
	end

	table.clear(result3)
	table.clear(result)
	table.clear(result2)
end

function Painter.stats()
	local count = 0
	local total2 = 0
	local count2 = 0
	local count3 = 0
	local count4 = 0
	local total3 = 0

	for _, v24 in v2 do
		count += 1

		if v24.img then
			total2 += v9.N * v9.N * 4 / 1024
		end

		if v24.sleeve and v11 then
			count2 += 1
			total2 += v11.N * v11.N * 4 / 1024
		end

		if v24.shortsImg and v12 then
			count3 += 1
			total2 += v12.N * v12.N * 4 / 1024
		end

		if not v24.anim then
			continue
		end

		count4 += 1
		total3 += v24.anim.bytes / 1024
	end

	local count5 = 0

	for _ in v3 do
		count5 += 1
	end

	local v24 = {}
	v24.status = status
	v24.broken = broken
	v24.body = v5 and (v5.meshes and "look" or "old") or nil
	v24.designs = count
	v24.ready = countWhere("ready") -- inferred equivalent call
	v24.queued = countWhere("queued") -- inferred equivalent call
	v24.painting = countWhere("painting") + v13 -- inferred equivalent call
	v24.failed = countWhere("failed") -- inferred equivalent call
	v24.moving = count4
	v24.sets = count5
	v24.sheetsKB = math.floor(total2)
	v24.sleeves = count2
	v24.sleeveMapKB = not v11 and 0
		or math.floor((buffer.len(v11.pos) + buffer.len(v11.tex) + buffer.len(v11.pad) + 3 * v11.ncov) / 1024)
	local count6 = 0

	for _ in result do
		count6 += 1
	end

	v24.sleeveMasks = count6

	v24.animKB = math.floor(total3)
	v24.mapKB = not v9 and 0
		or math.floor((buffer.len(v9.pos) + buffer.len(v9.tex) + buffer.len(v9.pad) + 3 * v9.ncov) / 1024)
	v24.mapSeconds = v10.map
	v24.sleeveMapSeconds = v10.sleeveMap
	v24.sleeveMapState = v18.sleeves
	v24.longShorts = count3
	v24.shortsMapKB = not v12 and 0
		or math.floor((buffer.len(v12.pos) + buffer.len(v12.tex) + buffer.len(v12.pad) + 3 * v12.ncov) / 1024)
	v24.shortsMapSeconds = v10.shortsMap
	v24.shortsMapState = v18.longShorts
	local count7 = 0

	for _ in result2 do
		count7 += 1
	end

	v24.shortsMasks = count7
	local count8 = 0

	for _, v25 in v3 do
		for _ in v25.pieces do
			count8 += 1
		end
	end

	v24.pieces = count8

	v24.bakes = v10.bakes
	v24.bakeAvg = not (v10.bakes > 0) and 0 or v10.bakeTotal / v10.bakes
	v24.animSeconds = v10.animTotal
	local count9 = 0

	for _ in result3 do
		count9 += 1
	end

	v24.masks = count9
	local total4 = 0

	for _, v25 in result3 do
		total4 += buffer.len(v25.buf) / 1024
	end

	v24.maskKB = math.floor(total4)

	v24.masksMade = v10.masks
	v24.maskAvg = not (v10.masks > 0) and 0 or v10.maskTotal / v10.masks
	v24.paintAvg = not (v10.paints > 0) and 0 or v10.paintTotal / v10.paints
	v24.prepped = v10.prepped
	local count10 = 0

	for _ in v21 do
		count10 += 1
	end

	v24.dressWaiting = count10

	v24.prepLeft = #v14
	return v24
end

return Painter