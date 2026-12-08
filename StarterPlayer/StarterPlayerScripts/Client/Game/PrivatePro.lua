local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local PrivatePro = require((Game:WaitForChild("PrivatePro")))
local ProMode = require((Game:WaitForChild("ProMode")))
local ServerList = require((Game:WaitForChild("ServerList")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))
local Window = require((ui:WaitForChild("Window")))

local LocalPlayer = Players.LocalPlayer

local PrivatePro2 = {
	KICKED_KEY = "privateKicked",
	LOCKED_KEY = "privateLocked",
	WELCOME = "%s'S PRIVATE SERVER",
	WELCOME_FOR = 4,
	ALERT_WAIT = 15,
	PROMPT_WAIT = 120,
	BUILD_WAIT = 300,
	["OWNED_COLOR"] = Color3.fromRGB(43, 255, 172),
	OWNED_ICON = "rbxassetid://71828174823310",
	CODE_GUI = "PrivateServerId",
	BAD_COLOR = Color3.fromHex("B3261E"),
	GIFT_STYLE = "Violet",
	GIFT_SHINE = { spark = 0.5, gloss = 0.6 },
	GIFT_ICON = "rbxassetid://132743056452450",
	GIFT_ICON_SIZE = 0.6
}

local isStudio = RunService:IsStudio()

local v = nil
local v2 = nil
local lastTime = 0
local function fn() end

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function proJoin()
	local pro = script.Parent:FindFirstChild("Pro")
	local join = pro and pro:FindFirstChild("Join")

	if not (join and join:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, join)
	return if success and type(result) == "table" then result else nil
end

local function available() -- 4 equivalent calls inferred from this helper
	local v3 = PrivatePro.PASS_ID ~= 0 or isStudio

	if v3 then
		if ProMode.PLACE_ID == 0 then
			return false
		end

		return ProMode.OPEN ~= false
	end

	return v3
end

local function askOwned()
	local success, result = pcall(function()
		return Net:RemoteFunction(PrivatePro.OWNS):InvokeServer()
	end)

	if not success or type(result) ~= "boolean" then
		return v2 == true
	end

	v2 = result

	if result then
		fn()
	end

	return result
end

local function go(flag: boolean) -- 2 equivalent calls inferred from this helper
	local v3 = proJoin()

	if v3 and type(v3.enterPrivate) == "function" then
		task.spawn(v3.enterPrivate, flag)
	end
end

local function promptPurchase()
	if PrivatePro.PASS_ID == 0 then
		Alert.show(isStudio and "Studio: the pass isn't made yet, so there's no purchase prompt." or PrivatePro.SOON, 4)
		return
	end

	if lastTime ~= 0 and os.clock() - lastTime < PrivatePro2.PROMPT_WAIT then
		return
	end

	lastTime = os.clock()
	local success, result = pcall(function()
		MarketplaceService:PromptGamePassPurchase(LocalPlayer, PrivatePro.PASS_ID)
	end)

	if not success then
		lastTime = 0
		warn("[PrivatePro] purchase prompt: " .. tostring(result))
	end
end

local function pressed()
	if not available() then -- inferred equivalent call
		return
	end

	local v3 = proJoin()

	if v3 and type(v3.busy) == "function" and v3.busy() then
		return
	end

	local playMenu = script.Parent:FindFirstChild("PlayMenu")
	local result

	if playMenu and playMenu:IsA("ModuleScript") then
		local success
		success, result = pcall(require, playMenu)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	if result and type(result.close) == "function" then
		result.close()
	end

	if v2 ~= true then
		local success, result2 = pcall(function()
			return Net:RemoteFunction(PrivatePro.OWNS):InvokeServer()
		end)

		if success and type(result2) == "boolean" then
			v2 = result2

			if result2 then
				fn()
			end
		else
			result2 = v2 == true
		end

		if not result2 then
			promptPurchase()

			return
		end
	end

	go(false) -- inferred equivalent call
end

local function findDeep(instance, childName: string, BUILD_WAIT: number)
	local lastTime2 = os.clock()
	local deep = instance:FindFirstChild(childName, true)

	while not deep and os.clock() - lastTime2 < BUILD_WAIT do
		task.wait(0.5)
		deep = instance:FindFirstChild(childName, true)
	end

	return deep
