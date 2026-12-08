local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local InstantReplay = require((Game:WaitForChild("InstantReplay")))
local MatchLink = require((Game:WaitForChild("MatchLink")))
local Recorder = require((script:WaitForChild("Recorder")))
local Director = require((script:WaitForChild("Director")))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((script.Parent:WaitForChild("GameCamera")))
local Button = require((script.Parent:WaitForChild("UI"):WaitForChild("Button")))

local NameTags = script.Parent:FindFirstChild("NameTags")
local module

if NameTags and NameTags:IsA("ModuleScript") then
	module = require(NameTags)
else
	module = nil
end

local LocalPlayer = Players.LocalPlayer

local InstantReplay2 = {}
InstantReplay2.DIP_IN = 0.12
InstantReplay2.DIP_OUT = 0.22
InstantReplay2.TEMPLATE = "Replay"
local color = Color3.fromHex("FFF9EB")

local v = nil
local v2 = nil
local v3 = {}
local v4 = nil
local v5 = nil
local instantReplaySkip = nil
local isStudio = RunService:IsStudio()

local function now() -- 3 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function tween(instance, duration: number, goal, p)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local function v6(): boolean
	return false
end

local function inRound(): boolean
	if LocalPlayer:GetAttribute("PrivateSpectating") == true then
		return true
	end

	local character = LocalPlayer.Character
	local v7 = LocalPlayer:GetAttribute("InTutorial") == true and LocalPlayer:GetAttribute("InBotMatch") ~= true
	return character ~= nil and character:GetAttribute("Team") ~= nil and not (v7 or v6())
end

local function awayFromServer()
	return LocalPlayer:GetAttribute("InTutorial") == true
		or (LocalPlayer:GetAttribute("InBotMatch") == true or MatchLink.isLocal())
end

local function groundY() -- 2 equivalent calls inferred from this helper
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local groundCollider = field_Roblox and field_Roblox:FindFirstChild("GroundCollider")

	if groundCollider and groundCollider:IsA("BasePart") then
		return groundCollider.Position.Y + groundCollider.Size.Y / 2
	end

	return 0
end

local function find(instance, items)
	for _, childName in items do
		instance = instance and instance:FindFirstChild(childName)
	end

	return instance
end

local function keyText(): nil | string -- 1 equivalent call inferred from this helper
	local lastInputType = UserInputService:GetLastInputType()

	if lastInputType == Enum.UserInputType.Touch then
		return nil
	end

	if lastInputType.Name:sub(1, 7) == "Gamepad" then
		return "A"
	end

	return "SPACE"
end

local skip

local v7 = {
	TopLeft = Vector2.new(-1, -1),
	TopRight = Vector2.new(1, -1),
	BottomLeft = Vector2.new(-1, 1),
	BottomRight = Vector2.new(1, 1)
}

local function buildUi(): boolean
	if v5 then
		return true
	end

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("GameUI")
	local guiObject = gameUI and gameUI:FindFirstChild(InstantReplay2.TEMPLATE)

	if not (guiObject and guiObject:IsA("GuiObject")) then
		warn("[InstantReplay] no GameUI." .. InstantReplay2.TEMPLATE .. ": the replay plays without its overlay")
		return false
	end

	local instantReplay = Instance.new("ScreenGui")
	instantReplay.Name = "InstantReplay"
	instantReplay.IgnoreGuiInset = true
	instantReplay.ResetOnSpawn = false
	instantReplay.DisplayOrder = 8
	instantReplay.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	instantReplay.Enabled = false
	local v8 = guiObject:Clone()
	v8.Visible = true
	v8.Parent = instantReplay
	instantReplay.Parent = LocalPlayer:WaitForChild("PlayerGui")
	v4 = instantReplay
	local corners2 = {}
	local corners = v8:FindFirstChild("Corners")

	if corners then
		for childName in v7 do
			local guiObject2 = corners:FindFirstChild(childName)

			if not (guiObject2 and guiObject2:IsA("GuiObject")) then
				continue
			end

			local backgroundTransparenciesByGuiObject = {}

			for _, guiObject3 in guiObject2:GetChildren() do
				if guiObject3:IsA("GuiObject") then
					backgroundTransparenciesByGuiObject[guiObject3] = guiObject3.BackgroundTransparency
				end
			end

			corners2[childName] = {
				frame = guiObject2,
				at = guiObject2.Position,
				lines = backgroundTransparenciesByGuiObject
			}
		end
	end

	local rec = v8:FindFirstChild("Rec")
	local skip2 = v8:FindFirstChild("Skip")

	local save = v8:FindFirstChild("Save")

	if save then
		save.Visible = false
	end

	local guiObject2 = v8

	for _, childName in { "Skip", "Fill" } do
		guiObject2 = guiObject2 and guiObject2:FindFirstChild(childName)
	end

	local label = v8

	for _, childName in { "Skip", "Fill", "Content", "Label" } do
		label = label and label:FindFirstChild(childName)
	end

	local v9 = v8

	for _, childName in { "Skip", "Votes", "Panel", "Count" } do
		v9 = v9 and v9:FindFirstChild(childName)
	end

	local uiScale

	if v9 then
		uiScale = v9:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		uiScale.Parent = v9
	end

	local v10 = {
		frame = v8,
		dip = v8:FindFirstChild("Dip"),
		corners = corners2,
		rec = rec,
		recAt = 0,
		dot = 0,
		button = 0,
		buttonAt = 0,
		fill = 0,
		fillColor = 0,
		label = 0,
		labelText = 0,
		key = 0,
		keyLabel = 0,
		votes = 0,
		count = 0,
		pop = 0,
		bar = 0,
		unbind = nil,
		save = 0,
		saveAt = 0
	}
	local recAt

	if rec then
		recAt = rec.Position
	end

	v10.recAt = recAt
	local dot = v8

	for _, childName in { "Rec", "Dot" } do
		dot = dot and dot:FindFirstChild(childName)
	end

	v10.dot = dot
	v10.button = skip2
	local buttonAt

	if skip2 then
		buttonAt = skip2.Position
	end

	v10.buttonAt = buttonAt
	v10.fill = guiObject2
	local fillColor

	if guiObject2 and guiObject2:IsA("GuiObject") then
		fillColor = guiObject2.BackgroundColor3
	end

	v10.fillColor = fillColor
	v10.label = label
	local labelText

	if label and label:IsA("TextLabel") then
		labelText = label.Text
	end

	v10.labelText = labelText
	local v11 = v8

	for _, childName in { "Skip", "Fill", "Content", "Key" } do
		v11 = v11 and v11:FindFirstChild(childName)
	end

	v10.key = v11
	local keyLabel = v8

	for _, childName in { "Skip", "Fill", "Content", "Key", "Label" } do
		keyLabel = keyLabel and keyLabel:FindFirstChild(childName)
	end

	v10.keyLabel = keyLabel
	local votes = v8

	for _, childName in { "Skip", "Votes" } do
		votes = votes and votes:FindFirstChild(childName)
	end

	v10.votes = votes
	v10.count = v9
	v10.pop = uiScale

	for _, childName in { "Skip", "Votes", "Panel", "Bar", "Fill" } do
		v8 = v8 and v8:FindFirstChild(childName)
	end

	v10.bar = v8

	v10.save = save
	local saveAt

	if save then
		saveAt = save.Position
	end

	v10.saveAt = saveAt
	v5 = v10

	return true
