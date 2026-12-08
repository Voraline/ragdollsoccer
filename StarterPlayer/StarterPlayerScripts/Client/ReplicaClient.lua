local ReplicatedStorage = game:GetService("ReplicatedStorage")
local replicaShared = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ReplicaShared")
local Remote = require(replicaShared.Remote)
local Signal = require(replicaShared.Signal)
local Maid = require(replicaShared.Maid)

local v = {}

local CollectionService = game:GetService("CollectionService")
game:GetService("ReplicatedStorage")
game:GetService("Players")

local v2 = false

local tokenReplicas = {}
local replicas = {}
local bindReplicas = {}
local bindInstances = {}

local v3 = {}

local v4 = Remote.New("ReplicaRequestData")

local v5 = Remote.New("ReplicaSet")
local v6 = Remote.New("ReplicaSetValues")
local v7 = Remote.New("ReplicaTableInsert")
local v8 = Remote.New("ReplicaTableRemove")
local v9 = Remote.New("ReplicaWrite")
local v10 = Remote.New("ReplicaSignal")
local v11 = Remote.New("ReplicaParent")
local v12 = Remote.New("ReplicaCreate")
local v13 = Remote.New("ReplicaBind")
local v14 = Remote.New("ReplicaDestroy")
local v15 = Remote.New("ReplicaSignalUnreliable", true)

local v16 = {}
local v17 = false

local function LoadWriteLib(moduleScript)
	local v18 = v16[moduleScript]

	if v18 ~= nil then
		return v18
	end

	local module = require(moduleScript)

	local v19 = {}

	for k, v20 in pairs(module) do
		table.insert(v19, { k, v20 })
	end

	table.sort(v19, function(a, b): boolean
		return a[1] < b[1]
	end)

	local result = {}

	for i, v20 in ipairs(v19) do
		local v21 = { Name = v20[1], Id = i, fn = v20[2] }
		result[v20[1]] = v21
		result[i] = v21
	end

	v16[moduleScript] = result

	return result
end

local v18 = nil

local function AcquireRunnerThreadAndCallEventHandler(callback, ...)
	local v19 = v18
	v18 = nil
	callback(...)

	v18 = v19
end

local function RunEventHandlerInFreeThread(...)
	AcquireRunnerThreadAndCallEventHandler(...)

	while true do
		AcquireRunnerThreadAndCallEventHandler(coroutine.yield())
	end
end

local ReplicaClient = { IsReady = false, OnLocalReady = Signal.New() }

ReplicaClient.__index = ReplicaClient

local function ReplicaNew(id: number, self_creation)
	local write_lib

	if self_creation[5] ~= nil then
		write_lib = LoadWriteLib(self_creation[5])
	end

	local item = self_creation[1]
	local parent = bindReplicas[self_creation[4]] or replicas[self_creation[4]]

	local self = setmetatable({
		Tags = self_creation[2],
		Data = self_creation[3],
		Id = id,
		Token = item,
		Parent = parent,
		Children = {},
		BoundInstance = nil,
		OnClientEvent = Signal.New(),
		Maid = Maid.New(v),
		self_creation = self_creation,
		write_lib = write_lib,
		set_listeners = {},
		write_listeners = {},
		changed_listeners = Signal.New()
	}, ReplicaClient)

	if parent ~= nil then
		parent.Children[self] = true
	end

	return self
end

function ReplicaClient.RequestData()
	if v2 == true then
		return
	end

	v2 = true

	task.spawn(function()
		v4:FireServer()

		while task.wait(2) and ReplicaClient.IsReady ~= true do
			v4:FireServer()
		end
	end)
end

