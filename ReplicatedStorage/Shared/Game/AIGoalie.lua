local AIGoalie = {}
AIGoalie.ATTR_ACT = "AIKeeperAct"
AIGoalie.ATTR_AT = "AIKeeperActAt"
AIGoalie.ATTR_DIR = "AIKeeperActDir"
AIGoalie.ATTR_BALL = "AIKeeperActBall"
AIGoalie.ATTR_RATE = "AIKeeperActRate"
AIGoalie.HOLD = Vector3.new(0, 1.35, -1.5)
AIGoalie.GATHER = 0.25
AIGoalie.WAIST = Vector3.new(0, 0.31, 0)
AIGoalie.SHOULDER = Vector3.new(0.7, 1.6, 0)
AIGoalie.UPPER = 1.534
AIGoalie.FOREARM = 1.344
AIGoalie.HAND = 0.3
AIGoalie.PALM = 0.19
AIGoalie.ROLL = {
	release = 0.66,
	step = { 0.05, 0.35, 6 },
	keys = {
		{
			0,
			0,
			0,
			0,
			0.11,
			0.39,
			0,
			2.13,
			-1.08,
			-0.38
		},
		{
			0.2,
			-0.15,
			0.3,
			0.7,
			-0.35,
			0.25,
			0,
			1.25,
			0,
			0.35
		},
		{
			0.42,
			-0.45,
			0.55,
			1.4,
			-1.2,
			0.4,
			0,
			0.8,
			0,
			1.1
		},
		{
			0.58,
			-0.2,
			0.8,
			1.9,
			-0.25,
			0.25,
			0,
			0.45,
			0,
			0.45
		},
		{
			0.66,
			0.05,
			0.85,
			2,
			0.2,
			0.15,
			0,
			0.25,
			0,
			-0.3
		},
		{
			0.92,
			0.15,
			0.65,
			1.6,
			1.15,
			0.05,
			0,
			0.2,
			0,
			0.1
		},
		{
			1.25,
			0.05,
			0.25,
			0.4,
			0.3,
			0.12,
			0,
			0.3,
			-0.8,
			0
		},
		{
			1.45,
			0,
			0,
			0,
			0,
			0.12,
			0,
			0.15,
			-1.4,
			0
		}
	},
	legs = {
		{ 0, Vector3.new(-0.48, 0, 0), 0, Vector3.new(0.48, 0, 0), 0 },
		{ 0.05, Vector3.new(-0.48, 0, 0), 0, Vector3.new(0.48, 0, 0), 0 },
		{ 0.2, Vector3.new(-0.5, 0.45, -1.5), 0.15, Vector3.new(0.5, 0, 0.1), 0 },
		{ 0.36, Vector3.new(-0.5, 0, -2.8), 0, Vector3.new(0.5, 0.2, 0.12), -0.3 },
		{ 0.58, Vector3.new(-0.5, 0, -2.8), 0, Vector3.new(0.5, 0.52, 0.15), -0.9 },
		{ 0.95, Vector3.new(-0.5, 0, -2.8), 0, Vector3.new(0.5, 0.52, 0.15), -0.9 },
		{ 1.12, Vector3.new(-0.5, 0, -2.8), 0, Vector3.new(0.5, 0.5, -1), -0.2 },
		{ 1.3, Vector3.new(-0.5, 0, -2.8), 0, Vector3.new(0.5, 0, -2.1), 0 }
	}
}

AIGoalie.THROW = {
	release = 0.54,
	step = { 0.05, 0.4, 8 },
	keys = {
		{
			0,
			0,
			0,
			0,
			0.11,
			0.39,
			0,
			2.13,
			-1.08,
			-0.38
		},
		{
			0.22,
			-0.3,
			-0.05,
			0.2,
			-0.9,
			0.9,
			0.6,
			1.4,
			-0.4,
			-0.3
		},
		{
			0.42,
			-0.65,
			-0.15,
			0.4,
			-1.5,
			0.45,
			0,
			0.3,
			3,
			-0.4
		},
		{
			0.49,
			-0.15,
			0.2,
			0.35,
			-3.98,
			0.35,
			0,
			1.7,
			1.6,
			-0.5
		},
		{
			0.54,
			0.25,
			0.45,
			0.3,
			-3.88,
			0.15,
			0,
			0.35,
			1.6,
			0
		},
		{
			0.8,
			0.45,
			0.65,
			0.35,
			-5.58,
			-0.35,
			0,
			0.3,
			1.6,
			0.3
		},
		{
			1.15,
			0,
			0,
			0,
			-6.28,
			0.12,
			0,
			0.15,
			-1.4,
			0
		}
	},
	legs = {
		{ 0, Vector3.new(-0.48, 0, 0), 0, Vector3.new(0.48, 0, 0), 0 },
		{ 0.05, Vector3.new(-0.48, 0, 0), 0, Vector3.new(0.48, 0, 0), 0 },
		{ 0.25, Vector3.new(-0.5, 0.4, -1.8), 0.15, Vector3.new(0.5, 0, 0.1), 0 },
		{ 0.42, Vector3.new(-0.55, 0, -3.3), 0, Vector3.new(0.5, 0, 0.1), 0 },
		{ 0.6, Vector3.new(-0.55, 0, -3.3), 0, Vector3.new(0.5, 0.46, -0.1), -0.7 },
		{ 0.8, Vector3.new(-0.55, 0, -3.3), 0, Vector3.new(0.5, 0.5, -1.5), -0.2 },
		{ 0.98, Vector3.new(-0.55, 0, -3.3), 0, Vector3.new(0.5, 0, -2.6), 0 }
	}
}

