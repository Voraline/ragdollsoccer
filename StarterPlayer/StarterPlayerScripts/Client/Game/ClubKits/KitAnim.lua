--!native
local KitLayout = require(script.Parent.KitLayout)
local KitSheet = require(script.Parent.KitSheet)
local KitAnim = {}
KitAnim.FRAMES = 24
KitAnim.FPS = 12
KitAnim.PATTERNS = { inferno = true, storm = true }

local v = {
	{ "Chest", "body" },
	{ "Pelvis", "body" },
	{ "Pelvis", "bar" },
	{ "LeftForearm", "limb" },
	{ "RightForearm", "limb" }
}

local function lift(list, y: number)
	local v2 = 1

	while v2 < #list - 1 and list[v2 + 1][1] < y do
		v2 += 1
	end

	local item = list[v2]
	local item2 = list[v2 + 1]
	return item[2] + (y - item[1]) * (item2[2] - item[2]) / (item2[1] - item[1])
end

local function smooth(p, p2, p3) -- 6 equivalent calls inferred from this helper
	local v2 = math.clamp((p3 - p) / (p2 - p), 0, 1)
	return v2 * v2 * (3 - v2 * 2)
end

local function makeTile(pu: number, pv: number, p: number)
	local random = Random.new(p)
	local buf = buffer.create(pu * pv * 4)

	for i = 0, pu * pv - 1 do
		buffer.writef32(buf, i * 4, (random:NextNumber()))
	end

	return { b = buf, pu = pu, pv = pv }
end

local function tnoise(tile, p: number, p2: number)
	local pu = tile.pu
	local pv = tile.pv
	local b = tile.b
	local v2 = math.floor(p)
	local v3 = math.floor(p2)
	local v4 = p - v2
	local v5 = p2 - v3
	local v6 = v4 * v4 * (3 - v4 * 2)
	local v7 = v5 * v5 * (3 - v5 * 2)
	local v8 = v2 % pu
	local v9 = v3 % pv
	local v10 = (v8 + 1) % pu
	local v11 = (v9 + 1) % pv
	local v12 = buffer.readf32(b, (v9 * pu + v8) * 4)
	local v13 = buffer.readf32(b, (v9 * pu + v10) * 4)
	local v14 = buffer.readf32(b, (v11 * pu + v8) * 4)
	local v15 = buffer.readf32(b, (v11 * pu + v10) * 4)
	local v16 = v12 + (v13 - v12) * v6
	return v16 + (v14 + (v15 - v14) * v6 - v16) * v7
end

local tile = makeTile(7, 3, 11)
local tile2 = makeTile(5, 3, 29)
local tile3 = makeTile(11, 10, 23)
local tile4 = makeTile(9, 10, 47)
local tile5 = makeTile(14, 14, 53)

local function wrapAngle(p: number) -- 1 equivalent call inferred from this helper
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

local function bolt(random, p: number, p2: number, p3: number, p4: number)
	local result = { p }

	for i = 1, p2 do
		result[i + 1] = result[i] + p4 + (random:NextNumber() * 2 - 1) * p3
	end

	return result
end

local function boltAt(list, value: number) -- 1 equivalent call inferred from this helper
	local v2 = #list - 1
	local v3 = math.clamp(value, 0, 1) * v2
	local v4 = math.min(math.floor(v3), v2 - 1)
	return list[v4 + 1] + (list[v4 + 2] - list[v4 + 1]) * (v3 - v4)
end

local v2 = { 1, 0.35, 0.95, 0.45, 0.15 }
local function makeStrikes()
	local random = Random.new(7)
	local strikes = {}

	for _, v3 in {
		{ 1, 0.35, nil },
		{ 9, 2.691592653589793, "LeftForearm" },
		{ 16, -0.95, "RightForearm" }
	} do
		local main = bolt(random, v3[2], 9, 0.3, 0)
		local v4 = #main - 1
		local v5 = v4 * 0.35
		local v6 = math.min(math.floor(v5), v4 - 1)
		local fork = bolt(
			random,
			main[v6 + 1] + (main[v6 + 2] - main[v6 + 1]) * (v5 - v6),
			5,
			0.3,
			random:NextNumber() < 0.5 and 0.1 or -0.1
		)
		table.insert(strikes, {
			start = v3[1],
			main = main,
			fork = fork,
			arm = v3[3],
			armBolt = bolt(random, random:NextNumber() * 6.283185307179586, 8, 0.35, 0)
		})
	end

	return strikes
end

local strikes = makeStrikes()

