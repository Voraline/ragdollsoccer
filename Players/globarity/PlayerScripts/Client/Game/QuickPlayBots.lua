local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local QuickPlayTest = require((Game:WaitForChild("QuickPlayTest")))
local parent = script.Parent

local v = nil
local v2 = nil
local flag = false
local v3 = {}

local function modules(): boolean -- 1 equivalent call inferred from this helper
	if v then
		return true
	end

	if flag then
		return false
	end

	local success, result = pcall(function()
		local KeeperDrill = require((parent:WaitForChild("Practice"):WaitForChild("KeeperDrill")))
		local Looks = require((parent:WaitForChild("BotMatch"):WaitForChild("Looks")))
		KeeperDrill.playBodies()
		v = KeeperDrill
		v2 = Looks
	end)

	if not success then
		flag = true
		warn("[QuickPlayBots] " .. tostring(result))
	end

	return v ~= nil
end

local function isBot(model) -- 1 equivalent call inferred from this helper
	return model:IsA("Model")
		and (model:GetAttribute(QuickPlayTest.BOT_ATTR) == true or string.match(model.Name, "^FillBot%d+$") ~= nil)
end

local function add(instance)
	if isBot(instance) and not v3[instance] and modules() then -- inferred equivalent call
		v3[instance] = true
		v.addBody(instance)
		local function tag()
			local attribute = instance:GetAttribute(QuickPlayTest.NAME_ATTR)

			if type(attribute) == "string" and attribute ~= "" and instance:IsDescendantOf(workspace) then
				local success, result = pcall(v2.tag, instance, attribute)

				if not success then
					warn("[QuickPlayBots] name tag: " .. tostring(result))
				end
			end
		end
		instance:GetAttributeChangedSignal(QuickPlayTest.NAME_ATTR):Connect(tag)
		task.spawn(function()
			instance:WaitForChild("Head", 10)
			tag()
		end)
		instance.AncestryChanged:Connect(function()
			if not instance:IsDescendantOf(workspace) then
				v3[instance] = nil
			end
		end)
	end
end

return {
	OnStart = function()
		for _, child in workspace:GetChildren() do
			add(child)
		end

		workspace.ChildAdded:Connect(function(model)
			add(model)

			if model:IsA("Model") and not v3[model] then
				local connection = nil
				connection = model:GetAttributeChangedSignal(QuickPlayTest.BOT_ATTR):Connect(function()
					add(model)

					if v3[model] and connection then
						connection:Disconnect()
					end
				end)
				task.delay(10, function()
					if connection then
						connection:Disconnect()
					end
				end)
			end
		end)
	end
}