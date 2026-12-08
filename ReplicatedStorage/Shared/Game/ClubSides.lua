local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalizationService = game:GetService("LocalizationService")

local ClubSides = {
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	["ATTR"] = nil,
	ATTR = "ClubSides",
	SEP = "\31",
	SHORT = 12,
	LINE_UNITS = 34,
	BREAK = 11
}

local color = Color3.fromHex("171512")

local function inTutorial(): boolean
	if not RunService:IsClient() then
		return false
	end

	local localPlayer = Players.LocalPlayer
	return localPlayer ~= nil and localPlayer:GetAttribute("InTutorial") == true
end

function ClubSides.on(): boolean
	if workspace:GetAttribute(ClubSides.ATTR) ~= true or workspace:GetAttribute("ClubMatch") == true then
		return false
	end

	local v

	if workspace:GetAttribute("SideColors") == nil or not RunService:IsClient() then
		v = false
	else
		local localPlayer = Players.LocalPlayer

		if localPlayer == nil then
			v = false
		else
			v = localPlayer:GetAttribute("InTutorial") == true
		end
	end

	return not v
end

function ClubSides.club(p: string)
	if not ClubSides.on() then
		return nil
	end

	local attribute = workspace:GetAttribute("Club" .. p .. "Name")

	if type(attribute) == "string" and attribute ~= "" then
		return ClubSides.colorWord(p) or attribute
	end

	return nil
end

function ClubSides.any(): boolean
	return ClubSides.club("Blue") ~= nil or ClubSides.club("Red") ~= nil
end

function ClubSides.teamName(value: string)
	local club = ClubSides.club(value)

	if club then
		return (string.upper(club))
	end

	return (string.upper(value))
end

function ClubSides.teamColor(p: string)
	if not ClubSides.club(p) then
		return nil
	end

	local attribute = workspace:GetAttribute("Club" .. p .. "Color")
	return if typeof(attribute) == "Color3" then attribute else nil
end

function ClubSides.onCream(color2: Color3)
	if 0.299 * color2.R + 0.587 * color2.G + 0.114 * color2.B > 0.62 then
		return color2:Lerp(color, 0.4)
	end

	return color2
end

function ClubSides.escape(value: string)
	return (string.gsub(value, "[&<>\"']", {
		["&"] = "&amp;",
		["<"] = "&lt;",
		[">"] = "&gt;",
		["\""] = "&quot;",
		["'"] = "&apos;"
	}))
end

function ClubSides.shortName(p: string)
	local attribute = workspace:GetAttribute("Club" .. p .. "Crest")
	local selected

	if type(attribute) == "string" then
		selected = string.match(attribute, "%.([A-Z]*)$")
	end

	if selected and selected ~= "" then
		return selected
	end

	local teamName = ClubSides.teamName(p)
	local v = utf8.len(teamName)

	if v and ClubSides.SHORT < v then
		local v2 = utf8.offset(teamName, ClubSides.SHORT + 1) or #teamName + 1
		return string.gsub(string.sub(teamName, 1, v2 - 1), "%s+$", "") .. "…"
	end

	return teamName
end

function ClubSides.tileName(value: string)
	local v = {}

	for k in string.gmatch(value, "%S+") do
		local v2 = utf8.len(k) or #k

		if ClubSides.BREAK < v2 then
			local v3 = math.ceil(v2 / 2)
			local v4 = utf8.offset(k, v3 + 1) or #k + 1
			k = string.sub(k, 1, v4 - 1) .. "\n" .. string.sub(k, v4)
		end

		table.insert(v, k)
	end

	return table.concat(v, " ")
end

local function units(teamName: string)
	local total = 0

	for _, v in utf8.codes(teamName) do
		total += (v == 87 or v == 77) and 1.35 or v == 32 and 0.5 or 1
	end

	return total
end

function ClubSides.fillRaw(value: string, p)
	return (string.gsub(value, "{(%d+)}", function(p2: string)
		return p[tonumber(p2)] or ""
	end))
end

function ClubSides.pack(p: string, list)
	return p .. ClubSides.SEP .. table.concat(list, ClubSides.SEP)
end

function ClubSides.unpack(value)
	if type(value) ~= "string" or value == "" then
		return nil, {}
	end

	local v = string.split(value, ClubSides.SEP)
	return table.remove(v, 1), v
end

