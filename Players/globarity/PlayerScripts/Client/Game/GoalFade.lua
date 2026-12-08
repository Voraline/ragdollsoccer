local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local soccerNet = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("SoccerNet")
local GoalNet = require((soccerNet:WaitForChild("GoalNet")))
local NetGeometry = require((soccerNet:WaitForChild("NetGeometry")))

local GoalFade = {
	FRAME_TO = 0.8,
	NET_TO = 0.9,
	FADE_IN = 0.15,
	FADE_OUT = 0.35,
	HOLD = 0.3
}

local v = { 0.3, 0.8 }
local v2 = { 1, 1.75 }
local v3 = { 1, 1.6 }

local v4 = {}

local function dims(scale: number) -- 1 equivalent call inferred from this helper
	return
		NetGeometry.HALF_WIDTH * scale,
		NetGeometry.TOP * scale,
		NetGeometry.DEPTH_TOP * scale,
		NetGeometry.DEPTH_BOTTOM * scale
end

local function inside(pointToObjectSpace: Vector3, p: number, p2: number, p3: number, p4: number, p5: number): boolean
	if pointToObjectSpace.X < -p5 then
		return false
	end

	local y = pointToObjectSpace.Y

	if p2 + p5 < y then
		return false
	end

	local z = math.abs(pointToObjectSpace.Z)

	if not (p + p5 < z) then
		local v5 = math.sqrt(p2 * p2 + (p4 - p3) * (p4 - p3))
		return (pointToObjectSpace.X * p2 + pointToObjectSpace.Y * (p4 - p3)) / v5 <= p4 * p2 / v5 + p5
	end

	return false
end

local function throughNet(pointToObjectSpace: Vector3, pointToObjectSpace2: Vector3, p: number, p2: number, p3: number, p4: number, p5: number)
	local v5 = pointToObjectSpace2 - pointToObjectSpace

	local v6 = math.sqrt(p2 * p2 + (p4 - p3) * (p4 - p3))
	local v7 = p2 / v6
	local v8 = (p4 - p3) / v6
	local v9 = 0
	local v10 = 1
	local v11 = false
	local v12 = false

	for i = 1, 6 do
		local v13, v14, v15

		if i == 1 then
			v13 = p5 + pointToObjectSpace.X
			v14 = -v5.X
			v15 = false
		elseif i == 2 then
			v13 = p5 + pointToObjectSpace.Y
			v14 = -v5.Y
			v15 = false
		else
			if i == 3 then
				v13 = p2 + p5 - pointToObjectSpace.Y
				v14 = v5.Y
			elseif i == 4 then
				v13 = p4 * p2 / v6 + p5 - (pointToObjectSpace.X * v7 + pointToObjectSpace.Y * v8)
				v14 = v5.X * v7 + v5.Y * v8
			elseif i == 5 then
				v13 = p + p5 - pointToObjectSpace.Z
				v14 = v5.Z
			else
				v13 = p + p5 + pointToObjectSpace.Z
				v14 = -v5.Z
			end

			v15 = true
		end

		if v14 == 0 then
			if v13 < 0 then
				return false
			end
		elseif v14 < 0 then
			local v16 = v13 / v14

			if v9 < v16 then
				v11 = v15
				v9 = v16
			end
		else
			local v16 = v13 / v14

			if v16 < v10 then
				v12 = v15
				v10 = v16
			end
		end

		if v10 < v9 then
			return false
		end
	end

	return v11 and v9 > 0 and true or v12 and v10 < 1
end

local function segmentGap(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3)
	local vector = vector3_2 - vector3
	local vector2 = vector3_4 - vector3_3
	local v5 = vector3 - vector3_3
	local dot = vector:Dot(vector)
	local dot2 = vector2:Dot(vector2)
	local dot3 = vector2:Dot(v5)
	local v6 = 0
	local v7 = 0

	if dot > 1e-9 then
		local dot4 = vector:Dot(v5)

		if dot2 <= 1e-9 then
			v6 = math.clamp(-dot4 / dot, 0, 1)
		else
			local dot5 = vector:Dot(vector2)
			local v8 = dot * dot2 - dot5 * dot5
			v6 = not (v8 > 1e-9) and 0 or math.clamp((dot5 * dot3 - dot4 * dot2) / v8, 0, 1)
			v7 = (dot5 * v6 + dot3) / dot2

			if v7 < 0 then
				v6 = math.clamp(-dot4 / dot, 0, 1)
				v7 = 0
			elseif v7 > 1 then
				v6 = math.clamp((dot5 - dot4) / dot, 0, 1)
				v7 = 1
			end
		end
	elseif dot2 > 1e-9 then
		v7 = math.clamp(dot3 / dot2, 0, 1)
	end

	return (vector3 + vector * v6 - (vector3_3 + vector2 * v7)).Magnitude, v6
