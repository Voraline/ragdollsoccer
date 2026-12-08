local AssetService = game:GetService("AssetService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")

local Button = require((script.Parent:WaitForChild("UI"):WaitForChild("Button")))

local LowPerf = script.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local LocalPlayer = Players.LocalPlayer

local v = {
	{ id = 74823615000458, title = "Vengo Solterita", artist = "Marga Vera" },
	{ id = 94644963963235, title = "Come On", artist = "MiNa" },
	{ id = 134375327616003, title = "Life style", artist = "Joesph Anna" },
	{ id = 112907118084033, title = "Authority Ashes", artist = "Riot Cult" },
	{ id = 122957920559103, title = "behind my back", artist = "Oscardakort" },
	{ id = 122125319351469, title = "SANS FREIN", artist = "DR. WOUZÉ" },
	{ id = 110666415437509, title = "Locura", artist = "Almightylight" },
	{ id = 87994676896182, title = "Sweet Fire in the Morning 005", artist = "ElectronicAD" },
	{ id = 112338695359513, title = "Тільки ти", artist = "Olha Rusakova" },
	{
		id = 127647930646291,
		title = "Albanian Electronic Heritage",
		artist = "Deep House Sanctuary"
	},
	{ id = 106683131320210, title = "Electronic House Basslines", artist = "Deep House Sanctuary" },
	{ id = 87813339237315, title = "Deep House Task Rhythm", artist = "Deep House Sanctuary" },
	{
		id = 87611697818919,
		title = "DAI DAI EL MUNDIAL",
		artist = "Almightylight",
		keepTitle = true
	},
	{ id = 102909337843245, title = "Pink Blush", artist = "Joesph Anna" },
	{ id = 78582509308397, title = "I Don't Want To Talk About It", artist = "Joesph Anna" },
	{ id = 84101845752150, title = "gozalo bailalo (tech house)", artist = "Technostreet" },
	{ id = 113932438273424, title = "Bayangan Gelap", artist = "Neokoplo" },
	{ id = 94896917499507, title = "Mercury Rising (UK Garage 2 Step Mix)", artist = "Dj Stoney-p" },
	{ id = 106799309124700, title = "Sweet Vibes", artist = "Velmi" },
	{ id = 135868125085739, title = "New Dawn", artist = "Velmi" },
	{ id = 117909288359212, title = "Love Is the Power", artist = "Velmi" },
	{ id = 121536751390098, title = "Boom So", artist = "Velmi" },
	{ id = 106236443191689, title = "Circle", artist = "Velmi" },
	{ id = 120832589427248, title = "I Drove from Kansas", artist = "Velmi" }
}

local v2 = {
	"Locker",
	"Shop",
	"Settings",
	"TeamSelect",
	"EmoteWheel",
	"PlayMenu",
	"Clubs",
	"Ranked",
	"MatchSummary",
	"MatchPack"
}

local LobbyMusic = {}

local audioPlayer = nil
local audioFader = nil
local audioAnalyzer = nil
local v3 = {}
local v4 = 0
local v5 = {}
local v6 = 0
local v7 = false
local paused = false
local v8 = 0
local v9 = 0
local v10 = 0
local v11 = 2
local v12 = 1

local v13 = "lobby"
local v14 = { lobby = 1, match = 0.6, tutorial = 0.6 }
local function fn() end

local v15 = nil
local function offPitch(character): boolean
	if character:GetAttribute("Team") == nil then
		return true
	end

	if v15 == nil then
		local lobby = script.Parent:FindFirstChild("Lobby")
		local success, result = pcall(require, lobby)

		if not success or type(result) ~= "table" then
			result = false
		end

		v15 = result
	end

	local benched

	if v15 then
		benched = v15.benched
	end

	return benched ~= nil and benched() == true
end

local function where() -- 2 equivalent calls inferred from this helper
	if LocalPlayer:GetAttribute("InTutorial") == true or LocalPlayer:GetAttribute("InBotMatch") == true then
		return "tutorial"
	end

	local character = LocalPlayer.Character

	if character == nil then
		return if v13 == "tutorial" then "lobby" else v13
	else
		return if offPitch(character) then "lobby" else "match"
	end
end

local function clean(value: string)
	local v16 = value:gsub("%b()", ""):gsub("%b[]", ""):gsub("%b{}", ""):gsub("%b<>", ""):gsub("%s+", " "):gsub(
		"^[%s%-|/:,]+",
		""
	):gsub(
		"[%s%-|/:,]+$",
		""
	)
	return if v16 == "" then value else v16
end

