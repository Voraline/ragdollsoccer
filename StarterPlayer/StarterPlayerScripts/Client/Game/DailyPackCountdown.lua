local CollectionService = game:GetService("CollectionService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local DailyPack = require((Game:WaitForChild("DailyPack")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("2bffac")

local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function english()
	local serverTimeNow = workspace:GetServerTimeNow()
	local today, v = DailyPack.today(serverTimeNow)

	if LocalPlayer:GetAttribute(DailyPack.DAY) ~= today then
		return "READY", true
	end

	local v2 = math.max(1, (math.ceil(v - serverTimeNow)))
	local v3 = v2 // 3600
	local v4 = v2 % 3600 // 60
	local v5 = v2 % 60

	if v3 > 0 then
		return string.format("READY IN %dH %dM %dS", v3, v4, v5), false
	end

	if v4 > 0 then
		return string.format("READY IN %dM %dS", v4, v5), false
	end

	return string.format("READY IN %dS", v5), false
end

local function untag(folder)
	for _, tag in CollectionService:GetTags(folder) do
		CollectionService:RemoveTag(folder, tag)
	end

	for _, instance in folder:GetDescendants() do
		for _, tag in CollectionService:GetTags(instance) do
			CollectionService:RemoveTag(instance, tag)
		end
	end
end

local function findZone(packZones)
	local zone = packZones:FindFirstChild(DailyPack.ZONE)

	while not zone do
		packZones.ChildAdded:Wait()
		zone = packZones:FindFirstChild(DailyPack.ZONE)
	end

	return zone
end

return {
	OnStart = function()
		task.spawn(function()
			local lastTime = os.clock()
			local lobby = workspace:WaitForChild("Lobby", 60)
			local packZones = lobby and lobby:WaitForChild("PackZones", 60)

			if not packZones then
				return
			end

			local sign = findZone(packZones):WaitForChild("Sign", 10)
			local billboardGui = sign and sign:FindFirstChildWhichIsA("BillboardGui", true)
			local textLabel = billboardGui and billboardGui:FindFirstChildWhichIsA("TextLabel")
			local adornee = billboardGui and (billboardGui.Adornee or billboardGui.Parent)

			if not (billboardGui and textLabel and adornee and (adornee:IsA("Attachment") or adornee:IsA("BasePart"))) then
				return
			end

			local v = not (billboardGui.Size.Y.Scale > 0) and 1.7 or billboardGui.Size.Y.Scale
			local dailyPackCountdown = Instance.new("BillboardGui")
			dailyPackCountdown.Name = "DailyPackCountdown"
			dailyPackCountdown.Adornee = adornee
			dailyPackCountdown.Size = UDim2.fromScale(
				not (billboardGui.Size.X.Scale > 0) and 20 or billboardGui.Size.X.Scale,
				1.15
			)
			dailyPackCountdown.StudsOffset = billboardGui.StudsOffset
			dailyPackCountdown.StudsOffsetWorldSpace = billboardGui.StudsOffsetWorldSpace - Vector3.new(0, v / 2 + 0.05 + 0.575, 0)
			dailyPackCountdown.LightInfluence = billboardGui.LightInfluence
			dailyPackCountdown.Brightness = billboardGui.Brightness
			dailyPackCountdown.MaxDistance = billboardGui.MaxDistance
			dailyPackCountdown.AlwaysOnTop = billboardGui.AlwaysOnTop
			dailyPackCountdown.ClipsDescendants = false
			dailyPackCountdown.ResetOnSpawn = false
			dailyPackCountdown.AutoLocalize = false
			dailyPackCountdown.Active = false
			dailyPackCountdown.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			dailyPackCountdown.Enabled = false
			local line = textLabel:Clone()
			untag(line)
			line.Name = "Line"
			line.AutoLocalize = false
			line.Text = ""
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.Position = UDim2.fromScale(0.5, 0.5)
			line.Size = UDim2.fromScale(1, 1)
			local textColor3 = textLabel.TextColor3
			local pop = Instance.new("UIScale")
			pop.Name = "Pop"
			pop.Parent = line
			line.Parent = dailyPackCountdown
			dailyPackCountdown.Parent = LocalPlayer:WaitForChild("PlayerGui")

			local v2 = nil
			local v3 = false
			task.spawn(function()
				local success, result = pcall(function()
					return LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
				end)

				if success then
					v2 = result
				end

				v3 = true
			end)
			task.delay(10, function()
				v3 = true
			end)
			local v4

			if LocalPlayer:GetAttribute("CoinsLoaded") == true then
				v4 = os.clock() - 0.5
			else
				v4 = nil
			end

			local v5 = nil
			local function canShow(): boolean -- 1 equivalent call inferred from this helper
				if not v3 then
					return false
				end

				if v4 and os.clock() - v4 >= 0.5 then
					return true
				end

				return os.clock() - lastTime >= 30
			end

			local function paint()
				if not canShow() then -- inferred equivalent call
					return
				end

				local text, v6 = english()
				local v7 = v2

				if v7 then
					local success, result = pcall(function()
						return v7:Translate(line, text)
					end)

					if success and type(result) == "string" and result ~= "" then
						text = result
					end
				end

				if line.Text ~= text then
					line.Text = text
				end

				local textColor = if v6 then color else textColor3
				line.TextColor3 = textColor

				if v5 ~= nil and v5 ~= v6 then
					pop.Scale = 0.75
					TweenService:Create(pop, tweenInfo, { Scale = 1 }):Play()
				end

				v5 = v6
				dailyPackCountdown.Enabled = billboardGui.Enabled
			end

			billboardGui:GetPropertyChangedSignal("Enabled"):Connect(function()
				dailyPackCountdown.Enabled = billboardGui.Enabled and v5 ~= nil
			end)
			LocalPlayer:GetAttributeChangedSignal(DailyPack.DAY):Connect(paint)
			LocalPlayer:GetAttributeChangedSignal("CoinsLoaded"):Connect(function()
				if LocalPlayer:GetAttribute("CoinsLoaded") == true and not v4 then
					v4 = os.clock()
					task.delay(0.52, paint)
				end
			end)

			while dailyPackCountdown.Parent do
				local currentCamera = workspace.CurrentCamera
				local v6

				if adornee:IsA("Attachment") then
					v6 = adornee.WorldPosition
				else
					v6 = adornee.Position
				end

				if
					not currentCamera
					or (currentCamera.CFrame.Position - v6).Magnitude <= dailyPackCountdown.MaxDistance + 10
				then
					paint()
				end

				task.wait(1.02 - workspace:GetServerTimeNow() % 1)
			end
		end)
	end
}