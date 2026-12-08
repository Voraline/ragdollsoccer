local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local KeeperHands = require((Game:WaitForChild("KeeperHands")))
local KeeperRules = require((Game:WaitForChild("KeeperRules")))
local AIGoalie = require((Game:WaitForChild("AIGoalie")))
local World = require((Game:WaitForChild("BallSim"):WaitForChild("World")))
local Contacts = require((Game:WaitForChild("Dribble"):WaitForChild("Contacts")))
local MannequinAnimation = Game:WaitForChild("MannequinAnimation")
local Body = require((MannequinAnimation:WaitForChild("Body")))
local Layers = require((MannequinAnimation:WaitForChild("Layers")))
local Net = require(Shared:WaitForChild("Net"))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local BallView = require((script.Parent:WaitForChild("BallView")))
local DribbleClient = require((script.Parent:WaitForChild("DribbleClient")))
local KickClient = require((script.Parent:WaitForChild("KickClient")))
local GoalLine = require((script.Parent:WaitForChild("GoalLine")))
local Kick = require((Game:WaitForChild("Kick")))

local v = nil
local function keeperPreview() -- 2 equivalent calls inferred from this helper
	if v ~= nil then
		return v or nil
	end

	local keeperPreview2 = Game:FindFirstChild("KeeperPreview")
	local v2

	if keeperPreview2 and keeperPreview2:IsA("ModuleScript") then
		v2 = require(keeperPreview2)
	else
		v2 = false
	end

	v = v2

	return v or nil
end

local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))

local LocalPlayer = Players.LocalPlayer

local v2 = { -1, 1 }

local ButtonY = Enum.KeyCode.ButtonY

local v3 = nil

local v4 = nil
local v5 = -1e999

local v6 = nil

local flag = false
local v7 = 0
local v8 = false
local v9 = -1e999

local object = setmetatable({}, { __mode = "k" })

local v10 = nil
local v11 = -1e999

local kind = nil
local v12 = nil

local v13 = nil
local cframesByPart = {}
local v14 = nil

local cfs = {}

local keeperHands = nil
local v15 = false
local v16 = nil

local object2 = setmetatable({}, { __mode = "k" })

local function now() -- 9 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3: Vector3) -- 7 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function smooth(value: number) -- 2 equivalent calls inferred from this helper
	local v17 = math.clamp(value, 0, 1)
	return v17 * v17 * (3 - v17 * 2)
end

local function numberAttr(instance, attributeName: string) -- 18 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else 0
end

local function myId(instance)
	return numberAttr(instance, "DribbleId") -- inferred equivalent call
end

local v17 = {}
local function characterById(p: number)
	local v18 = v17[p]

	if v18 and v18.Parent and numberAttr(v18, "DribbleId") == p then -- inferred equivalent call
		return v18
	end

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and numberAttr(model, "DribbleId") == p then -- inferred equivalent call
			for k, v19 in v17 do
				if not v19.Parent then
					v17[k] = nil
				end
			end

			v17[p] = model
			return model
		end
	end

	return nil
end

local function setAct(instance, p: string, p2: number, vector3: Vector3?, vector3_2: Vector3?)
	instance:SetAttribute(AIGoalie.ATTR_ACT, p)
	instance:SetAttribute(AIGoalie.ATTR_AT, p2)
	instance:SetAttribute(AIGoalie.ATTR_DIR, vector3 or Vector3.new(0, 0, 0))
	instance:SetAttribute(AIGoalie.ATTR_BALL, vector3_2 or Vector3.new(0, 0, 0))
	instance:SetAttribute(AIGoalie.ATTR_RATE, 1)
end

local function inHands(instance, instance2): boolean -- 8 equivalent calls inferred from this helper
	local v18 = numberAttr(instance, "DribbleId") -- inferred equivalent call

	if v18 == 0 then
		return false
	elseif numberAttr(instance2, "Possessor") == v18 then -- inferred equivalent call
		return instance2:GetAttribute("DribblePath") == ""
	else
		return false
	end
end

local function holding() -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local ball = BallView.getBall()
	return not not (character and ball) and (v4 ~= nil or v6 ~= nil or inHands(character, ball)) -- inferred equivalent call
end

local function drawnRoot(p, root) -- 1 equivalent call inferred from this helper
	local animator = MannequinClient.getAnimator(p)
	local visualOffset = animator and animator.visualOffset
	return root.CFrame + (typeof(visualOffset) ~= "Vector3" and Vector3.new(0, 0, 0) or visualOffset)
end

local _ = { speed = 50, least = 0.12, most = 0.35 }

local function followed(state, lastP: Vector3, lastT: number)
	local lastV = Vector3.new(0, 0, 0)
	local lastP2 = state.lastP
	local lastT2 = state.lastT

	if lastP2 and lastT2 then
		local v18 = lastT - lastT2

		if v18 > 0.0001 and v18 < 0.1 then
			lastV = (lastP - lastP2) / v18
		else
			lastV = v18 <= 0.0001 and (state.lastV or Vector3.new(0, 0, 0)) or lastV
		end
	end

	state.lastP = lastP
	state.lastT = lastT
	state.lastV = lastV
	return lastP, lastV
end

