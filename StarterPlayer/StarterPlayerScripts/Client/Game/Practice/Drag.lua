local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Client = script:FindFirstAncestor("Client")
local parent = script.Parent.Parent
local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Practice = require((Game:WaitForChild("Practice")))
local PracticeGear = require((Game:WaitForChild("PracticeGear")))
local InputActions = require((Client:WaitForChild("InputActions")))
local GameCamera = require((parent:WaitForChild("GameCamera")))

local color = Color3.fromHex("2BFFAC")

local Drag = {}

local folder = nil
local send = nil
local notice = nil
local preferredInput = nil
local v = nil
local v2 = nil
local v3 = nil
local text = ""
local v4 = nil
local v5 = nil
local v6 = nil
local v7 = nil
local v8 = nil
local v9 = false
local pad = false
local v10 = nil
local flag = false

local target = nil
local v11 = 0

local v12 = 0
local lastTime = 0
local v13 = nil
local lastTime2 = 0
local set = {}

local function adornee(data) -- 23 equivalent calls inferred from this helper
	return if data.kind == "Cone" then data.part else data.model
end

local function gearFolder() -- 2 equivalent calls inferred from this helper
	local v14 = folder

	if v14 then
		return (v14:FindFirstChild(PracticeGear.FOLDER))
	end

	return nil
end

local function targetOf(part)
	local v14 = folder

	if not v14 then
		return nil
	end

	local cones = v14:FindFirstChild("Cones")

	if cones and part.Parent == cones and part:IsA("BasePart") then
		return { kind = "Cone", part = part }
	end

	local parent2 = part.Parent

	if parent2 and parent2:IsA("Model") and PracticeGear.kindOf(parent2) then
		return { kind = "Gear", model = parent2 }
	end

	local passMachine = part:FindFirstAncestor("PassMachine")

	local owner = passMachine and passMachine:GetAttribute("Owner")

	if
		passMachine
		and passMachine:IsA("Model")
		and passMachine.Parent == v14
		and (owner == nil or owner == LocalPlayer.UserId)
	then
		return { kind = "Machine", model = passMachine }
	end

	return nil
end

local function same(data, data2): boolean -- 6 equivalent calls inferred from this helper
	return data ~= nil and data2 ~= nil and adornee(data) == adornee(data2) -- inferred equivalent call
end

local function turns(p): boolean -- 6 equivalent calls inferred from this helper
	return p ~= nil and p.kind == "Gear" and PracticeGear.TURNS[PracticeGear.kindOf(p.model) or ""] == true
end

local function pick(ray: Ray)
	local v14 = folder

	if not v14 then
		return nil, nil
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { v14 }
	local raycastResult = workspace:Raycast(ray.Origin, ray.Direction.Unit * 600, raycastParams)
	local v15 = gearFolder() -- inferred equivalent call
	local v16

	if v15 then
		local raycastParams2 = RaycastParams.new()
		raycastParams2.FilterType = Enum.RaycastFilterType.Include
		raycastParams2.FilterDescendantsInstances = { v15 }
		raycastParams2.CollisionGroup = PracticeGear.PICK_GROUP
		v16 = workspace:Raycast(ray.Origin, ray.Direction.Unit * 600, raycastParams2)

		if not v16 or raycastResult and not (v16.Distance < raycastResult.Distance) then
			v16 = raycastResult
		end
	else
		v16 = raycastResult
	end

	if v16 then
		return targetOf(v16.Instance), v16.Position
	end

	return nil, nil
end

local function onGround(ray: Ray, p: number) -- 4 equivalent calls inferred from this helper
	local unit = ray.Direction.Unit

	if unit.Y > -0.001 then
		return nil
	end

	local v14 = (p - ray.Origin.Y) / unit.Y

	if v14 < 0 or v14 > 1200 then
		return nil
	end

	return ray.Origin + unit * v14
end

local function where(data) -- 4 equivalent calls inferred from this helper
	if data.kind == "Cone" then
		local part = data.part
		return part.Position - Vector3.new(0, part.Size.Y / 2, 0)
	end

	local model = data.model

	if data.kind == "Gear" then
		return model:GetPivot().Position
	end

	return model:GetPivot().Position - Vector3.new(0, 0.2, 0)
end

local function extent(data)
	if data.kind == "Cone" then
		return data.part.Size.X / 2
	end

	if data.kind == "Gear" then
		local hitbox = data.model:FindFirstChild("Hitbox")

		if hitbox and hitbox:IsA("BasePart") then
			return math.max(hitbox.Size.X, hitbox.Size.Z) / 2
		end
	end

	return 1.6
end

local function yawOf(model) -- 2 equivalent calls inferred from this helper
	local _, v14 = model:GetPivot():ToEulerAnglesYXZ()
	return v14
end

local function place(data, vector3: Vector3)
	if data.kind == "Cone" then
		local part = data.part
		part.CFrame = CFrame.new(vector3 + Vector3.new(0, part.Size.Y / 2, 0))
	else
		local model = data.model
		model:PivotTo(model:GetPivot().Rotation + vector3 + (data.kind == "Gear" and Vector3.new(0, 0, 0) or Vector3.new(0, 0.2, 0)))
	end
end

