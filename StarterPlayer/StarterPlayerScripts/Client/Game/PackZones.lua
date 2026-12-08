local TweenService = game:GetService("TweenService")

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local function float(model, p: number)
	if not model:IsA("Model") then
		return
	end

	local pack = model:FindFirstChild("Pack")

	if not (pack and pack:IsA("Model")) then
		return
	end

	local objectSpace = model:GetPivot():ToObjectSpace(pack:GetPivot())
	local numberValue = Instance.new("NumberValue")
	local numberValue2 = Instance.new("NumberValue")
	numberValue.Value = -0.55
	numberValue2.Value = -0.12217304763960307
	local function place()
		local v = model:GetPivot() * objectSpace
		local currentCamera = workspace.CurrentCamera

		if currentCamera and (currentCamera.CFrame.Position - v.Position).Magnitude > 160 then
			return
		end

		if pack.Parent then
			pack:PivotTo(v * CFrame.new(0, numberValue.Value, 0) * CFrame.Angles(0, numberValue2.Value, 0))
		end
	end
	numberValue.Changed:Connect(place)
	numberValue2.Changed:Connect(place)
	task.delay((p - 1) * 0.55, function()
		local v = {
			TweenService:Create(
				numberValue,
				TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Value = 0.55 }
			),
			TweenService:Create(
				numberValue2,
				TweenInfo.new(2.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Value = 0.12217304763960307 }
			)
		}

		local function follow()
			local v2

			if module == nil then
				v2 = false
			else
				v2 = module.on()
			end

			for _, v3 in v do
				if v2 then
					v3:Pause()
				else
					v3:Play()
				end
			end
		end

		if module then
			module.changed:Connect(follow)
		end

		follow()
	end)
end

return {
	OnStart = function()
		task.spawn(function()
			local lobby = workspace:WaitForChild("Lobby", 60)
			local packZones = lobby and lobby:WaitForChild("PackZones", 60)

			if not packZones then
				return
			end

			local count = 0
			local object = setmetatable({}, { __mode = "k" })
			local function add(child) -- 1 equivalent call inferred from this helper
				if object[child] then
					return
				end

				object[child] = true
				count += 1
				local v = count
				task.spawn(function()
					child:WaitForChild("Pack", 10)
					float(child, v)
				end)
			end
			packZones.ChildAdded:Connect(add)

			for _, child in packZones:GetChildren() do
				add(child) -- inferred equivalent call
			end
		end)
	end
}