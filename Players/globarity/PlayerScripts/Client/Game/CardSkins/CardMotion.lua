local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local CardMotion = {}

function CardMotion.quality(): string
	local success, result = pcall(function()
		return UserSettings().GameSettings.SavedQualityLevel
	end)

	if
		success and result ~= Enum.SavedQualitySetting.Automatic and result.Value <= 4
		or UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	then
		return "lite"
	end

	return "full"
end

local Linear = Enum.EasingStyle.Linear
local Sine = Enum.EasingStyle.Sine
local Quart = Enum.EasingStyle.Quart
local Quad = Enum.EasingStyle.Quad
local InOut = Enum.EasingDirection.InOut
local Out = Enum.EasingDirection.Out

local function num(image, attributeName: string, offset: number) -- 15 equivalent calls inferred from this helper
	local attribute = image:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else offset
end

local function still(folder)
	for _, image in folder:GetDescendants() do
		local motion = image:GetAttribute("Motion")

		if motion == nil then
			continue
		end

		if motion == "Hue" and image:IsA("ImageLabel") then
			image.ImageTransparency = 1
		elseif motion == "Spin" and image:IsA("ImageLabel") then
			image.Rotation = 0
		elseif motion == "Pulse" and image:IsA("ImageLabel") then
			image.ImageTransparency = 0.3
		elseif motion == "Twinkle" and image:IsA("ImageLabel") then
			image.ImageTransparency = 0
			local baseSize = image:GetAttribute("BaseSize")

			if typeof(baseSize) == "UDim2" then
				image.Size = baseSize
			end
		elseif
			(motion == "Ripple" or motion == "Rise" or motion == "Fall" or motion == "Star")
			and image:IsA("ImageLabel")
		then
			image.ImageTransparency = 1
		elseif motion == "Draw" then
			local uiGradient = image:FindFirstChildWhichIsA("UIGradient")

			if uiGradient then
				uiGradient.Offset = Vector2.new(0, 0.5)
			end
		elseif motion == "Shine" then
			local uiGradient = image:FindFirstChildWhichIsA("UIGradient")

			if uiGradient then
				uiGradient.Offset = Vector2.new(-1, 0)
			end
		elseif motion == "Rim" then
			local uiGradient = image:FindFirstChildWhichIsA("UIGradient")

			if uiGradient then
				uiGradient.Rotation = 35
			end
		end
	end
end

