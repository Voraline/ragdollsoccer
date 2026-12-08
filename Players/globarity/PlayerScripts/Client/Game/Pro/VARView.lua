local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ProMode = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("ProMode")))
local Pitch = require((ReplicatedStorage.Shared.Game.ProMode:WaitForChild("Pitch")))

local LocalPlayer = Players.LocalPlayer

local VARView = {
	KEEP_CLIPS = 4,
	LEAD = 1.4,
	["MINT"] = Color3.fromHex("2BFFAC"),
	RED = Color3.fromRGB(240, 52, 60),
	FOV = 46,
	FRAME_SEE = 0.9
}

local v = {}
local v2 = {}
local v3 = nil
local v4 = nil
local v5 = false

local function now() -- 1 equivalent call inferred from this helper
	return workspace:GetServerTimeNow()
end

local function keep(markId: number, from: number, to: number)
	task.wait(math.max(0, to - now()) + 0.15) -- inferred equivalent call

	if not v3 then
		return
	end

	local between = v3.between(from, to)

	if #between < 4 then
		return
	end

	local tracks = {}

	for _, v6 in between do
		for _, id in v6.ids do
			if tracks[id] then
				continue
			end

			local track = v3.track(id)

			if not track then
				continue
			end

			local v7

			if track.part and track.part.Parent then
				v7 = track.part
			else
				v7 = track.copy
			end

			local copy = v7 and v3.copyOf(v7)

			if copy then
				tracks[id] = {
					copy = copy,
					owner = track.owner,
					ball = track.ball,
					pelvis = track.pelvis
				}
			end
		end
	end

	v[markId] = { frames = between, tracks = tracks }
	table.insert(v2, markId)

	while #v2 > VARView.KEEP_CLIPS do
		local v6 = table.remove(v2, 1)
		local v7 = v[v6]
		v[v6] = nil

		if not v7 then
			continue
		end

		for _, track in v7.tracks do
			track.copy:Destroy()
		end
	end
end

local function framesAt(p, p2: number, p3: number)
	local frames = p.frames

	while p2 < #frames and frames[p2 + 1].t <= p3 do
		p2 += 1
	end

	while p2 > 1 and p3 < frames[p2].t do
		p2 -= 1
	end

	local frame = frames[p2]
	local v6 = frames[p2 + 1] or frame
	local v7 = v6.t - frame.t
	return frame, v6, not (v7 > 0.0001) and 0 or math.clamp((p3 - frame.t) / v7, 0, 1), p2
end

local function line(p: number, color: Color3, data)
	local proVarLine = Instance.new("Part")
	proVarLine.Name = "ProVarLine"
	proVarLine.Anchored = true
	proVarLine.CanCollide = false
	proVarLine.CanQuery = false
	proVarLine.CanTouch = false
	proVarLine.CastShadow = false
	proVarLine.Material = Enum.Material.Neon
	proVarLine.Color = color
	proVarLine.Size = Vector3.new(0.18, 0.05, data.halfWidth * 2 + 6)
	proVarLine.CFrame = CFrame.new(p, data.groundY + 0.07, data.centre.Z)
	proVarLine.Transparency = 1
	proVarLine.Parent = workspace
	TweenService:Create(proVarLine, TweenInfo.new(0.35), { Transparency = 0 }):Play()
	return proVarLine
end

local guiObjectSet = {}

local function overlay(visible: boolean, p)
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local pro = playerGui and playerGui:FindFirstChild("GameUI") and playerGui.GameUI:FindFirstChild("Pro")
	local var = pro and pro:FindFirstChild("Var")

	if not (var and var:IsA("GuiObject")) then
		return
	end

	var.Visible = visible

	if visible then
		for _, guiObject in pro.Parent:GetChildren() do
			if not (guiObject ~= pro and guiObject:IsA("GuiObject") and guiObject.Visible) then
				continue
			end

			guiObjectSet[guiObject] = true
			guiObject.Visible = false
		end
	else
		for k in guiObjectSet do
			k.Visible = true
		end

		table.clear(guiObjectSet)
	end

	local title = var:FindFirstChild("Badge") and var.Badge:FindFirstChild("Title")
	local label = title and title:FindFirstChild("Label")

	if label and label:IsA("TextLabel") and p then
		label.Text = p.kind == "offside" and "CHECKING OFFSIDE" or "CHECKING GOAL LINE"
	end

	local verdict = var:FindFirstChild("Verdict")

	if verdict and verdict:IsA("GuiObject") then
		verdict.Visible = false
	end
