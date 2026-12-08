local TweenService = game:GetService("TweenService")

return table.freeze({
	Play = function(self, value, goal)
		if typeof(value) == "number" then
			value = TweenInfo.new(value)
		end

		local tween = TweenService:Create(self, value, goal)
		tween:Play()
		return tween
	end
})