local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BodyLook = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("BodyLook")))

local function settle() -- 2 equivalent calls inferred from this helper
	local v = ReplicatedStorage:GetAttribute(BodyLook.OLD_ATTR) == true
	local v2 = ReplicatedStorage:GetAttribute(BodyLook.KIT_ATTR) ~= false
	BodyLook.settle(v2, v)
end

return {
	OnStart = function()
		BodyLook.start()

		if ReplicatedStorage:GetAttribute(BodyLook.OLD_ATTR) == nil then
			local connection = nil
			connection = ReplicatedStorage:GetAttributeChangedSignal(BodyLook.OLD_ATTR):Connect(function()
				if ReplicatedStorage:GetAttribute(BodyLook.OLD_ATTR) == nil then
					return
				end

				if connection then
					connection:Disconnect()
					connection = nil
				end

				settle() -- inferred equivalent call
			end)
		else
			settle() -- inferred equivalent call
		end
	end
}