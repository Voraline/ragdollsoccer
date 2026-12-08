local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local World = require(Game:WaitForChild("BallSim"):WaitForChild("World"))
local Authority = require((script.Parent:WaitForChild("Authority")))

local BallPath = Dribble.BallPath
local Rules = Dribble.Rules

local v = {}

local function now()
	return workspace:GetServerTimeNow()
end

local BallLink = {
	add = function(p)
		v[p.model] = p
	end,
	remove = function(p)
		if v[p.model] == p then
			v[p.model] = nil
		end
	end,
	clear = function()
		table.clear(v)
		kept = nil
	end
}

local function part() -- 4 equivalent calls inferred from this helper
	return Authority.ball()
end

local function idOf(instance) -- 1 equivalent call inferred from this helper
	local attribute = instance and instance:GetAttribute(Rules.ATTR_CHARACTER_ID)
	return if type(attribute) == "number" then attribute else 0
end

local v2 = nil
local function world()
	if v2 then
		return v2
	end

	local v3 = part() -- inferred equivalent call
	local params = World.params()
	v2 = {
		groundY = World.get().groundY,
		P = BallPath.params(v3),
		flight = params,
		radius = params.radius
	}

	return v2
end

local function mode(): string -- 1 equivalent call inferred from this helper
	if not Authority.getPossessor() then
		return "free"
	end

	return if Authority.dribble() then "path" else "held"
end

local function sample(_, p: number)
	local dribble, v3 = Authority.dribble()

	if dribble and v3 then
		return BallPath.sample(v3, p, world().P)
	end

	if Authority.running() then
		local sample2, v4 = Authority.sample(p)
		return sample2, v4
	end

	local v4 = part() -- inferred equivalent call
	return not v4 and Vector3.new(0, 0, 0) or v4.Position, Vector3.new(0, 0, 0)
end

BallLink.ball = setmetatable({
	sample = sample,
	setPath = function(_, p, p2)
		local model = p2.model

		if Authority.dribble() == model then
			Authority.touch(model, p)
			return
		end

		p.pid = Authority.possessionId() + 1
		Authority.claim(model, p)
	end,
	setFree = function(_, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3?, p: number, p2, _: string?, value: string?)
		local kick = p2.kick
		local active = kick and kick.active
		local v3

		if value == "pass" and active and active.family then
			v3 = active.family.name
		end

		Authority.release(p2.model, value or "lost", vector3, vector3_2, p, vector3_3, v3)
	end
}, {
	__index = function(_, p: string)
		if p == "mode" then
			return mode() -- inferred equivalent call
		elseif p == "owner" then
			local dribble = Authority.dribble()

			if dribble then
				return v[dribble]
			end

			return nil
		else
			if p == "pos" then
				return (sample(nil, now()))
			elseif p == "vel" then
				local _, v3 = sample(nil, now())
				return v3
			elseif p == "part" then
				return part()
			elseif p == "world" then
				return world()
			end

			if p == "freeAt" then
				local v3 = part() -- inferred equivalent call
				local attribute = v3 and v3:GetAttribute(Rules.ATTR_RELEASED_AT)

				if type(attribute) == "number" then
					return attribute
				end

				return -1e999
			else
				if p ~= "freeBy" then
					return nil
				end

				local v3 = part() -- inferred equivalent call
				local attribute = v3 and v3:GetAttribute(Rules.ATTR_RELEASED_BY)

				if type(attribute) ~= "number" or attribute == 0 then
					return nil
				end

				for k, v4 in v do
					if idOf(k) == attribute then -- inferred equivalent call
						return v4
					end
				end

				return nil
			end
		end
	end,
	__newindex = function() end
})

return BallLink