local function heldAt(p: number, at: number)
	local character = LocalPlayer.Character
	local ball = BallView.getBall()

	if not ball then
		return nil, nil
	end

	local v18 = nil

	if character and (v4 or v6 and not v6.released) then
		v18 = character
	elseif p ~= 0 and ball:GetAttribute("DribblePath") == "" then
		local v19 = characterById(p)

		if v19 and Players:GetPlayerFromCharacter(v19) then
			if v19 == character and v6 then
				if not v6.released then
					v18 = v19
				end
			else
				v18 = v19
			end
		end
	end

	if not v18 then
		return nil, nil
	end

	local root = v18:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		return nil, nil
	end

	local v19 = drawnRoot(v18, root) -- inferred equivalent call
	local bodyState = v18:GetAttribute("BodyState")
	local attribute = v18:GetAttribute(AIGoalie.ATTR_ACT)
	local attribute2 = v18:GetAttribute(AIGoalie.ATTR_AT)
	local attribute3 = v18:GetAttribute(AIGoalie.ATTR_DIR)
	local v20 = numberAttr(v18, "DribbleId") -- inferred equivalent call
	local v21 = v18 == character and 0 or BallView.lateFor(v20)
	local pid = numberAttr(ball, "PossessionId") -- inferred equivalent call
	local v22 = object2[v18]

	if not v22 or v22.state ~= (bodyState or "Animated") or v22.pid ~= pid and v18 ~= character then
		v22 = {
			state = bodyState or "Animated",
			pid = pid,
			at = at,
			from = BallView.getPosition() or v19 * AIGoalie.HOLD
		}
		object2[v18] = v22
	end

	if
		type(attribute2) == "number"
		and typeof(attribute3) == "Vector3"
		and attribute3.Magnitude > 0.5
		and (bodyState == nil or bodyState == "Animated")
	then
		local v23 = at - v21 - attribute2

		if attribute == "roll" or attribute == "throw" then
			local v24

			if attribute == "roll" then
				v24 = AIGoalie.ROLL
			else
				v24 = AIGoalie.THROW
			end

			return
				KeeperHands.moveBall(v24, v19, flat(attribute3).Unit, (math.min(v23, v24.release))), -- inferred equivalent call
				Vector3.new(0, 0, 0)
		elseif attribute == "punt" then
			local attribute4 = v18:GetAttribute(AIGoalie.ATTR_BALL)

			if typeof(attribute4) == "Vector3" then
				local v24 = v19.Position - root.Position
				local puntBall, v25 = KeeperHands.puntBall(
					attribute4 + v24,
					flat(attribute3).Unit, -- inferred equivalent call
					v19.Position.Y,
					math.min(v23, 0),
					v19 * AIGoalie.HOLD
				)
				return puntBall, v25
			end
		end
	end

	if bodyState == nil or bodyState == "Animated" then
		local v23 = (at - v22.at) / AIGoalie.GATHER
		local vector3 = v19 * AIGoalie.HOLD

		if v23 < 1 then
			vector3 = v22.from:Lerp(vector3, smooth(v23)) -- inferred equivalent call
		end

		return vector3, Vector3.new(0, 0, 0)
	elseif bodyState == "Diving" then
		local airHold = KeeperHands.airHold(v18, v19)

		if KeeperHands.jumpingNow(v18) then
			if v22.off == nil then
				v22.off = not (at - v22.at < 0.05) and Vector3.new(0, 0, 0) or v22.from - airHold
				v22.dur = math.clamp(v22.off.Magnitude / 50, 0.12, 0.35)
			end

			local v23 = (at - v22.at) / v22.dur

			if v23 < 1 then
				airHold += v22.off * (1 - smooth(v23)) -- inferred equivalent call
			end
		end

		return followed(v22, airHold, at)
	else
		if bodyState ~= "Sliding" then
			return nil, nil
		end

		local downHold = KeeperHands.downHold(v18, v19)
		return followed(v22, Vector3.new(downHold.X, math.max(downHold.Y, World.get().groundY), downHold.Z), at)
	end
end

local function moveKind(character)
	if v12 == character and character:GetAttribute("BodyState") == "Diving" then
		local animator = MannequinClient.getAnimator(character)
		local v18 = animator and animator:getBody()
		local kdive = v18 and v18.kdive

		if kdive and type(kdive.kind) == "string" then
			kind = kdive.kind
		end

		return kind
	end

	kind = nil
	v12 = character
	return nil
end

local function jumpBody(instance) -- 3 equivalent calls inferred from this helper
	if instance:GetAttribute("BodyState") ~= "Diving" then
		return nil
	end

	local animator = MannequinClient.getAnimator(instance)
	local body = animator and animator.body

	if body and body.active and body.mode == "Block" and not body.landed then
		return body
	end

	return nil
end

local jumpReach = {
	minUp = -0.2,
	pull = { 0.35, 0.65 },
	near = 2.5,
	far = 7
}

