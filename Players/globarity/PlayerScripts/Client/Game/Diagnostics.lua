local LogService = game:GetService("LogService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))

local Diagnostics = {}
Diagnostics.REMOTE = "ClientDiag"
local v = {
	{ 1, "^NEOX:%d+: ", false },
	{ 2, "getgenv cannot be called from this context", true },
	{ 3, "to 'hookmetamethod'", true },
	{ 4, "to 'hookfunction'", true },
	{ 5, "to 'getrawmetatable'", true },
	{ 6, "to 'getnamecallmethod'", true },
	{ 7, "to 'newcclosure'", true },
	{ 8, "to 'checkcaller'", true },
	{ 9, "Cannot require a RobloxScript module from a non RobloxScript context", true },
	{ 10, "^Panda: ", false },
	{ 10, "^%[Panda%] ", false },
	{ 11, "^%[string \"", false }
}

function Diagnostics.OnStart()
	local remoteEvent = Net:RemoteEvent(Diagnostics.REMOTE)

	local fireServer = remoteEvent.FireServer
	local find = string.find
	local messageError = Enum.MessageType.MessageError
	local v2 = {}
	local v3 = 0

	for _, v4 in v do
		if v2[v4[1]] then
			continue
		end

		v2[v4[1]] = false
		v3 += 1
	end

	local messageOutConnection = nil
	local function check(message, messageType)
		if messageType ~= messageError or type(message) ~= "string" then
			return
		end

		for _, v4 in v do
			local v5 = v4[1]

			if not (v2[v5] == false and find(message, v4[2], 1, v4[3])) then
				continue
			end

			v2[v5] = true
			v3 -= 1
			pcall(fireServer, remoteEvent, v5)

			if not (v3 <= 0 and messageOutConnection) then
				continue
			end

			local v6 = messageOutConnection
			messageOutConnection = nil
			pcall(v6.Disconnect, v6)
		end
	end
	messageOutConnection = LogService.MessageOut:Connect(check)

	local success, result = pcall(function()
		return LogService:GetLogHistory()
	end)

	if success and type(result) == "table" then
		for _, v4 in result do
			check(v4.message, v4.messageType)
		end
	end
end

return Diagnostics