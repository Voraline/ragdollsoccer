local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Emotes = require((Game:WaitForChild("Emotes")))
local mannequinAnimation = Game:WaitForChild("MannequinAnimation")
local Skeleton = require((mannequinAnimation:WaitForChild("Skeleton")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local v = {
	"Grass_Mid",
	"Grass_Light",
	"Grass_Dark",
	"FieldLines",
	"Goal_East_Frame",
	"Goal_East_Net",
	"Goal_West_Frame",
	"Goal_West_Net"
}

local v2 = { "StadiumBackground", "StadiumGround" }

local object = setmetatable({}, { __mode = "k" })

local function still(p) -- 5 equivalent calls inferred from this helper
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
end

local function untag(folder)
	for _, instance in folder:GetDescendants() do
		for _, tag in CollectionService:GetTags(instance) do
			CollectionService:RemoveTag(instance, tag)
		end
	end

	for _, tag in CollectionService:GetTags(folder) do
		CollectionService:RemoveTag(folder, tag)
	end
end

local function newBody(kit)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		return nil, nil
	end

	local clone = mannequin:Clone()
	untag(clone)
	local pelvis = clone:FindFirstChild("Pelvis")

	if not (pelvis and pelvis:IsA("BasePart")) then
		clone:Destroy()
		return nil, nil
	end

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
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

	for _, part in clone:GetDescendants() do
		if part:IsA("BasePart") then
			still(part) -- inferred equivalent call
		end
	end

	local v3

	if type(kit) == "string" then
		v3 = string.match(kit, "^(%a+)Keeper$")
	end

	if v3 then
		kit = MannequinRig.keeperColors(v3)
	elseif type(kit) == "string" then
		kit = MannequinRig.PRESETS[kit]
	end

	if type(kit) == "table" then
		pcall(MannequinRig.applyColors, clone, kit)
	end

	local success, result = pcall(Skeleton.new, clone, root)

	if success then
		root.Parent = nil
		return clone, result
	end

	warn("[PlayMenu] " .. tostring(result))
	clone:Destroy()
	return nil, nil
end

local v3 = nil
local function lockerShared() -- 3 equivalent calls inferred from this helper
	if v3 ~= nil then
		return v3 or nil
	end

	local locker = Game:FindFirstChild("Locker")
	local success, result = pcall(require, locker)

	if not success or type(result) ~= "table" then
		result = false
	end

	v3 = result
	return v3 or nil
end

local function wear(folder, p, wear2, carried)
	if not lockerShared() then -- inferred equivalent call
		return
	end

	local success, result = pcall(function()
		if wear2.Skin then
			v3.dressSkin(folder, wear2)
		end

		v3.dress(folder, wear2)
		local kitNumber

		if wear2.Number then
			kitNumber = Game:FindFirstChild("KitNumber")
		end

		if kitNumber then
			local module = require(kitNumber)
			module.wear(folder, wear2.Number)
		end
	end)

	if not success then
		warn("[PlayMenu] " .. tostring(result))
	end

	local partSet = {}

	for _, part in p.parts do
		partSet[part] = true
	end

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("WeldConstraint") or descendant:IsA("Weld") and descendant.Name == "KitNumberWeld" then
			local part = descendant.Part0
			local part1 = descendant.Part1

			if part and part1 and partSet[part] ~= partSet[part1] then
				local on = if partSet[part] then part else part1

				if partSet[part] then
					part = part1
				end

				table.insert(carried, {
					part = part,
					on = on,
					offset = on.CFrame:Inverse() * part.CFrame
				})
			end

			descendant:Destroy()
		elseif descendant:IsA("BasePart") and not partSet[descendant] then
			still(descendant) -- inferred equivalent call
		end
	end

	untag(folder)
end

local function shuffledTones()
	local v4 = lockerShared() -- inferred equivalent call
	local clone

	if v4 and type(v4.SKIN_TONES) == "table" then
		clone = table.clone(v4.SKIN_TONES)
	end

	if not clone or #clone == 0 then
		return nil
	end

	local random = Random.new()

	for i = #clone, 2, -1 do
		local integer = random:NextInteger(1, i)
		local v5 = clone[integer]
		local v6 = clone[i]
		clone[i] = v5
		clone[integer] = v6
	end

	return clone
end

local function skinTo(p, skin: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		MannequinRig.applyColors(p, { Skin = Color3.fromHex(skin) })
		local v4 = lockerShared() -- inferred equivalent call

		if v4 then
			v4.dressSkin(p, { Skin = skin })
		end
	end)

	if not success then
		warn("[PlayMenu] " .. tostring(result))
	end
end

local function trackOf(body)
	local v4 = {}
	local times = {}
	local vector3s = {}
	local pelvis = {}

	for _, joint in body.joints do
		v4[joint] = {}
	end

	for k, key in body.keys do
		times[k] = key[1]
		vector3s[k] = Vector3.new(key[2], key[3], key[4])
		pelvis[k] = { key[5], key[6], key[7], key[8] }

		for k2, joint in body.joints do
			local v5 = 9 + (k2 - 1) * 4
			v4[joint][k] = {
				key[v5],
				key[v5 + 1],
				key[v5 + 2],
				key[v5 + 3]
			}
		end
	end

	return {
		times = times,
		p = vector3s,
		pelvis = pelvis,
		q = v4,
		duration = times[#times]
	}
end

local function ballCopy()
	local v4 = nil

	for _, part in CollectionService:GetTagged("SoccerBall") do
		if part:IsA("BasePart") then
			v4 = part
			break
		end
	end

	local v5 = v4 or workspace:FindFirstChild("Ball")

	if not v5 then
		return nil
	end

	local part = v5:FindFirstChild("BallMesh")

	if part then
		if not part:IsA("BasePart") then
			part = v5
		end
	else
		part = v5
	end

	local success, result = pcall(function()
		return part:Clone()
	end)

	if not (success and result and result:IsA("BasePart")) then
		return nil
	end

	for _, descendant in result:GetDescendants() do
		if
			descendant:IsA("SurfaceAppearance")
			or descendant:IsA("Decal")
			or descendant:IsA("Texture")
			or descendant:IsA("DataModelMesh")
		then
			continue
		end

		descendant:Destroy()
	end

	untag(result)
	still(result) -- inferred equivalent call
	result.Transparency = 0
	return result
end

local function ballAt(ball, value: number)
	local count = #ball

	if value <= ball[1][1] then
		local item = ball[1]
		return CFrame.new(item[2], item[3], item[4], item[5], item[6], item[7], item[8])
	end

	if ball[count][1] <= value then
		local item = ball[count]
		return CFrame.new(item[2], item[3], item[4], item[5], item[6], item[7], item[8])
	end

	local v4 = 2

	while ball[v4][1] < value do
		v4 += 1
	end

	local item = ball[v4 - 1]
	local item2 = ball[v4]
	local v5 = (value - item[1]) / (item2[1] - item[1])
	return CFrame.new(item[2], item[3], item[4], item[5], item[6], item[7], item[8]):Lerp(
		CFrame.new(item2[2], item2[3], item2[4], item2[5], item2[6], item2[7], item2[8]),
		v5
	)
end

local function copyPart(parent, instance, inverse: CFrame)
	local success, result = pcall(function()
		return instance:Clone()
	end)

	if not (success and result and result:IsA("BasePart")) then
		return
	end

	for _, child in result:GetChildren() do
		if
			child:IsA("SurfaceAppearance")
			or child:IsA("Decal")
			or child:IsA("Texture")
			or child:IsA("DataModelMesh")
		then
			continue
		end

		child:Destroy()
	end

	untag(result)
	still(result) -- inferred equivalent call
	result.CFrame = inverse * instance.CFrame
	result.Parent = parent
end

local function addPitch(parent, pitch: CFrame, flag: boolean)
	local inverse = pitch:Inverse()

	local world = script:FindFirstChild("World")

	if world then
		local field = world:FindFirstChild("Field")

		if field then
			for _, childName in v do
				local part = field:FindFirstChild(childName)

				if part and part:IsA("BasePart") then
					copyPart(parent, part, inverse)
				end
			end
		end

		local stadium

		if flag then
			stadium = world:FindFirstChild("Stadium")
		end

		if stadium then
			for _, part in stadium:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency < 1 then
					copyPart(parent, part, inverse)
				end
			end
		end
	else
		local field_Roblox = workspace:FindFirstChild("Field_Roblox")

		if field_Roblox then
			for _, childName in v do
				local part = field_Roblox:FindFirstChild(childName)

				if part and part:IsA("BasePart") then
					copyPart(parent, part, inverse)
				end
			end
		end

		if not flag then
			return
		end

		for _, childName in v2 do
			local folder = workspace:FindFirstChild(childName)

			if not folder then
				continue
			end

			for _, part in folder:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency < 1 then
					copyPart(parent, part, inverse)
				end
			end

			if folder:IsA("BasePart") then
				copyPart(parent, folder, inverse)
			end
		end
	end
end

local function stillLayer(parent, camera)
	local parent2 = parent.Parent

	if not (parent2 and parent2:IsA("GuiObject")) then
		return parent
	end

	local sceneStill = object[parent]

	if not sceneStill then
		sceneStill = Instance.new("ViewportFrame")
		sceneStill.Name = "SceneStill"
		object[parent] = sceneStill
	end

	sceneStill:ClearAllChildren()
	sceneStill.Active = false
	sceneStill.Selectable = false
	sceneStill.BorderSizePixel = 0
	sceneStill.AnchorPoint = parent.AnchorPoint
	sceneStill.Position = parent.Position
	sceneStill.Size = parent.Size
	sceneStill.ZIndex = parent.ZIndex - 1
	sceneStill.BackgroundColor3 = parent.BackgroundColor3
	sceneStill.BackgroundTransparency = parent.BackgroundTransparency
	sceneStill.ImageColor3 = parent.ImageColor3
	sceneStill.ImageTransparency = 0
	sceneStill.Ambient = parent.Ambient
	sceneStill.LightColor = parent.LightColor
	sceneStill.LightDirection = parent.LightDirection
	local clone = camera:Clone()
	clone.Parent = sceneStill
	sceneStill.CurrentCamera = clone
	sceneStill.Parent = parent2
	parent.BackgroundTransparency = 1
	return sceneStill
end

local function addSky(parent, sky)
	local parent2 = parent.Parent

	if not (parent2 and parent2:IsA("GuiObject")) then
		parent.BackgroundColor3 = sky.horizon
		return
	end

	parent.BackgroundTransparency = 1
	parent2.BackgroundColor3 = Color3.new(1, 1, 1)
	local sky2 = parent2:FindFirstChild("Sky")

	if not (sky2 and sky2:IsA("UIGradient")) then
		sky2 = Instance.new("UIGradient")
		sky2.Name = "Sky"
	end

	sky2.Rotation = 90
	local v4 = math.clamp(sky.at or 1, 0.01, 1)
	local color

	if v4 < 1 then
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, sky.top),
			ColorSequenceKeypoint.new(v4, sky.horizon),
			ColorSequenceKeypoint.new(1, sky.horizon)
		})
	else
		color = ColorSequence.new(sky.top, sky.horizon)
	end

	sky2.Color = color

	sky2.Parent = parent2
