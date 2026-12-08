local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Onboarding = require((Shared:WaitForChild("Game"):WaitForChild("Onboarding")))
local parent = script.Parent

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("171512")
local color3 = Color3.fromHex("FFF9EB")

local tweenInfo = TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local v = {
	"GoalPopup",
	"Alert",
	"MatchSummary",
	"MatchPack",
	"TeamSelect",
	"Settings",
	"Locker",
	"Shop",
	"PlayMenu",
	"ServerBrowser",
	"Clubs",
	"Ranked",
	"ClubIntro",
	"ReturnLobby",
	"FreeCoins",
	"GiftReceived",
	"Clips",
	"AfkNotice",
	"ClubRejoin",
	"PracticeInvite",
	"PlayerStats",
	"PlayerCard",
	"PrivateIdEntry",
	"EmoteWheel",
	"LayoutEditor",
	"EventSignup"
}

local v2 = false
local v3 = false
local v4 = 1e999
local v5 = {}
local v6 = {}
local v7 = false
local v8 = nil
local v9 = nil
local v10 = nil
local v11 = nil

local function optional(moduleScript, items)
	for _, childName in items do
		moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
	end

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return false
	end

	local success, result = pcall(require, moduleScript)
	return if success and result then result else false
end

local function gameUI() -- 2 equivalent calls inferred from this helper
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI2 = playerGui and playerGui:FindFirstChild("GameUI")
	return if gameUI2 and gameUI2:IsA("ScreenGui") then gameUI2 else nil
end

local function board()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local scoreboard = playerGui and playerGui:FindFirstChild("Scoreboard")
	local board2 = scoreboard and scoreboard:FindFirstChild("Board")

	if scoreboard and scoreboard:IsA("ScreenGui") and board2 and board2:IsA("Frame") then
		return board2
	end

	return nil
end

local function countDone() -- 2 equivalent calls inferred from this helper
	local count = 0

	for _ in v5 do
		count += 1
	end

	return count
end

local function nextGoal() -- 1 equivalent call inferred from this helper
	for k in Onboarding.GUIDE.GOALS do
		if not v5[k] then
			return k
		end
	end

	return nil
end

local function onTeam(): boolean -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and character.Parent ~= nil and character:GetAttribute("Team") ~= nil
end

local function pillOf(instance, name: string, p: number, p2: number, p3: number, color4: Color3)
	local clock = instance:FindFirstChild("Clock")

	if not (clock and clock:IsA("Frame")) then
		return nil
	end

	local clone = clock:Clone()
	clone.Name = name

	for _, luaSourceContainer in clone:GetDescendants() do
		if luaSourceContainer:IsA("LuaSourceContainer") then
			luaSourceContainer:Destroy()
		end
	end

	clone.AnchorPoint = Vector2.new(0.5, 0)
	clone.Position = UDim2.fromScale(0.5, p)
	clone.Size = UDim2.fromScale(p2, p3)
	clone.Visible = true
	local uiAspectRatioConstraint = instance:FindFirstChildOfClass("UIAspectRatioConstraint")
	local v12 = not uiAspectRatioConstraint and 7.2 or uiAspectRatioConstraint.AspectRatio
	local fill = clone:FindFirstChild("Fill")

	if fill and fill:IsA("GuiObject") then
		local scale = fill.Position.Y.Scale
		local v13 = scale * p3 / (p2 * v12)
		fill.Position = UDim2.fromScale(v13, scale)
		fill.Size = UDim2.fromScale(1 - 2 * v13, 1 - 2 * scale)
		fill.BackgroundColor3 = color4
	end

	return clone
end

local function popIn(parent2)
	local pop = parent2:FindFirstChild("Pop")

	if not (pop and pop:IsA("UIScale")) then
		pop = Instance.new("UIScale")
		pop.Name = "Pop"
		pop.Parent = parent2
	end

	pop.Scale = 0.6
	TweenService:Create(pop, tweenInfo2, { Scale = 1 }):Play()
end

local function makeChip(parent2)
	local parent3 = pillOf(parent2, "PackPromise", 1.79, 0.72, 0.56, color)

	if not parent3 then
		return nil
	end

	local label = parent3:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = Onboarding.PROMISE
		label.TextColor3 = color2
		label.TextScaled = true
		label.AutoLocalize = true
		label.Size = UDim2.fromScale(0.92, 0.66)
	end

	parent3.Parent = parent2
	popIn(parent3)
	return parent3
end

local function updateChip()
	local parent2 = board()
	local guiObject = parent2 and parent2:FindFirstChild("PackPromise")

	if v3 then
		if parent2 then
			guiObject = guiObject or makeChip(parent2)
		end

		if guiObject and guiObject:IsA("GuiObject") then
			local visible = onTeam() -- inferred equivalent call

			if guiObject.Visible ~= visible then
				guiObject.Visible = visible
			end
		end
	elseif guiObject then
		guiObject:Destroy()
	end
end

