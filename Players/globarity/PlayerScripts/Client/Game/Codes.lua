local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Codes = require((Shared:WaitForChild("Game"):WaitForChild("Codes")))
local ui = script.Parent:WaitForChild("UI")
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))
local Shop = require((script.Parent:WaitForChild("Shop")))

local LocalPlayer = Players.LocalPlayer

local v = { 0.03, -0.025, 0.017, -0.009, 0 }

local v2 = {
	empty = "Type a code first",
	unknown = "That code doesn't exist",
	expired = "That code has expired",
	used = "You've already redeemed that code",
	loading = "Loading your data...",
	slow = "Too many tries. Wait a minute and try again."
}

local function commas(coins: number) -- 2 equivalent calls inferred from this helper
	return (tostring((math.floor(coins))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function capped(text: string) -- 1 equivalent call inferred from this helper
	local v3 = utf8.offset(text, Codes.MAX_LENGTH + 1)

	if v3 then
		return (string.sub(text, 1, v3 - 1))
	end

	return text
end

local function shine(fill)
	local shine2 = fill:FindFirstChild("Shine")

	if shine2 then
		shine2:Destroy()
	end

	local shine3 = Instance.new("Frame")
	shine3.Name = "Shine"
	shine3.Size = UDim2.fromScale(1, 1)
	shine3.BackgroundColor3 = Color3.new(1, 1, 1)
	shine3.BorderSizePixel = 0
	shine3.ZIndex = fill.ZIndex + 2

	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 20
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(0.7, 1),
		NumberSequenceKeypoint.new(1, 1)
	})

	uiGradient.Offset = Vector2.new(-1, 0)
	uiGradient.Parent = shine3
	shine3.Parent = fill
	local tween = TweenService:Create(
		uiGradient,
		TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ Offset = Vector2.new(1, 0) }
	)
	tween.Completed:Once(function()
		shine3:Destroy()
	end)
	tween:Play()
end

local function redeemedLine(result)
	local coins = tonumber(result.coins) or 0
	local v3 = {}

	for _, v4 in type(result.items) ~= "table" and {} or result.items do
		if type(v4) ~= "table" then
			continue
		end

		if v4.duplicate then
			coins += tonumber(v4.refund) or 0
		else
			local success, result2 = pcall(Shop.label, v4)

			if not success or type(result2) ~= "string" then
				result2 = tostring(v4.name)
			end

			table.insert(v3, result2)
		end
	end

	local joined = table.concat(v3, ", ")

	if #v3 == 0 then
		return string.format("Code redeemed! +%s coins", commas(coins)) -- inferred equivalent call
	end

	if coins <= 0 then
		return string.format("Code redeemed! You got %s", joined)
	end

	return string.format("Code redeemed! +%s coins and %s", commas(coins), joined) -- inferred equivalent call
end

local function setupPage(child)
	local box = child:FindFirstChild("Box", true)
	local redeem = child:FindFirstChild("Redeem", true)

	if not (box and box:IsA("TextBox") and redeem and redeem:IsA("GuiButton")) then
		warn("[Codes] GameUI.Shop.Codes has no Box or Redeem button: codes can't be redeemed")
		return
	end

	local guiObject = box.Parent

	if guiObject then
		if not guiObject:IsA("GuiObject") then
			guiObject = box
		end
	else
		guiObject = box
	end

	local position = guiObject.Position
	local fill = redeem:FindFirstChild("Fill") or redeem
	local label = redeem:FindFirstChild("Label", true)
	local text = not label and "" or label.Text

	box:GetPropertyChangedSignal("Text"):Connect(function()
		local text2 = capped(string.upper(box.Text)) -- inferred equivalent call

		if text2 ~= box.Text then
			local cursorPosition = box.CursorPosition
			box.Text = text2

			if cursorPosition > 0 then
				box.CursorPosition = math.min(cursorPosition, #text2 + 1)
			end
		end
	end)

	local count = 0
	local function shake()
		count += 1
		local v3 = count
		local scale = guiObject.Size.X.Scale

		for _, v4 in v do
			local udim = UDim2.new(
				position.X.Scale + v4 * scale,
				position.X.Offset,
				position.Y.Scale,
				position.Y.Offset
			)
			local tween = TweenService:Create(
				guiObject,
				TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ Position = udim }
			)
			tween:Play()
			tween.Completed:Wait()

			if v3 ~= count then
				return
			end
		end

		guiObject.Position = position
	end

	local flag = false
	local function redeem2()
		if flag then
			return
		end

		local normalized = Codes.normalize(box.Text)

		if normalized == "" then
			Alert.show("Type a code first")
			task.spawn(shake)
		else
			flag = true

			if label then
				label.Text = "..."
			end

			local success, result = pcall(function()
				return Net:Invoke(Codes.REDEEM, normalized)
			end)

			flag = false

			if label then
				label.Text = text
			end

			if success and type(result) == "table" and result.ok then
				box.Text = ""
				shine(fill)
				Alert.show(redeemedLine(result), 4)
			else
				local reason

				if success and type(result) == "table" then
					reason = result.reason
				end

				if reason == "busy" then
					return
				end

				if reason == "used" then
					box.Text = ""
				end

				Alert.show(v2[reason] or "Couldn't redeem that code. Try again in a moment.")
				task.spawn(shake)
			end
		end
	end

	Button.bind(redeem, {
		onActivated = function()
			task.spawn(redeem2)
		end
	})

	box.FocusLost:Connect(function(flag2: boolean)
		if flag2 then
			task.spawn(redeem2)
		end
	end)

	Shop.addPage(Codes.PAGE, child)
end

return {
	OnStart = function()
		local shop = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild("Shop", 30)
		local child = shop and shop:WaitForChild(Codes.PAGE, 30)

		if child then
			setupPage(child)
		else
			warn("[Codes] no GameUI.Shop.Codes: codes can't be redeemed from this screen")
		end
	end
}