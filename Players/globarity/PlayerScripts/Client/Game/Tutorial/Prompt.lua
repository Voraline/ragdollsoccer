local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Keys = require((script.Parent:WaitForChild("Keys")))

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFF9EB")

local Prompt = {}

local v = nil
local v2 = nil
local v3 = {}
local v4 = nil
local count = 0
local v5 = nil
local v6 = nil

local function hideSettingsButton()
	if v6 then
		return
	end

	if v5 == nil then
		local topbarPlus = script.Parent.Parent.Parent:FindFirstChild("TopbarPlus")
		local success, result = pcall(function()
			return require(topbarPlus)
		end)

		v5 = success and result or false
	end

	local v7 = v5 and v5.getIcon("Settings")

	if v7 and v7.isEnabled ~= false then
		if v7.isSelected then
			v7:deselect()
		end

		v7:setEnabled(false)
		v6 = v7
	end
end

local function showSettingsButton()
	local v7 = v6
	v6 = nil

	if v7 then
		v7:setEnabled(true)
	end
end

local function ui()
	if v and v.Parent then
		return v
	end

	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameUI", 10)
	local tutorial = gameUI and gameUI:FindFirstChild("Tutorial")

	if tutorial and tutorial:IsA("Frame") then
		v = tutorial
		return tutorial
	end

	warn("[Tutorial] GameUI has no Tutorial frame (code/tutorial/BuildTutorialUI.luau builds it)")
	return nil
end

local function clearPulses() -- 3 equivalent calls inferred from this helper
	for _, v7 in v3 do
		v7:Destroy()
	end

	table.clear(v3)
end

local function pulse(value)
	local guiObject

	if value.Name == "Stick" then
		guiObject = value:FindFirstChild("Ring")
	end

	if guiObject then
		if not guiObject:IsA("GuiObject") then
			guiObject = value
		end
	else
		guiObject = value
	end

	local v7

	if guiObject == value then
		v7 = guiObject.AbsoluteSize.Y * 0.08
	else
		v7 = guiObject.AbsoluteSize.Y * 0.03
	end

	local tutorialPulse = Instance.new("UIStroke")
	tutorialPulse.Name = "TutorialPulse"
	tutorialPulse.Color = color
	tutorialPulse.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	tutorialPulse.Thickness = 2
	tutorialPulse.Parent = guiObject
	TweenService:Create(
		tutorialPulse,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Thickness = math.max(4, v7), Transparency = 0.5 }
	):Play()
	table.insert(v3, tutorialPulse)
end

local function touchCopy(look)
	local clone = look:Clone()

	for _, luaSourceContainer in clone:GetDescendants() do
		if
			luaSourceContainer:IsA("LuaSourceContainer")
			or luaSourceContainer.Name == "TutorialPulse"
			or luaSourceContainer.Name == "Cooldown"
		then
			luaSourceContainer:Destroy()
		end
	end

	if clone:IsA("GuiButton") then
		clone.Active = false
		clone.AutoButtonColor = false
		clone.Selectable = false
	end

	clone.AnchorPoint = Vector2.zero
	clone.Position = UDim2.fromScale(0, 0)
	clone.Size = UDim2.fromScale(1, 1)
	clone.Visible = true
	local uiScale = clone:FindFirstChildOfClass("UIScale")

	if uiScale then
		uiScale.Scale = 1
	end

	local knob

	if clone.Name == "Stick" then
		knob = clone:FindFirstChild("Knob")
	end

	if knob and knob:IsA("GuiObject") then
		knob.Position = UDim2.fromScale(0.5, 0.3)
	end

	if not clone:FindFirstChildOfClass("UIAspectRatioConstraint") then
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.Parent = clone
	end

	return clone
end

local function keyBadge(key, value: string)
	local clone = key:Clone()
	local text = clone:FindFirstChild("Text")
	local glyph = clone:FindFirstChild("Glyph")
	local glyph2 = Keys.glyph(value)

	if glyph2 == "" then
		local label = Keys.label(value)
		text.Text = label
		local shape = clone:FindFirstChild("Shape")

		if #label > 1 and shape and shape:IsA("UIAspectRatioConstraint") then
			shape.AspectRatio = 1.6
		end

		return clone
	end

	glyph.Image = glyph2
	glyph.Visible = true
	text.Visible = false
	return clone
end

