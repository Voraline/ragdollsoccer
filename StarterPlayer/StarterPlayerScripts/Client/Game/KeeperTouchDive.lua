local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Rules = require((Game:WaitForChild("Dribble"):WaitForChild("Rules")))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local MobileControls = require((script.Parent:WaitForChild("MobileControls")))

local TouchStick = require((script.Parent:WaitForChild("SkillMoves"):WaitForChild("TouchStick")))

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("2bffac")

local tweenInfo = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local KeeperTouchDive = {}

local function ballIs()
	local character = LocalPlayer.Character
	local v = CollectionService:GetTagged("SoccerBall")[1]

	if not (character and v) then
		return false, false
	end

	local attribute = character:GetAttribute(Rules.ATTR_CHARACTER_ID)

	if type(attribute) ~= "number" or attribute == 0 or v:GetAttribute(Rules.ATTR_POSSESSOR) ~= attribute then
		return false, false
	end

	local selected = v:GetAttribute(Rules.ATTR_PATH) == ""
	return not selected, selected
end

local function decide(): string
	local v, v2 = ballIs()

	if v then
		return "Skills"
	end

	local character = LocalPlayer.Character
	local v3

	if character == nil then
		v3 = false
	else
		v3 = character:GetAttribute("Role") == "Goalkeeper"
	end

	if v3 and (v2 or MannequinClient.keeperBusy ~= nil and MannequinClient.keeperBusy()) then
		return "Held"
	end

	if MannequinClient.keeperReady == nil or not MannequinClient.keeperReady() then
		return "Skills"
	end

	return "Dive"
end

local v = nil
local function buttonWanted(): boolean
	if v == nil then
		local settings = script.Parent:FindFirstChild("Settings")
		local success, result = pcall(function()
			if settings and settings:IsA("ModuleScript") then
				local module = require(settings)
				return module
			end

			return nil
		end)

		if not success or type(result) ~= "table" then
			result = false
		end

		v = result
	end

	if not v then
		return true
	end

	local success, result = pcall(v.get, "SimpleDiveButton")
	return not success or result ~= false
end

local v2 = "Skills"
local v3 = false

local function current() -- 1 equivalent call inferred from this helper
	if TouchStick.touching ~= nil and TouchStick.touching() then
		return v2
	end

	v2 = decide()
	v3 = v2 == "Dive" and buttonWanted()

	return v2
end

function KeeperTouchDive.isButton()
	return v3
end

local v4 = nil
local function stickNow()
	local v5 = v4

	if v5 and v5:IsDescendantOf(LocalPlayer) then
		return v5
	end

	v4 = nil
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local mobile = gameUI and gameUI:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")
	local dribble = buttons and buttons:FindFirstChild("Dribble")

	if dribble and dribble:IsA("GuiObject") then
		v4 = dribble
	end

	return v4
end

local v5 = nil
local function showLabel(p: string)
	local v6 = v5

	if v6 and not v6.inst:IsDescendantOf(LocalPlayer) then
		v5 = nil
		v6 = nil
	end

	if p == "Dive" then
		if v6 then
			return
		end

		local v7 = stickNow()
		local label = v7 and v7:FindFirstChild("Label")

		if label and label:IsA("TextLabel") then
			v5 = { inst = label, text = label.Text }
			label.Text = "DIVE"
		end
	elseif v6 then
		v5 = nil

		if v6.inst.Text == "DIVE" then
			v6.inst.Text = v6.text
		end
	end
end

function KeeperTouchDive.face(parent)
	local diveButton = parent:FindFirstChild("DiveButton")

	if diveButton and diveButton:IsA("Frame") then
		return diveButton
	end

	local function round(parent2) -- 2 equivalent calls inferred from this helper
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = parent2
	end
	local diveButton2 = Instance.new("Frame")
	diveButton2.Name = "DiveButton"
	diveButton2.AnchorPoint = Vector2.new(0.5, 0.5)
	diveButton2.Position = UDim2.fromScale(0.5, 0.5)
	diveButton2.Size = UDim2.fromScale(1, 1)
	diveButton2.BackgroundColor3 = color
	diveButton2.BackgroundTransparency = 0
	diveButton2.BorderSizePixel = 0
	diveButton2.ZIndex = 3
	diveButton2.Visible = false
	round(diveButton2) -- inferred equivalent call
	local press = Instance.new("UIScale")
	press.Name = "Press"
	press.Parent = diveButton2
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.AnchorPoint = Vector2.new(0.5, 0.5)
	fill.Position = UDim2.fromScale(0.5, 0.5)
	fill.Size = UDim2.fromScale(0.93, 0.93)
	fill.BackgroundColor3 = color2
	fill.BackgroundTransparency = 0
	fill.BorderSizePixel = 0
	fill.ZIndex = 3
	round(fill) -- inferred equivalent call
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.7, 0.27)
	label.BackgroundTransparency = 1
	label.Text = "DIVE"
	label.TextColor3 = color
	label.TextScaled = true
	label.ZIndex = 3
	local label2 = parent:FindFirstChild("Label")
	local fontFace

	if label2 and label2:IsA("TextLabel") then
		fontFace = label2.FontFace
	else
		fontFace = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
	end

	label.FontFace = fontFace

	label.Parent = fill
	fill.Parent = diveButton2
	diveButton2.Parent = parent
	return diveButton2
