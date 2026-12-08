local RunService = game:GetService("RunService")
local Net = {}

function Net:RemoteEvent(name: string)
	name = "RE/" .. name

	if RunService:IsServer() then
		local v = script:FindFirstChild(name)

		if not v then
			v = Instance.new("RemoteEvent")
			v.Name = name
			v.Parent = script
		end

		return v
	else
		local child = script:WaitForChild(name, 10)

		if not child then
			error("Failed to find RemoteEvent: " .. name, 2)
		end

		return child
	end
end

function Net:UnreliableRemoteEvent(name: string)
	name = "URE/" .. name

	if RunService:IsServer() then
		local v = script:FindFirstChild(name)

		if not v then
			v = Instance.new("UnreliableRemoteEvent")
			v.Name = name
			v.Parent = script
		end

		return v
	else
		local child = script:WaitForChild(name, 10)

		if not child then
			error("Failed to find UnreliableRemoteEvent: " .. name, 2)
		end

		return child
	end
end

function Net:Connect(p: string, callback)
	if RunService:IsServer() then
		return self:RemoteEvent(p).OnServerEvent:Connect(callback)
	end

	return self:RemoteEvent(p).OnClientEvent:Connect(callback)
end

function Net:ConnectUnreliable(p: string, callback)
	if RunService:IsServer() then
		return self:UnreliableRemoteEvent(p).OnServerEvent:Connect(callback)
	end

	return self:UnreliableRemoteEvent(p).OnClientEvent:Connect(callback)
end

function Net:RemoteFunction(name: string)
	name = "RF/" .. name

	if RunService:IsServer() then
		local v = script:FindFirstChild(name)

		if not v then
			v = Instance.new("RemoteFunction")
			v.Name = name
			v.Parent = script
		end

		return v
	else
		local child = script:WaitForChild(name, 10)

		if not child then
			error("Failed to find RemoteFunction: " .. name, 2)
		end

		return child
	end
end

function Net:Handle(p: string, onServerInvoke)
	local remoteFunction = self:RemoteFunction(p)
	remoteFunction.OnServerInvoke = onServerInvoke
end

function Net:Invoke(p: string, ...)
	return self:RemoteFunction(p):InvokeServer(...)
end

function Net.Clean(_)
	script:ClearAllChildren()
end

return Net