local function mix(p, p2, p3, color: Color3, p4: number) -- 4 equivalent calls inferred from this helper
	return p + (color.R - p) * p4, p2 + (color.G - p2) * p4, p3 + (color.B - p3) * p4
end

local function infernoAt(data, p: number)
	if data.kind == 1 then
		local v3 = tnoise(tile, data.th / 6.283185307179586 * 7, p * 3) * 0.85 + 4.9
		local v4 = tnoise(tile3, data.th / 6.283185307179586 * 11, data.y * 5 - p * 10)
		return (v3 - data.y) * 1.3 + (v4 - 0.5) * 0.7 - 0.8 * smooth(5.75, 6.05, data.y) -- inferred equivalent call
	else
		local v3 = 0.7 - tnoise(tile2, data.th / 6.283185307179586 * 5, p * 3) * 0.38
		local v4 = tnoise(tile4, data.th / 6.283185307179586 * 9, data.y * 5 - p * 10)
		return (data.t - v3) * 2 + (v4 - 0.5) * 0.7
	end
end

local function boltHit(data, list, value: number, p: number, p2: number, p3: number, p4: number)
	local th = data.th
	local v3 = math.abs(wrapAngle(th - boltAt(list, value))) * data.rl -- inferred equivalent call
	local v4 = math.max(p3, p2 * p * math.exp(-v3 / 0.09))
	local v5 = p2 * p
	return v4, (math.max(p4, v5 * (1 - smooth(0.012, 0.034, v3)))) -- inferred equivalent call
end

local function stormAt(data, p: number, p2: number)
	local v3 = 0
	local v4 = 0

	for _, strike in strikes do
		local v5 = v2[p - strike.start + 1]

		if not v5 then
			continue
		end

		if data.kind == 1 then
			if data.y <= 6.08 and data.y >= 4.3 then
				local v6 = (6.08 - data.y) / 1.7800000000000002
				v3, v4 = boltHit(data, strike.main, v6, 1, v5, v3, v4)

				if v6 >= 0.35 and v6 <= 0.75 then
					v3, v4 = boltHit(data, strike.fork, (v6 - 0.35) / 0.4, 0.75, v5, v3, v4)
				end
			end
		elseif strike.arm == data.part then
			v3, v4 = boltHit(data, strike.armBolt, data.t / 0.84, 0.9, v5, v3, v4)
		end
	end

	local v5 = data.th / 6.283185307179586 * 14
	local v6

	if data.kind == 1 then
		v6 = data.y
	else
		v6 = data.y + 3.1
	end

	return
		math.max(
			v3,
			(1 - smooth(0, 0.03, math.abs(tnoise(tile5, v5, v6 * 7 - p2 * 14) - 0.5))) * (math.sin(p2 * 6.283185307179586 * 2) * 0.1 + 0.16) -- inferred equivalent call
		),
		v4
end

local function geo(p, part: string, vector3: Vector3, animY)
	local v3 = p.B - p.A
	local magnitude = v3.Magnitude
	local vector = v3 / magnitude
	local vector2 = vector3 - p.A
	local dot = vector2:Dot(vector)
	local vector4 = vector2 - vector * dot
	local unit = (Vector3.new(0, 0, 1) - vector * vector.Z).Unit
	local cross = vector:Cross(unit)
	local kind = (part == "Chest" or part == "Pelvis") and 1
		or (part == "LeftForearm" or part == "RightForearm") and 2
		or 0
	local v4 = {
		kind = kind,
		part = part,
		th = math.atan2(vector4:Dot(cross), (vector4:Dot(unit))),
		y = 0,
		t = 0,
		rl = 0
	}
	local v5

	if animY and kind == 1 then
		v5 = lift(animY, vector3.Y)
	else
		v5 = vector3.Y
	end

	v4.y = v5
	v4.t = dot / magnitude
	v4.rl = math.max(vector4.Magnitude, 0.05)
	return v4
end

