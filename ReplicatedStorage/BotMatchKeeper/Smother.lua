local ReplicatedStorage = game:GetService("ReplicatedStorage")

local mannequinAnimation = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("MannequinAnimation")
local Body = require((mannequinAnimation:WaitForChild("Body")))
local Layers = require((mannequinAnimation:WaitForChild("Layers")))

local Services = require((script.Parent:WaitForChild("Services")))
local MannequinCharacters = Services.MannequinCharacters

local v = { -1, 1 }

local v2 = {}
local Smother = {}

function Smother.set(p, mode: string?, ball: Vector3?)
	if not mode then
		v2[p] = nil
		return
	end

	local v3 = v2[p]

	if not v3 then
		v2[p] = { mode = mode, ball = ball }

		return
	end

	v3.mode = mode
	v3.ball = ball
end

local function chestFrame(p)
	local chest = p.parts and p.parts.Chest

	if chest then
		return chest.CFrame, p.sk:boneOf("Chest", chest.CFrame)
	end

	return nil, nil
end

function Smother.holdPoint(p)
	local animator = MannequinCharacters.getAnimator(p)
	local v3 = animator and animator:getBody()

	if not v3 then
		return nil
	end

	local chest = v3.parts and v3.parts.Chest
	local cframe, chest2

	if chest then
		cframe = chest.CFrame
		chest2 = v3.sk:boneOf("Chest", chest.CFrame)
	end

	if cframe and chest2 then
		return cframe.Position + chest2:VectorToWorldSpace(Vector3.new(0, -0.5, -1.45))
	end

	return nil
end

local function pose(data, p, p2)
	local anim = data.anim
	local chest = data.parts and data.parts.Chest
	local cframe, chest2

	if chest then
		cframe = chest.CFrame
		chest2 = data.sk:boneOf("Chest", chest.CFrame)
	end

	if not (anim and cframe and chest2) then
		return p2
	end

	local clone = table.clone(p2)
	local v3

	if p.mode == "reach" and p.ball then
		v3 = p.ball
		clone.Waist = CFrame.Angles(-0.75, 0, 0)
	else
		v3 = cframe.Position + chest2:VectorToWorldSpace(Vector3.new(0, -0.5, -1.45))
	end

	local v4 = -chest2.UpVector

	for k, arm in anim.m.arms do
		local v5 = chest2.RightVector * v[k]
		local v6 = cframe * arm.shoulderA0
		local v7 = arm.limb.upperLength + arm.limb.lowerLength

		local v8 = v3 + v5 * (p.mode == "reach" and 0.6 or 0.756)
		local v9 = v8 - v6
		local magnitude = v9.Magnitude

		if v7 * 0.97 < magnitude then
			v8 = v6 + v9.Unit * v7 * 0.97
		end

		local armTo, v10 = Layers.armTo(anim, k, cframe, chest2, v8, v4 * 0.6 + v5 * 0.5)
		clone[arm.side .. "Shoulder"] = armTo
		clone[arm.side .. "Elbow"] = v10
		clone[arm.side .. "Wrist"] = CFrame.Angles(0.25, 0, 0)
	end

	return clone
end

local targets = Body._targets

if not Body.aiKeeperSmother then
	Body.aiKeeperSmother = true
	function Body._targets(p, p2)
		local v3 = v2[p.model]

		if v3 then
			p2 = pose(p, v3, p2)
		end

		return targets(p, p2)
	end
end

return Smother