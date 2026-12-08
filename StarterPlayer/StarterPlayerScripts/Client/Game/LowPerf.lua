local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Signal = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Signal"))

local LowPerf = {
	["ALLOW_ATTR"] = nil,
	["ALLOW_ATTR"] = nil,
	["ALLOW_ATTR"] = nil,
	["ALLOW_ATTR"] = nil,
	ALLOW_ATTR = "LowPerfModeOn",
	FAR_ATTR = "LowPerfFar",
	PLAYER_ATTR = "LowPerf",
	FORCE_ATTR = "LowPerfForce",
	changed = Signal.new()
}

local v = { "Stands", "Billboards", "Floodlights", "Props" }

local config = {
	Hide = {
		ProStadium = {},
		ProFans = {},
		StandFans = {},
		StadiumBackground = { v },
		Tutorial = {
			{ "StadiumBackground" },
			v
		}
	},
	Light = true,
	LobbyCones = "light",
	LobbyGlowOff = { "Images/GlowTrail" },
	LobbySkip = { "FreeCoins" },
	BodyFar = 120,
	BODY_RATE = 15
}

LowPerf.Config = config

local v2 = false
local v3 = false
local v4 = false

local function hideKind(instance): nil | number
	if instance:IsA("BasePart") or instance:IsA("Decal") then
		return 1
	end

	if
		instance:IsA("LayerCollector")
		or instance:IsA("Light")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("Beam")
		or instance:IsA("Trail")
	then
		return 2
	end

	return nil
end

local v5 = {}

local function chosen(folder, list, instance): boolean
	if #list == 0 then
		return true
	end

	local v6 = {}

	while instance and instance ~= folder do
		table.insert(v6, 1, instance.Name)
		instance = instance.Parent
	end

	if #v6 < #list then
		return false
	end

	for k, list2 in list do
		if not table.find(list2, v6[k]) then
			return false
		end
	end

	return true
end

local function hideOne(p, instance)
	if p.items[instance] ~= nil then
		return
	end

	local v6 = hideKind(instance)

	if v6 == 1 then
		instance.LocalTransparencyModifier = 1

		p.items[instance] = instance:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
			if v4 and instance.LocalTransparencyModifier ~= 1 then
				instance.LocalTransparencyModifier = 1
			end
		end)
	elseif v6 == 2 and instance.Enabled then
		instance.Enabled = false
		p.items[instance] = true
	end
end

local function forget(p)
	local v6 = v5[p]

	if not v6 then
		return
	end

	v5[p] = nil

	for _, conn in v6.conns do
		conn:Disconnect()
	end

	for k, item in v6.items do
		if typeof(item) == "RBXScriptConnection" then
			item:Disconnect()

			if k.Parent then
				k.LocalTransparencyModifier = 0
			end
		elseif item == true and k.Parent then
			k.Enabled = true
		end
	end
end

local function watchRoot(folder, p)
	if v5[folder] then
		return
	end

	local v6 = { conns = {}, items = {} }
	v5[folder] = v6
	local function consider(descendant) -- 1 equivalent call inferred from this helper
		if v4 and chosen(folder, p, descendant) then
			hideOne(v6, descendant)
		end
	end

	for _, descendant in folder:GetDescendants() do
		consider(descendant) -- inferred equivalent call
	end

	table.insert(v6.conns, folder.DescendantAdded:Connect(consider))
	table.insert(v6.conns, folder.DescendantRemoving:Connect(function(descendant)
		local item = v6.items[descendant]

		if typeof(item) == "RBXScriptConnection" then
			item:Disconnect()
		end

		v6.items[descendant] = nil
	end))
	table.insert(v6.conns, folder.AncestryChanged:Connect(function()
		if not folder:IsDescendantOf(workspace) then
			forget(folder)
		end
	end))
end

local function look(child) -- 1 equivalent call inferred from this helper
	if v4 and config.Hide[child.Name] then
		watchRoot(child, config.Hide[child.Name])
	end
end

local v6 = {}
local connections = {}

local function change(instance, propertyName: string, p, flag: boolean) -- 4 equivalent calls inferred from this helper
	if instance[propertyName] == p and not flag then
		return
	end

	local v7 = { inst = instance, prop = propertyName, was = instance[propertyName], guard = nil }
	instance[propertyName] = p

	if flag then
		v7.guard = instance:GetPropertyChangedSignal(propertyName):Connect(function()
			if v4 and instance[propertyName] ~= p then
				v7.was = instance[propertyName]
				instance[propertyName] = p
			end
		end)
	end

	table.insert(v6, v7)
