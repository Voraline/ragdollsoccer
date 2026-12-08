local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

if not script:IsDescendantOf(LocalPlayer:WaitForChild("PlayerScripts")) then
	return
end

local connections = {}
local v = nil
local v2 = nil
local stateEnabled = nil

local function restore()
	local v3 = v2

	if v3 and v3.Parent and stateEnabled ~= nil then
		local v4 = stateEnabled
		stateEnabled = nil
		v3:SetStateEnabled(Enum.HumanoidStateType.GettingUp, v4)

		if v3.Health > 0 then
			local v5

			if v4 then
				v5 = Enum.HumanoidStateType.GettingUp
			else
				v5 = Enum.HumanoidStateType.Running
			end

			v3:ChangeState(v5)
		end
	end

	stateEnabled = nil
end

local function unwatch() -- 2 equivalent calls inferred from this helper
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
	restore()
	v = nil
	v2 = nil
end

local function watch(character)
	unwatch() -- inferred equivalent call
	v = character
	local function update()
		local v3 = v2

		if not v3 then
			return
		end

		if character:GetAttribute("Ragdolled") == true then
			if stateEnabled == nil then
				stateEnabled = v3:GetStateEnabled(Enum.HumanoidStateType.GettingUp)
			end

			v3:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)

			if v3.Health > 0 then
				v3:ChangeState(Enum.HumanoidStateType.Physics)
			end
		else
			restore()
		end
	end
	local function childAdded(humanoid) -- 1 equivalent call inferred from this helper
		if humanoid:IsA("Humanoid") then
			restore()
			v2 = humanoid
			update()
		end
	end
	table.insert(connections, character:GetAttributeChangedSignal("Ragdolled"):Connect(update))
	table.insert(connections, character.ChildAdded:Connect(childAdded))
	table.insert(connections, character.Destroying:Connect(unwatch))
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		childAdded(humanoid) -- inferred equivalent call
	end
end

LocalPlayer.CharacterAdded:Connect(watch)
LocalPlayer.CharacterRemoving:Connect(function(character)
	if v == character then
		unwatch() -- inferred equivalent call
	end
end)

if LocalPlayer.Character then
	watch(LocalPlayer.Character)
end