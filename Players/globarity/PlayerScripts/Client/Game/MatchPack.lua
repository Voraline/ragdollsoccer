local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local MatchPack = require((Game:WaitForChild("MatchPack")))
local Shop = require((Game:WaitForChild("Shop")))
local ui = script.Parent:WaitForChild("UI")
local Window = require((ui:WaitForChild("Window")))
local Button = require((ui:WaitForChild("Button")))
local Alert = require((ui:WaitForChild("Alert")))

local v = nil
local v2 = nil

local CardSkins = Game:FindFirstChild("CardSkins")
local cardSkins = script.Parent:FindFirstChild("CardSkins")

if CardSkins and CardSkins:IsA("ModuleScript") and cardSkins and cardSkins:IsA("ModuleScript") then
	local success, result = pcall(require, CardSkins)
	local success2, result2 = pcall(require, cardSkins)

	if success and success2 then
		v2 = result2
		v = result
	end
end

local v3 = {
	name = "PLAYER CARD",
	detail = "A NEW LOOK FOR YOUR CARD",
	tagline = "COINS, AN ITEM OR A PLAYER CARD",
	picture = "Spotlight",
	tint = Color3.fromHex("FF9AD5")
}

local LocalPlayer = Players.LocalPlayer

local v4 = {
	"TeamSelect",
	"PlayMenu",
	"Shop",
	"Locker",
	"Settings",
	"Clubs",
	"Ranked",
	"Clips",
	"EmoteWheel",
	"EventSignup"
}

local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local color = Color3.fromHex("2bffac")
local color2 = Color3.fromHex("e3d9c3")
local v5 = { "Face", "Hair", "Accessory", "Emote" }

local function commas(p: number) -- 4 equivalent calls inferred from this helper
	return (tostring((math.floor(p))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function percent(p: number) -- 5 equivalent calls inferred from this helper
	return string.format("%.3f", p):gsub("0+$", ""):gsub("%.$", "") .. "%"
end

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local success, result = pcall(require, moduleScript)

		if success and type(result) == "table" then
			return result
		end
	end

	return nil
end

local function onTeam(): boolean -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	return character ~= nil and character:GetAttribute("Team") ~= nil
end

local function waitingPack() -- 3 equivalent calls inferred from this helper
	local attribute = LocalPlayer:GetAttribute(MatchPack.READY)
	return if type(attribute) == "number" then attribute else nil
end

local function setText(instance, childName: string, text: string) -- 8 equivalent calls inferred from this helper
	local label = instance and instance:FindFirstChild(childName)

	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function natural(matchSummary, absoluteSize: Vector2)
	local v6 = matchSummary.Size.X.Scale * absoluteSize.X + matchSummary.Size.X.Offset
	local v7 = matchSummary.Size.Y.Scale * absoluteSize.Y + matchSummary.Size.Y.Offset
	local uiAspectRatioConstraint = matchSummary:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > 0 and v6 > 0 and v7 > 0 then
		if uiAspectRatioConstraint.AspectType == Enum.AspectType.FitWithinMaxSize then
			if v6 / v7 > uiAspectRatioConstraint.AspectRatio then
				v6 = v7 * uiAspectRatioConstraint.AspectRatio
			else
				v7 = v6 / uiAspectRatioConstraint.AspectRatio
			end
		elseif uiAspectRatioConstraint.DominantAxis == Enum.DominantAxis.Width then
			v7 = v6 / uiAspectRatioConstraint.AspectRatio
		else
			v6 = v7 * uiAspectRatioConstraint.AspectRatio
		end
	end

	return Vector2.new(v6, v7)
end

local function frameIn(parent, p: number, p2: number)
	local camera = parent:FindFirstChildOfClass("Camera") or Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, p2, p * 0.62 / 0.2679491924311227), Vector3.new(0, 0, 0))
	camera.Parent = parent
	parent.CurrentCamera = camera
	return camera
end