local function shade(pattern: string, data, p, p2: number, p3: number, accent: Color3, lerped: Color3, lerped2: Color3)
	local r0 = data.r0
	local g0 = data.g0
	local b0 = data.b0

	if pattern == "inferno" then
		local v3 = infernoAt(p, p3)
		local v4, v5, v6 = mix(r0, g0, b0, accent, 0.35 * smooth(-0.28, 0, v3)) -- inferred equivalent call
		local v7, v8, v9 = mix(v4, v5, v6, accent, smooth(-0.07, 0.07, v3)) -- inferred equivalent call
		local v10, v11, v12 = mix(v7, v8, v9, lerped, 0.7 * smooth(0.3, 0.75, v3)) -- inferred equivalent call

		return v10, v11, v12, v3 > -0.12 and v3 < 0.85
	else
		local v3, v4 = stormAt(p, p2, p3)
		local v5, v6, v7 = mix(r0, g0, b0, accent, 0.85 * v3) -- inferred equivalent call
		return
			v5 + (lerped2.R - v5) * v4,
			v6 + (lerped2.G - v6) * v4,
			v7 + (lerped2.B - v7) * v4,
			v4 > 0.002 or v3 > 0.25
	end
end

function KitAnim.build(p, data, buf: buffer, value: number?)
	local v3 = value or 0.004
	local n = data.N
	local lastTime = os.clock()
	local lastTime2 = os.clock()
	local total = 0
	local function maybeYield()
		if v3 < os.clock() - lastTime2 then
			total += os.clock() - lastTime2
			task.wait()
			lastTime2 = os.clock()
		end
	end

	local v4 = {}

	for k, island in (data.layout or KitLayout).islands do
		for _, v5 in (data.layout or KitLayout).moving or v do
			if island.part == v5[1] and island.label == v5[2] then
				v4[k] = { island.label, n, n, -1, -1 }
			end
		end
	end

	local v5 = {}

	for k, v6 in KitSheet.PARTS do
		v5[k] = KitSheet.partInfo(v6)
	end

	local animY = (data.layout or KitLayout).animY
	local set = {}
	local v6 = {}

	for i = 0, data.ncov - 1 do
		local v7 = buffer.readu8(data.isl, i)
		local v8 = buffer.readu8(data.part, i)

		if v4[v7] and v8 ~= 255 then
			local v9 = buffer.readu8(data.mask, i)
			local total2 = Vector3.new(0, 0, 0)
			local count = 0

			for j = 0, 3 do
				if v9 // 2 ^ j % 2 ~= 1 then
					continue
				end

				local v10 = i * 48 + j * 12
				total2 += Vector3.new(
					buffer.readf32(data.pos, v10),
					buffer.readf32(data.pos, v10 + 4),
					(buffer.readf32(data.pos, v10 + 8))
				)
				count += 1
			end

			local vector3 = total2 / count
			local part = KitSheet.PARTS[v8]
			local v10 = geo(v5[v8], part, vector3, animY)

			if v4[v7][1] == "bar" and not KitSheet.onWaist(vector3) then
				v10.kind = 0
			end

			if v10.kind == 1 or v10.kind == 2 and v10.t < 0.84 then
				local tex = buffer.readu32(data.tex, i * 4)
				local v11 = v4[v7]
				local v12 = tex % n
				local v13 = tex // n
				local v14 = math.min(v11[2], v12)
				local v15 = math.min(v11[3], v13)
				local v16 = math.max(v11[4], v12)
				local v17 = math.max(v11[5], v13)
				v11[2] = v14
				v11[3] = v15
				v11[4] = v16
				v11[5] = v17
				set[tex] = true
				v10.tex = tex
				local r0 = buffer.readu8(buf, tex * 4) / 255
				local g0 = buffer.readu8(buf, tex * 4 + 1) / 255
				local b0 = buffer.readu8(buf, tex * 4 + 2) / 255
				v10.r0 = r0
				v10.g0 = g0
				v10.b0 = b0

				if v9 == 15 then
					v10.subs = {}

					for j = 0, 3 do
						local v18 = i * 48 + j * 12
						v10.subs[j + 1] = geo(
							v5[v8],
							part,
							Vector3.new(
								buffer.readf32(data.pos, v18),
								buffer.readf32(data.pos, v18 + 4),
								(buffer.readf32(data.pos, v18 + 8))
							),
							animY
						)
					end
				end

				table.insert(v6, v10)
			end
		end

		if not (i % 4000 == 0 and v3 < os.clock() - lastTime2) then
			continue
		end

		total += os.clock() - lastTime2
		task.wait()
		lastTime2 = os.clock()
	end

	local rects = {}

	for _, v7 in v4 do
		if not (v7[4] >= 0) then
			continue
		end

		local v8 = math.max(v7[2] - 3, 0)
		local v9 = math.max(v7[3] - 3, 0)
		local v10 = math.min(v7[4] + 1 + 3, n)
		local v11 = math.min(v7[5] + 1 + 3, n)
		table.insert(rects, {
			v8,
			v9,
			v10 - v8,
			v11 - v9
		})
	end

	local v7 = {}

	for i = 0, data.npad - 1 do
		local v8 = buffer.readu32(data.pad, i * 8 + 4)

		if not set[v8] then
			continue
		end

		table.insert(v7, (buffer.readu32(data.pad, i * 8)))
		table.insert(v7, v8)
	end

	local accent = p.accent
	local lerped = accent:Lerp(Color3.fromRGB(255, 222, 130), 0.65)
	local lerped2 = accent:Lerp(Color3.new(1, 1, 1), 0.78)
	local buf2 = buffer.create(n * n * 4)
	buffer.copy(buf2, 0, buf, 0)
	local total2 = 0
	local frames = {}

	for i = 0, KitAnim.FRAMES - 1 do
		local v8 = i / KitAnim.FRAMES

		for k, v9 in v6 do
			local v10, v11, v12, v13 = shade(p.pattern, v9, v9, i, v8, accent, lerped, lerped2)

			if v13 and v9.subs then
				local total3 = 0
				local total4 = 0
				local total5 = 0

				for _, sub in v9.subs do
					local v14, v15, v16 = shade(p.pattern, v9, sub, i, v8, accent, lerped, lerped2)
					total3 += v14
					total4 += v15
					total5 += v16
				end

				v10 = total3 / 4
				v11 = total4 / 4
				v12 = total5 / 4
			end

			local v14 = v9.tex * 4
			buffer.writeu8(buf2, v14, (math.floor(math.clamp(v10, 0, 1) * 255 + 0.5)))
			buffer.writeu8(buf2, v14 + 1, (math.floor(math.clamp(v11, 0, 1) * 255 + 0.5)))
			buffer.writeu8(buf2, v14 + 2, (math.floor(math.clamp(v12, 0, 1) * 255 + 0.5)))

			if not (k % 1500 == 0 and v3 < os.clock() - lastTime2) then
				continue
			end

			total += os.clock() - lastTime2
			task.wait()
			lastTime2 = os.clock()
		end

		for j = 1, #v7, 2 do
			buffer.copy(buf2, v7[j] * 4, buf2, v7[j + 1] * 4, 4)
		end

		local bufs = {}

		for k, v9 in rects do
			local v10 = v9[1]
			local v11 = v9[2]
			local v12 = v9[3]
			local v13 = v9[4]
			local buf3 = buffer.create(v12 * v13 * 4)

			for j = 0, v13 - 1 do
				buffer.copy(buf3, j * v12 * 4, buf2, ((v11 + j) * n + v10) * 4, v12 * 4)
			end

			bufs[k] = buf3
			total2 += v12 * v13 * 4
		end

		frames[i + 1] = bufs

		if not (v3 < os.clock() - lastTime2) then
			continue
		end

		total += os.clock() - lastTime2
		task.wait()
		lastTime2 = os.clock()
	end

	total += os.clock() - lastTime2
	return {
		fps = KitAnim.FPS,
		rects = rects,
		frames = frames,
		bytes = total2,
		seconds = os.clock() - lastTime,
		cpu = total,
		texels = #v6
	}