local function draw()
	if #v5 == 0 then
		for i = 1, #v do
			table.insert(v5, i)
		end
	end

	local v16 = v3[v4]
	local v17 = math.random(#v5)

	if v5[v17] == v16 and #v5 > 1 then
		v17 = v17 % #v5 + 1
	end

	return (table.remove(v5, v17))
end

local function resume() -- 4 equivalent calls inferred from this helper
	if v14[v13] > 0 and not (paused or audioPlayer.IsPlaying) then
		audioPlayer:Play()
	end
end

local function start(p: number, value: number?)
	local v16 = v[p]
	audioPlayer:Stop()
	audioPlayer.Asset = `rbxassetid://{v16.id}`
	audioPlayer.TimePosition = value or 0
	resume() -- inferred equivalent call
	fn()
	local asset = audioPlayer.Asset
	task.delay(30, function()
		if audioPlayer.Asset ~= asset then
			return
		end

		if audioPlayer.IsReady then
			v6 = 0
			return
		end

		v6 = v6 == 0 and 30 or math.min(v6 * 2, 300)

		if not v7 then
			v7 = true
			warn(`[LobbyMusic] {v16.title} didn't load; trying another song in {v6} s`)
		end

		task.delay(v6, function()
			if audioPlayer.Asset == asset and not audioPlayer.IsReady then
				LobbyMusic.skip()
			end
		end)
	end)
end

function LobbyMusic.skip()
	paused = false

	if v4 < #v3 then
		v4 += 1
	else
		table.insert(v3, draw())
		v4 = #v3
	end

	start(v3[v4])
end

function LobbyMusic.rewind()
	paused = false

	if audioPlayer.TimePosition > 3 or v4 <= 1 then
		audioPlayer.TimePosition = 0
		resume() -- inferred equivalent call
		fn()
	else
		v4 -= 1
		start(v3[v4])
	end
end

function LobbyMusic.toggle()
	paused = not paused

	if paused then
		audioPlayer:Stop()
	else
		resume() -- inferred equivalent call
	end

	fn()
end

function LobbyMusic.current()
	local v16 = v3[v4]

	if v16 then
		return v[v16]
	end

	return nil
end

local function carry()
	if v3[v4] == nil then
		return
	end

	local v16 = math.max(1, v4 - 20)
	local ids = {}
	local ids2 = {}

	for i = v16, math.min(#v3, v4 + 20) do
		table.insert(ids, (tostring(v[v3[i]].id)))
	end

	for _, v17 in v5 do
		table.insert(ids2, (tostring(v[v17].id)))
	end

	pcall(TeleportService.SetTeleportSetting, TeleportService, "LobbyMusic", {
		history = ids,
		at = v4 - v16 + 1,
		bag = ids2,
		time = audioPlayer.TimePosition,
		paused = paused,
		saved = os.time()
	})
end

local function restore()
	local success, teleportSetting = pcall(TeleportService.GetTeleportSetting, TeleportService, "LobbyMusic")

	if not success or type(teleportSetting) ~= "table" then
		return nil
	end

	local saved = tonumber(teleportSetting.saved)
	local history = teleportSetting.history
	local at = tonumber(teleportSetting.at)

	if saved == nil or math.abs(os.time() - saved) > 300 or type(history) ~= "table" or at == nil then
		return nil
	end

	local v16 = {}

	for k, v17 in v do
		v16[tostring(v17.id)] = k
	end

	local v17 = {}
	local v18 = 0

	for k, v19 in history do
		local v20 = v16[tostring(v19)]

		if not v20 then
			continue
		end

		table.insert(v17, v20)

		if k == at then
			v18 = #v17
		end
	end

	if v18 == 0 then
		return nil
	end

	v3 = v17
	v4 = v18
	v5 = {}

	if type(teleportSetting.bag) == "table" then
		for _, v19 in teleportSetting.bag do
			local v20 = v16[tostring(v19)]

			if v20 then
				table.insert(v5, v20)
			end
		end
	end

	paused = teleportSetting.paused == true
	return (math.max(0, tonumber(teleportSetting.time) or 0))
end

local function wire(sourceInstance, p) -- 3 equivalent calls inferred from this helper
	local wire2 = Instance.new("Wire")
	wire2.SourceInstance = sourceInstance
	wire2.TargetInstance = p
	wire2.Parent = p
end

local function bars(visualizer)
	local result = {}

	for _, guiObject in visualizer:GetChildren() do
		if guiObject:IsA("GuiObject") then
			table.insert(result, {
				frame = guiObject,
				first = 0,
				last = 0,
				tilt = 0,
				shown = 0
			})
		end
	end

	table.sort(result, function(a, b): boolean
		return a.frame.Position.X.Scale < b.frame.Position.X.Scale
	end)

	return result
end

local function spread(list, max: number)
	for k, item in list do
		local v16 = 2 ^ ((k - 1) * 7.058893689053568 / #list) * 90
		local v17 = 2 ^ (k * 7.058893689053568 / #list) * 90
		item.first = math.clamp(math.floor(v16 / 24000 * max) + 1, 1, max)
		item.last = math.clamp(math.floor(v17 / 24000 * max) + 1, item.first, max)
		item.tilt = (k - 0.5) * 17.64723422263392 / #list
	end
end

function LobbyMusic.OnStart()
	local lobbyMusic = Instance.new("Folder")
	lobbyMusic.Name = "LobbyMusic"
	audioPlayer = Instance.new("AudioPlayer")
	audioPlayer.Volume = 0
	audioPlayer.Looping = false
	audioPlayer.Parent = lobbyMusic
	audioFader = Instance.new("AudioFader")
	audioFader.Parent = lobbyMusic
	audioAnalyzer = Instance.new("AudioAnalyzer")
	audioAnalyzer.SpectrumEnabled = true
	audioAnalyzer.Parent = lobbyMusic
	local audioDeviceOutput = Instance.new("AudioDeviceOutput")
	audioDeviceOutput.Parent = lobbyMusic
	wire(audioPlayer, audioFader) -- inferred equivalent call
	wire(audioFader, audioDeviceOutput) -- inferred equivalent call
	wire(audioPlayer, audioAnalyzer) -- inferred equivalent call
	lobbyMusic.Parent = SoundService
	audioPlayer.Ended:Connect(LobbyMusic.skip)

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI")
	local music = gameUI:WaitForChild("Music")
	local player = music:WaitForChild("Player")
	local fill = player:WaitForChild("Fill")
	local title = fill:WaitForChild("Title")
	local artist = fill:WaitForChild("Artist")
	local controls = fill:WaitForChild("Controls")
	local pause = controls:WaitForChild("Pause")
	local icon = pause:FindFirstChild("Icon", true)
	local visualizer = fill:FindFirstChild("Visualizer")
	local v16 = not visualizer and {} or bars(visualizer)
	local v17 = 0

	local v18 = false
	local visible = true
	local function followLow() -- 1 equivalent call inferred from this helper
		local v19

		if module == nil then
			v19 = false
		else
			v19 = module.on()
		end

		if v19 == v18 then
			return
		end

		v18 = v19
		audioAnalyzer.SpectrumEnabled = not v19

		if visualizer and visualizer:IsA("GuiObject") then
			if v19 then
				visible = visualizer.Visible
				visualizer.Visible = false
			else
				visualizer.Visible = visible
			end
		end
	end

	if module then
		module.changed:Connect(followLow)
	end

	followLow() -- inferred equivalent call
	local v19 = { lobby = true, match = false, tutorial = false }
	local v20 = false

	local scale = music.Position.X.Scale
	local scale2 = music.Position.Y.Scale
	local anchorPoint = music.AnchorPoint
	local v21 = scale
	local coins = gameUI:FindFirstChild("Coins")

	local flag = true
	local v22 = scale
	local function dirtySpot() -- 1 equivalent call inferred from this helper
		flag = true
	end
	local function watchSpot(instance) -- 4 equivalent calls inferred from this helper
		if instance then
			instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(dirtySpot)
			instance:GetPropertyChangedSignal("AbsolutePosition"):Connect(dirtySpot)
		end
	end

	watchSpot(gameUI) -- inferred equivalent call
	watchSpot(music) -- inferred equivalent call
	watchSpot(coins) -- inferred equivalent call
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(dirtySpot)
	local guiObjects = {}

	for _, childName in v2 do
		task.spawn(function()
			local guiObject = gameUI:WaitForChild(childName, 30)

			if guiObject and guiObject:IsA("GuiObject") then
				table.insert(guiObjects, guiObject)
				watchSpot(guiObject) -- inferred equivalent call
				guiObject:GetPropertyChangedSignal("Visible"):Connect(dirtySpot)
				dirtySpot() -- inferred equivalent call
			end
		end)
	end

	local function spot()
		local absoluteSize = gameUI.AbsoluteSize
		local absolutePosition = gameUI.AbsolutePosition

		if absoluteSize.X <= 0 then
			return scale
		end

		local x = music.AbsoluteSize.X
		local y = music.AbsoluteSize.Y
		local v23 = absolutePosition.Y + scale2 * absoluteSize.Y
		local v24 = absolutePosition.X + scale * absoluteSize.X
		local v25 = false

		for _ = 1, 2 do
			for _, v26 in guiObjects do
				local absolutePosition2 = v26.AbsolutePosition
				local absoluteSize2 = v26.AbsoluteSize

				if not (v26.Visible and absolutePosition2.X < v24) then
					continue
				end

				local v27 = absolutePosition2.X + absoluteSize2.X

				if not (v24 - x < v27 and absolutePosition2.Y < v23) then
					continue
				end

				local v28 = absolutePosition2.Y + absoluteSize2.Y

				if not (v23 - y < v28) then
					continue
				end

				v24 = absolutePosition2.X - 0.0145833334 * absoluteSize.X
				v25 = true
			end
		end

		if not v25 then
			return (v24 - absolutePosition.X) / absoluteSize.X
		end

		local v26 = absolutePosition.X + 0.0145833334 * absoluteSize.X

		if coins then
			v26 = coins.AbsolutePosition.X + coins.AbsoluteSize.X + 0.0145833334 * absoluteSize.X
		end

		if v24 - x < v26 then
			return nil
		end

		return (v24 - absolutePosition.X) / absoluteSize.X
	end

	local v23 = nil
	local v24 = false
	local function show()
		local v25 = v13 == "lobby"
		local quietLobby = LocalPlayer:GetAttribute("QuietLobby") == true
		local visible2 = not quietLobby

		if visible2 then
			if v25 then
				visible2 = v19.lobby and not v20
			else
				visible2 = v19[v13]
			end
		end

		player.Visible = visible2

		if v23 then
			v24 = true
			v23:setEnabled(v13 ~= "tutorial" and not quietLobby)

			if v19[v13] and not v23.isSelected then
				v23:select()
			elseif not v19[v13] and v23.isSelected then
				v23:deselect()
			end

			v24 = false
		end
	end
	local function setShown(flag2: boolean) -- 3 equivalent calls inferred from this helper
		if v13 ~= "tutorial" then
			v19[v13] = flag2
			show()
		end
	end
	local topbarPlus = script.Parent.Parent and script.Parent.Parent:FindFirstChild("TopbarPlus")

	if topbarPlus and topbarPlus:IsA("ModuleScript") then
		local success, result = pcall(require, topbarPlus)

		if success then
			v23 = result.new()
			v23:setName("Music")
			v23:setLabel("Music")
			v23:setOrder(4)

			v23:autoDeselect(false)
			v23.selected:Connect(function()
				if not v24 then
					setShown(true) -- inferred equivalent call
				end
			end)
			v23.deselected:Connect(function()
				if not v24 then
					setShown(false) -- inferred equivalent call
				end
			end)
		end
	end

	local function placeFrame(dt: number)
		if v13 == "match" then
			if not flag and music.AnchorPoint == Vector2.zero then
				return
			end

			flag = false
			local absoluteSize = gameUI.AbsoluteSize
			local absolutePosition = gameUI.AbsolutePosition

			if absoluteSize.Y > 0 then
				local v25 = (GuiService.TopbarInset.Max.Y - GuiService:GetGuiInset().Y + 0.0145833334 * absoluteSize.X - absolutePosition.Y) / absoluteSize.Y
				local position = music.Position

				if
					music.AnchorPoint ~= Vector2.zero
					or math.abs(position.X.Scale - 0.0145833334) > 0.0001
					or math.abs(position.Y.Scale - v25) > 0.0001
				then
					music.AnchorPoint = Vector2.zero
					music.Position = UDim2.fromScale(0.0145833334, v25)
				end
			end
		else
			if music.AnchorPoint ~= anchorPoint then
				music.AnchorPoint = anchorPoint
				v21 = scale
				music.Position = UDim2.fromScale(v21, scale2)
				flag = true
			end

			if flag then
				flag = false
				v22 = spot()
			end

			local v25 = v22

			if (v25 == nil) ~= v20 then
				v20 = v25 == nil
				show()
			end

			if v25 and math.abs(v25 - v21) > 0.0001 then
				v21 += (v25 - v21) * math.min(1, dt * 14)
				music.Position = UDim2.fromScale(v21, scale2)
			end
		end
	end
	fn = function()
		local current = LobbyMusic.current()
		title.Text = not current and "" or clean(current.title)
		artist.Text = not current and "" or clean(current.artist)

		if icon then
			local attribute = pause:GetAttribute(paused and "PlayIcon" or "PauseIcon")

			if type(attribute) == "string" then
				icon.Image = attribute
			end
		end
	end

	Button.bind(controls:WaitForChild("Rewind"), { onActivated = LobbyMusic.rewind })
	Button.bind(pause, { onActivated = LobbyMusic.toggle })
	Button.bind(controls:WaitForChild("Skip"), { onActivated = LobbyMusic.skip })
	Button.bind(fill:WaitForChild("CloseButton"), {
		onActivated = function()
			setShown(false) -- inferred equivalent call
		end
	})
	v13 = where() -- inferred equivalent call
	show()
	LocalPlayer:GetAttributeChangedSignal("QuietLobby"):Connect(show)
	local v25 = restore()

	if v25 == nil then
		table.insert(v3, draw())
		v4 = 1
	end

	start(v3[v4], v25)
	LocalPlayer.OnTeleport:Connect(function()
		carry()
	end)

	task.spawn(function()
		local ids = {}

		for _, v26 in v do
			table.insert(ids, v26.id)
		end

		local success, audioMetadataAsync = pcall(AssetService.GetAudioMetadataAsync, AssetService, ids)

		if not success or type(audioMetadataAsync) ~= "table" then
			return
		end

		for _, v26 in audioMetadataAsync do
			for _, v27 in v do
				if v27.id ~= tonumber(v26.AssetId) then
					continue
				end

				if not v27.keepTitle and type(v26.Title) == "string" and v26.Title ~= "" then
					v27.title = v26.Title
				end

				if type(v26.Artist) == "string" and v26.Artist ~= "" then
					v27.artist = v26.Artist
				end
			end
		end

		fn()
	end)

	local total = 0
	local total2 = 0
	RunService.Heartbeat:Connect(function(dt)
		local v26 = where() -- inferred equivalent call

		if v26 ~= v13 then
			v13 = v26
			show()
			resume() -- inferred equivalent call
		end

		local v27 = v14[v13]

		if v27 ~= v10 then
			v9 = v8
			v10 = v27
			v12 = 0
			v11 = v8 < v27 and 2 or 1
		end

		if v12 < 1 then
			v12 = math.min(1, v12 + dt / v11)
			local value = TweenService:GetValue(v12, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			v8 = v9 + (v10 - v9) * value

			if v12 == 1 and v10 == 0 then
				audioPlayer:Stop()
			end
		end

		local volume = v8 * 0.06

		if math.abs(audioPlayer.Volume - volume) > 0.00001 then
			audioPlayer.Volume = volume
		end

		local music2 = SoundService:FindFirstChild("Music")
		local volume2 = not (music2 and music2:IsA("SoundGroup")) and 1 or music2.Volume

		if math.abs(audioFader.Volume - volume2) > 0.00001 then
			audioFader.Volume = volume2
		end

		total += dt

		if total >= 0.25 then
			total = 0
			carry()
		end

		placeFrame(dt)

		local spectrumEnabled = player.Visible

		if spectrumEnabled then
			if #v16 > 0 then
				spectrumEnabled = not v18
			else
				spectrumEnabled = false
			end
		end

		if audioAnalyzer.SpectrumEnabled ~= spectrumEnabled then
			audioAnalyzer.SpectrumEnabled = spectrumEnabled
		end

		if not spectrumEnabled then
			return
		end

		total2 += dt

		if total2 < 0.05 then
			return
		end

		local v28 = math.min(total2, 0.25)
		total2 = 0
		local v29 = not audioPlayer.IsPlaying and {} or audioAnalyzer:GetSpectrum()

		if #v29 ~= v17 and #v29 > 0 then
			v17 = #v29
			spread(v16, v17)
		end

		for _, v30 in v16 do
			local v31

			if #v29 > 0 then
				local maxValue = 0

				for i = v30.first, v30.last do
					maxValue = math.max(maxValue, v29[i])
				end

				v31 = math.clamp(
					(math.log10(maxValue + 1e-9) * 20 + v30.tilt - math.log10((math.max(v8, 0.05))) * 20 - -76) / 42,
					0,
					1
				)
			else
				v31 = 0
			end

			local v32 = v30.shown < v31 and 30 or 7
			v30.shown += (v31 - v30.shown) * math.min(1, v32 * v28)
			local v38 = 0.04 + 0.9099999999999999 * v30.shown
			local size = v30.frame.Size

			if math.abs(size.Y.Scale - v38) > 0.002 then
				v30.frame.Size = UDim2.fromScale(size.X.Scale, v38)
			end
		end
	end)
end

return LobbyMusic