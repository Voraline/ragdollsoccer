local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Signal = require(Shared:WaitForChild("Signal"))
local Emotes = require((Shared:WaitForChild("Game"):WaitForChild("Emotes")))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local Playback = require((script:WaitForChild("Playback")))
local Wheel = require((script:WaitForChild("Wheel")))
local LockerPage = require((script:WaitForChild("LockerPage")))

return {
	OnStart = function()
		local v = {
			wheel = table.create(Emotes.SLOTS, ""),
			changed = Signal.new(),
			save = function() end
		}

		local count = 0
		local v2 = false
		function v.save()
			v.changed:Fire()

			if not v2 then
				return
			end

			count += 1
			local v3 = count
			task.delay(0.35, function()
				if v3 == count then
					Net:RemoteEvent(Emotes.SAVE):FireServer(v.wheel)
				end
			end)
		end
		task.spawn(function()
			local success, result = pcall(function()
				return Net:Invoke(Emotes.LOAD)
			end)

			if success and type(result) == "table" then
				v.wheel = Emotes.clean(result)
				v2 = true
				v.changed:Fire()
			end
		end)

		Playback.start(MannequinClient)

		local shop = script.Parent:FindFirstChild("Shop")

		if shop and shop:IsA("ModuleScript") then
			local module = require(shop)
			local v3 = nil
			module.changed:Connect(function()
				local set = {}

				for _, v4 in Emotes.LIST do
					if module.owns("Emote", v4) then
						set[v4] = true
					end
				end

				if v3 and v2 then
					for k in set do
						if v3[k] or table.find(v.wheel, k) then
							continue
						end

						local index = table.find(v.wheel, "")

						if not index then
							continue
						end

						v.wheel[index] = k
						v.save()
					end
				end

				v3 = set
			end)
		end

		task.spawn(Wheel.start, v)
		task.spawn(LockerPage.start, v)
	end
}