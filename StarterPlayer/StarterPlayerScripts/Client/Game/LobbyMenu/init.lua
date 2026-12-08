local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")

local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Net = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net")))

local LocalPlayer = Players.LocalPlayer

local v = {
	{ slot = "Shop", module = "Shop" },
	{ slot = "Locker", module = "Locker" },
	{ slot = "Clubs", module = "Clubs" },
	{ slot = "Clips", module = "Clips" },
	{ slot = "Event", module = "EventSignup", optional = true }
}

local v2 = {
	"TeamSelect",
	"PlayMenu",
	"Settings",
	"LayoutEditor",
	"Shop",
	"Locker",
	"Clubs",
	"Ranked",
	"EmoteWheel",
	"MatchSummary",
	"FreeCoins",
	"GiftReceived",
	"ReturnLobby",
	"ClubIntro",
	"ClubCountdown",
	"Clips",
	"PlayerStats",
	"EventSignup"
}

local v3 = { "PackOpening" }

local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local v4 = {
	Shop = { icon = UDim2.new(0.245, 0, 0.76, 0), labelY = 0.415, padLeft = 0.03652, gap = 0.01739 },
	Locker = { icon = UDim2.new(0.2, 0, 0.6494, 0), padLeft = 0.06297, gap = 0.0482 },
	Clubs = { icon = UDim2.new(0.2, 0, 0.5604, 0), padLeft = 0.05827, gap = 0.04319 },
	Clips = { icon = UDim2.new(0.2, 0, 0.6066, 0), padLeft = 0.0679, gap = 0.05305 },
	Event = { icon = UDim2.new(0.2, 0, 0.5523, 0), padLeft = 0.06545, gap = 0.05098 }
}

local v5 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v5 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v5 = result
	end

	local benched

	if v5 then
		benched = v5.benched
	end

	return benched ~= nil and benched() == true
end

local function inLobby()
	local character = LocalPlayer.Character
	local v6

	if character == nil then
		return false
	end

	v6 = offPitch(character)

	if v6 then
		if LocalPlayer:GetAttribute("InTutorial") == true or workspace:GetAttribute("ClubMatch") == true then
			return false
		end

		return LocalPlayer:GetAttribute("QuietLobby") ~= true
	end

	return v6
end

local function chatOpen()
	local success, result = pcall(function()
		return StarterGui:GetCore("ChatActive")
	end)

	return success and result == true
end

local v6 = nil
local function chatSettled(): boolean
	local success, result = pcall(function()
		return StarterGui:GetCore("ChatActive")
	end)

	if not success or result ~= true then
		v6 = nil
		return false
	end

	local now = os.clock()
	local v7 = v6 or now
	v6 = v7
	return now - v7 >= 1
end

local function shownOnScreen(guiObject, topbarStandard): boolean
	while guiObject and guiObject ~= topbarStandard do
		if guiObject:IsA("GuiObject") and not guiObject.Visible then
			return false
		end

		guiObject = guiObject.Parent
	end

	return true
end

