local function observeInstanceHandle(object, callback)
	if object == nil then
		return function() end
	end

	local ancestryChangedConnection = nil
	local v = nil
	local count = 0

	local function onInstanceReady(instance) -- 1 equivalent call inferred from this helper
		local flag = false

		local function onAncestryChanged(_, parent)
			count += 1

			if parent then
				if not flag then
					flag = true
					local v2 = count
					local v3 = callback(instance)

					if typeof(v3) == "function" then
						if v2 == count then
							v = v3
						else
							v3()
						end
					end
				end
			elseif flag then
				flag = false

				if v then
					task.spawn(v)
					v = nil
				end
			end
		end

		ancestryChangedConnection = instance.AncestryChanged:Connect(onAncestryChanged)
		onAncestryChanged(instance, instance.Parent)
	end

	local thread = task.spawn(function()
		local v2 = object:Wait(1e999)

		if v2 then
			onInstanceReady(v2) -- inferred equivalent call
		end
	end)

	return function()
		count += 1

		if coroutine.status(thread) == "suspended" then
			task.cancel(thread)
		end

		if ancestryChangedConnection then
			ancestryChangedConnection:Disconnect()
		end

		if v then
			task.spawn(v)
			v = nil
		end
	end
end

return observeInstanceHandle