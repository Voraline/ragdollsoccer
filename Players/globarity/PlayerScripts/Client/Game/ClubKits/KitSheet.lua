--!native
local KitLayout = require(script.Parent.KitLayout)

local vector3s = {
	Chest = Vector3.new(0, 5.0275, 0),
	Head = Vector3.new(0, 6.71697, 0),
	Pelvis = Vector3.new(0, 4.69752, 0),
	LeftUpperArm = Vector3.new(0.68635, 6.321, 0),
	LeftForearm = Vector3.new(0.89943, 4.80482, 0),
	LeftHand = Vector3.new(1.0868, 3.47162, 0),
	LeftThigh = Vector3.new(0.47516, 4.36755, 0),
	LeftShin = Vector3.new(0.47516, 2.3613, 0),
	LeftFoot = Vector3.new(0.47516, 0.57416, 0)
}
local KitSheet = {}

for k, v in table.clone(vector3s) do
	if string.sub(k, 1, 4) == "Left" then
		vector3s["Right" .. string.sub(k, 5)] = Vector3.new(-v.X, v.Y, v.Z)
	end
end

local v = {
	Chest = 0,
	Pelvis = 1,
	LeftUpperArm = 2,
	RightUpperArm = 3,
	LeftForearm = 4,
	RightForearm = 5,
	LeftThigh = 6,
	RightThigh = 7,
	LeftShin = 8,
	RightShin = 9
}

local v2 = {
	LeftUpperArm = "LeftForearm",
	RightUpperArm = "RightForearm",
	LeftForearm = "LeftHand",
	RightForearm = "RightHand",
	LeftThigh = "LeftShin",
	RightThigh = "RightShin",
	LeftShin = "LeftFoot",
	RightShin = "RightFoot"
}

KitSheet.PATTERNS = {
	plain = 0,
	hoops = 1,
	stripes = 2,
	halves = 4,
	sash = 5,
	chevron = 6,
	sleeves = 7,
	sides = 8,
	fade = 9,
	checks = 10,
	harlequin = 11,
	band = 12,
	yoke = 13,
	centre = 14,
	diagonals = 15,
	waves = 16,
	diamonds = 17,
	camo = 18,
	lightning = 19,
	flames = 20,
	inferno = 21,
	storm = 22,
	panels = 23,
	glory = 24,
	empire = 26,
	royal = 27,
	victory = 28,
	elite = 29,
	division1 = 30
}

KitSheet.MOVING = { [21] = true, [22] = true }

function KitSheet.onWaist(vector3: Vector3): boolean
	return (vector3.Y - 4.36755) ^ 2 + vector3.Z ^ 2 > 0.04202499999999999
end

local function partInfo(p)
	local v3 = vector3s[p]
	local v4

	if v2[p] then
		v4 = vector3s[v2[p]]
	elseif p == "Chest" then
		v4 = vector3s.Head
	else
		v4 = v3 + Vector3.new(0, 1, 0)
	end

	local side = v3.X > 0.05 and 1 or v3.X < -0.05 and -1 or 0

	local v5 = v4 - v3
	local magnitude = v5.Magnitude
	local vector = v5 / magnitude
	local unit = (Vector3.new(0, 0, 1) - vector * vector.Z).Unit
	return {
		part = v[p],
		side = side,
		A = v3,
		B = v4,
		len = magnitude,
		d = vector,
		fw = unit,
		sd = vector:Cross(unit)
	}
end

local function step(p): number -- 10 equivalent calls inferred from this helper
	return if p >= 0 then 1 else 0
end
local function smooth(p, p2, p3) -- 4 equivalent calls inferred from this helper
	local v3 = math.clamp((p3 - p) / (p2 - p), 0, 1)
	return v3 * v3 * (3 - v3 * 2)
end

local function fract(p) -- 5 equivalent calls inferred from this helper
	return p - math.floor(p)
end
local function tri(p) -- 2 equivalent calls inferred from this helper
	return math.abs(fract(p) - 0.5) * 4 - 1 -- inferred equivalent call
end
local function flame(p) -- 4 equivalent calls inferred from this helper
	local v3 = 1 - math.abs((math.sin(p)))
	return v3 * v3
end
local function h3(p, p2, p3) -- 8 equivalent calls inferred from this helper
	local v3 = fract(p * 0.3183099 + 0.1) * 17 -- inferred equivalent call
	local v4 = fract(p2 * 0.3183099 + 0.1) * 17 -- inferred equivalent call
	local v5 = fract(p3 * 0.3183099 + 0.1) * 17 -- inferred equivalent call
	return fract(v3 * v4 * v5 * (v3 + v4 + v5)) -- inferred equivalent call
end

local function hexCell(p: number, p2: number)
	local v3 = math.floor(p) + 0.5
	local v4 = math.floor(p2 / 1.7320508) + 0.5
	local v5 = math.floor(p - 0.5) + 1
	local v6 = math.floor((p2 - 1) / 1.7320508) + 1
	local v7 = p - v3
	local v8 = p2 - v4 * 1.7320508
	local v9 = p - v5
	local v10 = p2 - v6 * 1.7320508

	if v9 * v9 + v10 * v10 <= v7 * v7 + v8 * v8 then
		v4 = v6
		v3 = v5
		v8 = v10
		v7 = v9
	end

	local v11 = math.abs(v7)
	local v12 = math.abs(v8)
	return 0.5 - math.max(v11 * 0.5 + v12 * 0.8660254, v11), v3, v4
end

local function cellRand(p: number, p2: number) -- 1 equivalent call inferred from this helper
	local v3 = (p * 73856 + p2 * 19349 + 40503) % 4294967296
	local v4 = bit32.bxor(v3, (bit32.rshift(v3, 15))) * 1103515 % 4294967296
	local v5 = bit32.bxor(v4, (bit32.rshift(v4, 13))) * 1664525 % 4294967296
	return bit32.bxor(v5, (bit32.rshift(v5, 16))) / 4294967296
end

local function vnoise(p, p2, p3)
	local v3 = math.floor(p)
	local v4 = math.floor(p2)
	local v5 = math.floor(p3)
	local v6 = p - v3
	local v7 = p2 - v4
	local v8 = p3 - v5
	local v9 = v6 * v6 * (3 - 2 * v6)
	local v10 = v7 * v7 * (3 - 2 * v7)
	local v11 = v8 * v8 * (3 - 2 * v8)
	local function l(p4, p5, p6) -- 4 equivalent calls inferred from this helper
		return p4 + (p5 - p4) * p6
	end
	local v12 = l(h3(v3, v4, v5), h3(v3 + 1, v4, v5), v9) -- inferred equivalent call
	local v13 = h3(v3, v4 + 1, v5) -- inferred equivalent call
	local v14 = l(v12, v13 + (h3(v3 + 1, v4 + 1, v5) - v13) * v9, v10) -- inferred equivalent call
	local v15 = l(h3(v3, v4, v5 + 1), h3(v3 + 1, v4, v5 + 1), v9) -- inferred equivalent call
	local v16 = h3(v3, v4 + 1, v5 + 1) -- inferred equivalent call
	return l(v14, v15 + (v16 + (h3(v3 + 1, v4 + 1, v5 + 1) - v16) * v9 - v15) * v10, v11) -- inferred equivalent call
