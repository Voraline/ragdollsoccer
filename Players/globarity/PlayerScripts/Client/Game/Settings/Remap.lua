local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local PadGlyphs = script.Parent.Parent:FindFirstChild("PadGlyphs")
local module

if PadGlyphs and PadGlyphs:IsA("ModuleScript") then
	module = require(PadGlyphs)
else
	module = nil
end

local Remap = {}

local shares = { "CurveLeft", "CurveRight", "CallLeft", "SkillMiddle", "SkillRight" }

local shares2 = { "Poke", "CurveLeft", "CurveRight", "CallLeft", "SkillMiddle", "SkillRight" }

local shares3 = {
	"Poke",
	"CurveLeft",
	"CurveRight",
	"CallLeft",
	"SkillMiddle",
	"SkillRight",
	"DiveLeft",
	"Dive",
	"LowDiveLeft",
	"LowDiveRight"
}
Remap.KEYBOARD = {
	{
		id = "Kick",
		name = "Kick",
		default = "MouseLeftButton",
		binds = {
			{ "Kick", "KickTool" }
		}
	},
	{
		id = "CancelKick",
		name = "Cancel kick",
		default = "R",
		binds = {
			{ "KickCancel", "Cancel" }
		}
	},
	{
		id = "Poke",
		name = "Poke",
		default = "Q",
		binds = {
			{ "Poke", "Poke" }
		},
		shares = shares
	},
	{
		id = "CurveLeft",
		name = "Curve left",
		default = "Q",
		binds = {
			{ "KickCurve", "CurveLeft" }
		}
	},
	{
		id = "CurveRight",
		name = "Curve right",
		default = "E",
		binds = {
			{ "KickCurve", "CurveRight" }
		}
	},
	{
		id = "Slide",
		name = "Slide tackle",
		default = "X",
		binds = {
			{ "Mannequin", "Slide" }
		},
		shares = shares
	},
	{
		id = "CallLeft",
		name = "Skill move left",
		default = "Z",
		binds = {
			{ "SkillKeys", "SkillLeft" }
		}
	},
	{
		id = "SkillMiddle",
		name = "Skill move middle",
		default = "X",
		binds = {
			{ "SkillKeys", "SkillMiddle" }
		}
	},
	{
		id = "SkillRight",
		name = "Skill move right",
		default = "C",
		binds = {
			{ "SkillKeys", "SkillRight" }
		}
	},
	{
		id = "CallRight",
		name = "Call for ball",
		default = "G",
		binds = {
			{ "Mannequin", "CallRight" }
		},
		shares = shares
	},
	{
		id = "DiveLeft",
		name = "Keeper dive left",
		default = "Q",
		binds = {
			{ "KeeperDives", "DiveLeft" }
		},
		shares = shares2,
		mode = "Classic"
	},
	{
		id = "Dive",
		name = "Keeper dive right",
		default = "E",
		binds = {
			{ "KeeperDives", "DiveRight" }
		},
		shares = shares2,
		mode = "Classic"
	},
	{
		id = "LowDiveLeft",
		name = "Keeper low dive left",
		default = "Z",
		binds = {
			{ "KeeperDives", "LowDiveLeft" }
		},
		shares = shares2,
		mode = "Classic"
	},
	{
		id = "LowDiveRight",
		name = "Keeper low dive right",
		default = "C",
		binds = {
			{ "KeeperDives", "LowDiveRight" }
		},
		shares = shares2,
		mode = "Classic"
	},
	{
		id = "SimpleHighDive",
		name = "Keeper high dive",
		default = "E",
		binds = {
			{ "KeeperDives", "SimpleHigh" }
		},
		shares = shares3,
		mode = "Simple"
	},
	{
		id = "SimpleMediumDive",
		name = "Keeper medium dive",
		default = "F",
		binds = {
			{ "KeeperDives", "SimpleMedium" }
		},
		shares = shares3,
		mode = "Simple"
	},
	{
		id = "SimpleLowDive",
		name = "Keeper low dive",
		default = "C",
		binds = {
			{ "KeeperDives", "SimpleLow" }
		},
		shares = shares3,
		mode = "Simple"
	},
	{
		id = "DiveJump",
		name = "Keeper jump (high dive)",
		default = "Space",
		binds = {
			{ "KeeperJump", "Jump" }
		},
		shares = shares
	},
	{
		id = "Smother",
		name = "Keeper smother",
		default = "X",
		binds = {
			{ "KeeperDives", "Smother" }
		}
	},
	{
		id = "Drop",
		name = "Keeper drop ball",
		default = "Q",
		binds = {
			{ "KeeperHands", "Drop" }
		},
		shares = {
			"Poke",
			"CurveLeft",
			"CurveRight",
			"DiveLeft",
			"Dive",
			"LowDiveLeft",
			"LowDiveRight",
			"SimpleHighDive",
			"SimpleMediumDive",
			"SimpleLowDive",
			"DiveJump",
			"Smother"
		},
		apart = { "CallLeft", "SkillMiddle", "SkillRight" }
	},
	{
		id = "ToolShoot",
		name = "Kick tool",
		default = "One",
		binds = {
			{ "Kick", "ToolShoot" }
		},
		tool = "Shoot"
	},
	{
		id = "ToolLob",
		name = "Lob tool",
		default = "Two",
		binds = {
			{ "Kick", "ToolLob" }
		},
		tool = "Lob"
	},
	{
		id = "Emote",
		name = "Emote wheel",
		default = "V",
		binds = {
			{ "Emote", "EmoteWheel" }
		}
	},
	{
		id = "Sprint",
		name = "Sprint",
		default = "LeftShift",
		binds = {
			{ "Mannequin", "Sprint" }
		}
	},
	{
		id = "ShiftLock",
		name = "Shift lock",
		default = "LeftControl",
		binds = {
			{ "Camera", "ShiftLock" }
		}
	}
}
Remap.GAMEPAD = {
	{
		id = "KickTrigger",
		name = "Kick",
		default = "ButtonR2",
		binds = {
			{ "Kick", "KickTrigger" }
		}
	},
	{
		id = "Shoot",
		name = "Kick / Poke",
		default = "ButtonB",
		binds = {
			{ "Kick", "KickShoot" },
			{ "Poke", "Poke" }
		}
	},
	{
		id = "Pass",
		name = "Kick",
		default = "ButtonA",
		binds = {
			{ "Kick", "KickPass" }
		}
	},
	{
		id = "Cross",
		name = "Lob / Slide tackle",
		default = "ButtonX",
		binds = {
			{ "KickWithBall", "KickCross" },
			{ "Mannequin", "Slide" }
		}
	},
	{
		id = "CallRight",
		name = "Call for ball",
		default = "ButtonY",
		binds = {
			{ "Mannequin", "CallRight" }
		}
	},
	{
		id = "CancelKick",
		name = "Cancel kick",
		default = "ButtonL3",
		binds = {
			{ "KickCancel", "Cancel" }
		}
	},
	{
		id = "CurveLeft",
		name = "Curve (hold, right stick)",
		default = "ButtonL1",
		binds = {
			{ "KickCurve", "CurveStick" }
		}
	},
	{
		id = "Emote",
		name = "Emote wheel",
		default = "DPadDown",
		binds = {
			{ "Emote", "EmoteWheel" }
		}
	},
	{
		id = "ShiftLock",
		name = "Shift lock",
		default = "ButtonR1",
		binds = {
			{ "Camera", "ShiftLock" }
		}
	},
	{
		id = "KeeperDive",
		name = "Keeper dive (hold, left stick)",
		default = "ButtonL1",
		binds = {
			{ "KeeperDives", "StickDive" }
		}
	},
	{
		id = "KeeperJump",
		name = "Keeper jump",
		default = "ButtonA",
		binds = {
			{ "KeeperJump", "Jump" }
		}
	},
	{
		id = "KeeperSmother",
		name = "Keeper smother",
		default = "ButtonX",
		binds = {
			{ "KeeperSmother", "Smother" }
		}
	},
	{
		id = "KeeperDrop",
		name = "Keeper drop ball",
		default = "ButtonY",
		binds = {
			{ "KeeperHands", "Drop" }
		},
		shares = { "KeeperDive", "KeeperJump", "KeeperSmother" },
		apart = { "Pass", "Cross" }
	}
}

