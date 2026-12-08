local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ProMode = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("ProMode")))

local BallOut = { FADE = 0.45, GAP = 0.25, VIEW = "BallView" }

local child = nil
local v = false
local v2 = 0

local function faded(ballSwap: number, p: number) -- 1 equivalent call inferred from this helper
	local v3 = p - ballSwap

	if v3 < -BallOut.FADE or BallOut.GAP + BallOut.FADE < v3 then
		return 0
	end

	if v3 < 0 then
		return 1 + v3 / BallOut.FADE
	end

	if v3 < BallOut.GAP then
		return 1
	end

	return 1 - (v3 - BallOut.GAP) / BallOut.FADE
end

local function target(serverTimeNow: number)
	local ballSwap = child:GetAttribute("BallSwap")
	local v3

	if type(ballSwap) == "number" and ballSwap > 0 then
		v3 = faded(ballSwap, serverTimeNow) -- inferred equivalent call
	else
		v3 = 0
	end

	local ballHide = child:GetAttribute("BallHide")

	if type(ballHide) == "number" and ballHide > 0 then
		return (math.max(v3, (math.clamp((serverTimeNow - ballHide) / BallOut.FADE, 0, 1))))
	end

	return v3
end

local function step(p: number)
	local v3 = target(workspace:GetServerTimeNow())

	if v3 <= 0 and v2 <= 0 and not v then
		return
	end

	local v4 = math.max(p, 0) / BallOut.FADE
	local v5 = math.clamp(v3, v2 - v4, v2 + v4)
	v2 = v5
	local part = workspace:FindFirstChild(BallOut.VIEW)

	if part and part:IsA("BasePart") then
		part.LocalTransparencyModifier = v5 * v5 * (3 - v5 * 2)
	end

	v = v5 > 0
end

function BallOut.start()
	child = ReplicatedStorage:WaitForChild(ProMode.STATE)

	RunService:BindToRenderStep("ProBallOut", Enum.RenderPriority.Last.Value + 20, step)
end

return BallOut