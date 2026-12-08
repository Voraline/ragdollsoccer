--!native
local AssetService = game:GetService("AssetService")

local FlagMesh = {}
FlagMesh.POLE_SIDES = 10
FlagMesh.FLAG_V = 0.71484375
FlagMesh.POLE_UV = Vector2.new(0.5, 0.94)

local function padBounds(object, half: Vector3, p: number)
	for _, v in { -half, half } do
		object:SetFaceUVs(object:AddTriangle(object:AddVertex(v), object:AddVertex(v), object:AddVertex(v)), {
			p,
			p,
			p
		})
	end
end

local function fixSize(result)
	local vertices = result:GetVertices()
	local positions = table.create(#vertices)

	for k, vertex in vertices do
		positions[k] = result:GetPosition(vertex)
		result:SetPosition(vertex, (Vector3.new(k, 0, 0)))
	end

	local success, result2 = pcall(function()
		return AssetService:CreateEditableMeshAsync(Content.fromObject(result), { FixedSize = true })
	end)
	local v

	if success then
		if result2 == nil then
			v = false
		else
			v = #result2:GetVertices() == #vertices
		end
	else
		v = success
	end

	if v then
		for k, vertex in vertices do
			local success2, position = pcall(result2.GetPosition, result2, vertex)

			if not success2 or math.abs(position.X - k) > 0.01 then
				v = false
				break
			end
		end
	end

	if success and result2 and not v then
		result2:Destroy()
	end

	if not v then
		result2 = result
	end

	for k, vertex in vertices do
		result2:SetPosition(vertex, positions[k])
	end

	if v then
		result:Destroy()
	end

	return result2
end

function FlagMesh.new(data)
	local success, result = pcall(function()
		return AssetService:CreateEditableMesh()
	end)

	if not (success and result) then
		return nil
	end

	local POLE_SIDES = FlagMesh.POLE_SIDES
	local poleColor = data.poleColor
	local v = result:AddColor(poleColor, 1)
	local clothColor = data.clothColor
	local v2 = result:AddColor(clothColor, 1)
	local POLE_UV = FlagMesh.POLE_UV
	local v3 = result:AddUV(POLE_UV)
	local function tri(p: number, p2: number, p3: number, p4: number, p5)
		local v4 = result:AddTriangle(p, p2, p3)
		result:SetFaceColors(v4, { p4, p4, p4 })
		result:SetFaceUVs(v4, p5 or { v3, v3, v3 })
	end

	local v4 = data.cols * data.rows
	local poles = {}
	local cloths = {}

	for i = 1, data.flags do
		local rings = {}

		for j = 1, data.polePoints + 1 do
			local v5 = table.create(POLE_SIDES)

			for k = 1, POLE_SIDES do
				v5[k] = result:AddVertex(Vector3.new(0, 0, 0))
			end

			rings[j] = v5
		end

		local apex = result:AddVertex(Vector3.new(0, 0, 0))

		for j = 1, #rings - 1 do
			local v5 = rings[j]
			local v6 = rings[j + 1]

			for k = 1, POLE_SIDES do
				local v7 = k % POLE_SIDES + 1
				tri(v5[k], v5[v7], v6[v7], v)
				tri(v5[k], v6[v7], v6[k], v)
			end
		end

		local v5 = rings[#rings]

		for j = 1, POLE_SIDES do
			tri(v5[j], v5[j % POLE_SIDES + 1], apex, v)
		end

		poles[i] = { rings = rings, apex = apex }

		local front = table.create(v4)
		local back = table.create(v4)

		for j = 1, v4 do
			front[j] = result:AddVertex(Vector3.new(0, 0, 0))
		end

		for j = 1, v4 do
			back[j] = result:AddVertex(Vector3.new(0, 0, 0))
		end

		local v6 = table.create(v4)
		local v7 = table.create(v4)

		for j = 1, v4 do
			local v8 = (j - 1) % data.cols
			local v9 = (j - 1) // data.cols
			local v10 = v8 / (data.cols - 1)
			local v11 = (1 - v9 / (data.rows - 1)) * FlagMesh.FLAG_V
			v6[j] = result:AddUV(Vector2.new(v10, v11))
			local v12 = 1 - v10
			v7[j] = result:AddUV(Vector2.new(v12, v11))
		end

		for _, v8 in data.tris do
			tri(front[v8[1]], front[v8[2]], front[v8[3]], v2, { v6[v8[1]], v6[v8[2]], v6[v8[3]] })
			tri(back[v8[1]], back[v8[3]], back[v8[2]], v2, { v7[v8[1]], v7[v8[3]], v7[v8[2]] })
		end

		cloths[i] = { front = front, back = back }
	end

	local v5 = result
	padBounds(v5, data.half, v3)
	result = fixSize(result)
	return { em = result, poles = poles, cloths = cloths, radius = data.radius }
end

function FlagMesh.newPart(p, name: string)
	local success, result = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromObject(p.em), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		})
	end)

	if not success then
		warn("CornerFlags: could not create live mesh:", result)
		return nil
	end

	result.Name = name

	result.Archivable = false
	result.Anchored = true
	result.CanCollide = false
	result.CanQuery = false
	result.CanTouch = false
	result.CastShadow = true
	return result
end

function FlagMesh.drawPole(data, p: number, list, list2)
	local em = data.em
	local radius = data.radius
	local pole = data.poles[p]
	local rings = pole.rings
	local POLE_SIDES = FlagMesh.POLE_SIDES

	local count = #list
	local vector = Vector3.new(1, 0, 0)

	for i = 1, count + 1 do
		local v, vector2, v2

		if i <= count then
			v = list[i]
			vector2 = list2[i]
			v2 = radius
		else
			vector2 = list2[count]
			v = list[count] + vector2 * (radius * 0.45)
			v2 = radius * 0.8
		end

		vector = (vector - vector2 * vector:Dot(vector2)).Unit
		local cross = vector2:Cross(vector)
		local ring = rings[i]

		for j = 1, POLE_SIDES do
			local v3 = (j - 1) / POLE_SIDES * 2 * 3.141592653589793
			em:SetPosition(ring[j], v + (vector * math.cos(v3) + cross * math.sin(v3)) * v2)
		end
	end

	em:SetPosition(pole.apex, list[count] + list2[count] * (radius * 0.75))
end

function FlagMesh.drawCloth(p, p2: number, list, list2, p3: number)
	local em = p.em
	local cloth = p.cloths[p2]
	local front = cloth.front
	local back = cloth.back

	for i = 1, #list do
		local vector3 = list2[i] * p3
		em:SetPosition(front[i], list[i] + vector3)
		em:SetPosition(back[i], list[i] - vector3)
	end
end

return FlagMesh