function ReplicaClient.OnNew(value: string, callback)
	if type(value) ~= "string" then
		error(`[{script.Name}]: "token" must be a string`)
	end

	local v19 = v3[value]

	if v19 == nil then
		v19 = Signal.New()
		v3[value] = v19
	end

	local v20 = tokenReplicas[value]

	local connection = v19:Connect(callback)

	if v20 == nil then
		return connection
	end

	local set = {}

	for k in pairs(v20) do
		set[k] = true
	end

	task.defer(function()
		for k in pairs(set) do
			if connection.IsConnected ~= true then
				break
			end

			if not v18 then
				v18 = coroutine.create(RunEventHandlerInFreeThread)
			end

			task.spawn(v18, callback, k)
		end
	end)

	return connection
end

function ReplicaClient.FromId(p: number)
	return replicas[p]
end

function ReplicaClient.Test()
	return {
		TokenReplicas = tokenReplicas,
		Replicas = replicas,
		BindReplicas = bindReplicas,
		BindInstances = bindInstances
	}
end

function ReplicaClient.OnSet(p, list, callback)
	local joined = table.concat(list, ".")
	local v19 = p.set_listeners[joined]

	if v19 == nil then
		v19 = Signal.New()
		p.set_listeners[joined] = v19
	end

	return v19:Connect(callback)
end

function ReplicaClient.OnWrite(p, p2: string, callback)
	local v19 = p.write_listeners[p2]

	if v19 == nil then
		v19 = Signal.New()
		p.write_listeners[p2] = v19
	end

	return v19:Connect(callback)
end

function ReplicaClient.OnChange(p, onChanged_listeners)
	return p.changed_listeners:Connect(onChanged_listeners)
end

function ReplicaClient.GetChild(p, value: string)
	if type(value) ~= "string" then
		error(`[{script.Name}]: "token" must be a string`)
	end

	for k in pairs(p.Children) do
		if k.Token == value then
			return k
		end
	end

	return nil
end

function ReplicaClient:FireServer(...)
	v10:FireServer(self.Id, ...)
end

function ReplicaClient.UFireServer(p, ...)
	v15:FireServer(p.Id, ...)
end

function ReplicaClient:Identify()
	local v19 = ""
	local v20 = true

	for k, tag in pairs(self.Tags) do
		v19 ..= `{v20 == true and "" or ";"}{tostring(k)}={tostring(tag)}`
		v20 = false
	end

	return `[Id:{self.Id};Token:{self.Token};Tags:[{v19}]]`
end

function ReplicaClient:IsActive()
	return self.Maid:IsActive()
end

