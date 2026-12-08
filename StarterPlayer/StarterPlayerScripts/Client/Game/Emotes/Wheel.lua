local AssetService = game:GetService("AssetService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Emotes = require((Shared:WaitForChild("Game"):WaitForChild("Emotes")))
local Shop = require((Shared:WaitForChild("Game"):WaitForChild("Shop")))
local TweenUtil = require(Shared:WaitForChild("TweenUtil"))
local parent = script.Parent.Parent
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local TopbarPlus = require((Client:WaitForChild("TopbarPlus")))
local GameCamera = require((parent:WaitForChild("GameCamera")))
local Button = require((parent:WaitForChild("UI"):WaitForChild("Button")))
local Playback = require((script.Parent:WaitForChild("Playback")))
local Thumbs = require((script.Parent:WaitForChild("Thumbs")))

local LocalPlayer = Players.LocalPlayer

local tweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local udim = UDim2.fromScale(0.975, 0.55)
local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("2bffac")
local color3 = Color3.fromHex("fff9eb")
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)

local color4 = Color3.new(0.5, 0.5, 0.5)

local vector2 = Vector2.new(1.9, 0.26)

local vector2_2 = Vector2.new(0.96, 0.3)

local v = { 0.18, 0.34 }

local v2 = Emotes.SLOTS // 2 + 1
local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("FFF0A8")),
	ColorSequenceKeypoint.new(0.45, Color3.fromHex("FFD84D")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("F4AE17"))
})

local color5 = Color3.fromHex("FFD84D")
local v3 = { 0.42, 0.62 }

local v4 = nil

local function drawWedge(p, p2: number, p3)
	local v5 = p3 or v
	local success, result = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.new(512, 512) })
	end)

	if not (success and result) then
		return false
	end

	local slots = Emotes.SLOTS
	local v6 = 3.141592653589793 / slots
	local v7 = p2 + 0.004

	local buf = buffer.create(1048576)

	local v8 = math.ceil((math.sin(v6) * 0.497 + 0.00390625) * 512)
	local v9 = math.max(0, 256 - v8)
	local v10 = math.min(511, v8 + 256)

	for i = 0, math.min(511, (math.ceil((0.5 - v7 * math.cos(v6) + 0.00390625) * 512))) do
		local v11 = 0.5 - (i + 0.5) * 0.001953125

		for j = v9, v10 do
			local v12 = (j + 0.5) * 0.001953125 - 0.5
			local v13 = math.sqrt(v12 * v12 + v11 * v11)
			local v14 = v13 * math.sin(v6 - math.abs((math.atan2(v12, v11))))
			local v15 = math.min(v14, v13 - v7, 0.497 - v13) * 512

			if not (v15 > -1) then
				continue
			end

			local v16 = math.clamp(v15 + 0.5, 0, 1)
			local v17 = math.clamp(1 - math.min(v14, 0.497 - v13) * 512 / 2.4, 0, 1)
			local v18 = v5[1] + (v5[2] - v5[1]) * math.clamp((v13 - v7) / (0.497 - v7), 0, 1)
			local v19 = math.floor(v16 * (v18 + (0.9 - v18) * v17) * 255 + 0.5)
			buffer.writeu32(buf, (i * 512 + j) * 4, v19 * 16777216 + 16777215)
		end
	end

	local v11 = pcall(function()
		result:WritePixelsBuffer(Vector2.zero, Vector2.new(512, 512), buf)
		p.ImageContent = Content.fromObject(result)
	end)

	if not v11 then
		result:Destroy()
	end

	return v11
end

local Wheel = {}

