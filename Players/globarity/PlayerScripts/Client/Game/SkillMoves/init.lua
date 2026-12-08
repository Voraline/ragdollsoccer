local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local SkillMoves = require((Game:WaitForChild("SkillMoves")))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local Playback = require((script:WaitForChild("Playback")))
local Controls = require((script:WaitForChild("Controls")))
local TouchStick = require((script:WaitForChild("TouchStick")))

local LocalPlayer = Players.LocalPlayer

local function speed()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if characterRoot and characterRoot:IsA("BasePart") then
		local assemblyLinearVelocity = characterRoot.AssemblyLinearVelocity
		return (math.max(
			Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude,
			Controls.pace() or 0
		))
	end

	return 0
end

local function onGesture(p, p2: string)
	local v = p2 == "Keys"
		and p.kind == "Flick"
		and p.dir == "Down"
		and speed() > SkillMoves.SPRINT_SPEED
		and { kind = "Flick", dir = "Up" }
		or p

	local request = Playback.request(v, speed())

	if request then
		TouchStick.flash(request)
	end
end

return {
	OnStart = function()
		Playback.start(MannequinClient)
		task.spawn(Controls.start, onGesture, Playback.busy)
		task.spawn(TouchStick.start, onGesture)

		if RunService:IsStudio() then
			LocalPlayer:GetAttributeChangedSignal("SkillMoveTest"):Connect(function()
				local skillMoveTest = LocalPlayer:GetAttribute("SkillMoveTest")

				if type(skillMoveTest) ~= "string" then
					return
				end

				local v = string.split(skillMoveTest, " ")
				local v2 = { kind = v[1] }

				if v2.kind == "Roll" then
					local half = v[2]
					local dir = v[3]
					v2.half = half
					v2.dir = dir
				elseif v2.kind ~= "Rainbow" then
					v2.dir = v[2]
				end

				onGesture(v2, v[#v] == "keys" and "Keys" or "Test")
			end)
		end
	end
}