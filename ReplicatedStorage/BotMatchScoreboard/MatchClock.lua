local RunService = game:GetService("RunService")

local parent = script.Parent
local board = parent:WaitForChild("Board")
local clock = board:WaitForChild("Clock")
local label = clock:WaitForChild("Label")
local stoppage = board:WaitForChild("Stoppage")
local label2 = stoppage:WaitForChild("Label")
local status = parent:FindFirstChild("Status")

local function placeStatus()
	local y = parent.AbsoluteSize.Y

	if not status or y <= 0 then
		return
	end

	local v = clock.AbsolutePosition.Y + clock.AbsoluteSize.Y - parent.AbsolutePosition.Y
	status.Position = UDim2.fromScale(status.Position.X.Scale, (v + board.AbsoluteSize.Y * 0.144) / y)
end

local function showAdded() -- 1 equivalent call inferred from this helper
	local stoppage2 = parent:GetAttribute("Stoppage")
	local visible

	if typeof(stoppage2) == "number" then
		visible = stoppage2 > 0
	else
		visible = false
	end

	stoppage.Visible = visible

	if visible then
		label2.Text = "+" .. tostring(stoppage2)
	end
end

clock:GetPropertyChangedSignal("AbsolutePosition"):Connect(placeStatus)
clock:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeStatus)
parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeStatus)
parent:GetAttributeChangedSignal("Stoppage"):Connect(showAdded)
placeStatus()
showAdded() -- inferred equivalent call
RunService.RenderStepped:Connect(function()
	local clockStart = parent:GetAttribute("ClockStart")
	local minuteLength = parent:GetAttribute("MinuteLength")
	local v

	if typeof(clockStart) == "number" and typeof(minuteLength) == "number" and minuteLength > 0 then
		local v2 = parent:GetAttribute("ClockEnd")

		if typeof(v2) ~= "number" then
			v2 = workspace:GetServerTimeNow()
		end

		v = math.max(0, (math.floor((v2 - clockStart) / minuteLength * 60 + 0.01)))
	else
		v = 0
	end

	local text = string.format("%d'", v // 60)

	if label.Text ~= text then
		label.Text = text
	end
end)