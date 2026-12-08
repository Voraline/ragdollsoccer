local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

if not script:IsDescendantOf(LocalPlayer:WaitForChild("PlayerScripts")) then
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CmdrClient = require(ReplicatedStorage:WaitForChild("CmdrClient"))
CmdrClient:SetActivationKeys({ Enum.KeyCode.F2 })

local function updateAccess() -- 1 equivalent call inferred from this helper
	CmdrClient:SetEnabled(LocalPlayer:GetAttribute("CanUseCmdr") == true or LocalPlayer:GetAttribute("CmdrTester") == true)
end
LocalPlayer:GetAttributeChangedSignal("CanUseCmdr"):Connect(updateAccess)
LocalPlayer:GetAttributeChangedSignal("CmdrTester"):Connect(updateAccess)
updateAccess() -- inferred equivalent call