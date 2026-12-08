--!native
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local NetSim = require((Game:WaitForChild("SoccerNet"):WaitForChild("NetSim")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local object = setmetatable({}, { __mode = "k" })

local set = {}
local v = { SurfaceAppearance = true, Decal = true, Texture = true, SpecialMesh = true }
local Recorder = {}
Recorder.KEEP = 18
Recorder.HZ = 60
local v2 = {}
local count = 0
local v3 = {}
local v4 = false
local v5 = -1e999
local v6 = nil
local v7 = nil
local v8 = 0
local v9 = {}
local v10 = 1

for _, v11 in BodyLook.ALL do
	set[v11] = true
end

local function segOf(instance)
	if instance.Name ~= BodyLook.NAME and instance.Name ~= BodyLook.SKIN then
		return nil
	end

	local attribute = instance:GetAttribute(BodyLook.ON_ATTR)

	if type(attribute) == "string" then
		return if set[attribute] then attribute else nil
	else
		local parent = instance.Parent

		if not parent then
			return nil
		end

		if parent:IsA("BasePart") then
			return if set[parent.Name] then parent.Name else nil
		else
			local cframe = instance.CFrame
			local v11 = 0.25
			local name = nil

			for _, part in parent:GetChildren() do
				if not (part ~= instance and part:IsA("BasePart") and set[part.Name]) then
					continue
				end

				local cframe2 = part.CFrame
				local magnitude = (cframe2.Position - cframe.Position).Magnitude

				if not (magnitude < v11 and cframe2.LookVector:Dot(cframe.LookVector) > 0.999 and cframe2.UpVector:Dot(cframe.UpVector) > 0.999) then
					continue
				end

				name = part.Name
				v11 = magnitude
			end

			return name
		end
	end
end

local object2 = setmetatable({}, { __mode = "k" })
local function bodyParts(folder)
	local v11 = object2[folder]

	if v11 then
		return v11
	end

	local parts = {}

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") and (part.Transparency < 1 or part.Name == "Pelvis") then
			table.insert(parts, part)
		end
	end

	object2[folder] = parts
	local connections = {}
	local function forget() -- 1 equivalent call inferred from this helper
		object2[folder] = nil

		for _, connection in connections do
			connection:Disconnect()
		end
	end
	connections[1] = folder.DescendantAdded:Connect(forget)
	connections[2] = folder.DescendantRemoving:Connect(forget)
	connections[3] = folder.AncestryChanged:Connect(function()
		if not folder.Parent then
			forget() -- inferred equivalent call
		end
	end)
	return parts
end

function Recorder.copyOf(instance)
	local children = {}

	for _, child in instance:GetChildren() do
		if v[child.ClassName] or not child.Archivable then
			continue
		end

		child.Archivable = false
		table.insert(children, child)
	end

	local success, result = pcall(function()
		return instance:Clone()
	end)

	for _, v11 in children do
		v11.Archivable = true
	end

	if not (success and result) then
		return nil
	end

	for _, child in result:GetChildren() do
		if not v[child.ClassName] then
			child:Destroy()
		end
	end

	for _, tag in result:GetTags() do
		result:RemoveTag(tag)
	end

	for k in result:GetAttributes() do
		result:SetAttribute(k, nil)
	end

	result.Anchored = true
	result.CanCollide = false
	result.CanTouch = false
	result.CanQuery = false
	result.Massless = true
	result.LocalTransparencyModifier = 1
	return result
end

local function track(part, owner: string, last: number)
	local v11 = v2[part]

	if not v11 then
		count += 1
		v11 = {
			id = count,
			part = part,
			copy = Recorder.copyOf(part),
			owner = owner,
			pelvis = part.Name == "Pelvis",
			seg = segOf(part),
			ball = owner == "",
			last = last
		}

		v2[part] = v11
		v3[count] = v11
	end

	v11.last = last
	return v11
end

local function bodies()
	local localPlayer = Players.LocalPlayer
	local inBotMatch = localPlayer:GetAttribute("InBotMatch") == true
	local models = {}

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		local botMatchBody = model:GetAttribute("BotMatchBody") == true
		local v11

		if inBotMatch then
			v11 = botMatchBody or model == localPlayer.Character
		else
			v11 = model.Parent == workspace or botMatchBody
		end

		if not (model:IsA("Model") and v11 and model:GetAttribute("Team") ~= nil) then
			continue
		end

		table.insert(models, model)
	end

	return models
end

local function visible(instance): boolean -- 3 equivalent calls inferred from this helper
	return (instance.Transparency < 1 or instance.Name == "Pelvis")
		and instance.LocalTransparencyModifier < 1
		and instance.Parent ~= nil
end

function Recorder.nets()
	local sims = {}

	if pcall(function()
		for _, body in World.get().bodies do
			if body.sim and body.sim.ems then
				table.insert(sims, body.sim)
			end
		end
	end) then
		return sims
	end

	return {}
end

function Recorder.extraOf(object3)
	if NetSim.BILLOW > 0 then
		return (object3:billow())
	end

	return nil
end

local function netShape(p)
	local v11 = object[p]

	if v11 and p.asleep then
		return v11
	end

	local pos = p.pos
	local result = table.create(#pos)
	local extra = Recorder.extraOf(p)

	for i = 1, #pos do
		local v12

		if extra then
			v12 = pos[i] + extra[i]
		else
			v12 = pos[i]
		end

		result[i] = v12
	end

	object[p] = result
	return result
end

local function record()
	if v4 then
		return
	end

	local v11 = workspace:GetServerTimeNow()

	if v11 - v5 < 0.9 / Recorder.HZ then
		return
	end

	v5 = v11
	local v12 = {}

	for _, v13 in bodies() do
		for _, v14 in bodyParts(v13) do
			if visible(v14) then -- inferred equivalent call
				table.insert(v12, track(v14, v13.Name, v11))
			end
		end

		local child = workspace:FindFirstChild(v13.Name .. " (drawn)")

		if not child then
			continue
		end

		for _, v14 in bodyParts(child) do
			if visible(v14) then -- inferred equivalent call
				table.insert(v12, track(v14, v13.Name, v11))
			end
		end
	end

	local ballView = workspace:FindFirstChild("BallView")

	if ballView and ballView:IsA("BasePart") and visible(ballView) then -- inferred equivalent call
		table.insert(v12, track(ballView, "", v11))
	end

	local ids = v6
	local slot = v7
	local v13

	if ids == nil then
		v13 = false
	else
		v13 = #ids == #v12
	end

	if v13 and ids then
		for k, v14 in v12 do
			if ids[k] ~= v14.id then
				v13 = false
				break
			end
		end
	end

	if not (v13 and ids and slot) then
		ids = table.create(#v12)
		slot = {}

		for k, v14 in v12 do
			ids[k] = v14.id
			slot[v14.id] = k
		end

		v6 = ids
		v7 = slot
	end

	local buf = buffer.create(#v12 * 12 * 4)

	for k, v14 in v12 do
		local v15 = (k - 1) * 12 * 4
		local components, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26 = v14.part.CFrame:GetComponents()
		buffer.writef32(buf, v15, components)
		buffer.writef32(buf, v15 + 4, v16)
		buffer.writef32(buf, v15 + 8, v17)
		buffer.writef32(buf, v15 + 12, v18)
		buffer.writef32(buf, v15 + 16, v19)
		buffer.writef32(buf, v15 + 20, v20)
		buffer.writef32(buf, v15 + 24, v21)
		buffer.writef32(buf, v15 + 28, v22)
		buffer.writef32(buf, v15 + 32, v23)
		buffer.writef32(buf, v15 + 36, v24)
		buffer.writef32(buf, v15 + 40, v25)
		buffer.writef32(buf, v15 + 44, v26)
	end

	local nets = {}

	for k, v14 in Recorder.nets() do
		nets[k] = netShape(v14)
	end

	v8 += 1
	v9[v8] = {
		t = v11,
		ids = ids,
		slot = slot,
		buf = buf,
		nets = nets
	}

	local v14 = v11 - Recorder.KEEP

	while v10 < v8 and v9[v10].t < v14 do
		v9[v10] = nil
		v10 += 1
	end

	if v10 > 600 then
		v9 = table.move(v9, v10, v8, 1, {})
		v8 -= v10 - 1
		v10 = 1
	end

	local v15 = v9[v10]

	if v15 then
		v11 = v15.t
	end

	for k, v16 in v2 do
		if not (v16.last < v11) then
			continue
		end

		v2[k] = nil
		v3[v16.id] = nil

		if v16.copy then
			v16.copy:Destroy()
		end
	end
end

function Recorder.cframe(p, p2: number)
	local v11 = p.slot[p2]

	if not v11 then
		return nil
	end

	local buf = p.buf
	local v12 = (v11 - 1) * 12 * 4
	return CFrame.new(
		buffer.readf32(buf, v12),
		buffer.readf32(buf, v12 + 4),
		buffer.readf32(buf, v12 + 8),
		buffer.readf32(buf, v12 + 12),
		buffer.readf32(buf, v12 + 16),
		buffer.readf32(buf, v12 + 20),
		buffer.readf32(buf, v12 + 24),
		buffer.readf32(buf, v12 + 28),
		buffer.readf32(buf, v12 + 32),
		buffer.readf32(buf, v12 + 36),
		buffer.readf32(buf, v12 + 40),
		(buffer.readf32(buf, v12 + 44))
	)
end

function Recorder.position(p, p2: number)
	local v11 = p.slot[p2]

	if not v11 then
		return nil
	end

	local buf = p.buf
	local v12 = (v11 - 1) * 12 * 4
	return (Vector3.new(buffer.readf32(buf, v12), buffer.readf32(buf, v12 + 4), (buffer.readf32(buf, v12 + 8))))
end

function Recorder.between(p: number, p2: number)
	local result = {}

	for i = v10, v8 do
		local v11 = v9[i]
		local v12

		if i < v8 then
			v12 = v9[i + 1]
		end

		if (v12 == nil or p <= v12.t) and v11.t <= p2 then
			table.insert(result, v11)
		elseif p2 < v11.t then
			table.insert(result, v11)
			return result
		end
	end

	return result
end

function Recorder.track(p: number)
	return v3[p]
end

function Recorder.pause(flag: boolean)
	v4 = flag
end

function Recorder.refresh()
	for k, v11 in v2 do
		if not k.Parent then
			continue
		end

		local copy = Recorder.copyOf(k)

		if not copy then
			continue
		end

		if v11.copy then
			v11.copy:Destroy()
		end

		v11.copy = copy
	end
end

function Recorder.start()
	RunService:BindToRenderStep("InstantReplayRecord", Enum.RenderPriority.Last.Value + 20, record)
end

return Recorder