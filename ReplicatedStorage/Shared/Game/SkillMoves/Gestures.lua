local Gestures = {
	OUT = 0.55,
	IN = 0.3,
	SETTLE = 0.07,
	MAX_TIME = 0.66,
	HOLD_TIME = 0.28,
	HOLD_SPREAD = 0.6108652381980153,
	ROLL_SWEEP = 1.2217304763960306,
	ROLL_RIM = 0.45,
	FLICK_SPREAD = 0.8726646259971648,
	FLICK_TIME = 0.3,
	STILL = 2,
	KEY_WAIT = 0.18
}

local function wrap(p: number) -- 3 equivalent calls inferred from this helper
	return (p + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

local function dirOf(p: number, p2: number)
	local v = { "Right", "Up", "Left", "Down" }
	local v2 = math.round(p / 1.5707963267948966) % 4

	if math.abs(wrap(p - v2 * 3.141592653589793 / 2)) <= p2 then -- inferred equivalent call
		return v[v2 + 1]
	end

	return nil
end

local function newStroke(start: number, lastX: number, lastY: number)
	local v = math.atan2(lastY, lastX)
	local v2 = math.sqrt(lastX * lastX + lastY * lastY)
	return {
		start = start,
		finish = nil,
		angles = { v },
		sweep = 0,
		minAngle = v,
		maxAngle = v,
		sum = 1,
		sx = lastX / v2,
		sy = lastY / v2
	}
end

local function addToStroke(stroke, lastX: number, lastY: number)
	local v = math.sqrt(lastX * lastX + lastY * lastY)

	if v < Gestures.ROLL_RIM then
		return
	end

	local angle = stroke.angles[#stroke.angles]
	local v2 = angle + wrap(math.atan2(lastY, lastX) - angle) -- inferred equivalent call
	table.insert(stroke.angles, v2)
	stroke.minAngle = math.min(stroke.minAngle, v2)
	stroke.maxAngle = math.max(stroke.maxAngle, v2)
	stroke.sx += lastX / v
	stroke.sy += lastY / v
	stroke.sum += 1
end

local function readStroke(data)
	local angle = data.angles[1]
	local angle2 = data.angles[#data.angles]
	local v = data.maxAngle - data.minAngle

	if Gestures.ROLL_SWEEP <= v and math.abs(angle2 - angle) >= Gestures.ROLL_SWEEP * 0.8 then
		local v2 = math.cos(angle2) > 0.35 and "Right" or math.cos(angle2) < -0.35 and "Left" or nil

		if v2 then
			return "Roll", v2, math.sin((angle + angle2) / 2) >= 0 and "Top" or "Bottom"
		end

		return "", "", nil
	else
		local v2 = dirOf(math.atan2(data.sy, data.sx), Gestures.FLICK_SPREAD)
		local v3

		if data.finish == nil then
			v3 = false
		else
			v3 = data.finish - data.start > Gestures.FLICK_TIME
		end

		if v2 and v <= 1.3962634015954636 and not v3 then
			return "Flick", v2, nil
		end

		return "", "", nil
	end
end

local function match(strokes, downUp: boolean)
	local v = {}

	for _, item in strokes do
		local kind, dir, half = readStroke(item)

		if kind == "" then
			return nil, false
		end

		table.insert(v, { kind = kind, dir = dir, half = half })
	end

	local count = #v

	if count == 0 then
		return nil, false
	end

	local v2 = v[1]

	if v2.kind == "Roll" then
		return count == 1 and { kind = "Roll", dir = v2.dir, half = v2.half } or nil, false
	end

	if count == 1 then
		local v3 = v2.dir ~= "Up"
		return { kind = "Flick", dir = v2.dir }, v3
	end

	local v3 = v[2]

	if v3.kind ~= "Flick" then
		return nil, false
	end

	if count == 2 then
		if v2.dir == "Left" and v3.dir == "Right" then
			return { kind = "Elastico", dir = "Right" }, false
		end

		if v2.dir == "Right" and v3.dir == "Left" then
			return { kind = "Elastico", dir = "Left" }, false
		end

		if downUp then
			if v2.dir == "Down" and v3.dir == "Up" then
				return { kind = "Rainbow", dir = "Up" }, false
			end

			return nil, false
		elseif v2.dir == "Down" and v3.dir == "Down" then
			return nil, true
		else
			return nil, false
		end
	else
		local v4 = v[3]

		if count == 3 and v2.dir == "Down" and v3.dir == "Down" and v4.kind == "Flick" and v4.dir == "Up" then
			return { kind = "Rainbow", dir = "Up" }, false
		end

		return nil, false
	end
end

local function stickFeed(object, p: number, lastX: number, lastY: number)
	local v = math.sqrt(lastX * lastX + lastY * lastY)
	local strokes = object.strokes

	local lastT = object.lastT
	local v2 = not (lastT and lastT < p) and 0
		or math.sqrt((lastX - object.lastX) ^ 2 + (lastY - object.lastY) ^ 2) / (p - lastT)

	object.lastT = p
	object.lastX = lastX
	object.lastY = lastY

	if object.dead then
		if v < Gestures.IN then
			object.inSince = object.inSince or p

			if p - object.inSince >= Gestures.SETTLE then
				object:reset()
			end
		else
			object.inSince = nil
		end

		return nil
	elseif object.out and p - strokes[1].start > Gestures.MAX_TIME and not object.holdFired then
		object.dead = true
		object.inSince = nil
		return nil
	elseif object.out then
		local stroke = strokes[#strokes]

		if v <= Gestures.IN then
			object.out = false
			stroke.finish = p
			object.inSince = p
			local v3, v4 = match(strokes, object.downUp)

			if object.holdFired then
				object:reset()
				return nil
			end

			if v3 and not v4 then
				object:reset()
				return v3
			end

			if not (v3 or v4) then
				object.dead = true
			end

			return nil
		else
			local angle = stroke.angles[#stroke.angles]
			local v3 = math.atan2(lastY, lastX)

			if math.abs(wrap(v3 - angle)) > 2.6179938779914944 and Gestures.OUT <= v then -- inferred equivalent call
				stroke.finish = p
				local v4, v5 = match(strokes, object.downUp)

				if v4 or v5 then
					table.insert(strokes, newStroke(p, lastX, lastY))
					return nil
				end

				object.dead = true
				return nil
			else
				addToStroke(stroke, lastX, lastY)

				if object.holdFired or #strokes ~= 1 or not (p - stroke.start >= Gestures.HOLD_TIME) then
					return nil
				end

				local v4 = stroke.maxAngle - stroke.minAngle <= Gestures.HOLD_SPREAD * 2
				local dir = dirOf(v3, Gestures.HOLD_SPREAD)

				if v4 and (dir == "Right" or dir == "Left") and Gestures.OUT <= v then
					object.holdFired = true
					return { kind = "Hold", dir = dir }
				end

				return nil
			end
		end
	elseif Gestures.OUT <= v then
		object.out = true
		object.inSince = nil
		table.insert(strokes, newStroke(p, lastX, lastY))
		return nil
	else
		if
			object.downUp
			and object.inSince
			and Gestures.STILL < v2
			and #strokes == 1
			and p - strokes[1].start < Gestures.MAX_TIME
			and select(2, readStroke(strokes[1])) == "Down"
		then
			object.inSince = p
		end

		if #strokes > 0 and object.inSince and p - object.inSince >= Gestures.SETTLE then
			local v3 = match(strokes, object.downUp)
			object:reset()
			return v3
		end

		return nil
	end
end

local function stickReset(p)
	table.clear(p.strokes)
	p.out = false
	p.inSince = nil
	p.holdFired = false
	p.dead = false
end

function Gestures.stick(p)
	return {
		strokes = {},
		out = false,
		inSince = nil,
		holdFired = false,
		dead = false,
		downUp = p ~= nil and p.downUpRainbow == true,
		lastT = nil,
		lastX = 0,
		lastY = 0,
		feed = stickFeed,
		reset = stickReset
	}
end

local v = {
	R = { kind = "Flick", dir = "Right" },
	L = { kind = "Flick", dir = "Left" },
	M = { kind = "Flick", dir = "Down" },
	LM = { kind = "Elastico", dir = "Right" },
	RM = { kind = "Elastico", dir = "Left" },
	MM = { kind = "Rainbow", dir = "Up" },
	LMR = { kind = "Roll", dir = "Right", half = "Bottom" },
	RML = { kind = "Roll", dir = "Left", half = "Bottom" },
	MR = { kind = "Roll", dir = "Right", half = "Top" },
	ML = { kind = "Roll", dir = "Left", half = "Top" },
	RR = { kind = "Hold", dir = "Right" },
	LL = { kind = "Hold", dir = "Left" }
}

local set = {}

for k in v do
	for i = 1, #k - 1 do
		set[k:sub(1, i)] = true
	end
end

local function keyUpdate(state, last: number) -- 1 equivalent call inferred from this helper
	if state.keys == "" or not (last - state.last >= Gestures.KEY_WAIT) then
		return nil
	end

	local v2 = v[state.keys]
	state.keys = ""
	return v2
end

local function keyPress(state, last: number, keys: string)
	local v2 = keyUpdate(state, last) -- inferred equivalent call

	if v2 then
		state.keys = keys
		state.last = last
		return v2
	else
		local keys2 = state.keys .. keys

		if not (v[keys2] or set[keys2]) then
			local v3 = v[state.keys]
			state.keys = keys
			state.last = last

			if v3 then
				return v3
			end

			keys2 = keys
		end

		state.keys = keys2
		state.last = last

		if v[keys2] and not set[keys2] then
			state.keys = ""
			return v[keys2]
		end

		return nil
	end
end

local function keyReset(p)
	p.keys = ""
end

function Gestures.keys()
	return {
		keys = "",
		last = -1e999,
		press = keyPress,
		update = keyUpdate,
		reset = keyReset
	}
end

function Gestures.name(data)
	if not data then
		return "-"
	end

	if data.half then
		return `{data.kind} {data.half} {data.dir}`
	end

	return `{data.kind} {data.dir}`
end

return Gestures