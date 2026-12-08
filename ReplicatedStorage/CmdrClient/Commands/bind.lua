local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local v = false

local function runBindHelper(cmdr)
	Players.PlayerRemoving:Connect(function(player)
		local store = cmdr.Registry:GetStore("CMDR_Binds")

		if store[player] then
			store[player] = nil
		end
	end)

	TextChatService.MessageReceived:Connect(function(p)
		local userId = p.TextSource and p.TextSource.UserId
		local playerByUserId = userId and Players:GetPlayerByUserId(userId)

		if not playerByUserId then
			return
		end

		local store = cmdr.Registry:GetStore("CMDR_Binds")

		if store[playerByUserId] then
			store[playerByUserId](p)
		end
	end)

	v = true
end

return {
	Name = "bind",
	Description = "Binds a command string to a key or mouse input.",
	Group = "DefaultUtil",
	Args = {
		{
			Type = "userInput @ player",
			Name = "Input",
			Description = "The key or input type you'd like to bind the command to."
		},
		{
			Type = "command",
			Name = "Command",
			Description = "The command you want to run on this input."
		},
		{
			Type = "string",
			Name = "Arguments",
			Description = "The arguments for the command.",
			Default = ""
		}
	},
	ClientRun = function(object, p, p2: string, p3: string): string
		if not v then
			runBindHelper(object.Cmdr)
		end

		local store = object:GetStore("CMDR_Binds")

		if store[p] then
			if typeof(store[p]) == "RBXScriptConnection" then
				store[p]:Disconnect()
			end

			store[p] = nil
		end

		local formatted = `{p2} {p3}`

		local name = object:GetArgument(1).Type.Name

		if name == "userInput" then
			store[p] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if gameProcessed then
					return
				end

				if input.UserInputType == p or input.KeyCode == p then
					object:Reply(object.Dispatcher:EvaluateAndRun(object.Cmdr.Util.RunEmbeddedCommands(
						object.Dispatcher,
						formatted
					)))
				end
			end)
		elseif name == "player" then
			store[p] = function(p4)
				local v2 = { p4.Text }
				local v3 = object.Cmdr.Util.RunEmbeddedCommands(
					object.Dispatcher,
					object.Cmdr.Util.SubstituteArgs(formatted, v2)
				)

				local evaluateAndRun = object.Dispatcher:EvaluateAndRun(v3)
				object:Reply(`{p.Name} $ {v3} : {evaluateAndRun}`, Color3.fromRGB(244, 92, 66))
			end
		end

		return "Bound command to input."
	end
}