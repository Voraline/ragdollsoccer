local Tuning = require(script.Parent:WaitForChild("Tuning"))

local AirKnock = {}
AirKnock.__index = AirKnock

local function flat(vector3: Vector3) -- 6 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function fn(_): number
	return 0
end

local KickLegs = script.Parent:FindFirstChild("KickLegs")

if KickLegs and KickLegs:IsA("ModuleScript") then
	local success, result = pcall(require, KickLegs)
	fn = success and type(result) == "table" and type(result.leap) == "function" and function(p)
		local success2, result2 = pcall(result.leap, p)

		if success2 and type(result2) == "number" and result2 == result2 then
			return result2
		end

		return 0
	end or fn
end

function AirKnock.leapOf(p)
	return fn(p)
end

local function fn2(_): nil
	return nil
end

local kickLegs = script.Parent:FindFirstChild("KickLegs")

if kickLegs and kickLegs:IsA("ModuleScript") then
	local success, result = pcall(require, kickLegs)
	fn2 = success and type(result) == "table" and type(result.spin) == "function" and function(p)
		local success2, result2 = pcall(result.spin, p)

		if not success2 or typeof(result2) ~= "Vector3" or result2.Magnitude ~= result2.Magnitude then
			return nil
		end

		local maxSpin = Tuning.KickFall.MaxSpin

		if maxSpin < result2.Magnitude then
			return result2.Unit * maxSpin
		end

		return result2
	end or fn2
end

local function emoteAirOf(p) -- 3 equivalent calls inferred from this helper
	local emoteAir = p and p.emoteAir

	if type(emoteAir) == "table" and type(emoteAir.lift) == "number" and emoteAir.lift == emoteAir.lift then
		return emoteAir
	end

	return nil
end

local function liftOf(p) -- 2 equivalent calls inferred from this helper
	local v = fn(p)
	local emoteAir = emoteAirOf(p) -- inferred equivalent call

	if emoteAir and v < emoteAir.lift then
		return (math.min(emoteAir.lift, 12))
	end

	return v
end

local function spinFor(anim) -- 2 equivalent calls inferred from this helper
	local emoteAir = emoteAirOf(anim) -- inferred equivalent call
	local spin = emoteAir and emoteAir.spin

	if typeof(spin) ~= "Vector3" or spin.Magnitude ~= spin.Magnitude then
		return fn2(anim)
	end

	local maxSpin = Tuning.KickFall.MaxSpin

	if maxSpin < spin.Magnitude then
		return spin.Unit * maxSpin
	end

	return spin
end

local v = nil

local kickLegs2 = script.Parent:FindFirstChild("KickLegs")

if kickLegs2 and kickLegs2:IsA("ModuleScript") then
	local success, result = pcall(require, kickLegs2)

	if success and type(result) == "table" then
		v = result
	end
end

local function divingOf(anim) -- 1 equivalent call inferred from this helper
	local diving = v and v.diving

	if type(diving) ~= "function" then
		return false
	end

	local success, result = pcall(diving, anim)
	return success and result == true
end

local function partsMeet(items, root, vector3: Vector3, p: number, p2: number, p3: number): boolean
	for _, item in items do
		if item == root then
			continue
		end

		local size = item.Size
		local cframe = item.CFrame
		local v2, v3, v4

		if size.X >= size.Y and size.X >= size.Z then
			v2 = cframe.RightVector * (size.X * 0.5)
			v3 = size.Y
			v4 = size.Z
		elseif size.Y >= size.Z then
			v2 = cframe.UpVector * (size.Y * 0.5)
			v3 = size.X
			v4 = size.Z
		else
			v2 = cframe.LookVector * (size.Z * 0.5)
			v3 = size.X
			v4 = size.Y
		end

		local v5 = (v3 + v4) * 0.25
		local v6 = v2.Unit * math.max(v2.Magnitude - v5, 0)
		local v7 = cframe.Position - v6
		local v8 = v6 * 2

		local vector3_2 = Vector3.new(v8.X, 0, v8.Z)
		local vector3_3 = Vector3.new(vector3.X - v7.X, 0, vector3.Z - v7.Z)
		local dot = vector3_2:Dot(vector3_2)

		for _, v9 in { not (dot > 1e-6) and 0.5 or math.clamp(vector3_3:Dot(vector3_2) / dot, 0, 1), 0, 1 } do
			local v10 = v7 + v8 * v9
			local y = v10.Y

			if
				p2 - v5 <= y
				and y <= p3 + v5
				and Vector3.new(vector3.X - v10.X, 0, vector3.Z - v10.Z).Magnitude <= p + v5
			then
				return true
			end
		end
	end

	return false
