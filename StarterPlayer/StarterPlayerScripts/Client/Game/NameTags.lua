local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Settings = script.Parent:FindFirstChild("Settings")
local module

if Settings and Settings:IsA("ModuleScript") then
	module = require(Settings)
else
	module = nil
end

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local clubs = Game:FindFirstChild("Clubs")
local module2

if clubs and clubs:IsA("ModuleScript") then
	module2 = require(clubs)
else
	module2 = nil
end

local v = nil

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color = Color3.new(1, 1, 1)

local color2 = Color3.fromRGB(23, 21, 18)

local v2 = Enum.RenderPriority.Last.Value + 100

local NameTags = {}
NameTags.ROOM = 1.75
local v3 = {}
local v4 = false

local function origin()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return nil
	end

	local position = currentCamera.CFrame.Position
	local position2 = currentCamera.Focus.Position

	if (position2 - position).Magnitude <= 90 then
		return position2
	end

	return position
end

local function limits()
	if module and module.get("NameTags") == false then
		return false, 0, 1, nil
	end

	local nameTagDistance

	if module then
		nameTagDistance = module.get("NameTagDistance")
	end

	local NAME_TAG_ALL

	if module then
		NAME_TAG_ALL = module.NAME_TAG_ALL
	end

	if type(nameTagDistance) ~= "number" or type(NAME_TAG_ALL) == "number" and NAME_TAG_ALL <= nameTagDistance then
		return true, 1e999, 1, nil
	end

	local v5 = math.max(nameTagDistance, 0) / 0.213
	local v6 = true
	local v7 = math.max(v5 * 0.15, 5)
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return true, v5, v7, nil
	end

	local position = currentCamera.CFrame.Position
	local position2 = currentCamera.Focus.Position

	if (position2 - position).Magnitude <= 90 then
		return v6, v5, v7, position2
	end

	return v6, v5, v7, position
end

local function alphaAt(vector3: Vector3, flag: boolean, p: number, p2: number, vector3_2: Vector3?) -- 2 equivalent calls inferred from this helper
	if not flag then
		return 0
	end

	if vector3_2 then
		return (math.clamp((p - (vector3 - vector3_2).Magnitude) / p2, 0, 1))
	end

	return 1
end

function NameTags.shown(): boolean
	return not module or module.get("NameTags") ~= false
end

function NameTags.alpha(vector3: Vector3)
	local v5, v6, v7, v8 = limits()
	return alphaAt(vector3, v5, v6, v7, v8) -- inferred equivalent call
end

function NameTags.scale()
	local v5 = not (module and module.nameTagScale) and 1 or module.nameTagScale()
	return if type(v5) == "number" and v5 > 0 then v5 else 1
end

local function kitColor(team: string)
	if module2 and (workspace:GetAttribute(module2.MATCH) == true or workspace:GetAttribute("ClubSides") == true) then
		local attribute = workspace:GetAttribute(module2.sideAttr(team, "Color"))

		if typeof(attribute) == "Color3" then
			return attribute
		end
	end

	local v5 = MannequinRig.PRESETS[team]
	return if v5 and typeof(v5.Kit) == "Color3" then v5.Kit else nil
end

function NameTags.teammateColor(instance)
	local character = LocalPlayer.Character
	local team

	if character then
		team = character:GetAttribute("Team")
	end

	if
		instance
		and instance ~= character
		and (team == "Blue" or team == "Red")
		and instance:GetAttribute("Team") == team
	then
		return kitColor(team)
	end

	return nil
end

local function size(p, height: number) -- 1 equivalent call inferred from this helper
	p.height = height
	p.gui.Size = UDim2.fromScale(height * 12, height * 1.75)
	p.gui.StudsOffsetWorldSpace = Vector3.new(0, height * 1.75 / 2 + 1.4, 0)
end

local function fade(state, alpha: number)
	if alpha == state.alpha or alpha > 0 and alpha < 1 and math.abs(alpha - state.alpha) < 0.01 then
		return
	end

	state.alpha = alpha
	state.label.TextTransparency = 1 - alpha
	state.label.TextStrokeTransparency = 1 - alpha * 0.4
	local ping = state.ping

	if ping then
		ping.TextTransparency = 1 - alpha
		ping.TextStrokeTransparency = 1 - alpha * 0.4
	end
end

