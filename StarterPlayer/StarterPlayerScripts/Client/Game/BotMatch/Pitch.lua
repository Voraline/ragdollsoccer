local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local MatchLink = require((Game:WaitForChild("MatchLink")))
local PitchBounds = require((Game:WaitForChild("PitchBounds")))
local Placement = require((Game:WaitForChild("Placement")))
local Authority = require((script.Parent:WaitForChild("Authority")))

local Pitch = {}
Pitch.NAME = "BotMatch"
local flag = false
local v = {}
local v2 = {}
local v3 = nil

local function try(p: string, callback) -- 1 equivalent call inferred from this helper
	local success, result = pcall(callback)

	if not success then
		warn("[BotMatch] " .. p .. ": " .. tostring(result))
	end
end

local function takeTag(tag: string)
	local instances = {}
	local function take(instance) -- 1 equivalent call inferred from this helper
		if flag and not v2[instance] then
			CollectionService:RemoveTag(instance, tag)

			if not table.find(instances, instance) then
				table.insert(instances, instance)
			end
		end
	end

	for _, v4 in CollectionService:GetTagged(tag) do
		take(v4) -- inferred equivalent call
	end

	local connection = CollectionService:GetInstanceAddedSignal(tag):Connect(take)
	table.insert(v, function()
		connection:Disconnect()

		for _, instance in instances do
			if instance.Parent then
				CollectionService:AddTag(instance, tag)
			end
		end
	end)
end

local function hideKind(instance): nil | number
	if instance:IsA("BasePart") or instance:IsA("Decal") then
		return 1
	end

	if
		instance:IsA("LayerCollector")
		or instance:IsA("Light")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("Beam")
		or instance:IsA("Trail")
	then
		return 2
	end

	return nil
end

local function hideReal(field_Roblox)
	local v4 = {}
	local v5 = {}
	local function watch(folder)
		local v6 = v5[folder]

		if v6 then
			return v6
		end

		local list = {}
		local function add(p) -- 2 equivalent calls inferred from this helper
			local v7 = hideKind(p)

			if v7 then
				list[p] = v7
			end
		end

		add(folder) -- inferred equivalent call

		for _, descendant in folder:GetDescendants() do
			add(descendant) -- inferred equivalent call
		end

		local v7 = {
			list = list,
			conns = {
				folder.DescendantAdded:Connect(add),
				folder.DescendantRemoving:Connect(function(descendant)
					list[descendant] = nil
				end)
			}
		}

		v5[folder] = v7
		return v7
	end

	local function forget(k) -- 2 equivalent calls inferred from this helper
		local v6 = v5[k]

		if v6 then
			for _, conn in v6.conns do
				conn:Disconnect()
			end

			v5[k] = nil
		end
	end
	local function hideAll(p)
		for k, item in watch(p).list do
			if item == 1 then
				if k.LocalTransparencyModifier < 1 then
					if v4[k] == nil then
						v4[k] = k.LocalTransparencyModifier
					end

					k.LocalTransparencyModifier = 1
				end
			elseif k.Enabled then
				v4[k] = true
				k.Enabled = false
			end
		end
	end
	local stadiumBackground = workspace:FindFirstChild("StadiumBackground")
	local localPlayer = Players.LocalPlayer
	local set = {}
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		table.clear(set)

		for _, v6 in { field_Roblox, stadiumBackground } do
			if not (v6 and v6.Parent) then
				continue
			end

			set[v6] = true
			hideAll(v6)
		end

		for _, model in CollectionService:GetTagged("MannequinCharacter") do
			if not (model:IsA("Model") and model ~= localPlayer.Character and model:GetAttribute("BotMatchBody") ~= true and model.Parent) then
				continue
			end

			set[model] = true
			hideAll(model)
			local child = workspace:FindFirstChild(model.Name .. " (drawn)")

			if not child then
				continue
			end

			set[child] = true
			hideAll(child)
		end

		for k in v5 do
			if not set[k] then
				forget(k) -- inferred equivalent call
			end
		end
	end)
	table.insert(v, function()
		renderSteppedConnection:Disconnect()

		for k in v5 do
			forget(k) -- inferred equivalent call
		end

		for k, localTransparencyModifier in v4 do
			if not k.Parent then
				continue
			end

			if localTransparencyModifier == true then
				k.Enabled = true
			elseif k.LocalTransparencyModifier == 1 then
				k.LocalTransparencyModifier = localTransparencyModifier
			end
		end
	end)
end

local function giveTag(instance, tag: string)
	v2[instance] = true
	CollectionService:AddTag(instance, tag)
	table.insert(v, function()
		CollectionService:RemoveTag(instance, tag)
		v2[instance] = nil
	end)
end

