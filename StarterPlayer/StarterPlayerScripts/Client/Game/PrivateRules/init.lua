local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalizationService = game:GetService("LocalizationService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer

local PrivateRules = {
	STATE_WAIT = 90,
	TAP_GAP = 0.25,
	SURE_TIME = 3,
	PLAYERS_EVERY = 1,
	SMALL_SCREEN = 560,
	ALERT_ROOM = 0.085,
	EDGE = 0.01,
	MIN_SHARE = 0.66,
	BOTTOM_ROOM = 0.125,
	ALERT_GAP = 0.015,
	HOLD_FIRST = 0.4,
	EDIT_RESEND = 0.8,
	EDIT_LET_GO = 2,
	WIN_SHARE = 0.88,
	WIN_WIDE = 0.75,
	TV_SAFE = 0.05,
	PHONE_EDGE = 8,
	LIST_GAP = 12,
	TITLE_FLOOR = 14,
	SUB_FLOOR = 12,
	SUB_PC = 14,
	FOOT_PC = 13,
	NEAR_FLOOR = 0.95
}

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("FFF0D2")
local color4 = Color3.fromHex("E8DCC0")
local color5 = Color3.fromHex("2BFFAC")
local color6 = Color3.fromHex("5C554A")
local color7 = Color3.fromHex("3D59D9")
local color8 = Color3.fromHex("D93A41")
local color9 = Color3.fromHex("B3261E")
local color10 = Color3.fromHex("FFC94D")
local color11 = Color3.fromHex("8A8274")
local color12 = Color3.fromHex("C9BC9F")

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)

local v = nil
local function clubSides()
	if v ~= nil then
		return v or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage2:FindFirstChild("Shared")
	local Game = Shared and Shared:FindFirstChild("Game")
	local clubSides2 = Game and Game:FindFirstChild("ClubSides")
	local v2

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v2 = require(clubSides2)
	else
		v2 = false
	end

	v = v2

	return v or nil
end

function PrivateRules.OnStart()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
	local proMode = Game:FindFirstChild("ProMode")
	local privatePro = Game:FindFirstChild("PrivatePro")
	local privateRules = Game:FindFirstChild("PrivateRules")

	if not (proMode and privatePro and privateRules) then
		return
	end

	local module = require(proMode)
	local module2 = require(privatePro)

	if not module.isPro() or workspace:GetAttribute(module2.SERVER_ATTR) ~= true then
		return
	end

	local module3 = require(privateRules)
	local child = ReplicatedStorage:WaitForChild(module3.STATE, PrivateRules.STATE_WAIT)
	local remoteEvent = child and child:WaitForChild(module3.REMOTE, 10)

	if not (child and remoteEvent and remoteEvent:IsA("RemoteEvent")) then
		return
	end

	local success, result = pcall(PrivateRules._run, child, remoteEvent, module3, module)

	if not success then
		warn("[PrivateRules] " .. tostring(result))
	end
end