function NameTags.mark(parent)
	local teammate = Instance.new("ImageLabel")
	teammate.Name = "Teammate"
	teammate.AnchorPoint = Vector2.new(0.5, 0)
	teammate.Position = UDim2.fromScale(0.5, 0)
	teammate.Size = UDim2.fromScale(0.075, 0.39999999999999997)
	teammate.BackgroundTransparency = 1
	teammate.Image = "rbxassetid://73190982911342"
	teammate.ImageColor3 = color2
	teammate.Visible = false
	local fill = Instance.new("ImageLabel")
	fill.Name = "Fill"
	fill.AnchorPoint = Vector2.new(0.5, 1 / 3)
	fill.Position = UDim2.fromScale(0.5, 1 / 3)
	fill.Size = UDim2.fromScale(0.82, 0.82)
	fill.BackgroundTransparency = 1
	fill.Image = "rbxassetid://73190982911342"
	fill.Parent = teammate
	teammate.Parent = parent
	return { edge = teammate, fill = fill }
end

function NameTags.paintMark(p, imageColor: Color3?, p2: number)
	if imageColor then
		p.fill.ImageColor3 = imageColor
		p.fill.ImageTransparency = 1 - p2
		p.edge.ImageTransparency = 1 - p2 * 0.4
	end

	p.edge.Visible = imageColor ~= nil
end

local function placePing(state)
	local ping = state.ping

	if not (ping and ping.Visible) then
		return
	end

	local x = state.label.AbsoluteSize.X

	if x <= 0 then
		return
	end

	local v5 = 0.5 + state.label.TextBounds.X / 2 / x + 0.024999999999999998

	if math.abs(ping.Position.X.Scale - v5) > 0.001 then
		ping.Position = UDim2.fromScale(v5, 1)
	end
end

local function writePing(state)
	local v5

	if v4 and v then
		v5 = v.of(state.player)
	end

	local ping = state.ping

	if v5 == nil then
		if ping and ping.Visible then
			ping.Visible = false
		end
	else
		if not ping then
			ping = Instance.new("TextLabel")
			ping.Name = "Ping"
			ping.AutoLocalize = false
			ping.BackgroundTransparency = 1
			ping.AnchorPoint = Vector2.new(0, 1)
			ping.Position = UDim2.fromScale(0.5, 1)
			ping.Size = UDim2.fromScale(0.5, 17 / 35)
			ping.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
			ping.TextScaled = true
			ping.TextStrokeColor3 = color2
			ping.TextTransparency = 1 - state.alpha
			ping.TextStrokeTransparency = 1 - state.alpha * 0.4
			ping.TextXAlignment = Enum.TextXAlignment.Left
			ping.TextYAlignment = Enum.TextYAlignment.Bottom
			ping.Parent = state.gui
			state.ping = ping

			table.insert(state.connections, state.label:GetPropertyChangedSignal("TextBounds"):Connect(function()
				placePing(state)
			end))
		end

		local text = v.text(v5) .. "ms"

		if ping.Text ~= text then
			ping.Text = text
		end

		ping.TextColor3 = v.color(v5)

		if not ping.Visible then
			ping.Visible = true
		end

		placePing(state)
	end
end

local function addTag(instance)
	if instance == LocalPlayer or v3[instance] then
		return
	end

	local nameTag = Instance.new("BillboardGui")
	nameTag.Name = "NameTag"
	nameTag.ResetOnSpawn = false
	nameTag.AlwaysOnTop = true
	nameTag.LightInfluence = 0
	nameTag.Active = false
	nameTag.Enabled = false
	local displayName = Instance.new("TextLabel")
	displayName.Name = "DisplayName"
	displayName.AutoLocalize = false
	displayName.BackgroundTransparency = 1
	displayName.AnchorPoint = Vector2.new(0.5, 1)
	displayName.Position = UDim2.fromScale(0.5, 1)
	displayName.Size = UDim2.fromScale(1, 4 / 7)
	displayName.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	displayName.TextScaled = true
	displayName.TextColor3 = color
	displayName.TextStrokeColor3 = color2
	displayName.TextStrokeTransparency = 0.6
	displayName.TextXAlignment = Enum.TextXAlignment.Center
	displayName.TextYAlignment = Enum.TextYAlignment.Bottom
	displayName.Text = instance.DisplayName
	displayName.Parent = nameTag
	local v5 = {
		player = instance,
		gui = nameTag,
		label = displayName,
		character = nil,
		drawnName = instance.Name .. " (drawn)",
		height = 0.6,
		alpha = 1,
		mark = NameTags.mark(nameTag),
		ping = nil,
		connections = {}
	}
	v5.height = 0.6
	v5.gui.Size = UDim2.fromScale(7.199999999999999, 1.05)
	v5.gui.StudsOffsetWorldSpace = Vector3.new(0, 1.925, 0)

	table.insert(v5.connections, instance:GetPropertyChangedSignal("DisplayName"):Connect(function()
		displayName.Text = instance.DisplayName
	end))

	if v then
		table.insert(v5.connections, instance:GetAttributeChangedSignal(v.ATTR):Connect(function()
			if v4 then
				writePing(v5)
			end
		end))
	end

	if v4 then
		writePing(v5)
	end

	v3[instance] = v5
	nameTag.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function removeTag(p)
	local v5 = v3[p]

	if not v5 then
		return
	end

	v3[p] = nil

	for _, connection in v5.connections do
		connection:Disconnect()
	end

	v5.gui:Destroy()
