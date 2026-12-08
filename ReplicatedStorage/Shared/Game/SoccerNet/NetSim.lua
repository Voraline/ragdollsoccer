local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local NetGeometry = require(script.Parent.NetGeometry)

local NetSim = {}
NetSim.__index = NetSim

NetSim.TENSION = 400
NetSim.CONTACT_DAMPING = 9
NetSim.FRICTION = 8
NetSim.REST_RELEASE = 0.1
NetSim.RELEASE = 0.02
NetSim.SLACK = 0.6
NetSim.STIFFNESS = 0.9

NetSim.PRETENSION = -0.4
NetSim.ITERATIONS = 3
NetSim.DAMPING = 0.95
NetSim.RESTORE = 60
NetSim.SWEEP_STEP = 0.4
NetSim.MAX_SWEEPS = 16
NetSim.WAKE_MARGIN = 5
NetSim.DRAW_EPSILON = 0.004

NetSim.FAR = 100
NetSim.FAR_HZ = 20

NetSim.SLOW = 8
NetSim.SLOW_HZ = 60

NetSim.LOW_HZ = 30

NetSim.RIM = 3.5 * NetGeometry.CELL

NetSim.BILLOW = 0.5
NetSim.BILLOW_FALLOFF = 1.5

NetSim.BILLOW_DRAW_IN = 0.35
NetSim.TOUCH = 0.05
NetSim.CARRY_SPEED = 8
NetSim.CONTAIN_SPEED = 40

local function solveRopes(rest, list, list2, list3, list4, p)
	for i = 1, #list do
		local item = list3[i]

		if item == 0 then
			continue
		end

		local item2 = list[i]
		local item3 = list2[i]
		local v = rest[item2]
		local v2 = rest[item3]
		local v3 = v2 - v
		local magnitude = v3.Magnitude
		local item4 = list4[i]

		if not (item4 < magnitude) then
			continue
		end

		local v4 = v3 * ((magnitude - item4) / magnitude * p)

		if item == 1 then
			rest[item2] = v + v4
			rest[item3] = v2 - v4
		elseif item == 2 then
			rest[item2] = v + v4 * 2
		else
			rest[item3] = v2 - v4 * 2
		end
	end
end

local function wake(data, p: number, p2: number?)
	data.dirty[p] = true
	local dlist = data.dlist
	local v = #dlist + 1
	local v2 = 1

	while v2 < v do
		local v3 = (v2 + v) // 2

		if dlist[v3] < p then
			v2 = v3 + 1
		else
			v = v3
		end
	end

	table.insert(dlist, v2, p)

	local lactive = data.lactive
	local alist = data.alist
	local count = 0

	for _, v3 in data.g.incident[p] do
		if lactive[v3] then
			continue
		end

		lactive[v3] = true
		local v4 = (v3 - 1) // 16 + 1
		data.blockActive[v4] += 1
		local v5 = #alist + 1
		local v6 = 1

		while v6 < v5 do
			local v7 = (v6 + v5) // 2

			if alist[v7] < v3 then
				v6 = v7 + 1
			else
				v5 = v7
			end
		end

		table.insert(alist, v6, v3)

		if p2 and v3 < p2 then
			count += 1
		end
	end

	return count
end

local function solveActive(state, pos, la, lb, mode, linkRest, p)
	local alist = state.alist
	local dirty = state.dirty
	local total = 1

	while total <= #alist do
		local v = alist[total]
		local v2 = la[v]
		local v3 = lb[v]
		local v4 = pos[v2]
		local v5 = pos[v3]
		local v6 = v5 - v4
		local magnitude = v6.Magnitude
		local v7 = linkRest[v]

		if v7 < magnitude then
			local v8 = mode[v]
			local v9 = v6 * ((magnitude - v7) / magnitude * p)

			if v8 == 1 then
				pos[v2] = v4 + v9
				pos[v3] = v5 - v9

				if not dirty[v2] then
					total += wake(state, v2, v)
				end

				if not dirty[v3] then
					total += wake(state, v3, v)
				end
			elseif v8 == 2 then
				pos[v2] = v4 + v9 * 2

				if not dirty[v2] then
					total += wake(state, v2, v)
				end
			else
				pos[v3] = v5 - v9 * 2

				if not dirty[v3] then
					total += wake(state, v3, v)
				end
			end
		end

		total += 1
	end
end

