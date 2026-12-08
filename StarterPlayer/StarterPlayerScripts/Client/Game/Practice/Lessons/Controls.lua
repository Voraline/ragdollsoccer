local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local Game = script:FindFirstAncestor("Game")
local Keys = require((Game:WaitForChild("Tutorial"):WaitForChild("Keys")))

local Controls = {}

local clones = {}
local function stickLook(text: string) -- 2 equivalent calls inferred from this helper
	return function(p)
		local v = p.Name .. "/" .. text
		local v2 = clones[v]

		if v2 then
			return v2
		end

		local gameUI = StarterGui:FindFirstChild("GameUI")
		local mobile = gameUI and gameUI:FindFirstChild("Mobile")
		local buttons = mobile and mobile:FindFirstChild("Buttons")
		local guiObject = buttons and buttons:FindFirstChild(p.Name)

		if not (guiObject and guiObject:IsA("GuiObject")) then
			return nil
		end

		local clone = guiObject:Clone()
		local label = clone:FindFirstChild("Label")

		if label and label:IsA("TextLabel") then
			label.Text = text
		end

		clones[v] = clone
		return clone
	end
end

local function buttonLook(p)
	local v = p.Name .. "/button"
	local v2 = clones[v]

	if v2 then
		return v2
	end

	local gameUI = StarterGui:FindFirstChild("GameUI")
	local mobile = gameUI and gameUI:FindFirstChild("Mobile")
	local buttons = mobile and mobile:FindFirstChild("Buttons")
	local guiObject = buttons and buttons:FindFirstChild(p.Name)

	if not (guiObject and guiObject:IsA("GuiObject")) then
		return nil
	end

	local clone = guiObject:Clone()
	local keeperTouchDive = Game:FindFirstChild("KeeperTouchDive")
	local success, result = pcall(function()
		return require(keeperTouchDive)
	end)

	if success and type(result) == "table" and type(result.face) == "function" then
		local face = result.face(clone)
		face.Visible = true
		local knob = clone:FindFirstChild("Knob")

		if knob and knob:IsA("GuiObject") then
			knob.Visible = false
		end
	end

	clones[v] = clone
	return clone
end

local v = {
	Lob = {
		Keyboard = { remap = "ToolLob" },
		Gamepad = { remap = "Cross" },
		touch = "Pass"
	},
	Cancel = {
		Keyboard = { remap = "CancelKick" },
		Gamepad = { remap = "CancelKick" }
	},
	ShiftLock = {
		Keyboard = { remap = "ShiftLock" },
		Gamepad = { remap = "ShiftLock" },
		touch = "Lock"
	},
	CurveLeft = {
		Keyboard = { remap = "CurveLeft" }
	},
	CurveRight = {
		Keyboard = { remap = "CurveRight" }
	},
	CurveStick = {
		Gamepad = { remap = "CurveLeft" }
	},
	RStick = {
		Gamepad = {
			keys = { "Thumbstick2" }
		}
	},
	LStick = {
		Gamepad = {
			keys = { "Thumbstick1" }
		}
	},
	Slide = {
		Keyboard = { remap = "Slide" },
		Gamepad = { remap = "Cross" },
		touch = "Slide"
	},
	Call = {
		Keyboard = { context = "Practice", action = "Call", default = "G" },
		Gamepad = { context = "Practice", action = "Call", default = "ButtonY" },
		touch = "Call"
	},
	Reset = {
		Keyboard = { context = "Practice", action = "Reset", default = "R" },
		Gamepad = { context = "Practice", action = "Reset", default = "DPadRight" },
		touch = "PracticeReset"
	},
	SkillLeft = {
		Keyboard = { remap = "CallLeft" }
	},
	SkillMiddle = {
		Keyboard = { remap = "SkillMiddle" }
	},
	SkillRight = {
		Keyboard = { remap = "SkillRight" }
	},
	SkillHold = {
		Gamepad = {
			keys = { "ButtonL2" }
		}
	},
	SkillStick = { touch = "Dribble", look = stickLook("SKILLS") }, -- inferred equivalent call
	DiveLeft = {
		Keyboard = { remap = "DiveLeft" }
	},
	DiveRight = {
		Keyboard = { remap = "Dive" }
	},
	LowDiveLeft = {
		Keyboard = { remap = "LowDiveLeft" }
	},
	LowDiveRight = {
		Keyboard = { remap = "LowDiveRight" }
	},
	SimpleHigh = {
		Keyboard = { remap = "SimpleHighDive" }
	},
	SimpleMedium = {
		Keyboard = { remap = "SimpleMediumDive" }
	},
	SimpleLow = {
		Keyboard = { remap = "SimpleLowDive" }
	},
	KeeperJump = {
		Keyboard = { remap = "DiveJump" },
		Gamepad = { remap = "KeeperJump" }
	},
	PadDive = {
		Gamepad = {
			keys = { "ButtonL2" }
		}
	},
	DiveStick = { touch = "Dribble", look = stickLook("DIVE") }, -- inferred equivalent call
	DiveButton = { touch = "Dribble", look = buttonLook },
	Smother = {
		Keyboard = { remap = "Smother" },
		Gamepad = { remap = "KeeperSmother" },
		touch = "Slide"
	},
	Drop = {
		Keyboard = { remap = "Drop" },
		Gamepad = { remap = "KeeperDrop" },
		touch = "Poke"
	}
}

