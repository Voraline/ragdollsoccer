local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Placement = require((Game:WaitForChild("Placement")))
local Onboarding = require((Game:WaitForChild("Onboarding")))
local parent = script.Parent
local MannequinClient = require((parent:WaitForChild("MannequinClient")))
local GameCamera = require((parent:WaitForChild("GameCamera")))
local World = require((parent:WaitForChild("Tutorial"):WaitForChild("World")))

local function part(childName: string) -- 4 equivalent calls inferred from this helper
	local module = require((script:WaitForChild(childName)))
	return module
end

local Pitch = part("Pitch") -- inferred equivalent call
local Authority = part("Authority") -- inferred equivalent call
local Round = part("Round") -- inferred equivalent call
local Bodies = part("Bodies") -- inferred equivalent call
local START_MINUTE = Round.START_MINUTE

local GOAL_PAUSE = Round.GOAL_PAUSE
local OVERRUN_MAX = Round.OVERRUN_MAX

local LocalPlayer = Players.LocalPlayer

local BotMatch = {
	["TEAM"] = nil,
	["TEAM"] = nil,
	TEAM = "Blue",
	MATES = 2,
	RIVALS = 3,
	ATTRIBUTE = "InBotMatch",
	REMOTE = "BotMatch",
	FULL_TIME_STAY = 6,
	TEST = "BotMatchTest"
}

local color = Color3.fromHex("171512")

local v = nil
local v2 = nil

local function try(p: string, callback) -- 9 equivalent calls inferred from this helper
	local success, result = pcall(callback)

	if not success then
		warn("[BotMatch] " .. p .. ": " .. tostring(result))
	end
end

function BotMatch.tell(p: string, ...)
	local result = v2

	if not result then
		local success
		success, result = pcall(function()
			return Net:RemoteEvent(BotMatch.REMOTE)
		end)

		if success and result then
			v2 = result
		else
			return
		end
	end

	result:FireServer(p, ...)
end

function BotMatch.isRunning(): boolean
	return v ~= nil
end

function BotMatch.available(): boolean
	local tutorialWorld = ReplicatedStorage:FindFirstChild("TutorialWorld")
	return tutorialWorld ~= nil and tutorialWorld:FindFirstChild("MatchBall") ~= nil
end

local function optional(childName: string)
	local moduleScript = script:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)

	if success then
		return result
	end

	warn("[BotMatch] " .. childName .. ": " .. tostring(result))
	return nil
end

local function optionalGame(childName: string) -- 1 equivalent call inferred from this helper
	local moduleScript = parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success then result else nil
end

local function onboarding()
	return optionalGame("Onboarding") -- inferred equivalent call
end

local function botSpec()
	local success, result = pcall(function()
		local onboarding2 = parent:FindFirstChild("Onboarding")
		local result

		if onboarding2 and onboarding2:IsA("ModuleScript") then
			local success
			success, result = pcall(require, onboarding2)

			if not success then
				result = nil
			end
		end

		if result and result.botSpec then
			return (result.botSpec())
		end

		return nil
	end)
	return if success then result else nil
end

local v3 = { "PlayMenu", "TeamSelect" }