end

local function startButtons(gameUI)
	local BUILD_WAIT = PrivatePro2.BUILD_WAIT
	local playMenu = gameUI:WaitForChild("PlayMenu", BUILD_WAIT)
	local guiObject = playMenu and findDeep(playMenu, "ProServers", BUILD_WAIT)
	local fill = guiObject and guiObject:WaitForChild("Fill", BUILD_WAIT)
	local private = fill and fill:WaitForChild("Private", BUILD_WAIT)
	local serverBrowser = gameUI:WaitForChild("ServerBrowser", BUILD_WAIT)
	local v3 = serverBrowser and findDeep(serverBrowser, "Header", BUILD_WAIT)
	local private2 = v3 and v3:WaitForChild("Private", BUILD_WAIT)
	local visible = available() -- inferred equivalent call
	local v4 = {}

	if private and private:IsA("GuiButton") then
		private.Visible = visible

		if visible then
			v4[private] = Button.bind(private, { onActivated = pressed })

			local servers = fill and fill:FindFirstChild("Servers")

			if servers and servers:IsA("GuiObject") and guiObject and guiObject:IsA("GuiObject") then
				servers.NextSelectionLeft = private
				private.NextSelectionRight = servers
				private.NextSelectionUp = servers
				private.NextSelectionDown = guiObject
			end
		end
	else
		warn("[PrivatePro] no PRIVATE SERVER button on the Pro Servers tile (code/private-pro/install/BuildPrivateButtons.luau)")
	end

	if private2 and private2:IsA("GuiButton") and serverBrowser then
		local function showHeader() -- 1 equivalent call inferred from this helper
			private2.Visible = visible and serverBrowser:GetAttribute("Kind") == ServerList.PRO
		end
		serverBrowser:GetAttributeChangedSignal("Kind"):Connect(showHeader)
		showHeader() -- inferred equivalent call

		if visible then
			v4[private2] = Button.bind(private2, { onActivated = pressed })
		end
	end

	local flag = false
	fn = function()
		if flag then
			return
		end

		flag = true
		local tweenInfo = TweenInfo.new(0)
		local function paint(instance) -- 2 equivalent calls inferred from this helper
			TweenService:Create(instance, tweenInfo, { BackgroundColor3 = PrivatePro2.OWNED_COLOR }):Play()
			instance.BackgroundColor3 = PrivatePro2.OWNED_COLOR
		end

		for k, v5 in v4 do
			v5()
			paint(k) -- inferred equivalent call
			local fill2 = k:FindFirstChild("Fill")

			if fill2 and fill2:IsA("GuiObject") then
				paint(fill2) -- inferred equivalent call
				local uiGradient = fill2:FindFirstChildOfClass("UIGradient")

				if uiGradient then
					uiGradient.Enabled = false
				end
			end

			local icon = k:FindFirstChild("Icon", true)

			if icon and icon:IsA("ImageLabel") then
				icon.Image = PrivatePro2.OWNED_ICON
			end

			v4[k] = Button.bind(k, { onActivated = pressed })
		end
	end

	if v2 == true then
		fn()
	end
end

local function alertCard(ALERT_WAIT: number)
	local lastTime2 = os.clock()
	local function left() -- 3 equivalent calls inferred from this helper
		return (math.max(0.05, ALERT_WAIT - (os.clock() - lastTime2)))
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui", left()) -- inferred equivalent call
	local gameUI = playerGui and playerGui:WaitForChild("GameUI", left()) -- inferred equivalent call
	local alert = gameUI and gameUI:WaitForChild("Alert", left()) -- inferred equivalent call

	if not (alert and alert:IsA("Frame")) then
		return false
	end

	local function label() -- 2 equivalent calls inferred from this helper
		local label2 = alert:FindFirstChild("Label", true)
		return label2 ~= nil and label2:IsA("TextLabel")
	end

	while not (label() or not (os.clock() - lastTime2 < ALERT_WAIT)) do -- inferred equivalent call
		task.wait(0.1)
	end

	return label() -- inferred equivalent call
end

