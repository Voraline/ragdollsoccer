local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = script:FindFirstAncestor("Game")
local Arrow = require((Game:WaitForChild("Tutorial"):WaitForChild("Arrow")))

local Props = {}

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFF9EB")
Props.RING = 6
Props.RING_WIDTH = 0.9
Props.GATE = 8
Props.LIFT = 0.06
Props.BREATHE = 1.6
Props.GO = "GO HERE"
Props.AIM = "AIM HERE"

local v = nil
local v2 = {}
local v3 = {}
local renderSteppedConnection = nil

local v4 = nil
local v5 = nil
local v6 = nil
local v7 = false
local v8 = nil
local v9 = nil
local v10 = false
local count = 0

local function holder() -- 1 equivalent call inferred from this helper
	if v and v.Parent then
		return v
	end

	local lessonProps = Instance.new("Folder")
	lessonProps.Name = "LessonProps"
	lessonProps.Parent = workspace
	v = lessonProps
	return lessonProps
end

local function adorn(className: string, parent) -- 6 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	instance.Adornee = workspace.Terrain
	instance.AlwaysOnTop = false
	instance.ZIndex = 0
	instance.Parent = parent
	return instance
end

local function ring(at: Vector3, r: number, parent)
	local cframe = CFrame.new(at + Vector3.new(0, Props.LIFT, 0)) * CFrame.Angles(1.5707963267948966, 0, 0)
	local band = adorn("CylinderHandleAdornment", parent) -- inferred equivalent call
	band.Name = "Band"
	band.CFrame = cframe
	band.Height = 0.05
	band.Radius = r
	band.InnerRadius = math.max(0, r - Props.RING_WIDTH)
	band.Color3 = color
	band.Transparency = 0.15
	local fill = adorn("CylinderHandleAdornment", parent) -- inferred equivalent call
	fill.Name = "Fill"
	fill.CFrame = cframe * CFrame.new(0, 0, 0.01)
	fill.Height = 0.04
	fill.Radius = math.max(0.1, r - Props.RING_WIDTH)
	fill.Color3 = color
	fill.Transparency = 0.8
	local edge = adorn("CylinderHandleAdornment", parent) -- inferred equivalent call
	edge.Name = "Edge"
	edge.CFrame = cframe * CFrame.new(0, 0, -0.01)
	edge.Height = 0.05
	edge.Radius = math.max(0.1, r - Props.RING_WIDTH)
	edge.InnerRadius = math.max(0, r - Props.RING_WIDTH - 0.18)
	edge.Color3 = color2
	edge.Transparency = 0.3
	table.insert(v2, {
		at = at,
		r = r,
		parts = { band, fill, edge }
	})
end

local function cone(vector3: Vector3, parent)
	local practiceAssets = ReplicatedStorage:FindFirstChild("PracticeAssets")
	local cone2 = practiceAssets and practiceAssets:FindFirstChild("Cone")

	if not (cone2 and cone2:IsA("BasePart")) then
		return
	end

	local clone = cone2:Clone()
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = true
	clone.CFrame = CFrame.new(vector3 + Vector3.new(0, clone.Size.Y / 2, 0))
	clone.Parent = parent
end

local function gate(vector3: Vector3, vector3_2: Vector3, parent)
	cone(vector3, parent)
	cone(vector3_2, parent)
	local v11 = (vector3 + vector3_2) / 2 + Vector3.new(0, Props.LIFT, 0)
	local magnitude = (vector3_2 - vector3).Magnitude
	local line = adorn("BoxHandleAdornment", parent) -- inferred equivalent call
	line.Name = "Line"
	line.CFrame = CFrame.lookAt(v11, v11 + (vector3_2 - vector3))
	line.Size = Vector3.new(0.5, 0.04, (math.max(0.1, magnitude - 1.4)))
	line.Color3 = color
	line.Transparency = 0.2
	table.insert(v3, { a = vector3, b = vector3_2 })
end

