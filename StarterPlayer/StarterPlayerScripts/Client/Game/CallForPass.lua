local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local Settings = script.Parent:FindFirstChild("Settings")
local module

if Settings and Settings:IsA("ModuleScript") then
	module = require(Settings)
else
	module = nil
end

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("2BFFAC")
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)

local v = { "CallLeft", "CallRight" }

local CallForPass = {}
CallForPass.bodies = nil
local v2 = {}
local inputActions = {}

local function raised(p, instance): boolean
	local call = instance:GetAttribute("Call")

	if type(call) == "number" and call ~= 0 then
		return true
	end

	if p == LocalPlayer then
		for _, v3 in inputActions do
			if v3:GetState() == true then
				return true
			end
		end
	end

	return false
end

local function forMe(instance, instance2): boolean
	if instance == LocalPlayer then
		return true
	end

	if LocalPlayer:GetAttribute("InTutorial") == true then
		return instance == nil
	end

	if instance and instance:GetAttribute("InTutorial") == true then
		return false
	end

	local character = LocalPlayer.Character
	local team

	if character then
		team = character:GetAttribute("Team")
	end

	local team2 = instance2:GetAttribute("Team")
	return team == nil or team2 == nil or team2 == team
end

local function scales()
	if not module then
		return 1, 1
	end

	local v3 = not module.nameTagScale and 1 or module.nameTagScale()
	local v4 = not module.passIndicatorScale and 1 or module.passIndicatorScale()
	local v5 = (type(v3) ~= "number" or not (v3 > 0)) and 1 or v3

	if type(v4) == "number" and v4 > 0 then
		return v5, v4
	end

	return v5, 1
end

local function badge()
	local callForPass = Instance.new("BillboardGui")
	callForPass.Name = "CallForPass"
	callForPass.ResetOnSpawn = false
	callForPass.AlwaysOnTop = true
	callForPass.LightInfluence = 0
	callForPass.Active = false
	local plate = Instance.new("Frame")
	plate.Name = "Plate"
	plate.AnchorPoint = Vector2.new(0.5, 0.5)
	plate.Position = UDim2.fromScale(0.5, 0.5)
	plate.Size = UDim2.fromScale(1, 1)
	plate.BackgroundColor3 = color
	plate.BorderSizePixel = 0
	plate.Parent = callForPass
	local scale = Instance.new("UIScale")
	scale.Name = "Scale"
	scale.Scale = 0.5
	scale.Parent = plate
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.AnchorPoint = Vector2.new(0.5, 0.5)
	fill.Position = UDim2.fromScale(0.5, 0.5)
	fill.Size = UDim2.new(63 / 65, 0, 0.92, 0)
	fill.BackgroundColor3 = color2
	fill.BorderSizePixel = 0
	fill.Parent = plate
	local stripe = Instance.new("Frame")
	stripe.Name = "Stripe"
	stripe.Size = UDim2.fromScale(0.12, 1)
	stripe.BackgroundColor3 = color3
	stripe.BorderSizePixel = 0
	stripe.Parent = fill
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.56, 0.5)
	label.Size = UDim2.fromScale(0.74, 0.72)
	label.BackgroundTransparency = 1
	label.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	label.Text = "PASS!"
	label.TextColor3 = color
	label.TextScaled = true
	label.Parent = fill
	return callForPass
end

local function headOf(instance)
	local child = workspace:FindFirstChild(instance.Name .. " (drawn)")
	local head

	if child then
		head = child:FindFirstChild("Head")
	end

	if not (head and head:IsA("BasePart")) then
		head = instance:FindFirstChild("Head")
	end

	return if head and head:IsA("BasePart") then head else nil
end

local function remove(p) -- 2 equivalent calls inferred from this helper
	local v3 = v2[p]

	if v3 then
		v2[p] = nil
		v3.gui:Destroy()
	end
end