local function arrival()
	local success, result = pcall(function()
		return TeleportService:GetLocalPlayerTeleportData()
	end)

	if success and type(result) == "table" and result[PrivatePro2.KICKED_KEY] == true then
		task.delay(3, function()
			Alert.show(PrivatePro.KICKED, 5)
		end)
	end

	if success and type(result) == "table" and result[PrivatePro2.LOCKED_KEY] == true then
		task.delay(3, function()
			Alert.show(PrivatePro.LOCKED, 5)
		end)
	end

	if not PrivatePro.isPrivate() then
		return
	end

	local lastTime2 = os.clock()

	while not PrivatePro.owner() and os.clock() - lastTime2 < 30 do
		task.wait(0.5)
	end

	local attribute = workspace:GetAttribute(PrivatePro.OWNER_NAME_ATTR)

	if type(attribute) == "string" and attribute ~= "" then
		task.wait(2)

		alertCard(PrivatePro2.ALERT_WAIT)
		Alert.show(string.format(PrivatePro2.WELCOME, string.upper(attribute)), PrivatePro2.WELCOME_FOR)
	end
end

local function servers()
	local playMenu = script.Parent:FindFirstChild("PlayMenu")
	local servers2 = playMenu and playMenu:FindFirstChild("Servers")

	if not (servers2 and servers2:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, servers2)

	if success and type(result) == "table" and type(result.search) == "function" then
		return result
	end

	return nil
end

local function usingGamepad(): boolean
	local success, result = pcall(function()
		return UserInputService.PreferredInput
	end)

	if success and typeof(result) == "EnumItem" then
		return result.Name == "Gamepad"
	end

	return string.find(UserInputService:GetLastInputType().Name, "Gamepad", 1, true) ~= nil
end

local function startCode()
	local screenGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild(PrivatePro2.CODE_GUI, PrivatePro2.BUILD_WAIT)

	if screenGui and screenGui:IsA("ScreenGui") then
		local chip = screenGui:FindFirstChild("Chip")
		local code = chip and chip:FindFirstChild("Code")
		local function update() -- 1 equivalent call inferred from this helper
			local text

			if PrivatePro.isPrivate() then
				text = PrivatePro.code()
			end

			if text and code and code:IsA("TextLabel") then
				code.Text = text
			end

			screenGui.Enabled = text ~= nil
		end
		workspace:GetAttributeChangedSignal(PrivatePro.CODE_ATTR):Connect(update)
		workspace:GetAttributeChangedSignal(PrivatePro.SERVER_ATTR):Connect(update)
		update() -- inferred equivalent call
	elseif PrivatePro.isPrivate() then
		warn("[PrivatePro] no " .. PrivatePro2.CODE_GUI .. " ScreenGui: the ID can't show (code/private-pro-id/install/BuildIdUI.luau)")
	end
end