function ClubSides.lineNames(p: number?)
	local teamName = ClubSides.teamName("Blue")
	local teamName2 = ClubSides.teamName("Red")

	if units(teamName) + units(teamName2) > (p or ClubSides.LINE_UNITS) then
		return ClubSides.shortName("Blue"), ClubSides.shortName("Red")
	end

	return teamName, teamName2
end

function ClubSides.scoreLine(p: number, p2: number, p3: number?)
	if not ClubSides.any() then
		return nil, {}
	end

	local lineNames, v = ClubSides.lineNames(p3)
	return "{1} {2} - {3} {4}", { lineNames, tostring(p), tostring(p2), v }
end

ClubSides.COLORS_ATTR = "SideColors"
local v = nil
local function colorList()
	if v == nil then
		local clubs = script.Parent:FindFirstChild("Clubs")
		local success, result = pcall(function()
			if clubs and clubs:IsA("ModuleScript") then
				local module = require(clubs)
				return module
			end

			return nil
		end)

		if not success or type(result) ~= "table" or type(result.COLORS) ~= "table" then
			result = false
		end

		v = result
	end

	return if v then v.COLORS else nil
end

function ClubSides.colorSides()
	return ClubSides.on() and type(workspace:GetAttribute(ClubSides.COLORS_ATTR)) == "string"
end

function ClubSides.colorOf(p: string)
	local attribute = workspace:GetAttribute(ClubSides.COLORS_ATTR)

	if type(attribute) ~= "string" or not ClubSides.on() then
		return nil
	end

	local v2, v3 = string.match(attribute, "^(%d+),(%d+)$")

	if p == "Blue" then
		v3 = v2
	elseif p ~= "Red" then
		v3 = nil
	end

	local v4 = tonumber(v3)
	local v5 = colorList()
	return if v4 and v5 and v5[v4] then v4 else nil
end

local v2 = nil
local v3 = false
local v4 = {}
local function askTranslator() -- 2 equivalent calls inferred from this helper
	if v3 or not RunService:IsClient() then
		return
	end

	v3 = true
	task.spawn(function()
		local success, result = pcall(function()
			return LocalizationService:GetTranslatorForPlayerAsync(Players.LocalPlayer)
		end)

		if success and result then
			v2 = result
			table.clear(v4)

			if ClubSides.colorSides() then
				ClubSides.repaint()
			end
		end
	end)
end
function ClubSides.warm()
	if not v3 then
		if not RunService:IsClient() then
			return
		end

		v3 = true
		task.spawn(function()
			local success, result = pcall(function()
				return LocalizationService:GetTranslatorForPlayerAsync(Players.LocalPlayer)
			end)

			if success and result then
				v2 = result
				table.clear(v4)

				if ClubSides.colorSides() then
					ClubSides.repaint()
				end
			end
		end)
	end
end

function ClubSides.repaint()
	if not RunService:IsClient() then
		return
	end

	for _, v5 in { "Blue", "Red" } do
		local v6 = "Club" .. v5 .. "Name"
		local attribute = workspace:GetAttribute(v6)

		if type(attribute) == "string" and attribute ~= "" then
			workspace:SetAttribute(v6, attribute .. " ")
			workspace:SetAttribute(v6, attribute)
		end

		local v7 = "Club" .. v5 .. "Color"
		local attribute2 = workspace:GetAttribute(v7)

		if typeof(attribute2) ~= "Color3" then
			continue
		end

		local workspace2 = workspace
		local r = attribute2.R
		local g = attribute2.G
		local v8

		if attribute2.B > 0.5 then
			v8 = attribute2.B - 0.02
		else
			v8 = attribute2.B + 0.02
		end

		workspace2:SetAttribute(v7, Color3.new(r, g, v8))
		workspace:SetAttribute(v7, attribute2)
	end
end

local v5 = { GOLD = "GOLD (CLUB COLOUR)", ["LIGHT BLUE"] = "SKY" }

ClubSides.SIDE_NAMES = {
	SKY = "LIGHT BLUE",
	MAGENTA = "PINK",
	ROSE = "PINK",
	FOREST = "GREEN",
	MINT = "GREEN",
	LILAC = "PURPLE"
}

function ClubSides.colorName(p: number)
	local v6 = colorList()
	local v7 = v6 and v6[p]
	local v8 = string.upper((tostring(not v7 and "" or v7.name)))
	return ClubSides.SIDE_NAMES[v8] or v8
end

