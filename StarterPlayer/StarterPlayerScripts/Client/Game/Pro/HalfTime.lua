local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local v = nil
local function clubSides()
	if v ~= nil then
		return v or nil
	end

	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local Shared = ReplicatedStorage2:FindFirstChild("Shared")
	local Game = Shared and Shared:FindFirstChild("Game")
	local clubSides2 = Game and Game:FindFirstChild("ClubSides")
	local v2

	if clubSides2 and clubSides2:IsA("ModuleScript") then
		v2 = require(clubSides2)
	else
		v2 = false
	end

	v = v2

	return v or nil
end

local proMode = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("ProMode")
local module = require(proMode)
local Pitch = require((proMode:WaitForChild("Pitch")))

local LocalPlayer = Players.LocalPlayer

local HalfTime = {
	CUT = 0.3,
	SCOREBOARD = "Scoreboard",
	SHOTS = {
		{
			fov = 50,
			at = function(data, p: number)
				local centre = data.centre
				local halfLength = data.halfLength
				local halfWidth = data.halfWidth
				local v2 = halfLength * (p * 0.32 + -0.22)
				return
					centre + Vector3.new(v2, 0.3 * halfLength, halfWidth + 0.38 * halfLength),
					centre + Vector3.new(v2 * 0.7, 0, -0.12 * halfWidth)
			end
		},
		{
			fov = 55,
			at = function(p, p2: number)
				local centre = p.centre
				local halfLength = p.halfLength
				local v2 = math.rad(p2 * 22 + -34)
				local v3 = 0.75 * halfLength
				return centre + Vector3.new(math.sin(v2) * v3, 0.78 * halfLength, math.cos(v2) * v3), centre
			end
		},
		{
			fov = 46,
			at = function(data, p: number)
				local centre = data.centre
				local halfLength = data.halfLength
				local v2 = data.halfWidth * (0.3 - p * 0.5)
				return
					centre + Vector3.new(-1.14 * halfLength, 0.13 * halfLength, v2),
					centre + Vector3.new(0.2 * halfLength, 0, v2 * 0.4)
			end
		}
	}
}

local at = nil