end

function AirKnock.new(anim, animators)
	local object = setmetatable({}, AirKnock)
	object.anim = anim
	object.model = anim.model
	object.root = anim.root
	object.animators = animators
	object.seen = {}
	object.own = nil
	object.query = OverlapParams.new()
	object.query.FilterType = Enum.RaycastFilterType.Include

	object.query.CollisionGroup = "Default"
	object.query.RespectCanCollide = false
	return object
end

local function track(state, lift: number, time: number)
	if not state then
		return { lift = lift, t = time, vy = 0, closing = {} }
	end

	local v2 = time - state.t

	if v2 > 0.0001 then
		state.vy = not (v2 < 0.2) and 0 or (lift - state.lift) / v2
		state.lift = lift
		state.t = time
	end

	return state
end

local function closing(p, time: number, p2: number, vector3: Vector3)
	local closing2 = p.closing
	table.insert(closing2, { t = time, c = p2, v = vector3 })
	local window = Tuning.AirKnock.Window

	while #closing2 > 0 and window < time - closing2[1].t do
		table.remove(closing2, 1)
	end

	local v2 = -1e999

	for _, v3 in closing2 do
		if not (v2 < v3.c) then
			continue
		end

		v2 = v3.c
		vector3 = v3.v
	end

	return v2, vector3
end

local function bodyParts(p) -- 4 equivalent calls inferred from this helper
	return p.skeleton.parts
end

