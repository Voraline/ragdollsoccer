local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local isStudio = RunService:IsStudio()
local isServer = RunService:IsServer()
local nameSet = {}

local bindableEvent = nil
local remoteEvents

if isServer == true then
	remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")

	if remoteEvents == nil then
		remoteEvents = Instance.new("Folder")
		remoteEvents.Name = "RemoteEvents"
		remoteEvents.Parent = ReplicatedStorage
	elseif isStudio == true then
		warn(`[{script.Name}]: ReplicatedStorage "RemoteEvents" container was already defined`)
	end
else
	remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")

	if remoteEvents == nil then
		bindableEvent = Instance.new("BindableEvent")

		task.spawn(function()
			while task.wait() do
				remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")

				if remoteEvents ~= nil then
					bindableEvent:Fire()
					break
				end
			end
		end)
	end
end

local class = {}
class.__index = class

function class.New(fn)
	return (setmetatable({ fn = fn, is_disconnected = false, real_connection = nil }, class))
end

function class:Disconnect()
	self.is_disconnected = true

	if self.real_connection ~= nil then
		self.real_connection:Disconnect()
	end
end

local Remote = {}
Remote.__index = Remote

function Remote.New(name: string, flag: boolean?)
	if type(name) ~= "string" then
		error(`[{script.Name}]: name must be a string`)
	end

	if isServer == true then
		if nameSet[name] ~= nil then
			error(`[{script.Name}]: RemoteEvent {name} was already defined`)
		end

		nameSet[name] = true

		local instance = Instance.new(flag == true and "UnreliableRemoteEvent" or "RemoteEvent")
		instance.Name = name
		instance.Parent = remoteEvents

		return instance
	else
		local remoteEvent = remoteEvents and remoteEvents:FindFirstChild(name)

		if remoteEvent ~= nil then
			return remoteEvent
		end

		local v = {}

		local object = setmetatable({
			OnClientEvent = {
				Connect = function(self, onOnClientEvent)
					if remoteEvent ~= nil then
						return remoteEvent.OnClientEvent:Connect(onOnClientEvent)
					end

					local v2 = class.New(onOnClientEvent)
					table.insert(v, v2)
					return v2
				end
			},
			OnServerEvent = {
				Connect = function()
					error(`[{script.Name}]: Can't connect to "OnServerEvent" client-side`)
				end
			},
			RemoteEvent = nil
		}, Remote)

		local function on_container_ready()
			local lastTime = os.clock()

			while true do
				remoteEvent = remoteEvents:FindFirstChild(name)

				if remoteEvent ~= nil then
					break
				end

				if lastTime ~= nil and os.clock() - lastTime > 20 then
					warn(`[{script.Name}]: RemoteEvent "{name}" hasn't been defined server-side`)
					lastTime = nil
				end

				task.wait()
			end

			for _, v2 in ipairs(v) do
				if v2.is_disconnected == false then
					v2.real_connection = remoteEvent.OnClientEvent:Connect(v2.fn)
				end
			end

			object.RemoteEvent = remoteEvent
			v = nil
		end

		if remoteEvents == nil then
			local eventConnection = nil
			eventConnection = bindableEvent.Event:Connect(function()
				eventConnection:Disconnect()
				on_container_ready()
			end)
		else
			task.spawn(on_container_ready)
		end

		return object
	end
end

function Remote:FireServer(...)
	if self.RemoteEvent ~= nil then
		self.RemoteEvent:FireServer(...)
	end
end

function Remote.FireClient(_)
	error(`[{script.Name}]: Can't use "FireClient" client-side`)
end

function Remote.FireAllClients(_)
	error(`[{script.Name}]: Can't use "FireAllClients" client-side`)
end

return Remote