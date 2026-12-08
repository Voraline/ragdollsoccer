local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))
local Signal = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Signal"))

local ProLobbyView = {}

local config = {
	SideMargin = 25,
	LobbySlack = 20,
	LobbyLeave = 6,
	Away = true,
	AwayEmpty = true,
	AwayRoots = { "Lobby", "DailyFeaturedDisplays", "PackIndexAnchors", "DailyPackAnchors" },
	AwayShell = {
		"Exterior Walls",
		"Roof",
		"Window",
		"Union",
		"LobbyBase",
		"Floor",
		"Ceiling",
		"Pillars"
	},
	AwayModels = { "Pack" },
	AwayBudget = 0.001,
	GuiSweep = 1,
	AWAY_LTM = 2,
	BodyShadowRange = 50,
	BodyShadowEvery = 0.25,
	ShadowRoots = { "Lobby", "DailyFeaturedDisplays" }
}

ProLobbyView.Config = config
ProLobbyView.awayChanged = Signal.new()

local parts = {}
local set = {}
local v = false

local v2 = Vector3.new(0, 0, 0)
local v3 = -Vector3.new(0, 0, 1)
local v4 = 1e999

local v5 = nil
local v6 = nil
local cframe = CFrame.identity
local v7 = Vector3.new(0, 0, 0)

local function set2(flag: boolean) -- 1 equivalent call inferred from this helper
	v = flag
	local localTransparencyModifier = flag and 1 or 0

	for _, v8 in parts do
		v8.LocalTransparencyModifier = localTransparencyModifier
	end
end

local function consider(part)
	if set[part] or not part:IsA("BasePart") then
		return
	end

	set[part] = true

	if (part.Position - v2):Dot(v3) > v4 + config.SideMargin then
		table.insert(parts, part)

		if v then
			part.LocalTransparencyModifier = 1
		end
	end
end

local function watch(folder) -- 4 equivalent calls inferred from this helper
	for _, part in folder:GetDescendants() do
		if set[part] or not part:IsA("BasePart") then
			continue
		end

		set[part] = true

		if not ((part.Position - v2):Dot(v3) > v4 + config.SideMargin) then
			continue
		end

		table.insert(parts, part)

		if v then
			part.LocalTransparencyModifier = 1
		end
	end

	folder.DescendantAdded:Connect(consider)
end

local function inBox(position: Vector3, p: number): boolean
	local v8 = v5

	if not (v8 and v8.Parent) then
		return false
	end

	local position2 = v8:GetPivot().Position

	if position2 ~= v6 then
		v6 = position2
		local boundingBox, v9 = v8:GetBoundingBox()
		local v10 = v9 / 2
		cframe = boundingBox
		v7 = v10
	end

	local pointToObjectSpace = cframe:PointToObjectSpace(position)
	return math.abs(pointToObjectSpace.X) <= v7.X + p
		and math.abs(pointToObjectSpace.Y) <= v7.Y + p
		and math.abs(pointToObjectSpace.Z) <= v7.Z + p
end

local function inLobby(currentCamera) -- 1 equivalent call inferred from this helper
	return inBox(currentCamera.CFrame.Position, config.LobbySlack + (not v and 0 or config.LobbyLeave))
end

local v8 = {}
local v9 = {}
local connections = {}
local v10 = false
local v11 = nil

local function hold(instance, propertyName: string, p)
	if v8[instance] then
		return
	end

	local v12 = instance[propertyName]
	local v13 = {
		prop = propertyName,
		was = propertyName == "LocalTransparencyModifier" and v12 == config.AWAY_LTM and 0 or v12,
		value = p,
		guard = nil
	}
	v8[instance] = v13
	instance[propertyName] = p
	v13.guard = instance:GetPropertyChangedSignal(propertyName):Connect(function()
		if instance[propertyName] ~= p then
			v13.was = instance[propertyName]
			instance[propertyName] = p
		end
	end)
end

local function hideWhole(folder)
	if v9[folder] then
		return
	end

	v9[folder] = true

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			hold(part, "LocalTransparencyModifier", config.AWAY_LTM)
		end
	end
end

local function bodyOf(p) -- 2 equivalent calls inferred from this helper
	local parent = p.Parent

	while parent and not parent:IsA("Model") do
		parent = parent.Parent
	end

	return parent
end

local function takeDetail(ancestor, instance)
	if instance:IsA("Beam") then
		hold(instance, "Enabled", false)
	elseif instance:IsA("BasePart") then
		if instance.Name == "Head" then
			local parent = bodyOf(instance) -- inferred equivalent call

			if parent and parent ~= ancestor and parent:IsDescendantOf(ancestor) then
				hideWhole(parent)
				return
			end
		end

		local parent = instance.Parent

		while parent and parent ~= ancestor do
			if v9[parent] then
				hold(instance, "LocalTransparencyModifier", config.AWAY_LTM)
				return
			end

			parent = parent.Parent
		end
	elseif instance:IsA("Model") and table.find(config.AwayModels, instance.Name) then
		hideWhole(instance)
	end
