local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local LocalPlayer = Players.LocalPlayer

local EventSignup = {}
EventSignup.READ_EVERY = 300
EventSignup.RETRY = { 5, 20, 60, 180 }
EventSignup.TICK = 0.25
EventSignup.PAY_RETRY = 15
EventSignup.BODY_TEXT = 0.037
EventSignup.MIN_TEXT = 12
local color = Color3.fromHex("171512")
Color3.fromHex("fff9eb")
local color2 = Color3.fromHex("2bffac")

local Going = Enum.RsvpStatus.Going

local v = {}
local nows = {}
local v2 = {}
local v3 = {}
local v4 = {}
local bindableEvent = Instance.new("BindableEvent")
EventSignup.changed = bindableEvent.Event

local function fire() -- 6 equivalent calls inferred from this helper
	bindableEvent:Fire()
end

local function nowTime() -- 6 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function unixOf(data) -- 2 equivalent calls inferred from this helper
	if type(data) ~= "table" then
		return nil
	end

	local success, result = pcall(function()
		return DateTime.fromUniversalTime(
			data.Year,
			data.Month,
			data.Day,
			data.Hour or 0,
			data.Minute or 0,
			data.Second or 0,
			data.Millisecond or 0
		)
	end)

	if success and result then
		return result.UnixTimestampMillis / 1000
	end

	return nil
end

local function textOf(...)
	for _, v5 in { ... } do
		if type(v5) == "string" and v5 ~= "" then
			return v5
		end
	end

	return ""
end

local function read(id: string) -- 4 equivalent calls inferred from this helper
	if v2[id] then
		return
	end

	v2[id] = true
	task.spawn(function()
		local success, result = pcall(function()
			return SocialService:GetExperienceEventAsync(id)
		end)

		v2[id] = nil
		nows[id] = os.clock()

		if success then
			v3[id] = nil

			if type(result) == "table" then
				local v5 = v[id]
				local v6 = tonumber((type(result.ThumbnailIds) ~= "table" and {} or result.ThumbnailIds)[1])
				local v7 = {
					id = id,
					title = textOf(result.DisplayTitle, result.Title),
					subtitle = textOf(result.DisplaySubtitle, result.Subtitle),
					description = textOf(result.DisplayDescription, result.Description),
					picture = 0,
					starts = 0,
					ends = 0,
					active = 0,
					started = 0,
					ended = 0,
					going = 0
				}
				local picture

				if v6 then
					picture = "rbxassetid://" .. string.format("%.0f", v6)
				end

				v7.picture = picture
				v7.starts = unixOf(result.StartTime) or 1e999 -- inferred equivalent call
				v7.ends = unixOf(result.EndTime) or 1e999 -- inferred equivalent call
				v7.active = result.Status == nil or result.Status == Enum.ExperienceEventStatus.Active
				v7.started = result.HasStarted == true
				v7.ended = result.HasEnded == true
				local going

				if result.UserRsvpStatus == Going then
					going = true
				elseif v5 == nil or v5 == false then
					going = false
				else
					going = v5.going

					if going then
						if v4[id] == nil then
							going = result.UserRsvpStatus == nil
						else
							going = false
						end
					end
				end

				v7.going = going
				v[id] = v7
				fire() -- inferred equivalent call
			else
				v[id] = false
				warn("[EventSignup] no event " .. id .. " in this experience")
				fire() -- inferred equivalent call
			end
		else
			v3[id] = (v3[id] or 0) + 1
			warn("[EventSignup] couldn't read event " .. id .. ": " .. tostring(result))
		end
	end)
end

