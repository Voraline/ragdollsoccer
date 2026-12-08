local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Clubs = require((Game:WaitForChild("Clubs")))
local Net = require(Shared:WaitForChild("Net"))
local ui = script.Parent.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Window = require((ui:WaitForChild("Window")))

local LocalPlayer = Players.LocalPlayer

local Clubmates = {}
Clubmates.SHOW_FOR = 25
Clubmates.QUIET_FOR = 20
Clubmates.CONFIRM_FOR = 2.5
Clubmates.TOUCH_GAP = 0.012
Clubmates.TOUCH_SPOT = UDim2.fromScale(0.015, 0.32)
Clubmates.ANSWER_WAIT = 8
Clubmates.REMOTE = "ClubsSquadInvite"
Clubmates.INVITE_WAIT = 60
local color = Color3.fromHex("171512")
local color2 = Color3.fromRGB(128, 130, 136)
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local color3 = Color3.fromHex("fff9eb")
local color4 = Color3.new(1, 1, 1)

local function free(): boolean -- 3 equivalent calls inferred from this helper
	return LocalPlayer:GetAttribute("InTutorial") ~= true and not Clubs.isMatch()
end

local function inLobby(): boolean -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil
		and character:GetAttribute("Team") == nil
		and workspace:GetAttribute("PracticeServer") ~= true
		and workspace:FindFirstChild("Lobby") ~= nil
end

local v = false
task.spawn(function()
	local proMode = Game:WaitForChild("ProMode", 10)
	local success, result = pcall(require, proMode)

	if success and type(result) == "table" and type(result.isPro) == "function" then
		local success2, result2 = pcall(result.isPro)
		v = success2 and result2 == true
	end
end)

local function stays(): boolean -- 2 equivalent calls inferred from this helper
	if not free() then -- inferred equivalent call
		return false
	end

	if v or workspace:GetAttribute("PracticeServer") == true then
		return true
	end

	local character = LocalPlayer.Character
	return character ~= nil and character:GetAttribute("Team") ~= nil
end

local function paint(team, color5: Color3, name: string)
	if not team then
		return
	end

	local fill = team:FindFirstChild("Fill")
	local uiGradient = fill and fill:FindFirstChildOfClass("UIGradient")

	if uiGradient then
		uiGradient.Color = ColorSequence.new(color5, color5:Lerp(color4, 0.5))
	end

	local name2 = team:FindFirstChild("Name")

	if name2 and name2:IsA("TextLabel") then
		name2.Text = name
		local lerped = color5:Lerp(color4, 0.25)
		local textColor

		if 0.2126 * lerped.R + 0.7152 * lerped.G + 0.0722 * lerped.B > 0.55 then
			textColor = color
		else
			textColor = color3
		end

		name2.TextColor3 = textColor
	end
end

local function setText(guiObject, text: string) -- 6 equivalent calls inferred from this helper
	if guiObject and (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) then
		guiObject.Text = text
	end
end

local function nameOf(club, p: number)
	for _, v2 in (type(club) ~= "table" or type(club.members) ~= "table") and {} or club.members do
		if v2.id == p then
			return string.upper((tostring(v2.display or v2.name)))
		end
	end

	local playerByUserId = Players:GetPlayerByUserId(p)

	if playerByUserId then
		return (string.upper(playerByUserId.DisplayName))
	end

	return "A CLUBMATE"
end

local function spots(data, flag: boolean?): (boolean, boolean)
	local v2 = type(data) == "table" and data.squad

	if not v2 or not data.club or data.match or v2.searching or v2.found ~= nil or #v2.members == 0 and not flag then
		return false, false
	end

	if table.find(v2.members, LocalPlayer.UserId) then
		return false, false
	end

	local size = v2.size or Clubs.SQUAD
	local v3 = #v2.members - (v2.keeper and 1 or 0)
	return v2.keeper == nil, v3 < size - 1
end

