local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ServerRestart = require((Game:WaitForChild("ServerRestart")))

local ServerRestart2 = {
	LINE_FOR = 6,
	COUNT_FOR = 5,
	COUNT_AGAIN = 10,
	COUNT_MIN = 3,
	GAP = 6,
	STUDIO_FOR = 5,
	ARRIVED_FOR = 4,
	ARRIVED_WAIT = 30,
	JOIN_WAIT = 3,
	LOADING = "PracticeLoading",
	IN_TUTORIAL = "InTutorial"
}

local LocalPlayer = Players.LocalPlayer
local isStudio = RunService:IsStudio()

local count = 0
local flag = false
local v = 0
local now = os.clock()
local attributeSet = {}
local set = {}

local function serverNow() -- 3 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function alertModule()
	local ui = script.Parent:FindFirstChild("UI")
	local alert = ui and ui:FindFirstChild("Alert")

	if not (alert and alert:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, alert)
	return if success then result else nil
end

local function say(p: string, p2: number)
	v = os.clock() + p2 + 0.3
	local v2 = alertModule()

	if not v2 or type(v2.show) ~= "function" then
		warn("[ServerRestart] no Client.Game.UI.Alert: " .. p)
		return
	end

	local success, result = pcall(v2.show, p, p2)

	if not success then
		warn("[ServerRestart] " .. tostring(result))
	end
end

local function countText()
	local attribute = workspace:GetAttribute(ServerRestart.AT)

	if type(attribute) ~= "number" or workspace:GetAttribute(ServerRestart.PHASE) ~= "countdown" then
		return nil
	end

	local v2 = attribute - serverNow() -- inferred equivalent call

	if v2 < ServerRestart2.COUNT_MIN then
		return nil
	end

	return ServerRestart.countLine(v2)
end

local function plan()
	count += 1
	local v2 = count
	local attribute = workspace:GetAttribute(ServerRestart.PHASE)

	if type(attribute) ~= "string" then
		return
	end

	local attribute2 = tostring(workspace:GetAttribute(ServerRestart.DEADLINE))
	local at = serverNow() -- inferred equivalent call
	local v3 = {}

	if not attributeSet[attribute2] then
		local v4 = workspace:GetAttribute(ServerRestart.LINE)

		if type(v4) ~= "string" or v4 == "" then
			if attribute == "after" then
				v4 = ServerRestart.AFTER_TEXT
			else
				v4 = nil
			end
		end

		if v4 and attribute ~= "moving" and attribute ~= "moved" then
			table.insert(v3, {
				at = at,
				text = function()
					return v4
				end,
				seconds = ServerRestart2.LINE_FOR,
				skipInTutorial = true,
				mark = function()
					attributeSet[attribute2] = true
				end
			})
		else
			attributeSet[attribute2] = true
		end
	end

	if attribute == "countdown" then
		local attribute3 = workspace:GetAttribute(ServerRestart.AT)
		local attribute4 = workspace:GetAttribute(ServerRestart.SHOW_AT)

		if type(attribute3) == "number" and type(attribute4) == "number" then
			local at2 = math.max(attribute4, at)
			local v4 = attribute2 .. ":" .. tostring(attribute4)

			if not set[v4 .. ":first"] then
				table.insert(v3, {
					at = at2,
					text = countText,
					seconds = ServerRestart2.COUNT_FOR,
					skipInTutorial = false,
					mark = function()
						set[v4 .. ":first"] = true
					end
				})
			end

			local at3 = attribute3 - ServerRestart2.COUNT_AGAIN

			if not set[v4 .. ":again"] and at3 - at2 >= ServerRestart2.GAP then
				table.insert(v3, {
					at = at3,
					text = countText,
					seconds = ServerRestart2.COUNT_FOR - 1,
					skipInTutorial = false,
					mark = function()
						set[v4 .. ":again"] = true
					end
				})
			end
		end
	elseif attribute == "moving" and isStudio then
		table.insert(v3, {
			at = at,
			text = function()
				return ServerRestart.STUDIO_TEXT
			end,
			seconds = ServerRestart2.STUDIO_FOR,
			skipInTutorial = false,
			mark = function() end
		})
	end

	if #v3 == 0 then
		return
	end

	task.spawn(function()
		for _, v4 in v3 do
			while true do
				if v2 ~= count then
					return
				end

				local v5 = math.max(v4.at - serverNow(), v - os.clock(), now + ServerRestart2.JOIN_WAIT - os.clock()) -- inferred equivalent call

				if v5 <= 0 then
					break
				end

				task.wait((math.min(v5, 0.25)))
			end

			v4.mark()

			if not (not v4.skipInTutorial or LocalPlayer:GetAttribute(ServerRestart2.IN_TUTORIAL) ~= true) then
				continue
			end

			local text = v4.text()

			if text then
				say(text, v4.seconds)
			end
		end
	end)
end

local function changed() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true
	task.defer(function()
		flag = false
		plan()
	end)
end

local function arrived()
	local success, result = pcall(function()
		return TeleportService:GetLocalPlayerTeleportData()
	end)

	if not success or type(result) ~= "table" or result[ServerRestart.TELEPORT_KEY] ~= true then
		return
	end

	task.spawn(function()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local lastTime = os.clock()
		task.wait(ServerRestart2.JOIN_WAIT)

		while
			os.clock() - lastTime < ServerRestart2.ARRIVED_WAIT
			and playerGui:FindFirstChild(ServerRestart2.LOADING)
		do
			task.wait(0.25)
		end

		task.wait(0.5)

		if LocalPlayer:GetAttribute(ServerRestart2.IN_TUTORIAL) == true then
			return
		end

		say(ServerRestart.ARRIVED_TEXT, ServerRestart2.ARRIVED_FOR)
	end)
end

function ServerRestart2.OnStart()
	for _, v2 in {
		ServerRestart.PHASE,
		ServerRestart.AT,
		ServerRestart.SHOW_AT,
		ServerRestart.LINE,
		ServerRestart.DEADLINE
	} do
		workspace:GetAttributeChangedSignal(v2):Connect(changed)
	end

	changed() -- inferred equivalent call
	arrived()
end

return ServerRestart2