local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Placement = require((Game:WaitForChild("Placement")))
local parent = script.Parent
local GameCamera = require((parent:WaitForChild("GameCamera")))
local MannequinClient = require((parent:WaitForChild("MannequinClient")))

local LocalPlayer = Players.LocalPlayer

local LobbyFacing = {}
LobbyFacing.ZONE = "queueZone"
LobbyFacing.ROOM_SLACK = 4
LobbyFacing.TURN_OVER = 0.08726646259971647
LobbyFacing.NEAR = 1
local v = Enum.RenderPriority.Camera.Value - 5

LobbyFacing.arrived = nil

local function flat(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local cframe = CFrame.identity
local v2 = Vector3.new(0, 0, 0)
local v3 = nil
local function refreshBox(lobby) -- 1 equivalent call inferred from this helper
	local pivot = lobby:GetPivot()

	if v3 ~= nil and pivot == v3 then
		return
	end

	v3 = pivot
	local boundingBox, v4 = lobby:GetBoundingBox()
	cframe = boundingBox
	v2 = v4 / 2 + Vector3.new(1, 1, 1) * LobbyFacing.ROOM_SLACK
end

local function inRoom(position: Vector3): boolean -- 1 equivalent call inferred from this helper
	local pointToObjectSpace = cframe:PointToObjectSpace(position)
	return math.abs(pointToObjectSpace.X) <= v2.X
		and math.abs(pointToObjectSpace.Y) <= v2.Y
		and math.abs(pointToObjectSpace.Z) <= v2.Z
end

local function zonePoint(instance) -- 1 equivalent call inferred from this helper
	local instance2 = instance:FindFirstChild(LobbyFacing.ZONE)

	if instance2 and instance2:IsA("BasePart") then
		return instance2.Position
	end

	if instance2 and instance2:IsA("Model") then
		return instance2:GetBoundingBox().Position
	end

	return nil
end

local function arrive(instance, instance2, instance3)
	local v4 = zonePoint(instance) -- inferred equivalent call

	if not v4 then
		return
	end

	local v5 = flat(v4 - instance3.Position) -- inferred equivalent call

	if v5.Magnitude < LobbyFacing.NEAR then
		return
	end

	local unit = v5.Unit

	local bodyState = instance2:GetAttribute("BodyState")
	local v6 = flat(instance3.CFrame.LookVector) -- inferred equivalent call

	if
		(bodyState == nil or bodyState == "Animated")
		and v6.Magnitude > 0.001
		and math.acos((math.clamp(v6.Unit:Dot(unit), -1, 1))) > LobbyFacing.TURN_OVER
	then
		Placement.move(instance2, CFrame.lookAt(instance3.Position, instance3.Position + unit))
		Placement.settle(MannequinClient.getAnimator(instance2))
	end

	GameCamera.face(v4)
	local arrived = LobbyFacing.arrived

	if arrived then
		task.spawn(arrived, instance2, v4)
	end
end

function LobbyFacing.OnStart()
	local lobby = workspace:WaitForChild("Lobby", 60)

	if not (lobby and lobby:IsA("Model")) then
		return
	end

	if not GameCamera.face then
		warn("[LobbyFacing] GameCamera has no face(): the view can't turn to the PLAY zone")
		return
	end

	local v4 = nil
	local v5 = false
	RunService:BindToRenderStep("LobbyFacing", v, function()
		local character = LocalPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")

		if character and characterRoot and characterRoot:IsA("BasePart") then
			if character ~= v4 then
				v4 = character
				v5 = false
			end

			refreshBox(lobby) -- inferred equivalent call
			local v6 = inRoom(characterRoot.Position) -- inferred equivalent call

			if v6 and not v5 then
				local success, result = pcall(arrive, lobby, character, characterRoot)

				if not success then
					warn("[LobbyFacing] " .. tostring(result))
				end
			end

			v5 = v6
		else
			v4 = nil
			v5 = false
		end
	end)
end

return LobbyFacing