end

KitSheet.SLOTS = 8

KitSheet.LOW_T = 0.5
KitSheet.CUFF_H = 0.035

local function near(color: Color3, socks: Color3): boolean -- 3 equivalent calls inferred from this helper
	return Vector3.new(color.R - socks.R, color.G - socks.G, color.B - socks.B).Magnitude < 0.08
end

local function slotColor(data, p: number)
	if p == 0 then
		return data.shirt
	elseif p == 1 then
		return data.accent
	elseif p == 2 then
		return data.shorts
	elseif p == 3 then
		return data.socks
	elseif p == 4 then
		return data.trimColor
	end

	if p == 6 then
		local socks = data.socks

		if not near(data.accent, socks) then -- inferred equivalent call
			return data.accent
		end

		if near(data.shirt, socks) then -- inferred equivalent call
			return data.shorts
		end

		return data.shirt
	else
		if p == 7 then
			local socks = data.socks
			return Color3.new(socks.R * 0.78, socks.G * 0.78, socks.B * 0.78)
		end

		local accent = data.accent

		if near(accent, data.shorts) then -- inferred equivalent call
			return data.shirt
		end

		return accent
	end
end

local function champShirt(data, vector3: Vector3, p: number, vector: Vector3, p2: number, _: number, vector2: Vector3, flag: boolean, flag2: boolean, flag3: boolean, flag4: boolean)
	local part = data.part

	if flag4 or (part == 4 or part == 5) and p2 > 0.84 and p2 < 0.93 then
		return 4, 4, 0
	end

	local function outside(p3: number): boolean
		local vector3_2 = Vector3.new(data.side, 0, 0)
		return p3 < vector2:Dot((vector3_2 - vector * vector3_2:Dot(vector)).Unit)
	end

	if p == 24 then
		local v3 = math.abs(vector3.Y - 5.76)

		if v3 < 0.2 then
			return 1, 1, 0
		end

		return 0, 4, step(0.245 - v3) -- inferred equivalent call
	end

	if p == 26 then
		if flag then
			if math.abs(vector3.X) < 0.035 or math.abs(vector3.Y - 5.62) < 0.035 then
				return 4, 4, 0
			end

			return 0, 1, step(vector3.X * (vector3.Y - 5.62)) -- inferred equivalent call
		elseif flag2 then
			local v3 = 0
			local v4 = 1

			if part == 2 or part == 5 then
				return v3, v4, 1
			end

			return v3, v4, 0
		end
	elseif p == 27 then
		if flag then
			local v3 = math.abs((vector3.X - -0.55) * 0.8551260364106179 + (vector3.Y - 6.35) * 0.5184201595739373)

			if v3 < 0.16 then
				return 1, 1, 0
			end

			return 0, 4, step(0.2 - v3) -- inferred equivalent call
		end
	elseif p == 28 then
		if flag then
			local v3 = math.abs(vector3.X) * 0.9 + 5.7

			if math.abs(vector3.Y - v3) < 0.06 then
				return 4, 4, 0
			end

			return 0, 1, step(vector3.Y - v3) -- inferred equivalent call
		elseif flag2 then
			local v3 = 0
			local v4 = 1

			if flag3 then
				return v3, v4, 1
			end

			return v3, v4, 0
		end
	elseif p == 29 then
		if flag then
			local x = math.abs(vector2.X)

			if x > 0.93 then
				return 1, 1, 0
			end

			return 0, 4, step(x - 0.88) -- inferred equivalent call
		elseif flag2 then
			local vector3_2 = Vector3.new(data.side, 0, 0)

			if vector2:Dot((vector3_2 - vector * vector3_2:Dot(vector)).Unit) > 0.55 then
				return 1, 1, 0
			end

			local v3 = 0
			local v4 = 4
			local vector3_3 = Vector3.new(data.side, 0, 0)

			if vector2:Dot((vector3_3 - vector * vector3_3:Dot(vector)).Unit) > 0.42 then
				return v3, v4, 1
			end

			return v3, v4, 0
		end
	end

	return 0, 0, 0
end

KitSheet.DIVISION_LOOK = "A"
local function division1(data, vector3: Vector3, p: number, flag: boolean, flag2: boolean): number
	local part = data.part

	if flag2 or (part == 4 or part == 5) and p > 0.84 and p < 0.95 then
		return 1
	end

	if not flag then
		return 0
	end

	local DIVISION_LOOK = KitSheet.DIVISION_LOOK

	if DIVISION_LOOK == "B" then
		local v3 = (1 - math.abs((vector3.X + 0.2) / 0.4 % 1 * 2 - 1)) * 0.3 + 5.92
		return if vector3.Y > 5.42 and vector3.Y < v3 then 1 else 0
	elseif DIVISION_LOOK == "C" then
		local x = math.abs(vector3.X)

		if x < 0.075 then
			return 1
		end

		local v3 = vector3.X / 0.16
		local v4 = math.abs(v3 - math.floor(v3 + 0.5)) * 0.16
		local v5 = math.max(0, 1 - x / 0.6) * 0.022 + 0.01
		return if x > 0.12 and v4 < v5 then 1 else 0
	else
		local v3 = vector3.Y - (6.45 - math.abs(vector3.X) * 2.4)

		if math.abs(v3) < 0.3 or math.abs(v3 + 0.55) < 0.07 then
			return 1
		end

		return 0
	end
end

local fn

