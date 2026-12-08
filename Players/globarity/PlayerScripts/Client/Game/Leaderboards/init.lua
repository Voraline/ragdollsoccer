local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local v = {}

local function thumbnail(id: number, avatar) -- 1 equivalent call inferred from this helper
	if v[id] then
		avatar.Image = v[id]
	else
		task.spawn(function()
			local success, result = pcall(function()
				return Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			end)

			if success and type(result) == "string" then
				v[id] = result

				if avatar.Parent and avatar:GetAttribute("LeaderboardUserId") == id then
					avatar.Image = result
				end
			end
		end)
	end
end

local function formatValue(value: number, p: string)
	if p ~= "time" then
		return (tostring((math.floor(value))))
	end

	local v2 = math.floor(value / 60)
	local v3 = math.floor(v2 / 60)
	local v4 = v2 % 60

	if v3 > 0 then
		return (string.format("%dh %dm", v3, v4))
	end

	return (string.format("%dm", v4))
end

local function boardGui(p: number)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local surfaceGui = playerGui and playerGui:FindFirstChild("LobbyLeaderboard" .. p)

	if surfaceGui and surfaceGui:IsA("SurfaceGui") then
		return surfaceGui
	end

	local lobby = workspace:FindFirstChild("Lobby")
	local leaderboards = lobby and lobby:FindFirstChild("Leaderboards")
	local child = leaderboards and leaderboards:FindFirstChild("Leaderboard" .. p)
	return child and child:FindFirstChildOfClass("SurfaceGui")
end

local function setText(label, items, text: string)
	for _, childName in items do
		label = label and label:FindFirstChild(childName)
	end

	if label and label:IsA("TextLabel") and label.Text ~= text then
		label.Text = text
	end
end

local function draw(leaderboardData, p: number)
	local v2 = boardGui(p)
	local panel = v2 and v2:FindFirstChild("Panel")
	local list = panel and panel:FindFirstChild("List")
	local sampleEntry = list and list:FindFirstChild("SampleEntry")

	if not (panel and list and list:IsA("ScrollingFrame") and sampleEntry and sampleEntry:IsA("Frame")) then
		return
	end

	local v3 = "Board" .. p
	local attribute = leaderboardData:GetAttribute(v3 .. "Title")
	local attribute2 = leaderboardData:GetAttribute(v3 .. "Column")

	if type(attribute) == "string" then
		setText(panel, { "Header", "Title" }, attribute)
	end

	if type(attribute2) == "string" then
		setText(panel, { "Columns", "Value" }, attribute2)
	end

	local attribute3 = leaderboardData:GetAttribute(v3 .. "Format")
	local attribute4 = leaderboardData:GetAttribute(v3)

	if type(attribute4) ~= "string" then
		return
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(attribute4)
	end)

	if not success or type(result) ~= "table" then
		return
	end

	sampleEntry.Visible = false

	local v4 = not (list.AbsoluteSize.Y >= 1) and 160 or list.AbsoluteSize.Y
	local v5 = math.floor(v4 * 0.03 + 0.5)
	local v6 = (v4 - v5 * 3) / 4
	local uiListLayout = list:FindFirstChildOfClass("UIListLayout")

	if uiListLayout then
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder

		if uiListLayout.Padding ~= UDim.new(0, v5) then
			uiListLayout.Padding = UDim.new(0, v5)
		end
	end

	local udim = UDim2.new(1, 0, 0, v6)
	local v7 = type(attribute3) ~= "string" and "" or attribute3

	for k, v8 in result do
		local name = string.format("Row%03d", k)
		local frame = list:FindFirstChild(name)

		if frame and frame:IsA("Frame") then
			if frame.Size ~= udim then
				frame.Size = udim
			end
		else
			frame = sampleEntry:Clone()
			frame.Name = name
			frame.LayoutOrder = k
			frame.Visible = true
			local uiAspectRatioConstraint = frame:FindFirstChildOfClass("UIAspectRatioConstraint")

			if uiAspectRatioConstraint then
				uiAspectRatioConstraint:Destroy()
			end

			setText(frame, { "Rank", "Number" }, tostring(k))
			frame.Size = udim
			frame.Parent = list
		end

		setText(frame, { "PlayerName" }, tostring(v8.name))
		setText(frame, { "Value" }, formatValue(tonumber(v8.value) or 0, v7))
		local avatar = frame:FindFirstChild("Avatar")
		local id = tonumber(v8.id)

		if not (avatar and avatar:IsA("ImageLabel") and avatar:GetAttribute("LeaderboardUserId") ~= id) then
			continue
		end

		avatar:SetAttribute("LeaderboardUserId", id)

		if id then
			avatar.Image = ""

			avatar.ImageColor3 = Color3.new(1, 1, 1)
			thumbnail(id, avatar) -- inferred equivalent call
		else
			local avatar2 = sampleEntry:FindFirstChild("Avatar")

			if avatar2 and avatar2:IsA("ImageLabel") then
				avatar.Image = avatar2.Image
				avatar.ImageColor3 = avatar2.ImageColor3
			end
		end
	end

	for _, frame in list:GetChildren() do
		if not (frame:IsA("Frame") and frame ~= sampleEntry) then
			continue
		end

		local v8 = tonumber(string.match(frame.Name, "^Row(%d+)$"))

		if not v8 or #result < v8 or v8 < 1 then
			frame:Destroy()
		end
	end

	list.AutomaticCanvasSize = Enum.AutomaticSize.None
	local udim2 = UDim2.fromOffset(0, (v6 + v5) * #result)

	if list.CanvasSize ~= udim2 then
		list.CanvasSize = udim2
	end
end

return {
	OnStart = function()
		local portraits = script:FindFirstChild("Portraits")

		if portraits and portraits:IsA("ModuleScript") then
			task.spawn(function()
				local success, result = pcall(function()
					local module = require(portraits)
					module.start()
				end)

				if not success then
					warn("[Leaderboards] portraits: " .. tostring(result))
				end
			end)
		end

		local leaderboardData = ReplicatedStorage:WaitForChild("LeaderboardData", 60)

		if not (leaderboardData and leaderboardData:IsA("Folder")) then
			return
		end

		local function drawAll()
			draw(leaderboardData, 1)
			draw(leaderboardData, 2)
			draw(leaderboardData, 3)
			draw(leaderboardData, 4)
			draw(leaderboardData, 5)
		end
		leaderboardData.AttributeChanged:Connect(function(value)
			local v2 = tonumber(string.match(value, "^Board(%d)$") or "")

			if v2 then
				draw(leaderboardData, v2)
			end
		end)

		LocalPlayer:WaitForChild("PlayerGui").ChildAdded:Connect(function(child)
			if string.match(child.Name, "^LobbyLeaderboard%d$") then
				task.defer(drawAll)
			end
		end)
		drawAll()
	end
}