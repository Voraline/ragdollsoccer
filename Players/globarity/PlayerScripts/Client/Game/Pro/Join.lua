local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local ProMode = require((Shared:WaitForChild("Game"):WaitForChild("ProMode")))
local Game = script:FindFirstAncestor("Game")
local Alert = require((Game:WaitForChild("UI"):WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local Join = {
	REMOTE = "ProJoin",
	PRIVATE_REMOTE = "PrivatePro",
	WAIT = 20,
	LINE = "Taking you to a Pro server...",
	PRIVATE_LINE = "Opening your private server...",
	FOR_ATTR = "For",
	FOR = "Pro",
	MIN_SHUT = 1.5,
	ANSWER_WAIT = 20,
	TELEPORT_WAIT = 60,
	FAILED = "Couldn't reach a Pro server. Try again in a moment.",
	SLOW = "The Pro server is taking too long to start. Try again in a moment."
}

local remoteEvents = {}
local v = false
local v2 = 0
local v3 = nil
local flag = false
local lastTime = 0
local v4 = nil

local function screenModule()
	local practiceLoading = ReplicatedFirst:FindFirstChild("PracticeLoading")
	local screen = practiceLoading and practiceLoading:FindFirstChild("Screen")

	if not (screen and screen:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, screen)
	return if success then result else nil
end

local function backOut(p: string?) -- 3 equivalent calls inferred from this helper
	local v5 = v3
	v3 = nil

	if v5 then
		flag = true
		task.spawn(function()
			local v6 = Join.MIN_SHUT - (os.clock() - lastTime)

			if v6 > 0 then
				task.wait(v6)
			end

			pcall(TeleportService.SetTeleportGui, TeleportService, nil)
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

			if not (result and pcall(result.open, v5)) then
				v5:Destroy()
			end

			flag = false
			v2 = 0

			if p then
				Alert.show(p)
			end
		end)
	else
		v2 = 0

		if p then
			Alert.show(p)
		end
	end
end

local function getRemote(p: string)
	local v5 = remoteEvents[p]

	if v5 then
		return v5
	end

	local remoteEvent = Net:RemoteEvent(p)
	remoteEvent.OnClientEvent:Connect(function(p2, value)
		if flag then
			return
		end

		if p2 == "error" and type(value) == "string" then
			backOut(value) -- inferred equivalent call
		elseif p2 == "buy" and p == Join.PRIVATE_REMOTE then
			local v6 = v3
			v3 = nil

			if not v6 then
				v2 = 0

				return
			end

			flag = true
			local v7 = nil
			task.spawn(function()
				local v8 = Join.MIN_SHUT - (os.clock() - lastTime)

				if v8 > 0 then
					task.wait(v8)
				end

				pcall(TeleportService.SetTeleportGui, TeleportService, nil)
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

				if not (result and pcall(result.open, v6)) then
					v6:Destroy()
				end

				flag = false
				v2 = 0

				if v7 then
					Alert.show(v7)
				end
			end)
		end
	end)
	remoteEvents[p] = remoteEvent

	if not v then
		v = true

		LocalPlayer.OnTeleport:Connect(function(p2)
			if not v3 then
				return
			end

			v4 = p2

			if p2 == Enum.TeleportState.Failed then
				warn("[Pro] teleport to a Pro server failed")
				backOut(Join.FAILED) -- inferred equivalent call
			end
		end)
		TeleportService.TeleportInitFailed:Connect(function(p2, p3, p4: string)
			if p2 == LocalPlayer and v3 then
				warn("[Pro] teleport to a Pro server failed: " .. tostring(p3) .. " " .. tostring(p4))
				backOut(Join.FAILED) -- inferred equivalent call
			end
		end)
	end

	return remoteEvent
end

local function shut()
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

	if not result then
		return nil
	end

	local character = LocalPlayer.Character
	local build = result.build

	if not (character and character:FindFirstChild("Head")) then
		character = nil
	end

	local success, result2 = pcall(build, character)

	if not success or typeof(result2) ~= "Instance" or not result2:IsA("ScreenGui") then
		warn("[Pro] no loading screen: " .. tostring(result2))
		return nil
	end

	result2:SetAttribute(Join.FOR_ATTR, Join.FOR)
	result2.Parent = LocalPlayer:WaitForChild("PlayerGui")
	v3 = result2
	lastTime = os.clock()
	v4 = nil
	pcall(result.close, result2)
	pcall(TeleportService.SetTeleportGui, TeleportService, result2)
	return result2
end

local function travel(p: string, p2: string, ...)
	if v3 or flag or os.clock() < v2 or not LocalPlayer.Parent then
		return
	end

	v2 = os.clock() + Join.WAIT
	local remote = getRemote(p)
	local v5 = shut()

	if v5 then
		v2 = 1e999
		remote:FireServer(...)

		task.spawn(function()
			local lastTime2 = os.clock()

			while v3 == v5 do
				local v6

				if v4 == nil then
					v6 = false
				else
					v6 = v4 ~= Enum.TeleportState.Failed
				end

				local v7 = os.clock() - lastTime2
				local v8

				if v6 then
					v8 = Join.TELEPORT_WAIT
				else
					v8 = Join.ANSWER_WAIT
				end

				if v8 < v7 then
					warn("[Pro] gave up on the teleport to a Pro server (" .. tostring(v4) .. ")")
					local v9 = if v6 then Join.SLOW else Join.FAILED
					local v10 = v3
					v3 = nil

					if v10 then
						flag = true
						local v11 = v9
						task.spawn(function()
							local v12 = Join.MIN_SHUT - (os.clock() - lastTime)

							if v12 > 0 then
								task.wait(v12)
							end

							pcall(TeleportService.SetTeleportGui, TeleportService, nil)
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

							if not (result and pcall(result.open, v10)) then
								v10:Destroy()
							end

							flag = false
							v2 = 0

							if v11 then
								Alert.show(v11)
							end
						end)
					else
						v2 = 0

						if v9 then
							Alert.show(v9)
							break
						end
					end

					break
				end

				task.wait(0.5)
			end
		end)
	else
		Alert.show(p2, 4)
		remote:FireServer(...)
	end
end

function Join.enter()
	if ProMode.isPro() then
		local lobby = Game:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.openPicker) == "function" then
			result.openPicker()
		end
	elseif ProMode.OPEN == false then
		Alert.show("UNDER CONSTRUCTION", 3)
	else
		travel(Join.REMOTE, Join.LINE)
	end
end

function Join.enterPrivate(flag2: boolean?)
	if ProMode.OPEN == false then
		Alert.show("UNDER CONSTRUCTION", 3)
	else
		travel(Join.PRIVATE_REMOTE, Join.PRIVATE_LINE, "create", flag2 == true)
	end
end

function Join.busy()
	return v3 ~= nil or (flag or os.clock() < v2)
end

return Join