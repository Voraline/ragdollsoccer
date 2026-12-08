local Players = game:GetService("Players")

local Tuning = require(script.Parent:WaitForChild("Tuning"))
local BodyLook = require((script.Parent.Parent:WaitForChild("BodyLook")))

local RemoteBody = {}
RemoteBody.__index = RemoteBody

local v = { SurfaceAppearance = true, Decal = true, Texture = true, SpecialMesh = true }

local object = setmetatable({}, { __mode = "k" })

local object2 = setmetatable({}, { __mode = "k" })

local function easeOf(value: number) -- 3 equivalent calls inferred from this helper
	local ease = Tuning.Remote.Ease
	return (math.clamp(value, ease[1], ease[2]))
end

local raycastParams = RaycastParams.new()
raycastParams.RespectCanCollide = true
raycastParams.IgnoreWater = true

local function useFootQuery()
	return (pcall(function()
		raycastParams.CollisionGroup = "MannequinFootQuery"
	end))
end
pcall(function()
	raycastParams.CollisionGroup = "MannequinFootQuery"
end)

local function groundUnder(vector3: Vector3, p: number)
	if raycastParams.CollisionGroup == "MannequinFootQuery" or pcall(function()
		raycastParams.CollisionGroup = "MannequinFootQuery"
	end) then
		return workspace:Raycast(vector3 + Vector3.new(0, p, 0), Vector3.new(0, -p - 30, 0), raycastParams)
	end

	return nil
end

local function bottomOf(cframe: CFrame, size: Vector3) -- 4 equivalent calls inferred from this helper
	return cframe.Y - (math.abs(cframe.RightVector.Y) * size.X + math.abs(cframe.UpVector.Y) * size.Y + math.abs(cframe.LookVector.Y) * size.Z) * 0.5
end

local function copyOf(instance, parent)
	local children = {}

	for _, child in instance:GetChildren() do
		if v[child.ClassName] or not child.Archivable then
			continue
		end

		child.Archivable = false
		table.insert(children, child)
	end

	local success, result = pcall(instance.Clone, instance)

	for _, v2 in children do
		v2.Archivable = true
	end

	if not (success and result) then
		return nil
	end

	for _, child in result:GetChildren() do
		if not v[child.ClassName] then
			child:Destroy()
		end
	end

	for _, tag in result:GetTags() do
		result:RemoveTag(tag)
	end

	for k in result:GetAttributes() do
		result:SetAttribute(k, nil)
	end

	result.Anchored = true
	result.CanCollide = false
	result.CanTouch = false
	result.CanQuery = false
	result.LocalTransparencyModifier = 0
	result.Parent = parent
	return result
end

local function rotation(vector3: Vector3) -- 7 equivalent calls inferred from this helper
	local magnitude = vector3.Magnitude

	if magnitude < 1e-6 then
		return CFrame.identity
	end

	return (CFrame.fromAxisAngle(vector3 / magnitude, magnitude))
end

local function axisAngleOf(cframe: CFrame) -- 6 equivalent calls inferred from this helper
	local axisAngle, v2 = cframe:ToAxisAngle()

	if v2 > 3.141592653589793 then
		v2 -= 6.283185307179586
	end

	return axisAngle * v2
end

local function tornBy(sk)
	local maxMagnitude = 0

	for _, joint in sk.joints do
		maxMagnitude = math.max(
			maxMagnitude,
			((joint.parent.CFrame * joint.a0).Position - (joint.child.CFrame * joint.a1).Position).Magnitude
		)
	end

	return maxMagnitude
end