local v18 = { 0.5, 1 }
local object3 = setmetatable({}, { __mode = "k" })
local function jumpArms()
	for k in object3 do
		if not (not k.active or k.mode ~= "Block" or k.landed) then
			continue
		end

		k.jumpReach = nil
		object3[k] = nil
	end

	local ball = BallView.getBall()
	local position = BallView.getPosition()
	local v19

	if ball == nil or position == nil then
		v19 = false
	elseif numberAttr(ball, "Possessor") == 0 then -- inferred equivalent call
		v19 = not v4
	else
		v19 = false
	end

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model:IsA("Model") and Players:GetPlayerFromCharacter(model) and KeeperRules.inGoal(model)) then
			continue
		end

		local body = jumpBody(model) -- inferred equivalent call

		if not body then
			continue
		end

		body.jumpReach = jumpReach
		object3[body] = true

		if v19 then
			body.aim = position
		end
	end
end

local function take(character, instance, p: string, vector3: Vector3)
	if GoalLine.tooLate(BallView.drawnTime()) then
		return
	end

	local pid = numberAttr(instance, "PossessionId") -- inferred equivalent call
	local at = now() -- inferred equivalent call
	v3:FireServer("take", pid, p, BallView.drawnTime(), vector3)
	v4 = { pid = pid, at = at }
	object2[character] = nil
	setAct(character, "hold", at)
end

local v19 = nil
local v20 = Vector3.new(0, 0, 0)
local object4 = setmetatable({}, { __mode = "k" })

local function jumpClaim(character, instance, partsByChildName, data, p, vector3: Vector3): boolean
	if object4[data] then
		return false
	end

	object4[data] = true
	local v21 = numberAttr(character, "DribbleId") -- inferred equivalent call

	if
		data.kind ~= "kick"
		or data.by == v21
		or type(data.pid) ~= "number"
		or type(p.pid) ~= "number"
		or p.pid ~= data.pid - 1
		or typeof(data.pos) ~= "Vector3"
		or type(data.t) ~= "number"
	then
		return false
	end

	local decoded = Kick.Flight.decode(instance:GetAttribute(Kick.Rules.ATTR_FLIGHT))

	if not decoded or decoded.pid ~= data.pid or not KeeperHands.isHeader(decoded.family) then
		return false
	end

	if
		BallView.drawnTime() - data.t > KeeperHands.JUMP_BEAT_LATE
		or not KeeperHands.mayTake(character, v21, p, false)
	then
		return false
	end

	local magnitude = vector3.Magnitude

	if magnitude < 1 or KeeperHands.JUMP_CATCH_MOST < magnitude then
		return false
	end

	local gravity = World.params().gravity
	local radius = World.params().radius
	local v22 = KeeperHands.savePad(character, p)
	local v23 = KeeperHands.JUMP_REACH / magnitude

	for i = 0, 10 do
		local v24 = v23 * i / 10
		local v25 = data.pos + vector3 * v24 - Vector3.new(0, 1, 0) * (0.5 * gravity * v24 * v24)

		for k in KeeperHands.JUMP_PARTS do
			local v26 = partsByChildName[k]

			if
				v26
				and KeeperHands.gapTo(v26, v26.CFrame, v25, v25, KeeperHands.padFor(v22, k)) <= radius + KeeperHands.MEET_SLACK
				and KeeperHands.jumpCatch(character, k, v25, magnitude)
			then
				if GoalLine.tooLate(data.t + v24) then
					return false
				end

				local pid = data.pid - 1
				local at = now() -- inferred equivalent call
				v3:FireServer("take", pid, "jump", data.t + v24, v25)
				v4 = { pid = pid, at = at }
				object2[character] = nil
				setAct(character, "hold", at)
				return true
			end
		end
	end

	return false
end