local function coinThumb(parent)
	local dailyPack = Game:FindFirstChild("DailyPack")
	local coin = dailyPack and dailyPack:FindFirstChild("Coin")

	if not (coin and coin:IsA("BasePart")) then
		return
	end

	local clone = coin:Clone()
	clone.Anchored = true
	clone.CFrame = CFrame.Angles(-0.20943951023931956, 0.3490658503988659, 0)
	clone.Parent = parent
	local camera = parent:FindFirstChildOfClass("Camera") or Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.15, 4.8591304), Vector3.new(0, 0, 0))
	camera.Parent = parent
	parent.CurrentCamera = camera
end

local function packModel(p: string, p2: string)
	local packAssets = ReplicatedStorage:FindFirstChild("PackAssets")
	local pack = packAssets and packAssets:FindFirstChild("Pack")

	if not (pack and pack:IsA("Model")) then
		return nil
	end

	local packLook = Shop.packLook(p, p2)
	local clone = pack:Clone()

	if packLook then
		for _, childName in { "Body", "Top" } do
			local child = clone:FindFirstChild(childName)

			if not child then
				continue
			end

			local surfaceAppearance = child:FindFirstChildOfClass("SurfaceAppearance")

			if surfaceAppearance then
				surfaceAppearance:Destroy()
			end

			local clone_2 = packLook:Clone()
			clone_2.Parent = child
		end
	end

	for _, part in clone:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end

	return clone
end

local function itemPacks(parent)
	local v6 = {}

	for _, v7 in v5 do
		local pack = Shop.pack(v7)
		local v8 = pack and pack.skin and packModel(pack.skin[1], pack.skin[2])

		if not v8 then
			continue
		end

		v8:PivotTo(CFrame.Angles(0, 3.491592653589793, 0))
		table.insert(v6, v8)
	end

	if #v6 == 0 then
		return function() end
	end

	local camera = parent:FindFirstChildOfClass("Camera") or Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.2, 9.718261), Vector3.new(0, 0, 0))
	camera.Parent = parent
	parent.CurrentCamera = camera

	local v7 = 0
	return function()
		if v6[v7] then
			v6[v7].Parent = nil
		end

		v7 = v7 % #v6 + 1
		v6[v7].Parent = parent
	end
end

