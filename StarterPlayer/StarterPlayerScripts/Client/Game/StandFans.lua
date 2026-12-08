local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local StandFans = {}

local config2 = {
	IdleRate = 3.5,
	IdleRateTense = 7,
	GoalRate = 8,
	GoalTime = 11,
	Stagger = 0.45,
	TensionNear = 30,
	TensionFar = 150,
	TensionRise = 1.5,
	TensionFall = 0.4,
	Cheer = {
		Clips = {
			{ Id = 1847279317, Start = 1, Length = 12, Level = 0.37 },
			{ Id = 1847279315, Start = 0.9, Length = 12, Level = 0.33 },
			{ Id = 1847279359, Start = 1, Length = 12, Level = 0.31 }
		},
		Volume = 0.5,
		FadeIn = 0.35,
		FadeOut = 4,
		PitchJitter = 0.02,
		AwayShare = 0.3,
		Up = 6,
		Falloff = {
			[0] = 1,
			[60] = 1,
			[150] = 0.6,
			[300] = 0.3,
			[500] = 0
		}
	}
}

StandFans.Config = config2

local v = nil
local positions = {}

local v2 = {}
local v3 = {}
local v4 = {}
local v5 = { Red = {}, Blue = {} }

local v6 = {}
local v7 = { Red = {}, Blue = {} }

local v8 = {}
local v9 = { Red = {}, Blue = {} }
local v10 = false
local v11 = {}

local v12 = nil
local parent = nil
local v13 = {}
local v14 = {}

local v15 = {}
local v16 = 0

local function v17(): boolean
	return false
end

local function cheerQuiet() -- 1 equivalent call inferred from this helper
	return v17() or Players.LocalPlayer:GetAttribute("InTutorial") == true
end

local total = 0
local total2 = 0

function StandFans.rise(team: string, p: number?)
	local now = os.clock()
	local v18 = p or config2.GoalTime

	for _, v19 in v2 do
		local v20 = math.random() * config2.Stagger

		if v19.team == team and v19.from <= now and now < v19.till then
			v19.till = math.max(v19.till, now + v18 + v20)
		else
			v19.team = team
			v19.from = now + v20
			v19.till = now + v18 + v20
		end
	end
end

local function closeness()
	local v18 = v and v.getPosition()

	if not v18 then
		return 0
	end

	local maxValue = 0

	for _, v19 in positions do
		local magnitude = Vector2.new(v19.X - v18.X, v19.Z - v18.Z).Magnitude
		maxValue = math.max(maxValue, (config2.TensionFar - magnitude) / (config2.TensionFar - config2.TensionNear))
	end

	return (math.clamp(maxValue, 0, 1))
end

local function smooth(value: number) -- 3 equivalent calls inferred from this helper
	local v18 = math.clamp(value, 0, 1)
	return v18 * v18 * (3 - v18 * 2)
end

local function slider() -- 1 equivalent call inferred from this helper
	local masterVolume = v12 and v12.MasterVolume

	if type(masterVolume) == "number" then
		return (math.clamp(masterVolume, 0, 1))
	end

	return 1
end

local function wire(sourceInstance, targetInstance, clone) -- 2 equivalent calls inferred from this helper
	local wire2 = Instance.new("Wire")
	wire2.SourceInstance = sourceInstance
	wire2.TargetInstance = targetInstance
	wire2.Parent = clone or targetInstance
end

local function makeCheer(stands, clone)
	local cheer = config2.Cheer
	local standFansCheer = Instance.new("Folder")
	standFansCheer.Name = "StandFansCheer"
	standFansCheer.Archivable = false

	for _, clip in cheer.Clips do
		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Name = tostring(clip.Id)
		audioPlayer.Asset = "rbxassetid://" .. clip.Id
		audioPlayer.Parent = standFansCheer
		v13[clip.Id] = audioPlayer
	end

	for _, name in { "Blue", "Red" } do
		local audioFader = Instance.new("AudioFader")
		audioFader.Name = name
		audioFader.Volume = 0
		audioFader.Parent = standFansCheer
		v14[name] = audioFader

		for _, part in stands:GetChildren() do
			if not (part:IsA("BasePart") and string.find(part.Name, name, 1, true)) then
				continue
			end

			local part2 = Instance.new("Part")
			part2.Name = "Cheer_" .. part.Name
			part2.Anchored = true
			part2.CanCollide = false
			part2.CanQuery = false
			part2.CanTouch = false
			part2.CastShadow = false
			part2.Transparency = 1
			part2.Size = Vector3.new(0.2, 0.2, 0.2)
			part2.CFrame = CFrame.new(part.Position + Vector3.new(0, 1, 0) * cheer.Up)
			local audioEmitter = Instance.new("AudioEmitter")
			audioEmitter:SetDistanceAttenuation(cheer.Falloff)
			audioEmitter.Parent = part2
			wire(audioFader, audioEmitter) -- inferred equivalent call
			part2.Parent = clone
		end
	end

	standFansCheer.Parent = game:GetService("SoundService")
	parent = standFansCheer
