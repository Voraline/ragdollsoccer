local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")

local color = Color3.fromHex("171512")
local color2 = Color3.new(1, 1, 1)

local v = nil
local LocalPlayer = Players.LocalPlayer

local function on(): boolean -- 2 equivalent calls inferred from this helper
	return v ~= nil and v.colorSides() == true
end

local function isLight(lerped: Color3): boolean -- 1 equivalent call inferred from this helper
	return 0.299 * lerped.R + 0.587 * lerped.G + 0.114 * lerped.B > 0.62
end

local v2 = {}

local function render(p, state)
	local v3 = on() -- inferred equivalent call
	local v4

	if v3 then
		v4 = v.localLine(state.source)
	end

	if v4 then
		p.AutoLocalize = false
		state.shown = v4

		if p.Text ~= v4 then
			p.Text = v4
		end
	elseif state.shown ~= nil then
		state.shown = nil
		p.AutoLocalize = state.auto

		if p.Text ~= state.source then
			p.Text = state.source
		end
	end
end

local function relabel(p)
	local v3 = v2[p]

	if not v3 or v3.shown ~= nil and p.Text == v3.shown then
		return
	end

	v3.source = p.Text
	render(p, v3)
end

local function watchLine(label)
	if not label or not label:IsA("TextLabel") or v2[label] then
		return
	end

	local v3 = { auto = label.AutoLocalize, source = label.Text, shown = nil }
	v2[label] = v3
	label:GetPropertyChangedSignal("Text"):Connect(function()
		local v4 = label
		local v5 = v2[v4]

		if v5 then
			if v5.shown ~= nil and v4.Text == v5.shown then
				return
			end

			v5.source = v4.Text
			render(v4, v5)
		end
	end)
	label.Destroying:Once(function()
		v2[label] = nil
	end)
	render(label, v3)
end

local function relabelAll() -- 1 equivalent call inferred from this helper
	for k, v3 in v2 do
		render(k, v3)
	end
end

local v3 = {}
local v4 = {}

local function paintTile(instance, childName: string)
	if not instance then
		return
	end

	local label = instance:FindFirstChild("Label")

	if not (label and label:IsA("TextLabel")) then
		return
	end

	local guiObject = instance:FindFirstChild("Fill")

	if guiObject then
		if not guiObject:IsA("GuiObject") then
			guiObject = instance
		end
	else
		guiObject = instance
	end

	local uiGradient = guiObject:FindFirstChildOfClass("UIGradient")
	local v5 = v3[instance]

	if not v5 then
		v5 = {
			grad = 0,
			fill = 0,
			text = 0,
			ink = 0,
			auto = 0,
			painted = false
		}
		local grad

		if uiGradient then
			grad = uiGradient.Color
		end

		v5.grad = grad
		local fill

		if guiObject:IsA("GuiObject") then
			fill = guiObject.BackgroundColor3
		end

		v5.fill = fill
		v5.text = label.Text
		v5.ink = label.TextColor3
		v5.auto = label.AutoLocalize

		v3[instance] = v5
		instance.Destroying:Once(function()
			v3[instance] = nil
		end)
	end

	local v6 = on() -- inferred equivalent call
	local v7

	if v6 then
		v7 = v.club(childName)
	end

	local backgroundColor

	if v7 then
		backgroundColor = v.teamColor(childName)
	end

	if v7 and backgroundColor then
		v5.painted = true

		if uiGradient then
			local lerped = backgroundColor:Lerp(color2, 0.5)
			local color3

			if childName == "Blue" then
				color3 = ColorSequence.new(backgroundColor, lerped)
			else
				color3 = ColorSequence.new(lerped, backgroundColor)
			end

			uiGradient.Color = color3
		elseif guiObject:IsA("GuiObject") then
			guiObject.BackgroundColor3 = backgroundColor
		end

		label.AutoLocalize = false
		v.fitName(label, childName, v.tileName(string.upper(v7)))
		local textColor

		if isLight(backgroundColor:Lerp(color2, 0.25)) then -- inferred equivalent call
			textColor = color
		else
			textColor = v5.ink
		end

		label.TextColor3 = textColor
	elseif v5.painted then
		v5.painted = false

		if uiGradient and v5.grad then
			uiGradient.Color = v5.grad
		elseif guiObject:IsA("GuiObject") and v5.fill then
			guiObject.BackgroundColor3 = v5.fill
		end

		v.unfit(label)
		label.AutoLocalize = v5.auto
		label.Text = v5.text
		label.TextColor3 = v5.ink
	end