local function kitSlots(data, vector3: Vector3, p: number, p2, value: number?)
	local v3 = value or 4.68
	local part = data.part
	local v4 = data.len
	local vector = data.d
	local v5 = data.fw
	local v6 = data.sd

	if not vector then
		local v7 = data.B - data.A
		v4 = v7.Magnitude
		vector = v7 / v4
		v5 = (Vector3.new(0, 0, 1) - vector * vector.Z).Unit
		v6 = vector:Cross(v5)
	end

	local vector2 = vector3 - data.A
	local v7 = vector2:Dot(vector)
	local v8 = v7 / v4
	local vector4 = vector2 - vector * v7
	local v9 = math.atan2(vector4:Dot(v6), (vector4:Dot(v5)))
	local vector5 = vector4 / math.max(vector4.Magnitude, 0.0001)
	local v10

	if part == 0 then
		v10 = true
	elseif part == 1 then
		v10 = v3 < vector3.Y
	else
		v10 = false
	end

	local v11

	if part >= 2 then
		v11 = part <= 5
	else
		v11 = false
	end

	local v12 = part == 2 or part == 3
	local v13 = v10 or v11
	local v14 = part == 1 and vector3.Y <= v3 or part == 6 or part == 7
	local v15

	if part == 0 then
		if data.fullChest then
			v15 = vector3.Y > 6.62
		elseif vector3.Y > 6 then
			v15 = math.abs(vector3.X) > 0.2
		else
			v15 = false
		end
	else
		v15 = false
	end

	local v16

	if part == 0 and vector3.Y > 6.6 then
		v16 = math.abs(vector3.X) < 0.2
	else
		v16 = false
	end

	local v17 = v15
		and (p == 1 or p == 2 or p == 3 or p == 7 or p == 8 or p == 10 or p == 12 or p == 16 or p == 17 or p == 23)
	local v18

	if p >= 24 then
		v18 = p <= 29
	else
		v18 = false
	end

	if data.cuff and v8 > 0.84 then
		if v18 then
			return 4, 4, 0
		end

		return data.cuff, data.cuff, 0
	end

	if v13 and v18 then
		return champShirt(data, vector3, p, vector, v8, v9, vector5, v10, v11, v12, v16)
	end

	if v13 then
		local v19 = 0

		if p == 1 then
			v19 = math.cos(6.283185307179586 * (vector3.Y - 6.42) / 0.56) >= 0 and 1 or 0
		elseif p == 2 then
			v19 = not v15 and (math.cos(v9 * 3) >= 0 and 1 or 0) or v19
		elseif p == 4 then
			if v10 then
				v19 = vector3.X >= 0 and 1 or 0
			else
				v19 = data.side > 0 and 1 or 0
			end
		elseif p == 5 then
			v19 = v10
				and (0.19 - math.abs((vector3.X - -0.55) * 0.8551260364106179 + (vector3.Y - 6.35) * 0.5184201595739373) >= 0 and 1 or 0)
				or v19
		elseif p == 6 then
			v19 = part == 0 and (0.14 - math.abs(vector3.Y - math.abs(vector3.X) * 0.85 - 5.66) >= 0 and 1 or 0) or v19
		elseif p == 7 then
			v19 = v11 and 1 or 0
		elseif p == 8 then
			if v10 and not v15 then
				v19 = math.abs(vector5.X) - 0.84 >= 0 and 1 or 0
			elseif v11 then
				local vector3_2 = Vector3.new(data.side, 0, 0)
				v19 = vector5:Dot((vector3_2 - vector * vector3_2:Dot(vector)).Unit) - 0.72 >= 0 and 1 or 0
			end
		elseif p == 9 then
			local v20

			if v10 then
				v20 = smooth(6.45, 4.85, vector3.Y) -- inferred equivalent call
			else
				v20 = smooth(6.2, 3.6, vector3.Y) -- inferred equivalent call
			end

			v19 = v20 * v20 * (3 - v20 * 2)
		elseif p == 10 then
			if v15 then
				v19 = math.cos(6.283185307179586 * vector3.X / 0.5) >= 0 and 1 or 0
			else
				v19 = math.cos(v9 * 4) * math.cos(6.283185307179586 * (vector3.Y - 6) / 0.5) >= 0 and 1 or 0
			end
		elseif p == 11 then
			if v10 then
				v19 = vector3.X * (vector3.Y - 5.62) >= 0 and 1 or 0
			else
				v19 = (part == 2 or part == 5) and 1 or 0
			end
		elseif p == 12 then
			v19 = 0.21 - math.abs(vector3.Y - 5.74) >= 0 and 1 or 0
		elseif p == 13 then
			v19 = v10 and (vector3.Y - (math.abs(vector3.X) * 0.55 + 5.7) >= 0 and 1 or 0) or v12 and 1 or 0
		elseif p == 14 then
			v19 = v10 and (0.1 - math.abs(vector3.X) >= 0 and 1 or 0) or v19
		elseif p == 15 then
			v19 = math.cos(6.283185307179586 * (vector3.Y + vector3.X * 0.6) / 0.62) - 0.1 >= 0 and 1 or 0
		elseif p == 16 then
			v19 = math.cos(6.283185307179586 * (vector3.Y - 6.42 + math.sin((v10 and 4 or 3) * v9) * 0.08) / 0.56) >= 0
				and 1
				or 0
		elseif p == 17 then
			local v20 = v9 / 6.283185307179586 * (v10 and 6 or 4)

			if v10 then
				v7 = vector3.Y - 6
			end

			local v21 = v7 / 0.44
			v19 = math.cos(3.141592653589793 * (v20 + v21)) * math.cos(3.141592653589793 * (v20 - v21)) >= 0 and 1 or 0
		elseif p == 18 then
			local v20 = vector3.X * 3.6
			local v21 = vector3.Y * 3.6
			local v22 = vector3.Z * 3.6
			local v23 = (vnoise(v20, v21, v22) + 0.5 * vnoise(v20 * 2.2 + 7.3, v21 * 2.2 + 7.3, v22 * 2.2 + 7.3)) / 1.5
			local v24 = (vnoise(v20 * 1.3 + 19.1, v21 * 1.3 + 19.1, v22 * 1.3 + 19.1) + 0.5 * vnoise(v20 * 2.7 + 3.7, v21 * 2.7 + 3.7, v22 * 2.7 + 3.7)) / 1.5
			local v25 = v23 - 0.55 >= 0 and 1 or 0
			v19 = 0.5 * (v24 - 0.5 >= 0 and 1 or 0) * (1 - v25) + v25
		elseif p == 19 then
			if v10 then
				local v20 = math.clamp((6.5 - vector3.Y) / 1.75, 0, 1)
				local v21 = v20 * 0.78 + -0.4 + 0.15 * tri(v20 * 2.5 + 0.25) -- inferred equivalent call
				v19 = (0.13 - v20 * 0.05 - math.abs(vector3.X - v21) >= 0 and 1 or 0) * (vector3.Y - 4.72 >= 0 and 1 or 0) * (6.55 - vector3.Y >= 0 and 1 or 0)
			elseif not v12 then
				v19 = v8 - (0.6 + 0.07 * tri(v9 / 6.283185307179586 * 6)) >= 0 and 1 or 0 -- inferred equivalent call
			end
		elseif p == 20 then
			if v10 then
				v19 = 5.1 + 0.85 * flame(v9 * 3 + math.sin(v9 * 5 + 1) * 0.8) + 0.25 * flame(v9 * 5 + 2) - vector3.Y >= 0 -- inferred equivalent call
					and 1
					or 0
			elseif not v12 then
				v19 = v8 - (0.62 - 0.5 * flame(v9 * 2 + math.sin(v9 * 3) * 0.6)) >= 0 and 1 or 0 -- inferred equivalent call
			end
		elseif p == 21 then
			v19 = 0
		elseif p == 22 then
			local v20 = vector3.X * 2.4
			local v21 = vector3.Y * 2.4
			local v22 = vector3.Z * 2.4
			v19 = 0.16 * smooth( -- inferred equivalent call
				0.42,
				0.85,
				(vnoise(v20, v21, v22) + 0.5 * vnoise(v20 * 2.3 + 5.2, v21 * 2.3 + 5.2, v22 * 2.3 + 5.2)) / 1.5
			)
		elseif p == 23 then
			local v20 = v10 and 5 or 4
			local v21 = v9 / 6.283185307179586 * v20

			if v10 then
				v7 = vector3.Y
			end

			local v22, v23, v24 = hexCell(v21, v7 / 0.27)

			if v22 < 0.07 then
				v19 = 1
			else
				v19 = cellRand(math.floor(2 * (v23 % v20) + 0.5), math.floor(2 * v24 + 0.5)) >= 0.66 and 1 or 0 -- inferred equivalent call
			end
		elseif p == 30 then
			v19 = division1(data, vector3, v8, v10, v16)
		end

		local v20 = v17 and 0 or v19

		if not p2 then
			return 0, 1, v20
		end

		if v16 or (part == 4 or part == 5) and v8 > 0.84 and v8 < 0.95 then
			return 4, 4, 0
		end

		return 0, 1, v20
	elseif v14 then
		if v18 then
			if not (part >= 6) then
				return 2, 2, 0
			end

			local vector3_2 = Vector3.new(data.side, 0, 0)

			local v19 = 2
			local v20 = 4

			if vector5:Dot((vector3_2 - vector * vector3_2:Dot(vector)).Unit) - 0.8 >= 0 then
				return v19, v20, 1
			end

			return v19, v20, 0
		else
			if p2 and part >= 6 and v8 > 0.8 and v8 < 0.88 then
				return 4, 4, 0
			end

			if p ~= 8 or not (part >= 6) then
				return 2, 2, 0
			end

			local vector3_2 = Vector3.new(data.side, 0, 0)

			local v19 = 2
			local v20 = 5

			if vector5:Dot((vector3_2 - vector * vector3_2:Dot(vector)).Unit) - 0.72 >= 0 then
				return v19, v20, 1
			end

			return v19, v20, 0
		end
	else
		if p2 and v8 > 0.15 and v8 < 0.25 then
			return 4, 4, 0
		end

		local lowSocks = data.lowSocks == true

		if lowSocks and v8 < KitSheet.LOW_T + KitSheet.CUFF_H then
			return 7, 7, 0
		end

		local sockBand = data.sockBand
		local v19 = not sockBand and 0.12 or sockBand[1]
		local v20 = not sockBand and 0.2 or sockBand[2]

		if lowSocks then
			local v21 = KitSheet.LOW_T + KitSheet.CUFF_H + 0.01 - v19
			v19 += v21
			v20 += v21
		end

		if v18 and v19 < v8 and v8 < v20 then
			return 4, 4, 0
		end

		if not (data.patternSocks and data.sockTop) then
			return 3, 3, 0
		end

		local v21

		if lowSocks then
			v21 = KitSheet.LOW_T
		else
			v21 = data.sockTop
		end

		return 3, 6, fn(data, vector3, p, v21, v8, v7, v9, vector4, vector5, vector, v18, v20)
	end