local function smooth(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v * v * (3 - v * 2)
end

function AIGoalie.arm(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local vector3 = Vector3.new(0, -math.cos(p), -math.sin(p))
	local vector3_2 = Vector3.new(0, math.sin(p), -math.cos(p))
	local cframe = CFrame.Angles(0, 0, p2)
	local v = cframe * vector3
	local v2 = cframe * vector3_2
	local v3 = CFrame.fromAxisAngle(v, p3) * v2
	local v4 = v * math.cos(p4) + v3 * math.sin(p4)
	local v5 = -v * math.sin(p4) + v3 * math.cos(p4)
	local v6 = CFrame.fromAxisAngle(v4, p5) * v5
	local v7 = v4 * math.cos(p6) + v6 * math.sin(p6)
	local v8 = -v4 * math.sin(p6) + v6 * math.cos(p6)
	return v * AIGoalie.UPPER + v4 * AIGoalie.FOREARM, v * AIGoalie.UPPER, v7, v8
end

local function between(p, list, p2: number)
	if p2 <= list[1][1] then
		return list[1], list[1], 0
	end

	for i = 2, #list do
		local item = list[i - 1]
		local item2 = list[i]

		if p2 <= item2[1] then
			local v = (p2 - item[1]) / (item2[1] - item[1])
			local v2

			if list == p.keys and item2[1] <= p.release + 1e-6 and list[i + 1] ~= nil then
				v2 = item2[1] >= p.release - 0.1
			else
				v2 = false
			end

			if v2 then
				return item, item2, v
			end

			return item, item2, smooth(v) -- inferred equivalent call
		end
	end

	return list[#list], list[#list], 0
end

function AIGoalie.pose(p, p2: number)
	local v, v2, v3 = between(p, p.keys, p2)
	local result = table.create(6)

	for i = 5, 10 do
		result[i - 4] = v[i] + (v2[i] - v[i]) * v3
	end

	return v[2] + (v2[2] - v[2]) * v3, v[3] + (v2[3] - v[3]) * v3, v[4] + (v2[4] - v[4]) * v3, result
end

function AIGoalie.chest(p: number, p2: number, p3: number)
	local waist = AIGoalie.WAIST
	return CFrame.new(waist.X, waist.Y - p3, waist.Z) * CFrame.Angles(0, p, 0) * CFrame.Angles(-p2, 0, 0) * CFrame.new(-waist)
end

function AIGoalie.hand(p, p2: number)
	local pose, v, v2, v3 = AIGoalie.pose(p, p2)
	local arm, v4, v5, v6 = AIGoalie.arm(table.unpack(v3))
	return AIGoalie.chest(pose, v, v2) * AIGoalie.SHOULDER, arm, v4, v5, v6, pose, v, v2
end

function AIGoalie.ballAt(p, p2: number, p3: number)
	local hand, v, _, v2, v3 = AIGoalie.hand(p, p2)
	return hand + v + v2 * AIGoalie.HAND + v3 * (AIGoalie.PALM + p3)
end

function AIGoalie.legs(p, p2: number)
	local v, v2, v3 = between(p, p.legs, p2)
	return v[2]:Lerp(v2[2], v3), v[3] + (v2[3] - v[3]) * v3, v[4]:Lerp(v2[4], v3), v[5] + (v2[5] - v[5]) * v3
end

function AIGoalie.travel(p, value: number)
	local step = p.step
	return (math.clamp(value, step[1], step[2]) - step[1]) * step[3]
end

function AIGoalie.length(p)
	return p.keys[#p.keys][1]
end

AIGoalie.PUNT_EXTEND = 0.4
AIGoalie.PUNT_OUT_UP = 0.15
AIGoalie.PUNT_DROP_PUSH = 5
AIGoalie.PUNT_H = 1.6
AIGoalie.PUNT_LEG = 2

function AIGoalie.punt(cframe: CFrame, p: number, p2: number, p3: number, p4: number)
	local unit = Vector3.new(cframe.LookVector.X, 0, cframe.LookVector.Z).Unit
	local cross = unit:Cross(Vector3.new(0, 1, 0))
	local position = cframe.Position
	local v = Vector3.new(position.X, p + AIGoalie.PUNT_H, position.Z) + unit * p3 + cross * p4
	local v2 = position.Y + AIGoalie.PUNT_OUT_UP
	local v3 = math.sqrt(math.max(v2 - v.Y, 0.2) * 2 / p2)
	return v, Vector3.new(v.X, v2, v.Z) - unit * (AIGoalie.PUNT_DROP_PUSH * v3), v3, unit * AIGoalie.PUNT_DROP_PUSH
end

AIGoalie.PUNCH_FROM = Vector3.new(0, 1.6, 0)
AIGoalie.PUNCH_END = 0.45

return AIGoalie