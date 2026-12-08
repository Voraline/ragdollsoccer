local RealisticDOF = {}
RealisticDOF.__index = RealisticDOF

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local v = {}
local LocalPlayer = Players.LocalPlayer

function RealisticDOF:GetDefaultSettings()
	local raycastParams = RaycastParams.new()
	raycastParams.IgnoreWater = true
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

	return {
		SmoothTransitions = false,
		TransitionTime = 0.25,
		TransitionThreshold = 20,
		IgnoreGuiInset = true,
		RaycastParameters = raycastParams,
		RayLength = 200,
		CompatibilityForFirstPerson = true,
		NearIntensity = 0.35,
		FarIntensity = 0.65,
		FirstPersonThreshold = 2,
		MaxFocusDistance = 200,
		MinFocusDistance = 0.05,
		FilterTranslucentParts = true,
		InFocusRadius = 25
	}
end

v.AlreadyFiltered = {}
v.Count = 0
local settings = RealisticDOF:GetDefaultSettings()

v.TweenInfo = TweenInfo.new(settings.TransitionTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

function RealisticDOF.GetSettings(_)
	return settings
end

function RealisticDOF:AddToRaycastFilter(p)
	local filterDescendantsInstances = settings.RaycastParameters.FilterDescendantsInstances
	table.insert(filterDescendantsInstances, p)
	settings.RaycastParameters.FilterDescendantsInstances = filterDescendantsInstances
	v.FilterCache = filterDescendantsInstances
	return filterDescendantsInstances
end

function RealisticDOF:RemoveFromRaycastFilter(p)
	local filterDescendantsInstances = settings.RaycastParameters.FilterDescendantsInstances
	local v2 = false

	for k, filterDescendantsInstance in pairs(filterDescendantsInstances) do
		if filterDescendantsInstance == p then
			table.remove(filterDescendantsInstances, k)
			v2 = true
			break
		end
	end

	if not v2 then
		return
	end

	v.FilterCache = filterDescendantsInstances
	settings.RaycastParameters.FilterDescendantsInstances = filterDescendantsInstances
	return filterDescendantsInstances
end

function RealisticDOF.ApplySettings(_, data)
	assert(type(data) == "table", "Function ApplySettings takes a table as an argument! You gave: " .. type(data))
	assert(
		data.IgnoreGuiInset ~= nil or type(data.IgnoreGuiInset) ~= "boolean",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"IgnoreGuiInset"
		)
	)
	assert(
		data.RaycastParameters ~= nil or typeof(data.RaycastParameters) ~= "RaycastParams",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"RaycastParameters"
		)
	)
	assert(
		data.RayLength ~= nil or type(data.RayLength) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"RayLength"
		)
	)
	assert(
		data.NearIntensity ~= nil or type(data.NearIntensity) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"NearIntensity"
		)
	)
	assert(
		data.FarIntensity ~= nil or type(data.FarIntensity) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"FarIntensity"
		)
	)
	assert(
		data.CompatibilityForFirstPerson ~= nil or type(data.CompatibilityForFirstPerson) == "boolean",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"CompatibilityForFirstPerson"
		)
	)
	assert(
		data.FirstPersonThreshold ~= nil or type(data.FirstPersonThreshold) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"FirstPersonThreshold"
		)
	)
	assert(
		data.MaxFocusDistance ~= nil or type(data.MaxFocusDistance) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"MaxFocusDistance"
		)
	)
	assert(
		data.MinFocusDistance ~= nil or type(data.MinFocusDistance) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"MinFocusDistance"
		)
	)
	assert(
		data.FilterTranslucentParts ~= nil or type(data.FilterTranslucentParts) ~= "boolean",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"FilterTranslucentParts"
		)
	)
	assert(
		data.InFocusRadius ~= nil or type(data.InFocusRadius) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"InFocusRadius"
		)
	)
	assert(
		data.SmoothTransitions ~= nil or type(data.SmoothTransitions) ~= "boolean",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"SmoothTransitions"
		)
	)
	assert(
		data.TransitionTime ~= nil or type(data.TransitionTime) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"TransitionTime"
		)
	)
	assert(
		data.TransitionThreshold ~= nil or type(data.TransitionThreshold) ~= "number",
		string.format(
			"Argument 1 of Function ApplySettings's %q property is missing, nil, or of incorrect type.",
			"TransitionThreshold"
		)
	)

	settings = data
end

local function CreateDOF(parent)
	local dynamicDepthOfField = Instance.new("DepthOfFieldEffect")
	dynamicDepthOfField.Name = "DynamicDepthOfField"
	dynamicDepthOfField.Parent = parent
	dynamicDepthOfField.NearIntensity = settings.NearIntensity
	dynamicDepthOfField.FarIntensity = settings.FarIntensity
	dynamicDepthOfField.InFocusRadius = settings.InFocusRadius
	return dynamicDepthOfField
end