end

local function addBackdrop(parent, backdrop)
	local parent2 = parent.Parent

	if not (parent2 and parent2:IsA("GuiObject")) then
		return
	end

	parent.BackgroundTransparency = 1
	local backdrop2 = parent2:FindFirstChild("Backdrop")

	if not (backdrop2 and backdrop2:IsA("ImageLabel")) then
		backdrop2 = Instance.new("ImageLabel")
		backdrop2.Name = "Backdrop"
	end

	backdrop2.BackgroundTransparency = 1
	backdrop2.AnchorPoint = parent.AnchorPoint
	backdrop2.Position = parent.Position
	backdrop2.Size = parent.Size
	backdrop2.ScaleType = Enum.ScaleType.Crop
	backdrop2.Image = backdrop.image
	backdrop2.ZIndex = parent.ZIndex - 1
	backdrop2.Parent = parent2
end

return {
	build = function(childName: string, parent, p, callback, p2)
		local v4 = p or script
		local moduleScript = v4:FindFirstChild(childName)

		if not (moduleScript and moduleScript:IsA("ModuleScript")) then
			return nil
		end

		local success, result = pcall(require, moduleScript)

		if not success or type(result) ~= "table" then
			warn("[PlayMenu] scene " .. childName .. ": " .. tostring(result))
			return nil
		end

		local backdrop = result.backdrop
		local world = script:FindFirstChild("World")

		if not backdrop and result.pitch and not world then
			local field_Roblox = workspace:FindFirstChild("Field_Roblox")

			if field_Roblox and field_Roblox:GetAttribute("FieldBig") == true then
				local proServers = script:FindFirstChild("ProServers")
				local success2, result2 = pcall(function()
					if proServers and proServers:IsA("ModuleScript") then
						local module = require(proServers)
						return module
					end

					return nil
				end)

				if success2 and type(result2) == "table" then
					backdrop = result2.backdrop
				end
			end
		end

		local localPlayer = Players.LocalPlayer

		if result.pitch and not backdrop and not world and workspace.StreamingEnabled and localPlayer then
			pcall(function()
				localPlayer:RequestStreamAroundAsync(result.pitch.Position, 8)
			end)
		end

		parent:ClearAllChildren()
		local camera = Instance.new("Camera")
		camera.FieldOfView = result.camera.fov
		camera.CFrame = result.camera.cframe
		camera.Parent = parent
		parent.CurrentCamera = camera

		if result.light then
			parent.Ambient = result.light.ambient
			parent.LightColor = result.light.color
			parent.LightDirection = result.light.direction
		end

		if result.background then
			parent.BackgroundColor3 = result.background
		end

		if backdrop then
			addBackdrop(parent, backdrop)
		else
			if result.sky then
				addSky(parent, result.sky)
			end

			if result.pitch then
				addPitch(stillLayer(parent, camera), result.pitch, result.surroundings == true)
			end
		end

		local v5 = {}
		local v6

		if p2 and p2.randomSkins then
			v6 = shuffledTones()
		end

		for _, body in result.bodies do
			local model, sk = newBody(body.kit)

			if model and sk then
				local v7 = {
					model = model,
					sk = sk,
					track = trackOf(body),
					anchor = body.anchor,
					carried = {}
				}

				if type(body.wear) == "table" then
					wear(model, sk, body.wear, v7.carried)
				end

				if v6 then
					skinTo(model, v6[#v5 % #v6 + 1]) -- inferred equivalent call
				end

				table.insert(v5, v7)

				if not callback then
					model.Parent = parent
				end
			end

			if callback then
				callback()
			end
		end

		local props = v4:FindFirstChild("Props")
		local v7 = {}

		for _, v8 in result.props or {} do
			local part = props and props:FindFirstChild(v8.asset)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			local clone = part:Clone()
			untag(clone)
			still(clone) -- inferred equivalent call
			local v9 = v8.body and v5[v8.body]
			local part2 = v9 and v9.model:FindFirstChild(v8.part)

			if v9 and part2 and part2:IsA("BasePart") then
				table.insert(v9.carried, { part = clone, on = part2, offset = v8.cframe })
			else
				clone.CFrame = v8.cframe
				table.insert(v7, clone)
			end

			clone.Parent = parent
		end

		local v8

		if result.ball then
			v8 = ballCopy()
		else
			v8 = nil
		end

		if v8 then
			v8.Parent = parent
		end

		local duration = result.duration
		local v9 = nil
		local function pose(value: number)
			value = math.clamp(value, 0, duration)

			if value == v9 then
				return
			end

			v9 = value

			for _, v10 in v5 do
				local sample, v11, v12 = Emotes.sample(v10.track, value)
				local sk = v10.sk
				local solve = sk:solve({
					pelvis = sk:pelvisFrom(v10.anchor * sample, v10.anchor.Rotation * v11),
					q = v12
				})

				for k, cframe in solve do
					local part = sk.parts[k]

					if part then
						part.CFrame = cframe
					end
				end

				BodyLook.follow(v10.model)

				for _, v13 in v10.carried do
					v13.part.CFrame = v13.on.CFrame * v13.offset
				end
			end

			if v8 and result.ball then
				v8.CFrame = ballAt(result.ball, value)
			end
		end
		pose(0)

		if callback then
			for _, v10 in v5 do
				v10.model.Parent = parent
				callback()
			end
		end

		return { duration = duration, pose = pose }
	end
}