local function startIdEntry(instance)
	local serverBrowser = instance:WaitForChild("ServerBrowser", PrivatePro2.BUILD_WAIT)
	local content = serverBrowser and serverBrowser:FindFirstChild("Content")
	local header = content and content:FindFirstChild("Header")
	local findId = header and header:FindFirstChild("FindId")
	local privateIdEntry = instance:FindFirstChild("PrivateIdEntry")

	if not (serverBrowser and serverBrowser:IsA("GuiObject") and findId and findId:IsA("GuiButton") and privateIdEntry and privateIdEntry:IsA("GuiObject")) then
		warn("[PrivatePro] no ENTER PRIVATE SERVER ID in the server browser (code/private-pro-id/install/BuildIdUI.luau)")
		return
	end

	local privateIdShade = instance:FindFirstChild("PrivateIdShade")
	local fill = privateIdEntry:FindFirstChild("Fill")
	local text = fill and fill:FindFirstChild("Text")
	local input = privateIdEntry:FindFirstChild("Input", true)
	local find = fill and fill:FindFirstChild("Find")
	local closeButton = privateIdEntry:FindFirstChild("CloseButton", true)
	local label = findId:FindFirstChild("Label")
	local v3

	if text and text:IsA("TextLabel") then
		v3 = text.Text
	else
		v3 = PrivatePro.ENTER_LINE
	end

	local textColor

	if text and text:IsA("TextLabel") then
		textColor = text.TextColor3
	else
		textColor = Color3.fromHex("171512")
	end

	local v4 = Window.new(privateIdEntry)

	if privateIdShade and privateIdShade:IsA("GuiObject") then
		privateIdShade.Visible = false
	end

	local v5 = nil
	local function say(ENTER_SHORT: string, flag: boolean)
		if text and text:IsA("TextLabel") then
			if flag and text.TextColor3 == textColor then
				local warningSize = v5 or Instance.new("UITextSizeConstraint")
				warningSize.Name = "WarningSize"
				local y = text.TextBounds.Y

				if text.AbsoluteSize.Y * 0.75 < y then
					y /= 2
				end

				warningSize.MaxTextSize = math.max(1, (math.floor(y)))
				warningSize.Parent = text
				v5 = warningSize
			elseif not flag and v5 then
				v5.Parent = nil
			end

			text.Text = ENTER_SHORT
			local textColor2

			if flag then
				textColor2 = PrivatePro2.BAD_COLOR
			else
				textColor2 = textColor
			end

			text.TextColor3 = textColor2
		end
	end
	local function shut()
		if privateIdShade and privateIdShade:IsA("GuiObject") then
			privateIdShade.Visible = false
		end

		if input and input:IsA("TextBox") then
			input:ReleaseFocus()
		end

		v4:close()
		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(privateIdEntry) then
			local selectedObject2

			if findId.Visible then
				selectedObject2 = findId
			end

			GuiService.SelectedObject = selectedObject2
		end
	end
	local function open()
		local text2 = v3

		if text and text:IsA("TextLabel") then
			if v5 then
				v5.Parent = nil
			end

			text.Text = text2
			text.TextColor3 = textColor
		end

		if input and input:IsA("TextBox") then
			input.Text = ""
		end

		if privateIdShade and privateIdShade:IsA("GuiObject") then
			privateIdShade.Visible = true
		end

		v4:open()

		if input and input:IsA("TextBox") then
			if usingGamepad() then
				GuiService.SelectedObject = input
			else
				input:CaptureFocus()
			end
		end
	end
	local function submit()
		if not v4:isOpen() then
			return
		end

		local v6 = PrivatePro.cleanCode(not (input and input:IsA("TextBox")) and "" or input.Text)

		if not v6 then
			say(PrivatePro.ENTER_SHORT, true)
			return
		end

		local v7 = servers()
		shut()

		if v7 then
			v7.search(v6)
		end
	end

	if input and input:IsA("TextBox") then
		input.ClearTextOnFocus = false

		input:GetPropertyChangedSignal("Text"):Connect(function()
			local text2 = string.sub(string.upper((string.gsub(input.Text, "[^%a]", ""))), 1, PrivatePro.CODE_LENGTH)

			if text2 == input.Text then
				if text and text:IsA("TextLabel") and text.TextColor3 ~= textColor then
					local text3 = v3

					if text and text:IsA("TextLabel") then
						if v5 then
							v5.Parent = nil
						end

						text.Text = text3
						text.TextColor3 = textColor
					end
				end
			else
				input.Text = text2
				input.CursorPosition = #text2 + 1
			end
		end)
		input.FocusLost:Connect(function(flag: boolean)
			if flag then
				submit()
			end
		end)
	end

	if find and find:IsA("GuiButton") then
		Button.bind(find, { onActivated = submit })
	end

	if closeButton and closeButton:IsA("GuiButton") then
		closeButton.Activated:Connect(shut)
	end

	local function relabel() -- 1 equivalent call inferred from this helper
		if label and label:IsA("TextLabel") then
			local text2

			if type(serverBrowser:GetAttribute("Code")) == "string" then
				text2 = PrivatePro.SHOW_ALL
			else
				text2 = PrivatePro.ENTER_BUTTON
			end

			label.Text = text2
		end
	end
	local function showButton()
		findId.Visible = serverBrowser:GetAttribute("Kind") == ServerList.PRO
			and ProMode.PLACE_ID ~= 0
			and ProMode.OPEN ~= false
			and servers() ~= nil

		if v4:isOpen() and not (findId.Visible and serverBrowser.Visible) then
			shut()
		end
	end
	serverBrowser:GetAttributeChangedSignal("Kind"):Connect(showButton)
	serverBrowser:GetAttributeChangedSignal("Code"):Connect(relabel)
	serverBrowser:GetPropertyChangedSignal("Visible"):Connect(showButton)
	showButton()
	relabel() -- inferred equivalent call
	Button.bind(findId, {
		onActivated = function()
			local v6 = servers()

			if not v6 then
				return
			end

			if v6.searching() then
				v6.search(nil)
			elseif not v4:isOpen() then
				open()
			end
		end
	})