Remap.GOALKEEPER = {
	Keyboard = {
		{ id = "DiveLeft", name = "Dive left" },
		{ id = "Dive", name = "Dive right" },
		{ id = "LowDiveLeft", name = "Low dive left" },
		{ id = "LowDiveRight", name = "Low dive right" },
		{ id = "SimpleHighDive", name = "High dive" },
		{ id = "SimpleMediumDive", name = "Medium dive" },
		{ id = "SimpleLowDive", name = "Low dive" },
		{ id = "DiveJump", name = "Jump (high dive)", simple = "Jump" },
		{ id = "Smother", name = "Smother" },
		{ id = "Drop", name = "Drop ball" },
		{ id = "Kick", name = "Kick", fielder = "Kick" },
		{ id = "ToolShoot", name = "Kick tool", fielder = "Kick tool" },
		{ id = "ToolLob", name = "Lob tool", fielder = "Lob tool" },
		{ id = "Sprint", name = "Sprint", fielder = "Sprint" },
		{ id = "ShiftLock", name = "Shift lock", fielder = "Shift lock" }
	},
	Gamepad = {
		{ id = "KeeperDive", name = "Dive (hold, left stick)" },
		{ id = "KeeperJump", name = "Jump" },
		{ id = "KeeperSmother", name = "Smother" },
		{ id = "KeeperDrop", name = "Drop ball" },
		{ id = "KickTrigger", name = "Kick", fielder = "Kick" },
		{ id = "Shoot", name = "Kick / Poke", fielder = "Kick / Poke" },
		{ id = "ShiftLock", name = "Shift lock", fielder = "Shift lock" }
	}
}

