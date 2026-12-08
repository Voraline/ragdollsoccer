local RunService = game:GetService("RunService")

local StarterOfferTest = {
	ON = true,
	TEST = "StarterOffer1",
	SHARE_A = 0.5,
	WINNER = "B",
	ENDED = true,
	AFTER_LABEL = "After test: B",
	GROUPS = {
		A = { away = false, label = "A: Locker only" },
		B = { away = true, label = "B: Locker and after pack" }
	},
	REMOTE = "StarterOfferTest",
	WHERE = { LOCKER = "Locker room", AWAY = "After match pack" },
	AWAY_FOR = 20,
	CLEAR_FOR = 2.5,
	STUDIO_SWITCH = "StarterOfferVariant"
}

local isStudio = RunService:IsStudio()

local function draw(userId: number)
	local v = StarterOfferTest.TEST .. ":" .. tostring(userId)
	local v2 = 5381

	for i = 1, #v do
		v2 = bit32.band(v2 * 33 + string.byte(v, i), 4294967295)
	end

	return v2 % 10007 / 10007
end

function StarterOfferTest.groupOf(p)
	if not StarterOfferTest.ON then
		return nil
	end

	if StarterOfferTest.ENDED then
		return StarterOfferTest.WINNER
	end

	if isStudio then
		local attribute = workspace:GetAttribute(StarterOfferTest.STUDIO_SWITCH)

		if attribute == "A" or attribute == "B" then
			return attribute
		end
	end

	if draw(p.UserId) < StarterOfferTest.SHARE_A then
		return "A"
	end

	return "B"
end

function StarterOfferTest.away(p)
	local v = StarterOfferTest.groupOf(p) or StarterOfferTest.WINNER
	return StarterOfferTest.GROUPS[v].away
end

function StarterOfferTest.labelOf(p)
	local group = StarterOfferTest.groupOf(p)

	if not group then
		return nil
	end

	if StarterOfferTest.ENDED then
		return StarterOfferTest.AFTER_LABEL
	end

	return StarterOfferTest.GROUPS[group].label
end

return StarterOfferTest