local function teamAfter(ctx)
	local onboarding2 = parent:FindFirstChild("Onboarding")
	local result

	if onboarding2 and onboarding2:IsA("ModuleScript") then
		local success
		success, result = pcall(require, onboarding2)

		if not success then
			result = nil
		end
	else
		result = nil
	end

	if not (result and result.playNow) then
		return
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local function shown(childName: string) -- 3 equivalent calls inferred from this helper
		local guiObject = gameUI and gameUI:FindFirstChild(childName)
		return guiObject ~= nil and guiObject:IsA("GuiObject") and guiObject.Visible
	end

	local function packScene()
		local packOpening = parent:FindFirstChild("PackOpening")
		local result2

		if packOpening and packOpening:IsA("ModuleScript") then
			local success
			success, result2 = pcall(require, packOpening)

			if not success then
				result2 = nil
			end
		else
			result2 = nil
		end

		local success, result3 = pcall(function()
			return result2 and result2.isOpen and result2.isOpen()
		end)

		return success and result3 == true
	end

	while true do
		if not shown("MatchSummary") and not shown("MatchPack") then -- inferred equivalent call
			local packOpening = parent:FindFirstChild("PackOpening")
			local result2

			if packOpening and packOpening:IsA("ModuleScript") then
				local success
				success, result2 = pcall(require, packOpening)

				if not success then
					result2 = nil
				end
			else
				result2 = nil
			end

			local success, result3 = pcall(function()
				return result2 and result2.isOpen and result2.isOpen()
			end)

			if not success or result3 ~= true then
				break
			end
		end

		task.wait(0.2)
	end

	local character = LocalPlayer.Character

	if v or not character or not character.Parent or character:GetAttribute("Team") ~= nil then
		return
	end

	for _, v4 in v3 do
		if shown(v4) then -- inferred equivalent call
			return
		end
	end

	ctx.fade(true)
	local v4 = nil
	local success, result2 = pcall(function()
		v4 = result.playNow()
	end)

	if not success then
		warn("[BotMatch] " .. "onto a team" .. ": " .. tostring(result2))
	end

	if v4 then
		local v5 = os.clock() + 2

		while os.clock() < v5 do
			local character2 = LocalPlayer.Character

			if character2 and MannequinClient.getAnimator(character2) then
				break
			end

			task.wait()
		end

		task.wait(0.2)
		GameCamera.cut()
	end

	ctx.fade(false)

	if v4 and result.arrived then
		local success2, result3 = pcall(function()
			result.arrived(v4)
		end)

		if not success2 then
			warn("[BotMatch] " .. "arrived" .. ": " .. tostring(result3))
		end
	end
end

local function straightOn(result) -- 2 equivalent calls inferred from this helper
	if type(result) == "table" and result.after == "Team" and type(result.straightOn) == "number" then
		return (math.clamp(result.straightOn, 1, 10))
	end

	return nil
end

local function straightOnto()
	local onboarding2 = parent:FindFirstChild("Onboarding")
	local result

	if onboarding2 and onboarding2:IsA("ModuleScript") then
		local success
		success, result = pcall(require, onboarding2)

		if not success then
			result = nil
		end
	end

	if not (result and result.playNow) then
		return nil
	end

	local v4 = result.playNow()

	if not v4 then
		return v4
	end

	local v5 = os.clock() + 2

	while os.clock() < v5 do
		local character = LocalPlayer.Character

		if character and MannequinClient.getAnimator(character) then
			break
		end

		task.wait()
	end

	task.wait(0.2)
	GameCamera.cut()

	return v4
end

