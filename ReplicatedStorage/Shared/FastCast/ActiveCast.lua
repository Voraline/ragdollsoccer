require(script.Parent.TypeDefinitions)

local TypeMarshaller = require(script.Parent.TypeMarshaller)

local ActiveCast = {}
ActiveCast.__index = ActiveCast
ActiveCast.__type = "ActiveCast"

local RunService = game:GetService("RunService")
local Table = require(script.Parent.Table)
local v = nil

local function GetFastCastVisualizationContainer()
	local fastCastVisualizationObjects = workspace.Terrain:FindFirstChild("FastCastVisualizationObjects")

	if fastCastVisualizationObjects ~= nil then
		return fastCastVisualizationObjects
	end

	local fastCastVisualizationObjects2 = Instance.new("Folder")
	fastCastVisualizationObjects2.Name = "FastCastVisualizationObjects"
	fastCastVisualizationObjects2.Archivable = false
	fastCastVisualizationObjects2.Parent = workspace.Terrain
	return fastCastVisualizationObjects2
end

local function PrintDebug(p: string) -- 9 equivalent calls inferred from this helper
	if v.DebugLogging == true then
		print(p)
	end
end

function DbgVisualizeSegment(cframe: CFrame, height: number)
	if v.VisualizeCasts ~= true then
		return nil
	end

	local coneHandleAdornment = Instance.new("ConeHandleAdornment")
	coneHandleAdornment.Adornee = workspace.Terrain
	coneHandleAdornment.CFrame = cframe
	coneHandleAdornment.Height = height
	coneHandleAdornment.Color3 = Color3.new()
	coneHandleAdornment.Radius = 0.25
	coneHandleAdornment.Transparency = 0.5
	local fastCastVisualizationObjects = workspace.Terrain:FindFirstChild("FastCastVisualizationObjects")

	if fastCastVisualizationObjects == nil then
		fastCastVisualizationObjects = Instance.new("Folder")
		fastCastVisualizationObjects.Name = "FastCastVisualizationObjects"
		fastCastVisualizationObjects.Archivable = false
		fastCastVisualizationObjects.Parent = workspace.Terrain
	end

	coneHandleAdornment.Parent = fastCastVisualizationObjects
	return coneHandleAdornment
end

function DbgVisualizeHit(cframe: CFrame, flag: boolean)
	if v.VisualizeCasts ~= true then
		return nil
	end

	local sphereHandleAdornment = Instance.new("SphereHandleAdornment")
	sphereHandleAdornment.Adornee = workspace.Terrain
	sphereHandleAdornment.CFrame = cframe
	sphereHandleAdornment.Radius = 0.4
	sphereHandleAdornment.Transparency = 0.25
	sphereHandleAdornment.Color3 = flag == false and Color3.new(0.2, 1, 0.5) or Color3.new(1, 0.2, 0.2)
	local fastCastVisualizationObjects = workspace.Terrain:FindFirstChild("FastCastVisualizationObjects")

	if fastCastVisualizationObjects == nil then
		fastCastVisualizationObjects = Instance.new("Folder")
		fastCastVisualizationObjects.Name = "FastCastVisualizationObjects"
		fastCastVisualizationObjects.Archivable = false
		fastCastVisualizationObjects.Parent = workspace.Terrain
	end

	sphereHandleAdornment.Parent = fastCastVisualizationObjects
	return sphereHandleAdornment
end

local function GetPositionAtTime(p: number, origin: Vector3, initialVelocity: Vector3, acceleration: Vector3) -- 6 equivalent calls inferred from this helper
	local vector3 = Vector3.new(acceleration.X * p ^ 2 / 2, acceleration.Y * p ^ 2 / 2, acceleration.Z * p ^ 2 / 2)
	return origin + initialVelocity * p + vector3
end

local function GetVelocityAtTime(p: number, initialVelocity: Vector3, acceleration: Vector3) -- 6 equivalent calls inferred from this helper
	return initialVelocity + acceleration * p
