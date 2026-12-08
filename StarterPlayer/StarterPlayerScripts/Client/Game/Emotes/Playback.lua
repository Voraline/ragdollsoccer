local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Emotes = require((Game:WaitForChild("Emotes")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local Skeleton = require((Game:WaitForChild("MannequinAnimation"):WaitForChild("Skeleton")))
local Placement = require((Game:WaitForChild("Placement")))

local LocalPlayer = Players.LocalPlayer

local v = { Worm = -1.5707963267948966 }

local Playback = {}

local object = setmetatable({}, { __mode = "k" })

local object2 = setmetatable({}, { __mode = "k" })
local function v2(): nil
	return nil
end

local v3 = nil

local v4 = {}
local v5 = nil

local function smoothstep(value: number) -- 1 equivalent call inferred from this helper
	local v6 = math.clamp(value, 0, 1)
	return v6 * v6 * (3 - v6 * 2)
end

local function now() -- 6 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function dropProp(p) -- 4 equivalent calls inferred from this helper
	local v6 = v4[p]

	if v6 then
		v4[p] = nil
		v6.part:Destroy()
	end
end

local function holdProp(object3, p, p2: number)
	local v6 = v4[object3]

	if v6 and v6.name ~= p.name then
		dropProp(object3) -- inferred equivalent call
		v6 = nil
	end

	local propScale = Emotes.propScale(p.name, p2)

	if not v6 then
		if propScale <= 0 then
			return
		end

		local propTemplate = Emotes.propTemplate(p.name)
		local propHold, c0 = Emotes.propHold(object3.skeleton, p.name)

		if not (propTemplate and propHold and propHold.Parent) then
			return
		end

		local clone = propTemplate:Clone()
		clone.Anchored = false
		clone.Massless = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.CFrame = propHold.CFrame * c0
		local weld = Instance.new("Weld")
		weld.Part0 = propHold
		weld.Part1 = clone
		weld.C0 = c0
		weld.Parent = clone

		local worldModel = propHold:FindFirstAncestorWhichIsA("WorldModel")

		if not (worldModel or v5 and v5.Parent) then
			local emoteProps = Instance.new("Folder")
			emoteProps.Name = "EmoteProps"
			emoteProps.Parent = workspace
			v5 = emoteProps
		end

		clone.Parent = worldModel or v5
		v6 = {
			name = p.name,
			part = clone,
			hand = propHold,
			size = propTemplate.Size,
			k = -1
		}
		v4[object3] = v6
	end

	if math.abs(propScale - v6.k) > 0.001 then
		v6.k = propScale

		if propScale < 0.02 then
			v6.part.Transparency = 1
		else
			v6.part.Transparency = 0
			v6.part.Size = v6.size * propScale
		end
	end
end

local function finish(object3, p: number?)
	local v6 = object[object3]

	if not v6 then
		return
	end

	object[object3] = nil
	dropProp(object3) -- inferred equivalent call
	object3.emoteAir = nil

	if v6.last and object3.enabled and not object3.physical then
		object3:blendFrom(v6.last, p or Emotes.BLEND_OUT, true)
		object3:resetFeet(true)
		object3.lastYaw = nil
	end
end

local function hook(object3, p, data, _: number)
	local v6 = object[object3]

	if v6 then
		local tr = v6.tr
		local v7 = now() - v6.t0 -- inferred equivalent call

		if tr.duration <= v7 then
			local last = v6.last
			finish(object3, v6.preview and 0.6 or nil)
			return last or p
		else
			local v8 = v6.anchor

			if v6.preview then
				local v9 = Emotes.yawOf(data.rootCF) + (v[v6.name] or 0)
				v8 = Emotes.anchorOf(Vector3.new(data.pos.X, data.groundY, data.pos.Z), v9)

				if tr.travel or tr.move.Z < -2 then
					local sample = Emotes.sample(tr, (math.clamp(v7, 0, tr.duration)))
					v8 *= CFrame.new(-sample.X, 0, -sample.Z)
				end
			end

			local lerped = Emotes.pose(object3.skeleton, tr, math.max(v7, 0), v8)
			local v9 = math.min(v7, os.clock() - v6.shownAt)

			if v9 < Emotes.BLEND_IN then
				lerped = Skeleton.lerp(p, lerped, smoothstep(v9 / Emotes.BLEND_IN), data.rootCF) -- inferred equivalent call
			end

			local underGround = object3:_underGround(lerped, data.groundY)

			if underGround > 0 then
				lerped.pelvis += Vector3.new(0, underGround, 0)
			end

			v6.last = lerped

			if Emotes.PROPS[v6.name] then
				holdProp(object3, v6, v7)
			end

			local v10 = Emotes.AIR[v6.name]

			if v10 and not v6.preview and v10.window[1] <= v7 and v7 <= v10.window[2] then
				object3.emoteAir = {
					lift = math.max(Emotes.liftAt(tr, v7), 0),
					spin = Emotes.spinAt(tr, v7, v8),
					speed = v10.speed
				}
			elseif object3.emoteAir ~= nil then
				object3.emoteAir = nil
			end

			local focus = v6.focus

			if not focus then
				return lerped
			end

			local v11 = math.exp(-(os.clock() - v6.focusAt) / 0.3)

			if v11 < 0.01 then
				v6.focus = nil
				return lerped
			end

			object3.visualOffset += focus * v11

			return lerped
		end
	else
		if object3.emoteAir ~= nil then
			object3.emoteAir = nil
		end

		return p
	end
end

function Playback.playing(p)
	local v6 = p and object[p]
	return if v6 then v6.name else nil
end

function Playback.preview(object3, name: string)
	local track = Emotes.track(name)

	if not (object3 and track) then
		return
	end

	local v6 = object[object3]

	if v6 and v6.last then
		object3:blendFrom(v6.last, Emotes.BLEND_IN, true)
	end

	object[object3] = {
		name = name,
		tr = track,
		t0 = now(), -- inferred equivalent call
		anchor = CFrame.identity,
		own = false,
		preview = true,
		acked = true,
		armed = true,
		moved = false,
		focusAt = 0,
		shownAt = os.clock(),
		last = nil
	}
end

function Playback.stopPreview(p)
	if p and object[p] then
		object[p] = nil
	end
end

local function ownAnim()
	local character = LocalPlayer.Character

	if character then
		return character, (v2(character))
	end

	return character, nil
end

function Playback.stopOwn(flag: boolean?)
	local character = LocalPlayer.Character
	local v6

	if character then
		v6 = v2(character)
	end

	local v7 = v6 and object[v6]

	if not (v7 and v7.own) then
		return
	end

	finish(v6)

	if flag then
		Net:RemoteEvent(Emotes.STOP):FireServer()
	end
end

local function roomFor(p, characterRoot, p2, p3: number, p4: number, yaw: number?): boolean
	local anchor = Emotes.anchorOf(
		Vector3.new(characterRoot.Position.X, p3, characterRoot.Position.Z),
		yaw or Emotes.yawOf(characterRoot.CFrame)
	)
	local position = Emotes.endCFrame(p, anchor).Position
	local position2 = anchor.Position
	local vector3 = Vector3.new(position.X - position2.X, 0, position.Z - position2.Z)
	local magnitude = vector3.Magnitude

	if magnitude < 0.5 then
		return true
	end

	local unit = vector3.Unit
	local vector3_2 = Vector3.new(-unit.Z, 0, unit.X)

	for _, v6 in { 1.5, 4.5, 7 } do
		for _, v7 in { -1.2, 0, 1.2 } do
			local v8 = position2 + Vector3.new(0, v6, 0) + vector3_2 * v7

			if workspace:Raycast(v8, unit * (magnitude + p4), p2.rayParams) then
				return false
			end
		end
	end

	for i = 3, magnitude + p4, 3 do
		local v6 = position2 + unit * i

		if not workspace:Raycast(v6 + Vector3.new(0, 3, 0), Vector3.new(0, -6, 0), p2.rayParams) then
			return false
		end
	end

	return true
end

local v6 = {
	{ "queueZone" },
	{ "lockerZone" },
	{ "ClubZone", "Zone" },
	{ "StatsZone", "Zone" },
	{ "FreeCoins", "Zone" },
	{ "RankedZone", "Zone" },
	{ "PracticeZone", "Zone" }
}

local object3 = setmetatable({}, { __mode = "k" })
local function zoneOnWay(p, characterRoot, p2: number, yaw: number?): boolean
	local lobby = workspace:FindFirstChild("Lobby")

	if not lobby then
		return false
	end

	local anchor = Emotes.anchorOf(
		Vector3.new(characterRoot.Position.X, p2, characterRoot.Position.Z),
		yaw or Emotes.yawOf(characterRoot.CFrame)
	)
	local position = Emotes.endCFrame(p, anchor).Position
	local position2 = anchor.Position
	local vector3 = Vector3.new(position.X - position2.X, 0, position.Z - position2.Z)
	local magnitude = vector3.Magnitude
	local v7 = not (magnitude > 0.5) and Vector3.new(0, 0, 0) or vector3.Unit

	for _, v8 in v6 do
		local instance = lobby

		for _, childName in v8 do
			if instance then
				instance = instance:FindFirstChild(childName)
			else
				instance = nil
			end
		end

		if not (instance and (instance:IsA("Model") or instance:IsA("BasePart"))) then
			continue
		end

		local v9 = object3[instance]

		if not v9 or os.clock() - v9[3] > 10 then
			local v10, v11

			if instance:IsA("BasePart") then
				v10 = instance.CFrame
				v11 = instance.Size
			else
				v10, v11 = instance:GetBoundingBox()
			end

			v9 = { v10, v11, os.clock() }
			object3[instance] = v9
		end

		local cframe = v9[1]
		local v10 = v9[2]

		for i = 0, magnitude + 2.5, 1.5 do
			local pointToObjectSpace = cframe:PointToObjectSpace(position2 + v7 * i + Vector3.new(0, 3, 0))
			local v11 = pointToObjectSpace.Y + v10.Y / 2

			if
				math.abs(pointToObjectSpace.X) <= v10.X / 2 + 1.5
				and math.abs(pointToObjectSpace.Z) <= v10.Z / 2 + 1.5
				and v11 > -4
				and v11 < 14
			then
				return true
			end
		end
	end

	return false
end

local function groundUnder(p, p2) -- 4 equivalent calls inferred from this helper
	local pelvisHeight = p2.m and p2.m.pelvisHeight or 4.7
	local raycastResult = workspace:Raycast(p.Position, Vector3.new(0, -(pelvisHeight + 4), 0), p2.rayParams)

	if raycastResult then
		return raycastResult.Position.Y
	end

	return p.Position.Y - pelvisHeight
end

local function onBall(data)
	if (data.dribbling or 0) > 0 then
		return true
	end

	local kickS = data.kickS
	local headS = data.headS
	local pokeS = data.pokeS
	local v7 = kickS ~= nil and not kickS.done or headS ~= nil and not headS.done

	if not v7 then
		if pokeS == nil then
			return false
		end

		return not pokeS.done
	end

	return v7
end

function Playback.refuse(p: string?, p2): nil | string
	if LocalPlayer:GetAttribute(Emotes.CAN) ~= true then
		return "NOT NOW"
	end

	local character = LocalPlayer.Character
	local v7

	if character then
		v7 = v2(character)
	end

	local characterRoot = character and character:FindFirstChild("Root")

	if not (character and v7 and characterRoot and characterRoot:IsA("BasePart")) then
		return "NOT NOW"
	end

	if character:GetAttribute("BodyState") ~= "Animated" or v7.physical or v7.body and v7.body.active then
		return "NOT NOW"
	end

	local v8

	if (v7.dribbling or 0) > 0 then
		v8 = true
	else
		local kickS = v7.kickS
		local headS = v7.headS
		local pokeS = v7.pokeS
		v8 = kickS ~= nil and not kickS.done or headS ~= nil and not headS.done

		if not v8 then
			if pokeS == nil then
				v8 = false
			else
				v8 = not pokeS.done
			end
		end
	end

	if v8 then
		return "NOT WITH THE BALL"
	end

	local assemblyLinearVelocity = characterRoot.AssemblyLinearVelocity

	if
		Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude > 2.5
		and not (p2 and p2.moving)
	then
		return "STAND STILL FIRST"
	end

	if p and Emotes.COOLDOWN_OF[p] then
		local attribute = LocalPlayer:GetAttribute(Emotes.READY_AT)

		if type(attribute) == "number" and now() < attribute then -- inferred equivalent call
			return "COOLING DOWN"
		end
	end

	local yaw

	if p2 and type(p2.yaw) == "number" then
		yaw = p2.yaw
	end

	local v9

	if p then
		v9 = Emotes.track(p)
	end

	if v9 and v9.travel and not roomFor(v9, characterRoot, v7, groundUnder(characterRoot, v7), 4, yaw) then -- inferred equivalent call
		return "NEED ROOM TO RUN"
	end

	if
		v9
		and not v9.travel
		and v9.move.Magnitude > 2
		and not roomFor(v9, characterRoot, v7, groundUnder(characterRoot, v7), 2.5, yaw) -- inferred equivalent call
	then
		return "NEED MORE ROOM"
	end

	if v9 and Emotes.FALL[p] and zoneOnWay(v9, characterRoot, groundUnder(characterRoot, v7), yaw) then -- inferred equivalent call
		return "NEED MORE ROOM"
	end

	return nil
end

function Playback.playOwn(name: string, p): boolean
	local track = Emotes.track(name)

	if not track or Playback.refuse(name, p) then
		return false
	end

	local character = LocalPlayer.Character
	local v7

	if character then
		v7 = v2(character)
	end

	local root = character:FindFirstChild("Root")
	local v8 = groundUnder(root, v7) -- inferred equivalent call
	local v9

	if p and type(p.yaw) == "number" then
		v9 = p.yaw
	else
		v9 = Emotes.yawOf(root.CFrame)
	end

	local anchor = Emotes.anchorOf(Vector3.new(root.Position.X, v8, root.Position.Z), v9)
	local v10 = object[v7]

	if v10 and v10.last then
		v7:blendFrom(v10.last, Emotes.BLEND_IN, true)
	end

	local t0 = now() -- inferred equivalent call
	object[v7] = {
		name = name,
		tr = track,
		t0 = t0,
		anchor = anchor,
		own = true,
		preview = false,
		acked = false,
		armed = false,
		moved = false,
		focusAt = 0,
		shownAt = os.clock(),
		last = nil
	}

	root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)

	if Emotes.COOLDOWN_OF[name] then
		LocalPlayer:SetAttribute(Emotes.READY_AT, Emotes.readyAfter(name, t0))
	end

	local position = anchor.Position
	Net:RemoteEvent(Emotes.PLAY):FireServer(name, position.X, position.Y, position.Z, Emotes.yawOf(anchor), t0)
	return true
end

function Playback.start(p)
	v2 = p.getAnimator
	v3 = p
	MannequinAnimation.poseHook = hook

	Net:Connect(Emotes.STOP, function()
		Playback.stopOwn(false)
	end)

	Net:Connect(Placement.REMOTE, function(model)
		if typeof(model) ~= "Instance" or not model:IsA("Model") then
			return
		end

		local v7 = v2(model)
		local v8 = v7 and object[v7]

		if not v8 or v8.preview then
			return
		end

		object[v7] = nil

		if v8.own then
			Net:RemoteEvent(Emotes.STOP):FireServer()
		elseif v8.key then
			object2[model] = v8.key
		end
	end)

	RunService:BindToRenderStep("EmotesSync", Enum.RenderPriority.Camera.Value - 2, function()
		local character = LocalPlayer.Character
		local v7 = now() -- inferred equivalent call

		for _, model in CollectionService:GetTagged("MannequinCharacter") do
			if not model:IsA("Model") then
				continue
			end

			local v8 = v2(model)

			if not v8 then
				continue
			end

			local v9 = object[v8]

			if model:GetAttribute("BodyState") ~= "Animated" or v8.physical then
				if v9 then
					object[v8] = nil
				end

				v8.emoteAir = nil
			else
				local attribute = model:GetAttribute(Emotes.ATTRIBUTE)

				if model == character then
					if v9 and v9.own then
						if Emotes.decode(attribute) == v9.name then
							v9.acked = true
						elseif v9.acked or v7 - v9.t0 > 2 then
							finish(v8)
						end
					end
				else
					local v10 = object2[model]

					if v10 ~= nil then
						if attribute == v10 then
							continue
						end

						object2[model] = nil
					end

					local v11

					if v9 then
						v11 = v9.key
					end

					if attribute ~= v11 then
						if v9 then
							finish(v8)
						end

						local decoded, t0, anchor = Emotes.decode(attribute)
						local tr

						if decoded then
							tr = Emotes.track(decoded)
						end

						if decoded and tr and v7 - t0 < tr.duration then
							object[v8] = {
								name = decoded,
								tr = tr,
								t0 = t0,
								anchor = anchor,
								key = attribute,
								own = false,
								preview = false,
								acked = true,
								armed = true,
								moved = false,
								focusAt = 0,
								shownAt = os.clock(),
								last = nil
							}
						end
					end
				end
			end
		end

		for k, v8 in v4 do
			local v9 = object[k]

			if not v9 or v9.name ~= v8.name or not (v8.hand.Parent and v8.part.Parent) then
				dropProp(k) -- inferred equivalent call
			end
		end
	end)

	RunService:BindToRenderStep("EmotesHold", Enum.RenderPriority.Input.Value + 3, function()
		local character = LocalPlayer.Character
		local v7

		if character then
			v7 = v2(character)
		end

		local v8 = v7 and object[v7]

		if not (character and v8 and v8.own) then
			return
		end

		local controllerManager = character:FindFirstChild("ControllerManager")
		local root = character:FindFirstChild("Root")

		if not (controllerManager and root) then
			return
		end

		local v9

		if (v7.dribbling or 0) > 0 then
			v9 = true
		else
			local kickS = v7.kickS
			local headS = v7.headS
			local pokeS = v7.pokeS
			v9 = kickS ~= nil and not kickS.done or headS ~= nil and not headS.done

			if not v9 then
				if pokeS == nil then
					v9 = false
				else
					v9 = not pokeS.done
				end
			end
		end

		if v9 then
			Playback.stopOwn(true)
			return
		end

		local v10 = now() - v8.t0 -- inferred equivalent call

		if controllerManager.MovingDirection.Magnitude < 0.05 then
			v8.armed = true
		elseif (v8.armed or v10 > 0.5) and not Emotes.locked(v8.name, v10) then
			Playback.stopOwn(true)
			return
		end

		controllerManager.MovingDirection = Vector3.new(0, 0, 0)
		local tr = v8.tr

		local v11 = Emotes.FALL[v8.name]

		if v11 and v11.at <= v10 then
			local v12

			if v3 and type(v3.kickFall) == "function" then
				local velocityAt = Emotes.velocityAt(tr, v11.at, v8.anchor)
				local spinAt = Emotes.spinAt(tr, v11.at, v8.anchor)
				local success, result = pcall(v3.kickFall, character, velocityAt, spinAt, {
					front = true,
					spread = true
				})
				v12 = success and result == true
			else
				v12 = false
			end

			if not v12 then
				Playback.stopOwn(true)

				return
			end

			object[v7] = nil
			dropProp(v7) -- inferred equivalent call
			v7.emoteAir = nil
		elseif tr.travel then
			local travelAt = Emotes.travelAt(tr, v10, v8.anchor)
			local travelAt2 = Emotes.travelAt(tr, v10 + 1 / 30, v8.anchor)
			local position = root.Position
			root.CFrame = CFrame.new(travelAt.X, position.Y, travelAt.Z) * travelAt.Rotation
			local v12 = (travelAt2.Position - travelAt.Position) * 30
			root.AssemblyLinearVelocity = Vector3.new(v12.X, root.AssemblyLinearVelocity.Y, v12.Z)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			controllerManager.FacingDirection = travelAt.LookVector
		else
			local v12 = Emotes.endCFrame(tr, v8.anchor)

			if not v8.moved and tr.moveAt <= v10 then
				v8.moved = true
				local position = root.Position

				if (Vector3.new(v12.X, position.Y, v12.Z) - position).Magnitude > 0.05 or tr.turn ~= 0 then
					root.CFrame = CFrame.new(v12.X, position.Y, v12.Z) * v12.Rotation
					root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
					local v13 = position - root.Position
					v8.focus = Vector3.new(v13.X, 0, v13.Z)
					v8.focusAt = os.clock()
				end
			end

			if not v8.moved then
				v12 = v8.anchor
			end

			controllerManager.FacingDirection = v12.LookVector
		end
	end)
end

return Playback