local function atRest(sk, q): boolean
	local restPose = Tuning.Remote.RestPose

	for _, joint in sk.joints do
		local v2 = q[joint.name]

		if v2 and restPose < axisAngleOf(v2).Magnitude then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function readSnap(data, p: number)
	local v2 = {}
	local assemblyAngularVelocities = {}

	for k, part in data.parts do
		v2[k] = part.CFrame.Rotation * data.restRotInv[k]
		assemblyAngularVelocities[k] = part.AssemblyAngularVelocity
	end

	local v3 = {}
	local v4 = {}

	for _, joint in data.joints do
		local cframe = v2[joint.parentName]
		v3[joint.name] = cframe:Inverse() * v2[joint.childName]
		v4[joint.name] = cframe:VectorToObjectSpace(assemblyAngularVelocities[joint.childName] - assemblyAngularVelocities[joint.parentName])
	end

	local part = data.parts[data.pelvisName]
	return {
		t = p,
		pelvis = part.CFrame,
		v = part:GetVelocityAtPosition(part.Position),
		spin = assemblyAngularVelocities[data.pelvisName],
		q = v3,
		w = v4
	}
end

local v2 = nil
local function fallAt(anim)
	if not v2 then
		local function fn(_): nil
			return nil
		end

		local kickLegs = script.Parent:FindFirstChild("KickLegs")

		if kickLegs and kickLegs:IsA("ModuleScript") then
			local success, result = pcall(require, kickLegs)
			fn = success and type(result) == "table" and type(result.fallAt) == "function" and function(p)
				local success2, result2 = pcall(result.fallAt, p)

				if success2 and type(result2) == "number" and result2 == result2 then
					return result2
				end

				return nil
			end or fn
		end

		v2 = fn
	end

	return v2(anim)
end

RemoteBody.fallAt = fallAt

