local RunService = game:GetService("RunService")

local Settings = script.Parent:FindFirstChild("Settings")
local module

if Settings and Settings:IsA("ModuleScript") then
	module = require(Settings)
else
	module = nil
end

local color = Color3.new(0, 0, 0)
local Occluded = Enum.HighlightDepthMode.Occluded

local v = Enum.RenderPriority.Last.Value + 40

local v2 = {
	{ folder = nil, name = "BallView" },
	{ folder = "InstantReplay", name = "BallView" },
	{ folder = "ProVarReplay", name = "BallView" },
	{ folder = "Tutorial", name = "TutorialBall" }
}

local v3 = {}

local function lightFor(k: number) -- 1 equivalent call inferred from this helper
	local ballHighlight = v3[k]

	if ballHighlight then
		return ballHighlight
	end

	ballHighlight = Instance.new("Highlight")
	ballHighlight.Name = "BallHighlight"
	ballHighlight.FillTransparency = 1
	ballHighlight.OutlineTransparency = 0
	ballHighlight.OutlineColor = color
	ballHighlight.DepthMode = Occluded
	ballHighlight.Enabled = false
	v3[k] = ballHighlight

	return ballHighlight
end

local function find(p) -- 1 equivalent call inferred from this helper
	local v4

	if p.folder then
		v4 = workspace:FindFirstChild(p.folder)
	else
		v4 = workspace
	end

	local part = v4 and v4:FindFirstChild(p.name)
	return if part and part:IsA("BasePart") then part else nil
end

local function off(state) -- 2 equivalent calls inferred from this helper
	if state and (state.Enabled or state.Adornee) then
		state.Enabled = false
		state.Adornee = nil
	end
end

local function step()
	local v4

	if module == nil then
		v4 = false
	else
		v4 = module.get("BallHighlight") == true
	end

	if v4 then
		local outlineColor

		if module.ballHighlightColor then
			outlineColor = module.ballHighlightColor()
		else
			outlineColor = color
		end

		local currentCamera = workspace.CurrentCamera

		for k, v5 in v2 do
			local adornee = find(v5) -- inferred equivalent call
			local v6 = not adornee and 0 or (1 - adornee.Transparency) * (1 - adornee.LocalTransparencyModifier)

			if adornee and not (v6 <= 0.010000000000000009) and currentCamera then
				local ballHighlight = lightFor(k) -- inferred equivalent call

				if ballHighlight.Adornee ~= adornee then
					ballHighlight.Adornee = adornee
				end

				if ballHighlight.Parent ~= currentCamera then
					ballHighlight.Parent = currentCamera
				end

				if ballHighlight.OutlineColor ~= outlineColor then
					ballHighlight.OutlineColor = outlineColor
				end

				local outlineTransparency = 1 - v6

				if math.abs(ballHighlight.OutlineTransparency - outlineTransparency) > 0.001 then
					ballHighlight.OutlineTransparency = outlineTransparency
				end

				if not ballHighlight.Enabled then
					ballHighlight.Enabled = true
				end
			else
				off(v3[k]) -- inferred equivalent call
			end
		end
	else
		for _, v5 in v3 do
			off(v5) -- inferred equivalent call
		end
	end
end

return {
	OnStart = function()
		if module then
			RunService:BindToRenderStep("BallHighlight", v, step)
		else
			warn("[BallHighlight] no Client.Game.Settings: the ball is never outlined")
		end
	end
}