end

local function GetTrajectoryInfo(p, p2: number)
	assert(p.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	local trajectory = p.StateInfo.Trajectories[p2]
	local v2 = trajectory.EndTime - trajectory.StartTime

	local origin = trajectory.Origin
	local initialVelocity = trajectory.InitialVelocity
	local acceleration = trajectory.Acceleration
	local vector3 = Vector3.new(acceleration.X * v2 ^ 2 / 2, acceleration.Y * v2 ^ 2 / 2, acceleration.Z * v2 ^ 2 / 2)
	return { origin + initialVelocity * v2 + vector3, initialVelocity + acceleration * v2 }
end

local function GetLatestTrajectoryEndInfo(p) -- 1 equivalent call inferred from this helper
	assert(p.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	return GetTrajectoryInfo(p, #p.StateInfo.Trajectories)
end

local function CloneCastParams(parameters) -- 1 equivalent call inferred from this helper
	local raycastParams = RaycastParams.new()
	raycastParams.CollisionGroup = parameters.CollisionGroup
	raycastParams.FilterType = parameters.FilterType
	raycastParams.FilterDescendantsInstances = parameters.FilterDescendantsInstances
	raycastParams.IgnoreWater = parameters.IgnoreWater
	return raycastParams
end

local function SendRayHit(object, raycastResult: RaycastResult, vector3: Vector3, cosmeticBulletObject) -- 3 equivalent calls inferred from this helper
	object.Caster.RayHit:Fire(object, raycastResult, vector3, cosmeticBulletObject)
end

local function SendRayPierced(object, raycastResult: RaycastResult, vector3: Vector3, cosmeticBulletObject) -- 2 equivalent calls inferred from this helper
	object.Caster.RayPierced:Fire(object, raycastResult, vector3, cosmeticBulletObject)
end

local function SendLengthChanged(object, vector3: Vector3, unit: Vector3, magnitude: number, vector3_2: Vector3, cosmeticBulletObject) -- 1 equivalent call inferred from this helper
	object.Caster.LengthChanged:Fire(object, vector3, unit, magnitude, vector3_2, cosmeticBulletObject)
end

local function SimulateCast(object, p: number, flag: boolean)
	assert(object.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	PrintDebug("Casting for frame.") -- inferred equivalent call
	local trajectory = object.StateInfo.Trajectories[#object.StateInfo.Trajectories]

	local origin = trajectory.Origin
	local v2 = object.StateInfo.TotalRuntime - trajectory.StartTime
	local initialVelocity = trajectory.InitialVelocity
	local acceleration = trajectory.Acceleration
	local positionAtTime = GetPositionAtTime(v2, origin, initialVelocity, acceleration) -- inferred equivalent call
	local _ = GetVelocityAtTime(v2, initialVelocity, acceleration) -- inferred equivalent call
	local v3 = object.StateInfo.TotalRuntime - trajectory.StartTime

	object.StateInfo.TotalRuntime += p

	local v4 = object.StateInfo.TotalRuntime - trajectory.StartTime
	local positionAtTime2 = GetPositionAtTime(v4, origin, initialVelocity, acceleration) -- inferred equivalent call
	local velocityAtTime = GetVelocityAtTime(v4, initialVelocity, acceleration) -- inferred equivalent call
	local v5 = (positionAtTime2 - positionAtTime).Unit * velocityAtTime.Magnitude * p
	local worldRoot = object.RayInfo.WorldRoot
	local raycastResult = worldRoot:Raycast(positionAtTime, v5, object.RayInfo.Parameters)

	local v6 = Enum.Material.Air
	Vector3.new()
	local v7, instance

	if raycastResult == nil then
		v7 = positionAtTime2
	else
		v7 = raycastResult.Position
		instance = raycastResult.Instance
		v6 = raycastResult.Material
		local _normal = raycastResult.Normal
	end

	local magnitude = (v7 - positionAtTime).Magnitude

	SendLengthChanged(object, positionAtTime, v5.Unit, magnitude, velocityAtTime, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call
	object.StateInfo.DistanceCovered += magnitude
	local v8

	if p > 0 then
		v8 = DbgVisualizeSegment(CFrame.new(positionAtTime, positionAtTime + v5), magnitude)
	end

	if instance and instance ~= object.RayInfo.CosmeticBulletObject then
		tick()
		PrintDebug("Hit something, testing now.") -- inferred equivalent call

		if object.RayInfo.CanPierceCallback ~= nil then
			if flag == false and object.StateInfo.IsActivelySimulatingPierce then
				object:Terminate()
				error("ERROR: The latest call to CanPierceCallback took too long to complete! This cast is going to suffer desyncs which WILL cause unexpected behavior and errors. Please fix your performance problems, or remove statements that yield (e.g. wait() calls)")
			end

			object.StateInfo.IsActivelySimulatingPierce = true
		end

		if
			object.RayInfo.CanPierceCallback == nil
			or object.RayInfo.CanPierceCallback ~= nil
			and object.RayInfo.CanPierceCallback(
				object,
				raycastResult,
				velocityAtTime,
				object.RayInfo.CosmeticBulletObject
			) == false
		then
			PrintDebug("Piercing function is nil or it returned FALSE to not pierce this hit.") -- inferred equivalent call
			object.StateInfo.IsActivelySimulatingPierce = false

			if
				object.StateInfo.HighFidelityBehavior == 2
				and trajectory.Acceleration ~= Vector3.new()
				and object.StateInfo.HighFidelitySegmentSize ~= 0
			then
				object.StateInfo.CancelHighResCast = false

				if object.StateInfo.IsActivelyResimulating then
					object:Terminate()
					error("Cascading cast lag encountered! The caster attempted to perform a high fidelity cast before the previous one completed, resulting in exponential cast lag. Consider increasing HighFidelitySegmentSize.")
				end

				object.StateInfo.IsActivelyResimulating = true
				PrintDebug("Hit was registered, but recalculation is on for physics based casts. Recalculating to verify a real hit...") -- inferred equivalent call
				local v9 = math.floor(magnitude / object.StateInfo.HighFidelitySegmentSize)
				local _ = magnitude / v9

				local v10 = p / v9

				for i = 1, v9 do
					if object.StateInfo.CancelHighResCast then
						object.StateInfo.CancelHighResCast = false
						break
					end

					local positionAtTime3 = GetPositionAtTime(v3 + v10 * i, origin, initialVelocity, acceleration) -- inferred equivalent call
					local velocityAtTime2 = GetVelocityAtTime(v3 + v10 * i, initialVelocity, acceleration) -- inferred equivalent call
					local raycastResult2 = worldRoot:Raycast(
						positionAtTime3,
						velocityAtTime2 * p,
						object.RayInfo.Parameters
					)

					local magnitude2 = (positionAtTime3 - (positionAtTime3 + velocityAtTime2)).Magnitude

					if raycastResult2 == nil then
						local v11 = DbgVisualizeSegment(
							CFrame.new(positionAtTime3, positionAtTime3 + velocityAtTime2),
							magnitude2
						)

						if v11 ~= nil then
							v11.Color3 = Color3.new(0.286275, 0.329412, 0.247059)
						end
					else
						local magnitude3 = (positionAtTime3 - raycastResult2.Position).Magnitude
						local v11 = DbgVisualizeSegment(
							CFrame.new(positionAtTime3, positionAtTime3 + velocityAtTime2),
							magnitude3
						)

						if v11 ~= nil then
							v11.Color3 = Color3.new(0.286275, 0.329412, 0.247059)
						end

						if
							object.RayInfo.CanPierceCallback == nil
							or object.RayInfo.CanPierceCallback ~= nil
							and object.RayInfo.CanPierceCallback(
								object,
								raycastResult2,
								velocityAtTime2,
								object.RayInfo.CosmeticBulletObject
							) == false
						then
							object.StateInfo.IsActivelyResimulating = false

							SendRayHit(object, raycastResult2, velocityAtTime2, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call
							object:Terminate()
							local v12 = DbgVisualizeHit(CFrame.new(v7), false)

							if v12 ~= nil then
								v12.Color3 = Color3.new(0.0588235, 0.87451, 1)
							end

							return
						else
							SendRayPierced(object, raycastResult2, velocityAtTime2, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call
							local v12 = DbgVisualizeHit(CFrame.new(v7), true)

							if v12 ~= nil then
								v12.Color3 = Color3.new(1, 0.113725, 0.588235)
							end

							if v11 ~= nil then
								v11.Color3 = Color3.new(0.305882, 0.243137, 0.329412)
							end
						end
					end
				end

				object.StateInfo.IsActivelyResimulating = false
			elseif object.StateInfo.HighFidelityBehavior == 1 or object.StateInfo.HighFidelityBehavior == 3 then
				PrintDebug("Hit was successful. Terminating.") -- inferred equivalent call
				SendRayHit(object, raycastResult, velocityAtTime, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call
				object:Terminate()
				DbgVisualizeHit(CFrame.new(v7), false)
				return
			else
				object:Terminate()
				error("Invalid value " .. object.StateInfo.HighFidelityBehavior .. " for HighFidelityBehavior.")
			end
		else
			PrintDebug("Piercing function returned TRUE to pierce this part.") -- inferred equivalent call

			if v8 ~= nil then
				v8.Color3 = Color3.new(0.4, 0.05, 0.05)
			end

			DbgVisualizeHit(CFrame.new(v7), true)

			local parameters = object.RayInfo.Parameters

			local filterDescendantsInstances = parameters.FilterDescendantsInstances
			local v9 = {}
			local count = 0
			local flag2 = false

			while true do
				if raycastResult.Instance:IsA("Terrain") then
					if v6 == Enum.Material.Water then
						object:Terminate()
						error(
							"Do not add Water as a piercable material. If you need to pierce water, set cast.RayInfo.Parameters.IgnoreWater = true instead",
							0
						)
					end

					warn("WARNING: The pierce callback for this cast returned TRUE on Terrain! This can cause severely adverse effects.")
				end

				if parameters.FilterType == Enum.RaycastFilterType.Blacklist then
					local filterDescendantsInstances2 = parameters.FilterDescendantsInstances
					Table.insert(filterDescendantsInstances2, raycastResult.Instance)
					Table.insert(v9, raycastResult.Instance)
					parameters.FilterDescendantsInstances = filterDescendantsInstances2
				else
					local filterDescendantsInstances2 = parameters.FilterDescendantsInstances
					Table.removeObject(filterDescendantsInstances2, raycastResult.Instance)
					Table.insert(v9, raycastResult.Instance)
					parameters.FilterDescendantsInstances = filterDescendantsInstances2
				end

				SendRayPierced(object, raycastResult, velocityAtTime, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call

				raycastResult = worldRoot:Raycast(positionAtTime, v5, parameters)

				if raycastResult == nil then
					break
				end

				if count >= 100 then
					warn("WARNING: Exceeded maximum pierce test budget for a single ray segment (attempted to test the same segment " .. 100 .. " times!)")
					break
				end

				count += 1

				if object.RayInfo.CanPierceCallback(
					object,
					raycastResult,
					velocityAtTime,
					object.RayInfo.CosmeticBulletObject
				) == false then
					flag2 = true
					break
				end
			end

			object.RayInfo.Parameters.FilterDescendantsInstances = filterDescendantsInstances
			object.StateInfo.IsActivelySimulatingPierce = false

			if flag2 then
				PrintDebug("Broke because the ray hit something solid (" .. tostring(raycastResult.Instance) .. ") while testing for a pierce. Terminating the cast.") -- inferred equivalent call
				SendRayHit(object, raycastResult, velocityAtTime, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call
				object:Terminate()
				DbgVisualizeHit(CFrame.new(raycastResult.Position), false)
				return
			end
		end
	end

	if object.StateInfo.DistanceCovered >= object.RayInfo.MaxDistance then
		object:Terminate()
		DbgVisualizeHit(CFrame.new(positionAtTime2), false)
	end
end

function ActiveCast.new(caster, origin2: Vector3, vector3: Vector3, initialVelocity2, state)
	if TypeMarshaller(initialVelocity2) == "number" then
		initialVelocity2 = vector3.Unit * initialVelocity2
	end

	if state.HighFidelitySegmentSize <= 0 then
		error("Cannot set FastCastBehavior.HighFidelitySegmentSize <= 0!", 0)
	end

	local v2 = {
		Caster = caster,
		StateInfo = {
			UpdateConnection = nil,
			Paused = false,
			TotalRuntime = 0,
			DistanceCovered = 0,
			HighFidelitySegmentSize = state.HighFidelitySegmentSize,
			HighFidelityBehavior = state.HighFidelityBehavior,
			IsActivelySimulatingPierce = false,
			IsActivelyResimulating = false,
			CancelHighResCast = false,
			Trajectories = {
				{
					StartTime = 0,
					EndTime = -1,
					Origin = origin2,
					InitialVelocity = initialVelocity2,
					Acceleration = state.Acceleration
				}
			}
		},
		RayInfo = {
			Parameters = state.RaycastParams,
			WorldRoot = workspace,
			MaxDistance = state.MaxDistance or 1000,
			CosmeticBulletObject = state.CosmeticBulletTemplate,
			CanPierceCallback = state.CanPierceFunction
		},
		UserData = {}
	}

	if v2.StateInfo.HighFidelityBehavior == 2 then
		v2.StateInfo.HighFidelityBehavior = 3
	end

	if v2.RayInfo.Parameters == nil then
		v2.RayInfo.Parameters = RaycastParams.new()
	else
		local rayInfo = v2.RayInfo
		rayInfo.Parameters = CloneCastParams(v2.RayInfo.Parameters) -- inferred equivalent call
	end

	local flag = false

	if state.CosmeticBulletProvider == nil then
		if v2.RayInfo.CosmeticBulletObject ~= nil then
			v2.RayInfo.CosmeticBulletObject = v2.RayInfo.CosmeticBulletObject:Clone()
			v2.RayInfo.CosmeticBulletObject.CFrame = CFrame.new(origin2, origin2 + vector3)
			v2.RayInfo.CosmeticBulletObject.Parent = state.CosmeticBulletContainer
		end
	elseif TypeMarshaller(state.CosmeticBulletProvider) == "PartCache" then
		if v2.RayInfo.CosmeticBulletObject ~= nil then
			warn("Do not define FastCastBehavior.CosmeticBulletTemplate and FastCastBehavior.CosmeticBulletProvider at the same time! The provider will be used, and CosmeticBulletTemplate will be set to nil.")
			v2.RayInfo.CosmeticBulletObject = nil
			state.CosmeticBulletTemplate = nil
		end

		v2.RayInfo.CosmeticBulletObject = state.CosmeticBulletProvider:GetPart()
		v2.RayInfo.CosmeticBulletObject.CFrame = CFrame.new(origin2, origin2 + vector3)
		flag = true
	else
		warn("FastCastBehavior.CosmeticBulletProvider was not an instance of the PartCache module (an external/separate model)! Are you inputting an instance created via PartCache.new? If so, are you on the latest version of PartCache? Setting FastCastBehavior.CosmeticBulletProvider to nil.")
		state.CosmeticBulletProvider = nil
	end

	local v3

	if flag then
		v3 = state.CosmeticBulletProvider.CurrentCacheParent
	else
		v3 = state.CosmeticBulletContainer
	end

	if state.AutoIgnoreContainer == true and v3 ~= nil then
		local filterDescendantsInstances = v2.RayInfo.Parameters.FilterDescendantsInstances

		if Table.find(filterDescendantsInstances, v3) == nil then
			Table.insert(filterDescendantsInstances, v3)
			v2.RayInfo.Parameters.FilterDescendantsInstances = filterDescendantsInstances
		end
	end

	local v4

	if RunService:IsClient() then
		v4 = RunService.RenderStepped
	else
		v4 = RunService.Heartbeat
	end

	setmetatable(v2, ActiveCast)

	v2.StateInfo.UpdateConnection = v4:Connect(function(p)
		if v2.StateInfo.Paused then
			return
		end

		PrintDebug("Casting for frame.") -- inferred equivalent call
		local trajectory = v2.StateInfo.Trajectories[#v2.StateInfo.Trajectories]

		if
			v2.StateInfo.HighFidelityBehavior == 3
			and trajectory.Acceleration ~= Vector3.new()
			and v2.StateInfo.HighFidelitySegmentSize > 0
		then
			local lastTime = tick()

			if v2.StateInfo.IsActivelyResimulating then
				v2:Terminate()
				error("Cascading cast lag encountered! The caster attempted to perform a high fidelity cast before the previous one completed, resulting in exponential cast lag. Consider increasing HighFidelitySegmentSize.")
			end

			v2.StateInfo.IsActivelyResimulating = true

			local origin = trajectory.Origin
			local v5 = v2.StateInfo.TotalRuntime - trajectory.StartTime
			local initialVelocity = trajectory.InitialVelocity
			local acceleration = trajectory.Acceleration
			local positionAtTime = GetPositionAtTime(v5, origin, initialVelocity, acceleration) -- inferred equivalent call
			local _ = GetVelocityAtTime(v5, initialVelocity, acceleration) -- inferred equivalent call
			local _ = v2.StateInfo.TotalRuntime - trajectory.StartTime

			v2.StateInfo.TotalRuntime += p

			local v6 = v2.StateInfo.TotalRuntime - trajectory.StartTime
			local positionAtTime2 = GetPositionAtTime(v6, origin, initialVelocity, acceleration) -- inferred equivalent call
			local velocityAtTime = GetVelocityAtTime(v6, initialVelocity, acceleration) -- inferred equivalent call
			local v7 = (positionAtTime2 - positionAtTime).Unit * velocityAtTime.Magnitude * p
			local raycastResult = v2.RayInfo.WorldRoot:Raycast(positionAtTime, v7, v2.RayInfo.Parameters)

			if raycastResult ~= nil then
				positionAtTime2 = raycastResult.Position
			end

			local magnitude = (positionAtTime2 - positionAtTime).Magnitude

			v2.StateInfo.TotalRuntime -= p

			local v8 = math.floor(magnitude / v2.StateInfo.HighFidelitySegmentSize)
			local v9 = v8 == 0 and 1 or v8

			local v10 = p / v9

			for i = 1, v9 do
				if getmetatable(v2) == nil then
					return
				end

				if v2.StateInfo.CancelHighResCast then
					v2.StateInfo.CancelHighResCast = false
					break
				end

				PrintDebug("[" .. i .. "] Subcast of time increment " .. v10) -- inferred equivalent call
				SimulateCast(v2, v10, true)
			end

			if getmetatable(v2) == nil then
				return
			end

			v2.StateInfo.IsActivelyResimulating = false

			if tick() - lastTime > 0.08 then
				warn("Extreme cast lag encountered! Consider increasing HighFidelitySegmentSize.")
			end
		else
			SimulateCast(v2, p, false)
		end
	end)

	return v2
end

function ActiveCast.SetStaticFastCastReference(p)
	v = p
end

local function ModifyTransformation(p, initialVelocity: Vector3?, acceleration: Vector3?, origin: Vector3?)
	local trajectories = p.StateInfo.Trajectories
	local trajectory = trajectories[#trajectories]

	if trajectory.StartTime == p.StateInfo.TotalRuntime then
		if initialVelocity == nil then
			initialVelocity = trajectory.InitialVelocity
		end

		if acceleration == nil then
			acceleration = trajectory.Acceleration
		end

		if origin == nil then
			origin = trajectory.Origin
		end

		trajectory.Origin = origin
		trajectory.InitialVelocity = initialVelocity
		trajectory.Acceleration = acceleration
	else
		trajectory.EndTime = p.StateInfo.TotalRuntime

		local v2, v3 = unpack(GetLatestTrajectoryEndInfo(p)) -- inferred equivalent call

		if initialVelocity == nil then
			initialVelocity = v3
		end

		if acceleration == nil then
			acceleration = trajectory.Acceleration
		end

		if origin == nil then
			origin = v2
		end

		Table.insert(p.StateInfo.Trajectories, {
			StartTime = p.StateInfo.TotalRuntime,
			EndTime = -1,
			Origin = origin,
			InitialVelocity = initialVelocity,
			Acceleration = acceleration
		})

		p.StateInfo.CancelHighResCast = true
	end
end

function ActiveCast:SetVelocity(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetVelocity",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	ModifyTransformation(self, vector3, nil, nil)
end

function ActiveCast:SetAcceleration(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetAcceleration",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	ModifyTransformation(self, nil, vector3, nil)
end

function ActiveCast:SetPosition(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetPosition",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	ModifyTransformation(self, nil, nil, vector3)
end

function ActiveCast:GetVelocity()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetVelocity",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	local trajectory = self.StateInfo.Trajectories[#self.StateInfo.Trajectories]
	return GetVelocityAtTime( -- inferred equivalent call
		self.StateInfo.TotalRuntime - trajectory.StartTime,
		trajectory.InitialVelocity,
		trajectory.Acceleration
	)
end

function ActiveCast:GetAcceleration()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetAcceleration",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	return self.StateInfo.Trajectories[#self.StateInfo.Trajectories].Acceleration
end

function ActiveCast:GetPosition()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetPosition",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	local trajectory = self.StateInfo.Trajectories[#self.StateInfo.Trajectories]
	return GetPositionAtTime( -- inferred equivalent call
		self.StateInfo.TotalRuntime - trajectory.StartTime,
		trajectory.Origin,
		trajectory.InitialVelocity,
		trajectory.Acceleration
	)
end

function ActiveCast:AddVelocity(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"AddVelocity",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self:SetVelocity(self:GetVelocity() + vector3)
end

function ActiveCast:AddAcceleration(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"AddAcceleration",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self:SetAcceleration(self:GetAcceleration() + vector3)
end

function ActiveCast:AddPosition(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"AddPosition",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self:SetPosition(self:GetPosition() + vector3)
end

function ActiveCast.Pause(p)
	assert(
		getmetatable(p) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Pause",
			"ActiveCast.new(...)"
		)
	)
	assert(p.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	p.StateInfo.Paused = true
end

function ActiveCast.Resume(p)
	assert(
		getmetatable(p) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Resume",
			"ActiveCast.new(...)"
		)
	)
	assert(p.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	p.StateInfo.Paused = false
end

function ActiveCast:Terminate()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Terminate",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")

	local trajectories = self.StateInfo.Trajectories
	trajectories[#trajectories].EndTime = self.StateInfo.TotalRuntime

	self.StateInfo.UpdateConnection:Disconnect()

	self.Caster.CastTerminating:FireSync(self)

	self.StateInfo.UpdateConnection = nil

	self.Caster = nil
	self.StateInfo = nil
	self.RayInfo = nil
	self.UserData = nil
	setmetatable(self, nil)
end

return ActiveCast