Remap.FIXED = {
	Keyboard = {
		{
			name = "Move",
			keys = { "W", "A", "S", "D" },
			tab = "Both"
		},
		{
			name = "Turn the camera",
			keys = { "MouseRightButton" },
			tab = "Both",
			free = true
		}
	},
	Gamepad = {
		{
			name = "Move",
			keys = { "Thumbstick1" },
			tab = "Both"
		},
		{
			name = "Sprint (left stick all the way)",
			keys = { "Thumbstick1" },
			tab = "Both"
		},
		{
			name = "Turn the camera",
			keys = { "Thumbstick2" },
			tab = "Both"
		},
		{
			name = "Shift lock (right stick)",
			keys = { "ButtonR3" },
			tab = "Both"
		},
		{
			name = "Skill moves (hold, right stick)",
			keys = { "ButtonL2" }
		},
		{
			name = "Keeper dives (hold, left stick)",
			keys = { "ButtonL2" },
			tab = "Goalkeeper"
		}
	}
}

local v = {
	MouseLeftButton = "LMB",
	MouseMiddleButton = "MMB",
	MouseRightButton = "RMB",
	Space = "SPACE",
	LeftShift = "SHIFT",
	RightShift = "R SHIFT",
	LeftControl = "CTRL",
	RightControl = "R CTRL",
	LeftAlt = "ALT",
	RightAlt = "R ALT",
	Return = "ENTER",
	Backspace = "BACK",
	CapsLock = "CAPS",
	Delete = "DEL",
	Insert = "INS",
	PageUp = "PG UP",
	PageDown = "PG DN",
	Up = "UP",
	Down = "DOWN",
	Left = "LEFT",
	Right = "RIGHT",
	ButtonA = "A",
	ButtonB = "B",
	ButtonX = "X",
	ButtonY = "Y",
	ButtonL1 = "LB",
	ButtonR1 = "RB",
	ButtonL2 = "LT",
	ButtonR2 = "RT",
	ButtonL3 = "LS",
	ButtonR3 = "RS",
	DPadLeft = "D-LEFT",
	DPadRight = "D-RIGHT",
	DPadDown = "D-DOWN",
	DPadUp = "D-UP",
	Thumbstick1 = "L STICK",
	Thumbstick2 = "R STICK"
}