end

local function startGiftRow(instance)
	local shop = instance:WaitForChild("Shop", 30)
	local gift = shop and shop:WaitForChild("Gift", 30)
	local gifts = gift and gift:WaitForChild("Gifts", 10)
	local passes = gifts and gifts:WaitForChild("Passes", 10)
	local child = passes and passes:WaitForChild(PrivatePro.GIFT_KEY, 10)

	if not (shop and gift and passes and child) then
		return
	end

	local amount = child:FindFirstChild("Amount")

	if amount then
		amount.Text = PrivatePro.GIFT_TITLE
	end

	local bonus = child:FindFirstChild("Bonus")

	if bonus then
		bonus.Text = PrivatePro.GIFT_LINE
		bonus.Visible = true
	end

	local buy = child:FindFirstChild("Buy")
	local gifting = script.Parent:FindFirstChild("Gifting")
	local result

	if gifting and gifting:IsA("ModuleScript") then
		local success
		success, result = pcall(require, gifting)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	if buy and buy:IsA("GuiButton") and result and type(result.addButton) == "function" then
		result.addButton(buy, PrivatePro.GIFT_KEY)
	end

	local swatch = child:FindFirstChild("Swatch")
	local image = swatch and swatch:FindFirstChild("Image")

	if image and image:IsA("ImageLabel") then
		image.Image = PrivatePro2.GIFT_ICON
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Position = UDim2.fromScale(0.5, 0.5)
		image.Size = UDim2.fromScale(PrivatePro2.GIFT_ICON_SIZE, PrivatePro2.GIFT_ICON_SIZE)
		image.ScaleType = Enum.ScaleType.Fit
	end

	local lobbyMenu = script.Parent:FindFirstChild("LobbyMenu")
	local shopShine = lobbyMenu and lobbyMenu:FindFirstChild("ShopShine")

	if not (swatch and shopShine and shopShine:IsA("ModuleScript")) then
		return
	end

	local success, result2 = pcall(require, shopShine)

	if not success or type(result2) ~= "table" or type(result2.apply) ~= "function" then
		return
	end

	local success2, result3 = pcall(result2.apply, swatch, PrivatePro2.GIFT_STYLE, PrivatePro2.GIFT_SHINE)

	if not success2 or type(result3) ~= "table" or type(result3.step) ~= "function" then
		return
	end

	local step = result3.step
	step(0)

	local heartbeatConnection = nil
	local function watch()
		local visible = passes.Visible and gift.Visible and shop.Visible

		if visible and not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				step(os.clock())
			end)
		elseif not visible and heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end

	for _, v3 in { passes, gift, shop } do
		v3:GetPropertyChangedSignal("Visible"):Connect(watch)
	end

	watch()
end

function PrivatePro2.OnStart()
	v = Net:RemoteEvent(PrivatePro.REMOTE)
	v.OnClientEvent:Connect(function(p, _)
		if p == "owned" then
			v2 = true
			fn()
		elseif p == "buy" then
			v2 = false
			promptPurchase()
		end
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, p2: number, flag: boolean)
		if p ~= LocalPlayer or p2 ~= PrivatePro.PASS_ID then
			return
		end

		local v3 = lastTime ~= 0
		lastTime = 0

		if flag then
			v2 = true
			fn()

			if v3 and available() then -- inferred equivalent call
				go(true) -- inferred equivalent call
			end
		end
	end)
	task.spawn(function()
		local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI", PrivatePro2.BUILD_WAIT)

		if not gameUI then
			warn("[PrivatePro] no GameUI after " .. PrivatePro2.BUILD_WAIT .. " s: no PRIVATE SERVER buttons")

			return
		end

		task.spawn(startIdEntry, gameUI)
		task.spawn(startGiftRow, gameUI)
		startButtons(gameUI)
	end)
	task.spawn(startCode)
	task.spawn(arrival)

	if available() then -- inferred equivalent call
		task.spawn(askOwned)
	end
end

return PrivatePro2