end

local function voteButton(flag: boolean)
	if not v5 then
		return
	end

	local button = v5.button

	if flag then
		if v5.fill and v5.fillColor then
			v5.fill.BackgroundColor3 = v5.fillColor
		end

		if v5.label and v5.labelText then
			local label = v5.label
			local text

			if v2 and v2.skipText then
				text = v2.skipText
			else
				text = v5.labelText
			end

			label.Text = text
		end

		local text = keyText() -- inferred equivalent call

		if v5.key then
			v5.key.Visible = text ~= nil
		end

		if v5.keyLabel and text then
			v5.keyLabel.Text = text
		end

		if not v5.unbind and button and button:IsA("GuiButton") then
			v5.unbind = Button.bind(button, {
				onActivated = function()
					skip()
				end
			})
		end
	else
		if v5.unbind then
			v5.unbind()
			v5.unbind = nil
		end

		local scale = button and button:FindFirstChild("Scale")

		if scale and scale:IsA("UIScale") then
			local back = Enum.EasingStyle.Back
			TweenService:Create(scale, TweenInfo.new(0.25, back or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Scale = 1
			}):Play()
		end

		if v5.fill then
			TweenService:Create(v5.fill, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = color
			}):Play()
		end

		if v5.label then
			v5.label.Text = "VOTED"
		end

		if v5.key then
			v5.key.Visible = false
		end
	end
end

