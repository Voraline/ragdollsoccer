local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local AIGoalie = require((Game:WaitForChild("AIGoalie")))
local Kick = require((Game:WaitForChild("Kick")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local mannequinAnimation = Game:WaitForChild("MannequinAnimation")
local Layers = require((mannequinAnimation:WaitForChild("Layers")))
local KickLegs = require((mannequinAnimation:WaitForChild("KickLegs")))
local Skeleton = require((mannequinAnimation:WaitForChild("Skeleton")))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local BallView = require((script.Parent:WaitForChild("BallView")))

local vector3 = Vector3.new(-AIGoalie.SHOULDER.X, AIGoalie.SHOULDER.Y, AIGoalie.SHOULDER.Z)

local v = (Vector3.new(-0.15, 0.45, -0.8)).Unit * 2.4

local v2 = {}

local function now() -- 1 equivalent call inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3_2: Vector3) -- 3 equivalent calls inferred from this helper
	return (Vector3.new(vector3_2.X, 0, vector3_2.Z))
end

local function smooth(value: number) -- 8 equivalent calls inferred from this helper
	local v3 = math.clamp(value, 0, 1)
	return v3 * v3 * (3 - v3 * 2)
end

local function handsKind(p, state, _: number, params, flag: boolean?)
	local w = params.w

	if not w or w < 0.001 then
		return
	end

	local body = params.body

	if not flag and body and (math.abs(body[1]) > 0.001 or math.abs(body[2]) > 0.001) then
		local q = state.q
		local v3 = body[1] * w
		local v4 = body[2] * w
		q.Waist = CFrame.Angles(0, v3, 0) * CFrame.Angles(-v4, 0, 0) * q.Waist
		q.Neck = CFrame.Angles(v4 * 0.7, 0, 0) * q.Neck

		local waist = p.m.waist
		state.chestBone = state.pelvisBone * q.Waist
		state.chestCF = state.pelvisCF * waist.a0 * Skeleton.toTransform(waist, q.Waist) * waist.a1inv
	end

	local q = state.q

	for i = 1, 2 do
		local v3 = params[i]

		if not (v3 and v3.w > 0.001) then
			continue
		end

		local v4 = math.min(w * v3.w, 1)
		Layers.kinds.Reach(p, state, v4, v3)

		if not (v3.palm and v3.hw and v3.hw > 0.001) then
			continue
		end

		local fingers = v3.fingers
		local palm = v3.palm
		local side = p.m.arms[i].side
		local cframe = state.chestBone * q[side .. "Shoulder"] * q[side .. "Elbow"]
		local cframe2 = CFrame.fromMatrix(Vector3.new(0, 0, 0), -palm, -fingers, -fingers:Cross(palm))
		q[side .. "Wrist"] = (q[side .. "Wrist"] or CFrame.identity):Lerp(cframe:Inverse() * cframe2, v4 * v3.hw)
	end

	local legs = params.legs

	if legs and not flag and legs.w > 0.001 then
		local v3 = math.min(w * legs.w, 1)

		for i = 1, 2 do
			local leg = legs[i]
			local side = p.m.legs[i].side
			local legTo, v4, v5 = Layers.legTo(p, i, state.pelvisCF, state.pelvisBone, leg.ankle, leg.foot, leg.pole)
			q[side .. "Hip"] = (q[side .. "Hip"] or CFrame.identity):Lerp(legTo, v3)
			q[side .. "Knee"] = (q[side .. "Knee"] or CFrame.identity):Lerp(v4, v3)
			q[side .. "Ankle"] = (q[side .. "Ankle"] or CFrame.identity):Lerp(v5, v3)
		end
	end
end

local function grip(side: number, position: Vector3, cframe: CFrame, p: number)
	local v3 = cframe.RightVector * (side == 1 and -1 or 1)
	local v4 = -cframe.LookVector
	local upVector = cframe.UpVector
	return {
		side = side,
		w = p,
		target = position + v3 * (World.params().radius + 0.12) + v4 * 0.35 - upVector * 0.1,
		pole = -upVector * 0.7 + v3 * 0.6 + v4 * 0.2
	}
end

local function drive(model, state, p: number, p2: number)
	local animator = MannequinClient.getAnimator(model)
	local root = model:FindFirstChild("Root")

	if not (animator and root and root:IsA("BasePart")) then
		return
	end

	local attribute = model:GetAttribute(AIGoalie.ATTR_ACT)
	local attribute2 = model:GetAttribute(AIGoalie.ATTR_AT)
	local dribbleId = model:GetAttribute("DribbleId")

	local punchLate = model == Players.LocalPlayer.Character and 0
		or type(dribbleId) ~= "number" and 0
		or BallView.lateFor(dribbleId)
	local visualOffset = animator.visualOffset or Vector3.new(0, 0, 0)
	local cframe = root.CFrame + visualOffset
	local position = BallView.getPosition()
	local v3 = model:GetAttribute("BodyState") == "Animated"
	local v4 = (type(attribute2) ~= "number" or not (position and v3)) and "" or attribute

	local v5 = p - punchLate - (type(attribute2) ~= "number" and 0 or attribute2)
	local radius = World.params().radius
	local v6 = false
	local v7 = 0.12
	local v8 = nil
	local v9 = nil

	if v4 == "hold" then
		v8 = grip(1, position, cframe, 1)
		v9 = grip(2, position, cframe, 1)
		v6 = true
	elseif v4 == "throw" or v4 == "roll" then
		local v10

		if v4 == "roll" then
			v10 = AIGoalie.ROLL
		else
			v10 = AIGoalie.THROW
		end

		local attribute3 = model:GetAttribute(AIGoalie.ATTR_DIR)
		local attribute4 = model:GetAttribute(AIGoalie.ATTR_RATE)
		local v11 = v5 * ((type(attribute4) ~= "number" or not (attribute4 > 0)) and 1 or attribute4)

		local release = v10.release
		local length = AIGoalie.length(v10)
		v6 = v11 < length

		if typeof(attribute3) == "Vector3" and attribute3.Magnitude > 0.5 then
			cframe = CFrame.lookAt(cframe.Position, cframe.Position + flat(attribute3)) -- inferred equivalent call
		end

		local hand, v12, vector, v13, v14, v15, v16, v17 = AIGoalie.hand(v10, v11)
		state.body = { v15, v16, v17 }
		local v18 = cframe * AIGoalie.chest(v15, v16, v17)
		local hw = smooth((v11 - 0.04) / 0.16) -- inferred equivalent call

		local v19 = grip(1, position, cframe, 1)
		local v20 = v18 * vector3
		local v21 = v20 + cframe:VectorToWorldSpace(v4 == "roll" and Vector3.new(0.3, -2.3, -1.1) or v)
		local target = v19.target:Lerp(v21, hw)

		if release < v11 then
			target = v21:Lerp(
				v20 + cframe:VectorToWorldSpace(Vector3.new(-0.25, -2.75, 0.2)),
				smooth((v11 - release) / (length - release)) -- inferred equivalent call
			)
		end

		v8 = { side = 1, w = 1, target = target, pole = v19.pole }

		local vectorToWorldSpace = cframe:VectorToWorldSpace(v13)
		local vectorToWorldSpace2 = cframe:VectorToWorldSpace(v14)
		local v22

		if v11 < release then
			v22 = position - vectorToWorldSpace * AIGoalie.HAND - vectorToWorldSpace2 * (AIGoalie.PALM + radius)
		else
			v22 = cframe * (hand + v12)
		end

		local v23 = not (v12.Magnitude > 0.001) and -Vector3.new(0, 1, 0) or v12.Unit
		local v24 = vector - v23 * vector:Dot(v23)
		local v25

		if v24.Magnitude > 0.05 then
			v25 = cframe:VectorToWorldSpace(v24.Unit)
		else
			v25 = -vectorToWorldSpace2
		end

		local v26 = grip(2, position, cframe, 1)
		v9 = {
			side = 2,
			w = 1,
			target = v26.target:Lerp(v22, hw),
			pole = v26.pole:Lerp(v25, hw),
			fingers = vectorToWorldSpace,
			palm = vectorToWorldSpace2,
			hw = hw
		}

		local unit = flat(cframe.LookVector).Unit -- inferred equivalent call

		if state.moveAt ~= attribute2 then
			state.moveAt = attribute2
			local v27 = cframe.Position - unit * AIGoalie.travel(v10, v11)
			local vector3_2 = Vector3.new(v27.X, World.get().groundY - radius, v27.Z)
			state.feet = CFrame.lookAt(vector3_2, vector3_2 + unit)
		end

		local feet = state.feet
		local legs, v27, v28, v29 = AIGoalie.legs(v10, v11)
		local v30 = v10.legs[#v10.legs][1]
		local function foot(p3: number, vector3_2: Vector3, p4: number)
			return {
				ankle = feet * Vector3.new(vector3_2.X, animator.m.legs[p3].ankleH + vector3_2.Y, vector3_2.Z),
				foot = feet.Rotation * CFrame.Angles(p4, 0, 0),
				pole = feet.LookVector - Vector3.new(0, 0.3, 0)
			}
		end

		state.legs = {
			foot(1, legs, v27),
			foot(2, v28, v29),
			w = smooth(v11 / 0.1) * (1 - smooth((v11 - v30) / (length - v30))) -- inferred equivalent call
		}
		animator.aiKeeperDip = v17 * (1 - smooth((v11 - (length - 0.12)) / 0.12)) -- inferred equivalent call
	elseif v4 == "punt" then
		local attribute3 = model:GetAttribute(AIGoalie.ATTR_BALL)
		local attribute4 = model:GetAttribute(AIGoalie.ATTR_DIR)

		if typeof(attribute3) == "Vector3" and typeof(attribute4) == "Vector3" and attribute4.Magnitude > 0.5 then
			local gravity = World.params().gravity
			v6 = v5 < -math.sqrt(math.max(root.Position.Y + AIGoalie.PUNT_OUT_UP - attribute3.Y, 0.2) * 2 / gravity)

			if v6 then
				v8 = grip(1, position, cframe, 1)
				v9 = grip(2, position, cframe, 1)
			end

			local v10 = attribute2 + punchLate

			if p < v10 then
				local v11 = World.get()
				local volley = Kick.Families.Volley
				local unit = flat(attribute4).Unit -- inferred equivalent call
				local ball = attribute3 + visualOffset
				local _, plant, plantYaw = Kick.Plan.spots(
					ball,
					unit,
					AIGoalie.PUNT_LEG,
					volley,
					v11.groundY - radius,
					AIGoalie.PUNT_H
				)
				local v12 = state.kickId

				if not v12 or state.strike ~= attribute2 then
					v12 = math.floor(attribute2 * 100) % 1048576 + 1073741824
					state.kickId = v12
					state.strike = attribute2
				end

				animator.kick = {
					id = v12,
					leg = AIGoalie.PUNT_LEG,
					at = v10 - p,
					ball = ball,
					dir = unit,
					family = volley,
					power = 1,
					plant = plant,
					plantYaw = plantYaw,
					plantAt = Kick.Plan.plantLead(volley, 0)
				}
			elseif state.kickId and animator.kick and animator.kick.id == state.kickId then
				animator.kick = nil
			end
		end
	end

	if v4 == "punch" then
		local attribute3 = model:GetAttribute(AIGoalie.ATTR_BALL)
		local attribute4 = model:GetAttribute(AIGoalie.ATTR_DIR)

		if typeof(attribute3) == "Vector3" and typeof(attribute4) == "Vector3" and attribute4.Magnitude > 0.5 then
			if type(dribbleId) == "number" and p < attribute2 + punchLate and BallView.expectStrike then
				BallView.expectStrike(dribbleId, attribute2, 0)
				state.expectAt = attribute2
			end

			local punchBall = state.punchBall

			if not state.punchLate then
				state.punchLate = punchLate
				punchBall = nil
			end

			state.punchBall = position

			if punchBall and p2 > 0.0001 then
				local vector = (position - punchBall) / p2
				local v10 = attribute3 - position
				local magnitude = v10.Magnitude
				local magnitude2 = vector.Magnitude

				if magnitude > 1 and magnitude2 > 5 then
					local dot = vector:Dot(v10)

					if 0.8 * magnitude2 * magnitude < dot then
						local v11 = p + magnitude / magnitude2 - attribute2
						state.punchLate += (math.clamp(v11, 0, 0.5) - state.punchLate) * 0.5
					end
				end
			end

			local v10 = p - attribute2 - state.punchLate
			v6 = v10 < AIGoalie.PUNCH_END - 0.12

			if v10 < 0 then
				v7 = math.clamp(-v10, 1 / 60, 0.12)
			end

			local v11 = cframe * AIGoalie.PUNCH_FROM
			local v12 = attribute3 - v11
			local vector

			if v12.Magnitude > 0.001 then
				vector = v12.Unit
			else
				vector = cframe.LookVector
			end

			local cross = vector:Cross(Vector3.new(0, 1, 0))
			local vector2

			if cross.Magnitude > 0.001 then
				vector2 = cross.Unit
			else
				vector2 = cframe.RightVector
			end

			local cross2 = vector2:Cross(vector)

			local v13 = cframe * Vector3.new(0, 1.2, -0.95)
			local v14 = attribute3 - vector * (radius + 0.55)
			local v15 = v14 + attribute4.Unit * 0.7
			local v16

			if v10 < -0.12 then
				v16 = 0
			elseif v10 < 0 then
				v16 = (v10 + 0.12) / 0.12
				v13 = v13:Lerp(v14, v16 * v16)
			elseif v10 < 0.1 then
				v13 = v14:Lerp(v15, smooth(v10 / 0.1)) -- inferred equivalent call
				v16 = 1
			else
				local v17 = smooth((v10 - 0.1) / (AIGoalie.PUNCH_END - 0.1)) -- inferred equivalent call
				v13 = v15:Lerp(cframe * Vector3.new(0, -0.4, -1.15), v17)
				v16 = 1 - v17
			end

			local function fist(side: number)
				local v17 = vector2 * (side == 1 and -1 or 1)

				local vector4 = -v17 * 0.85 - cross2 * 0.5
				local unit = (vector4 - vector * vector4:Dot(vector)).Unit
				return {
					side = side,
					w = 1,
					target = v13 + v17 * 0.27,
					pole = (-cross2 * 0.8 + v17 * 0.6):Lerp(-cross2 * 0.4 + v17 * 0.4, v16),
					fingers = vector,
					palm = unit,
					hw = 1
				}
			end

			v8 = fist(1)
			v9 = fist(2)
			state.body = {
				0,
				(math.clamp(-(attribute3.Y - v11.Y) * 0.12, -0.15, 0.25) + 0.12) * (v16 * 0.65 + 0.35),
				0
			}
		end
	end

	if v4 ~= "punt" and state.kickId and animator.kick and animator.kick.id == state.kickId then
		animator.kick = nil
	end

	if v4 ~= "punt" or not (p < (state.strike or 0) + punchLate) then
		state.kickId = nil
	end

	if v4 ~= "punch" then
		if
			state.expectAt
			and type(dribbleId) == "number"
			and p < state.expectAt + punchLate
			and BallView.unexpectStrike
		then
			BallView.unexpectStrike(dribbleId)
		end

		state.expectAt = nil
		state.punchLate = nil
		state.punchBall = nil
	end

	if v4 ~= "throw" and v4 ~= "roll" then
		if v4 ~= "punch" then
			state.body = nil
		end

		state.legs = nil
		state.moveAt = nil
		animator.aiKeeperDip = nil
	end

	state.left = v8 or state.left
	state.right = v9 or state.right
	local w = state.w
	local v10

	if v6 then
		v10 = p2 / v7
	else
		v10 = -p2 / 0.12
	end

	state.w = math.clamp(w + v10, 0, 1)

	if state.w <= 0 then
		animator:setLayer("AIKeeperHands", 0)
		return
	end

	animator:setLayer("AIKeeperHands", 1, {
		kind = "AIKeeperHands",
		w = smooth(state.w), -- inferred equivalent call
		body = state.body,
		legs = state.legs,
		state.left,
		state.right
	})
end

return {
	OnStart = function()
		Layers.kinds.AIKeeperHands = handsKind

		local height = KickLegs.height
		function KickLegs.height(p)
			return height(p) - (p.aiKeeperDip or 0)
		end

		local kick = Layers.kinds.Kick

		if kick then
			function Layers.kinds.Kick(p, p2, p3: number, p4)
				kick(p, p2, p3, p4)
				local aiKeeperHands = p.layers and p.layers.list.AIKeeperHands

				if aiKeeperHands then
					handsKind(p, p2, p3, aiKeeperHands.params, true)
				end
			end
		end

		RunService:BindToRenderStep("AIGoalieHands", Enum.RenderPriority.Input.Value + 3, function(p: number)
			local v3 = now() -- inferred equivalent call

			for k, _ in v2 do
				if not k.Parent then
					v2[k] = nil
				end
			end

			for _, model in CollectionService:GetTagged("MannequinCharacter") do
				if not (model:IsA("Model") and (model:GetAttribute("AIGoalie") or model:GetAttribute(AIGoalie.ATTR_ACT) ~= nil)) then
					continue
				end

				local v4 = v2[model]

				if not v4 then
					v4 = { w = 0 }
					v2[model] = v4
				end

				drive(model, v4, v3, p)
			end
		end)
	end
}