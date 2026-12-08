local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))

local v2 = nil
local flag = false
local v = {
	load = function()
		local success, result = pcall(function()
			return Net:Invoke("SettingsLoad")
		end)

		if not success then
			return nil, (tostring(result))
		end

		if type(result) == "table" then
			return result, nil
		end

		if result == false then
			return false, nil
		end

		return nil, "the server doesn't have the player's data yet"
	end,
	save = function(p)
		v2 = p

		if flag then
			return
		end

		flag = true
		task.delay(1.5, function()
			flag = false
			local v = v2
			v2 = nil

			if v ~= nil then
				local success, result = pcall(function()
					Net:RemoteEvent("SettingsSave"):FireServer(v)
				end)

				if not success then
					warn("[Settings] couldn't save settings:", result)
				end
			end
		end)
	end
}

return table.freeze(v)