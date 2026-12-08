local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local ballSim = Game:WaitForChild("BallSim")
local World = require(ballSim:WaitForChild("World"))
local Bodies = require(ballSim:WaitForChild("Bodies"))
local soccerNet = Game:WaitForChild("SoccerNet")
local NetSim = require(soccerNet:WaitForChild("NetSim"))
local NetGeometry = require(soccerNet:WaitForChild("NetGeometry"))
local FrameContact = require(soccerNet:WaitForChild("FrameContact"))

local BallPath = Dribble.BallPath

local World2 = {}
World2.OFFSET = Vector3.new(0, 0, 800)
World2.FOLDER = "Tutorial"
local v = nil
local function moveBy(clone, offset: Vector3)
	if clone:IsA("Model") then
		clone:PivotTo(clone:GetPivot() + offset)
		return
	end

	if clone:IsA("BasePart") then
		clone.CFrame += offset
		return
	end

	for _, child in clone:GetChildren() do
		moveBy(child, offset)
	end
end

local function walls(instance, radius: number, parts)
	local v2 = nil
	local v3 = nil

	for _, part in instance:GetChildren() do
		if not (part:IsA("BasePart") and part.Name:sub(1, 5) == "Grass") then
			continue
		end

		local cframe = part.CFrame
		local halfSize = part.Size / 2
		local rightVector = cframe.RightVector
		local upVector = cframe.UpVector
		local lookVector = cframe.LookVector
		local vector3 = Vector3.new(
			math.abs(rightVector.X) * halfSize.X + math.abs(upVector.X) * halfSize.Y + math.abs(lookVector.X) * halfSize.Z,
			math.abs(rightVector.Y) * halfSize.X + math.abs(upVector.Y) * halfSize.Y + math.abs(lookVector.Y) * halfSize.Z,
			math.abs(rightVector.Z) * halfSize.X + math.abs(upVector.Z) * halfSize.Y + math.abs(lookVector.Z) * halfSize.Z
		)

		if v2 then
			v2 = v2:Min(cframe.Position - vector3)
		else
			v2 = cframe.Position - vector3
		end

		if v3 then
			v3 = v3:Max(cframe.Position + vector3)
		else
			v3 = cframe.Position + vector3
		end
	end

	if not (v2 and v3) then
		return nil
	end

	local midpointX = (v2.X + v3.X) / 2
	local nets = {}

	for _, item in parts do
		local cframe = item.CFrame
		local halfSize = item.Size / 2
		local rightVector = cframe.RightVector
		local upVector = cframe.UpVector
		local lookVector = cframe.LookVector
		local vector3 = Vector3.new(
			math.abs(rightVector.X) * halfSize.X + math.abs(upVector.X) * halfSize.Y + math.abs(lookVector.X) * halfSize.Z,
			0,
			math.abs(rightVector.Z) * halfSize.X + math.abs(upVector.Z) * halfSize.Y + math.abs(lookVector.Z) * halfSize.Z
		)

		local v4 = cframe.Position - vector3
		local v5 = cframe.Position + vector3
		table.insert(nets, {
			lo = Vector3.new(v4.X - radius, 0, v4.Z - radius),
			hi = Vector3.new(v5.X + radius, 0, v5.Z + radius),
			open = item.Position.X < midpointX and 1 or -1
		})
	end

	table.sort(nets, function(a, b): boolean
		return a.lo.X < b.lo.X
	end)

	return {
		lo = Vector3.new(v2.X + radius, 0, v2.Z + radius),
		hi = Vector3.new(v3.X - radius, 0, v3.Z - radius),
		nets = nets
	}
end

local function mouthOf(goal_East_Frame, vector3: Vector3)
	local v2 = goal_East_Frame.Size.Y / (64 / 7)
	local out = goal_East_Frame.Position.X > vector3.X and 1 or -1
	local v3 = 0.21428571428571425 * v2
	local ground = goal_East_Frame.Position.Y - goal_East_Frame.Size.Y / 2
	return {
		x = goal_East_Frame.Position.X - out * goal_East_Frame.Size.X / 2 + out * v3,
		z = goal_East_Frame.Position.Z,
		halfWidth = 183 / 14 * v2,
		top = ground + 61 / 7 * v2,
		ground = ground,
		out = out
	}
end

