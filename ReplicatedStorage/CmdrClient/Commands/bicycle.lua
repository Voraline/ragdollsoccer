return {
	Name = "bicycle",
	Description = "Stands you back to goal in the box and plays you a ball that drops over you, for a bicycle kick.",
	Group = "Game",
	Args = {
		{
			Type = "number",
			Name = "height",
			Description = "How high the ball's centre is above the grass as it gets to you, in studs (9 to 10 if left out)",
			Optional = true
		}
	},
	Data = function()
		local currentCamera = workspace.CurrentCamera
		local Players = game:GetService("Players")
		local character = Players.LocalPlayer.Character
		local characterRoot = character and character:FindFirstChild("Root")
		local look

		if currentCamera then
			look = currentCamera.CFrame.LookVector
		end

		local pos

		if characterRoot and characterRoot:IsA("BasePart") then
			pos = characterRoot.Position
		end

		return { look = look, pos = pos, at = workspace:GetServerTimeNow() }
	end
}