end

local function showVerdict(data)
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local pro = playerGui and playerGui:FindFirstChild("GameUI") and playerGui.GameUI:FindFirstChild("Pro")
	local verdict = pro and pro:FindFirstChild("Var") and pro.Var:FindFirstChild("Verdict")

	if not (verdict and verdict:IsA("GuiObject")) then
		return
	end

	local label = verdict:FindFirstChild("Title") and verdict.Title:FindFirstChild("Label")
	local label2 = verdict:FindFirstChild("Sub") and verdict.Sub:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = data.verdict or ""
	end

	if label2 and label2:IsA("TextLabel") then
		label2.Text = data.verdictSub or ""
	end

	verdict.Visible = true
end

local function v6(): boolean
	return false
end

local function inRound(): boolean
	if LocalPlayer:GetAttribute("PrivateSpectating") == true then
		return true
	end

	local character = LocalPlayer.Character
	return character ~= nil
		and character:GetAttribute("Team") ~= nil
		and LocalPlayer:GetAttribute("InTutorial") ~= true
		and not v6()
end

local function review(data)
	if v5 or not inRound() then
		return
	end

	local v7 = Pitch.get()
	local v8 = v[data.markId]

	if not v8 and v3 and #v3.between(data.from, data.to) >= 4 then
		keep(data.markId, data.from, data.to)
		v8 = v[data.markId]
	end

	if not (v7 and v8) then
		return
	end

	v5 = true
	local currentCamera = workspace.CurrentCamera
	local fieldOfView = currentCamera.FieldOfView
	local proVarReplay = Instance.new("Folder")
	proVarReplay.Name = "ProVarReplay"

	for _, track in v8.tracks do
		track.copy.LocalTransparencyModifier = 0
		track.copy.Parent = proVarReplay
	end

	proVarReplay.Parent = workspace

	local localTransparencyModifiers = {}

	local parts = {}

	if data.kind == "goalline" then
		for _, part in CollectionService:GetTagged("SoccerGoalFrame") do
			if not (part:IsA("BasePart") and part:IsDescendantOf(workspace) and (part.Position.X > v7.centre.X and 1 or -1) == data.side) then
				continue
			end

			table.insert(parts, part)
		end
	end

	local transparenciesByPart = {}
	local function hide()
		for _, model in CollectionService:GetTagged("MannequinCharacter") do
			if not (model:IsA("Model") and model.Parent == workspace) then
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

		for _, v9 in parts do
			for _, part in { v9, workspace:FindFirstChild(v9.Name .. "Live") } do
				if not (part:IsA("BasePart") and transparenciesByPart[part] == nil and part.Transparency < VARView.FRAME_SEE) then
					continue
				end

				transparenciesByPart[part] = part.Transparency
				part.Transparency = VARView.FRAME_SEE
			end
		end
	end
	local function unhide() -- 1 equivalent call inferred from this helper
		for k, transparency in transparenciesByPart do
			k.Transparency = transparency
		end

		table.clear(transparenciesByPart)

		for k, localTransparencyModifier in localTransparencyModifiers do
			if k.LocalTransparencyModifier == 1 then
				k.LocalTransparencyModifier = localTransparencyModifier
			end
		end

		table.clear(localTransparencyModifiers)
	end
	local preAnimationConnection = RunService.PreAnimation:Connect(unhide)
	RunService:BindToRenderStep("ProVarHide", Enum.RenderPriority.Last.Value + 30, hide)

	local inputActionSet = {}
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

	if playerScripts then
		for _, inputContext in playerScripts:GetChildren() do
			if not (inputContext:IsA("InputContext") and inputContext.Priority < 200) then
				continue
			end

			for _, inputAction in inputContext:GetDescendants() do
				if not (inputAction:IsA("InputAction") and inputAction.Enabled) then
					continue
				end

				inputActionSet[inputAction] = true
				inputAction.Enabled = false
			end
		end
	end

	overlay(true, data)

	local v9 = {}
	local freezeAt = data.freezeAt
	local v10 = freezeAt - VARView.LEAD
	local v11 = 1
	local total = 0
	local show = data.show or 7
	local v12 = data.kind == "goalline" and 0.4 or 1
	local v13 = false
	local cframe

	if data.kind == "offside" then
		local midpoint = (data.defenderX + data.attackerX) / 2

		local vector3 = Vector3.new(midpoint, v7.groundY + 34, v7.centre.Z + -1 * (v7.halfWidth + 34))
		cframe = CFrame.lookAt(vector3, (Vector3.new(midpoint, v7.groundY, v7.centre.Z + -1 * v7.halfWidth * 0.1)))
	else
		local goal = v7.goals[data.side]
		local vector3 = Vector3.new(goal.lineX, v7.groundY + 5, goal.z - goal.halfWidth - 14)
		cframe = CFrame.lookAt(vector3, (Vector3.new(goal.lineX, v7.groundY + 2, goal.z)))
	end

	RunService:BindToRenderStep("ProVarPlay", Enum.RenderPriority.Camera.Value + 3, function(p: number)
		total += p

		if not v13 then
			v10 += p * v12

			if freezeAt <= v10 then
				v10 = freezeAt
				v13 = true

				if data.kind == "offside" then
					table.insert(v9, line(data.defenderX, VARView.MINT, v7))
					local attackerX = data.attackerX
					local v14

					if (data.margin or 0) > 0 then
						v14 = VARView.RED
					else
						v14 = VARView.MINT
					end

					table.insert(v9, line(attackerX, v14, v7))
				else
					local goal = v7.goals[data.side]
					local v14 = line(goal.lineX, VARView.MINT, v7)
					v14.Size = Vector3.new(0.14, 0.05, goal.halfWidth * 2 + 2)
					v14.CFrame = CFrame.new(goal.lineX, v7.groundY + 0.07, goal.z)
					table.insert(v9, v14)
				end
			end
		end

		local v14, v15, v16, v17 = framesAt(v8, v11, v10)
		v11 = v17
		local copies = {}
		local cframes = {}

		for _, id in v14.ids do
			local track = v8.tracks[id]
			local cframe2 = v3.cframe(v14, id)

			if not (track and cframe2) then
				continue
			end

			local cframe3 = v3.cframe(v15, id)
			table.insert(copies, track.copy)

			if cframe3 then
				cframe2 = cframe2:Lerp(cframe3, v16)
			end

			table.insert(cframes, cframe2)
		end

		workspace:BulkMoveTo(copies, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.FieldOfView = VARView.FOV

		local v18 = not v13 and 0 or math.min(total, show) * 0.6
		currentCamera.CFrame = cframe * CFrame.new(0, 0, -v18)
	end)

	task.wait(show)
	showVerdict(data)
	task.wait(2.4)

	RunService:UnbindFromRenderStep("ProVarPlay")
	RunService:UnbindFromRenderStep("ProVarHide")
	preAnimationConnection:Disconnect()
	unhide() -- inferred equivalent call

	for _, v14 in v9 do
		v14:Destroy()
	end

	for _, track in v8.tracks do
		track.copy.LocalTransparencyModifier = 1
		track.copy.Parent = nil
	end

	proVarReplay:Destroy()

	for k in inputActionSet do
		k.Enabled = true
	end

	overlay(false, nil)
	currentCamera.FieldOfView = fieldOfView

	if v4 then
		pcall(v4.cut)
	end

	v5 = false
end

function VARView.start(p)
	local Game = script:FindFirstAncestor("Game")
	local instantReplay = Game and Game:FindFirstChild("InstantReplay")
	local recorder = instantReplay and instantReplay:FindFirstChild("Recorder")

	if recorder and recorder:IsA("ModuleScript") then
		local module = require(recorder)
		v3 = module
	else
		warn("[Pro] no InstantReplay.Recorder: VAR reviews can't be shown")
	end

	local gameCamera = Game and Game:FindFirstChild("GameCamera")

	if gameCamera and gameCamera:IsA("ModuleScript") then
		local module = require(gameCamera)
		v4 = module
	end

	local lobby = Game and Game:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local success, result = pcall(require, lobby)

		if success and type(result) == "table" and type(result.isIn) == "function" then
			v6 = result.isIn
		end
	end

	p.OnClientEvent:Connect(function(p2: string, data)
		if type(data) ~= "table" then
			return
		end

		if p2 == "VarMark" and type(data.id) == "number" then
			task.spawn(keep, data.id, data.from, data.to)
		elseif p2 == "VarReview" then
			task.spawn(review, data)
		end
	end)
end

return VARView