end

local v6 = false
local function pressLook(flag: boolean)
	if flag == v6 then
		return
	end

	v6 = flag
	local v7 = stickNow()
	local diveButton = v7 and v7:FindFirstChild("DiveButton")

	if not diveButton then
		return
	end

	local press = diveButton:FindFirstChild("Press")
	local fill = diveButton:FindFirstChild("Fill")

	if press and press:IsA("UIScale") then
		TweenService:Create(press, tweenInfo, {
			Scale = flag and 0.92 or 1
		}):Play()
	end

	if fill and fill:IsA("GuiObject") then
		local backgroundColor

		if flag then
			backgroundColor = color2:Lerp(color, 0.18)
		else
			backgroundColor = color2
		end

		TweenService:Create(fill, tweenInfo, { BackgroundColor3 = backgroundColor }):Play()
	end
end

local v7 = false
local function showFace(visible: boolean)
	local v8 = stickNow()

	if not v8 or not visible and v8:FindFirstChild("DiveButton") == nil then
		v7 = false
		return
	end

	local face = KeeperTouchDive.face(v8)

	if face.Visible == visible and v7 == visible then
		return
	end

	v7 = visible

	if visible and not face.Visible then
		v6 = false
		local press = face:FindFirstChild("Press")
		local fill = face:FindFirstChild("Fill")

		if press and press:IsA("UIScale") then
			press.Scale = 1
		end

		if fill and fill:IsA("GuiObject") then
			fill.BackgroundColor3 = color2
		end
	end

	face.Visible = visible
	local knob = v8:FindFirstChild("Knob")

	if knob and knob:IsA("GuiObject") then
		knob.Visible = not visible
	end

	if not visible then
		pressLook(false)
	end
end

local function drawnBall()
	local ballView = workspace:FindFirstChild("BallView")

	if ballView and ballView:IsA("BasePart") then
		return ballView
	end

	local part = CollectionService:GetTagged("SoccerBall")[1]
	return if part and part:IsA("BasePart") then part else nil
end

local v8 = {}
local function sampleBall(now: number)
	local part = workspace:FindFirstChild("BallView")

	if not (part and part:IsA("BasePart")) then
		part = CollectionService:GetTagged("SoccerBall")[1]

		if not (part and part:IsA("BasePart")) then
			part = nil
		end
	end

	if not part then
		table.clear(v8)
		return
	end

	table.insert(v8, { t = now, at = part.Position })

	while #v8 > 0 and now - v8[1].t > 0.3 do
		table.remove(v8, 1)
	end
end

local function ballWay(p: number): number
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")
	local part = workspace:FindFirstChild("BallView")

	if not (part and part:IsA("BasePart")) then
		part = CollectionService:GetTagged("SoccerBall")[1]

		if not (part and part:IsA("BasePart")) then
			part = nil
		end
	end

	local currentCamera = workspace.CurrentCamera

	if not (characterRoot and characterRoot:IsA("BasePart") and part and currentCamera) then
		return 1
	end

	local rightVector = currentCamera.CFrame.RightVector
	local vector3 = Vector3.new(rightVector.X, 0, rightVector.Z)

	if vector3.Magnitude < 0.001 then
		return 1
	end

	local unit = vector3.Unit
	local position = part.Position
	local v9 = position
	local v10 = nil

	for i = #v8, 1, -1 do
		if p - v8[i].t >= 0.08 then
			v10 = v8[i]
			break
		end
	end

	if v10 then
		local v11 = (position - v10.at) / math.max(p - v10.t, 0.001)
		local vector3_2 = Vector3.new(v11.X, 0, v11.Z)
		local dot = Vector3.new(characterRoot.Position.X - position.X, 0, characterRoot.Position.Z - position.Z):Dot(vector3_2)

		if vector3_2.Magnitude >= 12 and dot > 0 then
			v9 = position + vector3_2 * math.min(dot / vector3_2:Dot(vector3_2), 1.5)
		end
	end

	return if (v9 - characterRoot.Position):Dot(unit) < 0 then -1 else 1
