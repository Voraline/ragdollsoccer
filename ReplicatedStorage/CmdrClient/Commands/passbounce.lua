return {
	Name = "passbounce",
	Description = "Plays you a bouncing ball that comes up at knee to thigh height, to volley.",
	Group = "Game",
	Args = {
		{
			Type = "number",
			Name = "distance",
			Description = "How far away it is played from, in studs (105 to 125 if left out)",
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