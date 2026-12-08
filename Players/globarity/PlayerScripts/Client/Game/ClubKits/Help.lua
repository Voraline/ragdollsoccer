local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local LocalizationService = game:GetService("LocalizationService")

local Net = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net")))
local Clubs = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("Clubs")))

local Help = {}
Help.__index = Help

Help.ATTR = "ClubHelpSeen"
Help.ACTION = "helpSeen"
Help.BUMP_EVERY = 3
Help.GLOW = 0.8
Help.MIN_TEXT = 8

Help.CARDS = {
	arm = {
		title = "WHO WEARS THE ARMBAND",
		ordered = true,
		rows = {
			{ head = "THE OWNER", text = "If the owner is playing, they wear it." },
			{
				head = "THIS WEEK'S TOP BACKER",
				text = "If not, this week's biggest giver to the club wears it."
			},
			{
				head = "THE BEST RATED PLAYER",
				text = "If not, the player with the best card rating wears it."
			}
		},
		note = "Picked at kick-off from the players on the pitch. If the captain leaves, no one else wears it that match. Classic is free, and the other styles are unlocked with club bank coins."
	},
	bank = {
		title = "HOW THE CLUB BANK WORKS",
		ordered = true,
		rows = {
			{
				head = "ANYONE CAN GIVE",
				text = "Members and fans give coins or Club Funds. Nobody can take coins out."
			},
			{
				head = "THE OWNER SPENDS IT",
				text = "Only the owner unlocks patterns, crest parts and armbands for everyone."
			},
			{
				head = "SAVING FOR A GOAL",
				text = "The owner picks the next unlock. Everyone sees how close it is."
			}
		},
		note = "Top backers reset every Monday. The top three get a star, and this week's top backer can wear the captain's armband."
	},
	bankwin = {
		title = "GIVING TO THE BANK",
		ordered = false,
		rows = {
			{
				head = "DONATE COINS",
				text = "Give 100, 500 or 1,000 of your own coins, as often as you like."
			},
			{
				head = "CLUB FUNDS",
				text = "Robux packs that give the club 20% more coins than a coin bundle."
			},
			{
				head = "TOP BACKERS",
				text = "Everything you give this week counts. The board resets every Monday."
			}
		},
		note = "Bank coins only buy club items for everyone. They can't buy packs, and they can't be taken out."
	},
	donate = {
		title = "BACKING A CLUB",
		ordered = false,
		rows = {
			{
				head = "ANY CLUB",
				text = "You can back any club, even one you're not in. Fans get a FAN tag on its board."
			},
			{
				head = "WHERE IT GOES",
				text = "Into the club's bank. Only its owner spends it, on items for the whole club."
			},
			{
				head = "NO WAY BACK",
				text = "Coins you give can't be returned or passed on to anyone."
			}
		},
		note = "You can give once every 5 seconds."
	},
	unlock = {
		title = "UNLOCKING FOR THE CLUB",
		ordered = false,
		rows = {
			{
				head = "SAVE FOR IT",
				text = "The owner makes it the club's goal, so everyone can chip in."
			},
			{
				head = "FINISH NOW",
				text = "On the goal, the bank pays what it has and Robux covers the rest."
			},
			{
				head = "NEVER WASTED",
				text = "If the club has it by the time a Robux unlock goes through, the bank gets its value in coins."
			}
		},
		note = "Only the owner spends the bank. Members can chip in, finish the goal or gift an item."
	}
}

local function find(instance, ...)
	for _, childName in { ... } do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local v = nil
task.spawn(function()
	local success, translatorForPlayerAsync = pcall(
		LocalizationService.GetTranslatorForPlayerAsync,
		LocalizationService,
		Players.LocalPlayer
	)

	if success then
		v = translatorForPlayerAsync
	end
end)

local function shownScale(card)
	local v2 = 1

	while card do
		local uiScale = card:FindFirstChildOfClass("UIScale")

		if uiScale then
			v2 *= uiScale.Scale
		end

		card = card.Parent
	end

	return if v2 > 0 then v2 else 1
end

