local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local MatchLink = require((Game:WaitForChild("MatchLink")))
local dribble = Game:WaitForChild("Dribble")
local module = require(dribble)
local contacts = module.Contacts
local BallPath = require(dribble:WaitForChild("BallPath"))
local CollectionService = game:GetService("CollectionService")
local BallView = require((script.Parent:WaitForChild("BallView")))
local Settings = script.Parent:FindFirstChild("Settings")
local module2

if Settings and Settings:IsA("ModuleScript") then
	module2 = require(Settings)
else
	module2 = nil
end

local v = 2 * BallSim.STEP

local color = Color3.new(1, 1, 1)

local v2 = { 0.22, 0.0045, 0.8 }

local v3 = { 1.45, 1.1 }
local v4 = { 0.6, 0.18, 0.08 }

local v5 = { 60, 1.8 }

local KickPreview = {}

local function flat(vector3: Vector3) -- 4 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function yawOf(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (math.atan2(-vector3.X, -vector3.Z))
end

local function on(): boolean -- 3 equivalent calls inferred from this helper
	return not module2 or module2.get("KickPreview") ~= false
end

local function matesOn(): boolean -- 2 equivalent calls inferred from this helper
	return not module2 or module2.get("TeamKickPreview") ~= false
end

local function color2() -- 1 equivalent call inferred from this helper
	local v6

	if module2 and module2.previewColor then
		v6 = module2.previewColor()
	end

	return if typeof(v6) == "Color3" then v6 else color
end

local function opacityNow() -- 1 equivalent call inferred from this helper
	local kickPreviewTransparency

	if module2 then
		kickPreviewTransparency = module2.get("KickPreviewTransparency")
	end

	if type(kickPreviewTransparency) == "number" then
		return 1 - math.clamp(kickPreviewTransparency, 0, 1)
	end

	return 0.4
end

local function newLine()
	return {
		strike = nil,
		target = {},
		drawn = {},
		alpha = 0,
		anchor = Vector3.new(0, 0, 0),
		yaw = 0
	}
end

local v6 = newLine()
local v7 = newLine()
local v8 = false
local v9 = false
local v10 = -1e999
local v11 = -1e999
local v12 = -1e999
local v13 = 1 / 60
local v14 = Vector3.new(0, 0, 0)

local v15 = nil
local v16 = -1e999
local flag = false

local v17 = nil
local v18 = -1e999

local v19 = nil
local function touched(_, vector3: Vector3)
	if not v19 then
		v19 = vector3
	end
end

local frames = nil
local v20 = { groundY = 0, frames = 0, bodies = 0 }
v20.frames = {}
v20.bodies = {}
local v21 = { groundY = 0, frames = {}, bodies = {} }
local function lookWorld(from: Vector3, list, value: number?)
	local v22 = World.get()

	if v22.frames ~= frames then
		frames = v22.frames
		local frames2 = {}

		for _, frame in v22.frames do
			if frame.touched == nil or frame.IS_GOAL_FRAME then
				table.insert(frames2, (setmetatable({ touched = touched }, { __index = frame })))
			end
		end

		v20 = { groundY = v22.groundY, frames = frames2, bodies = {} }
	end

	v20.groundY = v22.groundY
	v21.groundY = v22.groundY

	if list then
		local v23 = math.min(math.abs(from.X - list[1]), (math.abs(from.X - list[2])))

		if (value or 100) + 10 < v23 then
			return v21
		end
	end

	return v20
end

local v22 = nil

MatchLink.Changed:Connect(function()
	v22 = nil
end)
local function goalMouths()
	if v22 then
		return v22
	end

	local parts = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(parts, part)
		end
	end

	if #parts ~= 2 then
		return {}
	end

	table.sort(parts, function(a, b): boolean
		return a.Position.X < b.Position.X
	end)

	local result = {}

	for k, v23 in parts do
		local out = k == 1 and -1 or 1

		local v24 = v23.Size.Y / (64 / 7)
		local v25 = v23.Position.Y - v23.Size.Y / 2
		table.insert(result, {
			x = v23.Position.X + out * (0.21428571428571425 * v24 - v23.Size.X / 2),
			z = v23.Position.Z,
			halfWidth = 183 / 14 * v24,
			top = v25 + 61 / 7 * v24,
			out = out
		})
	end

	v22 = result
	return result
end

local function goalLines() -- 1 equivalent call inferred from this helper
	local v23 = goalMouths()

	if #v23 == 2 then
		return { v23[1].x, v23[2].x }
	end

	return contacts.goalLines()
end

local v23 = {}
MatchLink.Changed:Connect(function()
	table.clear(v23)
end)
local function goalBoxes(radius: number, list)
	local v24 = v23[radius]

	if v24 then
		return v24
	end

	local v25 = not list and 0 or (list[1] + list[2]) / 2
	local result = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		local cframe = part.CFrame
		local halfSize = part.Size / 2
		local rightVector = cframe.RightVector
		local upVector = cframe.UpVector
		local lookVector = cframe.LookVector
		local v26 = Vector3.new(
			math.abs(rightVector.X) * halfSize.X + math.abs(upVector.X) * halfSize.Y + math.abs(lookVector.X) * halfSize.Z,
			math.abs(rightVector.Y) * halfSize.X + math.abs(upVector.Y) * halfSize.Y + math.abs(lookVector.Y) * halfSize.Z,
			math.abs(rightVector.Z) * halfSize.X + math.abs(upVector.Z) * halfSize.Y + math.abs(lookVector.Z) * halfSize.Z
		) + Vector3.new(1, 1, 1) * radius
		table.insert(result, {
			lo = cframe.Position - v26,
			hi = cframe.Position + v26,
			open = cframe.Position.X < v25 and 1 or -1
		})
	end

	if #result >= 2 and list then
		v23[radius] = result
	end

	return result
end

local function intoNet(item, vector3: Vector3, vector3_2: Vector3)
	local v24 = vector3_2 - vector3
	local v25 = 0
	local minValue = 1
	local v26 = 0

	for i = 1, 3 do
		local v27

		if i == 1 then
			v27 = vector3.X
		else
			v27 = if i == 2 then vector3.Y else vector3.Z
		end

		local v28

		if i == 1 then
			v28 = v24.X
		else
			v28 = if i == 2 then v24.Y else v24.Z
		end

		local v29

		if i == 1 then
			v29 = item.lo.X
		else
			v29 = if i == 2 then item.lo.Y else item.lo.Z
		end

		local v30

		if i == 1 then
			v30 = item.hi.X
		else
			v30 = if i == 2 then item.hi.Y else item.hi.Z
		end

		if math.abs(v28) < 1e-9 then
			if v27 < v29 or v30 < v27 then
				return nil
			end
		else
			local v31 = (v29 - v27) / v28
			local v32 = (v30 - v27) / v28

			if v32 < v31 then
				v32, v31 = v31, v32
			end

			if v25 < v31 then
				v26 = i
				v25 = v31
			end

			minValue = math.min(minValue, v32)

			if minValue < v25 then
				return nil
			end
		end
	end

	if v26 == 0 or v26 == 1 and v24.X * item.open < 0 then
		return nil
	end

	return v25
end

local function openAt(p, p2: number, p3: number): boolean
	for _, v24 in p.mouths or {} do
		if v24.side == p2 and v24.zLo < p3 and p3 < v24.zHi then
			return true
		end
	end

	return false
end

local function wallAt(vector3: Vector3, vector3_2: Vector3, walls, items)
	local v24 = nil

	if walls then
		local v25 = vector3_2 - vector3

		if vector3_2.X < walls.lo.X and v25.X < 0 then
			local v26 = (walls.lo.X - vector3.X) / v25.X

			if not openAt(walls, -1, vector3.Z + v25.Z * v26) then
				v24 = math.min(v24 or 1, v26)
			end
		elseif vector3_2.X > walls.hi.X and v25.X > 0 then
			local v26 = (walls.hi.X - vector3.X) / v25.X

			if not openAt(walls, 1, vector3.Z + v25.Z * v26) then
				v24 = math.min(v24 or 1, v26)
			end
		end

		if vector3_2.Z < walls.lo.Z and v25.Z < 0 then
			v24 = math.min(v24 or 1, (walls.lo.Z - vector3.Z) / v25.Z)
		elseif vector3_2.Z > walls.hi.Z and v25.Z > 0 then
			v24 = math.min(v24 or 1, (walls.hi.Z - vector3.Z) / v25.Z)
		end
	end

	for _, item in items do
		local v25 = intoNet(item, vector3, vector3_2)

		if v25 then
			v24 = math.min(v24 or 1, v25)
		end
	end

	if v24 then
		return (math.clamp(v24, 0, 1))
	end

	return nil
end

local function trace(strike, value: number?)
	local flight = World.FLIGHT
	local v24 = goalLines() -- inferred equivalent call
	local v25 = value or 50
	local v26 = lookWorld(strike.from, v24, 1 + (v25 - 1) * 2)
	local params = World.params()
	local v27 = not v24

	if not v27 then
		if strike.from.X >= v24[1] then
			v27 = strike.from.X <= v24[2]
		else
			v27 = false
		end
	end

	local walls = BallPath.walls(params.radius)

	if
		walls
		and (strike.from.X < walls.lo.X or strike.from.X > walls.hi.X or strike.from.Z < walls.lo.Z or strike.from.Z > walls.hi.Z)
	then
		walls = nil
	end

	local v28 = v26 == v21 and {} or goalBoxes(params.radius, v24)
	local v29 = BallSim.fromEvent(flight, {
		seq = 0,
		t = 0,
		pos = strike.from,
		vel = strike.vel,
		spin = strike.spin,
		kind = "kick",
		by = 0,
		pid = 0,
		n = 0
	}, v26.groundY)
	local result = {}
	local total = 0
	local total2 = 1
	local v30 = v29.pos
	v19 = nil

	local v31 = v30.Y - v26.groundY > 1.5
	local v32 = nil
	local v33 = false

	for _ = 1, math.ceil(6 / v) do
		if BallSim.resting(v29, flight) then
			break
		end

		local y = v29.vel.Y
		v29 = BallSim.step(flight, v29, v, params, v26, false, 0, nil)

		local v34 = v19
		local v35 = v34 or v29.pos
		local v36 = wallAt(v30, v35, walls, v28)

		if v36 then
			v35 = v30:Lerp(v35, v36)
			v34 = v35
		end

		local v37 = v30.Y - v26.groundY
		local v38 = v35.Y - v26.groundY
		v31 = v31 or v38 > 1.5

		if v31 and not v32 and (v38 <= 0.02 or y < 0 and v29.vel.Y > 0 and v38 < 0.5) then
			local lerped = v30:Lerp(v35, (math.clamp(v37 / math.max(v37 - v38, 1e-6), 0, 1)))
			v32 = Vector3.new(lerped.X, v26.groundY - params.radius + 0.05, lerped.Z) - strike.from
		end

		if not v33 then
			local magnitude = (v35 - v30).Magnitude

			while magnitude > 1e-6 and total2 <= total + magnitude do
				table.insert(result, v30:Lerp(v35, (total2 - total) / magnitude) - strike.from)

				if v25 <= #result then
					v33 = true
					break
				end

				total2 += 2
			end

			total += magnitude
		end

		if v34 then
			if v33 or not (#result > 0 and total2 - 2 + 0.05 < total) then
				break
			end

			table.insert(result, v34 - strike.from)
			break
		elseif v24 and v27 and (v35.X < v24[1] - 2 or v35.X > v24[2] + 2) or v33 and (v32 or not v31) then
			break
		else
			v30 = v35
		end
	end

	return result, v32
end

local function gap() -- 2 equivalent calls inferred from this helper
	if v13 > 1 / 30 then
		local currentCamera = workspace.CurrentCamera

		if currentCamera and currentCamera.CFrame.LookVector:Dot(v14) < 0.9999939076577904 then
			return 1 / 30
		end
	end

	return v13
end

function KickPreview.lead()
	return gap() / 2 + 0.025 -- inferred equivalent call
end

local function setStrike(p, strike, flag2: boolean, p2: number?)
	local target, v24 = trace(strike, p2)

	local currentCamera = workspace.CurrentCamera
	local v25

	if strike.turn and currentCamera then
		v25 = yawOf(flat(currentCamera.CFrame.LookVector)) -- inferred equivalent call
	else
		v25 = 0
	end

	local cframe = CFrame.Angles(0, -v25, 0)

	for k, v26 in target do
		target[k] = cframe * v26
	end

	p.strike = strike
	p.target = target
	local landTarget

	if v24 then
		landTarget = cframe * v24
	end

	p.landTarget = landTarget

	if flag2 then
		p.drawn = table.clone(target)
		p.landDrawn = p.landTarget
	end
end

local function share(data) -- 1 equivalent call inferred from this helper
	if not v15 then
		return
	end

	if data and data.follow then
		local now = os.clock()

		if now - v16 >= 61 / 750 then
			v16 = now
			flag = true
			v15:FireServer(data.from, data.vel, data.spin, not data.turn, data.held)
		end
	elseif flag then
		flag = false
		v15:FireServer()
	end
end

function KickPreview.due(): boolean
	local now = os.clock()

	if on() then -- inferred equivalent call
		local v24 = now - v11

		if gap() - 0.002 <= v24 then -- inferred equivalent call
			v12 = now
			return true
		end

		if v15 and now - v16 >= 61 / 750 then
			v12 = now
			return true
		end

		return false
	elseif v15 and now - v16 >= 61 / 750 then
		v12 = now
		return true
	else
		return false
	end
end

function KickPreview.show(p)
	local v24 = os.clock()
	v11 = v24
	local currentCamera = workspace.CurrentCamera
	v14 = not currentCamera and Vector3.new(0, 0, 0) or currentCamera.CFrame.LookVector

	if not v8 then
		v8 = true
		v9 = false
	end

	if not p then
		return
	end

	share(p)

	if not on() then -- inferred equivalent call
		return
	end

	setStrike(v6, p, not v9 or v6.alpha <= 0.02)
	v9 = true
	v10 = v24

	if v24 - v12 < 0.05 then
		v24 = v12
	end

	v13 = math.clamp((os.clock() - v24) / 0.06, 1 / 60, 0.1)
end

function KickPreview.hide()
	v8 = false
	v9 = false
	v11 = -1e999
	share() -- inferred equivalent call
end

local function onMate(value, from, vel, spin, _, held)
	if type(value) ~= "number" and type(value) ~= "string" or value == Players.LocalPlayer.UserId then
		return
	end

	if typeof(from) == "Vector3" and typeof(vel) == "Vector3" and typeof(spin) == "Vector3" then
		if not matesOn() then -- inferred equivalent call
			return
		end

		local now = os.clock()

		local v24 = value ~= v17 or now - v18 > 0.4 or v7.alpha <= 0.02
		v17 = value
		v18 = now
		local v25 = {
			from = from,
			vel = vel,
			spin = spin,
			follow = held ~= "fixed",
			held = 0
		}

		if typeof(held) ~= "Vector3" then
			held = nil
		end

		v25.held = held
		setStrike(v7, v25, v24)
	elseif value == v17 then
		v18 = -1e999
	end
end

local v24 = newLine()
local v25 = -1e999
local v26 = 1e999
local v27 = nil
local v28 = nil

local function flashOn(): boolean
	return not module2 or module2.get("OpponentShotFlash") ~= false
end

local function onFlash(p, p2, from, vel, spin, value, value2, value3, value4)
	if from == "cancel" then
		if v27 ~= nil and p == v27 and p2 == v28 then
			v25 = -1e999
		end
	else
		if MatchLink.isLocal() or module2 and module2.get("OpponentShotFlash") == false then
			return
		end

		if
			typeof(from) ~= "Vector3"
			or typeof(vel) ~= "Vector3"
			or typeof(spin) ~= "Vector3"
			or type(value) ~= "number"
		then
			return
		end

		local v29 = (type(value3) ~= "number" or not BallView.lateFor) and 0 or BallView.lateFor(value3)
		local v30 = value + (type(value2) ~= "number" and 0 or value2) + (type(v29) ~= "number" and 0 or v29) - workspace:GetServerTimeNow()

		if v30 < -0.08 then
			return
		end

		local v31

		if v27 == nil or p ~= v27 or p2 ~= v28 then
			v31 = false
		else
			v31 = os.clock() < v25
		end

		setStrike(v24, { from = from, vel = vel, spin = spin }, true, 120)
		v24.landTarget = nil
		v24.landDrawn = nil

		if #v24.target == 0 then
			return
		end

		if not v31 then
			v24.alpha = 0
		end

		v27 = p
		v28 = p2
		local v32 = math.max(
			v30 - ((type(value4) ~= "number" or value4 ~= value4) and 0.15 or math.clamp(value4, 0.05, 1)),
			0
		)
		v26 = os.clock() + v32
		v25 = v26 + math.clamp(v30 - v32 + 0.08, 0.15, 0.9)
	end
end

local function onFlashCancel(player, p)
	if v27 ~= nil and typeof(player) == "Instance" and player:IsA("Player") and player.UserId == v27 and p == v28 then
		v25 = -1e999
	end
end

function KickPreview:watchKeepers(p, p2)
	local keeperPreview = Game:FindFirstChild("KeeperPreview")

	if
		not keeperPreview
		or not keeperPreview:IsA("ModuleScript")
		or type(self.step) ~= "function"
		or self.kickPreviewWatched
	then
		return
	end

	local module3 = require(keeperPreview)
	self.kickPreviewWatched = true
	local step = self.step
	local object = setmetatable({}, { __mode = "k" })
	local v29 = false
	local function watch(object2)
		local now = os.clock()

		if now - (object[object2] or -1e999) < 61 / 750 then
			return
		end

		object[object2] = now
		local v30 = "AIGoalie" .. tostring(object2:id())
		local character = Players.LocalPlayer.Character
		local team = character and character:GetAttribute("Team")
		local model = object2.model
		local v31, v32, v33

		if not (team == nil or not model or not model.Parent or model:GetAttribute("Team") ~= team) then
			v31, v32, v33 = module3.computer(object2, p, p2)
		end

		if v31 then
			onMate(v30, v31, v32, v33, false, "fixed")
		elseif type(v30) == "number" or type(v30) == "string" then
			if v30 == Players.LocalPlayer.UserId then
				return
			end

			if v30 == v17 then
				v18 = -1e999
			end
		end
	end
	function self.step(p3, p4: number)
		step(p3, p4)
		local success, result = pcall(watch, p3)

		if not (success or v29) then
			v29 = true
			warn("[KickPreview] a keeper's line: " .. tostring(result))
		end
	end
end

function KickPreview.OnStart()
	local kickPreview = Instance.new("Folder")
	kickPreview.Name = "KickPreview"
	kickPreview.Parent = workspace

	local function pieces(name: string, value: number?, value2: number?)
		local v29 = value or 49

		local folder = Instance.new("Folder")
		folder.Name = name
		local base = Instance.new("Part")
		base.Name = "Base"
		base.Anchored = true
		base.CanCollide = false
		base.CanQuery = false
		base.CanTouch = false
		base.CastShadow = false
		base.Transparency = 1
		base.Size = Vector3.new(0.1, 0.1, 0.1)
		base.Parent = folder
		local v30 = {}
		local v31 = {}
		local v32 = {}
		local v33 = {}
		local v34 = value2 or 100

		for i = 1, v29 do
			local piece = Instance.new("BoxHandleAdornment")
			piece.Name = "Piece"
			piece.Adornee = base
			piece.AlwaysOnTop = true
			piece.ZIndex = 1
			piece.Color3 = color
			piece.Size = Vector3.new(v2[1], 0, 2)
			piece.Transparency = 1
			pcall(function()
				piece.AdornCullingMode = Enum.AdornCullingMode.Never
			end)
			piece.Parent = folder
			v30[i] = piece
			v31[i] = 1
			v32[i] = v2[1]
			v33[i] = 2
		end

		local function mark(p: string)
			local v35 = {
				parts = {},
				t = { 1, 1, 1 },
				size = 0
			}

			for k, v36 in { "", "Glow", "Halo" } do
				local cylinderHandleAdornment = Instance.new("CylinderHandleAdornment")
				cylinderHandleAdornment.Name = p .. v36
				cylinderHandleAdornment.Adornee = base
				cylinderHandleAdornment.AlwaysOnTop = true
				cylinderHandleAdornment.ZIndex = 1
				cylinderHandleAdornment.Color3 = color
				cylinderHandleAdornment.Height = 0.04
				cylinderHandleAdornment.Transparency = 1
				pcall(function()
					cylinderHandleAdornment.AdornCullingMode = Enum.AdornCullingMode.Never
				end)
				cylinderHandleAdornment.Parent = folder
				v35.parts[k] = cylinderHandleAdornment
			end

			return v35
		end

		local v35 = mark("Landing")
		folder.Parent = kickPreview

		local v36 = color
		local function recolor(color3: Color3) -- 1 equivalent call inferred from this helper
			if color3 == v36 then
				return
			end

			v36 = color3

			for _, v37 in v30 do
				v37.Color3 = color3
			end

			for _, part in v35.parts do
				part.Color3 = color3
			end
		end

		local function setT(i: number, transparency: number) -- 3 equivalent calls inferred from this helper
			if math.abs(v31[i] - transparency) > 0.004 then
				v31[i] = transparency
				v30[i].Transparency = transparency
			end
		end
		local function hideMark(p) -- 2 equivalent calls inferred from this helper
			for k, part in p.parts do
				if not (p.t[k] < 1) then
					continue
				end

				p.t[k] = 1
				part.Transparency = 1
			end
		end

		local function showMark(state, cframe: CFrame, list, size: number, p, p2: number)
			local v37 = math.abs(size - state.size)

			if size * 0.005 < v37 then
				state.size = size
				local v38 = list[1] * size
				local v39 = list[2] * size
				local part = state.parts[1]
				local part2 = state.parts[1]
				part.Radius = v38
				part2.InnerRadius = v39
				local part3 = state.parts[2]
				local part4 = state.parts[2]
				part3.Radius = v39
				part4.InnerRadius = 0
				local part5 = state.parts[3]
				local part6 = state.parts[3]
				part5.Radius = v38 * 1.6
				part6.InnerRadius = v38
			end

			for k, part in state.parts do
				part.CFrame = cframe
				local transparency = 1 - math.min(p2 * p[k], 1)

				if not (math.abs(state.t[k] - transparency) > 0.004) then
					continue
				end

				state.t[k] = transparency
				part.Transparency = transparency
			end
		end

		local cframe = CFrame.Angles(1.5707963267948966, 0, 0)
		local v37 = {}

		return function(state, flag2: boolean, p: number, p2: number, p3: number, vector3: Vector3, vector3_2: Vector3, value3: number?, value4: number?)
			local strike = state.strike

			if flag2 then
				state.alpha = math.min(state.alpha + p / (value3 or 0.18), 1)
			else
				state.alpha = math.max(state.alpha - p / (value4 or 0.25), 0)
			end

			if state.alpha <= 0 or not strike then
				for i = 1, v29 do
					setT(i, 1) -- inferred equivalent call
				end

				hideMark(v35) -- inferred equivalent call
			else
				if flag2 then
					state.anchor = strike.from

					if strike.follow then
						local position = BallView.getPosition()

						if position then
							local v38

							if strike.held then
								v38 = flat(strike.from - strike.held) -- inferred equivalent call
							else
								v38 = Vector3.new(0, 0, 0)
							end

							state.anchor = Vector3.new(position.X + v38.X, strike.from.Y, position.Z + v38.Z)
						end
					elseif strike.root then
						local character = Players.LocalPlayer.Character
						local characterRoot = character and character:FindFirstChild("Root")

						if characterRoot and characterRoot:IsA("BasePart") then
							state.anchor = strike.from + flat(characterRoot.Position - strike.root) -- inferred equivalent call
						end
					end

					local yaw

					if strike.turn then
						yaw = yawOf(flat(vector3_2)) -- inferred equivalent call
					else
						yaw = 0
					end

					state.yaw = yaw
				end

				local anchor = state.anchor
				base.CFrame = CFrame.new(anchor)
				recolor(color2()) -- inferred equivalent call
				local v38 = opacityNow() -- inferred equivalent call
				local cframe2 = CFrame.Angles(0, state.yaw, 0)
				local v39 = 1 - math.exp(-p / p2)
				local v40 = state.alpha * state.alpha * (3 - state.alpha * 2) * p3
				local target = state.target
				local drawn = state.drawn
				local count = #target

				for i = 1, count do
					local v41 = drawn[i]

					if v41 then
						if flag2 then
							v41 = v41:Lerp(target[i], v39)
						end
					else
						v41 = target[i]
					end

					drawn[i] = v41
					v37[i] = cframe2 * v41
				end

				for i = count + 1, #drawn do
					drawn[i] = nil
				end

				if flag2 then
					local landDrawn

					if state.landTarget and state.landDrawn then
						landDrawn = state.landDrawn:Lerp(state.landTarget, v39)
					else
						landDrawn = state.landTarget
					end

					state.landDrawn = landDrawn
				end

				local landDrawn = state.landDrawn

				if landDrawn then
					local v41 = cframe2 * landDrawn
					local size = math.clamp((vector3 - (anchor + v41)).Magnitude / v5[1], 1, v5[2])
					showMark(v35, CFrame.new(v41) * cframe, v3, size, v4, v40 * v38 / 0.4)
				else
					hideMark(v35) -- inferred equivalent call
				end

				for i = 1, v29 do
					local v41 = not (i < count) and 0 or (v37[i + 1] - v37[i]).Magnitude

					if v41 < 0.001 then
						setT(i, 1) -- inferred equivalent call
					else
						local v42 = v37[i]
						local v43 = v37[i + 1]
						local midpoint = (v42 + v43) / 2
						local v46 = math.clamp((v34 - ((i - 0.5) * 2 + 1)) / (0.15 * v34), 0, 1)
						setT(i, math.max(1 - v40 * v38 * v46, 0)) -- inferred equivalent call
						local v47 = v30[i]
						local vector = vector3 - (anchor + midpoint)
						local v48 = math.clamp(v2[1] + v2[2] * vector.Magnitude, v2[1], v2[3])

						if math.abs(v48 - v32[i]) > v32[i] * 0.01 or math.abs(v41 - v33[i]) > 0.002 then
							v32[i] = v48
							v33[i] = v41
							v47.Size = Vector3.new(v48, 0, v41)
						end

						local vector2 = (v43 - v42) / v41
						local v49 = vector - vector2 * vector:Dot(vector2)

						if v49.Magnitude < 0.0001 then
							if math.abs(vector2.Y) < 0.9 then
								v49 = Vector3.new(0, 1, 0) - vector2 * vector2.Y
							else
								v49 = Vector3.new(1, 0, 0) - vector2 * vector2.X
							end
						end

						local unit = v49.Unit
						v47.CFrame = CFrame.fromMatrix(midpoint, vector2:Cross(unit), unit, -vector2)
					end
				end
			end
		end
	end

	local v29 = pieces("Own")
	local v30 = pieces("Teammate")
	local v31 = pieces("Flash", 119, 240)

	RunService:BindToRenderStep("KickPreview", Enum.RenderPriority.Camera.Value + 5, function(p: number)
		local cframe = workspace.CurrentCamera.CFrame
		local v32 = v8 and v9

		if v32 then
			if v6.strike == nil then
				v32 = false
			else
				v32 = on() -- inferred equivalent call

				if v32 then
					if os.clock() - v10 < 0.25 then
						v32 = #v6.target > 0
					else
						v32 = false
					end
				end
			end
		end

		v29(v6, v32, p, 0.025, 1, cframe.Position, cframe.LookVector)
		local v33

		if v7.strike == nil then
			v33 = false
		else
			v33 = matesOn() -- inferred equivalent call

			if v33 then
				if os.clock() - v18 < 0.4 then
					v33 = #v7.target > 0
				else
					v33 = false
				end
			end
		end

		v30(v7, v33, p, 0.07, 0.8, cframe.Position, cframe.LookVector)
		local v34

		if v24.strike == nil then
			v34 = false
		else
			local now = os.clock()

			if v26 <= now and os.clock() < v25 then
				v34 = #v24.target > 0
			else
				v34 = false
			end
		end

		v31(v24, v34, p, 0.025, 1.5, cframe.Position, cframe.LookVector, 0.05, 0.15)
	end)

	task.spawn(function()
		local success, result = pcall(function()
			return Net:UnreliableRemoteEvent("KickPreview")
		end)

		if success and result then
			result.OnClientEvent:Connect(onMate)
			v15 = result
		end
	end)

	task.spawn(function()
		local success, result = pcall(function()
			return Net:RemoteEvent("ShotFlash")
		end)

		if success and result then
			result.OnClientEvent:Connect(onFlash)
		end
	end)
	task.spawn(function()
		local success, result = pcall(function()
			local Kick = require(Game:WaitForChild("Kick"))
			return Net:RemoteEvent(Kick.Rules.REMOTE_CANCEL_RELAY)
		end)

		if success and result then
			result.OnClientEvent:Connect(onFlashCancel)
		end
	end)
end

return KickPreview