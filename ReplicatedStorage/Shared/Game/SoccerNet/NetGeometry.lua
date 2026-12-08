local NetGeometry = {}
NetGeometry.HALF_WIDTH = 13.285714285714285
NetGeometry.TOP = 8.928571428571427
NetGeometry.DEPTH_TOP = 40 / 7
NetGeometry.DEPTH_BOTTOM = 7.142857142857142
NetGeometry.CELL = 5 / 7
NetGeometry.CORD_RADIUS = 0.024999999999999998
NetGeometry.ROOF_SAG = 3 / 14
NetGeometry.SIDES = 3

function NetGeometry.build()
	local HALF_WIDTH = NetGeometry.HALF_WIDTH
	local top = NetGeometry.TOP
	local DEPTH_TOP = NetGeometry.DEPTH_TOP
	local DEPTH_BOTTOM = NetGeometry.DEPTH_BOTTOM
	local cell = NetGeometry.CELL
	local rest = {}
	local pinned = {}
	local v = {}

	local function node(vector3: Vector3, flag: boolean)
		local v2 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
		local v3 = v[v2]

		if v3 then
			if flag then
				pinned[v3] = true
			end

			return v3
		else
			local v4 = #rest + 1
			rest[v4] = vector3
			pinned[v4] = flag
			v[v2] = v4
			return v4
		end
	end

	local v2 = math.round(2 * HALF_WIDTH / cell)
	local v3 = math.round(top / cell)
	local v4 = math.round(DEPTH_TOP / cell)
	local v5 = math.round(DEPTH_BOTTOM / cell)
	local function zAt(i) -- 4 equivalent calls inferred from this helper
		return -HALF_WIDTH + 2 * HALF_WIDTH * i / v2
	end
	local function hAt(i) -- 4 equivalent calls inferred from this helper
		return top * i / v3
	end
	local function backX(p) -- 4 equivalent calls inferred from this helper
		return DEPTH_BOTTOM + (DEPTH_TOP - DEPTH_BOTTOM) * (p / top)
	end
	local function roofY(p, p2) -- 3 equivalent calls inferred from this helper
		local v6 = p / DEPTH_TOP
		local v7 = (p2 + HALF_WIDTH) / (2 * HALF_WIDTH)
		return top - NetGeometry.ROOF_SAG * 16 * v6 * (1 - v6) * v7 * (1 - v7)
	end

	local cords = {}
	local cordNormal = {}
	local unit = Vector3.new(top, DEPTH_BOTTOM - DEPTH_TOP, 0).Unit

	local function addCord(p, p2) -- 6 equivalent calls inferred from this helper
		table.insert(cords, p)
		table.insert(cordNormal, p2)
	end

	for i = 0, v2 do
		local v6 = {}

		for j = 0, v3 do
			local v7 = hAt(j) -- inferred equivalent call
			local vector3 = Vector3.new(backX(v7), v7, zAt(i)) -- inferred equivalent call
			local v8 = j == 0 or j == v3 or i == 0 or i == v2
			local v9 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
			local v10 = v[v9]

			if v10 then
				if v8 then
					pinned[v10] = true
				end
			else
				v10 = #rest + 1
				rest[v10] = vector3
				pinned[v10] = v8
				v[v9] = v10
			end

			table.insert(v6, v10)
		end

		addCord(v6, unit) -- inferred equivalent call
	end

	for i = 1, v3 do
		local v6 = hAt(i) -- inferred equivalent call
		local v7 = {}

		for j = 0, v2 do
			local vector3 = Vector3.new(backX(v6), v6, zAt(j)) -- inferred equivalent call
			local v8 = i == v3 or j == 0 or j == v2
			local v9 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
			local v10 = v[v9]

			if v10 then
				if v8 then
					pinned[v10] = true
				end
			else
				v10 = #rest + 1
				rest[v10] = vector3
				pinned[v10] = v8
				v[v9] = v10
			end

			table.insert(v7, v10)
		end

		addCord(v7, unit) -- inferred equivalent call
	end

	for i = 0, v2 do
		local v6 = {}

		for j = 0, v4 do
			local v7 = DEPTH_TOP * j / v4
			local v8 = zAt(i) -- inferred equivalent call
			local vector3 = Vector3.new(v7, roofY(v7, v8), v8) -- inferred equivalent call
			local v9 = j == 0 or j == v4 or i == 0 or i == v2
			local v10 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
			local v11 = v[v10]

			if v11 then
				if v9 then
					pinned[v11] = true
				end
			else
				v11 = #rest + 1
				rest[v11] = vector3
				pinned[v11] = v9
				v[v10] = v11
			end

			table.insert(v6, v11)
		end

		addCord(v6, Vector3.new(0, 1, 0)) -- inferred equivalent call
	end

	for i = 1, v4 - 1 do
		local v6 = DEPTH_TOP * i / v4
		local v7 = {}

		for j = 0, v2 do
			local v8 = zAt(j) -- inferred equivalent call
			local vector3 = Vector3.new(v6, roofY(v6, v8), v8) -- inferred equivalent call
			local v9 = j == 0 or j == v2
			local v10 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
			local v11 = v[v10]

			if v11 then
				if v9 then
					pinned[v11] = true
				end
			else
				v11 = #rest + 1
				rest[v11] = vector3
				pinned[v11] = v9
				v[v10] = v11
			end

			table.insert(v7, v11)
		end

		addCord(v7, Vector3.new(0, 1, 0)) -- inferred equivalent call
	end

	local v6 = cell * 0.35

	for _, v7 in { -HALF_WIDTH, HALF_WIDTH } do
		for i = 1, v3 - 1 do
			local v8 = hAt(i) -- inferred equivalent call
			local v9 = backX(v8) -- inferred equivalent call
			local v10 = {}

			for j = 0, v5 do
				local v11 = DEPTH_BOTTOM * j / v5

				if not (v11 < v9 - v6) then
					continue
				end

				local vector3 = Vector3.new(v11, v8, v7)
				local v12 = j == 0
				local v13 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
				local v14 = v[v13]

				if v14 then
					if v12 then
						pinned[v14] = true
					end
				else
					v14 = #rest + 1
					rest[v14] = vector3
					pinned[v14] = v12
					v[v13] = v14
				end

				table.insert(v10, v14)
			end

			local vector3 = Vector3.new(v9, v8, v7)
			local v11 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
			local v12 = v[v11]

			if v12 then
				pinned[v12] = true
			else
				v12 = #rest + 1
				rest[v12] = vector3
				pinned[v12] = true
				v[v11] = v12
			end

			table.insert(v10, v12)
			addCord(v10, Vector3.new(0, 0, (math.sign(v7)))) -- inferred equivalent call
		end

		for i = 1, v5 - 1 do
			local v8 = DEPTH_BOTTOM * i / v5
			local v9 = {}

			for j = 0, v3 - 1 do
				local v10 = hAt(j) -- inferred equivalent call

				if not (v8 < backX(v10) - v6) then -- inferred equivalent call
					continue
				end

				local vector3 = Vector3.new(v8, v10, v7)
				local v11 = j == 0
				local v12 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
				local v13 = v[v12]

				if v13 then
					if v11 then
						pinned[v13] = true
					end
				else
					v13 = #rest + 1
					rest[v13] = vector3
					pinned[v13] = v11
					v[v12] = v13
				end

				table.insert(v9, v13)
			end

			local v10 = math.min(top, top * (DEPTH_BOTTOM - v8) / (DEPTH_BOTTOM - DEPTH_TOP))

			if top - 0.001 <= v10 then
				local vector3 = Vector3.new(v8, roofY(v8, v7), v7) -- inferred equivalent call
				local v11 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
				local v12 = v[v11]

				if v12 then
					pinned[v12] = true
				else
					v12 = #rest + 1
					rest[v12] = vector3
					pinned[v12] = true
					v[v11] = v12
				end

				table.insert(v9, v12)
			else
				local vector3 = Vector3.new(v8, v10, v7)
				local v11 = string.format("%.2f,%.2f,%.2f", vector3.X, vector3.Y, vector3.Z)
				local v12 = v[v11]

				if v12 then
					pinned[v12] = true
				else
					v12 = #rest + 1
					rest[v12] = vector3
					pinned[v12] = true
					v[v11] = v12
				end

				table.insert(v9, v12)
			end

			if #v9 >= 2 then
				addCord(v9, Vector3.new(0, 0, (math.sign(v7)))) -- inferred equivalent call
			end
		end
	end

	local set = {}
	local links = {}
	local linkNormal = {}

	for k, v7 in cords do
		for i = 1, #v7 - 1 do
			local v8 = v7[i]
			local v9 = v7[i + 1]

			if v8 == v9 then
				continue
			end

			local v10 = math.min(v8, v9) * 100000 + math.max(v8, v9)

			if set[v10] then
				continue
			end

			set[v10] = true
			table.insert(links, { v8, v9 })
			table.insert(linkNormal, cordNormal[k])
		end
	end

	return {
		rest = rest,
		pinned = pinned,
		links = links,
		linkNormal = linkNormal,
		cords = cords,
		cordNormal = cordNormal
	}