local v21 = 0
local function look(instance, p: number, p2: number): boolean
	v21 = p
	local character = LocalPlayer.Character

	if character and KeeperRules.inGoal(character) then
		local v22 = numberAttr(character, "DribbleId") -- inferred equivalent call
		local v23 = moveKind(character)
		local v24

		if v23 == nil then
			v24 = jumpBody(character) ~= nil -- inferred equivalent call
		else
			v24 = false
		end

		local v25 = numberAttr(instance, "Possessor") -- inferred equivalent call
		local v26 = inHands(character, instance) -- inferred equivalent call

		if v26 then
			v4 = nil
		elseif v8 and not v6 then
			flag = true
			v7 = numberAttr(instance, "PossessionId") -- inferred equivalent call
		end

		if v26 and not v8 then
			local v27 = keeperPreview() -- inferred equivalent call
			local root = character:FindFirstChild("Root")

			if v27 and root and root:IsA("BasePart") then
				v27.warm(root.Position)
			end
		end

		v8 = v26
		local v27 = v4

		if v27 and p - v27.at > 1 then
			v4 = nil
			setAct(character, "", 0)
		end

		local _, _, v28 = BallView.freeSim()

		if flag then
			if v28 and v28.by ~= v22 then
				local pid = v28.pid or 0

				if v7 <= pid then
					flag = false
				elseif v25 ~= 0 and v25 ~= v22 then
					flag = false
				end
			elseif v25 ~= 0 and v25 ~= v22 then
				flag = false
			end
		end

		if v26 or v4 or v6 and not v6.released or p < v9 then
			v13 = nil
			return true
		end

		local position = BallView.getPosition()
		local v29 = v13
		v13 = position
		local root = character:FindFirstChild("Root")

		if not (position and root and root:IsA("BasePart")) then
			return false
		end

		local partsByChildName = {}
		local v30 = {}

		if v14 ~= character then
			table.clear(cframesByPart)
			table.clear(cfs)
			v14 = character
		end

		for _, childName in KeeperHands.BODY_PARTS do
			local part = character:FindFirstChild(childName)

			if not (part and part:IsA("BasePart")) then
				continue
			end

			partsByChildName[childName] = part
			v30[part] = cframesByPart[part] or part.CFrame
			cframesByPart[part] = part.CFrame
		end

		local hulls = Contacts.hulls(character)
		local v31 = {}

		for _, v32 in hulls or {} do
			v31[v32.key] = cfs[v32.key] or v32.cf
		end

		table.clear(cfs)

		for _, v32 in hulls or {} do
			cfs[v32.key] = v32.cf
		end

		local _, v32 = BallView.freeState()
		local v34 = v19
		local v35 = v20
		v19 = v28
		v20 = v32

		if
			v24
			and v28
			and v34
			and v28 ~= v34
			and not flag
			and p - v5 >= 0.4
			and BallView.getSource() == "free"
			and jumpClaim(character, instance, partsByChildName, v28, v34, v35)
		then
			return true
		end

		if not v29 or (position - v29).Magnitude > 12 or p - v5 < 0.4 or flag then
			return false
		end

		local source = BallView.getSource()
		local bodyState = character:GetAttribute("BodyState")
		local v36 = v10

		if v36 and (bodyState ~= "Sliding" or v36.model ~= character) and p - v36.at > 0.3 then
			v10 = nil
			v36 = nil
		end

		if BallView.guessing() or BallView.blendAhead(0).Magnitude > 1.5 then
			return false
		end

		local team = character:GetAttribute("Team")

		if not KeeperHands.inArea(team, position) or KeeperRules.inBox(character, KeeperRules.BOX_SLACK) == false then
			return false
		end

		local radius = World.params().radius
		local _, v37 = BallView.freeState()

		if v25 == 0 then
			if v23 == "Smother" or (source ~= "free" or not KeeperHands.mayTake(character, v22, v28, flag)) then
				return false
			end

			local v38 = KeeperHands.savePad(character, v28)

			local v39 = position + v37 * p2
			local groundBallY = BallView.groundBallY(position)
			local magnitude = v37.Magnitude

			if
				bodyState == "Animated"
				and magnitude <= KeeperHands.CATCH_EASY
				and position.Y - groundBallY <= KeeperHands.GATHER_HIGH
				and flat(position - root.Position).Magnitude <= KeeperHands.GATHER_REACH -- inferred equivalent call
			then
				take(character, instance, "gather", position)
				return true
			end

			if v36 then
				for _, v40 in KeeperHands.HAND_PARTS do
					local v41 = partsByChildName[v40]

					if
						v41
						and magnitude <= KeeperHands.CATCH_SPEED
						and KeeperHands.gapTo(v41, v30[v41], v29, v39, KeeperHands.padFor(v38, v41.Name)) <= radius + KeeperHands.SMOTHER_REACH
					then
						take(character, instance, "smother", position)
						return true
					end
				end
			end

			if bodyState == "Animated" and magnitude <= KeeperHands.CATCH_EASY then
				for k in KeeperHands.CATCH_PARTS do
					local v40 = partsByChildName[k]

					if
						v40
						and KeeperHands.gapTo(v40, v30[v40], v29, v39, KeeperHands.padFor(v38, v40.Name)) <= radius + 0.8
					then
						take(character, instance, "catch", position)
						return true
					end
				end
			end

			local v40 = 1e999
			local v41 = nil

			for _, v42 in partsByChildName do
				local gapTo = KeeperHands.gapTo(v42, v30[v42], v29, v39, KeeperHands.padFor(v38, v42.Name))

				if v24 then
					local lead = Contacts.lead(v42, v30[v42], v42.CFrame, p2)

					if lead.Magnitude > 0.001 then
						for _, v43 in v18 do
							gapTo = math.min(
								gapTo,
								KeeperHands.gapTo(
									v42,
									v30[v42],
									v29,
									v39,
									KeeperHands.padFor(v38, v42.Name),
									lead * v43
								)
							)
						end
					end
				end

				if not (gapTo <= radius + KeeperHands.MEET_SLACK and gapTo < v40) then
					continue
				end

				v41 = v42
				v40 = gapTo
			end

			if not v41 and hulls then
				for _, hull in hulls do
					if KeeperHands.gapToBox(hull.cf, hull.size, v31[hull.key], v29, v39) <= radius + KeeperHands.MEET_SLACK then
						local v43

						if v24 then
							v43 = KeeperHands.JUMP_PARTS
						else
							v43 = KeeperHands.CATCH_PARTS
						end

						for k in v43 do
							local v44 = partsByChildName[k]
							local v45 = not v44 and 1e999
								or KeeperHands.gapTo(v44, v30[v44], v29, v39, KeeperHands.padFor(v38, v44.Name))

							if not (v44 and v45 <= radius + KeeperHands.SMOTHER_REACH and v45 < v40) then
								continue
							end

							v41 = v44
							v40 = v45
						end

						break
					end
				end
			end

			if not v41 then
				return false
			end

			local magnitude2 = (v37 - (v41.Position - v30[v41].Position) / math.max(p2, 1 / 240)).Magnitude

			local v42 = v24
				and not v36
				and KeeperHands.jumpCatch(character, v41.Name, KeeperHands.nearestOnWay(v41, v29, v39), magnitude)
			local v43 = v24 and not v36 and KeeperHands.JUMP_CATCH_MOST < magnitude
			local v44

			if v42 then
				v44 = 1
			elseif v43 then
				v44 = 0
			elseif KeeperHands.CATCH_PARTS[v41.Name] or v36 then
				v44 = KeeperHands.catchChance(magnitude2)
			else
				v44 = magnitude2 <= KeeperHands.CATCH_EASY and bodyState ~= "Diving" and 1 or 0
			end

			if v44 <= 0 then
				return false
			end

			local v45 = v28 or instance

			if v44 < 1 then
				if object[v45] then
					return false
				end

				object[v45] = true

				if v44 <= math.random() then
					return false
				end
			end

			take(character, instance, v36 and "smother" or v42 and "jump" or "catch", position)
			return true
		else
			local v38 = characterById(v25)
			local v39 = bodyState == "Diving"

			if
				not (v36 or v39)
				or v23 == "Smother"
				or source ~= "remote"
				or not v38
				or v38:GetAttribute("Team") == team
			then
				return false
			end

			local v40 = not v39 and 0 or KeeperHands.SAVE_PAD
			local v41 = v36 and "smother" or "dive"

			for _, v42 in KeeperHands.HAND_PARTS do
				local v43 = partsByChildName[v42]

				if
					v43
					and KeeperHands.gapTo(v43, v30[v43], v29, position, v40) <= radius + KeeperHands.SMOTHER_REACH
				then
					take(character, instance, v41, position)
					return true
				end
			end

			return false
		end
	else
		v4 = nil
		v6 = nil
		v10 = nil
		v13 = nil
		return false
	end