end

local function headOf(state)
	local character = state.player.Character

	if character ~= state.character then
		state.character = character
		local v5

		if character then
			v5 = character.Name
		else
			v5 = state.player.Name
		end

		state.drawnName = v5 .. " (drawn)"
	end

	if not (character and character.Parent) then
		return nil
	end

	local child = workspace:FindFirstChild(state.drawnName)
	local head

	if child then
		head = child:FindFirstChild("Head")
	end

	if not (head and head:IsA("BasePart")) then
		head = character:FindFirstChild("Head")
	end

	return if head and head:IsA("BasePart") then head else nil
end

local function step()
	local inTutorial = LocalPlayer:GetAttribute("InTutorial") == true
	local v5, v6, v7, v8 = limits()
	local v9

	if v == nil or module == nil then
		v9 = false
	else
		v9 = module.get("NameTagPing") == true
	end

	if v9 ~= v4 then
		v4 = v9

		for _, v10 in v3 do
			writePing(v10)
		end
	end

	for _, v10 in v3 do
		local adornee = headOf(v10)
		local gui = v10.gui

		if gui.Adornee ~= adornee then
			gui.Adornee = adornee
		end

		local v11

		if adornee and not inTutorial and v10.player:GetAttribute("InTutorial") ~= true then
			v11 = alphaAt(adornee.Position, v5, v6, v7, v8) -- inferred equivalent call
		else
			v11 = 0
		end

		fade(v10, v11)
		local enabled = v11 > 0

		if enabled then
			NameTags.paintMark(v10.mark, NameTags.teammateColor(v10.character), v11)
		end

		if gui.Enabled ~= enabled then
			gui.Enabled = enabled
		end
	end
end

local function sizeTags()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local position = currentCamera.CFrame.Position

	local v5 = math.tan(math.rad(currentCamera.FieldOfView) / 2) * 2

	local scaled = NameTags.scale()
	local v6 = math.max(0.018 * scaled, 8 / math.max(currentCamera.ViewportSize.Y, 1))
	local v7 = math.max(0.026 * scaled, v6)
	local v8 = 0.6 * scaled

	for _, v9 in v3 do
		local adornee = v9.gui.Adornee

		if not (adornee and adornee:IsA("BasePart")) then
			continue
		end

		local v10 = (adornee.Position - position).Magnitude * v5
		local height = math.max(math.clamp(v8, v10 * v6, v10 * v7), 0.01)

		if math.abs(height - v9.height) > v9.height * 0.01 then
			size(v9, height) -- inferred equivalent call
		end
	end
end

function NameTags.OnStart()
	local ping = Game:WaitForChild("Ping", 10)

	if ping and ping:IsA("ModuleScript") then
		local success, result = pcall(require, ping)

		if not success or type(result) ~= "table" then
			result = nil
		end

		v = result
	end

	Players.PlayerAdded:Connect(addTag)
	Players.PlayerRemoving:Connect(removeTag)

	for _, v5 in Players:GetPlayers() do
		addTag(v5)
	end

	RunService:BindToRenderStep("NameTags", Enum.RenderPriority.Camera.Value + 1, step)
	RunService:BindToRenderStep("NameTagsSize", v2, sizeTags)
end

return NameTags