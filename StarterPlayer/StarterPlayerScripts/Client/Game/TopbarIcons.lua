local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Client = script:FindFirstAncestor("Client")

local v = {
	Settings = "rbxassetid://83856488546719",
	Emotes = "rbxassetid://120987612548239",
	Shop = "rbxassetid://122459979949296",
	Music = "rbxassetid://135951358911902",
	Stats = "rbxassetid://74806289675200"
}

local v2 = { "KeeperScore", "DefendScore" }

local function chatOpen()
	local success, result = pcall(function()
		return StarterGui:GetCore("ChatActive")
	end)

	return success and result == true
end

return {
	OnStart = function()
		local topbarPlus = Client:FindFirstChild("TopbarPlus")

		if not (topbarPlus and topbarPlus:IsA("ModuleScript")) then
			return
		end

		local success, result = pcall(require, topbarPlus)

		if not success then
			warn("[TopbarIcons] TopbarPlus failed to load: " .. tostring(result))
			return
		end

		local icons = {}
		local v3 = {}

		local function look()
			for k, v4 in v do
				local icon = result.getIcon(k)

				if not icon or icon == icons[k] or icon.isDestroyed then
					continue
				end

				icons[k] = icon

				if v3[k] == nil then
					local label = icon:getInstance("IconLabel")
					local v5

					if label and label:IsA("TextLabel") and label.Text ~= "" then
						v5 = label.Text
					else
						v5 = k
					end

					v3[k] = v5
				end

				icon:setImage(v4)
				icon:setLabel("")
				icon:setCaption(v3[k])
			end
		end

		task.spawn(function()
			while true do
				look()
				task.wait(0.5)
			end
		end)

		local container = result.container
		local topbarStandard = container and container.TopbarStandard
		local holders = topbarStandard and topbarStandard:FindFirstChild("Holders")
		local left = holders and holders:FindFirstChild("Left")

		if not (topbarStandard and holders and holders:IsA("GuiObject") and left and left:IsA("GuiObject")) then
			return
		end

		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

		local topbarRowProbe = Instance.new("ScreenGui")
		topbarRowProbe.Name = "TopbarRowProbe"
		topbarRowProbe.IgnoreGuiInset = true
		topbarRowProbe.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		topbarRowProbe.ResetOnSpawn = false
		topbarRowProbe.Enabled = true
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromOffset(0, 0)
		frame.Parent = topbarRowProbe
		topbarRowProbe.Parent = playerGui

		local function firstButton()
			for _, guiObject in left:GetChildren() do
				if guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.Y > 0 then
					return guiObject
				end
			end

			return nil
		end

		local function buttonHeight() -- 1 equivalent call inferred from this helper
			local v4 = firstButton()
			return if v4 then v4.AbsoluteSize.Y else 44
		end

		local function boardBox()
			local minValue = 1e999
			local minValue2 = 1e999
			local maxValue = -1e999
			local maxValue2 = -1e999
			local function take(p)
				minValue = math.min(minValue, p.AbsolutePosition.X)
				minValue2 = math.min(minValue2, p.AbsolutePosition.Y)
				maxValue = math.max(maxValue, p.AbsolutePosition.X + p.AbsoluteSize.X)
				maxValue2 = math.max(maxValue2, p.AbsolutePosition.Y + p.AbsoluteSize.Y)
			end
			local scoreboard = playerGui:FindFirstChild("Scoreboard")

			if scoreboard and scoreboard:IsA("ScreenGui") and scoreboard.Enabled then
				for _, guiObject in scoreboard:GetDescendants() do
					if not (guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.X > 0) then
						continue
					end

					local parent = guiObject.Parent
					local flag = true

					while parent and parent ~= scoreboard do
						if parent:IsA("GuiObject") and not parent.Visible then
							flag = false
							break
						end

						parent = parent.Parent
					end

					if not flag then
						continue
					end

					local x = guiObject.AbsolutePosition.X
					minValue = math.min(minValue, x)
					local y = guiObject.AbsolutePosition.Y
					minValue2 = math.min(minValue2, y)
					local v4 = guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
					maxValue = math.max(maxValue, v4)
					local v5 = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
					maxValue2 = math.max(maxValue2, v5)
				end
			end

			local gameUI = playerGui:FindFirstChild("GameUI")
			local practice

			if gameUI and gameUI:IsA("ScreenGui") and gameUI.Enabled then
				practice = gameUI:FindFirstChild("Practice")
			end

			if practice then
				for _, childName in v2 do
					local guiObject = practice:FindFirstChild(childName)

					if not (guiObject and guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.X > 0) then
						continue
					end

					local x = guiObject.AbsolutePosition.X
					minValue = math.min(minValue, x)
					local y = guiObject.AbsolutePosition.Y
					minValue2 = math.min(minValue2, y)
					local v4 = guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
					maxValue = math.max(maxValue, v4)
					local v5 = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
					maxValue2 = math.max(maxValue2, v5)
				end
			end

			local v4

			if minValue < maxValue then
				return (Rect.new(minValue, minValue2, maxValue, maxValue2))
			end

			return v4
		end

		local function coversBoard(): boolean
			local v4 = boardBox()

			if not v4 then
				return false
			end

			local startInset = topbarStandard:GetAttribute("StartInset")
			local uiListLayout = left:FindFirstChildOfClass("UIListLayout")
			local v5 = holders.AbsolutePosition.X + (type(startInset) ~= "number" and 12 or startInset)
			local v6

			if uiListLayout then
				v6 = uiListLayout.AbsoluteContentSize.X
			else
				v6 = left.AbsoluteSize.X
			end

			local v7 = v5 + v6
			local y = holders.AbsolutePosition.Y
			local v8 = y + holders.AbsoluteSize.Y
			return v5 < v7 and v7 + 8 > v4.Min.X and v5 - 8 < v4.Max.X and v4.Min.Y < v8 and y < v4.Max.Y
		end

		local v4 = nil

		local function chatSettled(): boolean
			local success2, result2 = pcall(function()
				return StarterGui:GetCore("ChatActive")
			end)

			if not success2 or result2 ~= true then
				v4 = nil
				return false
			end

			local now = os.clock()
			local v5 = v4 or now
			v4 = v5
			return now - v5 >= 1
		end

		local flag = false
		local function place()
			local success2, result2 = pcall(function()
				return StarterGui:GetCore("ChatActive")
			end)
			local v5

			if success2 and result2 == true then
				local now = os.clock()
				local v6 = v4 or now
				v4 = v6
				v5 = now - v6 >= 1
			else
				v4 = nil
				v5 = false
			end

			local visible = not v5

			if coversBoard() then
				flag = true
				local v6 = frame.AbsolutePosition.X + 12 - holders.AbsolutePosition.X
				local v7 = buttonHeight() + 8 -- inferred equivalent call

				local udim = UDim2.fromOffset(math.round(v6), (math.round(v7)))

				if left.Position ~= udim then
					left.Position = udim
				end

				if left.Visible ~= visible then
					left.Visible = visible
				end
			elseif flag then
				flag = false
				local startInset = topbarStandard:GetAttribute("StartInset")
				left.Position = UDim2.fromOffset(type(startInset) ~= "number" and 12 or startInset, 0)
				left.Visible = true
			end
		end
		left:GetPropertyChangedSignal("Position"):Connect(place)
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
		topbarRowProbe:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

		local v5 = 0
		RunService.Heartbeat:Connect(function()
			local now = os.clock()

			if v5 <= now then
				v5 = now + 0.2
				place()
			end
		end)
		place()
	end
}