end

function NetGeometry.fillMesh(object, p, vector3: Vector3, callback)
	local sides = NetGeometry.SIDES
	local CORD_RADIUS = NetGeometry.CORD_RADIUS

	local v = {}
	local result = {}
	local result2 = {}
	local result3 = {}

	for k, cord in p.cords do
		local v2 = {}
		local function ringAt(p2: number)
			local v3 = v2[p2]

			if v3 then
				return v3
			end

			local v4 = cord[p2]
			local v5 = p.rest[v4]
			local v6 = p.rest[cord[math.max(p2 - 1, 1)]]
			local unit = (p.rest[cord[math.min(p2 + 1, #cord)]] - v6).Unit
			local unit2 = unit:Cross(math.abs(unit.Y) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)).Unit
			local unit3 = unit:Cross(unit2).Unit
			local result4 = {}

			for i = 0, sides - 1 do
				local v7 = 6.283185307179586 * i / sides
				local v8 = (unit2 * math.cos(v7) + unit3 * math.sin(v7)) * CORD_RADIUS
				local v9 = object:AddVertex(v5 + v8 - vector3)
				v[v9] = object:AddNormal(v8.Unit)
				table.insert(result, v9)
				table.insert(result2, v4)
				table.insert(result3, v8)
				result4[i + 1] = v9
			end

			v2[p2] = result4
			return result4
		end

		for i = 1, #cord - 1 do
			if not (callback == nil or callback(k, i)) then
				continue
			end

			local v3 = ringAt(i)
			local v4 = ringAt(i + 1)

			for j = 1, sides do
				local v5 = j % sides + 1

				for _, v6 in {
					{ v3[j], v3[v5], v4[v5] },
					{ v3[j], v4[v5], v4[j] }
				} do
					object:SetFaceNormals(object:AddTriangle(v6[1], v6[2], v6[3]), { v[v6[1]], v[v6[2]], v[v6[3]] })
				end
			end
		end
	end

	return result, result2, result3
end

function NetGeometry.bounds(p)
	local v = Vector3.new(1e999, 1e999, 1e999)
	local v2 = -v

	for _, v3 in p.rest do
		v = v:Min(v3)
		v2 = v2:Max(v3)
	end

	local v3 = Vector3.new(1, 1, 1) * NetGeometry.CORD_RADIUS
	return v - v3, v2 + v3
end

return NetGeometry