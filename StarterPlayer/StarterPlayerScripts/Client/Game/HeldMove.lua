local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local HeldMove = {
	["WAIT"] = nil,
	["WAIT"] = nil,
	["WAIT"] = nil,
	WAIT = 2,
	PAD_DEAD = 0.15,
	PAD_ZONE = 0.1,
	DEBUG = false,
	MOVE_BINDING = "HeldMove",
	SPRINT_BINDING = "HeldSprint"
}

local zero = Vector2.zero

local v = nil
local v2 = nil

local v3 = {}
local count = 0

local function debugOn(): boolean -- 1 equivalent call inferred from this helper
	return HeldMove.DEBUG == true or workspace:GetAttribute("HeldMoveDebug") == true
end

local function say(p: string) -- 2 equivalent calls inferred from this helper
	if debugOn() then -- inferred equivalent call
		print(string.format("[HeldMove] %s (frame %d)", p, count))
	end
end

local function typing(): boolean -- 2 equivalent calls inferred from this helper
	return UserInputService:GetFocusedTextBox() ~= nil
end

local function down(p): number
	if p == Enum.KeyCode.Unknown or not UserInputService:IsKeyDown(p) then
		return 0
	end

	return 1
end

local function keysMove(action)
	if typing() then -- inferred equivalent call
		return zero
	end

	local total = 0
	local total2 = 0

	for _, inputBinding in action:GetChildren() do
		if not (inputBinding:IsA("InputBinding") and inputBinding.Type ~= Enum.InputBindingType.Scriptable) then
			continue
		end

		local right = inputBinding.Right
		local v4 = (right == Enum.KeyCode.Unknown or not UserInputService:IsKeyDown(right)) and 0 or 1

		local left = inputBinding.Left
		total += v4 - ((left == Enum.KeyCode.Unknown or not UserInputService:IsKeyDown(left)) and 0 or 1)

		local up = inputBinding.Up
		local v5 = (up == Enum.KeyCode.Unknown or not UserInputService:IsKeyDown(up)) and 0 or 1

		local down2 = inputBinding.Down
		total2 += v5 - ((down2 == Enum.KeyCode.Unknown or not UserInputService:IsKeyDown(down2)) and 0 or 1)
	end

	local vector2 = Vector2.new(math.clamp(total, -1, 1), (math.clamp(total2, -1, 1)))
	return if vector2.Magnitude > 1 then vector2.Unit else vector2
end

local function touchStick()
	local stickMove = v and v.stickMove

	if type(stickMove) ~= "function" then
		return zero, false
	end

	local v4, v5 = stickMove()

	if typeof(v4) ~= "Vector2" then
		v4 = zero
	end

	return v4, v5 == true
end

local function padMove(action)
	local stick = v2 and v2.stick

	if type(stick) ~= "function" then
		return zero
	end

	local v4 = false

	for _, inputBinding in action:GetChildren() do
		if inputBinding:IsA("InputBinding") and inputBinding.KeyCode == Enum.KeyCode.Thumbstick1 then
			v4 = true
			break
		end
	end

	local v5 = stick()

	if not v4 or typeof(v5) ~= "Vector2" or v5.Magnitude <= HeldMove.PAD_DEAD then
		return zero
	end

	local PAD_ZONE = HeldMove.PAD_ZONE
	return v5.Unit * math.clamp((v5.Magnitude - PAD_ZONE) / (1 - PAD_ZONE), 0, 1)
end

function HeldMove.held()
	local move = v3.Move
	local sprint = v3.Sprint
	local v4 = zero
	local stickMove = v and v.stickMove
	local v5, v6

	if type(stickMove) == "function" then
		local v7
		v5, v7 = stickMove()

		if typeof(v5) ~= "Vector2" then
			v5 = zero
		end

		v6 = v7 == true
	else
		v5 = zero
		v6 = false
	end

	if move then
		v4 = keysMove(move.action)

		if v4.Magnitude < 0.001 then
			v4 = v5
		end

		if v4.Magnitude < 0.001 then
			v4 = padMove(move.action)
		end
	end

	if not sprint or v6 or typing() then -- inferred equivalent call
		return v4, v6
	end

	for _, inputBinding in sprint.action:GetChildren() do
		if not (inputBinding:IsA("InputBinding") and inputBinding.Type ~= Enum.InputBindingType.Scriptable) then
			continue
		end

		local keyCode = inputBinding.KeyCode

		if ((keyCode == Enum.KeyCode.Unknown or not UserInputService:IsKeyDown(keyCode)) and 0 or 1) == 1 then
			return v4, true
		end
	end

	return v4, v6
end

local function usable(p) -- 2 equivalent calls inferred from this helper
	local parent = p.action.Parent
	return p.action.Enabled and not (parent and parent:IsA("InputContext") and not parent.Enabled)
end

local function fire(p, fired) -- 3 equivalent calls inferred from this helper
	p.fired = fired
	p.binding:Fire(fired)