end

local function pastFrame(pointToObjectSpace: Vector3, pointToObjectSpace2: Vector3, p: number, p2: number, p3: number): boolean
	local magnitude = (pointToObjectSpace2 - pointToObjectSpace).Magnitude

	for i = 1, 3 do
		local vector3, vector3_2

		if i == 1 then
			vector3 = Vector3.new(0, 0, p)
			vector3_2 = Vector3.new(0, p2, p)
		elseif i == 2 then
			vector3 = Vector3.new(0, 0, -p)
			vector3_2 = Vector3.new(0, p2, -p)
		else
			vector3 = Vector3.new(0, p2, -p)
			vector3_2 = Vector3.new(0, p2, p)
		end

		local v5, v6 = segmentGap(pointToObjectSpace, pointToObjectSpace2, vector3, vector3_2)

		if v5 < p3 and (1 - v6) * magnitude > 1 then
			return true
		end
	end

	return false
end

local function inTheWay(sim, position: Vector3, position2: Vector3, position3: Vector3?, flag: boolean): boolean
	local cf = sim.cf
	local scale = sim.scale or 1
	local v5, v6, v7, v8 = dims(scale) -- inferred equivalent call
	local pointToWorldSpace = cf:PointToWorldSpace((Vector3.new(v8 / 2, v6 / 2, 0)))

	if (position - pointToWorldSpace).Magnitude > 110 and (position2 - pointToWorldSpace).Magnitude > 110 then
		return false
	end

	local v9 = flag and 2 or 1
	local pointToObjectSpace = cf:PointToObjectSpace(position)

	if inside(pointToObjectSpace, v5, v6, v7, v8, v2[v9]) then
		return true
	end

	local v10 = scale * 0.21428571428571425 + v3[v9]
	local v11 = v[v9]
	local pointToObjectSpace2 = cf:PointToObjectSpace(position2)

	if
		throughNet(pointToObjectSpace, pointToObjectSpace2, v5, v6, v7, v8, v11)
		or pastFrame(pointToObjectSpace, pointToObjectSpace2, v5, v6, v10)
	then
		return true
	end

	if position3 then
		local pointToObjectSpace3 = cf:PointToObjectSpace(position3)

		if
			throughNet(pointToObjectSpace, pointToObjectSpace3, v5, v6, v7, v8, v11)
			or pastFrame(pointToObjectSpace, pointToObjectSpace3, v5, v6, v10)
		then
			return true
		end
	end

	return false
end

local function fadePart(p, p2, p3: number, p4: number)
	local transparency = p.base[p2]

	if transparency == nil then
		if p4 <= 0 then
			return
		end

		transparency = p2.Transparency
		p.base[p2] = transparency
	end

	if not (p4 <= 0) then
		transparency += (1 - transparency) * p4 * p3
	end

	p2.Transparency = transparency
end

