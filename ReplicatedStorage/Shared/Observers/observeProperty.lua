local function observeProperty(instance, propertyName: string, callback)
	local v = nil

	local connection = nil
	local count = 0

	local function onPropertyChanged() -- 1 equivalent call inferred from this helper
		if v ~= nil then
			task.spawn(v)
			v = nil
		end

		count += 1
		local v2 = count

		local v3 = instance[propertyName]

		task.spawn(function()
			local v4 = callback(v3)

			if typeof(v4) == "function" then
				if v2 == count and connection.Connected then
					v = v4
				else
					task.spawn(v4)
				end
			end
		end)
	end

	connection = instance:GetPropertyChangedSignal(propertyName):Connect(onPropertyChanged)

	task.defer(function()
		if not connection.Connected then
			return
		end

		onPropertyChanged() -- inferred equivalent call
	end)

	return function()
		connection:Disconnect()

		if v ~= nil then
			task.spawn(v)
			v = nil
		end
	end
end

return observeProperty