local class = {}
class.__index = class

function class:Disconnect()
	self._sequent:_disconnect(self)
end

local class2 = {}
class2.__index = class2

function class2.new(flag: boolean?)
	return (setmetatable({
		_connections = {},
		_firing = false,
		_queuedDisconnect = false,
		_firingThread = nil,
		_taskThread = nil,
		_cancellable = flag and true or false
	}, class2))
end

function class2:Fire(p)
	assert(not self._firing, "cannot fire while already firing")
	self._firing = true

	local flag = false
	local frozen = table.freeze({
		Value = p,
		Cancellable = self._cancellable,
		Cancel = function(_)
			if self._cancellable then
				flag = true
			else
				warn("attempted to cancel non-cancellable event")
			end
		end
	})

	local thread = coroutine.running()
	self._firingThread = thread

	for _, connection in self._connections do
		if not connection.Connected then
			continue
		end

		local v = nil
		local v2 = nil
		local thread2 = task.spawn(function()
			self._taskThread = coroutine.running()

			local success, result = pcall(function()
				connection._callback(frozen)
			end)

			self._taskThread = nil

			if coroutine.status(thread) == "suspended" then
				task.spawn(thread, success, result)
				return
			end

			v = success
			v2 = result
		end)

		if v == nil then
			v, v2 = coroutine.yield()
		end

		self._firingThread = nil

		if not v then
			error(debug.traceback(thread2, (tostring(v2))))
		end

		if flag then
			break
		end
	end

	if self._queuedDisconnect then
		self._queuedDisconnect = false

		for i = #self._connections, 1, -1 do
			local connection = self._connections[i]

			if not connection.Connected then
				self:_removeConnection(connection)
			end
		end
	end

	self._firing = false
end

function class2:IsFiring()
	return self._firing
end

function class2:Connect(callback, priority: number)
	assert(not self._firing, "cannot connect while firing")

	local object = setmetatable(
		{ Connected = true, _callback = callback, _priority = priority, _sequent = self },
		class
	)

	local v = #self._connections + 1

	for k, connection in self._connections do
		if connection._priority < priority then
			v = k
			break
		end
	end

	table.insert(self._connections, v, object)

	return object
end

function class2:Once(callback, p: number)
	local connection = nil

	connection = self:Connect(function(...)
		if not connection.Connected then
			return
		end

		connection:Disconnect()
		callback(...)
	end, p)

	return connection
end

function class2:Cancel()
	if not self._firing then
		return
	end

	if self._taskThread == coroutine.running() then
		error("cannot cancel sequent from connected task", 2)
	end

	if self._taskThread then
		pcall(function()
			task.cancel(self._taskThread)
		end)
		self._taskThread = nil
	end

	if self._firingThread then
		local firingThread = self._firingThread
		self._firingThread = nil
		task.spawn(firingThread, true)
	end
end

function class2:Destroy()
	self:Cancel()

	for _, connection in self._connections do
		connection.Connected = false
	end
end

function class2:_disconnect(p)
	if not p.Connected then
		return
	end

	p.Connected = false

	if self._firing then
		self._queuedDisconnect = true
	else
		self:_removeConnection(p)
	end
end

function class2:_removeConnection(p)
	local index = table.find(self._connections, p)

	if index then
		table.remove(self._connections, index)
	end
end

return table.freeze({
	new = class2.new,
	Priority = {
		Highest = 1e999,
		High = 1000,
		Normal = 0,
		Low = -1000,
		Lowest = -1e999
	}
})