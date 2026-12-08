local Concur = {}
Concur.__index = Concur

Concur.Errors = { Stopped = "Stopped", Timeout = "Timeout" }

function Concur._new(callback, callback2, ...)
	local object = setmetatable({
		_completed = false,
		_res = nil,
		_err = nil,
		_awaitingThreads = {},
		_thread = nil
	}, Concur)

	object._thread = callback2(function(...)
		local v = table.pack(pcall(callback, ...))
		object._completed = true
		local v2 = object
		local err

		if not v[1] then
			err = v[2]
		end

		v2._err = err

		if object._err == nil then
			local res = table.move(v, 2, #v, 1, (table.create(#v - 1)))
			object._res = res

			for _, callback3 in ipairs(object._awaitingThreads) do
				task.spawn(callback3, nil, table.unpack(res, 1, res.n))
			end
		else
			for _, callback3 in ipairs(object._awaitingThreads) do
				task.spawn(callback3, object._err)
			end
		end
	end, ...)

	return object
end

function Concur.spawn(callback, ...)
	if type(callback) ~= "function" then
		error("Concur.spawn argument must be a function; got " .. type(callback), 2)
	end

	return Concur._new(callback, task.spawn, ...)
end

function Concur.defer(callback, ...)
	if type(callback) ~= "function" then
		error("Concur.defer argument must be a function; got " .. type(callback), 2)
	end

	return Concur._new(callback, task.defer, ...)
end

function Concur.delay(duration: number, callback, ...)
	if type(callback) ~= "function" then
		error("Concur.delay argument must be a function; got " .. type(callback), 2)
	end

	return Concur._new(callback, function(...)
		return task.delay(duration, ...)
	end, ...)
end

function Concur.value(p)
	return Concur.spawn(function()
		return p
	end)
end

function Concur.event(object, callback)
	local connection = nil
	local thread = nil

	connection = object:Connect(function(...)
		if not thread then
			return
		end

		if callback == nil or callback(...) then
			connection:Disconnect()
			task.spawn(thread, ...)
		end
	end)

	local v = Concur.spawn(function()
		thread = coroutine.running()
		return coroutine.yield()
	end)

	v:OnCompleted(function(p)
		connection:Disconnect()

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, p)
		end
	end)

	return v
end

function Concur.all(list)
	if #list == 0 then
		return Concur.value(nil)
	end

	return Concur.spawn(function()
		local count = #list
		local thread = coroutine.running()
		local v = table.create(count)
		local count2 = 0

		for i, item in ipairs(list) do
			item:OnCompleted(function(...)
				v[i] = table.pack(...)
				count2 += 1

				if count <= count2 and coroutine.status(thread) == "suspended" then
					task.spawn(thread)
				end
			end)
		end

		if count2 < count then
			coroutine.yield()
		end

		return v
	end)
end

function Concur.first(list)
	if #list == 0 then
		return Concur.value(nil)
	end

	return Concur.spawn(function()
		local thread = coroutine.running()
		local v = nil
		local v2 = nil

		for _, item in ipairs(list) do
			item:OnCompleted(function(p, ...)
				if v or p ~= nil then
					return
				end

				v2 = item
				v = table.pack(...)

				if coroutine.status(thread) == "suspended" then
					task.spawn(thread)
				end
			end)
		end

		if v == nil then
			coroutine.yield()
		end

		for _, item in ipairs(list) do
			if item ~= v2 then
				item:Stop()
			end
		end

		local n = v.n
		return table.unpack(v, 1, n)
	end)
end

function Concur:Stop()
	if self._completed then
		return
	end

	self._completed = true
	self._err = Concur.Errors.Stopped
	task.cancel(self._thread)

	for _, callback in ipairs(self._awaitingThreads) do
		task.spawn(callback, Concur.Errors.Stopped)
	end
end

function Concur:IsCompleted()
	return self._completed
end

function Concur:Await(duration: number?)
	if self._completed then
		if self._err ~= nil then
			return self._err
		end

		local v = nil

		if self._res == nil then
			return v, nil
		end

		return v, (table.unpack(self._res, 1, self._res.n))
	else
		local thread = coroutine.running()
		table.insert(self._awaitingThreads, thread)

		if not duration then
			return coroutine.yield()
		end

		local thread2 = task.delay(duration, function()
			local index = table.find(self._awaitingThreads, thread)

			if index then
				table.remove(self._awaitingThreads, index)
				task.spawn(thread, Concur.Errors.Timeout)
			end
		end)
		local v = table.pack(coroutine.yield())

		if coroutine.status(thread2) ~= "normal" then
			task.cancel(thread2)
		end

		return table.unpack(v, 1, v.n)
	end
end

function Concur:OnCompleted(callback, p: number?)
	local thread = task.spawn(function()
		callback(self:Await(p))
	end)

	return function()
		task.cancel(thread)
		local index = table.find(self._awaitingThreads, thread)

		if index then
			table.remove(self._awaitingThreads, index)
		end
	end
end

return Concur