end

KitSheet.kitSlots = kitSlots

fn = function(data, vector3: Vector3, p: number, p2: number, p3: number, p4: number, p5: number, vector: Vector3, vector2: Vector3, vector4: Vector3, flag: boolean, p6: number)
	local v3 = (p2 + 0.9) / 2 * data.len

	if flag then
		return if math.abs(p3 - (p6 + 0.05)) < 0.025 then 1 else 0
	elseif p == 0 or p == 30 or p == 22 then
		return if math.abs(p3 - (p2 + 0.085)) < 0.028 then 1 else 0
	elseif p == 1 then
		return step(math.cos(6.283185307179586 * (vector3.Y - 6.42) / 0.56)) -- inferred equivalent call
	elseif p == 2 then
		return step(math.cos(p5 * 3)) -- inferred equivalent call
	elseif p == 4 then
		return if data.side > 0 then 1 else 0
	elseif p == 5 then
		if math.abs(p4 - (v3 + 0.5 * (vector3.X - data.A.X))) < 0.07 then
			return 1
		end

		return 0
	elseif p == 6 then
		if math.abs(p4 - (v3 - 0.12 + math.abs(p5) * 0.12)) < 0.055 then
			return 1
		end

		return 0
	elseif p == 7 or p == 13 then
		if p3 < p2 + 0.17 then
			return 1
		end

		return 0
	elseif p == 8 then
		local vector3_2 = Vector3.new(data.side, 0, 0)
		return step(vector2:Dot((vector3_2 - vector4 * vector3_2:Dot(vector4)).Unit) - 0.72) -- inferred equivalent call
	elseif p == 9 then
		local v4 = smooth(p2, 0.92, p3) -- inferred equivalent call
		return v4 * v4 * (3 - 2 * v4)
	elseif p == 12 then
		if math.abs(p4 - v3) < 0.09 then
			return 1
		end

		return 0
	elseif p == 14 then
		if vector:Dot(data.fw) > 0 and math.abs((vector:Dot(data.sd))) < 0.045 then
			return 1
		end

		return 0
	elseif p == 15 then
		return step(math.cos(6.283185307179586 * (vector3.Y + 0.6 * (vector3.X - data.A.X)) / 0.62) - 0.1) -- inferred equivalent call
	elseif p == 21 then
		return step(p3 - (0.62 - 0.5 * flame(p5 * 2 + math.sin(p5 * 3) * 0.6))) -- inferred equivalent call
	else
		local asArm = data.asArm

		if not asArm then
			return 0
		end

		local _, _, v4 = kitSlots(asArm, vector3, p, false, nil)
		return v4
	end
end

local function ringSlot(data, p: number, p2: number, p3: number)
	local v3 = table.create(KitSheet.SLOTS, 0)

	for i = 0, 7 do
		local v4 = i / 8 * 6.283185307179586
		local v5, v6, v7 = kitSlots(
			data,
			data.A + data.d * p2 + (data.fw * math.cos(v4) + data.sd * math.sin(v4)) * p3,
			p,
			false,
			nil
		)
		local v8 = v5 + 1
		v3[v8] += 1 - v7
		local v9 = v6 + 1
		v3[v9] += v7
	end

	local v4 = -1
	local v5 = 0

	for i = 1, KitSheet.SLOTS do
		if not (v4 < v3[i]) then
			continue
		end

		v5 = i - 1
		v4 = v3[i]
	end

	return v5
end

function KitSheet.cuffSlot(p, p2: number): number
	return if ringSlot(p, p2, 0.72 * p.len, 0.17) == 1 then 0 else 1
end

function KitSheet.hemSlot(p, p2: number, p3: number)
	return ringSlot(p, p2, p3, 0.26)
end