function AirKnock:step()
	local airKnock = Tuning.AirKnock
	local anim = self.anim
	local model = self.model
	local root = self.root
	local time = anim.time
	local bodyState = model:GetAttribute("BodyState")

	if (bodyState == nil or bodyState == "Animated") and root.Parent then
		local lift = liftOf(anim) -- inferred equivalent call
		local emoteAir = emoteAirOf(anim) -- inferred equivalent call
		local v2

		if emoteAir and type(emoteAir.speed) == "number" then
			v2 = math.min(emoteAir.speed, airKnock.Speed)
		else
			v2 = airKnock.Speed
		end

		local own = track(self.own, lift, time)
		self.own = own
		local front = divingOf(anim) -- inferred equivalent call
		local v3 = airKnock.AirMin < lift or front

		local pelvisHeight = anim.m.pelvisHeight
		local position = root.Position
		local v4 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
		local collider = model:FindFirstChild("Collider")
		local v5 = not (collider and collider:IsA("BasePart")) and 1.05 or collider.Size.Y / 2
		local v6 = position.Y - pelvisHeight + lift
		local v7 = position.Y + airKnock.HeadAbove + lift
		local v8 = 0
		local result = nil

		for k in self.seen do
			if self.animators[k] == nil or not k.Parent then
				self.seen[k] = nil
			end
		end

		for k, animator in self.animators do
			if not (k ~= model and k.Parent) then
				continue
			end

			local root2 = k:FindFirstChild("Root")

			if not (root2 and root2:IsA("BasePart")) then
				continue
			end

			local rel2 = flat(position - root2.Position) -- inferred equivalent call

			if rel2.Magnitude > airKnock.Near + airKnock.Jump then
				self.seen[k] = nil
			else
				local lift2 = liftOf(animator) -- inferred equivalent call
				local v9 = track(self.seen[k], lift2, time)
				self.seen[k] = v9

				local rel = v9.rel
				v9.rel = rel2
				local v10

				if rel and (rel2 - rel).Magnitude <= airKnock.Jump then
					local vector = rel2 - rel
					local dot = vector:Dot(vector)

					if dot > 1e-6 then
						v10 = rel + vector * math.clamp(-rel:Dot(vector) / dot, 0, 1)

						if not (v10.Magnitude < rel2.Magnitude) then
							v10 = rel2
						end
					else
						v10 = rel2
					end
				else
					v10 = rel2
					rel = nil
				end

				local bodyState2 = k:GetAttribute("BodyState")
				local v11 = bodyState2 == nil or bodyState2 == "Animated"
				local unit

				if rel2.Magnitude > 0.001 then
					unit = rel2.Unit
				else
					unit = flat(root.CFrame.LookVector).Unit -- inferred equivalent call
				end

				local v12, v13

				if v11 then
					v12, v13 = closing(v9, time, (flat(root2.AssemblyLinearVelocity) - v4):Dot(unit), v4) -- inferred equivalent call
				else
					v13 = v4
					v12 = 0
				end

				if not (v10.Magnitude > airKnock.Near + (not front and 0 or airKnock.DiveAhead)) and v3 then
					if v11 then
						local collider2 = k:FindFirstChild("Collider")
						local v14 = not (collider2 and collider2:IsA("BasePart")) and 1.05 or collider2.Size.Y / 2
						local v15 = v5 + v14
						local v16

						if rel and v10.Magnitude < v15 and v15 <= rel.Magnitude then
							local vector = rel2 - rel
							local dot = vector:Dot(vector)
							local v17 = 2 * rel:Dot(vector)
							local v18 = v17 * v17 - 4 * dot * (rel:Dot(rel) - v15 * v15)

							if dot > 1e-6 and v18 >= 0 then
								v16 = rel + vector * math.clamp((-v17 - math.sqrt(v18)) / (2 * dot), 0, 1)
							else
								v16 = v10
							end
						else
							v16 = v10
						end

						if v16.Magnitude > 0.001 then
							unit = v16.Unit
						end

						local v17

						if animator.m then
							v17 = animator.m.pelvisHeight or pelvisHeight
						else
							v17 = pelvisHeight
						end

						local v18 = root2.Position.Y - v17 + lift2
						local v19 = root2.Position.Y + airKnock.HeadAbove + lift2
						local v20

						if v10.Magnitude <= v15 + airKnock.Reach and v6 <= v19 then
							v20 = v18 <= v7
						else
							v20 = false
						end

						if not v20 then
							local vector3 = Vector3.new(position.X - v16.X, 0, position.Z - v16.Z)
							v20 = partsMeet(bodyParts(anim), root, vector3, v14 + airKnock.Reach, v18, v19) -- inferred equivalent call
						end

						if v20 and not (v12 < v2 or v12 <= v8) then
							local vector3 = Vector3.new(position.X - v16.X, root2.Position.Y, position.Z - v16.Z)
							local v21 = 1e999
							local v22 = nil

							for _, v23 in bodyParts(anim) do -- inferred equivalent call
								if v23 == root then
									continue
								end

								local position2 = v23.Position
								local v24 = math.max(v18 - position2.Y, position2.Y - v19, 0)
								local v25 = flat(position2 - vector3).Magnitude + v24 -- inferred equivalent call

								if not (v25 < v21) then
									continue
								end

								v22 = v23
								v21 = v25
							end

							if v22 then
								local v23 = flat(vector3 - v22.Position) -- inferred equivalent call
								local v24 = math.min(v22.Size.X, v22.Size.Z) * 0.5
								local point = v22.Position + (not (v23.Magnitude > 0.001) and Vector3.new(0, 0, 0) or v23.Unit * math.min(v24, v23.Magnitude))
								local v25

								if airKnock.AirMin < lift2 then
									v25 = airKnock.ShareAir
								else
									v25 = airKnock.Share
								end

								local carry = v13 - v4 + Vector3.new(0, own.vy, 0)
								result = {
									by = k,
									dv = unit * v12 * v25,
									point = point,
									carry = carry,
									lift = lift,
									spin = 0,
									front = 0
								}
								result.spin = spinFor(anim) -- inferred equivalent call
								result.front = front
								v8 = v12
							end
						end
					else
						local filterDescendantsInstances = {}

						for _, v14 in bodyParts(animator) do -- inferred equivalent call
							if v14 ~= root2 then
								table.insert(filterDescendantsInstances, v14)
							end
						end

						self.query.FilterDescendantsInstances = filterDescendantsInstances
						local v14 = nil

						for _, mine in bodyParts(anim) do -- inferred equivalent call
							if mine == root then
								continue
							end

							for _, theirs in workspace:GetPartsInPart(mine, self.query) do
								local v15 = mine.Position - theirs.Position
								local v16 = not (v15.Magnitude > 0.001) and Vector3.new(0, 1, 0) or v15.Unit
								local dot = (theirs.AssemblyLinearVelocity - (v4 + Vector3.new(0, own.vy, 0))):Dot(v16)

								if not v14 or v14.c < dot then
									v14 = { c = dot, mine = mine, theirs = theirs, n = v16 }
								end
							end
						end

						if v14 then
							local v15 = closing(v9, time, v14.c, v4)

							if v2 <= v15 and v8 < v15 then
								local point = (v14.mine.Position + v14.theirs.Position) * 0.5
								result = {
									by = k,
									dv = v14.n * v15 * airKnock.ShareAir,
									point = point,
									carry = Vector3.new(0, own.vy, 0),
									lift = lift,
									spin = 0,
									front = 0
								}
								result.spin = spinFor(anim) -- inferred equivalent call
								result.front = front
								v8 = v15
							end
						end
					end
				end
			end
		end

		return result
	end

	self.own = nil
	table.clear(self.seen)
	return nil
end

function AirKnock.destroy(p)
	table.clear(p.seen)
end

return AirKnock