end

function StandFans.cheer(p: string, match: boolean?)
	local cheer = config2.Cheer

	if not parent or #cheer.Clips == 0 then
		return
	end

	local now = os.clock()

	for _, v18 in v15 do
		v18.stopAt = v18.stopAt or now
	end

	local count = #cheer.Clips
	local v18 = math.random(1, count)

	if count > 1 and v18 == v16 then
		v18 = v18 % count + 1
	end

	v16 = v18
	local clip = cheer.Clips[v18]
	local v19 = v13[clip.Id]

	if not v19 then
		return
	end

	for k, v20 in v14 do
		v20.Volume = k == p and 1 or cheer.AwayShare
	end

	local clone = v19:Clone()
	clone.Looping = false
	clone.Volume = 0
	clone.PlaybackSpeed = 1 + (math.random() * 2 - 1) * cheer.PitchJitter
	clone.PlaybackRegion = NumberRange.new(clip.Start, clip.Start + clip.Length)
	clone.TimePosition = clip.Start
	clone.Parent = parent

	for _, v20 in v14 do
		wire(clone, v20, clone) -- inferred equivalent call
	end

	clone:Play()
	table.insert(v15, {
		player = clone,
		started = now,
		length = clip.Length / clone.PlaybackSpeed,
		gain = cheer.Volume * (clip.Level or 1),
		match = match
	})
end

local function stepCheers()
	local now = os.clock()
	local cheer = config2.Cheer

	for i = #v15, 1, -1 do
		local v18 = v15[i]
		local v19 = now - v18.started
		local v20 = smooth(v19 / cheer.FadeIn) -- inferred equivalent call
		local v21 = math.min(cheer.FadeOut, v18.length * 0.8)

		if v18.length - v21 < v19 then
			v20 *= smooth((v18.length - v19) / v21) -- inferred equivalent call
		end

		local v22 = v18.length + 0.1 <= v19

		if v18.stopAt then
			local v23 = (now - v18.stopAt) / 0.4
			v20 *= smooth(1 - v23) -- inferred equivalent call
			v22 = v22 or v23 >= 1
		end

		if v22 or v18.player.Parent == nil then
			v18.player:Destroy()
			table.remove(v15, i)
		else
			local player = v18.player
			local v23 = v18.gain * v20
			player.Volume = math.min(v23 * slider(), 3) -- inferred equivalent call
		end
	end
end

local function step(p: number)
	if #v15 > 0 then
		if cheerQuiet() then -- inferred equivalent call
			local now = os.clock()

			for _, v18 in v15 do
				if not v18.match or v18.stopAt then
					continue
				end

				v18.stopAt = now
			end
		end

		stepCheers()
	end

	local now = os.clock()
	total2 += math.clamp(closeness() - total2, -config2.TensionFall * p, config2.TensionRise * p)
	total += p * (config2.IdleRate + (config2.IdleRateTense - config2.IdleRate) * total2)

	if module and module.on() then
		return
	end

	local v18 = #v4

	for _, v19 in v2 do
		local v20, v21

		if v19.team and v19.from <= now and now < v19.till then
			v20 = v19.team == "Red" and 2 or 3
			v21 = math.floor((now - v19.from) * config2.GoalRate) % #v5[v19.team] + 1
		else
			v21 = (math.floor(total) + v19.shift) % v18 + 1
			v20 = 1
		end

		local shown = v20 * 100 + v21

		if shown == v19.shown then
			continue
		end

		v19.shown = shown
		local v22 = v20 == 2 and "Red" or v20 == 3 and "Blue" or nil

		if v10 then
			local part = v19.part
			local textureID

			if v22 then
				textureID = v9[v22][v21]
			else
				textureID = v8[v21]
			end

			part.TextureID = textureID
		else
			local part = v19.part
			local textureID

			if v22 then
				textureID = v5[v22][v21]
			else
				textureID = v4[v21]
			end

			part.TextureID = textureID
		end

		for _, kit in v19.kits do
			local textureId

			if v22 then
				textureId = v7[v22][v21]
			else
				textureId = v6[v21]
			end

			if textureId then
				kit.mesh.TextureId = textureId
			end
		end
	end
