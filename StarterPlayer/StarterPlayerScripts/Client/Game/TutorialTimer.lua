local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TutorialTimer = {}

local v = {}
local set = {}
local v2 = false
local fn
local total = 0
local longest = 0

function TutorialTimer.mark(p: string, detail: string?)
	if v2 or set[p] then
		return
	end

	set[p] = true
	local v3 = { key = p, clock = os.clock(), detail = detail }

	if p == "Shown" or p == "GiveUp" then
		v2 = true
	end

	if p == "Shown" then
		v3.extra = { frozen = total, longest = longest }
	end

	local v4 = fn

	if v4 then
		v4(v3)
	else
		table.insert(v, v3)
	end
end

TutorialTimer.mark("Boot")
local lastTime = os.clock()
local heartbeatConnection = nil
heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
	if dt > 0.1 then
		total += dt
	end

	if longest < dt then
		longest = dt
	end

	if v2 or os.clock() - lastTime > 120 then
		local connection = heartbeatConnection
		heartbeatConnection = nil

		if connection then
			connection:Disconnect()
		end
	end
end)

if game:IsLoaded() then
	TutorialTimer.mark("GameLoaded")
else
	game.Loaded:Once(function()
		TutorialTimer.mark("GameLoaded")
	end)
end

local function offset()
	local success, result = pcall(function()
		return workspace:GetServerTimeNow()
	end)

	if success and type(result) == "number" then
		return result - os.clock()
	end

	return nil
end

task.spawn(function()
	local success, result = pcall(function()
		local Shared = ReplicatedStorage:WaitForChild("Shared")
		local Net = require(Shared:WaitForChild("Net"))
		local TutorialTimer2 = require((Shared:WaitForChild("Game"):WaitForChild("TutorialTimer")))
		local localPlayer = Players.LocalPlayer
		local function allowed() -- 1 equivalent call inferred from this helper
			return ReplicatedStorage:GetAttribute(TutorialTimer2.ATTR_ON) == true
				and TutorialTimer2.sampled(
					localPlayer.UserId,
					ReplicatedStorage:GetAttribute(TutorialTimer2.ATTR_SHARE)
				)
		end

		while not allowed() do -- inferred equivalent call
			ReplicatedStorage.AttributeChanged:Wait()
		end

		local v3 = nil

		for _ = 1, 12 do
			local success, result = pcall(Net.RemoteEvent, Net, TutorialTimer2.REMOTE)

			if success then
				v3 = result
				break
			end
		end

		if not v3 then
			return
		end

		for _, v4 in v do
			local key = v4.key
			local clock = v4.clock
			local detail = v4.detail
			local success, result = pcall(function()
				return workspace:GetServerTimeNow()
			end)
			local v5

			if success and type(result) == "number" then
				v5 = result - os.clock()
			end

			v3:FireServer(key, clock, detail, v5, v4.extra)
		end

		table.clear(v)
		fn = function(data)
			local key = data.key
			local clock = data.clock
			local detail = data.detail
			local success, result = pcall(function()
				return workspace:GetServerTimeNow()
			end)
			local v4

			if success and type(result) == "number" then
				v4 = result - os.clock()
			end

			v3:FireServer(key, clock, detail, v4, data.extra)
		end
	end)

	if not success then
		warn("[TutorialTimer] " .. tostring(result))
	end
end)

return TutorialTimer