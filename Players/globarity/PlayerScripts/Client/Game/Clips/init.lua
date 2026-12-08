local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Clips = require((Game:WaitForChild("Clips")))
local InstantReplay = require((Game:WaitForChild("InstantReplay")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local InstantReplay2 = require((script.Parent:WaitForChild("InstantReplay")))
local Recorder = require((script.Parent.InstantReplay:WaitForChild("Recorder")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))
local Codec = require((script:WaitForChild("Codec")))
local Stage = require((script:WaitForChild("Stage")))

local LocalPlayer = Players.LocalPlayer

local Clips2 = {}

local color = Color3.fromHex("FFF9EB")
local color2 = Color3.fromHex("171512")
local color3 = Color3.fromHex("2BFFAC")

local ButtonY = Enum.KeyCode.ButtonY

local tweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local v = {
	save = "SAVE REPLAY",
	saving = "SAVING",
	saved = "SAVED",
	full = "CLIPS FULL",
	again = "TRY AGAIN",
	close = "CLOSE",
	watch = "WATCH",
	delete = "DELETE",
	deleteTitle = "DELETE CLIP",
	deleteAsk = "Are you sure you want to delete this clip?",
	yes = "YES",
	no = "NO",
	loading = "LOADING",
	more = "+5 SLOTS",
	max = "MAX",
	yours = "YOUR GOAL",
	goal = "GOAL",
	savedAlert = "Replay saved to MY CLIPS!",
	failedAlert = "Couldn't save the replay. Please try again next goal.",
	fullAlert = "Your clip slots are full. Delete a clip in MY CLIPS to make room.",
	lobbyOnly = "You can watch your clips in the lobby.",
	loadFailed = "Couldn't load that clip. Please try again.",
	unavailable = "More slots aren't available yet."
}

local v2 = { Match = "QUICK PLAY", Pro = "PRO MATCH", Club = "CLUB MATCH", Bot = "BOT MATCH" }

local info2 = nil
local bindableEvent = Instance.new("BindableEvent")
local bindableEvent2 = Instance.new("BindableEvent")

local function setInfo(info) -- 3 equivalent calls inferred from this helper
	if type(info) == "table" and type(info.list) == "table" and type(info.slots) == "number" then
		info2 = info
		bindableEvent:Fire()
	end
end

local function fetchInfo() -- 2 equivalent calls inferred from this helper
	task.spawn(function()
		for i = 1, 4 do
			local success, result = pcall(function()
				return Net:Invoke(Clips.INFO)
			end)

			if success and result then
				if type(result) == "table" and type(result.list) == "table" and type(result.slots) == "number" then
					info2 = result
					bindableEvent:Fire()
				end

				break
			end

			task.wait(i * 2)
		end
	end)
end

local function full(): boolean -- 5 equivalent calls inferred from this helper
	return info2 ~= nil and #info2.list >= info2.slots
end

local function canBuy(): boolean -- 5 equivalent calls inferred from this helper
	return Clips.PRODUCT_ID ~= 0 and (info2 == nil or info2.packs < Clips.MAX_PACKS)
end

local function alert(p: string) -- 12 equivalent calls inferred from this helper
	pcall(Alert.show, p)
end

local function purchaseSound()
	local uiSounds = script.Parent:FindFirstChild("UISounds")

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success, result = pcall(require, uiSounds)

		if success and type(result) == "table" and type(result.play) == "function" then
			pcall(result.play, "Purchase")
		end
	end
end

local function pack(data)
	if not (data.frames and data.tracks and data.from and data.to and data.goalAt) then
		return nil, "not ready"
	end

	local strike

	if data.strikeAt then
		strike = data.strikeAt - data.goalAt
	end

	local pass

	if data.passAt then
		pass = data.passAt - data.goalAt
	end

	local success, result, v3 = pcall(Codec.pack, {
		frames = data.frames,
		tracks = data.tracks,
		cframe = Recorder.cframe,
		nets = Recorder.nets(),
		from = data.from,
		to = data.to,
		goal = data.goalAt,
		strike = data.strikeAt,
		pass = data.passAt,
		slowFrom = data.a0,
		slowTo = data.b1,
		by = type(data.plan.by) ~= "number" and 0 or data.plan.by,
		yield = function()
			task.wait()
		end
	})

	if not success then
		return nil, (tostring(result))
	end

	if not result then
		return nil, v3
	end

	local success2, result2 = pcall(InstantReplay.length, { goal = 0, strike = strike, pass = pass })

	if not success2 then
		result2 = nil
	end

	v3.len = result2
	return result, v3
end

local function waitReady(data)
	local total = 0

	while not (data.goalAt and data.tracks and data.frames) and not data.ended and total < 2 do
		total += task.wait()
	end
end

local flag = false
local function send(buf: buffer, data)
	if flag then
		return false, "busy"
	end

	flag = true
	local v3 = buffer.len(buf)
	local v4 = math.ceil(v3 / Clips.PIECE)
	local function call(...)
		local success, result = pcall(Net.Invoke, Net, Clips.SAVE, ...)

		if success and type(result) == "table" then
			return result
		end

		return { ok = false, reason = "lost" }
	end

	local v5 = call("begin", {
		by = data.by,
		assist = data.assist,
		me = data.me,
		len = data.len,
		bot = LocalPlayer:GetAttribute("InBotMatch") == true
	}, v3, v4)

	if v5.ok then
		for i = 1, v4 do
			local v6 = (i - 1) * Clips.PIECE
			local v7 = math.min(Clips.PIECE, v3 - v6)
			local buf2 = buffer.create(v7)
			buffer.copy(buf2, 0, buf, v6, v7)
			local v8 = call("piece", v5.id, i, buf2)

			if not v8.ok then
				flag = false
				return false, v8.reason
			end

			if i == v4 then
				flag = false

				if v8.info then
					setInfo(v8.info) -- inferred equivalent call
				end

				return true, nil
			end

			task.wait(0.12)
		end

		flag = false
		return false, "lost"
	end

	flag = false

	if v5.info then
		setInfo(v5.info) -- inferred equivalent call
	end

	return false, v5.reason
end

local v3 = nil
local v4 = nil
local state = "ready"
local clipsSave = nil

local v5 = nil

local v6 = nil
local lastTime = 0
local v7 = 0
local count = 0

local function padGlyph()
	if UserInputService:GetLastInputType().Name:sub(1, 7) ~= "Gamepad" then
		return nil
	end

	local success, result = pcall(function()
		return UserInputService:GetImageForKeyCode(ButtonY)
	end)

	return if success and type(result) == "string" then result else ""
end

local function glyphIn(key)
	local glyph = key:FindFirstChild("Glyph")

	if glyph and glyph:IsA("ImageLabel") then
		return glyph
	end

	local glyph2 = Instance.new("ImageLabel")
	glyph2.Name = "Glyph"
	glyph2.BackgroundTransparency = 1
	glyph2.AnchorPoint = Vector2.new(0.5, 0.5)
	glyph2.Position = UDim2.fromScale(0.5, 0.5)
	glyph2.Size = UDim2.fromScale(0.86, 0.86)
	glyph2.ScaleType = Enum.ScaleType.Fit
	glyph2.Visible = false
	glyph2.Parent = key
	return glyph2
end

local function showState(p: string)
	state = p
	local v8 = v3

	if not v8 then
		return
	end

	local text

	if p == "saving" then
		text = "SAVING"
	elseif p == "saved" then
		text = "SAVED"
	elseif p == "full" or p == "buying" then
		text = "CLIPS FULL"
	elseif p == "ask" then
		text = "+5 SLOTS"
	elseif p == "failed" then
		text = "TRY AGAIN"
	else
		text = "SAVE REPLAY"
	end

	local v9

	if p == "ready" or p == "failed" then
		v9 = true
	elseif (p == "full" or p == "ask") and Clips.PRODUCT_ID ~= 0 then
		v9 = info2 == nil or info2.packs < Clips.MAX_PACKS
	else
		v9 = false
	end

	if v8.label then
		v8.label.Text = text
	end

	if v8.fill and v8.fillColor then
		local fill = v8.fill
		local tweenInfo3 = TweenInfo.new(0.2)
		local backgroundColor = if v9 then v8.fillColor else color
		TweenService:Create(fill, tweenInfo3, { BackgroundColor3 = backgroundColor }):Play()
	end

	local image

	if v9 then
		image = padGlyph()
	end

	if v8.key then
		v8.key.Visible = image ~= nil

		if image ~= nil then
			local v10 = glyphIn(v8.key)
			v10.Image = image
			v10.Visible = image ~= ""
		end
	end

	if v8.keyLabel then
		v8.keyLabel.Text = string.sub(ButtonY.Name, 7)
		v8.keyLabel.Visible = image == ""
	end

	if v9 and not v8.unbind then
		local backgroundColor3

		if v8.fill then
			backgroundColor3 = v8.fill.BackgroundColor3
		end

		if v8.fill and v8.fillColor then
			v8.fill.BackgroundColor3 = v8.fillColor
		end

		v8.unbind = Button.bind(v8.button, {
			onActivated = function()
				Clips2.press()
			end
		})

		if v8.fill and v8.fillColor and backgroundColor3 then
			v8.fill.BackgroundColor3 = backgroundColor3
			TweenService:Create(v8.fill, TweenInfo.new(0.2), { BackgroundColor3 = v8.fillColor }):Play()
		end
	elseif not v9 and v8.unbind then
		v8.unbind()
		v8.unbind = nil
		local scale = v8.button:FindFirstChild("Scale")

		if scale and scale:IsA("UIScale") then
			TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
	end

	if clipsSave then
		clipsSave:SetEnabled(v9 and v4 ~= nil)
	end
end

local function stateFor(p, p2: string) -- 8 equivalent calls inferred from this helper
	if v4 ~= nil and v4 == p then
		showState(p2)
	end
end

local function saveDone(p, flag2: boolean, p2: string?)
	local v8

	if v4 == nil then
		v8 = false
	else
		v8 = v4 == p
	end

	if flag2 then
		if v8 then
			showState("saved")
		else
			alert("Replay saved to MY CLIPS!") -- inferred equivalent call
		end
	elseif p2 == "full" then
		if v8 then
			showState("full")
		else
			alert("Your clip slots are full. Delete a clip in MY CLIPS to make room.") -- inferred equivalent call
		end
	else
		warn("[Clips] couldn't save the replay: " .. tostring(p2))

		if v8 then
			showState("failed")
		else
			alert("Couldn't save the replay. Please try again next goal.") -- inferred equivalent call
		end
	end
end

local function saveHeld()
	local v8 = v5

	if not v8 or flag then
		return
	end

	v5 = nil
	stateFor(v8.s, "saving") -- inferred equivalent call
	local v9, v10 = send(v8.buf, v8.meta)
	saveDone(v8.s, v9, v10)
end

local function buyThenSave(p, buf: buffer?, meta)
	if canBuy() then -- inferred equivalent call
		local v8 = { s = p, closed = false }
		v6 = v8
		stateFor(p, "buying") -- inferred equivalent call
		task.spawn(function()
			local success, result = pcall(function()
				return Net:Invoke(Clips.BUY)
			end)

			if not success or type(result) ~= "table" or not result.ok then
				v8.closed = true

				if v6 == v8 then
					v6 = nil
				end

				if v5 and v5.s == p then
					v5 = nil
				end

				if success and type(result) == "table" and result.reason == "unavailable" then
					alert("More slots aren't available yet.") -- inferred equivalent call
				end

				stateFor(p, "full") -- inferred equivalent call
			end
		end)

		if not buf then
			waitReady(p)
			buf, meta = pack(p)
		end

		if v8.closed then
			return
		end

		if buf then
			v5 = { s = p, buf = buf, meta = meta, at = os.clock() }
			local v9 = not full() and v5 -- inferred equivalent call

			if v9 then
				if flag then
					return
				end

				v5 = nil
				stateFor(v9.s, "saving") -- inferred equivalent call
				local v10, v11 = send(v9.buf, v9.meta)
				saveDone(v9.s, v10, v11)
			end
		else
			warn("[Clips] couldn't pack the replay: " .. tostring(meta))
			stateFor(p, "failed") -- inferred equivalent call
		end
	else
		stateFor(p, "full") -- inferred equivalent call
	end
end

function Clips2.press(flag2: boolean?)
	local v8 = v4

	if not v8 or v8.ended then
		return
	end

	local now = os.clock()

	if now - lastTime < (flag2 and 0.5 or 1) or (state == "saving" or state == "saved" or state == "buying") then
		return
	end

	if full() then -- inferred equivalent call
		if flag2 and state == "ask" and now - v7 < 0.6 then
			return
		end

		if flag2 and canBuy() and state ~= "ask" then -- inferred equivalent call
			count += 1
			local v9 = count
			v7 = now
			showState("ask")
			task.delay(4, function()
				if count == v9 and v4 == v8 and state == "ask" then
					showState("ready")
				end
			end)
			return
		end

		if canBuy() then -- inferred equivalent call
			purchaseSound()
		end

		task.spawn(buyThenSave, v8)
	else
		showState("saving")
		task.spawn(function()
			waitReady(v8)
			local v9, v10 = pack(v8)

			if v9 then
				if full() then -- inferred equivalent call
					buyThenSave(v8, v9, v10)
					return
				end

				local v11, v12 = send(v9, v10)

				if v11 or v12 ~= "full" then
					saveDone(v8, v11, v12)
				else
					buyThenSave(v8, v9, v10)
				end
			else
				warn("[Clips] couldn't pack the replay: " .. tostring(v10))
				local v11

				if v4 == nil then
					v11 = false
				else
					v11 = v4 == v8
				end

				warn("[Clips] couldn't save the replay: " .. tostring("pack"))

				if v11 then
					showState("failed")
					return
				end

				alert(v.failedAlert) -- inferred equivalent call
			end
		end)
	end
end

local function hookSaver()
	InstantReplay2.saver = {
		show = function(instance, p)
			v4 = p

			if not v3 or v3.button ~= instance then
				if v3 and v3.unbind then
					v3.unbind()
				end

				local fill = instance:FindFirstChild("Fill")
				local content = fill and fill:FindFirstChild("Content")
				local key = content and content:FindFirstChild("Key")
				local label = content and content:FindFirstChild("Label")
				local label2 = key and key:FindFirstChild("Label")
				local fill2

				if fill and fill:IsA("GuiObject") then
					fill2 = fill
				end

				local fillColor

				if fill and fill:IsA("GuiObject") then
					fillColor = fill.BackgroundColor3
				end

				if not (label and label:IsA("TextLabel")) then
					label = nil
				end

				if not (key and key:IsA("GuiObject")) then
					key = nil
				end

				if not (label2 and label2:IsA("TextLabel")) then
					label2 = nil
				end

				v3 = {
					button = instance,
					fill = fill2,
					fillColor = fillColor,
					label = label,
					key = key,
					keyLabel = label2,
					unbind = nil
				}
			end

			count += 1
			lastTime = os.clock()
			local v8 = full() -- inferred equivalent call
			local v9

			if v8 then
				v9 = canBuy() and "ready" or "full" -- inferred equivalent call
			else
				v9 = "ready"
			end

			showState(v9)
		end,
		hide = function(p)
			if v4 ~= p then
				return
			end

			v4 = nil
			count += 1

			if clipsSave then
				clipsSave:SetEnabled(false)
			end

			local v8 = v3

			if v8 and v8.unbind then
				v8.unbind()
				v8.unbind = nil
			end
		end
	}
end

local v8 = nil
local v9 = nil
local parent = nil
local v10 = nil
local v11 = {}
local v12 = {}
local watching = false

local v13 = nil
local v14 = nil
local guiObjects = {}
local count2 = 0
local v15 = nil

local v16 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v16 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v16 = result
	end

	local benched

	if v16 then
		benched = v16.benched
	end

	return benched ~= nil and benched() == true
end

local function inLobby() -- 5 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local v17

	if character == nil then
		return false
	end

	v17 = offPitch(character)

	if v17 then
		if LocalPlayer:GetAttribute("InTutorial") == true then
			return false
		end

		return workspace:GetAttribute("ClubMatch") ~= true
	end

	return v17
end

local function find(more, items) -- 1 equivalent call inferred from this helper
	for _, childName in items do
		more = more and more:FindFirstChild(childName)
	end

	return more
end

local function setText(guiObject, items, text: string) -- 10 equivalent calls inferred from this helper
	for _, childName in items do
		guiObject = guiObject and guiObject:FindFirstChild(childName)
	end

	if guiObject and (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) then
		guiObject.Text = text
	end
end

local function dayText(at: number) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return DateTime.fromUnixTimestamp(at):FormatLocalTime("ll", LocalizationService.RobloxLocaleId)
	end)
	return if success then result else ""
end

local function lengthText(len: number?) -- 1 equivalent call inferred from this helper
	if type(len) ~= "number" then
		return ""
	end

	local v17 = math.max(0, (math.round(len)))
	return string.format("%d:%02d", v17 // 60, v17 % 60)
end

local watch

local function usingGamepad(): boolean -- 2 equivalent calls inferred from this helper
	return UserInputService:GetLastInputType().Name:sub(1, 7) == "Gamepad"
end

local function deleteClip(p, guiObject)
	setText(guiObject, { "Fill", "Label" }, "LOADING") -- inferred equivalent call
	task.spawn(function()
		local success, result = pcall(function()
			return Net:Invoke(Clips.DELETE, p.Id)
		end)

		if success and type(result) == "table" and result.ok then
			setInfo(result.info) -- inferred equivalent call
		elseif guiObject.Parent then
			setText(guiObject, { "Fill", "Label" }, "DELETE") -- inferred equivalent call
		end
	end)
end

local function closeConfirm()
	local v17 = v13
	local v18 = v14

	if not (v17 and v18) then
		return
	end

	v14 = nil
	count2 += 1
	local v19 = count2

	for _, v20 in guiObjects do
		v20.Interactable = true
	end

	table.clear(guiObjects)
	v17.window:close()
	TweenService:Create(v17.shade, tweenInfo2, { BackgroundTransparency = 1 }):Play()
	task.delay(tweenInfo2.Time, function()
		if count2 == v19 then
			v17.shade.Visible = false
		end
	end)

	local selectedObject = GuiService.SelectedObject

	if selectedObject and selectedObject:IsDescendantOf(v17.shade) then
		local v20

		if v9 == nil then
			v20 = false
		else
			v20 = v9.Visible

			if v20 then
				if v8 == nil then
					v20 = false
				else
					v20 = v8:isOpen()
				end
			end
		end

		local selectedObject2

		if v20 and usingGamepad() and v18.button:IsDescendantOf(v9) then -- inferred equivalent call
			selectedObject2 = v18.button
		end

		GuiService.SelectedObject = selectedObject2
	end
end

local function askDelete(entry, delete)
	local v17 = v13
	local v18 = v9

	if not (v17 and v18) then
		deleteClip(entry, delete)
		return
	end

	if v14 then
		return
	end

	v14 = { entry = entry, button = delete }
	count2 += 1

	for _, guiObject in v18:GetChildren() do
		if not (guiObject ~= v17.shade and guiObject:IsA("GuiObject") and guiObject.Interactable) then
			continue
		end

		guiObject.Interactable = false
		table.insert(guiObjects, guiObject)
	end

	v17.shade.BackgroundTransparency = 1
	v17.shade.Visible = true
	TweenService:Create(v17.shade, tweenInfo, { BackgroundTransparency = v17.rest }):Play()
	v17.window:open()

	if usingGamepad() and v17.no then -- inferred equivalent call
		GuiService.SelectedObject = v17.no
	end
end

local function clearRows()
	for _, v17 in v11 do
		for _, unbind in v17.unbinds do
			unbind()
		end

		v17.row:Destroy()
	end

	table.clear(v11)

	for _, v17 in v12 do
		v17:Destroy()
	end

	table.clear(v12)
end

local function makeGap(layoutOrder: number)
	local v17 = v10
	local gap = Instance.new("Frame")
	gap.Name = "Gap"
	gap.BackgroundTransparency = 1
	gap.BorderSizePixel = 0
	gap.LayoutOrder = layoutOrder
	local uiAspectRatioConstraint = v17:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		gap.Size = v17.Size
		local clone = uiAspectRatioConstraint:Clone()
		clone.AspectRatio = uiAspectRatioConstraint.AspectRatio / 0.12
		clone.Parent = gap
	else
		local size = v17.Size
		gap.Size = UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale * 0.12, (math.round(size.Y.Offset * 0.12)))
	end

	gap.Parent = parent
	return gap
end

local function render()
	local v17 = v9

	if not (v17 and parent and v10) then
		return
	end

	local v18 = not info2 and {} or info2.list
	local v19 = if info2 then info2.slots else Clips.FREE_SLOTS
	setText(v17, { "Slots", "Count" }, string.format("%d/%d", #v18, v19)) -- inferred equivalent call
	local more = v17:FindFirstChild("More")

	if more then
		local v20

		if info2 == nil then
			v20 = false
		else
			v20 = info2.packs >= Clips.MAX_PACKS
		end

		setText(more, { "Fill", "Content", "Label" }, v20 and "MAX" or "+5 SLOTS") -- inferred equivalent call
		local guiObject = find(more, { "Fill", "Content", "Price" }) -- inferred equivalent call

		if guiObject and guiObject:IsA("GuiObject") then
			guiObject.Visible = not v20
		end

		if v15 and not v20 then
			setText(more, { "Fill", "Content", "Price", "Amount" }, v15.text(Clips.PRODUCT_ID)) -- inferred equivalent call
		end
	end

	local empty = v17:FindFirstChild("Empty")

	if empty and empty:IsA("GuiObject") then
		empty.Visible = info2 ~= nil and #v18 == 0
	end

	local loading = v17:FindFirstChild("Loading")

	if loading and loading:IsA("GuiObject") then
		loading.Visible = info2 == nil
	end

	clearRows()

	for k, v20 in v18 do
		local clone = v10:Clone()
		clone.Name = "Clip" .. tostring(v20.Id)
		clone.Visible = true
		clone.LayoutOrder = 2 * k

		if k > 1 then
			table.insert(v12, makeGap(2 * k - 1))
		end

		local card = clone:FindFirstChild("Card") or clone
		local name = card:FindFirstChild("Name")

		if name and name:IsA("TextLabel") then
			name.AutoLocalize = false
			local text

			if v20.By then
				text = v20.By
			else
				text = not v20.Me and "GOAL" or LocalPlayer.DisplayName
			end

			name.Text = text
		end

		setText(card, { "Kind" }, v20.Me and "YOUR GOAL" or v2[v20.Mode] or "QUICK PLAY") -- inferred equivalent call
		local text = dayText(v20.At or 0) -- inferred equivalent call
		setText(card, { "Day" }, text) -- inferred equivalent call
		local text2 = lengthText(v20.Len) -- inferred equivalent call
		setText(card, { "Length" }, text2) -- inferred equivalent call
		local stripe = card:FindFirstChild("Stripe")

		if stripe and stripe:IsA("GuiObject") then
			local backgroundColor = if v20.Me then color3 else color2
			stripe.BackgroundColor3 = backgroundColor
		end

		local unbinds = {}
		local watch2 = card:FindFirstChild("Watch")

		if watch2 and watch2:IsA("GuiButton") then
			table.insert(unbinds, Button.bind(watch2, {
				onActivated = function()
					watch(v20, card)
				end
			}))
		end

		local delete = card:FindFirstChild("Delete")

		if delete and delete:IsA("GuiButton") then
			table.insert(unbinds, Button.bind(delete, {
				onActivated = function()
					askDelete(v20, delete)
				end
			}))
		end

		clone.Parent = parent
		v11[v20.Id] = { row = clone, unbinds = unbinds }
	end
end

local function download(id: number)
	local v17 = 1
	local v18 = 1
	local pieces = {}
	local v19 = 0

	while v17 <= v18 do
		local success, result = pcall(function()
			return Net:Invoke(Clips.LOAD, id, v17)
		end)

		if not success or type(result) ~= "table" or not result.ok or typeof(result.piece) ~= "buffer" then
			return nil
		end

		v18 = result.count
		v19 = result.size
		pieces[v17] = result.piece
		v17 += 1
	end

	local buf = buffer.create(v19)
	local total = 0

	for _, v20 in pieces do
		if v19 < total + buffer.len(v20) then
			return nil
		end

		buffer.copy(buf, total, v20, 0, buffer.len(v20))
		total += buffer.len(v20)
	end

	if total ~= v19 then
		buf = nil
	end

	return buf
end

watch = function(p, label)
	if watching or InstantReplay2.playing() then
		return
	end

	if not inLobby() then -- inferred equivalent call
		alert("You can watch your clips in the lobby.") -- inferred equivalent call
		return
	end

	watching = true

	for _, childName in { "Watch", "Fill", "Label" } do
		label = label and label:FindFirstChild(childName)
	end

	if label and label:IsA("TextLabel") then
		label.Text = "LOADING"
	end

	task.spawn(function()
		local function fail(p2: string)
			warn("[Clips] couldn't play a clip: " .. p2)
			watching = false

			if label and label.Parent then
				label.Text = "WATCH"
			end

			alert("Couldn't load that clip. Please try again.") -- inferred equivalent call
		end
		local v17 = download(p.Id)

		if v17 then
			local success, result = pcall(Codec.unpack, v17)

			if success then
				local v18, v19 = Stage.new(result, Recorder)

				if v18 then
					if inLobby() and not InstantReplay2.playing() then -- inferred equivalent call
						v18.skipText = "CLOSE"
						function v18.onEnd()
							v18.destroy()
							watching = false

							if inLobby() and v8 then -- inferred equivalent call
								v8:open()
							end
						end

						if label and label.Parent then
							label.Text = "WATCH"
						end

						if v8 then
							v8:close()
						end

						if not InstantReplay2.playClip(v18) then
							v18.destroy()
							watching = false
						end
					else
						v18.destroy()
						watching = false
					end
				else
					local v20 = tostring(v19)
					warn("[Clips] couldn't play a clip: " .. v20)
					watching = false

					if label and label.Parent then
						label.Text = v.watch
					end

					alert(v.loadFailed) -- inferred equivalent call
				end
			else
				local v18 = tostring(result)
				warn("[Clips] couldn't play a clip: " .. v18)
				watching = false

				if label and label.Parent then
					label.Text = v.watch
				end

				alert(v.loadFailed) -- inferred equivalent call
			end
		else
			warn("[Clips] couldn't play a clip: download")
			watching = false

			if label and label.Parent then
				label.Text = v.watch
			end

			alert(v.loadFailed) -- inferred equivalent call
		end
	end)
end

function Clips2.open()
	if not v8 then
		return
	end

	if info2 == nil then
		fetchInfo() -- inferred equivalent call
	end

	render()
	v8:open()

	if v15 then
		pcall(v15.refresh)
	end
end

function Clips2.close()
	closeConfirm()

	if v8 then
		v8:close()
	end
end

local function buildConfirm(clips)
	local deleteConfirm = clips:FindFirstChild("DeleteConfirm")
	local card = deleteConfirm and deleteConfirm:FindFirstChild("Card")

	if deleteConfirm and deleteConfirm:IsA("GuiObject") and card and card:IsA("GuiObject") then
		local backgroundTransparency = deleteConfirm.BackgroundTransparency
		deleteConfirm.Visible = false
		setText(card, { "Header", "Title" }, "DELETE CLIP") -- inferred equivalent call
		setText(card, { "Fill", "Text" }, "Are you sure you want to delete this clip?") -- inferred equivalent call
		local yes = card:FindFirstChild("Yes", true)
		local no = card:FindFirstChild("No", true)
		local close = card:FindFirstChild("Close", true)
		local label = yes and yes:FindFirstChild("Label", true)

		if label and label:IsA("TextLabel") then
			label.Text = "YES"
		end

		local label2 = no and no:FindFirstChild("Label", true)

		if label2 and label2:IsA("TextLabel") then
			label2.Text = "NO"
		end

		local v17 = {
			shade = deleteConfirm,
			window = Window.new(card, { startOpen = false }),
			no = 0,
			rest = 0
		}
		local no2

		if no and no:IsA("GuiButton") then
			no2 = no
		end

		v17.no = no2
		v17.rest = backgroundTransparency
		v13 = v17

		if yes and yes:IsA("GuiButton") then
			Button.bind(yes, {
				onActivated = function()
					local v18 = v14

					if v18 then
						closeConfirm()
						deleteClip(v18.entry, v18.button)
					end
				end
			})
		end

		if no and no:IsA("GuiButton") then
			Button.bind(no, { onActivated = closeConfirm })
		end

		if close and close:IsA("GuiButton") then
			Button.bind(close, { onActivated = closeConfirm })
		end
	elseif deleteConfirm then
		warn("[Clips] GameUI.Clips.DeleteConfirm has no Card: DELETE deletes without asking")
	end
end

local function buildWindow()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI", 30)
	local clips = gameUI and gameUI:WaitForChild("Clips", 30)

	if not (clips and clips:IsA("GuiObject")) then
		warn("[Clips] no GameUI.Clips: MY CLIPS can't open")
		return
	end

	v9 = clips
	local list = clips:FindFirstChild("List")

	if not (list and list:IsA("ScrollingFrame")) then
		list = nil
	end

	parent = list
	local row = parent and parent:FindFirstChild("Row")

	if row and row:IsA("GuiObject") then
		row.Visible = false
		row.Parent = nil
		v10 = row
	end

	local uiListLayout = parent and parent:FindFirstChildOfClass("UIListLayout")

	if parent and uiListLayout then
		local v17 = parent
		v17.AutomaticCanvasSize = Enum.AutomaticSize.None
		local function fit() -- 1 equivalent call inferred from this helper
			local y = clips.AbsoluteSize.Y

			if y > 0 then
				v17.CanvasSize = UDim2.new(0, 0, (uiListLayout.AbsoluteContentSize.Y + 1) / y, 0)
			end
		end
		uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
		clips:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit() -- inferred equivalent call
	end

	v8 = Window.new(clips, { startOpen = false })
	buildConfirm(clips)
	local more = clips:FindFirstChild("More")

	if more and more:IsA("GuiButton") then
		Button.bind(more, {
			onActivated = function()
				if info2 and info2.packs >= Clips.MAX_PACKS then
					return
				end

				if canBuy() then -- inferred equivalent call
					purchaseSound()
				end

				task.spawn(function()
					local success, result = pcall(function()
						return Net:Invoke(Clips.BUY)
					end)

					if success and type(result) == "table" and result.reason == "unavailable" then
						alert("More slots aren't available yet.") -- inferred equivalent call
					end
				end)
			end
		})
	end

	local gamepadCursor = script.Parent:FindFirstChild("GamepadCursor")

	if gamepadCursor and gamepadCursor:IsA("ModuleScript") then
		local success, result = pcall(require, gamepadCursor)

		if success and type(result) == "table" and type(result.addMenu) == "function" then
			pcall(result.addMenu, clips)
		end
	end

	local clipsMenu = InputActions.new("ClipsMenu", { Priority = 200, Sink = true, Enabled = false })
	clipsMenu.Instance:SetAttribute("WorksInLobby", true)
	clipsMenu:Bind("ClipsBack", {
		Bindings = { Enum.KeyCode.ButtonB },
		Pressed = function()
			if v14 then
				closeConfirm()
			else
				Clips2.close()
			end
		end
	})

	clips:GetPropertyChangedSignal("Visible"):Connect(function()
		clipsMenu:SetEnabled(clips.Visible)

		if not clips.Visible then
			closeConfirm()
		end
	end)
	bindableEvent.Event:Connect(function()
		if clips.Visible then
			render()
		end
	end)

	RunService.Heartbeat:Connect(function()
		if clips.Visible and v8:isOpen() and not inLobby() then -- inferred equivalent call
			v8:close()
		end

		if watching and InstantReplay2.playing() and not inLobby() then -- inferred equivalent call
			InstantReplay2.stopLocal()
		end
	end)

	if v15 then
		pcall(function()
			v15.watch(Clips.PRODUCT_ID, function()
				if clips.Visible then
					render()
				end
			end)
		end)
	end
end

function Clips2.OnStart()
	local prices = script.Parent:FindFirstChild("Prices")

	if prices and prices:IsA("ModuleScript") then
		local success, result = pcall(require, prices)

		if success and type(result) == "table" then
			v15 = result
		end
	end

	Net:Connect(Clips.CHANGED, function(p)
		if type(p) == "table" and type(p.list) == "table" and type(p.slots) == "number" then
			info2 = p
			bindableEvent:Fire()
		end
	end)
	Net:Connect(Clips.BOUGHT, function(p)
		bindableEvent2:Fire(p == true)
	end)

	bindableEvent.Event:Connect(function()
		if v5 and not (full() or flag) then -- inferred equivalent call
			task.spawn(saveHeld)
		end
	end)
	bindableEvent2.Event:Connect(function(flag2: boolean)
		local v17 = v6

		if not v17 then
			return
		end

		v6 = nil

		if flag2 then
			if state == "buying" then
				stateFor(v17.s, "saving") -- inferred equivalent call
			end

			task.delay(30, function()
				local v18 = v5

				if v18 and v18.s == v17.s then
					v5 = nil
					local s = v17.s
					local v19

					if v4 == nil then
						v19 = false
					else
						v19 = v4 == s
					end

					warn("[Clips] couldn't save the replay: " .. tostring("slots never came"))

					if v19 then
						showState("failed")
					else
						alert(v.failedAlert) -- inferred equivalent call
					end
				end
			end)
		else
			v17.closed = true

			if v5 and v5.s == v17.s then
				v5 = nil
			end

			if state == "buying" then
				stateFor(v17.s, "full") -- inferred equivalent call
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(10)
			local v17 = v5

			if v17 and os.clock() - v17.at > 180 then
				v5 = nil
			end
		end
	end)
	clipsSave = InputActions.new("ClipsSave", { Priority = 250, Sink = true, Enabled = false })

	clipsSave.Instance:SetAttribute("WorksInLobby", true)
	clipsSave:Bind("SaveReplay", {
		Bindings = { ButtonY },
		Pressed = function()
			Clips2.press(true)
		end
	})

	local v17 = false
	UserInputService.LastInputTypeChanged:Connect(function(p)
		local v18 = p.Name:sub(1, 7) == "Gamepad"

		if v18 ~= v17 then
			v17 = v18

			if v4 ~= nil then
				showState(state)
			end
		end
	end)
	hookSaver()
	fetchInfo() -- inferred equivalent call
	task.spawn(buildWindow)

	if RunService:IsStudio() then
		local clipsTest = Instance.new("BindableFunction")
		clipsTest.Name = "ClipsTest"
		function clipsTest.OnInvoke(p: string, PRODUCT_ID)
			if p == "open" then
				Clips2.open()
			elseif p == "close" then
				Clips2.close()
			elseif p == "press" then
				Clips2.press(PRODUCT_ID == true)
			elseif p == "watch" then
				local v18 = info2 and info2.list[PRODUCT_ID or 1]
				local v19 = v18 and v11[v18.Id]

				if v18 and v19 then
					watch(v18, v19.row:FindFirstChild("Card") or v19.row)
				else
					return false
				end
			elseif p == "delete" then
				local entry = info2 and info2.list[PRODUCT_ID or 1]
				local v18 = entry and v11[entry.Id]
				local card = v18 and (v18.row:FindFirstChild("Card") or v18.row)
				local delete = card and card:FindFirstChild("Delete")

				if entry and delete and delete:IsA("GuiButton") then
					askDelete(entry, delete)
				else
					return false
				end
			elseif p == "no" then
				closeConfirm()
			elseif p == "bought" then
				bindableEvent2:Fire(PRODUCT_ID == true)
			elseif p == "product" then
				Clips.PRODUCT_ID = PRODUCT_ID
			end

			local v18 = {
				info = info2,
				state = state,
				showing = v4 ~= nil,
				shownFor = os.clock() - lastTime,
				held = v5 ~= nil,
				buying = v6 ~= nil,
				watching = watching,
				label = 0,
				asking = 0
			}
			local label

			if v3 and v3.label then
				label = v3.label.Text
			end

			v18.label = label
			local asking

			if v14 then
				asking = v14.entry.Id
			end

			v18.asking = asking
			return v18
		end

		clipsTest.Parent = LocalPlayer:WaitForChild("PlayerScripts")
	end
end

return Clips2