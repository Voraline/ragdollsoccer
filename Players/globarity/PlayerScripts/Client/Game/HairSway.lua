game:GetService("CollectionService")
game:GetService("RunService")

local v = {}

local function build(part)
	local hairRoot = part:FindFirstChild("HairRoot")

	if not (hairRoot and hairRoot:IsA("Bone")) then
		return nil
	end

	local cframe = hairRoot.CFrame
	local v2 = {}

	for _, bone in hairRoot:GetDescendants() do
		if not bone:IsA("Bone") then
			continue
		end

		local v3, v4 = string.match(bone.Name, "^Chain(%d+)_(%d+)$")

		if not v3 then
			continue
		end

		local v5 = tonumber(v3)
		v2[v5] = v2[v5] or {}
		table.insert(v2[v5], { j = tonumber(v4), bone = bone })
	end

	local chains = {}

	for _, list in v2 do
		table.sort(list, function(a, b): boolean
			return a.j < b.j
		end)

		local bones = {}
		local positions = {}
		local restCF = {}

		for k, item in list do
			local v3 = item.bone
			local v4 = cframe
			local v5 = {}

			while v3 and v3 ~= hairRoot do
				table.insert(v5, 1, v3)
				v3 = v3.Parent
			end

			for _, v6 in v5 do
				v4 *= v6.CFrame
			end

			local bone = item.bone
			local position = v4.Position
			bones[k] = bone
			positions[k] = position
			restCF[k] = v4
		end

		if not (#bones >= 2) then
			continue
		end

		local magnitudes = {}

		for i = 2, #positions do
			magnitudes[i] = (positions[i] - positions[i - 1]).Magnitude
		end

		table.insert(chains, {
			bones = bones,
			rest = positions,
			restCF = restCF,
			len = magnitudes,
			pos = {},
			prev = {}
		})
	end

	if #chains == 0 then
		return nil
	end

	local headCentre = part:GetAttribute("HeadCentre")

	if typeof(headCentre) ~= "Vector3" then
		local hairAttachment = part:FindFirstChild("HairAttachment")

		if hairAttachment and hairAttachment:IsA("Attachment") then
			headCentre = hairAttachment.Position - Vector3.new(0, 0.594, 0)
		else
			headCentre = cframe.Position
		end
	end

	return {
		part = part,
		root = hairRoot,
		rootCF = cframe,
		chains = chains,
		headCentre = headCentre,
		smoothed = nil,
		last = nil,
		acc = 0,
		resting = true
	}
end

local function settle(p, cframe: CFrame)
	for _, chain in p.chains do
		for k, v2 in chain.rest do
			local v3 = cframe * v2
			chain.pos[k] = v3
			chain.prev[k] = v3
		end
	end

	p.smoothed = cframe
	p.last = cframe
	p.acc = 0
end

local function rest(p)
	for _, chain in p.chains do
		for _, bone in chain.bones do
			bone.Transform = CFrame.identity
		end
	end

	p.resting = true
end

local function outside(vector3: Vector3, cframe: CFrame, vector3_2: Vector3) -- 2 equivalent calls inferred from this helper
	local v2 = cframe:PointToObjectSpace(vector3) / vector3_2
	local magnitude = v2.Magnitude

	if magnitude >= 1 or magnitude < 1e-6 then
		return vector3
	end

	return cframe * (v2 / magnitude * vector3_2)
end

local function chestOf(instance) -- 1 equivalent call inferred from this helper
	local model = instance:FindFirstAncestorOfClass("Model")
	local chest = model and model:FindFirstChild("Chest")
	return if chest and chest:IsA("BasePart") then chest else nil
end

local function step(data, cframe: CFrame, p: number, instance)
	local part = data.part
	local v2 = math.clamp(part:GetAttribute("SwayStiffness") or 0.3, 0, 1)
	local v3 = math.clamp(part:GetAttribute("SwayDamping") or 0.1, 0, 1)
	local v4 = (part:GetAttribute("SwayGravity") or 1) * workspace.Gravity
	local v5 = 1 - (1 - v2) ^ (p * 60)
	local v6 = (1 - v3) ^ (p * 60)

	local v7 = (Vector3.new(0, -1, 0) + cframe.UpVector) * v4 * p * p
	local v8 = cframe * CFrame.new(data.headCentre)
	local cframe2, v9

	if instance then
		cframe2 = instance.CFrame
		v9 = instance.Size * Vector3.new(0.5, 0.48, 0.5) + Vector3.new(0.04, 0.04, 0.04)
	end

	for _, chain in data.chains do
		local pos = chain.pos
		local prev = chain.prev
		pos[1] = cframe * chain.rest[1]
		prev[1] = pos[1]

		for i = 2, #pos do
			local po = pos[i]
			local v10 = cframe * chain.rest[i]
			local v11 = (po - prev[i]) * v6
			prev[i] = po
			local v12 = po + v11 + v7 + (v10 - po) * v5

			local po2 = pos[i - 1]
			local unit = (v10 - cframe * chain.rest[i - 1]).Unit
			local v13 = v12 - po2
			local magnitude = v13.Magnitude
			local vector

			if magnitude > 1e-6 then
				vector = v13 / magnitude
			else
				vector = unit
			end

			local dot = vector:Dot(unit)

			if dot < 0.25881904510252074 then
				local v14 = vector - unit * dot

				if v14.Magnitude > 1e-6 then
					vector = unit * 0.25881904510252074 + v14.Unit * 0.9659258262890683
				else
					vector = unit
				end
			end

			local v14 = outside(po2 + vector * chain.len[i], v8, Vector3.new(0.84000003, 0.77000004, 0.74)) -- inferred equivalent call

			if cframe2 then
				v14 = outside(v14, cframe2, v9) -- inferred equivalent call
			end

			pos[i] = v14
		end
	end
end

local function fromTo(unit: Vector3, unit2: Vector3) -- 1 equivalent call inferred from this helper
	local cross = unit:Cross(unit2)
	local magnitude = cross.Magnitude
	local v2 = math.clamp(unit:Dot(unit2), -1, 1)

	if magnitude < 1e-6 then
		return CFrame.identity
	end

	return CFrame.fromAxisAngle(cross / magnitude, (math.atan2(magnitude, v2)))
end

local function pose(p, cframe: CFrame)
	for _, chain in p.chains do
		local count = #chain.bones
		local v2 = table.create(count)

		for i = 1, count do
			v2[i] = cframe:PointToObjectSpace(chain.pos[i])
		end

		for i = 1, count - 1 do
			local cframe2 = chain.restCF[i]
			local v3 = chain.rest[i + 1] - chain.rest[i]
			local v4 = v2[i + 1] - v2[i]
			local v5

			if v3.Magnitude > 1e-6 and v4.Magnitude > 1e-6 then
				v5 = fromTo(v3.Unit, v4.Unit) -- inferred equivalent call
			else
				v5 = CFrame.identity
			end

			local v6 = CFrame.new(v2[i]) * v5 * cframe2.Rotation
			chain.bones[i].Transform = cframe2:Inverse() * v6
		end
	end

	p.resting = false
end

local function update(p: number)
	local currentCamera = workspace.CurrentCamera
	local v2 = not currentCamera and Vector3.new(0, 0, 0) or currentCamera.CFrame.Position

	for k, v3 in v do
		if not k:IsDescendantOf(workspace) then
			continue
		end

		local cframe = k.CFrame

		if (cframe.Position - v2).Magnitude > 140 or k.LocalTransparencyModifier >= 1 then
			if not v3.resting then
				rest(v3)
			end

			v3.last = nil
		else
			if not v3.last or (cframe.Position - v3.last.Position).Magnitude > 12 then
				settle(v3, cframe)
			end

			local lerped = v3.smoothed:Lerp(cframe, 1 - math.exp(-p / 0.025))
			v3.acc = math.min(v3.acc + p, 1 / 15)
			local v4 = math.floor(v3.acc / (1 / 120))
			v3.acc -= v4 * (1 / 120)
			local last = v3.last
			local chest = chestOf(k) -- inferred equivalent call

			for i = 1, v4 do
				step(v3, last:Lerp(lerped, i / v4), 1 / 120, chest)
			end

			if v4 > 0 then
				v3.last = lerped
			end

			v3.smoothed = lerped
			pose(v3, lerped)
		end
	end
end

local function add(part)
	if not part:IsA("MeshPart") or v[part] or not part:IsDescendantOf(workspace) then
		return
	end

	local v2 = build(part)

	if v2 then
		v[part] = v2
	end
end

local function remove(p)
	v[p] = nil
end

return {
	OnStart = function() end
}