local function buildWalls(field_Roblox)
	local v4 = PitchBounds.get()
	local groundCollider = field_Roblox:FindFirstChild("GroundCollider")

	if not (v4 and groundCollider and groundCollider:IsA("BasePart")) then
		warn("[BotMatch] no walls for the bodies: the pitch isn't measured")
		return
	end

	if not PhysicsService:IsCollisionGroupRegistered("PlayerBlocker") then
		warn("[BotMatch] no PlayerBlocker collision group for the walls")
		return
	end

	local lo = v4.player.lo
	local hi = v4.player.hi

	local v5 = groundCollider.Position.Y + groundCollider.Size.Y / 2 + 30 - 2
	local midpoint = (lo + hi) / 2
	local botMatchWalls = Instance.new("Folder")
	botMatchWalls.Name = "BotMatchWalls"
	botMatchWalls.Archivable = false
	local function wall(position: Vector3, size: Vector3) -- 4 equivalent calls inferred from this helper
		local grassEdge = Instance.new("Part")
		grassEdge.Name = "GrassEdge"
		grassEdge.Anchored = true
		grassEdge.CanCollide = true
		grassEdge.CanTouch = false
		grassEdge.CanQuery = false
		grassEdge.CastShadow = false
		grassEdge.Transparency = 1
		grassEdge.Size = size
		grassEdge.CFrame = CFrame.new(position)
		grassEdge.CollisionGroup = "PlayerBlocker"
		grassEdge.Parent = botMatchWalls
	end
	wall(Vector3.new(lo.X - 2, v5, midpoint.Z), Vector3.new(4, 60, hi.Z - lo.Z + 8)) -- inferred equivalent call
	wall(Vector3.new(hi.X + 2, v5, midpoint.Z), Vector3.new(4, 60, hi.Z - lo.Z + 8)) -- inferred equivalent call
	wall(Vector3.new(midpoint.X, v5, lo.Z - 2), Vector3.new(hi.X - lo.X + 8, 60, 4)) -- inferred equivalent call
	wall(Vector3.new(midpoint.X, v5, hi.Z + 2), Vector3.new(hi.X - lo.X + 8, 60, 4)) -- inferred equivalent call
	botMatchWalls.Parent = workspace
	table.insert(v, function()
		botMatchWalls:Destroy()
	end)
end

local function ensureForces(ball)
	local ballCenter = ball:FindFirstChild("BallCenter")

	if not (ballCenter and ballCenter:IsA("Attachment")) then
		ballCenter = Instance.new("Attachment")
		ballCenter.Name = "BallCenter"
		ballCenter.Parent = ball
	end

	for _, v4 in {
		{ "BallGravity", "VectorForce" },
		{ "BallAir", "VectorForce" },
		{ "BallSpin", "Torque" }
	} do
		if ball:FindFirstChild(v4[1]) then
			continue
		end

		local instance = Instance.new(v4[2])
		instance.Name = v4[1]
		instance.Attachment0 = ballCenter
		instance.Enabled = false
		instance.Parent = ball
	end
end

function Pitch.isActive()
	return flag
end

function Pitch.ball()
	return v3
end

function Pitch.begin(p, callback)
	if flag then
		return v3
	end

	local field_Roblox = p and p.field
	local ball = callback()

	if field_Roblox and field_Roblox:IsA("Model") and ball then
		flag = true
		table.clear(v)

		local parent = field_Roblox.Parent
		local field_Roblox2 = workspace:FindFirstChild("Field_Roblox")

		if field_Roblox2 then
			field_Roblox2.Name = "Field_Roblox (live)"
			table.insert(v, function()
				field_Roblox2.Name = "Field_Roblox"
			end)
		end

		field_Roblox.Name = "Field_Roblox"
		field_Roblox.Parent = workspace
		table.insert(v, function()
			if parent and parent.Parent then
				field_Roblox.Parent = parent
			else
				field_Roblox:Destroy()
			end
		end)
		local success, result = pcall(function()
			hideReal(field_Roblox2)
		end)

		if not success then
			warn("[BotMatch] " .. "hiding the real stadium" .. ": " .. tostring(result))
		end

		takeTag("SoccerBall")
		takeTag("SoccerGoalFrame")
		takeTag("SoccerCornerFlags")

		for _, part in field_Roblox:GetChildren() do
			if part:IsA("BasePart") and part.Name:match("^Goal_.+_Frame$") then
				v2[part] = true
				CollectionService:AddTag(part, "SoccerGoalFrame")
				local v4 = "SoccerGoalFrame"
				table.insert(v, function()
					CollectionService:RemoveTag(part, v4)
					v2[part] = nil
				end)
			elseif part:IsA("BasePart") and part.Name == "CornerFlag_Poles" then
				v2[part] = true
				CollectionService:AddTag(part, "SoccerCornerFlags")
				local v4 = "SoccerCornerFlags"
				table.insert(v, function()
					CollectionService:RemoveTag(part, v4)
					v2[part] = nil
				end)
			end
		end

		ball.Name = "Ball"
		ensureForces(ball)
		local v4 = Placement.centreSpot() or p.centre
		ball.CFrame = CFrame.new(v4 + Vector3.new(0, ball.Size.Y / 2, 0))
		ball.Anchored = true
		ball.CanCollide = false
		ball.CanTouch = false
		ball.Archivable = false
		ball.Parent = workspace
		v3 = ball
		v2[ball] = true
		CollectionService:AddTag(ball, "SoccerBall")
		local v5 = "SoccerBall"
		table.insert(v, function()
			CollectionService:RemoveTag(ball, v5)
			v2[ball] = nil
		end)

		table.insert(v, function()
			v3 = nil
			ball:Destroy()
		end)

		MatchLink.begin(Pitch.NAME, Authority.handlers)
		local success2, result2 = pcall(function()
			buildWalls(field_Roblox)
		end)

		if not success2 then
			warn("[BotMatch] " .. "walls" .. ": " .. tostring(result2))
		end

		Authority.start(ball)
		table.insert(v, function()
			Authority.stop()
		end)
		return ball
	end

	warn("[BotMatch] no pitch or ball to play on")

	if ball then
		ball:Destroy()
	end

	return nil
end

function Pitch.finish()
	if not flag then
		return
	end

	local v4 = v
	v = {}

	for i = #v4, 1, -1 do
		try("putting the real pitch back", v4[i]) -- inferred equivalent call
	end

	flag = false
	table.clear(v2)
	local success, result = pcall(function()
		MatchLink.finish()
	end)

	if not success then
		warn("[BotMatch] " .. "MatchLink" .. ": " .. tostring(result))
	end
end

return Pitch