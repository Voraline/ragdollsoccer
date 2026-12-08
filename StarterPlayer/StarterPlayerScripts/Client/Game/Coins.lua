local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Button = require((script.Parent:WaitForChild("UI"):WaitForChild("Button")))
local Shop = require((script.Parent:WaitForChild("Shop")))

local LocalPlayer = Players.LocalPlayer

local v = { 0.5, 1.6 }

local color = Color3.fromRGB(22, 150, 88)
local color2 = Color3.fromRGB(205, 52, 52)

local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local Coins = {}

local v2 = {}

local function fn() end

function Coins.format(p: number)
	return (tostring((math.max(0, (math.floor(p))))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

function Coins.hold(p: string, value: number?)
	v2[p] = os.clock() + (value or 1e999)
	fn()
end

function Coins.release(p: string)
	v2[p] = nil
	fn()
end

local function held(): boolean -- 1 equivalent call inferred from this helper
	local now = os.clock()

	for k, v3 in v2 do
		if now < v3 then
			return true
		end

		v2[k] = nil
	end

	return false
end

local v3 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v3 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v3 = result
	end

	local benched

	if v3 then
		benched = v3.benched
	end

	return benched ~= nil and benched() == true
end

local function inLobby() -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return (character == nil or offPitch(character)) and LocalPlayer:GetAttribute("QuietLobby") ~= true
end

function Coins.OnStart()
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local coins = gameUI:WaitForChild("Coins")
	local balance = coins:WaitForChild("Balance")
	local plus = coins:WaitForChild("Plus")
	local amount = balance:WaitForChild("Fill"):WaitForChild("Content"):WaitForChild("Amount")
	local controls = gameUI:FindFirstChild("Controls")
	local v4 = not controls and 0 or controls.Position.Y.Scale

	local function openShop()
		Shop.open("Coins")
	end
	Button.bind(balance, { onActivated = openShop })
	Button.bind(plus, { onActivated = openShop })

	local textColor3 = amount.TextColor3
	local countPop = Instance.new("UIScale")
	countPop.Name = "CountPop"
	countPop.Parent = amount
	local v5 = 0
	local v6 = nil
	local v7 = nil

	local function balanceNow() -- 3 equivalent calls inferred from this helper
		local coins2 = LocalPlayer:GetAttribute("Coins")

		if type(coins2) == "number" then
			return (math.max(0, (math.floor(coins2))))
		end

		return 0
	end

	local function draw(p: number) -- 3 equivalent calls inferred from this helper
		v5 = p
		amount.Text = Coins.format((math.round(p)))
	end

	local function onScreen()
		local guiObject = amount

		while guiObject and guiObject ~= gameUI do
			if guiObject:IsA("GuiObject") and not guiObject.Visible then
				return false
			end

			guiObject = guiObject.Parent
		end

		return gameUI.Enabled
	end

	local function stopCount() -- 1 equivalent call inferred from this helper
		v6 = nil
		countPop.Scale = 1

		if v7 then
			v7:Cancel()
			v7 = nil
		end

		amount.TextColor3 = textColor3
	end
	fn = function()
		local to = balanceNow() -- inferred equivalent call

		if LocalPlayer:GetAttribute("CoinsLoaded") then
			local v8 = v6

			if (not v8 or v8.to ~= to) and (v8 or math.round(v5) ~= to) and not held() and onScreen() then -- inferred equivalent call
				local from = v5
				local v9 = math.log10((math.max(math.abs(to - from), 1))) / 3.6989700043360187
				local length = v[1] + (v[2] - v[1]) * math.clamp(v9, 0, 1)

				if v7 then
					v7:Cancel()
					v7 = nil
				end

				v6 = { from = from, to = to, at = os.clock(), length = length }
				local textColor = if from < to then color else color2
				amount.TextColor3 = textColor
			end
		else
			stopCount() -- inferred equivalent call
			draw(to) -- inferred equivalent call
		end
	end
	local function step()
		local v8 = v6

		if v8 then
			local v9 = os.clock() - v8.at
			local v10 = math.clamp(v9 / v8.length, 0, 1)
			draw(v8.from + (v8.to - v8.from) * (1 - (1 - v10) ^ 3)) -- inferred equivalent call
			countPop.Scale = math.sin(3.141592653589793 * math.clamp(v9 / 0.32, 0, 1)) * 0.1200000000000001 + 1

			if v10 >= 1 then
				v6 = nil
				countPop.Scale = 1
				v7 = TweenService:Create(amount, tweenInfo, { TextColor3 = textColor3 })
				v7:Play()
			end
		elseif math.round(v5) ~= balanceNow() then -- inferred equivalent call
			fn()
		end
	end
	LocalPlayer:GetAttributeChangedSignal("Coins"):Connect(fn)
	LocalPlayer:GetAttributeChangedSignal("CoinsLoaded"):Connect(fn)
	draw(balanceNow()) -- inferred equivalent call
	local v8 = inLobby() -- inferred equivalent call

	local function place()
		local visible = v8 or false
		balance.Visible = visible
		plus.Visible = visible and LocalPlayer:GetAttribute("PaidRandomItemsRestricted") == false

		if controls then
			local v9 = v4
			local y = gameUI.AbsoluteSize.Y

			if visible and y > 0 then
				v9 = (coins.AbsolutePosition.Y - coins.AbsoluteSize.Y * 0.2 - gameUI.AbsolutePosition.Y) / y
			end

			controls.Position = UDim2.new(controls.Position.X, UDim.new(v9, 0))
		end
	end
	local v9 = false
	local function queue() -- 2 equivalent calls inferred from this helper
		if not v9 then
			v9 = true

			task.defer(function()
				v9 = false
				place()
			end)
		end
	end

	RunService.Heartbeat:Connect(function()
		local v10 = inLobby() -- inferred equivalent call

		if v10 ~= v8 then
			v8 = v10
			queue() -- inferred equivalent call
		end

		step()
	end)
	gameUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(queue)
	coins:GetPropertyChangedSignal("AbsoluteSize"):Connect(queue)
	LocalPlayer:GetAttributeChangedSignal("PaidRandomItemsRestricted"):Connect(queue)

	if controls then
		controls:GetPropertyChangedSignal("Visible"):Connect(queue)
	end

	queue() -- inferred equivalent call
end

return Coins