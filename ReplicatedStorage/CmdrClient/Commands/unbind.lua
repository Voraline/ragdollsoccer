return {
	Name = "unbind",
	Description = "Unbinds an input previously bound with Bind.",
	Group = "DefaultUtil",
	Args = {
		{
			Type = "userInput @ player",
			Name = "Input/Key",
			Description = "The key or input type you'd like to unbind."
		}
	},
	ClientRun = function(object, p): string
		local store = object:GetStore("CMDR_Binds")

		if not store[p] then
			return "That input wasn't bound."
		end

		if typeof(store[p]) == "RBXScriptConnection" then
			store[p]:Disconnect()
		end

		store[p] = nil
		return "Unbound command from input."
	end
}