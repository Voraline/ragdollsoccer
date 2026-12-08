local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))
local Tuning = require((Game:WaitForChild("MannequinAnimation"):WaitForChild("Tuning")))

local LocalPlayer = Players.LocalPlayer

local Tackles = {
	ON = false,
	LOOK = 0.8,
	CLEAR = 3.5,
	MIN_SPEED = 6,
	CALL_NEAR = 30,
	NEAR = 8
}

local v = { "LeftThigh", "LeftShin", "LeftFoot", "RightThigh", "RightShin", "RightFoot" }

local function boxDistance(part, vector3: Vector3)
	local halfSize = part.Size / 2
	local pointToObjectSpace = part.CFrame:PointToObjectSpace(vector3)
	return (pointToObjectSpace - Vector3.new(
		math.clamp(pointToObjectSpace.X, -halfSize.X, halfSize.X),
		math.clamp(pointToObjectSpace.Y, -halfSize.Y, halfSize.Y),
		(math.clamp(pointToObjectSpace.Z, -halfSize.Z, halfSize.Z))
	)).Magnitude
end

local function touchedLeg(model, vector3: Vector3, p: number)
	for _, childName in v do
		local part = model:FindFirstChild(childName)

		if part and part:IsA("BasePart") and boxDistance(part, vector3) <= p then
			return childName
		end
	end

	return nil
end

local function watchCalls(object, getAnimator) -- 1 equivalent call inferred from this helper
	local physicalAt = nil
	local modelSet = {}
	RunService.PostSimulation:Connect(function()
		local character = LocalPlayer.Character
		local v2 = character and getAnimator(character)
		local body = v2 and v2.body

		if not character or not body or not body.active or body.mode ~= "Slide" then
			physicalAt = nil
			return
		end

		if body.physicalAt ~= physicalAt then
			physicalAt = body.physicalAt
			table.clear(modelSet)
		end

		local pelvis = character:FindFirstChild("Pelvis")

		if not (pelvis and pelvis:IsA("BasePart")) then
			return
		end

		local assemblyLinearVelocity = pelvis.AssemblyLinearVelocity
		local vector3 = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z)
		local magnitude = vector3.Magnitude

		if not (Tackles.MIN_SPEED <= magnitude and magnitude < 1e999) then
			return
		end

		local position = pelvis.Position

		for _, model in CollectionService:GetTagged(ProMode.REFEREE_TAG) do
			if not model:IsA("Model") or modelSet[model] or model:GetAttribute("BodyState") ~= "Animated" then
				continue
			end

			local root = model:FindFirstChild("Root")

			if not (root and root:IsA("BasePart")) then
				continue
			end

			local v3 = root.Position - position
			local vector3_2 = Vector3.new(v3.X, 0, v3.Z)

			if vector3_2.Magnitude > Tackles.CALL_NEAR then
				continue
			end

			local v4 = math.clamp(vector3_2:Dot(vector3) / (magnitude * magnitude), 0, Tackles.LOOK)

			if not (v4 >= 0.03 and (vector3_2 - vector3 * v4).Magnitude <= Tackles.CLEAR) then
				continue
			end

			modelSet[model] = true
			object:FireServer("SlideAtReferee", {
				ref = model,
				at = workspace:GetServerTimeNow() + v4
			})
		end
	end)
end

function Tackles.start(object, p)
	local getAnimator = p and p.getAnimator

	if type(getAnimator) ~= "function" then
		warn("[Pro] no MannequinClient.getAnimator: slides won't take the referees' legs")
	elseif Tackles.ON then
		local physicalAt = nil
		local positionsByChildName = {}
		local modelSet = {}
		RunService.PostSimulation:Connect(function()
			local character = LocalPlayer.Character
			local v2 = character and getAnimator(character)
			local body = v2 and v2.body

			if not character or not body or not body.active or body.mode ~= "Slide" or not body.legParams then
				physicalAt = nil
				return
			end

			if body.physicalAt ~= physicalAt then
				physicalAt = body.physicalAt
				table.clear(positionsByChildName)
				table.clear(modelSet)
			end

			local tagged = CollectionService:GetTagged(ProMode.REFEREE_TAG)
			local pelvis = character:FindFirstChild("Pelvis")

			for _, childName in v do
				local part = character:FindFirstChild(childName)

				if not (part and part:IsA("BasePart")) then
					continue
				end

				local position = part.Position
				local v3 = positionsByChildName[childName] or position
				positionsByChildName[childName] = position

				local v4 = (position + v3) * 0.5
				local v5 = Tuning.Slide.ContactRadius + (position - v3).Magnitude * 0.5

				for _, model in tagged do
					if not model:IsA("Model") or modelSet[model] or model:GetAttribute("BodyState") ~= "Animated" then
						continue
					end

					local root = model:FindFirstChild("Root")

					if not root or not root:IsA("BasePart") or (root.Position - v4).Magnitude > Tackles.NEAR then
						continue
					end

					local part2 = touchedLeg(model, v4, v5)

					if not part2 then
						continue
					end

					modelSet[model] = true
					local v6

					if pelvis and pelvis:IsA("BasePart") then
						v6 = pelvis.AssemblyLinearVelocity
					else
						v6 = part.AssemblyLinearVelocity
					end

					object:FireServer("TackleReferee", { ref = model, part = part2, v = v6 })
				end
			end
		end)
	else
		watchCalls(object, getAnimator) -- inferred equivalent call
	end
end

return Tackles