local function play(data)
	if data.at ~= nil and data.at == at then
		return
	end

	at = data.at
	local v2 = Pitch.get()

	if not v2 then
		return
	end

	local v3 = (data.duration or 10) - math.max(
		0,
		workspace:GetServerTimeNow() - (data.at or workspace:GetServerTimeNow())
	)

	if v3 < 2 then
		return
	end

	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local pro = playerGui and playerGui:FindFirstChild("GameUI") and playerGui.GameUI:FindFirstChild("Pro")
	local halfTime = pro and pro:FindFirstChild("HalfTime")

	if halfTime and halfTime:IsA("GuiObject") then
		halfTime.Visible = true
		local score = halfTime:FindFirstChild("Card") and halfTime.Card:FindFirstChild("Score")
		local label = score and score:FindFirstChild("Label")

		if label and label:IsA("TextLabel") then
			local v4 = clubSides()
			local v5, v6

			if v4 then
				v5, v6 = v4.scoreLine(data.blue or 0, data.red or 0)
			else
				v6 = {}
			end

			if v4 and v5 then
				label.AutoLocalize = false
				label:SetAttribute("ClubSidesOwn", true)
				label.Text = v4.fill(v5, v6)
			else
				if label:GetAttribute("ClubSidesOwn") then
					label:SetAttribute("ClubSidesOwn", nil)
					label.AutoLocalize = true
				end

				label.Text = string.format("BLUE %d - %d RED", data.blue or 0, data.red or 0)
			end
		end
	end

	local inputActionSet = {}
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")

	if playerScripts then
		for _, inputContext in playerScripts:GetChildren() do
			if not (inputContext:IsA("InputContext") and inputContext.Priority < 200) then
				continue
			end

			for _, inputAction in inputContext:GetDescendants() do
				if not (inputAction:IsA("InputAction") and inputAction.Enabled) then
					continue
				end

				inputActionSet[inputAction] = true
				inputAction.Enabled = false
			end
		end
	end

	local currentCamera = workspace.CurrentCamera
	local fieldOfView = currentCamera.FieldOfView
	local shots = HalfTime.SHOTS
	local v4 = v3 / #shots
	local dip

	if halfTime then
		dip = Instance.new("Frame")
		dip.Name = "Dip"
		dip.Size = UDim2.fromScale(1, 1)
		dip.BackgroundColor3 = Color3.new(0, 0, 0)
		dip.BackgroundTransparency = 1
		dip.BorderSizePixel = 0
		dip.ZIndex = 0
		dip.Parent = halfTime
	else
		dip = nil
	end

	local total = 0
	local v5 = 0
	RunService:BindToRenderStep("ProHalfTime", Enum.RenderPriority.Camera.Value + 3, function(p: number)
		total += p
		local v6 = math.min(#shots, math.floor(total / v4) + 1)

		local v7 = (total - (v6 - 1) * v4) / v4

		if v6 ~= v5 then
			v5 = v6

			if dip and v6 > 1 then
				dip.BackgroundTransparency = 0
				TweenService:Create(dip, TweenInfo.new(HalfTime.CUT), { BackgroundTransparency = 1 }):Play()
			end
		end

		local v8, v9 = shots[v6].at(v2, v7)
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.FieldOfView = shots[v6].fov
		currentCamera.CFrame = CFrame.lookAt(v8, v9)

		if halfTime then
			local countdown = halfTime:FindFirstChild("Countdown")

			if countdown and countdown:IsA("TextLabel") then
				countdown.Text = string.format("SECOND HALF IN %d", (math.max(1, (math.ceil(v3 - total)))))
			end
		end
	end)
	task.wait(v3)
	RunService:UnbindFromRenderStep("ProHalfTime")

	if dip then
		dip:Destroy()
	end

	if halfTime and halfTime:IsA("GuiObject") then
		halfTime.Visible = false
	end

	for k in inputActionSet do
		k.Enabled = true
	end

	currentCamera.FieldOfView = fieldOfView
	local Game = script:FindFirstAncestor("Game")
	local gameCamera = Game and Game:FindFirstChild("GameCamera")

	if gameCamera and gameCamera:IsA("ModuleScript") then
		local module2 = require(gameCamera)
		pcall(module2.cut)
	end
end

local function hideBoard()
	local child = ReplicatedStorage:WaitForChild(module.STATE)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local screenGuiSet = {}
	local function apply()
		if child:GetAttribute("Phase") == "HalfTime" then
			for _, screenGui in playerGui:GetChildren() do
				if not (screenGui.Name == HalfTime.SCOREBOARD and screenGui:IsA("ScreenGui") and screenGui.Enabled) then
					continue
				end

				screenGuiSet[screenGui] = true
				screenGui.Enabled = false
			end
		elseif next(screenGuiSet) then
			local v2 = screenGuiSet
			screenGuiSet = {}

			for k in v2 do
				if k.Parent then
					k.Enabled = true
				end
			end
		end
	end
	local function watch(screenGui) -- 1 equivalent call inferred from this helper
		if screenGui.Name == HalfTime.SCOREBOARD and screenGui:IsA("ScreenGui") then
			screenGui:GetPropertyChangedSignal("Enabled"):Connect(apply)
			apply()
		end
	end
	child:GetAttributeChangedSignal("Phase"):Connect(apply)
	playerGui.ChildAdded:Connect(watch)

	for _, child2 in playerGui:GetChildren() do
		watch(child2) -- inferred equivalent call
	end
end

function HalfTime.start(p)
	p.OnClientEvent:Connect(function(p2: string, p3)
		if p2 == "HalfTime" and type(p3) == "table" then
			task.spawn(play, p3)
		end
	end)
	task.spawn(hideBoard)

	task.spawn(function()
		local child = ReplicatedStorage:WaitForChild(module.STATE, 10)
		local halfTimeAt = child and child:GetAttribute("HalfTimeAt")

		if child and child:GetAttribute("Phase") == "HalfTime" and type(halfTimeAt) == "number" then
			local v2, v3 = string.match(tostring(child:GetAttribute("HalfTimeScore") or ""), "(%d+)%-(%d+)")
			play({
				duration = module.HALF_TIME,
				at = halfTimeAt,
				blue = tonumber(v2) or 0,
				red = tonumber(v3) or 0
			})
		end
	end)
end

return HalfTime