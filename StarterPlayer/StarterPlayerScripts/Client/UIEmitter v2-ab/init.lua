local UIEmitterV2Ab = {
	ShortTextures = { your_texture_name_here = "your_texture_id_here" },
	DefaultConfigs = {
		Texture = "",
		Velocity = Vector2.one,
		Direction = Vector2.one,
		Gravity = Vector2.one,
		Drag = 0,
		LifeTime = 5,
		ZIndex = 0,
		Size = 0,
		Squash = 0,
		Color = Color3.new(1, 1, 1),
		Transparency = 0,
		Rotation = 0,
		RotationSpeed = 0,
		Properties = {}
	}
}

local RunService = game:GetService("RunService")

local currentCamera = workspace.CurrentCamera or nil

local function Or(p, ...): boolean
	for _, v in { ... } do
		if p == v then
			return true
		end
	end

	return false
end

local function RandomNumber(p: number, p2: number)
	if p == p2 then
		return p
	end

	if p2 < p then
		p, p2 = p2, p
	end

	return p + math.random() * (p2 - p)
end

local function GetRotatedCornerPosition(vector2: Vector2, absolutePosition: Vector2, rotation: number)
	local v = math.rad(rotation)
	local v2 = vector2.X - absolutePosition.X
	local v3 = vector2.Y - absolutePosition.Y
	return Vector2.new(
		absolutePosition.X + (v2 * math.cos(v) - v3 * math.sin(v)),
		absolutePosition.Y + (v2 * math.sin(v) + v3 * math.cos(v))
	)
end

local function IsOffScreen(instance, p): boolean
	for _, v in {
		instance.AbsolutePosition + Vector2.new(-instance.AbsoluteSize.X / 2, -instance.AbsoluteSize.Y / 2),
		instance.AbsolutePosition + Vector2.new(instance.AbsoluteSize.X / 2, -instance.AbsoluteSize.Y / 2),
		instance.AbsolutePosition + Vector2.new(instance.AbsoluteSize.X / 2, instance.AbsoluteSize.Y / 2),
		instance.AbsolutePosition + Vector2.new(-instance.AbsoluteSize.X / 2, instance.AbsoluteSize.Y / 2)
	} do
		local rotatedCornerPosition = GetRotatedCornerPosition(v, instance.AbsolutePosition, instance.Rotation)

		if
			p
			and (rotatedCornerPosition.X <= p.AbsolutePosition.X or rotatedCornerPosition.X >= p.AbsolutePosition.X + p.AbsoluteSize.X or rotatedCornerPosition.Y <= p.AbsolutePosition.Y or rotatedCornerPosition.Y >= p.AbsolutePosition.Y + p.AbsoluteSize.Y)
			or rotatedCornerPosition.X <= 0
			or rotatedCornerPosition.X >= currentCamera.ViewportSize.X
			or rotatedCornerPosition.Y <= -200
			or rotatedCornerPosition.Y >= currentCamera.ViewportSize.Y
		then
			return true
		end
	end

	return false
end

