local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local LocalPlayer = Players.LocalPlayer

local Announce = {
	CHANNEL_WAIT = 60,
	MIN_SHOW = 3,
	QUEUE = 4,
	FADE = 0.25,
	TOP = 0.2,
	GAP = 0.015,
	LOWEST = 0.45,
	WIDE = 0.46,
	PHONE_WIDE = 0.8,
	MAX_PX = 720,
	SOURCE_WAIT = 12,
	ownFailed = nil
}

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local rbxassetfontsfamiliesRobotoCondensedjson2 = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Medium
)

local function unescape(text: string)
	local v = string.gsub(text, "&#[xX](%x+);", function(p: string)
		local v = tonumber(p, 16)

		if v and v < 1114112 then
			return (utf8.char(v))
		end

		return ""
	end)

	local v2 = string.gsub(v, "&#(%d+);", function(p: string)
		local v2 = tonumber(p)

		if v2 and v2 < 1114112 then
			return (utf8.char(v2))
		end

		return ""
	end)

	local v3 = string.gsub(v2, "&lt;", "<")
	local v4 = string.gsub(v3, "&gt;", ">")
	local v5 = string.gsub(v4, "&quot;", "\"")
	local v6 = string.gsub(v5, "&apos;", "'")
	return (string.gsub(v6, "&amp;", "&"))
end

local function tidy(value: string, ANNOUNCE_MAX: number)
	local v = string.gsub(value, "[\r\n\t]", " ")
	local v2 = utf8.len(v)

	if v2 == nil then
		v = string.gsub(v, "[\128-\255]", "")
		v2 = #v
	end

	if ANNOUNCE_MAX < v2 then
		local v3 = utf8.offset(v, ANNOUNCE_MAX + 1)

		if v3 then
			return (string.sub(v, 1, v3 - 1))
		end
	end

	return v
end

local function channelOf(p) -- 2 equivalent calls inferred from this helper
	local textChannel = TextChatService:WaitForChild(p.ANNOUNCE_CHANNEL, Announce.CHANNEL_WAIT)

	if textChannel and textChannel:IsA("TextChannel") then
		return textChannel
	end

	return nil
end

