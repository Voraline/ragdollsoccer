local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BodyLook = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("BodyLook")))
local KitLayout = require((script.Parent:WaitForChild("KitLayout")))
local LookLayout = require((script.Parent:WaitForChild("LookLayout")))
local KitLookLayout = require((script.Parent:WaitForChild("KitLookLayout")))

local KitBody = {}
KitBody.WAIT = 30

function KitBody.layout()
	local attribute = ReplicatedStorage:GetAttribute(BodyLook.OLD_ATTR)
	local lastTime = os.clock()

	while attribute == nil and os.clock() - lastTime < KitBody.WAIT do
		task.wait(0.25)
		attribute = ReplicatedStorage:GetAttribute(BodyLook.OLD_ATTR)
	end

	if attribute == nil then
		local characters = ReplicatedStorage:FindFirstChild("Characters")
		local mannequin = characters and characters:FindFirstChild("Mannequin")
		local v

		if mannequin then
			v = BodyLook.kind(mannequin)
		end

		if v == "Kit" then
			return KitLookLayout
		elseif v == "Bold" then
			return LookLayout
		end

		return KitLayout
	end

	if attribute == true then
		return KitLayout
	end

	if ReplicatedStorage:GetAttribute(BodyLook.KIT_ATTR) == false then
		return LookLayout
	end

	return KitLookLayout
end

return KitBody