local function showVotes(p, flag: boolean?) -- 1 equivalent call inferred from this helper
	if not (v5 and v5.votes) then
		return
	end

	local need = p.need
	v5.votes.Visible = need ~= nil

	if not need then
		return
	end

	local v8 = math.min(p.count, need)

	if v5.count then
		v5.count.Text = string.format("%d/%d", v8, need)
	end

	if v5.bar then
		local udim = UDim2.fromScale(v8 / math.max(need, 1), 1)

		if flag then
			local bar = v5.bar
			local quart = Enum.EasingStyle.Quart
			TweenService:Create(bar, TweenInfo.new(0.3, quart or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = udim
			}):Play()
		else
			v5.bar.Size = udim
		end
	end

	if flag and v5.pop then
		v5.pop.Scale = 1.3
		local pop = v5.pop
		local back = Enum.EasingStyle.Back
		TweenService:Create(pop, TweenInfo.new(0.35, back or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end
end

local function shifted(udim: UDim2, x: number, y: number) -- 4 equivalent calls inferred from this helper
	return UDim2.new(udim.X.Scale + x, udim.X.Offset, udim.Y.Scale + y, udim.Y.Offset)
end

local function placeSave()
	local save = v5 and v5.save
	local button = v5 and v5.button
	local v8 = v4

	if not (save and button and v5.buttonAt and v8) then
		return nil
	end

	local v9 = v8.AbsoluteSize

	if v9.Y < 1 then
		v9 = workspace.CurrentCamera.ViewportSize
	end

	local v10 = button.Size.X.Scale * v9.X + button.Size.X.Offset
	local v11 = button.Size.Y.Scale * v9.Y + button.Size.Y.Offset
	local uiAspectRatioConstraint = button:FindFirstChildOfClass("UIAspectRatioConstraint")

	if uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > 0 then
		v11 = math.min(v10, v11 * uiAspectRatioConstraint.AspectRatio) / uiAspectRatioConstraint.AspectRatio
	end

	local v12 = v5.buttonAt.Y.Scale * v9.Y + v5.buttonAt.Y.Offset - v11 * button.AnchorPoint.Y
	local votes = v5.votes

	if votes and votes:IsA("GuiObject") and votes.Visible then
		v12 -= (votes.Size.Y.Scale - votes.Position.Y.Scale) * v11
	end

	local v13 = v12 - 0.14 * v11
	return UDim2.new(v5.buttonAt.X.Scale, v5.buttonAt.X.Offset, v13 / v9.Y, 0)
end

local function overlay(flag: boolean, transition: number)
	if not v5 then
		return
	end

	local v8

	if flag then
		v8 = Enum.EasingStyle.Quart
	else
		v8 = Enum.EasingStyle.Quad
	end

	for k, corner in v5.corners do
		local v9 = v7[k] * 0.035
		local position = shifted(corner.at, v9.X, v9.Y) -- inferred equivalent call

		if flag then
			corner.frame.Position = position

			for k2 in corner.lines do
				k2.BackgroundTransparency = 1
			end
		end

		local frame = corner.frame

		if flag then
			position = corner.at
		end

		TweenService:Create(frame, TweenInfo.new(transition, v8 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = position
		}):Play()

		for instance, line in corner.lines do
			TweenService:Create(
				instance,
				TweenInfo.new(transition, v8 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = not flag and 1 or line
				}
			):Play()
		end
	end

	if v5.rec and v5.recAt then
		local position = shifted(v5.recAt, -0.3, 0) -- inferred equivalent call

		if flag then
			v5.rec.Position = position
		end

		local rec = v5.rec

		if flag then
			position = v5.recAt
		end

		TweenService:Create(rec, TweenInfo.new(transition, v8 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = position
		}):Play()
	end

	if v5.button and v5.buttonAt then
		local position = shifted(v5.buttonAt, 0.3, 0) -- inferred equivalent call

		if flag then
			v5.button.Position = position
		end

		local button = v5.button

		if flag then
			position = v5.buttonAt
		end

		TweenService:Create(button, TweenInfo.new(transition, v8 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = position
		}):Play()
	end

	if v5.save and v5.save.Visible then
		if flag then
			v5.saveAt = placeSave() or v5.saveAt
		end

		local saveAt = v5.saveAt
		local position = shifted(saveAt, 0.3, 0) -- inferred equivalent call

		if flag then
			v5.save.Position = position
		end

		local save = v5.save

		if flag then
			position = saveAt
		end

		TweenService:Create(save, TweenInfo.new(transition, v8 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = position
		}):Play()
	end
end

local function blink(clock: number) -- 1 equivalent call inferred from this helper
	local dot = v5 and v5.dot

	if dot and dot:IsA("GuiObject") then
		local backgroundTransparency = clock % 1 < 0.6 and 0 or 1

		if dot.BackgroundTransparency ~= backgroundTransparency then
			dot.BackgroundTransparency = backgroundTransparency
		end
	end
end

local function dip(flag: boolean, duration: number) -- 4 equivalent calls inferred from this helper
	local dip2 = v5 and v5.dip

	if dip2 then
		dip2.Visible = true
		local sine = Enum.EasingStyle.Sine
		TweenService:Create(dip2, TweenInfo.new(duration, sine or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = flag and 0 or 1
		}):Play()
	end
end

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)

local function makeTag(text: string)
	local instantReplayName = Instance.new("BillboardGui")
	instantReplayName.Name = "InstantReplayName"
	instantReplayName.ResetOnSpawn = false
	instantReplayName.AlwaysOnTop = true
	instantReplayName.LightInfluence = 0
	instantReplayName.Active = false
	instantReplayName.Enabled = false
	local displayName = Instance.new("TextLabel")
	displayName.Name = "DisplayName"
	displayName.AutoLocalize = false
	displayName.BackgroundTransparency = 1
	displayName.Size = UDim2.fromScale(1, 1)
	displayName.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	displayName.TextScaled = true
	displayName.TextColor3 = Color3.new(1, 1, 1)
	displayName.TextStrokeColor3 = Color3.fromRGB(23, 21, 18)
	displayName.TextStrokeTransparency = 0.6
	displayName.TextYAlignment = Enum.TextYAlignment.Bottom
	displayName.Text = text
	displayName.Parent = instantReplayName
	instantReplayName.Size = UDim2.fromScale(4.800000000000001, 0.4)
	instantReplayName.StudsOffsetWorldSpace = Vector3.new(0, 1.6, 0)
	instantReplayName.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return instantReplayName
end

local function placeTags(data)
	local currentCamera = workspace.CurrentCamera
	local position = currentCamera.CFrame.Position

	local v8 = math.tan(math.rad(currentCamera.FieldOfView) / 2) * 2

	local v9 = not module or module.shown()

	for _, tag in data.tags do
		local copy = nil

		for _, head in tag.heads do
			if data.shown[head] then
				copy = data.tracks[head].copy
				break
			end
		end

		local gui = tag.gui

		if gui.Adornee ~= copy then
			gui.Adornee = copy
		end

		local enabled = not (copy == nil) and v9

		if gui.Enabled ~= enabled then
			gui.Enabled = enabled
		end

		if not copy then
			continue
		end

		local v10 = (copy.Position - position).Magnitude * v8
		local height = math.clamp(0.4, v10 * 0.014, v10 * 0.02)

		if not (math.abs(height - tag.height) > 0.01 * tag.height) then
			continue
		end

		tag.height = height
		gui.Size = UDim2.fromScale(height * 12, height)
		gui.StudsOffsetWorldSpace = Vector3.new(0, height / 2 + 1.4, 0)
	end
end

local localTransparencyModifiers = {}
local billboardGuis = {}

local function hideLive()
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model:IsA("Model") and (model.Parent == workspace or model:GetAttribute("BotMatchBody") == true)) then
			continue
		end

		for _, folder in { model, workspace:FindFirstChild(model.Name .. " (drawn)") } do
			for _, part in folder:GetDescendants() do
				if not (part:IsA("BasePart") and part.LocalTransparencyModifier < 1 and part.Transparency < 1) then
					continue
				end

				localTransparencyModifiers[part] = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
			end
		end
	end

	local ballView = workspace:FindFirstChild("BallView")

	if ballView and ballView:IsA("BasePart") and ballView.LocalTransparencyModifier < 1 then
		localTransparencyModifiers[ballView] = ballView.LocalTransparencyModifier
		ballView.LocalTransparencyModifier = 1
	end

	for _, billboardGui in LocalPlayer.PlayerGui:GetChildren() do
		if not (billboardGui:IsA("BillboardGui") and billboardGui.Enabled and billboardGui.Name ~= "InstantReplayName") then
			continue
		end

		table.insert(billboardGuis, billboardGui)
		billboardGui.Enabled = false
	end