end

local function jumpMeet(instance, p: string, vector3: Vector3, vector3_2: Vector3): boolean
	local character = LocalPlayer.Character

	if
		not character
		or not KeeperHands.JUMP_PARTS[p]
		or not KeeperRules.inGoal(character)
		or moveKind(character) ~= nil
	then
		return false
	end

	if jumpBody(character) == nil then -- inferred equivalent call
		return false
	end

	if v4 or v6 and not v6.released or flag or v21 - v5 < 0.4 or v21 < v9 then
		return false
	end

	if not (numberAttr(instance, "Possessor") == 0 and BallView.getSource() == "free" and not inHands(character, instance)) then -- inferred equivalent call
		return false
	end

	if
		not KeeperHands.inArea(character:GetAttribute("Team"), vector3)
		or KeeperRules.inBox(character, KeeperRules.BOX_SLACK) == false
	then
		return false
	end

	local _, _, v22 = BallView.freeSim()

	if
		KeeperHands.mayTake(character, numberAttr(character, "DribbleId"), v22, flag) -- inferred equivalent call
		and KeeperHands.jumpCatch(character, p, vector3, vector3_2.Magnitude)
	then
		take(character, instance, "jump", vector3)
		return v4 ~= nil
	else
		return false
	end

	return false
end

local function hitPad(instance)
	local parent = instance.Parent

	if not parent or parent:GetAttribute("BodyState") ~= "Diving" or not KeeperRules.inGoal(parent) then
		return 0
	end

	local _, _, v22 = BallView.freeSim()
	return KeeperHands.padFor(KeeperHands.savePad(parent, v22), instance.Name)
end

local object5 = setmetatable({}, { __mode = "k" })
local function hitLead(p)
	local diveLead = KeeperHands.diveLead
	local parent = p.Parent

	if not (diveLead and parent) then
		return 0, 0
	end

	local v22 = object5[parent]

	if v22 and not (os.clock() - v22 > diveLead.window or hitPad(p) <= 0) then
		return diveLead.ahead, diveLead.most
	end

	return 0, 0
end

local function watchDive(instance) -- 1 equivalent call inferred from this helper
	local function state() -- 1 equivalent call inferred from this helper
		if instance:GetAttribute("BodyState") == "Diving" then
			if not object5[instance] then
				object5[instance] = os.clock()
			end
		else
			object5[instance] = nil
		end
	end

	state() -- inferred equivalent call
	instance:GetAttributeChangedSignal("BodyState"):Connect(state)
end

local function label(p: string)
	local character = LocalPlayer.Character
	local ball = BallView.getBall()

	if character and ball and inHands(character, ball) and not v6 then -- inferred equivalent call
		local kindFor = KeeperHands.kindFor(p, 0.5, workspace.CurrentCamera.CFrame.LookVector)
		return string.upper(kindFor)
	end

	return nil
end

