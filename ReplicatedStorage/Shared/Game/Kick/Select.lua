local Families = require(script.Parent:WaitForChild("Families"))
local Rules = require(script.Parent:WaitForChild("Rules"))

local v = {}

local function signedAngle(vector: Vector3, aimDir: Vector3) -- 4 equivalent calls inferred from this helper
	return (math.atan2(vector:Cross(aimDir).Y, (vector:Dot(aimDir))))
end

v.signedAngle = signedAngle

function v.across(data)
	local v2 = signedAngle(data.travel, data.aimDir) -- inferred equivalent call

	if data.foot == 2 then
		return -v2
	end

	return v2
end

function v.runKick(data): nil | string
	local run = Rules.Kick.Run

	if not data.atFeet or data.sideStepping or data.speed < run.MinSpeed then
		return nil
	end

	local v2 = math.abs(signedAngle(data.facing, data.aimDir)) -- inferred equivalent call
	local v3 = math.min(v2, (math.abs(signedAngle(data.travel, data.aimDir)))) -- inferred equivalent call

	if run.Back <= v3 then
		return "Backheel"
	end

	if run.Side <= v3 and v.across(data) > 0 then
		return "RunOutside"
	end

	if run.Side <= v3 and data.sprinting then
		return "RunInside"
	end

	return nil
end

function v.curl(data)
	local curve = data.curve or 0

	if math.abs(curve) < Rules.Curve.Pick then
		return nil, nil
	end

	local strongFoot = data.strongFoot or 2

	if (curve > 0) == (strongFoot == 2) then
		return "Finesse", strongFoot
	end

	local v2 = if data.sideStepping then data.facing else data.travel
	local v3 = signedAngle(v2, data.aimDir) -- inferred equivalent call

	if strongFoot == 2 then
		v3 = -v3
	end

	if v3 >= 0.3490658503988659 then
		return "Trivela", strongFoot
	end

	return "Finesse", 3 - strongFoot
end

function v.lob(value: number, p)
	local chip = Families.Chip
	local v2 = math.clamp(value, 0, 1)
	local v3 = chip.speed[1] + (Rules.Lob.TopSpeed - chip.speed[1]) * v2
	local v4 = v3 <= chip.speed[2] and "Chip" or "Lofted"
	local v5 = p or Families[v4]
	local v6 = v5.speed[2] - v5.speed[1]
	local v7 = not (v6 > 1e-6) and 1 or math.clamp((v3 - v5.speed[1]) / v6, 0, 1)
	local launch = Rules.Lob.Launch
	return v4, v7, launch[1] + (launch[2] - launch[1]) * v2
end

function v.pick(data, p: string?)
	local v2 = math.clamp(data.charge, 0, 1)
	local across = v.across(data)
	local v3 = Families

	local v4 = nil
	local curl, foot = v.curl(data)
	local v5

	if p and v3[p] and (data.intent ~= "Shoot" or p ~= "Lofted") then
		v5 = p
	elseif data.ballHeight > v3.Volley.ballHeight[1] and data.ballHeight < v3.Volley.ballHeight[2] then
		v5 = "Volley"
	elseif data.intent == "Lob" then
		v5 = v.lob(v2)
		v4 = if v5 == "Chip" then "CHIP" else "LOB"
	elseif data.intent == "Cross" or data.aimKind == "Loft" and data.intent ~= "Shoot" then
		v5 = "Lofted"

		if data.intent ~= "Cross" then
			v4 = "HIGH PASS"
		end
	elseif (data.intent == "Pass" or data.intent == "Lead" or data.intent == "Shoot") and v.runKick(data) then
		v5 = v.runKick(data)

		if data.intent == "Shoot" then
			if
				v5 == "RunOutside"
				and data.foot == (data.strongFoot or 2)
				and curl
				and (curl ~= "Finesse" or foot ~= data.foot)
			then
				v4 = v3.Trivela.label
			end
		elseif v5 == "Backheel" then
			v4 = v3.Backheel.label
		elseif data.intent == "Lead" then
			v4 = "THROUGH"
		else
			v4 = "PASS"
		end
	elseif (data.intent == "Pass" or data.intent == "Lead" or data.intent == "Shoot") and curl then
		if data.intent == "Shoot" then
			v5 = curl
		elseif data.intent == "Lead" then
			v5 = curl
			v4 = "THROUGH"
		else
			v5 = curl
			v4 = "PASS"
		end
	elseif data.intent == "Pass" or data.intent == "Lead" then
		v5 = v2 >= 0.75 and not data.sideStepping and math.abs(across) < 0.5235987755982988 and "Laced" or "SideFoot"

		if data.intent == "Lead" then
			v4 = "THROUGH"
		elseif v5 == "Laced" then
			v4 = "DRIVE"
		else
			v4 = "PASS"
		end
	elseif data.sprinting and Rules.Charge.MaxBand <= v2 and math.abs(across) < 0.6108652381980153 then
		v5 = "Power"
	else
		v5 = "Laced"
	end

	local family = v3[v5]
	local v6

	if p and (data.intent == "Pass" or data.intent == "Lead") then
		if data.intent == "Lead" then
			v6 = "THROUGH"
		elseif data.aimKind == "Loft" then
			v6 = "HIGH PASS"
		elseif v5 == "Laced" then
			v6 = "DRIVE"
		elseif v5 ~= "Backheel" then
			v6 = "PASS"
		else
			v6 = family.label
		end
	else
		v6 = p and data.intent == "Cross" and "CROSS"
			or p and data.intent == "Lob" and not family.header and (v5 == "Chip" and "CHIP" or "LOB")
			or v4
	end

	if v5 ~= curl then
		foot = nil
	end

	local v7 = 1

	if (foot or data.foot) ~= (data.strongFoot or 2) then
		v7 *= Rules.Miss.WeakFoot
	end

	local errorScale = v7 * (1 + Rules.Miss.Across * math.max(math.abs(across) - 0.5235987755982988, 0) / 1.0471975511965976) * (math.clamp((data.speed - 18) / 12, 0, 1) * 0.25 + 1)

	if data.sideStepping and v5 ~= "Finesse" and v5 ~= "SideFoot" then
		errorScale *= 1.3
	end

	local maxLaunch

	if (data.intent == "Pass" or data.intent == "Lead") and data.aimKind ~= "Loft" and not family.header then
		maxLaunch = Rules.PassLaunch.Max * v2 * v2
	end

	local straight

	if data.intent == "Pass" or data.intent == "Lead" or data.intent == "Cross" or data.intent == "Lob" then
		straight = not family.header
	else
		straight = false
	end

	local exact = data.intent == "Shoot" and not family.header
	return {
		family = family,
		label = v6 or family.label,
		errorScale = errorScale,
		maxLaunch = maxLaunch,
		straight = straight,
		exact = exact,
		foot = foot
	}
end

function v.freeKicks(p)
	local clone = table.clone(p)
	clone.ballHeight = 0
	local name = v.pick(clone).family.name

	if (p.intent == "Pass" or p.intent == "Lead") and p.aimKind ~= "Loft" then
		return { name, "VolleyPass", "PushPass", "VolleyPush" }
	end

	if p.intent == "Shoot" then
		return { name, "Volley", "SideVolley" }
	end

	return { name, "VolleyPass" }
end

return table.freeze(v)