function RemoteBody.new(anim, p: number, data)
	local remote = Tuning.Remote
	local object3 = setmetatable({}, RemoteBody)
	local skeleton = anim.skeleton
	object3.sk = skeleton
	object3.anim = anim
	object3.interval = remote.Interval
	object3.jitter = 0
	object3.delay = 0
	object3.startAt = p
	object3.lastArrival = nil
	object3.lastStamp = p

	object3.watch = {}

	object3.copies = {}
	object3.extras = {}

	object3.hidden = {}

	object3.settlePos = { x = Vector3.new(0, 0, 0), u = Vector3.new(0, 0, 0) }
	object3.settleRot = { x = Vector3.new(0, 0, 0), u = Vector3.new(0, 0, 0) }
	object3.settleQ = {}

	object3.handOverAt = nil
	object3.expectedPelvis = nil

	object3.upAt = nil

	local v3 = object[anim]
	object[anim] = nil
	local freshAt

	if v3 then
		freshAt = v3.at + easeOf(v3.age) -- inferred equivalent call
	end

	object3.freshAt = freshAt
	object3.freshBy = p + remote.FreshWait

	object3.rootHeld = skeleton.root.CFrame.UpVector.Y > 1 - remote.HeldUp
	object3.rootFreshAt = nil

	object3.readAt = p
	object3.heldAt = nil

	object3.leap = false

	object3.upright = nil

	local relay = Tuning.Relay
	local relaySettleUntil

	if relay and (anim.relayOn or anim.relayLeftAt and p - anim.relayLeftAt < relay.SettleWithin) then
		relaySettleUntil = p + relay.SettleFor
	end

	object3.relaySettleUntil = relaySettleUntil

	local lastPose = anim.lastPose
	local prevPose = anim.prevPose
	local v4 = object2[anim] == true
	object2[anim] = nil
	local v5

	if lastPose and p - anim.lastPoseAt < 0.1 then
		local part = skeleton.parts[skeleton.pelvisName]
		local v6 = {}
		local v7 = {}
		local v8 = anim.lastPoseAt - anim.prevPoseAt
		local v9

		if prevPose == nil or not (v8 > 0.001) then
			v9 = false
		else
			v9 = v8 < 0.1
		end

		for _, joint in skeleton.joints do
			local v10 = lastPose.q[joint.name] or CFrame.identity
			v6[joint.name] = v10
			local cframe = prevPose and prevPose.q[joint.name]
			local name = joint.name
			local v11

			if cframe and v9 then
				v11 = axisAngleOf(v10 * cframe:Inverse()) / v8 -- inferred equivalent call
			else
				v11 = Vector3.new(0, 0, 0)
			end

			v7[name] = v11
		end

		local v10 = part:GetVelocityAtPosition(part.Position)
		local spin = part.AssemblyAngularVelocity

		if prevPose and v9 then
			local v11 = v10.Magnitude + remote.StartSpeedOver
			local v12 = spin.Magnitude + remote.StartSpinOver
			v10 = (lastPose.pelvis.Position - prevPose.pelvis.Position) / v8
			spin = axisAngleOf(lastPose.pelvis.Rotation * prevPose.pelvis.Rotation:Inverse()) / v8 -- inferred equivalent call

			if v11 < v10.Magnitude then
				v10 = v10.Unit * v11
			end

			if v12 < spin.Magnitude then
				spin = spin.Unit * v12
			end
		end

		v5 = {
			t = anim.lastPoseAt,
			pelvis = lastPose.pelvis,
			v = v10,
			spin = spin,
			q = v6,
			w = v7
		}

		local position = lastPose.pelvis.Position
		local groundProbe = remote.GroundProbe
		local raycastResult

		if raycastParams.CollisionGroup == "MannequinFootQuery" or pcall(function()
			raycastParams.CollisionGroup = "MannequinFootQuery"
		end) then
			raycastResult = workspace:Raycast(
				position + Vector3.new(0, groundProbe, 0),
				Vector3.new(0, -groundProbe - 30, 0),
				raycastParams
			)
		end

		if raycastResult then
			local minValue = 1e999

			for k, v11 in skeleton:solve(lastPose) do
				local part2 = skeleton.parts[k]

				if part2 and part2 ~= skeleton.root and BodyLook.shown(part2) then
					minValue = math.min(minValue, bottomOf(v11, part2.Size)) -- inferred equivalent call
				end
			end

			object3.leap = minValue - raycastResult.Position.Y > remote.LeapGap
		end

		if fallAt(anim) ~= nil or v4 then
			object3.leap = true
		end
	else
		v5 = readSnap(skeleton, p)
	end

	if object3.leap and not Players:GetPlayerFromCharacter(anim.model) then
		object3.leap = false
	end

	object3.snaps = { v5 }

	for _, joint in skeleton.joints do
		object3.settleQ[joint.name] = { x = Vector3.new(0, 0, 0), u = Vector3.new(0, 0, 0) }
	end

	object3.drawn = { pelvis = v5.pelvis, q = table.clone(v5.q) }

	local model = anim.model
	local folder

	if data then
		folder = data.folder
	else
		folder = Instance.new("Model")
	end

	if data then
		local copies = data.copies
		local extras = data.extras
		local hidden = data.hidden
		object3.copies = copies
		object3.extras = extras
		object3.hidden = hidden
	else
		folder.Name = model.Name .. " (drawn)"
	end

	object3.folder = folder
	local looks

	if data then
		looks = data.looks
	elseif anim.relayLooks then
		looks = anim.lookGen
	end

	object3.looks = looks

	if data and data.spare then
		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				descendant.LocalTransparencyModifier = 0
			end
		end
	end

	local v6 = {}

	for k, part in skeleton.parts do
		if part == skeleton.root then
			continue
		end

		table.insert(object3.watch, { part = part, probe = nil, age = 0 })
		v6[part] = k

		if data or not BodyLook.shown(part) then
			continue
		end

		local v7 = copyOf(part, folder)

		if not v7 then
			continue
		end

		object3.copies[k] = v7
		object3.hidden[part] = true
	end

	for _, instance in data and {} or model:GetDescendants() do
		if not (instance:IsA("WeldConstraint") or instance:IsA("JointInstance")) then
			continue
		end

		local part0 = instance.Part0
		local part1 = instance.Part1

		for _, v7 in {
			{ part0, part1 },
			{ part1, part0 }
		} do
			local v8 = v7[1]
			local v9 = v7[2]
			local on = v9 and v6[v9]

			if not v8 or not v9 or not on or v6[v8] then
				continue
			end

			if not (v8.Transparency < 1 and object3.hidden[v8] == nil) then
				continue
			end

			local copy = copyOf(v8, folder)

			if not copy then
				continue
			end

			if BodyLook.isLook(v8) then
				copy:SetAttribute(BodyLook.ON_ATTR, on)
			end

			local objectSpace = v9.CFrame:ToObjectSpace(v8.CFrame)
			table.insert(object3.extras, { copy = copy, on = on, offset = objectSpace })
			object3.hidden[v8] = true
		end
	end

	object3:_draw(object3.drawn)
	folder.Parent = workspace

	for k in object3.hidden do
		k.LocalTransparencyModifier = 1
	end

	return object3