local function keyCode(p: string) -- 5 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return Enum.KeyCode[p]
	end)

	if success and typeof(result) == "EnumItem" then
		return result
	end

	return nil
end

function Remap.isGamepadKey(value: string): boolean
	return value:match("^Button") ~= nil or value:match("^DPad") ~= nil or value:match("^Thumbstick") ~= nil
end

function Remap.label(value: string)
	if v[value] then
		return v[value]
	end

	local result = keyCode(value) -- inferred equivalent call

	if result then
		local success, stringForKeyCode = pcall(UserInputService.GetStringForKeyCode, UserInputService, result)

		if
			success
			and type(stringForKeyCode) == "string"
			and #stringForKeyCode == 1
			and stringForKeyCode:match("%S")
		then
			return stringForKeyCode:upper()
		end
	end

	return value:gsub("(%l)(%u)", "%1 %2"):upper()
end

function Remap.glyph(p: string)
	local result = keyCode(p) -- inferred equivalent call

	if not (result and Remap.isGamepadKey(p)) then
		return ""
	end

	if module then
		return module.image(result)
	end

	local success, imageForKeyCode = pcall(UserInputService.GetImageForKeyCode, UserInputService, result)

	if success and type(imageForKeyCode) == "string" then
		return imageForKeyCode
	end

	return ""
end

function Remap.keyOf(p, p2: string)
	local userInputType = p.UserInputType

	if p2 == "Keyboard" then
		if userInputType == Enum.UserInputType.Keyboard then
			return p.KeyCode.Name
		end

		if userInputType == Enum.UserInputType.MouseButton1 then
			return "MouseLeftButton"
		end

		if userInputType == Enum.UserInputType.MouseButton2 then
			return "MouseRightButton"
		end

		if userInputType == Enum.UserInputType.MouseButton3 then
			return "MouseMiddleButton"
		end
	elseif userInputType.Name:match("^Gamepad") and p.KeyCode ~= Enum.KeyCode.Unknown then
		return p.KeyCode.Name
	end

	return nil
end

function Remap.controls(p: string)
	return if p == "Keyboard" then Remap.KEYBOARD else Remap.GAMEPAD
end

local function controlOf(p: string, p2: string?) -- 3 equivalent calls inferred from this helper
	for _, v2 in Remap.controls(p) do
		if v2.id == p2 then
			return v2
		end
	end

	return nil
end

local v2 = {}
local v3 = { Keyboard = {}, Gamepad = {} }
local v4 = false
local v5 = {}
local v6 = { Keyboard = {}, Gamepad = {} }
local v7 = {
	"Escape",
	"Slash",
	"Tab",
	"Backquote",
	"F1",
	"F2",
	"F9",
	"F10",
	"F11",
	"F12",
	"Print",
	"LeftSuper",
	"RightSuper",
	"Menu",
	"Unknown",
	"Thumbstick1",
	"Thumbstick2",
	"ButtonStart",
	"ButtonSelect",
	"DPadUp"
}

local v8 = {}
local v9 = {
	{ "Mannequin", "Move" }
}
local v10 = {
	Keyboard = {
		Poke = { "CurveLeft" },
		Slide = { "SkillMiddle", "Smother" },
		Dive = { "CurveRight" }
	},
	Gamepad = {
		Pass = { "KeeperJump" },
		Cross = { "KeeperSmother" },
		CallRight = { "KeeperDrop" },
		CurveLeft = { "KeeperDive" }
	}
}

for _, v11 in { "Keyboard", "Gamepad" } do
	local v12 = {}

	for _, v13 in Remap.GOALKEEPER[v11] do
		v12[v13.id] = v13.fielder and "Both" or "Goalkeeper"
	end

	for _, v13 in Remap.controls(v11) do
		v2[v13] = v12[v13.id] or "Fielder"
	end