function Wheel.start(p)
	local emoteWheel = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI"):WaitForChild("EmoteWheel", 30)

	if not emoteWheel then
		warn("[Emotes] no GameUI.EmoteWheel: the emote wheel can't open")
		return
	end

	local center = emoteWheel:FindFirstChild("Center")
	local title = center and center:FindFirstChild("Title")
	local hint = center and center:FindFirstChild("Hint")
	local uiScale = emoteWheel:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", emoteWheel)

	local highlight = emoteWheel:FindFirstChild("Highlight")

	if highlight and not highlight:IsA("ImageLabel") then
		highlight = nil
	end

	local v5

	if highlight then
		v5 = highlight.ImageColor3
	else
		v5 = color2
	end

	local v6 = 0

	if highlight then
		highlight.Visible = false

		if not drawWedge(highlight, not center and 0.17 or center.Size.X.Scale / 2) then
			highlight = nil
		end
	end

	local offerWedge

	if highlight then
		offerWedge = highlight:Clone()
		offerWedge.Name = "OfferWedge"

		if not drawWedge(offerWedge, not center and 0.17 or center.Size.X.Scale / 2, v3) then
			offerWedge.ImageContent = highlight.ImageContent
		end

		offerWedge.ImageColor3 = Color3.new(1, 1, 1)
		offerWedge.Visible = false
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = colorSequence
		uiGradient.Rotation = 90
		uiGradient.Parent = offerWedge
		offerWedge.Parent = emoteWheel
	else
		offerWedge = nil
	end

	local v7 = {}

	for i = 1, Emotes.SLOTS do
		v7[i] = emoteWheel:WaitForChild("Slot" .. i)
	end

	local flag = false
	local lastTime = 0
	local v8 = nil
	local v9 = false
	local v10 = nil
	local locker = parent:FindFirstChild("Locker")
	local module

	if locker and locker:IsA("ModuleScript") then
		module = require(locker)
	else
		module = nil
	end

	local v11 = nil
	local v12 = nil

	local clone = table.clone(p.wheel)
	local v13 = {
		position = emoteWheel.Position,
		anchor = emoteWheel.AnchorPoint,
		size = emoteWheel.Size
	}
	local glow = v7[1]:FindFirstChild("Glow")
	local v14

	if glow and glow:IsA("GuiObject") then
		v14 = glow.BackgroundColor3
	else
		v14 = color2
	end

	local v15 = nil
	local v16 = nil
	local v17 = nil
	local v18 = 0
	local v19 = nil

	local v20 = nil
	local v21 = 0
	local lastTime2 = 0

	local v22 = nil

	local v23 = nil
	local count = 0

	local function showPrice(parent2, offer)
		if parent2 and offer then
			if offerWedge then
				offerWedge.Rotation = ((table.find(v7, parent2) or 1) - 1) * 360 / Emotes.SLOTS
				offerWedge.Visible = true
			end

			if not v15 then
				local price = Instance.new("Frame")
				price.Name = "Price"
				price.AnchorPoint = Vector2.new(0.5, 0.5)
				price.Position = UDim2.fromScale(0.5, 1.37)
				price.Size = UDim2.fromScale(vector2_2.X, vector2_2.Y)
				price.BackgroundColor3 = color2
				price.BorderSizePixel = 0
				price.ZIndex = 27
				local uiStroke = Instance.new("UIStroke")
				uiStroke.Color = color
				uiStroke.Thickness = 2
				uiStroke.Parent = price
				local icon = Instance.new("ImageLabel")
				icon.Name = "Icon"
				icon.BackgroundTransparency = 1
				icon.AnchorPoint = Vector2.new(0, 0.5)
				icon.Position = UDim2.fromScale(0.1, 0.5)
				icon.Size = UDim2.fromScale(0.24, 0.66)
				icon.Image = "rbxasset://textures/ui/common/robux.png"
				icon.ImageColor3 = color
				icon.ScaleType = Enum.ScaleType.Fit
				icon.ZIndex = 28
				icon.Parent = price
				local amount = Instance.new("TextLabel")
				amount.Name = "Amount"
				amount.BackgroundTransparency = 1
				amount.AnchorPoint = Vector2.new(0, 0.5)
				amount.Position = UDim2.fromScale(0.36, 0.5)
				amount.Size = UDim2.fromScale(0.56, 0.74)
				amount.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
				amount.TextScaled = true
				amount.TextColor3 = color
				amount.TextXAlignment = Enum.TextXAlignment.Left
				amount.Text = ""
				amount.ZIndex = 28
				amount.Parent = price
				v15 = price
				v16 = amount
			end

			local v24 = v15
			v24.Parent = parent2
			v24.Visible = true

			if not v19 then
				local offerName = Instance.new("TextLabel")
				offerName.Name = "OfferName"
				offerName.BackgroundTransparency = 1
				offerName.AnchorPoint = Vector2.new(0.5, 0.5)
				local fontFace

				if title then
					fontFace = title.FontFace
				else
					fontFace = rbxassetfontsfamiliesRobotoCondensedjson
				end

				offerName.FontFace = fontFace
				offerName.TextScaled = true
				offerName.TextColor3 = color3
				offerName.Text = ""
				offerName.ZIndex = 29
				local uiStroke = Instance.new("UIStroke")
				uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
				uiStroke.Color = color
				uiStroke.Thickness = 1.5
				uiStroke.Transparency = 0.25
				uiStroke.Parent = offerName
				v19 = offerName
			end

			local position = parent2.Position
			local size = parent2.Size
			local anchorPoint = parent2.AnchorPoint
			local v25 = v19
			v25.Size = UDim2.new(
				size.X.Scale * vector2.X,
				size.X.Offset * vector2.X,
				size.Y.Scale * vector2.Y,
				size.Y.Offset * vector2.Y
			)
			v25.Position = UDim2.new(
				position.X.Scale + (0.5 - anchorPoint.X) * size.X.Scale,
				position.X.Offset + (0.5 - anchorPoint.X) * size.X.Offset,
				position.Y.Scale + (1 - anchorPoint.Y) * size.Y.Scale,
				position.Y.Offset + (1 - anchorPoint.Y) * size.Y.Offset
			)

			v25.Parent = parent2.Parent
			v25.Visible = true
			v25.Text = string.upper(Emotes.label(offer.name))
			local productId = offer.productId

			if productId ~= v18 then
				if v17 then
					v17()
					v17 = nil
				end

				v18 = productId
				local prices = parent:FindFirstChild("Prices")
				local module2

				if prices and prices:IsA("ModuleScript") then
					module2 = require(prices)
				else
					module2 = nil
				end

				if module2 then
					v17 = module2.watch(productId, function()
						if v16 and v18 == productId then
							v16.Text = module2.text(productId)
						end
					end)
				elseif v16 then
					v16.Text = ""
				end
			end
		else
			if v15 then
				v15.Visible = false
			end

			if v19 then
				v19.Visible = false
			end

			if offerWedge then
				offerWedge.Visible = false
			end
		end
	end

	local function refresh()
		Thumbs.refreshColors()

		local offer = v11 and v11.offer
		v12 = nil
		clone = table.clone(p.wheel)
		local index = offer and not table.find(p.wheel, offer.name) and table.find(p.wheel, "")

		if index then
			v12 = v2
			clone[index] = p.wheel[v2] or ""
			clone[v2] = ""
		end

		for k, v24 in v7 do
			local v25

			if k == v12 then
				v25 = offer.name
			else
				v25 = clone[k] or ""
			end

			local view = v24:FindFirstChild("View", true)

			if view and view:IsA("ViewportFrame") then
				Thumbs.show(view, v25)
			end

			local empty = v24:FindFirstChild("Empty", true)

			if empty and empty:IsA("GuiObject") then
				empty.Visible = v25 == ""
			end
		end

		local name

		if v12 then
			name = offer.name
		end

		if name ~= v20 then
			v20 = name
			v21 = os.clock() + 1
		end

		local v24

		if v12 then
			v24 = v7[v12]
		end

		showPrice(v24, offer)
	end

	local function offerLockedNow(): boolean -- 1 equivalent call inferred from this helper
		return v12 ~= nil and os.clock() < v21
	end

	local function refuseOf(p2: string?) -- 3 equivalent calls inferred from this helper
		if v11 then
			return v11.refuse(p2)
		end

		return Playback.refuse(p2)
	end

	local function showHover()
		lastTime2 = os.clock()
		local offer = v11 and v11.offer
		local v24

		if v8 == nil then
			v24 = false
		else
			v24 = v8 == v12
		end

		local v25

		if v24 then
			v25 = offer.name
		else
			v25 = v8 and clone[v8] or ""
		end

		local text = refuseOf(nil) -- inferred equivalent call
		v22 = text ~= nil
		local v26

		if v12 and offer then
			v26 = Shop.rarity(offer.rarity)
		end

		for k, v27 in v7 do
			local v28 = k == v12
			local glow2 = v27:FindFirstChild("Glow")

			if glow2 and glow2:IsA("GuiObject") then
				local visible

				if v28 then
					visible = v28
				elseif k == v8 then
					visible = (clone[k] or "") ~= ""
				else
					visible = false
				end

				glow2.Visible = visible
				local backgroundColor

				if v28 and v26 then
					backgroundColor = v26.color
				else
					backgroundColor = v14
				end

				glow2.BackgroundColor3 = backgroundColor
			end

			local view = v27:FindFirstChild("View", true)

			if not (view and view:IsA("ViewportFrame")) then
				continue
			end

			local imageColor

			if text and not v28 then
				imageColor = color4
			else
				imageColor = Color3.new(1, 1, 1)
			end

			view.ImageColor3 = imageColor
		end

		if highlight then
			local visible

			if v8 == nil then
				visible = false
			else
				visible = v24 or (clone[v8] or "") ~= ""
			end

			if visible then
				local rotation = (v8 - 1) * 360 / Emotes.SLOTS

				if not highlight.Visible then
					highlight.Rotation = rotation
				end

				v6 = rotation
				local v27 = highlight
				local imageColor = if v24 then color5 else v5
				v27.ImageColor3 = imageColor
			end

			highlight.Visible = visible
		end

		if title then
			local text2

			if v25 == "" then
				text2 = v11 and "CELEBRATE" or "EMOTES"
			else
				text2 = string.upper(Emotes.label(v25))
			end

			title.Text = text2
		end

		if hint then
			if v24 then
				hint.Text = string.upper((tostring(offer.rarity)))
				return
			end

			if not text then
				local v27

				if v25 ~= "" then
					v27 = refuseOf(v25) -- inferred equivalent call
				end

				text = v27
					or UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "TAP ONE TO PLAY"
					or "PICK ONE TO PLAY"
			end

			hint.Text = text
		end
	end

	local emoteWheelMenu = InputActions.new("EmoteWheelMenu", {
		Priority = 300,
		Sink = true,
		Enabled = false
	})

	local function goHome() -- 2 equivalent calls inferred from this helper
		if v15 then
			v15.Visible = false
		end

		if v19 then
			v19.Visible = false
		end

		if offerWedge then
			offerWedge.Visible = false
		end

		local position = v13.position
		local anchor = v13.anchor
		local size = v13.size
		emoteWheel.Position = position
		emoteWheel.AnchorPoint = anchor
		emoteWheel.Size = size
	end

	local function endFade()
		local v24 = v23

		if not v24 then
			return
		end

		v23 = nil
		count += 1
		emoteWheel.Visible = false

		for k, v25 in v24 do
			for k2, v26 in v25 do
				k[k2] = v26
			end
		end

		uiScale.Scale = 1
		goHome() -- inferred equivalent call
	end

	local function fadeOut(value: number)
		endFade()
		local v24 = {}
		local function keep(instance)
			local v25

			if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
				v25 = { "BackgroundTransparency", "TextTransparency", "TextStrokeTransparency" }
			elseif instance:IsA("ImageLabel") or instance:IsA("ImageButton") or instance:IsA("ViewportFrame") then
				v25 = { "BackgroundTransparency", "ImageTransparency" }
			elseif instance:IsA("GuiObject") then
				v25 = { "BackgroundTransparency" }
			elseif instance:IsA("UIStroke") then
				v25 = { "Transparency" }
			else
				v25 = nil
			end

			if v25 then
				local v26 = {}

				for _, v27 in v25 do
					v26[v27] = instance[v27]
				end

				v24[instance] = v26
			end
		end
		keep(emoteWheel)

		for _, descendant in emoteWheel:GetDescendants() do
			keep(descendant)
		end

		v23 = v24
		count += 1
		local v25 = count
		local lastTime3 = os.clock()
		local scale = uiScale.Scale
		task.spawn(function()
			while count == v25 do
				local v26 = math.clamp((os.clock() - lastTime3) / math.max(value, 0.001), 0, 1)
				local v27 = 1 - (1 - v26) * (1 - v26)

				for k, v28 in v24 do
					for k2, v29 in v28 do
						k[k2] = v29 + (1 - v29) * v27
					end
				end

				uiScale.Scale = scale + (0.92 - scale) * v27

				if v26 >= 1 then
					break
				end

				RunService.RenderStepped:Wait()
			end

			if count == v25 then
				endFade()
			end
		end)
	end

	local function openWheel()
		if flag then
			return
		end

		endFade()
		flag = true
		lastTime = os.clock()
		v8 = nil
		refresh()
		showHover()
		emoteWheel.Visible = true
		uiScale.Scale = 0.85
		TweenUtil.Play(uiScale, tweenInfo, { Scale = 1 })
		emoteWheelMenu:SetEnabled(true)

		v9 = GameCamera.isLocked()

		if v9 then
			GameCamera.setLocked(false)
		end

		if v10 and not v10.isSelected then
			v10:select()
		end
	end
	local function fn(value: number?)
		if not flag then
			return
		end

		flag = false
		emoteWheelMenu:SetEnabled(false)

		if v9 then
			v9 = false
			GameCamera.setLocked(true)
		end

		local selectedObject = GuiService.SelectedObject

		if selectedObject and selectedObject:IsDescendantOf(emoteWheel) then
			GuiService.SelectedObject = nil
		end

		if v10 and v10.isSelected then
			v10:deselect()
		end

		local v24 = v11
		v11 = nil
		v12 = nil
		v20 = nil

		if v24 and type(value) == "number" and value > 0 then
			fadeOut(value)
		else
			emoteWheel.Visible = false

			if v24 then
				goHome() -- inferred equivalent call
			end
		end

		if v24 then
			v24.closed()
		end
	end

	local function pick(p2: number?)
		if not flag then
			return
		end

		if v11 and p2 ~= nil and p2 == v12 then
			if offerLockedNow() then -- inferred equivalent call
				return
			end

			v11.buy(v11.offer)
		else
			local v24

			if p2 then
				v24 = clone[p2]
			end

			if not v24 or v24 == "" then
				return
			end

			local preview = module and module.preview

			if v11 then
				if v11.play(v24) then
					fn()
					return
				end

				v8 = p2
				showHover()
			elseif preview then
				Playback.preview(preview, v24)
				fn()
			else
				if Playback.playOwn(v24) then
					fn()
					return
				end

				v8 = p2
				showHover()
			end
		end
	end

	for k, v24 in v7 do
		Button.bind(v24, {
			onActivated = function()
				pick(k)
			end
		})
	end

	local function slotAt(vector2_3: Vector2) -- 2 equivalent calls inferred from this helper
		local v24 = math.atan2(vector2_3.X, -vector2_3.Y)
		local v25 = 6.283185307179586 / Emotes.SLOTS
		return math.floor((v24 + v25 / 2) % 6.283185307179586 / v25) + 1
	end

	local v24 = emoteWheelMenu:Bind("EmoteAim", {
		Type = Enum.InputActionType.Direction2D,
		Bindings = {
			{ KeyCode = Enum.KeyCode.Thumbstick1 }
		}
	})

	RunService.RenderStepped:Connect(function(dt: number)
		if not flag then
			return
		end

		if highlight and highlight.Visible and highlight.Rotation ~= v6 then
			local v25 = (v6 - highlight.Rotation + 180) % 360 - 180
			local v26 = highlight
			local rotation

			if math.abs(v25) < 0.2 then
				rotation = v6
			else
				rotation = highlight.Rotation + v25 * (1 - math.exp(-dt / 0.045))
			end

			v26.Rotation = rotation
		end

		local v25 = v8
		local state = v24:GetState()

		if typeof(state) == "Vector2" and state.Magnitude > 0.5 then
			v8 = slotAt(Vector2.new(state.X, -state.Y)) -- inferred equivalent call
		elseif UserInputService.MouseEnabled and not UserInputService:GetLastInputType().Name:find("Gamepad") then
			local v26 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset() - (emoteWheel.AbsolutePosition + emoteWheel.AbsoluteSize / 2)
			local v27

			if v26.Magnitude > emoteWheel.AbsoluteSize.X * 0.17 then
				v27 = slotAt(v26) -- inferred equivalent call
			end

			v8 = v27
		end

		if v8 == v25 and not (os.clock() - lastTime < 0.05 or v11 and os.clock() - lastTime2 > 0.25) then
			if (refuseOf(nil) ~= nil) ~= v22 then -- inferred equivalent call
				showHover()
			end
		else
			showHover()
		end
	end)

	emoteWheelMenu:Bind("EmoteClick", {
		Bindings = { Enum.KeyCode.MouseLeftButton },
		Pressed = function()
			if (UserInputService:GetMouseLocation() - GuiService:GetGuiInset() - (emoteWheel.AbsolutePosition + emoteWheel.AbsoluteSize / 2)).Magnitude > emoteWheel.AbsoluteSize.X / 2 then
				fn()
			end
		end
	})

	emoteWheelMenu:Bind("EmotePick", {
		Bindings = { Enum.KeyCode.ButtonA },
		Pressed = function()
			pick(v8)
		end
	})

	emoteWheelMenu:Bind("EmoteClose", {
		Bindings = { Enum.KeyCode.ButtonB },
		Pressed = function()
			fn()
		end
	})

	InputActions.new("Emote", { Priority = 100 }):Bind("EmoteWheel", {
		Bindings = { Enum.KeyCode.V, Enum.KeyCode.DPadDown },
		Pressed = function()
			if flag then
				fn()
			else
				openWheel()
			end
		end,
		Released = function()
			if flag and os.clock() - lastTime > 0.3 and v8 then
				pick(v8)
			end
		end
	})

	v10 = TopbarPlus.new()
	v10:setName("Emotes")
	v10:setLabel("Emotes")
	v10:setOrder(2)
	v10.selected:Connect(openWheel)
	v10.deselected:Connect(fn)

	p.changed:Connect(function()
		if flag then
			refresh()
			showHover()
		end
	end)
	LocalPlayer:GetAttributeChangedSignal(Emotes.CAN):Connect(function()
		if flag then
			showHover()
		end
	end)

	LocalPlayer.CharacterAdded:Connect(fn)

	v4 = {
		celebrate = function(p2)
			if flag then
				fn()
			end

			endFade()
			v11 = p2
			emoteWheel.AnchorPoint = Vector2.new(1, 0.5)
			emoteWheel.Position = udim
			emoteWheel.Size = UDim2.fromScale(0.46, 0.46)
			openWheel()
		end,
		uncelebrate = function(p2: number?)
			if v11 then
				fn(p2)
			end
		end,
		setOffer = function(offer)
			if v11 then
				v11.offer = offer

				if flag then
					refresh()
					showHover()
				end
			end
		end,
		has = function(p2: string): boolean
			return table.find(p.wheel, p2) ~= nil
		end
	}
end

function Wheel.celebrate(p): boolean
	if not v4 then
		return false
	end

	v4.celebrate(p)
	return true
end

function Wheel.uncelebrate(p: number?)
	if v4 then
		v4.uncelebrate(p)
	end
end

function Wheel.setOffer(p)
	if v4 then
		v4.setOffer(p)
	end
end

function Wheel.has(p: string)
	return v4 ~= nil and v4.has(p)
end

return Wheel