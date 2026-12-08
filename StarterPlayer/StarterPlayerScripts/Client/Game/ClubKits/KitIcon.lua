--!native
local AssetService = game:GetService("AssetService")

local KitLayout = require((script.Parent:WaitForChild("KitLayout")))
local KitSheet = require((script.Parent:WaitForChild("KitSheet")))
local KitAnim = require((script.Parent:WaitForChild("KitAnim")))
local KitBody = require((script.Parent:WaitForChild("KitBody")))

local KitIcon = {}
KitIcon.W = 72
KitIcon.H = 88
local v = 6.98 - 2.84 * KitIcon.H / KitIcon.W
local unit = (Vector3.new(-0.38, 0.5, 0.78)).Unit

KitIcon.MESHES = {}

local v2 = {}
local v3 = { [false] = "idle", [true] = "idle" }

local function slicer(value: number?) -- 1 equivalent call inferred from this helper
	local v4 = value or 0.004
	local lastTime = os.clock()
	return function()
		if v4 < os.clock() - lastTime then
			task.wait()
			lastTime = os.clock()
		end
	end
end

local function build(long: boolean)
	local sw = KitIcon.W * 2
	local sh = KitIcon.H * 2
	local v4 = sw * sh
	local buf = buffer.create(v4)
	local buf2 = buffer.create(v4 * 12)
	local buf3 = buffer.create(v4 * 4)
	local buf4 = buffer.create(v4 * 4)

	for i = 0, v4 - 1 do
		buffer.writef32(buf4, i * 4, -1e999)
	end

	local lastTime = os.clock()
	local v5 = 0.004
	local function fn()
		if v5 < os.clock() - lastTime then
			task.wait()
			lastTime = os.clock()
		end
	end

	local layout = KitBody.layout()
	local pale = layout.pale

	local v6 = {}

	for _, island in layout.islands do
		local part = island.part
		local x0 = island.x0
		local y0 = island.y0
		local v7 = island.x0 + island.w * layout.scale
		local v8 = island.y0 + island.h * layout.scale
		local v9

		if layout.solid then
			v9 = layout.solid[island.label]
		end

		table.insert(v6, { part, x0, y0, v7, v8, v9 })
	end

	local v7 = sw / 2.84
	local v8 = sh / (6.98 - v)

	local paleRect = layout.paleRect
	local function onPatch(uv: Vector2): boolean -- 1 equivalent call inferred from this helper
		if not paleRect then
			return false
		end

		local v9 = paleRect[1] / 1024
		local v10 = paleRect[2] / 1024
		local v11 = paleRect[3] / 1024
		return v9 <= uv.X and uv.X <= v9 + v11 and v10 <= uv.Y and uv.Y <= v10 + v11
	end

	local function addMesh(k: number, p: string, p2, vector3: Vector3, flag: boolean?)
		local editableMeshAsync = AssetService:CreateEditableMeshAsync(Content.fromUri("rbxassetid://" .. p2))
		local success, result = pcall(function()
			for _, v9 in editableMeshAsync:GetFaces() do
				local faceUVs = editableMeshAsync:GetFaceUVs(v9)
				local uv = editableMeshAsync:GetUV(faceUVs[1])
				local uv2 = editableMeshAsync:GetUV(faceUVs[2])
				local uv3 = editableMeshAsync:GetUV(faceUVs[3])
				local v10 = not flag

				if v10 then
					if math.abs(uv.X - pale.X) < 0.0001 then
						v10 = math.abs(uv.Y - pale.Y) < 0.0001
					else
						v10 = false
					end
				end

				if
					not flag
					and not v10
					and not long
					and (uv - uv2).Magnitude < 1e-6
					and (uv - uv3).Magnitude < 1e-6
				then
					v10 = onPatch(uv) and true or v10 -- inferred equivalent call
				end

				local vector3_2 = nil

				if layout.solid and not (v10 or flag) then
					local v11 = (uv.X + uv2.X + uv3.X) / 3
					local v12 = (uv.Y + uv2.Y + uv3.Y) / 3
					local v13 = 1e999

					for _, v14 in v6 do
						if v14[1] ~= p then
							continue
						end

						local v15 = math.max(v14[2] - v11, 0, v11 - v14[4])
						local v16 = math.max(v14[3] - v12, 0, v12 - v14[5])

						if not (v15 * v15 + v16 * v16 < v13) then
							continue
						end

						v13 = v15 * v15 + v16 * v16
						vector3_2 = v14[6]
					end
				end

				local faceVertices = editableMeshAsync:GetFaceVertices(v9)
				local vector3s = {}

				for i = 1, 3 do
					local v11 = editableMeshAsync:GetPosition(faceVertices[i]) + vector3
					vector3s[i] = Vector3.new(-v11.X, v11.Y, -v11.Z)
				end

				local cross = (vector3s[2] - vector3s[1]):Cross(vector3s[3] - vector3s[1])

				if cross.Magnitude < 1e-9 then
					continue
				end

				local unit2 = cross.Unit

				if unit2.Z < 0 then
					unit2 = -unit2
				end

				local v11 = math.max(0, unit2:Dot(unit)) * 0.5 + 0.56

				local v12 = (vector3s[1].X - -1.42) * v7
				local v13 = (6.98 - vector3s[1].Y) * v8
				local v14 = (vector3s[2].X - -1.42) * v7
				local v15 = (6.98 - vector3s[2].Y) * v8
				local v16 = (vector3s[3].X - -1.42) * v7
				local v17 = (6.98 - vector3s[3].Y) * v8
				local v18 = (v15 - v17) * (v12 - v16) + (v16 - v14) * (v13 - v17)

				if math.abs(v18) < 1e-12 then
					continue
				end

				local v19 = math.max(math.floor((math.min(v12, v14, v16))), 0)
				local v20 = math.min(math.ceil((math.max(v12, v14, v16))), sw - 1)

				for i = math.max(math.floor((math.min(v13, v15, v17))), 0), math.min(math.ceil((math.max(v13, v15, v17))), sh - 1) do
					local v21 = i + 0.5

					for j = v19, v20 do
						local v22 = j + 0.5
						local v23 = ((v15 - v17) * (v22 - v16) + (v16 - v14) * (v21 - v17)) / v18
						local v24 = ((v17 - v13) * (v22 - v16) + (v12 - v16) * (v21 - v17)) / v18
						local v25 = 1 - v23 - v24

						if not (v23 >= -0.0001 and v24 >= -0.0001 and v25 >= -0.0001) then
							continue
						end

						local v26 = vector3s[1] * v23 + vector3s[2] * v24 + vector3s[3] * v25
						local v27 = i * sw + j

						if not (v26.Z > buffer.readf32(buf4, v27 * 4)) then
							continue
						end

						buffer.writef32(buf4, v27 * 4, v26.Z)
						buffer.writeu8(buf, v27, v10 and 255 or k)
						buffer.writef32(buf2, v27 * 12, (vector3_2 or v26).X)
						buffer.writef32(buf2, v27 * 12 + 4, (vector3_2 or v26).Y)
						buffer.writef32(buf2, v27 * 12 + 8, (vector3_2 or v26).Z)
						buffer.writef32(buf3, v27 * 4, v11)
					end
				end

				fn()
			end
		end)
		editableMeshAsync:Destroy()

		if not success then
			error(result)
		end
	end

	for k, v9 in KitSheet.PARTS do
		local v10 = (layout.meshes or KitIcon.MESHES)[v9]

		if v10 then
			addMesh(k, v9, v10, layout.centers[v9])
		elseif not layout.meshes then
			error("no kit mesh for " .. v9)
		end

		local sleeves = layout.sleeves

		if long and sleeves and sleeves.skin and sleeves.skin[v9] and sleeves.skinCenters then
			addMesh(k, v9, sleeves.skin[v9], sleeves.skinCenters[v9], true)
		end
	end

	return {
		part = buf,
		pos = buf2,
		light = buf3,
		SW = sw,
		SH = sh,
		layout = layout,
		long = long
	}