local function biggest(data, p: number)
	local width = data.AbsoluteSize.X / p
	local v2 = data.AbsoluteSize.Y / p
	local text = data.Text

	if width < 4 or v2 < 4 or text == "" then
		return nil
	end

	if v and data.AutoLocalize then
		local success, result = pcall(function()
			return v:Translate(data, text)
		end)

		if success and type(result) == "string" and result ~= "" then
			text = result
		end
	end

	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Text = text
	getTextBoundsParams.Font = data.FontFace
	getTextBoundsParams.Width = width
	local function fits(size: number) -- 1 equivalent call inferred from this helper
		getTextBoundsParams.Size = size
		local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)

		if success then
			if textBoundsAsync.X <= width + 0.5 then
				success = textBoundsAsync.Y <= v2 + 0.5
			else
				success = false
			end
		end

		return success
	end

	local v3 = Help.MIN_TEXT
	local v4 = math.max(Help.MIN_TEXT, (math.min(100, (math.floor(v2)))))

	while v3 < v4 do
		local size = (v3 + v4 + 1) // 2

		if fits(size) then -- inferred equivalent call
			v3 = size
		else
			v4 = size - 1
		end
	end

	return v3
end

local function cap(parent, maxTextSize: number?) -- 2 equivalent calls inferred from this helper
	parent.TextScaled = true
	local even = parent:FindFirstChild("Even")

	if maxTextSize then
		if not even then
			even = Instance.new("UITextSizeConstraint")
			even.Name = "Even"
			even.MinTextSize = 1
			even.Parent = parent
		end

		even.MaxTextSize = maxTextSize
	elseif even then
		even:Destroy()
	end
end

local function seenList()
	local attribute = Players.LocalPlayer:GetAttribute(Help.ATTR)

	if type(attribute) ~= "string" then
		return nil
	end

	local result = {}

	for _, v2 in string.split(attribute, ",") do
		if v2 ~= "" then
			result[v2] = true
		end
	end

	return result
end

function Help.new(api)
	local header = api.header
	local content = api.content or header and header.Parent
	local button = find(header, "Help")
	local ring = find(header, "HelpRing")
	local root = find(content, "HelpCard")
	local card = find(root, "Card")
	local template = find(card, "Rows", "Template")

	if not (button and button:IsA("GuiButton") and ring and root and card and template and find(card, "Head", "Title") and find(card, "Head", "Close") and find(card, "Note") and find(card, "Ok")) then
		return nil
	end

	template.Visible = false
	local object = setmetatable({
		api = api,
		button = button,
		ring = ring,
		newTag = find(button, "New"),
		root = root,
		card = card,
		template = template,
		rows = {},
		key = nil,
		seenHere = {},
		token = 0,
		glow = nil,
		evenToken = 0,
		evenSizes = {}
	}, Help)

	button.Visible = false
	ring.Visible = false
	root.Visible = false

	card:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if root.Visible then
			object:_even()
		end
	end)
	api.bind(button, function()
		object:open()
	end)
	api.bind(find(card, "Head", "Close"), function()
		object:close()
	end)
	api.bind(find(card, "Ok"), function()
		object:close()
	end)
	Players.LocalPlayer:GetAttributeChangedSignal(Help.ATTR):Connect(function()
		object:_paintNew()
	end)
	return object
end

function Help:isNew(p: string): boolean
	if self.seenHere[p] then
		return false
	end

	local v2 = seenList()
	return v2 ~= nil and not v2[p]
end

function Help:_paintNew()
	local key = self.key
	local visible

	if key == nil then
		visible = false
	else
		visible = self:isNew(key)
	end

	local newTag = self.newTag

	if newTag then
		newTag.Visible = visible
	end

	self.ring.Visible = visible
	self.token += 1

	if self.glow then
		self.glow:Cancel()
		self.glow = nil
	end

	if not visible then
		return
	end

	self.ring.BackgroundTransparency = 0.8
	local tween = TweenService:Create(
		self.ring,
		TweenInfo.new(Help.GLOW, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ BackgroundTransparency = 0.25 }
	)

	tween:Play()
	self.glow = tween
	local uiScale = newTag and newTag:FindFirstChildOfClass("UIScale")

	if uiScale then
		local token = self.token
		task.spawn(function()
			while token == self.token do
				uiScale.Scale = 1
				TweenService:Create(
					uiScale,
					TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
					{ Scale = 1.18 }
				):Play()
				task.wait(Help.BUMP_EVERY)
			end

			uiScale.Scale = 1
		end)
	end
end

function Help:show(p: string?)
	if p ~= nil and not Help.CARDS[p] then
		p = nil
	end

	if p == self.key then
		return
	end

	self.key = p
	self.button.Visible = p ~= nil

	if p == nil then
		self:close()
	end

	self:_paintNew()
