local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Trove = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Trove"))
require(script.Parent.Streamable)

return {
	Compound = function(items, callback)
		local maid = Trove.new()
		local v = Trove.new()
		local flag = false
		local function Check() -- 1 equivalent call inferred from this helper
			if flag then
				return
			end

			for _, item in pairs(items) do
				if not item.Instance then
					return
				end
			end

			flag = true
			callback(items, v)
		end
		local function Cleanup()
			if not flag then
				return
			end

			flag = false
			v:Clean()
		end

		for _, item in pairs(items) do
			maid:Add(item:Observe(function(_, object)
				Check() -- inferred equivalent call
				object:Add(Cleanup)
			end))
		end

		maid:Add(Cleanup)
		return maid
	end
}