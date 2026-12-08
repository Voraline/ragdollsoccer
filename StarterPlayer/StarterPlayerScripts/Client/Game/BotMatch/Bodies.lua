local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local parent = script.Parent.Parent
local MannequinClient = require((parent:WaitForChild("MannequinClient")))
local Bots = require((parent:WaitForChild("Tutorial"):WaitForChild("Bots")))
local Authority = require((script.Parent:WaitForChild("Authority")))

local Tuning = MannequinAnimation.Tuning
local LocalPlayer = Players.LocalPlayer

local Bodies = {}
Bodies.FOLDER = "BotMatchBodies"
Bodies.KNOCKED_BY = "BotMatch"
local v = nil
local v2 = {}

local function getFolder()
	local v3 = v

	if v3 and v3.Parent then
		return v3
	end

	local folder = Instance.new("Folder")
	folder.Name = Bodies.FOLDER
	folder.Archivable = false
	folder.Parent = workspace
	v = folder
	return folder
end

function Bodies.animator(p)
	local v3 = MannequinClient.getAnimator(p)
	local v4 = os.clock() + 2

	while not v3 and p.Parent and os.clock() < v4 do
		task.wait()
		v3 = MannequinClient.getAnimator(p)
	end

	return v3
end

local function bodyOf(instance) -- 3 equivalent calls inferred from this helper
	local animator = MannequinClient.getAnimator(instance)

	if animator then
		return (animator:getBody())
	end

	return nil
end

function Bodies.make(p: string, p2: string, role: string, vector3: Vector3, vector3_2: Vector3)
	local build = Bots.build
	local v3 = v

	if not (v3 and v3.Parent) then
		v3 = Instance.new("Folder")
		v3.Name = Bodies.FOLDER
		v3.Archivable = false
		v3.Parent = workspace
		v = v3
	end

	local v4 = build(p, p2, vector3, vector3_2, v3)
	v4:SetAttribute("Role", role)

	if role == "Goalkeeper" then
		MannequinRig.applyColors(v4, MannequinRig.keeperColors(p2))
	end

	Authority.register(v4)
	table.insert(v2, v4)
	local animator = Bodies.animator(v4)

	if animator then
		animator:getBody()
	end

	return v4
end

function Bodies.remove(instance)
	local index = table.find(v2, instance)

	if index then
		table.remove(v2, index)
	end

	instance:Destroy()
end

function Bodies.clear()
	for _, v3 in v2 do
		v3:Destroy()
	end

	table.clear(v2)

	if v then
		v:Destroy()
		v = nil
	end
end

function Bodies.all()
	return v2
end

function Bodies.place(p, vector3: Vector3, vector3_2: Vector3)
	Bodies.stand(p)
	Bots.place(p, vector3, vector3_2)
end

function Bodies.trip(instance, vector3: Vector3, vector3_2: Vector3?, p: string?, flag: boolean?)
	if instance:GetAttribute("BodyState") ~= "Animated" then
		return
	end

	local v3 = bodyOf(instance) -- inferred equivalent call

	if v3 then
		v3:fall(vector3, vector3_2, p, flag == true)
	end
end

function Bodies.dive(instance, vector3: Vector3, p: number, p2: number, vector3_2: Vector3?)
	if instance:GetAttribute("BodyState") ~= "Animated" then
		return
	end

	local v3 = bodyOf(instance) -- inferred equivalent call

	if v3 then
		local ball = Authority.ball()
		local v4

		if ball then
			v4 = ball.Position
		end

		v3:dive(vector3, p, p2, v4, vector3_2)
	end
end

function Bodies.tripYou(vector3: Vector3, vector3_2: Vector3?, p: string?, flag: boolean?)
	local character = LocalPlayer.Character

	if not character or character:GetAttribute("BodyState") ~= "Animated" then
		return
	end

	local animator = MannequinClient.getAnimator(character)
	local v3 = animator and animator:getBody()

	if v3 and not v3.active then
		v3:fall(vector3, vector3_2, p, flag == true)
		pcall(function()
			Net:RemoteEvent("MannequinKnocked"):FireServer(Bodies.KNOCKED_BY, flag == true)
		end)
	end
end

Bodies.mayTackle = nil