local function drawNet(data, object, cframe: CFrame)
	if v ~= data or data.net ~= object then
		return
	end

	local success, result = pcall(function()
		object:makePieces(cframe)
	end)

	if v ~= data or data.net ~= object then
		pcall(function()
			object:destroy()
		end)
		return
	end

	if not success then
		warn("[Tutorial] the goal's net: " .. tostring(result))
		return
	end

	local parts = object.parts

	if not (parts and #parts > 0) then
		return
	end

	local bounds, v2 = NetGeometry.bounds(object.g)
	object.drawCentre = cframe:PointToWorldSpace((bounds + v2) / 2 * object.scale)
	object.drawRadius = ((v2 - bounds).Magnitude / 2 + NetSim.WAKE_MARGIN) * object.scale
	object.drawnAt = -1e999

	for _, part in parts do
		part.Parent = data.folder
	end

	local part = data.field:FindFirstChild(data.frame:GetAttribute("NetName") or "")

	if part and part:IsA("BasePart") then
		part.LocalTransparencyModifier = 1
	end
end

function World2.get()
	return v
end

function World2.build()
	if v then
		return v
	end

	local tutorialWorld = ReplicatedStorage:WaitForChild("TutorialWorld", 20)
	local field_Roblox = tutorialWorld and tutorialWorld:FindFirstChild("Field_Roblox")
	local ball = tutorialWorld and tutorialWorld:FindFirstChild("Ball")

	if not (tutorialWorld and field_Roblox and field_Roblox:IsA("Model") and ball and ball:IsA("BasePart")) then
		warn("[Tutorial] no ReplicatedStorage.TutorialWorld to play the tutorial on")
		return nil
	end

	local folder = Instance.new("Folder")
	folder.Name = World2.FOLDER
	folder.Archivable = false
	local field = nil

	for _, child in tutorialWorld:GetChildren() do
		if not (child ~= ball and child.Name ~= "MatchBall") then
			continue
		end

		local clone = child:Clone()
		moveBy(clone, World2.OFFSET)
		clone.Parent = folder

		if child == field_Roblox then
			field = clone
		end
	end

	local groundCollider = field:FindFirstChild("GroundCollider")
	local fieldLines = field:FindFirstChild("FieldLines")
	local goal_East_Frame = field:FindFirstChild("Goal_East_Frame")

	if groundCollider and fieldLines and goal_East_Frame then
		local parts = {}

		for _, part in field:GetChildren() do
			if part:IsA("BasePart") and part.Name:match("^Goal_.+_Frame$") then
				table.insert(parts, part)
			end
		end

		local params = World.params()
		local radius = params.radius
		local groundTop = groundCollider.Position.Y + groundCollider.Size.Y / 2
		local groundY = groundTop + radius
		local vector3 = Vector3.new(fieldLines.Position.X, groundTop, fieldLines.Position.Z)
		local clone = table.clone(BallPath.params(nil))
		clone.walls = walls(field, radius, parts)

		local params2 = BallPath.params
		local CollectionService = game:GetService("CollectionService")
		local v2 = params2(CollectionService:GetTagged("SoccerBall")[1])
		local roll = v2.roll
		local drag = v2.drag
		clone.roll = roll
		clone.drag = drag

		local position = field:GetBoundingBox().Position
		local goal_East_Colliders = field:FindFirstChild("Goal_East_Colliders")
		local contact

		if goal_East_Colliders then
			contact = FrameContact.new(goal_East_Colliders)
		end

		local net = nil
		local v3 = nil
		local success, result = pcall(function()
			local goalCFrameFromFrame, v4 = NetSim.goalCFrameFromFrame(goal_East_Frame, position)
			net = NetSim.new(goalCFrameFromFrame, false, v4)
			v3 = goalCFrameFromFrame
		end)

		if not success then
			warn("[Tutorial] the goal's net: " .. tostring(result))
			net = nil
		end

		local v4 = {}

		for _, model in field:GetChildren() do
			if not (model:IsA("Model") and model.Name:match("^Goal_.+_Colliders$") and model ~= goal_East_Colliders) then
				continue
			end

			table.insert(v4, FrameContact.new(model))
		end

		local frames = {}

		if contact then
			table.insert(frames, contact)
		end

		for _, v5 in v4 do
			table.insert(frames, v5)
		end

		local clone2 = ball:Clone()
		local radius2 = ball:GetAttribute("Radius")
		folder.Parent = workspace
		local v5 = {
			folder = folder,
			field = field,
			groundTop = groundTop,
			groundY = groundY,
			centre = vector3,
			P = clone,
			flight = params,
			sim = {
				groundY = groundY,
				frames = frames,
				bodies = net and { Bodies.net(net, NetSim) } or {}
			},
			net = net,
			contact = contact,
			mouth = mouthOf(goal_East_Frame, vector3),
			frame = goal_East_Frame,
			ball = clone2,
			radius = 0
		}

		if type(radius2) ~= "number" then
			radius2 = radius
		end

		v5.radius = radius2
		v = v5

		if net and v3 then
			task.defer(drawNet, v, net, v3)
		end

		return v
	end

	warn("[Tutorial] the pitch's copy has no GroundCollider, FieldLines or Goal_East_Frame")
	folder:Destroy()
	return nil
end

function World2.idle(p: number, vector3: Vector3?, vector3_2: Vector3?)
	local v2 = v

	if not (v2 and v2.net) then
		return
	end

	local flight = v2.flight

	if vector3 then
		v2.net:step(p, vector3, flight.radius, vector3_2 or Vector3.new(0, 0, 0), flight.mass, flight.gravity, true)
	else
		v2.net:step(p, nil, 0, nil, nil, nil, true)
	end
end

function World2.draw()
	local v2 = v

	if v2 and v2.net and v2.net.parts then
		v2.net:draw()
	end
end

function World2.dropNet()
	local v2 = v

	if not v2 then
		return
	end

	if v2.net then
		pcall(function()
			v2.net:destroy()
		end)
		v2.net = nil
	end

	v2.sim.bodies = {}
	local part = v2.field:FindFirstChild(v2.frame:GetAttribute("NetName") or "")

	if part and part:IsA("BasePart") then
		part.LocalTransparencyModifier = 0
	end
end

function World2.matchBall()
	local tutorialWorld = ReplicatedStorage:FindFirstChild("TutorialWorld")
	local matchBall = tutorialWorld and tutorialWorld:FindFirstChild("MatchBall")

	if matchBall and matchBall:IsA("BasePart") then
		return (matchBall:Clone())
	end

	return nil
end

function World2.destroy()
	local v2 = v
	v = nil

	if not v2 then
		return
	end

	if v2.net then
		pcall(function()
			v2.net:destroy()
		end)
	end

	v2.ball:Destroy()
	v2.folder:Destroy()
end

return World2