end

local function canShare(data, data2): boolean
	if
		data.shares ~= nil and table.find(data.shares, data2.id) ~= nil
		or data2.shares ~= nil and table.find(data2.shares, data.id) ~= nil
	then
		return true
	end

	if
		data.apart ~= nil and table.find(data.apart, data2.id) ~= nil
		or data2.apart ~= nil and table.find(data2.apart, data.id) ~= nil
	then
		return false
	end

	local v11 = v2[data] or "Fielder"
	local v12 = v2[data2] or "Fielder"
	return v11 ~= v12 and v11 ~= "Both" and v12 ~= "Both"
end

local function wrongDevice(p: string, value: string) -- 2 equivalent calls inferred from this helper
	if (p == "Gamepad") == Remap.isGamepadKey(value) or p == "Keyboard" and value:match("^Mouse") then
		return nil
	end

	return "That isn't a " .. (p == "Gamepad" and "gamepad button" or "key")
end

function Remap.key(p: string, p2: string)
	local v11 = controlOf(p, p2) -- inferred equivalent call
	local v12 = v3[p][p2]

	if v12 then
		return v12
	end

	return if v11 then v11.default else ""
end

function Remap.isKey(p, p2: string): boolean
	for _, v11 in { "Keyboard", "Gamepad" } do
		local key = Remap.keyOf(p, v11)

		if key and key == Remap.key(v11, p2) then
			return true
		end
	end

	return false
end

local function apply(p: string)
	if not v4 then
		return
	end

	for _, v11 in Remap.controls(p) do
		local result

		if v5[v11.id] then
			result = Enum.KeyCode.Unknown
		else
			local v12 = v3[p][v11.id]
			local success
			success, result = pcall(function()
				return Enum.KeyCode[v12]
			end)

			if not success or typeof(result) ~= "EnumItem" then
				result = nil
			end

			if not result then
				local default = v11.default
				local success2
				success2, result = pcall(function()
					return Enum.KeyCode[default]
				end)

				if not success2 or typeof(result) ~= "EnumItem" then
					result = nil
				end
			end
		end

		for _, v12 in v6[p][v11.id] or {} do
			if result and v12.KeyCode ~= result then
				v12.KeyCode = result
			end
		end
	end
end

function Remap.park(p: string, flag: boolean)
	v5[p] = flag and true or nil
	apply("Keyboard")
	apply("Gamepad")
end

function Remap.init()
	local playerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")
	local function action(list) -- 2 equivalent calls inferred from this helper
		local child = playerScripts:WaitForChild(list[1], 15)

		if child then
			return (child:WaitForChild(list[2], 15))
		end

		return nil
	end

	for _, v11 in v7 do
		v8[v11] = "Roblox"
	end

	for _, v11 in Remap.FIXED do
		for _, v12 in v11 do
			for _, v13 in v12.free and {} or v12.keys do
				v8[v13] = v12.name
			end
		end
	end

	for _, v11 in v9 do
		local v12 = action(v11) -- inferred equivalent call

		for _, inputBinding in not v12 and {} or v12:GetChildren() do
			if not inputBinding:IsA("InputBinding") then
				continue
			end

			for _, v13 in {
				inputBinding.KeyCode,
				inputBinding.Up,
				inputBinding.Down,
				inputBinding.Left,
				inputBinding.Right
			} do
				if v13 == Enum.KeyCode.Unknown or v8[v13.Name] then
					continue
				end

				v8[v13.Name] = v11[2]
			end
		end
	end

	for _, v11 in { "Keyboard", "Gamepad" } do
		for _, v12 in Remap.controls(v11) do
			v3[v11][v12.id] = v12.default
			local inputBindings = {}

			for _, bind in v12.binds do
				local v13 = action(bind) -- inferred equivalent call
				local v14 = false

				for _, inputBinding in not v13 and {} or v13:GetChildren() do
					if inputBinding:IsA("InputBinding") and inputBinding.KeyCode.Name == v12.default then
						table.insert(inputBindings, inputBinding)
						v14 = true
						break
					end
				end

				if not v14 then
					warn(`[Settings] no {v12.default} binding on {bind[1]}.{bind[2]}: "{v12.name}" can't be changed there`)
				end
			end

			v6[v11][v12.id] = inputBindings
		end
	end

	v4 = true

	apply("Keyboard")
	apply("Gamepad")
