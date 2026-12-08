local RunService = game:GetService("RunService")

local bindableEvent = Instance.new("BindableEvent")
local MatchLink = {}

MatchLink.Changed = bindableEvent.Event

local v = nil

local function nameOf(object) -- 1 equivalent call inferred from this helper
	return (string.gsub(object.Name, "^U?RE/", ""))
end

function MatchLink.isLocal(): boolean
	return v ~= nil
end

function MatchLink.localName()
	local v2 = v
	return if v2 then v2.name else nil
end

function MatchLink.begin(name: string, handlers)
	assert(RunService:IsClient(), "MatchLink.begin is for a device")
	assert(v == nil, "a local match is running already")
	v = { name = name, handlers = handlers }
	bindableEvent:Fire(true)
end

function MatchLink.finish()
	if v == nil then
		return
	end

	v = nil
	bindableEvent:Fire(false)
end

function MatchLink.route(remote)
	local v2 = nameOf(remote) -- inferred equivalent call
	local v3 = { Remote = remote, OnClientEvent = remote.OnClientEvent }

	function v3:FireServer(...)
		local v4 = v and v.handlers[v2]

		if v4 then
			v4(...)
		else
			remote:FireServer(...)
		end
	end
	return v3
end

function MatchLink.remeasure()
	bindableEvent:Fire(v ~= nil)
end

return MatchLink