local function draw(data, state, drawn: number)
	local instance = data.Instance

	if typeof(instance) == "Instance" and instance:IsA("BasePart") then
		local FRAME_TO = GoalFade.FRAME_TO
		local transparency = state.base[instance]

		if transparency == nil then
			if not (drawn <= 0) then
				transparency = instance.Transparency
				state.base[instance] = transparency

				if not (drawn <= 0) then
					transparency += (1 - transparency) * drawn * FRAME_TO
				end

				instance.Transparency = transparency
			end
		else
			if not (drawn <= 0) then
				transparency += (1 - transparency) * drawn * FRAME_TO
			end

			instance.Transparency = transparency
		end

		local shake = data.shake

		if shake and shake.shown and shake.part then
			shake.part.Transparency = instance.Transparency
		end
	end

	if state.flat then
		local flat = state.flat
		local NET_TO = GoalFade.NET_TO
		local transparency = state.base[flat]

		if transparency == nil then
			if not (drawn <= 0) then
				transparency = flat.Transparency
				state.base[flat] = transparency

				if not (drawn <= 0) then
					transparency += (1 - transparency) * drawn * NET_TO
				end

				flat.Transparency = transparency
			end
		else
			if not (drawn <= 0) then
				transparency += (1 - transparency) * drawn * NET_TO
			end

			flat.Transparency = transparency
		end
	end

	local parts = data.sim and data.sim.parts

	if parts then
		for _, part in parts do
			local NET_TO = GoalFade.NET_TO
			local transparency = state.base[part]

			if transparency == nil then
				if drawn <= 0 then
					continue
				end

				transparency = part.Transparency
				state.base[part] = transparency
			end

			if not (drawn <= 0) then
				transparency += (1 - transparency) * drawn * NET_TO
			end

			part.Transparency = transparency
		end
	end

	state.drawn = drawn
end

local function putBack(p) -- 1 equivalent call inferred from this helper
	for k, transparency in p.base do
		k.Transparency = transparency
	end

	table.clear(p.base)
end

local function goalFor(p)
	local v5 = v4[p]

	if v5 then
		return v5
	end

	local instance = p.Instance
	local netName = instance:GetAttribute("NetName")
	local part = instance.Parent

	if part then
		if type(netName) == "string" then
			part = instance.Parent:FindFirstChild(netName)
		else
			part = false
		end
	end

	v5 = {
		v = 0,
		drawn = 0,
		clearSince = nil,
		base = {},
		flat = 0
	}

	if not (part and part:IsA("BasePart")) then
		part = nil
	end

	v5.flat = part

	v4[p] = v5

	return v5
end

function GoalFade.OnStart()
	local localPlayer = Players.LocalPlayer
	local cframe = nil

	GoalNet.Stopped:Connect(function(p)
		local v5 = v4[p]

		if v5 then
			v4[p] = nil
			putBack(v5) -- inferred equivalent call
		end
	end)

	RunService:BindToRenderStep("GoalFadeWatch", Enum.RenderPriority.Camera.Value + 1, function()
		cframe = workspace.CurrentCamera.CFrame
	end)

	RunService:BindToRenderStep("GoalFade", Enum.RenderPriority.Camera.Value + 30, function(p: number)
		local currentCamera = workspace.CurrentCamera
		local cframe2 = currentCamera.CFrame
		local position = cframe2.Position
		local position2 = currentCamera.Focus.Position
		local v5

		if cframe == nil then
			v5 = false
		else
			v5 = cframe2 == cframe
		end

		if v5 then
			local v6 = position2 - position
			local vector3 = Vector3.new(v6.X, 0, v6.Z)
			local lookVector = cframe2.LookVector
			local vector3_2 = Vector3.new(lookVector.X, 0, lookVector.Z)

			if vector3.Magnitude > 0.05 and vector3_2.Magnitude > 0.05 then
				v5 = vector3.Unit:Dot(vector3_2.Unit) > 0.9995
			end
		end

		local character = localPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")
		local position3

		if characterRoot and characterRoot:IsA("BasePart") then
			position3 = characterRoot.Position
		end

		local now = os.clock()

		for _, v6 in GoalNet:GetAll() do
			local sim = v6.sim

			if not (sim and sim.cf) then
				continue
			end

			local v7 = goalFor(v6)

			local v8 = 0

			if v5 and inTheWay(sim, position, position2, position3, v7.v > 0) then
				v7.clearSince = nil
				v8 = 1
			elseif v7.v > 0 then
				v7.clearSince = v7.clearSince or now
				v8 = now - v7.clearSince < GoalFade.HOLD and 1 or 0
			end

			if v7.v < v8 then
				v7.v = math.min(v8, v7.v + p / GoalFade.FADE_IN)
			elseif v8 < v7.v then
				v7.v = math.max(v8, v7.v - p / GoalFade.FADE_OUT)
			end

			local v9 = v7.v
			local drawn = v9 * v9 * (3 - v9 * 2)

			if drawn ~= v7.drawn then
				draw(v6, v7, drawn)
			end
		end
	end)
end

return GoalFade