function Bodies.slide(instance, vector3: Vector3, p: number?)
	if instance:GetAttribute("BodyState") ~= "Animated" then
		return
	end

	local v3 = bodyOf(instance) -- inferred equivalent call

	if not v3 then
		return
	end

	local instanceSet = {}
	function v3.onTackle(instance2, p2: string, vector3_2: Vector3, vector3_3: Vector3)
		if instanceSet[instance2] or instance2:GetAttribute("BodyState") ~= "Animated" then
			return
		end

		local mayTackle = Bodies.mayTackle

		if mayTackle and not mayTackle(instance, instance2) then
			return
		end

		instanceSet[instance2] = true
		local vector3_4 = Vector3.new(vector3_3.X, 0, vector3_3.Z)
		local v4 = math.min(vector3_4.Magnitude, Tuning.Slide.MaxSpeed)
		local v5

		if v4 > 1 then
			v5 = vector3_4.Unit
		else
			v5 = Vector3.new(vector3.X, 0, vector3.Z).Unit
		end

		local v6 = v5 * 70 * math.max(v4, Tuning.Slide.MinSpeed) * Tuning.Slide.TackleImpulse

		if instance2 == LocalPlayer.Character then
			Bodies.tripYou(v6, vector3_2, p2, true)
		elseif instance2:GetAttribute("BotMatchBody") == true then
			Bodies.trip(instance2, v6, vector3_2, p2, true)
		end
	end
	v3:slide(vector3, p)
end

function Bodies.stand(p)
	local animator = MannequinClient.getAnimator(p)
	local body = animator and animator.body

	if body and body.active then
		body:standNow()
	end
end

function Bodies.tackledByYou(instance, childName: string, vector3: Vector3)
	local character = LocalPlayer.Character

	if not character or instance:GetAttribute("BodyState") ~= "Animated" then
		return
	end

	local mayTackle = Bodies.mayTackle

	if mayTackle and not mayTackle(character, instance) then
		return
	end

	local part = instance:FindFirstChild(childName)
	local vector3_2 = Vector3.new(vector3.X, 0, vector3.Z)
	local v3 = math.min(vector3_2.Magnitude, Tuning.Slide.MaxSpeed)
	local v4

	if v3 > 1 then
		v4 = vector3_2.Unit
	else
		v4 = (instance:GetPivot().Position - character:GetPivot().Position) * Vector3.new(1, 0, 1)
	end

	if v4.Magnitude < 0.001 then
		return
	end

	local v5 = v4.Unit * 70 * math.max(v3, Tuning.Slide.MinSpeed) * Tuning.Slide.TackleImpulse
	local trip = Bodies.trip
	local v6

	if part and part:IsA("BasePart") then
		v6 = part.Position
	end

	trip(instance, v5, v6, childName, true)
end

Bodies.services = {
	dive = function(p, vector3: Vector3, p2: number, p3: number, vector3_2: Vector3?)
		Bodies.dive(p, vector3, p2, p3, vector3_2)
	end,
	getAnimator = function(p)
		return MannequinClient.getAnimator(p)
	end,
	slide = function(p, vector3: Vector3, p2: number?)
		Bodies.slide(p, vector3, p2)
	end,
	trip = function(p, vector3: Vector3, vector3_2: Vector3?, p2: string?, flag: boolean?)
		if p == LocalPlayer.Character then
			Bodies.tripYou(vector3, vector3_2, p2, flag)
		else
			Bodies.trip(p, vector3, vector3_2, p2, flag)
		end
	end,
	stand = function(p)
		Bodies.stand(p)
	end,
	spawnBot = function(p: string, p2, vector3: Vector3, vector3_2: Vector3)
		local build = Bots.build
		local v3 = v

		if not (v3 and v3.Parent) then
			v3 = Instance.new("Folder")
			v3.Name = Bodies.FOLDER
			v3.Archivable = false
			v3.Parent = workspace
			v = v3
		end

		local bot = build(p, "Blue", vector3, vector3_2, v3)
		MannequinRig.applyColors(bot, p2)
		Authority.register(bot)
		table.insert(v2, bot)
		local animator = Bodies.animator(bot)

		if animator then
			animator:getBody()
		end

		return bot
	end
}

return Bodies