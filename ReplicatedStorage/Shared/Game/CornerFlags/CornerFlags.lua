local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Component = require(Shared:WaitForChild("Component"))
local Trove = require(Shared:WaitForChild("Trove"))
local PoleSim = require(script.Parent:WaitForChild("PoleSim"))
local FlagCloth = require(script.Parent:WaitForChild("FlagCloth"))
local FlagMesh = require(script.Parent:WaitForChild("FlagMesh"))

local isClient = RunService:IsClient()

local v = { MannequinBody = true, MannequinRagdoll = true }

local function worldCount(tag: string)
	local count = 0

	for _, v2 in CollectionService:GetTagged(tag) do
		if v2:IsDescendantOf(workspace) then
			count += 1
		end
	end

	return count
end

local function worldBall()
	for _, part in CollectionService:GetTagged("SoccerBall") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			return part
		end
	end

	return nil
end

local v2 = Component.new({
	Tag = "SoccerCornerFlags",
	Ancestors = { workspace }
})

v2.POLE_HEIGHT = 1.5
v2.POLE_RADIUS = 0.02
v2.POLE_MASS_PER_LENGTH = 0.5
v2.POLE_FREQUENCY = 3

v2.POLE_DAMPING = 0.04
v2.FLAG_WIDTH = 0.42
v2.FLAG_BOTTOM = 1.18
v2.FLAG_TOP = 1.48
v2.CLOTH_THICKNESS = 0.0015

v2.FLAG_TEXTURE = "rbxassetid://121682497812678"
v2.WIND = Vector3.new(2.6, 0, 1.5)
v2.GUSTINESS = 0.45
v2.BALL_RESTITUTION = 0.5
v2.BALL_FRICTION = 0.2
v2.WAKE_RANGE = 14
v2.SIM_RANGE = 280
v2.NEAR_RANGE = 90
v2.FAR_RANGE = 170
v2.SETTLE_TIME = 2
v2.DRAW_EPSILON = 0.002
v2.MAX_LEAN_FORCE = 150
v2.MAX_LIMB_FORCE = 300

v2.LIMB_IMPACT_FORCE = 1000

v2.NET_WAIT = 5
v2.Driven = false
v2.BallPosition = nil

local function attr(instance, attributeName: string, p) -- 3 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if typeof(attribute) == typeof(p) then attribute else p
end

local function simulates(part): boolean -- 1 equivalent call inferred from this helper
	if part.Anchored or part.AssemblyRootPart ~= nil and part.AssemblyRootPart.Anchored then
		return false
	end

	if isClient then
		return part.ReceiveAge == 0
	end

	return part:GetNetworkOwner() == nil
end

function v2:Construct()
	self.trove = Trove.new()
end

function v2:Start()
	local instance = self.Instance
	local size = instance.Size
	local v3 = size.Y / v2.POLE_HEIGHT
	local v4 = 1 / v3
	self.S = v3
	self.M = v4
	local poleRadius = v2.POLE_RADIUS * v3
	self.poleRadius = poleRadius
	local v5 = {
		length = v2.POLE_HEIGHT,
		massPerLength = v2.POLE_MASS_PER_LENGTH,
		frequency = attr(instance, "PoleFrequency", v2.POLE_FREQUENCY), -- inferred equivalent call
		damping = v2.POLE_DAMPING
	}

	self.flags = {}
	local count = 0

	for _, v6 in { -1, 1 } do
		for _, v7 in { -1, 1 } do
			count += 1
			local pointToWorldSpace = instance.CFrame:PointToWorldSpace((Vector3.new(
				v6 * (size.X / 2 - poleRadius),
				-size.Y / 2,
				v7 * (size.Z / 2 - poleRadius)
			)))

			local v8 = instance.CFrame.ZVector * -v7
			local unit = Vector3.new(v8.X, 0, v8.Z).Unit
			local pole = PoleSim.new(v5)
			local v9 = {
				k = count,
				foot = pointToWorldSpace,
				dir = unit,
				pole = pole,
				seed = count * 17.3,
				drawn = nil
			}

			if isClient then
				v9.cloth = FlagCloth.new(pole, unit, v2.FLAG_WIDTH, v2.FLAG_BOTTOM, v2.FLAG_TOP, v2.POLE_RADIUS)
			end

			table.insert(self.flags, v9)
		end
	end

	self.limbCache = setmetatable({}, { __mode = "k" })

	if isClient then
		local v6 = workspace:GetServerTimeNow() - v2.SETTLE_TIME

		for _, flag in self.flags do
			flag.since = 0

			for i = 1, math.round(v2.SETTLE_TIME * 60) do
				flag.cloth:step(1 / 60, self:windFor(flag, v6 + i / 60), {})
			end
		end

		local total = 0

		while total < v2.NET_WAIT do
			local count2 = 0

			for _, child in workspace:GetChildren() do
				if child.Name == "RopeNetLive" then
					count2 += 1
				end
			end

			if worldCount("SoccerGoalFrame") <= count2 then
				break
			end

			total += task.wait(0.1)
		end

		self:buildParts(instance)
	end
