local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Dribble = require((Game:WaitForChild("Dribble")))
local Rules = Dribble.Rules
local MannequinAnimation = require((Game:WaitForChild("MannequinAnimation")))
local Tuning = MannequinAnimation.Tuning
local BallView = require((script.Parent:WaitForChild("BallView")))

local function numberAttr(instance, attributeName: string) -- 6 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else 0
end

local function flat(vector3: Vector3) -- 4 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function characterById(p: number)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and numberAttr(model, Rules.ATTR_CHARACTER_ID) == p then -- inferred equivalent call
			return model
		end
	end

	return nil
end

local function getBall() -- 2 equivalent calls inferred from this helper
	return BallView.getBall() or CollectionService:GetTagged("SoccerBall")[1]
end

local function teammate(character, p: number): nil | boolean -- 2 equivalent calls inferred from this helper
	local v = characterById(p)

	if not v then
		return nil
	end

	local team

	if character then
		team = character:GetAttribute("Team")
	end

	return team ~= nil and v:GetAttribute("Team") == team
end

local function sentBy(ball) -- 1 equivalent call inferred from this helper
	local _, _, v = BallView.freeSim()

	if v and type(v.by) == "number" then
		return v.by
	end

	return numberAttr(ball, Rules.ATTR_RELEASED_BY) -- inferred equivalent call
end

local BallSide = {}

function BallSide.get(): string
	local ball = getBall() -- inferred equivalent call

	if not ball then
		return "Loose"
	end

	local character = LocalPlayer.Character
	local v

	if character then
		v = numberAttr(character, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
	else
		v = 0
	end

	local v2 = numberAttr(ball, Rules.ATTR_POSSESSOR) -- inferred equivalent call

	if v2 == 0 then
		local v3 = sentBy(ball) -- inferred equivalent call

		if v3 == 0 then
			return "Loose"
		end

		if v3 == v then
			return "TeamLoose"
		end

		local v4 = teammate(character, v3) -- inferred equivalent call

		if v4 == nil then
			return "Loose"
		end

		return if v4 then "TeamLoose" else "OpponentLoose"
	end

	if v2 == v then
		return "Mine"
	end

	if teammate(character, v2) == false then -- inferred equivalent call
		return "Opponent"
	end

	return "Team"
end

local function arrival(instance, ballAt, p: number)
	local root = instance:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		return nil
	end

	local v = flat(root.Position) -- inferred equivalent call
	local vector = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local bodyState = instance:GetAttribute("BodyState")
	local v2 = (bodyState == nil or bodyState == "Animated") and 0 or 1
	local sprint = Tuning.Speed.Sprint
	local v3 = v2

	while v3 <= p do
		local v4 = ballAt(v3) - v
		local magnitude = v4.Magnitude

		if magnitude <= 2.5 then
			return v3
		end

		local v5 = v3 - v2
		local v6 = math.clamp(vector:Dot(v4 / magnitude), -sprint, sprint)
		local v7 = (sprint - v6) * 0.5 / sprint
		local v8

		if v7 < 0.001 then
			v8 = sprint * v5
		elseif v5 <= v7 then
			v8 = v6 * v5 + (sprint - v6) / v7 * v5 * v5 / 2
		else
			v8 = v6 * v7 + (sprint - v6) * v7 / 2 + sprint * (v5 - v7)
		end

		if magnitude - 2.5 <= v8 then
			return v3
		end

		v3 += 1 / 30
	end

	return nil
end

local function first(value: boolean): boolean
	local ball = getBall() -- inferred equivalent call
	local character = LocalPlayer.Character

	if not (ball and character) then
		return false
	end

	local v = numberAttr(ball, Rules.ATTR_POSSESSOR) -- inferred equivalent call

	if v ~= 0 then
		return v == numberAttr(character, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
	end

	local freeState, v2 = BallView.freeState()

	if not freeState then
		return false
	end

	local v3 = flat(freeState) -- inferred equivalent call
	local v4 = flat(v2) -- inferred equivalent call

	local function ballAt(p: number)
		return v3 + v4 * p
	end

	local v5 = arrival(character, ballAt, value and 1 or 0.8)

	if not v5 then
		return false
	end

	local v6 = v5 + (value and 0.15 or 0.25)

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model ~= character and model:IsA("Model") and model.Parent and arrival(model, ballAt, v6) then
			return false
		end
	end

	return true
end

local v = { at = -1e999, value = false }
function BallSide.firstToBall()
	local now = os.clock()

	if now - v.at >= 0.05 then
		v.at = now
		v.value = first(v.value)
	end

	return v.value
end

return BallSide