local function aimFor(root, p: string, p2: number)
	local lookVector = workspace.CurrentCamera.CFrame.LookVector
	local v22 = flat(lookVector) -- inferred equivalent call
	local unit

	if v22.Magnitude > 0.001 then
		unit = v22.Unit
	else
		unit = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
	end

	local aimIn = KeeperHands.aimIn(root.Position, unit)
	local kindFor, dist = KeeperHands.kindFor(p, p2, lookVector)

	if kindFor == "punt" then
		local punt, _, fall = KeeperHands.punt(root.CFrame, aimIn)
		return {
			kind = "punt",
			dir = aimIn,
			along = aimIn == unit,
			dist = dist,
			from = punt,
			fall = fall,
			at = root.Position
		}
	end

	local move

	if kindFor == "roll" then
		move = AIGoalie.ROLL
	else
		move = AIGoalie.THROW
	end

	local at = root.Position + aimIn * AIGoalie.travel(move, move.release)
	return {
		kind = kindFor,
		dir = aimIn,
		along = aimIn == unit,
		dist = dist,
		move = move,
		at = at,
		from = KeeperHands.moveBall(move, CFrame.new(at), aimIn, move.release)
	}
end

local function release(p: string, p2: number): boolean
	local character = LocalPlayer.Character
	local ball = BallView.getBall()

	if not (character and ball and KeeperRules.inGoal(character)) then
		return false
	end

	if v4 or v6 then
		return true
	end

	if not inHands(character, ball) then -- inferred equivalent call
		return false
	end

	local root = character:FindFirstChild("Root")

	if not root or not root:IsA("BasePart") or character:GetAttribute("BodyState") ~= "Animated" then
		return true
	end

	local v22 = aimFor(root, p, p2)
	local kind2 = v22.kind
	local dir = v22.dir
	local dist = v22.dist
	local start = now() -- inferred equivalent call

	if kind2 == "punt" then
		local from = v22.from
		local fall = v22.fall
		local launch, spin = KeeperHands.launch("punt", from, root.Position, dir, dist)
		v6 = {
			kind = kind2,
			start = start,
			dir = dir,
			ball = from,
			strike = start + AIGoalie.PUNT_EXTEND + fall,
			vel = launch,
			spin = spin
		}
		setAct(character, "punt", v6.strike, dir, from)
		v3:FireServer("send", "punt", start, dir, from)
	else
		local move = v22.move
		local at = v22.at
		local from = v22.from
		local v23 = {
			kind = kind2,
			start = start,
			dir = dir,
			move = move,
			from = from,
			at = at,
			dist = dist,
			vel = nil,
			spin = nil
		}

		if kind2 == "roll" then
			task.spawn(function()
				local launch, spin = KeeperHands.launch(kind2, from, at, dir, dist, true)

				if not v23.vel then
					v23.vel = launch
					v23.spin = spin
				end
			end)
		else
			local launch, spin = KeeperHands.launch(kind2, from, at, dir, dist)
			v23.vel = launch
			v23.spin = spin
		end

		v6 = v23
		setAct(character, kind2, start, dir)
		v3:FireServer("send", kind2, start, dir)
	end

	return true
end

local function preview(p: string, p2: number)
	local v22 = keeperPreview() -- inferred equivalent call
	local character = LocalPlayer.Character
	local ball = BallView.getBall()

	if not v22 or not character or not ball or v4 or v6 or not KeeperRules.inGoal(character) then
		return nil
	end

	if not inHands(character, ball) then -- inferred equivalent call
		return nil
	end

	local root = character:FindFirstChild("Root")
	local position = BallView.getPosition()

	if not root or not root:IsA("BasePart") or not position or character:GetAttribute("BodyState") ~= "Animated" then
		return nil
	end

	local v23 = aimFor(root, p, p2)
	local launch = v22.launch
	local kind2 = v23.kind
	local from = v23.from
	local v24 = if v23.kind == "punt" then root.Position else v23.at
	local vel, v25 = launch(kind2, from, v24, v23.dir, v23.dist)

	if vel then
		return {
			from = v23.from,
			vel = vel,
			spin = v25 or Vector3.new(0, 0, 0),
			follow = true,
			held = position,
			turn = v23.along
		}
	end

	return nil
end

local function moveStep(character, characterRoot, controllerManager)
	local v22 = v6

	if not v22 then
		return
	end

	local ball = BallView.getBall()
	local v23 = now() -- inferred equivalent call
	local bodyState = character:GetAttribute("BodyState")

	if not ball or bodyState ~= nil and bodyState ~= "Animated" then
		v6 = nil
		return
	end

	local v24 = v23 - v22.start
	local dir = v22.dir
	controllerManager.FacingDirection = dir

	if v22.kind == "punt" then
		controllerManager.MovingDirection = Vector3.new(0, 0, 0)

		if not v22.released and v22.strike <= v23 then
			v22.released = true
			local v25 = numberAttr(ball, "PossessionId") -- inferred equivalent call
			v3:FireServer("let", v25, v22.ball, v22.vel, v22.spin, v22.strike, "punt")
			BallView.localRelease(v25, v22.ball, v22.vel, v22.strike, v22.spin, nil, nil, true)
			flag = true
			v7 = v25 + 1
			v9 = now() + KeeperHands.LET_IGNORE -- inferred equivalent call
		end

		if v22.strike + 0.5 <= v23 then
			v6 = nil
		end
	else
		local move = v22.move
		local step = move.step
		local v25 = math.max(controllerManager.BaseMoveSpeed, 1)
		controllerManager.MovingDirection = not (step[1] <= v24 and v24 < step[2]) and Vector3.new(0, 0, 0)
			or dir * math.min(step[3] / v25, 1)

		if not v22.released and move.release <= v24 then
			v22.released = true

			if not v22.vel then
				local launch, spin = KeeperHands.launch(v22.kind, v22.from, v22.at, dir, v22.dist)
				v22.vel = launch
				v22.spin = spin
			end

			local v26 = numberAttr(ball, "PossessionId") -- inferred equivalent call
			local v27 = KeeperHands.moveBall(move, characterRoot.CFrame, dir, move.release)
			local v28 = v22.start + move.release
			v3:FireServer("let", v26, v27, v22.vel, v22.spin, v28, v22.kind)
			BallView.localRelease(v26, v27, v22.vel, v28, v22.spin)
			flag = true
			v7 = v26 + 1
			v9 = now() + KeeperHands.LET_IGNORE -- inferred equivalent call
		end

		if AIGoalie.length(move) <= v24 then
			v6 = nil
		end
	end