end

local function showLive() -- 1 equivalent call inferred from this helper
	for k, localTransparencyModifier in localTransparencyModifiers do
		if k.LocalTransparencyModifier == 1 then
			k.LocalTransparencyModifier = localTransparencyModifier
		end
	end

	table.clear(localTransparencyModifiers)

	for _, v8 in billboardGuis do
		v8.Enabled = true
	end

	table.clear(billboardGuis)
end

local function controlsOff(controls)
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

	if playerScripts then
		for _, inputContext in playerScripts:GetChildren() do
			if not (inputContext:IsA("InputContext") and inputContext.Priority < 200 and inputContext.Name ~= "InstantReplaySkip") then
				continue
			end

			for _, inputAction in inputContext:GetDescendants() do
				if not (inputAction:IsA("InputAction") and inputAction.Enabled) then
					continue
				end

				controls[inputAction] = true
				inputAction.Enabled = false
			end
		end
	end
end

local function liveBack(data)
	if not v3[data] then
		return
	end

	v3[data] = nil

	for k in data.controls do
		k.Enabled = true
	end

	if instantReplaySkip then
		instantReplaySkip:SetEnabled(false)
	end

	local gameUI = LocalPlayer.PlayerGui:FindFirstChild("GameUI")

	if gameUI and gameUI:IsA("ScreenGui") and data.hadGameUi then
		gameUI.Enabled = true
	end

	if data.hadLock then
		GameCamera.setLocked(true)
	end
end

local function framesAt(state, p: number)
	local frames = state.frames
	local cursor = state.cursor

	while cursor < #frames and frames[cursor + 1].t <= p do
		cursor += 1
	end

	while cursor > 1 and p < frames[cursor].t do
		cursor -= 1
	end

	state.cursor = cursor
	local frame = frames[cursor]
	local v8 = frames[cursor + 1] or frame
	local v9 = v8.t - frame.t
	return frame, v8, not (v9 > 0.0001) and 0 or math.clamp((p - frame.t) / v9, 0, 1)
end

local function sampleAt(p, p2: number)
	if p.clip then
		return p.clip.sample(p2)
	end

	local v8, v9, v10 = framesAt(p, p2)

	local result = {}
	local v11 = nil

	for _, id in v8.ids do
		local track = Recorder.track(id)

		if not (track and (track.ball or track.pelvis)) then
			continue
		end

		local position = Recorder.position(v8, id)
		local position2 = Recorder.position(v9, id)

		if position and position2 then
			position = position:Lerp(position2, v10)
		end

		if not position then
			continue
		end

		if track.ball then
			v11 = position
		else
			result[track.owner] = position
		end
	end

	return v11, result
end