return {
	OnStart = function()
		local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
		local guiObject = gameUI:WaitForChild(MatchPack.FRAME, 10)
		local matchSummary = gameUI:WaitForChild("MatchSummary", 10)

		if not (guiObject and guiObject:IsA("GuiObject") and matchSummary and matchSummary:IsA("GuiObject")) then
			warn("[MatchPack] no GameUI." .. MatchPack.FRAME .. " or GameUI.MatchSummary: no post-match pack card")
			return
		end

		local parent = gameUI.Parent
		local open = guiObject:FindFirstChild("Open")
		local fill = open and open:FindFirstChild("Fill")
		local label = fill and fill:FindFirstChild("Label")
		local showcase = guiObject:FindFirstChild("Showcase")
		local view = showcase and showcase:FindFirstChild("View")
		local odds = guiObject:FindFirstChild("Odds")
		local v6 = Window.new(guiObject, { startOpen = false })

		local sides, v7 = MatchPack.sides()
		local coinRange, v8 = MatchPack.coinRange()
		local coins = odds and odds:FindFirstChild("Coins")
		local items = odds and odds:FindFirstChild("Items")
		setText(coins, "Chance", percent(sides)) -- inferred equivalent call
		local v9

		if coinRange == v8 then
			v9 = commas(v8) -- inferred equivalent call
		else
			v9 = commas(coinRange) .. " - " .. commas(v8) -- inferred equivalent call
		end

		setText(coins, "Detail", v9) -- inferred equivalent call
		setText(items, "Chance", percent(v7)) -- inferred equivalent call
		local tagline = guiObject:FindFirstChild("Tagline")
		local v10 = not (tagline and tagline:IsA("TextLabel")) and "" or tagline.Text
		local v11 = {}

		for _, guiObject2 in { coins, items } do
			if guiObject2 and guiObject2:IsA("GuiObject") then
				v11[guiObject2] = { guiObject2.Position, guiObject2.Size }
			end
		end

		local v12 = nil
		local function paintOdds()
			local v13

			if v then
				v13 = v.packOdds(MatchPack.ODDS, "match")
			else
				v13 = MatchPack.ODDS
			end

			local total = 0
			local total2 = 0
			local total3 = 0

			for _, v14 in v13 do
				if v14.coins then
					total += v14.chance
				elseif v14.card then
					total2 += v14.chance
				else
					total3 += v14.chance
				end
			end

			setText(coins, "Chance", percent(total)) -- inferred equivalent call
			setText(items, "Chance", percent(total3)) -- inferred equivalent call
			local visible

			if total2 > 0 and items ~= nil then
				visible = items:IsA("GuiObject")
			else
				visible = false
			end

			if visible and not v12 then
				local cards = items:Clone()
				cards.Name = "Cards"
				setText(cards, "PrizeName", v3.name) -- inferred equivalent call
				setText(cards, "Detail", v3.detail) -- inferred equivalent call
				local bar = cards:FindFirstChild("Bar")

				if bar and bar:IsA("GuiObject") then
					bar.BackgroundColor3 = v3.tint
				end

				local picture = cards:FindFirstChild("Picture")

				if picture and picture:IsA("GuiObject") then
					for _, viewportFrame in picture:GetChildren() do
						if viewportFrame:IsA("ViewportFrame") then
							viewportFrame:Destroy()
						end
					end

					local v14 = v2 and v2.card(v3.picture)

					if v14 then
						for _, child in v14:GetChildren() do
							if not (child.Name == "Player" or child.Name == "Info" or child.Name == "NameBar" or child.Name == "Totals" or child.Name == "Tier" or child.Name == "Fx" or child.Name == "Shine") then
								continue
							end

							child:Destroy()
						end

						v14.ZIndex = 3
						v2.fit(v14, picture)
					end
				end

				cards.Parent = items.Parent
				v12 = cards
			end

			if v12 then
				v12.Visible = visible
				setText(v12, "Chance", percent(total2)) -- inferred equivalent call
			end

			for k, guiObject2 in { coins, items, v12 } do
				if not (guiObject2 and guiObject2:IsA("GuiObject")) then
					continue
				end

				local v14 = v11[guiObject2]

				if visible then
					guiObject2.Position = UDim2.fromScale(0, (k - 1) * 0.35)
					guiObject2.Size = UDim2.fromScale(1, 0.3)
				elseif v14 then
					local position = v14[1]
					local size = v14[2]
					guiObject2.Position = position
					guiObject2.Size = size
				end
			end

			if tagline and tagline:IsA("TextLabel") then
				local text = if visible then v3.tagline else v10
				tagline.Text = text
			end
		end
		paintOdds()

		if v then
			ReplicatedStorage:GetAttributeChangedSignal(v.ON):Connect(paintOdds)
			ReplicatedStorage:GetAttributeChangedSignal(v.PACKS):Connect(paintOdds)
		end

		local function v13() end
		local v14 = nil
		local flag = false
		local function draw()
			if flag then
				return
			end

			flag = true
			local picture = coins and coins:FindFirstChild("Picture")
			local view2 = picture and picture:FindFirstChild("View")

			if view2 and view2:IsA("ViewportFrame") then
				pcall(coinThumb, view2)
			end

			local picture2 = items and items:FindFirstChild("Picture")
			local view3 = picture2 and picture2:FindFirstChild("View")

			if view3 and view3:IsA("ViewportFrame") then
				local success, result = pcall(itemPacks, view3)

				if success then
					v13 = result
					v13()
				end
			end

			if view then
				v14 = packModel(MatchPack.SKIN.design, MatchPack.SKIN.rarity)

				if v14 then
					v14:PivotTo(CFrame.Angles(0, 3.141592653589793, 0))
					v14.Parent = view
					local parent2 = view
					local camera = parent2:FindFirstChildOfClass("Camera") or Instance.new("Camera")
					camera.FieldOfView = 30
					camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.1, 10.181035), Vector3.new(0, 0, 0))
					camera.Parent = parent2
					parent2.CurrentCamera = camera
				end
			end
		end

		local gamepadCursor = script.Parent:FindFirstChild("GamepadCursor")
		local result

		if gamepadCursor and gamepadCursor:IsA("ModuleScript") then
			local success
			success, result = pcall(require, gamepadCursor)

			if not success or type(result) ~= "table" then
				result = nil
			end
		end

		if result and type(result.addMenu) == "function" then
			pcall(result.addMenu, guiObject)
		end

		local flag2 = false
		local count = 0
		local function paintOpen() -- 3 equivalent calls inferred from this helper
			if not (fill and label) then
				return
			end

			local backgroundColor = if flag2 then color2 else color
			fill.BackgroundColor3 = backgroundColor
			label.Text = flag2 and "OPENING..." or "OPEN"
		end
		local function press()
			if not flag2 and v6:isOpen() and waitingPack() then -- inferred equivalent call
				flag2 = true
				count += 1
				local v15 = count
				paintOpen() -- inferred equivalent call
				Net:RemoteEvent(MatchPack.OPEN):FireServer()
				task.delay(10, function()
					if flag2 and count == v15 then
						flag2 = false

						if fill then
							if not label then
								return
							end

							local backgroundColor

							if flag2 then
								backgroundColor = color2
							else
								backgroundColor = color
							end

							fill.BackgroundColor3 = backgroundColor
							label.Text = flag2 and "OPENING..." or "OPEN"
						end
					end
				end)
			end
		end

		if open then
			Button.bind(open, { onActivated = press })
		end

		Net:Connect(MatchPack.OPENED, function(data)
			flag2 = false
			paintOpen() -- inferred equivalent call

			if type(data) ~= "table" or type(data.results) ~= "table" then
				return
			end

			v6:close()
			local packOpening = script.Parent:FindFirstChild("PackOpening")
			local result2

			if packOpening and packOpening:IsA("ModuleScript") then
				local success
				success, result2 = pcall(require, packOpening)

				if not success or type(result2) ~= "table" then
					result2 = nil
				end
			end

			local v15

			if result2 and result2.play then
				v15 = pcall(result2.play, {
					pack = data.pack,
					skin = data.skin,
					results = data.results
				})
			else
				v15 = false
			end

			if not v15 then
				local result3 = data.results[1]
				Alert.show(
					(not result3 or result3.kind ~= "Coins") and "NEW ITEM IN YOUR LOCKER" or "+" .. commas(tonumber(result3.coins) or 0) .. " COINS", -- inferred equivalent call
					4
				)
			end
		end)

		local position = matchSummary.Position
		local v15 = nil
		local v16 = not matchSummary.Visible and -1e999 or os.clock()
		local v17 = nil
		local v18 = nil
		local function slide(instance, position2: UDim2, flag3: boolean, object)
			if object then
				object:Cancel()
			end

			if not flag3 or not instance.Visible or instance.Position == position2 then
				instance.Position = position2
				return nil
			end

			local tween = TweenService:Create(instance, tweenInfo, { Position = position2 })
			tween:Play()
			return tween
		end

		local function place(flag3: boolean, flag4: boolean)
			local absoluteSize = gameUI.AbsoluteSize

			if absoluteSize.X < 1 or absoluteSize.Y < 1 then
				return
			end

			local v19 = natural(matchSummary, absoluteSize)
			local uiAspectRatioConstraint = guiObject:FindFirstChildOfClass("UIAspectRatioConstraint")
			local v20 = not (uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > 0) and 0.5
				or uiAspectRatioConstraint.AspectRatio
			local v21 = v19.Y * 0.025
			local v22 = v19.Y * 1
			local v23 = v22 * v20
			local v24 = absoluteSize.X * 0.976 - v19.X - v21

			if v24 < v23 then
				v23 = math.max(v24, absoluteSize.X * 0.12)
				v22 = v23 / v20
			end

			guiObject.AnchorPoint = Vector2.new(0.5, 0.5)
			guiObject.Size = UDim2.fromScale(v23 / absoluteSize.X, v22 / absoluteSize.Y)

			local v25 = position.X.Scale * absoluteSize.X + position.X.Offset + (0.5 - matchSummary.AnchorPoint.X) * v19.X
			local v26 = position.Y.Scale * absoluteSize.Y + position.Y.Offset + (0.5 - matchSummary.AnchorPoint.Y) * v19.Y

			if flag3 then
				local v27 = v25 - (v19.X + v21 + v23) / 2
				local v28 = v27 + v19.X / 2 - v25
				v15 = slide(
					matchSummary,
					UDim2.new(
						position.X.Scale + v28 / absoluteSize.X,
						position.X.Offset,
						position.Y.Scale,
						position.Y.Offset
					),
					flag4,
					v15
				)
				v17 = slide(
					guiObject,
					UDim2.fromScale((v27 + v19.X + v21 + v23 / 2) / absoluteSize.X, v26 / absoluteSize.Y),
					flag4,
					v17
				)
			else
				v15 = slide(matchSummary, position, flag4, v15)
				v17 = slide(guiObject, UDim2.fromScale(v25 / absoluteSize.X, v26 / absoluteSize.Y), flag4, v17)
			end

			v18 = flag3
		end

		local v19 = nil
		local function hidden(): boolean
			if LocalPlayer:GetAttribute("InTutorial") == true then
				return true
			end

			if not ((not onTeam() or matchSummary.Visible) and not parent:FindFirstChild("FullTimeLoading")) then -- inferred equivalent call
				return true
			end

			for _, childName in v4 do
				local guiObject2 = gameUI:FindFirstChild(childName)

				if guiObject2 and guiObject2:IsA("GuiObject") and guiObject2.Visible then
					return true
				end
			end

			local packOpening = script.Parent:FindFirstChild("PackOpening")
			local result2

			if packOpening and packOpening:IsA("ModuleScript") then
				local success
				success, result2 = pcall(require, packOpening)

				if not success or type(result2) ~= "table" then
					result2 = nil
				end
			end

			return result2 ~= nil and type(result2.isOpen) == "function" and result2.isOpen() == true
		end

		local function wanted() -- 1 equivalent call inferred from this helper
			if flag2 then
				return v6:isOpen(), matchSummary.Visible
			end

			if waitingPack() and matchSummary.Visible and not hidden() then -- inferred equivalent call
				return true, true
			end

			return false, false
		end

		local function update()
			local v20, v21 = wanted() -- inferred equivalent call

			if v20 then
				if v6:isOpen() then
					if v18 ~= v21 and not flag2 then
						place(v21, true)
					end
				else
					draw()
					paintOpen() -- inferred equivalent call
					place(v21, v21 and os.clock() - v16 > 0.25)
					v6:open()
					local attribute = waitingPack() -- inferred equivalent call

					if attribute and v19 ~= attribute then
						v19 = attribute
						pcall(function()
							Net:RemoteEvent(MatchPack.OFFERED):FireServer()
						end)
					end
				end
			else
				if v6:isOpen() then
					v6:close()
				end

				if v18 then
					v15 = slide(matchSummary, position, true, v15)
				end

				v18 = nil
			end
		end

		LocalPlayer:GetAttributeChangedSignal(MatchPack.READY):Connect(update)
		matchSummary:GetPropertyChangedSignal("Visible"):Connect(function()
			if matchSummary.Visible then
				v16 = os.clock()
			end

			update()
		end)
		gameUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if v18 ~= nil then
				place(v18, false)
			end
		end)
		task.spawn(function()
			while true do
				task.wait(0.1)
				update()
			end
		end)

		local total = 0
		local v20 = 0
		RunService.RenderStepped:Connect(function(dt: number)
			if not guiObject.Visible then
				return
			end

			total += dt

			if v14 then
				local v21 = total / 5 * 2 * 3.141592653589793
				v14:PivotTo(CFrame.new(0, math.sin(v21 * 2) * 0.12, 0) * CFrame.Angles(
					math.sin(v21) * 0.06,
					3.141592653589793 + math.sin(v21) * 0.55,
					0
				))
			end

			if total - v20 >= 1.4 then
				v20 = total
				v13()
			end
		end)
	end
}