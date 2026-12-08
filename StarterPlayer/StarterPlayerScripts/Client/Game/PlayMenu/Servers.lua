local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local ServerList = require((Game:WaitForChild("ServerList")))
local ProMode = require((Game:WaitForChild("ProMode")))

local PrivatePro = Game:FindFirstChild("PrivatePro")
local success, result = pcall(require, PrivatePro)

if not success or type(result) ~= "table" then
	result = nil
end

local Game2 = script:FindFirstAncestor("Game")
local ui = Game2:WaitForChild("UI")
local Alert = require((ui:WaitForChild("Alert")))
local Button = require((ui:WaitForChild("Button")))

local LocalPlayer = Players.LocalPlayer

local Servers = {
	FRAME = "ServerBrowser",
	KINDS = { QuickPlay = ServerList.MAIN, ProServers = ServerList.PRO },
	TITLES = { [ServerList.MAIN] = "QUICK PLAY SERVERS", [ServerList.PRO] = "PRO SERVERS (8V8)" },
	HERE = "YOU ARE HERE",
	FULL = "FULL",
	LOADING = "LOADING",
	NONE = "NO SERVERS RIGHT NOW",
	FAILED = "COULDN'T LOAD THE SERVERS. TRY AGAIN IN A MOMENT.",
	REFRESH = 8,
	MAX_HEADS = 8,
	FRIENDS_NAMED = 3,
	BUSY = 5,
	ARRIVE_WAIT = 20,
	GOOD_PING = ServerList.GOOD_PING,
	OK_PING = ServerList.OK_PING,
	ROUND_PING = 5,
	ONLINE_KEEP = 30,
	ONLINE_RETRY = 30,
	ONLINE_WAIT = 1.5,
	NOT_IN_GAME = { [0] = true, [2] = true, [3] = true, [6] = true },
	ROW_RATIO = 11,
	ROW_RATIO_FRIENDS = 7.67,
	TOP = 0.83,
	TOP_Y = 0.085,
	TOP_FRIENDS = 0.56,
	TOP_Y_FRIENDS = 0.08,
	RIM = 0.00437,
	ROW_HOVER = 1.09,
	ROW_PRESS = 0.97,
	ROW_LIGHTEN = 0.06,
	LOCK = "rbxassetid://132743056452450",
	LOCK_W = 0.03,
	LOCK_GAP = 0.004
}

local color = Color3.fromHex("FFF9EB")
local color2 = Color3.fromHex("2BFFAC")
local color3 = Color3.fromHex("FFC24D")
local color4 = Color3.fromHex("FF6B5E")
local color5 = Color3.new(1, 1, 1)
local tweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v = nil
local v2 = nil
local v3 = nil
local v4 = nil
local v5 = nil
local v6 = nil
local v7 = nil
local selectionImageObject = nil
local v8 = nil
local v9 = nil

local flag = false
local v10 = ServerList.MAIN
local count = 0
local v11 = {}
local country = nil
local spot = nil
local flag2 = false
local flag3 = false
local v12 = {}
local v13 = {}
local v14 = 0
local v15 = {}
local flag4 = false
local v16 = nil
local v17 = nil

local v18 = nil
local v19 = false
local v20 = 0

local function child(instance, ...)
	for _, childName in { ... } do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local function setText(p, text: string) -- 14 equivalent calls inferred from this helper
	if p and p.Text ~= text then
		p.Text = text
	end
end

local function show(p, visible: boolean) -- 8 equivalent calls inferred from this helper
	if p then
		p.Visible = visible
	end
end

local function fitCanvas(scrollingFrame)
	local uiListLayout = scrollingFrame:FindFirstChildOfClass("UIListLayout")
	local parent = scrollingFrame.Parent

	if not (uiListLayout and parent and parent:IsA("GuiObject")) then
		return
	end

	scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
	scrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.Always
	local function fit() -- 1 equivalent call inferred from this helper
		local y = parent.AbsoluteSize.Y

		if y > 0 then
			scrollingFrame.CanvasSize = UDim2.fromScale(0, uiListLayout.AbsoluteContentSize.Y / y)
		end
	end
	uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit() -- inferred equivalent call
end

local function headshot(p: number) -- 1 equivalent call inferred from this helper
	return string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", p)
end

local function peopleIn(data)
	local result2 = {}

	for _, v21 in data.u do
		if v15[v21] then
			table.insert(result2, v21)
		end
	end

	local v21 = #result2

	for _, v22 in data.u do
		if not v15[v22] then
			table.insert(result2, v22)
		end
	end

	return result2, v21