function Prompt.fill(parent, items, flag: boolean?)
	local v7 = ui()
	local templates = v7 and v7:FindFirstChild("Templates")

	for _, guiObject in parent:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	if not templates then
		return 0
	end

	local device = Keys.device()

	local v8 = {}

	for _, item in items do
		if item:upper() == item then
			table.insert(v8, { kind = "word", value = item })
		elseif device == "Touch" then
			local touchButton = Keys.touchButton(item)

			if touchButton then
				table.insert(v8, {
					kind = "touch",
					value = touchButton,
					look = Keys.touchLook(item, touchButton)
				})
			end
		else
			for _, v9 in Keys.keys(item, device) or {} do
				table.insert(v8, { kind = "key", value = v9 })
			end
		end
	end

	local v9 = {}

	for k, v10 in v8 do
		if v10.kind == "word" then
			local v11 = false

			for i = k + 1, #v8 do
				v11 = v11 or v8[i].kind ~= "word"
			end

			local v12 = false

			for _, v13 in v9 do
				v12 = v12 or v13.kind ~= "word"
			end

			if not v11 or (v10.value == "THEN" or v10.value == "OR") and not v12 then
				continue
			end
		end

		table.insert(v9, v10)
	end

	local count2 = 0
	local total = 0

	for _, v10 in v9 do
		count2 += 1
		local v11

		if v10.kind == "word" then
			v11 = templates:FindFirstChild("Word"):Clone()
			v11.Text = v10.value

			total += 0.9
		elseif v10.kind == "touch" then
			v11 = touchCopy(v10.look or v10.value)

			if flag then
				pulse(v10.value)
			end

			total += 1
		else
			v11 = keyBadge(templates:FindFirstChild("Key"), v10.value)
			total += #Keys.label(v10.value) > 1 and Keys.glyph(v10.value) == "" and 1.6 or 1
		end

		v11.LayoutOrder = count2

		v11.Visible = true
		v11.Parent = parent
	end

	return total
end

local v7 = {}
local function builtHeight(p) -- 2 equivalent calls inferred from this helper
	local v8 = v7[p]

	if not v8 then
		v8 = p.Size.Y.Scale
		v7[p] = v8
	end

	return v8
end

local v8 = nil
task.spawn(function()
	local success, result = pcall(function()
		return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
	end)
	v8 = success and result or v8
end)

local function textHeight(instruction, text: string, size: number, width: number)
	if v8 and instruction.AutoLocalize then
		local success, result = pcall(function()
			return v8:Translate(instruction, text)
		end)

		if success and type(result) == "string" and result ~= "" then
			text = result
		end
	end

	local success, result = pcall(function()
		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Text = text
		getTextBoundsParams.Font = instruction.FontFace
		getTextBoundsParams.Size = size
		getTextBoundsParams.Width = width
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)

	if success then
		return result.Y
	end

	return TextService:GetTextSize(text, size, Enum.Font.GothamBold, Vector2.new(width, 100000)).Y
end

local count2 = 0

local function fitText(instance, p, text: string, p2: number)
	local body = instance:FindFirstChild("Body")
	local instruction = body:FindFirstChild("Instruction")
	count2 += 1
	local v9 = count2
	local v10 = math.max(0.2, 0.97 - p2)
	local v11 = builtHeight(instruction) -- inferred equivalent call
	local absoluteSize = body.AbsoluteSize
	local v12 = true

	if absoluteSize.X > 0 and absoluteSize.Y > 0 then
		local v13 = textHeight(
			instruction,
			text,
			math.max(1, (math.floor(0.24 * absoluteSize.Y))),
			v10 * absoluteSize.X
		) / absoluteSize.Y * 1.06

		if v11 < v13 then
			v11 = math.min(0.88, v13)
			v12 = v13 <= 0.88
		end
	end

	if v9 ~= count2 or v2 ~= p then
		return true
	end

	instruction.Position = UDim2.fromScale(p2, instruction.Position.Y.Scale)
	instruction.Size = UDim2.fromScale(v10, v11)
	instruction.Text = text
	return v12
end

local function textLeft(keys) -- 4 equivalent calls inferred from this helper
	return keys.Position.X.Scale + (not (keys.Visible and keys.Size.X.Scale > 0) and 0 or keys.Size.X.Scale + 0.03)
end

