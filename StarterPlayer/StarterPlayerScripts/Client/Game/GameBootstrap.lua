local TutorialTimer = script.Parent:FindFirstChild("TutorialTimer")

if TutorialTimer and TutorialTimer:IsA("ModuleScript") then
	pcall(require, TutorialTimer)
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")

require(Game:WaitForChild("SoccerNet"):WaitForChild("GoalNet"))
require(Game:WaitForChild("SoccerBall"):WaitForChild("BallPhysics"))
require(Game:WaitForChild("CornerFlags"):WaitForChild("CornerFlags"))

local lastTime = os.clock()
local function breathe()
	if os.clock() - lastTime >= 0.1 then
		task.defer(coroutine.running())
		coroutine.yield()
		lastTime = os.clock()
	end
end
local v = {}

for _, moduleScript in script.Parent:GetChildren() do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local success, result = pcall(require, moduleScript)

	if success then
		v[moduleScript.Name] = result
	else
		warn("[GameBootstrap] " .. moduleScript.Name .. " didn't load, so it doesn't run: " .. tostring(result))
	end

	breathe()
end

for k, v2 in v do
	local onStart

	if type(v2) == "table" then
		onStart = v2.OnStart
	end

	if type(onStart) ~= "function" then
		continue
	end

	local v3 = onStart
	task.defer(function()
		debug.setmemorycategory(k)
		v3(v2)
	end)
end