end

function v2:buildParts(instance)
	local part = instance.Parent and instance.Parent:FindFirstChild(instance:GetAttribute("FlagsName") or "")
	local color

	if part and part:IsA("BasePart") then
		color = part.Color
	else
		color = Color3.fromRGB(250, 150, 20)
	end

	local y = instance.Size.Y
	local total = Vector3.new(0, 0, 0)

	for _, flag in self.flags do
		total += flag.foot / #self.flags
	end

	local origin = total + Vector3.new(0, y / 2, 0)
	local v3 = Vector3.new(0, 0, 0)

	for _, flag in self.flags do
		v3 = v3:Max((flag.foot - origin):Abs())
	end

	local vector3 = Vector3.new(v3.X + y * 1.3, y * 0.6, v3.Z + y * 1.3)
	self.origin = origin
	local mesh = FlagMesh.new({
		flags = #self.flags,
		polePoints = PoleSim.SAMPLES + 1,
		radius = self.poleRadius,
		cols = FlagCloth.COLS,
		rows = FlagCloth.ROWS,
		tris = self.flags[1].cloth.tris,
		half = vector3,
		poleColor = instance.Color,
		clothColor = color
	})
	local v4

	if mesh then
		self.mesh = mesh

		for _, flag in self.flags do
			self:drawFlag(flag, true)
		end

		v4 = FlagMesh.newPart(mesh, "CornerFlagsLive")
	end

	if v4 then
		self.trove:Add(mesh.em, "Destroy")

		v4.Color = Color3.new(1, 1, 1)
		v4.Material = instance.Material
		v4.TextureContent = Content.fromUri(v2.FLAG_TEXTURE)

		v4.CFrame = CFrame.new(origin)
		v4.Parent = workspace
		self.trove:Add(v4)

		for _, part2 in { instance, part } do
			if not (part2 and part2:IsA("BasePart")) then
				continue
			end

			part2.LocalTransparencyModifier = 1
			self.trove:Add(function()
				part2.LocalTransparencyModifier = 0
			end)
		end
	else
		warn("CornerFlags: no editable mesh on this device, the corner flags will not bend here")

		if mesh then
			mesh.em:Destroy()
		end

		self.mesh = nil

		for _, flag in self.flags do
			flag.cloth = nil
		end
	end
end

function v2.Stop(p)
	p.trove:Destroy()
end

function v2:limbsOf(folder)
	local v3 = self.limbCache[folder]

	if v3 and v3.at > os.clock() - 2 then
		return v3.parts
	end

	local parts = {}

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") and v[part.CollisionGroup] then
			table.insert(parts, part)
		end
	end

	self.limbCache[folder] = { at = os.clock(), parts = parts }
	return parts
end