local function layout(instance, p)
	local body = instance:FindFirstChild("Body")
	local keys = body:FindFirstChild("Keys")
	clearPulses() -- inferred equivalent call
	local fill = Prompt.fill(keys, p.keys, true)
	local count3 = 0

	for _, guiObject in keys:GetChildren() do
		if guiObject:IsA("GuiObject") then
			count3 += 1
		end
	end

	local uiListLayout = keys:FindFirstChildOfClass("UIListLayout")
	local v9 = not uiListLayout and 0 or uiListLayout.Padding.Scale
	local absoluteSize = body.AbsoluteSize
	local v10 = builtHeight(keys) -- inferred equivalent call

	local function keysWidth(p2: number) -- 2 equivalent calls inferred from this helper
		if fill <= 0 then
			return 0
		end

		return (not (absoluteSize.X > 0) and 0.1 or p2 * absoluteSize.Y / absoluteSize.X) * fill / math.max(0.5, 1 - v9 * math.max(0, count3 - 1))
	end

	local function place(p2: number) -- 2 equivalent calls inferred from this helper
		keys.Size = UDim2.fromScale(keysWidth(p2), p2) -- inferred equivalent call
		keys.Visible = fill > 0
	end

	local v11 = keysWidth(v10) -- inferred equivalent call
	local v12

	if v11 > 0.46 then
		v12 = math.max(v10 * 0.7, v10 * 0.46 / v11)
	else
		v12 = v10
	end

	place(v12) -- inferred equivalent call

	if not fitText(instance, p, p.text, textLeft(keys)) and v10 * 0.7 < v12 and v2 == p then -- inferred equivalent call
		place(v10 * 0.7) -- inferred equivalent call
		fitText(instance, p, p.text, textLeft(keys)) -- inferred equivalent call
	end
end

function Prompt.show(step2: number, total: number, text: string, options)
	local v9 = ui()

	if not v9 then
		return
	end

	local done = v9:FindFirstChild("Done")

	if done and done:IsA("GuiObject") then
		done.Visible = false
	end

	local v10 = v2

	if
		v10
		and v9.Visible
		and v10.step == step2
		and v10.total == total
		and v10.text == text
		and table.concat(v10.keys, " ") == table.concat(options or {}, " ")
	then
		return
	end

	local v11 = {
		step = step2,
		total = total,
		text = text,
		keys = options or {}
	}
	v2 = v11
	local header = v9:FindFirstChild("Header")
	local step = header:FindFirstChild("Step")
	step.Text = not (step2 > 0) and "ALMOST DONE" or `STEP {step2} OF {total}`

	for _, frame in header:FindFirstChild("Progress"):GetChildren() do
		local v12 = tonumber(frame.Name:match("^Segment(%d+)$"))

		if not (v12 and frame:IsA("Frame")) then
			continue
		end

		frame.Visible = v12 <= total
		local v13 = step2 <= 0 or v12 <= step2
		local backgroundColor = if v13 then color else color2
		frame.BackgroundColor3 = backgroundColor
		frame.BackgroundTransparency = v13 and 0 or 0.75
	end

	v9.Visible = true
	pcall(hideSettingsButton)

	task.defer(function()
		if v2 == v11 then
			layout(v9, v11)
		end
	end)

	if not v4 then
		v4 = Keys.onDeviceChanged(function()
			local v12 = v2

			if v12 and v then
				layout(v, v12)
			end
		end)
	end

	local scale = v9:FindFirstChild("Scale")

	if scale and scale:IsA("UIScale") then
		scale.Scale = 0.92
		TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end
end

function Prompt.nudge(p: string?)
	local v9 = ui()
	local v10 = v2

	if not (v9 and v10) then
		return
	end

	local scale = v9:FindFirstChild("Scale")

	if scale and scale:IsA("UIScale") then
		scale.Scale = 1.07
		TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
	end

	local body = v9:FindFirstChild("Body")
	local instruction = body and body:FindFirstChild("Instruction")
	local keys = body and body:FindFirstChild("Keys")

	if p and instruction and instruction:IsA("TextLabel") and keys and keys:IsA("Frame") then
		count += 1
		local v11 = count

		task.spawn(fitText, v9, v10, p, textLeft(keys)) -- inferred equivalent call
		task.delay(3, function()
			if v11 == count and v2 == v10 then
				fitText(v9, v10, v10.text, textLeft(keys)) -- inferred equivalent call
			end
		end)
	end
end

local function playDone()
	local uiSounds = script.Parent.Parent:FindFirstChild("UISounds")

	if uiSounds and uiSounds:IsA("ModuleScript") then
		local success, result = pcall(require, uiSounds)

		if success and type(result) == "table" and type(result.play) == "function" then
			pcall(result.play, "Reward")
		end
	end
end

function Prompt.done()
	local v9 = ui()
	local done = v9 and v9:FindFirstChild("Done")
	clearPulses() -- inferred equivalent call
	playDone()

	if done and done:IsA("GuiObject") then
		done.Visible = true
		task.wait(2)
	end
end

function Prompt.hide()
	v2 = nil
	clearPulses() -- inferred equivalent call
	pcall(showSettingsButton)

	if v4 then
		v4()
		v4 = nil
	end

	local v9 = ui()

	if v9 then
		v9.Visible = false
		local done = v9:FindFirstChild("Done")

		if done and done:IsA("GuiObject") then
			done.Visible = false
		end
	end
end

return Prompt