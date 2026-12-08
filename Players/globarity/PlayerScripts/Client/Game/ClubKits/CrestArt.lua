--!native
local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("fff9eb")
local color3 = Color3.new(1, 1, 1)
local color4 = Color3.new(0, 0, 0)
local v = { Color3.fromHex("c9ced6"), (Color3.fromHex("d9a93b")) }

local function bezier(vector2s, vector2: Vector2, vector2_2: Vector2, vector2_3: Vector2, vector2_4: Vector2, p: number)
	for i = 1, p do
		local v2 = i / p
		local v3 = 1 - v2
		table.insert(
			vector2s,
			vector2 * (v3 * v3 * v3) + vector2_2 * (v3 * 3 * v3 * v2) + vector2_3 * (v3 * 3 * v2 * v2) + vector2_4 * (v2 * v2 * v2)
		)
	end
end
local v2 = {}

local vector2s = { Vector2.new(60, 5), Vector2.new(112, 18), Vector2.new(112, 68) }
bezier(vector2s, Vector2.new(112, 68), Vector2.new(112, 103), Vector2.new(88, 125), Vector2.new(60, 136), 16)
bezier(vector2s, Vector2.new(60, 136), Vector2.new(32, 125), Vector2.new(8, 103), Vector2.new(8, 68), 16)
table.insert(vector2s, Vector2.new(8, 18))
v2[1] = vector2s

local vector2s2 = {}
local CrestArt = {}
CrestArt.CREST_W = 128
CrestArt.CREST_H = 148
CrestArt.ARM_W = 128
CrestArt.ARM_H = 64
CrestArt.BAND_Y = 75 / 148
CrestArt.BAND_H = 17 / 74

for i = 0, 63 do
	local v3 = i / 64 * 2 * 3.141592653589793
	table.insert(vector2s2, Vector2.new(math.sin(v3) * 56 + 60, 70 - math.cos(v3) * 56))
end

v2[2] = vector2s2

v2[3] = { Vector2.new(60, 4), Vector2.new(116, 70), Vector2.new(60, 136), Vector2.new(4, 70) }

v2[4] = {
	Vector2.new(12, 10),
	Vector2.new(108, 10),
	Vector2.new(108, 84),
	Vector2.new(60, 134),
	Vector2.new(12, 84)
}

local v3 = {
	Vector2.new(0, 30),
	Vector2.new(60, 80),
	Vector2.new(120, 30),
	Vector2.new(120, 58),
	Vector2.new(60, 108),
	Vector2.new(0, 58)
}
local v4 = {
	Vector2.new(0, 10),
	Vector2.new(30, 0),
	Vector2.new(120, 110),
	Vector2.new(120, 140),
	Vector2.new(100, 140),
	Vector2.new(0, 30)
}

local function polyDist(list, p: number, p2: number)
	local v5 = #list
	local v6 = 1e999
	local v7 = false

	for i = 1, v5 do
		local item = list[v5]
		local item2 = list[i]
		local v8 = item2.X - item.X
		local v9 = item2.Y - item.Y
		local v10 = p - item.X
		local v11 = p2 - item.Y
		local v12 = v8 * v8 + v9 * v9
		local v13 = not (v12 > 0) and 0 or math.clamp((v10 * v8 + v11 * v9) / v12, 0, 1)
		local v14 = v10 - v8 * v13
		local v15 = v11 - v9 * v13
		local v16 = v14 * v14 + v15 * v15

		if v16 < v6 then
			v6 = v16
		end

		if (p2 < item.Y) ~= (p2 < item2.Y) and p < item.X + (p2 - item.Y) * v8 / v9 then
			v7 = not v7
		end

		v5 = i
	end

	local v8 = math.sqrt(v6)

	if v7 then
		return -v8
	end

	return v8
end

local bufs = {}
local function distOf(sh: number, p: number, callback)
	local v5 = sh .. ":" .. p
	local buf = bufs[v5]

	if buf then
		return buf
	end

	local v6 = CrestArt.CREST_W * p
	local v7 = CrestArt.CREST_H * p
	local buf2 = buffer.create(v6 * v7 * 4)
	local v8 = v2[sh] or v2[1]

	for i = 0, v7 - 1 do
		local v9 = (i + 0.5) / p - 4

		for j = 0, v6 - 1 do
			buffer.writef32(buf2, (i * v6 + j) * 4, polyDist(v8, (j + 0.5) / p - 4, v9))
		end

		if callback then
			callback()
		elseif i % 32 == 31 then
			task.wait()
		end
	end

	bufs[v5] = buf2
	return buf2