end

function KitIcon.front(flag: boolean?)
	local v4 = flag == true

	while v3[v4] == "loading" do
		task.wait(0.1)
	end

	if v3[v4] == "ready" then
		return v2[v4]
	end

	if v3[v4] == "broken" then
		return nil
	end

	v3[v4] = "loading"
	local success, result = pcall(build, v4)

	if success then
		v2[v4] = result
		v3[v4] = "ready"
		return result
	end

	v3[v4] = "broken"
	warn("[ClubKits] kit pictures can't be made on this screen: " .. tostring(result))
	return nil
end

local v4 = {}

for k, v5 in KitSheet.PARTS do
	v4[k] = KitSheet.partInfo(v5)
end

local clone = table.clone(v4[1])
clone.fullChest = true

function KitIcon.paint(data, data2, callback)
	data2 = data.long == true and not data2.long and KitIcon.front(true) or data2

	if type(callback) ~= "function" then
		callback = slicer(callback) -- inferred equivalent call
	end

	local w = KitIcon.W
	local h = KitIcon.H
	local sw = data2.SW
	local v5 = {
		shirt = data.shirt,
		accent = data.accent,
		shorts = data.shorts,
		socks = data.socks,
		trim = data.trim ~= false,
		trimColor = data.trimColor or data.accent
	}

	local v6 = KitSheet.PATTERNS[data.pattern] or 0
	local v7 = KitSheet.MOVING[v6] == true

	local clones = v4

	if data2.long then
		clones = table.clone(v4)

		for k, v8 in KitSheet.PARTS do
			if not (v8 == "LeftForearm" or v8 == "RightForearm") then
				continue
			end

			local clone2 = table.clone(v4[k])
			clone2.cuff = KitSheet.cuffSlot(v4[k], v6)
			clones[k] = clone2
		end
	end

	local buf = buffer.create(w * h * 4)
	local part = data2.part
	local pos = data2.pos
	local light = data2.light
	local shirt = (data2.layout or KitLayout).shirt or {}
	local shorts = (data2.layout or KitLayout).shorts or {}
	local fullChest = (data2.layout or KitLayout).fullChest == true

	for i = 0, h - 1 do
		for j = 0, w - 1 do
			local total = 0
			local total2 = 0
			local total3 = 0
			local count = 0

			for k = 0, 1 do
				for i2 = 0, 1 do
					local v8 = (i * 2 + k) * sw + (j * 2 + i2)
					local v9 = buffer.readu8(part, v8)

					if v9 == 0 then
						continue
					end

					local v10 = buffer.readf32(light, v8 * 4)
					local v11

					if v9 == 255 then
						v11 = data.jointColor or data.accent
					else
						local vector3 = Vector3.new(
							buffer.readf32(pos, v8 * 12),
							buffer.readf32(pos, v8 * 12 + 4),
							(buffer.readf32(pos, v8 * 12 + 8))
						)
						local v12

						if fullChest and v9 == 1 then
							v12 = clone
						else
							v12 = clones[v9]
						end

						local v13 = shirt[KitSheet.PARTS[v9]] == true
						local v14 = shorts[KitSheet.PARTS[v9]] == true

						local v15 = v14 and 1e999
							or (v13 or v7 and v9 == 2 and KitSheet.onWaist(vector3)) and -1e999
							or nil

						v11 = KitSheet.kitColor(v12, vector3, v6, v5, v15)

						if v7 and not v14 then
							local still, v16, v17 = KitAnim.still(
								data,
								KitSheet.PARTS[v9],
								v12,
								vector3,
								v11.R,
								v11.G,
								v11.B,
								v13,
								data2.layout or KitLayout
							)
							v11 = Color3.new(still, v16, v17)
						end
					end

					total += v11.R * v10
					total2 += v11.G * v10
					total3 += v11.B * v10
					count += 1
				end
			end

			local v8 = (i * w + j) * 4

			if not (count > 0) then
				continue
			end

			buffer.writeu8(buf, v8, (math.floor(math.clamp(total / count, 0, 1) * 255 + 0.5)))
			buffer.writeu8(buf, v8 + 1, (math.floor(math.clamp(total2 / count, 0, 1) * 255 + 0.5)))
			buffer.writeu8(buf, v8 + 2, (math.floor(math.clamp(total3 / count, 0, 1) * 255 + 0.5)))
			buffer.writeu8(buf, v8 + 3, (math.floor(count / 4 * 255 + 0.5)))
		end

		callback()
	end

	return buf
end

return KitIcon