local function crossingNear(state, goal: number)
	local v8 = nil
	local v9 = nil
	local v10 = sampleAt(state, goal)

	if not v10 then
		return goal
	end

	local v11 = 1e999

	for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
		if not (part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			continue
		end

		local magnitude = (part.Position - v10).Magnitude

		if not (magnitude < v11) then
			continue
		end

		v9 = part
		v11 = magnitude
	end

	if not v9 then
		return goal
	end

	local x = v9.Position.X
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local v12 = field_Roblox and field_Roblox:IsA("Model") and x < field_Roblox:GetPivot().Position.X and -1 or 1
	local v13 = x - v12 * v9.Size.X / 2
	local v14 = nil

	for i = goal - 0.6, goal + 0.4, 1 / 120 do
		local v15 = sampleAt(state, i)

		if not v15 then
			continue
		end

		local v16 = (v15.X - v13) * v12

		if v14 and v14 <= 0 and v16 > 0 then
			v8 = i
			break
		end

		v14 = v16
	end

	state.cursor = 1
	return v8 or goal
end

local function teardown(data)
	liveBack(data)
	RunService:UnbindFromRenderStep("InstantReplayPlay")
	RunService:UnbindFromRenderStep("InstantReplayHide")

	if data.restoreConn then
		data.restoreConn:Disconnect()
	end

	showLive() -- inferred equivalent call

	for _, track in data.tracks do
		if not track.copy then
			continue
		end

		track.copy.LocalTransparencyModifier = 1
		track.copy.Parent = nil
	end

	data.folder:Destroy()

	if data.clip then
		pcall(data.clip.destroy)
	end

	for _, tag in data.tags do
		tag.gui:Destroy()
	end

	for _, net in data.nets do
		pcall(function()
			net:setDrawOffsets(nil)
		end)
	end

	workspace.CurrentCamera.FieldOfView = data.fov
	GameCamera.cut()
	Recorder.pause(false)
end

local function finish(state)
	if state.ended then
		return
	end

	state.ended = true

	if v2 == state then
		v2 = nil
	end

	if state.clip then
		local onEnd = state.clip.onEnd

		if onEnd then
			task.delay(InstantReplay2.DIP_IN + InstantReplay.TRANSITION + 0.05, onEnd)
		end
	elseif InstantReplay2.saver then
		local success, result = pcall(InstantReplay2.saver.hide, state)

		if not success then
			warn("[InstantReplay] " .. tostring(result))
		end
	end

	local function out()
		if state.playing then
			teardown(state)
		end

		dip(false, InstantReplay2.DIP_OUT) -- inferred equivalent call
		overlay(false, InstantReplay.TRANSITION)
		task.delay(InstantReplay.TRANSITION + 0.05, function()
			if v2 == nil and v4 then
				v4.Enabled = false
			end
		end)
	end

	if not state.playing then
		out()

		return
	end

	dip(true, InstantReplay2.DIP_IN) -- inferred equivalent call
	task.delay(InstantReplay2.DIP_IN, out)
end

skip = function()
	local v8 = v2

	if not v8 or v8.ended or v8.voted then
		return
	end

	if v8.need == nil or LocalPlayer:GetAttribute("PrivateSpectating") == true then
		finish(v8)
		return
	end

	v8.voted = true

	if v then
		v:FireServer("skip", v8.plan.id)
	end

	voteButton(false)
end

local takeOver

local function beginClip(state)
	local clip = state.clip
	local plan = state.plan
	local window, v8, a0, a1, b0, b1, slow = InstantReplay.window(plan)
	local from = math.max(window, clip.from)
	local to = math.min(v8, clip.to)

	if to - from < 1 then
		return false
	end

	state.from = from
	state.to = to
	state.t = from
	state.a0 = a0
	state.a1 = a1
	state.b0 = b0
	state.b1 = b1
	state.slow = slow
	state.clock = 0
	state.orbit = 0
	state.zoom = 0
	state.cursor = 1
	Recorder.pause(true)
	local instantReplay = Instance.new("Folder")
	instantReplay.Name = "InstantReplay"
	state.folder = instantReplay
	state.tracks = clip.tracks

	for _, track in clip.tracks do
		track.copy.LocalTransparencyModifier = 1
		track.copy.Parent = instantReplay
	end

	instantReplay.Parent = workspace
	state.shown = {}
	state.nets = clip.sims
	state.offsets = {}
	state.tags = {}

	for k, name in clip.names do
		state.tags[k] = {
			gui = makeTag(name),
			heads = { clip.heads[k] },
			height = 0.4
		}
	end

	local viewportSize = workspace.CurrentCamera.ViewportSize
	local plan2 = Director.plan
	local goal = plan.goal
	local v9 = groundY() -- inferred equivalent call

	local function fn(p: number)
		return sampleAt(state, p)
	end

	local keepers = clip.keepers
	local pass

	if plan.pass and from <= plan.pass then
		pass = plan.pass
	end

	state.path = plan2(from, to, goal, v9, fn, keepers, {
		pass = pass,
		strike = plan.strike,
		aspect = viewportSize.X / math.max(viewportSize.Y, 1)
	})
	state.cursor = 1
	return takeOver(state)
end

local function begin(state)
	if state.clip then
		return beginClip(state)
	end

	local plan = state.plan
	local between = Recorder.between(plan.goal - InstantReplay.BACK_MAX - 1, plan.goal + InstantReplay.AFTER + 0.5)

	if #between < 10 then
		return false
	end

	state.frames = between
	state.cursor = 1

	local v8 = crossingNear(state, plan.goal)
	local v9 = v8 - plan.goal
	local clone = table.clone(plan)
	clone.goal = v8
	local strike2

	if plan.strike then
		strike2 = plan.strike + v9
	end

	clone.strike = strike2
	local pass2

	if plan.pass then
		pass2 = plan.pass + v9
	end

	clone.pass = pass2
	local window, v10, a0, a1, b0, b1, slow = InstantReplay.window(clone)
	local from = math.max(window, between[1].t)

	if type(plan.earliest) == "number" then
		from = math.max(from, plan.earliest)
	end

	local to = math.min(v10, between[#between].t)

	if to - from < 1 then
		return false
	end

	state.from = from
	state.to = to
	state.t = from
	state.a0 = a0
	state.a1 = a1
	state.b0 = b0
	state.b1 = b1
	state.slow = slow
	state.clock = 0
	state.orbit = 0
	state.zoom = 0

	Recorder.pause(true)
	Recorder.refresh()

	local instantReplay = Instance.new("Folder")
	instantReplay.Name = "InstantReplay"
	state.folder = instantReplay
	state.tracks = {}

	for _, v11 in between do
		for _, id in v11.ids do
			if state.tracks[id] then
				continue
			end

			local track = Recorder.track(id)

			if not (track and track.copy) then
				continue
			end

			state.tracks[id] = track
			track.copy.LocalTransparencyModifier = 1
			track.copy.Parent = instantReplay
		end
	end

	instantReplay.Parent = workspace
	state.shown = {}
	state.nets = Recorder.nets()
	state.offsets = {}

	state.tags = {}
	local nameSet = {}

	for _, v11 in CollectionService:GetTagged("MannequinCharacter") do
		if v11:GetAttribute("Role") == "Goalkeeper" then
			nameSet[v11.Name] = true
		end
	end

	local displayNamesByName = {}

	for _, v11 in CollectionService:GetTagged("MannequinCharacter") do
		local displayName = v11:GetAttribute("DisplayName")

		if not (v11:GetAttribute("BotMatchBody") == true and v11:GetAttribute("Role") ~= "Goalkeeper" and type(displayName) == "string") then
			continue
		end

		displayNamesByName[v11.Name] = displayName
	end

	for k, track in state.tracks do
		if not ((track.part.Name == "Head" or track.seg == "Head") and track.owner ~= "") then
			continue
		end

		local player = Players:FindFirstChild(track.owner)
		local v11

		if player and player:IsA("Player") then
			v11 = player.DisplayName
		else
			v11 = displayNamesByName[track.owner]
		end

		if not v11 then
			continue
		end

		local v12 = state.tags[track.owner]

		if not v12 then
			v12 = { gui = makeTag(v11), heads = {}, height = 0.4 }
			state.tags[track.owner] = v12
		end

		table.insert(v12.heads, k)
	end

	local viewportSize = workspace.CurrentCamera.ViewportSize
	local plan2 = Director.plan
	local v11 = groundY() -- inferred equivalent call

	local function fn(p: number)
		return sampleAt(state, p)
	end

	local pass3

	if clone.pass and from <= clone.pass then
		pass3 = clone.pass
	end

	state.path = plan2(from, to, v8, v11, fn, nameSet, {
		pass = pass3,
		strike = clone.strike,
		aspect = viewportSize.X / math.max(viewportSize.Y, 1)
	})
	state.cursor = 1

	local strike = clone.strike
	local pass = clone.pass
	state.goalAt = v8
	state.strikeAt = strike
	state.passAt = pass
	return takeOver(state)
end

takeOver = function(state): boolean
	state.controls = {}
	v3[state] = true
	controlsOff(state.controls)

	if instantReplaySkip then
		instantReplaySkip:SetEnabled(true)
	end

	local gameUI = LocalPlayer.PlayerGui:FindFirstChild("GameUI")
	state.hadGameUi = gameUI ~= nil and gameUI:IsA("ScreenGui") and gameUI.Enabled

	if state.hadGameUi then
		gameUI.Enabled = false
	end

	state.hadLock = GameCamera.isLocked()

	if state.hadLock then
		GameCamera.setLocked(false)
	end

	UserInputService.MouseIconEnabled = true
	state.fov = workspace.CurrentCamera.FieldOfView
	state.playing = true

	local function step(p: number)
		local currentCamera = workspace.CurrentCamera

		if state.ended then
			if state.view then
				currentCamera.CameraType = Enum.CameraType.Scriptable
				currentCamera.CFrame = state.view
				currentCamera.FieldOfView = state.viewFov
			end
		else
			if isStudio then
				local instantReplayRate = workspace:GetAttribute("InstantReplayRate")

				if type(instantReplayRate) == "number" and instantReplayRate > 0 then
					p *= instantReplayRate
				end
			end

			local v8 = 1

			for _ = 1, 4 do
				v8 = InstantReplay.rateAt(state.t, state.a0, state.a1, state.b0, state.b1, state.slow)
				state.t += p / 4 * v8
			end

			state.clock += p
			local v9 = not (state.slow < 1) and 0 or math.clamp((1 - v8) / (1 - state.slow), 0, 1)
			state.orbit = math.min(state.orbit + Director.ORBIT * v9 * p, state.path.orbitMax)

			local v10 = state.zoom < v9 and 0.3 or 0.65
			state.zoom += (v9 - state.zoom) * (1 - math.exp(-p / v10))
			local v11 = math.min(state.t, state.to)

			local v12 = nil
			local v13 = nil
			local v14 = 0
			local copies = {}
			local cframes = {}
			local set = {}

			if state.clip then
				copies, cframes, set = state.clip.pose(v11)
			else
				v12, v13, v14 = framesAt(state, v11)
			end

			for _, v15 in not v12 and {} or v12.ids do
				local track = state.tracks[v15]

				if not track then
					continue
				end

				local cframe = Recorder.cframe(v12, v15)
				local v16

				if v13 ~= v12 then
					v16 = Recorder.cframe(v13, v15)
				end

				if cframe and v16 then
					cframe = cframe:Lerp(v16, v14)
				elseif not (v14 < 0.5) then
					cframe = nil
				end

				if not cframe then
					continue
				end

				table.insert(copies, track.copy)
				table.insert(cframes, cframe)
				set[v15] = true
			end

			if v12 and v13 ~= v12 and v14 >= 0.5 then
				for _, id in v13.ids do
					local track = state.tracks[id]

					if not track or (set[id] or v12.slot[id]) then
						continue
					end

					local cframe = Recorder.cframe(v13, id)

					if not cframe then
						continue
					end

					table.insert(copies, track.copy)
					table.insert(cframes, cframe)
					set[id] = true
				end
			end

			if #copies > 0 then
				workspace:BulkMoveTo(copies, cframes, Enum.BulkMoveMode.FireCFrameChanged)
			end

			for k in set do
				if not state.shown[k] then
					state.tracks[k].copy.LocalTransparencyModifier = 0
				end
			end

			for k in state.shown do
				if not set[k] then
					state.tracks[k].copy.LocalTransparencyModifier = 1
				end
			end

			state.shown = set
			blink(state.clock) -- inferred equivalent call

			if state.clip then
				state.clip.drawNet(v11)
			end

			for k, v15 in not v12 and {} or state.nets do
				local net = v12.nets[k]
				local net2 = v13.nets[k]

				if not (net and v15.pos and #net == #v15.pos) then
					continue
				end

				local v16

				if net == net2 or not net2 then
					v16 = net
				end

				if not (v16 == nil or v16 ~= state.offsets[k .. "key"] or not v15.asleep) then
					continue
				end

				local pos = v15.pos
				local extra = Recorder.extraOf(v15)
				local v17 = state.offsets[k] or table.create(#pos, Vector3.new(0, 0, 0))
				state.offsets[k] = v17

				for i = 1, #pos do
					local v18

					if v16 then
						v18 = net[i]
					else
						v18 = net[i]:Lerp(net2[i], v14)
					end

					local v19 = v18 - pos[i]

					if extra then
						v19 -= extra[i]
					end

					v17[i] = v19
				end

				state.offsets[k .. "key"] = v16
				pcall(function()
					v15:setDrawOffsets(v17)
				end)
			end

			local viewportSize = currentCamera.ViewportSize
			local view, v15 = Director.view(
				state.path,
				v11,
				state.orbit,
				state.zoom,
				state.clock,
				viewportSize.X / math.max(viewportSize.Y, 1)
			)
			currentCamera.CameraType = Enum.CameraType.Scriptable
			currentCamera.CFrame = view
			currentCamera.FieldOfView = v15
			state.view = view
			state.viewFov = v15

			placeTags(state)

			if state.t >= state.to then
				finish(state)
			end
		end
	end

	RunService:BindToRenderStep("InstantReplayPlay", Enum.RenderPriority.Camera.Value + 2, function(p: number)
		local success, result = pcall(step, p)

		if not (success or state.ended) then
			warn("[InstantReplay] " .. tostring(result))
			finish(state)
		end
	end)

	RunService:BindToRenderStep("InstantReplayHide", Enum.RenderPriority.Last.Value + 30, hideLive)
	state.restoreConn = RunService.PreAnimation:Connect(showLive)
	return true
end

local function play(plan, clip, flag: boolean?)
	if
		flag
		and (LocalPlayer:GetAttribute("InTutorial") == true or LocalPlayer:GetAttribute("InBotMatch") == true or MatchLink.isLocal())
	then
		return
	end

	local v8 = v2

	if clip then
		if v8 and not v8.ended then
			return
		end
	elseif v8 and not v8.ended and (v8.clip == nil or inRound()) then
		finish(v8)
	end

	if not (clip or inRound()) then
		return
	end

	local skipText

	if clip then
		skipText = clip.skipText
	end

	local v9 = {
		plan = plan,
		clip = clip,
		skipText = skipText,
		ended = false,
		playing = false,
		voted = false,
		count = 0,
		need = plan.needed
	}
	v2 = v9
	local v10 = plan.start - now() -- inferred equivalent call

	if v10 > 0 then
		task.wait(v10)
	end

	if v2 ~= v9 or v9.ended or not (clip or inRound()) then
		return
	end

	if buildUi() and v4 and v5 then
		v4.Enabled = true

		if v5.dip then
			v5.dip.BackgroundTransparency = 1
		end

		if v5.save then
			local saver = InstantReplay2.saver
			local save = v5.save
			save.Visible = clip == nil and saver ~= nil

			if saver and v5.save.Visible then
				local success, result = pcall(saver.show, v5.save, v9)

				if not success then
					warn("[InstantReplay] " .. tostring(result))
					v5.save.Visible = false
				end
			end
		end

		voteButton(true)
		showVotes(v9, false) -- inferred equivalent call
		overlay(true, InstantReplay.TRANSITION)
	end

	task.wait(InstantReplay.TRANSITION)

	if v2 ~= v9 or v9.ended then
		return
	end

	dip(true, InstantReplay2.DIP_IN) -- inferred equivalent call
	task.wait(InstantReplay2.DIP_IN)

	if v2 ~= v9 or v9.ended then
		return
	end

	local success, result = pcall(begin, v9)

	if success then
		if result then
			dip(false, InstantReplay2.DIP_OUT) -- inferred equivalent call
		else
			Recorder.pause(false)
			finish(v9)
		end
	else
		warn("[InstantReplay] " .. tostring(result))

		if v9.playing then
			pcall(teardown, v9)
			v9.playing = false
		elseif v9.folder then
			for _, track in v9.tracks do
				if track.copy then
					track.copy.Parent = nil
				end
			end

			v9.folder:Destroy()

			for _, v11 in v9.tags or {} do
				v11.gui:Destroy()
			end
		end

		liveBack(v9)
		Recorder.pause(false)
		finish(v9)
	end
end

function InstantReplay2.test(value: number?, value2: number?, p: number?)
	local start = now() -- inferred equivalent call
	local goal = start - (value2 or 0.3)
	local strike = goal - (value or 1)
	local pass

	if p then
		pass = strike - p
	end

	task.spawn(play, {
		id = -1,
		goal = goal,
		strike = strike,
		pass = pass,
		by = 0,
		start = start
	})
end

function InstantReplay2.playLocal(p)
	task.spawn(play, p)
end

function InstantReplay2.stopLocal()
	local v8 = v2

	if v8 and not v8.ended and v8.plan.needed == nil then
		finish(v8)
	end
end

function InstantReplay2.playing(): boolean
	return v2 ~= nil and not v2.ended
end

function InstantReplay2.playClip(p): boolean
	if v2 and not v2.ended then
		return false
	end

	task.spawn(play, {
		id = -2,
		goal = 0,
		strike = p.strike,
		pass = p.pass,
		by = 0,
		start = now() -- inferred equivalent call
	}, p)

	return true
end

InstantReplay2.saver = nil

function InstantReplay2.OnStart()
	local lobby = script.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.isIn) == "function" then
			v6 = result.isIn
		end
	end

	Recorder.start()
	instantReplaySkip = InputActions.new("InstantReplaySkip", {
		Priority = 250,
		Sink = true,
		Enabled = false
	})

	instantReplaySkip.Instance:SetAttribute("WorksInLobby", true)
	instantReplaySkip:Bind("SkipReplay", {
		Bindings = { Enum.KeyCode.Space, Enum.KeyCode.ButtonA },
		Pressed = function()
			skip()
		end
	})

	local object = setmetatable({}, { __mode = "k" })
	RunService.Heartbeat:Connect(function()
		local now2 = os.clock()

		for k in v3 do
			if k == v2 and not k.ended then
				object[k] = nil
			elseif object[k] then
				if now2 - object[k] > 1 then
					warn("[InstantReplay] the game's controls and UI were still off after a replay: put back")
					liveBack(k)
				end
			else
				object[k] = now2
			end
		end
	end)
	task.spawn(function()
		local remoteEvent = ReplicatedStorage:WaitForChild(InstantReplay.REMOTE, 60)

		if remoteEvent and remoteEvent:IsA("RemoteEvent") then
			v = remoteEvent
			remoteEvent.OnClientEvent:Connect(function(p, p2, count, need)
				local v8 = v2
				local v9

				if v8 == nil or v8.plan.id ~= p2 then
					v9 = false
				else
					v9 = not v8.ended
				end

				if p == "play" and type(p2) == "table" then
					if
						LocalPlayer:GetAttribute("InTutorial") == true
						or LocalPlayer:GetAttribute("InBotMatch") == true
						or MatchLink.isLocal()
					then
						return
					end

					task.spawn(play, p2, nil, true)
				elseif p == "stop" and v9 then
					finish(v8)
				elseif p == "votes" and v9 and type(count) == "number" and type(need) == "number" then
					local v10 = count ~= v8.count or need ~= v8.need
					v8.count = count
					v8.need = need

					if v10 then
						showVotes(v8, true)
					end
				elseif p == "skipped" and v9 then
					v8.count = v8.need or v8.count
					showVotes(v8, true)
					task.delay(0.25, finish, v8)
				end
			end)
		end
	end)

	if RunService:IsStudio() then
		local instantReplayTest = Instance.new("BindableFunction")
		instantReplayTest.Name = "InstantReplayTest"
		function instantReplayTest.OnInvoke(p: number?, p2: number?, p3: number?): boolean
			InstantReplay2.test(p, p2, p3)
			return true
		end

		instantReplayTest.Parent = LocalPlayer:WaitForChild("PlayerScripts")
	end
end

return InstantReplay2