local function limbShape(p) -- 2 equivalent calls inferred from this helper
	local halfSize = p.Size / 2
	local v3 = math.min(halfSize.X, halfSize.Y, halfSize.Z) * 0.9
	return halfSize - Vector3.new(1, 1, 1) * v3, v3
end

local function limbDistance(p, vector3: Vector3, p2: number, vector3_2: Vector3)
	local cframe = p.CFrame
	local pointToObjectSpace = cframe:PointToObjectSpace(vector3_2)
	local v3 = pointToObjectSpace - pointToObjectSpace:Max(-vector3):Min(vector3)
	local magnitude = v3.Magnitude

	if magnitude > 1e-6 then
		return magnitude - p2, cframe:VectorToWorldSpace(v3 / magnitude)
	end

	local v4 = vector3_2 - cframe.Position
	local vector3_3 = Vector3.new(v4.X, 0, v4.Z)
	local v5 = -p2

	if vector3_3.Magnitude > 1e-6 then
		return v5, vector3_3.Unit
	end

	return v5, Vector3.new(1, 0, 0)
end

function v2:sweepBall(p, vector3: Vector3, vector3_2: Vector3, p2: number, p3: number, p4: number)
	local points = p.pole.points
	local s = self.S
	local foot = p.foot
	local v3 = p4 + self.poleRadius
	local function gap(vector3_3: Vector3)
		local v4 = 1e999
		local v5 = Vector3.new(1, 0, 0)
		local v6 = 0

		for i = 1, #points - 1 do
			local v7 = foot + points[i] * s
			local vector = foot + points[i + 1] * s - v7
			local v8 = math.clamp((vector3_3 - v7):Dot(vector) / vector:Dot(vector), 0, 1)
			local v9 = vector3_3 - (v7 + vector * v8)
			local magnitude = v9.Magnitude

			if not (magnitude < v4) then
				continue
			end

			v5 = not (magnitude > 1e-6) and Vector3.new(1, 0, 0) or v9 / magnitude
			v6 = (i - 1 + v8) * p.pole.ds
			v4 = magnitude
		end

		return v4 - v3, v5, v6
	end

	local function at(p5) -- 4 equivalent calls inferred from this helper
		return vector3 + vector3_2 * p5 - Vector3.new(0, 1, 0) * (p2 * 0.5 * p5 * p5)
	end
	local v4, v5, v6 = gap(vector3)

	if v4 <= 0 then
		return 0, vector3, v5, v6, -v4
	end

	local v7 = math.clamp(math.ceil((at(p3) - vector3).Magnitude / 0.08), 1, 200) -- inferred equivalent call
	local v8 = 0

	for i = 1, v7 do
		local v9 = p3 * i / v7

		if gap(at(v9)) <= 0 then -- inferred equivalent call
			for _ = 1, 10 do
				local midpoint = (v8 + v9) / 2

				if gap(at(midpoint)) <= 0 then -- inferred equivalent call
					v9 = midpoint
				else
					v8 = midpoint
				end
			end

			local v10 = at(v8) -- inferred equivalent call
			local _, v11, v12 = gap(v10)
			return v8, v10, v11, v12, 0
		end

		v8 = v9
	end

	return nil
end