function CardMotion.play(folder, p: string?)
	local v = p or CardMotion.quality()
	local flag = true
	local tweens = {}
	local threads = {}

	local function run(instance, tweenInfo, goal) -- 13 equivalent calls inferred from this helper
		local tween = TweenService:Create(instance, tweenInfo, goal)
		table.insert(tweens, tween)
		tween:Play()
		return tween
	end

	local function after(p2: number, p3: number, fn)
		local v2 = (p3 - -p2 % p3) % p3

		if v2 < 0.02 then
			fn()
		else
			table.insert(threads, task.delay(v2, function()
				if flag then
					fn()
				end
			end))
		end
	end

	local function every(duration: number, fn) -- 2 equivalent calls inferred from this helper
		table.insert(threads, task.spawn(function()
			while flag do
				fn()
				task.wait(duration)
			end
		end))
	end

	if v ~= "off" then
		for _, image in folder:GetDescendants() do
			local motion = image:GetAttribute("Motion")

			if type(motion) ~= "string" then
				continue
			end

			local v2 = num(image, "Period", 4) -- inferred equivalent call
			local v3 = num(image, "Phase", 0) -- inferred equivalent call
			local lite = image:GetAttribute("Lite") == true

			if not (v ~= "rim" or motion == "Rim" or motion == "Shine") then
				continue
			end

			if
				v == "lite"
				and (motion == "Rise" or motion == "Fall" or motion == "Star" or motion == "Twinkle")
				and not lite
			then
				if image:IsA("ImageLabel") then
					image.ImageTransparency = 1
				end
			elseif motion == "Rim" then
				local uiGradient = image:FindFirstChildWhichIsA("UIGradient")

				if uiGradient then
					uiGradient.Rotation = 0
					run(uiGradient, TweenInfo.new(v2, Linear, InOut, -1), { Rotation = 360 }) -- inferred equivalent call
				end
			elseif motion == "Shine" then
				local uiGradient = image:FindFirstChildWhichIsA("UIGradient")

				if uiGradient then
					local tween = run(uiGradient, TweenInfo.new(v2 * num(image, "Sweep", 0.55), Sine, InOut), { -- inferred equivalent call
						Offset = Vector2.new(1, 0)
					})
					tween:Cancel()
					local function fn()
						uiGradient.Offset = Vector2.new(-1, 0)
						tween:Play()
					end

					every(v2, fn) -- inferred equivalent call
				end
			elseif motion == "Draw" then
				local uiGradient = image:FindFirstChildWhichIsA("UIGradient")

				if uiGradient then
					local tween = run(uiGradient, TweenInfo.new(v2 * num(image, "Draw", 0.55), Sine, InOut), { -- inferred equivalent call
						Offset = Vector2.new(0, 0.5)
					})
					tween:Cancel()
					local function fn()
						uiGradient.Offset = Vector2.new(0, -0.5)
						tween:Play()
					end

					every(v2, fn) -- inferred equivalent call
				end
			elseif image:IsA("ImageLabel") then
				if motion == "Spin" then
					image.Rotation = 0
					run(image, TweenInfo.new(v2, Linear, InOut, -1), { Rotation = 360 }) -- inferred equivalent call
				elseif motion == "Pulse" then
					local imageTransparency = num(image, "Low", 0.6) -- inferred equivalent call
					local imageTransparency2 = num(image, "High", 0) -- inferred equivalent call
					image.ImageTransparency = imageTransparency
					after(v3, v2, function()
						run(image, TweenInfo.new(v2 / 2, Sine, InOut, -1, true), { -- inferred equivalent call
							ImageTransparency = imageTransparency2
						})
					end)
				elseif motion == "Twinkle" or motion == "Star" then
					local size = image.Size

					if motion == "Star" then
						local v4 = num(image, "Size", size.X.Offset) -- inferred equivalent call
						size = UDim2.fromOffset(v4, v4)
					end

					if image:GetAttribute("BaseSize") == nil then
						image:SetAttribute("BaseSize", size)
					end

					image.Size = UDim2.fromOffset(
						size.X.Offset * (motion == "Star" and 0.15 or 0.3),
						size.Y.Offset * (motion == "Star" and 0.15 or 0.3)
					)
					image.ImageTransparency = 1
					after(v3, v2, function()
						run(image, TweenInfo.new(v2 / 2, Sine, InOut, -1, true), { -- inferred equivalent call
							Size = size,
							ImageTransparency = 0
						})
					end)
				elseif motion == "Ripple" then
					local v4 = num(image, "Base", image.Size.X.Offset) -- inferred equivalent call
					local v5 = num(image, "From", 0.3) * v4 -- inferred equivalent call
					local v6 = num(image, "To", 2.4) * v4 -- inferred equivalent call

					image.Size = UDim2.fromOffset(v5, v5)
					image.ImageTransparency = 1
					after(v3, v2, function()
						image.ImageTransparency = 0.1
						run(image, TweenInfo.new(v2, Quad, Out, -1), { -- inferred equivalent call
							Size = UDim2.fromOffset(v6, v6),
							ImageTransparency = 1
						})
					end)
				elseif motion == "Rise" or motion == "Fall" then
					local v4 = num(image, "X0", 0) -- inferred equivalent call
					local v5 = num(image, "Y0", 0) -- inferred equivalent call
					local v6 = num(image, "X1", 0) -- inferred equivalent call
					local v7 = num(image, "Y1", 0) -- inferred equivalent call
					image.Position = UDim2.fromOffset(v4, v5)
					image.Rotation = 0
					image.ImageTransparency = 1
					after(v3, v2, function()
						run(image, TweenInfo.new(v2, Linear, InOut, -1), { -- inferred equivalent call
							Position = UDim2.fromOffset(v6, v7)
						})
						local rotation = num(image, "Spin", 0) -- inferred equivalent call

						if rotation ~= 0 then
							run(image, TweenInfo.new(v2, Linear, InOut, -1), { Rotation = rotation }) -- inferred equivalent call
						end

						local v8

						if motion == "Fall" then
							v8 = Quart
						else
							v8 = Sine
						end

						run(image, TweenInfo.new(v2 / 2, v8, Out, -1, true), { -- inferred equivalent call
							ImageTransparency = 0
						})
					end)
				elseif motion == "Hue" and image.Name == "Art120" then
					local art240 = image.Parent and image.Parent:FindFirstChild("Art240")

					if art240 and art240:IsA("ImageLabel") then
						local tween = run(image, TweenInfo.new(3, Linear), { ImageTransparency = 0 }) -- inferred equivalent call
						local tween2 = run(art240, TweenInfo.new(3, Linear), { -- inferred equivalent call
							ImageTransparency = 0
						})
						local tween3 = run(art240, TweenInfo.new(3, Linear), { -- inferred equivalent call
							ImageTransparency = 1
						})
						tween:Cancel()
						tween2:Cancel()
						tween3:Cancel()

						table.insert(threads, task.spawn(function()
							while flag do
								image.ImageTransparency = 1
								art240.ImageTransparency = 1
								tween:Play()
								task.wait(3)

								if not flag then
									break
								end

								tween2:Play()
								task.wait(3)

								if not flag then
									break
								end

								image.ImageTransparency = 1
								tween3:Play()
								task.wait(3)
							end
						end))
					end
				end
			end
		end
	end

	local ancestryChangedConnection = nil
	local function stop()
		if not flag then
			return
		end

		flag = false

		if ancestryChangedConnection then
			ancestryChangedConnection:Disconnect()
		end

		for _, v2 in tweens do
			v2:Cancel()
		end

		for _, v2 in threads do
			pcall(task.cancel, v2)
		end

		table.clear(tweens)
		still(folder)
	end
	ancestryChangedConnection = folder.AncestryChanged:Connect(function()
		if not folder:IsDescendantOf(game) then
			stop()
		end
	end)
	return stop
end

function CardMotion.still(p)
	still(p)
end

return CardMotion