end

local function inShell(p, instance): boolean
	if p ~= v5 then
		return false
	end

	while instance.Parent and instance.Parent ~= p do
		instance = instance.Parent
	end

	return instance.Parent == p and table.find(config.AwayShell, instance.Name) ~= nil
end

local v12 = {
	"Light",
	"LayerCollector",
	"ParticleEmitter",
	"Beam",
	"Trail",
	"Highlight",
	"Fire",
	"Smoke",
	"Sparkles"
}

local function takeAll(p, instance)
	if instance:IsA("BasePart") then
		if not inShell(p, instance) then
			hold(instance, "LocalTransparencyModifier", config.AWAY_LTM)
		end
	elseif instance:IsA("Decal") then
		if not inShell(p, instance) then
			hold(instance, "LocalTransparencyModifier", 1)
		end
	else
		for _, className in v12 do
			if instance:IsA(className) then
				hold(instance, "Enabled", false)
				return
			end
		end
	end
end

local function take(p, p2) -- 2 equivalent calls inferred from this helper
	if config.AwayEmpty then
		takeAll(p, p2)
	else
		takeDetail(p, p2)
	end
end

local descendants = {}
local folders = {}
local v13 = 1

local function drain()
	local count = #descendants

	if count < v13 then
		return
	end

	local lastTime = os.clock()
	local v14 = v13

	while v14 <= count do
		local v15 = descendants[v14]
		local v16 = folders[v14]

		if v15:IsDescendantOf(v16) then
			take(v16, v15) -- inferred equivalent call
		end

		v14 += 1

		if v14 % 16 == 0 and os.clock() - lastTime > config.AwayBudget then
			break
		end
	end

	if not (count < v14) then
		v13 = v14

		return
	end

	table.clear(descendants)
	table.clear(folders)
	v13 = 1
end

local function hideRoot(folder)
	for _, descendant in folder:GetDescendants() do
		table.insert(descendants, descendant)
		table.insert(folders, folder)
	end

	table.insert(connections, folder.DescendantAdded:Connect(function(descendant)
		if v10 then
			take(folder, descendant) -- inferred equivalent call
		end
	end))
	table.insert(connections, folder.DescendantRemoving:Connect(function(descendant)
		local v14 = v8[descendant]

		if v14 then
			if v14.guard then
				v14.guard:Disconnect()
			end

			v8[descendant] = nil
		end

		v9[descendant] = nil
	end))
end

local v14 = {}
local children = {}
local v15 = 0

local function inRoots(adornee): boolean -- 2 equivalent calls inferred from this helper
	for _, ancestor in children do
		if adornee == ancestor or adornee:IsDescendantOf(ancestor) then
			return true
		end
	end

	return false
end

local function checkGui(p)
	local adornee = v10 and not v8[p] and v14[p] and p.Adornee

	if adornee and inRoots(adornee) then -- inferred equivalent call
		hold(p, "Enabled", false)
	end
end

local function sweepGuis() -- 2 equivalent calls inferred from this helper
	for k in v14 do
		if not v10 or v8[k] or not v14[k] then
			continue
		end

		local adornee = k.Adornee

		if adornee and inRoots(adornee) then -- inferred equivalent call
			hold(k, "Enabled", false)
		end
	end
end

local function trackGuis(folder)
	local function add(descendant) -- 1 equivalent call inferred from this helper
		if descendant:IsA("SurfaceGui") or descendant:IsA("BillboardGui") then
			v14[descendant] = true

			if v10 and config.AwayEmpty then
				task.defer(checkGui, descendant)
			end
		end
	end

	for _, descendant in folder:GetDescendants() do
		add(descendant) -- inferred equivalent call
	end

	folder.DescendantAdded:Connect(add)
	folder.DescendantRemoving:Connect(function(descendant)
		v14[descendant] = nil
	end)
end

local function setAway(flag: boolean)
	v10 = flag

	if flag then
		table.clear(children)

		for _, childName in config.AwayRoots do
			local child = workspace:FindFirstChild(childName)

			if not child then
				continue
			end

			table.insert(children, child)
			hideRoot(child)
		end

		if config.AwayEmpty then
			sweepGuis() -- inferred equivalent call
			v15 = os.clock() + config.GuiSweep
		end

		drain()
	else
		table.clear(descendants)
		table.clear(folders)
		v13 = 1
		table.clear(children)

		for _, connection in connections do
			connection:Disconnect()
		end

		table.clear(connections)

		for _, v16 in v8 do
			if not v16.guard then
				continue
			end

			v16.guard:Disconnect()
			v16.guard = nil
		end

		for wasByProp, v16 in v8 do
			if wasByProp.Parent then
				wasByProp[v16.prop] = v16.was
			end
		end

		table.clear(v8)
		table.clear(v9)

		if v11 and v11.refreshLobby then
			v11.refreshLobby()
		end
	end

	ProLobbyView.awayChanged:Fire(flag)