function Announce.banner(data, callback, instance)
	local textChannel = channelOf(data) -- inferred equivalent call

	if not textChannel then
		warn("[PrivateRules] no announcement channel")
		return
	end

	local ui = data.UI
	local parent = instance.Parent

	local privateAnnouncement = Instance.new("ScreenGui")
	privateAnnouncement.Name = "PrivateAnnouncement"
	privateAnnouncement.ResetOnSpawn = false
	privateAnnouncement.IgnoreGuiInset = true
	privateAnnouncement.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	privateAnnouncement.DisplayOrder = math.max(instance.DisplayOrder + 2, 5)
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.BackgroundColor3 = color2
	card.BorderSizePixel = 0
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.Visible = false
	card.Parent = privateAnnouncement
	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Color = color
	uiStroke.Thickness = 2
	uiStroke.Parent = card
	local uiPadding = Instance.new("UIPadding")
	uiPadding.Parent = card
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Vertical
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiListLayout.Parent = card
	local tag = Instance.new("TextLabel")
	tag.Name = "Tag"
	tag.LayoutOrder = 1
	tag.BackgroundColor3 = color3
	tag.BorderSizePixel = 0
	tag.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	tag.TextColor3 = color
	tag.AutomaticSize = Enum.AutomaticSize.X
	tag.Text = callback(ui.ANNOUNCEMENT)
	tag.AutoLocalize = false
	tag.Parent = card
	local uiPadding2 = Instance.new("UIPadding")
	uiPadding2.Parent = tag
	local line = Instance.new("TextLabel")
	line.Name = "Line"
	line.LayoutOrder = 2
	line.BackgroundTransparency = 1
	line.FontFace = rbxassetfontsfamiliesRobotoCondensedjson2
	line.TextColor3 = color
	line.TextWrapped = true
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.TextYAlignment = Enum.TextYAlignment.Top
	line.RichText = false
	line.AutoLocalize = false
	line.AutomaticSize = Enum.AutomaticSize.Y
	line.Text = ""
	line.Parent = card

	local gap = Instance.new("Frame")
	gap.Name = "Gap"
	gap.LayoutOrder = 2
	gap.BackgroundTransparency = 1
	line.LayoutOrder = 3
	gap.Parent = card
	privateAnnouncement.Parent = parent

	local function size()
		local absoluteSize = privateAnnouncement.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local v = absoluteSize.Y < 560
		local x = absoluteSize.X
		local v2 = if v then Announce.PHONE_WIDE else Announce.WIDE
		local v3 = math.min(x * v2, Announce.MAX_PX)
		local v4 = math.clamp(absoluteSize.Y / 720, 0.7, 2.2)
		local textSize = math.floor((v and 22 or 20) * v4 + 0.5)
		card.Size = UDim2.fromOffset(math.floor(v3), 0)
		local v5 = math.floor(v4 * 14 + 0.5)
		local udim = UDim.new(0, v5)
		local udim2 = UDim.new(0, v5)
		uiPadding.PaddingLeft = udim
		uiPadding.PaddingRight = udim2
		local udim3 = UDim.new(0, (math.floor(v4 * 12 + 0.5)))
		local udim4 = UDim.new(0, (math.floor(v4 * 14 + 0.5)))
		uiPadding.PaddingTop = udim3
		uiPadding.PaddingBottom = udim4
		tag.TextSize = math.floor(v4 * 13 + 0.5)
		tag.Size = UDim2.fromOffset(0, (math.floor(v4 * 22 + 0.5)))
		local v6 = math.floor(v4 * 8 + 0.5)
		local udim5 = UDim.new(0, v6)
		local udim6 = UDim.new(0, v6)
		uiPadding2.PaddingLeft = udim5
		uiPadding2.PaddingRight = udim6
		gap.Size = UDim2.new(1, 0, 0, (math.floor(v4 * 8 + 0.5)))
		line.TextSize = textSize
		line.Size = UDim2.new(1, 0, 0, textSize)
		uiStroke.Thickness = math.max(1, (math.floor(v4 * 2 + 0.5)))
	end
	privateAnnouncement:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	size()

	local function draws(guiObject): boolean
		if guiObject.BackgroundTransparency < 1 then
			return true
		end

		if guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") then
			return guiObject.TextTransparency < 1 and guiObject.Text ~= ""
		end

		if not (guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton")) then
			return false
		end

		return guiObject.ImageTransparency < 1 and guiObject.Image ~= ""
	end

	local function place()
		local absoluteSize = privateAnnouncement.AbsoluteSize

		if absoluteSize.Y <= 0 then
			return
		end

		local y = privateAnnouncement.AbsolutePosition.Y
		local v = y + absoluteSize.Y * Announce.TOP
		local v2 = y + absoluteSize.Y * Announce.LOWEST
		local function grow(screenGui)
			for _, child in screenGui:GetChildren() do
				if child:IsA("GuiObject") then
					if child.Visible then
						local y2 = child.AbsolutePosition.Y
						local y3 = child.AbsoluteSize.Y

						if y3 > 0 and y2 < v2 and draws(child) then
							v = math.max(v, y2 + y3 + absoluteSize.Y * Announce.GAP)
						end

						grow(child)
					end
				elseif child:IsA("Folder") then
					grow(child)
				end
			end
		end

		for _, childName in { "Scoreboard", "TopbarStandard", "TopbarCentered" } do
			local screenGui = parent:FindFirstChild(childName)

			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
				grow(screenGui)
			end
		end

		card.Position = UDim2.new(0.5, 0, 0, (math.floor(math.min(v, v2) - y)))
	end
	privateAnnouncement:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if card.Visible then
			place()
		end
	end)

	local function clean(): boolean -- 3 equivalent calls inferred from this helper
		return instance:GetAttribute("CleanView") == true
	end

	local v = {}
	local flag = false
	local v2 = nil
	local function fade(flag2: boolean) -- 1 equivalent call inferred from this helper
		card.BackgroundTransparency = flag2 and 0 or 1
		line.TextTransparency = flag2 and 0 or 1
		tag.TextTransparency = flag2 and 0 or 1
		tag.BackgroundTransparency = flag2 and 0 or 1
		uiStroke.Transparency = flag2 and 0 or 1
	end
	local TweenService = game:GetService("TweenService")
	local function tweenTo(flag2: boolean)
		local tweenInfo = TweenInfo.new(Announce.FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local v3 = flag2 and 0 or 1
		TweenService:Create(card, tweenInfo, { BackgroundTransparency = v3 }):Play()
		TweenService:Create(line, tweenInfo, { TextTransparency = v3 }):Play()
		TweenService:Create(tag, tweenInfo, { TextTransparency = v3, BackgroundTransparency = v3 }):Play()
		TweenService:Create(uiStroke, tweenInfo, { Transparency = v3 }):Play()
	end
	local function run() -- 1 equivalent call inferred from this helper
		if flag then
			return
		end

		flag = true
		task.spawn(function()
			while #v > 0 do
				local v3 = table.remove(v, 1)

				if clean() then -- inferred equivalent call
					continue
				end

				tag.Text = callback(ui.ANNOUNCEMENT)
				line.Text = v3.text
				place()
				fade(false) -- inferred equivalent call
				card.Visible = true
				tweenTo(true)
				local now = os.clock()
				v2 = nil

				while true do
					local now2 = os.clock()
					local v4 = now + v3.seconds

					if #v > 0 then
						v4 = math.min(v4, (math.max(now + Announce.MIN_SHOW, v2 or now2)))
						v2 = v2 or now2
					end

					if v4 <= now2 or clean() then -- inferred equivalent call
						break
					end

					task.wait(0.1)
				end

				tweenTo(false)
				task.wait(Announce.FADE)
				card.Visible = false
			end

			flag = false
		end)
	end
	instance:GetAttributeChangedSignal("CleanView"):Connect(function()
		if clean() then -- inferred equivalent call
			card.Visible = false
		end
	end)

	local function senderName(data2) -- 1 equivalent call inferred from this helper
		local textSource = data2.TextSource

		if not textSource then
			return nil
		end

		local playerByUserId = Players:GetPlayerByUserId(textSource.UserId)

		if playerByUserId then
			return playerByUserId.DisplayName
		end

		return nil
	end

	textChannel.MessageReceived:Connect(function(data2)
		local textSource = data2.TextSource
		local v3

		if textSource == nil then
			v3 = false
		else
			v3 = textSource.UserId == LocalPlayer.UserId
		end

		local text = data2.Text or ""

		if data2.Status == Enum.TextChatMessageStatus.Success then
			if text == "" or string.find(text, "#", 1, true) then
				if v3 and text ~= "" and Announce.ownFailed then
					Announce.ownFailed()
				end
			else
				local v4 = senderName(data2) -- inferred equivalent call

				if not v4 then
					return
				end

				local v5 = tidy(unescape(text), data.ANNOUNCE_MAX)
				local v6 = utf8.len(v5) or #v5
				local seconds = math.clamp(
					data.ANNOUNCE_SHOW + v6 * data.ANNOUNCE_PER_CHAR,
					data.ANNOUNCE_SHOW,
					data.ANNOUNCE_SHOW_MAX
				)
				table.insert(v, {
					text = v4 .. ": " .. v5,
					seconds = seconds
				})

				while #v > Announce.QUEUE do
					table.remove(v, 1)
				end

				run() -- inferred equivalent call
			end
		elseif v3 and data2.Status ~= Enum.TextChatMessageStatus.Sending and Announce.ownFailed then
			Announce.ownFailed()
		end
	end)

	textChannel.OnIncomingMessage = function(p)
		local textChatMessageProperties = Instance.new("TextChatMessageProperties")
		local v3 = callback(ui.ANNOUNCEMENT)
		local v4 = string.gsub(v3, "[&<>\"']", {
			["&"] = "&amp;",
			["<"] = "&lt;",
			[">"] = "&gt;",
			["\""] = "&quot;",
			["'"] = "&apos;"
		})
		textChatMessageProperties.PrefixText = string.format(
			"<font color=\"#%s\">[%s]</font> %s",
			color3:ToHex(),
			v4,
			p.PrefixText
		)
		return textChatMessageProperties
	end
end

function Announce.box(data)
	local rules = data.Rules
	local w = data.W
	local tr = data.tr
	local colors = data.colors
	local page = data.PAGE
	local matchPage = data.matchPage

	local v = TextChatService:FindFirstChild(rules.ANNOUNCE_CHANNEL)
	local v2 = nil
	local v3 = false
	local v4 = nil
	local v5 = -1e999
	local text2 = nil
	local v6 = 0

	data.label(matchPage, "AnnounceHeading", page, 408, 252, 300, 16, w.ANNOUNCE, colors.MUTED)
	local frame = data.frame(matchPage, "Announce", page, 408, 274, 370, 80, colors.CREAM)
	data.stroke(frame, colors.INK, 2, data.win, data.WIN.h)
	local box = Instance.new("TextBox")
	box.Name = "Box"
	box.BackgroundTransparency = 1
	box.ClearTextOnFocus = false
	box.MultiLine = false
	box.TextWrapped = true
	box.TextScaled = true
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.TextYAlignment = Enum.TextYAlignment.Top
	box.FontFace = data.FONT
	box.TextColor3 = colors.INK
	box.PlaceholderColor3 = colors.DIM_TEXT
	box.PlaceholderText = tr(w.ANNOUNCE_HINT)
	box.AutoLocalize = false
	box.Text = ""
	box.Position = UDim2.fromScale(6 / 185, 0.125)
	box.Size = UDim2.fromScale(173 / 185, 0.75)
	box.Parent = frame
	data.capWrap(box, 18, data.win)
	local label = data.label(
		matchPage,
		"AnnounceCount",
		page,
		412,
		373,
		230,
		16,
		"",
		colors.MUTED,
		Enum.TextXAlignment.Left,
		false
	)

	local fn

	local function waitLeft() -- 4 equivalent calls inferred from this helper
		return (math.max(0, v5 + rules.ANNOUNCE_GAP - os.clock()))
	end

	local function canSend() -- 2 equivalent calls inferred from this helper
		local v7 = data.isHost()

		if v7 then
			if v2 == nil then
				return false
			end

			return v2.CanSend and v4 ~= false
		end

		return v7
	end

	local function noteFor(p: string, p2: number) -- 3 equivalent calls inferred from this helper
		text2 = p
		v6 = os.clock() + p2
		fn()
		task.delay(p2 + 0.05, function()
			local now = os.clock()

			if v6 <= now then
				text2 = nil
				fn()
			end
		end)
	end
	local function go()
		local v7 = tidy(box.Text, rules.ANNOUNCE_MAX)
		local v8 = string.gsub(string.gsub(v7, "^%s+", ""), "%s+$", "")

		if v8 ~= "" and canSend() and not (waitLeft() > 0) then -- inferred equivalent call
			if string.find(v8, "#", 1, true) then
				noteFor(tr(w.NO_HASH), 4) -- inferred equivalent call
			else
				local v9 = v

				if not v9 then
					return
				end

				v5 = os.clock()
				box.Text = ""
				fn()
				task.spawn(function()
					local success, result = pcall(function()
						v9:SendAsync(v8)
					end)

					if not success then
						warn("[PrivateRules] announce: " .. tostring(result))
						v5 = -1e999
						noteFor(tr(w.ANNOUNCE_FAIL), 5) -- inferred equivalent call
					end
				end)

				task.spawn(function()
					while waitLeft() > 0 do -- inferred equivalent call
						fn()
						task.wait(math.min(1, waitLeft()) + 0.02) -- inferred equivalent call
					end

					fn()
				end)
			end
		end
	end
	local button = data.button(matchPage, "Send", page, 658, 362, 120, 40, w.SEND, 18, colors.INK, colors.CREAM, go)
	data.onPhone(matchPage:FindFirstChild("AnnounceHeading"), page, 408, 243, 300, 19)
	data.onPhone(button:FindFirstChild("Label"), { w = 120, h = 40 }, 6, 7, 108, 26)
	data.onPhone(label, page, 412, 368, 230, 24)

	box:GetPropertyChangedSignal("Text"):Connect(function()
		local text = box.Text
		local text3 = tidy(text, rules.ANNOUNCE_MAX)

		if text3 ~= text then
			box.Text = text3
			return
		end

		if text2 and string.find(text, "#", 1, true) == nil and text2 == tr(w.NO_HASH) then
			text2 = nil
		end

		fn()
	end)
	box.FocusLost:Connect(function(flag: boolean)
		if flag then
			go()
		end
	end)

	fn = function()
		local textEditable = canSend() -- inferred equivalent call
		local v7 = waitLeft() -- inferred equivalent call
		local v8 = utf8.len(box.Text) or #box.Text
		local v9

		if textEditable then
			if v7 <= 0 then
				v9 = v8 > 0
			else
				v9 = false
			end
		else
			v9 = textEditable
		end

		local label2 = button:FindFirstChild("Label")

		if label2 then
			if v7 > 0 then
				label2.AutoLocalize = false
				label2.Text = tr(string.format(w.WAIT_SEND, (math.ceil(v7))))
			else
				label2.AutoLocalize = true
				label2.Text = w.SEND
			end
		end

		local paint = data.paint
		local v10 = if v9 then colors.INK else colors.TAB
		local v11 = if v9 then colors.CREAM else colors.DIM_TEXT
		paint(button, v10, v11)
		box.TextEditable = textEditable

		if not data.isHost() then
			label.Text = ""
		elseif v3 or v4 == false then
			label.Text = tr(w.CHAT_OFF)
			label.TextColor3 = colors.DANGER
		elseif text2 then
			label.Text = text2
			label.TextColor3 = colors.DANGER
		else
			label.Text = string.format("%d/%d", v8, rules.ANNOUNCE_MAX)
			label.TextColor3 = colors.MUTED
		end
	end

	local function findSource()
		local v7 = v

		if not v7 then
			return
		end

		for _, textSource in v7:GetChildren() do
			if textSource:IsA("TextSource") and textSource.UserId == LocalPlayer.UserId then
				if v2 ~= textSource then
					v2 = textSource
					textSource:GetPropertyChangedSignal("CanSend"):Connect(function()
						fn()
					end)
				end

				v3 = false
				return
			end
		end

		v2 = nil
	end
	task.spawn(function()
		local success, result = pcall(function()
			return TextChatService:CanUserChatAsync(LocalPlayer.UserId)
		end)

		if success and type(result) == "boolean" then
			v4 = result
			fn()
		end
	end)
	task.spawn(function()
		if not v then
			v = channelOf(rules) -- inferred equivalent call
		end

		local v7 = v

		if not v7 then
			return
		end

		v7.ChildAdded:Connect(function()
			findSource()
			fn()
		end)
		v7.ChildRemoved:Connect(function()
			findSource()
			fn()
		end)
		findSource()
		fn()
		task.wait(Announce.SOURCE_WAIT)

		if not v2 then
			v3 = true
			fn()
		end
	end)

	function Announce.ownFailed()
		noteFor(tr(w.ANNOUNCE_FAIL), 5) -- inferred equivalent call
	end
	fn()
	return fn
end

return Announce