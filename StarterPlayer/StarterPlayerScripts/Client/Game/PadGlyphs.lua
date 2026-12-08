local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local v = { PlayStation = "PlayStationController", Xbox = "XboxController" }

local v2 = {
	ButtonA = true,
	ButtonB = true,
	ButtonX = true,
	ButtonY = true,
	ButtonL1 = true,
	ButtonR1 = true,
	ButtonL2 = true,
	ButtonR2 = true,
	ButtonL3 = true,
	ButtonR3 = true,
	ButtonStart = true,
	ButtonSelect = true,
	DPadUp = true,
	DPadDown = true,
	DPadLeft = true,
	DPadRight = true,
	Thumbstick1 = true,
	Thumbstick2 = true
}

local v3 = {
	PlayStation = {
		ButtonA = "ButtonCross",
		ButtonB = "ButtonCircle",
		ButtonX = "ButtonSquare",
		ButtonY = "ButtonTriangle",
		ButtonStart = "PS5/ButtonOptions",
		ButtonSelect = "PS5/ButtonTouchpad"
	},
	Xbox = {
		ButtonL1 = "ButtonLB",
		ButtonR1 = "ButtonRB",
		ButtonL2 = "ButtonLT",
		ButtonR2 = "ButtonRT",
		ButtonL3 = "ButtonLS",
		ButtonR3 = "ButtonRS"
	}
}

local PadGlyphs = {}

local function robloxString(p) -- 2 equivalent calls inferred from this helper
	local success, stringForKeyCode = pcall(UserInputService.GetStringForKeyCode, UserInputService, p)

	if success and type(stringForKeyCode) == "string" then
		return stringForKeyCode
	end

	return ""
end

local function robloxImage(p) -- 6 equivalent calls inferred from this helper
	local success, imageForKeyCode = pcall(UserInputService.GetImageForKeyCode, UserInputService, p)

	if success and type(imageForKeyCode) == "string" then
		return imageForKeyCode
	end

	return ""
end

function PadGlyphs.kind()
	local localPlayer = Players.LocalPlayer
	local padGlyphs

	if localPlayer then
		padGlyphs = localPlayer:GetAttribute("PadGlyphs")
	end

	if padGlyphs == "PlayStation" or padGlyphs == "Xbox" then
		return padGlyphs
	end

	if robloxString(Enum.KeyCode.ButtonA) == "ButtonCross" then -- inferred equivalent call
		return "PlayStation"
	end

	local v4 = robloxImage(Enum.KeyCode.ButtonA) -- inferred equivalent call

	if v4:find("PlayStationController", 1, true) then
		return "PlayStation"
	end

	if not v4:find("XboxController", 1, true) and robloxString(Enum.KeyCode.ButtonL1) ~= "ButtonLB" then -- inferred equivalent call
		return ""
	end

	return "Xbox"
end

function PadGlyphs.image(p)
	local name = p.Name

	if not (v2[name] or name:match("^Button") or name:match("^DPad") or name:match("^Thumbstick")) then
		return ""
	end

	local v4 = robloxImage(p) -- inferred equivalent call
	local kind = PadGlyphs.kind()
	local v5 = v[kind]

	if v5 == nil or v4:find(v5, 1, true) or not v2[name] then
		return v4
	end

	local v6 = v3[kind][name] or name

	if kind == "PlayStation" and robloxImage(Enum.KeyCode.ButtonStart):find("/PS4/", 1, true) then -- inferred equivalent call
		v6 = v6:gsub("^PS5/", "PS4/")
	end

	return "rbxasset://textures/ui/Controls/" .. v5 .. "/" .. v6 .. "@2x.png"
end

function PadGlyphs.signature()
	return PadGlyphs.kind() .. "|" .. robloxImage(Enum.KeyCode.ButtonA) .. "|" .. robloxImage(Enum.KeyCode.ButtonL1) .. "|" .. robloxImage(Enum.KeyCode.ButtonStart) -- inferred equivalent call
end

local v4 = {}
local v5 = false

function PadGlyphs.watch(callback)
	table.insert(v4, callback)

	if not v5 then
		v5 = true
		task.spawn(function()
			local v6 = PadGlyphs.signature()

			while #v4 > 0 do
				task.wait(0.5)
				local signature = PadGlyphs.signature()

				if signature == v6 then
					continue
				end

				v6 = signature

				for _, callback2 in table.clone(v4) do
					task.spawn(callback2)
				end
			end

			v5 = false
		end)
	end

	return function()
		local index = table.find(v4, callback)

		if index then
			table.remove(v4, index)
		end
	end
end

return PadGlyphs