local function fadeOut(p, now: number)
	p.fadeAt = now
	local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

	for _, guiObject in p.gui:GetDescendants() do
		if guiObject:IsA("GuiObject") then
			TweenService:Create(guiObject, tweenInfo, { BackgroundTransparency = 1 }):Play()
		end

		if guiObject:IsA("TextLabel") then
			TweenService:Create(guiObject, tweenInfo, { TextTransparency = 1 }):Play()
		end
	end
end

local function showCall(p, now: number)
	remove(p) -- inferred equivalent call
	local gui = badge()
	v2[p] = { gui = gui, shownAt = now, downAt = nil, fadeAt = nil }
	gui.Enabled = false
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	local scale = gui:FindFirstChild("Scale", true)

	if scale then
		TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end
end

local function step()
	local now = os.clock()
	local function look(p, p2)
		local v3 = v2[p2]

		if raised(p, p2) and forMe(p, p2) then
			if v3 and not v3.fadeAt then
				v3.downAt = nil
			else
				showCall(p2, now)
			end
		elseif v3 and not v3.downAt then
			v3.downAt = now
		end
	end

	for _, v3 in Players:GetPlayers() do
		local character = v3.Character

		if character then
			look(v3, character)
		end
	end

	local bodies = CallForPass.bodies

	if bodies then
		for _, v3 in bodies() do
			look(nil, v3)
		end
	end

	if next(v2) == nil then
		return
	end

	for k, v3 in v2 do
		local downAt = v3.downAt
		local fadeAt = v3.fadeAt

		if k.Parent and not (fadeAt and fadeAt + 0.25 + 0.05 <= now) then
			if downAt and not fadeAt and math.max(downAt, v3.shownAt + 1) <= now then
				fadeOut(v3, now)
			end

			local adornee = headOf(k)
			local gui = v3.gui

			if gui.Adornee ~= adornee then
				gui.Adornee = adornee
			end

			gui.Enabled = adornee ~= nil and adornee.LocalTransparencyModifier < 0.99
		else
			remove(k) -- inferred equivalent call
		end
	end
end

local function sizeBadges()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera or next(v2) == nil then
		return
	end

	local position = currentCamera.CFrame.Position
	local v3 = math.tan(math.rad(currentCamera.FieldOfView) / 2) * 2

	local v4, v5 = scales()
	local v6 = math.max(v4 * 0.018, 8 / math.max(currentCamera.ViewportSize.Y, 1))
	local v7 = math.max(v4 * 0.026, v6)
	local character = LocalPlayer.Character
	local team

	if character then
		team = character:GetAttribute("Team")
	end

	for k, v8 in v2 do
		local gui = v8.gui
		local adornee = gui.Adornee

		if not (adornee and adornee:IsA("BasePart")) then
			continue
		end

		local v9 = (adornee.Position - position).Magnitude * v3
		local v10 = math.max(1.1, v9 * 0.04) * v5
		local v11 = math.clamp(v4 * 0.6, v9 * v6, v9 * v7)

		if team ~= nil and k ~= character and k:GetAttribute("Team") == team then
			v11 *= 1.75
		end

		gui.Size = UDim2.fromScale(v10 * 2.6, v10)
		gui.StudsOffsetWorldSpace = Vector3.new(0, v11 + 1.4 + 0.25 + v10 / 2, 0)
	end
end

function CallForPass.OnStart()
	RunService:BindToRenderStep("CallForPass", Enum.RenderPriority.Camera.Value + 1, step)
	RunService:BindToRenderStep("CallForPassSize", Enum.RenderPriority.Last.Value + 100, sizeBadges)

	task.spawn(function()
		local mannequin = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Mannequin", 30)

		for _, childName in v do
			local inputAction

			if mannequin then
				inputAction = mannequin:WaitForChild(childName, 30)
			end

			if inputAction and inputAction:IsA("InputAction") then
				table.insert(inputActions, inputAction)
			end
		end
	end)
end

return CallForPass