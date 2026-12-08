local RunService = game:GetService("RunService")

local LowPerf = script.Parent.Parent:FindFirstChild("LowPerf")
local module

if LowPerf and LowPerf:IsA("ModuleScript") then
	module = require(LowPerf)
else
	module = nil
end

local v = {}

local color = Color3.fromRGB(23, 21, 18)
local color2 = Color3.new(1, 1, 1)

v.STYLES = { "Gold", "Ocean" }

local function sample(list, p: number)
	local count = #list
	local v2 = p % 1 * count
	local v3 = math.floor(v2)
	return list[v3 % count + 1]:Lerp(list[(v3 + 1) % count + 1], v2 - v3)
end

local function flow(palette, loops: number, p: number)
	local count = #palette
	local v2 = p + loops
	local colorSequenceKeypoints = { ColorSequenceKeypoint.new(0, sample(palette, p)) }
	local v3 = math.floor(p * count) + 1

	while v3 / count < v2 do
		local v4 = (v3 / count - p) / loops

		if v4 > 0.002 and v4 < 0.998 then
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(v4, palette[v3 % count + 1]))
		end

		v3 += 1
	end

	table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, sample(palette, v2)))
	return ColorSequence.new(colorSequenceKeypoints)
end

local function blink(p: number, period: number, at: number, on: number) -- 1 equivalent call inferred from this helper
	local v2 = (p - at) % period / (period * on)

	if v2 >= 1 then
		return 0, -1
	end

	return math.sin(3.141592653589793 * v2), v2
end

local function smooth(value: number) -- 1 equivalent call inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - v2 * 2)
end

local function hexes(items)
	local colors = {}

	for _, item in items do
		table.insert(colors, Color3.fromHex(item))
	end

	return colors
end

local function keys(items)
	local colorSequenceKeypoints = {}

	for _, item in items do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(item[1], Color3.fromHex(item[2])))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