end

function RemoteBody:_stamp(lastArrival: number)
	local remote = Tuning.Remote
	local lastArrival2 = self.lastArrival

	if lastArrival2 and lastArrival - lastArrival2 < remote.SamePacket * self.interval then
		return self.lastStamp
	end

	self.lastArrival = lastArrival

	if lastArrival2 then
		local v3 = math.clamp(lastArrival - lastArrival2, remote.MinInterval, remote.MaxInterval)
		self.interval += (v3 - self.interval) * remote.Adapt
		self.jitter += (math.abs(v3 - self.interval) - self.jitter) * remote.Adapt
	end

	self.lastStamp = math.max(lastArrival, self.lastStamp + 0.001)
	return self.lastStamp
end

local function hermite(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number, p2: number)
	local v3 = vector3.Magnitude * Tuning.Remote.TangentLimit + 0.05
	local v4 = vector3_2 * p2
	local v5 = vector3_3 * p2

	if v3 < v4.Magnitude then
		v4 = v4.Unit * v3
	end

	if v3 < v5.Magnitude then
		v5 = v5.Unit * v3
	end

	local v6 = p * p
	local v7 = p * p * p
	return v4 * (v7 - v6 * 2 + p) + vector3 * (v7 * -2 + v6 * 3) + v5 * (v7 - v6)
end

local function turn(cframe: CFrame, cframe2: CFrame, vector3: Vector3, vector3_2: Vector3, p: number, p2: number) -- 2 equivalent calls inferred from this helper
	return rotation(hermite(axisAngleOf(cframe2 * cframe:Inverse()), vector3, vector3_2, p, p2)) * cframe -- inferred equivalent call
end

function RemoteBody:_sample(p: number, p2: number)
	local snaps = self.snaps
	local count = #snaps
	local snap = snaps[count]

	if snap.t <= p then
		local v3 = p2 * (1 - math.exp((snap.t - p) / p2))
		local v4 = {}

		for k, v5 in snap.q do
			v4[k] = rotation(snap.w[k] * v3) * v5 -- inferred equivalent call
		end

		local pelvis = snap.pelvis
		local v5 = snap.v * v3

		if self.leap and count == 1 then
			local v6 = p - snap.t
			v5 = Vector3.new(v5.X, snap.v.Y * v6 - 0.5 * workspace.Gravity * v6 * v6, v5.Z)
		end

		return {
			pelvis = CFrame.new(pelvis.Position + v5) * rotation(snap.spin * v3) * pelvis.Rotation, -- inferred equivalent call
			q = v4
		}
	end

	for i = count - 1, 1, -1 do
		local snap2 = snaps[i]

		if snap2.t <= p then
			local snap3 = snaps[i + 1]
			local v3 = snap3.t - snap2.t
			local v4 = not (v3 > 1e-6) and 1 or (p - snap2.t) / v3
			local v5 = {}

			for k, v6 in snap2.q do
				local v7 = snap3.q[k]

				if v7 then
					v6 = turn(v6, v7, snap2.w[k], snap3.w[k], v4, v3) -- inferred equivalent call
				end

				v5[k] = v6
			end

			local pelvis = snap2.pelvis
			local pelvis2 = snap3.pelvis
			local v6 = pelvis.Position + hermite(pelvis2.Position - pelvis.Position, snap2.v, snap3.v, v4, v3)
			return {
				pelvis = CFrame.new(v6) * turn(pelvis.Rotation, pelvis2.Rotation, snap2.spin, snap3.spin, v4, v3), -- inferred equivalent call
				q = v5
			}
		end
	end

	return { pelvis = snaps[1].pelvis, q = snaps[1].q }