end

function Remap.refuse(p: string, value: string, p2: string?)
	local v11 = controlOf(p, p2) -- inferred equivalent call

	if not v11 or value ~= v11.default then
		local v12 = wrongDevice(p, value) -- inferred equivalent call

		if v12 then
			return v12
		end

		local v13 = v8[value]

		if v13 then
			if v13 == "Roblox" then
				return "That key is Roblox's"
			end

			return `That's {v13}'s key, which can't change`
		end
	end

	local v12 = v3[p]
	local v13

	if v11 then
		v13 = v12[v11.id]
	end

	if v11 == nil or v13 == nil or v13 == value then
		return nil
	end

	for _, v14 in Remap.controls(p) do
		if v14 == v11 or v12[v14.id] ~= value or canShare(v14, v11) then
			continue
		end

		local v15 = v8[v13] ~= nil

		for _, v16 in Remap.controls(p) do
			if v16 == v11 or v16 == v14 or v12[v16.id] ~= v13 or canShare(v16, v14) then
				continue
			end

			v15 = true
		end

		if v15 then
			return `That's {v14.name}'s, and {Remap.label(v13)} can't go there`
		end
	end

	return nil
end

function Remap.set(p: string, p2: string, p3: string): boolean
	local v11 = controlOf(p, p2) -- inferred equivalent call

	if v11 == nil or Remap.refuse(p, p3, p2) then
		return false
	end

	local v12 = v3[p]
	local v13 = v12[p2]

	for _, v14 in Remap.controls(p) do
		if v14 == v11 or v12[v14.id] ~= p3 or canShare(v14, v11) then
			continue
		end

		v12[v14.id] = v13
	end

	v12[p2] = p3
	apply(p)
	return true
end

function Remap.save(p: string)
	local result = {}

	for _, v11 in Remap.controls(p) do
		local v12 = v3[p][v11.id]

		if v12 ~= v11.default then
			result[v11.id] = v12
		end
	end

	for k, v11 in v10[p] do
		for _, v12 in v11 do
			if result[k] ~= nil and result[v12] == nil then
				result[v12] = Remap.key(p, v12)
			end
		end
	end

	return result
end

local function fits(p: string, p2): boolean
	local controls = Remap.controls(p)

	for k, control in controls do
		local v11 = p2[control.id]

		if v11 == control.default then
			for i = k + 1, #controls do
				if p2[controls[i].id] == v11 and not canShare(control, controls[i]) then
					return false
				end
			end
		else
			if not keyCode(v11) then -- inferred equivalent call
				return false
			end

			if wrongDevice(p, v11) or v8[v11] then -- inferred equivalent call
				return false
			end

			for i = k + 1, #controls do
				if p2[controls[i].id] == v11 and not canShare(control, controls[i]) then
					return false
				end
			end

			continue
		end
	end

	return true
end

function Remap.load(p: string, p2)
	if type(p2) == "table" then
		local clone = table.clone(p2)

		for k, v11 in v10[p] do
			for _, v12 in v11 do
				if p2[k] ~= nil and p2[v12] == nil then
					clone[v12] = p2[k]
				end
			end
		end

		p2 = clone
	end

	local v11 = v3[p]
	local v12 = {}

	for _, v13 in Remap.controls(p) do
		v11[v13.id] = v13.default
		local v14 = p2 and p2[v13.id]
		local id = v13.id

		if type(v14) == "string" then
			if not keyCode(v14) then -- inferred equivalent call
				v14 = v13.default
			end
		else
			v14 = v13.default
		end

		v12[id] = v14
	end

	if fits(p, v12) then
		for k, v13 in v12 do
			v11[k] = v13
		end
	else
		for _, v13 in Remap.controls(p) do
			local v14 = p2 and p2[v13.id]

			if type(v14) ~= "string" or not keyCode(v14) or Remap.refuse(p, v14, v13.id) then -- inferred equivalent call
				continue
			end

			Remap.set(p, v13.id, v14)
		end
	end

	apply(p)