local function EvalNumberSequence(sequence, p: number)
	if Or(p, 0, 1) then
		return sequence.Keypoints[p == 0 and 1 or #sequence.Keypoints].Value
	end

	for i = 1, #sequence.Keypoints - 1 do
		local keypoint = sequence.Keypoints[i]
		local keypoint2 = sequence.Keypoints[i + 1]

		if keypoint.Time <= p and p < keypoint2.Time then
			return keypoint.Value + (keypoint2.Value - keypoint.Value) * (p - keypoint.Time) / (keypoint2.Time - keypoint.Time)
		end
	end
end
local function EvalColorSequence(sequence, p: number)
	if Or(p, 0, 1) then
		return sequence.Keypoints[p == 0 and 1 or #sequence.Keypoints].Value
	end

	for i = 1, #sequence.Keypoints - 1 do
		local keypoint = sequence.Keypoints[i]
		local keypoint2 = sequence.Keypoints[i + 1]

		if keypoint.Time <= p and p < keypoint2.Time then
			local v = (p - keypoint.Time) / (keypoint2.Time - keypoint.Time)
			local v2 = keypoint.Value.R + (keypoint2.Value.R - keypoint.Value.R) * v
			local v3 = keypoint.Value.G + (keypoint2.Value.G - keypoint.Value.G) * v
			local v4 = keypoint.Value.B + (keypoint2.Value.B - keypoint.Value.B) * v
			return Color3.new(v2, v3, v4)
		end
	end
end

local function EmitParticle(clone, parent)
	local v = {}

	for k, v2 in clone do
		if Or(typeof(v2), "NumberSequence", "ColorSequence") then
			v[k] = v2
		end
	end

	local v2 = not Or(clone.Texture, "", nil)

	local instance = Instance.new(v2 and "ImageLabel" or "Frame")
	instance.Name = ""
	instance.Selectable = false
	instance.AnchorPoint = Vector2.new(0.5, 0.5)
	instance.BorderSizePixel = 0
	instance.BackgroundTransparency = v2 and 1 or 0

	if v2 then
		instance.Image = clone.Texture:match("rbxassetid://(%d+)") and clone.Texture
			or UIEmitterV2Ab.ShortTextures[clone.Texture]
			or "rbxassetid://1"
	end

	for k, property in clone.Properties do
		instance[k] = property
	end

	instance.Parent = parent

	local v3 = clone.Direction.Unit * clone.Velocity

	local lastTime = os.clock()
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
		if not instance.Parent then
			heartbeatConnection:Disconnect()

			return
		end

		for k, v4 in v do
			if typeof(v4) == "NumberSequence" then
				clone[k] = EvalNumberSequence(v4, (os.clock() - lastTime) / clone.LifeTime)
			elseif typeof(v4) == "ColorSequence" then
				clone[k] = EvalColorSequence(v4, (os.clock() - lastTime) / clone.LifeTime)
			end
		end

		v3 += clone.Gravity * dt
		v3 *= 1 - clone.Drag * dt

		xpcall(function()
			instance.Position += UDim2.fromOffset(v3.X, v3.Y)
			instance.ZIndex = clone.ZIndex
			instance.Size = UDim2.new(0, clone.Size * clone.Squash, 0, clone.Size / clone.Squash)
			instance[instance.ClassName == "Frame" and "BackgroundColor3" or "ImageColor3"] = clone.Color
			instance[instance.ClassName == "Frame" and "BackgroundTransparency" or "ImageTransparency"] = clone.Transparency
			instance.Rotation = clone.Rotation + clone.RotationSpeed * dt
		end, function()
			heartbeatConnection:Disconnect()
		end)

		if not (os.clock() - lastTime >= clone.LifeTime - 0.01) then
			local v4

			if parent.ClassName ~= "ScreenGui" then
				v4 = parent or nil
			end

			if not IsOffScreen(instance, v4) then
				return
			end
		end

		instance:Destroy()
		heartbeatConnection:Disconnect()
	end)

	return instance
end

function UIEmitterV2Ab.GetPreset(p, childName: string)
	assert(typeof(childName) == "string", ":GetPreset ; Preset argument isn't a string type.")
	local child = script.Presets:FindFirstChild(childName)
	assert(
		child and child.ClassName == "ModuleScript",
		":GetPreset ; Preset argument isn't located inside the 'Presets' folder."
	)
	local module = require(child)
	return module(p)
end

function UIEmitterV2Ab.Emit(p, value: number, p2, instance)
	assert(typeof(value) == "number", ":Emit ; Amount argument isn't a 'number'.")
	assert(typeof(p2) == "table", ":Emit ; Configs argument isn't a 'table'.")
	assert(typeof(instance) == "Instance", ":Emit ; Parent argument isn't a 'Instance'.")

	local result = {}

	for _ = 1, value do
		local clone = table.clone(p2)

		for k, v in clone do
			if typeof(v) == "table" and #v == 2 then
				if typeof(p.DefaultConfigs[k]) == "Vector2" then
					local v2 = {}

					for k2, item in v do
						if typeof(item) == "table" and #item == 2 then
							local v3 = item[1]
							local v4 = item[2]

							if v3 ~= v4 then
								if v4 < v3 then
									v3, v4 = v4, v3
								end

								v3 += math.random() * (v4 - v3)
							end

							v2[k2] = v3
						else
							v2[k2] = typeof(item) == "number" and item or typeof(item) == "table" and item[1] or 1
						end
					end

					clone[k] = Vector2.new(v2[1], v2[2])
				elseif Or(typeof(p.DefaultConfigs[k]), "number", "NumberSequence") then
					local v2 = v[1]
					local v3 = v[2]

					if v2 ~= v3 then
						if v3 < v2 then
							v2, v3 = v3, v2
						end

						v2 += math.random() * (v3 - v2)
					end

					clone[k] = v2
				end
			end

			if typeof(v) ~= "NumberSequence" then
				continue
			end

			local v2 = {}

			for k2, keypoint in v.Keypoints do
				local time = keypoint.Time
				local value2 = keypoint.Value
				local v3 = -keypoint.Envelope
				local v4 = keypoint.Envelope

				if v3 ~= v4 then
					if v4 < v3 then
						v3, v4 = v4, v3
					end

					v3 += math.random() * (v4 - v3)
				end

				v2[k2] = NumberSequenceKeypoint.new(time, value2 + v3, 0)
			end

			clone[k] = NumberSequence.new(v2)
		end

		table.insert(result, EmitParticle(clone, instance))
	end

	return result
end

return UIEmitterV2Ab