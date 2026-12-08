local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))
local Track = require((Game.ProMode:WaitForChild("Track")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local Skeleton = require((Game.MannequinAnimation:WaitForChild("Skeleton")))
local Emotes = require((Game:WaitForChild("Emotes")))

local Bodies = {}
Bodies.BLEND_IN = 0.18
Bodies.BLEND_OUT = 0.3
local cframe = CFrame.fromMatrix(
	Vector3.new(0, 0, 0),
	Vector3.new(0, 0, -1),
	Vector3.new(0, -1, 0),
	Vector3.new(-1, 0, 0)
)
Bodies.PROPS = {
	Whistle = {
		hand = "RightHand",
		grip = CFrame.new(0, -0.3, 0) * cframe
	},
	Flag = {
		hand = "RightHand",
		grip = CFrame.new(0, -0.22, 0) * cframe
	},
	YellowCard = {
		hand = "RightHand",
		grip = CFrame.new(0, -0.36, -0.06) * cframe
	},
	RedCard = {
		hand = "RightHand",
		grip = CFrame.new(0, -0.36, -0.06) * cframe
	}
}

local v = {}
local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local v2 = {}
local object3 = setmetatable({}, { __mode = "k" })
local function v3(): nil
	return nil
end

local function smoothstep(value: number) -- 1 equivalent call inferred from this helper
	local v4 = math.clamp(value, 0, 1)
	return v4 * v4 * (3 - v4 * 2)
end

local function now() -- 3 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function wanted(instance)
	local attribute = instance:GetAttribute(ProMode.GESTURE)
	local decodeGesture, v4 = ProMode.decodeGesture(attribute)

	if decodeGesture then
		return decodeGesture, v4, attribute
	end

	if instance:GetAttribute(ProMode.THROWING) ~= true then
		return nil, 0, ""
	end

	local v5 = instance:GetAttribute("ProThrowSince")

	if type(v5) ~= "number" then
		v5 = now() -- inferred equivalent call
	end

	return "ThrowHold", v5, "ThrowHold"
end

local function hook(object4, p, data, p2: number)
	local v4 = object[object4]

	if v4 then
		local tr = v4.tr
		local v5 = math.clamp(now() - v4.t0, 0, tr.duration) -- inferred equivalent call
		local v6 = smoothstep((now() - v4.t0) / Bodies.BLEND_IN) -- inferred equivalent call

		if tr.upper then
			local joints = Track.joints(tr, v5)
			local last = { pelvis = p.pelvis, q = table.clone(p.q) }

			for _, v7 in tr.upper do
				local joint = joints[v7]
				local v8 = last.q[v7]

				if joint and v8 then
					last.q[v7] = v8:Lerp(joint, v6)
				elseif joint then
					last.q[v7] = joint
				end
			end

			v4.last = last
			return last
		else
			local anchor = Emotes.anchorOf(Vector3.new(data.pos.X, data.groundY, data.pos.Z), Emotes.yawOf(data.rootCF))
			local lerped = Track.pose(object4.skeleton, tr, v5, anchor)

			if v6 < 1 then
				lerped = Skeleton.lerp(p, lerped, v6, data.rootCF)
			end

			local underGround = object4:_underGround(lerped, data.groundY)

			if underGround > 0 then
				lerped.pelvis += Vector3.new(0, underGround, 0)
			end

			v4.last = lerped
			return lerped
		end
	else
		local poseHook = MannequinAnimation.poseHook

		if poseHook then
			return (poseHook(object4, p, data, p2))
		end

		return p
	end
end

local function setGesture(object4, k)
	local name, t0, v4 = wanted(k)
	local v5 = object[object4]

	if v5 and v5.key == v4 then
		return
	end

	if v5 then
		object[object4] = nil

		if v5.last and object4.enabled and not object4.physical then
			object4:blendFrom(v5.last, Bodies.BLEND_OUT, true)
		end
	end

	if not name then
		return
	end

	local tr = Track.get(name)

	if not tr then
		return
	end

	if not object2[object4] then
		object2[object4] = true
		object4.poseHook = hook
	end

	object[object4] = {
		key = v4,
		name = name,
		tr = tr,
		t0 = t0,
		last = nil
	}
end

local function prop(parent, childName: string)
	local clonesByChildName = v2[parent]

	if not clonesByChildName then
		clonesByChildName = {}
		v2[parent] = clonesByChildName
	end

	if clonesByChildName[childName] then
		return clonesByChildName[childName]
	end

	local props = Game.ProMode:FindFirstChild("Props")
	local model = props and props:FindFirstChild(childName)
	local v4 = Bodies.PROPS[childName]
	local part = parent:FindFirstChild(v4.hand)

	if not (model and model:IsA("Model") and part and part:IsA("BasePart")) then
		return nil
	end

	local clone = model:Clone()
	clone:PivotTo(part.CFrame * v4.grip)

	for _, part2 in clone:GetDescendants() do
		if not part2:IsA("BasePart") then
			continue
		end

		part2.Anchored = false
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.Massless = true
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = part
		weldConstraint.Part1 = part2
		weldConstraint.Parent = part2
	end

	clone.Parent = parent
	clonesByChildName[childName] = clone
	return clone
end

local function showProp(instance, p: string, flag: boolean)
	local folder

	if flag then
		folder = prop(instance, p)
	else
		folder = v2[instance] and v2[instance][p]
	end

	if folder then
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = flag and 0 or 1
			end
		end
	end
end

local function updateProps(model)
	local attribute = model:GetAttribute(ProMode.REFEREE_ROLE)

	if attribute == "Head" then
		local proCard = model:GetAttribute("ProCard")
		showProp(model, "YellowCard", proCard == "Yellow")
		showProp(model, "RedCard", proCard == "Red")
		showProp(model, "Whistle", proCard == nil)
	elseif attribute == "LineNear" or attribute == "LineFar" then
		showProp(model, "Flag", true)
	end
end

local LowPerf = script.Parent.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local _ = {
	BallRange = 40,
	MeRange = 30,
	OffScreen = 0.05,
	Tiny = 1 / 30,
	TinyPixels = 40,
	Margin = 0.15,
	Height = 8.4
}

local function lodWait(instance, object4, vector3: Vector3?, vector3_2: Vector3?, object5)
	if
		object[object4]
		or object4.physical
		or object4.remote
		or object4.blend
		or object4.body
		or instance:GetAttribute("BodyState") ~= "Animated"
		or object4._packets ~= nil and object4:_packets(os.clock())
	then
		return 0
	end

	local position = object4.root.Position

	if vector3 and (position - vector3).Magnitude < 40 or vector3_2 and (position - vector3_2).Magnitude < 30 then
		return 0
	end

	local v4 = not (module and (position - (vector3_2 or object5.Focus.Position)).Magnitude > module.bodyFar()) and 0
		or 1 / module.Config.BODY_RATE

	local viewportSize = object5.ViewportSize
	local v5 = viewportSize.X * 0.15
	local v6 = viewportSize.Y * 0.15
	local worldToViewportPoint = object5:WorldToViewportPoint(position)

	if
		worldToViewportPoint.Z <= 0
		or worldToViewportPoint.X < -v5
		or worldToViewportPoint.X > viewportSize.X + v5
		or worldToViewportPoint.Y < -v6
		or worldToViewportPoint.Y > viewportSize.Y + v6
	then
		return (math.max(0.05, v4))
	end

	return (math.max(
		8.4 * (viewportSize.Y / (math.tan(math.rad(object5.FieldOfView) / 2) * 2)) / worldToViewportPoint.Z < 40 and 1 / 30 or 0,
		v4
	))
end

local function newAnimator(model)
	for _ = 1, 40 do
		local success, result = pcall(MannequinAnimation.new, model)

		if success then
			return result
		end

		if not model.Parent then
			return nil
		end

		task.wait(0.25)
	end

	return nil
end

local function addReferee(model)
	if model:IsA("Model") and not v[model] then
		task.spawn(function()
			local v4 = newAnimator(model)

			if not v4 then
				warn("[Pro] a referee's body couldn't be posed")
				return
			end

			if not model.Parent then
				v4:destroy()
				return
			end

			v[model] = v4
			updateProps(model)
			model:GetAttributeChangedSignal("ProCard"):Connect(function()
				updateProps(model)
			end)
		end)
	end
end

local function removeReferee(k) -- 1 equivalent call inferred from this helper
	local v4 = v[k]
	v[k] = nil
	v2[k] = nil

	if v4 then
		v4:destroy()
	end
end

function Bodies.start(p)
	if p and type(p.getAnimator) == "function" then
		v3 = p.getAnimator
	end

	for _, model in CollectionService:GetTagged(ProMode.REFEREE_TAG) do
		if not model:IsA("Model") or v[model] then
			continue
		end

		task.spawn(function()
			local v4 = newAnimator(model)

			if not v4 then
				warn("[Pro] a referee's body couldn't be posed")
				return
			end

			if not model.Parent then
				v4:destroy()
				return
			end

			v[model] = v4
			updateProps(model)
			model:GetAttributeChangedSignal("ProCard"):Connect(function()
				updateProps(model)
			end)
		end)
	end

	CollectionService:GetInstanceAddedSignal(ProMode.REFEREE_TAG):Connect(addReferee)
	CollectionService:GetInstanceRemovedSignal(ProMode.REFEREE_TAG):Connect(removeReferee)

	local v4 = nil
	RunService:BindToRenderStep("ProReferees", Enum.RenderPriority.Camera.Value - 2, function(p2: number)
		if not (v4 and v4.Parent) then
			local ballView = workspace:FindFirstChild("BallView")

			if not (ballView and ballView:IsA("BasePart")) then
				ballView = nil
			end

			v4 = ballView
		end

		local currentCamera

		if workspace:GetAttribute("AnimLod") ~= false then
			currentCamera = workspace.CurrentCamera
		end

		local character = Players.LocalPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")
		local position

		if characterRoot and characterRoot:IsA("BasePart") then
			position = characterRoot.Position
		end

		for k, v5 in v do
			if k.Parent then
				setGesture(v5, k)
				local position2

				if v4 then
					position2 = v4.Position
				end

				v5.lookTarget = position2
				local lodSince = (v5.lodSince or 0) + p2
				local success, result

				if currentCamera then
					success, result = pcall(lodWait, k, v5, position2, position, currentCamera)
				else
					success = true
					result = 0
				end

				if success and lodSince + p2 / 2 < result then
					v5.lodSince = lodSince
					v5.pendingPelvis = nil
				else
					v5.lodSince = 0
					local success2, result2 = pcall(v5.step, v5, lodSince)

					if not success2 then
						warn("[Pro] posing a referee: " .. tostring(result2))
					end
				end
			else
				removeReferee(k) -- inferred equivalent call
			end
		end

		for _, model in CollectionService:GetTagged("MannequinCharacter") do
			if not (model:IsA("Model") and (model:GetAttribute(ProMode.GESTURE) ~= nil or model:GetAttribute(ProMode.THROWING) ~= nil)) then
				continue
			end

			object3[model] = true
		end

		for k in object3 do
			if k:GetAttribute(ProMode.THROWING) == true and k:GetAttribute("ProThrowSince") == nil then
				k:SetAttribute("ProThrowSince", now())
			elseif k:GetAttribute(ProMode.THROWING) ~= true then
				k:SetAttribute("ProThrowSince", nil)
			end

			local v5 = v3(k)

			if v5 then
				setGesture(v5, k)
			end

			if not (k:GetAttribute(ProMode.GESTURE) == nil and k:GetAttribute(ProMode.THROWING) == nil) then
				continue
			end

			object3[k] = nil
		end
	end)
	RunService.PreSimulation:Connect(function(dt: number)
		for _, v5 in v do
			pcall(v5.preSimulate, v5, dt)
		end
	end)
	RunService.PostSimulation:Connect(function()
		for _, v5 in v do
			pcall(v5.postSimulate, v5)
		end
	end)
end

return Bodies