function ClubSides.colorWord(p: string)
	local color2 = ClubSides.colorOf(p)

	if not color2 then
		return nil
	end

	local v6 = ClubSides.colorName(color2)

	if not RunService:IsClient() then
		return v6
	end

	local v7 = v4[color2]

	if v7 then
		return v7
	end

	askTranslator() -- inferred equivalent call
	local v8 = v2

	if not v8 then
		return v6
	end

	local v9 = v5[v6] or v6
	local success, result = pcall(function()
		return v8:Translate(game, v9)
	end)

	if success and type(result) == "string" and result ~= "" and result ~= v9 then
		v6 = result
	end

	v4[color2] = v6
	return v6
end

function ClubSides.nameOf(p: string)
	local attribute = workspace:GetAttribute("Club" .. p .. "Name")

	if type(attribute) == "string" and attribute ~= "" then
		return ClubSides.colorWord(p) or attribute
	end

	return attribute
end

function ClubSides.rawName(value: string)
	if ClubSides.on() then
		local attribute = workspace:GetAttribute("Club" .. value .. "Name")

		if type(attribute) == "string" and attribute ~= "" then
			return string.upper(attribute)
		end
	end

	return string.upper(value)
end

local function localValues(p)
	if not ClubSides.colorSides() then
		return p
	end

	local colorWords = {}

	for _, v6 in { "Blue", "Red" } do
		local colorWord = ClubSides.colorWord(v6)

		if colorWord then
			colorWords[ClubSides.rawName(v6)] = colorWord
		end
	end

	local clone = table.clone(p)

	for k, v6 in clone do
		local v7 = colorWords[v6]

		if v7 then
			clone[k] = v7
		end
	end

	return clone
end

local function translatedPattern(value: string)
	askTranslator() -- inferred equivalent call
	local v6 = v2

	if not v6 then
		return value
	end

	local success, result = pcall(function()
		return v6:Translate(game, value)
	end)

	if success and type(result) == "string" and result ~= "" and result ~= value then
		return result
	end

	if not ClubSides.colorSides() then
		return value
	end

	local v7 = string.gsub(value, "{(%d+)}", "{%1:translate}")

	if v7 ~= value then
		local success2, result2 = pcall(function()
			return v6:Translate(game, v7)
		end)

		if success2 and type(result2) == "string" and result2 ~= "" and result2 ~= v7 then
			return (string.gsub(result2, "{(%d+):translate}", "{%1}"))
		end
	end

	return value
end

local function wordAt(value: string, p: number): boolean -- 4 equivalent calls inferred from this helper
	return p >= 1 and p <= #value and string.find(string.sub(value, p, p), "[%w']") ~= nil
end