function PrivateRules._run(instance, remote, rules2, p)
	do
		local v2 = script.Parent:WaitForChild("UI")
		local Button = require((v2:WaitForChild("Button")))
		local Window = require((v2:WaitForChild("Window")))
		local Alert = require((v2:WaitForChild("Alert")))
		local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
		local ui = rules2.UI
		local stages = rules2.STAGES

		local extras = type(rules2.extras) ~= "function" and {} or rules2.extras(instance)
		extras.tabbed = extras.teams == true or extras.announce == true

		local v3 = nil
		task.spawn(function()
			local success, result = pcall(function()
				return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
			end)

			if success then
				v3 = result
			end
		end)

		local function tr(p2: string)
			local v4 = v3

			if v4 then
				local success, result = pcall(function()
					return v4:Translate(game, p2)
				end)

				if success and type(result) == "string" and result ~= "" then
					return result
				end
			end

			return p2
		end

		local function setting(key: string) -- 2 equivalent calls inferred from this helper
			return rules2.get(instance, key)
		end

		do
			local function owner() -- 3 equivalent calls inferred from this helper
				local owner2 = instance:GetAttribute("Owner")
				return if type(owner2) == "number" then owner2 else 0
			end
		end

		do
			local function cohosts() -- 4 equivalent calls inferred from this helper
				return rules2.cohosts(instance)
			end
		end

		do
			local function isOwner(): boolean -- 3 equivalent calls inferred from this helper
				return owner() ~= 0 and LocalPlayer.UserId == owner() -- inferred equivalent call
			end
		end

		local function isHost() -- 6 equivalent calls inferred from this helper
			return isOwner() or table.find(cohosts(), LocalPlayer.UserId) ~= nil -- inferred equivalent call
		end

		local function stage() -- 10 equivalent calls inferred from this helper
			local attribute = instance:GetAttribute(rules2.STAGE_ATTR)

			if type(attribute) == "string" then
				return attribute
			end

			return stages.Warmup
		end

		do
			local function countLeft() -- 2 equivalent calls inferred from this helper
				local attribute = instance:GetAttribute(rules2.COUNT_ATTR)

				if type(attribute) == "number" then
					return (math.max(attribute - workspace:GetServerTimeNow(), 0))
				end

				return 0
			end
		end

		local v4 = 0
		local function ask(p2: string, p3, p4) -- 10 equivalent calls inferred from this helper
			local now = os.clock()

			if now - v4 < PrivateRules.TAP_GAP then
				return
			end

			v4 = now
			remote:FireServer(p2, p3, p4)
		end

		local v5 = {}

		local ws = {}
		local function fitStrokes(p2)
			for _, v6 in v5 do
				if not (p2 == nil or v6.top == p2) then
					continue
				end

				local v7 = ws[v6.top]
				local x = v6.top.AbsoluteSize.X
				local y = v6.top.AbsoluteSize.Y
				local s = v6.s
				local thickness

				if v7 and x > 0 then
					thickness = math.max(1, v6.px * x / v7)
				elseif y > 0 then
					thickness = math.max(1, v6.px * y / v6.h)
				else
					thickness = v6.px
				end

				s.Thickness = thickness
			end
		end
		local function stroke(parent, color13: Color3, thickness: number, top, p2: number)
			local uiStroke = Instance.new("UIStroke")
			uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			uiStroke.LineJoinMode = Enum.LineJoinMode.Miter
			uiStroke.Color = color13
			uiStroke.Thickness = thickness
			uiStroke.Parent = parent
			table.insert(v5, { s = uiStroke, px = thickness, top = top, h = p2 })
			return uiStroke
		end

		local v6 = {}
		local v7 = false
		local function fitCaps(p2)
			for _, v8 in v6 do
				if not (p2 == nil or v8.top == p2) then
					continue
				end

				local v9 = ws[v8.top]
				local x = v8.top.AbsoluteSize.X

				if not (v9 and x > 0) then
					continue
				end

				local pc

				if v7 then
					pc = v8.pc
				end

				local v10 = pc or v8.size
				v8.c.MaxTextSize = not v10 and 100
					or math.clamp(math.floor(v10 * x / v9 + 0.5), not pc and 1 or PrivateRules.SUB_FLOOR, 100)
			end
		end
		local function capWrap(parent, size: number, top, pc: number?)
			parent.TextWrapped = true
			parent.TextYAlignment = Enum.TextYAlignment.Top
			local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
			uiTextSizeConstraint.MaxTextSize = math.max(1, ((math.floor)(size)))
			uiTextSizeConstraint.Parent = parent
			table.insert(v6, { c = uiTextSizeConstraint, size = size, pc = pc, top = top })
			fitCaps(top)
		end

		local function subtext(parent, pc: number, top)
			if not parent then
				return
			end

			local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
			uiTextSizeConstraint.MaxTextSize = 100
			uiTextSizeConstraint.Parent = parent
			table.insert(v6, { c = uiTextSizeConstraint, pc = pc, top = top })
			fitCaps(top)
		end

		local function place(p2, p3, p4: number, p5: number, p6: number, p7: number) -- 7 equivalent calls inferred from this helper
			p2.Position = UDim2.fromScale(p4 / p3.w, p5 / p3.h)
			p2.Size = UDim2.fromScale(p6 / p3.w, p7 / p3.h)
		end

		local function placeMid(p2, p3, p4: number, p5: number, p6: number, p7: number)
			p2.AnchorPoint = Vector2.new(0.5, 0.5)
			p2.Position = UDim2.fromScale((p4 + p6 / 2) / p3.w, (p5 + p7 / 2) / p3.h)
			p2.Size = UDim2.fromScale(p6 / p3.w, p7 / p3.h)
		end

		local v8 = {}
		local function onPC(guiObject, p2, p3: number, p4: number, p5: number, p6: number)
			if not (guiObject and guiObject:IsA("GuiObject")) then
				return
			end

			local v9 = {
				g = guiObject,
				pos0 = guiObject.Position,
				size0 = guiObject.Size,
				pos = UDim2.fromScale(p3 / p2.w, p4 / p2.h),
				size = UDim2.fromScale(p5 / p2.w, p6 / p2.h)
			}
			table.insert(v8, v9)

			if v7 then
				guiObject.Position = v9.pos
				guiObject.Size = v9.size
			end
		end
		local function fitPC(flag: boolean)
			v7 = flag

			for _, v9 in v8 do
				local g = v9.g
				local position = if flag then v9.pos else v9.pos0
				g.Position = position
				local g2 = v9.g
				local size = if flag then v9.size else v9.size0
				g2.Size = size
			end

			fitCaps(nil)
		end

		local function frame(parent, name: string, p2, p3: number, p4: number, p5: number, p6: number, color13: Color3?) -- 14 equivalent calls inferred from this helper
			local frame2 = Instance.new("Frame")
			frame2.Name = name
			frame2.BorderSizePixel = 0
			frame2.BackgroundColor3 = color13 or color2
			frame2.BackgroundTransparency = color13 and 0 or 1
			place(frame2, p2, p3, p4, p5, p6) -- inferred equivalent call
			frame2.Parent = parent
			return frame2
		end

		local function label(parent, name: string, p2, p3: number, p4: number, p5: number, p6: number, text: string, color13: Color3?, p7, flag: boolean?)
			local textLabel = Instance.new("TextLabel")
			textLabel.Name = name
			textLabel.BackgroundTransparency = 1
			textLabel.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
			textLabel.TextScaled = true
			textLabel.TextColor3 = color13 or color
			textLabel.TextXAlignment = p7 or Enum.TextXAlignment.Left
			textLabel.TextYAlignment = Enum.TextYAlignment.Center
			textLabel.AutoLocalize = flag ~= false
			textLabel.Text = text
			place(textLabel, p2, p3, p4, p5, p6) -- inferred equivalent call
			textLabel.Parent = parent
			return textLabel
		end

		local v9 = {}
		local onPress = {}
		local function bind(p2, onActivated) -- 2 equivalent calls inferred from this helper
			onPress[p2] = onActivated
			v9[p2] = Button.bind(p2, { onActivated = onActivated })
		end
		local function paint(instance2, backgroundColor: Color3, color13: Color3?, color14: Color3?)
			local label2 = instance2:FindFirstChild("Label")
			local uiStroke = instance2:FindFirstChildOfClass("UIStroke")

			if
				instance2.BackgroundColor3 == backgroundColor
				and (not color13 or not label2 or label2.TextColor3 == color13)
				and (not color14 or not uiStroke or uiStroke.Color == color14)
			then
				return
			end

			local v10 = v9[instance2]

			if v10 then
				v10()
			end

			instance2.BackgroundColor3 = backgroundColor

			if color13 and label2 then
				label2.TextColor3 = color13
			end

			local arrow = instance2:FindFirstChild("Arrow")

			if color13 and arrow and arrow:IsA("ImageLabel") then
				arrow.ImageColor3 = color13
			end

			if color14 and uiStroke then
				uiStroke.Color = color14
			end

			local onActivated = onPress[instance2]

			if onActivated then
				v9[instance2] = Button.bind(instance2, { onActivated = onActivated })
			end
		end

		local function button(parent, name: string, p2, p3: number, p4: number, p5: number, p6: number, p7: string, p8: number, color13: Color3, color14: Color3, fn, color15: Color3?, top, p9: number?)
			local textButton = Instance.new("TextButton")
			textButton.Name = name
			textButton.AutoButtonColor = false
			textButton.BorderSizePixel = 0
			textButton.BackgroundColor3 = color13
			textButton.Text = ""
			textButton.Selectable = true
			placeMid(textButton, p2, p3, p4, p5, p6)
			local label_2 = label(
				textButton,
				"Label",
				{ w = p5, h = p6 },
				6,
				(p6 - p8) / 2,
				p5 - 12,
				p8,
				p7,
				color14,
				Enum.TextXAlignment.Center
			)
			label_2.ZIndex = 2

			if color15 and top and p9 then
				stroke(textButton, color15, 2, top, p9)
			end

			textButton.Parent = parent
			bind(textButton, fn) -- inferred equivalent call
			return textButton
		end

		local function arrowIn(parent, rotation: number)
			local label2 = parent:FindFirstChild("Label")
			local arrow = Instance.new("ImageLabel")
			arrow.Name = "Arrow"
			arrow.BackgroundTransparency = 1
			arrow.AnchorPoint = Vector2.new(0.5, 0.5)
			arrow.Position = UDim2.fromScale(0.5, 0.5)
			arrow.Size = UDim2.fromScale(0.64, 0.64)
			arrow.Image = "rbxassetid://71828174823310"
			arrow.ScaleType = Enum.ScaleType.Fit
			local imageColor

			if label2 and label2:IsA("TextLabel") then
				imageColor = label2.TextColor3
			else
				imageColor = color2
			end

			arrow.ImageColor3 = imageColor
			arrow.Rotation = rotation
			arrow.ZIndex = 2
			arrow.Parent = parent

			if label2 and label2:IsA("TextLabel") then
				label2.Text = ""
			end
		end

		local function closeButton(parent, p2, p3: number, p4: number)
			local closeButton2 = Instance.new("ImageButton")
			closeButton2.Name = "CloseButton"
			closeButton2.AutoButtonColor = false
			closeButton2.BorderSizePixel = 0
			closeButton2.BackgroundColor3 = color2
			closeButton2.Image = ""
			placeMid(closeButton2, p2, p3, p4, 36, 36)
			local icon = Instance.new("ImageLabel")
			icon.Name = "Icon"
			icon.BackgroundTransparency = 1
			icon.Image = "rbxassetid://96952392482424"
			icon.ImageColor3 = color
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
			icon.Size = UDim2.fromScale(0.55, 0.55)
			icon.Parent = closeButton2
			closeButton2.Parent = parent
			return closeButton2
		end

		local v10 = {}

		local v11 = {}
		local v12 = false

		do
			local function setFit(data) -- 2 equivalent calls inferred from this helper
				if data.hide then
					data.g.Visible = not v12
				elseif data.pos and data.size then
					local g = data.g
					local position

					if v12 then
						position = data.pos
					else
						position = data.pos0
					end

					g.Position = position
					local g2 = data.g
					local size

					if v12 then
						size = data.size
					else
						size = data.size0
					end

					g2.Size = size
				end
			end
		end

		local function onPhone(guiObject, p2, p3: number?, p4: number?, p5: number?, p6: number?)
			if not (guiObject and guiObject:IsA("GuiObject")) then
				return
			end

			local v13 = {
				g = guiObject,
				hide = p2 == nil,
				pos0 = guiObject.Position,
				size0 = guiObject.Size
			}

			if p2 and p3 and p4 and p5 and p6 then
				v13.pos = UDim2.fromScale(p3 / p2.w, p4 / p2.h)
				v13.size = UDim2.fromScale(p5 / p2.w, p6 / p2.h)
			end

			table.insert(v11, v13)
			setFit(v13) -- inferred equivalent call
		end

		do
			local function fitPhone(flag: boolean)
				v12 = flag

				for _, v13 in v11 do
					setFit(v13) -- inferred equivalent call
				end
			end
		end

		do
			local function alertFoot(p2: number, p3: number)
				local alert = gameUI:FindFirstChild("Alert")

				if not alert or not alert:IsA("GuiObject") or p2 <= 0 then
					return p3 + PrivateRules.ALERT_ROOM
				end

				local v13 = alert:GetAttribute("HomePosition")
				local v14 = alert:GetAttribute("HomeSize")

				if typeof(v13) ~= "UDim2" then
					v13 = alert.Position
				end

				if typeof(v14) ~= "UDim2" then
					v14 = alert.Size
				end

				local v15 = v14.Y.Scale + v14.Y.Offset / p2
				local v16 = math.max(
					v13.Y.Scale + v13.Y.Offset / p2 - alert.AnchorPoint.Y * v15,
					p3 + PrivateRules.ALERT_GAP
				)
				local scoreboard = gameUI.Parent and gameUI.Parent:FindFirstChild("Scoreboard")

				if scoreboard and scoreboard:IsA("ScreenGui") and scoreboard.Enabled then
					local maxValue = -1e999
					local function walk(scoreboard2)
						for _, guiObject in scoreboard2:GetChildren() do
							if not (guiObject:IsA("GuiObject") and guiObject.Visible) then
								continue
							end

							local v17 = (guiObject.AbsolutePosition.Y - gameUI.AbsolutePosition.Y) / p2 + guiObject.AbsoluteSize.Y / p2

							if guiObject.AbsoluteSize.Y > 0 and v17 <= 0.5 then
								maxValue = math.max(maxValue, v17)
							end

							walk(guiObject)
						end
					end
					walk(scoreboard)

					if maxValue > -1e999 then
						v16 = math.max(v16, maxValue + PrivateRules.ALERT_GAP)
					end
				end

				return v16 + v15
			end
		end

		local v13 = {}
		local function layScrolls(p2)
			for _, v14 in v13 do
				if not (p2 == nil or v14.top == p2) then
					continue
				end

				local x = v14.top.AbsoluteSize.X
				local y = v14.top.AbsoluteSize.Y

				if not (x > 0 and y > 0) then
					continue
				end

				local v15 = x / v14.w
				local v16 = math.floor(v14.headH * v15 + 0.5)
				local v17 = math.floor(v14.canvasH * v15 + 0.5)
				v14.head.Size = UDim2.new(1, 0, 0, v16)
				v14.body.Position = UDim2.new(0, 0, 0, v16)
				v14.body.Size = UDim2.new(1, 0, 1, -v16)
				v14.canvas.Size = UDim2.new(1, 0, 0, v17)
				v14.body.CanvasSize = UDim2.new(0, 0, 0, v17)
				local scrollingEnabled = y - v16 + 1 < v17
				v14.body.ScrollingEnabled = scrollingEnabled
				v14.body.ScrollBarThickness = not scrollingEnabled and 0 or math.max(3, (math.floor(6 * v15 + 0.5)))
			end
		end
		local function scroller(parent, p2, h: number)
			local head = Instance.new("Frame")
			head.Name = "Head"
			head.BackgroundTransparency = 1
			head.BorderSizePixel = 0
			head.Size = UDim2.fromScale(1, h / p2.h)
			head.Parent = parent
			local body = Instance.new("ScrollingFrame")
			body.Name = "Body"
			body.BackgroundTransparency = 1
			body.BorderSizePixel = 0
			body.Selectable = false
			body.ScrollingDirection = Enum.ScrollingDirection.Y
			body.ScrollBarImageColor3 = color
			body.ElasticBehavior = Enum.ElasticBehavior.Never
			body.ScrollBarThickness = 0
			body.ScrollingEnabled = false
			body.Position = UDim2.fromScale(0, h / p2.h)
			body.Size = UDim2.fromScale(1, 1 - h / p2.h)
			body.CanvasSize = UDim2.fromScale(0, 0)
			body.Parent = parent
			local canvas = Instance.new("Frame")
			canvas.Name = "Canvas"
			canvas.BackgroundTransparency = 1
			canvas.BorderSizePixel = 0
			canvas.Size = UDim2.fromScale(1, 1)
			canvas.Parent = body
			table.insert(v13, {
				top = parent,
				w = p2.w,
				headH = h,
				canvasH = p2.h - h,
				head = head,
				body = body,
				canvas = canvas
			})
			return head, canvas
		end

		GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
			local selectedObject = GuiService.SelectedObject

			if not selectedObject then
				return
			end

			for _, v14 in v13 do
				if not (v14.body.ScrollingEnabled and selectedObject:IsDescendantOf(v14.body)) then
					continue
				end

				local y = v14.body.AbsoluteSize.Y
				local v15 = selectedObject.AbsolutePosition.Y - v14.body.AbsolutePosition.Y
				local v16 = v15 + selectedObject.AbsoluteSize.Y
				local y2 = v14.body.CanvasPosition.Y

				if v15 < 0 then
					y2 += v15 - 8
				elseif y < v16 then
					y2 += v16 - y + 8
				end

				v14.body.CanvasPosition = Vector2.new(0, (math.max(0, y2)))
			end
		end)

		local function shownOnScreen(guiObject): boolean
			if not guiObject or guiObject.AbsoluteSize.X <= 0 or guiObject.AbsoluteSize.Y <= 0 then
				return false
			end

			while guiObject and guiObject ~= gameUI do
				if guiObject:IsA("GuiObject") and not guiObject.Visible then
					return false
				end

				guiObject = guiObject.Parent
			end

			return guiObject == gameUI
		end

		local function playerListLeft()
			local playerList = gameUI:FindFirstChild("PlayerList")

			if not (playerList and playerList:IsA("GuiObject") and shownOnScreen(playerList)) then
				return nil
			end

			local x = gameUI.AbsolutePosition.X
			local v14 = gameUI.AbsoluteSize.X / 2
			local v15 = nil

			for _, guiObject in playerList:GetDescendants() do
				if not (guiObject:IsA("GuiObject") and guiObject.BackgroundTransparency < 1 and shownOnScreen(guiObject)) then
					continue
				end

				local v16 = guiObject.AbsolutePosition.X - x

				if v14 < v16 and (v15 == nil or v16 < v15) then
					v15 = v16
				end
			end

			return v15
		end

		local function cornerButtons()
			local absolutePosition = gameUI.AbsolutePosition
			local v14 = gameUI.AbsoluteSize.X / 2
			local minValue = 1e999
			local maxValue = -1e999

			for _, childName in { "PrivateRulesButton", "PracticeInviteButton", "ReturnLobbyButton" } do
				local child = gameUI:FindFirstChild(childName)
				local button2 = child and (child:FindFirstChild("Button") or child)

				if not (button2 and button2:IsA("GuiObject") and shownOnScreen(button2) and v14 < button2.AbsolutePosition.X - absolutePosition.X) then
					continue
				end

				minValue = math.min(minValue, button2.AbsolutePosition.X - absolutePosition.X)
				maxValue = math.max(maxValue, button2.AbsolutePosition.Y - absolutePosition.Y + button2.AbsoluteSize.Y)
			end

			if minValue < 1e999 then
				return (Rect.new(minValue, 0, gameUI.AbsoluteSize.X, maxValue))
			end

			return nil
		end

		local function sizeTops()
			local y = gameUI.AbsoluteSize.Y
			local x = gameUI.AbsoluteSize.X

			if y <= 0 or x <= 0 then
				return
			end

			local v14 = y < PrivateRules.SMALL_SCREEN

			local UserInputService = game:GetService("UserInputService")
			local v15 = not (UserInputService.TouchEnabled or GuiService:IsTenFootInterface())
			local v16 = math.clamp(GuiService:GetGuiInset().Y, 0, y * 0.25)
			local v17

			if v14 then
				v17 = PrivateRules.PHONE_EDGE
			else
				v17 = math.max(4, y * PrivateRules.EDGE)
			end

			local v18 = v16 + v17
			local v19 = y - v17
			local v20 = x - v17
			local v21

			if GuiService:IsTenFootInterface() then
				v18 = math.max(v18, y * PrivateRules.TV_SAFE)
				v19 = math.min(v19, y * (1 - PrivateRules.TV_SAFE))
				v21 = math.max(v17, x * PrivateRules.TV_SAFE)
				v20 = math.min(v20, x * (1 - PrivateRules.TV_SAFE))
			else
				v21 = v17
			end

			local topbarStandard

			if not (v14 or not gameUI.Parent) then
				topbarStandard = gameUI.Parent:FindFirstChild("TopbarStandard")
			end

			if topbarStandard and topbarStandard:IsA("ScreenGui") and topbarStandard.Enabled then
				local maxValue = -1e999

				for _, guiObject in topbarStandard:GetDescendants() do
					if not (guiObject.Name == "IconButton" and guiObject:IsA("GuiObject") and guiObject.AbsoluteSize.Y > 0) then
						continue
					end

					local guiObject2 = guiObject
					local flag = true

					while guiObject2 and guiObject2 ~= topbarStandard do
						if guiObject2:IsA("GuiObject") and not guiObject2.Visible then
							flag = false
							break
						end

						guiObject2 = guiObject2.Parent
					end

					if flag then
						maxValue = math.max(
							maxValue,
							guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y - gameUI.AbsolutePosition.Y
						)
					end
				end

				if v18 - v17 < maxValue then
					v18 = math.max(v18, maxValue + v17)
				end
			end

			local spectateBar = gameUI:FindFirstChild("SpectateBar")

			if spectateBar and spectateBar:IsA("GuiObject") and shownOnScreen(spectateBar) then
				v19 = math.min(v19, spectateBar.AbsolutePosition.Y - gameUI.AbsolutePosition.Y - v17)
			end

			local privateServerId

			if gameUI.Parent then
				privateServerId = gameUI.Parent:FindFirstChild("PrivateServerId")
			end

			local chip

			if privateServerId and privateServerId:IsA("ScreenGui") and privateServerId.Enabled then
				chip = privateServerId:FindFirstChild("Chip")
			end

			local v22, v23

			if chip and chip:IsA("GuiObject") and chip.Visible and chip.AbsoluteSize.Y > 0 then
				v22 = chip.AbsolutePosition.Y - gameUI.AbsolutePosition.Y
				v23 = chip.AbsolutePosition.X - gameUI.AbsolutePosition.X + chip.AbsoluteSize.X

				if v14 then
					v19 = math.min(v19, chip.AbsolutePosition.Y - gameUI.AbsolutePosition.Y - v17)
				end
			end

			local halfX = x / 2
			local v24 = math.min(v20 - v21, x * PrivateRules.WIN_WIDE)
			local v25, v26

			if v14 then
				v25 = nil
				v26 = nil
			else
				v26 = playerListLeft()
				v25 = cornerButtons()
			end

			local v27 = 800

			for _, v28 in v10 do
				if v28.f.Name == "PrivateRules" then
					v27 = v28.box.w
				end
			end

			local v28 = 0.5
			local v29 = 1

			for _, v30 in v10 do
				local name = v30.f.Name

				if not (name == "PrivateRules" or name == "PrivateRulesCard") then
					continue
				end

				local v31 = v30.box.w / v30.box.h
				local v32 = v20 - v21
				local v36, v37, v38, v39

				if v14 then
					if name == "PrivateRules" then
						v36 = v20 - v21
					else
						v36 = math.min(v20 - v21, v30.box.w * (v20 - v21) / v27)
					end

					v37 = math.min(v19 - v18, v36 / v31)
					v38 = v18 + (v19 - v18) / 2
					v39 = v14
				else
					local function fit(p2: number, p3: number) -- 4 equivalent calls inferred from this helper
						local v40 = math.max(math.min(v19 - p2, y * PrivateRules.WIN_SHARE), 1)
						local v41 = v40 * v31

						if p3 < v41 then
							v41 = math.max(p3, 1)
							v40 = v41 / v31
						end

						return v41, v40, p2 + (v19 - p2) / 2
					end

					local function clearOfCorner(p2: number)
						local v40, v41, v42 = fit(v18, p2) -- inferred equivalent call

						if not (v25 and halfX + v40 / 2 > v25.Min.X - PrivateRules.LIST_GAP and v42 - v41 / 2 < v25.Max.Y + v17) then
							return v40, v41, v42
						end

						local v43, selected, v45 = fit( -- inferred equivalent call
							v18,
							math.min(p2, 2 * (v25.Min.X - PrivateRules.LIST_GAP - halfX))
						)
						local v46, selected2, v48 = fit(math.max(v18, v25.Max.Y + v17), p2) -- inferred equivalent call

						if selected2 <= selected then
							return v43, selected, v45
						end

						return v46, selected2, v48
					end

					local v40 = v30.box.w * PrivateRules.TITLE_FLOOR / 18
					local function sized()
						local v41, v42, v43

						if name == "PrivateRules" then
							local v44 = v24

							if v26 then
								v44 = math.min(v44, 2 * (v26 - halfX) - 2 * PrivateRules.LIST_GAP)
							end

							v41, v42, v43 = clearOfCorner(v44)

							if v41 < v40 then
								v41, v42, v43 = clearOfCorner(v32)
							end
						else
							v41, v42, v43 = clearOfCorner(v32)
						end

						local v44 = v40 * PrivateRules.NEAR_FLOOR

						if v41 < v44 then
							local v45, v46, v47 = fit(v18, v32) -- inferred equivalent call

							if v41 < v45 then
								v43 = v47
								v42 = v46
								v41 = v45
							end
						end

						if v41 < v44 - 0.5 then
							local v45 = math.min(v40, v32) / v30.box.w
							return v30.box.w * v45, math.min(v19 - v18, v30.box.h * v45), v18 + (v19 - v18) / 2, true
						end

						return v41, v42, v43, false
					end

					v36, v37, v38, v39 = sized()

					if v22 and v23 and halfX - v36 / 2 < v23 + v17 then
						local v41 = v38 + v37 / 2

						if v22 - v17 < v41 then
							local v42 = v19
							local v43 = v22 - v17
							v19 = math.min(v19, v43)
							v36, v37, v38, v39 = sized()
							v19 = v42
						end
					end
				end

				if v30.ratio then
					local ratio = v30.ratio
					local parent

					if not v39 then
						parent = v30.f
					end

					ratio.Parent = parent
				end

				v30.f.Size = UDim2.fromOffset(math.floor(v36 + 0.5), (math.floor(v37 + 0.5)))
				v30.f.Position = UDim2.fromOffset(math.floor(halfX + 0.5), (math.floor(v38 + 0.5)))

				if name ~= "PrivateRules" then
					continue
				end

				v28 = v38 / y
				v29 = v36 / v30.box.w
			end

			for _, v30 in v10 do
				if v30.f.Name ~= "PrivateRulesReset" then
					continue
				end

				local v31 = if v14 then v30.phone else v30.share
				local v32 = math.min(v31, (v19 - v18) / y)
				v30.f.Position = UDim2.fromScale(0.5, v28)
				v30.f.Size = UDim2.fromScale(math.min(0.98, v32 * v30.box.w / v30.box.h * y / x), v32)
			end

			local v30 = v15 and v29 * 16 >= PrivateRules.SUB_FLOOR - 0.05

			if v30 ~= v7 then
				fitPC(v30)
			end

			layScrolls(nil)
			fitCaps(nil)
		end
		local function topFrame(name: string, box, share: number, phone: number, zIndex: number)
			local frame2 = Instance.new("Frame")
			frame2.Name = name
			frame2.BorderSizePixel = 0
			frame2.BackgroundColor3 = color3
			frame2.ZIndex = zIndex
			frame2.Visible = false

			local sink = Instance.new("TextButton")
			sink.Name = "Sink"
			sink.Text = ""
			sink.AutoButtonColor = false
			sink.Selectable = false
			sink.BackgroundTransparency = 1
			sink.Size = UDim2.fromScale(1, 1)
			sink.ZIndex = 0
			sink.Parent = frame2
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = box.w / box.h
			uiAspectRatioConstraint.Parent = frame2
			ws[frame2] = box.w
			stroke(frame2, color2, 2, frame2, box.h)
			frame2:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				fitStrokes(frame2)
				fitCaps(frame2)
				layScrolls(frame2)
			end)
			table.insert(v10, {
				f = frame2,
				box = box,
				share = share,
				phone = phone,
				ratio = uiAspectRatioConstraint
			})
			return frame2
		end

		local function header(parent, p2, p3: number, p4: string, p5: number)
			local parent2 = frame(parent, "Header", p2, 0, 0, p2.w, p3, color) -- inferred equivalent call
			local v14 = label(parent2, "Title", { w = p2.w, h = p3 }, 22, (p3 - p5) / 2, p2.w * 0.55, p5, p4, color2)
			local v15 = label(
				parent2,
				"Tag",
				{ w = p2.w, h = p3 },
				p2.w * 0.45,
				(p3 - 16) / 2,
				p2.w * 0.55 - 60,
				16,
				"",
				color5,
				Enum.TextXAlignment.Right
			)
			closeButton(parent2, { w = p2.w, h = p3 }, p2.w - 12 - 36, (p3 - 36) / 2)
			return v14, v15
		end

		local alert = gameUI:FindFirstChild("Alert")
		v2 = not alert and 10 or alert.ZIndex
		local zIndex = math.clamp(v2 + 2, 6, 60)

		local privateRulesShade = Instance.new("TextButton")
		privateRulesShade.Name = "PrivateRulesShade"
		privateRulesShade.Text = ""
		privateRulesShade.AutoButtonColor = false
		privateRulesShade.Selectable = false
		privateRulesShade.BackgroundColor3 = color
		privateRulesShade.BackgroundTransparency = 0.45
		privateRulesShade.BorderSizePixel = 0
		privateRulesShade.Active = true
		privateRulesShade.Position = UDim2.fromScale(-0.1, -0.1)
		privateRulesShade.Size = UDim2.fromScale(1.2, 1.2)
		privateRulesShade.ZIndex = math.max(1, v2 - 4)
		privateRulesShade.Visible = false
		privateRulesShade.Parent = gameUI

		v2 = { w = 178, h = 40, step = 184, gap = 6 }
		local practiceInviteButton = gameUI:FindFirstChild("PracticeInviteButton")
		local button2 = practiceInviteButton and practiceInviteButton:FindFirstChild("Button")
		local returnLobbyButton = gameUI:FindFirstChild("ReturnLobbyButton")
		local button3 = returnLobbyButton and returnLobbyButton:FindFirstChild("Button")
		local privateRulesButton = Instance.new("Frame")
		privateRulesButton.Name = "PrivateRulesButton"
		privateRulesButton.BackgroundTransparency = 1
		privateRulesButton.BorderSizePixel = 0
		privateRulesButton.ZIndex = not practiceInviteButton and 3 or practiceInviteButton.ZIndex

		privateRulesButton.Position = UDim2.fromScale(0.8364093959731543, 57 / 632)
		privateRulesButton.Size = UDim2.fromScale(89 / 596, 5 / 79)

		do
			local function showsNow(guiObject): boolean
				if not guiObject or guiObject.AbsoluteSize.X <= 0 or guiObject.AbsoluteSize.Y <= 0 then
					return false
				end

				while guiObject and guiObject ~= gameUI do
					if guiObject:IsA("GuiObject") and not guiObject.Visible then
						return false
					end

					guiObject = guiObject.Parent
				end

				return guiObject == gameUI
			end

			do
				local function placeButton()
					local absoluteSize = gameUI.AbsoluteSize

					if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
						return
					end

					local v14 = showsNow(button3)
					local v15

					if showsNow(button2) then
						v15 = practiceInviteButton
					else
						v15 = returnLobbyButton
					end

					if not v15 or v15.AbsoluteSize.X <= 0 or v15.AbsoluteSize.Y <= 0 then
						return
					end

					local absolutePosition = v15.AbsolutePosition
					local absoluteSize2 = v15.AbsoluteSize
					local x = absolutePosition.X

					if v15 ~= practiceInviteButton and v14 then
						x -= absoluteSize2.X * 184 / 178
					end

					local v16 = absolutePosition.Y + absoluteSize2.Y * 46 / 40
					local absolutePosition2 = gameUI.AbsolutePosition
					privateRulesButton.Position = UDim2.fromScale(
						(x - absolutePosition2.X) / absoluteSize.X,
						(v16 - absolutePosition2.Y) / absoluteSize.Y
					)
					privateRulesButton.Size = UDim2.fromScale(
						absoluteSize2.X / absoluteSize.X,
						absoluteSize2.Y / absoluteSize.Y
					)
				end

				do
					local v14 = false
					local function placeSoon()
						if not v14 then
							v14 = true
							task.defer(function()
								v14 = false
								placeButton()
							end)
						end
					end

					for _, v15 in { practiceInviteButton, returnLobbyButton } do
						if not v15 then
							continue
						end

						for _, propertyName in { "Visible", "AbsolutePosition", "AbsoluteSize" } do
							v15:GetPropertyChangedSignal(propertyName):Connect(placeSoon)
						end
					end

					for _, v15 in { button2, button3 } do
						if v15 then
							v15:GetPropertyChangedSignal("Visible"):Connect(placeSoon)
						end
					end

					gameUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeSoon)
				end

				placeButton()
			end

			local playerList = gameUI:FindFirstChild("PlayerList")
			local function clearList()
				if not playerList then
					return
				end

				local rect

				if showsNow(privateRulesButton) then
					local absolutePosition = privateRulesButton.AbsolutePosition
					local absoluteSize = privateRulesButton.AbsoluteSize
					rect = Rect.new(
						absolutePosition.X,
						absolutePosition.Y,
						absolutePosition.X + absoluteSize.X,
						absolutePosition.Y + absoluteSize.Y * 46 / 40
					)
				end

				if playerList:GetAttribute("Clear") ~= rect then
					playerList:SetAttribute("Clear", rect)
				end
			end
			local v14 = false
			local function clearSoon()
				if not v14 then
					v14 = true
					task.defer(function()
						v14 = false
						clearList()
					end)
				end
			end

			for _, propertyName in { "Visible", "AbsolutePosition", "AbsoluteSize" } do
				privateRulesButton:GetPropertyChangedSignal(propertyName):Connect(clearSoon)
			end
		end

		local fn
		local fn2

		v2 = button2 and button2:FindFirstChild("Fill")
		local open = Instance.new("TextButton")
		open.Name = "Open"
		open.AutoButtonColor = false
		open.BorderSizePixel = 0
		local backgroundColor

		if button2 then
			backgroundColor = button2.BackgroundColor3
		else
			backgroundColor = color2
		end

		open.BackgroundColor3 = backgroundColor
		open.Text = ""
		open.AnchorPoint = Vector2.new(0.5, 0.5)
		open.Position = UDim2.fromScale(0.5, 0.5)
		open.Size = UDim2.fromScale(1, 1)
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BorderSizePixel = 0
		fill.BackgroundColor3 = color2
		fill.Position = UDim2.fromScale(0.0085, 0.0375)
		fill.Size = UDim2.fromScale(0.983, 0.925)
		backgroundColor = v2 and v2:FindFirstChildOfClass("UIGradient")

		if backgroundColor then
			v2 = backgroundColor:Clone()
		else
			v2 = Instance.new("UIGradient")
		end

		if not backgroundColor then
			v2.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("EAEEEC"))
			v2.Rotation = 90
		end

		v2.Parent = fill
		fill.Parent = open
		local v14 = { w = 175, h = 37 }
		local v15 = label(
			fill,
			"Label",
			v14,
			8,
			(v14.h - 18) / 2,
			v14.w - 16,
			18,
			ui.RULES,
			color,
			Enum.TextXAlignment.Center
		)
		v15.ZIndex = 2
		open.Parent = privateRulesButton
		v2 = function()
			if isHost() then -- inferred equivalent call
				fn()
			else
				fn2()
			end
		end

		bind(open, v2) -- inferred equivalent call
		privateRulesButton.Parent = gameUI

		local box = {
			w = 430,
			h = #rules2.SETTINGS * 42 + 66 + 70 + 6 + 16 + 8
		}
		local v16 = topFrame("PrivateRulesCard", box, box.h / 720, math.min(0.92, box.h / 720 * 1.45), zIndex)

		v16.AnchorPoint = Vector2.new(0.5, 0.5)
		v16.Position = UDim2.fromScale(0.5, 0.5)
		v2 = { w = box.w, h = 52 }
		local v17 = {
			w = box.w,
			h = box.h - v2.h
		}
		local head, v18 = scroller(v16, box, v2.h)
		local v19
		backgroundColor, v19 = header(head, v2, 52, ui.RULES_TITLE, 22)
		v19.Text = ui.SET_BY
		local v20 = {}

		for k, v21 in rules2.SETTINGS do
			local v22 = 14 + (k - 1) * 42
			local frame2 = frame(v18, "Row" .. v21.key, v17, 14, v22, box.w - 28, 38, color2) -- inferred equivalent call
			v22 = {
				w = box.w - 28,
				h = 38
			}
			label(frame2, "Name", v22, 16, 10, v22.w * 0.5, 18, rules2.NAMES[v21.key])
			v20[v21.key] = label(
				frame2,
				"Value",
				v22,
				v22.w * 0.42,
				10,
				v22.w * 0.58 - 14,
				18,
				"",
				color,
				Enum.TextXAlignment.Right
			)
		end

		v2 = #rules2.SETTINGS * 42 + 14
		backgroundColor = box.w - 28
		local v21 = color2
		local rulesNow = frame(v18, "RowSides", v17, 14, v2, backgroundColor, 70, v21) -- inferred equivalent call
		v2 = {
			w = box.w - 28,
			h = 70
		}
		backgroundColor = "Name"
		v21 = 16
		local parent2 = 8
		local columns = v2.w * 0.5
		local v22 = 18

		do
			local v23

			if extras.teams and ui.TEAMS_ROW then
				v23 = ui.TEAMS_ROW
			else
				v23 = ui.CLUB_SIDES
			end

			label(rulesNow, backgroundColor, v2, v21, parent2, columns, v22, v23)
		end

		local v23 = label(rulesNow, "Value", v2, 16, 29, v2.w - 32, 36, "", color, Enum.TextXAlignment.Left, false)
		capWrap(v23, 18, v16)

		subtext(
			label(v18, "Foot", v17, 14, v17.h - 8 - 16, box.w - 28, 16, ui.RULES_FOOT, color6),
			PrivateRules.FOOT_PC,
			v16
		)
		v16.Parent = gameUI
		local v24 = Window.new(v16)

		local win = { w = 800, h = 700 }
		local win2 = topFrame("PrivateRules", win, win.h / 720, 0.94, zIndex)
		win2.AnchorPoint = Vector2.new(0.5, 0.5)
		win2.Position = UDim2.fromScale(0.5, 0.5)

		local v25 = { w = win.w, h = 128 }
		local head2, canvas = scroller(win2, win, v25.h)
		local v26
		v2, v26 = header(head2, v25, 56, ui.TITLE, 24)

		v2 = extras.tabbed and { "MATCH", "TEAMS", "RULES", "PLAYERS" } or { "MATCH", "RULES", "PLAYERS" }
		local v27 = {
			MATCH = ui.TAB_MATCH,
			TEAMS = ui.TAB_TEAMS,
			RULES = ui.TAB_RULES,
			PLAYERS = ui.TAB_PLAYERS
		}
		local fn3
		local v28 = {}
		local v29 = "MATCH"
		local pages = {}

		for k, v30 in v2 do
			v28[v30] = button(
				head2,
				"Tab" .. v30,
				v25,
				22 + (k - 1) * 136,
				72,
				126,
				40,
				v27[v30],
				18,
				color4,
				color,
				function()
					fn3(v30)
				end
			)
		end

		local page = {
			w = win.w,
			h = win.h - 128
		}

		for _, v30 in v2 do
			local frame2 = frame(canvas, "Page" .. v30, page, 0, 0, page.w, page.h) -- inferred equivalent call
			frame2.Visible = v30 == v29
			pages[v30] = frame2
		end

		local match = pages.MATCH
		v2 = color2
		backgroundColor = Instance.new("Frame")
		backgroundColor.Name = "Status"
		backgroundColor.BorderSizePixel = 0
		backgroundColor.BackgroundColor3 = v2 or color2
		backgroundColor.BackgroundTransparency = v2 and 0 or 1
		place(backgroundColor, page, 22, 2, 756, 60) -- inferred equivalent call
		backgroundColor.Parent = match

		stroke(backgroundColor, color, 2, win2, win.h)
		v2 = { w = 756, h = 60 }
		v21 = color5
		local frame2 = frame(backgroundColor, "Chip", v2, 16, 15, 150, 30, v21) -- inferred equivalent call
		local v30 = label(
			frame2,
			"Label",
			{ w = 150, h = 30 },
			8,
			6.5,
			134,
			17,
			ui.LIVE,
			color,
			Enum.TextXAlignment.Center
		)
		local v31 = label(backgroundColor, "Line", v2, 182, 15, 470, 26, "", color, Enum.TextXAlignment.Left, false)
		local v32 = label(backgroundColor, "Clock", v2, 660, 17, 80, 22, "", color, Enum.TextXAlignment.Right, false)

		local v50 = button(match, "Primary", page, 22, 76, 486, 66, ui.PAUSE, 28, color5, color, function()
			local v51 = stage() -- inferred equivalent call

			if v51 == stages.Live then
				ask("pause") -- inferred equivalent call
			elseif v51 == stages.Paused then
				ask("resume") -- inferred equivalent call
			elseif v51 == stages.Warmup or v51 == stages.Locked then
				ask("start") -- inferred equivalent call
			end
		end, color, win2, win.h)
		local parent3 = label(match, "PrimaryHint", page, 22, 151, 486, 36, "", color6)
		capWrap(parent3, 17.5, win2, PrivateRules.SUB_PC)
		local fn4
		local v52 = button(match, "Reset", page, 532, 76, 246, 66, ui.RESET, 26, color2, color, function()
			if stage() ~= stages.Locked then -- inferred equivalent call
				fn4()
			end
		end, color, win2, win.h)
		capWrap(
			label(match, "ResetHint", page, 532, 151, 246, 36, ui.RESET_HINT, color6),
			17.5,
			win2,
			PrivateRules.SUB_PC
		)

		local v53 = {}
		local function toggle(parent, p2, p3: number, p4: number, p5: string, p6: number)
			local parent4 = frame(parent, "Toggle" .. p5, p2, p3, p4, 132, p6, color2) -- inferred equivalent call
			stroke(parent4, color, 2, win2, win.h)
			local v55 = { w = 132, h = p6 }

			local on = button(parent4, "On", v55, 5, 5, 58, p6 - 10, rules2.ON, 18, color5, color, function()
				ask("set", p5, true) -- inferred equivalent call
			end)
			local off = button(parent4, "Off", v55, 69, 5, 58, p6 - 10, rules2.OFF, 18, color2, color6, function()
				ask("set", p5, false) -- inferred equivalent call
			end)
			local v58 = v53[p5] or {}
			table.insert(v58, { on = on, off = off })
			v53[p5] = v58
		end

		v2 = color2
		backgroundColor = Instance.new("Frame")
		backgroundColor.Name = "AutoStart"
		backgroundColor.BorderSizePixel = 0
		backgroundColor.BackgroundColor3 = v2 or color2
		backgroundColor.BackgroundTransparency = v2 and 0 or 1
		place(backgroundColor, page, 22, 190, 756, 56) -- inferred equivalent call
		backgroundColor.Parent = match

		v2 = { w = 756, h = 56 }
		v21 = label(backgroundColor, "Name", v2, 16, 7, 400, 19, rules2.NAMES.AutoStart)
		rulesNow = label(backgroundColor, "Hint", v2, 16, 29, 560, 17.5, rules2.HINTS.AutoStart, color6)
		toggle(backgroundColor, v2, 612, 11, "AutoStart", 34)

		subtext(rulesNow, PrivateRules.SUB_PC, win2)
		onPC(v21, v2, 16, 9.5, 400, 19)
		onPC(rulesNow, v2, 16, 31.5, 560, 16)

		local fn5

		local UserInputService = game:GetService("UserInputService")
		local v54 = math.max(0.2, (tonumber(rules2.ASK_GAP) or 0.2) + 0.05)
		local HALF_MINUTES = tonumber(p.HALF_MINUTES) or 45
		local v55 = { "Blue", "Red", "Clock" }
		local v56 = {}
		local v57 = {}
		local nows = {}
		local v58 = {}
		local v59 = {}
		local v60 = {}
		local v61 = {}
		local v62 = 0
		local flag = false
		local count = 0

		local function shown(p2: string)
			if p2 == "Clock" then
				local minute = instance:GetAttribute("Minute")
				return if type(minute) == "number" then minute else nil
			else
				local score = instance:GetAttribute("Score")

				if type(score) ~= "string" then
					return nil
				end

				local v63, v64 = string.match(score, "^(%d+)-(%d+)$")

				if p2 == "Blue" then
					v64 = v63
				end

				return (tonumber(v64))
			end
		end

		do
			local function limits(p2: string)
				if p2 ~= "Clock" then
					return 0, 99
				end

				if instance:GetAttribute("Straight") == true then
					return 0, 2 * HALF_MINUTES - 1
				end

				local selected = instance:GetAttribute("Half") ~= 2 and 0 or HALF_MINUTES
				return selected, selected + HALF_MINUTES - 1
			end
		end

		do
			local function editOpen() -- 2 equivalent calls inferred from this helper
				return isHost() and instance:GetAttribute("EditOpen") == true -- inferred equivalent call
			end
		end

		do
			local function current(p2: string) -- 2 equivalent calls inferred from this helper
				local v63 = v57[p2]

				if v63 == nil then
					return shown(p2)
				end

				return v63
			end
		end

		do
			local function send(p2: string)
				local v63 = v57[p2]

				if v63 == nil then
					return
				end

				v62 = os.clock()
				v58[p2] = v62
				v59[p2] = (v59[p2] or 0) + 1

				if p2 == "Clock" then
					remote:FireServer("clock", v63)
				else
					remote:FireServer("score", p2, v63)
				end
			end

			do
				local function pump() -- 1 equivalent call inferred from this helper
					if flag then
						return
					end

					flag = true
					task.spawn(function()
						while true do
							local now = os.clock()
							local v63 = v62 + v54 - now

							if v63 > 0 then
								task.wait(v63)
							else
								local v64 = nil
								local flag2 = false
								count += 1

								for i = 0, #v55 - 1 do
									local v65 = v55[(count + i) % #v55 + 1]

									if v57[v65] == nil then
										continue
									end

									if v60[v65] or not (now - (nows[v65] or 0) > PrivateRules.EDIT_LET_GO) then
										flag2 = true
										local v66

										if (v59[v65] or 0) < 2 then
											v66 = now - (v58[v65] or 0) > PrivateRules.EDIT_RESEND
										else
											v66 = false
										end

										if not v64 and (v60[v65] or v66) then
											v64 = v65
										end
									else
										v57[v65] = nil
										fn5()
									end
								end

								if v64 then
									v60[v64] = false
									send(v64)
								elseif flag2 then
									task.wait(0.1)
								else
									break
								end
							end
						end

						flag = false
					end)
				end
			end

			local function step(p2: string, p3: number): boolean
				if not editOpen() then -- inferred equivalent call
					return false
				end

				local v63 = current(p2) -- inferred equivalent call

				if v63 == nil then
					return false
				end

				local v64, v65

				if p2 == "Clock" then
					if instance:GetAttribute("Straight") == true then
						v64 = 2 * HALF_MINUTES - 1
						v65 = 0
					else
						v65 = instance:GetAttribute("Half") ~= 2 and 0 or HALF_MINUTES
						v64 = v65 + HALF_MINUTES - 1
					end
				else
					v64 = 99
					v65 = 0
				end

				if p3 > 0 and v64 <= v63 or p3 < 0 and v63 <= v65 then
					return false
				end

				v57[p2] = math.clamp(v63 + p3, v65, v64)
				nows[p2] = os.clock()
				v59[p2] = 0
				v60[p2] = true
				fn5()
				pump() -- inferred equivalent call
				return true
			end

			do
				local function holdable(p2, p3: string, p4: number) -- 1 equivalent call inferred from this helper
					p2.InputBegan:Connect(function(input)
						local userInputType = input.UserInputType

						if
							userInputType ~= Enum.UserInputType.MouseButton1
							and userInputType ~= Enum.UserInputType.Touch
						then
							return
						end

						v61[p2] = true
						local v63 = false
						local inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
							if
								input2 == input
								or userInputType == Enum.UserInputType.MouseButton1
								and input2.UserInputType == userInputType
							then
								v63 = true
							end
						end)
						local function down() -- 2 equivalent calls inferred from this helper
							local v64 = not v63

							if v64 then
								if input.UserInputState == Enum.UserInputState.End then
									return false
								end

								return input.UserInputState ~= Enum.UserInputState.Cancel
							end

							return v64
						end

						step(p3, p4)
						task.spawn(function()
							local v64 = os.clock() + PrivateRules.HOLD_FIRST
							local lastTime = os.clock()

							while down() and os.clock() - lastTime < 60 do -- inferred equivalent call
								if v64 <= os.clock() then
									if win2.Visible and match.Visible and step(p3, p4) then
										v64 = os.clock() + v54
									else
										break
									end
								end

								task.wait()
							end

							while true do
								if down() and os.clock() - lastTime < 60 then -- inferred equivalent call
									task.wait()
								else
									break
								end
							end

							inputEndedConnection:Disconnect()
							task.delay(0.15, function()
								v61[p2] = nil
							end)
						end)
					end)
				end
			end

			local function arrow(p2, p3, p4: number, p5: string, p6: number)
				local v63 = nil
				v63 = button(
					p2,
					p6 < 0 and "Prev" or "Next",
					p3,
					p4,
					3,
					34,
					34,
					p6 < 0 and "<" or ">",
					22,
					color,
					color2,
					function()
						if v61[v63] then
							v61[v63] = nil
						else
							step(p5, p6)
						end
					end
				)
				local parent = v63
				arrowIn(parent, p6 < 0 and 180 or 0)
				holdable(v63, p5, p6) -- inferred equivalent call
				return v63
			end

			label(match, "ScoreboardHeading", page, 22, 252, 300, 16, ui.SCOREBOARD, color6)
			local v63 = { w = 370, h = 40 }
			local function editRow(p2: string, p3: number, p4: string, color13: Color3)
				local parent = frame(match, "Edit" .. p2, page, 22, p3, 370, 40, color2) -- inferred equivalent call
				local v70 = if p2 == "Clock" then color else color13
				label(parent, "Name", v63, 16, 11, 150, 18, p4, v70)

				local prev = arrow(parent, v63, 176, p2, -1)

				local v72 = label(
					frame(parent, "Value", v63, 216, 3, 106, 34, color13), -- inferred equivalent call
					"Label",
					{ w = 106, h = 34 },
					8,
					8,
					90,
					18,
					"-",
					color2,
					Enum.TextXAlignment.Center,
					false
				)
				v56[p2] = { prev = prev, nextB = arrow(parent, v63, 328, p2, 1), value = v72 }
			end
			editRow("Blue", 274, ui.BLUE, color7)
			editRow("Red", 318, ui.RED, color8)
			editRow("Clock", 362, ui.CLOCK, color)
		end

		fn5 = function()
			local v64 = editOpen() -- inferred equivalent call

			for _, v65 in v55 do
				local v66 = v56[v65]
				local v67 = current(v65) -- inferred equivalent call
				local value = v66.value
				local text

				if v67 == nil then
					text = "-"
				elseif v65 == "Clock" then
					text = string.format("%d'", v67)
				else
					text = tostring(v67)
				end

				value.Text = text
				local v69, v70

				if v65 == "Clock" then
					if instance:GetAttribute("Straight") == true then
						v69 = 2 * HALF_MINUTES - 1
						v70 = 0
					else
						v70 = instance:GetAttribute("Half") ~= 2 and 0 or HALF_MINUTES
						v69 = v70 + HALF_MINUTES - 1
					end
				else
					v70 = 0
					v69 = 99
				end

				local v71

				if v64 then
					if v67 == nil then
						v71 = false
					else
						v71 = v70 < v67
					end
				else
					v71 = v64
				end

				local v72

				if v64 then
					if v67 == nil then
						v72 = false
					else
						v72 = v67 < v69
					end
				else
					v72 = v64
				end

				local prev = v66.prev
				local v73 = if v71 then color else color4
				local v74 = if v71 then color2 else color11
				paint(prev, v73, v74)
				local nextB = v66.nextB
				local v75 = if v72 then color else color4
				local v76 = if v72 then color2 else color11
				paint(nextB, v75, v76)
			end
		end

		local function fn6()
			for _, v64 in v55 do
				local v65 = v57[v64]

				if v65 == nil or v60[v64] or v65 ~= shown(v64) then
					continue
				end

				v57[v64] = nil
			end

			fn5()
		end

		local Players2 = game:GetService("Players")
		local RunService = game:GetService("RunService")

		local v64 = { w = 370, h = 40 }
		local v65 = { Blue = color7, Red = color8 }
		local v66

		if extras.tabbed then
			v66 = pages.TEAMS
		else
			v66 = match
		end

		if not extras.tabbed then
			label(match, "SidesHeading", page, 408, 252, 300, 16, ui.SIDES, color6)
		end

		local parent = label(v66, "SidesHint", page, 412, 364, 362, 36, rules2.LINES.SidesBetween, color6)
		capWrap(parent, 17.5, win2, PrivateRules.SUB_PC)
		local v68 = {}

		do
			local function sideOpen() -- 2 equivalent calls inferred from this helper
				local v69 = stage() -- inferred equivalent call
				return isHost() and (v69 == stages.Warmup or v69 == stages.Locked) -- inferred equivalent call
			end
		end

		local function pickOf(p2: string)
			local attribute = instance:GetAttribute(string.format(rules2.SIDE_ATTR, p2))
			local attribute2 = instance:GetAttribute(string.format(rules2.SIDE_NAME_ATTR, p2))

			if type(attribute) ~= "string" then
				attribute = nil
			end

			if type(attribute2) == "string" then
				return attribute, attribute2
			end

			return attribute, nil
		end

		local function clubsHere()
			local set = {}
			local v69 = {}
			local function add(id, value)
				if type(id) == "string" and id ~= "" and type(value) == "string" and value ~= "" and not set[id] then
					set[id] = true
					table.insert(v69, { id = id, name = value })
				end
			end

			for _, v70 in Players2:GetPlayers() do
				add(v70:GetAttribute("ClubId"), v70:GetAttribute("ClubName"))
			end

			for _, v70 in { "Blue", "Red" } do
				add(pickOf(v70))
			end

			if RunService:IsStudio() then
				local sideFakes = instance:GetAttribute("SideFakes")

				if type(sideFakes) == "string" then
					for k, v70 in string.gmatch(sideFakes, "([^|;]+)|([^;]+)") do
						add(k, v70)
					end
				end
			end

			table.sort(v69, function(a, b): boolean
				return string.lower(a.name) < string.lower(b.name)
			end)

			return v69
		end

		local function cycle(p2: string)
			local v69 = pickOf(p2 == "Blue" and "Red" or "Blue")
			local ids = { "" }

			for _, v70 in clubsHere() do
				if v70.id ~= v69 then
					table.insert(ids, v70.id)
				end
			end

			return ids
		end

		do
			local function stepSide(p2: string, p3: number)
				if not sideOpen() then -- inferred equivalent call
					return
				end

				local v69 = cycle(p2)

				if #v69 < 2 then
					return
				end

				local v70 = v69[((table.find(v69, pickOf(p2) or "") or 1) - 1 + p3) % #v69 + 1]

				if v70 == "" then
					v70 = nil
				end

				ask("side", p2, v70) -- inferred equivalent call
			end
			local function sideRow(p2: string, p3: number, p4: string)
				local parent4 = frame( -- inferred equivalent call
					v66,
					"Side" .. p2,
					page,
					extras.tabbed and p2 == "Blue" and 22 or 408,
					extras.tabbed and 84 or p3,
					370,
					40,
					color2
				)
				label(parent4, "Name", v64, 12, 11, 60, 18, p4, v65[p2])

				local prev = button(parent4, "Prev", v64, 90, 3, 34, 34, "<", 22, color, color2, function()
					stepSide(p2, -1)
				end)
				arrowIn(prev, 180)
				local parent5 = frame(parent4, "Value", v64, 130, 1, 192, 38, color) -- inferred equivalent call
				local v72 = { w = 192, h = 38 }
				local chip = frame(parent5, "Chip", v72, 9, 11, 16, 16, v65[p2]) -- inferred equivalent call
				local v74 = label(
					parent5,
					"Label",
					v72,
					30,
					10,
					154,
					18,
					ui.NO_CLUB,
					color2,
					Enum.TextXAlignment.Center,
					false
				)
				local nextB = button(parent4, "Next", v64, 328, 3, 34, 34, ">", 22, color, color2, function()
					stepSide(p2, 1)
				end)
				arrowIn(nextB, 0)
				v68[p2] = { prev = prev, nextB = nextB, value = v74, chip = chip }
			end
			sideRow("Blue", 274, ui.BLUE)
			sideRow("Red", 318, ui.RED)
		end

		local function fn7()
			local v69 = sideOpen() -- inferred equivalent call

			for k, v70 in v68 do
				local v71, v72 = pickOf(k)

				local v73 = clubSides()
				local text

				if v71 and v72 then
					if v73 then
						text = v73.tileName(string.upper(v72))
					else
						text = string.upper(v72)
					end
				else
					text = ui.NO_CLUB
					local v75 = v3

					if v75 then
						local v76 = text
						local success, result = pcall(function()
							return v75:Translate(game, v76)
						end)

						if success and type(result) == "string" and result ~= "" then
							text = result
						end
					end
				end

				v70.value.Text = text

				if not v12 then
					local v75 = string.find(text, "\n", 1, true) ~= nil
					v70.value.Position = UDim2.fromScale(0.15625, (v75 and 1 or 10) / 38)
					v70.value.Size = UDim2.fromScale(77 / 96, (v75 and 36 or 18) / 38)
				end

				local backgroundColor2 = workspace:GetAttribute("Club" .. k .. "Color")
				local chip = v70.chip

				if not v71 or typeof(backgroundColor2) ~= "Color3" then
					backgroundColor2 = v65[k]
				end

				chip.BackgroundColor3 = backgroundColor2
				local v76 = v69 and #cycle(k) > 1
				local prev = v70.prev
				local v77 = if v76 then color else color4
				local v78 = if v76 then color2 else color11
				paint(prev, v77, v78)
				local nextB = v70.nextB
				local v79 = if v76 then color else color4
				local v80 = if v76 then color2 else color11
				paint(nextB, v79, v80)
			end

			parent.Visible = not extras.tabbed and isHost() and not v69 -- inferred equivalent call
		end

		v21 = color2
		rulesNow = Instance.new("Frame")
		rulesNow.Name = "RulesNow"
		rulesNow.BorderSizePixel = 0
		rulesNow.BackgroundColor3 = v21 or color2
		rulesNow.BackgroundTransparency = v21 and 0 or 1
		place(rulesNow, page, 22, 410, 756, 108) -- inferred equivalent call
		rulesNow.Parent = match

		v21 = { w = 756, h = 108 }
		label(rulesNow, "Heading", v21, 16, 9, 300, 16, ui.RULES_NOW, color6)

		local v69 = label(rulesNow, "Rules", v21, 16, 30, 584, 72, "", color, Enum.TextXAlignment.Left, false)
		capWrap(v69, 17.5, win2)
		button(rulesNow, "EditRules", v21, 614, 34, 130, 40, ui.EDIT_RULES, 18, color, color2, function()
			fn3("RULES")
		end)
		local parent4 = label(
			match,
			"Foot",
			page,
			22,
			page.h - 21,
			756,
			16,
			"",
			color6,
			Enum.TextXAlignment.Left,
			false
		)
		subtext(parent4, PrivateRules.FOOT_PC, win2)

		local rules = pages.RULES
		local total = 4
		local v71 = {}
		local v72 = {}

		local v73 = {}

		for _, v74 in rules2.SETTINGS do
			do
				local v75 = rules2.HEADINGS[v74.key]

				if v75 then
					label(rules, "Heading" .. v74.key, page, 22, total, 400, 16, v75, color6)
					total += 20
				end

				v75 = "Row" .. v74.key
				local v76 = color2
				local parent5 = frame(rules, v75, page, 22, total, 756, 37, v76) -- inferred equivalent call
				v75 = { w = 756, h = 37 }
				v76 = label(parent5, "Name", v75, 16, 1, 380, 18, rules2.NAMES[v74.key])

				do
					local parent6 = label(
						parent5,
						"Hint",
						v75,
						16,
						19.5,
						v74.kind == "bool" and 430 or 422,
						17.5,
						rules2.HINTS[v74.key],
						color6
					)
					v71[v74.key] = parent6

					subtext(parent6, PrivateRules.SUB_PC, win2)
					onPC(v76, v75, 16, 1.5, 380, 18)
					onPC(parent6, v75, 16, 21, v74.kind == "bool" and 590 or 420, 16)
				end

				if v74.kind == "bool" then
					toggle(parent5, v75, 616, 1.5, v74.key, 34)
				else
					local function step(p2: number)
						local values = rules2.values(instance, v74.key)
						local index = table.find(values, setting(v74.key)) or 1
						local v79 = math.clamp(index + p2, 1, #values)

						if v79 ~= index then
							ask("set", v74.key, values[v79]) -- inferred equivalent call
						end
					end

					local parent6 = button(parent5, "Prev", v75, 446, 1.5, 34, 34, "<", 22, color, color2, function()
						step(-1)
					end)

					do
						local v80 = frame(parent5, "Value", v75, 486, 1.5, 222, 34, color)
						v72[v74.key] = label(
							v80,
							"Label",
							{ w = 222, h = 34 },
							8,
							8,
							206,
							18,
							"",
							color2,
							Enum.TextXAlignment.Center
						)
					end

					local parent7 = button(parent5, "Next", v75, 714, 1.5, 34, 34, ">", 22, color, color2, function()
						step(1)
					end)
					arrowIn(parent6, 180)
					arrowIn(parent7, 0)
					v73[v74.key] = { parent6, parent7 }
				end
			end

			total += 39
		end

		parent2 = pages.PLAYERS
		columns = { team = 12, name = 88, cohost = 522, kick = 662 }
		columns = Instance.new("Frame")
		columns.Name = "Columns"
		columns.BorderSizePixel = 0
		columns.BackgroundColor3 = color2
		columns.BackgroundTransparency = 1
		place(columns, page, 22, 4, 756, 20) -- inferred equivalent call
		columns.Parent = parent2

		v22 = { w = 756, h = 20 }
		label(columns, "Team", v22, 12, 2, 64, 16, ui.TEAM, color6)
		label(columns, "Player", v22, 88, 2, 300, 16, ui.PLAYER, color6)
		label(columns, "Cohost", v22, 522, 2, 128, 16, ui.COHOST, color6)
		label(columns, "Kick", v22, 662, 2, 84, 16, ui.KICK, color6)

		local v74 = page.h - 28 - 30
		local list = Instance.new("ScrollingFrame")
		list.Name = "List"
		list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.ScrollingDirection = Enum.ScrollingDirection.Y
		list.ScrollBarImageColor3 = color
		list.ElasticBehavior = Enum.ElasticBehavior.Never
		place(list, page, 22, 28, 764, v74) -- inferred equivalent call
		list.Parent = parent2
		subtext(
			label(parent2, "Foot", page, 22, page.h - 21, 756, 16, ui.KICK_FOOT, color6),
			PrivateRules.FOOT_PC,
			win2
		)

		local v75 = {}
		local v76 = {}

		local v77 = {}
		local function boundsOf(text: string)
			local v78 = v77[text]

			if v78 then
				return v78
			end

			local getTextBoundsParams = Instance.new("GetTextBoundsParams")
			getTextBoundsParams.Text = text
			getTextBoundsParams.Font = rbxassetfontsfamiliesRobotoCondensedjson
			getTextBoundsParams.Size = 100
			getTextBoundsParams.Width = 100000
			local success, result = pcall(function()
				return TextService:GetTextBoundsAsync(getTextBoundsParams)
			end)

			if not success or typeof(result) ~= "Vector2" or not (result.X > 0 and result.Y > 0) then
				return nil
			end

			v77[text] = result
			return result
		end

		local function evenWords(label2, items)
			if not (label2 and label2:IsA("TextLabel")) then
				return
			end

			local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
			uiTextSizeConstraint.Parent = label2
			local function fit()
				local absoluteSize = label2.AbsoluteSize

				if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
					return
				end

				local v78 = 1e999

				for _, item in items do
					local v79 = v3

					if v79 then
						local v80 = item
						local success, result = pcall(function()
							return v79:Translate(game, v80)
						end)

						if success and type(result) == "string" and result ~= "" then
							item = result
						end
					end

					local v80 = boundsOf(item)

					if not v80 then
						return
					end

					v78 = math.min(v78, 100 * absoluteSize.X / v80.X, 100 * absoluteSize.Y / v80.Y)
				end

				if label2.Parent then
					uiTextSizeConstraint.MaxTextSize = math.clamp(math.floor(v78), 1, 100)
				end
			end
			label2:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				task.spawn(fit)
			end)
			task.spawn(fit)
		end

		local function rowFor(userId: number)
			local v78 = v75[userId]

			if v78 then
				return v78
			end

			local row = Instance.new("Frame")
			row.Name = "Row"
			row.BorderSizePixel = 0
			row.BackgroundColor3 = color2
			local v79 = { w = 756, h = 42 }
			local team = frame(row, "Team", v79, 12, 7, 64, 28, color7) -- inferred equivalent call
			local teamText = label(
				team,
				"Label",
				{ w = 64, h = 28 },
				4,
				6,
				56,
				16,
				ui.BLUE,
				color2,
				Enum.TextXAlignment.Center
			)
			local name = label(row, "Name", v79, 88, 12, 240, 18, "", color, Enum.TextXAlignment.Left, false)
			local tag = frame(row, "Tag", v79, 336, 10, 96, 22, color5) -- inferred equivalent call
			local tagText = label(tag, "Label", { w = 96, h = 22 }, 4, 3, 88, 16, "", color, Enum.TextXAlignment.Center)
			local tagLine = stroke(tag, color, 2, win2, win.h)
			local v86 = nil
			local cohost = button(row, "Cohost", v79, 522, 6, 128, 30, ui.MAKE_COHOST, 16, color2, color, function()
				ask("cohost", v86.userId, table.find(cohosts(), v86.userId) == nil) -- inferred equivalent call
			end, color, win2, win.h)
			local kick = button(row, "Kick", v79, 662, 6, 84, 30, ui.KICK, 16, color2, color9, function()
				local now = os.clock()

				if now < v86.sureUntil then
					v86.sureUntil = 0
					ask("kick", v86.userId) -- inferred equivalent call
				else
					v86.sureUntil = now + PrivateRules.SURE_TIME
					local label2 = v86.kick:FindFirstChild("Label")
					label2.Text = ui.SURE
					task.delay(PrivateRules.SURE_TIME, function()
						if os.clock() >= v86.sureUntil and label2.Parent then
							label2.Text = ui.KICK
						end
					end)
				end
			end, color9, win2, win.h)
			evenWords(cohost:FindFirstChild("Label"), { ui.MAKE_COHOST, ui.REMOVE_COHOST })
			evenWords(kick:FindFirstChild("Label"), { ui.KICK, ui.SURE })
			onPhone(teamText, { w = 64, h = 28 }, 4, 4, 56, 20)
			onPhone(name, v79, 88, 9, 240, 24)
			onPhone(tag, v79, 336, 8, 96, 26)
			onPhone(tagText, { w = 80, h = 18 }, 4, 1, 72, 16)
			onPhone(cohost:FindFirstChild("Label"), { w = 128, h = 30 }, 6, 4, 116, 22)
			onPhone(kick:FindFirstChild("Label"), { w = 70, h = 30 }, 6, 4, 58, 22)
			row.Parent = list
			v86 = {
				f = row,
				team = team,
				teamText = teamText,
				name = name,
				tag = tag,
				tagText = tagText,
				tagLine = tagLine,
				cohost = cohost,
				kick = kick,
				userId = userId,
				sureUntil = 0
			}
			v75[userId] = v86
			return v86
		end

		local function dropRow(p2: number)
			local connection = v76[p2]

			if connection then
				connection:Disconnect()
				v76[p2] = nil
			end

			local v78 = v75[p2]

			if v78 then
				v75[p2] = nil

				for _, v79 in { v78.cohost, v78.kick } do
					local v80 = v9[v79]

					if v80 then
						v80()
					end

					v9[v79] = nil
					onPress[v79] = nil
				end

				for i = #v5, 1, -1 do
					if v5[i].s:IsDescendantOf(v78.f) then
						table.remove(v5, i)
					end
				end

				for i = #v11, 1, -1 do
					if v11[i].g:IsDescendantOf(v78.f) then
						table.remove(v11, i)
					end
				end

				v78.f:Destroy()
			end
		end

		do
			local function teamOf(player) -- 2 equivalent calls inferred from this helper
				local character = player.Character
				local team = character and character:GetAttribute("Team")

				if team == "Blue" or team == "Red" then
					return team
				end

				return nil
			end
		end

		local function refreshPlayers()
			local players = Players:GetPlayers()
			local v78 = cohosts() -- inferred equivalent call
			local v79 = owner() -- inferred equivalent call

			local function rank(player): number -- 2 equivalent calls inferred from this helper
				if player.UserId == v79 then
					return 0
				end

				if table.find(v78, player.UserId) then
					return 1
				end

				local team = teamOf(player) -- inferred equivalent call

				if team == "Blue" then
					return 2
				elseif team == "Red" then
					return 3
				end

				return 4
			end

			table.sort(players, function(a, b): boolean
				local v80 = rank(a) -- inferred equivalent call
				local v81 = rank(b) -- inferred equivalent call

				if v80 == v81 then
					return a.DisplayName < b.DisplayName
				end

				return v80 < v81
			end)

			local userIdSet = {}
			local count2 = #players
			local y = list.AbsoluteSize.Y
			local v80 = not (y > 0) and 1 or y / v74
			local v81 = math.max(count2 * 45, v74)
			list.CanvasSize = UDim2.fromScale(0, v81 / v74)
			list.ScrollBarThickness = not (v74 < count2 * 45) and 0 or math.max(2, (math.floor(6 * v80)))
			local owner2 = isOwner() -- inferred equivalent call
			local host = isHost() -- inferred equivalent call

			for k, player in players do
				userIdSet[player.UserId] = true
				local v83 = rowFor(player.UserId)
				v83.f.Position = UDim2.fromScale(0, (k - 1) * 45 / v81)
				v83.f.Size = UDim2.fromScale(189 / 191, 42 / v81)
				local team2 = teamOf(player) -- inferred equivalent call
				local team = v83.team
				local backgroundColor2

				if team2 == "Blue" then
					backgroundColor2 = color7
				elseif team2 == "Red" then
					backgroundColor2 = color8
				else
					backgroundColor2 = color4
				end

				team.BackgroundColor3 = backgroundColor2
				local teamText = v83.teamText
				local textColor = if team2 then color2 else color
				teamText.TextColor3 = textColor
				local v87

				if team2 == nil then
					v87 = player:GetAttribute(rules2.SPECTATING_ATTR) == true
				else
					v87 = false
				end

				local teamText2 = v83.teamText
				local text

				if team2 == "Blue" then
					text = ui.BLUE
				elseif team2 == "Red" then
					text = ui.RED
				elseif v87 then
					text = rules2.WATCH.SPECTATING
				else
					text = ui.LOBBY
				end

				teamText2.Text = text

				if not v76[player.UserId] then
					v76[player.UserId] = player:GetAttributeChangedSignal(rules2.SPECTATING_ATTR):Connect(function()
						if win2.Visible and v29 == "PLAYERS" then
							refreshPlayers()
						end
					end)
				end

				v83.name.Text = player.DisplayName
				local v89 = player.UserId == v79
				local v90 = table.find(v78, player.UserId) ~= nil
				local character = player.Character
				local v91

				if character == nil then
					v91 = false
				else
					v91 = character:GetAttribute("Role") == "Goalkeeper"
				end

				local v92 = player:GetAttribute(p.SENT_OFF) ~= nil
				local text2

				if v89 then
					text2 = ui.OWNER
				elseif v90 then
					text2 = ui.COHOST
				elseif v92 then
					text2 = ui.SENT_OFF
				elseif v91 then
					text2 = ui.IN_GOAL
				end

				v83.tag.Visible = text2 ~= nil

				if text2 then
					v83.tagText.Text = text2
					local tag = v83.tag
					local backgroundColor3

					if v89 then
						backgroundColor3 = color5
					elseif v90 then
						backgroundColor3 = color
					elseif v92 then
						backgroundColor3 = color8
					else
						backgroundColor3 = color2
					end

					tag.BackgroundColor3 = backgroundColor3
					v83.tag.BackgroundTransparency = (v89 or v90 or v92) and 0 or 1
					local tagText = v83.tagText
					local textColor2

					if v90 or v92 then
						textColor2 = color2
					else
						textColor2 = color
					end

					tagText.TextColor3 = textColor2
					v83.tagLine.Enabled = not (v89 or v90 or v92)
				end

				v83.cohost.Visible = owner2 and not v89
				local label2 = v83.cohost:FindFirstChild("Label")
				local text3

				if v90 then
					text3 = ui.REMOVE_COHOST
				else
					text3 = ui.MAKE_COHOST
				end

				label2.Text = text3
				v83.kick.Visible = host and not v89 and not v90 and player ~= LocalPlayer
			end

			for k in v75 do
				if not userIdSet[k] then
					dropRow(k)
				end
			end
		end

		win2.Parent = gameUI
		local v78 = Window.new(win2)

		local box2 = { w = 540, h = 316 }
		local parent5 = topFrame("PrivateRulesReset", box2, box2.h / 720, 0.8, zIndex + 1)
		parent5.AnchorPoint = Vector2.new(0.5, 0.5)
		parent5.Position = UDim2.fromScale(0.5, 0.5)
		header(parent5, box2, 56, ui.RESET_TITLE, 24)

		for k, v81 in { "RESET_1", "RESET_2", "RESET_3", "RESET_4" } do
			local v82 = 78 + (k - 1) * 36
			frame(parent5, "Dot" .. k, box2, 26, v82 + 8, 8, 8, color)
			label(parent5, "Line" .. k, box2, 44, v82, box2.w - 44 - 26, 22, ui[v81], color)
		end

		local v81 = nil

		button(
			parent5,
			"Yes",
			box2,
			26,
			box2.h - 24 - 58,
			(box2.w - 52 - 20) / 2,
			58,
			ui.YES_RESET,
			24,
			color5,
			color,
			function()
				ask("reset") -- inferred equivalent call
				v81:close()
			end,
			color,
			parent5,
			box2.h
		)
		button(
			parent5,
			"No",
			box2,
			26 + (box2.w - 52 - 20) / 2 + 20,
			box2.h - 24 - 58,
			(box2.w - 52 - 20) / 2,
			58,
			ui.NO,
			24,
			color2,
			color,
			function()
				v81:close()
			end,
			color,
			parent5,
			box2.h
		)
		parent5.Parent = gameUI
		v81 = Window.new(parent5)

		onPhone(v30, { w = 150, h = 30 }, 8, 4, 134, 22)
		onPhone(parent3)
		onPhone(match:FindFirstChild("ResetHint"))
		onPhone(backgroundColor:FindFirstChild("Hint"))
		onPhone(backgroundColor:FindFirstChild("Name"), v2, 16, 13, 400, 28)
		onPhone(rulesNow:FindFirstChild("Heading"))
		onPhone(v69, v21, 16, 10, 596, 68)

		do
			local editRules = rulesNow:FindFirstChild("EditRules")
			onPhone(editRules and editRules:FindFirstChild("Label"), { w = 130, h = 40 }, 6, 8, 118, 24)
		end

		onPhone(parent4)

		onPhone(match:FindFirstChild("ScoreboardHeading"), page, 22, 243, 400, 19)

		for _, v82 in { "Blue", "Red", "Clock" } do
			local child = match:FindFirstChild("Edit" .. v82)

			if not child then
				continue
			end

			onPhone(child:FindFirstChild("Name"), { w = 370, h = 36 }, 16, 4, 150, 28)
			local value = child:FindFirstChild("Value")
			onPhone(value and value:FindFirstChild("Label"), { w = 110, h = 34 }, 8, 4, 94, 26)
		end

		onPhone(match:FindFirstChild("SidesHeading"), page, 408, 243, 300, 19)

		for _, v82 in { "Blue", "Red" } do
			local child = (pages.TEAMS or match):FindFirstChild("Side" .. v82)

			if not child then
				continue
			end

			onPhone(child:FindFirstChild("Name"), { w = 370, h = 36 }, 12, 4, 80, 28)
			local value = child:FindFirstChild("Value")
			onPhone(value and value:FindFirstChild("Label"), { w = 196, h = 34 }, 30, 4, 158, 26)
		end

		onPhone(match:FindFirstChild("SidesHint"), page, 412, 346, 362, 22)

		for _, v82 in v28 do
			onPhone(v82:FindFirstChild("Label"), { w = 126, h = 40 }, 6, 7, 114, 26)
		end

		for _, v82 in v53 do
			for _, v83 in v82 do
				for _, v84 in { v83.on, v83.off } do
					local label2 = v84:FindFirstChild("Label")

					if not (label2 and label2.Size.Y.Scale > 0) then
						continue
					end

					local v85 = 16 / label2.Size.Y.Scale
					onPhone(label2, { w = 66, h = v85 }, 6, (v85 - 22) / 2, 54, 22)
				end
			end
		end

		for _, v82 in rules2.SETTINGS do
			local v83 = rules:FindFirstChild("Heading" .. v82.key)

			if v83 then
				onPhone(v83, page, 22, v83.Position.Y.Scale * page.h - 3, 400, 19)
			end

			v83 = v71[v82.key]

			if v83 then
				onPhone(v83)
				onPhone(v83.Parent and v83.Parent:FindFirstChild("Name"), { w = 756, h = 38 }, 16, 5, 380, 28)
			end

			v83 = v72[v82.key]

			if v83 then
				onPhone(v83, { w = 226, h = 34 }, 8, 4, 210, 26)
			end

			v83 = v16:FindFirstChild("Row" .. v82.key)

			if not v83 then
				continue
			end

			local v84 = box.w - 28
			onPhone(v83:FindFirstChild("Name"), { w = v84, h = 38 }, 16, 6, v84 * 0.5, 26)
			onPhone(v83:FindFirstChild("Value"), { w = v84, h = 38 }, v84 * 0.42, 6.5, v84 * 0.58 - 14, 25)
		end

		onPhone(v16:FindFirstChild("Foot"))

		v2 = v16:FindFirstChild("RowSides")

		if v2 then
			local v82 = box.w - 28
			onPhone(v2:FindFirstChild("Name"), { w = v82, h = 38 }, 16, 6, v82 * 0.5, 26)
			onPhone(v2:FindFirstChild("Value"), { w = v82, h = 38 }, v82 * 0.42, 6.5, v82 * 0.58 - 14, 25)
		end

		v2 = parent2:FindFirstChild("Columns")

		if v2 then
			for _, guiObject in v2:GetChildren() do
				if guiObject:IsA("GuiObject") then
					onPhone(
						guiObject,
						{ w = 756, h = 16 },
						guiObject.Position.X.Scale * 756,
						0,
						guiObject.Size.X.Scale * 756,
						16
					)
				end
			end
		end

		onPhone(parent2:FindFirstChild("Foot"))

		onPhone(v2, page, 22, 0, 756, 24)

		onPhone(v26, { w = win.w, h = 56 }, win.w * 0.45, 16, win.w * 0.55 - 60, 24)

		do
			local header2 = v16:FindFirstChild("Header")
			onPhone(header2 and header2:FindFirstChild("Title"), { w = box.w, h = 52 }, 22, 15, box.w * 0.42, 22)
		end

		onPhone(v19, { w = box.w, h = 52 }, box.w * 0.42 + 26, 16, box.w * 0.58 - 26 - 60, 20)

		sizeTops()

		gameUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			sizeTops()
			task.delay(0.2, sizeTops)
		end)

		pcall(function()
			GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(sizeTops)
		end)

		v2 = gameUI.Parent

		if v2 then
			local function boardChanged(p2)
				if p2.Name == "Scoreboard" then
					task.delay(0.2, sizeTops)
				end
			end
			v2.ChildAdded:Connect(boardChanged)
			v2.ChildRemoved:Connect(boardChanged)
		end

		do
			local function shadeNow()
				privateRulesShade.Visible = win2.Visible or parent5.Visible or v16.Visible
			end
			win2:GetPropertyChangedSignal("Visible"):Connect(shadeNow)
			parent5:GetPropertyChangedSignal("Visible"):Connect(shadeNow)
			v16:GetPropertyChangedSignal("Visible"):Connect(shadeNow)
		end

		privateRulesShade.Activated:Connect(function()
			if v16.Visible and not (win2.Visible or parent5.Visible) then
				v24:close()
			end
		end)

		local function rulesText()
			local v82 = {}

			for _, v83 in rules2.SETTINGS do
				if not (v83.key ~= "AutoStart" and v83.key ~= "ServerLock") then
					continue
				end

				local v84 = rules2.NAMES[v83.key]
				local v85 = v3

				if v85 then
					local v86 = v84
					local success, result = pcall(function()
						return v85:Translate(game, v86)
					end)

					if success and type(result) == "string" and result ~= "" then
						v84 = result
					end
				end

				local v87 = rules2.words(v83.key, setting(v83.key))
				local v88 = v3

				if v88 then
					local v89 = v87
					local success, result = pcall(function()
						return v88:Translate(game, v89)
					end)

					if success and type(result) == "string" and result ~= "" then
						v87 = result
					end
				end

				table.insert(v82, v84 .. ": " .. v87)
			end

			return table.concat(v82, ", ")
		end

		local function paintToggle(key: string)
			local v82 = setting(key) == true -- inferred equivalent call

			for _, v83 in v53[key] or {} do
				local on = v83.on
				local v84 = if v82 then color5 else color2
				local v85 = if v82 then color else color6
				paint(on, v84, v85)
				local off = v83.off
				local v86 = if v82 then color2 else color5
				local v87 = if v82 then color6 else color
				paint(off, v86, v87)
			end
		end

		local function paintRules()
			local v82 = true

			if stage() ~= stages.Live then -- inferred equivalent call
				v82 = true

				if stage() ~= stages.Paused then -- inferred equivalent call
					v82 = stage() == stages.Resuming -- inferred equivalent call
				end
			end

			for _, v83 in rules2.SETTINGS do
				local v84 = setting(v83.key) -- inferred equivalent call
				local words = rules2.words(v83.key, v84)
				v20[v83.key].Text = words
				local v85 = v72[v83.key]

				if v85 then
					v85.Text = words
					local v86 = v73[v83.key]
					local values = rules2.values(instance, v83.key)
					local index = table.find(values, v84) or 1
					local v87 = v86[1]
					local v88 = if index > 1 then color else color4
					local v89 = if index > 1 then color2 else color11
					paint(v87, v88, v89)
					local v90 = v86[2]
					local v91

					if index < #values then
						v91 = color
					else
						v91 = color4
					end

					local v92

					if index < #values then
						v92 = color2
					else
						v92 = color11
					end

					paint(v90, v91, v92)
				else
					paintToggle(v83.key)
				end

				if v83.live then
					continue
				end

				local v86 = v71[v83.key]
				local text

				if v82 then
					text = ui.CHANGES_NEXT
				else
					text = rules2.HINTS[v83.key]
				end

				v86.Text = text
			end

			v69.Text = rulesText()
			local attribute = instance:GetAttribute(string.format(rules2.SIDE_NAME_ATTR, "Blue"))
			local attribute2 = instance:GetAttribute(string.format(rules2.SIDE_NAME_ATTR, "Red"))

			local SIDES_VS = ui.SIDES_VS
			local result

			if type(attribute) == "string" then
				result = string.upper(attribute)
			else
				local blue = ui.BLUE
				local v83 = v3

				if v83 then
					local success
					success, result = pcall(function()
						return v83:Translate(game, blue)
					end)

					if not success or type(result) ~= "string" or result == "" then
						result = blue
					end
				else
					result = blue
				end
			end

			local result2

			if type(attribute2) == "string" then
				result2 = string.upper(attribute2)
			else
				local red = ui.RED
				local v83 = v3

				if v83 then
					local success
					success, result2 = pcall(function()
						return v83:Translate(game, red)
					end)

					if not success or type(result2) ~= "string" or result2 == "" then
						result2 = red
					end
				else
					result2 = red
				end
			end

			local v83 = string.format(SIDES_VS, result, result2)
			local v84 = v3
			local result3

			if v84 then
				local success
				success, result3 = pcall(function()
					return v84:Translate(game, v83)
				end)

				if not success or type(result3) ~= "string" or result3 == "" then
					result3 = v83
				end
			else
				result3 = v83
			end

			v23.Text = result3
		end

		local function paintRole()
			local host = isHost() -- inferred equivalent call
			local text = if host then ui.CONTROLS else ui.RULES
			v15.Text = text
			local backgroundColor2 = if host then color5 else color2

			if fill.BackgroundColor3 ~= backgroundColor2 then
				local v84 = v9[open]

				if v84 then
					v84()
				end

				fill.BackgroundColor3 = backgroundColor2
				local onActivated = onPress[open]

				if onActivated then
					v9[open] = Button.bind(open, { onActivated = onActivated })
				end
			end

			local v84 = v26
			local owner2 = isOwner() -- inferred equivalent call
			local text2 = if owner2 then ui.YOU_OWN else ui.YOU_COHOST
			v84.Text = text2
			local v86 = string.format(ui.COHOSTS_LINE, #cohosts()) -- inferred equivalent call
			local v87 = v3
			local result

			if v87 then
				local success
				success, result = pcall(function()
					return v87:Translate(game, v86)
				end)

				if not success or type(result) ~= "string" or result == "" then
					result = v86
				end
			else
				result = v86
			end

			parent4.Text = result

			if not host then
				if v78:isOpen() then
					v78:close()
				end

				if v81:isOpen() then
					v81:close()
				end
			end
		end

		local v82 = {
			[stages.Live] = { ui.LIVE, color5, color },
			[stages.Paused] = { ui.PAUSED, color10, color },
			[stages.Warmup] = { ui.WARMUP, color4, color },
			[stages.Locked] = { ui.LOCKED, color, color2 },
			[stages.Countdown] = { ui.COUNTDOWN, color5, color },
			[stages.Resuming] = { ui.RESUMING, color10, color }
		}

		local function paintMatch()
			local v83 = stage() -- inferred equivalent call
			local v84 = v82[v83] or v82[stages.Warmup]
			local v85 = v83 == stages.Countdown or v83 == stages.Resuming
			v30.AutoLocalize = not v85
			local result

			if v85 then
				local v87 = string.format(v84[1], (math.max(1, (math.ceil(countLeft() - 0.05))))) -- inferred equivalent call
				local v88 = v3

				if v88 then
					local success
					success, result = pcall(function()
						return v88:Translate(game, v87)
					end)

					if not success or type(result) ~= "string" or result == "" then
						result = v87
					end
				else
					result = v87
				end
			else
				result = v84[1]
			end

			v30.Text = result
			frame2.BackgroundColor3 = v84[2]
			v30.TextColor3 = v84[3]
			local score = instance:GetAttribute("Score")
			local onTeams = instance:GetAttribute("OnTeams")
			local v86, v87

			if type(score) == "string" then
				v86, v87 = string.match(score, "^(%d+)-(%d+)$")
			end

			if v86 and v87 and v83 ~= stages.Warmup and v83 ~= stages.Locked and v83 ~= stages.Countdown then
				local v88 = clubSides()
				local v89, v90

				if v88 then
					v89, v90 = v88.scoreLine(tonumber(v86), tonumber(v87), 26)
				else
					v90 = {}
				end

				local result2

				if v88 and v89 then
					result2 = v88.fill(v89, v90)
				else
					local v91 = string.format(ui.SCORE, tonumber(v86), (tonumber(v87)))
					local v92 = v3

					if v92 then
						local success
						success, result2 = pcall(function()
							return v92:Translate(game, v91)
						end)

						if not success or type(result2) ~= "string" or result2 == "" then
							result2 = v91
						end
					else
						result2 = v91
					end
				end

				v31.Text = result2
			elseif v83 == stages.Locked then
				local IN_LOBBY = ui.IN_LOBBY
				local v88 = v3
				local result2

				if v88 then
					local success
					success, result2 = pcall(function()
						return v88:Translate(game, IN_LOBBY)
					end)

					if not success or type(result2) ~= "string" or result2 == "" then
						result2 = IN_LOBBY
					end
				else
					result2 = IN_LOBBY
				end

				v31.Text = result2
			else
				local v88 = string.format(ui.ON_TEAMS, type(onTeams) ~= "number" and 0 or onTeams)
				local v89 = v3
				local result2

				if v89 then
					local success
					success, result2 = pcall(function()
						return v89:Translate(game, v88)
					end)

					if not success or type(result2) ~= "string" or result2 == "" then
						result2 = v88
					end
				else
					result2 = v88
				end

				v31.Text = result2
			end

			local minute = instance:GetAttribute("Minute")
			v32.Text = (type(minute) ~= "number" or not v86) and "" or string.format("%d'", minute)
			local text, text2, flag2

			if v83 == stages.Live then
				text = ui.PAUSE
				text2 = ui.PAUSE_HINT
				flag2 = true
			elseif v83 == stages.Paused then
				text = ui.RESUME
				text2 = ui.RESUME_HINT
				flag2 = true
			elseif v83 == stages.Locked then
				text = ui.START
				text2 = ui.START_LOCKED_HINT
				flag2 = true
			elseif v83 == stages.Warmup then
				text = ui.START
				text2 = ui.START_HINT
				flag2 = true
			else
				if v83 == stages.Resuming then
					text = ui.RESUME
				else
					text = ui.START
				end

				text2 = ui.WAIT_HINT
				flag2 = false
			end

			local label = v50:FindFirstChild("Label")
			label.Text = text
			parent3.Text = text2
			local v90 = if flag2 then color5 else color4
			local v91 = if flag2 then color else color11
			local v92 = if flag2 then color else color12
			paint(v50, v90, v91, v92)
			local v93 = v83 ~= stages.Locked
			local v94 = if v93 then color2 else color4
			local v95 = if v93 then color else color11
			local v96 = if v93 then color else color12
			paint(v52, v94, v95, v96)
			fn5()
			fn7()

			if extras.paint then
				extras.paint()
			end
		end

		fn3 = function(p2: string)
			v29 = p2

			for k, v83 in v28 do
				local visible = k == p2
				local v85 = if visible then color else color4
				local v86 = if visible then color2 else color
				paint(v83, v85, v86)
				pages[k].Visible = visible
			end

			if p2 == "PLAYERS" then
				refreshPlayers()
			elseif extras.paint then
				extras.paint()
			end
		end
		fn3("MATCH")

		fn = function()
			if v24:isOpen() then
				v24:close()
			end

			paintMatch()
			paintRules()
			paintRole()

			if v29 == "PLAYERS" then
				refreshPlayers()
			end

			sizeTops()
			v78:open()
			fitStrokes(nil)
		end
		fn2 = function()
			paintRules()
			sizeTops()
			v24:toggle()
			fitStrokes(nil)
		end
		fn4 = function()
			sizeTops()
			v81:open()
			fitStrokes(nil)
		end

		local label2 = alert and alert:FindFirstChild("Label", true)
		local v83 = nil

		local v84 = nil
		local richText

		if label2 then
			richText = label2.RichText
		else
			richText = false
		end

		if label2 then
			label2:GetPropertyChangedSignal("Text"):Connect(function()
				local v86 = label2

				if v84 and v86.Text ~= v84 then
					v84 = nil
					v86.AutoLocalize = true
					v86.RichText = richText
				end
			end)
		end

		local function say(p2: string, p3: number?, flag2: boolean?) -- 7 equivalent calls inferred from this helper
			if label2 then
				v84 = p2
				label2.AutoLocalize = false
				label2.RichText = flag2 and true or richText
			end

			Alert.show(p2, p3)
		end

		if alert then
			alert:GetPropertyChangedSignal("Visible"):Connect(function()
				if alert.Visible or not v83 then
					return
				end

				task.defer(function()
					local v86 = v83

					if v86 and not alert.Visible then
						say(v86, 1e999, false) -- inferred equivalent call
					end
				end)
			end)
		end

		do
			local function hold(result: string?) -- 2 equivalent calls inferred from this helper
				local v86 = v83
				v83 = result

				if result then
					say(result, 1e999, false) -- inferred equivalent call
				elseif v86 and alert and alert.Visible and label2 and label2.Text == v86 then
					say(v86, 0, false) -- inferred equivalent call
				end
			end
		end

		local count2 = 0

		do
			local function countdown() -- 2 equivalent calls inferred from this helper
				count2 += 1
				local v86 = count2
				task.spawn(function()
					local v87 = -1

					while v86 == count2 do
						local v88 = stage() -- inferred equivalent call

						if v88 ~= stages.Countdown and v88 ~= stages.Resuming then
							break
						end

						local v89 = countLeft() -- inferred equivalent call
						local v90 = math.max(1, (math.ceil(v89 - 0.05)))

						if v90 ~= v87 then
							local v91

							if v88 == stages.Countdown then
								v91 = rules2.LINES.Countdown
							else
								v91 = rules2.LINES.Resuming
							end

							local v92 = string.format(v91, v90)
							local v93 = v3

							if v93 then
								local v94 = v92
								local success, result = pcall(function()
									return v93:Translate(game, v94)
								end)

								if success and type(result) == "string" and result ~= "" then
									v92 = result
								end
							end

							if v90 <= 1 then
								v83 = nil
								say(v92, math.max(v89, 0.3), false) -- inferred equivalent call
							else
								v83 = v92
								say(v92, 1e999, false) -- inferred equivalent call
							end

							if win2.Visible then
								paintMatch()
							end

							v87 = v90
						end

						task.wait(not (v89 > 1) and 0.1 or math.max(v89 - (v90 - 1), 0.05))
					end
				end)
			end
		end

		local function onStage()
			local v86 = stage() -- inferred equivalent call

			if v86 == stages.Paused then
				count2 += 1
				local paused = rules2.LINES.Paused
				local v87 = v3
				local result

				if v87 then
					local success
					success, result = pcall(function()
						return v87:Translate(game, paused)
					end)

					if not success or type(result) ~= "string" or result == "" then
						result = paused
					end
				else
					result = paused
				end

				hold(result) -- inferred equivalent call
			elseif v86 == stages.Countdown or v86 == stages.Resuming then
				countdown() -- inferred equivalent call
			else
				count2 += 1
				hold(nil) -- inferred equivalent call
			end

			if win2.Visible then
				paintMatch()
				paintRules()
			end
		end

		remote.OnClientEvent:Connect(function(p2, value, value2, value3)
			if typeof(value) ~= "string" then
				return
			end

			local result = nil
			local v86 = false

			if
				p2 == "alert"
				and (value == "SideBlue" or value == "SideRed" or value == "CustomBlue" or value == "CustomRed")
				and typeof(value2) == "string"
			then
				local v87 = string.gsub(value2, "[&<>\"']", {
					["&"] = "&amp;",
					["<"] = "&lt;",
					[">"] = "&gt;",
					["\""] = "&quot;",
					["'"] = "&apos;"
				})

				if typeof(value3) ~= "string" or not string.match(value3, "^%x%x%x%x%x%x$") then
					value3 = nil
				end

				if value3 then
					local color13 = Color3.fromHex(value3)

					if 0.299 * color13.R + 0.587 * color13.G + 0.114 * color13.B > 0.62 then
						color13 = color13:Lerp(color, 0.4)
					end

					v87 = string.format("<font color=\"#%s\">%s</font>", color13:ToHex(), v87)
				end

				local v88 = string.format(rules2.LINES[value], v87)
				local v89 = v3

				if v89 then
					local success
					success, result = pcall(function()
						return v89:Translate(game, v88)
					end)

					if not success or type(result) ~= "string" or result == "" then
						result = v88
					end
				else
					result = v88
				end

				v86 = true
			elseif p2 == "alert" and value == "set" and typeof(value2) == "string" then
				local v87 = rules2.CHANGED[value2]

				if type(v87) == "string" then
					local v88 = string.format(v87, tonumber(value3) or 0)
					local v89 = v3

					if v89 then
						local success
						success, result = pcall(function()
							return v89:Translate(game, v88)
						end)

						if not success or type(result) ~= "string" or result == "" then
							result = v88
						end
					else
						result = v88
					end
				elseif type(v87) == "table" then
					local v88 = v87[value3]

					if type(v88) == "string" then
						local v89 = v3

						if v89 then
							local success
							success, result = pcall(function()
								return v89:Translate(game, v88)
							end)

							if not success or type(result) ~= "string" or result == "" then
								result = v88
							end
						else
							result = v88
						end
					end
				end
			else
				local v87 = rules2.LINES[value]

				if type(v87) == "string" then
					if string.find(v87, "%%s") then
						local v88 = string.format(v87, typeof(value2) ~= "string" and "" or value2)
						local v89 = v3

						if v89 then
							local success
							success, result = pcall(function()
								return v89:Translate(game, v88)
							end)

							if not success or type(result) ~= "string" or result == "" then
								result = v88
							end
						else
							result = v88
						end
					elseif value == "ScoreSet" and clubSides() and clubSides().any() then
						local v88 = clubSides()
						local lineNames, v89 = v88.lineNames(30)
						result = v88.fill("The host set the score: {1} {2}, {3} {4}.", {
							lineNames,
							tostring(tonumber(value2) or 0),
							v89,
							(tostring(tonumber(value3) or 0))
						})
					elseif select(2, string.gsub(v87, "%%d", "")) >= 2 then
						local v88 = string.format(v87, tonumber(value2) or 0, tonumber(value3) or 0)
						local v89 = v3

						if v89 then
							local success
							success, result = pcall(function()
								return v89:Translate(game, v88)
							end)

							if not success or type(result) ~= "string" or result == "" then
								result = v88
							end
						else
							result = v88
						end
					elseif string.find(v87, "%%d") then
						local v88 = string.format(v87, tonumber(value2) or 0)
						local v89 = v3

						if v89 then
							local success
							success, result = pcall(function()
								return v89:Translate(game, v88)
							end)

							if not success or type(result) ~= "string" or result == "" then
								result = v88
							end
						else
							result = v88
						end
					else
						local v88 = v3

						if v88 then
							local success
							success, result = pcall(function()
								return v88:Translate(game, v87)
							end)

							if not success or type(result) ~= "string" or result == "" then
								result = v87
							end
						else
							result = v87
						end
					end
				end
			end

			if result then
				say(result, nil, v86) -- inferred equivalent call
			end
		end)

		instance:GetAttributeChangedSignal(rules2.STAGE_ATTR):Connect(onStage)

		task.spawn(function()
			local field = script:WaitForChild("Field", 10)

			if field and field:IsA("ModuleScript") then
				local success, result = pcall(function()
					local module = require(field)
					module.start()
				end)

				if not success then
					warn("[PrivateRules] field: " .. tostring(result))
				end
			end
		end)
		instance:GetAttributeChangedSignal(rules2.COUNT_ATTR):Connect(function()
			local v86 = stage() -- inferred equivalent call

			if v86 == stages.Countdown or v86 == stages.Resuming then
				countdown() -- inferred equivalent call
			end
		end)

		for _, v86 in rules2.SETTINGS do
			instance:GetAttributeChangedSignal(v86.key):Connect(function()
				if win2.Visible or v16.Visible then
					paintRules()
				end
			end)
		end

		do
			local function sidesChanged() -- 1 equivalent call inferred from this helper
				if win2.Visible then
					fn7()

					if extras.paint then
						extras.paint()
					end
				end

				if win2.Visible or v16.Visible then
					paintRules()
				end
			end

			for _, v86 in { "SideBlue", "SideRed", "SideBlueName", "SideRedName", "SideFakes" } do
				instance:GetAttributeChangedSignal(v86):Connect(sidesChanged)
			end

			for _, v86 in { "ClubBlueColor", "ClubRedColor" } do
				workspace:GetAttributeChangedSignal(v86):Connect(sidesChanged)
			end

			v2 = game:GetService("Players")
			local function watchClub(object) -- 1 equivalent call inferred from this helper
				object:GetAttributeChangedSignal("ClubId"):Connect(sidesChanged)
			end
			v2.PlayerAdded:Connect(function(player)
				watchClub(player) -- inferred equivalent call
				sidesChanged() -- inferred equivalent call
			end)
			v2.PlayerRemoving:Connect(function()
				task.defer(sidesChanged)
			end)

			for _, v86 in v2:GetPlayers() do
				watchClub(v86)
			end
		end

		for _, v86 in { "Score", "Minute", "Half", "EditOpen", "Straight" } do
			instance:GetAttributeChangedSignal(v86):Connect(fn6)
		end

		for _, v86 in { "Score", "Minute", "OnTeams" } do
			instance:GetAttributeChangedSignal(v86):Connect(function()
				if win2.Visible then
					paintMatch()
				end
			end)
		end

		for _, v86 in { rules2.HOSTS_ATTR, "Owner" } do
			instance:GetAttributeChangedSignal(v86):Connect(function()
				paintRole()

				if win2.Visible and v29 == "PLAYERS" then
					refreshPlayers()
				end
			end)
		end

		Players.PlayerRemoving:Connect(function(player)
			dropRow(player.UserId)
		end)

		if extras.tabbed or extras.hideUi then
			do
				local v86 = {
					Rules = rules2,
					W = ui,
					tr = tr,
					state = instance,
					remote = remote,
					STAGES = stages,
					extras = extras,
					colors = {
						INK = color,
						CREAM = color2,
						PANEL = color3,
						TAB = color4,
						MINT = color5,
						MUTED = color6,
						BLUE = color7,
						RED = color8,
						DANGER = color9,
						DIM_TEXT = color11,
						DIM_LINE = color12
					},
					PAGE = page,
					WIN = win,
					win = win2,
					pages = pages,
					matchPage = match,
					label = label,
					frame = frame,
					button = button,
					stroke = stroke,
					paint = paint,
					bind = bind,
					onPress = onPress,
					capWrap = capWrap,
					subtext = subtext,
					onPhone = onPhone,
					FONT = rbxassetfontsfamiliesRobotoCondensedjson,
					SUB_PC = PrivateRules.SUB_PC,
					FOOT_PC = PrivateRules.FOOT_PC,
					stage = stage,
					isHost = isHost,
					ask = ask,
					say = say,
					showTab = function(p2: string)
						fn3(p2)
					end
				}

				local v87 = {}

				do
					local function built(childName: string, fn8)
						local moduleScript = script:FindFirstChild(childName)

						if not (moduleScript and moduleScript:IsA("ModuleScript")) then
							warn("[PrivateRules] no " .. childName)
							return
						end

						local success, result = pcall(function()
							local module = require(moduleScript)
							return fn8(module)
						end)

						if not success then
							warn("[PrivateRules] " .. childName .. ": " .. tostring(result))
						elseif type(result) == "function" then
							table.insert(v87, result)
						end
					end

					if extras.tabbed then
						built("Teams", function(p2)
							return p2.build(v86)
						end)
					end

					if extras.announce then
						built("Announce", function(p2)
							task.spawn(p2.banner, rules2, tr, gameUI)
							return p2.box(v86)
						end)
					elseif extras.teams then
						built("Teams", function(p2)
							return p2.summary(v86)
						end)
					end
				end

				function extras.paint()
					for _, callback in v87 do
						local success, result = pcall(callback)

						if not success then
							warn("[PrivateRules] extras: " .. tostring(result))
						end
					end
				end
			end

			gameUI:GetAttributeChangedSignal("CleanView"):Connect(function()
				if gameUI:GetAttribute("CleanView") ~= true and v83 then
					say(v83, 1e999, false) -- inferred equivalent call
				end
			end)

			do
				local RunService2 = game:GetService("RunService")

				if RunService2:IsStudio() then
					local privateRulesTest = Instance.new("BindableFunction")
					privateRulesTest.Name = "PrivateRulesTest"
					function privateRulesTest.OnInvoke(p2: string, button4): boolean
						if p2 == "open" then
							fn()
						elseif p2 == "close" then
							v78:close()
						elseif p2 == "tab" and type(button4) == "string" and pages[button4] then
							fn3(button4)
						else
							if p2 ~= "press" or typeof(button4) ~= "Instance" or not button4:IsA("GuiButton") then
								return false
							end

							local v88 = onPress[button4]

							if not v88 then
								return false
							end

							v88()
						end

						return true
					end

					privateRulesTest.Parent = LocalPlayer:WaitForChild("PlayerScripts")
				end
			end

			sizeTops()
		end

		task.spawn(function()
			while true do
				task.wait(PrivateRules.PLAYERS_EVERY)

				if win2.Visible and v29 == "PLAYERS" then
					refreshPlayers()
				end
			end
		end)

		paintRole()
		paintRules()
		onStage()
	end

	print("[PrivateRules] controls on this screen")
end

return PrivateRules