end

local v9 = nil
local function moveInput()
	local inputAction = v9

	if not (inputAction and inputAction.Parent) then
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
		inputAction = mannequin and mannequin:FindFirstChild("Move")

		if not (inputAction and inputAction:IsA("InputAction")) then
			inputAction = nil
		end

		v9 = inputAction
	end

	local state

	if inputAction then
		state = inputAction:GetState()
	end

	return if typeof(state) == "Vector2" then state else Vector2.zero
end

local v10 = -1e999

local function press(p: number)
	local v11 = moveInput()

	if v11.Magnitude < 0.2 then
		v11 = Vector2.new(ballWay(p), 0)
	end

	local keeperDiveTo = MannequinClient.keeperDiveTo(v11.Unit, p - v10 <= 0.4)

	if keeperDiveTo == "Jump" then
		v10 = p
	end

	return keeperDiveTo
end

local v11 = nil
local v12 = 0
local v13 = Vector2.zero
local maxMagnitude = 0
local v14 = false
local v15 = -1e999
local function feed(p: number, p2, vector2: Vector2)
	if p - v15 > 0.25 then
		v11 = nil
	end

	v15 = p
	local v16 = v2 == "Dive"

	if v3 then
		if p2 ~= v11 then
			v11 = p2
			v14 = true

			if p2 ~= nil and v16 then
				local v17 = moveInput()

				if v17.Magnitude < 0.2 then
					v17 = Vector2.new(ballWay(p), 0)
				end

				if MannequinClient.keeperDiveTo(v17.Unit, p - v10 <= 0.4) == "Jump" then
					v10 = p
				end
			end
		end

		pressLook(p2 ~= nil)
	else
		if p2 ~= v11 then
			if v11 ~= nil and v16 and not v14 and p - v12 <= 0.3 and maxMagnitude < 0.2 then
				v10 = p
				MannequinClient.keeperJump()
			end

			v11 = p2
			v12 = p
			v13 = vector2
			maxMagnitude = 0
			v14 = false
		end

		if v11 == nil or v14 or not v16 then
			return
		end

		maxMagnitude = math.max(maxMagnitude, (vector2 - v13).Magnitude)

		if vector2.Magnitude >= 0.6 and maxMagnitude >= 0.2 then
			v14 = true

			if MannequinClient.keeperDiveTo(vector2.Unit, p - v10 <= 0.4) == "Jump" then
				v10 = p
			end
		end
	end
end

if RunService:IsStudio() then
	KeeperTouchDive.test = { press = press, feed = feed, ballWay = ballWay, moveInput = moveInput }
end

function KeeperTouchDive.OnStart()
	local total = 0

	while not (MannequinClient.keeperReady and MannequinClient.keeperJump and MannequinClient.keeperDiveTo) do
		if total >= 30 then
			warn("[KeeperTouchDive] MannequinClient has no keeper moves for touch: no dive stick")
			return
		end

		total += task.wait(0.25)
	end

	TouchStick.keeper = {
		takes = function(): boolean
			if TouchStick.touching ~= nil and TouchStick.touching() then
				return v2 ~= "Skills"
			end

			v2 = decide()
			v3 = v2 == "Dive" and buttonWanted()

			return v2 ~= "Skills"
		end,
		feed = feed
	}

	if type(MobileControls.litFor) == "table" then
		function MobileControls.litFor.Dribble()
			if TouchStick.touching == nil or not TouchStick.touching() then
				v2 = decide()
				v3 = v2 == "Dive" and buttonWanted()
			end

			local v16 = v2

			if v16 == "Skills" then
				return (ballIs())
			end

			return v16 == "Dive"
		end
	end

	RunService.Heartbeat:Connect(function()
		showLabel(current()) -- inferred equivalent call
		showFace(v3)

		if v3 then
			sampleBall(os.clock())
		elseif #v8 > 0 then
			table.clear(v8)
		end
	end)
end

return KeeperTouchDive