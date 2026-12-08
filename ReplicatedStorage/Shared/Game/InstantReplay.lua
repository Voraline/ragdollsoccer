local InstantReplay = {
	REMOTE = "InstantReplay",
	DELAY = 5.3,
	CELEBRATE = 1,
	BACK = 6,
	PASS_LEAD = 1.5,
	STRIKE_LEAD = 1,
	BACK_MAX = 12,
	AFTER = 1.1,
	SLOW = 0.4,
	SLOW_MAX = 5,
	SLOW_BEFORE = 0.1,
	RAMP_IN = 0.22,
	RAMP_OUT = 0.16,
	NO_STRIKE = 0.9,
	TRANSITION = 0.35,
	KICKOFF_GAP = 1,
	MAX_LENGTH = 10,
	MIN_LEAD = 1,
	SKIP_SHARE = 0.75,
	SKIP_MIN = 1,
	SKIP_GAP = 0.9,
	DIPS = 0.7,
	STRIKES = { kick = true, pass = true }
}

function InstantReplay.votesNeeded(p: number)
	return (math.max(InstantReplay.SKIP_MIN, (math.ceil(p * InstantReplay.SKIP_SHARE - 1e-6))))
end

local function smooth(value: number) -- 2 equivalent calls inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v * v * (3 - v * 2)
end

local function realBetween(total: number, p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local total2 = 0

	while total < p do
		local v = math.min(1 / 240, p - total)
		total2 += v / InstantReplay.rateAt(total + v / 2, p2, p3, p4, p5, p6)
		total += v
	end

	return total2
end

function InstantReplay.window(data)
	local goal = data.goal
	local strike = data.strike
	local v = goal - InstantReplay.BACK

	if data.pass then
		v = math.min(v, data.pass - InstantReplay.PASS_LEAD)
	end

	if strike then
		v = math.min(v, strike - InstantReplay.STRIKE_LEAD)
	end

	local v2 = math.max(v, goal - InstantReplay.BACK_MAX)
	local v3 = goal + InstantReplay.AFTER
	local v4

	if strike then
		v4 = strike - InstantReplay.SLOW_BEFORE
	else
		v4 = goal - InstantReplay.NO_STRIKE
	end

	local v5 = math.max(v4, v2 + InstantReplay.RAMP_IN)
	local v6 = v5 - InstantReplay.RAMP_IN

	local v7 = math.max(goal - InstantReplay.RAMP_OUT, v5)
	local v8 = InstantReplay.SLOW
	local v9 = v7 - v5 + 0.5 * (InstantReplay.RAMP_IN + (goal - v7))

	local v10 = math.max(
		math.min(InstantReplay.SLOW_MAX, InstantReplay.MAX_LENGTH - InstantReplay.MIN_LEAD - InstantReplay.AFTER - 1),
		1
	)

	if v10 < v9 / v8 then
		v8 = v9 / v10
	end

	local v11 = math.min(v8, 1)

	local v12 = v6 - v2 + realBetween(v6, v3, v6, v5, v7, goal, v11) - InstantReplay.MAX_LENGTH

	if v12 > 0 then
		v2 = math.max(v2, (math.min(v2 + v12, v6 - InstantReplay.MIN_LEAD)))
	end

	return v2, v3, v6, v5, v7, goal, v11
end

function InstantReplay.rateAt(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local v

	if p <= p2 or p5 <= p then
		v = 0
	elseif p < p3 then
		v = smooth((p - p2) / (p3 - p2)) -- inferred equivalent call
	elseif p <= p4 then
		v = 1
	else
		v = 1 - smooth((p - p4) / math.max(p5 - p4, 0.001)) -- inferred equivalent call
	end

	return 1 - (1 - p6) * v
end

function InstantReplay.length(p)
	local window, v, v2, v3, v4, v5, v6 = InstantReplay.window(p)
	return realBetween(window, v, v2, v3, v4, v5, v6)
end

function InstantReplay.endsAt(p)
	return p.start + 2 * InstantReplay.TRANSITION + InstantReplay.DIPS + InstantReplay.length(p)
end

return InstantReplay