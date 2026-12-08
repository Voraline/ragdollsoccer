local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KitNumber = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("KitNumber")))

return {
	OnStart = function()
		KitNumber.start()
	end
}