local function CreateRay(character, p, p2)
	local camera = v.Camera
	local halfViewportSize = camera.ViewportSize / 2
	local vector2 = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2 - GuiService:GetGuiInset().Y / 2)

	if v.Transitioning then
		return
	end

	local v2

	if p and p2 then
		v2 = Ray.new(p, v.Camera.CFrame.LookVector * (p2 * 2))
	elseif settings.IgnoreGuiInset then
		v2 = camera:ViewportPointToRay(halfViewportSize.X, halfViewportSize.Y)
	else
		v2 = camera:ScreenPointToRay(vector2.X, vector2.Y)
	end

	if settings.CompatibilityForFirstPerson and not settings.IgnoreCharacter and character then
		if ((character:FindFirstChild("Head") or character.PrimaryPart).CFrame.Position - camera.CFrame.Position).Magnitude <= settings.FirstPersonThreshold then
			if not v.FilterCache then
				v.FilterCache = settings.RaycastParameters.FilterDescendantsInstances
			end

			if not v.InsertCharacterToBlacklist then
				v.InsertCharacterToBlacklist = true
				RealisticDOF:AddToRaycastFilter(character)
			end
		else
			v.InsertCharacterToBlacklist = false
			RealisticDOF:RemoveFromRaycastFilter(character)
			settings.RaycastParameters.FilterDescendantsInstances = v.FilterCache
				or settings.RaycastParameters.FilterDescendantsInstances
		end
	end

	return workspace:Raycast(v2.Origin, v2.Direction * settings.RayLength, settings.RaycastParameters), v2.Direction
end

local function SetFocusDistance(magnitude)
	if settings.SmoothTransitions then
		if not v.Transitioning then
			if math.abs(v.dof.FocusDistance - magnitude) >= settings.TransitionThreshold then
				local tween = TweenService:Create(v.dof, v.TweenInfo, {
					FocusDistance = math.clamp(magnitude, settings.MinFocusDistance, settings.MaxFocusDistance)
				})
				tween:Play()
				v.Transitioning = true
				coroutine.wrap(function()
					tween.Completed:Wait()
					v.Transitioning = false
				end)()
			else
				v.dof.FocusDistance = math.clamp(magnitude, settings.MinFocusDistance, settings.MaxFocusDistance)
				v.Count = 0
			end
		end
	else
		v.dof.FocusDistance = math.clamp(magnitude, settings.MinFocusDistance, settings.MaxFocusDistance)
		v.Count = 0
	end
end

function RecursiveRay(p, p2, p3)
	v.Count += 1

	if v.Count < 5 then
		local v2, _ = CreateRay(v.Character, p2, p3)

		if v2 then
			local magnitude = (v2.Position - p.CFrame.Position).Magnitude

			if not v2.Instance then
				SetFocusDistance(magnitude)
				return
			end

			local instance = v2.Instance

			if instance:IsA("BasePart") then
				if instance.Transparency > 0 and settings.FilterTranslucentParts then
					if not v.AlreadyFiltered[instance] then
						v.AlreadyFiltered[instance] = true
						RealisticDOF:AddToRaycastFilter(instance)
					end

					RecursiveRay(p, v2.Position, magnitude)
				else
					if v.AlreadyFiltered[instance] then
						v.AlreadyFiltered[instance] = false
						RealisticDOF:RemoveFromRaycastFilter(instance)
					end

					SetFocusDistance(magnitude)
				end
			else
				v.dof.FocusDistance = math.clamp(magnitude, settings.MinFocusDistance, settings.MaxFocusDistance)
				v.Count = 0
			end
		else
			v.dof.FocusDistance = settings.MaxFocusDistance
			v.Count = 0
		end
	end
end

function RealisticDOF.Start(_)
	if not settings then
		settings = RealisticDOF:GetDefaultSettings()
	end

	if v.RunEvent then
		warn("You already started the module!")
	else
		v.RunEvent = RunService.Heartbeat:Connect(function(_)
			v.Camera = workspace.CurrentCamera
			v.Character = LocalPlayer.Character
			local camera = v.Camera

			if camera then
				local dynamicDepthOfField = v.dof

				if not dynamicDepthOfField then
					dynamicDepthOfField = Instance.new("DepthOfFieldEffect")
					dynamicDepthOfField.Name = "DynamicDepthOfField"
					dynamicDepthOfField.Parent = camera
					dynamicDepthOfField.NearIntensity = settings.NearIntensity
					dynamicDepthOfField.FarIntensity = settings.FarIntensity
					dynamicDepthOfField.InFocusRadius = settings.InFocusRadius
				end

				v.dof = dynamicDepthOfField
				RecursiveRay(camera, nil, nil)
			end
		end)
	end
end

function RealisticDOF.Stop(_)
	assert(v.RunEvent ~= nil, "You can't stop the realistic depth of field if you never started it...")

	v.RunEvent:Disconnect()
	v.RunEvent = nil
end

return RealisticDOF