end

local function fillDist(fi: number, p: number, p2: number)
	if fi == 2 then
		return math.abs(p - (math.clamp(math.floor((p - 60) / 30 + 0.5), -1, 1) * 30 + 60)) - 7.5
	elseif fi == 3 then
		return math.abs(p2 - (math.clamp(math.floor((p2 - 13) / 28 + 0.5), 0, 4) * 28 + 13)) - 7
	elseif fi == 4 then
		return 60 - p
	elseif fi == 5 then
		return polyDist(v3, p, p2)
	elseif fi == 6 then
		return polyDist(v4, p, p2)
	end

	return 1e999
end

local function over(p: number, p2: number, p3: number, p4: number, color5: Color3, p5: number)
	if p5 <= 0 then
		return p, p2, p3, p4
	end

	local v5 = p5 + p4 * (1 - p5)

	if v5 <= 0 then
		return 0, 0, 0, 0
	end

	local v6 = p4 * (1 - p5)
	return (color5.R * p5 + p * v6) / v5, (color5.G * p5 + p2 * v6) / v5, (color5.B * p5 + p3 * v6) / v5, v5
end

local function write(buf: buffer, offset: number, value: number, value2: number, value3: number, value4: number)
	buffer.writeu8(buf, offset, (math.floor(math.clamp(value, 0, 1) * 255 + 0.5)))
	buffer.writeu8(buf, offset + 1, (math.floor(math.clamp(value2, 0, 1) * 255 + 0.5)))
	buffer.writeu8(buf, offset + 2, (math.floor(math.clamp(value3, 0, 1) * 255 + 0.5)))
	buffer.writeu8(buf, offset + 3, (math.floor(math.clamp(value4, 0, 1) * 255 + 0.5)))
end

