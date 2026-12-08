local Players = game:GetService("Players")

local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))

return {
	OnStart = function()
		local gameUI = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")

		local v = Window.new(gameUI:WaitForChild("SampleFrame"), { startOpen = false })
		Button.bind(gameUI:WaitForChild("SampleButton"), {
			onActivated = function()
				v:toggle()
			end
		})
	end
}