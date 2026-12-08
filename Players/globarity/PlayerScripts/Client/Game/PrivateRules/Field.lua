local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Field = {}
Field.FIELD = "Field_Roblox"
Field.BIG_ATTR = "FieldBig"
Field.VERSION_ATTR = "FieldVersion"
Field.GOAL_TAG = "SoccerGoalFrame"
Field.FLAGS_TAG = "SoccerCornerFlags"
Field.POLES = "CornerFlag_Poles"
Field.SWITCH_ATTR = "FieldSwitching"
Field.COVER = "FieldSwitchCover"
Field.COVER_ORDER = 100000
Field.FADE_IN = 0.25
Field.FADE_OUT = 0.4
Field.BUILT_WAIT = 2.5
Field.SAFETY = 5
Field.NETS = "RopeNetLive"
Field.FLAGS = "CornerFlagsLive"
local v = {}
local flag = false

function Field.onChanged(callback)
	table.insert(v, callback)
end

function Field.isBig(): boolean
	local child = workspace:FindFirstChild(Field.FIELD)
	return child ~= nil and child:GetAttribute(Field.BIG_ATTR) == true
end

local function retag()
	local child = workspace:FindFirstChild(Field.FIELD)

	if not child then
		return
	end

	local v2 = {}

	for _, inst in CollectionService:GetTagged(Field.GOAL_TAG) do
		if inst:IsDescendantOf(child) then
			table.insert(v2, { inst = inst, tag = Field.GOAL_TAG })
		end
	end

	local child2 = child:FindFirstChild(Field.POLES)

	if child2 and child2:HasTag(Field.FLAGS_TAG) then
		table.insert(v2, { inst = child2, tag = Field.FLAGS_TAG })
	end

	for _, v3 in v2 do
		v3.inst:RemoveTag(v3.tag)
	end

	task.wait()

	for _, v3 in v2 do
		if v3.inst:IsDescendantOf(child) then
			v3.inst:AddTag(v3.tag)
		end
	end
end

local function changed()
	local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
	local Pitch = require((Game:WaitForChild("ProMode"):WaitForChild("Pitch")))
	local MatchLink = require((Game:WaitForChild("MatchLink")))

	Pitch.reset()
	MatchLink.remeasure()
	retag()
	local parent = script.Parent.Parent

	for _, v2 in {
		{ "ProFans", "restage" },
		{ "ProLobbyView", "reset" }
	} do
		local moduleScript = parent:FindFirstChild(v2[1])

		if not (moduleScript and moduleScript:IsA("ModuleScript")) then
			continue
		end

		local success, result = pcall(function()
			local module = require(moduleScript)
			local v3 = module[v2[2]]

			if type(v3) == "function" then
				v3()
			end
		end)

		if not success then
			warn("[PrivateRules] bigger field: " .. v2[1] .. ": " .. tostring(result))
		end
	end

	local big = Field.isBig()

	for _, callback in v do
		local success, result = pcall(callback, big)

		if not success then
			warn("[PrivateRules] bigger field: " .. tostring(result))
		end
	end
end

local v2 = nil
local count = 0
local v3 = false
local v4 = false
local v5 = {}

local function coverFrame()
	local v6 = v2

	if v6 and v6.Parent and v6.Parent.Parent then
		return v6
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = Field.COVER
	screenGui.DisplayOrder = Field.COVER_ORDER
	screenGui.IgnoreGuiInset = true
	screenGui.ScreenInsets = Enum.ScreenInsets.None
	screenGui.ResetOnSpawn = false
	screenGui.Enabled = false
	local black = Instance.new("Frame")
	black.Name = "Black"
	black.Active = false
	black.BorderSizePixel = 0
	black.BackgroundColor3 = Color3.new(0, 0, 0)
	black.BackgroundTransparency = 1
	black.Size = UDim2.fromScale(1, 1)
	black.Parent = screenGui
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	v2 = black
	return black
end

local function isLive(p): boolean -- 2 equivalent calls inferred from this helper
	return p.Name == Field.FLAGS or string.sub(p.Name, 1, #Field.NETS) == Field.NETS
end

local function liveNow()
	local result = {}

	for _, part in workspace:GetChildren() do
		if isLive(part) then -- inferred equivalent call
			result[part] = not part:IsA("BasePart") and Vector3.new(0, 0, 0) or part.Position
		end
	end

	return result
end

local function rebuilt(items): boolean
	local v6 = 0
	local v7 = 0

	for part, item in items do
		local v8 = part:IsA("BasePart") and (part.Position - item).Magnitude > 0.5

		if part.Parent == workspace and not v8 then
			return false
		end

		if part.Name == Field.FLAGS then
			v6 += 1
		else
			v7 += 1
		end
	end

	for _, child in workspace:GetChildren() do
		if not isLive(child) then -- inferred equivalent call
			continue
		end

		if child.Name == Field.FLAGS then
			v6 -= 1
		else
			v7 -= 1
		end
	end

	return v7 <= 0 and v6 <= 0
end

local function coverOut(p: number)
	if p ~= count or not v3 then
		return
	end

	v3 = false
	local v6 = v2

	if not v6 then
		return
	end

	local tween = TweenService:Create(
		v6,
		TweenInfo.new(Field.FADE_OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ BackgroundTransparency = 1 }
	)
	tween.Completed:Connect(function(p2)
		local parent = v6.Parent

		if p2 == Enum.PlaybackState.Completed and not v3 and parent and parent:IsA("ScreenGui") then
			parent.Enabled = false
		end
	end)
	tween:Play()
end

local function onSwitching(child)
	if child:GetAttribute(Field.SWITCH_ATTR) == true then
		count += 1
		local v6 = count
		v3 = true
		v4 = false
		v5 = liveNow()
		local v7 = coverFrame()
		v7.Parent.Enabled = true
		TweenService:Create(v7, TweenInfo.new(Field.FADE_IN, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0
		}):Play()
		task.delay(Field.FADE_IN + Field.SAFETY, coverOut, v6)
	elseif v3 and not v4 then
		coverOut(count)
	end
end

local function onVersion()
	local v6 = count
	local v7 = v3

	if v7 then
		v4 = true
	end

	changed()

	if v7 and v6 == count and v3 then
		local lastTime = os.clock()

		while os.clock() - lastTime < Field.BUILT_WAIT and not rebuilt(v5) do
			task.wait(0.05)
		end

		coverOut(v6)
	end
end

function Field.start()
	if flag then
		return
	end

	flag = true
	task.spawn(function()
		local child = workspace:WaitForChild(Field.FIELD, 60)

		if child then
			child:GetAttributeChangedSignal(Field.VERSION_ATTR):Connect(onVersion)

			child:GetAttributeChangedSignal(Field.SWITCH_ATTR):Connect(function()
				onSwitching(child)
			end)
		end
	end)
end

return Field