local function pill()
	local parent2 = board()

	if not parent2 then
		return nil
	end

	local frame = parent2:FindFirstChild("GuideGoal")

	if not (frame and frame:IsA("Frame")) then
		frame = pillOf(parent2, "GuideGoal", 1.79, 0.72, 0.5, color3)

		if not frame then
			return nil
		end

		local label = frame:FindFirstChild("Label")

		local step = Instance.new("Frame")
		step.Name = "Step"
		step.AnchorPoint = Vector2.new(0, 0.5)
		step.Position = UDim2.fromScale(0.035, 0.5)
		step.Size = UDim2.fromScale(0.14, 0.62)
		step.BackgroundColor3 = color2
		step.BorderSizePixel = 0
		step.ZIndex = 3
		local count = Instance.new("TextLabel")
		count.Name = "Count"
		count.BackgroundTransparency = 1
		count.AnchorPoint = Vector2.new(0.5, 0.5)
		count.Position = UDim2.fromScale(0.5, 0.5)
		count.Size = UDim2.fromScale(0.86, 0.8)
		count.AutoLocalize = false
		count.TextScaled = true
		count.TextColor3 = color
		count.Text = ""
		count.ZIndex = 4

		if label and label:IsA("TextLabel") then
			count.FontFace = label.FontFace
		end

		count.Parent = step
		step.Parent = frame

		if label and label:IsA("TextLabel") then
			label.AnchorPoint = Vector2.new(0, 0.5)
			label.Position = UDim2.fromScale(0.2, 0.5)
			label.Size = UDim2.fromScale(0.76, 0.6)
			label.TextXAlignment = Enum.TextXAlignment.Center
			label.TextColor3 = color2
			label.TextScaled = true
			label.AutoLocalize = true
		end

		frame.Visible = false
		frame.Parent = parent2
	end

	local packPromise = parent2:FindFirstChild("PackPromise")
	local v12 = packPromise ~= nil and packPromise:IsA("GuiObject") and packPromise.Visible and 2.47 or 1.79

	if frame.Position.Y.Scale ~= v12 then
		frame.Position = UDim2.fromScale(0.5, v12)
	end

	return frame
end

local function dropPill() -- 3 equivalent calls inferred from this helper
	local v12 = board()
	local guideGoal = v12 and v12:FindFirstChild("GuideGoal")

	if guideGoal then
		guideGoal:Destroy()
	end

	v8 = nil
end

local function hidePill() -- 1 equivalent call inferred from this helper
	local v12 = board()
	local guideGoal = v12 and v12:FindFirstChild("GuideGoal")

	if guideGoal and guideGoal:IsA("GuiObject") and guideGoal.Visible then
		guideGoal.Visible = false
	end

	v8 = nil
end

local function setPill(instance, p: string, text: string, p2: number?, color4: Color3)
	if v8 == p and instance.Visible then
		return
	end

	local fill = instance:FindFirstChild("Fill")

	if fill and fill:IsA("GuiObject") then
		fill.BackgroundColor3 = color4
	end

	local label = instance:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = text
	end

	local step = instance:FindFirstChild("Step")
	local count = step and step:FindFirstChild("Count")

	if count and count:IsA("TextLabel") then
		count.Text = not p2 and "+" or string.format("%d/%d", p2, #Onboarding.GUIDE.GOALS)
	end

	instance.Visible = true
	v8 = p
	popIn(instance)
end

local function showGoal(parent2, p: number, p2: number) -- 1 equivalent call inferred from this helper
	local v12 = Onboarding.GUIDE.GOALS[p]

	if v12 then
		setPill(parent2, string.format("%d %d", p, p2), v12.text, p2, color3)
	end
end

local function floatCoins(instance, parent2, coins: number)
	local absoluteSize = parent2.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local v12 = instance.AbsolutePosition - parent2.AbsolutePosition
	local absoluteSize2 = instance.AbsoluteSize
	local v13 = absoluteSize2.Y * 0.9
	local guideCoins = Instance.new("Frame")
	guideCoins.Name = "GuideCoins"
	guideCoins.BackgroundTransparency = 1
	guideCoins.AnchorPoint = Vector2.new(0, 0.5)
	guideCoins.Position = UDim2.fromScale(
		(v12.X + absoluteSize2.X + v13 * 0.2) / absoluteSize.X,
		(v12.Y + absoluteSize2.Y * 0.5) / absoluteSize.Y
	)
	guideCoins.Size = UDim2.fromScale(v13 * 3 / absoluteSize.X, v13 / absoluteSize.Y)
	guideCoins.ZIndex = 12
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0.04, 0)
	uiListLayout.Parent = guideCoins
	local coin = Instance.new("ImageLabel")
	coin.Name = "Coin"
	coin.BackgroundTransparency = 1
	coin.Image = "rbxassetid://73491417420718"
	coin.Size = UDim2.fromScale(1, 1)
	coin.SizeConstraint = Enum.SizeConstraint.RelativeYY
	coin.LayoutOrder = 1
	coin.ZIndex = 12
	coin.Parent = guideCoins
	local amount = Instance.new("TextLabel")
	amount.Name = "Amount"
	amount.BackgroundTransparency = 1
	amount.AutoLocalize = false
	amount.Text = "+" .. tostring(coins)
	amount.TextScaled = true
	amount.TextColor3 = color3
	amount.TextXAlignment = Enum.TextXAlignment.Left
	amount.Size = UDim2.fromScale(0.6, 1)
	amount.LayoutOrder = 2
	amount.ZIndex = 12
	local label = instance:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		amount.FontFace = label.FontFace
	end

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = math.max(1.5, v13 * 0.07)
	uiStroke.Parent = amount
	amount.Parent = guideCoins
	guideCoins.Parent = parent2
	local tween = TweenService:Create(guideCoins, tweenInfo, {
		Position = guideCoins.Position - UDim2.fromScale(0, 0.06)
	})
	TweenService:Create(coin, tweenInfo, { ImageTransparency = 1 }):Play()
	TweenService:Create(amount, tweenInfo, { TextTransparency = 1 }):Play()
	TweenService:Create(uiStroke, tweenInfo, { Transparency = 1 }):Play()
	tween.Completed:Connect(function()
		guideCoins:Destroy()
	end)
	tween:Play()