end

local function drop()
	local character = LocalPlayer.Character
	local ball = BallView.getBall()

	if character and ball and not v6 and not v4 and KeeperRules.inGoal(character) and inHands(character, ball) then -- inferred equivalent call
		local root = character:FindFirstChild("Root")
		local position = BallView.getPosition()

		if
			not root
			or not root:IsA("BasePart")
			or not position
			or character:GetAttribute("BodyState") ~= "Animated"
		then
			return
		end

		local v22 = flat(root.CFrame.LookVector) -- inferred equivalent call
		local v23 = not (v22.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v22.Unit
		local v24 = flat(root.AssemblyLinearVelocity) * (1 + KeeperHands.DROP_LEAD) + v23 * KeeperHands.DROP_AHEAD + Vector3.new(0, 1, 0) * KeeperHands.DROP_UP -- inferred equivalent call

		if v24.Magnitude > KeeperHands.MAX_SPEED.drop then
			v24 = v24.Unit * KeeperHands.MAX_SPEED.drop
		end

		local v25 = numberAttr(ball, "PossessionId") -- inferred equivalent call
		local v26 = now() -- inferred equivalent call
		v3:FireServer("drop", v25, position, v24, v26)
		BallView.localRelease(v25, position, v24, v26, Vector3.new(0, 0, 0))
		setAct(character, "", 0)

		v8 = false
		flag = true
		v7 = v25 + 1
		v9 = v26 + KeeperHands.LET_IGNORE
	end
end

local function isKey(inputBinding): boolean
	local name = inputBinding.KeyCode.Name

	if inputBinding.UIButton == nil and inputBinding.KeyCode ~= Enum.KeyCode.Unknown then
		return not (name:match("^Button") or name:match("^DPad") or name:match("^Thumbstick") or name:match("^Mouse"))
	end

	return false
end

local function syncDrop()
	local drop2 = keeperHands:Get("Drop")
	local binding1 = drop2:FindFirstChild("Binding1")
	local poke = LocalPlayer.PlayerScripts:FindFirstChild("Poke")
	local poke2 = poke and poke:FindFirstChild("Poke")

	if binding1 and binding1:IsA("InputBinding") and poke2 then
		for _, inputBinding in poke2:GetChildren() do
			if inputBinding:IsA("InputBinding") and isKey(inputBinding) then
				if binding1.KeyCode ~= inputBinding.KeyCode then
					binding1.KeyCode = inputBinding.KeyCode
				end

				break
			end
		end
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local mobile = gameUI and gameUI:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")
	local poke3 = buttons and buttons:FindFirstChild("Poke")

	if not (poke3 and poke3:IsA("GuiButton")) then
		return poke3
	end

	local touch = drop2:FindFirstChild("Touch")

	if touch then
		if touch.UIButton ~= poke3 then
			touch.UIButton = poke3
		end

		return poke3
	else
		local touch2 = Instance.new("InputBinding")
		touch2.Name = "Touch"
		touch2.UIButton = poke3
		touch2.Parent = drop2
		return poke3
	end
end

local function dropStep(character)
	local ball = BallView.getBall()
	local bodyState = character and character:GetAttribute("BodyState")
	local kickCurve = LocalPlayer.PlayerScripts:FindFirstChild("KickCurve")
	local v22

	if kickCurve == nil then
		v22 = false
	else
		v22 = kickCurve:IsA("InputContext") and kickCurve.Enabled
	end

	local v23

	if character == nil or ball == nil then
		v23 = false
	else
		v23 = not (v6 or v4 or v22)

		if v23 then
			if bodyState == nil or bodyState == "Animated" then
				v23 = KeeperRules.inGoal(character) and inHands(character, ball) -- inferred equivalent call
			else
				v23 = false
			end
		end
	end

	if v23 == v15 then
		return
	end

	v15 = v23
	local v24 = syncDrop()
	keeperHands:SetEnabled(v23)
	local v25 = v16

	if v23 and v24 then
		local label2 = v24:FindFirstChild("Label", true)

		if label2 and label2:IsA("TextLabel") then
			v16 = { label = label2, text = label2.Text }
			label2.Text = "DROP"
		end
	elseif not v23 and v25 then
		v16 = nil

		if v25.label.Text == "DROP" then
			v25.label.Text = v25.text
		end
	end
end

local function startSmother(instance, vector3: Vector3)
	local at = now() -- inferred equivalent call

	if holding() or at - v11 < KeeperHands.SMOTHER_REST then -- inferred equivalent call
		return
	end

	local animator = MannequinClient.getAnimator(instance)
	local v22 = animator and animator:getBody()
	local root = instance:FindFirstChild("Root")
	local groundSensor = root and root:FindFirstChild("GroundSensor")

	if not v22 or v22.active or instance:GetAttribute("BodyState") ~= "Animated" then
		return
	end

	if not (groundSensor and groundSensor:IsA("ControllerPartSensor") and groundSensor.SensedPart) then
		return
	end

	local legs = animator.legs
	local v23 = legs and not legs[1].planted and legs[2].planted and 1 or 2
	v11 = at
	v10 = { at = at, model = instance }
	v22:slide(vector3, v23)
	v3:FireServer("smother")
end

local function chestFrame(p)
	local chest = p.parts and p.parts.Chest

	if chest then
		return chest.CFrame, p.sk:boneOf("Chest", chest.CFrame)
	end

	return nil, nil
end

local function smotherPose(data, p)
	local anim = data.anim
	local chest = data.parts and data.parts.Chest
	local cframe, chest2

	if chest then
		cframe = chest.CFrame
		chest2 = data.sk:boneOf("Chest", chest.CFrame)
	end

	local ball = BallView.getBall()

	if not (anim and cframe and chest2 and ball) then
		return p
	end

	local clone = table.clone(p)
	local v22 = holding() -- inferred equivalent call
	local v23 = BallView.getPosition()

	if v22 or not v23 then
		v23 = cframe.Position + chest2:VectorToWorldSpace(KeeperHands.DOWN_HOLD)
	else
		clone.Waist = CFrame.Angles(-0.75, 0, 0)
	end

	local radius = World.params().radius
	local v24 = -chest2.UpVector

	for k, arm in anim.m.arms do
		local v25 = chest2.RightVector * v2[k]
		local v26 = cframe * arm.shoulderA0
		local v27 = arm.limb.upperLength + arm.limb.lowerLength

		local v28 = v23 + v25 * (not v22 and 0.6 or radius * 0.9)
		local v29 = v28 - v26
		local magnitude = v29.Magnitude

		if v27 * 0.97 < magnitude then
			v28 = v26 + v29.Unit * v27 * 0.97
		end

		local armTo, v30 = Layers.armTo(anim, k, cframe, chest2, v28, v24 * 0.6 + v25 * 0.5)
		clone[arm.side .. "Shoulder"] = armTo
		clone[arm.side .. "Elbow"] = v30
		clone[arm.side .. "Wrist"] = CFrame.Angles(0.25, 0, 0)
	end

	return clone
end

return {
	OnStart = function()
		v3 = Net:RemoteEvent(KeeperHands.REMOTE)
		v3.OnClientEvent:Connect(function(p, p2)
			local v22 = v4

			if p == "refused" and v22 and v22.pid == p2 then
				v4 = nil
				v5 = now() -- inferred equivalent call
				local character = LocalPlayer.Character

				if character then
					setAct(character, "", 0)
				end
			end
		end)

		keeperHands = InputActions.new("KeeperHands", {
			Priority = 120,
			Sink = true,
			Enabled = false
		})
		keeperHands:Bind("Drop", {
			Bindings = { Enum.KeyCode.Q, ButtonY },
			Pressed = function()
				drop()
			end
		})

		BallView.heldAt = heldAt
		DribbleClient.keeperHands = look
		DribbleClient.keeperJumpCatch = jumpMeet
		Contacts.hitPad = hitPad
		Contacts.hitLead = hitLead

		for _, v22 in CollectionService:GetTagged("MannequinCharacter") do
			watchDive(v22) -- inferred equivalent call
		end

		CollectionService:GetInstanceAddedSignal("MannequinCharacter"):Connect(watchDive)
		KickClient.hands = {
			label = label,
			release = release,
			holding = holding,
			preview = preview
		}
		MannequinClient.keeperBusy = holding
		MannequinClient.smother = startSmother

		if not Body.keeperHandsSmother then
			Body.keeperHandsSmother = true
			local targets = Body._targets
			function Body._targets(data, p)
				local v22 = v10

				if v22 and data.model == v22.model then
					if data.mode == "Slide" then
						p = smotherPose(data, p)
					elseif data.active and holding() then -- inferred equivalent call
						p = smotherPose(data, p)
					end
				end

				return targets(data, p)
			end
		end

		local v22 = false
		RunService:BindToRenderStep("KeeperHandsMove", Enum.RenderPriority.Input.Value + 3, function()
			local success, result = xpcall(function()
				local character = LocalPlayer.Character
				local characterRoot = character and character:FindFirstChild("Root")
				local controllerManager = character and character:FindFirstChildOfClass("ControllerManager")

				if character and characterRoot and characterRoot:IsA("BasePart") and controllerManager then
					moveStep(character, characterRoot, controllerManager)
				else
					v6 = nil
				end

				dropStep(character)
				jumpArms()

				if v10 and (not character or v10.model ~= character) then
					v10 = nil
				end
			end, debug.traceback)

			if not (success or v22) then
				v22 = true
				warn("[KeeperHands] " .. tostring(result))
			end
		end)
	end
}