end

local function settle(state, settle2: number, p: number, p2: number) -- 4 equivalent calls inferred from this helper
	local x = state.x
	local u = state.u
	local v3 = u + x * settle2
	state.x = (x + v3 * p2) * p
	state.u = (u - v3 * (settle2 * p2)) * p
end

function RemoteBody:_draw(p, flag: boolean?, p2: number?)
	local solve = self.sk:solve(p)
	local v3 = 0

	if not flag then
		p2 = p2 or self:_floor(p.pelvis.Position)
	end

	if p2 then
		local minValue = 1e999

		for k, copy in self.copies do
			local v4 = solve[k]

			if v4 then
				minValue = math.min(minValue, bottomOf(v4, copy.Size)) -- inferred equivalent call
			end
		end

		if minValue < p2 then
			v3 = p2 - minValue
		end
	end

	local vector3 = Vector3.new(0, v3, 0)

	local drawList = self.drawList

	if not drawList or self.drawListOf ~= self.copies then
		local pelvisName = self.sk.pelvisName
		drawList = {}

		for k, copy in self.copies do
			if not (copy.Transparency < 1 or k == "Head" or k == pelvisName) then
				continue
			end

			table.insert(drawList, k)
			table.insert(drawList, copy)
		end

		local copies = self.copies
		self.drawList = drawList
		self.drawListOf = copies
	end

	local bulkParts = self.bulkParts
	local bulkAt = self.bulkAt

	if bulkParts then
		table.clear(bulkParts)
		table.clear(bulkAt)
	else
		bulkParts = {}
		bulkAt = {}
		self.bulkParts = bulkParts
		self.bulkAt = bulkAt
	end

	for i = 1, #drawList, 2 do
		local v4 = solve[drawList[i]]

		if not v4 then
			continue
		end

		table.insert(bulkParts, drawList[i + 1])
		table.insert(bulkAt, v4 + vector3)
	end

	for _, extra in self.extras do
		local v4 = solve[extra.on]

		if not v4 then
			continue
		end

		table.insert(bulkParts, extra.copy)
		table.insert(bulkAt, (v4 + vector3) * extra.offset)
	end

	workspace:BulkMoveTo(bulkParts, bulkAt, Enum.BulkMoveMode.FireCFrameChanged)
	return v3
end

function RemoteBody:_floor(vector3: Vector3, p: number?)
	local groundProbe = Tuning.Remote.GroundProbe
	local raycastResult

	if raycastParams.CollisionGroup == "MannequinFootQuery" or pcall(function()
		raycastParams.CollisionGroup = "MannequinFootQuery"
	end) then
		raycastResult = workspace:Raycast(
			vector3 + Vector3.new(0, groundProbe, 0),
			Vector3.new(0, -groundProbe - 30, 0),
			raycastParams
		)
	end

	if not raycastResult then
		return nil
	end

	local minValue = 1e999

	for k in self.copies do
		local part = self.sk.parts[k]

		if part then
			minValue = math.min(minValue, bottomOf(part.CFrame, part.Size)) -- inferred equivalent call
		end
	end

	local y = raycastResult.Position.Y
	local v3 = y - math.clamp(y - minValue, 0, Tuning.Remote.GroundDip)

	if p then
		return (math.min(v3, (math.max(p, y - Tuning.Remote.GroundReach))))
	end

	return v3
end

function RemoteBody:_settled(p, p2: number)
	local v3 = {}

	for k, v4 in p.q do
		local v5 = self.settleQ[k]

		if v5 then
			v4 = rotation(v5.x * p2) * v4 -- inferred equivalent call
		end

		v3[k] = v4
	end

	return {
		pelvis = CFrame.new(p.pelvis.Position + self.settlePos.x) * rotation(self.settleRot.x * p2) * p.pelvis.Rotation, -- inferred equivalent call
		q = v3
	}