end

local v16 = {}
local folderSet = {}
local v17 = 0

local function shadeBody(p, far: boolean) -- 1 equivalent call inferred from this helper
	p.far = far

	for k, part in p.parts do
		if far then
			if k.CastShadow then
				k.CastShadow = false
				p.parts[k] = true
			end
		elseif part then
			p.parts[k] = false
			k.CastShadow = true
		end
	end
end

local function dropBody(folder) -- 1 equivalent call inferred from this helper
	local v18 = v16[folder]

	if not v18 then
		return
	end

	v16[folder] = nil

	for _, conn in v18.conns do
		conn:Disconnect()
	end

	if v18.far then
		shadeBody(v18, false) -- inferred equivalent call
	end
end

local function addBody(part, folder)
	local folder2 = bodyOf(part) -- inferred equivalent call

	if not folder2 or folder2 == folder then
		return
	end

	local v18 = v16[folder2]

	if v18 then
		v18.head = part
		return
	end

	local v19 = { head = part, parts = {}, far = false, conns = {} }
	v16[folder2] = v19

	for _, part2 in folder2:GetDescendants() do
		if part2:IsA("BasePart") then
			v19.parts[part2] = false
		end
	end

	table.insert(v19.conns, folder2.DescendantAdded:Connect(function(part2)
		if part2:IsA("BasePart") and v19.parts[part2] == nil then
			v19.parts[part2] = false

			if v19.far and part2.CastShadow then
				part2.CastShadow = false
				v19.parts[part2] = true
			end
		end
	end))
	table.insert(v19.conns, folder2.DescendantRemoving:Connect(function(descendant)
		v19.parts[descendant] = nil
	end))
	table.insert(v19.conns, folder2.AncestryChanged:Connect(function()
		if not folder2:IsDescendantOf(folder) then
			dropBody(folder2) -- inferred equivalent call
		end
	end))
end

local function watchBodies(folder)
	if folderSet[folder] then
		return
	end

	folderSet[folder] = true

	for _, part in folder:GetDescendants() do
		if part.Name == "Head" and part:IsA("BasePart") then
			addBody(part, folder)
		end
	end

	folder.DescendantAdded:Connect(function(part)
		if part.Name == "Head" and part:IsA("BasePart") then
			addBody(part, folder)
		end
	end)
end

local function shadeBodies(currentCamera)
	local bodyShadowRange = config.BodyShadowRange

	if not currentCamera then
		return
	end

	local position = currentCamera.CFrame.Position

	for _, v18 in v16 do
		local v19

		if bodyShadowRange then
			local magnitude = (v18.head.Position - position).Magnitude

			if v18.far then
				v19 = bodyShadowRange - 5 < magnitude
			else
				v19 = bodyShadowRange < magnitude
			end
		else
			v19 = false
		end

		if v19 ~= v18.far then
			shadeBody(v18, v19)
		end
	end
end

local function lobbySeen(currentCamera)
	local v18 = config.LobbySlack + (v10 and 0 or config.LobbyLeave)

	if currentCamera and inBox(currentCamera.CFrame.Position, v18) then
		return true
	end

	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	return character ~= nil and inBox(character:GetPivot().Position, v18)
end

local flag = false
local function step()
	local currentCamera = workspace.CurrentCamera

	if flag then
		local v18

		if currentCamera == nil then
			v18 = false
		else
			v18 = inLobby(currentCamera) -- inferred equivalent call
		end

		if v18 ~= v then
			set2(v18) -- inferred equivalent call
		end
	end

	if config.Away then
		local v18

		if v5 == nil or v5.Parent == nil then
			v18 = false
		else
			v18 = not lobbySeen(currentCamera)
		end

		if v18 == v10 then
			if v10 then
				drain()

				if config.AwayEmpty then
					local now = os.clock()

					if v15 <= now then
						v15 = os.clock() + config.GuiSweep
						sweepGuis() -- inferred equivalent call
					end
				end
			end
		else
			setAway(v18)
		end
	elseif v10 then
		setAway(false)
	end

	if not v10 then
		local now = os.clock()

		if v17 <= now then
			v17 = os.clock() + config.BodyShadowEvery
			shadeBodies(currentCamera)
		end
	end
end

function ProLobbyView.away()
	return v10
end

