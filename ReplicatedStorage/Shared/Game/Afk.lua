local RunService = game:GetService("RunService")

local Afk = {
	ON = true,
	AFTER = 180,
	KEEPER_AFTER = 60,
	WARN = 15,
	ACTIVE_GAP = 5,
	CHECK = 1,
	REMOTE = "Afk",
	TEST_ATTR = "AfkTest",
	WARN_SHOW = 6,
	FRAME = "AfkNotice",
	WARN_TEXT = "Are you AFK? Move now or you'll be sent to the lobby."
}

local isStudio = RunService:IsStudio()

local function testSeconds() -- 2 equivalent calls inferred from this helper
	if not isStudio then
		return nil
	end

	local attribute = workspace:GetAttribute(Afk.TEST_ATTR)

	if type(attribute) == "number" and attribute > 0 then
		return attribute
	end

	return nil
end

function Afk.on(): boolean
	if
		not Afk.ON
		or (workspace:GetAttribute("ClubMatch") == true or workspace:GetAttribute("PracticeServer") == true)
	then
		return false
	end

	return not isStudio or testSeconds() ~= nil -- inferred equivalent call
end

function Afk.after(flag: boolean?)
	local attribute = testSeconds() -- inferred equivalent call

	if attribute then
		if flag then
			return attribute * Afk.KEEPER_AFTER / Afk.AFTER
		end

		return attribute
	else
		return if flag then Afk.KEEPER_AFTER else Afk.AFTER
	end
end

function Afk.warnAfter(flag: boolean?)
	local after = Afk.after(flag)
	return (math.max(after - Afk.WARN, after / 2))
end

return Afk