function BotMatch.leave(p: string)
	local v4 = v

	if not v4 or v4.leaving then
		return
	end

	v4.leaving = true

	local v5 = optional("Screens")

	if v5 and v5.tally then
		local success, result = pcall(v5.tally)

		if success then
			v4.tally = result
		end
	end

	local v6 = "Off"

	if v5 and v5.phase then
		local success, result = pcall(v5.phase)

		if success and type(result) == "string" then
			v6 = result
		end
	end

	local v7 = { Blue = 0, Red = 0 }
	pcall(function()
		v7 = Round.getScore()
	end)
	local success, result = pcall(function()
		v4.ctx.fade(true)
	end)

	if not success then
		warn("[BotMatch] " .. "fade" .. ": " .. tostring(result))
	end

	for _, conn in v4.conns do
		conn:Disconnect()
	end

	for i = #v4.stops, 1, -1 do
		try("stop", v4.stops[i]) -- inferred equivalent call
	end

	try("round", Round.stop) -- inferred equivalent call
	try("bodies", Bodies.clear) -- inferred equivalent call
	try("pitch", Pitch.finish) -- inferred equivalent call
	try("world", World.destroy) -- inferred equivalent call
	local model = v4.model
	local v8

	if LocalPlayer.Character == model then
		v8 = model.Parent ~= nil
	else
		v8 = false
	end

	if v8 then
		local success2, result2 = pcall(function()
			model:SetAttribute("Team", nil)
		end)

		if not success2 then
			warn("[BotMatch] " .. "team" .. ": " .. tostring(result2))
		end

		try("kit", v4.ctx.restore) -- inferred equivalent call
		local success3, result3 = pcall(function()
			local lobbySpot = v4.ctx.lobbySpot()
			pcall(function()
				LocalPlayer:RequestStreamAroundAsync(lobbySpot.Position, 5)
			end)
			Placement.move(model, lobbySpot)
			local animator = MannequinClient.getAnimator(model)

			if animator then
				Placement.settle(animator)
			end

			GameCamera.cut()
		end)

		if not success3 then
			warn("[BotMatch] " .. "back to the lobby" .. ": " .. tostring(result3))
		end
	end

	LocalPlayer:SetAttribute(BotMatch.ATTRIBUTE, nil)
	v = nil
	local success2, result2 = pcall(function()
		local tally = v4.tally or { touches = 0, goals = 0, assists = 0 }
		BotMatch.tell("End", p, tally.touches, tally.goals, tally.assists, v6, v7.Blue, v7.Red)
	end)

	if not success2 then
		warn("[BotMatch] " .. "report" .. ": " .. tostring(result2))
	end

	task.wait(0.5)
	local success3, result3 = pcall(function()
		v4.ctx.send("Stop")
	end)

	if not success3 then
		warn("[BotMatch] " .. "tutorial" .. ": " .. tostring(result3))
	end

	local result4

	local function fn()
		local onboarding2 = parent:FindFirstChild("Onboarding")
		local result5

		if onboarding2 and onboarding2:IsA("ModuleScript") then
			local success4
			success4, result5 = pcall(require, onboarding2)

			if not success4 then
				result5 = nil
			end
		end

		if result5 and result5.botSpec then
			return (result5.botSpec())
		end

		return nil
	end

	if v8 and p == "FullTime" then
		local success4
		success4, result4 = pcall(fn)

		if not success4 then
			result4 = nil
		end
	end

	if straightOn(result4) then -- inferred equivalent call
		local v9 = nil
		local success4, result5 = pcall(function()
			v9 = straightOnto()
		end)

		if not success4 then
			warn("[BotMatch] " .. "straight on" .. ": " .. tostring(result5))
		end

		local v10 = optional("Summary")

		if v9 then
			if v10 and v10.discard then
				try("summary", v10.discard) -- inferred equivalent call
			end

			local success5, result6 = pcall(function()
				v4.ctx.fade(false)
			end)

			if not success5 then
				warn("[BotMatch] " .. "fade" .. ": " .. tostring(result6))
			end

			local onboarding2 = parent:FindFirstChild("Onboarding")
			local result7

			if onboarding2 and onboarding2:IsA("ModuleScript") then
				local success6
				success6, result7 = pcall(require, onboarding2)

				if not success6 then
					result7 = nil
				end
			else
				result7 = nil
			end

			if result7 and result7.arrived then
				local success6, result8 = pcall(function()
					result7.arrived(v9)
				end)

				if not success6 then
					warn("[BotMatch] " .. "arrived" .. ": " .. tostring(result8))
				end
			end
		else
			if v10 then
				try("summary", v10.show) -- inferred equivalent call
			end

			local success5, result6 = pcall(function()
				v4.ctx.fade(false)
			end)

			if not success5 then
				warn("[BotMatch] " .. "fade" .. ": " .. tostring(result6))
			end

			local success6, result7 = pcall(function()
				teamAfter(v4.ctx)
			end)

			if not success6 then
				warn("[BotMatch] " .. "team after" .. ": " .. tostring(result7))
			end
		end
	else
		local v9 = p == "FullTime" and optional("Summary")

		if v9 then
			try("summary", v9.show) -- inferred equivalent call
		end

		local result5

		if v8 then
			local success4
			success4, result5 = pcall(fn)

			if not success4 then
				result5 = nil
			end
		end

		local v10

		if result5 == nil then
			v10 = false
		elseif p == "FullTime" and result5.after == "Team" then
			v10 = true
		elseif p == "ReturnLobby" then
			v10 = result5.returned == "Team"
		else
			v10 = false
		end

		local v11 = v10 and p ~= "FullTime"

		if not v11 then
			local success4, result6 = pcall(function()
				v4.ctx.fade(false)
			end)

			if not success4 then
				warn("[BotMatch] " .. "fade" .. ": " .. tostring(result6))
			end
		end

		if v10 then
			local success4, result6 = pcall(function()
				teamAfter(v4.ctx)
			end)

			if not success4 then
				warn("[BotMatch] " .. "team after" .. ": " .. tostring(result6))
			end
		end

		if v11 then
			local success4, result6 = pcall(function()
				v4.ctx.fade(false)
			end)

			if not success4 then
				warn("[BotMatch] " .. "fade" .. ": " .. tostring(result6))
			end
		end
	end
