local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Net = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net")))

local LocalPlayer = Players.LocalPlayer

local TeleportCover = {
	REMOTE = "TeleportCover",
	FOR_ATTR = "For",
	MIN_SHUT = 1.5,
	ANSWER_WAIT = 50,
	TELEPORT_WAIT = 60
}

local v = nil
local lastTime = 0
local v2 = nil

local function screenModule()
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")

	if not (screen and screen:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, screen)
	return if success then result else nil
end

local function open() -- 2 equivalent calls inferred from this helper
	local v3 = v
	v = nil
	v2 = nil

	if not v3 then
		return
	end

	task.spawn(function()
		local v4 = TeleportCover.MIN_SHUT - (os.clock() - lastTime)

		if v4 > 0 then
			task.wait(v4)
		end

		if not v then
			pcall(TeleportService.SetTeleportGui, TeleportService, nil)
		end

		local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
		local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
		local result

		if screen and screen:IsA("ModuleScript") then
			local success
			success, result = pcall(require, screen)

			if not success then
				result = nil
			end
		end

		if not (result and pcall(result.open, v3)) then
			v3:Destroy()
		end
	end)
end

local function cover(value, object)
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
	local result

	if screen and screen:IsA("ModuleScript") then
		local success
		success, result = pcall(require, screen)

		if not success then
			result = nil
		end
	end

	if v or not result then
		object:FireServer("covered")
		return
	end

	local character = LocalPlayer.Character
	local build = result.build

	if not (character and character:FindFirstChild("Head")) then
		character = nil
	end

	local success, result2 = pcall(build, character)

	if success and typeof(result2) == "Instance" and result2:IsA("ScreenGui") then
		if type(value) == "string" then
			result2:SetAttribute(TeleportCover.FOR_ATTR, value)
		end

		result2.Parent = LocalPlayer:WaitForChild("PlayerGui")
		v = result2
		lastTime = os.clock()
		v2 = nil
		pcall(result.close, result2)

		if v == result2 then
			pcall(TeleportService.SetTeleportGui, TeleportService, result2)
		end

		object:FireServer("covered")

		local lastTime2 = os.clock()

		while v == result2 do
			local v3

			if v2 == nil then
				v3 = false
			else
				v3 = v2 ~= Enum.TeleportState.Failed
			end

			local v4 = os.clock() - lastTime2
			local v5

			if v3 then
				v5 = TeleportCover.TELEPORT_WAIT
			else
				v5 = TeleportCover.ANSWER_WAIT
			end

			if v5 < v4 then
				warn("[TeleportCover] gave up on the teleport (" .. tostring(v2) .. ")")
				open() -- inferred equivalent call
				return
			end

			task.wait(0.5)
		end
	else
		warn("[TeleportCover] no loading screen: " .. tostring(result2))
		object:FireServer("covered")
	end
end

function TeleportCover.OnStart()
	task.spawn(function()
		local success, result = pcall(function()
			return Net:RemoteEvent(TeleportCover.REMOTE)
		end)

		if success and result then
			result.OnClientEvent:Connect(function(p, p2)
				if p == "cover" then
					task.spawn(cover, p2, result)
				elseif p == "open" then
					local v3 = v
					v = nil
					v2 = nil

					if not v3 then
						return
					end

					task.spawn(function()
						local v4 = TeleportCover.MIN_SHUT - (os.clock() - lastTime)

						if v4 > 0 then
							task.wait(v4)
						end

						if not v then
							pcall(TeleportService.SetTeleportGui, TeleportService, nil)
						end

						local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
						local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")
						local result2

						if screen and screen:IsA("ModuleScript") then
							local success2
							success2, result2 = pcall(require, screen)

							if not success2 then
								result2 = nil
							end
						end

						if not (result2 and pcall(result2.open, v3)) then
							v3:Destroy()
						end
					end)
				end
			end)
		else
			warn("[TeleportCover] no " .. TeleportCover.REMOTE .. " remote: " .. tostring(result))
		end
	end)
	LocalPlayer.OnTeleport:Connect(function(p)
		if not v then
			return
		end

		v2 = p

		if p == Enum.TeleportState.Failed then
			warn("[TeleportCover] the teleport failed")
			open() -- inferred equivalent call
		end
	end)
end

return TeleportCover