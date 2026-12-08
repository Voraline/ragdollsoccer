local v = nil

local function AcquireRunnerThreadAndCallEventHandler(callback, ...)
	local v2 = v
	v = nil
	callback(...)

	v = v2
end

local function RunEventHandlerInFreeThread(...)
	AcquireRunnerThreadAndCallEventHandler(...)

	while true do
		AcquireRunnerThreadAndCallEventHandler(coroutine.yield())
	end
end

local class = {}
class.__index = class

local class2 = {}
class2.__index = class2

function class:Disconnect()
	if self.IsConnected == false then
		return
	end

	local signal = self.signal
	self.IsConnected = false

	if signal.head == self then
		signal.head = self.next
		return
	end

	local v2 = signal.head

	while v2 ~= nil and v2.next ~= self do
		v2 = v2.next
	end

	if v2 ~= nil then
		v2.next = self.next
	end
end

function class2.New()
	local v2 = { head = nil }

	setmetatable(v2, class2)

	return v2
end

function class2:Connect(listener)
	if type(listener) ~= "function" then
		error(`[{script.Name}]: "listener" must be a function; Received {typeof(listener)}`)
	end

	local head = { listener = listener, signal = self, next = self.head, IsConnected = true }

	setmetatable(head, class)

	self.head = head

	return head
end

function class2.Fire(p, ...)
	local v2 = p.head

	while v2 ~= nil do
		if v2.IsConnected == true then
			if not v then
				v = coroutine.create(RunEventHandlerInFreeThread)
			end

			task.spawn(v, v2.listener, ...)
		end

		v2 = v2.next
	end
end

function class2:Wait()
	local thread = coroutine.running()
	local connection = nil
	connection = self:Connect(function(...)
		connection:Disconnect()
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function class2.FireUntil(p, callback, ...)
	if type(callback) ~= "function" then
		error(`[{script.Name}]: "continue_callback" must be a function; Received {typeof(callback)}`)
	end

	local v2 = table.pack(...)

	local v3 = p.head
	local v4 = {}

	while v3 ~= nil do
		table.insert(v4, v3)
		v3 = v3.next
	end

	task.spawn(function()
		for _, v5 in ipairs(v4) do
			if v5.IsConnected ~= true then
				continue
			end

			v5.listener(table.unpack(v2))

			if callback() ~= true then
				break
			end
		end
	end)
end

return table.freeze({ New = class2.New })