end

local v4 = { "Settings", "Emotes", "Shop" }
local v5 = nil
local function putIconsAway(stops)
	if v5 == nil then
		local topbarPlus = parent.Parent and parent.Parent:FindFirstChild("TopbarPlus")
		local success, result = pcall(function()
			return require(topbarPlus)
		end)

		v5 = success and result or false
	end

	for _, v6 in v4 do
		local v7 = v5 and v5.getIcon(v6)

		if not (v7 and v7.isEnabled ~= false) then
			continue
		end

		if v7.isSelected then
			v7:deselect()
		end

		v7:setEnabled(false)
		table.insert(stops, function()
			v7:setEnabled(true)
		end)
	end
end

function Authority.handlers.ReturnLobby()
	task.spawn(BotMatch.leave, "ReturnLobby")
end

function BotMatch.begin(ctx): boolean
	if v then
		return false
	end

	local lastTime = os.clock()

	local v6 = {}
	local v7 = lastTime
	local function took(p: string) -- 6 equivalent calls inferred from this helper
		local now = os.clock()
		table.insert(v6, string.format("%s %.2f", p, now - v7))
		v7 = now
	end
	local character = LocalPlayer.Character

	if not (character and character.Parent and character:FindFirstChild("Root")) then
		BotMatch.tell("Fallback", "No body")
		return false
	end

	if not BotMatch.available() then
		BotMatch.tell("Fallback", "No pitch to copy")
		return false
	end

	local v8 = World.get() or World.build()

	if not v8 then
		BotMatch.tell("Fallback", "The pitch wasn't built")
		return false
	end

	World.dropNet()
	took("pitch copy") -- inferred equivalent call
	local v9 = {
		ctx = ctx,
		model = character,
		leaving = false,
		conns = {},
		stops = {},
		tally = nil
	}

	if not Pitch.begin(v8, World.matchBall) then
		BotMatch.tell("Fallback", "No ball")
		return false
	end

	took("pitch swap") -- inferred equivalent call
	v = v9
	LocalPlayer:SetAttribute(BotMatch.ATTRIBUTE, true)
	local success, result = pcall(function()
		character:SetAttribute("Team", BotMatch.TEAM)
		local success, result = pcall(function()
			putIconsAway(v9.stops)
		end)

		if not success then
			warn("[BotMatch] " .. "top bar" .. ": " .. tostring(result))
		end

		Authority.onTackle = Bodies.tackledByYou

		local v10 = optional("Looks")
		local v11 = not v10 and {} or v10.names(BotMatch.MATES + BotMatch.RIVALS)
		took("names") -- inferred equivalent call
		local centre = Round.pitch() and Round.pitch().centre or v8.centre
		local count = 0
		local v12 = 0
		local v13 = {}
		local v14 = { Blue = {}, Red = {}, keepers = {} }

		for _, v15 in {
			{ team = "Blue", count = BotMatch.MATES },
			{ team = "Red", count = BotMatch.RIVALS }
		} do
			for _ = 1, v15.count do
				count += 1

				local v16 = v11[count] or "Player" .. count
				v12 += 1
				local v17 = count
				task.spawn(function()
					local success2, result2 = pcall(
						Bodies.make,
						v16,
						v15.team,
						"Outfield",
						centre + Vector3.new(0, 0, v17 * 3),
						Vector3.new(1, 0, 0)
					)

					if success2 and result2 then
						if v10 then
							v10.dress(result2, v16, v17)
						end

						v13[v17] = { team = v15.team, model = result2 }
					else
						warn("[BotMatch] a bot: " .. tostring(result2))
					end

					v12 -= 1
				end)
			end
		end

		local v15 = os.clock() + 3

		while v12 > 0 and os.clock() < v15 do
			task.wait()
		end

		for i = 1, count do
			local v16 = v13[i]

			if not v16 then
				error("a bot couldn't be made")
			end

			table.insert(v14[v16.team], v16.model)
		end

		took("bots") -- inferred equivalent call
		table.insert(v14.Blue, math.min(2, #v14.Blue + 1), character)

		local v16 = optional("Keepers")

		if v16 then
			v14.keepers = v16.start()
			table.insert(v9.stops, v16.stop)
		end

		took("keepers") -- inferred equivalent call
		local success2, result2 = pcall(function()
			local onboarding2 = parent:FindFirstChild("Onboarding")
			local result2

			if onboarding2 and onboarding2:IsA("ModuleScript") then
				local success2
				success2, result2 = pcall(require, onboarding2)

				if not success2 then
					result2 = nil
				end
			end

			if result2 and result2.botSpec then
				return (result2.botSpec())
			end

			return nil
		end)

		if not success2 then
			result2 = nil
		end

		local quick

		if result2 and type(result2.quick) == "table" then
			quick = result2.quick
		end

		local v17 = straightOn(result2) or BotMatch.FULL_TIME_STAY -- inferred equivalent call
		function Round.fullTime(p)
			BotMatch.tell("FullTime", p.Blue, p.Red)
			task.delay(v17, function()
				if v == v9 then
					BotMatch.leave("FullTime")
				end
			end)
		end
		function Round.scored(p: string)
			BotMatch.tell("Goal", p)
		end

		local v18

		if quick and type(quick.goalPause) == "number" then
			v18 = quick.goalPause
		else
			v18 = GOAL_PAUSE
		end

		Round.GOAL_PAUSE = v18
		local v19

		if quick and type(quick.overrun) == "number" then
			v19 = quick.overrun
		else
			v19 = OVERRUN_MAX
		end

		Round.OVERRUN_MAX = v19
		local hold

		if quick and type(quick.hold) == "number" then
			hold = quick.hold
		end

		Round.HOLD = hold
		Round.FINISH_IN_GOAL = quick ~= nil and quick.finishInGoal == true
		local v20

		if result2 and type(result2.start) == "number" then
			v20 = result2.start
		else
			v20 = START_MINUTE
		end

		Round.START_MINUTE = v20
		local onClock

		if result2 and type(result2.onClock) == "table" then
			onClock = result2.onClock
		end

		Round.onClock = onClock

		local v21 = optional("Opening")
		local v22

		if v21 == nil then
			v22 = false
		else
			v22 = v21.wanted(result2) == true
		end

		local opening

		if v22 then
			opening = v21.place
		end

		Round.opening = opening

		if not Round.start(v14) then
			error("the round couldn't start")
		end

		local v23 = optional("Brains")

		if v23 then
			v23.start(v14)
			table.insert(v9.stops, v23.stop)
		end

		if v22 and v23 then
			v21.start(v14, v23)
			table.insert(v9.stops, v21.stop)

			if RunService:IsStudio() then
				print("[BotMatch] opening on: your own chance at goal from the centre spot")
			end
		end

		local v24 = optional("Screens")

		if v24 then
			v24.replays = not quick or quick.replays ~= false
			v24.start(v14)
			table.insert(v9.stops, v24.stop)

			if v24.phase then
				local v25 = ""
				local v26 = -1
				local v27 = -1e999
				local total = 0
				table.insert(v9.conns, RunService.Heartbeat:Connect(function(dt: number)
					total += dt

					if total < 0.25 or v9.leaving then
						return
					end

					total = 0
					local success3, result3 = pcall(function()
						local phase = v24.phase()
						local score = Round.getScore()
						local tally = v24.tally()
						local v28 = string.format("%s %d %d", phase, score.Blue, score.Red)

						if v28 ~= v25 or tally.touches ~= v26 and os.clock() - v27 > 5 then
							local touches = tally.touches
							local now = os.clock()
							v25 = v28
							v26 = touches
							v27 = now
							BotMatch.tell(
								"Phase",
								phase,
								score.Blue,
								score.Red,
								tally.touches,
								tally.goals,
								tally.assists
							)
						end
					end)

					if not success3 then
						warn("[BotMatch] phase: " .. tostring(result3))
					end
				end))
			end
		end

		local v25 = optional("Summary")

		if v25 then
			v25.start(v14)
			table.insert(v9.stops, v25.stop)
		end

		took("round and play") -- inferred equivalent call
		table.insert(v9.conns, LocalPlayer:GetPropertyChangedSignal("Character"):Connect(function()
			if LocalPlayer.Character ~= character then
				task.spawn(BotMatch.leave, "Body")
			end
		end))
		BotMatch.tell("Start")

		if RunService:IsStudio() then
			print(string.format(
				"[BotMatch] under way %.2f s after it was asked for (%s)",
				os.clock() - lastTime,
				table.concat(v6, ", ")
			))
		end
	end)

	if success then
		return true
	end

	warn("[BotMatch] couldn't start: " .. tostring(result))
	BotMatch.tell("Fallback", "Error")
	BotMatch.leave("Error")
	return false
end

local v6 = nil
local function fadeTest(flag: boolean, value: number?)
	local v7 = v6

	if not (v7 and v7.Parent and v7.Parent.Parent) then
		local botMatchFade = Instance.new("ScreenGui")
		botMatchFade.Name = "BotMatchFade"
		botMatchFade.IgnoreGuiInset = true
		botMatchFade.ResetOnSpawn = false
		botMatchFade.DisplayOrder = 100
		v7 = Instance.new("Frame")
		v7.Size = UDim2.fromScale(1, 1)
		v7.BackgroundColor3 = color
		v7.BackgroundTransparency = 1
		v7.BorderSizePixel = 0
		v7.Parent = botMatchFade
		botMatchFade.Parent = LocalPlayer:WaitForChild("PlayerGui")

		v6 = v7
	end

	local backgroundTransparency = flag and 0 or 1
	local v8 = value or 0.35

	if v8 > 0 then
		TweenService:Create(v7, TweenInfo.new(v8), {
			BackgroundTransparency = backgroundTransparency
		}):Play()
		task.wait(v8)
	end

	v7.BackgroundTransparency = backgroundTransparency
end

local function testStart()
	local character = LocalPlayer.Character

	if v or not character or character:GetAttribute("Team") ~= nil then
		return
	end

	local cframe = character:FindFirstChild("Root").CFrame
	local success, result = pcall(function()
		return Net:RemoteEvent("TutorialStep")
	end)

	local function send(p: string) -- 2 equivalent calls inferred from this helper
		if success and result then
			result:FireServer(p)
		end
	end
	fadeTest(true)
	send("Start") -- inferred equivalent call
	task.wait(0.4)

	if not BotMatch.begin({
		lobbySpot = function()
			return cframe
		end,
		fade = fadeTest,
		send = send,
		restore = function() end
	}) then
		send("Stop") -- inferred equivalent call
	end

	fadeTest(false)
end

function BotMatch.OnStart()
	local flag = false
	local function prepare()
		if flag then
			return
		end

		local success, result = pcall(function()
			local onboarding2 = parent:FindFirstChild("Onboarding")
			local result

			if onboarding2 and onboarding2:IsA("ModuleScript") then
				local success
				success, result = pcall(require, onboarding2)

				if not success then
					result = nil
				end
			end

			if result and result.botSpec then
				return (result.botSpec())
			end

			return nil
		end)

		if not success then
			result = nil
		end

		if result ~= nil or workspace:GetAttribute(BotMatch.TEST) == true then
			flag = true
			local v7 = optional("Looks")

			if v7 then
				v7.prepare()
			end

			task.defer(function()
				for _, v8 in { "Brains", "Screens", "Summary", "Opening" } do
					optional(v8)
				end

				local v8 = optional("Keepers")

				if v8 and v8.preload then
					pcall(v8.preload)
				end
			end)
		end
	end
	LocalPlayer:GetAttributeChangedSignal(Onboarding.ATTRIBUTE):Connect(prepare)
	prepare()

	if not RunService:IsStudio() then
		return
	end

	local function check() -- 1 equivalent call inferred from this helper
		if workspace:GetAttribute(BotMatch.TEST) == true and not v then
			task.delay(2, testStart)
		end
	end
	LocalPlayer.CharacterAdded:Connect(check)
	workspace:GetAttributeChangedSignal(BotMatch.TEST):Connect(check)

	if LocalPlayer.Character then
		check() -- inferred equivalent call
	end
end

return BotMatch