local function due(id: string, READ_EVERY: number?): boolean
	if v2[id] then
		return false
	end

	local v5 = nows[id]

	if v5 == nil then
		return true
	end

	local v6 = v3[id]

	if v6 then
		local retry = EventSignup.RETRY
		return os.clock() - v5 >= retry[math.min(v6, #retry)]
	end

	return READ_EVERY ~= nil and READ_EVERY <= os.clock() - v5
end

function EventSignup.info(p: string)
	local v5 = v[p]
	local v6

	if v2[p] then
		v6 = false
	else
		local v7 = nows[p]

		if v7 == nil then
			v6 = true
		else
			local v8 = v3[p]

			if v8 then
				local retry = EventSignup.RETRY
				v6 = os.clock() - v7 >= retry[math.min(v8, #retry)]
			else
				v6 = false
			end
		end
	end

	if v6 then
		read(p) -- inferred equivalent call
	end

	return v5 or nil
end

function EventSignup.going(p: string)
	local info = EventSignup.info(p)
	return if info then info.going else nil
end

function EventSignup.prompt(p: string)
	if v4[p] then
		return nil
	end

	v4[p] = true
	fire() -- inferred equivalent call
	local success, result = pcall(function()
		return SocialService:PromptRsvpToEventAsync(p)
	end)

	v4[p] = nil

	if success then
		local going = result == Going
		local v5 = v[p]

		if v5 then
			v5.going = going
		end

		fire() -- inferred equivalent call
		return going
	end

	warn("[EventSignup] the sign-up prompt failed: " .. tostring(result))
	fire() -- inferred equivalent call
	return nil
end

local function currentId() -- 4 equivalent calls inferred from this helper
	local eventSignup = workspace:GetAttribute("EventSignup")

	if type(eventSignup) == "string" and eventSignup ~= "" then
		return eventSignup
	end

	return nil
end

local function open() -- 5 equivalent calls inferred from this helper
	local eventSignup = currentId() -- inferred equivalent call

	if not eventSignup then
		return nil
	end

	local info = EventSignup.info(eventSignup)

	if info and info.active and not (info.started or info.ended or nowTime() >= info.starts) then -- inferred equivalent call
		return info
	end

	return nil
end

function EventSignup.menuShown(): boolean
	return open() ~= nil -- inferred equivalent call
end

local v5 = nil

function EventSignup.open()
	if v5 then
		v5.open()
	end
end

local function upper(result: string) -- 1 equivalent call inferred from this helper
	local success, result2 = pcall(function()
		local v6 = {}

		for _, v7 in utf8.codes(result) do
			if v7 >= 97 and v7 <= 122 then
				v7 -= 32
			elseif v7 >= 224 and v7 <= 254 and v7 ~= 247 or v7 >= 1072 and v7 <= 1103 then
				v7 -= 32
			elseif v7 >= 1104 and v7 <= 1119 then
				v7 -= 80
			elseif v7 >= 256 and v7 <= 311 or v7 >= 330 and v7 <= 375 or v7 >= 7680 and v7 <= 7935 then
				if v7 % 2 == 1 then
					v7 -= 1
				end
			elseif v7 >= 313 and v7 <= 328 or v7 >= 377 and v7 <= 382 then
				if v7 % 2 == 0 then
					v7 -= 1
				end
			elseif v7 == 417 or v7 == 432 then
				v7 -= 1
			end

			table.insert(v6, utf8.char(v7))
		end

		return table.concat(v6)
	end)

	if success then
		return result2
	end

	return (string.upper(result))
end

local function whenText(p: number)
	local success, result = pcall(function()
		local v6 = p - nowTime() < 518400 and "dddd LT" or "dddd, MMM D, LT" -- inferred equivalent call
		return DateTime.fromUnixTimestamp((math.floor(p))):FormatLocalTime(v6, LocalizationService.RobloxLocaleId)
	end)

	if not success then
		return ""
	end

	return upper(result) -- inferred equivalent call
end

local function paragraphs(value: string)
	local v6 = string.gsub(value, "\r\n", "\n")
	local result = {}

	for _, v7 in string.split(v6, "\n") do
		local v8 = string.match(v7, "^%s*(.-)%s*$") or ""

		if v8 ~= "" then
			table.insert(result, v8)
		end
	end

	return result
end

local function child(instance, ...)
	for _, childName in { ... } do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(guiObject, text: string) -- 8 equivalent calls inferred from this helper
	if guiObject and (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) and guiObject.Text ~= text then
		guiObject.Text = text
	end
end

local function show(guiObject, visible: boolean) -- 3 equivalent calls inferred from this helper
	if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible ~= visible then
		guiObject.Visible = visible
	end
end

local function usingGamepad(): boolean -- 1 equivalent call inferred from this helper
	return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
end

function EventSignup.OnStart()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local eventSignup = gameUI:WaitForChild("EventSignup", 30)

	if not eventSignup then
		warn("[EventSignup] no GameUI.EventSignup: the event page can't show")
		return
	end

	local v6 = Window.new(eventSignup)

	local v7 = nil
	task.spawn(function()
		local success, result = pcall(function()
			return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
		end)

		if success then
			v7 = result
		end
	end)

	local image = child(eventSignup, "PictureFrame", "Picture")
	local v8 = child(eventSignup, "When", "Label")
	local v9 = child(child(eventSignup, "Countdown"), "Value")
	local v10 = child(eventSignup, "Title")
	local v11 = child(eventSignup, "Subtitle")
	local scrollingFrame = child(eventSignup, "Body")
	local v12 = child(scrollingFrame, "Paragraph")
	local guiObject = child(eventSignup, "SignUp")
	local v13 = child(guiObject, "Fill")
	local image2 = child(v13, "Content", "Icon")
	local v14 = child(v13, "Content", "Label")
	local v15 = child(guiObject, "Reward")
	local v16 = child(v15, "Amount")
	local v17 = child(eventSignup, "Note")

	if v12 then
		v12.Visible = false
	end

	local v18 = nil
	local clones = {}
	local function bodySize() -- 1 equivalent call inferred from this helper
		local textSize = math.max(
			EventSignup.MIN_TEXT,
			(math.floor(eventSignup.AbsoluteSize.Y * EventSignup.BODY_TEXT))
		)

		for _, v19 in clones do
			v19.TextSize = textSize
		end
	end
	local function fillBody(description: string)
		if description == v18 or not (scrollingFrame and v12) then
			return
		end

		v18 = description

		for _, v19 in clones do
			v19:Destroy()
		end

		table.clear(clones)

		for k, text in paragraphs(description) do
			local clone = v12:Clone()
			clone.Name = "Paragraph" .. k
			clone.LayoutOrder = k
			clone.Text = text
			clone.Visible = true
			clone.Parent = scrollingFrame
			v6:adopt(clone, v12)
			table.insert(clones, clone)
		end

		bodySize() -- inferred equivalent call

		if scrollingFrame:IsA("ScrollingFrame") then
			scrollingFrame.CanvasPosition = Vector2.zero
		end
	end
	eventSignup:GetPropertyChangedSignal("AbsoluteSize"):Connect(bodySize)

	local v19 = nil
	local function countText(p: number)
		local v20 = math.max(0, (math.floor(p)))
		local v21 = v20 // 86400
		local v22 = v20 % 86400 // 3600
		local v23 = v20 % 3600 // 60

		if not (v21 > 0) then
			v19 = nil
			return string.format("%02d:%02d:%02d", v22, v23, v20 % 60)
		end

		local v24 = string.format("%dD %dH %dM", v21, v22, v23)

		if v24 == v19 and v9 then
			return v9.Text
		end

		v19 = v24

		if v7 and v9 then
			local success, result = pcall(function()
				return v7:Translate(v9, v24)
			end)

			if success and type(result) == "string" then
				return result
			end
		end

		return v24
	end

	local v20 = nil
	task.spawn(function()
		local success, result = pcall(function()
			return Net:RemoteEvent("EventSignup")
		end)

		if success and result then
			v20 = result
			result.OnClientEvent:Connect(function(p, _, value)
				if p == "Paid" and type(value) == "number" then
					Alert.show(string.format("Signed up! +%d coins", value))
					fire() -- inferred equivalent call
				end
			end)
		else
			warn("[EventSignup] no EventSignup remote (Server.Game.EventSignup): no coins for signing up")
		end
	end)
	local nowsById = {}
	local function coinsDue() -- 2 equivalent calls inferred from this helper
		local eventSignupCoins = workspace:GetAttribute("EventSignupCoins")

		if
			type(eventSignupCoins) == "number"
			and not (eventSignupCoins <= 0)
			and LocalPlayer:GetAttribute("EventSignupPaid") ~= true
		then
			return eventSignupCoins
		end

		return 0
	end

	local function tellGoing(p)
		if v20 and not (coinsDue() <= 0) then -- inferred equivalent call
			local v21 = nowsById[p.id]

			if v21 and os.clock() - v21 < EventSignup.PAY_RETRY then
				return
			end

			nowsById[p.id] = os.clock()

			v20:FireServer("Going", p.id)
		end
	end

	local function onSignUp()
		local eventSignup2 = currentId() -- inferred equivalent call
		local v21

		if eventSignup2 then
			v21 = EventSignup.info(eventSignup2)

			if not v21 or not v21.active or v21.started or v21.ended or nowTime() >= v21.starts then -- inferred equivalent call
				v21 = nil
			end
		else
			v21 = nil
		end

		if v21 and not v4[v21.id] then
			task.spawn(function()
				if EventSignup.prompt(v21.id) then
					tellGoing(v21)
				end
			end)
		end
	end
	local v21 = nil
	local v22 = nil
	local function bindSignUp(backgroundColor: Color3)
		if v22 == backgroundColor then
			return
		end

		v22 = backgroundColor

		if v21 then
			v21()
			v21 = nil
		end

		if v13 then
			v13.BackgroundColor3 = backgroundColor
		end

		if guiObject and guiObject:IsA("GuiButton") then
			v21 = Button.bind(guiObject, { onActivated = onSignUp })
		end
	end

	local function paint()
		local info = open() -- inferred equivalent call

		if not info then
			return
		end

		if image and image:IsA("ImageLabel") then
			local picture = info.picture or ""

			if image.Image ~= picture then
				image.Image = picture
			end
		end

		setText(v10, info.title) -- inferred equivalent call
		setText(v11, info.subtitle) -- inferred equivalent call
		show(v11, info.subtitle ~= "") -- inferred equivalent call
		fillBody(info.description)
		local starts = info.starts
		local success, result = pcall(function()
			local v23 = starts - nowTime() < 518400 and "dddd LT" or "dddd, MMM D, LT" -- inferred equivalent call
			return DateTime.fromUnixTimestamp((math.floor(starts))):FormatLocalTime(
				v23,
				LocalizationService.RobloxLocaleId
			)
		end)
		local result2

		if success then
			local success2
			success2, result2 = pcall(function()
				local v23 = {}

				for _, v24 in utf8.codes(result) do
					if v24 >= 97 and v24 <= 122 then
						v24 -= 32
					elseif v24 >= 224 and v24 <= 254 and v24 ~= 247 or v24 >= 1072 and v24 <= 1103 then
						v24 -= 32
					elseif v24 >= 1104 and v24 <= 1119 then
						v24 -= 80
					elseif v24 >= 256 and v24 <= 311 or v24 >= 330 and v24 <= 375 or v24 >= 7680 and v24 <= 7935 then
						if v24 % 2 == 1 then
							v24 -= 1
						end
					elseif v24 >= 313 and v24 <= 328 or v24 >= 377 and v24 <= 382 then
						if v24 % 2 == 0 then
							v24 -= 1
						end
					elseif v24 == 417 or v24 == 432 then
						v24 -= 1
					end

					table.insert(v23, utf8.char(v24))
				end

				return table.concat(v23)
			end)

			if not success2 then
				result2 = string.upper(result)
			end
		else
			result2 = ""
		end

		setText(v8, result2) -- inferred equivalent call
		local going = info.going
		local v23 = v4[info.id] == true
		local v24 = if going then color else color2
		bindSignUp(v24)

		if image2 and image2:IsA("ImageLabel") then
			image2.Image = going and "rbxassetid://94080367021600" or "rbxassetid://84227173604779"
			local imageColor = if going then color2 else color
			image2.ImageColor3 = imageColor
		end

		if v14 then
			setText(v14, going and "SIGNED UP" or "SIGN UP") -- inferred equivalent call
			local textColor = if going then color2 else color
			v14.TextColor3 = textColor
		end

		local v25 = coinsDue() -- inferred equivalent call
		show(v15, v25 > 0 and not going) -- inferred equivalent call
		setText(v16, "+" .. tostring(v25)) -- inferred equivalent call
		setText(v17, going and "YOU'LL GET A NOTIFICATION WHEN IT STARTS" or "GET A NOTIFICATION WHEN IT STARTS") -- inferred equivalent call

		if guiObject and guiObject:IsA("GuiButton") then
			guiObject.Interactable = not v23
		end
	end

	local flag = false
	local function tick() -- 1 equivalent call inferred from this helper
		if flag then
			return
		end

		flag = true
		task.spawn(function()
			while v6:isOpen() do
				local info = open() -- inferred equivalent call

				if not info then
					v6:close()
					break
				end

				setText(v9, countText(info.starts - nowTime())) -- inferred equivalent call
				task.wait(EventSignup.TICK)
			end

			flag = false
		end)
	end

	v5 = {
		open = function()
			local info = open() -- inferred equivalent call

			if not info then
				return
			end

			if due(info.id, EventSignup.READ_EVERY) then
				read(info.id) -- inferred equivalent call
			end

			v19 = nil
			paint()
			setText(v9, countText(info.starts - nowTime())) -- inferred equivalent call
			v6:open()

			if info.going then
				tellGoing(info)
			end

			if usingGamepad() and guiObject and guiObject:IsA("GuiObject") then -- inferred equivalent call
				GuiService.SelectedObject = guiObject
			end

			tick() -- inferred equivalent call
		end
	}

	bindSignUp(color2)

	local v23 = child(gameUI, "LobbyMenu", "Event")
	local v24 = child(v23, "Button")
	local guiObject2 = child(v24, "Tag")
	local pop

	if guiObject2 and guiObject2:IsA("GuiObject") then
		guiObject2.Visible = false
		pop = guiObject2:FindFirstChild("Pop")

		if not (pop and pop:IsA("UIScale")) then
			pop = Instance.new("UIScale")
			pop.Name = "Pop"
			pop.Parent = guiObject2
		end
	else
		pop = nil
	end

	local v25 = 0
	local v26 = false

	EventSignup.changed:Connect(function()
		if v6:isOpen() then
			paint()
		end
	end)
	workspace:GetAttributeChangedSignal("EventSignup"):Connect(fire)
	workspace:GetAttributeChangedSignal("EventSignupCoins"):Connect(fire)
	LocalPlayer:GetAttributeChangedSignal("EventSignupPaid"):Connect(fire)

	RunService.Heartbeat:Connect(function()
		local info = open() -- inferred equivalent call
		local v27

		if info == nil or v23 == nil then
			v27 = false
		else
			v27 = v23.Visible

			if v27 then
				v27 = not (v24 == nil) and v24.Visible
			end
		end

		if guiObject2 and pop then
			local v28

			if v27 then
				if info == nil then
					v28 = false
				else
					v28 = not info.going
				end
			else
				v28 = v27
			end

			if v28 and not v26 then
				v25 = os.clock() + 0.5
			end

			v26 = v27
			show(guiObject2, v28) -- inferred equivalent call

			if v28 then
				local v29 = os.clock() - v25
				local scale = 0

				if module and module.on() then
					scale = 1
				elseif v29 >= 0.4 then
					local v30 = (v29 - 0.4) % 2.4
					scale = (not (v30 < 0.5) and 0 or math.sin(3.141592653589793 * v30 / 0.5) * 0.12) + 1
				elseif v29 > 0 then
					scale = TweenService:GetValue(v29 / 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				end

				pop.Scale = scale
			end
		end

		if v27 and info and info.going then
			tellGoing(info)
		end
	end)
	local eventSignup2 = currentId() -- inferred equivalent call

	if eventSignup2 then
		read(eventSignup2) -- inferred equivalent call
	end

	workspace:GetAttributeChangedSignal("EventSignup"):Connect(function()
		local eventSignup3 = currentId() -- inferred equivalent call

		if eventSignup3 and v[eventSignup3] == nil then
			read(eventSignup3) -- inferred equivalent call
		end
	end)
end

return EventSignup