function KitSheet.kitColor(p, vector3: Vector3, p2: number, p3, p4: number?)
	local v3, v4, v5 = kitSlots(p, vector3, p2, p3.trim, p4)
	local color = slotColor(p3, v3)

	if v5 == 0 then
		return color
	end

	return color:Lerp(slotColor(p3, v4), v5)
end
KitSheet.partInfo = partInfo

local function slicer(value: number?) -- 3 equivalent calls inferred from this helper
	local v3 = value or 0.003
	local lastTime = os.clock()
	return function(): boolean
		if v3 < os.clock() - lastTime then
			task.wait()
			lastTime = os.clock()
			return true
		end

		return false
	end
end

KitSheet.slicer = slicer

local parts = {
	"Chest",
	"Pelvis",
	"LeftUpperArm",
	"RightUpperArm",
	"LeftForearm",
	"RightForearm",
	"LeftThigh",
	"RightThigh",
	"LeftShin",
	"RightShin"
}
KitSheet.PARTS = parts

function KitSheet.buildMap(callback, value: number?, value2: number?, p)
	local layout = p or KitLayout
	local v3 = value or 256
	local callback2 = slicer(value2) -- inferred equivalent call
	local v4 = v3 * 2
	local v5 = v3 * v3
	local buf = buffer.create(v5 * 4 * 12)
	local buf2 = buffer.create(v5 * 4)
	local buf3 = buffer.create(v5)
	local buf4 = buffer.create(v5)
	local pale = layout.pale
	local v6 = {}

	for k, island in layout.islands do
		v6[k] = {
			island.part,
			island.x0,
			island.y0,
			island.x0 + island.w * layout.scale,
			island.y0 + island.h * layout.scale
		}
	end

	local function islandOf(p2, p3, p4)
		local v7 = 1e999
		local v8 = 0

		for k, v9 in v6 do
			if v9[1] ~= p2 then
				continue
			end

			local v10 = math.max(v9[2] - p3, 0, p3 - v9[4])
			local v11 = math.max(v9[3] - p4, 0, p4 - v9[5])
			local v12 = v10 * v10 + v11 * v11

			if not (v12 < v7) then
				continue
			end

			v8 = k
			v7 = v12
		end

		return v8
	end

	for value3, v7 in parts do
		local v8 = {}

		if not layout.meshes or layout.meshes[v7] then
			table.insert(v8, { callback(v7), layout.centers[v7] })
		end

		local v9 = layout.skin and layout.skin[v7] and callback(v7, true)

		if v9 then
			table.insert(v8, { v9, layout.skinCenters[v7] })
		end

		for _, v10 in v8 do
			local v11 = v10[1]
			local v12 = v10[2]

			for _, v13 in v11:GetFaces() do
				local faceUVs = v11:GetFaceUVs(v13)
				local uv = v11:GetUV(faceUVs[1])

				if math.abs(uv.X - pale.X) < 0.0001 and math.abs(uv.Y - pale.Y) < 0.0001 then
					continue
				end

				local uv2 = v11:GetUV(faceUVs[2])
				local uv3 = v11:GetUV(faceUVs[3])
				local v14 = islandOf(v7, (uv.X + uv2.X + uv3.X) / 3, (uv.Y + uv2.Y + uv3.Y) / 3)
				local faceVertices = v11:GetFaceVertices(v13)
				local vector3s2 = {}

				for i = 1, 3 do
					local v15 = v11:GetPosition(faceVertices[i]) + v12
					vector3s2[i] = Vector3.new(-v15.X, v15.Y, -v15.Z)
				end

				local v15 = uv.X * v4
				local v16 = uv.Y * v4
				local v17 = uv2.X * v4
				local v18 = uv2.Y * v4
				local v19 = uv3.X * v4
				local v20 = uv3.Y * v4
				local v21 = (v18 - v20) * (v15 - v19) + (v19 - v17) * (v16 - v20)

				if math.abs(v21) < 1e-12 then
					continue
				end

				local v22 = math.max(math.floor(math.min(v15, v17, v19) - 0.5), 0)
				local v23 = math.min(math.ceil(math.max(v15, v17, v19) - 0.5), v4 - 1)

				for i = math.max(math.floor(math.min(v16, v18, v20) - 0.5), 0), math.min(math.ceil(math.max(v16, v18, v20) - 0.5), v4 - 1) do
					local v24 = i + 0.5

					for j = v22, v23 do
						local v25 = j + 0.5
						local v26 = ((v18 - v20) * (v25 - v19) + (v19 - v17) * (v24 - v20)) / v21
						local v27 = ((v20 - v16) * (v25 - v19) + (v15 - v19) * (v24 - v20)) / v21
						local v28 = 1 - v26 - v27

						if not (v26 >= -0.0001 and v27 >= -0.0001 and v28 >= -0.0001) then
							continue
						end

						local v29 = i // 2 * v3 + j // 2
						local v30 = v29 * 4 + i % 2 * 2 + j % 2

						if buffer.readu8(buf2, v30) ~= 0 then
							continue
						end

						buffer.writeu8(buf2, v30, 1)
						local v31 = vector3s2[1] * v26 + vector3s2[2] * v27 + vector3s2[3] * v28
						buffer.writef32(buf, v30 * 12, v31.X)
						buffer.writef32(buf, v30 * 12 + 4, v31.Y)
						buffer.writef32(buf, v30 * 12 + 8, v31.Z)
						buffer.writeu8(buf3, v29, value3)
						buffer.writeu8(buf4, v29, v14)
					end
				end

				callback2()
			end
		end

		callback2()
	end

	local v7 = layout.paleRect[1] * v3 / 1024
	local v8 = layout.paleRect[2] * v3 / 1024
	local v9 = layout.paleRect[3] * v3 / 1024

	for i = math.max(math.floor(v8), 0), math.min(math.ceil(v8 + v9), v3 - 1) do
		for j = math.max(math.floor(v7), 0), math.min(math.ceil(v7 + v9), v3 - 1) do
			local v10 = j + 0.5
			local v11 = i + 0.5

			if not (v7 <= v10 and v10 <= v7 + v9 and v8 <= v11 and v11 <= v8 + v9) then
				continue
			end

			if buffer.readu8(buf3, i * v3 + j) ~= 0 then
				continue
			end

			buffer.writeu8(buf3, i * v3 + j, 255)
			buffer.writeu8(buf4, i * v3 + j, 255)
			buffer.writeu8(buf2, (i * v3 + j) * 4 + 0, 1)
			buffer.writeu8(buf2, (i * v3 + j) * 4 + 1, 1)
			buffer.writeu8(buf2, (i * v3 + j) * 4 + 2, 1)
			buffer.writeu8(buf2, (i * v3 + j) * 4 + 3, 1)
		end
	end

	local count = 0

	for i = 0, v5 - 1 do
		if buffer.readu8(buf3, i) ~= 0 then
			count += 1
		end
	end

	callback2()
	local map = {
		N = v3,
		layout = layout,
		ncov = count,
		tex = buffer.create(count * 4),
		part = buffer.create(count),
		isl = buffer.create(count),
		mask = buffer.create(count),
		pos = buffer.create(count * 48)
	}
	local count2 = 0

	for i = 0, v5 - 1 do
		local v10 = buffer.readu8(buf3, i)

		if v10 ~= 0 then
			buffer.writeu32(map.tex, count2 * 4, i)
			buffer.writeu8(map.part, count2, v10)
			buffer.writeu8(map.isl, count2, (buffer.readu8(buf4, i)))
			local total = 0

			if buffer.readu8(buf2, i * 4 + 0) == 1 then
				total += 1
			end

			if buffer.readu8(buf2, i * 4 + 1) == 1 then
				total += 2
			end

			if buffer.readu8(buf2, i * 4 + 2) == 1 then
				total += 4
			end

			if buffer.readu8(buf2, i * 4 + 3) == 1 then
				total += 8
			end

			buffer.writeu8(map.mask, count2, total)
			buffer.copy(map.pos, count2 * 48, buf, i * 48, 48)
			count2 += 1
		end

		if i % 4096 == 4095 then
			callback2()
		end
	end

	local v10 = {}

	for i = 0, v3 - 1 do
		for j = 0, v3 - 1 do
			local v11 = i * v3 + j

			if buffer.readu8(buf3, v11) ~= 0 then
				continue
			end

			local v12 = j + 0.5
			local v13 = i + 0.5
			local v14 = 12.25
			local v15 = -1

			for k = math.max(i - 3, 0), math.min(i + 3, v3 - 1) do
				for i2 = math.max(j - 3, 0), math.min(j + 3, v3 - 1) do
					local v16 = k * v3 + i2

					if buffer.readu8(buf3, v16) == 0 then
						continue
					end

					for i3 = 0, 3 do
						if buffer.readu8(buf2, v16 * 4 + i3) ~= 1 then
							continue
						end

						local v17 = i2 + 0.25 + i3 % 2 * 0.5 - v12
						local v18 = k + 0.25 + i3 // 2 * 0.5 - v13
						local v19 = v17 * v17 + v18 * v18

						if not (v19 < v14) then
							continue
						end

						v15 = v16
						v14 = v19
					end
				end
			end

			if not (v15 >= 0) then
				continue
			end

			table.insert(v10, v11)
			table.insert(v10, v15)
		end

		callback2()
	end

	local buf5 = buffer.create(v5 * 4)
	buffer.fill(buf5, 0, 255)
	local v11 = {}

	for i = 0, v5 - 1 do
		if buffer.readu8(buf3, i) ~= 0 then
			buffer.writeu32(buf5, i * 4, i)
		end

		if i % 4096 == 4095 then
			callback2()
		end
	end

	for i = 1, #v10, 2 do
		buffer.writeu32(buf5, v10[i] * 4, v10[i + 1])
		table.insert(v11, v10[i])
	end

	local count3 = 0
	local v12 = {
		{ 1, 0 },
		{ -1, 0 },
		{ 0, 1 },
		{ 0, -1 }
	}

	while #v11 > 0 do
		local v13 = {}

		for _, v14 in v11 do
			count3 += 1

			if count3 % 1024 == 0 then
				callback2()
			end

			local v15 = v14 % v3
			local v16 = v14 // v3
			local v17 = buffer.readu32(buf5, v14 * 4)

			for _, v18 in v12 do
				local v19 = v15 + v18[1]
				local v20 = v16 + v18[2]

				if not (v19 >= 0 and v20 >= 0 and v19 < v3 and v20 < v3) then
					continue
				end

				local v21 = v20 * v3 + v19

				if buffer.readu32(buf5, v21 * 4) ~= 4294967295 then
					continue
				end

				buffer.writeu32(buf5, v21 * 4, v17)
				table.insert(v10, v21)
				table.insert(v10, v17)
				table.insert(v13, v21)
			end
		end

		v11 = v13
	end

	map.npad = #v10 // 2
	map.pad = buffer.create(#v10 * 4)

	for k, value3 in v10 do
		buffer.writeu32(map.pad, (k - 1) * 4, value3)
	end

	return map
end

local v3 = {}

for i = 0, 3 do
	for j = 0, 3 do
		table.insert(v3, { (j * 4 + i + 0.5) / 16 * 2 - 0.5, (i * 4 + j + 0.5) / 16 * 2 - 0.5 })
	end
end

local v4 = {
	{ 1, 0 },
	{ -1, 0 },
	{ 0, 1 },
	{ 0, -1 }
}

local function share(p: number, p2: number, p3: number, p4: number) -- 8 equivalent calls inferred from this helper
	return (p ~= p2 and 0 or 1 - p4) + (p ~= p3 and 0 or p4)
end

local function apart(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local v5 = math.abs(share(p, p, p2, p3) - share(p, p4, p5, p6)) -- inferred equivalent call

	if p2 ~= p then
		v5 += math.abs(share(p2, p, p2, p3) - share(p2, p4, p5, p6)) -- inferred equivalent call
	end

	if p4 ~= p and p4 ~= p2 then
		v5 += math.abs(share(p4, p, p2, p3) - share(p4, p4, p5, p6)) -- inferred equivalent call
	end

	if p5 ~= p and p5 ~= p2 and p5 ~= p4 then
		v5 += math.abs(share(p5, p, p2, p3) - share(p5, p4, p5, p6)) -- inferred equivalent call
	end

	return v5 / 2
end

local function texIndex(state)
	if state.idx then
		return state.idx
	end

	local buf = buffer.create(state.N * state.N * 4)

	for i = 0, state.ncov - 1 do
		buffer.writeu32(buf, buffer.readu32(state.tex, i * 4) * 4, i + 1)
	end

	state.idx = buf
	return buf
end

function KitSheet.mask(p: string, flag: boolean, data, value: number?, callback, value2: number?, buf: buffer?)
	local callback2 = slicer(value) -- inferred equivalent call
	local v5 = KitSheet.PATTERNS[p] or 0
	local buf2 = buffer.create(data.ncov * 4)

	if buf then
		buffer.copy(buf2, 0, buf, 0, (math.min(buffer.len(buf), buffer.len(buf2))))
	end

	local v6 = {}

	for k, v7 in parts do
		v6[k] = partInfo(v7)
	end

	local v7 = {}
	local layout = data.layout or KitLayout

	if layout.fullChest then
		v6[1].fullChest = true
	end

	if layout.sockBand then
		for k, v8 in parts do
			if v8 == "LeftShin" or v8 == "RightShin" then
				v6[k].sockBand = layout.sockBand
			end
		end
	end

	local v8 = (not layout.sockTop or type(value2) ~= "number") and 0 or bit32.band(value2, 12)
	local set = {}

	for k, v9 in parts do
		if not (v9 == "LeftShin" or v9 == "RightShin") then
			continue
		end

		set[k] = true
		local v10 = v6[k]
		v10.sockTop = layout.sockTop
		v10.lowSocks = bit32.btest(v8, 4)

		if not bit32.btest(v8, 8) then
			continue
		end

		v10.patternSocks = true

		local asArm = partInfo(v9)
		asArm.part = asArm.side > 0 and 4 or 5
		v10.asArm = asArm
	end

	if layout.skin then
		for k, v9 in parts do
			if v9 == "LeftForearm" or v9 == "RightForearm" then
				v6[k].cuff = KitSheet.cuffSlot(v6[k], v5)
			end
		end
	end

	for k, island in layout.islands do
		local v9

		if layout.shorts and layout.shorts[island.part] then
			v9 = "legs"
		elseif layout.shirt and layout.shirt[island.part] then
			v9 = "body"
		elseif KitSheet.MOVING[v5] and island.part == "Pelvis" then
			v9 = island.label
		end

		v7[k] = v9
	end

	local v9 = {}

	for k, island in layout.islands do
		local v10

		if layout.solid then
			v10 = layout.solid[island.label]
		end

		v9[k] = v10
	end

	local pos = data.pos
	local function waistAt(offset: number, p2: number): number
		local v10 = v7[buffer.readu8(data.isl, offset)]

		if v10 == "body" then
			return -1e999
		elseif v10 == "legs" then
			return 1e999
		end

		if v10 ~= "bar" then
			return 4.68
		end

		local total = 0
		local total2 = 0
		local total3 = 0
		local count = 0

		for i = 0, 3 do
			if p2 // 2 ^ i % 2 ~= 1 then
				continue
			end

			local v11 = offset * 48 + i * 12
			total += buffer.readf32(pos, v11)
			total2 += buffer.readf32(pos, v11 + 4)
			total3 += buffer.readf32(pos, v11 + 8)
			count += 1
		end

		if KitSheet.onWaist((Vector3.new(total / count, total2 / count, total3 / count))) then
			return -1e999
		end

		return 4.68
	end

	local v10 = table.create(4, 0)
	local v11 = table.create(4, 0)
	local v12 = table.create(4, 0)
	local v13 = table.create(KitSheet.SLOTS, 0)

	local buf3 = buffer.create(data.ncov * 4)

	local function sample16(i: number, p2, p3: number)
		for j = 1, KitSheet.SLOTS do
			v13[j] = 0
		end

		local v14 = i * 48
		local vector3 = Vector3.new(
			buffer.readf32(pos, v14),
			buffer.readf32(pos, v14 + 4),
			(buffer.readf32(pos, v14 + 8))
		)
		local vector3_2 = Vector3.new(
			buffer.readf32(pos, v14 + 12),
			buffer.readf32(pos, v14 + 16),
			(buffer.readf32(pos, v14 + 20))
		)
		local vector3_3 = Vector3.new(
			buffer.readf32(pos, v14 + 24),
			buffer.readf32(pos, v14 + 28),
			(buffer.readf32(pos, v14 + 32))
		)
		local vector3_4 = Vector3.new(
			buffer.readf32(pos, v14 + 36),
			buffer.readf32(pos, v14 + 40),
			(buffer.readf32(pos, v14 + 44))
		)

		for _, v15 in v3 do
			local v16 = v15[2]
			local v17, v18, v19 = kitSlots(
				p2,
				vector3:Lerp(vector3_3, v16):Lerp(vector3_2:Lerp(vector3_4, v16), v15[1]),
				v5,
				flag,
				p3
			)
			local v20 = v13
			local v21 = v17 + 1
			v20[v21] += 1 - v19
			local v22 = v13
			local v23 = v18 + 1
			v22[v23] += v19
		end
	end

	local function writeShares(offset: number)
		local v14 = 0
		local v15 = -1
		local v16 = 0
		local v17 = -1
		local v18 = 0
		local v19 = -1

		for i = 1, KitSheet.SLOTS do
			local v20 = v13[i]

			if v14 < v20 then
				v19 = v15
				v15 = v17
				v17 = i - 1
				v18 = v16
				v16 = v14
				v14 = v20
			elseif v16 < v20 then
				v19 = v15
				v15 = i - 1
				v18 = v16
				v16 = v20
			elseif v18 < v20 then
				v19 = i - 1
				v18 = v20
			end
		end

		if v15 < 0 then
			v15 = v17
		end

		if v19 < 0 then
			v19 = v17
		end

		local v20 = v14 + v16 + v18
		local v21 = math.floor(v16 / v20 * 255 + 0.5)
		local v22 = math.min(math.floor(v18 / v20 * 255 + 0.5), 255 - v21)
		buffer.writeu8(buf2, offset, v17 + v15 * 8)
		buffer.writeu8(buf2, offset + 1, v19)
		buffer.writeu8(buf2, offset + 2, v21)
		buffer.writeu8(buf2, offset + 3, v22)
	end

	for i = 0, data.ncov - 1 do
		local v14 = i * 4
		local v15 = buffer.readu8(data.part, i)

		if not (not buf or set[v15]) then
			continue
		end

		local v16

		if v15 ~= 255 then
			v16 = v9[buffer.readu8(data.isl, i)]
		end

		if v15 == 255 then
			buffer.writeu8(buf2, v14, 255)
		elseif v16 then
			local v17, v18, v19 = kitSlots(v6[v15], v16, v5, flag, nil)

			if v19 <= 0 then
				v18 = v17
				v19 = 0
			elseif v19 >= 1 then
				v17 = v18
				v19 = 0
			end

			buffer.writeu8(buf2, v14, v17 + 8 * v18)
			buffer.writeu8(buf2, v14 + 1, v17)
			buffer.writeu8(buf2, v14 + 2, (math.floor(v19 * 255 + 0.5)))
		else
			local v17 = v6[v15]
			local v18 = buffer.readu8(data.mask, i)
			local v19 = waistAt(i, v18)
			local count = 0
			local flag2 = true

			for j = 0, 3 do
				if v18 // 2 ^ j % 2 ~= 1 then
					continue
				end

				local v20 = i * 48 + j * 12
				local v21, v22, v23 = kitSlots(
					v17,
					Vector3.new(buffer.readf32(pos, v20), buffer.readf32(pos, v20 + 4), (buffer.readf32(pos, v20 + 8))),
					v5,
					flag,
					v19
				)

				if v23 <= 0 then
					v22 = v21
					v23 = 0
				elseif v23 >= 1 then
					v21 = v22
					v23 = 0
				end

				count += 1
				v10[count] = v21
				v11[count] = v22
				v12[count] = v23

				if not (count > 1 and (v21 ~= v10[1] or v22 ~= v11[1] or math.abs(v23 - v12[1]) > 0.03)) then
					continue
				end

				flag2 = false
			end

			if count == 0 then
				buffer.writeu8(buf2, v14, 0)
				buffer.writeu8(buf2, v14 + 1, 0)
			elseif flag2 then
				local v20 = v12[1]

				for j = 2, count do
					v20 += v12[j]
				end

				buffer.writeu8(buf2, v14, v10[1] + 8 * v11[1])
				buffer.writeu8(buf2, v14 + 1, v10[1])
				buffer.writeu8(buf2, v14 + 2, (math.floor(v20 / count * 255 + 0.5)))
				buffer.writeu8(buf3, v14, v10[1])
				buffer.writeu8(buf3, v14 + 1, v11[1])
				buffer.writeu8(buf3, v14 + 2, (math.floor(v20 / count * 255 + 0.5)))
				buffer.writeu8(buf3, v14 + 3, 1)
			else
				if v18 == 15 then
					sample16(i, v17, v19)
				else
					for j = 1, KitSheet.SLOTS do
						v13[j] = 0
					end

					for j = 1, count do
						local v20 = v10[j] + 1
						v13[v20] += 1 - v12[j]
						local v21 = v11[j] + 1
						v13[v21] += v12[j]
					end
				end

				writeShares(v14)
				buffer.writeu8(buf3, v14 + 3, 2)
			end
		end

		if i % 64 == 63 and callback2() and callback and callback() then
			return nil
		end
	end

	local buf4 = texIndex(data)
	local n = data.N

	for i = 0, data.ncov - 1 do
		local v14 = i * 4

		if buffer.readu8(buf3, v14 + 3) == 1 and buffer.readu8(data.mask, i) == 15 then
			local v15 = buffer.readu32(data.tex, v14)
			local v16 = v15 % n
			local v17 = v15 // n
			local v18 = buffer.readu8(data.isl, i)
			local v19 = buffer.readu8(buf3, v14)
			local v20 = buffer.readu8(buf3, v14 + 1)
			local v21 = buffer.readu8(buf3, v14 + 2) / 255
			local flag2 = false

			for _, v22 in v4 do
				local v23 = v16 + v22[1]
				local v24 = v17 + v22[2]

				if not (v23 >= 0 and v24 >= 0 and v23 < n and v24 < n) then
					continue
				end

				local v25 = buffer.readu32(buf4, (v24 * n + v23) * 4) - 1

				if not (v25 >= 0 and buffer.readu8(data.isl, v25) == v18) then
					continue
				end

				local v26 = v25 * 4
				local v27 = buffer.readu8(buf3, v26 + 3)

				if
					v27 == 2
					or v27 == 1
					and apart(
						v19,
						v20,
						v21,
						buffer.readu8(buf3, v26),
						buffer.readu8(buf3, v26 + 1),
						buffer.readu8(buf3, v26 + 2) / 255
					) > 0.2
				then
					flag2 = true
					break
				end
			end

			if flag2 then
				sample16(i, v6[buffer.readu8(data.part, i)], waistAt(i, 15))
				writeShares(v14)
			end
		end

		if i % 64 == 63 and callback2() and callback and callback() then
			return nil
		end
	end

	return buf2
end

function KitSheet.paint(data, buf: buffer, data2, value: number?)
	local callback = slicer(value) -- inferred equivalent call
	local n = data2.N
	local v5 = {
		shirt = data.shirt,
		accent = data.accent,
		shorts = data.shorts,
		socks = data.socks,
		trimColor = data.trimColor or data.accent
	}
	local rs = table.create(KitSheet.SLOTS, 0)
	local gs = table.create(KitSheet.SLOTS, 0)
	local bs = table.create(KitSheet.SLOTS, 0)

	for i = 1, KitSheet.SLOTS do
		local color = slotColor(v5, i - 1)
		local r = color.R
		local g = color.G
		local b = color.B
		rs[i] = r
		gs[i] = g
		bs[i] = b
	end

	local buf2 = buffer.create(n * n * 4)
	local shirt = v5.shirt
	local v6 = math.floor(shirt.R * 255 + 0.5) + math.floor(shirt.G * 255 + 0.5) * 256 + math.floor(shirt.B * 255 + 0.5) * 65536 + 4278190080

	local jointColor = data.jointColor or v5.accent
	local v7 = math.floor(jointColor.R * 255 + 0.5) + math.floor(jointColor.G * 255 + 0.5) * 256 + math.floor(jointColor.B * 255 + 0.5) * 65536 + 4278190080

	for i = 0, n * n - 1 do
		buffer.writeu32(buf2, i * 4, v6)

		if i % 8192 == 8191 then
			callback()
		end
	end

	local tex = data2.tex

	for i = 0, data2.ncov - 1 do
		local v8 = buffer.readu32(tex, i * 4) * 4
		local v9 = i * 4
		local v10 = buffer.readu8(buf, v9)

		if v10 == 255 then
			buffer.writeu32(buf2, v8, v7)
		else
			local v11 = v10 % 8 + 1
			local v12 = v10 // 8 + 1
			local v13 = buffer.readu8(buf, v9 + 1) + 1
			local v14 = buffer.readu8(buf, v9 + 2)
			local v15 = buffer.readu8(buf, v9 + 3)
			local v16 = 255 - v14 - v15
			local v17 = math.floor(rs[v11] * v16 + rs[v12] * v14 + rs[v13] * v15 + 0.5)
			local v18 = math.floor(gs[v11] * v16 + gs[v12] * v14 + gs[v13] * v15 + 0.5)
			local v19 = math.floor(bs[v11] * v16 + bs[v12] * v14 + bs[v13] * v15 + 0.5)
			buffer.writeu32(buf2, v8, v17 + v18 * 256 + v19 * 65536 + 4278190080)
		end

		if i % 4096 == 4095 then
			callback()
		end
	end

	for i = 0, data2.npad - 1 do
		buffer.copy(buf2, buffer.readu32(data2.pad, i * 8) * 4, buf2, buffer.readu32(data2.pad, i * 8 + 4) * 4, 4)
	end

	local layout = data2.layout

	if not (data.long and layout and layout.hems) then
		return buf2
	end

	local v8 = KitSheet.PATTERNS[data.pattern] or 0
	local v9 = n / 256

	for k, hem in layout.hems do
		local color = slotColor(v5, KitSheet.hemSlot(partInfo(k), v8, hem[4]))
		local v10 = math.floor(color.R * 255 + 0.5) + math.floor(color.G * 255 + 0.5) * 256 + math.floor(color.B * 255 + 0.5) * 65536 + 4278190080
		local v11 = math.floor(hem[1] * v9)
		local v12 = math.floor(hem[2] * v9)
		local v13 = math.max(1, (math.floor(hem[3] * v9)))

		for i = v12, v12 + v13 - 1 do
			for j = v11, v11 + v13 - 1 do
				buffer.writeu32(buf2, (i * n + j) * 4, v10)
			end
		end
	end

	return buf2
end

function KitSheet.bake(data, p, p2: number?)
	local mask = KitSheet.mask(data.pattern, data.trim ~= false, p, p2, nil, data.sockStyle)
	return KitSheet.paint(data, mask, p, p2)
end

return KitSheet