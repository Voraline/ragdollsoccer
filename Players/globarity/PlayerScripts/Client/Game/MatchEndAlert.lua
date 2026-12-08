local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MatchEndAlert = { TEXT = "The match has ended!", FALLBACK_FOR = 3.25, AFTER_MAX = 5 }

local count = 0

local function upFor()
	local Shared = ReplicatedStorage:FindFirstChild("Shared")
	local Game = Shared and Shared:FindFirstChild("Game")
	local fullTime = Game and Game:FindFirstChild("FullTime")

	if fullTime and fullTime:IsA("ModuleScript") then
		local success, result, v = pcall(function()
			local module = require(fullTime)
			return module.whistleLength(), module.PAUSE
		end)

		if success and type(result) == "number" and type(v) == "number" then
			return result + v
		end
	end

	return MatchEndAlert.FALLBACK_FOR
end

local function alertModule()
	local ui = script.Parent:FindFirstChild("UI")
	local alert = ui and ui:FindFirstChild("Alert")

	if not (alert and alert:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, alert)
	return if success then result else nil
end

function MatchEndAlert.show(value: number?)
	count += 1
	local v = count
	task.delay(math.clamp(value or 0, 0, MatchEndAlert.AFTER_MAX), function()
		if v ~= count then
			return
		end

		local v2 = alertModule()

		if not v2 or type(v2.show) ~= "function" then
			warn("[MatchEndAlert] no Client.Game.UI.Alert")
			return
		end

		local success, result = pcall(v2.show, MatchEndAlert.TEXT, upFor())

		if not success then
			warn("[MatchEndAlert] " .. tostring(result))
		end
	end)
end

return MatchEndAlert