local function target(target2: string, mouth: Vector3, into: Vector3, halfWidth: number, height: number, parent)
	if halfWidth <= 0 or height <= 0 then
		return
	end

	local v11 = target2 == "low" and 0 or 0.5
	local v12 = target2 == "low" and 0.25 or 1
	local v13 = (v12 - v11) * height
	local v14 = mouth + Vector3.new(0, (v11 + v12) / 2 * height, 0) - into * 0.4
	local target3 = adorn("BoxHandleAdornment", parent) -- inferred equivalent call
	target3.Name = "Target"
	target3.CFrame = CFrame.lookAt(v14, v14 + into)
	target3.Size = Vector3.new(halfWidth * 2 - 0.6, v13 - 0.3, 0.1)
	target3.Color3 = color
	target3.Transparency = 0.6
	local v15 = v14 + Vector3.new(0, (target2 == "low" and 1 or -1) * v13 / 2, 0)
	local targetEdge = adorn("BoxHandleAdornment", parent) -- inferred equivalent call
	targetEdge.Name = "TargetEdge"
	targetEdge.CFrame = CFrame.lookAt(v15, v15 + into)
	targetEdge.Size = Vector3.new(halfWidth * 2 - 0.6, 0.18, 0.12)
	targetEdge.Color3 = color
	targetEdge.Transparency = 0.1
end

local function root()
	local character = Players.LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		return humanoidRootPart.Position
	end

	return nil
end

local function arrowDown() -- 2 equivalent calls inferred from this helper
	count += 1

	if v10 or v9 ~= nil and Arrow.token() == v9 then
		Arrow.hide()
	end

	v10 = false
	v9 = nil
	v8 = nil
end

local function hudPieces()
	local v11 = {}
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local tutorial = gameUI and gameUI:FindFirstChild("Tutorial")

	if tutorial and tutorial:IsA("GuiObject") then
		table.insert(v11, tutorial)
	end

	local practice = gameUI and gameUI:FindFirstChild("Practice")
	local lesson = practice and practice:FindFirstChild("Lesson")
	local reps = lesson and lesson:FindFirstChild("Reps")

	if reps and reps:IsA("GuiObject") then
		table.insert(v11, reps)
	end

	return v11
end

local function arrowUp()
	local v11 = v4
	local v12 = v5

	if v11 and v12 and not v7 then
		if v8 == v12 and (v10 or v9 ~= nil and Arrow.token() == v9) then
			return
		end

		arrowDown() -- inferred equivalent call
		local v13 = count
		v10 = true
		v8 = v12

		task.spawn(function()
			local success, result = pcall(Arrow.show, v11, root, v12, true, hudPieces())

			if v13 ~= count then
				return
			end

			v10 = false

			if success and result then
				v9 = Arrow.token()
				return
			end

			v8 = nil

			if not success then
				warn("[Lessons] the target arrow: " .. tostring(result))
			end
		end)
	else
		arrowDown() -- inferred equivalent call
	end
end

local function setMark(vector3: Vector3?, vector2: Vector2?, vector3_2: Vector3?, p: string?)
	if vector3 and vector2 and p then
		local lessonMark = v4

		if not (lessonMark and lessonMark.Parent) then
			lessonMark = Instance.new("Part")
			lessonMark.Name = "LessonMark"
			lessonMark.Anchored = true
			lessonMark.CanCollide = false
			lessonMark.CanQuery = false
			lessonMark.CanTouch = false
			lessonMark.CastShadow = false
			lessonMark.Transparency = 1
			lessonMark.Parent = workspace
			v4 = lessonMark
		end

		lessonMark.Size = Vector3.new(math.max(0.2, vector2.X), 0.2, (math.max(0.2, vector2.Y)))
		local v11 = not (vector3_2 and vector3_2.Magnitude > 0.001) and Vector3.new(1, 0, 0) or vector3_2.Unit
		local v12 = vector3 + Vector3.new(0, 0.1, 0)
		lessonMark.CFrame = CFrame.lookAt(v12, v12 + v11)
		v5 = p
		arrowUp()
	else
		v5 = nil
		v6 = nil
		arrowUp()
	end
