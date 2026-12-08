local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local PlayerStats = require((Game:WaitForChild("PlayerStats")))
local Emotes = require((Game:WaitForChild("Emotes")))
local Locker = require((Game:WaitForChild("Locker")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local MannequinAnimation = Game:WaitForChild("MannequinAnimation")
local Skeleton = require((MannequinAnimation:WaitForChild("Skeleton")))
local ui = script.Parent:WaitForChild("UI")
local Window = require((ui:WaitForChild("Window")))
local Button = require((ui:WaitForChild("Button")))

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local ProLobbyView = script.Parent:FindFirstChild("ProLobbyView")
local module2

if ProLobbyView and ProLobbyView:IsA("ModuleScript") then
	module2 = require(ProLobbyView)
else
	module2 = nil
end

local v = nil
local v2 = nil

local CardSkins = script.Parent:FindFirstChild("CardSkins")
local cardSkins = Game:FindFirstChild("CardSkins")

if CardSkins and CardSkins:IsA("ModuleScript") and cardSkins and cardSkins:IsA("ModuleScript") then
	local success, result = pcall(require, CardSkins)
	local success2, result2 = pcall(require, cardSkins)

	if success and success2 then
		v2 = result2
		v = result
	else
		if success then
			result = result2
		end

		warn("[PlayerStats] card skins: " .. tostring(result))
	end
end

local Client = script:FindFirstAncestor("Client")
local LocalPlayer = Players.LocalPlayer

local PlayerStats2 = {}

local v3 = {
	"Locker",
	"Shop",
	"Clubs",
	"Ranked",
	"PlayMenu",
	"Settings",
	"TeamSelect",
	"MatchSummary"
}

local v4 = { "Card", "Playstyle" }

local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local v5 = {
	Bronze = "rbxassetid://110410004692826",
	Silver = "rbxassetid://95241957431463",
	Gold = "rbxassetid://88840774946349",
	Diamond = "rbxassetid://116104711095961"
}

local v6 = {
	Bronze = Color3.fromHex("E3A26A"),
	Silver = Color3.fromHex("E6EBEF"),
	Gold = Color3.fromHex("FCCD41"),
	Diamond = Color3.fromHex("9FF0FF")
}

local v7 = {
	Bronze = Color3.fromHex("D88A4E"),
	Silver = Color3.fromHex("CAD5DE"),
	Gold = Color3.fromHex("FFC440"),
	Diamond = Color3.fromHex("78E8FF")
}

local v8 = {
	Bronze = "BRONZE CARD",
	Silver = "SILVER CARD",
	Gold = "GOLD CARD",
	Diamond = "DIAMOND CARD"
}

local v9 = {
	{ min = 8, color = Color3.fromHex("2BFFAC") },
	{ min = 7, color = Color3.fromHex("B9F5C9") },
	{ min = 6, color = Color3.fromHex("FFE27A") },
	{ min = -1e999, color = Color3.fromHex("F7B5A6") }
}

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("2BFFAC")
local color3 = Color3.fromHex("FFF0D1")

local parts = MannequinRig.PARTS

local function at(instance, ...)
	for _, childName in { ... } do
		if not instance then
			return nil
		end

		instance = instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(p, text: string, ...)
	local label = at(p, ...)

	if label and label:IsA("TextLabel") and label.Text ~= text then
		label.Text = text
	end
end

local function commas(p: number) -- 14 equivalent calls inferred from this helper
	return (tostring((math.floor(p + 0.5))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function percent(p: number?) -- 4 equivalent calls inferred from this helper
	if p then
		return tostring((math.floor(p * 100 + 0.5))) .. "%"
	end

	return "-"
end

local function timeText(timePlayed: number) -- 1 equivalent call inferred from this helper
	local v10 = math.floor(timePlayed / 60)
	local v11 = v10 // 60

	if v11 > 0 then
		return commas(v11) .. "H " .. tostring(v10 % 60) .. "M" -- inferred equivalent call
	end

	return tostring(v10) .. "M"
end

local function untag(folder)
	for _, instance in { folder, unpack(folder:GetDescendants()) } do
		for _, tag in CollectionService:GetTags(instance) do
			CollectionService:RemoveTag(instance, tag)
		end
	end
end

local function inLobby(): boolean -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and character:GetAttribute("Team") == nil and LocalPlayer:GetAttribute("InTutorial") ~= true
end

local function onTouchScreen()
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return true
	end

	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		return result.Name == "Touch"
	end

	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local v10 = nil
local function getSkeleton()
	if v10 ~= nil then
		return v10 or nil
	end

	v10 = false
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		return nil
	end

	local clone = mannequin:Clone()
	local pelvis = clone:FindFirstChild("Pelvis")

	if not (pelvis and pelvis:IsA("BasePart")) then
		return nil
	end

	local root = Instance.new("Part")
	root.Name = "Root"
	root.CFrame = CFrame.new(pelvis.Position) * clone:GetPivot().Rotation
	root.Parent = clone
	local rootJointAttachment = Instance.new("Attachment")
	rootJointAttachment.Name = "RootJointAttachment"
	rootJointAttachment.Parent = root
	local rootJointAttachment2 = Instance.new("Attachment")
	rootJointAttachment2.Name = "RootJointAttachment"
	rootJointAttachment2.CFrame = pelvis.CFrame:ToObjectSpace(root.CFrame)
	rootJointAttachment2.Parent = pelvis
	local root2 = Instance.new("AnimationConstraint")
	root2.Name = "Root"
	root2.Attachment0 = rootJointAttachment
	root2.Attachment1 = rootJointAttachment2
	root2.IsKinematic = true
	root2.Parent = pelvis
	local success, result = pcall(Skeleton.new, clone, root)

	if success then
		v10 = result
		return result
	end

	warn("[PlayerStats] " .. tostring(result))
	return nil
end

local function trackOf(result)
	local v11 = {}
	local times = {}
	local vector3s = {}
	local pelvis = {}

	for _, joint in result.joints do
		v11[joint] = {}
	end

	for k, key in result.keys do
		times[k] = key[1]
		vector3s[k] = Vector3.new(key[2], key[3], key[4])
		pelvis[k] = { key[5], key[6], key[7], key[8] }

		for k2, joint in result.joints do
			local v12 = 9 + (k2 - 1) * 4
			v11[joint][k] = {
				key[v12],
				key[v12 + 1],
				key[v12 + 2],
				key[v12 + 3]
			}
		end
	end

	return {
		times = times,
		p = vector3s,
		pelvis = pelvis,
		q = v11,
		duration = times[#times]
	}
end

local v11 = nil
local function getLoop()
	if v11 ~= nil then
		return v11 or nil
	end

	v11 = false
	local tracks = script:FindFirstChild("Tracks")
	local cross = tracks and tracks:FindFirstChild("Cross")
	local skeleton = getSkeleton()

	if not (cross and cross:IsA("ModuleScript") and skeleton) then
		warn("[PlayerStats] no Cross loop: the card's player stands still")
		return nil
	end

	local success, result = pcall(require, cross)

	if not success or type(result) ~= "table" or type(result.keys) ~= "table" or type(result.period) ~= "number" then
		return nil
	end

	local v12 = trackOf(result)
	local v13 = type(result.pad) ~= "number" and 0 or result.pad
	local v14 = {
		count = math.max(1, (math.round(result.period * 20))),
		frames = {},
		make = function(p: number)
			local sample, v14, v15 = Emotes.sample(v12, v13 + p / 20)
			local solve = skeleton:solve({
				pelvis = skeleton:pelvisFrom(sample, v14),
				q = v15
			})
			local result2 = table.create(#parts, CFrame.identity)

			for k, part in parts do
				result2[k] = solve[part] or CFrame.identity
			end

			return result2
		end
	}

	v11 = v14
	return v14
end

local function frameOf(loop, p: number) -- 2 equivalent calls inferred from this helper
	local v12 = loop.frames[p]

	if not v12 then
		v12 = loop.make(p)
		loop.frames[p] = v12
	end

	return v12
end

local cframe = CFrame.Angles(0, -0.24434609527920614, 0)

local function currentLook()
	local loadout = {}
	local success, result = pcall(function()
		return Net:Invoke(Locker.LOAD)
	end)

	if success then
		local success2, result2 = pcall(Locker.clean, result)
		loadout = success2 and result2 or loadout
	end

	local character = LocalPlayer.Character
	local attributes = {}

	for _, v12 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v12 .. "Color")

		if typeof(attribute) == "Color3" then
			attributes[v12] = attribute
		end
	end

	local skin = character and character:GetAttribute("SkinColor")

	if typeof(skin) ~= "Color3" then
		skin = Locker.skin({})
	end

	return { loadout = loadout, colors = attributes, skin = skin }
end

local function lookOf(player)
	local character = player.Character
	local attributes = {}

	for _, v12 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character and character:GetAttribute(v12 .. "Color")

		if typeof(attribute) == "Color3" then
			attributes[v12] = attribute
		end
	end

	local skin = character and character:GetAttribute("SkinColor")

	if typeof(skin) ~= "Color3" then
		skin = Locker.skin({})
	end

	return { loadout = {}, colors = attributes, skin = skin, body = character }
end

local function lookKey(character)
	if not character then
		return ""
	end

	local v12 = {}

	for _, v13 in { "Kit", "Glove", "Boot", "Skin" } do
		local attribute = character:GetAttribute(v13 .. "Color")
		table.insert(v12, typeof(attribute) ~= "Color3" and "-" or attribute:ToHex())
	end

	for _, part in character:GetChildren() do
		local attribute = part:GetAttribute(Locker.WORN)

		if not (attribute ~= nil and part:IsA("BasePart")) then
			continue
		end

		local v13 = part.Name .. tostring(attribute) .. part.Color:ToHex() .. tostring(part.Size)

		if part:IsA("MeshPart") then
			v13 ..= part.MeshId
		end

		for _, surfaceAppearance in part:GetChildren() do
			if surfaceAppearance:IsA("SurfaceAppearance") then
				v13 ..= surfaceAppearance.Name .. surfaceAppearance.Color:ToHex()
			end
		end

		table.insert(v12, v13)
	end

	local head = character:FindFirstChild("Head")
	table.insert(v12, (tostring(head and head:GetAttribute(Locker.FACE_WORN))))
	table.sort(v12)
	return table.concat(v12, "|")
end

local function wearFrom(parent, body)
	for _, part in body:GetChildren() do
		if not (part:IsA("BasePart") and part:GetAttribute(Locker.WORN) ~= nil) then
			continue
		end

		local clone = part:Clone()
		local parts2 = { part }

		for _, part2 in part:GetDescendants() do
			if part2:IsA("BasePart") then
				table.insert(parts2, part2)
			end
		end

		local parts3 = { clone }

		for _, part2 in clone:GetDescendants() do
			if part2:IsA("BasePart") then
				table.insert(parts3, part2)
			end
		end

		for k, part3 in parts3 do
			local v12 = parts2[k]
			local weldConstraint = v12 and v12:FindFirstChildWhichIsA("WeldConstraint")
			local part0 = weldConstraint and weldConstraint.Part0
			local part2

			if part0 then
				part2 = parent:FindFirstChild(part0.Name)
			end

			local weldConstraint2 = part3:FindFirstChildWhichIsA("WeldConstraint")

			if v12 and part0 and part0:IsA("BasePart") and part2 and part2:IsA("BasePart") and weldConstraint2 then
				part3.CFrame = part2.CFrame * part0.CFrame:ToObjectSpace(v12.CFrame)
				weldConstraint2.Part0 = part2
				weldConstraint2.Part1 = part3
			elseif weldConstraint2 then
				weldConstraint2:Destroy()
			end

			part3.LocalTransparencyModifier = 0
		end

		clone.Parent = parent
	end

	local head = parent:FindFirstChild("Head")
	local head2 = body:FindFirstChild("Head")
	local surfaceAppearance = head2 and head2:FindFirstChildOfClass("SurfaceAppearance")

	if head and surfaceAppearance then
		for _, surfaceAppearance2 in head:GetChildren() do
			if surfaceAppearance2:IsA("SurfaceAppearance") then
				surfaceAppearance2:Destroy()
			end
		end

		local clone = surfaceAppearance:Clone()
		clone.Parent = head

		head:SetAttribute(Locker.FACE_WORN, head2:GetAttribute(Locker.FACE_WORN))
		local v12 = BodyLook.of(head)

		if v12 and head:IsA("BasePart") then
			BodyLook.syncFace(v12, head)
		end
	end
end

local function buildFigure(parent, data)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		return nil
	end

	local player = mannequin:Clone()
	player.Name = "Player"

	for _, descendant in player:GetDescendants() do
		if not (descendant:IsA("Constraint") or descendant:IsA("NoCollisionConstraint") or descendant:IsA("AnimationController") or descendant:IsA("JointInstance") or descendant:IsA("LuaSourceContainer")) then
			continue
		end

		descendant:Destroy()
	end

	MannequinRig.applyColors(player, data.colors)
	Locker.dressSkin(player, { Skin = data.skin:ToHex() })

	if data.body then
		wearFrom(player, data.body)
	else
		Locker.dress(player, data.loadout)
	end

	Locker.dressSkin(player, { Skin = data.skin:ToHex() })

	local parts2 = {}
	local slots = {}
	local v12 = {}

	for k, childName in parts do
		local part = player:FindFirstChild(childName)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		table.insert(parts2, part)
		table.insert(slots, k)
		v12[part] = #parts2
	end

	local riders = {}

	for _, part in player:GetDescendants() do
		if not part:IsA("BasePart") or v12[part] then
			continue
		end

		local weldConstraint = part:FindFirstChildWhichIsA("WeldConstraint")
		local v13 = weldConstraint and weldConstraint.Part0

		if not v13 and BodyLook.isLook(part) then
			v13 = part.Parent
		end

		local on

		if v13 then
			on = v12[v13]
		end

		if not (v13 and on) then
			continue
		end

		table.insert(parts2, part)
		table.insert(riders, {
			at = #parts2,
			on = on,
			offset = v13.CFrame:ToObjectSpace(part.CFrame)
		})
	end

	for _, descendant in player:GetDescendants() do
		if descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = false
		end
	end

	untag(player)

	local figure = Instance.new("WorldModel")
	figure.Name = "Figure"
	player.Parent = figure
	local camera = parent:FindFirstChild("Camera")

	if not camera then
		camera = Instance.new("Camera")
		camera.Name = "Camera"
		camera.Parent = parent
	end

	local function attr(attributeName: string, p: number) -- 3 equivalent calls inferred from this helper
		local attribute = parent:GetAttribute(attributeName)
		return if type(attribute) == "number" then attribute else p
	end

	local v13 = attr("ViewTop", 9.05) -- inferred equivalent call
	local v14 = attr("ViewBottom", 2.8) -- inferred equivalent call
	local fieldOfView = attr("Fov", 22) -- inferred equivalent call
	camera.FieldOfView = fieldOfView
	local midpoint = (v13 + v14) / 2
	local v15 = (v13 - v14) / 2 / math.tan(math.rad(fieldOfView) / 2)
	camera.CFrame = CFrame.lookAt(Vector3.new(0, midpoint, -v15), (Vector3.new(0, midpoint, 0)))
	parent.CurrentCamera = camera
	figure.Parent = parent
	return {
		world = figure,
		parts = parts2,
		slots = slots,
		riders = riders,
		cframes = table.create(#parts2, CFrame.identity)
	}
end

local v12 = { Head = true, Chest = true, LeftUpperArm = true, RightUpperArm = true }
function PlayerStats2.bust(player)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model") and player.Character) then
		return nil
	end

	local v13 = lookOf(player)
	local bust = mannequin:Clone()
	bust.Name = "Bust"

	for _, descendant in bust:GetDescendants() do
		if not (descendant:IsA("Constraint") or descendant:IsA("NoCollisionConstraint") or descendant:IsA("AnimationController") or descendant:IsA("JointInstance") or descendant:IsA("LuaSourceContainer")) then
			continue
		end

		descendant:Destroy()
	end

	MannequinRig.applyColors(bust, v13.colors)
	Locker.dressSkin(bust, { Skin = v13.skin:ToHex() })

	if v13.body then
		wearFrom(bust, v13.body)
	end

	Locker.dressSkin(bust, { Skin = v13.skin:ToHex() })

	for _, part in bust:GetChildren() do
		local v14

		if part:IsA("BasePart") then
			if v12[part.Name] then
				v14 = true
			else
				local weldConstraint = part:FindFirstChildWhichIsA("WeldConstraint")
				local part0 = weldConstraint and weldConstraint.Part0

				if part0 == nil or part0.Parent ~= bust then
					v14 = false
				else
					v14 = v12[part0.Name] == true
				end
			end
		else
			v14 = false
		end

		if not v14 then
			part:Destroy()
		end
	end

	for _, descendant in bust:GetDescendants() do
		if descendant:IsA("WeldConstraint") or descendant:IsA("JointInstance") or descendant:IsA("Constraint") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = false
		end
	end

	untag(bust)
	return bust
end

function PlayerStats2.lookKey(player)
	return lookKey(player.Character)
end

local function pose(data, p: number)
	local loop = getLoop()

	if not loop then
		return
	end

	local v13 = p * 20 % loop.count
	local v14 = math.floor(v13)
	local v15 = v13 - v14
	local v16 = frameOf(loop, v14) -- inferred equivalent call
	local v17 = frameOf(loop, (v14 + 1) % loop.count) -- inferred equivalent call
	local cframes = data.cframes

	for k, slot in data.slots do
		cframes[k] = cframe * v16[slot]:Lerp(v17[slot], v15)
	end

	for _, rider in data.riders do
		cframes[rider.at] = cframes[rider.on] * rider.offset
	end

	data.world:BulkMoveTo(data.parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

local function drawRadar(radar, fn)
	local success, result = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.new(288, 288) })
	end)

	if not (success and result) then
		return nil
	end

	local v13 = {}
	local v14 = {}
	local v15 = {}
	local v16 = {}

	for i = 1, 6 do
		local v17 = math.rad((i - 1) * 60 + -90)
		local v18 = math.cos(v17)
		local v19 = math.sin(v17)
		v13[i] = v18
		v14[i] = v19
		local v20 = math.rad((i - 1) * 60 + -60)
		local v21 = math.cos(v20)
		local v22 = math.sin(v20)
		v15[i] = v21
		v16[i] = v22
	end

	local v17 = {}
	local v18 = {}

	for i = 1, 6 do
		local v19 = math.max((radar[i] or 0) / 99, 0.05) * 126.72
		local v20 = v13[i] * v19
		local v21 = v14[i] * v19
		v17[i] = v20
		v18[i] = v21
	end

	local function segment(p: number, p2: number, p3: number, p4: number, p5: number, p6: number) -- 1 equivalent call inferred from this helper
		local v19 = p5 - p3
		local v20 = p6 - p4
		local v21 = v19 * v19 + v20 * v20
		local v22 = not (v21 > 0) and 0 or math.clamp(((p - p3) * v19 + (p2 - p4) * v20) / v21, 0, 1)
		local v23 = p - (p3 + v19 * v22)
		local v24 = p2 - (p4 + v20 * v22)
		return (math.sqrt(v23 * v23 + v24 * v24))
	end

	local r = color.R
	local g = color.G
	local b = color.B

	local v19 = 0
	local v20 = 0
	local v21 = 0
	local v22 = 0
	local function over(r2: number, g2: number, b2: number, p: number) -- 8 equivalent calls inferred from this helper
		if p <= 0 then
			return
		end

		local v23 = v22 * (1 - p)
		local v24 = p + v23
		v19 = (r2 * p + v19 * v23) / v24
		v20 = (g2 * p + v20 * v23) / v24
		v21 = (b2 * p + v21 * v23) / v24
		v22 = v24
	end
	local buf = buffer.create(331776)

	for i = 0, 287 do
		if i % 36 == 0 and i > 0 then
			task.wait()

			if fn() then
				result:Destroy()
				return nil
			end
		end

		local v23 = i + 0.5 - 144

		for j = 0, 287 do
			local v24 = j + 0.5 - 144
			v19 = 0
			v20 = 0
			v21 = 0
			v22 = 0
			local v25 = -1e999

			for k = 1, 6 do
				local v26 = v24 * v15[k] + v23 * v16[k]

				if v25 < v26 then
					v25 = v26
				end
			end

			local v26 = v25 - 109.74273916756407

			if v26 < 7 then
				over(color3.R, color3.G, color3.B, math.clamp(0.5 - v26, 0, 1)) -- inferred equivalent call

				for k = 1, 3 do
					over(r, g, b, math.clamp(1.25 - math.abs(v25 - k * 126.72 / 4 * 0.8660254037844387), 0, 1) * 0.13) -- inferred equivalent call
				end

				over(r, g, b, math.clamp(1.75 - math.abs(v26), 0, 1) * 0.55) -- inferred equivalent call

				if v26 < 0 then
					for k = 1, 6 do
						local v27 = v13[k] * 126.72
						local v28 = v14[k] * 126.72
						local v29 = v27 - 0
						local v30 = v28 - 0
						local v31 = v29 * v29 + v30 * v30
						local v32 = not (v31 > 0) and 0 or math.clamp(((v24 - 0) * v29 + (v23 - 0) * v30) / v31, 0, 1)
						local v33 = v24 - (v29 * v32 + 0)
						local v34 = v23 - (v30 * v32 + 0)
						over(r, g, b, math.clamp(1.25 - math.sqrt(v33 * v33 + v34 * v34), 0, 1) * 0.12) -- inferred equivalent call
					end
				end

				local v27 = 1e999
				local v28 = false

				for k = 1, 6 do
					local v29 = k % 6 + 1
					local v30 = v17[k]
					local v31 = v18[k]
					local v32 = v17[v29]
					local v33 = v18[v29]

					if (v23 < v31) ~= (v23 < v33) and v24 < v30 + (v32 - v30) * (v23 - v31) / (v33 - v31) then
						v28 = not v28
					end

					local v34 = segment(v24, v23, v30, v31, v32, v33) -- inferred equivalent call

					if v34 < v27 then
						v27 = v34
					end
				end

				local v29

				if v28 then
					v29 = math.clamp(0.5 + v27, 0, 1)
				else
					v29 = math.clamp(0.5 - v27, 0, 1)
				end

				over(color2.R, color2.G, color2.B, v29 * 0.62) -- inferred equivalent call
				over(r, g, b, math.clamp(2 - v27, 0, 1)) -- inferred equivalent call
			end

			for k = 1, 6 do
				local v27 = v24 - v17[k]
				local v28 = v23 - v18[k]
				local v29 = math.sqrt(v27 * v27 + v28 * v28)

				if not (v29 < 7) then
					continue
				end

				over(r, g, b, math.clamp(5.5 - v29, 0, 1)) -- inferred equivalent call
				over(color2.R, color2.G, color2.B, math.clamp(3 - v29, 0, 1)) -- inferred equivalent call
			end

			local v27 = (i * 288 + j) * 4
			buffer.writeu8(buf, v27, (math.floor(v19 * 255 + 0.5)))
			buffer.writeu8(buf, v27 + 1, (math.floor(v20 * 255 + 0.5)))
			buffer.writeu8(buf, v27 + 2, (math.floor(v21 * 255 + 0.5)))
			buffer.writeu8(buf, v27 + 3, (math.floor(v22 * 255 + 0.5)))
		end
	end

	result:WritePixelsBuffer(Vector2.zero, Vector2.new(288, 288), buf)
	return result
end

local function fillCard(card, data, p, p2: string?)
	if not card then
		return
	end

	local image = at(card, "Art")

	if image and image:IsA("ImageLabel") then
		image.Image = v5[data.tier] or "rbxassetid://110410004692826"
	end

	setText(card, not data.overall and "-" or tostring(data.overall), "Info", "Rating")
	setText(card, "OVERALL", "Info", "RatingLabel")
	setText(card, data.position or "-", "Info", "Position")
	setText(card, commas(data.potm), "Info", "Potm") -- inferred equivalent call
	setText(card, timeText(data.timePlayed), "Info", "Time") -- inferred equivalent call
	local label = at(card, "NameBar", "NameTag")

	if label and label:IsA("TextLabel") then
		label.AutoLocalize = false
	end

	setText(card, string.upper((p or LocalPlayer).DisplayName), "NameBar", "NameTag")
	setText(card, commas(data.matches), "Totals", "Matches", "Value") -- inferred equivalent call
	setText(card, commas(data.goals), "Totals", "Goals", "Value") -- inferred equivalent call
	setText(card, commas(data.assists), "Totals", "Assists", "Value") -- inferred equivalent call
	setText(card, percent(data.winRate), "Totals", "WinRate", "Value") -- inferred equivalent call
	setText(card, v8[data.tier] or "", "Tier", "TierLabel")
	local label2 = at(card, "Tier", "TierLabel")

	if label2 and label2:IsA("TextLabel") then
		label2.TextColor3 = v6[data.tier] or v6.Bronze
	end

	if v and v2 then
		local v13 = p or LocalPlayer
		local dress = v.dress

		if p2 == nil then
			p2 = v2.wornBy(v13)
		end

		local success, result = pcall(dress, card, p2, data, v13)

		if not success then
			warn("[PlayerStats] card skin: " .. tostring(result))
		end
	end
end

local v13 = "Bronze"
function PlayerStats2.classicArt()
	return v5[v13] or "rbxassetid://110410004692826"
end

local function fillRatings(p, data)
	if not p then
		return
	end

	local ratings = data.ratings
	local v14 = at(p, "Bars")
	local v15 = math.min(#ratings, PlayerStats.RECENT)
	local v16 = #ratings - v15

	if v14 then
		for i = 1, PlayerStats.RECENT do
			local guiObject = v14:FindFirstChild("Bar" .. i)

			if not (guiObject and guiObject:IsA("GuiObject")) then
				continue
			end

			local rating = ratings[v16 + i]
			guiObject.Visible = i <= v15 and rating ~= nil

			if not guiObject.Visible then
				continue
			end

			local v17 = math.clamp((rating - 4) / 6, 0.06, 1)
			local fill = guiObject:FindFirstChild("Fill")

			if fill and fill:IsA("GuiObject") then
				fill.Size = UDim2.fromScale(1, v17)

				for _, v18 in v9 do
					if v18.min <= rating then
						fill.BackgroundColor3 = v18.color
						break
					end
				end
			end

			local value = guiObject:FindFirstChild("Value")

			if not (value and value:IsA("TextLabel")) then
				continue
			end

			value.Text = string.format("%.1f", rating)
			local v18

			if v17 >= 0.22 then
				v18 = 1 - v17 + 0.03
			else
				v18 = 1 - v17 - 0.18
			end

			value.Position = UDim2.new(value.Position.X, UDim.new(v18, 0))
		end
	end

	local guiObject = at(p, "Bars", "AvgLine")
	local guiObject2 = at(p, "Avg")
	local recentAvg = data.recentAvg
	local v17 = not recentAvg and 0.5 or 1 - math.clamp((recentAvg - 4) / 6, 0, 1)

	if guiObject and guiObject:IsA("GuiObject") then
		guiObject.Visible = v15 > 0 and recentAvg ~= nil
		guiObject.Position = UDim2.new(guiObject.Position.X, UDim.new(v17, 0))
	end

	if guiObject2 and guiObject2:IsA("GuiObject") then
		guiObject2.Visible = v15 > 0
		local v18 = math.clamp(v17, 0.16, 0.84)
		local title = guiObject2:FindFirstChild("Title")

		if title and title:IsA("GuiObject") then
			title.Position = UDim2.new(title.Position.X, UDim.new(v18 - 0.01, 0))
		end

		local value = guiObject2:FindFirstChild("Value")

		if value and value:IsA("TextLabel") then
			value.Position = UDim2.new(value.Position.X, UDim.new(v18 + 0.01, 0))
			value.Text = not recentAvg and "-" or string.format("%.1f", recentAvg)
		end
	end

	local guiObject3 = at(p, "Empty")

	if guiObject3 and guiObject3:IsA("GuiObject") then
		guiObject3.Visible = v15 == 0
	end
end

local function fillPanels(playerStats, data)
	local v14 = at(playerStats, "Playstyle", "Chart")
	local v15 = at(playerStats, "Help", "Playstyle")

	for k, v16 in data.radar do
		setText(v14, tostring(v16), "Corner" .. k, "Value")
		setText(v15, tostring(v16), "Corner" .. k, "Value")
	end

	local v16 = at(playerStats, "Lists", "Attack")
	setText(v16, commas(data.goals), "Goals", "Value") -- inferred equivalent call
	setText(v16, commas(data.assists), "Assists", "Value") -- inferred equivalent call
	setText(v16, percent(data.onTargetRate), "OnTarget", "Value") -- inferred equivalent call
	setText(v16, commas(data.dribbles), "Dribbles", "Value") -- inferred equivalent call
	setText(v16, commas(data.passes), "Passes", "Value") -- inferred equivalent call
	setText(v16, percent(data.passAccuracy), "PassAccuracy", "Value") -- inferred equivalent call
	local v17 = at(playerStats, "Lists", "Defence")
	setText(v17, commas(data.tackles), "Tackles", "Value") -- inferred equivalent call
	setText(v17, commas(data.ownGoals), "OwnGoals", "Value") -- inferred equivalent call
	local v18 = at(playerStats, "Lists", "Goalkeeping")
	setText(v18, commas(data.saves), "Saves", "Value") -- inferred equivalent call
	setText(v18, percent(data.savePct), "SavePct", "Value") -- inferred equivalent call
	setText(v18, commas(data.cleanSheets), "CleanSheets", "Value") -- inferred equivalent call
	setText(v18, commas(data.keeperMatches), "InGoal", "Value") -- inferred equivalent call
	fillRatings(at(playerStats, "Ratings"), data)
end

local v14 = nil
local v15 = nil

local who2 = LocalPlayer
local function fn() end
local function fn2() end
local function fn3() end

function PlayerStats2.isOpen()
	return v14 ~= nil and v14:isOpen()
end

function PlayerStats2.open(p)
	if not v14 then
		return
	end

	if not p or p.Parent ~= Players then
		p = LocalPlayer
	end

	if p ~= who2 then
		fn(p)
	end

	if v14:isOpen() then
		return
	end

	v14:open()

	if v15 and not v15.isSelected then
		v15:select()
	end
end

function PlayerStats2.subject()
	return who2
end

function PlayerStats2.cardFor(p, p2)
	fn2(p, p2)
end

function PlayerStats2.cardIn(p: string, p2, p3, p4)
	fn3(p, p2, p3, p4)
end

local function fn4() end
function PlayerStats2.warm()
	fn4()
end

function PlayerStats2.close()
	if v14 then
		v14:close()
	end
end

local function sweep(p)
	local guiObject = at(p, "ShineClip", "Shine")

	if guiObject and guiObject:IsA("GuiObject") then
		guiObject.Position = UDim2.new(UDim.new(-0.6, 0), guiObject.Position.Y)
		TweenService:Create(guiObject, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Position = UDim2.new(UDim.new(1.6, 0), guiObject.Position.Y)
		}):Play()
	end
end

local function onScreen(currentCamera, position: Vector3, p: number): boolean
	local pointToObjectSpace = currentCamera.CFrame:PointToObjectSpace(position)
	local v16 = -pointToObjectSpace.Z

	if v16 < -p then
		return false
	end

	local viewportSize = currentCamera.ViewportSize
	local v17 = math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local v18 = v17 * viewportSize.X / math.max(viewportSize.Y, 1)
	local v19 = math.max(v16, 0)
	return math.abs(pointToObjectSpace.X) <= v18 * v19 + p * math.sqrt(1 + v18 * v18)
		and math.abs(pointToObjectSpace.Y) <= v17 * v19 + p * math.sqrt(v17 * v17 + 1)
end

local function zoneBox(part)
	local neonFloor = part:FindFirstChild("NeonFloor")

	if neonFloor and neonFloor:IsA("BasePart") then
		return neonFloor.CFrame, neonFloor.Size
	end

	if part:IsA("BasePart") then
		return part.CFrame, part.Size
	end

	return part:GetBoundingBox()
end

local function onZone(cframe2: CFrame, vector3: Vector3, characterRoot): boolean -- 1 equivalent call inferred from this helper
	local pointToObjectSpace = cframe2:PointToObjectSpace(characterRoot.Position)
	local v16 = pointToObjectSpace.Y + vector3.Y / 2
	return math.abs(pointToObjectSpace.X) <= vector3.X / 2
		and math.abs(pointToObjectSpace.Z) <= vector3.Z / 2
		and v16 > -2
		and v16 < 12
end

local function paintCorner(folder, color4: Color3)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("Beam") then
			descendant.Color = ColorSequence.new(color4)
		elseif descendant:IsA("ParticleEmitter") then
			descendant.Color = ColorSequence.new(color4:Lerp(Color3.new(1, 1, 1), 0.55))
		elseif descendant:IsA("BasePart") and descendant.Name == "NeonFloor" then
			descendant.Color = color4
		end
	end
end

function PlayerStats2.OnStart()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local gameUI = playerGui:WaitForChild("GameUI")
	local playerStats = gameUI:WaitForChild("PlayerStats", 30)

	if not (playerStats and playerStats:IsA("GuiObject")) then
		warn("[PlayerStats] no GameUI.PlayerStats: the stats window can't open")
		return
	end

	local card = playerStats:FindFirstChild("Card")
	local card2

	if card then
		card2 = card:Clone()
	else
		card2 = nil
	end

	local statsCard

	if card then
		statsCard = card:Clone()
	else
		statsCard = nil
	end

	local clone

	if card then
		clone = card:Clone()
	else
		clone = nil
	end

	v14 = Window.new(playerStats, { startOpen = false })

	local help = playerStats:FindFirstChild("Help")

	if not (help and help:IsA("GuiObject")) then
		help = nil
	end

	local v16 = nil
	local function showHelp(p: string?)
		if not help or p == v16 then
			return
		end

		local v17 = v16
		v16 = p

		for _, childName in v4 do
			local guiObject = help:FindFirstChild(childName)

			if guiObject and guiObject:IsA("GuiObject") then
				guiObject.Visible = childName == p
			end
		end

		help.Visible = p ~= nil
		local scale = help:FindFirstChild("Scale")

		if p and not v17 and scale and scale:IsA("UIScale") then
			scale.Scale = 0.96
			TweenService:Create(scale, tweenInfo, { Scale = 1 }):Play()
		end
	end

	for _, v17 in v4 do
		local button = at(playerStats, v17, "HelpButton")

		if button and button:IsA("GuiButton") then
			Button.bind(button, {
				onActivated = function()
					local v18

					if v16 ~= v17 then
						v18 = v17
					end

					showHelp(v18)
				end
			})
		end
	end

	local button = at(help, "Close")

	if button and button:IsA("GuiButton") then
		Button.bind(button, {
			onActivated = function()
				showHelp(nil)
			end
		})
	end

	playerStats:GetPropertyChangedSignal("Visible"):Connect(function()
		if not playerStats.Visible then
			showHelp(nil)
		end
	end)

	local topbarPlus = Client:FindFirstChild("TopbarPlus")

	if topbarPlus then
		local success, result = pcall(require, topbarPlus)

		if success then
			v15 = result.new()
			v15:setName("Stats")
			v15:setLabel("Stats")
			v15:setOrder(5)
			v15.selected:Connect(function()
				if not v14:isOpen() then
					PlayerStats2.open()
				end
			end)
			v15.deselected:Connect(function()
				v14:close()
			end)
		end
	end

	if v15 then
		local v17 = false
		local function place()
			local v18 = onTouchScreen()
			local guiObject = at(playerGui, "TopbarStandard", "Holders", "Right")
			local guiObject2 = at(playerGui, "Scoreboard", "Board")
			local scoreboard = playerGui:FindFirstChild("Scoreboard")
			local widget = v15.widget

			if
				v18
				and guiObject
				and guiObject:IsA("GuiObject")
				and guiObject2
				and guiObject2:IsA("GuiObject")
				and guiObject2.Visible
				and scoreboard
				and scoreboard:IsA("ScreenGui")
				and scoreboard.Enabled
				and typeof(widget) == "Instance"
				and widget:IsA("GuiObject")
			then
				local v19 = guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X

				for _, guiObject3 in guiObject:GetChildren() do
					if
						not guiObject3:IsA("GuiObject")
						or not guiObject3.Visible
						or guiObject3 == widget
						or string.find(guiObject3.Name, "^Overflow")
					then
						continue
					end

					v19 = math.min(v19, guiObject3.AbsolutePosition.X)
				end

				local uiListLayout = guiObject:FindFirstChildWhichIsA("UIListLayout")
				local v20 = v19 - (not uiListLayout and 8 or uiListLayout.Padding.Offset)
				local v21 = v20 - widget.AbsoluteSize.X
				local x = guiObject2.AbsolutePosition.X

				if v21 < x + guiObject2.AbsoluteSize.X + 8 and x - 8 < v20 then
					v18 = false
				end
			end

			if v18 ~= v17 then
				v17 = v18

				if v18 then
					v15:setOrder(0)
					v15:setRight()
				else
					v15:setOrder(5)
					v15:setLeft()
				end
			end
		end
		task.spawn(function()
			local result

			while true do
				local success
				success, result = pcall(place)

				if not success then
					break
				end

				task.wait(0.5)
			end

			warn("[PlayerStats] top bar button: " .. tostring(result))
		end)
	end

	playerStats:GetPropertyChangedSignal("Visible"):Connect(function()
		if not playerStats.Visible and v15 and v15.isSelected and not v14:isOpen() then
			v15:deselect()
		end
	end)

	for _, childName in v3 do
		task.spawn(function()
			local guiObject = gameUI:WaitForChild(childName, 30)

			if guiObject and guiObject:IsA("GuiObject") then
				guiObject:GetPropertyChangedSignal("Visible"):Connect(function()
					if guiObject.Visible and v14:isOpen() then
						v14:close()
					end
				end)
			end
		end)
	end

	local function watchBody(character) -- 1 equivalent call inferred from this helper
		character:GetAttributeChangedSignal("Team"):Connect(function()
			if character:GetAttribute("Team") ~= nil and v14:isOpen() then
				v14:close()
			end
		end)
	end

	if LocalPlayer.Character then
		watchBody(LocalPlayer.Character) -- inferred equivalent call
	end

	LocalPlayer.CharacterAdded:Connect(watchBody)
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and v14:isOpen() then
			if v16 then
				showHelp(nil)
			else
				v14:close()
			end
		end
	end)

	local gamepadCursor = script.Parent:FindFirstChild("GamepadCursor")

	if gamepadCursor and gamepadCursor:IsA("ModuleScript") then
		local success, result = pcall(require, gamepadCursor)

		if success and type(result) == "table" and type(result.addMenu) == "function" then
			result.addMenu(playerStats)
		end
	end

	local statsCardFace = Instance.new("SurfaceGui")
	statsCardFace.Name = "StatsCardFace"
	statsCardFace.Face = Enum.NormalId.Front
	statsCardFace.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	statsCardFace.PixelsPerStud = 100
	statsCardFace.LightInfluence = 0
	statsCardFace.MaxDistance = 260
	statsCardFace.ClipsDescendants = true
	statsCardFace.ResetOnSpawn = false

	if card2 and card2:IsA("GuiObject") then
		card2.Name = "Card"
		card2.AnchorPoint = Vector2.zero
		card2.Position = UDim2.fromScale(0, 0)
		card2.Size = UDim2.fromScale(1, 1)
		card2.Visible = true
		card2.Parent = statsCardFace

		local helpButton = card2:FindFirstChild("HelpButton")

		if helpButton then
			helpButton:Destroy()
		end

		local info = card2:FindFirstChild("Info")

		if info then
			for _, guiObject in info:GetChildren() do
				if guiObject:IsA("GuiObject") and guiObject.Name ~= "Rating" and guiObject.Name ~= "RatingLabel" then
					guiObject.Visible = false
				end
			end
		end
	end

	statsCardFace.Parent = playerGui

	if statsCard and statsCard:IsA("GuiObject") then
		statsCard.Name = "StatsCard"
		statsCard.AnchorPoint = Vector2.zero
		statsCard.Position = UDim2.fromScale(0, 0)
		statsCard.Size = UDim2.fromScale(1, 1)
		statsCard.Visible = true
		local helpButton = statsCard:FindFirstChild("HelpButton")

		if helpButton then
			helpButton:Destroy()
		end
	end

	local v17 = PlayerStats.read(nil)
	local v18 = ""
	local count = 0
	local v19 = nil
	local label = at(playerStats, "Header", "Title")
	local v20 = not (label and label:IsA("TextLabel")) and "MY STATS" or label.Text
	local label2 = at(playerStats, "Ratings", "Empty")
	local v21 = not (label2 and label2:IsA("TextLabel")) and "" or label2.Text
	local v22 = nil
	local function fn5() end

	local function fillWindow()
		local v23

		if who2 == LocalPlayer then
			v23 = v17
		else
			v23 = PlayerStats.read(who2:GetAttribute(PlayerStats.ATTR))
		end

		fillCard(card, v23, who2)
		fillPanels(playerStats, v23)

		if label and label:IsA("TextLabel") then
			label.AutoLocalize = who2 == LocalPlayer
			local v24 = label
			local text

			if who2 == LocalPlayer then
				text = v20
			else
				text = string.upper(who2.DisplayName)
			end

			v24.Text = text
		end

		if label2 and label2:IsA("TextLabel") then
			label2.Text = who2 ~= LocalPlayer and "NO MATCH RATINGS YET" or v21
		end

		local joined = table.concat(v23.radar, ",")

		if joined ~= v18 then
			v18 = joined
			count += 1
			local v24 = count
			task.spawn(function()
				local image = at(playerStats, "Playstyle", "Chart", "Radar")

				if not (image and image:IsA("ImageLabel")) then
					return
				end

				local v25 = drawRadar(v23.radar, function(): boolean
					return count ~= v24
				end)

				if count == v24 then
					if not v25 then
						image.Visible = false
					elseif pcall(function()
						image.ImageContent = Content.fromObject(v25)
					end) then
						if v19 then
							v19:Destroy()
						end

						v19 = v25
						image.Visible = true
					else
						v25:Destroy()
						image.Visible = false
					end
				elseif v25 then
					v25:Destroy()
				end
			end)
		end
	end
	local function refresh() -- 2 equivalent calls inferred from this helper
		v17 = PlayerStats.read(LocalPlayer:GetAttribute(PlayerStats.ATTR))
		v13 = v17.tier or "Bronze"
		fillCard(card2, v17, LocalPlayer)

		if who2 == LocalPlayer then
			fillWindow()
		end

		if v22 == LocalPlayer then
			fn5()
		end
	end
	LocalPlayer:GetAttributeChangedSignal(PlayerStats.ATTR):Connect(refresh)
	refresh() -- inferred equivalent call
	local connection = nil
	local connection2 = nil
	fn = function(object)
		who2 = object

		if connection then
			connection:Disconnect()
			connection = nil
		end

		if connection2 then
			connection2:Disconnect()
			connection2 = nil
		end

		if object ~= LocalPlayer then
			connection = object:GetAttributeChangedSignal(PlayerStats.ATTR):Connect(fillWindow)

			if v2 then
				connection2 = object:GetAttributeChangedSignal(v2.EQUIPPED):Connect(fillWindow)
			end
		end

		fillWindow()
	end
	playerStats:GetPropertyChangedSignal("Visible"):Connect(function()
		if not playerStats.Visible and who2 ~= LocalPlayer then
			fn(LocalPlayer)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		if player ~= LocalPlayer and player == who2 then
			v14:close()
			fn(LocalPlayer)
		end
	end)

	local connection3 = nil
	local connection4 = nil
	fn5 = function()
		local v23 = v22

		if statsCard and v23 then
			local v24

			if v23 == LocalPlayer then
				v24 = v17
			else
				v24 = PlayerStats.read(v23:GetAttribute(PlayerStats.ATTR))
			end

			fillCard(statsCard, v24, v23)
		end
	end
	fn2 = function(parent, object)
		if not (statsCard and statsCard:IsA("GuiObject")) then
			return
		end

		if connection3 then
			connection3:Disconnect()
			connection3 = nil
		end

		if connection4 then
			connection4:Disconnect()
			connection4 = nil
		end

		if parent and object and object.Parent == Players then
			local v23 = v22
			v22 = object
			statsCard.Parent = parent

			if object ~= LocalPlayer then
				connection3 = object:GetAttributeChangedSignal(PlayerStats.ATTR):Connect(fn5)

				if v2 then
					connection4 = object:GetAttributeChangedSignal(v2.EQUIPPED):Connect(fn5)
				end
			end

			fn5()

			if v23 ~= object then
				sweep(statsCard)
			end
		else
			v22 = nil
			statsCard.Parent = parent
		end
	end

	local v23 = {}
	local function fillExtra(data)
		local target = data.target

		if target then
			fillCard(data.card, PlayerStats.read(target:GetAttribute(PlayerStats.ATTR)), target, data.skin)

			if data.bare then
				local skinCard = data.card:FindFirstChild("SkinCard")

				for _, v24 in { data.card, skinCard } do
					for _, childName in { "Info", "NameBar", "Totals", "Tier", "HelpButton" } do
						local guiObject = v24 and v24:FindFirstChild(childName)

						if guiObject and guiObject:IsA("GuiObject") then
							guiObject.Visible = false
						end
					end
				end
			end
		end
	end
	fn3 = function(p: string, parent, target, data)
		local v24 = v23[p]

		if v24 then
			for _, connection5 in v24.watch do
				connection5:Disconnect()
			end

			table.clear(v24.watch)
		end

		if parent then
			if not v24 then
				if not (clone and clone:IsA("GuiObject")) then
					return
				end

				local statsCard2 = clone:Clone()
				statsCard2.Name = "StatsCard"
				statsCard2.AnchorPoint = Vector2.zero
				statsCard2.Position = UDim2.fromScale(0, 0)
				statsCard2.Size = UDim2.fromScale(1, 1)
				statsCard2.Visible = true
				local helpButton = statsCard2:FindFirstChild("HelpButton")

				if helpButton then
					helpButton:Destroy()
				end

				v24 = {
					card = statsCard2,
					target = nil,
					skin = nil,
					quality = "full",
					bare = false,
					watch = {}
				}
				v23[p] = v24
			end

			local target2 = v24.target

			if not target or target.Parent ~= Players then
				target = nil
			end

			v24.target = target
			local skin

			if type(data) == "table" and type(data.skin) == "string" then
				skin = data.skin
			end

			v24.skin = skin
			v24.quality = (type(data) ~= "table" or type(data.quality) ~= "string") and "full" or data.quality
			v24.bare = type(data) == "table" and data.bare == true
			v24.card.Parent = parent
			local target3 = v24.target

			if target3 then
				table.insert(v24.watch, target3:GetAttributeChangedSignal(PlayerStats.ATTR):Connect(function()
					fillExtra(v24)
				end))

				if v2 then
					table.insert(v24.watch, target3:GetAttributeChangedSignal(v2.EQUIPPED):Connect(function()
						fillExtra(v24)
					end))
				end

				fillExtra(v24)

				if target2 ~= target3 then
					sweep(v24.card)
				end
			end
		elseif v24 then
			v23[p] = nil
			v24.card:Destroy()
		end
	end

	if v2 then
		LocalPlayer:GetAttributeChangedSignal(v2.EQUIPPED):Connect(refresh)
		ReplicatedStorage:GetAttributeChangedSignal(v2.ON):Connect(function()
			refresh() -- inferred equivalent call
			fillWindow()
			fn5()

			for _, v24 in v23 do
				fillExtra(v24)
			end
		end)
	end

	local v24 = nil
	local folder = nil
	local folder2 = nil
	local tier = nil
	local v25 = false
	local v26 = false
	task.spawn(function()
		local lobby = workspace:WaitForChild("Lobby", 60)
		local statsZone = lobby and lobby:WaitForChild("StatsZone", 60)

		if not statsZone then
			return
		end

		v24 = statsZone
		statsZone.DescendantAdded:Connect(function()
			tier = nil
		end)
	end)
	local function hookCard()
		local card3 = v24 and v24:FindFirstChild("Card")

		if card3 == folder then
			return
		end

		if not (card3 and card3:IsA("BasePart")) then
			card3 = nil
		end

		folder = card3

		if folder2 then
			folder2:Destroy()
			folder2 = nil
		end

		if not folder then
			statsCardFace.Adornee = nil
			return
		end

		local statsCardShown = folder:Clone()

		for _, light in statsCardShown:GetDescendants() do
			if not light:IsA("Light") then
				light:Destroy()
			end
		end

		statsCardShown.Name = "StatsCardShown"
		statsCardShown.Anchored = true
		untag(statsCardShown)
		statsCardShown.Parent = workspace
		folder2 = statsCardShown
		statsCardFace.Adornee = statsCardShown
		folder.LocalTransparencyModifier = 1

		for _, light in folder:GetDescendants() do
			if light:IsA("Light") then
				light.Enabled = false
			end
		end

		tier = nil
	end

	RunService.Heartbeat:Connect(function()
		if not v24 then
			return
		end

		if module2 and module2.away() then
			v25 = false
			return
		end

		if not folder or not folder.Parent or folder.Parent ~= v24 then
			hookCard()
		end

		local v27 = inLobby() -- inferred equivalent call
		local zone = v24:FindFirstChild("Zone")
		local character = LocalPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")
		local v28

		if v27 and zone and characterRoot and characterRoot:IsA("BasePart") then
			local neonFloor = zone:FindFirstChild("NeonFloor")
			local v29, v30

			if neonFloor and neonFloor:IsA("BasePart") then
				v29 = neonFloor.CFrame
				v30 = neonFloor.Size
			elseif zone:IsA("BasePart") then
				v29 = zone.CFrame
				v30 = zone.Size
			else
				v29, v30 = zone:GetBoundingBox()
			end

			v28 = onZone(v29, v30, characterRoot) -- inferred equivalent call
		else
			v28 = false
		end

		if v28 and not (v26 or v14:isOpen()) then
			PlayerStats2.open()
		end

		v26 = v28

		if tier ~= v17.tier then
			tier = v17.tier
			local color4 = v7[v17.tier] or v7.Gold
			paintCorner(v24, color4)

			if folder2 then
				folder2.Color = color4

				for _, light in folder2:GetDescendants() do
					if light:IsA("Light") then
						light.Color = color4
					end
				end
			end
		end

		if folder2 then
			local localTransparencyModifier = card2 and card2:FindFirstChild("SkinCard") and 1 or 0

			if folder2.LocalTransparencyModifier ~= localTransparencyModifier then
				folder2.LocalTransparencyModifier = localTransparencyModifier
			end
		end

		local currentCamera = workspace.CurrentCamera

		if not (folder2 and folder and currentCamera) then
			v25 = false
			return
		end

		local cframe2 = folder.CFrame
		local v29 = v27 and (currentCamera.CFrame.Position - cframe2.Position).Magnitude < 120
		local v30

		if module == nil then
			v30 = false
		else
			v30 = module.on()
		end

		if v29 and not v30 then
			local now = os.clock()
			folder2.CFrame = cframe2 * CFrame.new(0, math.sin(now * 2 * 3.141592653589793 / 3.6) * 0.3, 0) * CFrame.Angles(
				0,
				math.sin(now * 2 * 3.141592653589793 / 7.5) * 0.12217304763960307,
				0
			)
		elseif (folder2.Position - cframe2.Position).Magnitude > 0.6 or v30 and folder2.CFrame ~= cframe2 then
			folder2.CFrame = cframe2
		end

		v25 = v29 and onScreen(currentCamera, cframe2.Position, 6)
	end)

	local function viewportOf(p)
		local v27

		if v then
			v27 = v.viewport(p)
		end

		local viewportFrame = v27 or at(p, "Player")

		if viewportFrame and viewportFrame:IsA("ViewportFrame") then
			return viewportFrame
		end

		return nil
	end

	local v27 = {}
	local v28 = {}
	local v29 = {}
	local v30 = nil
	local v31 = nil
	local v32 = false
	local v34 = ""
	local v35 = {}

	local function shows(instance)
		if not (instance and instance:IsA("GuiObject")) then
			return false
		end

		while instance and instance:IsA("GuiObject") do
			if not instance.Visible then
				return false
			end

			instance = instance.Parent
		end

		return instance ~= nil and instance:IsA("LayerCollector") and instance.Enabled
	end

	local function popShown() -- 3 equivalent calls inferred from this helper
		return v22 ~= nil and shows(statsCard)
	end

	local function wanted()
		local result = {}
		local viewportFrame

		if playerStats.Visible then
			local v36 = card
			local v37

			if v then
				v37 = v.viewport(v36)
			end

			viewportFrame = v37 or at(v36, "Player")

			if not (viewportFrame and viewportFrame:IsA("ViewportFrame")) then
				viewportFrame = nil
			end
		end

		if viewportFrame then
			table.insert(result, { viewport = viewportFrame, who = who2 })
		end

		local viewportFrame2

		if v25 and not playerStats.Visible then
			local v36 = card2
			local v37

			if v then
				v37 = v.viewport(v36)
			end

			viewportFrame2 = v37 or at(v36, "Player")

			if not (viewportFrame2 and viewportFrame2:IsA("ViewportFrame")) then
				viewportFrame2 = nil
			end
		end

		if viewportFrame2 then
			table.insert(result, { viewport = viewportFrame2, who = LocalPlayer })
		end

		local who = v22
		local viewportFrame3

		if who and popShown() then -- inferred equivalent call
			local v37 = statsCard
			local v38

			if v then
				v38 = v.viewport(v37)
			end

			viewportFrame3 = v38 or at(v37, "Player")

			if not (viewportFrame3 and viewportFrame3:IsA("ViewportFrame")) then
				viewportFrame3 = nil
			end
		end

		if viewportFrame3 and who then
			table.insert(result, { viewport = viewportFrame3, who = who })
		end

		for _, v37 in v23 do
			local target = v37.target
			local viewportFrame4

			if target and target.Parent == Players and shows(v37.card) then
				local card3 = v37.card
				local v38

				if v then
					v38 = v.viewport(card3)
				end

				viewportFrame4 = v38 or at(card3, "Player")

				if not (viewportFrame4 and viewportFrame4:IsA("ViewportFrame")) then
					viewportFrame4 = nil
				end
			end

			if viewportFrame4 and target then
				table.insert(result, { viewport = viewportFrame4, who = target })
			end
		end

		return result
	end

	local function build(viewport, p: string, who) -- 1 equivalent call inferred from this helper
		v29[viewport] = true
		task.spawn(function()
			local success, result = pcall(function()
				local v36

				if who == LocalPlayer then
					v36 = v30
				else
					v36 = lookOf(who)
				end

				if not v36 then
					return
				end

				local v37 = v27[viewport]
				local figure = buildFigure(viewport, v36)

				if figure then
					v27[viewport] = figure

					if v37 then
						v37.world:Destroy()
					end
				end
			end)

			if not success then
				warn("[PlayerStats] couldn't make the card's player: " .. tostring(result))
			end

			v28[viewport] = p
			v29[viewport] = false
		end)
	end
	task.spawn(function()
		while true do
			v34 = lookKey(LocalPlayer.Character)
			local targetSet = {}

			for _, v36 in v23 do
				if v36.target then
					targetSet[v36.target] = true
				end
			end

			for k in v35 do
				if k == who2 or k == v22 or targetSet[k] then
					v35[k] = lookKey(k.Character)
				else
					v35[k] = nil
				end
			end

			for k, v36 in v27 do
				if k.Parent ~= nil or v29[k] then
					continue
				end

				v27[k] = nil
				v28[k] = nil
				v29[k] = nil
				local v37 = v36
				pcall(function()
					v37.world:Destroy()
				end)
			end

			task.wait(1)
		end
	end)
	local now = os.clock()
	local v36 = -1e999
	local object = setmetatable({}, { __mode = "k" })

	local function fetchOwn()
		v32 = true
		local v37 = v34
		task.spawn(function()
			local success, result = pcall(currentLook)

			if success then
				v30 = result
			else
				warn("[PlayerStats] couldn't read your look: " .. tostring(result))
			end

			v31 = v37
			v32 = false
		end)
	end
	fn4 = function()
		if not v32 and v34 ~= "" and v34 ~= v31 then
			local v37

			if v31 == nil then
				v32 = true
				v37 = v34
				task.spawn(function()
					local success, result = pcall(currentLook)

					if success then
						v30 = result
					else
						warn("[PlayerStats] couldn't read your look: " .. tostring(result))
					end

					v31 = v37
					v32 = false
				end)
			elseif inLobby() then -- inferred equivalent call
				v32 = true
				v37 = v34
				task.spawn(function()
					local success, result = pcall(currentLook)

					if success then
						v30 = result
					else
						warn("[PlayerStats] couldn't read your look: " .. tostring(result))
					end

					v31 = v37
					v32 = false
				end)
			end
		end
	end
	RunService.Heartbeat:Connect(function()
		local v37

		if module == nil then
			v37 = false
		else
			v37 = module.on()
		end

		if v then
			v.active(card, playerStats.Visible, "full")
			v.active(card2, v25 and not (playerStats.Visible or v37), "rim")
			v.active(statsCard, popShown(), "full") -- inferred equivalent call

			for _, v39 in v23 do
				v.active(v39.card, shows(v39.card), v39.quality)
			end
		end

		local v38 = wanted()

		if #v38 == 0 then
			return
		end

		if not v32 and v34 ~= v31 then
			local v39

			if v31 == nil then
				v32 = true
				v39 = v34
				task.spawn(function()
					local success, result = pcall(currentLook)

					if success then
						v30 = result
					else
						warn("[PlayerStats] couldn't read your look: " .. tostring(result))
					end

					v31 = v39
					v32 = false
				end)
			elseif inLobby() then -- inferred equivalent call
				v32 = true
				v39 = v34
				task.spawn(function()
					local success, result = pcall(currentLook)

					if success then
						v30 = result
					else
						warn("[PlayerStats] couldn't read your look: " .. tostring(result))
					end

					v31 = v39
					v32 = false
				end)
			end
		end

		for _, v39 in v38 do
			local v40

			if v39.who == LocalPlayer then
				if v31 and v30 then
					v40 = "me|" .. v31
				end
			else
				local v41 = v35[v39.who]

				if not v41 then
					v41 = lookKey(v39.who.Character)
					v35[v39.who] = v41
				end

				v40 = tostring(v39.who.UserId) .. "|" .. v41
			end

			if not v40 or v29[v39.viewport] or v28[v39.viewport] == v40 then
				continue
			end

			build(v39.viewport, v40, v39.who) -- inferred equivalent call
		end

		local now2 = os.clock()

		if now2 - v36 < 1 / 30 then
			return
		end

		v36 = now2
		local viewportFrame

		if v37 and v25 and not playerStats.Visible then
			local v39 = card2
			local v40

			if v then
				v40 = v.viewport(v39)
			end

			viewportFrame = v40 or at(v39, "Player")

			if not (viewportFrame and viewportFrame:IsA("ViewportFrame")) then
				viewportFrame = nil
			end
		end

		for _, v39 in v38 do
			local v40 = v27[v39.viewport]

			if v40 and v39.viewport == viewportFrame then
				if not object[v40] then
					object[v40] = true
					pose(v40, 0)
				end
			elseif v40 then
				object[v40] = nil
				pose(v40, now2 - now)
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(4.5)

			if playerStats.Visible then
				sweep(card)
			elseif v25 and not (module and module.on()) then
				sweep(card2)
			end

			if popShown() then -- inferred equivalent call
				sweep(statsCard)
			end

			for _, v37 in v23 do
				if shows(v37.card) then
					sweep(v37.card)
				end
			end
		end
	end)
end

return PlayerStats2