function CrestArt.crestPixels(data, p: number, flag: boolean, callback)
	local v5 = CrestArt.CREST_W * p
	local v6 = CrestArt.CREST_H * p
	local buf = distOf(data.sh, p, callback)
	local buf2 = buffer.create(v5 * v6 * 4)
	local c1 = data.c1
	local c2 = data.c2
	local v7 = v[data.fr]
	local v8

	if v7 then
		v8 = v7:Lerp(color4, 0.38)
	end

	for i = 0, v6 - 1 do
		local v9 = (i + 0.5) / p - 4

		for j = 0, v5 - 1 do
			local v10 = i * v5 + j
			local v11 = buffer.readf32(buf, v10 * 4)

			if v11 > 6 then
				continue
			end

			local v12 = (j + 0.5) / p - 4
			local v13 = math.clamp(-v11 * p + 0.5, 0, 1)
			local v14, v15, v16

			if v13 > 0 then
				local v17

				if data.fi == 1 then
					v17 = c1
				else
					local v18 = math.clamp(-fillDist(data.fi, v12, v9) * p + 0.5, 0, 1)

					if v18 > 0 then
						v17 = c1:Lerp(c2, v18)
					else
						v17 = c1
					end
				end

				if flag then
					local v18 = math.clamp(-(math.abs(v9 - 71) - 17) * p + 0.5, 0, 1)

					if v18 > 0 then
						v17 = v17:Lerp(color2, v18)
					end
				end

				local v18 = (1.05 - v9 * 0.1 / 140) * (1 - math.clamp(1 - -v11 / 8, 0, 1) * 0.18)
				v14 = v17.R * v18
				v15 = v17.G * v18
				v16 = v17.B * v18
			else
				v14 = 0
				v15 = 0
				v16 = 0
				v13 = 0
			end

			local v17

			if v7 then
				local v18 = math.clamp((5 - math.abs(v11)) * p + 0.5, 0, 1)

				if v18 > 0 then
					local v19 = math.clamp(v9 / 140, 0, 1)
					local lerped = v7:Lerp(color3, (1 - v19) * 0.45):Lerp(v8, v19 * 0.55)
					local v20

					if v18 <= 0 then
						v20 = v13
					else
						v20 = v18 + v13 * (1 - v18)

						if v20 <= 0 then
							v14 = 0
							v15 = 0
							v16 = 0
							v20 = 0
						else
							local v21 = v13 * (1 - v18)
							v14 = (lerped.R * v18 + v14 * v21) / v20
							v15 = (lerped.G * v18 + v15 * v21) / v20
							v16 = (lerped.B * v18 + v16 * v21) / v20
						end
					end

					v13 = v20
				end

				local v19 = math.clamp((1.5 - math.abs(v11)) * p + 0.5, 0, 1)
				local color5 = color

				if v19 <= 0 then
					v17 = v13
				else
					v17 = v19 + v13 * (1 - v19)

					if v17 <= 0 then
						v14 = 0
						v15 = 0
						v16 = 0
						v17 = 0
					else
						local v20 = v13 * (1 - v19)
						v14 = (color5.R * v19 + v14 * v20) / v17
						v15 = (color5.G * v19 + v15 * v20) / v17
						v16 = (color5.B * v19 + v16 * v20) / v17
					end
				end
			else
				local v18 = math.clamp((2.5 - math.abs(v11)) * p + 0.5, 0, 1)
				local color5 = color

				if v18 <= 0 then
					v17 = v13
				else
					v17 = v18 + v13 * (1 - v18)

					if v17 <= 0 then
						v14 = 0
						v15 = 0
						v16 = 0
						v17 = 0
					else
						local v19 = v13 * (1 - v18)
						v14 = (color5.R * v18 + v14 * v19) / v17
						v15 = (color5.G * v18 + v15 * v19) / v17
						v16 = (color5.B * v18 + v16 * v19) / v17
					end
				end
			end

			if v17 > 0 then
				write(buf2, v10 * 4, v14, v15, v16, v17)
			end
		end

		if callback then
			callback()
		elseif i % 16 == 15 then
			task.wait()
		end
	end

	return buf2
end

