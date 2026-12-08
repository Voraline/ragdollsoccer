local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local KeeperRules = require((Game:WaitForChild("KeeperRules")))
local Contacts = require((Game:WaitForChild("Dribble"):WaitForChild("Contacts")))
local BallView = require((script.Parent:WaitForChild("BallView")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromRGB(235, 235, 235)
local color2 = Color3.fromRGB(255, 214, 10)
local color3 = Color3.fromRGB(255, 140, 0)
local color4 = Color3.fromRGB(40, 220, 90)
local color5 = Color3.fromRGB(235, 50, 50)

local set = {}
local v = {}
local parent = nil
local v2 = {}
local v3 = {}
local v4 = nil
local v5 = nil
local KeeperHitboxView = {}

for _, v6 in { false, true } do
	for _, v7 in Contacts.bodyNames(v6) do
		if set[v7] then
			continue
		end

		set[v7] = true
		table.insert(v, v7)
	end
end

local function box(name: string)
	local boxHandleAdornment = Instance.new("BoxHandleAdornment")
	boxHandleAdornment.Name = name
	boxHandleAdornment.AlwaysOnTop = false
	boxHandleAdornment.ZIndex = 1
	boxHandleAdornment.Parent = parent
	return boxHandleAdornment
end

local function clear(k)
	local v6 = v2[k]

	if v6 then
		for _, part in v6.parts do
			part:Destroy()
		end

		for _, hull in v6.hulls do
			hull:Destroy()
		end

		v2[k] = nil
	end
end

local function draw(model, serverTimeNow: number)
	local v6 = v2[model]

	if not v6 then
		v6 = { parts = {}, hulls = {} }
		v2[model] = v6
	end

	local hulls = Contacts.hulls(model)
	local v7 = hulls ~= nil
	local v8 = v3[model]
	local color6

	if v8 and serverTimeNow - v8.at < 0.6 then
		color6 = v8.color
	end

	for _, childName in v do
		local part = model:FindFirstChild(childName)
		local v9 = v6.parts[childName]

		if part and part:IsA("BasePart") then
			if not v9 then
				v9 = Instance.new("BoxHandleAdornment")
				v9.Name = childName
				v9.AlwaysOnTop = false
				v9.ZIndex = 1
				v9.Parent = parent

				v6.parts[childName] = v9
			end

			v9.Adornee = part

			local v10, size = Contacts.raise(part.CFrame, Contacts.hitSize(part.Size, part), Contacts.hitLift(part))
			v9.CFrame = part.CFrame:ToObjectSpace(v10)
			v9.Size = size
			local color7

			if color6 then
				color7 = color6
			else
				color7 = if v7 then color2 else color
			end

			v9.Color3 = color7
			v9.Transparency = (v7 or color6) and 0.55 or 0.82
		elseif v9 then
			v9:Destroy()
			v6.parts[childName] = nil
		end
	end

	local set2 = {}

	for _, v9 in hulls or {} do
		set2[v9.key] = true
		local v10 = v6.hulls[v9.key]

		if not v10 then
			local name = "Hull" .. v9.key
			v10 = Instance.new("BoxHandleAdornment")
			v10.Name = name
			v10.AlwaysOnTop = false
			v10.ZIndex = 1
			v10.Parent = parent

			v6.hulls[v9.key] = v10
		end

		v10.Adornee = workspace.Terrain
		v10.CFrame = v9.cf
		v10.Size = v9.size
		v10.Color3 = color6 or color3
		v10.Transparency = 0.72
	end

	for k, hull in v6.hulls do
		if set2[k] then
			continue
		end

		hull:Destroy()
		v6.hulls[k] = nil
	end
end

local function step()
	local showKeeperHitboxes = workspace:GetAttribute("ShowKeeperHitboxes") ~= false
	local currentCamera = workspace.CurrentCamera

	if parent and currentCamera and parent.Parent ~= currentCamera then
		parent.Parent = currentCamera
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	local _, _, v6 = BallView.freeSim()

	if v6 and v6 ~= v4 then
		v4 = v6

		if type(v6.by) == "number" and v6.by ~= 0 and (v6.kind == "body" or v6.kind == "knock") then
			for k in v2 do
				if k:GetAttribute("DribbleId") == v6.by then
					v3[k] = { at = serverTimeNow, color = color4 }
				end
			end
		end
	end

	local character = LocalPlayer.Character
	local goalLineLateAt = character and character:GetAttribute("GoalLineLateAt")

	if character and type(goalLineLateAt) == "number" and goalLineLateAt ~= v5 then
		v5 = goalLineLateAt
		v3[character] = { at = serverTimeNow, color = color5 }
	end

	local modelSet = {}

	if showKeeperHitboxes then
		for _, model in CollectionService:GetTagged("MannequinCharacter") do
			if not (model:IsA("Model") and model:IsDescendantOf(workspace) and KeeperRules.inGoal(model)) then
				continue
			end

			modelSet[model] = true
			draw(model, serverTimeNow)
		end
	end

	for k in v2 do
		if modelSet[k] then
			continue
		end

		clear(k)
		v3[k] = nil
	end
end

function KeeperHitboxView.OnStart()
	if not RunService:IsStudio() then
		return
	end

	local keeperHitboxView = Instance.new("Folder")
	keeperHitboxView.Name = "KeeperHitboxView"
	keeperHitboxView.Parent = workspace.CurrentCamera
	parent = keeperHitboxView
	RunService:BindToRenderStep("KeeperHitboxView", Enum.RenderPriority.Last.Value, step)
end

return KeeperHitboxView