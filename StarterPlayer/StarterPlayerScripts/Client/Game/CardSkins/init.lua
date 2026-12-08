local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local cardSkins = Game:WaitForChild("CardSkins")
local module = require(cardSkins)
local CardMotion = require((script:WaitForChild("CardMotion")))

local LocalPlayer = Players.LocalPlayer

local CardSkins = {}

local v = { HelpButton = true }

local bindableEvent = Instance.new("BindableEvent")
CardSkins.changed = bindableEvent.Event

local function commas(p: number) -- 5 equivalent calls inferred from this helper
	return (tostring((math.floor(p + 0.5))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

CardSkins.commas = commas

local function percent(winRate: number?) -- 1 equivalent call inferred from this helper
	if winRate then
		return tostring((math.floor(winRate * 100 + 0.5))) .. "%"
	end

	return "-"
end

local function timeText(timePlayed: number) -- 1 equivalent call inferred from this helper
	local v2 = math.floor(timePlayed / 60)
	local v3 = v2 // 60

	if v3 > 0 then
		return commas(v3) .. "H " .. tostring(v2 % 60) .. "M" -- inferred equivalent call
	end

	return tostring(v2) .. "M"
end

local function at(instance, ...)
	for _, childName in { ... } do
		if not instance then
			return nil
		end

		instance = instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(instance, text: string, ...)
	local label = at(instance, ...)

	if label and label:IsA("TextLabel") and label.Text ~= text then
		label.Text = text
	end
end

local templates = nil
local function templateOf(p: string)
	if not templates then
		templates = cardSkins:WaitForChild("Templates", 10)
	end

	local v2 = module.get(p)
	local frame

	if v2 and templates then
		frame = templates:FindFirstChild(v2.template)
	end

	return if frame and frame:IsA("Frame") then frame else nil
end

function CardSkins.card(p: string)
	local v2 = templateOf(p)

	if not v2 then
		return nil
	end

	local skinCard = v2:Clone()
	skinCard.Name = "SkinCard"
	skinCard.Visible = true
	CardMotion.still(skinCard)
	return skinCard
end

local set = {}
function CardSkins.preload(p: string)
	if p == "" or set[p] or not module.get(p) then
		return
	end

	set[p] = true
	task.spawn(function()
		local v2 = templateOf(p)

		if v2 then
			pcall(ContentProvider.PreloadAsync, ContentProvider, { v2 })
		end
	end)
end

local function scaleAbove(guiObject)
	local v2 = 1

	while guiObject and guiObject:IsA("GuiObject") do
		local uiScale = guiObject:FindFirstChildWhichIsA("UIScale")

		if uiScale then
			v2 *= uiScale.Scale
		end

		guiObject = guiObject.Parent
	end

	return if v2 > 0 then v2 else 1
end

function CardSkins:fit(parent)
	self.AnchorPoint = Vector2.new(0.5, 0.5)
	self.Position = UDim2.fromScale(0.5, 0.5)
	self.Size = UDim2.fromOffset(600, 940)
	local v2 = self:FindFirstChildWhichIsA("UIScale")

	if not v2 then
		v2 = Instance.new("UIScale")
		v2.Parent = self
	end

	local function refit() -- 1 equivalent call inferred from this helper
		local absoluteSize = parent.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local scale = math.min(absoluteSize.X / 600, absoluteSize.Y / 940) / scaleAbove(parent)

		if math.abs(v2.Scale - scale) > 0.0001 then
			v2.Scale = scale
		end
	end
	self.Parent = parent
	refit() -- inferred equivalent call
	return parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
end

function CardSkins.fill(instance, data, p, flag: boolean?)
	local v2 = instance:GetAttribute("Kind") == "Country"
	setText(instance, not data.overall and "-" or tostring(data.overall), "Info", "Rating")
	setText(instance, data.position or "-", "Info", "Position")
	setText(instance, commas(data.potm or 0), "Info", "Potm") -- inferred equivalent call
	local v3 = timeText(data.timePlayed or 0) -- inferred equivalent call

	if v2 then
		v3 = string.lower(v3)
	end

	setText(instance, v3, "Info", "Time")
	local label = at(instance, "NameBar", "NameTag")

	if label and label:IsA("TextLabel") then
		label.AutoLocalize = false
		local text = not p and "" or string.upper(p.DisplayName)

		if label.Text ~= text then
			label.Text = text
		end
	end

	local label2 = at(instance, "NameBar", "UserTag")

	if label2 and label2:IsA("TextLabel") then
		label2.AutoLocalize = false
		local text = not p and "" or "@" .. p.Name

		if label2.Text ~= text then
			label2.Text = text
		end
	end

	setText(instance, commas(data.matches or 0), "Totals", "Matches", "Value") -- inferred equivalent call
	setText(instance, commas(data.goals or 0), "Totals", "Goals", "Value") -- inferred equivalent call
	setText(instance, commas(data.assists or 0), "Totals", "Assists", "Value") -- inferred equivalent call
	setText(instance, percent(data.winRate), "Totals", "WinRate", "Value") -- inferred equivalent call
	local info = instance:FindFirstChild("Info")

	if info then
		for _, guiObject in info:GetChildren() do
			if not (guiObject:IsA("GuiObject") and guiObject.Name ~= "Rating" and guiObject.Name ~= "RatingLabel") then
				continue
			end

			local visible

			if guiObject.Name == "Rule3" and v2 then
				visible = false
			else
				visible = not flag
			end

			if guiObject.Visible ~= visible then
				guiObject.Visible = visible
			end
		end
	end
end

local object = setmetatable({}, { __mode = "k" })

local function undress(guiObject)
	local v2 = object[guiObject]

	if not v2 then
		return
	end

	object[guiObject] = nil

	if v2.stop then
		v2.stop()
	end

	v2.fitConn:Disconnect()
	v2.card:Destroy()

	for k, visible in v2.hidden do
		if k.Parent == guiObject then
			k.Visible = visible
		end
	end

	if v2.help and v2.help.obj.Parent == guiObject then
		v2.help.obj.Position = v2.help.pos
	end
end

function CardSkins.dress(guiObject, id: string, p, p2)
	if not (guiObject and guiObject:IsA("GuiObject")) then
		return
	end

	if id == "" or not module.get(id) then
		undress(guiObject)
		return
	end

	local v2 = object[guiObject]

	if v2 and v2.id ~= id then
		undress(guiObject)
		v2 = nil
	end

	if not v2 then
		local card = CardSkins.card(id)

		if not card then
			return
		end

		card.ZIndex = 3
		local visibilityByGuiObject = {}

		for _, guiObject2 in guiObject:GetChildren() do
			if not guiObject2:IsA("GuiObject") or v[guiObject2.Name] then
				continue
			end

			visibilityByGuiObject[guiObject2] = guiObject2.Visible
			guiObject2.Visible = false
		end

		local helpButton = guiObject:FindFirstChild("HelpButton")
		local help

		if helpButton and helpButton:IsA("GuiObject") then
			help = { obj = helpButton, pos = helpButton.Position }
			helpButton.Position -= UDim2.fromScale(0, 0.051)
		end

		v2 = {
			id = id,
			card = card,
			fitConn = CardSkins.fit(card, guiObject),
			hidden = visibilityByGuiObject,
			help = help
		}
		object[guiObject] = v2
	end

	local guiObject2 = at(guiObject, "Info", "Position")
	local v3 = guiObject2 ~= nil and guiObject2:IsA("GuiObject") and not guiObject2.Visible
	CardSkins.fill(v2.card, p, p2, v3)
end

function CardSkins.viewport(guiObject)
	local v2

	if guiObject and guiObject:IsA("GuiObject") then
		v2 = object[guiObject]
	end

	local player = v2 and v2.card:FindFirstChild("Player")

	if player and player:IsA("ViewportFrame") then
		return player
	end

	return nil
end

function CardSkins.active(guiObject, flag: boolean, value: string?)
	local v2

	if guiObject and guiObject:IsA("GuiObject") then
		v2 = object[guiObject]
	end

	if not v2 then
		return
	end

	local quality = flag and (value or "full") or nil

	if quality == v2.quality then
		return
	end

	if v2.stop then
		v2.stop()
		v2.stop = nil
	end

	v2.quality = quality

	if quality then
		if quality == "full" then
			quality = CardMotion.quality()
		end

		v2.stop = CardMotion.play(v2.card, quality)
	end
end

function CardSkins.play(p, value: string?)
	local v2 = value or "full"

	if v2 == "full" then
		v2 = CardMotion.quality()
	end

	return CardMotion.play(p, v2)
end

local v2 = nil
local v3 = nil

local v4 = nil
local v5 = nil
local v6 = nil
local v7 = 0
local v8 = -1e999
local flag = false
local v9 = false

function CardSkins.mine()
	local attribute = LocalPlayer:GetAttribute(module.MINE)

	if attribute ~= v3 then
		v3 = attribute
		v2 = nil

		if type(attribute) == "string" then
			local success, result = pcall(HttpService.JSONDecode, HttpService, attribute)

			if success and type(result) == "table" then
				v2 = result
			end
		end
	end

	return v2 or { o = {}, n = {}, c = 0, u = {} }
end

function CardSkins.owns(p: string): boolean
	if p == "" then
		return true
	end

	local mine = CardSkins.mine()
	return type(mine.o) == "table" and table.find(mine.o, p) ~= nil
end

local function picked() -- 1 equivalent call inferred from this helper
	if v4 ~= nil and v7 == 0 and not flag and (module.canon(LocalPlayer:GetAttribute(module.EQUIPPED)) or "") == v4 then
		v4 = nil
	end

	return v4
end

local function send() -- 1 equivalent call inferred from this helper
	flag = false
	local v10 = v4

	if v10 == nil or v10 == v5 and (v7 > 0 or v6 == v5) then
		return
	end

	v5 = v10
	v8 = os.clock()
	v7 += 1
	Net:RemoteEvent(module.REMOTE):FireServer("equip", v10)
end

local function queueSend()
	if flag then
		return
	end

	local v10 = v8 + 0.5 - os.clock()

	if v10 <= 0 then
		flag = false
		local v11 = v4

		if v11 == nil then
			return
		end

		if v11 == v5 then
			if v7 > 0 or v6 == v5 then
				return
			end
		end

		v5 = v11
		v8 = os.clock()
		v7 += 1
		Net:RemoteEvent(module.REMOTE):FireServer("equip", v11)
	else
		flag = true
		task.delay(v10, send)
	end
end

function CardSkins.worn()
	return picked() or module.wornBy(LocalPlayer) -- inferred equivalent call
end

function CardSkins.equip(p: string)
	local v10 = p == "" and "" or module.canon(p)

	if not module.isOn() or v10 == nil or not CardSkins.owns(v10) or v10 == CardSkins.worn() then
		return
	end

	v4 = v10
	v9 = false
	bindableEvent:Fire()

	if flag then
		return
	end

	local v11 = v8 + 0.5 - os.clock()

	if v11 <= 0 then
		flag = false
		local v12 = v4

		if v12 == nil then
			return
		end

		if v12 == v5 then
			if v7 > 0 or v6 == v5 then
				return
			end
		end

		v5 = v12
		v8 = os.clock()
		v7 += 1
		Net:RemoteEvent(module.REMOTE):FireServer("equip", v12)
	else
		flag = true
		task.delay(v11, send)
	end
end

function CardSkins.seen(p: string)
	Net:RemoteEvent(module.REMOTE):FireServer("seen", p)
end

local bindableEvent2 = Instance.new("BindableEvent")
CardSkins.points = bindableEvent2.Event
CardSkins.lastPoints = nil

local flag2 = false
function CardSkins.OnStart()
	if flag2 then
		return
	end

	flag2 = true

	function module.localWorn(p)
		if p ~= LocalPlayer then
			return nil
		end

		if
			v4 ~= nil
			and v7 == 0
			and not flag
			and (module.canon(LocalPlayer:GetAttribute(module.EQUIPPED)) or "") == v4
		then
			v4 = nil
		end

		return v4
	end

	local function fire() -- 1 equivalent call inferred from this helper
		bindableEvent:Fire()
	end
	ReplicatedStorage:GetAttributeChangedSignal(module.ON):Connect(fire)
	ReplicatedStorage:GetAttributeChangedSignal(module.PACKS):Connect(fire)
	LocalPlayer:GetAttributeChangedSignal(module.MINE):Connect(fire)
	LocalPlayer:GetAttributeChangedSignal(module.EQUIPPED):Connect(fire)
	Net:Connect(module.REMOTE, function(p, add, value)
		if p == "equipped" then
			v7 = math.max(0, v7 - 1)
			v6 = type(add) ~= "string" and "" or add

			if v7 == 0 and not flag and v4 ~= nil and v6 ~= v4 then
				if v9 or not CardSkins.owns(v4) then
					v4 = nil
				else
					v9 = true

					if not flag then
						local v10 = v8 + 0.5 - os.clock()

						if v10 <= 0 then
							send() -- inferred equivalent call
						else
							flag = true
							task.delay(v10, send)
						end
					end
				end
			end

			fire() -- inferred equivalent call
		elseif p == "points" and type(add) == "number" and type(value) == "number" then
			CardSkins.lastPoints = { add = add, total = value, at = os.clock() }
			bindableEvent2:Fire(add, value)
		end
	end)

	local reveal = script:FindFirstChild("Reveal")

	if reveal and reveal:IsA("ModuleScript") then
		task.spawn(function()
			local success, result = pcall(function()
				local module2 = require(reveal)
				module2.start(CardSkins)
			end)

			if not success then
				warn("[CardSkins] reveal: " .. tostring(result))
			end
		end)
	end
end

return CardSkins