function ClubSides.localLine(value: string)
	if not RunService:IsClient() or not ClubSides.colorSides() or value == "" then
		return nil
	end

	local rawNames = {}

	for _, v6 in { "Blue", "Red" } do
		local rawName = ClubSides.rawName(v6)

		if rawName == "" or table.find(rawNames, rawName) then
			continue
		end

		table.insert(rawNames, rawName)
	end

	table.sort(rawNames, function(a: string, b: string): boolean
		return #a > #b
	end)

	local v6 = #value
	local total = 1
	local v7 = {}
	local v8 = {}
	local flag = false

	while total <= v6 do
		local v9 = nil

		if not wordAt(value, total - 1) then -- inferred equivalent call
			for _, v10 in rawNames do
				if string.sub(value, total, total + #v10 - 1) == v10 and not wordAt(value, total + #v10) then -- inferred equivalent call
					v9 = v10
					break
				end
			end
		end

		if v9 then
			table.insert(v7, v9)
			table.insert(v8, "{" .. #v7 .. "}")
			total += #v9
			flag = true
		else
			local v10 = wordAt(value, total - 1) -- inferred equivalent call
			local v11

			if not v10 then
				v11 = string.match(value, "^%d+", total)
			end

			if v11 and not wordAt(value, total + #v11) then -- inferred equivalent call
				table.insert(v7, v11)
				table.insert(v8, "{" .. #v7 .. "}")
				total += #v11
				continue
			end

			table.insert(v8, (string.sub(value, total, total)))
			total += 1
		end
	end

	if flag then
		return ClubSides.fill(table.concat(v8), v7)
	end

	return nil
end

function ClubSides.fill(p: string, p2)
	if RunService:IsClient() then
		p = translatedPattern(p)
		p2 = localValues(p2)
	end

	return ClubSides.fillRaw(p, p2)
end

ClubSides.MIN_PX = 9
ClubSides.CUT_TINY = 10
local TextService = game:GetService("TextService")

function ClubSides.tinyName(p: string)
	local attribute = workspace:GetAttribute("Club" .. p .. "Crest")
	local selected

	if type(attribute) == "string" then
		selected = string.match(attribute, "%.([A-Z]*)$")
	end

	if selected and selected ~= "" then
		return selected
	end

	local teamName = ClubSides.teamName(p)
	local v6 = utf8.len(teamName)

	if v6 and ClubSides.CUT_TINY < v6 then
		local v7 = utf8.offset(teamName, ClubSides.CUT_TINY + 1) or #teamName + 1
		return string.gsub(string.sub(teamName, 1, v7 - 1), "%s+$", "") .. "…"
	end

	return teamName
end

local v6 = {}
local v7 = {}

local function tooSmall(data, full: string)
	local absoluteSize = data.AbsoluteSize

	if absoluteSize.X <= 1 or absoluteSize.Y <= 1 then
		return false
	end

	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Text = full
	getTextBoundsParams.Font = data.FontFace
	getTextBoundsParams.Size = ClubSides.MIN_PX
	getTextBoundsParams.Width = not data.TextWrapped and 100000 or absoluteSize.X
	local success, result = pcall(function()
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)

	if success then
		if typeof(result) == "Vector2" then
			success = result.X > absoluteSize.X + 0.5 or result.Y > absoluteSize.Y + 0.5
		else
			success = false
		end
	end

	return success
end

local function refit(instance) -- 2 equivalent calls inferred from this helper
	local v8 = v6[instance]

	if not v8 then
		return
	end

	if v8.busy then
		v8.again = true
		return
	end

	v8.busy = true
	task.spawn(function()
		while true do
			v8.again = false
			local x = instance.AbsoluteSize.X
			local y = instance.AbsoluteSize.Y
			v8.w = x
			v8.h = y
			local short = tooSmall(instance, v8.full)

			if v6[instance] ~= v8 then
				break
			end

			v8.short = short
			local text

			if short then
				text = ClubSides.tinyName(v8.team)
			else
				text = v8.full
			end

			if instance.Text ~= text then
				instance.Text = text
			end

			if not v8.again then
				v8.busy = false
				break
			end
		end
	end)
end

function ClubSides:fitName(team: string, text: string)
	local v8 = v6[self]

	if v8 and v8.team == team and v8.full == text then
		if v8.short then
			text = ClubSides.tinyName(team)
		end

		if self.Text ~= text then
			self.Text = text
		end
	else
		v6[self] = {
			team = team,
			full = text,
			w = 0,
			h = 0,
			short = false,
			busy = false,
			again = false
		}
		self.Text = text

		if not v7[self] then
			v7[self] = true
			self.Destroying:Once(function()
				v6[self] = nil
				v7[self] = nil
			end)
			self:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				local v9 = v6[self]

				if v9 and (math.abs(self.AbsoluteSize.X - v9.w) >= 2 or math.abs(self.AbsoluteSize.Y - v9.h) >= 2) then
					refit(self) -- inferred equivalent call
				end
			end)
		end

		refit(self) -- inferred equivalent call
	end
end

function ClubSides.unfit(p)
	v6[p] = nil
end

local v8 = {}
function ClubSides:paintTag(state, p: string)
	local club = ClubSides.club(p)
	local backgroundColor

	if club then
		backgroundColor = ClubSides.teamColor(p)
	end

	local v9 = v8[self]

	if club and backgroundColor then
		if not v9 then
			v9 = {
				text = state.Text,
				auto = state.AutoLocalize,
				bg = self.BackgroundColor3,
				ink = state.TextColor3
			}
			v8[self] = v9
			self.Destroying:Once(function()
				v8[self] = nil
			end)
		end

		self.BackgroundColor3 = backgroundColor
		state.AutoLocalize = false
		local textColor

		if 0.299 * backgroundColor.R + 0.587 * backgroundColor.G + 0.114 * backgroundColor.B > 0.62 then
			textColor = color
		else
			textColor = v9.ink
		end

		state.TextColor3 = textColor
		ClubSides.fitName(state, p, string.upper(club))
	elseif v9 then
		v8[self] = nil
		ClubSides.unfit(state)
		self.BackgroundColor3 = v9.bg
		state.AutoLocalize = v9.auto
		state.Text = v9.text
		state.TextColor3 = v9.ink
	end
end

return ClubSides