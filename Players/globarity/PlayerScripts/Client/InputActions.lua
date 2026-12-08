local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local v = {
	Name = true,
	Type = true,
	KeyCode = true,
	UIButton = true,
	UIModifier = true,
	PrimaryModifier = true,
	SecondaryModifier = true,
	Up = true,
	Down = true,
	Left = true,
	Right = true,
	Forward = true,
	Backward = true,
	Scale = true,
	Vector2Scale = true,
	Vector3Scale = true,
	PointerIndex = true,
	PressedThreshold = true,
	ReleasedThreshold = true,
	ResponseCurve = true,
	ClampMagnitudeToOne = true,
	DisplayName = true,
	DisplayImage = true
}

local function buildBindings(items)
	local bindings = {}
	local success, result = pcall(function()
		for k, item in items do
			local inputBinding = Instance.new("InputBinding")
			table.insert(bindings, inputBinding)
			inputBinding.Name = "Binding" .. k

			if typeof(item) == "EnumItem" then
				inputBinding.KeyCode = item
			else
				assert(type(item) == "table", "Expected a KeyCode or binding property table")

				if item.Type then
					inputBinding.Type = item.Type
				end

				for k2, item2 in item do
					assert(v[k2], "Unsupported InputBinding property: " .. tostring(k2))

					inputBinding[k2] = item2
				end
			end
		end
	end)

	if not success then
		for _, binding in bindings do
			binding:Destroy()
		end

		error(result, 3)
	end

	return bindings
end

local InputActions = {}
InputActions.__index = InputActions

local function assertAlive(p) -- 4 equivalent calls inferred from this helper
	assert(not p._destroyed, "InputActions context has been destroyed")
end

function InputActions.new(name: string, options)
	assert(RunService:IsClient(), "InputActions must be used on the client")
	assert(#name > 0, "Context name cannot be empty")
	local v2 = options or {}
	local inputContext = Instance.new("InputContext")
	local success, result = pcall(function()
		inputContext.Name = name
		inputContext.Priority = v2.Priority or 0
		inputContext.Sink = v2.Sink == true
		inputContext.Enabled = v2.Enabled ~= false
		inputContext.Parent = Players.LocalPlayer:WaitForChild("PlayerScripts")
	end)

	if not success then
		inputContext:Destroy()
		error(result, 2)
	end

	return (setmetatable({ Instance = inputContext, _actions = {}, _destroyed = false }, InputActions))
end

function InputActions:Get(p: string)
	assertAlive(self) -- inferred equivalent call
	local action = self._actions[p]
	assert(action, "Unknown input action: " .. p)
	return action
end

function InputActions:Bind(name: string, data)
	assertAlive(self) -- inferred equivalent call
	local v2 = #name > 0 and not self._actions[name]
	assert(v2, "Input action name must be nonempty and unique: " .. name)
	local inputAction = Instance.new("InputAction")
	local v3 = {}
	local success, result = pcall(function()
		inputAction.Name = name
		inputAction.Type = data.Type or Enum.InputActionType.Bool
		assert(
			inputAction.Type == Enum.InputActionType.Bool or not (data.Pressed or data.Released),
			"Pressed/Released callbacks require a Bool action; use Changed for other types"
		)

		v3 = buildBindings(data.Bindings or {})

		for _, v4 in v3 do
			v4.Parent = inputAction
		end

		if data.Pressed then
			inputAction.Pressed:Connect(data.Pressed)
		end

		if data.Released then
			inputAction.Released:Connect(data.Released)
		end

		if data.Changed then
			inputAction.StateChanged:Connect(data.Changed)
		end

		inputAction.Parent = self.Instance
	end)

	if not success then
		for _, v4 in v3 do
			v4:Destroy()
		end

		inputAction:Destroy()
		error(result, 2)
	end

	self._actions[name] = inputAction
	return inputAction
end

function InputActions:Rebind(p: string, p2)
	local parent = self:Get(p)
	local bindings = buildBindings(p2)

	for _, inputBinding in parent:GetChildren() do
		if inputBinding:IsA("InputBinding") then
			inputBinding:Destroy()
		end
	end

	for _, binding in bindings do
		binding.Parent = parent
	end
end

function InputActions:Unbind(p: string): boolean
	assertAlive(self) -- inferred equivalent call
	local action = self._actions[p]

	if not action then
		return false
	end

	self._actions[p] = nil
	action:Destroy()
	return true
end

function InputActions.SetEnabled(p, enabled: boolean)
	assertAlive(p) -- inferred equivalent call
	p.Instance.Enabled = enabled
end

function InputActions:Destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true

	self.Instance:Destroy()
	table.clear(self._actions)
end

return InputActions