end

local function sheetIds(standFans, p: string, p2: number, value: string?)
	local result = {}

	for i = 0, p2 - 1 do
		local attribute = standFans:GetAttribute((value or "Image_") .. p .. "_" .. i)

		if type(attribute) == "number" then
			table.insert(result, "rbxassetid://" .. attribute)
		end
	end

	return result
end

local function isPro(): boolean
	local proMode = Game:FindFirstChild("ProMode")

	if not (proMode and proMode:IsA("ModuleScript")) then
		return false
	end

	local success, result = pcall(require, proMode)

	if success and type(result) == "table" and type(result.isPro) == "function" then
		return result.isPro() == true
	end

	return false
end

local function isClubMatch(): boolean -- 1 equivalent call inferred from this helper
	return workspace:GetAttribute("ClubMatch") == true
end

local function clubColour(p: string) -- 1 equivalent call inferred from this helper
	local attribute = workspace:GetAttribute("Club" .. p .. "Color")
	return if typeof(attribute) == "Color3" then attribute else nil
end

local function distance(attribute: Color3, color: Color3) -- 2 equivalent calls inferred from this helper
	return Vector3.new(attribute.R - color.R, attribute.G - color.G, attribute.B - color.B).Magnitude
end

local function palette(instance, color: Color3)
	local v18 = nil
	local v19 = 1e999

	for i = 1, 64 do
		local attribute = instance:GetAttribute("Palette_" .. i)
		local attribute2 = instance:GetAttribute("PaletteColor_" .. i)

		if type(attribute) ~= "number" then
			break
		end

		if not (typeof(attribute2) == "Color3" and distance(attribute2, color) < v19) then -- inferred equivalent call
			continue
		end

		v18 = "rbxassetid://" .. attribute
		v19 = distance(attribute2, color) -- inferred equivalent call
	end

	return v18
end

local v18 = {}
local textureIDsByPart = {}
local function paintStands(instance, p: string, p2: string) -- 1 equivalent call inferred from this helper
	if v18[p] == p2 then
		return
	end

	v18[p] = p2
	task.spawn(function()
		local decal = Instance.new("Decal")
		decal.Texture = p2
		table.insert(v11, decal)
		pcall(function()
			ContentProvider:PreloadAsync({ decal })
		end)

		if v18[p] ~= p2 then
			return
		end

		for _, part in instance:GetChildren() do
			if not (part:IsA("MeshPart") and string.find(part.Name, p, 1, true)) then
				continue
			end

			if textureIDsByPart[part] == nil then
				textureIDsByPart[part] = part.TextureID
			end

			part.TextureID = p2
		end
	end)
end

local function paintClubs(standFans, stands)
	local kitGrey = standFans:GetAttribute("KitGrey")
	local v19 = (type(kitGrey) ~= "number" or not (kitGrey > 0)) and 0.85 or kitGrey
	local vector3s = {}

	for _, v20 in { "Blue", "Red" } do
		local attribute = clubColour(v20) -- inferred equivalent call

		if attribute then
			local v21 = palette(standFans, attribute)

			if v21 then
				paintStands(stands, v20, v21) -- inferred equivalent call
			end

			vector3s[v20] = Vector3.new(
				math.min(attribute.R / v19, 1),
				math.min(attribute.G / v19, 1),
				(math.min(attribute.B / v19, 1))
			)
		elseif v18[v20] ~= nil then
			v18[v20] = nil

			for k, textureID in textureIDsByPart do
				if string.find(k.Name, v20, 1, true) then
					k.TextureID = textureID
				end
			end
		end
	end

	local v20 = false

	for _, v21 in v2 do
		v20 = v20 or #v21.kits > 0
	end

	if v20 then
		if vector3s.Blue == nil then
			v20 = false
		else
			v20 = vector3s.Red ~= nil
		end
	end

	for _, v21 in v2 do
		for _, kit in v21.kits do
			if v20 then
				kit.mesh.VertexColor = vector3s[kit.team]
			end

			kit.part.Transparency = v20 and 0.02 or 1
		end
	end

	if v20 ~= v10 then
		v10 = v20

		for _, v21 in v2 do
			v21.shown = -1
		end
	end
