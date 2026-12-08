local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Spring = require(Shared:WaitForChild("Spring"))
local IK = require(script.Parent:WaitForChild("IK"))
local Tuning = require(script.Parent:WaitForChild("Tuning"))

local v = { -1, 1 }

local Layers = {}
Layers.__index = Layers

function Layers.armTo(p, p2: number, cframe: CFrame, cframe2: CFrame, vector3: Vector3, vector3_2: Vector3)
	local arm = p.m.arms[p2]
	local v2 = cframe * arm.shoulderA0
	local cframe3, v3 = IK.solveLimb(arm.limb, v2, vector3, vector3_2)
	return cframe2:Inverse() * cframe3, cframe3:Inverse() * v3
end

function Layers.legTo(p, p2: number, cframe: CFrame, cframe2: CFrame, vector3: Vector3, cframe3: CFrame, vector3_2: Vector3)
	local leg = p.m.legs[p2]
	local v2 = cframe * leg.hipA0
	local cframe4, cframe5 = IK.solveLimb(leg.limb, v2, vector3, vector3_2)
	return cframe2:Inverse() * cframe4, cframe4:Inverse() * cframe5, cframe5:Inverse() * cframe3
end

local kinds = {}
Layers.kinds = kinds

function kinds.Shield(p, data, p2, p3)
	local side = p3.side
	local arm = p.m.arms[side]
	local v2 = v[side]
	local chestBone = data.chestBone
	local v3 = data.chestCF * arm.shoulderA0
	local upVector = chestBone.UpVector
	local rightVector = chestBone.RightVector
	local v4 = -chestBone.LookVector

	local vector3 = Vector3.new(v2 * 0.9, 0, 0.3)

	if p3.target then
		local v5 = chestBone:Inverse() * (p3.target - v3)
		vector3 = Vector3.new(v2 * math.max(v2 * v5.X, 0.6), 0, (math.clamp(v5.Z, -0.5, 1.3)))
	end

	local v5 = v3 + (chestBone * vector3).Unit * ((arm.limb.upperLength + arm.limb.lowerLength) * 0.8) - upVector * 0.5
	local v6 = -upVector * 0.8 + v4 * 0.3 + rightVector * (v2 * 0.3)
	local armTo, v7 = Layers.armTo(p, side, data.chestCF, chestBone, v5, v6)

	local q = data.q
	local side2 = arm.side
	q[side2 .. "Shoulder"] = (q[side2 .. "Shoulder"] or CFrame.identity):Lerp(armTo, p2)
	q[side2 .. "Elbow"] = (q[side2 .. "Elbow"] or CFrame.identity):Lerp(v7, p2)
	q[side2 .. "Wrist"] = (q[side2 .. "Wrist"] or CFrame.identity):Lerp(CFrame.identity, p2)
	q.Waist *= CFrame.Angles(0, v2 * 0.08 * p2, -v2 * 0.1 * p2)
end

function kinds.Call(p, data, p2, p3)
	local side = p3.side
	local arm = p.m.arms[side]
	local v2 = v[side]
	local chestBone = data.chestBone
	local v3 = data.chestCF * arm.shoulderA0
	local upVector = chestBone.UpVector
	local rightVector = chestBone.RightVector
	local lookVector = chestBone.LookVector
	local unit = (upVector + rightVector * (v2 * (math.sin(p.time * 4.2) * 0.05 + 0.24)) + lookVector * 0.1).Unit
	local v4 = (arm.limb.upperLength + arm.limb.lowerLength) * 0.95
	local v5 = rightVector * (v2 * 0.8) + lookVector * 0.3
	local armTo, v6 = Layers.armTo(p, side, data.chestCF, chestBone, v3 + unit * v4, v5)
	local q = data.q
	local side2 = arm.side
	q[side2 .. "Shoulder"] = (q[side2 .. "Shoulder"] or CFrame.identity):Lerp(armTo, p2)
	q[side2 .. "Elbow"] = (q[side2 .. "Elbow"] or CFrame.identity):Lerp(v6, p2)
	q[side2 .. "Wrist"] = (q[side2 .. "Wrist"] or CFrame.identity):Lerp(CFrame.Angles(-0.15, 0, 0), p2)
end

function kinds.Reach(p, data, p2, data2)
	local side = data2.side
	local arm = p.m.arms[side]
	local v2 = v[side]
	local chestBone = data.chestBone
	local upVector = chestBone.UpVector
	local pole = data2.pole or -chestBone.LookVector * 0.6 - upVector * 0.4 + chestBone.RightVector * (v2 * 0.5)
	local armTo, v3 = Layers.armTo(p, side, data.chestCF, chestBone, data2.target, pole)
	local q = data.q
	local side2 = arm.side
	q[side2 .. "Shoulder"] = (q[side2 .. "Shoulder"] or CFrame.identity):Lerp(armTo, p2)
	q[side2 .. "Elbow"] = (q[side2 .. "Elbow"] or CFrame.identity):Lerp(v3, p2)
end

function Layers.new(anim)
	return (setmetatable({ anim = anim, list = {} }, Layers))
end

function Layers.set(p, p2: string, value: number, params)
	local v2 = p.list[p2]

	if not v2 then
		if value <= 0 then
			return
		end

		v2 = {
			weight = Spring.new(0, Tuning.LayerSmooth),
			params = params or {}
		}
		p.list[p2] = v2
	end

	v2.weight.Target = math.clamp(value, 0, 1)

	if params then
		v2.params = params
	end
end

function Layers.apply(p, p2)
	local dt = p2.ctx.dt

	for k, item in p.list do
		local v2 = item.weight:Update(dt)

		if v2 < 0.001 then
			if item.weight.Target <= 0 then
				p.list[k] = nil
			end
		else
			local v3 = kinds[item.params.kind]

			if v3 then
				v3(p.anim, p2, math.min(v2, 1), item.params)
			end
		end
	end
end

return Layers