end

function Remap.showOn(instance, p: string)
	local text = instance:FindFirstChild("Text") or instance:FindFirstChild("Key")
	local glyph = instance:FindFirstChild("Glyph")
	local glyph2 = Remap.glyph(p)
	local visible

	if glyph2 == "" or glyph == nil then
		visible = false
	else
		visible = glyph:IsA("ImageLabel")
	end

	if visible then
		glyph.Image = glyph2
	end

	if glyph and glyph:IsA("GuiObject") then
		glyph.Visible = visible
	end

	if text and text:IsA("TextLabel") then
		text.Text = Remap.label(p)
		text.Visible = not visible
	end
end

local v11 = {
	Keyboard = {
		Curve = { Q = "CurveLeft", E = "CurveRight" },
		["Skill moves"] = { X = "SkillMiddle" },
		Dive = { Q = "DiveLeft", E = "Dive" },
		["High dive"] = { Q = "DiveLeft", E = "Dive" },
		["Low dive"] = { Z = "LowDiveLeft", C = "LowDiveRight" },
		["Drop ball"] = { Q = "Drop" },
		Smother = { X = "Smother" },
		["Simple high dive"] = { E = "SimpleHighDive" },
		["Simple medium dive"] = { F = "SimpleMediumDive" },
		["Simple low dive"] = { C = "SimpleLowDive" }
	},
	Gamepad = {
		Jump = { ButtonA = "KeeperJump" },
		Smother = { ButtonX = "KeeperSmother" },
		["Drop ball"] = { ButtonY = "KeeperDrop" }
	}
}

function Remap.showKeys(instance)
	local controls = instance:FindFirstChild("Controls")

	for _, childName in { "Keyboard", "Gamepad" } do
		local v12 = {}

		for _, v13 in Remap.controls(childName) do
			if not v12[v13.default] then
				v12[v13.default] = v13
			end
		end

		local folder = controls and controls:FindFirstChild(childName)

		for _, v13 in not folder and {} or folder:GetDescendants() do
			local keyCode2 = v13:GetAttribute("KeyCode")

			if not (type(keyCode2) == "string" and v13:GetAttribute("Fixed") ~= true) then
				continue
			end

			local v14 = v13:GetAttribute("DefaultKeyCode")

			if type(v14) ~= "string" then
				v13:SetAttribute("DefaultKeyCode", keyCode2)
				v14 = keyCode2
			end

			local v15 = v13:GetAttribute("Control")

			if type(v15) ~= "string" then
				local v16 = v13

				while v16 and v16.Parent ~= folder do
					v16 = v16.Parent
				end

				local v17

				if v16 then
					v17 = v11[childName][v16.Name]
				end

				if v17 then
					v15 = v17[v14]
				else
					v15 = nil
				end
			end

			local v16

			if type(v15) == "string" then
				for _, v17 in Remap.controls(childName) do
					if v17.id == v15 then
						v16 = v17
						break
					end
				end
			end

			local v17 = v16 or v12[v14]

			if not v17 then
				continue
			end

			local v18 = v3[childName][v17.id]

			if v18 ~= keyCode2 then
				v13:SetAttribute("KeyCode", v18)
			end

			Remap.showOn(v13, v18)
		end
	end

	local kickTools = instance:FindFirstChild("KickTools")

	for _, v12 in Remap.KEYBOARD do
		local child = v12.tool and kickTools and kickTools:FindFirstChild(v12.tool)
		local keyBadge = child and child:FindFirstChild("KeyBadge")
		local key = keyBadge and keyBadge:FindFirstChild("Key")

		if key and key:IsA("TextLabel") then
			key.Text = Remap.label(v3.Keyboard[v12.id])
		end
	end
end

return Remap