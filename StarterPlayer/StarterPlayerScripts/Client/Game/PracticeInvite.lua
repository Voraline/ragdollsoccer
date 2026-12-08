local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require((Shared:WaitForChild("Net")))
local PracticeInvite = require((Game:WaitForChild("PracticeInvite")))
local Practice = require((Game:WaitForChild("Practice")))

local PrivatePro = Game:FindFirstChild("PrivatePro")
local success, result = pcall(require, PrivatePro)

if not success or type(result) ~= "table" then
	result = nil
end

local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local PracticeInvite2 = {}
PracticeInvite2.list = nil
Color3.fromHex("171512")
local color = Color3.fromHex("fff9eb")
local color2 = Color3.fromHex("2bffac")
local color3 = Color3.fromHex("d8d2c4")

local v = 76989843787467

local TestPlace = Game:FindFirstChild("TestPlace")

if TestPlace and TestPlace:IsA("ModuleScript") then
	local module = require(TestPlace)
	v = module.place(v)
end

local v2 = { [1] = true, [4] = true, [5] = true }

local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function preferredInput()
	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return "Touch"
	end

	local success2, result2 = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success2 and typeof(result2) == "EnumItem" then
		local name = result2.Name
		return if name == "MicroGamepad" then "Gamepad" else name
	elseif UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Touch"
	else
		return "KeyboardAndMouse"
	end
end

local function moveAction() -- 1 equivalent call inferred from this helper
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
	local move = mannequin and mannequin:FindFirstChild("Move")
	return if move and move:IsA("InputAction") then move else nil
end

