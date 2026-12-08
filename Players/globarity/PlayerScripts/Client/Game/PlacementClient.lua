local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Placement = require(Shared:WaitForChild("Game"):WaitForChild("Placement"))
local Net = require(Shared:WaitForChild("Net"))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))

local LocalPlayer = Players.LocalPlayer

local object = setmetatable({}, { __mode = "k" })

local function placeOwn(model, cframe: CFrame) -- 1 equivalent call inferred from this helper
	Placement.move(model, cframe)
	Placement.settle(MannequinClient.getAnimator(model))

	if GameCamera.cut then
		GameCamera.cut()
	end
end

return {
	OnStart = function()
		Net:RemoteEvent(Placement.REMOTE).OnClientEvent:Connect(function(model, cf)
			if typeof(model) ~= "Instance" or not model:IsA("Model") or typeof(cf) ~= "CFrame" then
				return
			end

			if model ~= LocalPlayer.Character then
				object[model] = {
					cf = cf,
					untilT = os.clock() + Placement.WATCH_TIME
				}
				return
			end

			local animator = MannequinClient.getAnimator(model)
			local body = animator and animator.body

			if body and body.active then
				body:standNow()
			end

			placeOwn(model, cf) -- inferred equivalent call
		end)

		RunService:BindToRenderStep("PlacementSettle", Enum.RenderPriority.Input.Value, function()
			local now = os.clock()

			for k, v in object do
				local root = k:FindFirstChild("Root")

				if k.Parent and root and root:IsA("BasePart") and not (v.untilT < now) then
					if (root.Position - v.cf.Position).Magnitude < Placement.ARRIVED then
						object[k] = nil
						Placement.settle(MannequinClient.getAnimator(k))
					end
				else
					object[k] = nil
				end
			end
		end)
	end
}