end

local function stop(state, p: string) -- 5 equivalent calls inferred from this helper
	if state.carrying then
		state.carrying = false
		say(state.name .. " off: " .. p) -- inferred equivalent call
	end
end

local function follow(data)
	if usable(data) then -- inferred equivalent call
		if data.differ(data.action:GetState(), data.fired) then
			stop(data, "its own bindings are back in step") -- inferred equivalent call
		else
			local held = data.held()

			if data.differ(held, data.fired) then
				fire(data, held) -- inferred equivalent call
			end

			if not data.differ(held, data.none) then
				stop(data, "let go") -- inferred equivalent call
			end
		end
	else
		stop(data, "switched off again") -- inferred equivalent call
	end
end

local function begin(state)
	if state.differ(state.fired, state.none) and not state.differ(state.action:GetState(), state.fired) then
		state.carrying = true
		follow(state)
	else
		state.carrying = false
		local held = state.held()

		if not state.differ(held, state.none) or state.differ(state.action:GetState(), state.none) then
			return
		end

		state.binding:Fire(state.none)
		fire(state, held) -- inferred equivalent call
		state.carrying = true
		say(string.format("%s on: %s", state.name, (tostring(held)))) -- inferred equivalent call
	end
end

local function step()
	count += 1

	for _, v4 in v3 do
		local pendingAt = v4.pendingAt

		if pendingAt and count - pendingAt >= HeldMove.WAIT then
			v4.pendingAt = nil

			if usable(v4) then -- inferred equivalent call
				begin(v4)
			else
				stop(v4, "switched off") -- inferred equivalent call
			end
		elseif v4.carrying then
			follow(v4)
		end
	end
end

local function pend(p) -- 3 equivalent calls inferred from this helper
	if p then
		p.pendingAt = count
	end
end

function HeldMove.resume()
	pend(v3.Move) -- inferred equivalent call
	pend(v3.Sprint) -- inferred equivalent call
end

function HeldMove.carrying()
	local move = v3.Move
	local sprint = v3.Sprint
	return move ~= nil and move.carrying, sprint ~= nil and sprint.carrying
end

local function newCarry(name2: string, parent, name: string, p, fn, differ)
	local inputBinding = Instance.new("InputBinding")
	inputBinding.Name = name
	inputBinding.Type = Enum.InputBindingType.Scriptable
	inputBinding.Parent = parent
	local carry = {
		name = name2,
		action = parent,
		binding = inputBinding,
		none = p,
		held = fn,
		differ = differ,
		pendingAt = nil,
		carrying = false,
		fired = p
	}

	parent:GetPropertyChangedSignal("Enabled"):Connect(function()
		pend(carry) -- inferred equivalent call
	end)
	return carry
end

local function differMove(p, p2): boolean
	if typeof(p) == "Vector2" and typeof(p2) == "Vector2" then
		return (p - p2).Magnitude > 0.001
	end

	return typeof(p) ~= typeof(p2)
end

local function differSprint(p, p2): boolean
	return (p == true) ~= (p2 == true)
end

local function letGo()
	for _, v4 in v3 do
		v4.pendingAt = nil

		if not v4.carrying then
			continue
		end

		fire(v4, v4.none) -- inferred equivalent call
		stop(v4, "window left") -- inferred equivalent call
	end
end

function HeldMove.OnStart()
	local mobileControls = script.Parent:FindFirstChild("MobileControls")

	if mobileControls and mobileControls:IsA("ModuleScript") then
		local module = require(mobileControls)
		v = module
	end

	local padStick = script.Parent:FindFirstChild("PadStick")

	if padStick and padStick:IsA("ModuleScript") then
		local module = require(padStick)
		v2 = module
	end

	task.spawn(function()
		local mannequin = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Mannequin", 60)
		local move = mannequin and mannequin:WaitForChild("Move", 60)
		local sprint = mannequin and mannequin:WaitForChild("Sprint", 60)

		if not (mannequin and mannequin:IsA("InputContext")) then
			warn("[HeldMove] no Mannequin controls: a move held through a pause needs a new press")
			return
		end

		if move and move:IsA("InputAction") then
			v3.Move = newCarry("Move", move, HeldMove.MOVE_BINDING, zero, function()
				return (HeldMove.held())
			end, differMove)
		end

		if sprint and sprint:IsA("InputAction") then
			v3.Sprint = newCarry("Sprint", sprint, HeldMove.SPRINT_BINDING, false, function()
				local _, v4 = HeldMove.held()
				return v4
			end, differSprint)
		end

		mannequin:GetPropertyChangedSignal("Enabled"):Connect(function()
			HeldMove.resume()
		end)
	end)

	RunService:BindToRenderStep("HeldMove", Enum.RenderPriority.Input.Value, step)
	UserInputService.WindowFocusReleased:Connect(letGo)
end

return HeldMove