end

function RemoteBody:_lowest(p)
	local solve = self.sk:solve(p)
	local minValue = 1e999

	for k, copy in self.copies do
		local v3 = solve[k]

		if v3 then
			minValue = math.min(minValue, bottomOf(v3, copy.Size)) -- inferred equivalent call
		end
	end

	return minValue
end

function RemoteBody:_reach(p: number)
	local snaps = self.snaps
	local function lowOf(state) -- 3 equivalent calls inferred from this helper
		local low = state.low

		if low == nil then
			low = self:_lowest({ pelvis = state.pelvis, q = state.q })
			state.low = low
		end

		return low
	end

	for i = #snaps - 1, 1, -1 do
		if not (snaps[i].t <= p) then
			continue
		end

		local v3

		if snaps[i + 1].t <= p then
			local snap = snaps[i + 1]
			v3 = snap.low

			if v3 ~= nil then
				return v3
			end

			local lowest = self:_lowest({ pelvis = snap.pelvis, q = snap.q })
			snap.low = lowest

			return lowest
		end

		return (math.min(lowOf(snaps[i]), lowOf(snaps[i + 1]))) -- inferred equivalent call
	end

	return lowOf(snaps[1]) -- inferred equivalent call
end

function RemoteBody:step(readAt: number, p: number)
	local remote = Tuning.Remote

	local v3 = math.clamp(self.interval * remote.DelayIntervals + 2 * self.jitter, remote.MinDelay, remote.MaxDelay)
	local v4 = readAt - self.startAt

	if v4 < remote.StartTime then
		local v5 = v4 / remote.StartTime
		self.delay = v3 * v5 * v5 * (3 - 2 * v5)
	else
		self.delay += math.clamp(v3 - self.delay, -remote.DelayRate * p, remote.DelayRate * p)
	end

	local v5 = readAt - self.delay

	local settle2 = remote.Settle
	local v6 = math.exp(-settle2 * p)
	local settlePos = self.settlePos
	local y = settlePos.x.Y
	local y2 = settlePos.u.Y

	if self.relaySettleUntil and readAt < self.relaySettleUntil then
		local settle3 = Tuning.Relay.Settle
		settle(settlePos, settle3, math.exp(-settle3 * p), p) -- inferred equivalent call
	else
		settle(settlePos, settle2, v6, p) -- inferred equivalent call
	end

	if self.leap and y < 0 then
		local fallSettle = remote.FallSettle
		local v7 = y2 + y * fallSettle
		local v8 = math.exp(-fallSettle * p)
		settlePos.x = Vector3.new(settlePos.x.X, (y + v7 * p) * v8, settlePos.x.Z)
		settlePos.u = Vector3.new(settlePos.u.X, (y2 - v7 * (fallSettle * p)) * v8, settlePos.u.Z)
	end

	settle(self.settleRot, settle2, v6, p) -- inferred equivalent call

	for _, v7 in self.settleQ do
		settle(v7, settle2, v6, p) -- inferred equivalent call
	end

	local v7 = false

	for _, v8 in self.watch do
		local part = v8.part

		if not (part.Parent and self.upAt == nil) then
			continue
		end

		local assemblyRootPart = part.AssemblyRootPart or part
		local receiveAge = assemblyRootPart.ReceiveAge

		if assemblyRootPart == v8.probe then
			if receiveAge ~= v8.age then
				v8.age = receiveAge
				v7 = true

				if self.freshAt == nil and assemblyRootPart ~= self.sk.root then
					self.freshAt = readAt + easeOf(receiveAge) -- inferred equivalent call
				end
			end
		else
			v8.probe = assemblyRootPart
			v8.age = receiveAge
		end
	end

	if self.leap then
		local root = self.sk.root

		if self.rootHeld and self.rootFreshAt == nil and root.CFrame.UpVector.Y <= 1 - remote.HeldUp then
			self.rootFreshAt = readAt + easeOf(root.ReceiveAge) -- inferred equivalent call
		end

		if v7 or self.heldAt then
			local freshAt = self.freshAt or self.freshBy

			if self.rootHeld then
				freshAt = math.max(freshAt, self.rootFreshAt or self.freshBy)
			end

			if
				readAt < math.min(freshAt, self.startAt + remote.HoldMax)
				or tornBy(self.sk) > remote.Torn and readAt - self.readAt < remote.TornWait
			then
				local heldAt = if v7 then readAt else self.heldAt
				self.heldAt = heldAt
				v7 = false
			else
				v7 = v7 or true
			end
		end
	end

	local snaps = self.snaps
	local function maxOver() -- 3 equivalent calls inferred from this helper
		if #snaps > 1 then
			return remote.MaxExtrapolate
		end

		if self.leap then
			return self.interval + remote.FreshWait
		end

		return self.interval + remote.MaxExtrapolate
	end

	local v8

	if v7 then
		v8 = readSnap(self.sk, 0)
	end

	if v7 then
		self.heldAt = nil
	end

	if v8 and atRest(self.sk, v8.q) then
		v8 = nil
	end

	if v8 then
		local sample = self:_sample(v5, maxOver()) -- inferred equivalent call
		v8.t = self:_stamp(readAt)
		self.readAt = readAt

		if snaps[#snaps].t >= v8.t then
			snaps[#snaps] = v8
		else
			table.insert(snaps, v8)

			if #snaps > remote.Keep then
				table.remove(snaps, 1)
			end
		end

		local sample2 = self:_sample(v5, maxOver()) -- inferred equivalent call
		local settlePos2 = self.settlePos
		local settleRot = self.settleRot
		settlePos2.x += sample.pelvis.Position - sample2.pelvis.Position
		settleRot.x = axisAngleOf(rotation(settleRot.x) * sample.pelvis.Rotation * sample2.pelvis.Rotation:Inverse()) -- inferred equivalent call

		for k, v9 in self.settleQ do
			local v10 = sample.q[k]
			local cframe = sample2.q[k]

			if v10 and cframe then
				v9.x = axisAngleOf(rotation(v9.x) * v10 * cframe:Inverse()) -- inferred equivalent call
			end
		end
	end

	local sample = self:_sample(v5, maxOver()) -- inferred equivalent call
	local drawn = self:_settled(sample, 1)
	local floor = self:_floor(drawn.pelvis.Position, self:_reach(v5))
	local v9 = not floor and 0 or self:_lowest(drawn)

	if floor and v9 < floor then
		local lowest = self:_lowest(self:_settled(sample, 0))
		local v10 = v9 < lowest and 0 or 1

		if floor <= lowest then
			v10 = 0
			local v11 = 1

			for _ = 1, 4 do
				local v12 = (v10 + v11) * 0.5

				if self:_lowest(self:_settled(sample, v12)) < floor then
					v11 = v12
				else
					v10 = v12
				end
			end
		end

		if v10 < 1 then
			local function cut(state) -- 2 equivalent calls inferred from this helper
				state.x *= v10
				state.u *= v10
			end
			cut(self.settleRot) -- inferred equivalent call

			for _, v11 in self.settleQ do
				cut(v11) -- inferred equivalent call
			end

			drawn = self:_settled(sample, 1)
		end
	end

	local v10 = self:_draw(drawn, nil, floor)

	if v10 > 0 then
		drawn.pelvis += Vector3.new(0, v10, 0)
		local settlePos2 = self.settlePos

		if settlePos2.x.Y < 0 then
			settlePos2.x = Vector3.new(settlePos2.x.X, math.min(settlePos2.x.Y + v10, 0), settlePos2.x.Z)
		end

		if settlePos2.u.Y < 0 then
			settlePos2.u = Vector3.new(settlePos2.u.X, 0, settlePos2.u.Z)
		end
	end

	self.drawn = drawn
end

function RemoteBody.pose(p)
	return p.drawn
end

function RemoteBody:standing(flag: boolean, p: number): boolean
	if flag then
		self.upAt = nil
		return false
	end

	local remote = Tuning.Remote
	self.upAt = self.upAt or p
	return self.sk.root.CFrame.UpVector.Y > remote.Upright or p - self.upAt > remote.UprightWait
end

function RemoteBody:handOver(p, p2: number): boolean
	local remote = Tuning.Remote
	local expectedPelvis = self.expectedPelvis
	self.expectedPelvis = p.pelvis
	self.handOverAt = self.handOverAt or p2
	local part = self.sk.parts[self.sk.pelvisName]

	if not (expectedPelvis and (part.Position - expectedPelvis.Position).Magnitude < remote.ShowWithin or p2 - self.handOverAt > remote.ShowAfter) then
		self:_draw(p)
		return false
	end

	if self.keep then
		self.spared = self:spare()
	else
		self:destroy()
	end

	return true
end

function RemoteBody:waiting(at: number): boolean
	if self.switched then
		return false
	end

	local remote = Tuning.Remote
	local root = self.sk.root
	local v3 = root.CFrame.UpVector.Y < remote.Upright

	if not v3 then
		self.upright = {
			cf = root.CFrame,
			v = root.AssemblyLinearVelocity,
			w = root.AssemblyAngularVelocity
		}
	end

	local v4 = fallAt(self.anim)

	if v4 ~= nil then
		object2[self.anim] = true
	end

	local switched = self.seenAt ~= nil or (v3 or at - self.startAt > remote.SwitchWait)

	if object[self.anim] == nil then
		for _, v5 in self.watch do
			local part = v5.part
			local assemblyRootPart

			if part.Parent then
				assemblyRootPart = part.AssemblyRootPart or part
			end

			if not (assemblyRootPart and assemblyRootPart ~= root) then
				continue
			end

			local receiveAge = assemblyRootPart.ReceiveAge

			if assemblyRootPart == v5.probe then
				if receiveAge ~= v5.age then
					object[self.anim] = { at = at, age = receiveAge }
					switched = true
					break
				end
			else
				v5.probe = assemblyRootPart
				v5.age = receiveAge
			end
		end
	end

	if switched then
		self.seenAt = self.seenAt or at
		local upright = self.upright

		if v4 and self.anim.time < v4 and (upright or not v3) and at - self.seenAt < remote.KickHold then
			local anim = self.anim

			if not v3 then
				upright = nil
			end

			anim.heldRoot = upright
			return true
		end
	end

	self.anim.heldRoot = nil
	self.switched = switched
	return not switched
end

function RemoteBody:carry(drawn)
	self.handOverAt = nil
	self.expectedPelvis = nil
	self:_draw(drawn, true)
	self.drawn = drawn
end

function RemoteBody:release()
	local folder = self.folder

	if not (folder and folder.Parent) then
		return nil
	end

	self.folder = nil

	local v3 = {
		folder = folder,
		copies = self.copies,
		extras = self.extras,
		hidden = self.hidden,
		looks = self.looks
	}
	self.copies = {}
	self.extras = {}
	self.hidden = {}
	return v3
end

function RemoteBody:spare()
	local folder = self.folder
	local v3

	if folder and folder.Parent then
		self.folder = nil
		folder.Parent = nil
		v3 = {
			folder = folder,
			copies = self.copies,
			extras = self.extras,
			hidden = table.clone(self.hidden),
			looks = self.looks,
			spare = true
		}

		self.copies = {}
		self.extras = {}
	end

	self:destroy()
	return v3
end

function RemoteBody:destroy()
	if self.upright and self.anim.heldRoot == self.upright then
		self.anim.heldRoot = nil
	end

	local folder = self.folder

	if folder then
		self.folder = nil
		folder:Destroy()
	end

	local playerFromCharacter = Players:GetPlayerFromCharacter(self.sk.model)
	local localTransparencyModifier = playerFromCharacter
		and playerFromCharacter:GetAttribute("InTutorial") == true
		and 1
		or 0

	for k in self.hidden do
		k.LocalTransparencyModifier = localTransparencyModifier
	end

	table.clear(self.hidden)
end

return RemoteBody