end

local function fillHeads(p, list)
	if not p then
		return
	end

	local v21

	if #list > Servers.MAX_HEADS then
		v21 = Servers.MAX_HEADS - 1
	else
		v21 = #list
	end

	for i = 1, Servers.MAX_HEADS do
		local v22 = child(p, "Head" .. i)

		if not v22 then
			continue
		end

		v22.Visible = i <= v21

		if not (i <= v21) then
			continue
		end

		local v23 = child(v22, "Image")
		local image = headshot(list[i]) -- inferred equivalent call

		if v23 and v23.Image ~= image then
			v23.Image = image
		end

		local backgroundColor = if v15[list[i]] then color2 else color
		v22.BackgroundColor3 = backgroundColor
	end

	local v22 = child(p, "More")
	show(v22, v21 < #list) -- inferred equivalent call
	setText(v22, "+" .. tostring(#list - v21)) -- inferred equivalent call
end

local function friendsLine(list, p: number)
	if p == 0 then
		return nil
	end

	local v21 = {}

	for i = 1, math.min(p, Servers.FRIENDS_NAMED) do
		v21[i] = v15[list[i]]
	end

	local v22 = "FRIENDS: " .. table.concat(v21, ", ")

	if Servers.FRIENDS_NAMED < p then
		v22 ..= string.format(" AND %d MORE", p - Servers.FRIENDS_NAMED)
	end

	return string.upper(v22)
end

local function shapeRow(instance, value: string?)
	local aspectRatio

	if value then
		aspectRatio = Servers.ROW_RATIO_FRIENDS
	else
		aspectRatio = Servers.ROW_RATIO
	end

	local uiAspectRatioConstraint = instance:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint then
		uiAspectRatioConstraint.AspectRatio = aspectRatio
	end

	local v21 = child(instance, "Card", "Fill")

	if v21 then
		local v22 = Servers.RIM * aspectRatio
		v21.Position = UDim2.fromScale(v21.Position.X.Scale, v22)
		v21.Size = UDim2.fromScale(v21.Size.X.Scale, 1 - 2 * v22)
	end

	local v22 = child(v21, "Top")

	if v22 then
		local v23

		if value then
			v23 = Servers.TOP_Y_FRIENDS
		else
			v23 = Servers.TOP_Y
		end

		v22.Position = UDim2.fromScale(0, v23)
		local v24 = if value then Servers.TOP_FRIENDS else Servers.TOP
		v22.Size = UDim2.fromScale(1, v24)
	end

	local v23 = child(v21, "Friends")
	show(v23, value ~= nil) -- inferred equivalent call
	setText(v23, value or "") -- inferred equivalent call
end

local function padlock(p, visible: boolean)
	local parent = child(p, "Card", "Fill")
	local v21 = child(parent, "Friends")

	if not (parent and v21) then
		return
	end

	if v21:GetAttribute("BaseX") == nil then
		v21:SetAttribute("BaseX", v21.Position.X.Scale)
		v21:SetAttribute("BaseW", v21.Size.X.Scale)
	end

	local baseX = v21:GetAttribute("BaseX")
	local baseW = v21:GetAttribute("BaseW")
	local lock = child(parent, "Lock")

	if visible and not lock then
		lock = Instance.new("ImageLabel")
		lock.Name = "Lock"
		lock.BackgroundTransparency = 1
		lock.Image = Servers.LOCK
		lock.ImageColor3 = color
		lock.ScaleType = Enum.ScaleType.Fit
		lock.AnchorPoint = Vector2.new(0, 0.5)
		lock.ZIndex = v21.ZIndex
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.Parent = lock
		lock.Parent = parent
	end

	if lock then
		lock.Visible = visible
		lock.Position = UDim2.fromScale(baseX, v21.Position.Y.Scale + v21.Size.Y.Scale / 2)
		lock.Size = UDim2.fromScale(Servers.LOCK_W, v21.Size.Y.Scale * 0.85)
	end

	local v22 = not visible and 0 or Servers.LOCK_W + Servers.LOCK_GAP
	v21.Position = UDim2.fromScale(baseX + v22, v21.Position.Y.Scale)
	v21.Size = UDim2.fromScale(baseW - v22, v21.Size.Y.Scale)
end

local function meNow()
	local success2, networkPing = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
	local v21 = { country = country, ping = 0, spot = 0 }
	local ping

	if success2 and type(networkPing) == "number" and networkPing > 0 then
		ping = networkPing * 1000
	end

	v21.ping = ping
	v21.spot = spot
	return v21
end

local function showPing(p, data, p2)
	local v21 = child(p, "Card", "Fill", "Top", "Ping")

	if not v21 then
		return
	end

	local v22, v23 = ServerList.ping(data, v11, p2)

	if type(v22) == "number" then
		if v23 then
			setText(v21, string.format("%d ms", (math.round(v22)))) -- inferred equivalent call
		else
			local v24 = math.round(v22 / Servers.ROUND_PING) * Servers.ROUND_PING
			setText(v21, string.format("~%d ms", v24)) -- inferred equivalent call
		end

		local textColor

		if v22 <= Servers.GOOD_PING then
			textColor = color2
		elseif v22 <= Servers.OK_PING then
			textColor = color3
		else
			textColor = color4
		end

		v21.TextColor3 = textColor
	else
		setText(v21, "-") -- inferred equivalent call
		v21.TextColor3 = color
	end
end

local function showClock(p, p2) -- 2 equivalent calls inferred from this helper
	setText( -- inferred equivalent call
		child(p, "Card", "Fill", "Top", "Score", "Clock", "Label"),
		ServerList.clock(p2, workspace:GetServerTimeNow())
	)
end

local function fillRow(p, data, p2)
	local v21 = child(child(p, "Card"), "Fill")
	local v22 = child(v21, "Top")
	setText(child(v22, "Count"), string.format("%d/%d", data.n, data.m)) -- inferred equivalent call
	setText(child(v22, "Region"), ServerList.region(data) or "-") -- inferred equivalent call
	showPing(p, data, p2)
	local matchOn = ServerList.matchOn(data)
	show(child(v22, "Score"), matchOn) -- inferred equivalent call
	show(child(v22, "Waiting"), not matchOn) -- inferred equivalent call

	if matchOn then
		setText(child(v22, "Score", "Blue", "Label"), tostring(data.b or 0)) -- inferred equivalent call
		setText(child(v22, "Score", "Red", "Label"), tostring(data.r or 0)) -- inferred equivalent call
		showClock(p, data) -- inferred equivalent call
	end

	local v23, v24 = peopleIn(data)
	fillHeads(child(v22, "Heads"), v23)
	local v25 = friendsLine(v23, v24)
	local v26

	if data.p == true then
		v26 = result ~= nil
	else
		v26 = false
	end

	local v27

	if v26 then
		v27 = string.format(result.ROW_LINE, string.upper((tostring(data.on or ""))))

		if data.lk == true and type(result.LOCKED_ROW) == "string" then
			v27 = result.LOCKED_ROW .. " - " .. v27
		end

		if v25 then
			v27 ..= " - " .. v25
		end
	else
		v27 = v25
	end

	shapeRow(p, v27)
	padlock(p, v26)
	local visible = ServerList.isFull(data) and not data.here
	show(child(v21, "Dim"), visible) -- inferred equivalent call
	show(child(v22, "Join"), not (visible or data.here)) -- inferred equivalent call
	local v28 = child(v22, "State")
	show(v28, visible or data.here == true) -- inferred equivalent call

	if v28 then
		local v29 = if data.here then Servers.HERE else Servers.FULL
		setText(v28, v29) -- inferred equivalent call
		local textColor = if data.here then color2 else color
		v28.TextColor3 = textColor
	end
end

local function choose(data)
	if not (data and flag) then
		return
	end

	local now = os.clock()

	if data.here or ServerList.isFull(data) or not v9 or now < v14 then
		return
	end

	v14 = now + Servers.BUSY

	local v21 = v9
	local v22 = v10
	local j = data.j
	local v23 = v16
	local v24

	if type(data.g) == "string" then
		v24 = data.g
	end

	v21:FireServer(v22, j, v23, v24)
end

local function newRow()
	local clone = v6:Clone()
	clone.Visible = true
	local v21 = child(clone, "Card")
	local v22 = child(v21, "Fill")
	local v23 = child(v22, "Top", "Join")
	local size = v21.Size
	local backgroundColor3 = v22.BackgroundColor3
	local v24 = false
	local function look()
		local guiState = v23.GuiState
		local v25 = guiState == Enum.GuiState.Press
		local v26 = v23.Visible and (v24 or v25 or guiState == Enum.GuiState.Hover)
		local v27

		if v25 then
			v27 = Servers.ROW_PRESS
		else
			v27 = not v26 and 1 or Servers.ROW_HOVER
		end

		local backgroundColor = if v26 then color2 else color
		v21.BackgroundColor3 = backgroundColor
		TweenService:Create(v21, tweenInfo, {
			Size = UDim2.fromScale(size.X.Scale, size.Y.Scale * v27)
		}):Play()
		local backgroundColor2

		if v26 then
			backgroundColor2 = backgroundColor3:Lerp(color5, Servers.ROW_LIGHTEN)
		else
			backgroundColor2 = backgroundColor3
		end

		TweenService:Create(v22, tweenInfo, { BackgroundColor3 = backgroundColor2 }):Play()
	end
	v21.MouseEnter:Connect(function()
		v24 = true
		look()
	end)
	v21.MouseLeave:Connect(function()
		v24 = false
		look()
	end)
	v23:GetPropertyChangedSignal("GuiState"):Connect(look)
	v23:GetPropertyChangedSignal("Visible"):Connect(look)
	v23.SelectionImageObject = selectionImageObject
	Button.bind(v23, {
		onActivated = function()
			choose(v13[clone])
		end
	})

	return clone
end

local function selectFirst()
	if not (flag and v and v2 and v.usingGamepad()) then
		return
	end

	local selectedObject = GuiService.SelectedObject

	if selectedObject and selectedObject:IsDescendantOf(v2) then
		return
	end

	local v21 = 1e999
	local v22 = nil

	for k in v13 do
		local v23 = child(k, "Card", "Fill", "Top", "Join")

		if not (v23 and v23.Visible and k.LayoutOrder < v21) then
			continue
		end

		v21 = k.LayoutOrder
		v22 = v23
	end

	GuiService.SelectedObject = v22 or v7
end

local function render()
	local parent = v4

	if not parent then
		return
	end

	local v21 = meNow()

	local sorted = ServerList.sorted(v11, v15, function(p)
		local v22 = ServerList.ping(p, v11, v21)
		return ServerList.pingBand(v22)
	end)

	local set = {}

	for k, v22 in sorted do
		local v23 = v12[v22.j]

		if not v23 then
			v23 = newRow()
			v12[v22.j] = v23
		end

		v13[v23] = v22
		fillRow(v23, v22, v21)
		v23.LayoutOrder = k
		v23.Parent = parent
		set[v22.j] = true
	end

	for k, v22 in v12 do
		if set[k] then
			continue
		end

		v13[v22] = nil
		v22:Destroy()
		v12[k] = nil
	end

	local v22

	if #sorted == 0 then
		if flag3 then
			v22 = Servers.FAILED
		else
			v22 = if flag2 then Servers.NONE else Servers.LOADING
		end

		if flag2 and not flag3 and v16 then
			v22 = v17

			if not v22 then
				if result then
					v22 = string.format(result.NOT_FOUND, v16)
				else
					v22 = Servers.NONE
				end
			end
		end
	end

	show(v5, v22 ~= nil) -- inferred equivalent call
	setText(v5, v22 or "") -- inferred equivalent call
	selectFirst()
end

local function loadOnline()
	local now = os.clock()

	if v19 or now < v20 or v18 and now - v18.at < Servers.ONLINE_KEEP then
		return
	end

	v19 = true
	task.spawn(function()
		local success2, result2 = pcall(function()
			return LocalPlayer:GetFriendsOnlineAsync(200)
		end)

		if not success2 then
			local success3, result3 = pcall(function()
				return LocalPlayer:GetFriendsOnline(200)
			end)

			if success3 then
				result2 = result3
				success2 = success3
			end
		end

		if success2 and type(result2) == "table" then
			local visitorIds = {}
			local jobs = {}

			for _, v21 in result2 do
				if not (type(v21) == "table" and type(v21.VisitorId) == "number") then
					continue
				end

				table.insert(visitorIds, v21.VisitorId)
				local placeId = v21.PlaceId
				local gameId = v21.GameId

				if not (type(placeId) == "number" and type(gameId) == "string" and gameId ~= "" and gameId ~= game.JobId) then
					continue
				end

				if Servers.NOT_IN_GAME[v21.LocationType] then
					continue
				end

				local gameIds = jobs[placeId] or {}

				if not table.find(gameIds, gameId) then
					table.insert(gameIds, gameId)
				end

				jobs[placeId] = gameIds
			end

			v18 = { at = os.clock(), jobs = jobs, ids = visitorIds }
		else
			v20 = os.clock() + Servers.ONLINE_RETRY
			warn("[Servers] online friends: " .. tostring(result2))
		end

		v19 = false
	end)
end

local function extraFor(p: string)
	local v21 = v18

	if not v21 then
		return nil
	end

	local v22

	if p == ServerList.PRO then
		v22 = ProMode.PLACE_ID
	else
		v22 = ServerList.HOME_PLACE_ID
	end

	local v23 = {}

	for _, v24 in v21.jobs[v22] or {} do
		if #v23 >= ServerList.FRIENDS_MAX then
			break
		end

		table.insert(v23, v24)
	end

	local v24 = {}

	if p == ServerList.PRO then
		table.move(v21.ids, 1, math.min(#v21.ids, ServerList.OWNERS_MAX), 1, v24)
	end

	if #v23 == 0 and #v24 == 0 then
		return nil
	end

	if not (#v23 > 0) then
		v23 = nil
	end

	if not (#v24 > 0) then
		v24 = nil
	end

	return { f = v23, o = v24 }
end

local function refresh(p: number)
	local v21 = v8

	if not v21 then
		return
	end

	local v22 = v10
	local v23 = v16

	loadOnline()

	if not v18 and v19 then
		local lastTime = os.clock()

		while v19 and os.clock() - lastTime < Servers.ONLINE_WAIT do
			task.wait(0.1)
		end
	end

	local v24

	if v23 == nil then
		v24 = extraFor(v22)
	else
		v24 = nil
	end

	local success2, result2 = pcall(function()
		return v21:InvokeServer(v22, v23, v24)
	end)

	if p ~= count or v23 ~= v16 then
		return
	end

	if success2 and type(result2) == "table" and result2.ok == true and type(result2.rows) == "table" then
		if not flag2 and GuiService.SelectedObject == v7 then
			GuiService.SelectedObject = nil
		end

		v11 = result2.rows
		local v25

		if type(result2.line) == "string" then
			v25 = result2.line
		end

		v17 = v25
		local v26

		if type(result2.cc) == "string" then
			v26 = result2.cc
		end

		country = v26
		local v27

		if type(result2.own) == "table" then
			v27 = result2.own
		end

		spot = v27
		flag2 = true
		flag3 = false
	else
		flag3 = true
	end

	render()
end

local function findRemotes()
	if v8 and v9 then
		return true
	end

	local success2, result2 = pcall(function()
		v8 = Net:RemoteFunction(ServerList.ASK)
		local remoteEvent = Net:RemoteEvent(ServerList.JOIN)

		if v9 then
			return
		end

		v9 = remoteEvent
		remoteEvent.OnClientEvent:Connect(function(p, value)
			if p == "error" and type(value) == "string" then
				v14 = 0
				Alert.show(value)

				if flag then
					task.spawn(refresh, count)
				end
			end
		end)
	end)

	if not success2 then
		warn("[Servers] no remotes: " .. tostring(result2))
	end

	return success2
end

local function loadFriends() -- 1 equivalent call inferred from this helper
	if flag4 then
		return
	end

	flag4 = true
	task.spawn(function()
		local success2, result2 = pcall(function()
			local friendsAsync = Players:GetFriendsAsync(LocalPlayer.UserId)

			while true do
				for _, v21 in friendsAsync:GetCurrentPage() do
					if type(v21.Id) ~= "number" then
						continue
					end

					local id = v21.Id
					local v22

					if type(v21.DisplayName) == "string" then
						v22 = v21.DisplayName
					else
						v22 = tostring(v21.Username)
					end

					v15[id] = v22
				end

				if friendsAsync.IsFinished then
					break
				end

				friendsAsync:AdvanceToNextPageAsync()
			end
		end)

		if not success2 then
			flag4 = false
			warn("[Servers] friends list: " .. tostring(result2))
		end

		if flag then
			render()
		end
	end)
end

function Servers.isOpen()
	return flag
end

function Servers.open(kind: string)
	local v21 = v2

	if flag or not v21 then
		return
	end

	flag = true
	count += 1
	local v22 = count
	v10 = kind
	v21:SetAttribute("Kind", kind)
	v16 = nil
	v17 = nil
	v21:SetAttribute("Code", nil)
	v11 = {}
	flag2 = false
	flag3 = false
	v14 = 0
	setText(v3, Servers.TITLES[kind] or "") -- inferred equivalent call
	v21.Visible = true
	render()

	if v4 then
		v4.CanvasPosition = Vector2.zero
	end

	loadFriends() -- inferred equivalent call
	loadOnline()
	task.spawn(function()
		local success2

		if v8 and v9 then
			success2 = true
		else
			local result2
			success2, result2 = pcall(function()
				v8 = Net:RemoteFunction(ServerList.ASK)
				local remoteEvent = Net:RemoteEvent(ServerList.JOIN)

				if v9 then
					return
				end

				v9 = remoteEvent
				remoteEvent.OnClientEvent:Connect(function(p, value)
					if p == "error" and type(value) == "string" then
						v14 = 0
						Alert.show(value)

						if flag then
							task.spawn(refresh, count)
						end
					end
				end)
			end)

			if not success2 then
				warn("[Servers] no remotes: " .. tostring(result2))
			end
		end

		if success2 then
			local lastTime = -1e999

			while v22 == count do
				if os.clock() - lastTime >= Servers.REFRESH then
					lastTime = os.clock()
					refresh(v22)
				else
					for k, v23 in v13 do
						if ServerList.matchOn(v23) then
							showClock(k, v23) -- inferred equivalent call
						end
					end
				end

				task.wait(1)
			end
		elseif v22 == count then
			flag3 = true
			render()
		end
	end)
end

function Servers.search(code: string?)
	local v21 = v2

	if not flag or not v21 or code == v16 or code and v10 ~= ServerList.PRO then
		return
	end

	v16 = code
	v17 = nil
	v21:SetAttribute("Code", code)
	local v22 = v3
	local v23

	if code and result then
		v23 = string.format(result.SEARCH_TITLE, code)
	else
		v23 = Servers.TITLES[v10] or ""
	end

	setText(v22, v23) -- inferred equivalent call
	v11 = {}
	flag2 = false
	flag3 = false
	v14 = 0
	render()

	if v4 then
		v4.CanvasPosition = Vector2.zero
	end

	task.spawn(refresh, count)
end

function Servers.searching()
	return if flag then v16 else nil
end

function Servers.close()
	if not flag then
		return
	end

	flag = false
	count += 1
	local v21 = v2

	if v21 then
		v21.Visible = false
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(v21) then
			GuiService.SelectedObject = nil
		end
	end
end

local function arrive()
	local success2, result2 = pcall(function()
		return TeleportService:GetLocalPlayerTeleportData()
	end)

	if not success2 or type(result2) ~= "table" or result2[ServerList.PICK_TEAM] ~= true or ProMode.isPro() then
		return
	end

	local success3, lobby = pcall(require, (Game2:FindFirstChild("Lobby")))

	if not success3 or type(lobby) ~= "table" then
		return
	end

	local lastTime = os.clock()

	while os.clock() - lastTime < Servers.ARRIVE_WAIT do
		local character = LocalPlayer.Character

		if type(lobby.openPicker) == "function" and character and character:FindFirstChild("Root") then
			lobby.openPicker()
			break
		end

		task.wait(0.2)
	end
end

function Servers.start(instance, p): boolean
	task.spawn(arrive)
	local guiObject = instance:WaitForChild(Servers.FRAME, 5)

	if not (guiObject and guiObject:IsA("GuiObject")) then
		warn("[Servers] no GameUI." .. Servers.FRAME .. ": the server browser can't open")
		return false
	end

	local v21 = child(guiObject, "Content")
	local v22 = child(v21, "Panel", "Fill")
	local scrollingFrame = child(v22, "List")
	local guiObject2 = child(scrollingFrame, "Template")

	if not (scrollingFrame and scrollingFrame:IsA("ScrollingFrame") and guiObject2 and guiObject2:IsA("GuiObject")) then
		warn("[Servers] GameUI." .. Servers.FRAME .. " has no list")
		return false
	end

	guiObject.Visible = false
	guiObject2.Parent = nil
	v2 = guiObject
	v = p
	v4 = scrollingFrame
	v6 = guiObject2
	v5 = child(v22, "Status")
	v3 = child(v21, "Header", "Title")
	fitCanvas(scrollingFrame)

	local serverBrowserSelection = Instance.new("Frame")
	serverBrowserSelection.Name = "ServerBrowserSelection"
	serverBrowserSelection.BackgroundTransparency = 1
	selectionImageObject = serverBrowserSelection
	local button = child(v21, "Header", "Back")

	if button and button:IsA("GuiButton") then
		v7 = button
		button.Visible = true
		Button.bind(button, {
			onActivated = function()
				p.back()
			end
		})
	end

	local button2 = child(v21, "Header", "CloseButton")

	if button2 and button2:IsA("GuiButton") then
		Button.bind(button2, {
			onActivated = function()
				p.exit()
			end
		})
	end

	return true
end

return Servers