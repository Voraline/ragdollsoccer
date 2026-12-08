local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Quests = require((Shared:WaitForChild("Game"):WaitForChild("Quests")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromRGB(43, 255, 172)
local color2 = Color3.fromRGB(23, 21, 18)
local color3 = Color3.fromRGB(255, 249, 235)

local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v = nil
local v2 = {}
local timer = nil
local v3 = nil
local v4 = nil

local v5 = {}
local day = nil
local v6 = 0

local function sounds()
	local uiSounds = script.Parent:FindFirstChild("UISounds")

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success, result = pcall(require, uiSounds)

		if success and type(result) == "table" and type(result.play) == "function" then
			return result
		end
	end

	return nil
end

local function boardPart() -- 1 equivalent call inferred from this helper
	local lobby = workspace:FindFirstChild("Lobby")
	local questBoard = lobby and lobby:FindFirstChild("QuestBoard")
	local board = questBoard and questBoard:FindFirstChild("Board")
	return if board and board:IsA("BasePart") then board else nil
end

local function textOf(p) -- 2 equivalent calls inferred from this helper
	local v7 = Quests.LIST[p.id]

	if not v7 then
		return (tostring(p.id))
	end

	if v7.restrictedText and LocalPlayer:GetAttribute("PaidRandomItemsRestricted") == true then
		return v7.restrictedText
	end

	return v7.text
end

local function usingGamepad(): boolean
	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and result then
		return result == Enum.PreferredInput.Gamepad
	end

	return string.find(UserInputService:GetLastInputType().Name, "Gamepad") ~= nil
end

local function countdown(p: number)
	local v7 = math.max(0, (math.floor(p)))
	local v8 = math.floor(v7 / 3600)
	local v9 = math.floor(v7 / 60) % 60

	if v8 > 0 then
		return string.format("%dH %02dM", v8, v9)
	end

	if v9 > 0 then
		return string.format("%dM %02dS", v9, v7 % 60)
	end

	return string.format("%dS", v7)
end

local function drawRow(data, k: number, data2)
	if not data2 then
		data.frame.Visible = false
		return
	end

	data.frame.Visible = true
	local v7 = math.max(1, tonumber(data2.goal) or 1)
	local v8 = math.clamp(tonumber(data2.n) or 0, 0, v7)
	local v9 = v7 <= v8
	local claimed = data2.claimed == true
	data.numberLabel.Text = tostring(k)
	local title = data.title
	title.Text = textOf(data2) -- inferred equivalent call
	data.count.Text = string.format("%d/%d", v8, v7)
	data.reward.Text = tostring(data2.reward or 0)
	TweenService:Create(data.fill, tweenInfo, {
		Size = UDim2.fromScale(v8 / v7, 1)
	}):Play()
	local v10 = claimed and 0.55 or 0

	for _, instance in { data.title, data.count, data.reward } do
		TweenService:Create(instance, tweenInfo2, { TextTransparency = v10 }):Play()
	end

	TweenService:Create(data.coin, tweenInfo2, { ImageTransparency = v10 }):Play()

	local number = data.number
	local backgroundColor = if v9 and not claimed then color else color2
	TweenService:Create(number, tweenInfo2, {
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = claimed and 0.55 or 0
	}):Play()
	local numberLabel = data.numberLabel
	local textColor = if v9 and not claimed then color2 else color3
	numberLabel.TextColor3 = textColor

	data.claim.Visible = v9 and not claimed

	if v4 ~= k then
		data.claimLabel.Text = "CLAIM"
	end

	if data.pad then
		local visible = data.claim.Visible and usingGamepad()
		data.pad.Visible = visible

		if visible then
			data.claimLabel.Position = UDim2.fromScale(0.62, 0.5)
			data.claimLabel.Size = UDim2.fromScale(0.56, 0.52)
		elseif data.labelAt and data.labelSize then
			data.claimLabel.Position = data.labelAt
			data.claimLabel.Size = data.labelSize
		end
	end

	data.status.Visible = claimed
	data.status.Text = "CLAIMED"
end

local function draw()
	local v7 = (not v3 or type(v3.list) ~= "table") and {} or v3.list

	for k, v8 in v2 do
		drawRow(v8, k, v7[k])
	end
end

local function floatReward(p, reward: number)
	local paid = p.reward:Clone()
	paid.Name = "Paid"
	paid.Text = "+" .. tostring(reward)
	paid.TextColor3 = color2
	paid.TextTransparency = 0
	paid.ZIndex = p.reward.ZIndex + 2
	paid.Parent = p.frame
	local tween = TweenService:Create(paid, tweenInfo4, {
		Position = paid.Position - UDim2.fromScale(0, 0.9),
		TextTransparency = 1
	})

	tween.Completed:Connect(function()
		paid:Destroy()
	end)
	tween:Play()
end

local function pingClaims()
	for _, v7 in v2 do
		local ping = v7.ping

		if ping and v7.claim.Visible and v7.frame.Visible then
			local size = v7.claim.Size
			ping.Size = size
			ping.BackgroundTransparency = 0.35
			ping.Visible = true
			TweenService:Create(ping, tweenInfo3, {
				Size = UDim2.new(size.X.Scale * 1.25, 0, size.Y.Scale * 1.5, 0),
				BackgroundTransparency = 1
			}):Play()
		elseif ping then
			ping.Visible = false
		end
	end
end

local function onData()
	local attribute = LocalPlayer:GetAttribute(Quests.ATTR)

	if type(attribute) ~= "string" then
		return
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(attribute)
	end)

	if not success or type(result) ~= "table" then
		return
	end

	v3 = result

	for _, v7 in type(result.list) ~= "table" and {} or result.list do
		local v8 = tostring(result.day) .. ":" .. tostring(v7.id)
		local v9 = (tonumber(v7.n) or 0) >= (tonumber(v7.goal) or 1)

		if v9 and v5[v8] == false and v7.claimed ~= true then
			Alert.show(
				string.format("Quest complete: %s, claim %d coins at the quest board", textOf(v7), v7.reward or 0), -- inferred equivalent call
				4
			)
		end

		v5[v8] = v9
	end

	local paid = tonumber(result.paid) or 0

	if paid > 0 and day ~= result.day then
		day = result.day
		Alert.show(string.format("+%d coins for finished quests you didn't claim", paid), 4)
	end

	draw()
end

local function claim(p: number)
	local list = v3 and v3.list
	local v7

	if type(list) == "table" then
		v7 = list[p]
	else
		v7 = nil
	end

	local v8 = v2[p]

	if v4 or not v7 or not v8 or v7.claimed or (tonumber(v7.n) or 0) < (tonumber(v7.goal) or 1) then
		return
	end

	v4 = p
	v8.claimLabel.Text = "CLAIMING..."
	local success, result = pcall(function()
		return Net:Invoke(Quests.CLAIM, p, v7.id)
	end)

	v4 = nil

	if success and type(result) == "table" and result.ok then
		local v9 = sounds()

		if v9 then
			v9.play("Reward")
		end

		floatReward(v8, tonumber(result.reward) or 0)
	elseif success and type(result) == "table" and result.reason == "newDay" then
		Alert.show("New quests are up: yesterday's finished ones were paid")
	end

	draw()
end

local v7 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v7 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v7 = result
	end

	local benched

	if v7 then
		benched = v7.benched
	end

	return benched ~= nil and benched() == true
end

local function padClaim()
	local board = boardPart() -- inferred equivalent call
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if not (board and characterRoot and characterRoot:IsA("BasePart") and offPitch(character)) then
		return
	end

	if ((characterRoot.Position - board.Position) * Vector3.new(1, 0, 1)).Magnitude > 24 then
		return
	end

	local list = v3 and v3.list

	for k, v8 in type(list) ~= "table" and {} or list do
		if not v8.claimed and (tonumber(v8.n) or 0) >= (tonumber(v8.goal) or 1) then
			local v9 = sounds()

			if v9 then
				v9.play("Click")
			end

			task.spawn(claim, k)
			break
		end
	end
end

local function find(instance, childName: string) -- 14 equivalent calls inferred from this helper
	return instance:FindFirstChild(childName)
		or error("[Quests] the board has no " .. instance.Name .. "." .. childName)
end

local function bindRows(panel)
	local quests = panel:WaitForChild("Quests")

	for i = 1, 3 do
		local child = quests:WaitForChild("Quest" .. i)
		local number = find(child, "Number") -- inferred equivalent call
		local claim2 = find(child, "Claim") -- inferred equivalent call
		local fill = find(claim2, "Fill") -- inferred equivalent call
		local v8 = {
			frame = child,
			number = number,
			numberLabel = find(number, "Label"), -- inferred equivalent call
			title = find(child, "Title"), -- inferred equivalent call
			fill = 0,
			count = 0,
			coin = 0,
			reward = 0,
			claim = 0,
			claimLabel = 0,
			pad = 0,
			ping = 0,
			status = 0
		}
		local bar = find(child, "Bar") -- inferred equivalent call
		v8.fill = find(bar, "Fill") -- inferred equivalent call
		v8.count = find(child, "Count") -- inferred equivalent call
		v8.coin = find(child, "Coin") -- inferred equivalent call
		v8.reward = find(child, "Reward") -- inferred equivalent call
		v8.claim = claim2
		v8.claimLabel = find(fill, "Label") -- inferred equivalent call
		v8.pad = fill:FindFirstChild("Pad")
		v8.ping = child:FindFirstChild("Ping")
		v8.status = find(child, "Status") -- inferred equivalent call

		v8.labelAt = v8.claimLabel.Position
		v8.labelSize = v8.claimLabel.Size
		v2[i] = v8
		Button.bind(claim2, {
			onActivated = function()
				task.spawn(claim, i)
			end
		})

		local v9 = sounds()

		if not v9 then
			continue
		end

		claim2.Activated:Connect(function()
			v9.play("Click")
		end)
		claim2.MouseEnter:Connect(function()
			v9.play("Hover")
		end)
	end
end

return {
	OnStart = function()
		local lobby = workspace:WaitForChild("Lobby", 60)
		local questBoard = lobby and lobby:WaitForChild("QuestBoard", 60)
		local board = questBoard and questBoard:WaitForChild("Board", 60)
		local lobbyQuestBoard = board and board:WaitForChild("QuestBoard", 60)

		if not (board and board:IsA("BasePart") and lobbyQuestBoard and lobbyQuestBoard:IsA("SurfaceGui")) then
			warn("[Quests] no Workspace.Lobby.QuestBoard: the quest board is off")
			return
		end

		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		lobbyQuestBoard.Adornee = board
		lobbyQuestBoard.ResetOnSpawn = false
		lobbyQuestBoard.Name = "LobbyQuestBoard"
		lobbyQuestBoard.Parent = playerGui
		v = lobbyQuestBoard

		local panel = lobbyQuestBoard:WaitForChild("Panel")
		local header = find(panel, "Header") -- inferred equivalent call
		timer = find(header, "Timer") -- inferred equivalent call
		bindRows(panel)

		LocalPlayer:GetAttributeChangedSignal(Quests.ATTR):Connect(onData)
		LocalPlayer:GetAttributeChangedSignal("PaidRandomItemsRestricted"):Connect(draw)

		local v8 = usingGamepad()
		UserInputService.LastInputTypeChanged:Connect(function()
			local v9 = usingGamepad()

			if v9 ~= v8 then
				v8 = v9
				draw()
			end
		end)
		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not gameProcessed and input.KeyCode == Enum.KeyCode.ButtonA then
				padClaim()
			end
		end)
		onData()
		draw()

		local v9 = 0
		RunService.Heartbeat:Connect(function()
			local now = os.clock()

			if now - v9 < 0.5 then
				return
			end

			v9 = now
			local v10 = timer

			if v10 then
				local reset = v3 and tonumber(v3.reset)
				v10.Text = not reset and "NEW QUESTS EVERY DAY"
					or "NEW QUESTS IN " .. countdown(reset - workspace:GetServerTimeNow())
			end

			if now - v6 >= 1.6 then
				v6 = now
				pingClaims()
			end
		end)
	end
}