end

local function paintBoard(instance)
	for _, childName in { "Blue", "Red" } do
		paintTile(instance:FindFirstChild(childName), childName)
	end
end

local function paintAll()
	for i = #v4, 1, -1 do
		local v5 = v4[i]

		if v5.Parent == nil then
			table.remove(v4, i)
		else
			paintBoard(v5)
		end
	end

	relabelAll() -- inferred equivalent call
end

local function addBoard(p) -- 2 equivalent calls inferred from this helper
	if p and not table.find(v4, p) then
		table.insert(v4, p)
		paintBoard(p)
	end
end

local function watchScreen(surfaceGui)
	if not surfaceGui:IsA("SurfaceGui") or surfaceGui.Name ~= "ScoreDisplay" then
		return
	end

	addBoard(surfaceGui:FindFirstChild("Board")) -- inferred equivalent call
	local status = surfaceGui:FindFirstChild("Status")
	watchLine(status and status:FindFirstChild("Label"))
end

local function watchScoreboard(screenGui)
	if screenGui.Name ~= "Scoreboard" or not screenGui:IsA("ScreenGui") then
		return
	end

	local status = screenGui:WaitForChild("Status", 5)
	watchLine(status and status:WaitForChild("Label", 5))
end

return {
	OnStart = function()
		local clubSides = Game:FindFirstChild("ClubSides")

		if not (clubSides and clubSides:IsA("ModuleScript")) then
			return
		end

		local success, result = pcall(require, clubSides)

		if not success or type(result) ~= "table" or type(result.colorSides) ~= "function" then
			warn("[TeamColors] Shared.Game.ClubSides has no colour sides: off")
			return
		end

		v = result
		v.warm()

		local playerGui = LocalPlayer:WaitForChild("PlayerGui")

		for _, child in playerGui:GetChildren() do
			task.spawn(watchScoreboard, child)
		end

		playerGui.ChildAdded:Connect(function(child)
			task.spawn(watchScoreboard, child)
		end)

		local function watchMenu(gameUI) -- 1 equivalent call inferred from this helper
			local playMenu = gameUI and gameUI:FindFirstChild("PlayMenu", true)
			local quickPlay = playMenu and playMenu:FindFirstChild("QuickPlay", true)
			local match = quickPlay and quickPlay:FindFirstChild("Match", true)
			addBoard(match) -- inferred equivalent call
		end
		task.spawn(function()
			watchMenu(playerGui:WaitForChild("GameUI", 60)) -- inferred equivalent call
		end)
		playerGui.ChildAdded:Connect(function(child)
			if child.Name == "GameUI" then
				task.defer(watchMenu, child)
			end
		end)

		task.spawn(function()
			local stadiumBackground = workspace:WaitForChild("StadiumBackground", 60)

			if not stadiumBackground then
				return
			end

			for _, descendant in stadiumBackground:GetDescendants() do
				watchScreen(descendant)
			end

			stadiumBackground.DescendantAdded:Connect(function(descendant)
				if
					descendant.Name == "ScoreDisplay"
					or descendant.Name == "Board"
					or descendant.Name == "Status"
					or descendant.Name == "Label"
				then
					task.defer(function()
						local scoreDisplay = descendant:FindFirstAncestor("ScoreDisplay") or descendant

						if scoreDisplay:IsA("SurfaceGui") then
							watchScreen(scoreDisplay)
						end
					end)
				end
			end)
		end)

		local flag = false
		local function soon() -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end

			flag = true
			task.defer(function()
				flag = false
				paintAll()
			end)
		end

		for _, v5 in {
			v.COLORS_ATTR,
			"ClubSides",
			"ClubBlueName",
			"ClubRedName",
			"ClubBlueColor",
			"ClubRedColor"
		} do
			workspace:GetAttributeChangedSignal(v5):Connect(soon)
		end

		LocalPlayer:GetAttributeChangedSignal("InTutorial"):Connect(function()
			if workspace:GetAttribute(v.COLORS_ATTR) ~= nil then
				v.repaint()
				soon() -- inferred equivalent call
			end
		end)
		soon() -- inferred equivalent call
	end
}