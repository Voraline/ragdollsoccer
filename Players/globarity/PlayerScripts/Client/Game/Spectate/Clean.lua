local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local Clean = {
	TAG = "CleanView",
	KEEP = { Pro = true, Replay = true, GoalPopup = true, Alert = true },
	OTHER = { "PrivateServerId" },
	PILL_DIM = 3,
	PILL_DIM_TO = 0.6
}

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local rbxassetfontsfamiliesRobotoCondensedjson2 = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.ExtraBold
)

function Clean.new(data)
	local gui = data.gui
	local parent = gui.Parent
	local v = {}
	local v2 = false
	local v3 = {}
	local connections = {}
	local v4 = {}

	local spectateClean = Instance.new("ScreenGui")
	spectateClean.Name = "SpectateClean"
	spectateClean.ResetOnSpawn = false
	spectateClean.IgnoreGuiInset = true
	spectateClean.DisplayOrder = gui.DisplayOrder + 3
	spectateClean.Enabled = false
	local show = Instance.new("TextButton")
	show.Name = "Show"
	show.AutoButtonColor = false
	show.AutoLocalize = false
	show.Text = ""
	show.BorderSizePixel = 0
	show.BackgroundColor3 = color
	show.BackgroundTransparency = 0.25
	show.AnchorPoint = Vector2.new(1, 1)
	show.Parent = spectateClean
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = show
	local key = Instance.new("Frame")
	key.Name = "Key"
	key.BorderSizePixel = 0
	key.BackgroundColor3 = color2
	key.Parent = show
	local letter = Instance.new("TextLabel")
	letter.Name = "Letter"
	letter.BackgroundTransparency = 1
	letter.FontFace = rbxassetfontsfamiliesRobotoCondensedjson2
	letter.TextColor3 = color
	letter.TextScaled = true
	letter.AutoLocalize = false
	letter.Text = "H"
	letter.Size = UDim2.fromScale(1, 0.7)
	letter.Position = UDim2.fromScale(0, 0.15)
	letter.Parent = key
	local glyph = Instance.new("ImageLabel")
	glyph.Name = "Glyph"
	glyph.BackgroundTransparency = 1
	glyph.Size = UDim2.fromScale(0.9, 0.9)
	glyph.Position = UDim2.fromScale(0.05, 0.05)
	glyph.Visible = false
	glyph.Parent = key
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	label.TextColor3 = color2
	label.TextScaled = true
	label.AutoLocalize = false
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = ""
	label.Parent = show
	spectateClean.Parent = parent

	local function layPill()
		local absoluteSize = spectateClean.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local inputKind = data.inputKind()
		local v5 = math.clamp(absoluteSize.Y / 720, 0.8, 2.2) * (absoluteSize.Y < 560 and 1.35 or 1)
		local v6 = math.floor(v5 * 34 + 0.5)
		local text = data.tr(data.W.SHOW)
		local v7 = math.floor((10 + 8.6 * (utf8.len(text) or #text)) * v5 + 0.5)
		local v8 = inputKind == "touch" and 0 or v6 - math.floor(v5 * 10)
		local v9 = math.floor(v5 * 14 + 0.5)
		local v10 = v9 + (not (v8 > 0) and 0 or v8 + math.floor(v5 * 8)) + v7 + v9
		show.Size = UDim2.fromOffset(v10, v6)
		show.Position = UDim2.new(1, -math.floor(v5 * 16), 1, -math.floor(v5 * 16))
		key.Visible = v8 > 0
		key.Size = UDim2.fromOffset(v8, v8)
		key.Position = UDim2.fromOffset(v9, (math.floor((v6 - v8) / 2)))
		letter.Visible = inputKind ~= "pad"
		glyph.Visible = inputKind == "pad"
		local backgroundColor

		if inputKind == "pad" then
			backgroundColor = color
		else
			backgroundColor = color2
		end

		key.BackgroundColor3 = backgroundColor

		if inputKind == "pad" then
			glyph.Image = data.glyph(Enum.KeyCode.ButtonX)
		end

		local v11 = v9 + (not (v8 > 0) and 0 or v8 + math.floor(v5 * 8))
		label.Text = text
		label.Position = UDim2.fromOffset(v11, (math.floor(v6 * 0.22)))
		label.Size = UDim2.fromOffset(v7, (math.floor(v6 * 0.56)))
	end
	local count = 0
	local function brighten() -- 1 equivalent call inferred from this helper
		count += 1
		local v5 = count
		show.BackgroundTransparency = 0.25
		label.TextTransparency = 0
		task.delay(Clean.PILL_DIM, function()
			if v5 == count and v2 then
				local tweenInfo = TweenInfo.new(0.6)
				TweenService:Create(show, tweenInfo, { BackgroundTransparency = Clean.PILL_DIM_TO }):Play()
				TweenService:Create(label, tweenInfo, { TextTransparency = 0.35 }):Play()
			end
		end)
	end
	show.MouseEnter:Connect(brighten)
	show.Activated:Connect(function()
		v.set(false)
	end)
	spectateClean:GetPropertyChangedSignal("AbsoluteSize"):Connect(layPill)
	UserInputService.LastInputTypeChanged:Connect(function()
		if v2 then
			layPill()
		end
	end)

	local function away(guiObject)
		if not guiObject:IsA("GuiObject") or guiObject:FindFirstChildOfClass("UIScale") then
			return
		end

		local uiScale = Instance.new("UIScale")
		uiScale.Name = Clean.TAG
		uiScale.Scale = 0
		uiScale.Parent = guiObject
		table.insert(v3, uiScale)
	end
	local function screenAway(instance, p)
		for _, child in instance:GetChildren() do
			if p and p[child.Name] then
				continue
			end

			if child:IsA("Folder") then
				for _, guiObject in child:GetChildren() do
					if not guiObject:IsA("GuiObject") or guiObject:FindFirstChildOfClass("UIScale") then
						continue
					end

					local uiScale = Instance.new("UIScale")
					uiScale.Name = Clean.TAG
					uiScale.Scale = 0
					uiScale.Parent = guiObject
					table.insert(v3, uiScale)
				end
			elseif child:IsA("GuiObject") and not child:FindFirstChildOfClass("UIScale") then
				local uiScale = Instance.new("UIScale")
				uiScale.Name = Clean.TAG
				uiScale.Scale = 0
				uiScale.Parent = child
				table.insert(v3, uiScale)
			end
		end

		table.insert(connections, instance.ChildAdded:Connect(function(child)
			if v2 and not (p and p[child.Name]) then
				task.defer(function()
					if v2 and child.Parent == instance then
						local guiObject = child

						if guiObject:IsA("GuiObject") then
							if guiObject:FindFirstChildOfClass("UIScale") then
								return
							end

							local uiScale = Instance.new("UIScale")
							uiScale.Name = Clean.TAG
							uiScale.Scale = 0
							uiScale.Parent = guiObject
							table.insert(v3, uiScale)
						end
					end
				end)
			end
		end))
	end
	local function chatConfigs()
		local firstChildOfClasses = {}

		for _, className in { "ChatWindowConfiguration", "ChatInputBarConfiguration", "ChannelTabsConfiguration" } do
			local firstChildOfClass = TextChatService:FindFirstChildOfClass(className)

			if firstChildOfClass then
				table.insert(firstChildOfClasses, firstChildOfClass)
			end
		end

		return firstChildOfClasses
	end

	function v.isOn()
		return v2
	end

	function v.set(flag: boolean)
		if flag == v2 then
			return
		end

		v2 = flag

		if flag then
			gui:SetAttribute(Clean.TAG, true)
			screenAway(gui, Clean.KEEP)

			for _, screenGui in parent:GetChildren() do
				if not (screenGui:IsA("ScreenGui") and screenGui ~= spectateClean) then
					continue
				end

				if not (table.find(Clean.OTHER, screenGui.Name) or string.sub(screenGui.Name, 1, 6) == "Topbar") then
					continue
				end

				screenAway(screenGui)
			end

			for _, v5 in chatConfigs() do
				local success, result = pcall(function()
					return v5.Enabled
				end)

				if not (success and type(result) == "boolean") then
					continue
				end

				v4[v5] = result
				pcall(function()
					v5.Enabled = false
				end)
			end

			layPill()
			spectateClean.Enabled = true
			brighten() -- inferred equivalent call
		else
			for _, connection in connections do
				connection:Disconnect()
			end

			table.clear(connections)

			for _, v5 in v3 do
				v5:Destroy()
			end

			table.clear(v3)

			for k, enabled in v4 do
				pcall(function()
					k.Enabled = enabled
				end)
			end

			table.clear(v4)
			spectateClean.Enabled = false
			gui:SetAttribute(Clean.TAG, nil)
		end

		data.onChange(flag)
	end
	function v.toggle()
		v.set(not v2)
	end

	LocalPlayer.AncestryChanged:Connect(function()
		if not LocalPlayer.Parent and v2 then
			v.set(false)
		end
	end)
	return v
end

return Clean