function ProLobbyView.reset()
	local v18 = v5

	if not (v18 and flag) then
		return
	end

	v = false

	for _, v19 in parts do
		v19.LocalTransparencyModifier = 0
	end

	table.clear(parts)
	table.clear(set)
	task.spawn(function()
		local Pitch = require((Game.ProMode:WaitForChild("Pitch")))
		local proStadium = workspace:WaitForChild("ProStadium", 30)
		local v19 = Pitch.get()
		local lastTime = os.clock()

		while not v19 and os.clock() - lastTime < 30 do
			task.wait(0.5)
			v19 = Pitch.get()
		end

		if not (v19 and proStadium and proStadium:IsA("Model")) then
			return
		end

		v2 = v19.centre
		local v20 = v18:GetPivot().Position - v2

		if math.abs(v20.Z) - v19.halfWidth >= math.abs(v20.X) - v19.halfLength then
			v3 = Vector3.new(0, 0, 1) * math.sign(v20.Z)
			v4 = v19.halfWidth
		else
			v3 = Vector3.new(1, 0, 0) * math.sign(v20.X)
			v4 = v19.halfLength
		end

		watch(proStadium) -- inferred equivalent call
		local proFans = workspace:FindFirstChild("ProFans")

		if proFans and proFans:IsA("Model") then
			set[proFans] = true
			watch(proFans) -- inferred equivalent call
		end
	end)
end

local function startPro(lobby)
	local proStadium = workspace:WaitForChild("ProStadium", 60)

	if not (proStadium and proStadium:IsA("Model")) then
		return
	end

	local Pitch = require((Game.ProMode:WaitForChild("Pitch")))
	local v18 = Pitch.get()
	local lastTime = os.clock()

	while not v18 and os.clock() - lastTime < 60 do
		task.wait(0.5)
		v18 = Pitch.get()
	end

	if not v18 then
		warn("[ProLobbyView] no pitch to measure from: the stand by the lobby stays")
		return
	end

	v2 = v18.centre
	local v19 = lobby:GetPivot().Position - v2

	if math.abs(v19.Z) - v18.halfWidth >= math.abs(v19.X) - v18.halfLength then
		v3 = Vector3.new(0, 0, 1) * math.sign(v19.Z)
		v4 = v18.halfWidth
	else
		v3 = Vector3.new(1, 0, 0) * math.sign(v19.X)
		v4 = v18.halfLength
	end

	watch(proStadium) -- inferred equivalent call

	local function watchCrowd(model)
		if model.Name == "ProFans" and model:IsA("Model") and not set[model] then
			set[model] = true

			for _, part in model:GetDescendants() do
				if set[part] or not part:IsA("BasePart") then
					continue
				end

				set[part] = true

				if not ((part.Position - v2):Dot(v3) > v4 + config.SideMargin) then
					continue
				end

				table.insert(parts, part)

				if v then
					part.LocalTransparencyModifier = 1
				end
			end

			model.DescendantAdded:Connect(consider)
		end
	end
	workspace.ChildAdded:Connect(watchCrowd)
	local proFans = workspace:FindFirstChild("ProFans")

	if proFans and proFans.Name == "ProFans" and proFans:IsA("Model") and not set[proFans] then
		set[proFans] = true
		watch(proFans) -- inferred equivalent call
	end

	flag = true
end

function ProLobbyView.OnStart()
	task.spawn(function()
		local lobby = workspace:WaitForChild("Lobby", 60)

		if not (lobby and lobby:IsA("Model")) then
			return
		end

		v5 = lobby
		local playerGui = Players.LocalPlayer and Players.LocalPlayer:WaitForChild("PlayerGui", 30)

		if playerGui then
			trackGuis(playerGui)
		end

		local function shadowRoot(child) -- 1 equivalent call inferred from this helper
			if table.find(config.ShadowRoots, child.Name) then
				watchBodies(child)
			end
		end
		workspace.ChildAdded:Connect(shadowRoot)

		for _, child in workspace:GetChildren() do
			shadowRoot(child) -- inferred equivalent call
		end

		local lowPerf = script.Parent:FindFirstChild("LowPerf")

		if lowPerf and lowPerf:IsA("ModuleScript") then
			local success, result = pcall(require, lowPerf)

			if not success or type(result) ~= "table" then
				result = nil
			end

			v11 = result
		end

		if v11 and v11.changed then
			v11.changed:Connect(function(flag2: boolean)
				if flag and v and not flag2 then
					v = true

					for _, v18 in parts do
						v18.LocalTransparencyModifier = 1
					end
				end
			end)
		end

		RunService:BindToRenderStep("ProLobbyView", Enum.RenderPriority.Last.Value + 10, step)

		if ProMode.isPro() then
			startPro(lobby)
		end
	end)
end

return ProLobbyView