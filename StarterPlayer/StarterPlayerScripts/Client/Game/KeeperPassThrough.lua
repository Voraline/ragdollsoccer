local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local KeeperPassThrough = require((Game:WaitForChild("KeeperPassThrough")))
local BallView = require((script.Parent:WaitForChild("BallView")))
local DribbleClient = require((script.Parent:WaitForChild("DribbleClient")))
local KickClient = require((script.Parent:WaitForChild("KickClient")))

local LocalPlayer = Players.LocalPlayer

local v = nil

local v2 = nil

local v3 = {}

local v4 = nil

local v5 = {}
local v6 = {}
local lastTime = os.clock()

local function flat(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function myId() -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local dribbleId = character and character:GetAttribute("DribbleId")
	return if type(dribbleId) == "number" then dribbleId else 0
end

local function characterById(p: number)
	local v7 = v3[p]

	if v7 and v7.Parent and v7:GetAttribute("DribbleId") == p then
		return v7
	end

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and model:GetAttribute("DribbleId") == p then
			for k, v8 in v3 do
				if not v8.Parent then
					v3[k] = nil
				end
			end

			v3[p] = model
			return model
		end
	end

	return nil
end

local function isKeeper(instance): boolean
	return instance:GetAttribute("AIGoalie") == true or instance:GetAttribute("Role") == "Goalkeeper"
end

local function seenFor(data)
	if type(data) ~= "table" or type(data.seq) ~= "number" or data.seq <= 0 or type(data.pid) ~= "number" then
		return nil
	end

	local v7 = v2

	if v7 and v7.seq == data.seq and v7.pid == data.pid then
		return v7.rec or nil
	end

	local rec = false

	if
		(data.kind == "lost" or data.kind == "kick")
		and type(data.by) == "number"
		and data.by ~= 0
		and type(data.t) == "number"
		and typeof(data.pos) == "Vector3"
		and typeof(data.vel) == "Vector3"
		and (data.n == nil or data.n == 0)
		and workspace:GetServerTimeNow() - data.t < KeeperPassThrough.MAX
	then
		local v8 = characterById(data.by)

		if
			v8
			and v8 ~= LocalPlayer.Character
			and (v8:GetAttribute("AIGoalie") == true or v8:GetAttribute("Role") == "Goalkeeper")
			and KeeperPassThrough.releasing(v8, data.vel, data.kind)
		then
			local ids = KeeperPassThrough.gather(v8, data.pos, 1)
			rec = next(ids) ~= nil and {
				seq = data.seq,
				pid = data.pid,
				t = data.t,
				pos = data.pos,
				ids = ids
			} or false
		end
	end

	v2 = { seq = data.seq, pid = data.pid, rec = rec }
	return rec or nil
end

local function recordsFor(p)
	if type(p) ~= "table" then
		return nil, nil
	end

	local v7 = KeeperPassThrough.read(BallView.getBall())

	if not (v7 and KeeperPassThrough.matches(v7, p)) then
		v7 = nil
	end

	local v8 = v

	if v8 and KeeperPassThrough.matches(v8, p) then
		return v7, v8
	end

	return v7, seenFor(p)
end

local function goesThrough(p, value: number, p2: number, vector3: Vector3?)
	if type(value) ~= "number" or value == 0 then
		return false
	end

	local v7, v8 = recordsFor(p)
	return KeeperPassThrough.through(v7, p, value, p2, vector3) or KeeperPassThrough.through(v8, p, value, p2, vector3)
end

local function heldNear(ball, character, possessor: number)
	if possessor == myId() or ball:GetAttribute("DribblePath") ~= "" then -- inferred equivalent call
		return false
	end

	local v7 = characterById(possessor)

	if not v7 or v7:GetAttribute("AIGoalie") ~= true and v7:GetAttribute("Role") ~= "Goalkeeper" then
		return false
	end

	local root = v7:FindFirstChild("Root")
	local root2 = character:FindFirstChild("Root")

	if root and root:IsA("BasePart") and root2 and root2:IsA("BasePart") then
		return KeeperPassThrough.near(root.Position, BallView.getPosition(), root2.Position, 1)
	end

	return false
end

local function throughYou()
	local ball = BallView.getBall()
	local character = LocalPlayer.Character

	if not (ball and character) then
		return false
	end

	local possessor = ball:GetAttribute("Possessor")

	if type(possessor) == "number" and possessor ~= 0 then
		return heldNear(ball, character, possessor)
	end

	local _, _, v7 = BallView.freeSim()

	if v7 == nil then
		local v8 = KeeperPassThrough.read(ball)

		if not v8 or ball:GetAttribute("PossessionId") ~= v8.pid then
			return false
		end

		return KeeperPassThrough.through(v8, v8, myId(), BallView.drawnTime(), BallView.getPosition()) -- inferred equivalent call
	end

	return goesThrough(v7, myId(), BallView.drawnTime(), BallView.getPosition()) -- inferred equivalent call
end

local function mayWrap(p: string): boolean
	local v7 = v6[p] or 0

	if v7 >= 6 then
		return false
	end

	v6[p] = v7 + 1
	return true
end

local function hook()
	local keeperHands = DribbleClient.keeperHands

	if keeperHands == nil or keeperHands ~= v5.look then
		local look = v6.look or 0
		local flag

		if look >= 6 then
			flag = false
		else
			v6.look = look + 1
			flag = true
		end

		if flag then
			local function fn(p, p2: number, p3: number)
				if keeperHands and keeperHands(p, p2, p3) then
					return true
				end

				return throughYou()
			end

			DribbleClient.keeperHands = fn
			v5.look = fn
		end
	end

	local strikeFree = DribbleClient.strikeFree

	if type(strikeFree) == "function" and strikeFree ~= v5.strike then
		local strike = v6.strike or 0
		local flag

		if strike >= 6 then
			flag = false
		else
			v6.strike = strike + 1
			flag = true
		end

		if flag then
			local function fn(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: string, p2: number)
				if throughYou() then
					return false
				end

				return strikeFree(vector3, vector3_2, vector3_3, p, p2)
			end

			DribbleClient.strikeFree = fn
			v5.strike = fn
		end
	end

	local hands = KickClient.hands
	local hands2, flag, hands4

	local function label(_: string): nil
		return nil
	end

	local function release(_: string, _: number): boolean
		return false
	end

	if hands == nil or hands == v5.hands then
		if hands == nil and os.clock() - lastTime > 10 then
			hands2 = v6.hands or 0

			if hands2 >= 6 then
				flag = false
			else
				v6.hands = hands2 + 1
				flag = true
			end

			if flag then
				hands4 = { label = label, release = release, holding = throughYou }

				KickClient.hands = hands4
				v5.hands = hands4
			end
		end
	else
		local hands3 = v6.hands or 0
		local flag2

		if hands3 >= 6 then
			flag2 = false
		else
			v6.hands = hands3 + 1
			flag2 = true
		end

		if flag2 then
			local holding = hands.holding
			function hands.holding()
				return holding ~= nil and holding() or throughYou()
			end

			v5.hands = hands
		elseif hands == nil and os.clock() - lastTime > 10 then
			hands2 = v6.hands or 0

			if hands2 >= 6 then
				flag = false
			else
				v6.hands = hands2 + 1
				flag = true
			end

			if flag then
				hands4 = { label = label, release = release, holding = throughYou }

				KickClient.hands = hands4
				v5.hands = hands4
			end
		end
	end

	if BallView.passThrough ~= goesThrough then
		BallView.passThrough = goesThrough
	end
end

local function wrapLocalRelease() -- 1 equivalent call inferred from this helper
	local localRelease = BallView.localRelease
	function BallView.localRelease(value: number, pos: Vector3, vector3: Vector3, value2: number, vector3_2: Vector3?, flag: boolean?, p: number?, flag2: boolean?, ...)
		local success, result = pcall(function()
			local character = LocalPlayer.Character

			if
				character
				and type(value) == "number"
				and type(value2) == "number"
				and typeof(pos) == "Vector3"
				and typeof(vector3) == "Vector3"
				and KeeperPassThrough.releasing(character, vector3, flag2 and "kick" or nil)
			then
				local ids = KeeperPassThrough.gather(character, pos, 1)
				v = next(ids) ~= nil and {
					seq = 0,
					pid = value + 1,
					t = value2,
					pos = pos,
					ids = ids
				} or nil
			end
		end)

		if not success then
			warn("[KeeperPassThrough] " .. tostring(result))
		end

		return localRelease(value, pos, vector3, value2, vector3_2, flag, p, flag2, ...)
	end
end

local function wrapBotMatch()
	local botMatch = script.Parent:FindFirstChild("BotMatch")
	local authority = botMatch and botMatch:FindFirstChild("Authority")

	if not (authority and authority:IsA("ModuleScript")) then
		return
	end

	local success, result = pcall(require, authority)

	if
		not success
		or type(result) ~= "table"
		or type(result.keeperRelease) ~= "function"
		or result.keeperPassThrough
	then
		return
	end

	result.keeperPassThrough = true
	local keeperRelease = result.keeperRelease
	function result.keeperRelease(p, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p2: number, p3: string, ...)
		local v7 = nil
		local set = {}
		local success2, result2 = pcall(function()
			if KeeperPassThrough.releasing(p, vector3_2, p3) then
				local v8, v9 = KeeperPassThrough.gather(p, vector3)
				v7 = v8

				for k, v10 in v9 do
					if v10 == LocalPlayer.Character then
						continue
					end

					set[k] = true
					result.spare(k, p2)
				end
			end
		end)

		if not success2 then
			warn("[KeeperPassThrough] " .. tostring(result2))
		end

		keeperRelease(p, vector3, vector3_2, vector3_3, p2, p3, ...)
		local ids = v7

		if not ids or next(ids) == nil then
			return
		end

		local ball = result.ball()
		local current = result.current()

		if
			not ball
			or type(current) ~= "table"
			or type(current.t) ~= "number"
			or math.abs(current.t - p2) > 0.001
			or typeof(current.pos) ~= "Vector3"
		then
			return
		end

		local rec = {
			seq = current.seq,
			pid = current.pid,
			t = current.t,
			pos = current.pos,
			ids = ids
		}
		ball:SetAttribute(KeeperPassThrough.ATTR, KeeperPassThrough.encode(rec))
		v4 = { A = result, rec = rec, bots = set }
	end
end

local function spareBots()
	local v7 = v4

	if not v7 then
		return
	end

	local a = v7.A
	local serverTimeNow = workspace:GetServerTimeNow()

	if serverTimeNow - v7.rec.t > KeeperPassThrough.MAX or not a.running() then
		v4 = nil
		return
	end

	local current = a.current()

	if not KeeperPassThrough.matches(v7.rec, current) then
		v4 = nil
		return
	end

	local sample, v8 = a.sample(serverTimeNow)
	local v9 = flat(sample - v7.rec.pos).Magnitude + flat(v8).Magnitude * 0.3 -- inferred equivalent call

	for k in v7.bots do
		if v9 < v7.rec.ids[k] + KeeperPassThrough.PAST then
			a.spare(k, serverTimeNow)
		end
	end
end

return {
	OnStart = function()
		wrapLocalRelease() -- inferred equivalent call
		hook()
		task.spawn(wrapBotMatch)
		local v7 = false

		RunService:BindToRenderStep("KeeperPassThrough", Enum.RenderPriority.Input.Value, function()
			local success, result = pcall(function()
				hook()
				spareBots()
				local v8 = v

				if v8 and workspace:GetServerTimeNow() - v8.t > KeeperPassThrough.MAX + 1 then
					v = nil
				end
			end)

			if not (success or v7) then
				v7 = true
				warn("[KeeperPassThrough] " .. tostring(result))
			end
		end)
	end
}