local v = nil
local function geometry()
	if v then
		return v
	end

	local v2 = NetGeometry.build()
	local count = #v2.rest
	local rest = v2.rest
	local pinned = v2.pinned
	local links = v2.links

	local count2 = #links
	local linkRest = table.create(count2)
	local la = table.create(count2)
	local lb = table.create(count2)
	local mode = table.create(count2)

	for k, link in links do
		local v3 = link[1]
		local v4 = link[2]
		la[k] = v3
		lb[k] = v4
		mode[k] = pinned[v3] and pinned[v4] and 0 or pinned[v4] and 2 or pinned[v3] and 3 or 1
		linkRest[k] = (rest[v3] - rest[v4]).Magnitude * (1 - NetSim.PRETENSION)
	end

	local free = {}

	for i = 1, count do
		if not pinned[i] then
			table.insert(free, i)
		end
	end

	v2.linkRest = linkRest
	v2.la = la
	v2.lb = lb
	v2.mode = mode
	v2.free = free

	local incident = table.create(count)

	for i = 1, count do
		incident[i] = {}
	end

	for i = 1, count2 do
		if mode[i] == 0 then
			continue
		end

		table.insert(incident[la[i]], i)
		table.insert(incident[lb[i]], i)
	end

	v2.incident = incident
	local clone = table.clone(rest)
	local v3 = NetSim.STIFFNESS * 0.5

	for _ = 1, 80 do
		for _, v4 in free do
			local v5 = rest[v4]
			local v6 = (v5 - clone[v4]) * 0.8
			clone[v4] = v5
			rest[v4] = v5 + v6
		end

		for _ = 1, NetSim.ITERATIONS do
			solveRopes(rest, la, lb, mode, linkRest, v3)
		end
	end

	local restMid = table.create(count2)

	for i = 1, count2 do
		if mode[i] ~= 0 then
			assert((rest[lb[i]] - rest[la[i]]).Magnitude < linkRest[i], "NetSim: a rope is taut in the hung net")
		end

		restMid[i] = (rest[la[i]] + rest[lb[i]]) * 0.5
	end

	v2.restMid = restMid

	local blockLo = {}
	local blockHi = {}

	for i = 1, count2 do
		local v4 = (i - 1) // 16 + 1
		local v5 = restMid[i]
		local v6

		if blockLo[v4] then
			v6 = blockLo[v4]:Min(v5)
		else
			v6 = v5
		end

		blockLo[v4] = v6

		if blockHi[v4] then
			v5 = blockHi[v4]:Max(v5)
		end

		blockHi[v4] = v5
	end

	v2.blockLo = blockLo
	v2.blockHi = blockHi

	local v4 = table.create(count)

	for i = 1, count do
		v4[i] = {}
	end

	for _, link in links do
		local v5 = link[1]
		local v6 = link[2]
		local magnitude = (rest[v5] - rest[v6]).Magnitude
		table.insert(v4[v5], { v6, magnitude })
		table.insert(v4[v6], { v5, magnitude })
	end

	local ropeDist = table.create(count, 1e999)
	local anchor = table.create(count, 0)
	local v5 = table.create(count, false)

	for i = 1, count do
		if not pinned[i] then
			continue
		end

		ropeDist[i] = 0
		anchor[i] = i
	end

	for _ = 1, count do
		local v6 = 1e999
		local v7 = 0

		for i = 1, count do
			if v5[i] or not (ropeDist[i] < v6) then
				continue
			end

			v6 = ropeDist[i]
			v7 = i
		end

		if v7 == 0 then
			break
		end

		v5[v7] = true

		for _, v8 in v4[v7] do
			local v9 = v8[1]
			local v10 = v8[2]

			if not (ropeDist[v7] + v10 < ropeDist[v9]) then
				continue
			end

			ropeDist[v9] = ropeDist[v7] + v10
			anchor[v9] = anchor[v7]
		end
	end

	v2.ropeDist = ropeDist
	v2.anchor = anchor

	local HALF_WIDTH = NetGeometry.HALF_WIDTH
	local top = NetGeometry.TOP
	local DEPTH_TOP = NetGeometry.DEPTH_TOP
	local DEPTH_BOTTOM = NetGeometry.DEPTH_BOTTOM
	local panel = table.create(count, 0)
	local knotN = table.create(count, Vector3.new(0, 0, 0))
	local across = table.create(count, 0)
	local along = table.create(count, 0)

	for k, link in links do
		for _, v6 in link do
			if pinned[v6] or panel[v6] ~= 0 then
				continue
			end

			local v7 = v2.linkNormal[k]
			local v8 = rest[v6]
			knotN[v6] = v7

			if math.abs(v7.Z) > 0.5 then
				panel[v6] = v7.Z > 0 and 1 or 2
				across[v6] = v8.X / (DEPTH_BOTTOM + (DEPTH_TOP - DEPTH_BOTTOM) * math.clamp(v8.Y / top, 0, 1))
				along[v6] = v8.Y / top
			elseif v7.Y > 0.5 then
				panel[v6] = 4
				across[v6] = (v8.Z + HALF_WIDTH) / (2 * HALF_WIDTH)
				along[v6] = v8.X / DEPTH_TOP
			else
				panel[v6] = 3
				across[v6] = (v8.Z + HALF_WIDTH) / (2 * HALF_WIDTH)
				along[v6] = v8.Y / top
			end
		end
	end

	v2.panel = panel
	v2.knotN = knotN
	v2.across = across
	v2.along = along
	v = v2
	return v2
end

NetSim.geometry = geometry