return {
	OnStart = function()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local gameUI = playerGui:WaitForChild("GameUI")
		local lobbyMenu = gameUI:WaitForChild("LobbyMenu", 30)

		if not lobbyMenu then
			warn("[LobbyMenu] no GameUI.LobbyMenu: the lobby menu buttons can't show")
			return
		end

		local fit = lobbyMenu:FindFirstChild("Fit")

		if not fit then
			fit = Instance.new("UIScale")
			fit.Name = "Fit"
			fit.Parent = lobbyMenu
		end

		local scale = lobbyMenu.Position.Y.Scale

		local v7 = nil

		local uiSounds = script.Parent:FindFirstChild("UISounds")

		if uiSounds and uiSounds:IsA("ModuleScript") then
			local success, result = pcall(require, uiSounds)

			if success and type(result) == "table" and type(result.play) == "function" then
				v7 = result
			end
		end

		local function play(p: string) -- 3 equivalent calls inferred from this helper
			if v7 then
				v7.play(p)
			end
		end

		local v8 = nil

		local Shared = ReplicatedStorage:FindFirstChild("Shared")
		local Game = Shared and Shared:FindFirstChild("Game")
		local shopButtonTest = Game and Game:FindFirstChild("ShopButtonTest")

		if shopButtonTest and shopButtonTest:IsA("ModuleScript") then
			local success, result = pcall(require, shopButtonTest)

			if success and type(result) == "table" then
				v8 = result
			end
		end

		local v9 = nil
		local v10 = {}
		local function report(p: string, p2: string?)
			if not (v8 and (v8.ON or v8.LOG_AFTER)) then
				return
			end

			if v9 then
				v9:FireServer(p, p2)
			elseif #v10 < 20 then
				table.insert(v10, { p, p2 })
			end
		end

		if v8 and (v8.ON or v8.LOG_AFTER) then
			task.spawn(function()
				local success, result = pcall(function()
					return Net:RemoteEvent(v8.REMOTE)
				end)

				if not (success and result) then
					warn("[LobbyMenu] no " .. tostring(v8.REMOTE) .. " remote (Server.Game.ShopButtonTest): the SHOP test isn't told")
					return
				end

				v9 = result

				for _, v11 in v10 do
					result:FireServer(v11[1], v11[2])
				end

				table.clear(v10)
			end)
		end

		local function shine(button)
			local shopShine = script:FindFirstChild("ShopShine")
			local success, result = pcall(require, shopShine)

			if not success or type(result) ~= "table" then
				warn("[LobbyMenu] no LobbyMenu.ShopShine: SHOP stays plain")
				return
			end

			local function styleNow() -- 2 equivalent calls inferred from this helper
				if v8 then
					return (v8.styleFor(LocalPlayer))
				end

				return nil
			end

			local v11 = result.start(button, styleNow()) -- inferred equivalent call

			if v8 and RunService:IsStudio() then
				workspace:GetAttributeChangedSignal(v8.STUDIO_SWITCH):Connect(function()
					v11()
					v11 = result.start(button, styleNow()) -- inferred equivalent call
				end)
			end
		end

		local v11 = {}
		local v12 = 0

		local function open(module: string)
			local now = os.clock()

			if now - v12 < 0.4 then
				return
			end

			v12 = now
			local child = script.Parent:FindFirstChild(module)
			local success, result = pcall(require, child)

			if success and type(result) == "table" and type(result.open) == "function" then
				result.open()
			else
				warn("[LobbyMenu] Client.Game." .. module .. " has no open(): its button does nothing")
			end
		end

		local lastTime = -1e999

		for _, v13 in v do
			local guiObject = lobbyMenu:FindFirstChild(v13.slot)
			local button = guiObject and guiObject:FindFirstChild("Button")

			if guiObject and guiObject:IsA("GuiObject") and button and button:IsA("GuiButton") then
				local optional = v13.optional == true

				table.insert(v11, {
					button = button,
					slot = guiObject,
					module = v13.module,
					tween = nil,
					optional = optional,
					wanted = not optional
				})
				local v14 = v13.slot == "Shop"

				if v14 then
					shine(button)
				end

				Button.bind(button, {
					onActivated = function()
						play("Click") -- inferred equivalent call

						if v14 and os.clock() - v12 >= 0.4 then
							lastTime = os.clock()
							report("Pressed")
						end

						open(v13.module)
					end
				})

				button.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement then
						play("Hover") -- inferred equivalent call
					end
				end)
				button.SelectionGained:Connect(function()
					play("Hover") -- inferred equivalent call
				end)
			elseif not v13.optional then
				warn("[LobbyMenu] no GameUI." .. "LobbyMenu" .. "." .. v13.slot .. ".Button")
			end
		end

		if #v11 == 0 then
			return
		end

		local clubs = lobbyMenu:FindFirstChild("Clubs")
		local button = clubs and clubs:FindFirstChild("Button")
		local new = button and button:FindFirstChild("New")
		local pop

		if new and new:IsA("GuiObject") then
			new.Visible = false
			pop = new:FindFirstChild("Pop")

			if not (pop and pop:IsA("UIScale")) then
				pop = Instance.new("UIScale")
				pop.Name = "Pop"
				pop.Parent = new
			end
		else
			new = nil
			pop = nil
		end

		local v13 = false
		local v14 = 0
		local function tagDue() -- 1 equivalent call inferred from this helper
			local v15 = not v13

			if v15 then
				if LocalPlayer:GetAttribute("ClubsNew") == true then
					return LocalPlayer:GetAttribute("ClubId") == nil
				end

				return false
			end

			return v15
		end

		task.spawn(function()
			local clubs2 = gameUI:WaitForChild("Clubs", 30)

			if not (clubs2 and clubs2:IsA("GuiObject")) then
				return
			end

			local success, result = pcall(function()
				return Net:RemoteEvent("LobbyMenu")
			end)

			if not success then
				result = nil
			end

			if not result then
				warn("[LobbyMenu] no LobbyMenu remote (Server.Game.LobbyMenu): opening Clubs isn't kept")
			end

			clubs2:GetPropertyChangedSignal("Visible"):Connect(function()
				if clubs2.Visible and not v13 then
					v13 = true

					if result then
						result:FireServer("ClubsOpened")
					end
				end
			end)
		end)

		task.spawn(function()
			local shop = gameUI:WaitForChild("Shop", 30)

			if shop and shop:IsA("GuiObject") then
				local visible = shop.Visible
				shop:GetPropertyChangedSignal("Visible"):Connect(function()
					if shop.Visible and not visible then
						report("Opened", os.clock() - lastTime <= 2 and "Button" or nil)
					end

					visible = shop.Visible
				end)
			end
		end)

		local function outX(p) -- 2 equivalent calls inferred from this helper
			local x = p.slot.AbsoluteSize.X

			if x <= 0 then
				return -1.5
			end

			return -0.6 - (p.slot.AbsolutePosition.X - gameUI.AbsolutePosition.X) / x
		end

		local v15 = false
		local v16 = false

		local function move(state, flag: boolean, flag2: boolean?, p: number)
			local button2 = state.button

			if state.tween then
				state.tween:Cancel()
				state.tween = nil
			end

			local wanted = flag and state.wanted
			local v17

			if wanted then
				v17 = 0.5
			else
				v17 = outX(state) -- inferred equivalent call
			end

			local udim = UDim2.new(v17, 0, 0.5, 0)

			if wanted then
				button2.Visible = true
			end

			button2.Interactable = wanted

			if flag2 or not state.wanted then
				button2.Position = udim
				button2.Visible = wanted
			else
				local v18

				if wanted then
					v18 = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, p)
				else
					v18 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, p)
				end

				local tween = TweenService:Create(button2, v18, { Position = udim })
				state.tween = tween

				if not wanted then
					tween.Completed:Connect(function(p2)
						if p2 == Enum.PlaybackState.Completed and not v15 then
							button2.Visible = false
						end
					end)
				end

				tween:Play()
			end
		end
		local function slide(flag: boolean, flag2: boolean?)
			v15 = flag

			if flag and not v16 then
				v16 = true
				report("Shown")
			end

			if flag then
				v14 = os.clock() + (flag2 and 0 or (#v11 - 1) * 0.05 + 0.35)
			end

			for k, v17 in v11 do
				move(v17, flag, flag2, (k - 1) * 0.05 * (flag and 1 or 0.5))
			end

			if not flag then
				local selectedObject = GuiService.SelectedObject

				if selectedObject and selectedObject:IsDescendantOf(lobbyMenu) then
					GuiService.SelectedObject = nil
				end
			end
		end

		v15 = false

		for k, v17 in v11 do
			local _ = (k - 1) * 0.05 * 0.5
			local button2 = v17.button

			if v17.tween then
				v17.tween:Cancel()
				v17.tween = nil
			end

			local udim = UDim2.new(outX(v17), 0, 0.5, 0) -- inferred equivalent call

			button2.Interactable = false

			button2.Position = udim
			button2.Visible = false
		end

		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(lobbyMenu) then
			GuiService.SelectedObject = nil
		end

		local v17 = nil

		local mobileControls = script.Parent:FindFirstChild("MobileControls")

		if mobileControls and mobileControls:IsA("ModuleScript") then
			local success, result = pcall(require, mobileControls)

			if success and type(result) == "table" and type(result.stickTouch) == "function" then
				v17 = result
			end
		end

		local v18 = nil

		local function covered(): boolean
			for _, childName in v2 do
				local guiObject = gameUI:FindFirstChild(childName)

				if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
					return true
				end
			end

			for _, childName in v3 do
				local screenGui = playerGui:FindFirstChild(childName)

				if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
					return true
				end
			end

			return false
		end

		local function room()
			local y = gameUI.AbsolutePosition.Y
			local x = lobbyMenu.AbsolutePosition.X
			local v19 = x + lobbyMenu.AbsoluteSize.X
			local function across(p: number, p2: number): boolean
				return p < v19 and x < p + p2
			end

			local v20 = -y
			local y2 = gameUI.AbsoluteSize.Y

			local v21 = scale * gameUI.AbsoluteSize.Y
			local function block(p: number, p2: number) -- 2 equivalent calls inferred from this helper
				if (p + p2) / 2 < v21 then
					v20 = math.max(v20, p2)
				else
					y2 = math.min(y2, p)
				end
			end

			local topbarStandard = playerGui:FindFirstChild("TopbarStandard")
			local holders = topbarStandard and topbarStandard:FindFirstChild("Holders")
			local left = holders and holders:FindFirstChild("Left")

			if
				left
				and left:IsA("GuiObject")
				and holders:IsA("GuiObject")
				and topbarStandard.Enabled ~= false
				and shownOnScreen(holders, topbarStandard)
			then
				for _, guiObject in left:GetChildren() do
					if not (guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.Y > 0) then
						continue
					end

					local x2 = guiObject.AbsolutePosition.X
					local x3 = guiObject.AbsoluteSize.X
					local v22

					if x2 < v19 then
						v22 = x < x2 + x3
					else
						v22 = false
					end

					if not v22 then
						continue
					end

					local v23 = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y - y
					v20 = math.max(v20, v23)
				end
			end

			local success, result = pcall(function()
				return StarterGui:GetCore("ChatActive")
			end)
			local v22

			if success and result == true then
				local now = os.clock()
				local v23 = v6 or now
				v6 = v23
				v22 = now - v23 >= 1
			else
				v6 = nil
				v22 = false
			end

			if v22 then
				for _, className in { "ChatWindowConfiguration", "ChatInputBarConfiguration" } do
					local firstChildOfClass = TextChatService:FindFirstChildOfClass(className)

					if not (firstChildOfClass and firstChildOfClass.Enabled) then
						continue
					end

					local success2, result2, v23 = pcall(function()
						return firstChildOfClass.AbsolutePosition, firstChildOfClass.AbsoluteSize
					end)

					if not (success2 and typeof(result2) == "Vector2" and typeof(v23) == "Vector2" and v23.Y > 0) then
						continue
					end

					local x2 = result2.X
					local x3 = v23.X
					local v24

					if x2 < v19 then
						v24 = x < x2 + x3
					else
						v24 = false
					end

					if not v24 then
						continue
					end

					local v25 = result2.Y + v23.Y - y
					v20 = math.max(v20, v25)
				end
			end

			local controls = gameUI:FindFirstChild("Controls")

			if controls and controls:IsA("GuiObject") and controls.Visible then
				for _, guiObject in controls:GetChildren() do
					if not (guiObject:IsA("GuiObject") and guiObject.Visible) then
						continue
					end

					for _, guiObject2 in guiObject:GetChildren() do
						if not (guiObject2:IsA("GuiObject") and guiObject2.Visible and guiObject2.AbsoluteSize.Y > 0) then
							continue
						end

						local x2 = guiObject2.AbsolutePosition.X
						local x3 = guiObject2.AbsoluteSize.X
						local v23

						if x2 < v19 then
							v23 = x < x2 + x3
						else
							v23 = false
						end

						if not v23 then
							continue
						end

						local v24 = guiObject2.AbsolutePosition.Y - y
						y2 = math.min(y2, v24)
					end
				end
			end

			local mobile = gameUI:FindFirstChild("Mobile")
			local stick = mobile and mobile:FindFirstChild("Stick")

			if stick and stick:IsA("GuiObject") and stick.Visible and stick.AbsoluteSize.Y > 0 then
				if not (v17 and v17.stickTouch()) then
					v18 = {
						x = stick.AbsolutePosition.X,
						w = stick.AbsoluteSize.X,
						y0 = stick.AbsolutePosition.Y - y,
						y1 = stick.AbsolutePosition.Y + stick.AbsoluteSize.Y - y
					}
				end

				local v23 = v18

				if v23 then
					local x2 = v23.x
					local w = v23.w
					local v24

					if x2 < v19 then
						v24 = x < x2 + w
					else
						v24 = false
					end

					if v24 then
						block(v23.y0, v23.y1) -- inferred equivalent call
					end
				end
			else
				v18 = nil
			end

			local buttons = mobile and mobile:FindFirstChild("Buttons")

			if buttons and buttons:IsA("GuiObject") and buttons.Visible then
				for _, guiObject in buttons:GetChildren() do
					if not (guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.Y > 0) then
						continue
					end

					local x2 = guiObject.AbsolutePosition.X
					local x3 = guiObject.AbsoluteSize.X
					local v23

					if x2 < v19 then
						v23 = x < x2 + x3
					else
						v23 = false
					end

					if v23 then
						block( -- inferred equivalent call
							guiObject.AbsolutePosition.Y - y,
							guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y - y
						)
					end
				end
			end

			local coins = gameUI:FindFirstChild("Coins")

			if not (coins and coins:IsA("GuiObject") and coins.Visible) then
				return v20, y2
			end

			for _, guiObject in coins:GetChildren() do
				if not (guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.Y > 0) then
					continue
				end

				local x2 = guiObject.AbsolutePosition.X
				local x3 = guiObject.AbsoluteSize.X
				local v23

				if x2 < v19 then
					v23 = x < x2 + x3
				else
					v23 = false
				end

				if not v23 then
					continue
				end

				local v24 = guiObject.AbsolutePosition.Y - y
				y2 = math.min(y2, v24)
			end

			return v20, y2
		end

		local v19 = true
		local v20 = false
		local v21 = 1.5
		local v22 = 1.1875
		local function fn() end

		local function fn2(_: number, _: number): nil
			return nil
		end

		local v23 = nil
		local v24 = nil
		local function place(flag: boolean)
			local y = gameUI.AbsoluteSize.Y

			if y <= 0 then
				return
			end

			local v25 = lobbyMenu.AbsoluteSize.Y / math.max(fit.Scale, 0.01)
			local v26 = 0.02 * y
			local v27, v28 = room()
			local v29 = v27 + v26
			local v30 = v28 - v26
			local v31 = v30 - v29

			local v32 = fn2(1, 1)
			local v33

			if v32 then
				v33 = math.min(1, v31 / math.max(v32, 1))
			end

			if v20 and v32 and v33 then
				local v34 = (fn2(2, 1) or v32) - v32
				local v35 = (fn2(1, 2) or v32) - v32
				local v36 = (v32 + 0.5 * v34 + 0.1875 * v35) * v33 - v31
				local v37 = 1.5
				local v38 = 1.1875
				local v39

				if v36 > 0 then
					v39 = math.min(v36, v26)
					v36 -= v39
				else
					v39 = 0
				end

				if v36 > 0 and v34 > 0 then
					local v40 = math.min(v36, 0.5 * v34 * v33)
					v37 -= v40 / (v34 * v33)
					v36 -= v40
				end

				if v36 > 0 and v35 > 0 then
					v38 -= math.min(v36, 0.1875 * v35 * v33) / (v35 * v33)
				end

				if math.abs(v37 - v21) > 0.002 or math.abs(v38 - v22) > 0.002 then
					v21 = v37
					v22 = v38
					fn()
				end

				v25 = fn2(v21, v22) or v25
				v29 -= v39 / 2
				v30 += v39 / 2
				v31 = v30 - v29
			end

			local v34 = 1
			local v35 = scale * y
			local v36

			if v25 <= v31 + 0.5 then
				v36 = math.clamp(v35, v29 + v25 / 2, (math.max(v30 - v25 / 2, v29 + v25 / 2)))
			else
				v34 = v31 / math.max(v25, 1)
				v36 = (v29 + v30) / 2
			end

			if v20 and v33 and v33 < 1 then
				v34 = v33
			end

			v19 = (v33 or v34) >= 0.75

			if not v19 then
				return
			end

			local scale2 = math.min(v34, 1)

			if math.abs(fit.Scale - scale2) > 0.005 then
				fit.Scale = scale2
			end

			local v38 = v36 / y

			if v24 == nil or math.abs(v38 - v24) * y > 0.5 then
				v24 = v38
				local udim = UDim2.new(lobbyMenu.Position.X, UDim.new(v38, 0))

				if v23 then
					v23:Cancel()
					v23 = nil
				end

				if flag and v15 then
					v23 = TweenService:Create(lobbyMenu, tweenInfo, { Position = udim })
					v23:Play()
				else
					lobbyMenu.Position = udim
				end
			end
		end

		local v25 = {}
		local v26 = 0

		for _, entry in v11 do
			table.insert(v25, {
				entry = entry,
				y = entry.slot.Position.Y.Scale,
				h = entry.slot.Size.Y.Scale,
				gap = 0
			})
		end

		table.sort(v25, function(a, b): boolean
			return a.y < b.y
		end)

		for i = 2, #v25 do
			v25[i].gap = math.max(0, v25[i].y - (v25[i - 1].y + v25[i - 1].h))
		end

		local v27 = not (#v25 > 0) and 0 or math.max(0, 1 - (v25[#v25].y + v25[#v25].h))
		local scale2 = lobbyMenu.Size.Y.Scale
		local uiAspectRatioConstraint = lobbyMenu:FindFirstChildOfClass("UIAspectRatioConstraint")
		local aspectRatio

		if uiAspectRatioConstraint then
			aspectRatio = uiAspectRatioConstraint.AspectRatio
		else
			aspectRatio = nil
		end

		local function stack(p: number, p2: number)
			local v28 = not (#v25 > 0) and 0 or v25[1].y
			local v29 = true
			local result = {}

			for _, v30 in v25 do
				if not v30.entry.wanted then
					continue
				end

				if not v29 then
					v28 += v30.gap * p
				end

				local v31 = v30.h * (v30.entry.slot.Name ~= "Shop" and 1 or p2)
				result[v30] = { y = v28, h = v31 }
				v28 += v31
				v29 = false
			end

			return math.max(v28 + v27, 0.05), result
		end

		fn2 = function(p: number, p2: number)
			local v28 = lobbyMenu.AbsoluteSize.X / math.max(fit.Scale, 0.01)

			if aspectRatio and not (v28 <= 0) then
				return v28 * stack(p, p2) / aspectRatio
			end

			return nil
		end

		fn = function()
			local v28, v29 = stack(not v20 and 1 or v21, not v20 and 1 or v22)

			for _, v30 in v25 do
				local slot = v30.entry.slot
				slot.Visible = v30.entry.wanted
				local v31 = v29[v30]

				if not v31 then
					continue
				end

				slot.Position = UDim2.new(slot.Position.X, UDim.new(v31.y / v28, 0))
				slot.Size = UDim2.new(slot.Size.X, UDim.new(v31.h / v28, 0))
			end

			lobbyMenu.Size = UDim2.new(lobbyMenu.Size.X, UDim.new(scale2 * v28, 0))

			if uiAspectRatioConstraint and aspectRatio then
				uiAspectRatioConstraint.AspectRatio = aspectRatio / v28
			end

			v24 = nil
			v26 = 0
		end
		local v28 = {}
		local function wants(p)
			local result = v28[p.module]

			if result == nil then
				local child = script.Parent:FindFirstChild(p.module)
				local success
				success, result = pcall(require, child)

				if not success or type(result) ~= "table" or type(result.menuShown) ~= "function" then
					result = false
				end

				v28[p.module] = result
			end

			if not result then
				return false
			end

			local success, result2 = pcall(result.menuShown)
			return success and result2 == true
		end

		local function lookWanted()
			local v29 = {}

			for _, v30 in v11 do
				if not v30.optional then
					continue
				end

				local wanted = wants(v30)

				if wanted == v30.wanted then
					continue
				end

				v30.wanted = wanted
				table.insert(v29, v30)
			end

			if #v29 > 0 then
				fn()

				for _, v30 in v29 do
					move(v30, v15, false, 0)
				end
			end
		end

		local v29 = {}

		for _, v30 in v11 do
			local want = v4[v30.slot.Name]
			local fill = v30.button:FindFirstChild("Fill")
			local content = fill and fill:FindFirstChild("Content")
			local icon = content and content:FindFirstChild("Icon")
			local label = content and content:FindFirstChild("Label")
			local uiPadding = content and content:FindFirstChildOfClass("UIPadding")
			local uiListLayout = content and content:FindFirstChildOfClass("UIListLayout")

			if not (want and icon and icon:IsA("GuiObject") and label) then
				continue
			end

			if not (label:IsA("GuiObject") and uiPadding and uiListLayout) then
				continue
			end

			table.insert(v29, {
				icon = icon,
				label = label,
				pad = uiPadding,
				list = uiListLayout,
				want = want,
				was = {
					icon = icon.Size,
					label = label.Size,
					padLeft = uiPadding.PaddingLeft,
					gap = uiListLayout.Padding
				}
			})
		end

		local function dress()
			for _, v30 in v29 do
				if v20 then
					v30.icon.Size = v30.want.icon

					if v30.want.labelY then
						v30.label.Size = UDim2.new(v30.was.label.X, UDim.new(v30.want.labelY, 0))
					end

					v30.pad.PaddingLeft = UDim.new(v30.want.padLeft, 0)
					v30.list.Padding = UDim.new(v30.want.gap, 0)
				else
					v30.icon.Size = v30.was.icon
					v30.label.Size = v30.was.label
					v30.pad.PaddingLeft = v30.was.padLeft
					v30.list.Padding = v30.was.gap
				end
			end
		end

		local function updatedNow(): boolean -- 2 equivalent calls inferred from this helper
			return v8 ~= nil and type(v8.updatedMenu) == "function" and v8.updatedMenu(LocalPlayer) == true
		end

		v20 = updatedNow() -- inferred equivalent call

		if v8 then
			local function relook()
				local v30 = updatedNow() -- inferred equivalent call

				if v30 ~= v20 then
					v20 = v30
					fn()
					dress()
				end
			end

			for _, v30 in { v8.SIZE_ATTR, v8.SIZE_SHARE_ATTR, v8.SIZE_SWITCH } do
				if type(v30) == "string" then
					workspace:GetAttributeChangedSignal(v30):Connect(relook)
				end
			end
		end

		fn()
		dress()

		local lowPerf = script.Parent:FindFirstChild("LowPerf")
		local module

		if lowPerf and lowPerf:IsA("ModuleScript") then
			module = require(lowPerf)
		else
			module = nil
		end

		RunService.Heartbeat:Connect(function()
			local now = os.clock()

			if new and pop then
				local visible = tagDue() -- inferred equivalent call

				if visible ~= new.Visible then
					new.Visible = visible

					if visible then
						v14 = math.max(v14, now)
					end
				end

				if visible and v15 then
					local v30 = now - v14
					local scale3 = 0

					if module and module.on() then
						scale3 = 1
					elseif v30 >= 0.4 then
						local v31 = (v30 - 0.4) % 2.4
						scale3 = (not (v31 < 0.5) and 0 or math.sin(3.141592653589793 * v31 / 0.5) * 0.12) + 1
					elseif v30 > 0 then
						scale3 = TweenService:GetValue(v30 / 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end

					pop.Scale = scale3
				end
			end

			local v30 = inLobby()

			if v30 and v26 <= now then
				v26 = now + 0.1
				lookWanted()
				place(true)
			end

			local v31 = v30 and v19 and not covered()

			if v31 ~= v15 then
				if v31 then
					place(false)

					if not v19 then
						return
					end
				end

				slide(v31)
			end
		end)
		gameUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			v24 = nil
			v26 = 0
		end)
	end
}