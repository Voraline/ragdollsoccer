return {
	Name = "reset",
	Description = "Puts the ball back on the centre spot with you standing just behind it.",
	Group = "Game",
	Args = {},
	Data = function()
		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			return currentCamera.CFrame.LookVector
		end

		return nil
	end
}