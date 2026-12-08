local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local IconicGlow = {
	TAG = "IconicGlow",
	STEP_ATTR = "GlowStep",
	STEADY_ATTR = "GlowSteady",
	LOW_ATTR = "LowPerf",
	REMOTE = "GoalPopup",
	PERIOD = 3,
	RUN = 1.1,
	WIDTH = 1.3,
	REST = 0.4,
	BLAZE = 5,
	SHIMMER = 0.2,
	SPARKS = 4,
	RANGE = 150,
	RATE = 1 / 30
}

local v = {}
local v2 = {}
local random = Random.new()

local function gather(p)
	local steps = {}
	local maxValue = 0

	for _, part in p.part:GetChildren() do
		local attribute = part:GetAttribute(IconicGlow.STEP_ATTR)

		if not (part:IsA("BasePart") and type(attribute) == "number") then
			continue
		end

		table.insert(steps, {
			part = part,
			k = attribute,
			steady = part:GetAttribute(IconicGlow.STEADY_ATTR) == true,
			shown = -1
		})
		maxValue = math.max(maxValue, attribute)
	end

	table.sort(steps, function(a, b): boolean
		return a.k < b.k
	end)

	p.steps = steps
	p.n = maxValue
	p.still = false
end

local function untrack(part) -- 1 equivalent call inferred from this helper
	local v3 = v[part]
	v[part] = nil

	if v3 then
		for _, conn in v3.conns do
			conn:Disconnect()
		end
	end

	local connection = v2[part]
	v2[part] = nil

	if connection then
		connection:Disconnect()
	end
end

local function fn(part)
	if not part:IsA("BasePart") or v[part] then
		return
	end

	if part:IsDescendantOf(workspace) then
		local v3 = {
			part = part,
			steps = {},
			n = 0,
			offset = random:NextNumber() * IconicGlow.PERIOD,
			blazeUntil = 0,
			sparkAgain = nil,
			still = false,
			conns = {}
		}

		gather(v3)

		table.insert(v3.conns, part.ChildAdded:Connect(function()
			gather(v3)
		end))
		table.insert(v3.conns, part.ChildRemoved:Connect(function()
			gather(v3)
		end))
		table.insert(v3.conns, part.AncestryChanged:Connect(function()
			if not part:IsDescendantOf(workspace) then
				untrack(part) -- inferred equivalent call

				if part.Parent then
					fn(part)
				end
			end
		end))
		v[part] = v3
	elseif not v2[part] then
		v2[part] = part.AncestryChanged:Connect(function()
			if part:IsDescendantOf(workspace) then
				local connection = v2[part]
				v2[part] = nil

				if connection then
					connection:Disconnect()
				end

				fn(part)
			end
		end)
	end
end

local function sparkle(p)
	for _, emitter in p.part:GetDescendants() do
		if emitter:IsA("ParticleEmitter") and emitter.Name == "Glint" then
			emitter:Emit(IconicGlow.SPARKS)
		end
	end
end

function IconicGlow.blaze(ancestor)
	local now = os.clock()

	for k, v3 in v do
		if not k:IsDescendantOf(ancestor) then
			continue
		end

		v3.blazeUntil = now + IconicGlow.BLAZE
		v3.sparkAgain = now + IconicGlow.BLAZE / 2
		v3.still = false
		sparkle(v3)
	end
end

local total = 0
local function update(p: number)
	total += p

	if total < IconicGlow.RATE then
		return
	end

	total = 0

	if next(v) == nil then
		return
	end

	local currentCamera = workspace.CurrentCamera
	local position

	if currentCamera then
		position = currentCamera.CFrame.Position
	end

	local now = os.clock()
	local localPlayer = Players.LocalPlayer
	local v3

	if localPlayer == nil then
		v3 = false
	else
		v3 = localPlayer:GetAttribute(IconicGlow.LOW_ATTR) == true
	end

	for k, v4 in v do
		local v5 = now < v4.blazeUntil
		local v6 = position ~= nil and (k.Position - position).Magnitude <= IconicGlow.RANGE
		local v7 = v5 or v6 and not v3

		if not (v7 or not v4.still) then
			continue
		end

		v4.still = not v7

		if v5 and v4.sparkAgain and v4.sparkAgain <= now then
			v4.sparkAgain = nil
			sparkle(v4)
		end

		local v8 = (now + v4.offset) % IconicGlow.PERIOD / IconicGlow.RUN * (v4.n - 1 + 2 * IconicGlow.WIDTH) - IconicGlow.WIDTH

		for _, step in v4.steps do
			local v9

			if v5 then
				v9 = IconicGlow.SHIMMER * (math.sin(now * 14 - step.k * 1.3) * 0.5 + 0.5)
			elseif step.steady then
				v9 = 0
			elseif v7 then
				local v10 = math.clamp(1 - math.abs(v8 - (step.k - 1)) / IconicGlow.WIDTH, 0, 1)
				v9 = IconicGlow.REST * (1 - v10 * v10 * (3 - v10 * 2))
			else
				v9 = IconicGlow.REST
			end

			if not (math.abs(v9 - step.shown) > 0.01) then
				continue
			end

			step.shown = v9
			step.part.Transparency = v9
		end
	end
end

function IconicGlow.OnStart()
	CollectionService:GetInstanceAddedSignal(IconicGlow.TAG):Connect(fn)
	CollectionService:GetInstanceRemovedSignal(IconicGlow.TAG):Connect(untrack)

	for _, v3 in CollectionService:GetTagged(IconicGlow.TAG) do
		fn(v3)
	end

	RunService.Heartbeat:Connect(update)
	task.spawn(function()
		local remoteEvent = ReplicatedStorage:WaitForChild(IconicGlow.REMOTE, 60)

		if remoteEvent and remoteEvent:IsA("RemoteEvent") then
			remoteEvent.OnClientEvent:Connect(function(p)
				if type(p) ~= "table" or type(p.scorer) ~= "number" or p.scorer == 0 then
					return
				end

				local playerByUserId = Players:GetPlayerByUserId(p.scorer)
				local character = playerByUserId and playerByUserId.Character

				if character then
					IconicGlow.blaze(character)
				end
			end)
		end
	end)
end

return IconicGlow