end

local v3 = { inferno = 8, storm = 1 }
function KitAnim.still(p, part: string, p2, vector3: Vector3, r0: number, g0: number, b0: number, flag: boolean?, p3)
	local v4 = v3[p.pattern]

	if not v4 then
		return r0, g0, b0
	end

	local v5 = geo(p2, part, vector3, p3 and p3.animY)

	if
		v5.kind == 0
		or v5.kind == 2 and v5.t >= 0.84
		or part == "Pelvis" and not (flag or KitSheet.onWaist(vector3))
	then
		return r0, g0, b0
	end

	v5.r0 = r0
	v5.g0 = g0
	v5.b0 = b0
	local accent = p.accent
	local lerped = accent:Lerp(Color3.fromRGB(255, 222, 130), 0.65)
	local lerped2 = accent:Lerp(Color3.new(1, 1, 1), 0.78)
	local v6, v7, v8 = shade(p.pattern, v5, v5, v4, v4 / KitAnim.FRAMES, accent, lerped, lerped2)
	return math.clamp(v6, 0, 1), math.clamp(v7, 0, 1), (math.clamp(v8, 0, 1))
end

function KitAnim.show(object, p, p2: number)
	local frame = p.frames[p2]

	for k, rect in p.rects do
		object:WritePixelsBuffer(Vector2.new(rect[1], rect[2]), Vector2.new(rect[3], rect[4]), frame[k])
	end
end

return KitAnim