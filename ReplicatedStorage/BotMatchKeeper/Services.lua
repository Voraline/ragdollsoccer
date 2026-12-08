local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local v = nil

local function serverImpl()
	local ServerScriptService = game:GetService("ServerScriptService")
	local Game = ServerScriptService:WaitForChild("Server"):WaitForChild("Game")
	return {
		BallService = require((Game:WaitForChild("BallService"))),
		PossessionService = require((Game:WaitForChild("PossessionService"))),
		MannequinCharacters = require((Game:WaitForChild("MannequinCharacters"))),
		bodies = function()
			local characters = {}

			for _, v2 in Players:GetPlayers() do
				local character = v2.Character

				if character then
					table.insert(characters, character)
				end
			end

			return characters
		end,
		pings = function()
			local networkPings = {}

			for _, v2 in Players:GetPlayers() do
				local success, networkPing = pcall(v2.GetNetworkPing, v2)

				if success and type(networkPing) == "number" then
					table.insert(networkPings, networkPing)
				end
			end

			return networkPings
		end
	}
end

local function current() -- 3 equivalent calls inferred from this helper
	local v2 = v

	if not v2 then
		assert(RunService:IsServer(), "the keeper's services aren't set on this device (Services.use)")
		v2 = serverImpl()
		v = v2
	end

	return v2
end

local function stand(p: string)
	return (setmetatable({}, {
		__index = function(_, p2: string)
			return current()[p][p2] -- inferred equivalent call
		end
	}))
end

local Services = {}
Services.BallService = stand("BallService")
Services.PossessionService = stand("PossessionService")
Services.MannequinCharacters = stand("MannequinCharacters")

function Services.bodies()
	return current().bodies() -- inferred equivalent call
end

function Services.pings()
	return current().pings() -- inferred equivalent call
end

function Services.use(p)
	v = p
end

return Services