local function settle(model) -- 3 equivalent calls inferred from this helper
	task.delay(1.2, function()
		if not model.Parent then
			return
		end

		local v14 = v7

		if v14 and adornee(v14.target) == model or v13 and adornee(v13) == model then -- inferred equivalent call
			return
		end

		if v12 ~= 0 and target and adornee(target) == model then -- inferred equivalent call
			return
		end

		local attribute = model:GetAttribute(PracticeGear.AT)

		if typeof(attribute) ~= "CFrame" then
			return
		end

		local pivot = model:GetPivot()
		local _, v15 = attribute:ToEulerAnglesYXZ()
		local _, v16 = pivot:ToEulerAnglesYXZ()
		local v17 = math.abs((v15 - v16 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793)

		if (pivot.Position - attribute.Position).Magnitude > 0.05 or v17 > 0.017453292519943295 then
			model:PivotTo(attribute)
		end
	end)
end

local function showHover(data)
	if same(data, v6) and (data ~= nil) == (v6 ~= nil) then -- inferred equivalent call
		return
	end

	v6 = data
	local practiceDrag = v5

	if not practiceDrag then
		practiceDrag = Instance.new("Highlight")
		practiceDrag.Name = "PracticeDrag"
		practiceDrag.FillColor = color
		practiceDrag.FillTransparency = 0.8
		practiceDrag.OutlineColor = color
		practiceDrag.OutlineTransparency = 0
		practiceDrag.DepthMode = Enum.HighlightDepthMode.Occluded
		v5 = practiceDrag
	end

	if data then
		practiceDrag.FillTransparency = 0.8
		practiceDrag.OutlineTransparency = 0
		practiceDrag.Adornee = adornee(data) -- inferred equivalent call
		practiceDrag.Parent = workspace.CurrentCamera
		practiceDrag.Enabled = true
	else
		practiceDrag.Enabled = false
		practiceDrag.Adornee = nil
	end
end

local function glow(p: number) -- 3 equivalent calls inferred from this helper
	local v14 = v5

	if v14 then
		v14.FillTransparency = 1 - p * 0.19999999999999996
		v14.OutlineTransparency = 1 - p * 1
	end
end

local function cursor(mouseIcon: string?) -- 5 equivalent calls inferred from this helper
	if mouseIcon then
		UserInputService.MouseIcon = mouseIcon
		flag = true
	elseif flag then
		UserInputService.MouseIcon = ""
		flag = false
	end
end

local function preferred()
	local v14 = preferredInput

	if v14 then
		return v14()
	end

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Touch"
	end

	return "KeyboardAndMouse"
end

local function tellOnce(p: string, p2: string) -- 2 equivalent calls inferred from this helper
	local v14 = notice

	if v14 and not set[p] then
		set[p] = true
		v14(p2, 4)
	end
end

local function grab(target2, ray: Ray, input)
	local v14 = where(target2) -- inferred equivalent call
	local _, v15 = pick(ray)
	local y = if v15 then v15.Y else v14.Y
	local v16 = onGround(ray, y) or Vector3.new(v14.X, y, v14.Z) -- inferred equivalent call
	v7 = {
		target = target2,
		offset = Vector3.new(v14.X - v16.X, 0, v14.Z - v16.Z),
		groundY = v14.Y,
		planeY = y,
		input = input,
		pad = false,
		carry = 0
	}

	if target and not same(target, target2) then -- inferred equivalent call
		target = nil
	end

	showHover(target2)
	glow(1) -- inferred equivalent call
	place(target2, v14 + Vector3.new(0, 0.6, 0))

	if turns(target2) then -- inferred equivalent call
		if input then
			tellOnce("touch", "Tap the turn buttons to turn it.") -- inferred equivalent call
		else
			tellOnce("mouse", "Press Q or E, or scroll, to turn it.") -- inferred equivalent call
		end
	end
end

local function follow(ray: Ray) -- 1 equivalent call inferred from this helper
	local v14 = v7

	if not v14 then
		return
	end

	local v15 = onGround(ray, v14.planeY) -- inferred equivalent call

	if not v15 then
		return
	end

	local clamped = Practice.clamp(v15 + v14.offset)
	place(v14.target, Vector3.new(clamped.X, v14.groundY + 0.6, clamped.Z))
end

local function send2(p: string, ...)
	local v14 = send

	if v14 then
		v14(p, ...)
	end
end

local function drop()
	local v14 = v7
	v7 = nil

	if not v14 then
		return
	end

	local v15 = where(v14.target) -- inferred equivalent call
	local vector3 = Vector3.new(v15.X, v14.groundY, v15.Z)
	place(v14.target, vector3)

	if v14.target.kind == "Cone" then
		send2("MoveCone", v14.target.part, vector3)
	elseif v14.target.kind == "Gear" then
		local model = v14.target.model
		send2("MoveGear", model, vector3, yawOf(model)) -- inferred equivalent call
		settle(model) -- inferred equivalent call
	else
		send2("MoveMachine", vector3)
	end

	if v14.input ~= nil and turns(v14.target) then -- inferred equivalent call
		target = v14.target
		v11 = os.clock() + 6
	elseif v9 or v14.input ~= nil then
		v6 = nil
		local practiceDrag = v5

		if not practiceDrag then
			practiceDrag = Instance.new("Highlight")
			practiceDrag.Name = "PracticeDrag"
			practiceDrag.FillColor = color
			practiceDrag.FillTransparency = 0.8
			practiceDrag.OutlineColor = color
			practiceDrag.OutlineTransparency = 0
			practiceDrag.DepthMode = Enum.HighlightDepthMode.Occluded
			v5 = practiceDrag
		end

		practiceDrag.Enabled = false
		practiceDrag.Adornee = nil
	end
end

local function turnTarget()
	local v14 = v7

	if v14 then
		if turns(v14.target) then -- inferred equivalent call
			return v14.target
		end
	elseif pad then
		if turns(v10) then -- inferred equivalent call
			return v10
		end
	elseif target and os.clock() < v11 and turns(target) then -- inferred equivalent call
		return target
	end

	return nil
end

local function turnBy(p, p2: number)
	local model = p.model
	local pivot = model:GetPivot()
	model:PivotTo(CFrame.new(pivot.Position) * CFrame.Angles(0, yawOf(model) + p2, 0)) -- inferred equivalent call
	local v14 = v7

	if v14 then
		if not same(v14.target, p) then -- inferred equivalent call
			v13 = p
			lastTime2 = os.clock()
		end
	else
		v13 = p
		lastTime2 = os.clock()
	end

	if same(target, p) then -- inferred equivalent call
		v11 = os.clock() + 6
	end
end

local function startTurn(p: number) -- 2 equivalent calls inferred from this helper
	local v14 = turnTarget()

	if not v14 then
		return
	end

	v12 = p
	lastTime = os.clock()
	turnBy(v14, -p * PracticeGear.TURN_STEP)
end

local function stopTurn(way: number) -- 1 equivalent call inferred from this helper
	if v12 == way then
		v12 = 0
	end
end

local function turning(dt: number)
	if v12 ~= 0 then
		local v14 = turnTarget()

		if v14 then
			if os.clock() - lastTime > 0.3 then
				turnBy(v14, -v12 * PracticeGear.TURN_SPEED * dt)
			end
		else
			v12 = 0
		end
	end

	local v14 = v13

	if v14 and v12 == 0 and os.clock() - lastTime2 > 0.2 then
		v13 = nil
		local v15 = v7
		local model, v16, v17, part, v18, model2, _, v19

		if v15 then
			if not same(v15.target, v14) and v14.model.Parent then -- inferred equivalent call
				model = v14.model
				v16 = send2
				v17 = "MoveGear"

				if v14.kind == "Cone" then
					part = v14.part
					v18 = part.Position - Vector3.new(0, part.Size.Y / 2, 0)
				else
					model2 = v14.model

					if v14.kind == "Gear" then
						v18 = model2:GetPivot().Position
					else
						v18 = model2:GetPivot().Position - Vector3.new(0, 0.2, 0)
					end
				end

				_, v19 = model:GetPivot():ToEulerAnglesYXZ()

				v16(v17, model, v18, v19)
				settle(model) -- inferred equivalent call
			end
		elseif v14.model.Parent then
			model = v14.model
			v16 = send2
			v17 = "MoveGear"

			if v14.kind == "Cone" then
				part = v14.part
				v18 = part.Position - Vector3.new(0, part.Size.Y / 2, 0)
			else
				model2 = v14.model

				if v14.kind == "Gear" then
					v18 = model2:GetPivot().Position
				else
					v18 = model2:GetPivot().Position - Vector3.new(0, 0.2, 0)
				end
			end

			_, v19 = model:GetPivot():ToEulerAnglesYXZ()

			v16(v17, model, v18, v19)
			settle(model) -- inferred equivalent call
		end
	end
end

local function mouseRay() -- 2 equivalent calls inferred from this helper
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return nil
	end

	local mouseLocation = UserInputService:GetMouseLocation()
	return currentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
end

local function screenRay(position: Vector3) -- 5 equivalent calls inferred from this helper
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		return (currentCamera:ScreenPointToRay(position.X, position.Y))
	end

	return nil
end

local function lifted(input): boolean -- 1 equivalent call inferred from this helper
	local userInputState = input.UserInputState
	return userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel
end

local v14 = nil
local function onStick(input): boolean
	if v14 == nil then
		v14 = false
		local mobileControls = parent:FindFirstChild("MobileControls")

		if mobileControls and mobileControls:IsA("ModuleScript") then
			local success, result = pcall(require, mobileControls)

			if success and type(result) == "table" then
				v14 = result
			end
		end
	end

	local stickTouch = v14 and v14.stickTouch
	return type(stickTouch) == "function" and stickTouch() == input
end

local function press(input)
	if v7 and v7.input == input then
		drop()
	end

	if v8 and v8.input == input then
		v8 = nil
	end

	if v9 or pad or v7 or v8 then
		return
	end

	local v15 = screenRay(input.Position) -- inferred equivalent call
	local target2

	if v15 then
		target2 = pick(v15)
	end

	if target2 then
		v8 = {
			input = input,
			target = target2,
			from = Vector2.new(input.Position.X, input.Position.Y),
			began = os.clock()
		}
	elseif target then
		target = nil
		v6 = nil
		local practiceDrag = v5

		if not practiceDrag then
			practiceDrag = Instance.new("Highlight")
			practiceDrag.Name = "PracticeDrag"
			practiceDrag.FillColor = color
			practiceDrag.FillTransparency = 0.8
			practiceDrag.OutlineColor = color
			practiceDrag.OutlineTransparency = 0
			practiceDrag.DepthMode = Enum.HighlightDepthMode.Occluded
			v5 = practiceDrag
		end

		practiceDrag.Enabled = false
		practiceDrag.Adornee = nil
	end
end

local function letGo() -- 2 equivalent calls inferred from this helper
	if v8 then
		v8 = nil
		v6 = nil
		local practiceDrag = v5

		if not practiceDrag then
			practiceDrag = Instance.new("Highlight")
			practiceDrag.Name = "PracticeDrag"
			practiceDrag.FillColor = color
			practiceDrag.FillTransparency = 0.8
			practiceDrag.OutlineColor = color
			practiceDrag.OutlineTransparency = 0
			practiceDrag.DepthMode = Enum.HighlightDepthMode.Occluded
			v5 = practiceDrag
		end

		practiceDrag.Enabled = false
		practiceDrag.Adornee = nil
	end
end

local function holding()
	local v15 = v8

	if not v15 then
		return
	end

	local input = v15.input
	local currentCamera = workspace.CurrentCamera
	local v16 = 0.025 * (not currentCamera and 600 or currentCamera.ViewportSize.Y)
	local magnitude = (Vector2.new(input.Position.X, input.Position.Y) - v15.from).Magnitude
	local userInputState = input.UserInputState

	if
		userInputState ~= Enum.UserInputState.End
		and userInputState ~= Enum.UserInputState.Cancel
		and not (v16 < magnitude or onStick(input))
		and adornee(v15.target).Parent ~= nil -- inferred equivalent call
	then
		local v17 = (os.clock() - v15.began) / 0.5

		if v17 < 1 then
			showHover(v15.target)
			glow(math.clamp((v17 - 0.2) / 0.8, 0, 1)) -- inferred equivalent call
			return
		else
			v8 = nil
			local v18 = screenRay(input.Position) -- inferred equivalent call

			if v18 then
				grab(v15.target, v18, input)
				return
			end

			v6 = nil
			local practiceDrag = v5

			if not practiceDrag then
				practiceDrag = Instance.new("Highlight")
				practiceDrag.Name = "PracticeDrag"
				practiceDrag.FillColor = color
				practiceDrag.FillTransparency = 0.8
				practiceDrag.OutlineColor = color
				practiceDrag.OutlineTransparency = 0
				practiceDrag.DepthMode = Enum.HighlightDepthMode.Occluded
				v5 = practiceDrag
			end

			practiceDrag.Enabled = false
			practiceDrag.Adornee = nil

			return
		end
	end

	letGo() -- inferred equivalent call
end

local function myRoot() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local primaryPart = character and (character.PrimaryPart or character:FindFirstChild("Root"))

	if primaryPart and primaryPart:IsA("BasePart") then
		return primaryPart
	end

	return nil
end

local function padTargets()
	local result = {}
	local v15 = folder

	if not v15 then
		return result
	end

	local cones = v15:FindFirstChild("Cones")

	if cones then
		for _, part in cones:GetChildren() do
			if part:IsA("BasePart") then
				table.insert(result, { kind = "Cone", part = part })
			end
		end
	end

	local v16 = gearFolder() -- inferred equivalent call

	if v16 then
		for _, model in v16:GetChildren() do
			if model:IsA("Model") and PracticeGear.kindOf(model) then
				table.insert(result, { kind = "Gear", model = model })
			end
		end
	end

	for _, model in v15:GetChildren() do
		if not (model.Name == "PassMachine" and model:IsA("Model")) then
			continue
		end

		local owner = model:GetAttribute("Owner")

		if owner == nil or owner == LocalPlayer.UserId then
			table.insert(result, { kind = "Machine", model = model })
		end
	end

	return result
end

local function padStep()
	local primaryPart = myRoot() -- inferred equivalent call

	if not primaryPart then
		return
	end

	local lookVector = primaryPart.CFrame.LookVector
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	local v15

	if vector3.Magnitude > 0.001 then
		v15 = vector3.Unit
	else
		v15 = Vector3.new(Practice.ATTACK_SIDE, 0, 0)
	end

	local v16 = v7

	if v16 and v16.pad then
		local clamped = Practice.clamp(primaryPart.Position + v15 * v16.carry)
		place(v16.target, Vector3.new(clamped.X, v16.groundY + 0.6, clamped.Z))
	else
		local v17 = primaryPart.Position + v15 * 2
		local v18 = 1e999
		local v19 = nil

		for _, v20 in padTargets() do
			local v21 = where(v20) - v17 -- inferred equivalent call

			local v22 = Vector3.new(v21.X, 0, v21.Z).Magnitude - extent(v20)

			if not (v22 < 14 and v22 < v18) then
				continue
			end

			v19 = v20
			v18 = v22
		end

		if not same(v19, v10) or (v19 == nil) ~= (v10 == nil) then -- inferred equivalent call
			v10 = v19
			showHover(v19)
		end
	end
end

local function padGrab()
	if v7 then
		drop()
		return
	end

	local target2 = v10

	if target2 and adornee(target2).Parent ~= nil then -- inferred equivalent call
		local v15 = where(target2) -- inferred equivalent call
		v7 = {
			target = target2,
			offset = Vector3.new(0, 0, 0),
			groundY = v15.Y,
			planeY = v15.Y,
			input = nil,
			pad = true,
			carry = extent(target2) + 4.5
		}

		showHover(target2)
		glow(1) -- inferred equivalent call
		place(target2, v15 + Vector3.new(0, 0.6, 0))
	end
end

function Drag.touchMode(visible: boolean)
	if visible and pad then
		Drag.padMode(false)
	end

	v9 = visible
	letGo() -- inferred equivalent call

	if v then
		v.Visible = visible
	end

	if v3 then
		v3.Text = text
	end

	if not visible then
		drop()
		target = nil
		v6 = nil
		local practiceDrag = v5

		if not practiceDrag then
			practiceDrag = Instance.new("Highlight")
			practiceDrag.Name = "PracticeDrag"
			practiceDrag.FillColor = color
			practiceDrag.FillTransparency = 0.8
			practiceDrag.OutlineColor = color
			practiceDrag.OutlineTransparency = 0
			practiceDrag.DepthMode = Enum.HighlightDepthMode.Occluded
			v5 = practiceDrag
		end

		practiceDrag.Enabled = false
		practiceDrag.Adornee = nil
	end
end

local practiceDragPad = nil
function Drag.padMode(flag2: boolean)
	if flag2 == pad then
		return
	end

	if flag2 and v9 then
		Drag.touchMode(false)
	end

	pad = flag2
	drop()
	v10 = nil
	target = nil

	do
		v6 = nil
		local practiceDrag = v5

		if not practiceDrag then
			practiceDrag = Instance.new("Highlight")
			practiceDrag.Name = "PracticeDrag"
			practiceDrag.FillColor = color
			practiceDrag.FillTransparency = 0.8
			practiceDrag.OutlineColor = color
			practiceDrag.OutlineTransparency = 0
			practiceDrag.DepthMode = Enum.HighlightDepthMode.Occluded
			v5 = practiceDrag
		end

		practiceDrag.Enabled = false
		practiceDrag.Adornee = nil
	end

	v12 = 0

	if practiceDragPad then
		practiceDragPad.Instance.Enabled = flag2
	end

	if v then
		v.Visible = flag2
	end

	if v2 then
		v2.Visible = not flag2
	end

	if v3 then
		v3.Text = flag2 and "Press A to pick up or put down. LT and RT turn it." or text
	end
end

function Drag.isPadMode()
	return pad
end

local function makeTurnButtons(gui, Button)
	local parent2 = gui.Parent
	local mobile = parent2 and parent2:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")
	local call = buttons and buttons:FindFirstChild("Call")

	if not (call and call:IsA("GuiButton")) then
		return nil
	end

	local turnButtons = Instance.new("Frame")
	turnButtons.Name = "TurnButtons"
	turnButtons.BackgroundTransparency = 1
	turnButtons.AnchorPoint = Vector2.new(0.5, 1)
	turnButtons.Position = UDim2.fromScale(0.5, 0.97)
	turnButtons.Size = UDim2.fromScale(0.6, 0.15)
	turnButtons.ZIndex = 20
	turnButtons.Visible = false
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 2.3
	uiAspectRatioConstraint.Parent = turnButtons

	for _, v15 in {
		{ name = "TurnLeft", way = 1, icon = "rbxassetid://98222782727223", x = 0.27 },
		{ name = "TurnRight", way = -1, icon = "rbxassetid://112614951222181", x = 0.73 }
	} do
		local clone = call:Clone()
		clone.Name = v15.name

		for k in clone:GetAttributes() do
			clone:SetAttribute(k, nil)
		end

		clone.AnchorPoint = Vector2.new(0.5, 0.5)
		clone.Position = UDim2.fromScale(v15.x, 0.5)
		clone.Size = UDim2.fromScale(0.42, 1)
		clone.Visible = true
		local content = clone:FindFirstChild("Fill") and clone.Fill:FindFirstChild("Content")
		local icon = content and content:FindFirstChild("Icon")

		if icon and icon:IsA("ImageLabel") then
			icon.Image = v15.icon
		end

		local label = content and content:FindFirstChild("Label")

		if label and label:IsA("TextLabel") then
			label.Text = "TURN"
		end

		for _, guiObject in { clone, unpack(clone:GetDescendants()) } do
			if guiObject:IsA("GuiObject") then
				guiObject.ZIndex += 20
			end
		end

		pcall(Button.bind, clone)
		local way = v15.way
		clone.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1 then
				startTurn(way) -- inferred equivalent call
			end
		end)
		clone.InputEnded:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1 then
				stopTurn(way) -- inferred equivalent call
			end
		end)
		clone.Parent = turnButtons
	end

	turnButtons.Parent = gui
	return turnButtons