local v3 = {}
local function headshot(p: number)
	local v4 = v3[p]

	if v4 then
		return v4
	end

	local success2, result2 = pcall(function()
		return Players:GetUserThumbnailAsync(p, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)

	if not success2 or type(result2) ~= "string" then
		return ""
	end

	v3[p] = result2
	return result2
end

local function labelOf(instance) -- 2 equivalent calls inferred from this helper
	local label = instance and instance:FindFirstChild("Label", true)
	return if label and label:IsA("TextLabel") then label else nil
end

local function fillOf(invite) -- 1 equivalent call inferred from this helper
	local fill = invite and invite:FindFirstChild("Fill")
	return if fill and fill:IsA("Frame") then fill else nil
end

local function overlaps(vector2: Vector2, absoluteSize: Vector2, absolutePosition: Vector2, absoluteSize2: Vector2): boolean -- 3 equivalent calls inferred from this helper
	return vector2.X < absolutePosition.X + absoluteSize2.X
		and absolutePosition.X < vector2.X + absoluteSize.X
		and vector2.Y < absolutePosition.Y + absoluteSize2.Y
		and absolutePosition.Y < vector2.Y + absoluteSize.Y
end

local function shows(guiObject): boolean
	if not (guiObject and guiObject:IsA("GuiObject")) then
		return false
	end

	while guiObject and guiObject:IsA("GuiObject") do
		if not guiObject.Visible then
			return false
		end

		guiObject = guiObject.Parent
	end

	return true
end

local v4 = nil
local function watchClubs()
	local clubs = script.Parent:FindFirstChild("Clubs")

	if not (clubs and clubs:IsA("ModuleScript")) then
		return
	end

	local success2, result2 = pcall(require, clubs)

	if success2 and type(result2) == "table" and type(result2.onState) == "function" then
		result2.onState(function(p)
			v4 = p
		end)
	end
end

local function startInviting(instance, object, p: string?)
	local practiceInviteButton = instance:WaitForChild("PracticeInviteButton", 10)
	local practiceInvite = instance:WaitForChild("PracticeInvite", 10)
	local button = practiceInviteButton and practiceInviteButton:FindFirstChild("Button")

	if not (practiceInviteButton and practiceInviteButton:IsA("GuiObject") and practiceInvite and practiceInvite:IsA("GuiObject") and button and button:IsA("GuiButton")) then
		warn("[PracticeInvite] no GameUI.PracticeInviteButton or GameUI.PracticeInvite: no invites from this practice")
		return
	end

	local practice

	if p == "pro" then
		practice = nil
	else
		practice = instance:FindFirstChild("Practice")
	end

	local returnLobbyButton = instance:FindFirstChild("ReturnLobbyButton")
	local guiObject

	if p == "pro" then
		guiObject = returnLobbyButton and returnLobbyButton:FindFirstChild("Button")
	else
		guiObject = practice and practice:FindFirstChild("Tab")
	end

	local v5

	if p == "pro" and Players.MaxPlayers > 0 then
		v5 = Players.MaxPlayers
	elseif p == "pro" and result then
		v5 = result.MAX_PLAYERS
	else
		v5 = PracticeInvite.MAX_PLAYERS
	end

	local list = practiceInvite:FindFirstChild("List")
	local row = list and list:FindFirstChild("Row")
	local empty = practiceInvite:FindFirstChild("Empty")
	local value = practiceInvite:FindFirstChild("Count") and practiceInvite.Count:FindFirstChild("Value")
	local more = practiceInvite:FindFirstChild("More")

	if not (list and row) then
		warn("[PracticeInvite] GameUI.PracticeInvite has no List.Row")
		return
	end

	row.Parent = nil
	row.Visible = true
	local v6 = Window.new(practiceInvite, { startOpen = false })
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")

	local practiceInviteMenu = InputActions.new("PracticeInviteMenu", {
		Priority = 1000,
		Sink = true,
		Enabled = false
	})
	practiceInviteMenu:Bind("Window", {
		Bindings = {
			Enum.KeyCode.MouseLeftButton,
			Enum.KeyCode.ButtonA,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.ButtonX,
			Enum.KeyCode.ButtonY,
			Enum.KeyCode.ButtonL1,
			Enum.KeyCode.ButtonL2,
			Enum.KeyCode.ButtonR1,
			Enum.KeyCode.ButtonR2,
			Enum.KeyCode.ButtonL3
		}
	})

	Button.bind(button)

	local v7 = nil
	local v8 = nil
	local function glide(position: UDim2)
		if
			v7
			and math.abs(v7.X.Scale - position.X.Scale) < 0.0001
			and math.abs(v7.Y.Scale - position.Y.Scale) < 0.0001
		then
			return
		end

		if v8 then
			v8:Cancel()
			v8 = nil
		end

		if v7 == nil then
			practiceInviteButton.Position = position
		else
			local tween = TweenService:Create(practiceInviteButton, tweenInfo, {
				Position = position
			})
			v8 = tween
			tween:Play()
		end

		v7 = position
	end
	local function placeButton()
		local absoluteSize = instance.AbsoluteSize
		local visible

		if absoluteSize.X > 0 then
			visible = not playerGui:FindFirstChild("PracticeLoading")
		else
			visible = false
		end

		button.Visible = visible

		if not (visible and guiObject and guiObject:IsA("GuiObject")) then
			return
		end

		local absoluteSize2 = practiceInviteButton.AbsoluteSize
		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize3 = guiObject.AbsoluteSize
		local v9 = 0.008 * absoluteSize.Y
		local v10, v11

		if guiObject.Visible then
			v10 = absolutePosition.X - v9
			v11 = absolutePosition.Y + absoluteSize3.Y / 2
			local vector2 = Vector2.new(v10 - absoluteSize2.X, v11 - absoluteSize2.Y / 2)
			local flag = false

			for _, guiObject2 in not practice and {} or practice:GetChildren() do
				if not (guiObject2 ~= guiObject and guiObject2:IsA("GuiObject") and guiObject2.Name:find("Score") and shows(guiObject2)) then
					continue
				end

				if not overlaps(vector2, absoluteSize2, guiObject2.AbsolutePosition, guiObject2.AbsoluteSize) then -- inferred equivalent call
					continue
				end

				flag = true
			end

			if flag then
				v10 = absolutePosition.X + absoluteSize3.X
				v11 = absolutePosition.Y + absoluteSize3.Y + v9 + absoluteSize2.Y / 2
			end
		else
			v10 = absolutePosition.X + absoluteSize3.X
			v11 = absolutePosition.Y + absoluteSize3.Y / 2
		end

		local absolutePosition2 = instance.AbsolutePosition
		practiceInviteButton.AnchorPoint = Vector2.new(1, 0.5)
		glide(UDim2.fromScale(
			(v10 - absolutePosition2.X) / absoluteSize.X,
			(v11 - absolutePosition2.Y) / absoluteSize.Y
		))
	end

	local v9 = {}
	local v10 = {}
	local nowsByLaunchData = {}
	local v11 = {}
	local v12 = false
	local bindableEvent = Instance.new("BindableEvent")

	local function paint(instance2, p2)
		local invite = instance2:FindFirstChild("Invite", true)
		local label = labelOf(invite) -- inferred equivalent call
		local fill = fillOf(invite) -- inferred equivalent call

		if not (invite and label and fill) then
			return
		end

		local v13 = nowsByLaunchData[p2.id] and os.clock() - nowsByLaunchData[p2.id] < PracticeInvite.INVITE_GAP

		if v11[p2.id] then
			label.Text = "INVITING..."
			fill.BackgroundColor3 = color2
		elseif v13 then
			label.Text = "INVITED"
			fill.BackgroundColor3 = color
		elseif v12 then
			label.Text = "FULL"
			fill.BackgroundColor3 = color3
		else
			label.Text = "INVITE"
			fill.BackgroundColor3 = color2
		end
	end

	local function sizeRows()
		local y = list.AbsoluteSize.Y

		if y <= 0 then
			return
		end

		local uiListLayout = list:FindFirstChildOfClass("UIListLayout")

		if uiListLayout then
			uiListLayout.Padding = UDim.new(0, (math.floor(y * 0.02)))
		end

		for _, v13 in v9 do
			v13.Size = UDim2.new(1, 0, 0, (math.floor(y * 0.2)))
		end
	end
	list:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeRows)

	local function invite(p2)
		if
			v11[p2.id]
			or v12
			or nowsByLaunchData[p2.id] and os.clock() - nowsByLaunchData[p2.id] < PracticeInvite.INVITE_GAP
		then
			return
		end

		v11[p2.id] = true
		local v13 = v9[p2.id]

		if v13 then
			paint(v13, p2)
		end

		object:FireServer("invite", p2.id)
	end

	local function render()
		local count = #Players:GetPlayers()
		v12 = v5 <= count

		if value then
			value.Text = string.format("%d/%d", count, v5)
		end

		local idSet = {}

		for k, v13 in v10 do
			idSet[v13.id] = true
			local v14 = v9[v13.id]

			if not v14 then
				v14 = row:Clone()
				v14.Name = "Row" .. v13.id
				v9[v13.id] = v14

				local displayName = v14:FindFirstChild("DisplayName", true)
				local userName = v14:FindFirstChild("UserName", true)
				local label = v14:FindFirstChild("Tag", true)
					and v14:FindFirstChild("Tag", true):FindFirstChild("Label")
				local headshot2 = v14:FindFirstChild("Headshot", true)

				if displayName then
					displayName.Text = v13.display
				end

				if userName then
					userName.Text = "@" .. v13.user
				end

				if label then
					label.Text = v13.clubmate and "CLUBMATE" or "FRIEND"
				end

				local invite2 = v14:FindFirstChild("Invite", true)

				if invite2 then
					Button.bind(invite2, {
						onActivated = function()
							invite(v13)
						end
					})
				end

				v14.Parent = list

				if headshot2 then
					task.spawn(function()
						local id = v13.id
						local result2 = v3[id]

						if not result2 then
							local success2
							success2, result2 = pcall(function()
								return Players:GetUserThumbnailAsync(
									id,
									Enum.ThumbnailType.HeadShot,
									Enum.ThumbnailSize.Size150x150
								)
							end)

							if success2 and type(result2) == "string" then
								v3[id] = result2
							else
								result2 = ""
							end
						end

						headshot2.Image = result2
					end)
				end
			end

			v14.LayoutOrder = k
			paint(v14, v13)
		end

		for k, v13 in v9 do
			if idSet[k] then
				continue
			end

			v13:Destroy()
			v9[k] = nil
		end

		sizeRows()

		if empty then
			empty.Visible = #v10 == 0
		end

		bindableEvent:Fire()
	end

	local flag = false
	local function read()
		if flag then
			return
		end

		flag = true
		local v13 = {}
		local success2, result2 = pcall(function()
			return LocalPlayer:GetFriendsOnline(200)
		end)

		if success2 and type(result2) == "table" then
			for _, v14 in result2 do
				local visitorId = tonumber(v14.VisitorId)
				local placeId = tonumber(v14.PlaceId)
				local v15 = placeId == PracticeInvite.HOME_PLACE
					or placeId == v
					or placeId == game.PlaceId
					or tonumber(v14.GameId) == game.GameId

				if visitorId and v2[tonumber(v14.LocationType) or -1] and v15 then
					v13[visitorId] = {
						id = visitorId,
						display = tostring(v14.DisplayName or v14.UserName or ""),
						user = tostring(v14.UserName or ""),
						clubmate = false
					}
				end
			end
		elseif not success2 then
			warn("[PracticeInvite] friends online: " .. tostring(result2))
		end

		local v14 = type(v4) == "table" and v4.club

		if type(v14) == "table" and type(v14.members) == "table" then
			for _, member in v14.members do
				local id = tonumber(member.id)

				if not (id and (member.where == "online" or member.where == "here")) then
					continue
				end

				local v15 = v13[id]

				if v15 then
					v15.clubmate = true
				else
					v13[id] = {
						id = id,
						display = tostring(member.display or member.name or ""),
						user = tostring(member.name or ""),
						clubmate = true
					}
				end
			end
		end

		local v15 = {}

		for k, v16 in v13 do
			if k == LocalPlayer.UserId or Players:GetPlayerByUserId(k) then
				continue
			end

			table.insert(v15, v16)
		end

		table.sort(v15, function(a, b)
			if a.clubmate == b.clubmate then
				return a.display:lower() < b.display:lower()
			end

			return a.clubmate
		end)

		v10 = v15
		flag = false
		render()
	end

	local flag2 = false
	local v13 = false
	local v14 = false
	local v15 = nil
	local count = 0

	local function show()
		if flag2 then
			return
		end

		flag2 = true
		v6:open()
		practiceInviteMenu:SetEnabled(true)
		local move = moveAction() -- inferred equivalent call

		if move and move.Enabled then
			move.Enabled = false
			v15 = move
		end

		v14 = GameCamera.isLocked()

		if v14 then
			GameCamera.setLocked(false)
		end

		render()
		count += 1
		local v16 = count
		task.spawn(function()
			while flag2 and count == v16 do
				read()
				task.wait(15)
			end
		end)

		if preferredInput() == "Gamepad" then
			task.defer(function()
				local invite2 = nil

				for _, v17 in v10 do
					local v18 = v9[v17.id]
					invite2 = v18 and v18:FindFirstChild("Invite", true)

					if invite2 then
						break
					end
				end

				GuiService.SelectedObject = invite2 or more
			end)
		end
	end

	local function hide()
		if not flag2 then
			return
		end

		flag2 = false
		v6:close()
		practiceInviteMenu:SetEnabled(false)

		if v15 then
			v15.Enabled = true
			v15 = nil
		end

		if v14 and not GameCamera.isLocked() then
			GameCamera.setLocked(true)
		end

		v14 = false
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(practiceInvite) then
			GuiService.SelectedObject = nil
		end
	end

	local list2 = { changed = bindableEvent.Event, headshot = headshot, onButton = nil }
	function list2.entries()
		return v10
	end

	function list2.state(p2: number): string
		if v11[p2] then
			return "inviting"
		end

		if nowsByLaunchData[p2] and os.clock() - nowsByLaunchData[p2] < PracticeInvite.INVITE_GAP then
			return "invited"
		end

		return if v12 then "full" else "invite"
	end

	function list2.invite(p2: number)
		for _, v16 in v10 do
			if v16.id ~= p2 then
				continue
			end

			invite(v16)
			bindableEvent:Fire()
		end
	end
	function list2.prompt()
		object:FireServer("launch")
	end
	local count2 = 0
	function list2.watch(flag3: boolean)
		if flag3 == v13 then
			return
		end

		v13 = flag3
		count2 += 1

		if flag3 then
			render()
			local v16 = count2
			task.spawn(function()
				while v13 and count2 == v16 do
					if not flag2 then
						read()
					end

					task.wait(15)
				end
			end)
		end
	end

	if p ~= "pro" then
		PracticeInvite2.list = list2
	end

	Button.bind(button, {
		onActivated = function()
			if not flag2 and type(list2.onButton) == "function" and list2.onButton() == true then
				return
			end

			if flag2 then
				hide()
			else
				show()
			end
		end
	})

	local closeButton = practiceInvite:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(hide)
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and flag2 then
			hide()
		end
	end)

	if more then
		Button.bind(more, {
			onActivated = function()
				object:FireServer("launch")
			end
		})
	end

	Players.PlayerAdded:Connect(function()
		if flag2 or v13 then
			task.defer(read)
		end
	end)
	Players.PlayerRemoving:Connect(function()
		if flag2 or v13 then
			task.defer(render)
		end
	end)

	object.OnClientEvent:Connect(function(p2, launchData, value2)
		if p2 == "sent" and type(launchData) == "number" then
			v11[launchData] = nil
			nowsByLaunchData[launchData] = os.clock()
			local v16 = nil

			for _, v17 in v10 do
				if v17.id == launchData then
					v16 = v17
				end
			end

			if v16 then
				Alert.show(string.format("Invite sent to %s", v16.display), 4)
			end

			if flag2 or v13 then
				render()
			end

			task.delay(PracticeInvite.INVITE_GAP + 0.1, function()
				if flag2 or v13 then
					render()
				end
			end)
		elseif p2 == "refused" and type(launchData) == "number" then
			v11[launchData] = nil

			if type(value2) == "string" then
				Alert.show(value2, 4)
			end

			if flag2 or v13 then
				render()
			end
		elseif p2 == "launch" and type(launchData) == "string" then
			local success2, result2 = pcall(function()
				return SocialService:CanSendGameInviteAsync(LocalPlayer)
			end)

			if not (success2 and result2) then
				Alert.show("Roblox invites can't be sent from here.", 4)
				return
			end

			local experienceInviteOptions = Instance.new("ExperienceInviteOptions")
			experienceInviteOptions.PromptMessage = p == "pro"
				and "Come play a private 8v8 match with me in Ragdoll Soccer!"
				or "Come practice with me in Ragdoll Soccer!"
			experienceInviteOptions.LaunchData = launchData
			local success3, result3 = pcall(function()
				SocialService:PromptGameInvite(LocalPlayer, experienceInviteOptions)
			end)

			if not success3 then
				warn("[PracticeInvite] invite prompt: " .. tostring(result3))
				Alert.show("Roblox invites can't be sent from here.", 4)
			end
		elseif p2 == "error" and type(launchData) == "string" and flag2 then
			Alert.show(launchData, 4)
		end
	end)

	if guiObject and guiObject:IsA("GuiObject") then
		guiObject:GetPropertyChangedSignal("Visible"):Connect(function()
			pcall(placeButton)
		end)
	end

	task.spawn(function()
		while practiceInviteButton.Parent do
			pcall(placeButton)
			task.wait(0.2)
		end
	end)