end

local function rewardSound()
	if v11 == nil then
		v11 = optional(parent, { "UISounds" })
	end

	if v11 and type(v11.play) == "function" then
		pcall(v11.play, "Reward")
	end
end

local function celebrate(p)
	v7 = true
	local success, result = pcall(function()
		local parent2 = pill()
		local parent3 = gameUI() -- inferred equivalent call

		if not (parent2 and parent3) then
			return
		end

		setPill(parent2, "NICE", "NICE!", v5[p.index], color)
		rewardSound()

		if p.coins > 0 then
			floatCoins(parent2, parent3, p.coins)
		end

		task.wait(1.6)
	end)

	if not success then
		warn("[FirstMatchGuide] " .. tostring(result))
	end

	v7 = false
end

local function covered(instance): boolean
	if
		LocalPlayer:GetAttribute("InTutorial") == true
		or LocalPlayer:GetAttribute("InBotMatch") == true
		or not onTeam() -- inferred equivalent call
	then
		return true
	end

	for _, childName in v do
		local guiObject = instance:FindFirstChild(childName)

		if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
			return true
		end
	end

	if v9 == nil then
		v9 = optional(parent, { "InstantReplay" })
	end

	if v9 and v9.playing then
		local success, result = pcall(v9.playing)

		if success and result == true then
			return true
		end
	end

	if v10 == nil then
		v10 = optional(parent, { "PackOpening" })
	end

	if v10 and v10.isOpen then
		local success, result = pcall(v10.isOpen)

		if success and result == true then
			return true
		end
	end

	return false
end

local function look()
	updateChip()
	local gameUI2 = gameUI() -- inferred equivalent call

	if not gameUI2 then
		return
	end

	if v2 or #v6 ~= 0 then
		if os.clock() < v4 then
			return
		end

		if covered(gameUI2) then
			hidePill() -- inferred equivalent call
		else
			local parent2 = pill()

			if not parent2 or v7 then
				return
			end

			local v12 = table.remove(v6, 1)

			if v12 then
				task.spawn(celebrate, v12)
				return
			end

			local k = nextGoal() -- inferred equivalent call

			if v2 and k then
				showGoal(parent2, k, countDone() + 1) -- inferred equivalent call
			else
				v2 = false
				dropPill() -- inferred equivalent call
			end
		end
	elseif not v7 then
		dropPill() -- inferred equivalent call
	end
end

local function onGuide(p, value, value2)
	if p == "Start" then
		v2 = value == true
		v3 = value2 == true
		table.clear(v5)
		table.clear(v6)
		v4 = os.clock() + Onboarding.GUIDE.DELAY
	elseif p == "Done" then
		local v12 = type(value) ~= "number" and 0 or math.floor(value)

		if not Onboarding.GUIDE.GOALS[v12] or v5[v12] then
			return
		end

		v5[v12] = countDone() + 1 -- inferred equivalent call
		table.insert(v6, {
			index = v12,
			coins = type(value2) ~= "number" and 0 or math.max(0, (math.floor(value2)))
		})
	elseif p == "Goals" then
		v2 = false
		table.clear(v6)
	elseif p == "Promise" then
		v3 = false
		pcall(updateChip)
	end
end

return {
	OnStart = function()
		local success, result = pcall(function()
			return Net:RemoteEvent(Onboarding.GUIDE.REMOTE)
		end)

		if not (success and result) then
			warn("[FirstMatchGuide] no remote " .. tostring(Onboarding.GUIDE.REMOTE))
			return
		end

		result.OnClientEvent:Connect(onGuide)
		local total = 0
		RunService.Heartbeat:Connect(function(dt: number)
			total += dt

			if total < 0.1 then
				return
			end

			total = 0

			if v2 or v3 or v8 or v7 or #v6 > 0 then
				local success2, result2 = pcall(look)

				if not success2 then
					warn("[FirstMatchGuide] " .. tostring(result2))
				end
			else
				local v12 = board()

				if v12 and v12:FindFirstChild("GuideGoal") then
					dropPill() -- inferred equivalent call
				end
			end
		end)
	end
}