end

function Drag.start(data)
	folder = data.folder
	send = data.send
	notice = data.notice
	preferredInput = data.preferredInput
	local ui = script.Parent.Parent:WaitForChild("UI")
	local Button = require((ui:WaitForChild("Button")))
	local moveBar = data.gui:FindFirstChild("MoveBar")
	local v15

	if moveBar and moveBar:IsA("GuiObject") then
		v15 = moveBar
	end

	v = v15
	local catcher = moveBar and moveBar:FindFirstChild("Catcher")

	if not (catcher and catcher:IsA("GuiButton")) then
		catcher = nil
	end

	v2 = catcher
	local label = moveBar and moveBar:FindFirstChild("Bar") and moveBar.Bar:FindFirstChild("Label")

	if not (label and label:IsA("TextLabel")) then
		label = nil
	end

	v3 = label

	if v3 then
		v3.Text = "Drag cones, gear or the machine to move them"
		text = v3.Text
	end

	v4 = makeTurnButtons(data.gui, Button)

	local practiceDrag = InputActions.new("PracticeDrag", {
		Priority = 140,
		Sink = true,
		Enabled = false
	})
	practiceDrag:Bind("Grab", {
		Bindings = { Enum.KeyCode.MouseLeftButton },
		Pressed = function()
			local target2 = v6
			local v16 = mouseRay() -- inferred equivalent call

			if target2 and v16 and not (v7 or v9 or pad) then
				grab(target2, v16, nil)
			end
		end,
		Released = function()
			if v7 and v7.input == nil and not v7.pad then
				drop()
			end
		end
	})

	local practiceDragTurn = InputActions.new("PracticeDragTurn", {
		Priority = 150,
		Sink = true,
		Enabled = false
	})
	practiceDragTurn:Bind("TurnLeft", {
		Bindings = { Enum.KeyCode.Q },
		Pressed = function()
			local v16 = turnTarget()

			if not v16 then
				return
			end

			v12 = 1
			lastTime = os.clock()
			turnBy(v16, -1 * PracticeGear.TURN_STEP)
		end,
		Released = function()
			if v12 == 1 then
				v12 = 0
			end
		end
	})

	practiceDragTurn:Bind("TurnRight", {
		Bindings = { Enum.KeyCode.E },
		Pressed = function()
			local v16 = turnTarget()

			if not v16 then
				return
			end

			v12 = -1
			lastTime = os.clock()
			turnBy(v16, 1 * PracticeGear.TURN_STEP)
		end,
		Released = function()
			if v12 == -1 then
				v12 = 0
			end
		end
	})

	local wheel = false
	local function bindWheel(flag2: boolean)
		if flag2 == wheel then
			return
		end

		wheel = flag2

		if flag2 then
			ContextActionService:BindActionAtPriority("PracticeDragWheel", function(_, p, p2)
				local v16 = p == Enum.UserInputState.Change and p2.Position.Z ~= 0 and turnTarget()

				if not v16 then
					return Enum.ContextActionResult.Pass
				end

				turnBy(v16, (p2.Position.Z > 0 and 1 or -1) * PracticeGear.TURN_STEP)
				return Enum.ContextActionResult.Sink
			end, false, 3000, Enum.UserInputType.MouseWheel)
		else
			ContextActionService:UnbindAction("PracticeDragWheel")
		end
	end

	practiceDragPad = InputActions.new("PracticeDragPad", {
		Priority = 150,
		Sink = true,
		Enabled = false
	})
	practiceDragPad:Bind("Grab", {
		Bindings = { Enum.KeyCode.ButtonA },
		Pressed = padGrab
	})
	practiceDragPad:Bind("TurnLeft", {
		Bindings = { Enum.KeyCode.ButtonL2 },
		Pressed = function()
			local v16 = turnTarget()

			if not v16 then
				return
			end

			v12 = 1
			lastTime = os.clock()
			turnBy(v16, -1 * PracticeGear.TURN_STEP)
		end,
		Released = function()
			if v12 == 1 then
				v12 = 0
			end
		end
	})

	practiceDragPad:Bind("TurnRight", {
		Bindings = { Enum.KeyCode.ButtonR2 },
		Pressed = function()
			local v16 = turnTarget()

			if not v16 then
				return
			end

			v12 = -1
			lastTime = os.clock()
			turnBy(v16, 1 * PracticeGear.TURN_STEP)
		end,
		Released = function()
			if v12 == -1 then
				v12 = 0
			end
		end
	})

	practiceDragPad:Bind("Done", {
		Bindings = { Enum.KeyCode.ButtonB },
		Pressed = function()
			Drag.padMode(false)
		end
	})

	RunService.RenderStepped:Connect(function(dt: number)
		turning(dt)
		local v16 = v7
		local enabled

		if v16 == nil or v16.input ~= nil then
			enabled = false
		else
			enabled = not v16.pad and turns(v16.target) -- inferred equivalent call
		end

		practiceDragTurn.Instance.Enabled = enabled
		bindWheel(enabled)

		if v4 then
			local visible = not pad

			if visible then
				visible = false
				local v17 = preferredInput
				local v18

				if v17 then
					v18 = v17()
				else
					v18 = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "Touch"
						or "KeyboardAndMouse"
				end

				if v18 == "Touch" then
					visible = turnTarget() ~= nil
				end
			end

			if v4.Visible ~= visible then
				v4.Visible = visible

				if not visible then
					v12 = 0
				end
			end
		end

		if target then
			local now = os.clock()

			if v11 <= now and v12 == 0 then
				local v17, v18, v19, v20, v21, practiceDrag2

				if v16 then
					local target2 = v16.target
					local v22 = target
					local v23

					if target2 == nil or v22 == nil then
						v23 = false
					else
						v23 = adornee(target2) == adornee(v22) -- inferred equivalent call
					end

					if not v23 then
						v17 = target
						target = nil
						v18 = v6

						if v18 == nil or v17 == nil then
							v19 = false
						else
							v20 = adornee(v18) -- inferred equivalent call
							v21 = adornee(v17) -- inferred equivalent call
							v19 = v20 == v21
						end

						if v19 and not v16 then
							v6 = nil
							practiceDrag2 = v5

							if not practiceDrag2 then
								practiceDrag2 = Instance.new("Highlight")
								practiceDrag2.Name = "PracticeDrag"
								practiceDrag2.FillColor = color
								practiceDrag2.FillTransparency = 0.8
								practiceDrag2.OutlineColor = color
								practiceDrag2.OutlineTransparency = 0
								practiceDrag2.DepthMode = Enum.HighlightDepthMode.Occluded
								v5 = practiceDrag2
							end

							practiceDrag2.Enabled = false
							practiceDrag2.Adornee = nil
						end
					end
				else
					v17 = target
					target = nil
					v18 = v6

					if v18 == nil or v17 == nil then
						v19 = false
					else
						v20 = adornee(v18) -- inferred equivalent call
						v21 = adornee(v17) -- inferred equivalent call
						v19 = v20 == v21
					end

					if v19 and not v16 then
						v6 = nil
						practiceDrag2 = v5

						if not practiceDrag2 then
							practiceDrag2 = Instance.new("Highlight")
							practiceDrag2.Name = "PracticeDrag"
							practiceDrag2.FillColor = color
							practiceDrag2.FillTransparency = 0.8
							practiceDrag2.OutlineColor = color
							practiceDrag2.OutlineTransparency = 0
							practiceDrag2.DepthMode = Enum.HighlightDepthMode.Occluded
							v5 = practiceDrag2
						end

						practiceDrag2.Enabled = false
						practiceDrag2.Adornee = nil
					end
				end
			end
		end

		if pad then
			practiceDrag.Instance.Enabled = false
			cursor() -- inferred equivalent call
			padStep()
		elseif v9 then
			practiceDrag.Instance.Enabled = false
		elseif v16 and v16.input ~= nil then
			practiceDrag.Instance.Enabled = false
			cursor() -- inferred equivalent call

			if lifted(v16.input) then -- inferred equivalent call
				drop()
			end
		elseif v8 then
			practiceDrag.Instance.Enabled = false
			cursor() -- inferred equivalent call
			holding()
		else
			local v17 = mouseRay() -- inferred equivalent call

			if v16 and v16.input == nil then
				local v18 = v17 and v7

				if v18 then
					local v19 = onGround(v17, v18.planeY) -- inferred equivalent call

					if v19 then
						local clamped = Practice.clamp(v19 + v18.offset)
						place(v18.target, Vector3.new(clamped.X, v18.groundY + 0.6, clamped.Z))
					end
				end

				cursor("rbxasset://SystemCursors/ClosedHand") -- inferred equivalent call
				practiceDrag.Instance.Enabled = true
			else
				local v18

				if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
					v18 = UserInputService.MouseEnabled
						and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch
				else
					v18 = false
				end

				local v19

				if v18 and v17 then
					v19 = pick(v17)
				end

				practiceDrag.Instance.Enabled = v19 ~= nil
				local mouseIcon = v19 and "rbxasset://SystemCursors/OpenHand" or nil

				if mouseIcon then
					UserInputService.MouseIcon = mouseIcon
					flag = true
				else
					cursor() -- inferred equivalent call
				end

				v19 = not v19 and target or v19
				showHover(v19)
			end
		end
	end)

	UserInputService.TouchStarted:Connect(function(input, flag2: boolean)
		if not flag2 then
			press(input)
		end
	end)

	for _, v16 in { "turnBy", "zoomBy" } do
		local v17 = GameCamera[v16]

		if type(v17) == "function" then
			GameCamera[v16] = function(...)
				if v7 and v7.input ~= nil then
					return
				end

				return v17(...)
			end
		end
	end

	local function caught(input) -- 1 equivalent call inferred from this helper
		if not v9 or v7 or input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local v16 = screenRay(input.Position) -- inferred equivalent call
		local target2 = v16 and pick(v16)

		if target2 and v16 then
			grab(target2, v16, input)
		end
	end
	local v16 = v2

	if v16 then
		v16.InputBegan:Connect(caught)
	end

	UserInputService.InputChanged:Connect(function(input)
		if v7 and v7.input == input then
			local v17 = screenRay(input.Position) -- inferred equivalent call

			if v17 then
				follow(v17) -- inferred equivalent call
			end
		end
	end)
	local function ended(p) -- 1 equivalent call inferred from this helper
		if v7 and v7.input == p then
			drop()
		end

		if v8 and v8.input == p and v8 then
			v8 = nil
			v6 = nil
			local practiceDrag2 = v5

			if not practiceDrag2 then
				practiceDrag2 = Instance.new("Highlight")
				practiceDrag2.Name = "PracticeDrag"
				practiceDrag2.FillColor = color
				practiceDrag2.FillTransparency = 0.8
				practiceDrag2.OutlineColor = color
				practiceDrag2.OutlineTransparency = 0
				practiceDrag2.DepthMode = Enum.HighlightDepthMode.Occluded
				v5 = practiceDrag2
			end

			practiceDrag2.Enabled = false
			practiceDrag2.Adornee = nil
		end
	end
	UserInputService.InputEnded:Connect(ended)
	local done = moveBar and moveBar:FindFirstChild("Done", true)

	if done and done:IsA("GuiButton") then
		Button.bind(done, {
			onActivated = function()
				if pad then
					Drag.padMode(false)
				else
					Drag.touchMode(false)
				end
			end
		})
	end

	data.folder.DescendantRemoving:Connect(function(descendant)
		local v17 = v7

		if v17 and adornee(v17.target) == descendant then -- inferred equivalent call
			v7 = nil
		end

		if v6 and adornee(v6) == descendant then -- inferred equivalent call
			v6 = nil
			local practiceDrag2 = v5

			if not practiceDrag2 then
				practiceDrag2 = Instance.new("Highlight")
				practiceDrag2.Name = "PracticeDrag"
				practiceDrag2.FillColor = color
				practiceDrag2.FillTransparency = 0.8
				practiceDrag2.OutlineColor = color
				practiceDrag2.OutlineTransparency = 0
				practiceDrag2.DepthMode = Enum.HighlightDepthMode.Occluded
				v5 = practiceDrag2
			end

			practiceDrag2.Enabled = false
			practiceDrag2.Adornee = nil
		end

		if v8 and adornee(v8.target) == descendant then -- inferred equivalent call
			v8 = nil
		end

		if target and adornee(target) == descendant then -- inferred equivalent call
			target = nil
		end

		if v10 and adornee(v10) == descendant then -- inferred equivalent call
			v10 = nil
		end

		if v13 and adornee(v13) == descendant then -- inferred equivalent call
			v13 = nil
		end
	end)
	LocalPlayer.CharacterRemoving:Connect(function()
		if v8 then
			v8 = nil

			do
				v6 = nil
				local practiceDrag2 = v5

				if not practiceDrag2 then
					practiceDrag2 = Instance.new("Highlight")
					practiceDrag2.Name = "PracticeDrag"
					practiceDrag2.FillColor = color
					practiceDrag2.FillTransparency = 0.8
					practiceDrag2.OutlineColor = color
					practiceDrag2.OutlineTransparency = 0
					practiceDrag2.DepthMode = Enum.HighlightDepthMode.Occluded
					v5 = practiceDrag2
				end

				practiceDrag2.Enabled = false
				practiceDrag2.Adornee = nil
			end
		end

		drop()
	end)

	if RunService:IsStudio() then
		local input = {
			Position = Vector3.new(0, 0, 0),
			UserInputState = Enum.UserInputState.Begin,
			UserInputType = Enum.UserInputType.Touch
		}

		local dragTest = Instance.new("BindableFunction")
		dragTest.Name = "DragTest"
		function dragTest.OnInvoke(p: string, value: number?, p2: number?)
			if value and p2 then
				input.Position = Vector3.new(value, p2, 0)
			end

			if p == "press" then
				input.UserInputState = Enum.UserInputState.Begin
				press(input)
			elseif p == "catch" then
				input.UserInputState = Enum.UserInputState.Begin
				caught(input) -- inferred equivalent call
			elseif p == "release" then
				input.UserInputState = Enum.UserInputState.End
				ended(input) -- inferred equivalent call
			elseif p == "move" then
				input.UserInputState = Enum.UserInputState.Change
				local v17 = screenRay(input.Position) -- inferred equivalent call
				local v18 = v17 and v7 and v7.input == input and v7

				if v18 then
					local v19 = onGround(v17, v18.planeY) -- inferred equivalent call

					if v19 then
						local clamped = Practice.clamp(v19 + v18.offset)
						place(v18.target, Vector3.new(clamped.X, v18.groundY + 0.6, clamped.Z))
					end
				end
			elseif p == "lift" then
				input.UserInputState = Enum.UserInputState.End
			elseif p == "turn" then
				GameCamera.turnBy(Vector2.new(value or 0, 0))
			elseif p == "spin" then
				local v17 = turnTarget()

				if v17 then
					turnBy(v17, value or 0)
				end
			elseif p == "turnDown" then
				startTurn(value or 1) -- inferred equivalent call
			elseif p == "turnUp" then
				if v12 == (value or 1) then
					v12 = 0
				end
			elseif p == "pad" then
				Drag.padMode(value == 1)
			elseif p == "padGrab" then
				padGrab()
			end

			local v17 = v7
			local v18 = v8
			local v19 = v5
			local v20 = target
			local v21 = v10
			local held

			if v17 then
				held = v17.target.kind
			end

			local heldName

			if v17 then
				heldName = adornee(v17.target).Name -- inferred equivalent call
			end

			local pressing

			if v18 then
				pressing = v18.target.kind
			end

			local v22 = {
				held = held,
				heldName = heldName,
				pressing = pressing,
				lit = not (v19 and v19.Enabled) and 0 or 1 - v19.OutlineTransparency,
				litName = 0,
				selected = 0,
				padTarget = 0,
				turnButtons = 0,
				turnKeys = 0,
				wheel = 0,
				pad = 0
			}
			local litName

			if v19 and v19.Enabled and v19.Adornee then
				litName = v19.Adornee.Name
			end

			v22.litName = litName
			local selected

			if v20 then
				selected = adornee(v20).Name -- inferred equivalent call
			end

			v22.selected = selected
			local padTarget

			if v21 then
				padTarget = adornee(v21).Name -- inferred equivalent call
			end

			v22.padTarget = padTarget
			v22.turnButtons = v4 ~= nil and v4.Visible
			v22.turnKeys = practiceDragTurn.Instance.Enabled
			v22.wheel = wheel
			v22.pad = pad
			return v22
		end

		dragTest.Parent = script
	end
end

return Drag