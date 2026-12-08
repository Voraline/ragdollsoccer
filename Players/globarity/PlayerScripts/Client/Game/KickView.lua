local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local Kick = require(Game:WaitForChild("Kick"))
local Dribble = require(Game:WaitForChild("Dribble"))
local Net = require(Shared:WaitForChild("Net"))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local BallView = require((script.Parent:WaitForChild("BallView")))
local MatchLink = require((Game:WaitForChild("MatchLink")))

local Rules = Kick.Rules
local rules = Dribble.Rules

local v = {}

local function now() -- 3 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function measureSeen(state, p: number)
	local seen = state.seen

	if seen.untilT < p or state.t - p < (state.spec.plantAt or 0.3) + 0.03 then
		state.seen = nil
		return
	end

	local root = state.model:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		return
	end

	local v2 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local magnitude = v2.Magnitude

	if magnitude < 6 then
		return
	end

	local v3 = p - seen.sent - flat(root.Position - seen.from):Dot(v2) / (magnitude * magnitude) -- inferred equivalent call

	if v3 < 0 or v3 > 0.4 then
		return
	end

	seen.n += 1
	seen.sum += v3
	local v4 = math.max(seen.base + seen.sum / seen.n, p + 0.1)
	state.t = v4

	if seen.free and BallView.expectStrike then
		BallView.expectStrike(seen.charId, seen.strike, v4 - seen.late - seen.strike)
	end
end

local function clear(p) -- 6 equivalent calls inferred from this helper
	local v2 = v[p]
	v[p] = nil

	if v2 then
		local animator = MannequinClient.getAnimator(v2.model)

		if animator and animator.kick and animator.kick.id == v2.id then
			animator.kick = nil
		end
	end
end

return {
	OnStart = function()
		local remoteEvent = Net:RemoteEvent(Rules.REMOTE_PLAN_RELAY)
		local remoteEvent2 = Net:RemoteEvent(Rules.REMOTE_CANCEL_RELAY)

		remoteEvent.OnClientEvent:Connect(function(player, data)
			if MatchLink.isLocal() then
				return
			end

			local character = player.Character
			local family = Rules.family(data.family)

			if not character or not family or player == Players.LocalPlayer then
				return
			end

			local v2 = v[player]

			if not (v2 and v2.hold) then
				clear(player) -- inferred equivalent call
			end

			if data.hold == true then
				v[player] = {
					id = data.id,
					model = character,
					t = now() + 2.5, -- inferred equivalent call
					hold = true,
					spec = {
						id = data.id,
						hold = true,
						leg = data.leg,
						at = 1,
						ball = data.ball,
						dir = data.dir,
						family = family,
						power = data.power,
						plant = data.plant,
						plantYaw = data.plantYaw,
						plantAt = data.plantAt
					}
				}

				return
			end

			local attribute = character:GetAttribute(rules.ATTR_CHARACTER_ID)
			local charId = type(attribute) ~= "number" and 0 or attribute
			local lateFor = BallView.lateFor(charId)

			local v3 = data.t + (type(data.shift) ~= "number" and 0 or data.shift) + lateFor
			local v4 = now() -- inferred equivalent call

			if v3 < v4 - 0.25 then
				clear(player) -- inferred equivalent call
			else
				local v5 = math.max(v3, v4 + 0.1)

				if data.free == true and BallView.expectStrike then
					BallView.expectStrike(charId, data.t, v5 - lateFor - data.t)
				end

				local seen = family.header and typeof(data.from) == "Vector3" and type(data.sent) == "number" and {
					from = data.from,
					sent = data.sent,
					untilT = v4 + 0.12,
					n = 0,
					sum = 0,
					base = v3 - lateFor,
					strike = data.t,
					late = lateFor,
					charId = charId,
					free = data.free == true
				} or nil

				local v6 = {
					id = data.id,
					model = character,
					t = v5,
					seen = seen,
					spec = 0
				}

				local spec = {
					id = data.id,
					leg = data.leg,
					at = 0,
					ball = data.ball,
					dir = data.dir,
					family = family,
					power = data.power,
					plant = data.plant,
					plantYaw = data.plantYaw,
					plantAt = data.plantAt,
					lift = data.lift,
					apex = data.apex,
					n = data.n,
					g = 0,
					ballVel = 0
				}
				local v7

				if family.header then
					v7 = Kick.Header.gravity(family)
				end

				spec.g = v7

				spec.ballVel = data.ballVel
				v6.spec = spec
				v[player] = v6
			end
		end)
		remoteEvent2.OnClientEvent:Connect(function(p, p2: number)
			local v2 = v[p]

			if v2 and v2.id == p2 then
				clear(p) -- inferred equivalent call
				local attribute = v2.model:GetAttribute(rules.ATTR_CHARACTER_ID)

				if type(attribute) == "number" and BallView.unexpectStrike and not v2.hold then
					BallView.unexpectStrike(attribute)
				end
			end
		end)
		Players.PlayerRemoving:Connect(function(player)
			v[player] = nil
		end)

		MatchLink.Changed:Connect(function(flag: boolean)
			if not flag then
				return
			end

			for k, v2 in v do
				clear(k) -- inferred equivalent call
				local attribute = v2.model:GetAttribute(rules.ATTR_CHARACTER_ID)

				if type(attribute) ~= "number" or not BallView.unexpectStrike or v2.hold then
					continue
				end

				BallView.unexpectStrike(attribute)
			end
		end)

		RunService:BindToRenderStep("KickView", Enum.RenderPriority.Input.Value + 3, function()
			local v2 = now() -- inferred equivalent call

			for k, v3 in v do
				local animator = MannequinClient.getAnimator(v3.model)

				if animator and k.Character == v3.model then
					local bodyState = v3.model:GetAttribute("BodyState")

					if bodyState == nil or bodyState == "Animated" then
						if v3.hold then
							if v3.t < v2 then
								clear(k) -- inferred equivalent call
							else
								animator.kick = v3.spec
							end
						elseif v3.t <= v2 then
							local kickS = animator.kickS

							if
								kickS
								and kickS.id == v3.id
								and not kickS.committed
								and not kickS.done
								and v2 < v3.t + 0.25
							then
								v3.spec.at = 0.1
								animator.kick = v3.spec
							else
								v[k] = nil

								if animator.kick and animator.kick.id == v3.id then
									animator.kick = nil
								end
							end
						else
							if v3.seen then
								measureSeen(v3, v2)
							end

							v3.spec.at = v3.t - v2
							animator.kick = v3.spec
						end
					else
						clear(k) -- inferred equivalent call
					end
				else
					v[k] = nil
				end
			end
		end)
	end
}