end

local function lobbyEffect(descendant)
	local lobby = workspace:FindFirstChild("Lobby")

	if not lobby then
		return
	end

	if descendant:IsA("SpotLight") then
		if descendant.Shadows then
			change(descendant, "Shadows", false, false) -- inferred equivalent call
		end
	elseif descendant:IsA("Beam") then
		if descendant.Name == config.LobbyCones or table.find(config.LobbyGlowOff, descendant.Name) then
			change(descendant, "Enabled", false, false) -- inferred equivalent call
		elseif descendant.TextureSpeed ~= 0 then
			change(descendant, "TextureSpeed", 0, false) -- inferred equivalent call
		end
	elseif
		descendant:IsA("ParticleEmitter")
		or descendant:IsA("Trail")
		or descendant:IsA("Fire")
		or descendant:IsA("Smoke")
		or descendant:IsA("Sparkles")
	then
		for _, childName in config.LobbySkip do
			local child = lobby:FindFirstChild(childName)

			if child and descendant:IsDescendantOf(child) then
				return
			end
		end

		change(descendant, "Enabled", false, false) -- inferred equivalent call
	end
end

local function lightOn()
	change(Lighting, "GlobalShadows", false, true)

	for _, child in Lighting:GetChildren() do
		if child:IsA("BloomEffect") or child:IsA("SunRaysEffect") then
			change(child, "Enabled", false, true)
		end
	end

	local lobby = workspace:FindFirstChild("Lobby")

	if lobby then
		for _, descendant in lobby:GetDescendants() do
			lobbyEffect(descendant)
		end

		table.insert(connections, lobby.DescendantAdded:Connect(function(descendant)
			if v4 then
				lobbyEffect(descendant)
			end
		end))
	end
end

local function lightOff()
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)

	for i = #v6, 1, -1 do
		local v7 = v6[i]

		if v7.guard then
			v7.guard:Disconnect()
		end

		if v7.inst.Parent or v7.inst == Lighting then
			v7.inst[v7.prop] = v7.was
		end
	end

	table.clear(v6)
end

local function shouldBe() -- 1 equivalent call inferred from this helper
	if not v3 then
		return false
	end

	if RunService:IsStudio() then
		local attribute = workspace:GetAttribute(LowPerf.FORCE_ATTR)

		if type(attribute) == "boolean" then
			return attribute
		end
	end

	return v2 and ReplicatedStorage:GetAttribute(LowPerf.ALLOW_ATTR) == true
end

local function update()
	local v7 = shouldBe() -- inferred equivalent call

	if v7 == v4 then
		return
	end

	v4 = v7
	local localPlayer = Players.LocalPlayer

	if v7 then
		for _, child in workspace:GetChildren() do
			look(child) -- inferred equivalent call
		end

		if config.Light then
			lightOn()
		end
	else
		for k in v5 do
			forget(k)
		end

		lightOff()
	end

	if localPlayer then
		localPlayer:SetAttribute(LowPerf.PLAYER_ATTR, v7 and true or nil)
	end

	LowPerf.changed:Fire(v7)
end

function LowPerf.on()
	return v4
end

function LowPerf.bodyFar()
	if not v4 then
		return 1e999
	end

	local attribute = ReplicatedStorage:GetAttribute(LowPerf.FAR_ATTR)

	if type(attribute) == "number" and attribute > 0 then
		return attribute
	end

	return config.BodyFar
end

function LowPerf.refreshLobby()
	if not (v4 and config.Light) then
		return
	end

	local lobby = workspace:FindFirstChild("Lobby")

	if lobby then
		for _, descendant in lobby:GetDescendants() do
			lobbyEffect(descendant)
		end
	end
end

function LowPerf.setWanted(flag: boolean)
	v2 = flag == true
	update()
end

function LowPerf.OnStart()
	v3 = true
	workspace.ChildAdded:Connect(look)
	ReplicatedStorage:GetAttributeChangedSignal(LowPerf.ALLOW_ATTR):Connect(update)

	if RunService:IsStudio() then
		workspace:GetAttributeChangedSignal(LowPerf.FORCE_ATTR):Connect(update)
	end

	update()
end

return LowPerf