end

local function markRing(ring2: number, p: string) -- 2 equivalent calls inferred from this helper
	local v11 = v2[ring2] or v2[1]

	if v11 then
		setMark(v11.at, Vector2.new(v11.r * 2, v11.r * 2), nil, p)
		return
	end

	v5 = nil
	v6 = nil
	arrowUp()
end

local function markOnGate(p: number, p2: string)
	local v11 = v3[p]

	if v11 then
		setMark((v11.a + v11.b) / 2, Vector2.new(1, (v11.b - v11.a).Magnitude), v11.b - v11.a, p2)
		return
	end

	v5 = nil
	v6 = nil
	arrowUp()
end

local function takeDown() -- 2 equivalent calls inferred from this helper
	if v then
		v:ClearAllChildren()
	end

	table.clear(v2)
	table.clear(v3)

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end

function Props.clear()
	takeDown() -- inferred equivalent call
	v5 = nil
	v6 = nil
	arrowUp()
end

function Props.passed(p: number)
	if v6 and p + 1 ~= v6 and v3[p + 1] then
		v6 = p + 1
		markOnGate(p + 1, Props.GO)
	end
end

function Props.hideMark(flag: boolean)
	if v7 ~= flag then
		v7 = flag
		arrowUp()
	end
end

function Props.draw(p, flag: boolean, data)
	takeDown() -- inferred equivalent call
	v6 = nil
	local props = p.props

	if props then
		local parent = holder() -- inferred equivalent call

		for _, v11 in props.rings or {} do
			local at = data.at
			local x = v11.x
			local v12

			if flag then
				v12 = -v11.z
			else
				v12 = v11.z
			end

			ring(at(x, v12), v11.r or Props.RING, parent)
		end

		for _, v11 in props.gates or {} do
			local v12 = (v11.w or Props.GATE) / 2

			local v13 = v11.axis == "z" and Vector3.new(0, 0, 1) or Vector3.new(1, 0, 0)
			local v14

			if flag then
				v14 = -v11.z
			else
				v14 = v11.z
			end

			gate(
				data.at(v11.x + v13.X * v12, v14 + v13.Z * v12),
				data.at(v11.x - v13.X * v12, v14 - v13.Z * v12),
				parent
			)
		end

		if props.target then
			target(props.target, data.mouth, data.into, data.halfWidth, data.height, parent)
		end

		local judge = p.judge or {}

		if judge.kind == "gates" and #v3 > 0 then
			markOnGate(1, Props.GO)
			v6 = 1
		elseif judge.kind == "kick" and judge.out == "gate" then
			markOnGate(judge.gate or 1, Props.AIM)
		elseif #v2 > 0 and (judge.kind == "reach" or judge.kind == "still") then
			markRing(judge.ring or 1, Props.GO) -- inferred equivalent call
		elseif #v2 > 0 and judge.kind == "kick" and (judge.out == "ring" or judge.out == "land") then
			markRing(judge.ring or 1, Props.AIM) -- inferred equivalent call
		else
			v5 = nil
			v6 = nil
			arrowUp()
		end

		if #v2 > 0 then
			local lastTime = os.clock()
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local midpoint = (math.sin((os.clock() - lastTime) / Props.BREATHE * 3.141592653589793 * 2) + 1) / 2

				for _, v11 in v2 do
					v11.parts[1].Transparency = midpoint * 0.25 + 0.1
					v11.parts[2].Transparency = 0.86 - midpoint * 0.1
				end
			end)
		end
	else
		v5 = nil
		v6 = nil
		arrowUp()
	end
end

function Props.ring(p: number)
	local v11 = v2[p] or v2[1]

	if v11 then
		return v11.at, v11.r
	end

	return Vector3.new(0, -1000000, 0), 0
end

function Props.gate(p: number)
	local v11 = v3[p]

	if v11 then
		return v11.a, v11.b
	end

	return nil, nil
end

function Props.gates()
	return #v3
end

return Props