function Clubmates.start(data)
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local clubJoin = gameUI:WaitForChild("ClubJoin", 30)

	if not clubJoin or not clubJoin:IsA("GuiObject") or type(data) ~= "table" or not data.onState then
		return
	end

	local fill = clubJoin:FindFirstChild("Fill") or clubJoin
	local keeper = fill:FindFirstChild("Keeper")
	local outfield = fill:FindFirstChild("Outfield")
	local close = fill:FindFirstChild("Close")

	if not (keeper and keeper:IsA("GuiObject") and outfield and outfield:IsA("GuiObject")) then
		return
	end

	local name = fill:FindFirstChild("Team") and fill.Team:FindFirstChild("Name")

	if name and name:IsA("TextLabel") then
		name.AutoLocalize = false
	end

	setText(keeper:FindFirstChild("Label", true), "JOIN AS KEEPER") -- inferred equivalent call
	setText(outfield:FindFirstChild("Label", true), "JOIN AS FIELDER") -- inferred equivalent call

	local backgroundColor3s = {}
	local v2 = {}
	local v3 = {}
	local v4 = {}

	for _, v5 in { keeper, outfield } do
		local guiObject = v5:FindFirstChild("Fill")

		if not (guiObject and guiObject:IsA("GuiObject")) then
			guiObject = v5
		end

		backgroundColor3s[v5] = guiObject.BackgroundColor3
		v2[v5] = true
	end

	local function setOpen(instance, flag: boolean, p: string, p2: string)
		instance.Visible = true
		local label = instance:FindFirstChild("Label", true)

		if not flag then
			p = p2
		end

		setText(label, p) -- inferred equivalent call

		if v2[instance] == flag then
			return
		end

		v2[instance] = flag
		local guiObject = instance:FindFirstChild("Fill")

		if guiObject then
			if not guiObject:IsA("GuiObject") then
				guiObject = instance
			end
		else
			guiObject = instance
		end

		if flag then
			instance.Interactable = true
			local tween = TweenService:Create(guiObject, tweenInfo, {
				BackgroundColor3 = backgroundColor3s[instance]
			})
			tween.Completed:Once(function()
				if v2[instance] and v3[instance] and not v4[instance] then
					v4[instance] = Button.bind(instance, v3[instance])
				end
			end)
			tween:Play()
		else
			local v5 = v4[instance]
			v4[instance] = nil

			if v5 then
				v5()
			end

			instance.Interactable = false
			TweenService:Create(guiObject, tweenInfo, { BackgroundColor3 = color2 }):Play()
			local scale = instance:FindFirstChild("Scale")

			if scale and scale:IsA("UIScale") then
				TweenService:Create(scale, tweenInfo, { Scale = 1 }):Play()
			end

			if GuiService.SelectedObject == instance then
				local selectedObject

				if instance == keeper then
					selectedObject = outfield
				else
					selectedObject = keeper
				end

				if not v2[selectedObject] then
					selectedObject = nil
				end

				GuiService.SelectedObject = selectedObject
			end
		end
	end

	local position = clubJoin.Position
	local anchorPoint = clubJoin.AnchorPoint
	local function placeCard()
		local mobile = gameUI:FindFirstChild("Mobile")
		local buttons = mobile and mobile:FindFirstChild("Buttons")
		local v5

		if buttons == nil then
			v5 = false
		else
			v5 = buttons:IsA("GuiObject")
				and buttons.Visible
				and (not mobile:IsA("GuiObject") or mobile.Visible == true)
		end

		if v5 then
			clubJoin.AnchorPoint = Vector2.zero
			local lobbyMenu = gameUI:FindFirstChild("LobbyMenu")
			local absoluteSize = gameUI.AbsoluteSize

			if not (lobbyMenu and lobbyMenu:IsA("GuiObject") and absoluteSize.X > 0 and absoluteSize.Y > 0) then
				clubJoin.Position = Clubmates.TOUCH_SPOT

				return
			end

			local v6 = lobbyMenu.AbsolutePosition - gameUI.AbsolutePosition
			local v7 = inLobby() -- inferred equivalent call
			local v8

			if v7 then
				v8 = (v6.X + lobbyMenu.AbsoluteSize.X) / absoluteSize.X + Clubmates.TOUCH_GAP
			else
				v8 = v6.X / absoluteSize.X
			end

			clubJoin.Position = UDim2.fromScale(v8, v6.Y / absoluteSize.Y)
		else
			clubJoin.AnchorPoint = anchorPoint
			clubJoin.Position = position
		end
	end

	local v5 = Window.new(clubJoin, { startOpen = false })
	local flag = false
	local v6 = 0
	local v7 = 0
	local count = 0
	local v8 = 0
	local v9 = nil
	local v10 = nil
	local v11 = nil
	local v12 = nil
	local v13 = nil
	local v14 = false

	local function hide() -- 7 equivalent calls inferred from this helper
		if flag then
			flag = false
			v5:close()
		end
	end

	local function render()
		if not flag then
			return
		end

		placeCard()

		if os.clock() < v7 then
			return
		end

		local v15 = v9

		if os.clock() < v6 and type(v15) == "table" and v15.club then
			paint(fill:FindFirstChild("Team"), Clubs.color(v15.club.color), string.upper((tostring(v15.club.name))))
			setText(fill:FindFirstChild("From"), "YOU'RE IN THE SQUAD") -- inferred equivalent call
			keeper.Visible = false
			outfield.Visible = false
		else
			if v13 and os.clock() >= v13.ends then
				v13 = nil
			end

			local v16

			if v13 and type(v15) == "table" and v15.club and v15.club.id == v13.club then
				v16 = v13
			end

			local v17, v18 = spots(v15, v16 ~= nil)

			if (v17 or v18) and free() and not data.isOpen() then -- inferred equivalent call
				local club = v15.club
				local squad = v15.squad
				paint(fill:FindFirstChild("Team"), Clubs.color(club.color), string.upper((tostring(club.name))))
				setOpen(keeper, v17, "JOIN AS KEEPER", "KEEPER FULL")
				setOpen(outfield, v18, "JOIN AS FIELDER", "FIELDERS FULL")

				if v16 then
					setText( -- inferred equivalent call
						fill:FindFirstChild("From"),
						string.format("%s INVITED YOU TO A CLUB MATCH", string.upper(v16.name))
					)
					return
				else
					local v19 = {}

					if v12 and table.find(squad.members, v12) then
						table.insert(v19, v12)
					end

					for i = #squad.members, 1, -1 do
						if squad.members[i] ~= v12 then
							table.insert(v19, squad.members[i])
						end
					end

					local v20 = nameOf(club, v19[1])
					local from = fill:FindFirstChild("From")
					local v21

					if #v19 == 1 then
						v21 = v20 .. " IS QUEUING FOR A CLUB MATCH"
					elseif #v19 == 2 then
						v21 = v20 .. " AND " .. nameOf(club, v19[2]) .. " ARE QUEUING FOR A CLUB MATCH"
					else
						v21 = string.format("%s AND %d MORE ARE QUEUING FOR A CLUB MATCH", v20, #v19 - 1)
					end

					setText(from, v21) -- inferred equivalent call
					return
				end
			end

			hide() -- inferred equivalent call
		end
	end

	local function offer(flag2: boolean?)
		if (not (os.clock() < v8) or flag2) and free() and not data.isOpen() then -- inferred equivalent call
			v6 = 0
			local v15 = flag
			flag = true
			render()

			if not flag then
				return
			end

			if not v15 then
				v5:open()
			end

			count += 1
			local v16 = count
			task.spawn(function()
				local v17 = os.clock() + Clubmates.SHOW_FOR

				while v16 == count and flag and os.clock() < v17 do
					task.wait(0.5)

					if v16 ~= count then
						continue
					end

					render()

					if not stays() then -- inferred equivalent call
						continue
					end

					local now = os.clock()

					if v6 <= now then
						v17 = math.max(v17, os.clock() + Clubmates.SHOW_FOR)
					end
				end

				if v16 == count then
					hide() -- inferred equivalent call
				end
			end)
		end
	end

	data.onState(function(p)
		v9 = p
		local v15 = type(p) == "table" and p.club

		if v15 then
			local v16 = (not p.squad or type(p.squad.members) ~= "table") and {} or p.squad.members

			if v11 ~= v15.id or #v16 == 0 then
				v14 = false
			end

			local v17 = nil

			if v10 and v11 == v15.id then
				for _, v18 in v16 do
					if v10[v18] or v18 == LocalPlayer.UserId then
						continue
					end

					v17 = v18
				end
			end

			local set = {}

			for _, v18 in v16 do
				set[v18] = true
			end

			local id = v15.id
			v10 = set
			v11 = id

			if v17 then
				v12 = v17
				v14 = false
				offer()
			elseif flag then
				render()
			end
		else
			v10 = nil
			v11 = nil
			v14 = false
			hide() -- inferred equivalent call
		end
	end)

	local function join(flag2: boolean, p)
		if not flag or os.clock() < v7 or not v2[p] then
			return
		end

		v7 = os.clock() + Clubmates.ANSWER_WAIT
		task.delay(Clubmates.ANSWER_WAIT, render)
		data.joinSquad(flag2, p, function()
			v7 = 0
			v13 = nil

			if inLobby() then -- inferred equivalent call
				data.open("Club")
			end

			if data.isOpen() or not flag then
				hide() -- inferred equivalent call
			else
				v6 = os.clock() + Clubmates.CONFIRM_FOR
				count += 1
				local v15 = count
				render()
				task.delay(Clubmates.CONFIRM_FOR, function()
					if v15 == count then
						hide() -- inferred equivalent call
					end
				end)
			end
		end)
	end
	v3[keeper] = {
		onActivated = function()
			join(true, keeper)
		end
	}

	v3[outfield] = {
		onActivated = function()
			join(false, outfield)
		end
	}

	for _, v15 in { keeper, outfield } do
		if not v2[v15] or v4[v15] then
			continue
		end

		v4[v15] = Button.bind(v15, v3[v15])
	end

	if close and close:IsA("GuiButton") then
		Button.bind(close, {
			onActivated = function()
				v8 = os.clock() + Clubmates.QUIET_FOR
				v13 = nil
				v14 = true
				hide() -- inferred equivalent call
			end
		})
	end

	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB and flag and inLobby() then -- inferred equivalent call
			v8 = os.clock() + Clubmates.QUIET_FOR
			v13 = nil
			v14 = true
			hide() -- inferred equivalent call
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)

			if flag or v14 then
				continue
			end

			local now = os.clock()

			if not (v8 <= now) or not stays() or data.isOpen() then -- inferred equivalent call
				continue
			end

			local v15, v16 = spots(v9)

			if v15 or v16 then
				offer()
			end
		end
	end)

	local function invited(data2)
		if
			type(data2) ~= "table"
			or type(data2.from) ~= "number"
			or type(data2.name) ~= "string"
			or type(data2.club) ~= "string"
		then
			return
		end

		local v15 = {
			from = data2.from,
			name = data2.name,
			club = data2.club,
			ends = os.clock() + Clubmates.INVITE_WAIT
		}
		v13 = v15
		offer(true)
		local v16 = false

		while v13 == v15 and os.clock() < v15.ends do
			if flag and not v16 then
				v15.ends = os.clock() + Clubmates.SHOW_FOR
				v16 = true
			elseif not flag then
				offer(true)
			end

			task.wait(0.5)
		end
	end
	task.spawn(function()
		for _ = 1, 30 do
			if pcall(function()
				Net:Connect(Clubmates.REMOTE, function(p)
					task.spawn(invited, p)
				end)
			end) then
				break
			end

			task.wait(1)
		end
	end)
end

return Clubmates