function v2:ballContact(p, instance, p2: number, flag: boolean)
	local v3 = instance.Size.X / 2
	local assemblyLinearVelocity = instance.AssemblyLinearVelocity
	local gravity = instance:GetAttribute("Gravity")

	if type(gravity) ~= "number" then
		gravity = workspace.Gravity
	end

	local sweepBall, v4, v5, v6, v7 = self:sweepBall(
		p,
		instance.Position,
		assemblyLinearVelocity,
		gravity,
		math.max(p2 * 1.25, 1 / 48),
		v3
	)

	if not sweepBall then
		return
	end

	local pole = p.pole
	local m = self.M
	local vector3 = Vector3.new(v5.X, 0, v5.Z)
	local dot = ((assemblyLinearVelocity - Vector3.new(0, 1, 0) * (gravity * sweepBall)) * m - pole:velocityAt(v6)):Dot(v5)
	local v8 = 1 / math.max(instance.AssemblyMass, 0.05)
	local v9 = pole:inverseMassAt(v6) * vector3:Dot(vector3)

	if v7 > 0 then
		local v10 = not flag and 1 or v9 / (v8 + v9)
		pole:push(v6, -vector3 * (v7 * m * v10))

		if flag then
			instance.CFrame += v5 * (v7 * (1 - v10))
		end
	end

	if dot >= 0 then
		return
	end

	local v10 = -(1 + (not (-dot > 1) and 0 or v2.BALL_RESTITUTION)) * dot / (v8 + v9)
	pole:applyImpulse(v6, -vector3 * v10)

	if not flag then
		return
	end

	local v11 = v5 * (v10 * v8 / m)
	local vector = assemblyLinearVelocity - Vector3.new(0, 1, 0) * (gravity * sweepBall)
	local assemblyAngularVelocity = instance.AssemblyAngularVelocity
	local v12 = -(vector - v5 * vector:Dot(v5) + assemblyAngularVelocity:Cross(-v5 * v3)) / 3.5
	local v13 = v2.BALL_FRICTION * v11.Magnitude

	if v13 < v12.Magnitude then
		v12 = v12.Unit * v13
	end

	if sweepBall > 0 then
		instance.CFrame = CFrame.new(v4 + v5 * 0.01) * instance.CFrame.Rotation
	end

	instance.AssemblyLinearVelocity = vector + v11 + v12
	instance.AssemblyAngularVelocity = assemblyAngularVelocity + (-v5 * v3):Cross(v12) / (0.4 * v3 * v3)
end