end

local function startCard(instance, object)
	local practiceInviteCard = instance:WaitForChild("PracticeInviteCard", 10)

	if not (practiceInviteCard and practiceInviteCard:IsA("GuiObject")) then
		warn("[PracticeInvite] no GameUI.PracticeInviteCard: invites to practice don't show")
		return
	end

	local v5 = Window.new(practiceInviteCard, { startOpen = false })
	local join = practiceInviteCard:FindFirstChild("Join", true)
	local no = practiceInviteCard:FindFirstChild("No", true)
	local label = labelOf(join) -- inferred equivalent call
	local text = not label and "JOIN" or label.Text
	local name = practiceInviteCard:FindFirstChild("Name")

	local line = practiceInviteCard:FindFirstChild("Line")
	local header = practiceInviteCard:FindFirstChild("Header")
	local title = header and header:FindFirstChild("Title")
	local v6 = not line and "" or line.Text
	local v7 = not title and "" or title.Text
	local headshot2 = practiceInviteCard:FindFirstChild("Headshot")
	local bar = practiceInviteCard:FindFirstChild("Timer") and practiceInviteCard.Timer:FindFirstChild("Bar")
	local clubInvite = instance:FindFirstChild("ClubInvite")
	local practice = instance:FindFirstChild("Practice")
	local panel = practice and practice:FindFirstChild("Panel")

	local v8 = nil
	local flag = false
	local count = 0
	local v9 = nil

	local function resetJoin() -- 4 equivalent calls inferred from this helper
		flag = false

		if label then
			label.Text = text
		end
	end

	local function hide() -- 2 equivalent calls inferred from this helper
		count += 1
		v8 = nil
		resetJoin() -- inferred equivalent call

		if v9 then
			v9:Cancel()
			v9 = nil
		end

		v5:close()
	end

	local function decline() -- 2 equivalent calls inferred from this helper
		if v8 and not flag then
			object:FireServer("no", v8.id)
		end

		hide() -- inferred equivalent call
	end

	local function place()
		local absoluteSize = instance.AbsoluteSize

		if absoluteSize.X <= 0 then
			return
		end

		local absolutePosition = instance.AbsolutePosition
		local absoluteSize2 = practiceInviteCard.AbsoluteSize
		local v10 = 0.985 * absoluteSize.X + absolutePosition.X
		local v11 = 0.17 * absoluteSize.Y + absolutePosition.Y
		local v12 = 0.008 * absoluteSize.Y

		if clubInvite and clubInvite ~= practiceInviteCard and shows(clubInvite) then
			local v13 = clubInvite

			if overlaps(Vector2.new(v10 - absoluteSize2.X, v11), absoluteSize2, v13.AbsolutePosition, v13.AbsoluteSize) then -- inferred equivalent call
				v11 = v13.AbsolutePosition.Y + v13.AbsoluteSize.Y + v12
			end
		end

		if panel and shows(panel) then
			local v13 = panel

			if overlaps(Vector2.new(v10 - absoluteSize2.X, v11), absoluteSize2, v13.AbsolutePosition, v13.AbsoluteSize) then -- inferred equivalent call
				v10 = v13.AbsolutePosition.X - v12
			end
		end

		practiceInviteCard.AnchorPoint = Vector2.new(1, 0)
		practiceInviteCard.Position = UDim2.fromScale(
			(v10 - absolutePosition.X) / absoluteSize.X,
			(v11 - absolutePosition.Y) / absoluteSize.Y
		)
	end

	local function show(value)
		if type(value) ~= "table" or type(value.id) ~= "string" then
			return
		end

		if LocalPlayer:GetAttribute("InTutorial") == true and value.launch ~= true then
			object:FireServer("no", value.id)
			return
		end

		count += 1
		local v10 = count
		v8 = value
		resetJoin() -- inferred equivalent call

		if name then
			name.Text = tostring(value.name or "")
		end

		local v11 = value.kind == "pro"

		if line then
			line.Text = v11 and "INVITED YOU TO A PRIVATE 8V8" or v6
		end

		if title then
			title.Text = v11 and "PRIVATE 8V8 INVITE" or v7
		end

		if headshot2 then
			headshot2.Image = ""
			local from = tonumber(value.from)

			if from then
				task.spawn(function()
					local v12 = from
					local result2 = v3[v12]

					if not result2 then
						local success2
						success2, result2 = pcall(function()
							return Players:GetUserThumbnailAsync(
								v12,
								Enum.ThumbnailType.HeadShot,
								Enum.ThumbnailSize.Size150x150
							)
						end)

						if success2 and type(result2) == "string" then
							v3[v12] = result2
						else
							result2 = ""
						end
					end

					if count == v10 then
						headshot2.Image = result2
					end
				end)
			end
		end

		pcall(place)
		v5:open()

		if bar then
			if v9 then
				v9:Cancel()
			end

			bar.Size = UDim2.fromScale(1, 1)
			local tween = TweenService:Create(bar, TweenInfo.new(PracticeInvite.SHOW_FOR, Enum.EasingStyle.Linear), {
				Size = UDim2.fromScale(0, 1)
			})
			v9 = tween
			tween:Play()
		end

		task.delay(PracticeInvite.SHOW_FOR, function()
			if count == v10 and not flag then
				decline() -- inferred equivalent call
			end
		end)
	end

	if no then
		Button.bind(no, { onActivated = decline })
	end

	local closeButton = practiceInviteCard:FindFirstChild("CloseButton", true)

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(function()
			if flag then
				count += 1
				v8 = nil
			else
				decline() -- inferred equivalent call
			end
		end)
	end

	if join then
		Button.bind(join, {
			onActivated = function()
				if not v8 or flag then
					return
				end

				flag = true
				count += 1
				local v10 = count

				if v9 then
					v9:Pause()
				end

				if label then
					label.Text = "JOINING..."
				end

				object:FireServer("join", v8.id)
				task.delay(40, function()
					if count == v10 then
						resetJoin() -- inferred equivalent call
					end
				end)
			end
		})
	end

	object.OnClientEvent:Connect(function(p, value, value2)
		if p == "invite" then
			show(value)
		elseif p == "error" and v8 then
			resetJoin() -- inferred equivalent call

			if type(value) == "string" then
				Alert.show(value, 4)
			end
		elseif p == "gone" then
			if v8 and v8.id == value then
				hide() -- inferred equivalent call
			end

			if type(value2) == "string" then
				Alert.show(value2, 4)
			end
		end
	end)

	task.spawn(function()
		while practiceInviteCard.Parent do
			if practiceInviteCard.Visible then
				pcall(place)
			end

			task.wait(0.2)
		end
	end)
end

function PracticeInvite2.OnStart()
	watchClubs()
	task.spawn(function()
		local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI", 30)

		if not gameUI then
			return
		end

		local remoteEvent = Net:RemoteEvent(PracticeInvite.REMOTE)
		task.spawn(startCard, gameUI, remoteEvent)

		local flag = false
		local function maybeInviting()
			if flag then
				return true
			end

			if Practice.isPractice() then
				flag = true
				task.spawn(startInviting, gameUI, remoteEvent, nil)
			elseif result and result.isPrivate() then
				flag = true
				task.spawn(startInviting, gameUI, remoteEvent, "pro")
			end

			return flag
		end

		if not maybeInviting() then
			local connections = {}
			local function check()
				if maybeInviting() then
					for _, connection in connections do
						connection:Disconnect()
					end
				end
			end
			table.insert(connections, workspace:GetAttributeChangedSignal(Practice.SERVER):Connect(check))

			if result then
				table.insert(connections, workspace:GetAttributeChangedSignal(result.SERVER_ATTR):Connect(check))
			end

			task.delay(10, function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end)
		end

		remoteEvent:FireServer("ask")
	end)
end

return PracticeInvite2