local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local BallSim = require(Game:WaitForChild("BallSim"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local MatchLink = require((Game:WaitForChild("MatchLink")))
local Dribble = require(Game:WaitForChild("Dribble"))
local Rules = Dribble.Rules
local BallView = require((script.Parent:WaitForChild("BallView")))
local Settings = script.Parent:FindFirstChild("Settings")
local module

if Settings and Settings:IsA("ModuleScript") then
	module = require(Settings)
else
	module = nil
end

local Models = script:FindFirstChild("Models")

local v = 2 * BallSim.STEP

local color = Color3.new(1, 1, 1)

local v2 = { 6, 36 }

local BallLanding = {}

local function on(): boolean -- 1 equivalent call inferred from this helper
	return not module or module.get("BallLanding") ~= false
end

local function smoothstep(value: number) -- 1 equivalent call inferred from this helper
	local v3 = math.clamp(value, 0, 1)
	return v3 * v3 * (3 - v3 * 2)
end

local frames = nil
local v3 = { groundY = 0, frames = 0, bodies = 0 }
v3.frames = {}
v3.bodies = {}
local v4 = { groundY = 0, frames = 0, bodies = 0 }
v4.frames = {}
v4.bodies = {}
local v5 = nil
local function onWall(_, _: Vector3, _: Vector3, _: Vector3, vector3: Vector3)
	v5 = vector3
end
local function lookWorld()
	local v6 = World.get()

	if v6.frames ~= frames then
		frames = v6.frames
		local pitchBounds = Game:FindFirstChild("PitchBounds")
		local v7

		if pitchBounds and pitchBounds:IsA("ModuleScript") then
			local module2 = require(pitchBounds)
			v7 = module2.frame()
		end

		local frames2 = {}
		local frames3 = {}

		for k, frame in v6.frames do
			local v8

			if frame.touched then
				v8 = setmetatable({ touched = false }, { __index = frame })
			else
				v8 = frame
			end

			frames2[k] = v8

			if frame == v7 then
				table.insert(frames3, (setmetatable({ touched = onWall }, { __index = frame })))
			end
		end

		v3 = { groundY = v6.groundY, frames = frames2, bodies = {} }
		v4 = { groundY = v6.groundY, frames = frames3, bodies = {} }
	end

	v3.groundY = v6.groundY
	v4.groundY = v6.groundY
	return v4, v3
end

local v6 = {}

MatchLink.Changed:Connect(function()
	table.clear(v6)
end)
local function goalsOf(radius: number)
	local v7 = v6[radius]

	if v7 then
		return v7
	end

	local v8 = {}

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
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

		table.insert(v8, {
			lo = cframe.Position - vector3 - Vector3.new(1, 1, 1) * radius,
			hi = cframe.Position + vector3 + Vector3.new(1, 1, 1) * radius,
			mouth = cframe.Position.X,
			half = vector3.X,
			bar = cframe.Position.Y + vector3.Y - 0.65 - radius,
			zc = cframe.Position.Z,
			zIn = vector3.Z - 0.65 - radius
		})
	end

	if #v8 ~= 2 then
		return {}
	end

	local midpoint = (v8[1].mouth + v8[2].mouth) / 2
	local result = {}

	for _, v9 in v8 do
		local pitch = v9.mouth < midpoint and 1 or -1
		table.insert(result, {
			lo = v9.lo,
			hi = v9.hi,
			mouth = v9.mouth + pitch * v9.half,
			pitch = pitch,
			bar = v9.bar,
			zc = v9.zc,
			zIn = v9.zIn
		})
	end

	v6[radius] = result
	return result
end

local function inGoal(items, pos: Vector3): boolean
	for _, item in items do
		local v7 = (item.mouth - pos.X) * item.pitch

		if
			v7 > 0
			and pos.X > item.lo.X
			and pos.X < item.hi.X
			and pos.Y > item.lo.Y
			and pos.Y < item.hi.Y
			and pos.Z > item.lo.Z
			and pos.Z < item.hi.Z
		then
			return v7 > 3 or pos.Y > item.bar or math.abs(pos.Z - item.zc) > item.zIn
		end
	end

	return false
end

local function nextLanding(p)
	local flight = World.FLIGHT
	local v7, v8 = lookWorld()
	local params = World.params()
	local groundY = v7.groundY
	local v9 = goalsOf(params.radius)
	local v10 = BallSim.fromEvent(flight, p, groundY)

	if inGoal(v9, v10.pos) then
		return nil, nil
	end

	local v11

	if #v8.frames > #v7.frames then
		v11 = v10
	end

	local v12 = v10.pos
	local peak = v12.Y - groundY
	local v13 = peak > 1.5
	local v14 = nil

	for _ = 1, math.ceil(7 / v) do
		if BallSim.resting(v10, flight) then
			return nil, v14
		end

		local y = v10.vel.Y
		local t = v10.t
		v5 = nil
		v10 = BallSim.step(flight, v10, v, params, v7, false, 0, nil)
		local v15 = v5
		local v16

		if v15 == nil then
			v16 = false
		else
			v16 = not v10.rolling and math.abs(v15.X) > math.abs(v15.Z)
		end

		if v11 then
			v11 = BallSim.step(flight, v11, v, params, v8, false, 0, nil)

			if v11.pos ~= v10.pos or v11.vel ~= v10.vel then
				v14 = t
				v11 = nil
			end
		end

		if v16 then
			return nil, v14 or t
		end

		local pos = v10.pos

		if inGoal(v9, pos) then
			return nil, v14
		end

		local v17 = v12.Y - groundY
		local v18 = pos.Y - groundY
		local y2 = v10.vel.Y
		peak = math.max(peak, v18)
		v13 = v13 or v18 > 1.5
		local v19

		if y < 0 and y2 > 0 then
			v19 = v18 < 0.5 + y2 * v
		else
			v19 = false
		end

		if v13 and (v18 <= 0.02 or v19) then
			local v20

			if v19 then
				v20 = v17 / math.max(-y * v, 1e-6)
			else
				v20 = v17 / math.max(v17 - v18, 1e-6)
			end

			local v21 = math.clamp(v20, 0, 1)
			local lerped = v12:Lerp(pos, v21)
			return {
				t = t + v * v21,
				at = Vector3.new(lerped.X, groundY - params.radius, lerped.Z),
				peak = peak
			}, v14
		elseif v13 or not v10.rolling then
			v12 = pos
		else
			return nil, v14
		end
	end

	return nil, v14
end

function BallLanding.OnStart()
	for _, childName in { "Ring", "Disc", "RingHalo" } do
		if not (Models and Models:FindFirstChild(childName)) then
			warn("BallLanding: no " .. childName .. " model, no landing mark")
			return
		end
	end

	local ballLanding = Instance.new("Folder")
	ballLanding.Name = "BallLanding"

	local function piece(childName: string)
		local child = Models:FindFirstChild(childName)
		local clone = child:Clone()

		for _, tag in clone:GetTags() do
			clone:RemoveTag(tag)
		end

		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.CastShadow = false
		clone.Color = color
		clone.Transparency = 1
		clone.Parent = ballLanding
		return { part = clone, size = child.Size, t = 1 }
	end

	local v7 = piece("Ring")
	local v8 = piece("Disc")
	local v9 = piece("RingHalo")
	local v10 = { v7, v8, v9 }
	ballLanding.Parent = workspace

	local v11 = 1

	local function setT(state, transparency: number) -- 4 equivalent calls inferred from this helper
		if math.abs(state.t - transparency) > 0.003 then
			state.t = transparency
			state.part.Transparency = transparency
		end
	end
	local function scale(p: number)
		local v12 = math.abs(p - v11)

		if p * 0.002 < v12 then
			v11 = p

			for _, v13 in v10 do
				v13.part.Size = Vector3.new(v13.size.X * p, v13.size.Y, v13.size.Z * p)
			end
		end
	end

	local v12 = nil
	local v13 = Vector3.new(0, 0, 0)
	local v14 = 0
	local v15 = false

	local v16 = nil
	local v17 = nil
	local v18 = nil
	local v19 = -1e999
	local total = 0

	local function wanted()
		if not on() then -- inferred equivalent call
			return nil, 0
		end

		local ball = BallView.getBall()
		local attribute = ball and ball:GetAttribute(Rules.ATTR_POSSESSOR)

		if not ball or type(attribute) == "number" and attribute ~= 0 then
			v16 = nil
			return nil, 0
		end

		local freeSim, _, v20, v21 = BallView.freeSim()

		if not (freeSim and v20 and v21) then
			v16 = nil
			return nil, 0
		end

		local drawnTime = BallView.drawnTime()
		local now = os.clock()
		local v22, v23

		if v20 == v16 then
			local v24

			if v18 then
				local t = v21.t

				if v18 < t then
					v16 = v20
					v22, v23 = nextLanding(v21)
					v17 = v22
					v18 = v23
					v19 = now
				else
					if v17 then
						v24 = v17.t <= drawnTime
					else
						v24 = now - v19 >= 0.2
					end

					if v24 then
						v16 = v20
						v22, v23 = nextLanding(v21)
						v17 = v22
						v18 = v23
						v19 = now
					end
				end
			else
				if v17 then
					v24 = v17.t <= drawnTime
				else
					v24 = now - v19 >= 0.2
				end

				if v24 then
					v16 = v20
					v22, v23 = nextLanding(v21)
					v17 = v22
					v18 = v23
					v19 = now
				end
			end
		else
			v16 = v20
			v22, v23 = nextLanding(v21)
			v17 = v22
			v18 = v23
			v19 = now
		end

		local v24 = v17

		if v24 and not (v24.peak < 10 or v24.t <= drawnTime) then
			return v24, drawnTime
		end

		return nil, drawnTime
	end

	RunService:BindToRenderStep("BallLanding", Enum.RenderPriority.Camera.Value + 6, function(p: number)
		total += p
		local v20, v21 = wanted()

		if v20 and not v12 then
			if v20.t - v21 >= 0.35 then
				v12 = v20
				v13 = v20.at
			else
				v20 = nil
			end
		elseif v20 and v12 and not v15 then
			if (v20.at - v13).Magnitude > 2.5 then
				v15 = true
			else
				v12 = v20
			end
		end

		if v20 and v12 and not v15 then
			local v22 = smoothstep((v12.t - v21 - 0.06) / 0.14) -- inferred equivalent call
			v14 = math.min(v14 + p / 0.22, v22)
		else
			v14 = math.max(v14 - p / (v15 and 0.1 or 0.14), 0)
		end

		if v14 <= 0 then
			if not v20 or v15 or v12.t <= v21 then
				v12 = nil
				v15 = false
			end

			for _, v22 in v10 do
				setT(v22, 1) -- inferred equivalent call
			end
		else
			if v12 and not v15 then
				v13 = v13:Lerp(v12.at, 1 - math.exp(-p / 0.08))
			end

			local v22 = v13

			local position = BallView.getPosition()

			scale(((not position and 1 or math.clamp(
				((position - v22).Magnitude - World.params().radius - v2[1]) / (v2[2] - v2[1]),
				0,
				1
			)) * 3.8 + 2.2) / v7.size.X)

			local v23 = (0.5 - math.cos(6.283185307179586 * total / 1.1) * 0.5) * 0.8 + 0.2
			local v24 = v22 + Vector3.new(0, 0.06, 0)
			workspace:BulkMoveTo(
				{ v8.part, v9.part, v7.part },
				{
					CFrame.new(v24 + Vector3.new(0, v8.size.Y / 2, 0)),
					CFrame.new(v24 + Vector3.new(0, v9.size.Y / 2 + 0.003, 0)),
					CFrame.new(v24 + Vector3.new(0, v7.size.Y / 2 + 0.006, 0))
				},
				Enum.BulkMoveMode.FireCFrameChanged
			)
			setT(v7, 1 - v14 * 0.9 * v23) -- inferred equivalent call
			setT(v8, 1 - v14 * 0.1 * v23) -- inferred equivalent call
			setT(v9, 1 - v14 * 0.2 * v23) -- inferred equivalent call
		end
	end)
end

return BallLanding