local function frameDistance(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	local HALF_WIDTH = NetGeometry.HALF_WIDTH
	local top = NetGeometry.TOP
	local v2 = math.clamp(vector3.Y, 0, top)
	return (math.min(
		math.min(
			(vector3 - Vector3.new(0, v2, HALF_WIDTH)).Magnitude,
			(vector3 - Vector3.new(0, v2, -HALF_WIDTH)).Magnitude
		),
		(vector3 - Vector3.new(0, top, (math.clamp(vector3.Z, -HALF_WIDTH, HALF_WIDTH)))).Magnitude
	))
end

local v2 = { "Rim", "Back", "Roof", "Sides" }
local function pieceOf(g, p: number, p2: number): number
	local cord = g.cords[p]
	local rest = g.rest

	if math.min(frameDistance(rest[cord[p2]]), frameDistance(rest[cord[p2 + 1]])) < NetSim.RIM then -- inferred equivalent call
		return 1
	end

	local v3 = g.cordNormal[p]

	if v3.X > 0.5 then
		return 2
	end

	return if v3.Y > 0.5 then 3 else 4
end

function NetSim.new(cf: CFrame, flag: boolean, value: number?)
	local v3 = geometry()
	local self = setmetatable({}, NetSim)
	self.cf = cf
	self.scale = value or 1
	self.g = v3
	local count = #v3.rest
	local pos = table.create(count)
	local prev = table.create(count)
	self.pos = pos
	self.prev = prev

	for i = 1, count do
		self.pos[i] = v3.rest[i]
		self.prev[i] = v3.rest[i]
	end

	self.frameEnd = table.clone(self.pos)

	self.dirty = table.create(count, false)
	self.dlist = {}
	self.lactive = table.create(#v3.la, false)
	self.alist = {}
	self.blockActive = table.create(#v3.blockLo, 0)

	self.tether = table.create(count, 0)

	for i = 1, count do
		if v3.pinned[i] then
			continue
		end

		local magnitude = (v3.rest[i] - v3.rest[v3.anchor[i]]).Magnitude
		self.tether[i] = math.max(magnitude, v3.ropeDist[i]) * (1 + NetSim.SLACK)
	end

	local bounds, v4 = NetGeometry.bounds(v3)
	local wakeMin = bounds - Vector3.new(1, 1, 1) * NetSim.WAKE_MARGIN
	local wakeMax = v4 + Vector3.new(1, 1, 1) * NetSim.WAKE_MARGIN
	self.wakeMin = wakeMin
	self.wakeMax = wakeMax
	self.asleep = true
	self.quiet = 0
	self.lastBall = nil

	if not flag then
		return self
	end

	self:makePieces(cf)

	self.drawCentre = cf:PointToWorldSpace((bounds + v4) / 2 * self.scale)
	self.drawRadius = ((v4 - bounds).Magnitude / 2 + NetSim.WAKE_MARGIN) * self.scale
	self.drawnAt = -1e999

	return self
end

local function fixSize(result)
	local vertices = result:GetVertices()
	local positions = table.create(#vertices)

	for k, vertex in vertices do
		positions[k] = result:GetPosition(vertex)
		result:SetPosition(vertex, (Vector3.new(k, 0, 0)))
	end

	local success, result2 = pcall(function()
		return AssetService:CreateEditableMeshAsync(Content.fromObject(result), { FixedSize = true })
	end)
	local v3

	if success then
		if result2 == nil then
			v3 = false
		else
			v3 = #result2:GetVertices() == #vertices
		end
	else
		v3 = success
	end

	if v3 then
		for k, vertex in vertices do
			local success2, position = pcall(result2.GetPosition, result2, vertex)

			if not success2 or math.abs(position.X - k) > 0.01 then
				v3 = false
				break
			end
		end
	end

	if success and result2 and not v3 then
		result2:Destroy()
	end

	if not v3 then
		result2 = result
	end

	for k, vertex in vertices do
		result2:SetPosition(vertex, positions[k])
	end

	if v3 then
		result:Destroy()
	end

	return result2
end

function NetSim:makePieces(cframe: CFrame)
	local g = self.g
	local rest = g.rest

	local knotVerts = table.create(#rest)
	local parts = {}
	local ems = {}

	local vids = {}
	local counts = {}
	local vpos = {}
	local v3 = nil

	for i = 1, #rest do
		knotVerts[i] = {}
	end

	local function fail(result)
		warn("RopeNet: could not make the live net here, the flat net stays:", result)

		for _, v4 in parts do
			v4:Destroy()
		end

		for _, v4 in ems do
			v4:Destroy()
		end
	end

	for k, v4 in v2 do
		local success, result = pcall(function()
			return AssetService:CreateEditableMesh()
		end)

		if not (success and result) then
			return fail(result)
		end

		local fillMesh, v5, v6 = NetGeometry.fillMesh(
			result,
			g,
			Vector3.new(0, 0, 0),
			function(p: number, p2: number): boolean
				return pieceOf(g, p, p2) == k
			end
		)

		if #fillMesh == 0 then
			result:Destroy()
		else
			table.insert(ems, result)

			local v7 = Vector3.new(1, 1, 1) * 1e999
			local v8 = Vector3.new(-1, -1, -1) * 1e999

			for k2 in fillMesh do
				local v9 = rest[v5[k2]] + v6[k2]
				v7 = v7:Min(v9)
				v8 = v8:Max(v9)
			end

			local midpoint = (v7 + v8) / 2

			for k2, v9 in fillMesh do
				result:SetPosition(v9, rest[v5[k2]] + v6[k2] - midpoint)
			end

			local v9 = fixSize(result)
			ems[#ems] = v9
			local count = #ems

			if k == 1 then
				v3 = count
			end

			for k2, v10 in fillMesh do
				table.insert(vids, v10)
				table.insert(counts, count)
				table.insert(vpos, v6[k2] - midpoint)

				table.insert(knotVerts[v5[k2]], #vids)
			end

			local success2, result2 = pcall(function()
				return AssetService:CreateMeshPartAsync(Content.fromObject(v9), {
					CollisionFidelity = Enum.CollisionFidelity.Box
				})
			end)

			if not (success2 and result2) then
				return fail(result2)
			end

			result2.Name = v4 == "Back" and "RopeNetLive" or "RopeNetLive" .. v4

			result2.Archivable = false
			result2.Anchored = true
			result2.CanCollide = false
			result2.CanQuery = false
			result2.CanTouch = false
			result2.CastShadow = false
			result2.Color = Color3.fromRGB(240, 240, 240)
			result2.Material = Enum.Material.SmoothPlastic
			result2.Size *= self.scale
			result2.CFrame = cframe * CFrame.new(midpoint * self.scale)
			table.insert(parts, result2)
		end
	end

	local rimOnly = table.create(#rest, false)

	for k, v4 in knotVerts do
		local v5 = #v4 > 0

		for _, v6 in v4 do
			if counts[v6] ~= v3 then
				v5 = false
				break
			end
		end

		rimOnly[k] = v5
	end

	self.ems = ems
	self.parts = parts
	self.vids = vids
	self.vpiece = counts
	self.vpos = vpos
	self.knotVerts = knotVerts
	self.rimOnly = rimOnly
	self.drawn = table.clone(self.pos)
end

function NetSim:destroy()
	local parts = self.parts
	local ems = self.ems
	self.parts = nil
	self.ems = nil

	if parts then
		for _, part in parts do
			part:Destroy()
		end
	end

	if ems then
		for _, em in ems do
			em:Destroy()
		end
	end
end

local function closestT(po: Vector3, po2: Vector3, vector3: Vector3) -- 1 equivalent call inferred from this helper
	local vector = po2 - po
	local dot = vector:Dot(vector)

	if dot < 1e-9 then
		return 0
	end

	return (math.clamp((vector3 - po):Dot(vector) / dot, 0, 1))
end

local v3 = math.sqrt((1 + NetSim.SLACK) ^ 2 - 1)

local function panelAt(i: number, vector3: Vector3)
	local HALF_WIDTH = NetGeometry.HALF_WIDTH
	local top = NetGeometry.TOP
	local DEPTH_TOP = NetGeometry.DEPTH_TOP
	local DEPTH_BOTTOM = NetGeometry.DEPTH_BOTTOM

	if i <= 2 then
		local v4 = i == 1 and 1 or -1
		local v5 = math.clamp(vector3.Y, 0, top)
		local v6 = DEPTH_BOTTOM + (DEPTH_TOP - DEPTH_BOTTOM) * v5 / top
		local v7 = math.clamp(vector3.X, 0, v6)
		return vector3.Z * v4 - HALF_WIDTH, Vector3.new(0, 0, v4), (math.min(v7, v6 - v7, v5, top - v5))
	elseif i == 3 then
		local vector3_2 = Vector3.new(DEPTH_TOP - DEPTH_BOTTOM, top, 0)
		local magnitude = vector3_2.Magnitude
		local v4 = Vector3.new(top, DEPTH_BOTTOM - DEPTH_TOP, 0) / magnitude
		local vector = vector3 - Vector3.new(DEPTH_BOTTOM, 0, 0)
		local v5 = math.clamp(vector:Dot(vector3_2) / magnitude, 0, magnitude)
		local v6 = math.min(math.abs(vector3.Z), HALF_WIDTH)
		return vector:Dot(v4), v4, (math.min(v5, magnitude - v5, HALF_WIDTH - v6))
	else
		local v4 = math.clamp(vector3.X, 0, DEPTH_TOP)
		local v5 = math.min(math.abs(vector3.Z), HALF_WIDTH)
		return vector3.Y - top, Vector3.new(0, 1, 0), (math.min(v4, DEPTH_TOP - v4, HALF_WIDTH - v5))
	end
end

local function insideGoal(vector3: Vector3): boolean -- 1 equivalent call inferred from this helper
	local v4 = NetGeometry.DEPTH_BOTTOM + (NetGeometry.DEPTH_TOP - NetGeometry.DEPTH_BOTTOM) * math.clamp(vector3.Y / NetGeometry.TOP, 0, 1)
	return vector3.X > 0
		and vector3.X < v4
		and vector3.Y < NetGeometry.TOP
		and math.abs(vector3.Z) < NetGeometry.HALF_WIDTH
end

local function belly(p: number, p2: number, BILLOW_FALLOFF: number) -- 2 equivalent calls inferred from this helper
	local v4

	if p <= p2 then
		v4 = p / p2
	else
		v4 = (1 - p) / (1 - p2)
	end

	return math.sin(1.5707963267948966 * math.clamp(v4, 0, 1)) ^ BILLOW_FALLOFF
end

function NetSim:billow()
	local g = self.g
	local pos = self.pos
	local rest = g.rest
	local free = g.free
	local panel = g.panel
	local knotN = g.knotN
	local across = g.across
	local along = g.along
	local result = self.billowExtra

	if not result then
		result = table.create(#pos, Vector3.new(0, 0, 0))
		self.billowExtra = result
		self.billowOut = table.create(#pos, 0)
	end

	local dlist = self.dlist
	local billowOut = self.billowOut

	local v4 = { 0, 0, 0, 0 }

	for _, v5 in dlist do
		local dot = (pos[v5] - rest[v5]):Dot(knotN[v5])
		billowOut[v5] = dot
		local v6 = panel[v5]

		if not (math.abs(dot) > math.abs(v4[v6])) then
			continue
		end

		v4[v6] = dot
	end

	local v5 = { 0, 0, 0, 0 }
	local v6 = { 0, 0, 0, 0 }
	local v7 = { 0, 0, 0, 0 }
	local v8 = {
		Vector3.new(0, 0, 0),
		Vector3.new(0, 0, 0),
		Vector3.new(0, 0, 0),
		Vector3.new(0, 0, 0)
	}

	for _, v9 in dlist do
		local v10 = panel[v9]
		local v11 = v4[v10]

		if v11 == 0 then
			continue
		end

		local v12 = billowOut[v9] / v11 - 0.7

		if not (v12 > 0) then
			continue
		end

		v5[v10] += v12
		v6[v10] += across[v9] * v12
		v7[v10] += along[v9] * v12
		v8[v10] += rest[v9] * v12
	end

	local billow = NetSim.BILLOW
	local BILLOW_FALLOFF = NetSim.BILLOW_FALLOFF

	for i = 1, 4 do
		local v9 = v5[i]
		v4[i] *= billow
		v6[i] = not (v9 > 0) and 0.5 or math.clamp(v6[i] / v9, 0.08, 0.92)
		v7[i] = not (v9 > 0) and 0.5 or math.clamp(v7[i] / v9, 0.08, 0.92)
		v8[i] = not (v9 > 0) and Vector3.new(0, 0, 0) or v8[i] / v9
	end

	local BILLOW_DRAW_IN = NetSim.BILLOW_DRAW_IN

	for _, v9 in free do
		local v10 = panel[v9]
		local v11 = v4[v10]
		local v12 = Vector3.new(0, 0, 0)

		if v11 ~= 0 then
			local v13 = v11 * belly(across[v9], v6[v10], BILLOW_FALLOFF) * belly(along[v9], v7[v10], BILLOW_FALLOFF) -- inferred equivalent call
			local v14 = billowOut[v9]

			if v11 > 0 and v14 < v13 or v11 < 0 and v13 < v14 then
				local v15 = knotN[v9]
				v12 = v15 * (v13 - v14)

				local vector = v8[v10] - rest[v9]
				local v16 = vector - v15 * vector:Dot(v15)
				local magnitude = v16.Magnitude

				if magnitude > 0.001 then
					v12 += v16 * (math.min(BILLOW_DRAW_IN * math.abs(v13 - v14), magnitude * 0.5) / magnitude)
				end
			end
		end

		result[v9] = v12
	end

	return result
end

local function redraw(object)
	object.drawPending = false
	local ems = object.ems

	if not ems then
		return
	end

	local pos = object.pos
	local vids = object.vids
	local vpiece = object.vpiece
	local vpos = object.vpos
	local knotVerts = object.knotVerts
	local drawn = object.drawn
	local DRAW_EPSILON = NetSim.DRAW_EPSILON
	local drawOffsets = object.drawOffsets
	local v4

	if NetSim.BILLOW > 0 then
		v4 = object:billow()
	end

	for i = 1, #pos do
		local po = pos[i]

		if drawOffsets then
			local drawOffset = drawOffsets[i]

			if drawOffset then
				po += drawOffset
			end
		end

		if v4 then
			po += v4[i]
		end

		local vector = po - drawn[i]
		local dot = vector:Dot(vector)

		if not (DRAW_EPSILON * DRAW_EPSILON < dot) then
			continue
		end

		drawn[i] = po

		for _, v5 in knotVerts[i] do
			ems[vpiece[v5]]:SetPosition(vids[v5], po + vpos[v5])
		end
	end
end

local function seen(state): boolean
	local currentCamera = workspace.CurrentCamera
	local drawCentre = state.drawCentre

	if not (currentCamera and drawCentre) then
		return true
	end

	local now = os.clock()
	local v4 = drawCentre - currentCamera.CFrame.Position
	local magnitude = v4.Magnitude

	if state.drawRadius < magnitude then
		local viewportSize = currentCamera.ViewportSize
		local v5 = math.tan(math.rad(currentCamera.FieldOfView) / 2)
		local v6 = v5 * viewportSize.X / math.max(viewportSize.Y, 1)

		if math.atan((math.sqrt(v6 * v6 + v5 * v5))) < math.acos((math.clamp(
			currentCamera.CFrame.LookVector:Dot(v4) / magnitude,
			-1,
			1
		))) - math.asin(state.drawRadius / magnitude) then
			return false
		end
	end

	local v5

	if NetSim.FAR < magnitude then
		v5 = NetSim.FAR_HZ
	elseif (state.drawSpeed or 0) < NetSim.SLOW then
		v5 = NetSim.SLOW_HZ
	end

	local localPlayer = Players.LocalPlayer

	if localPlayer and localPlayer:GetAttribute("LowPerf") == true then
		v5 = math.min(v5 or 1e999, NetSim.LOW_HZ)
	end

	if v5 and now - state.drawnAt < 0.8 / v5 then
		return false
	end

	state.drawnAt = now
	return true
end

function NetSim.draw(p)
	if p.drawPending and seen(p) then
		redraw(p)
	end
end

function NetSim:setDrawOffsets(drawOffsets)
	self.drawOffsets = drawOffsets
	redraw(self)
end

function NetSim:step(p: number, vector3: Vector3?, p2: number, vector3_2: Vector3?, value: number?, p3: number?, flag: boolean?)
	local cf = self.cf
	local scale = self.scale
	local v4

	if vector3 then
		v4 = cf:PointToObjectSpace(vector3) / scale or nil
	end

	local v5

	if vector3_2 then
		v5 = cf:VectorToObjectSpace(vector3_2) / scale or nil
	end

	local v6 = p2 / scale
	local v7

	if
		v4 == nil
		or not (v4.X > self.wakeMin.X and v4.X < self.wakeMax.X and v4.Y > self.wakeMin.Y and v4.Y < self.wakeMax.Y and v4.Z > self.wakeMin.Z)
	then
		v7 = false
	else
		v7 = v4.Z < self.wakeMax.Z
	end

	if v7 then
		local lastBall = self.lastBall

		if lastBall == nil or (v4 - lastBall).Magnitude > 10 then
			self.inGoal = insideGoal(v4) -- inferred equivalent call
		elseif lastBall.X <= 0 and v4.X > 0 then
			local lerped = lastBall:Lerp(v4, -lastBall.X / (v4.X - lastBall.X))

			if math.abs(lerped.Z) < NetGeometry.HALF_WIDTH and lerped.Y < NetGeometry.TOP then
				self.inGoal = true
			end
		elseif v4.X < -v6 then
			self.inGoal = false
		end

		self.side = self.inGoal and 1 or -1
	else
		self.side = nil
		self.inGoal = false
	end

	if self.asleep then
		local v8

		if self.sleptBall == nil then
			v8 = false
		else
			v8 = not v7
		end

		if v7 and not v8 then
			local v9 = not self.lastBall and 0 or (v4 - self.lastBall).Magnitude

			if self.sleptAt == nil or (v4 - self.sleptAt).Magnitude > 0.05 then
				local v10 = math.max(v6, NetGeometry.CELL * 0.75) + NetGeometry.CELL + v9 * 2 + 0.5
				local v11 = v10 * v10

				for _, po in self.pos do
					local vector = po - v4

					if vector:Dot(vector) < v11 then
						v8 = true
						break
					end
				end
			end
		end

		local v9

		if not (v8 or not (self.sleepHold and v7 and v5 and (v4 - self.sleptBall).Magnitude <= 0.05)) then
			v9 = v5 + Vector3.new(0, 1, 0) * (0.5 * (p3 or workspace.Gravity) / scale * p)

			if v9.Magnitude > 0.5 then
				v8 = true
			end
		end

		if v8 then
			self.asleep = false
			self.quiet = 0
		else
			self.lastBall = v4

			if not (self.sleepHold and v7 and (v4 - self.sleptBall).Magnitude <= 0.05) then
				return Vector3.new(0, 0, 0)
			end

			local v10 = self.sleepHold * p
			local v11 = value or 0

			if v9 and v11 > 0 and v11 < 1e999 then
				v10 -= v9 * v11
			end

			return cf:VectorToWorldSpace(v10) * scale
		end
	end

	local g = self.g
	local pos = self.pos
	local prev = self.prev
	local rest = g.rest
	local pinned = g.pinned
	local anchor = g.anchor
	local tether = self.tether
	local la = g.la
	local lb = g.lb
	local mode = g.mode
	local linkRest = g.linkRest
	local linkNormal = g.linkNormal
	local dirty = self.dirty
	local dlist = self.dlist
	local lactive = self.lactive
	local restMid = g.restMid
	local lastBall = self.lastBall or v4
	local magnitude = v4 and lastBall and (v4 - lastBall).Magnitude or 0

	local v8 = math.clamp(math.ceil(magnitude / NetSim.SWEEP_STEP), 1, NetSim.MAX_SWEEPS)
	local v9 = magnitude > 1.5 and 3 or magnitude > 0.4 and 2 or 1
	local v10 = math.min(p, 1 / 30) / v9
	local v11 = NetSim.DAMPING ^ (v10 * 120)
	local v12 = NetSim.RESTORE * v10 * v10
	local v13 = NetSim.STIFFNESS * 0.5

	local v14 = math.max(v6, NetGeometry.CELL * 0.75) + NetGeometry.CORD_RADIUS
	local v15 = {}
	local set = {}
	local held = self.held or {}
	local side = self.side or 1

	local v16 = {}

	if v4 and lastBall and v7 then
		local v17 = (lastBall + v4) * 0.5
		local v18 = magnitude * 0.5 + v14 + 4.5
		local v19 = v18 * v18
		local v20 = #la
		local blockLo = g.blockLo
		local blockHi = g.blockHi
		local blockActive = self.blockActive
		local x = v17.X
		local y = v17.Y
		local z = v17.Z

		for i = 1, #blockLo do
			if blockActive[i] == 0 then
				local v21 = blockLo[i]
				local v22 = blockHi[i]
				local v23 = math.clamp(x, v21.X, v22.X) - x
				local v24 = math.clamp(y, v21.Y, v22.Y) - y
				local v25 = math.clamp(z, v21.Z, v22.Z) - z
				local v26 = v23 * v23 + v24 * v24 + v25 * v25

				if v19 + 0.01 < v26 then
					continue
				end
			end

			for j = (i - 1) * 16 + 1, math.min(i * 16, v20) do
				local v21

				if lactive[j] then
					v21 = (pos[la[j]] + pos[lb[j]]) * 0.5
				else
					v21 = restMid[j]
				end

				local vector = v21 - v17

				if vector:Dot(vector) < v19 then
					table.insert(v16, j)
				end
			end
		end
	end

	local v17 = #v16 == 0 and 0 or v8

	local set2 = {}

	local v18 = v5 or not (v4 and lastBall) and Vector3.new(0, 0, 0) or (v4 - lastBall) / p
	local vector

	if v18.Magnitude * scale < NetSim.CARRY_SPEED then
		vector = v18 * v10
	else
		vector = nil
	end

	local function pushCords(vector3_3: Vector3, flag2: boolean, flag3: boolean)
		for _, v19 in v16 do
			if not (not flag3 or set2[v19]) then
				continue
			end

			local v20

			if lactive[v19] then
				v20 = (pos[la[v19]] + pos[lb[v19]]) * 0.5
			else
				v20 = restMid[v19]
			end

			if not ((v20 - vector3_3).Magnitude < v14 + linkRest[v19] + 3) then
				continue
			end

			local v21 = la[v19]
			local v22 = lb[v19]
			local po = pos[v21]
			local po2 = pos[v22]
			local v23 = closestT(po, po2, vector3_3) -- inferred equivalent call
			local vector2 = po:Lerp(po2, v23) - vector3_3
			local v24 = linkNormal[v19] * side
			local dot = vector2:Dot(v24)
			local v25 = vector2:Dot(vector2) - dot * dot

			local v26 = (held[v19] or set2[v19]) and 3
				or math.min(math.max((vector3_3 - lastBall):Dot(v24), 0) + v14, 3)

			local v27 = not (v25 < v14 * v14) and -1e999 or math.sqrt(v14 * v14 - v25)

			if not (dot < v27 + (not held[v19] and 0 or NetSim.TOUCH) and -v26 < dot) then
				continue
			end

			local v28 = v24 * math.max(v27 - dot, 0)
			local v29 = pinned[v21] and 0 or 1 - v23
			local v30 = pinned[v22] and 0 or v23

			local v31 = math.max(v29 * v29 + v30 * v30, 0.25)

			if not (v29 + v30 > 0.001) then
				continue
			end

			pos[v21] = po + v28 * (v29 / v31)
			pos[v22] = po2 + v28 * (v30 / v31)
			set2[v19] = true

			if not (pinned[v21] or dirty[v21]) then
				wake(self, v21)
			end

			if not (pinned[v22] or dirty[v22]) then
				wake(self, v22)
			end

			if vector then
				local v32 = math.max(vector:Dot(v24), 0)

				if not pinned[v21] then
					local v33 = (pos[v21] - prev[v21]):Dot(v24) - v32

					if v33 > 0 then
						prev[v21] += v24 * v33
					end
				end

				if not pinned[v22] then
					local v33 = (pos[v22] - prev[v22]):Dot(v24) - v32

					if v33 > 0 then
						prev[v22] += v24 * v33
					end
				end
			end

			if not flag2 then
				continue
			end

			set[v19] = true

			if v29 > 0 then
				v15[v21] = v24
			end

			if v30 > 0 then
				v15[v22] = v24
			end
		end
	end

	for i = 1, v9 do
		for _, v19 in dlist do
			local po = pos[v19]
			local v20 = (po - prev[v19]) * v11
			prev[v19] = po
			pos[v19] = po + v20 + (rest[v19] - po) * v12
		end

		local v19 = i * v17 // v9

		for j = (i - 1) * v17 // v9 + 1, v19 do
			pushCords(lastBall:Lerp(v4, j / v17), j == v17, false)
		end

		for _ = 1, NetSim.ITERATIONS do
			solveActive(self, pos, la, lb, mode, linkRest, v13)

			for _, v20 in dlist do
				local po = pos[anchor[v20]]
				local v21 = pos[v20] - po
				local magnitude2 = v21.Magnitude

				if tether[v20] < magnitude2 then
					pos[v20] = po + v21 * (tether[v20] / magnitude2)
				end
			end
		end

		if v19 > 0 then
			pushCords(lastBall:Lerp(v4, v19 / v17), v19 == v17, true)
		end
	end

	self.lastBall = v4
	self.held = set

	local v19 = value or 0.18
	local v20 = not (v19 > 0 and v19 < 1e999) and 0.18 or v19

	local ropeDist = g.ropeDist
	local total = 0
	local total2 = Vector3.new(0, 0, 0)
	local maxValue = 0
	local flag2 = false

	for k, v21 in v15 do
		local dot = (pos[k] - rest[k]):Dot(v21)

		if not (dot > 0) then
			continue
		end

		total += dot * (NetSim.TENSION / math.max(ropeDist[k], 0.5))
		total2 += v21 * dot

		local dot2 = (pos[k] - v4):Dot(v21)

		if not ((pos[k] - pos[anchor[k]]).Magnitude > tether[k] * 0.9 or side < 0 and dot2 < -v14) then
			continue
		end

		maxValue = math.max(maxValue, v14 - dot2)
		flag2 = true
	end

	local sleepHold, v21

	if total > 0.0001 and total2.Magnitude > 0.0001 then
		local unit = total2.Unit

		local vector2 = not v5 and Vector3.new(0, 0, 0)
			or v5 + Vector3.new(0, 1, 0) * (0.5 * (p3 or workspace.Gravity) / scale * p)
		local dot = vector2:Dot(unit)

		local v22 = math.min(v20 * math.max(-unit.Y, 0) * (p3 or workspace.Gravity) / scale, v20 * total) * p
		sleepHold = -unit * (v22 / p)
		local v23

		if dot > 0 then
			v23 = v20 * (total + dot * NetSim.CONTACT_DAMPING) * p
			local v24 = v20 * dot

			if flag2 then
				v23 = math.max(v23, v24)
			end

			if v24 < v23 then
				local v25 = v23 - v24
				v23 = v24 + math.min(v25, (math.max(v25 * NetSim.RELEASE, v22)))
			end
		else
			local release = NetSim.RELEASE

			if vector2.Magnitude * scale < NetSim.CARRY_SPEED then
				release += (NetSim.REST_RELEASE - NetSim.RELEASE) * math.max(-unit.Y, 0)
			end

			v23 = v22 + (v20 * total * p - v22) * release - v20 * math.min(-dot * NetSim.CONTACT_DAMPING * p, -dot * 0.5)
		end

		if maxValue > 0.15 then
			v23 = math.max(v23, v20 * (dot + math.min((maxValue - 0.15) * 0.3 / p, 4)))
		end

		v21 = -unit * v23 - (vector2 - unit * dot) * (v20 * math.min(NetSim.FRICTION * p, 0.5))
	else
		v21 = Vector3.new(0, 0, 0)
		sleepHold = Vector3.new(0, 0, 0)
	end

	local vector2

	if v5 then
		vector2 = v5 + v21 / v20
	end

	if vector2 and vector2.Magnitude < 1e999 then
		local nudge = self.nudge
		local vector4

		if nudge then
			local unit = nudge.Unit
			vector4 = vector2 - unit * math.clamp(vector2:Dot(unit), 0, nudge.Magnitude)
			self.nudge = nil
		else
			vector4 = vector2
		end

		if self.inGoal and v4 then
			local total3 = Vector3.new(0, 0, 0)

			for i = 1, 4 do
				local v22, v23 = panelAt(i, v4)
				local _, _, v24 = panelAt(i, v4 + vector4 * p)
				local v25 = v3 * v24 - v14
				local dot = vector4:Dot(v23)

				if not (v25 < v22 + dot * p) then
					continue
				end

				local v26 = (v25 - v22) / p

				if math.max(v26, 0) < dot then
					vector4 -= v23 * (dot - math.max(v26, 0))
				end

				if v26 < 0 then
					total3 += v23 * math.max(v26, -NetSim.CONTAIN_SPEED / scale)
				end
			end

			if total3 ~= Vector3.new(0, 0, 0) then
				vector4 += total3
				self.nudge = total3
			end
		end

		v21 += (vector4 - vector2) * v20
	end

	local frameEnd = self.frameEnd
	local v22 = 0
	local v23 = 0

	for _, v24 in dlist do
		local po = pos[v24]
		local vector4 = po - frameEnd[v24]
		local dot = vector4:Dot(vector4)

		if v22 < dot then
			v22 = dot
		end

		local vector5 = po - rest[v24]
		local dot2 = vector5:Dot(vector5)

		if v23 < dot2 then
			v23 = dot2
		end

		frameEnd[v24] = po
	end

	self.drawSpeed = not (p > 0) and 0 or math.sqrt(v22) / p * scale

	local v24 = next(v15) ~= nil
	local v25

	if v24 then
		v25 = v5 == nil or v5.Magnitude < 0.5
	else
		v25 = v23 < 0.0009
	end

	if v22 < 4e-6 and v25 then
		self.quiet += 1

		if self.quiet > 20 then
			self.asleep = true
			local sleptBall

			if v24 then
				sleptBall = v4
			end

			self.sleptBall = sleptBall
			self.sleptAt = v4

			if not v24 or sleepHold == Vector3.new(0, 0, 0) then
				sleepHold = nil
			end

			self.sleepHold = sleepHold

			if not v24 then
				local billowOut = self.billowOut

				for _, v26 in dlist do
					pos[v26] = rest[v26]
					prev[v26] = rest[v26]
					frameEnd[v26] = rest[v26]
					dirty[v26] = false

					if billowOut then
						billowOut[v26] = 0
					end
				end

				table.clear(dlist)
				table.clear(lactive)
				table.clear(self.alist)
				local blockActive = self.blockActive

				for i = 1, #blockActive do
					blockActive[i] = 0
				end
			end
		end
	else
		self.quiet = 0
	end

	if flag then
		self.drawPending = true
	else
		redraw(self)
	end

	return cf:VectorToWorldSpace(v21) * scale
end

function NetSim.goalCFrameFromFrame(p, vector3: Vector3)
	local v4 = p.Size.Y / (64 / 7)
	local v5 = p.Position.X > vector3.X and 1 or -1
	local v6 = 0.21428571428571425 * v4
	local vector3_2 = Vector3.new(p.Position.X - v5 * p.Size.X / 2 + v5 * v6, p.Position.Y - p.Size.Y / 2, p.Position.Z)

	return CFrame.fromMatrix(vector3_2, Vector3.new(v5, 0, 0), Vector3.new(0, 1, 0)), v4
end

return NetSim