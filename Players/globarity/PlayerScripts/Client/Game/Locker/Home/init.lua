local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local parent = script.Parent.Parent
local Button = require((parent:WaitForChild("UI"):WaitForChild("Button")))
local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local MannequinRig = require((Game:WaitForChild("MannequinRig")))

local v = {
	Hair = "Ocean",
	Accessories = "Gold",
	Face = "Sunset",
	Boots = "Ruby",
	Emotes = "Violet",
	GoalSounds = "Lime"
}

local v2 = { spark = 0.32, gloss = 0.5 }
local color = Color3.fromRGB(118, 120, 126)

local function shared(childName: string)
	local moduleScript = Game:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function scenes()
	local playMenu = parent:FindFirstChild("PlayMenu")
	local scenes2 = playMenu and playMenu:FindFirstChild("Scenes")

	if not (scenes2 and scenes2:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, scenes2)

	if success and type(result) == "table" and type(result.build) == "function" then
		return result
	end

	return nil
end

local function shopShine()
	local lobbyMenu = parent:FindFirstChild("LobbyMenu")
	local shopShine2 = lobbyMenu and lobbyMenu:FindFirstChild("ShopShine")

	if not (shopShine2 and shopShine2:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, shopShine2)

	if success and type(result) == "table" and type(result.apply) == "function" then
		return result
	end

	return nil
end

