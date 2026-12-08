local QuickPlayTest = {
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	["ON"] = nil,
	ON = true,
	TEST = "QuickPlay3",
	CONFIG_KEY = "quickPlayLength",
	CONFIG_EVERY = 5,
	SETTLE = 5,
	ATTR = "QuickPlayTest",
	BOTS_ATTR = "QuickPlayBots",
	BOT_ATTR = "FillBot",
	NAME_ATTR = "DisplayName",
	STUDIO_CELL = "QuickPlayTestCell",
	STUDIO_CONFIG = "QuickPlayTestUseConfig",
	MINUTE = 20,
	SCALE_COINS = true,
	CELLS = {
		{ key = "L30", length = 1, bots = false, label = "Len 30 min" },
		{ key = "L18", length = 0.6, bots = false, label = "Len 18 min" },
		{ key = "L15", length = 0.5, bots = false, label = "Len 15 min" },
		{
			key = "L10",
			length = 1 / 3,
			bots = false,
			label = "Len 10 min"
		}
	},
	MIN_PLAYERS = 2,
	MAX_PER_TEAM = 2,
	PAY_CAP = 1000,
	EVENTS = {
		Visit = "QuickPlayTestVisit",
		Match = "QuickPlayTestMatch",
		MatchEnd = "QuickPlayTestMatchEnd",
		Returned = "QuickPlayTestReturned",
		Spent = "QuickPlayTestSpent",
		Paid = "QuickPlayTestPaid",
		Day = "QuickPlayTestDay"
	},
	NOT_IN_TEST = "Not a test server",
	NO_FIRST = "No first cell",
	LATER_DAYS = "Day 31+",
	MATCH = {
		Stayed = "Stayed to the end",
		Left = "Left during the match",
		BeforeKickoff = "Left before kick-off",
		Lobby = "Back in the lobby at the end"
	},
	NTH = { "1st match", "2nd match", "3rd match", "4th+ match" }
}
function QuickPlayTest.nth(p: number)
	return QuickPlayTest.NTH[math.clamp(math.floor(p), 1, #QuickPlayTest.NTH)]
end

QuickPlayTest.PAID = { First = "First buy today", Again = "Again today" }

QuickPlayTest.WITH_BOTS = { Yes = "With bots", No = "No bots" }

QuickPlayTest.MATCH_END = {
	FullTime = "Full time",
	SideLeft = "A side left",
	Command = "Ended by a command"
}

function QuickPlayTest.botMinutes(p: number): string
	if p <= 0 then
		return "0"
	end

	return if p < 3 then "1-3" else "3+"
end

QuickPlayTest.RETURN_DAYS = { [1] = "Day 1", [2] = "Day 2", [7] = "Day 7" }

QuickPlayTest.NEW = { Yes = "New player", No = "Played before" }

function QuickPlayTest.cell(value)
	if type(value) ~= "string" then
		return nil
	end

	for _, v in QuickPlayTest.CELLS do
		if v.key == value or v.label == value then
			return v
		end
	end

	return nil
end

function QuickPlayTest.read(data)
	if data == true or data == "test" or data == "on" then
		return "test", table.clone(QuickPlayTest.CELLS)
	end

	if type(data) ~= "table" then
		return "off", {}
	end

	if data.mode == "test" or data.mode == "on" then
		if data.cells == nil then
			return "test", table.clone(QuickPlayTest.CELLS)
		end

		local result = {}

		if type(data.cells) == "table" then
			for _, cell in data.cells do
				local cell2 = QuickPlayTest.cell(cell)

				if not cell2 or table.find(result, cell2) then
					continue
				end

				table.insert(result, cell2)
			end
		end

		if #result > 0 then
			return "test", result
		end
	else
		local v = data.mode == "all" and QuickPlayTest.cell(data.cell)

		if v then
			return "all", { v }
		end
	end

	return "off", {}
end

function QuickPlayTest.current()
	return QuickPlayTest.cell(workspace:GetAttribute(QuickPlayTest.ATTR))
end

function QuickPlayTest.botsOn(): boolean
	return workspace:GetAttribute(QuickPlayTest.BOTS_ATTR) == true
end

return QuickPlayTest