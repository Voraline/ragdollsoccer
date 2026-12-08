return {
	Name = "pass",
	Description = "Plays you a high, bouncing or ground ball, picked at random.",
	Group = "Game",
	Args = {
		{
			Type = "number",
			Name = "distance",
			Description = "How far away it is played from, in studs (the kind's usual distance if left out)",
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