local flag = false
function Controls.install()
	if flag then
		return
	end

	flag = true
	local controls = Keys.CONTROLS

	if type(controls) ~= "table" then
		warn("[Lessons] Client.Game.Tutorial.Keys has no CONTROLS: the lessons' extra buttons can't show")
		return
	end

	for k, v2 in v do
		if controls[k] == nil then
			controls[k] = v2
		end
	end
end

local v2 = nil
local function setting(p: string)
	if v2 == nil then
		local settings = Game:FindFirstChild("Settings")
		local success, result = pcall(function()
			return require(settings)
		end)

		if not success or type(result) ~= "table" then
			result = false
		end

		v2 = result
	end

	if not v2 then
		return nil
	end

	local success, result = pcall(v2.get, p)
	return if success then result else nil
end

function Controls.simpleDives(): boolean
	return setting("SimpleKeeperDives") == true
end

function Controls.diveButton(): boolean
	return setting("SimpleDiveButton") ~= false
end

function Controls.device()
	return Keys.device()
end

function Controls.onDeviceChanged(callback)
	return Keys.onDeviceChanged(callback)
end

local function dive(p: string, p2: string)
	if p2 == "Gamepad" then
		return { "PadDive", "+", "LStick" }
	end

	if p2 == "Touch" then
		if Controls.diveButton() then
			return { "Move", "+", "DiveButton" }
		end

		return { "DiveStick" }
	else
		local simpleDives = Controls.simpleDives()

		if p == "Low" then
			if simpleDives then
				return { "Move", "+", "SimpleLow" }
			end

			return { "LowDiveLeft", "OR", "LowDiveRight" }
		elseif p == "High" then
			if simpleDives then
				return { "Move", "+", "SimpleHigh" }
			end

			return { "KeeperJump", "THEN", "DiveLeft", "OR", "DiveRight" }
		elseif simpleDives then
			return { "Move", "+", "SimpleMedium" }
		else
			return { "DiveLeft", "OR", "DiveRight" }
		end
	end
end

local v3 = { ["@DiveLow"] = "Low", ["@DiveMid"] = "Mid", ["@DiveHigh"] = "High" }

function Controls.keysFor(data, p: string)
	local v4

	if type(data) == "table" and (data.Keyboard or data.Gamepad or data.Touch) then
		v4 = data[p] or data.Keyboard or {}

		if p == "Touch" and data.TouchButton and Controls.diveButton() then
			v4 = data.TouchButton
		end
	else
		v4 = data
	end

	local v5

	if p == "Touch" then
		v5 = Controls.diveButton()
	else
		v5 = false
	end

	local set = {}
	local result = {}

	for _, v6 in type(v4) ~= "table" and {} or v4 do
		local v7 = v3[v6]

		if v7 then
			local v8 = dive(v7, p)
			local joined = table.concat(v8, " ")

			if not set[joined] then
				set[joined] = true

				if #result > 0 then
					table.insert(result, "OR")
				end

				for _, v9 in v8 do
					table.insert(result, v9)
				end
			end
		elseif v6 == "DiveStick" and v5 then
			if not table.find(result, "Move") then
				table.insert(result, "Move")
				table.insert(result, "+")
			end

			table.insert(result, "DiveButton")
		else
			table.insert(result, v6)
		end
	end

	return result
end

function Controls.textFor(value, p: string)
	if type(value) == "string" then
		return value
	end

	if type(value) ~= "table" then
		return ""
	end

	if p == "Touch" and value.TouchFlick and setting("StickCurve") == false then
		return value.TouchFlick
	end

	if p == "Touch" and value.TouchButton and Controls.diveButton() then
		return value.TouchButton
	end

	return value[p] or value.Keyboard or value.Touch or ""
end

function Controls.plays(p, p2: string): boolean
	return type(p.devices) ~= "table" or p.devices[p2] ~= false
end

Controls.player = Players.LocalPlayer

return Controls