function ReplicaClient.Set(data, list, p)
	if v17 ~= true then
		error(`[{script.Name}]: "Set()" can't be called outside of WriteLibs client-side`)
	end

	local v19 = data.Data

	for i = 1, #list - 1 do
		v19 = v19[list[i]]
	end

	local item = list[#list]
	local v20 = v19[item]
	v19[item] = p

	if next(data.set_listeners) ~= nil then
		local set_listener = data.set_listeners[table.concat(list, ".")]

		if set_listener ~= nil then
			set_listener:Fire(p, v20)
		end
	end

	data.changed_listeners:Fire("Set", list, p, v20)
end

function ReplicaClient.SetValues(p, list, items)
	if v17 ~= true then
		error(`[{script.Name}]: "SetValues()" can't be called outside of WriteLibs client-side`)
	end

	local v19 = p.Data

	for _, item in ipairs(list) do
		v19 = v19[item]
	end

	for k, item in pairs(items) do
		v19[k] = item
	end

	p.changed_listeners:Fire("SetValues", list, items)
end

function ReplicaClient.TableInsert(p, list, p2, p3: number?)
	if v17 ~= true then
		error(`[{script.Name}]: "TableInsert()" can't be called outside of WriteLibs client-side`)
	end

	local v19 = p.Data

	for _, item in ipairs(list) do
		v19 = v19[item]
	end

	if p3 == nil then
		table.insert(v19, p2)
		p3 = #v19
	else
		table.insert(v19, p3, p2)
	end

	p.changed_listeners:Fire("TableInsert", list, p2, p3)

	return p3
end

function ReplicaClient.TableRemove(p, list, p2: number)
	if v17 ~= true then
		error(`[{script.Name}]: "TableRemove()" can't be called outside of WriteLibs client-side`)
	end

	local v19 = p.Data

	for _, item in ipairs(list) do
		v19 = v19[item]
	end

	local v20 = table.remove(v19, p2)

	p.changed_listeners:Fire("TableRemove", list, v20, p2)

	return v20
end

function ReplicaClient.Write(p, p2: string, ...)
	if v17 ~= true then
		error(`[{script.Name}]: "Write()" can't be called outside of WriteLibs client-side`)
	end

	local v19 = p.write_lib[p2]
	local v20 = table.pack(v19.fn(p, ...))

	local write_listener = p.write_listeners[p2]

	if write_listener ~= nil then
		write_listener:Fire(...)
	end

	return table.unpack(v20)
end

local function DestroyReplica(state, p)
	for k in pairs(state.Children) do
		DestroyReplica(k, true)
	end

	if p ~= true and state.Parent ~= nil then
		state.Parent.Children[state] = nil
	end

	local id = state.Id

	local v19 = tokenReplicas[state.Token]

	if v19 ~= nil then
		v19[state] = nil
	end

	if replicas[id] == state then
		replicas[id] = nil
	end

	if bindReplicas[id] == state then
		bindReplicas[id] = nil
	end

	state.Maid:Unlock(v)
	state.Maid:Cleanup()

	state.BoundInstance = nil
end

local function ReplicaToBindBuffer(data, p)
	local replica = ReplicaNew(data.Id, data.self_creation)
	bindReplicas[data.Id] = replica

	for k in pairs(data.Children) do
		ReplicaToBindBuffer(k, true)
	end

	if p ~= true then
		DestroyReplica(data)
	end

	return replica
end

local function ReplicaFromBindBuffer(data, list)
	local v19

	if list == nil then
		list = {}
		v19 = true
	else
		v19 = false
	end

	bindReplicas[data.Id] = nil

	local token = data.Token
	local v20 = tokenReplicas[token]

	if v20 == nil then
		v20 = {}
		tokenReplicas[token] = v20
	end

	v20[data] = true
	replicas[data.Id] = data

	table.insert(list, data)

	for k in pairs(data.Children) do
		ReplicaFromBindBuffer(k, list)
	end

	if v19 == true then
		for _, item in ipairs(list) do
			local v21 = v3[item.Token]

			if v21 ~= nil then
				v21:Fire(item)
			end
		end
	end
end

local function CreationScan(p, callback, id)
	local v19 = p[id]

	if v19 ~= nil then
		table.sort(v19, function(a, b): boolean
			return a.Id < b.Id
		end)

		for _, v20 in ipairs(v19) do
			callback(v20.Id, v20.SelfCreation)
			CreationScan(p, callback, v20.Id)
		end
	end
end

local function BreadthCreationSort(list, p: number?, fn)
	local v19 = {}
	local v20 = {}
	local v21 = {}

	if type(list[1]) == "table" then
		for _, item in ipairs(list) do
			for k, selfCreation in pairs(item) do
				local v22 = { Id = tonumber(k), SelfCreation = selfCreation }
				local v23 = selfCreation[4]

				if v23 == 0 or v22.Id == p then
					table.insert(v19, v22)
				elseif item[tostring(v23)] == nil then
					table.insert(v21, v22)
				else
					local v24 = v20[v23]

					if v24 == nil then
						v24 = {}
						v20[v23] = v24
					end

					table.insert(v24, v22)
				end
			end
		end
	else
		for k, item in pairs(list) do
			local v22 = { Id = tonumber(k), SelfCreation = item }
			local v23 = item[4]

			if v23 == 0 or v22.Id == p then
				table.insert(v19, v22)
			elseif list[tostring(v23)] == nil then
				table.insert(v21, v22)
			else
				local v24 = v20[v23]

				if v24 == nil then
					v24 = {}
					v20[v23] = v24
				end

				table.insert(v24, v22)
			end
		end
	end

	table.sort(v19, function(a, b): boolean
		return a.Id < b.Id
	end)

	local v22 = {}

	for _, v23 in ipairs(v19) do
		fn(v23.Id, v23.SelfCreation)
		CreationScan(v20, fn, v23.Id)
	end

	if #v21 == 0 then
		return v22
	end

	local v23 = `[{script.Name}]: GROUP REPLICATION ERROR - Missing parents for:\n`

	for i = 1, math.min(#v21, 50) do
		local v24 = v21[i]
		local selfCreation = v24.SelfCreation
		local v25 = ""
		local v26 = true

		for k, v27 in pairs(selfCreation[2]) do
			v25 ..= `{v26 == true and "" or ";"}{tostring(k)}={tostring(v27)}`
			v26 = false
		end

		v23 ..= `[Id:{v24.Id};ParentId:{selfCreation[4]};Token:{selfCreation[1]};Tags:[{v25}]]\n`
	end

	if #v21 > 50 then
		v23 ..= `(hiding {50 - #v21} more)\n`
	end

	local v24 = v23 .. "Traceback:\n" .. debug.traceback()

	warn(v24)

	return v22
end

local function GetInternalReplica(p) -- 10 equivalent calls inferred from this helper
	local internalReplica = replicas[p] or bindReplicas[p]

	if internalReplica == nil then
		error(`[{script.Name}]: Received update for missing replica [Id:{p}]`)
	end

	return internalReplica
end

v4.OnClientEvent:Connect(function()
	if ReplicaClient.IsReady == true then
		return
	end

	ReplicaClient.IsReady = true
	print(`[{script.Name}]: Initial data received`)
	ReplicaClient.OnLocalReady:Fire()
end)

v5.OnClientEvent:Connect(function(p: number, p2, p3)
	local internalReplica = GetInternalReplica(p) -- inferred equivalent call
	v17 = true
	local success, result = pcall(internalReplica.Set, internalReplica, p2, p3)
	v17 = false

	if success ~= true then
		error(`[{script.Name}]: Error while updating replica:\n{internalReplica:Identify()}\n` .. result)
	end
end)

v6.OnClientEvent:Connect(function(p: number, p2, p3)
	local internalReplica = GetInternalReplica(p) -- inferred equivalent call
	v17 = true
	local success, result = pcall(internalReplica.SetValues, internalReplica, p2, p3)
	v17 = false

	if success ~= true then
		error(`[{script.Name}]: Error while updating replica:\n{internalReplica:Identify()}\n` .. result)
	end
end)

v7.OnClientEvent:Connect(function(p: number, p2, p3, p4: number?)
	local internalReplica = GetInternalReplica(p) -- inferred equivalent call
	v17 = true
	local success, result = pcall(internalReplica.TableInsert, internalReplica, p2, p3, p4)
	v17 = false

	if success ~= true then
		error(`[{script.Name}]: Error while updating replica:\n{internalReplica:Identify()}\n` .. result)
	end
end)

v8.OnClientEvent:Connect(function(p: number, p2, p3: number)
	local internalReplica = GetInternalReplica(p) -- inferred equivalent call
	v17 = true
	local success, result = pcall(internalReplica.TableRemove, internalReplica, p2, p3)
	v17 = false

	if success ~= true then
		error(`[{script.Name}]: Error while updating replica:\n{internalReplica:Identify()}\n` .. result)
	end
end)

v9.OnClientEvent:Connect(function(p: number, p2: number, ...)
	local internalReplica = GetInternalReplica(p) -- inferred equivalent call
	local name = internalReplica.write_lib[p2].Name
	v17 = true
	local success, result = pcall(internalReplica.Write, internalReplica, name, ...)
	v17 = false

	if success ~= true then
		error(`[{script.Name}]: Error while updating replica:\n{internalReplica:Identify()}\n` .. result)
	end
end)

local function RemoteSignalHandle(p: number, ...)
	GetInternalReplica(p).OnClientEvent:Fire(...) -- inferred equivalent call
end

v10.OnClientEvent:Connect(RemoteSignalHandle)
v15.OnClientEvent:Connect(RemoteSignalHandle)

v11.OnClientEvent:Connect(function(p: number, p2: number)
	local internalReplica = GetInternalReplica(p) -- inferred equivalent call
	local parent = internalReplica.Parent
	local parent2 = GetInternalReplica(p2) -- inferred equivalent call
	parent.Children[internalReplica] = nil
	parent2.Children[internalReplica] = true
	internalReplica.Parent = parent2
	internalReplica.self_creation[4] = p2

	if bindReplicas[parent.Id] ~= nil and replicas[p2] ~= nil then
		ReplicaFromBindBuffer(internalReplica)
	elseif replicas[parent.Id] ~= nil and bindReplicas[p2] ~= nil then
		ReplicaToBindBuffer(internalReplica)
	end
end)

v12.OnClientEvent:Connect(function(p, p2: number?)
	local v19 = {}

	BreadthCreationSort(p, p2, function(id: number, self_creation)
		local item = self_creation[4]
		local replica = ReplicaNew(id, self_creation)
		local v20 = false

		if item == 0 then
			if replica.Tags.Bind == true then
				local boundInstance = bindInstances[id]
				replica.BoundInstance = boundInstance

				v20 = boundInstance == nil or false
			end
		else
			v20 = bindReplicas[item] ~= nil or false
		end

		if v20 == true then
			bindReplicas[id] = replica
			return
		end

		local token = replica.Token
		local v21 = tokenReplicas[token]

		if v21 == nil then
			v21 = {}
			tokenReplicas[token] = v21
		end

		v21[replica] = true
		replicas[id] = replica

		table.insert(v19, replica)
	end)

	for _, v20 in ipairs(v19) do
		local v21 = v3[v20.Token]

		if v21 ~= nil then
			v21:Fire(v20)
		end
	end
end)

v13.OnClientEvent:Connect(function(p: number)
	local internalReplica = GetInternalReplica(p) -- inferred equivalent call
	internalReplica.Tags.Bind = true

	local boundInstance = bindInstances[p]
	internalReplica.BoundInstance = boundInstance

	if boundInstance == nil then
		ReplicaToBindBuffer(internalReplica)
	end
end)

v14.OnClientEvent:Connect(function(p: number)
	DestroyReplica(GetInternalReplica(p)) -- inferred equivalent call
end)

local function OnBindInstanceAdded(numberValue) -- 2 equivalent calls inferred from this helper
	local value = numberValue.Value
	local parent = numberValue.Parent
	bindInstances[value] = parent

	local v19 = bindReplicas[value]

	if v19 ~= nil then
		v19.BoundInstance = parent
		ReplicaFromBindBuffer(v19)
	end
end

local function OnBindInstanceRemoved(numberValue) -- 1 equivalent call inferred from this helper
	local value = numberValue.Value
	bindInstances[value] = nil

	local v19 = replicas[value]

	if v19 ~= nil then
		ReplicaToBindBuffer(v19)
	end
end

CollectionService:GetInstanceAddedSignal("REPLICA"):Connect(function(numberValue)
	if numberValue:IsA("NumberValue") == true then
		OnBindInstanceAdded(numberValue) -- inferred equivalent call
	end
end)

CollectionService:GetInstanceRemovedSignal("REPLICA"):Connect(function(numberValue)
	if numberValue:IsA("NumberValue") == true then
		OnBindInstanceRemoved(numberValue) -- inferred equivalent call
	end
end)

for _, numberValue in pairs(CollectionService:GetTagged("REPLICA")) do
	if numberValue:IsA("NumberValue") == true then
		OnBindInstanceAdded(numberValue) -- inferred equivalent call
	end
end

return ReplicaClient