local v5 = {
	Color3.fromHex("f2d23c"),
	Color3.fromHex("eeeeec"),
	Color3.fromHex("c9ced6"),
	(Color3.fromHex("d9a93b"))
}
function CrestArt.armPixels(p: number, color5: Color3, p2: number, callback)
	local v6 = CrestArt.ARM_W * p2
	local v7 = CrestArt.ARM_H * p2
	local buf = buffer.create(v6 * v7 * 4)
	local v8 = v5[p] or v5[1]

	if p ~= 2 then
		color5 = if p == 3 then color else nil
	end

	local v9 = p == 3 or p == 4

	for i = 0, v7 - 1 do
		local v10 = (i + 0.5) / p2

		for j = 0, v6 - 1 do
			local v11 = (j + 0.5) / p2

			local v12 = math.abs(v11 - 64) - 49
			local v13 = math.abs(v10 - 32) - 11
			local v14 = math.sqrt(math.max(v12, 0) ^ 2 + math.max(v13, 0) ^ 2) + math.min(math.max(v12, v13), 0) - 9
			local v15 = math.clamp(-v14 * p2 + 0.5, 0, 1)

			if v15 <= 0 then
				continue
			end

			local v16 = math.clamp((v10 - 12) / 40, 0, 1)
			local v17

			if color5 then
				v17 = v8:Lerp(color5, (math.clamp((5 - math.abs(v10 - 32)) * p2 + 0.5, 0, 1)))
			else
				v17 = v8
			end

			local v18 = math.sin(3.141592653589793 * v16) * 0.3 + 0.7
			local v19 = math.exp(-((v16 - 0.3) / (v9 and 0.07 or 0.12)) ^ 2) * (v9 and 0.5 or 0.18)
			local v20 = v17.R * v18 + v19
			local v21 = v17.G * v18 + v19
			local v22 = v17.B * v18 + v19

			local color6 = color
			local v23 = math.clamp((1.6 - math.abs(v14)) * p2 + 0.5, 0, 1) * 0.8
			local v24

			if v23 <= 0 then
				v24 = v15
			else
				v24 = v23 + v15 * (1 - v23)

				if v24 <= 0 then
					v20 = 0
					v21 = 0
					v22 = 0
					v24 = 0
				else
					local v25 = v15 * (1 - v23)
					v20 = (color6.R * v23 + v20 * v25) / v24
					v21 = (color6.G * v23 + v21 * v25) / v24
					v22 = (color6.B * v23 + v22 * v25) / v24
				end
			end

			local v25 = v11 - 64
			local v26 = v10 - 32
			local v27 = math.sqrt(v25 * v25 + v26 * v26)
			local v28 = math.max(
				math.abs(v27 - 11.5) - 3.4,
				(0.767944870877505 - math.abs((math.atan2(v26, v25)))) * v27
			)
			local v29 = math.clamp(-(v28 - 1.8) * p2 + 0.5, 0, 1)

			if v29 > 0 then
				local color7 = color2
				local v30 = v29 * v15
				local v31

				if v30 <= 0 then
					v31 = v24
				else
					v31 = v30 + v24 * (1 - v30)

					if v31 <= 0 then
						v20 = 0
						v21 = 0
						v22 = 0
						v31 = 0
					else
						local v32 = v24 * (1 - v30)
						v20 = (color7.R * v30 + v20 * v32) / v31
						v21 = (color7.G * v30 + v21 * v32) / v31
						v22 = (color7.B * v30 + v22 * v32) / v31
					end
				end

				local color8 = color
				local v32 = math.clamp(-v28 * p2 + 0.5, 0, 1) * v15

				if not (v32 <= 0) then
					local v35 = v32 + v31 * (1 - v32)

					if v35 <= 0 then
						v20 = 0
						v21 = 0
						v22 = 0
						v31 = 0
					else
						local v36 = v31 * (1 - v32)
						v20 = (color8.R * v32 + v20 * v36) / v35
						v21 = (color8.G * v32 + v21 * v36) / v35
						v22 = (color8.B * v32 + v22 * v36) / v35
						v31 = v35
					end
				end

				v24 = v31
			end

			write(buf, (i * v6 + j) * 4, v20, v21, v22, v24)
		end

		if callback then
			callback()
		elseif i % 16 == 15 then
			task.wait()
		end
	end

	return buf
end

CrestArt.LOCK_W = 64
CrestArt.LOCK_H = 80
function CrestArt.lockPixels()
	local LOCK_W = CrestArt.LOCK_W
	local LOCK_H = CrestArt.LOCK_H
	local buf = buffer.create(LOCK_W * LOCK_H * 4)

	for i = 0, LOCK_H - 1 do
		local v6 = i + 0.5

		for j = 0, LOCK_W - 1 do
			local v7 = j + 0.5

			local v8 = math.abs(v7 - 32) - 16
			local v9 = math.abs(v6 - 56) - 14
			local v10 = math.sqrt(math.max(v8, 0) ^ 2 + math.max(v9, 0) ^ 2) + math.min(math.max(v8, v9), 0) - 7

			local v11 = 1e999

			if v6 < 32 then
				v11 = math.abs(math.sqrt((v7 - 32) ^ 2 + (v6 - 32) ^ 2) - 14) - 4.5
			elseif v6 < 44 then
				v11 = math.min(math.abs(v7 - 18), (math.abs(v7 - 46))) - 4.5
			end

			local v12 = math.clamp(
				-math.max(
					math.min(v10, v11),
					-math.min(
						math.sqrt((v7 - 32) ^ 2 + (v6 - 51) ^ 2) - 5.5,
						(math.max(math.abs(v7 - 32) - 2.5, math.abs(v6 - 59) - 7))
					)
				) + 0.5,
				0,
				1
			)

			if not (v12 > 0) then
				continue
			end

			local v13 = not (v10 < 0) and 1 or 1 - math.clamp((v6 - 36) / 40, 0, 1) * 0.18
			write(buf, (i * LOCK_W + j) * 4, v13, v13, v13, v12)
		end
	end

	return buf
end

local AssetService = game:GetService("AssetService")
function CrestArt.newImage(p: number, p2: number)
	local success, result = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.new(p, p2) })
	end)
	return if success then result else nil
end

return CrestArt