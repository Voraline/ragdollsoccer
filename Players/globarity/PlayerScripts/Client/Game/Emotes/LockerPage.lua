local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Emotes = require((Shared:WaitForChild("Game"):WaitForChild("Emotes")))
local parent = script.Parent.Parent
local Button = require((parent:WaitForChild("UI"):WaitForChild("Button")))
local Playback = require((script.Parent:WaitForChild("Playback")))
local Thumbs = require((script.Parent:WaitForChild("Thumbs")))
local Shop = require((parent:WaitForChild("Shop")))

local LocalPlayer = Players.LocalPlayer
local color = Color3.fromHex("2bffac")
local color2 = Color3.fromHex("171512")

return {
	start = function(data)
		local locker = parent:FindFirstChild("Locker")

		if not (locker and locker:IsA("ModuleScript")) then
			return
		end

		local module = require(locker)
		local locker2 = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild("Locker", 30)
		local pages = locker2 and locker2:WaitForChild("Pages", 10)
		local emotes = pages and pages:WaitForChild("Emotes", 10)
		local templates = locker2 and locker2:FindFirstChild("Templates")
		local tile = templates and templates:FindFirstChild("Tile")

		if not (emotes and tile) then
			return
		end

		local slots = emotes:FindFirstChild("Slots")
		local grid = emotes:FindFirstChild("Grid")

		if not (slots and grid) then
			return
		end

		local v = 1
		local v2 = {}
		local v3 = {}

		local function newTile(parent2, name: string, text: string, layoutOrder: number, onActivated)
			local clone = tile:Clone()
			clone.Name = name
			clone.LayoutOrder = layoutOrder
			clone.Visible = true
			local label = clone:FindFirstChild("Label", true)

			if label and label:IsA("TextLabel") then
				label.Text = text
			end

			Button.bind(clone, { onActivated = onActivated })
			clone.Parent = parent2
			return clone
		end

		local function badge(instance)
			local slotBadge = instance:FindFirstChild("SlotBadge", true)

			if slotBadge then
				return slotBadge
			end

			local fill = instance:FindFirstChild("Fill") or instance
			local label = instance:FindFirstChild("Label", true)
			local slotBadge2 = Instance.new("TextLabel")
			slotBadge2.Name = "SlotBadge"
			slotBadge2.AnchorPoint = Vector2.new(1, 0)
			slotBadge2.Position = UDim2.fromScale(0.96, 0.04)
			slotBadge2.Size = UDim2.fromScale(0.24, 0.24)
			slotBadge2.BackgroundColor3 = color2
			slotBadge2.TextColor3 = color
			slotBadge2.TextScaled = true

			if label then
				slotBadge2.FontFace = label.FontFace
			end

			slotBadge2.ZIndex = 3
			local uiCorner = Instance.new("UICorner")
			uiCorner.CornerRadius = UDim.new(0.5, 0)
			uiCorner.Parent = slotBadge2
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.Parent = slotBadge2
			slotBadge2.Parent = fill
			return slotBadge2
		end

		local hint = emotes:FindFirstChild("Hint")
		local text = not hint and "" or hint.Text
		local count = 0
		local function lockedHint(p: string) -- 1 equivalent call inferred from this helper
			if not hint then
				return
			end

			count += 1
			local v4 = count
			hint.Text = Emotes.EARNED[p] or "LOCKED: GET IT FROM AN EMOTE PACK IN THE SHOP"
			task.delay(2.5, function()
				if v4 == count and hint then
					hint.Text = text
				end
			end)
		end
		local function lock(instance, visible: boolean)
			local locked = instance:FindFirstChild("Locked", true)

			if not locked and visible then
				locked = Instance.new("Frame")
				locked.Name = "Locked"
				locked.Size = UDim2.fromScale(1, 1)
				locked.BackgroundColor3 = color2
				locked.BackgroundTransparency = 0.45
				locked.BorderSizePixel = 0
				locked.ZIndex = 4
				local icon = Instance.new("ImageLabel")
				icon.Name = "Icon"
				icon.AnchorPoint = Vector2.new(0.5, 0.5)
				icon.Position = UDim2.fromScale(0.5, 0.42)
				icon.Size = UDim2.fromScale(0.34, 0.34)
				icon.BackgroundTransparency = 1
				icon.Image = "rbxassetid://132743056452450"
				icon.ImageColor3 = Color3.new(1, 1, 1)
				icon.ScaleType = Enum.ScaleType.Fit
				icon.ZIndex = 5
				local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
				uiAspectRatioConstraint.AspectRatio = 1
				uiAspectRatioConstraint.Parent = icon
				icon.Parent = locked
				locked.Parent = instance:FindFirstChild("Fill") or instance
			end

			if locked then
				locked.Visible = visible
			end
		end

		local function mark(instance, visible: boolean) -- 2 equivalent calls inferred from this helper
			local mark2 = instance:FindFirstChild("Mark")

			if mark2 and mark2:IsA("GuiObject") then
				mark2.Visible = visible
			end
		end

		local function redraw()
			Thumbs.refreshColors()

			for k, v4 in v2 do
				local v5 = data.wheel[k] or ""
				mark(v4, k == v) -- inferred equivalent call
				local view = v4:FindFirstChild("View", true)

				if view and view:IsA("ViewportFrame") then
					Thumbs.show(view, v5)
				end

				local noneText = v4:FindFirstChild("NoneText", true)

				if noneText and noneText:IsA("GuiObject") then
					noneText.Visible = v5 == ""
				end

				local label = v4:FindFirstChild("Label", true)

				if label and label:IsA("TextLabel") then
					label.Text = tostring(k)
				end
			end

			for k, v4 in v3 do
				local owns = Shop.owns("Emote", k)
				lock(v4, not owns)

				local v5 = Emotes.EARNED_WHILE and Emotes.EARNED_WHILE[k]
				v4.Visible = owns or v5 == nil or workspace:GetAttribute(v5) == true

				v4.LayoutOrder = (table.find(Emotes.LIST, k) or 0) + (owns and 0 or 10000)
				local index = table.find(data.wheel, k)
				mark(v4, index ~= nil and index == v) -- inferred equivalent call
				local v6 = badge(v4)
				v6.Visible = index ~= nil
				v6.Text = not index and "" or tostring(index)
				local view = v4:FindFirstChild("View", true)

				if view and view:IsA("ViewportFrame") then
					Thumbs.show(view, k)
				end
			end
		end

		for i = 1, Emotes.SLOTS do
			v2[i] = newTile(slots, "Slot" .. i, tostring(i), i, function()
				v = i
				redraw()
				local v4 = data.wheel[i]

				if v4 and v4 ~= "" and module.preview then
					Playback.preview(module.preview, v4)
				end
			end)
		end

		for k, v4 in Emotes.LIST do
			v3[v4] = newTile(grid, v4, string.upper(Emotes.label(v4)), k, function()
				if Shop.owns("Emote", v4) then
					local wheel = data.wheel
					local index = table.find(wheel, v4)

					if index and index ~= v then
						wheel[index] = wheel[v]
					end

					wheel[v] = v4
					data.save()
					redraw()

					if module.preview then
						Playback.preview(module.preview, v4)
					end
				else
					lockedHint(v4) -- inferred equivalent call
				end
			end)
		end

		if module.firstOnPage then
			module.firstOnPage.Emotes = v2[1]
		end

		emotes:GetPropertyChangedSignal("Visible"):Connect(function()
			if emotes.Visible then
				redraw()
			end
		end)
		data.changed:Connect(function()
			if emotes.Visible then
				redraw()
			end
		end)
		Shop.changed:Connect(function()
			if emotes.Visible then
				redraw()
			end
		end)

		for _, v4 in Emotes.EARNED_WHILE or {} do
			workspace:GetAttributeChangedSignal(v4):Connect(function()
				if emotes.Visible then
					redraw()
				end
			end)
		end

		locker2:GetPropertyChangedSignal("Visible"):Connect(function()
			local selectedObject = GuiService.SelectedObject

			if not locker2.Visible and selectedObject and selectedObject:IsDescendantOf(emotes) then
				GuiService.SelectedObject = nil
			end
		end)
		redraw()
	end
}