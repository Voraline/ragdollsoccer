local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local Painter = require((script:WaitForChild("Painter")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local ClubKits = {}

local KIT_ATTR = MannequinRig.KIT_ATTR or "ClubKit"

local function partsOf(instance)
	local childrenByChildName = {}

	for _, childName in Painter.PARTS do
		local child = instance:FindFirstChild(childName)

		if child and Painter.fits(child) then
			childrenByChildName[childName] = child
		end
	end

	return childrenByChildName
end

local function kitOf(instance) -- 3 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(KIT_ATTR)

	if type(attribute) == "string" and attribute ~= "" then
		return attribute
	end

	return nil
end

function ClubKits.dress(instance)
	local attribute = kitOf(instance) -- inferred equivalent call

	if attribute then
		Painter.wear(instance, partsOf(instance), attribute)
	elseif Painter.wearing(instance) then
		Painter.forget(instance)
	else
		Painter.sweep(instance)
	end
end

function ClubKits.dressParts(p, items, value: string?)
	if type(value) == "string" and value ~= "" then
		local v = {}

		for k, item in items do
			if Painter.fits(item, k) then
				v[k] = item
			end
		end

		Painter.wear(p, v, value)
	elseif Painter.wearing(p) then
		Painter.forget(p)
	end
end

function ClubKits.addPieces(p, p2: string)
	return Painter.addPieces(p, p2)
end

function ClubKits.undress(p)
	Painter.forget(p)
end

function ClubKits.letGo(p)
	Painter.drop(p)
end

local v = {}
local v2 = {}

local function fn() end

local function unwatch(model)
	local v3 = v[model]

	if v3 then
		v[model] = nil

		for _, connection in v3 do
			connection:Disconnect()
		end
	end

	v2[model] = nil

	if Painter.wearing(model) then
		if model:IsDescendantOf(game) then
			Painter.forget(model)
		else
			Painter.drop(model)
		end
	end
end

local function watch(model)
	if v[model] or not model:IsA("Model") then
		return
	end

	local connections = {}
	v[model] = connections
	table.insert(connections, model:GetAttributeChangedSignal(KIT_ATTR):Connect(function()
		ClubKits.dress(model)
	end))

	table.insert(connections, model.DescendantAdded:Connect(function(descendant)
		local v3

		if Painter.MESHES[descendant.Name] == nil then
			v3 = false
		else
			v3 = descendant.Parent == model
		end

		if kitOf(model) and (v3 or descendant.Name == BodyLook.NAME) and not v2[model] then -- inferred equivalent call
			v2[model] = true
			task.defer(function()
				v2[model] = nil

				if v[model] then
					ClubKits.dress(model)
				end
			end)
		end
	end))
	table.insert(connections, model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(game) then
			unwatch(model)
		end
	end))

	table.insert(connections, model:GetAttributeChangedSignal("Team"):Connect(function()
		fn(1)
	end))

	ClubKits.dress(model)
end

local function added(instance)
	if instance:IsDescendantOf(game) then
		watch(instance)
	end
end

MannequinRig.kitPainter = ClubKits.dress

ClubKits.HEAL_TELL = 300
ClubKits.HEAL_AFTER = 1

ClubKits.FRESH_EVERY = 3
ClubKits.FRESH_AFTER = 1.5
ClubKits.FRESH_FIRST = { 4, 15 }

local v3 = { ClubMatchState = true, ClubMatchIntro = true, ClubMatchGo = true }

local v4 = { "ClubBlueKit", "ClubRedKit" }
local nows = {}
local lastTime = -1e999

local function refreshing(): boolean
	if ReplicatedStorage:GetAttribute("KitHealRefresh") ~= true then
		return false
	end

	for _, attributeName in v4 do
		if workspace:GetAttribute(attributeName) ~= nil then
			return true
		end
	end

	return false
end

function ClubKits.heal()
	local v5 = {}
	local function note(k: string, value: number?) -- 5 equivalent calls inferred from this helper
		v5[k] = (v5[k] or 0) + (value or 1)
	end

	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if not (model:IsA("Model") and model:IsDescendantOf(game)) then
			continue
		end

		if v[model] then
			local attribute = kitOf(model) -- inferred equivalent call

			if attribute then
				if Painter.designOf(model) ~= attribute then
					ClubKits.dress(model)
					note("body not dressed") -- inferred equivalent call
				end
			elseif Painter.wearing(model) then
				ClubKits.dress(model)
				note("kit left on") -- inferred equivalent call
			else
				local sweep = Painter.sweep(model)

				if sweep > 0 then
					note("old kit left on", sweep) -- inferred equivalent call
				end
			end
		else
			watch(model)
			note("body not watched") -- inferred equivalent call
		end
	end

	for k, v6 in Painter.heal() do
		note(k, v6) -- inferred equivalent call
	end

	local now = os.clock()

	for k in v5 do
		if not (not nows[k] or now - nows[k] >= ClubKits.HEAL_TELL) then
			continue
		end

		nows[k] = now
		warn("[ClubKits] kit drawn again: " .. k)
	end

	return v5
end

local function runHeal(flag: boolean?)
	if ReplicatedStorage:GetAttribute("KitHealOn") == false then
		return
	end

	local success, result = pcall(function()
		ClubKits.heal()

		if flag and refreshing() then
			for _ = 1, Painter.MAX_DESIGNS do
				if not Painter.refreshDue(ClubKits.FRESH_EVERY) then
					break
				end
			end
		end
	end)

	if not success and os.clock() - lastTime >= ClubKits.HEAL_TELL then
		lastTime = os.clock()
		warn("[ClubKits] heal: " .. tostring(result))
	end
end

local flag = false
fn = function(duration: number)
	if flag then
		return
	end

	flag = true
	task.delay(duration, function()
		flag = false
		runHeal(false)
	end)
end

local v5 = false
local function freshSoon(duration: number)
	if v5 or not refreshing() then
		return
	end

	v5 = true
	task.delay(duration, function()
		v5 = false
		runHeal(true)
	end)
end

function Painter.onPainted(p: string)
	if ReplicatedStorage:GetAttribute("KitHealRefresh") ~= true then
		return
	end

	for _, duration in ClubKits.FRESH_FIRST do
		task.delay(duration, function()
			if ReplicatedStorage:GetAttribute("KitHealOn") ~= false and refreshing() then
				local success, result = pcall(Painter.refresh, p)

				if not success and os.clock() - lastTime >= ClubKits.HEAL_TELL then
					lastTime = os.clock()
					warn("[ClubKits] fresh sheet: " .. tostring(result))
				end
			end
		end)
	end
end

local LocalPlayer = Players.LocalPlayer

if LocalPlayer then
	LocalPlayer:GetAttributeChangedSignal("KickoffHold"):Connect(function()
		local kickoffHold = LocalPlayer:GetAttribute("KickoffHold")

		if type(kickoffHold) ~= "number" then
			return
		end

		task.delay(ClubKits.HEAL_AFTER, runHeal, false)
		local v6 = kickoffHold - workspace:GetServerTimeNow()
		task.delay(not (v6 > 0 and v6 < 60) and 4 or v6 + 0.5, runHeal, true)
	end)
end

workspace.AttributeChanged:Connect(function(value: string)
	if v3[value] then
		local FRESH_AFTER = ClubKits.FRESH_AFTER

		if not v5 then
			if not refreshing() then
				return
			end

			v5 = true
			task.delay(FRESH_AFTER, function()
				v5 = false
				runHeal(true)
			end)
		end
	elseif string.find(value, "Kit", 1, true) then
		fn(2)
	end
end)

if LocalPlayer then
	LocalPlayer.CharacterAdded:Connect(function()
		if not v5 then
			if not refreshing() then
				return
			end

			v5 = true
			task.delay(2, function()
				v5 = false
				runHeal(true)
			end)
		end
	end)
end

UserInputService.WindowFocused:Connect(function()
	if not v5 then
		if not refreshing() then
			return
		end

		v5 = true
		task.delay(0.5, function()
			v5 = false
			runHeal(true)
		end)
	end
end)

CollectionService:GetInstanceAddedSignal("MannequinCharacter"):Connect(added)
CollectionService:GetInstanceRemovedSignal("MannequinCharacter"):Connect(unwatch)

for _, v6 in CollectionService:GetTagged("MannequinCharacter") do
	task.spawn(added, v6)
end

function ClubKits.stats()
	local stats = Painter.stats()
	local count = 0

	for _ in v do
		count += 1
	end

	stats.watched = count
	return stats
end

if not RunService:IsStudio() then
	return ClubKits
end

local clubKitsProbe = Instance.new("BindableFunction")
clubKitsProbe.Name = "ClubKitsProbe"
function clubKitsProbe.OnInvoke(p: string, instance)
	if p == "stats" then
		return ClubKits.stats()
	elseif p == "dress" then
		ClubKits.dress(instance)
		return Painter.wearing(instance)
	end

	if p == "shows" then
		if typeof(instance) ~= "Instance" then
			instance = workspace:FindFirstChild(instance)
		end

		local count = 0

		if not instance then
			return count
		end

		for _, childName in Painter.PARTS do
			local child = instance:FindFirstChild(childName)

			if child and Painter.shows(child) then
				count += 1
			end
		end

		return count
	elseif p == "bench" then
		local lastTime2 = os.clock()
		local v6 = {}

		for k, v7 in instance do
			local v8 = "bench" .. k
			v6[k] = v8
			Painter.wear(v8, {}, v7)
		end

		local v7 = os.clock() + 120

		while os.clock() < v7 do
			local stats = Painter.stats()

			if stats.status == "broken" or stats.queued == 0 and stats.painting == 0 and stats.status ~= "loading" then
				break
			end

			task.wait(0.1)
		end

		local stats = Painter.stats()
		stats.wall = os.clock() - lastTime2

		for _, v8 in v6 do
			Painter.forget(v8)
		end

		return stats
	else
		if p == "free" then
			Painter.freeAll()
			return Painter.stats()
		elseif p == "drop" then
			Painter.drop(instance)
			return Painter.wearing(instance)
		elseif p == "heal" then
			local lastTime2 = os.clock()
			return {
				fixed = ClubKits.heal(),
				ms = (os.clock() - lastTime2) * 1000
			}
		end

		if p ~= "refresh" then
			return nil
		end

		local lastTime2 = os.clock()
		return {
			ok = Painter.refresh(instance),
			ms = (os.clock() - lastTime2) * 1000
		}
	end
end

clubKitsProbe.Parent = Players.LocalPlayer

return ClubKits