end

local function addKits(kits, stands, clone)
	for _, part in kits:GetChildren() do
		local v19 = v3[tostring(part:GetAttribute("Section"))]
		local specialMesh = part:FindFirstChildOfClass("SpecialMesh")
		local part2 = stands:FindFirstChild((tostring(part:GetAttribute("Stand"))))
		local offset = part:GetAttribute("Offset")
		local team = part:GetAttribute("Team")

		if
			v19
			and part:IsA("Part")
			and specialMesh
			and part2
			and part2:IsA("BasePart")
			and typeof(offset) == "CFrame"
			and (team == "Red" or team == "Blue")
		then
			part.CFrame = part2.CFrame * offset
			part.Transparency = 1
			specialMesh.TextureId = v6[1]
			part.Parent = clone
			table.insert(v19.kits, { part = part, mesh = specialMesh, team = team })
		else
			part:Destroy()
		end
	end

	kits:Destroy()

	for _, v19 in v2 do
		v19.shown = -1
	end
end

function StandFans.OnStart()
	task.spawn(function()
		if isPro() then
			return
		end

		local standFans = ReplicatedStorage:WaitForChild("StandFans", 60)

		if not (standFans and standFans:IsA("Model")) then
			warn("[StandFans] no ReplicatedStorage.StandFans: the stands stay empty")
			return
		end

		local stadiumBackground = workspace:WaitForChild("StadiumBackground", 60)
		local stands = stadiumBackground and stadiumBackground:WaitForChild("Stands", 60)

		if not stands then
			warn("[StandFans] no Workspace.StadiumBackground.Stands: the crowd stays away")
			return
		end

		local ballView = script.Parent:FindFirstChild("BallView")

		if ballView and ballView:IsA("ModuleScript") then
			local module2 = require(ballView)
			v = module2
		end

		local soundController = script.Parent:FindFirstChild("SoundController")
		local config = soundController and soundController:FindFirstChild("Config")

		if config and config:IsA("ModuleScript") then
			local success, result = pcall(require, config)

			if success then
				v12 = result
			end
		end

		local lobby = script.Parent:FindFirstChild("Lobby")

		if lobby and lobby:IsA("ModuleScript") then
			local success, result = pcall(require, lobby)

			if success and type(result) == "table" and type(result.isIn) == "function" then
				v17 = result.isIn
			end
		end

		local field_Roblox = workspace:FindFirstChild("Field_Roblox")

		for _, childName in { "Goal_West_Frame", "Goal_East_Frame" } do
			local part = field_Roblox and field_Roblox:FindFirstChild(childName)

			if part and part:IsA("BasePart") then
				table.insert(positions, part.Position)
			end
		end

		v4 = sheetIds(standFans, "idle", standFans:GetAttribute("IdleFrames") or 8)
		v5.Red = sheetIds(standFans, "red", standFans:GetAttribute("GoalFrames") or 6)
		v5.Blue = sheetIds(standFans, "blue", standFans:GetAttribute("GoalFrames") or 6)

		if #v4 == 0 or #v5.Red == 0 or #v5.Blue == 0 then
			warn("[StandFans] ReplicatedStorage.StandFans has no sheets")
			return
		end

		local v19 = isClubMatch() -- inferred equivalent call

		if not v19 then
			if workspace:GetAttribute("SideColors") == nil then
				v19 = false
			else
				v19 = workspace:GetAttribute("ClubSides") == true
			end
		end

		if v19 then
			v6 = sheetIds(standFans, "idle", #v4, "KitImage_")
			v7.Red = sheetIds(standFans, "red", #v5.Red, "KitImage_")
			v7.Blue = sheetIds(standFans, "blue", #v5.Blue, "KitImage_")
			v8 = sheetIds(standFans, "idle", #v4, "HoleImage_")
			v9.Red = sheetIds(standFans, "red", #v5.Red, "HoleImage_")
			v9.Blue = sheetIds(standFans, "blue", #v5.Blue, "HoleImage_")
		end

		local v20

		if v19 then
			if #v6 == #v4 and #v7.Red == #v5.Red and #v7.Blue == #v5.Blue and #v8 == #v4 and #v9.Red == #v5.Red then
				v20 = #v9.Blue == #v5.Blue
			else
				v20 = false
			end
		else
			v20 = v19
		end

		local v21

		if v20 then
			v21 = { v8, v9.Red, v9.Blue, v6, v7.Red, v7.Blue }
		else
			v21 = { v4, v5.Red, v5.Blue }
		end

		for _, v22 in v21 do
			for _, texture in v22 do
				local decal = Instance.new("Decal")
				decal.Texture = texture
				table.insert(v11, decal)
			end
		end

		pcall(function()
			ContentProvider:PreloadAsync(v11)
		end)

		if v20 then
			for _, v22 in { v8, v9.Red, v9.Blue, v6, v7.Red, v7.Blue } do
				for _, v23 in v22 do
					if ContentProvider:GetAssetFetchStatus(v23) ~= Enum.AssetFetchStatus.Success then
						v20 = false
					end
				end
			end

			if not v20 then
				local v22 = {}

				for _, v23 in { v4, v5.Red, v5.Blue } do
					for _, texture in v23 do
						local decal = Instance.new("Decal")
						decal.Texture = texture
						table.insert(v11, decal)
						table.insert(v22, decal)
					end
				end

				pcall(function()
					ContentProvider:PreloadAsync(v22)
				end)
			end
		end

		local clone = standFans:Clone()
		clone.Archivable = false
		local kits = clone:FindFirstChild("Kits")

		if kits then
			kits.Parent = nil
		end

		for i, part in clone:GetChildren() do
			if not part:IsA("MeshPart") then
				continue
			end

			local part2 = stands:FindFirstChild((tostring(part:GetAttribute("Stand"))))
			local offset = part:GetAttribute("Offset")

			if part2 and part2:IsA("BasePart") and typeof(offset) == "CFrame" then
				part.CFrame = part2.CFrame * offset
				local shift = i * 3 % #v4
				part.TextureID = v4[shift + 1]
				local v22 = {
					part = part,
					shift = shift,
					shown = 100 + shift + 1,
					team = nil,
					from = 0,
					till = 0,
					kits = {}
				}

				table.insert(v2, v22)
				v3[part.Name] = v22
			else
				part:Destroy()
			end
		end

		if #v2 == 0 then
			clone:Destroy()
			return
		end

		if kits and v20 then
			addKits(kits, stands, clone)
		elseif kits then
			kits:Destroy()
		end

		makeCheer(stands, clone)
		clone.Parent = workspace
		RunService.Heartbeat:Connect(step)

		if v19 then
			paintClubs(standFans, stands)

			for _, v22 in { "ClubBlueColor", "ClubRedColor" } do
				workspace:GetAttributeChangedSignal(v22):Connect(function()
					paintClubs(standFans, stands)
				end)
			end
		end

		task.spawn(function()
			local goalPopup = ReplicatedStorage:WaitForChild("GoalPopup", 60)

			if goalPopup and goalPopup:IsA("RemoteEvent") then
				goalPopup.OnClientEvent:Connect(function(p)
					local team

					if type(p) == "table" then
						team = p.team
					end

					if team == "Red" or team == "Blue" then
						StandFans.rise(team, config2.GoalTime)

						if not v17() and Players.LocalPlayer:GetAttribute("InTutorial") ~= true then
							StandFans.cheer(team, true)
						end
					end
				end)
			else
				warn("[StandFans] no GoalPopup remote: the fans won't stand for goals")
			end
		end)

		if RunService:IsStudio() then
			workspace:GetAttributeChangedSignal("StandFansTest"):Connect(function()
				local standFansTest = workspace:GetAttribute("StandFansTest")

				if standFansTest == "Red" or standFansTest == "Blue" then
					StandFans.rise(standFansTest, config2.GoalTime)
					StandFans.cheer(standFansTest)
				end
			end)
		end
	end)
end

return StandFans