end

function Help:open()
	local key = self.key
	local v2

	if key then
		v2 = Help.CARDS[key]
	end

	if not (key and v2) then
		return
	end

	local card = self.card
	local find_2 = find(card, "Head", "Title")
	find_2.Text = v2.title
	local find_3 = find(card, "Note")
	find_3.Text = v2.note or ""

	for _, row in self.rows do
		row:Destroy()
	end

	table.clear(self.rows)
	local v3 = 1 / math.max(#v2.rows, 3)

	for k, row in v2.rows do
		local clone = self.template:Clone()
		clone.Name = "Row" .. k
		clone.LayoutOrder = k
		clone.Size = UDim2.fromScale(1, v3)
		local v4 = find(clone, "Badge")

		if v4 then
			v4.Visible = v2.ordered
			local v5 = find(v4, "Label")

			if v5 then
				v5.Text = tostring(k)
			end
		end

		local find_4 = find(clone, "Head")
		find_4.Text = row.head
		local find_5 = find(clone, "Text")
		find_5.Text = row.text

		if not v2.ordered then
			for _, v5 in { "Head", "Text" } do
				local v6 = find(clone, v5)
				v6.Position = UDim2.new(0, 0, v6.Position.Y.Scale, 0)
				v6.Size = UDim2.new(1, 0, v6.Size.Y.Scale, 0)
			end
		end

		if self.api.window and self.api.window.adopt then
			self.api.window:adopt(clone, self.template)
		end

		clone.Visible = true
		clone.Parent = self.template.Parent
		table.insert(self.rows, clone)
	end

	self.root.Visible = true
	self:_even()

	if self:isNew(key) then
		self.seenHere[key] = true
		self:_paintNew()
		task.spawn(function()
			for i = 1, 2 do
				local success, result = pcall(function()
					return Net:Invoke(Clubs.ASK, Help.ACTION, key)
				end)

				if success and result == true then
					break
				end

				task.wait(i * 3)
			end
		end)
	end
end

function Help:_even()
	local key = self.key

	if not key then
		return
	end

	local v2 = {}
	local v3 = {}

	for _, row in self.rows do
		local v4 = find(row, "Head")
		local v5 = find(row, "Text")

		if v4 then
			table.insert(v2, v4)
		end

		if v5 then
			table.insert(v3, v5)
		end
	end

	local v4 = find(self.card, "Note")

	if v4 and v4.Text ~= "" then
		table.insert(v3, v4)
	end

	local v5 = shownScale(self.card)
	local v6 = self.card.AbsoluteSize / v5
	local v7 = string.format("%s|%d|%d", key, math.floor(v6.X + 0.5), (math.floor(v6.Y + 0.5)))
	local function put(maxTextSize: number?, maxTextSize2: number?)
		for _, v8 in v2 do
			cap(v8, maxTextSize) -- inferred equivalent call
		end

		for _, v8 in v3 do
			cap(v8, maxTextSize2) -- inferred equivalent call
		end
	end
	local evenSiz = self.evenSizes[v7]

	if evenSiz then
		put(evenSiz[1], evenSiz[2])
		return
	end

	self.evenToken += 1
	local evenToken = self.evenToken
	put(nil, nil)

	if v6.X < 8 or v6.Y < 8 then
		return
	end

	task.spawn(function()
		task.wait()

		if evenToken ~= self.evenToken then
			return
		end

		local v8 = shownScale(self.card)
		local v9 = 0
		local v10 = { 1e999, 1e999 }

		for k, v11 in { v2, v3 } do
			for _, v12 in v11 do
				v9 += 1
				local v13 = v12
				task.spawn(function()
					local v14 = biggest(v13, v8)

					if v14 then
						v10[k] = math.min(v10[k], v14)
					end

					v9 -= 1
				end)
			end
		end

		while v9 > 0 do
			task.wait()
		end

		if evenToken ~= self.evenToken or self.key ~= key or v10[1] == 1e999 or v10[2] == 1e999 then
			return
		end

		self.evenSizes[v7] = { v10[1], v10[2] }
		put(v10[1], v10[2])
	end)
end

function Help:close()
	self.root.Visible = false
end

function Help.stats(data)
	return {
		key = data.key,
		rows = #data.rows,
		open = data.root.Visible,
		glowing = data.glow ~= nil
	}
end

return Help