function v2:limbContacts(p, items, p2: number)
	local pole = p.pole
	local foot = p.foot
	local s = self.S
	local poleRadius = self.poleRadius
	local points = pole.points

	local v3 = v2.POLE_HEIGHT * s
	local result = {}

	local v4 = {}

	for _, item in items do
		for _, part in self:limbsOf(item) do
			local v5 = part.Position - foot
			local halfMagnitude = part.Size.Magnitude / 2

			if not (v5.Y < v3 + halfMagnitude and v5.Y > -halfMagnitude and Vector3.new(v5.X, 0, v5.Z).Magnitude < v3 * 1.3 + halfMagnitude) then
				continue
			end

			table.insert(result, part)
			local inner, rho = limbShape(part) -- inferred equivalent call

			for i = 2, #points do
				local v6 = foot + points[i] * s

				if limbDistance(part, inner, rho, v6) < poleRadius then
					table.insert(v4, {
						i = i,
						part = part,
						inner = inner,
						rho = rho,
						vel = part:GetVelocityAtPosition(v6) * self.M - pole:velocityAt((i - 1) * pole.ds)
					})
				end
			end
		end
	end

	if not (#v4 > 0) then
		return result
	end

	local ds = pole.ds

	for _ = 1, 3 do
		for _, v5 in v4 do
			local v6 = foot + pole.points[v5.i] * s
			local v7, v8 = limbDistance(v5.part, v5.inner, v5.rho, v6)
			local vector3 = Vector3.new(v8.X, 0, v8.Z)

			if not (v7 < poleRadius and vector3.Magnitude >= 0.3) then
				continue
			end

			local unit = vector3.Unit
			local v9 = math.min((poleRadius - v7) / vector3.Magnitude, poleRadius * 4 + 1)
			local v10 = v2.MAX_LIMB_FORCE + v2.LIMB_IMPACT_FORCE * math.max(v5.vel:Dot(unit), 0)
			pole:push((v5.i - 1) * ds, unit * (v9 * self.M), v10)
		end
	end

	local v5 = v4[1]

	for _, v6 in v4 do
		if v6.i > v5.i then
			v5 = v6
		end
	end

	if not simulates(v5.part) then -- inferred equivalent call
		return result
	end

	local v6 = (v5.i - 1) * ds
	local v7 = pole:displacementAt(v6) * -pole:stiffnessAt(v6)

	if v7.Magnitude > v2.MAX_LEAN_FORCE then
		v7 = v7.Unit * v2.MAX_LEAN_FORCE
	end

	v5.part:ApplyImpulseAtPosition(v7 * (p2 * s), foot + pole.points[v5.i] * s)

	return result
end

function v2:windFor(p, p2: number)
	local instance = self.Instance
	local v3 = attr(instance, "Wind", v2.WIND) -- inferred equivalent call
	local v4 = math.clamp(attr(instance, "Gustiness", v2.GUSTINESS), 0, 1) -- inferred equivalent call
	local magnitude = v3.Magnitude

	if magnitude < 0.001 then
		return function()
			return Vector3.new(0, 0, 0)
		end
	end

	local v5 = p2 % 7200
	local seed = p.seed
	local v6 = 1 + v4 * (1.4 * math.noise(v5 * 0.21, seed, 0.5) + 0.6 * math.noise(v5 * 0.83, seed, 3.7))
	local v7 = v4 * 0.9 * math.noise(v5 * 0.09, seed, 7.1)
	local v8 = CFrame.Angles(0, v7, 0):VectorToWorldSpace(v3) * math.max(v6, 0.1)
	local v9 = p.foot * self.M
	local v10 = v8 * v5
	local v11 = magnitude * v4 * 0.7
	return function(vector3: Vector3)
		local v12 = (v9 + vector3 - v10) * 2.2
		return v8 + Vector3.new(
			math.noise(v12.X, v12.Y, v12.Z + 11.3),
			0.5 * math.noise(v12.X + 5.1, v12.Y, v12.Z + 23.9),
			math.noise(v12.X + 9.7, v12.Y, v12.Z + 37.1)
		) * v11
	end
end

local function clothInterval(foot: Vector3, p: number): nil | number
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return 0
	end

	local v3 = foot + Vector3.new(0, p, 0)
	local magnitude = (v3 - currentCamera.CFrame.Position).Magnitude

	if v2.SIM_RANGE < magnitude then
		return nil
	end

	local _, v4 = currentCamera:WorldToViewportPoint(v3)

	if not v4 then
		local _, v5 = currentCamera:WorldToViewportPoint(foot)

		if not v5 then
			return nil
		end
	end

	if magnitude < v2.NEAR_RANGE then
		return 0
	end

	if magnitude < v2.FAR_RANGE then
		return 1 / 30
	end

	return 1 / 15
end

function v2:drawFlag(state, flag: boolean?, flag2: boolean?)
	local mesh = self.mesh

	if not mesh then
		return
	end

	local s = self.S
	local v3 = state.foot - self.origin
	local pole = state.pole
	local point = pole.points[#pole.points]

	if flag or not state.drawn or (point - state.drawn).Magnitude * s > v2.DRAW_EPSILON then
		state.drawn = point
		local v4 = table.create(#pole.points)

		for k, point2 in pole.points do
			v4[k] = v3 + point2 * s
		end

		FlagMesh.drawPole(mesh, state.k, v4, pole.tangents)
	end

	local cloth = state.cloth

	if cloth and not flag2 then
		local pos = cloth.pos
		local count = #pos
		local v4 = table.create(count, Vector3.new(0, 0, 0))

		for _, v5 in cloth.tris do
			local v6 = v5[1]
			local v7 = v5[2]
			local v8 = v5[3]
			local cross = (pos[v7] - pos[v6]):Cross(pos[v8] - pos[v6])
			v4[v6] += cross
			v4[v7] += cross
			v4[v8] += cross
		end

		local v5 = table.create(count)
		local v6 = v2.CLOTH_THICKNESS * s

		for i = 1, count do
			local magnitude = v4[i].Magnitude
			v4[i] = not (magnitude > 1e-12) and Vector3.new(0, 0, 0) or v4[i] / magnitude
			v5[i] = v3 + pos[i] * s
		end

		FlagMesh.drawCloth(mesh, state.k, v5, v4, v6)
	end
end

function v2:SteppedUpdate(p: number)
	if not self.flags then
		return
	end

	local v3 = math.min(p, 0.05)
	local v4 = worldBall()
	local v5

	if v4 == nil or v4.Anchored or v4.AssemblyRootPart ~= nil and v4.AssemblyRootPart.Anchored then
		v5 = false
	elseif isClient then
		v5 = v4.ReceiveAge == 0
	else
		v5 = v4:GetNetworkOwner() == nil
	end

	local driven = v2.Driven
	local v6

	if v4 then
		local ballPosition

		if driven then
			ballPosition = v2.BallPosition
		end

		if ballPosition then
			v6 = ballPosition() or v4.Position
		else
			v6 = v4.Position
		end
	end

	local WAKE_RANGE = v2.WAKE_RANGE
	local serverTimeNow = workspace:GetServerTimeNow()
	local v7 = v2.POLE_HEIGHT * self.S

	local v8 = {}

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		local primaryPart = model:IsA("Model")
			and model:IsDescendantOf(workspace)
			and (model.PrimaryPart or model:FindFirstChild("Pelvis"))

		if primaryPart and primaryPart:IsA("BasePart") then
			table.insert(v8, { model = model, at = primaryPart.Position })
		end
	end

	local localPlayer

	if isClient then
		localPlayer = Players.LocalPlayer
	end

	local v9

	if localPlayer == nil then
		v9 = false
	else
		v9 = localPlayer:GetAttribute("LowPerf") == true
	end

	local v10 = false

	for _, flag in self.flags do
		local foot = flag.foot
		local pole = flag.pole
		local v11

		if v4 and v6 then
			local v12 = v6 - foot

			if Vector3.new(v12.X, 0, v12.Z).Magnitude < WAKE_RANGE then
				v11 = v12.Y < v7 + WAKE_RANGE
			else
				v11 = false
			end

			if v11 and not driven then
				self:ballContact(flag, v4, v3, v5)
			end
		else
			v11 = false
		end

		pole:step(v3)

		local models = {}

		for _, v12 in v8 do
			local v13 = v12.at - foot

			if Vector3.new(v13.X, 0, v13.Z).Magnitude < WAKE_RANGE then
				table.insert(models, v12.model)
			end
		end

		local v12 = not (#models > 0) and {} or self:limbContacts(flag, models, v3)
		pole:finishPushes(v3)

		local cloth = flag.cloth
		local v13

		if cloth then
			v13 = clothInterval(foot, v7)
		end

		local v14 = 0

		if v13 then
			flag.since = math.min(flag.since + v3, 1 / 15)
			local v15 = v13 <= flag.since

			if v11 or #v12 > 0 or not v9 and v15 and (v13 == 0 or not v10 or flag.waited) then
				v14 = flag.since
				flag.since = 0
				flag.waited = false

				if v13 > 0 then
					v10 = true
				end
			elseif v15 then
				flag.waited = true
			end
		end

		if cloth and v14 > 0 then
			local m = self.M
			local v15 = {}

			if v11 then
				table.insert(v15, {
					sphere = true,
					center = (v6 - foot) * m,
					radius = v4.Size.X / 2 * m + 0.005
				})
			end

			for _, v16 in v12 do
				local v17, v18 = limbShape(v16) -- inferred equivalent call
				table.insert(v15, {
					sphere = false,
					cframe = CFrame.new((v16.Position - foot) * m) * v16.CFrame.Rotation,
					half = v17 * m,
					radius = v18 * m + 0.005
				})
			end

			local v16 = cloth:step(v14, self:windFor(flag, serverTimeNow), v15)
			pole:addForce((v2.FLAG_BOTTOM + v2.FLAG_TOP) / 2, v16)
			self:drawFlag(flag)
		elseif self.mesh and not pole.asleep and v13 then
			self:drawFlag(flag, false, true)
		end
	end
end

return v2