local function alphas(items)
	local numberSequenceKeypoints = {}

	for _, item in items do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local v2 = {
	Gold = {
		fixed = keys({
			{ 0, "FFF6C2" },
			{ 0.42, "FFD84D" },
			{ 0.78, "F4AE17" },
			{ 1, "DE930B" }
		}),
		rotation = 90,
		ink = color,
		gloss = 0.35,
		shine = { period = 3, at = 0.2, time = 0.75 },
		sparkle = Color3.fromHex("FFFBEA"),
		sparks = {
			{
				x = 0.95,
				y = 0.08,
				size = 0.6,
				period = 1.5,
				at = 0.95,
				on = 0.5
			},
			{
				x = 0.04,
				y = 0.9,
				size = 0.5,
				period = 1.5,
				at = 0.2,
				on = 0.5
			},
			{
				x = 0.78,
				y = 0.9,
				size = 0.34,
				period = 3,
				at = 2.1,
				on = 0.25
			}
		}
	},
	Ocean = {
		palette = hexes({
			"2BFFAC",
			"22E8C8",
			"2FD0F0",
			"4AA8FF",
			"3F6FFF",
			"4AA8FF",
			"2FD0F0",
			"22E8C8"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = color,
		gloss = 0.55,
		sparkle = color2,
		sparks = {
			{
				x = 0.94,
				y = 0.12,
				size = 0.56,
				period = 1.5,
				at = 0,
				on = 0.55
			},
			{
				x = 0.71,
				y = 0.86,
				size = 0.42,
				period = 1.5,
				at = 0.75,
				on = 0.55
			},
			{
				x = 0.05,
				y = 0.1,
				size = 0.44,
				period = 3,
				at = 1.2,
				on = 0.3
			},
			{
				x = 0.84,
				y = 0.5,
				size = 0.3,
				period = 3,
				at = 2.3,
				on = 0.3
			}
		}
	},
	Ruby = {
		palette = hexes({
			"FF6A5C",
			"FF3550",
			"E8143C",
			"B80D34",
			"8C0A2C",
			"B80D34",
			"E8143C",
			"FF3550"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = Color3.fromHex("FFF9EB"),
		gloss = 0.4,
		shine = { period = 3, at = 1.4, time = 0.75 },
		sparkle = color2,
		sparks = {
			{
				x = 0.94,
				y = 0.1,
				size = 0.56,
				period = 1.5,
				at = 0.4,
				on = 0.55
			},
			{
				x = 0.06,
				y = 0.88,
				size = 0.44,
				period = 1.5,
				at = 1.1,
				on = 0.55
			},
			{
				x = 0.78,
				y = 0.92,
				size = 0.34,
				period = 3,
				at = 2.2,
				on = 0.3
			}
		}
	},
	Celeste = {
		palette = hexes({
			"F4FAFF",
			"CFE8FF",
			"9ACFF5",
			"6CB4EE",
			"4F9BDE",
			"6CB4EE",
			"9ACFF5",
			"CFE8FF"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = color,
		gloss = 0.5,
		shine = { period = 3, at = 0.6, time = 0.75 },
		sparkle = Color3.fromHex("FFD84D"),
		sparks = {
			{
				x = 0.95,
				y = 0.12,
				size = 0.56,
				period = 1.5,
				at = 0.15,
				on = 0.55
			},
			{
				x = 0.05,
				y = 0.88,
				size = 0.44,
				period = 1.5,
				at = 0.9,
				on = 0.55
			},
			{
				x = 0.72,
				y = 0.9,
				size = 0.34,
				period = 3,
				at = 1.9,
				on = 0.3
			}
		}
	},
	Violet = {
		palette = hexes({
			"FF4FB8",
			"E040E8",
			"B144FF",
			"7A4DFF",
			"4F6BFF",
			"7A4DFF",
			"B144FF",
			"E040E8"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = Color3.fromHex("FFF9EB"),
		gloss = 0.4,
		shine = { period = 3, at = 2.2, time = 0.75 },
		sparkle = color2,
		sparks = {
			{
				x = 0.95,
				y = 0.12,
				size = 0.56,
				period = 1.5,
				at = 0.6,
				on = 0.55
			},
			{
				x = 0.05,
				y = 0.86,
				size = 0.44,
				period = 1.5,
				at = 1.3,
				on = 0.55
			},
			{
				x = 0.62,
				y = 0.9,
				size = 0.34,
				period = 3,
				at = 0.4,
				on = 0.3
			}
		}
	},
	Sunset = {
		palette = hexes({
			"FFE45C",
			"FFC247",
			"FF9A4D",
			"FF6F61",
			"FF5F8F",
			"FF6F61",
			"FF9A4D",
			"FFC247"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = color,
		gloss = 0.5,
		shine = { period = 3, at = 1.8, time = 0.75 },
		sparkle = color2,
		sparks = {
			{
				x = 0.94,
				y = 0.88,
				size = 0.5,
				period = 1.5,
				at = 0.2,
				on = 0.55
			},
			{
				x = 0.04,
				y = 0.12,
				size = 0.44,
				period = 1.5,
				at = 0.95,
				on = 0.55
			},
			{
				x = 0.7,
				y = 0.1,
				size = 0.34,
				period = 3,
				at = 1.7,
				on = 0.3
			}
		}
	},
	Lime = {
		palette = hexes({
			"F2FF5C",
			"C6FF3D",
			"7CF25E",
			"2BFFAC",
			"22E8C8",
			"2BFFAC",
			"7CF25E",
			"C6FF3D"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = color,
		gloss = 0.55,
		shine = { period = 3, at = 0.8, time = 0.75 },
		sparkle = color2,
		sparks = {
			{
				x = 0.95,
				y = 0.1,
				size = 0.56,
				period = 1.5,
				at = 1,
				on = 0.55
			},
			{
				x = 0.06,
				y = 0.9,
				size = 0.44,
				period = 1.5,
				at = 0.3,
				on = 0.55
			},
			{
				x = 0.8,
				y = 0.88,
				size = 0.3,
				period = 3,
				at = 2.5,
				on = 0.3
			}
		}
	},
	Onyx = {
		palette = hexes({
			"08080A",
			"121216",
			"1E1E25",
			"2E2E38",
			"474753",
			"2E2E38",
			"1E1E25",
			"121216"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = Color3.fromHex("FFF9EB"),
		gloss = 0.3,
		shine = { period = 3, at = 1, time = 0.75 },
		sparkle = color2,
		sparks = {
			{
				x = 0.95,
				y = 0.1,
				size = 0.56,
				period = 1.5,
				at = 0.3,
				on = 0.55
			},
			{
				x = 0.05,
				y = 0.88,
				size = 0.44,
				period = 1.5,
				at = 1.05,
				on = 0.55
			},
			{
				x = 0.76,
				y = 0.9,
				size = 0.34,
				period = 3,
				at = 2,
				on = 0.3
			}
		}
	},
	Holo = {
		palette = hexes({
			"FF9AD5",
			"E9A3F2",
			"C7AEFF",
			"A9C6FF",
			"92E4F0",
			"A9C6FF",
			"C7AEFF",
			"E9A3F2"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = color,
		gloss = 0,
		sparkle = color2,
		sparks = {
			{
				x = 0.6,
				y = 0.14,
				size = 0.36,
				period = 1.5,
				at = 0.35,
				on = 0.55
			},
			{
				x = 0.97,
				y = 0.12,
				size = 0.44,
				period = 1.5,
				at = 1.1,
				on = 0.55
			},
			{
				x = 0.42,
				y = 0.78,
				size = 0.26,
				period = 3,
				at = 2.1,
				on = 0.3
			},
			{
				x = 0.29,
				y = 0.9,
				size = 0.22,
				period = 3,
				at = 0.8,
				on = 0.3
			}
		}
	},
	Pitch = {
		palette = hexes({
			"08572E",
			"0B7F43",
			"129A50",
			"18AE5E",
			"3FD07A",
			"18AE5E",
			"129A50",
			"0B7F43"
		}),
		loops = 0.6,
		speed = -1 / 3,
		rotation = 18,
		ink = Color3.fromHex("FFF9EB"),
		gloss = 0.4,
		shine = { period = 3, at = 2.6, time = 0.75 },
		sparkle = color2,
		sparks = {
			{
				x = 0.95,
				y = 0.12,
				size = 0.56,
				period = 1.5,
				at = 0.5,
				on = 0.55
			},
			{
				x = 0.33,
				y = 0.86,
				size = 0.4,
				period = 1.5,
				at = 1.2,
				on = 0.55
			},
			{
				x = 0.04,
				y = 0.86,
				size = 0.3,
				period = 3,
				at = 2,
				on = 0.3
			}
		}
	}
}

local function image(sparkles, name: string, image2: string, p: number, zIndex: number)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image2
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(1, p)
	imageLabel.ZIndex = zIndex
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = imageLabel
	local pop = Instance.new("UIScale")
	pop.Name = "Pop"
	pop.Scale = 0
	pop.Parent = imageLabel
	imageLabel.Parent = sparkles
	return imageLabel, pop
end

function v.apply(parent, style: string?, p)
	if not (style and v2[style]) then
		style = v.STYLES[1]
	end

	local v3 = v2[style]
	local v4 = not (p and p.spark) and 1 or p.spark
	local v5 = not (p and p.gloss) and 1 or p.gloss
	local v6 = {}

	local fill = parent:FindFirstChild("Fill") or parent
	local v7 = fill:FindFirstChildOfClass("UIGradient")

	if not v7 then
		v7 = Instance.new("UIGradient")
		v7.Parent = fill
		table.insert(v6, v7)
	end

	fill.BackgroundColor3 = color2
	v7.Rotation = v3.rotation
	v7.Offset = Vector2.zero
	v7.Transparency = NumberSequence.new(0)

	if v3.fixed then
		v7.Color = v3.fixed
	end

	local content = fill:FindFirstChild("Content")
	local icon = content and content:FindFirstChild("Icon")
	local label = content and content:FindFirstChild("Label")

	if icon and icon:IsA("ImageLabel") then
		icon.ImageColor3 = v3.ink
	end

	if label and label:IsA("TextLabel") then
		label.TextColor3 = v3.ink
	end

	local zIndex = fill.ZIndex

	local layerCollector = parent:FindFirstAncestorWhichIsA("LayerCollector")
	local zIndex2

	if
		layerCollector
		and layerCollector:IsA("ScreenGui")
		and layerCollector.ZIndexBehavior == Enum.ZIndexBehavior.Global
	then
		zIndex2 = zIndex
	else
		zIndex2 = zIndex - 1
	end

	local gloss = Instance.new("Frame")
	gloss.Name = "Gloss"
	gloss.BackgroundColor3 = color2
	gloss.BorderSizePixel = 0
	gloss.Size = UDim2.fromScale(1, 0.5)
	gloss.ZIndex = zIndex2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Transparency = alphas({
		{ 0, 1 - v3.gloss * v5 },
		{ 1, 1 }
	})
	uiGradient.Parent = gloss
	gloss.Parent = fill
	table.insert(v6, gloss)
	local uiGradient2

	if v3.shine then
		local shine = Instance.new("Frame")
		shine.Name = "Shine"
		shine.BackgroundColor3 = color2
		shine.BorderSizePixel = 0
		shine.Size = UDim2.fromScale(1, 1)
		shine.ZIndex = zIndex2
		uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 20
		uiGradient2.Transparency = alphas({
			{ 0, 1 },
			{ 0.34, 1 },
			{ 0.38, 0.55 },
			{ 0.41, 1 },
			{ 0.45, 1 },
			{ 0.5, 0.15 },
			{ 0.58, 1 },
			{ 1, 1 }
		})

		uiGradient2.Offset = Vector2.new(-1, 0)
		uiGradient2.Parent = shine
		shine.Parent = fill
		table.insert(v6, shine)
	else
		uiGradient2 = nil
	end

	local sparkles = Instance.new("Frame")
	sparkles.Name = "Sparkles"
	sparkles.BackgroundTransparency = 1
	sparkles.Size = UDim2.fromScale(1, 1)
	sparkles.ZIndex = zIndex + 3
	sparkles.Parent = parent
	table.insert(v6, sparkles)

	local v8 = {}

	for k, spark in v3.sparks do
		local img, pop = image(sparkles, "Sparkle" .. k, "rbxassetid://97704528617956", spark.size * v4, zIndex + 3)
		img.Position = UDim2.fromScale(spark.x, spark.y)
		img.ImageColor3 = v3.sparkle
		table.insert(v8, { img = img, pop = pop, spark = spark })
	end

	local function step(p2: number)
		if v3.palette then
			v7.Color = flow(v3.palette, v3.loops or 1, (v3.speed or 0) * p2)
		end

		for _, v9 in v8 do
			local spark = v9.spark
			local scale, v10 = blink(p2, spark.period, spark.at, spark.on) -- inferred equivalent call
			v9.pop.Scale = scale
			v9.img.Visible = scale > 0.001

			if v10 >= 0 then
				v9.img.Rotation = 90 * v10
			end
		end

		if uiGradient2 and v3.shine then
			local shine = v3.shine
			local v9 = (p2 - shine.at) % shine.period / shine.time
			local v10 = uiGradient2
			local v11

			if v9 < 1 then
				v11 = smooth(v9) * 2 + -1 -- inferred equivalent call
			else
				v11 = -1
			end

			v10.Offset = Vector2.new(v11, 0)
		end
	end

	step(0)
	return {
		style = style,
		step = step,
		destroy = function()
			for _, v9 in v6 do
				v9:Destroy()
			end

			table.clear(v6)
		end
	}
end

function v.start(data, p: string?)
	local v3 = v.apply(data, p)
	local v4 = false
	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		if module and module.on() then
			if not v4 then
				v4 = true
				v3.step(0)
			end
		else
			v4 = false

			if data.Visible and data.AbsolutePosition.X + data.AbsoluteSize.X > 0 then
				v3.step(os.clock())
			end
		end
	end)
	return function()
		heartbeatConnection:Disconnect()
		v3.destroy()
	end
end

return table.freeze(v)