return {
	start = function(data)
		local frame = data.frame
		local home = frame:FindFirstChild("Home")
		local nav = frame:FindFirstChild("Nav")
		local pages = frame:FindFirstChild("Pages")

		if not (home and home:IsA("ScrollingFrame") and nav and nav:IsA("GuiObject") and pages and pages:IsA("GuiObject")) then
			return nil
		end

		local tabs = frame:FindFirstChild("Tabs")
		local title = nav:FindFirstChild("Title")
		local back = nav:FindFirstChild("Back")

		local function label(childName: string)
			local child = tabs and tabs:FindFirstChild(childName)
			local label2 = child and child:FindFirstChild("Label", true)

			if label2 and label2:IsA("TextLabel") and label2.Text ~= "" then
				return label2.Text
			end

			return string.upper((childName:gsub("(%l)(%u)", "%1 %2")))
		end

		local v3 = true
		local v4 = nil

		local v5 = shopShine()

		local function titled(p: string) -- 1 equivalent call inferred from this helper
			v4 = p

			if title then
				title.Text = label(p)
			end
		end

		local function showPage(p: string) -- 2 equivalent calls inferred from this helper
			v3 = false
			v4 = p
			home.Visible = false
			pages.Visible = true
			nav.Visible = true
			titled(p) -- inferred equivalent call
			data.open(p)
		end

		local buttonsByName = {}
		local buttons = {}
		local v6 = {}

		for _, button in home:GetChildren() do
			if button:IsA("GuiButton") and not table.find(data.pages, button.Name) then
				button.Visible = false
			elseif button:IsA("GuiButton") then
				local name = button.Name
				buttonsByName[name] = button
				table.insert(buttons, button)
				local label2 = button:FindFirstChild("Label", true)

				if label2 and label2:IsA("TextLabel") then
					label2.Text = label(name)
				end

				local v7 = button:GetAttribute("Shine")

				if type(v7) ~= "string" then
					v7 = v[name]
				end

				if v5 and v7 then
					local success, result = pcall(v5.apply, button, v7, v2)

					if success then
						local fill = button:FindFirstChild("Fill")
						local shine = fill and fill:FindFirstChild("Shine")

						if shine then
							shine:Destroy()
						end

						table.insert(v6, result)
					else
						warn("[Locker] home card " .. name .. ": " .. tostring(result))
					end
				end

				Button.bind(button, {
					onActivated = function()
						showPage(name) -- inferred equivalent call
					end
				})
			end
		end

		table.sort(buttons, function(a, b): boolean
			return a.LayoutOrder < b.LayoutOrder
		end)

		if #buttons == 0 then
			return nil
		end

		if tabs and tabs:IsA("GuiObject") then
			tabs.Visible = false
		end

		local uiGridLayout = home:FindFirstChildWhichIsA("UIGridLayout")

		if uiGridLayout then
			local cellSize = uiGridLayout.CellSize
			local cellPadding = uiGridLayout.CellPadding
			home.CanvasSize = UDim2.new()
			home.AutomaticCanvasSize = Enum.AutomaticSize.Y
			home.ScrollingDirection = Enum.ScrollingDirection.Y
			home.VerticalScrollBarInset = Enum.ScrollBarInset.Always
			local function fit()
				local cardAspect = home:GetAttribute("CardAspect")
				local v7 = (type(cardAspect) ~= "number" or not (cardAspect > 0)) and 4 or cardAspect
				local absoluteSize = home.AbsoluteSize
				local scrollBarThickness = math.max(4, (math.round(absoluteSize.X * 0.014)))
				home.ScrollBarThickness = scrollBarThickness
				local v8 = absoluteSize.X - scrollBarThickness
				local v9 = math.floor(cellSize.X.Scale * v8 + cellSize.X.Offset)
				uiGridLayout.CellSize = UDim2.fromOffset(v9, (math.floor(v9 / v7)))
				local v10 = math.floor(cellPadding.X.Scale * v8 + cellPadding.X.Offset)
				uiGridLayout.CellPadding = UDim2.fromOffset(v10, v10)
			end
			home:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
			home:GetAttributeChangedSignal("CardAspect"):Connect(fit)
			fit()
		end

		local models = {}
		local v7 = {}
		local locker = Game:FindFirstChild("Locker")
		local result

		if locker and locker:IsA("ModuleScript") then
			local success
			success, result = pcall(require, locker)

			if not success or type(result) ~= "table" then
				result = nil
			end
		else
			result = nil
		end

		local kitNumber = Game:FindFirstChild("KitNumber")
		local result2

		if kitNumber and kitNumber:IsA("ModuleScript") then
			local success
			success, result2 = pcall(require, kitNumber)

			if not success or type(result2) ~= "table" then
				result2 = nil
			end
		else
			result2 = nil
		end

		local clubKits = Game:FindFirstChild("ClubKits")
		local result3

		if clubKits and clubKits:IsA("ModuleScript") then
			local success
			success, result3 = pcall(require, clubKits)

			if not success or type(result3) ~= "table" then
				result3 = nil
			end
		else
			result3 = nil
		end

		local function lookNow()
			if not data.look then
				return nil, nil
			end

			local success, result4 = pcall(function()
				local look = data.look()
				local skin = look.skin
				local kit = color
				local packed = nil

				if type(look.packed) == "string" and look.packed ~= "" and result3 then
					local unpackKit = result3.unpackKit(look.packed)

					if unpackKit then
						kit = result3.rgb(unpackKit, "s")
						packed = look.packed
					end
				elseif typeof(look.plain) == "Color3" then
					kit = look.plain
				end

				return { hex = skin, skin = Color3.fromHex(skin), kit = kit, packed = packed }
			end)

			if success and type(result4) == "table" then
				return result4, result4.hex .. "|" .. result4.kit:ToHex() .. "|" .. (result4.packed or "")
			end

			return nil, nil
		end

		local function dressCards(models2)
			local v8, v9 = lookNow()

			if not (v8 and v9) then
				return
			end

			for _, item in models2 do
				if not (v7[item] ~= v9 and item.Parent) then
					continue
				end

				v7[item] = v9
				local success, result4 = pcall(function()
					MannequinRig.applyColors(item, {
						Kit = v8.kit,
						ClubKit = v8.packed,
						Skin = v8.skin
					})

					if result then
						result.dressSkin(item, { Skin = v8.hex })
					end

					if result2 then
						result2.recolor(item)
					end
				end)

				if not success then
					warn("[Locker] home card player: " .. tostring(result4))
				end
			end
		end

		local flag = false
		local function buildScenes() -- 1 equivalent call inferred from this helper
			if flag then
				return
			end

			flag = true
			local v8 = scenes()

			if not v8 then
				return
			end

			task.spawn(function()
				for _, v9 in buttons do
					local moduleScript = script:FindFirstChild(v9.Name)
					local scene = v9:FindFirstChild("Scene", true)

					if not (moduleScript and moduleScript:IsA("ModuleScript") and scene and scene:IsA("ViewportFrame")) then
						continue
					end

					local success, result4 = pcall(function()
						local module = require(moduleScript)
						local v10 = v8.build(v9.Name, scene, script)

						if v10 then
							v10.pose(type(module.hold) ~= "number" and 0 or module.hold)
						end

						local models2 = {}

						for _, model in scene:GetChildren() do
							if not model:IsA("Model") then
								continue
							end

							table.insert(models2, model)
							table.insert(models, model)
						end

						dressCards(models2)
					end)

					if not success then
						warn("[Locker] home card " .. v9.Name .. ": " .. tostring(result4))
					end

					task.wait(0.05)
				end
			end)
		end

		local function setHome() -- 2 equivalent calls inferred from this helper
			v3 = true
			home.Visible = true
			pages.Visible = false
			nav.Visible = false
			home.CanvasPosition = Vector2.zero
		end
		local function showHome() -- 1 equivalent call inferred from this helper
			setHome() -- inferred equivalent call
			buildScenes() -- inferred equivalent call
			dressCards(models)
		end

		local function back2() -- 1 equivalent call inferred from this helper
			local v8

			if v4 then
				v8 = buttonsByName[v4]
			end

			showHome() -- inferred equivalent call

			if data.gamepad() then
				GuiService.SelectedObject = v8 or buttons[1]
			end
		end

		if back then
			Button.bind(back, { onActivated = back2 })
		end

		if #v6 > 0 then
			RunService.Heartbeat:Connect(function()
				if home.Visible and frame.Visible then
					local now = os.clock()

					for _, v8 in v6 do
						v8.step(now)
					end
				end
			end)
		end

		setHome() -- inferred equivalent call
		task.delay(12, buildScenes)

		if RunService:IsStudio() then
			local Players = game:GetService("Players")
			local localPlayer = Players.LocalPlayer
			localPlayer:GetAttributeChangedSignal("LockerPageTest"):Connect(function()
				local lockerPageTest = localPlayer:GetAttribute("LockerPageTest")

				if type(lockerPageTest) == "string" and buttonsByName[lockerPageTest] then
					showPage(lockerPageTest) -- inferred equivalent call
				elseif lockerPageTest == "" then
					back2() -- inferred equivalent call
				end
			end)
		end

		return {
			showHome = showHome,
			back = back2,
			atHome = function()
				return v3
			end,
			first = function()
				return buttons[1]
			end,
			titled = titled
		}
	end
}