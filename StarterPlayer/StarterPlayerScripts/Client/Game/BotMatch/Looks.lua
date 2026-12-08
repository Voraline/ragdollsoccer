local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Bots = require((Game:WaitForChild("Bots")))
local Locker = require((Game:WaitForChild("Locker")))

local NameTags = script.Parent.Parent:FindFirstChild("NameTags")
local module

if NameTags and NameTags:IsA("ModuleScript") then
	module = require(NameTags)
else
	module = nil
end

local LocalPlayer = Players.LocalPlayer

local Looks = {}
Looks.DRESSED = 0.2
Looks.FRIENDS_WAIT = 0.6
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(23, 21, 18)

local v = not module and 1 or module.ROOM

local random = Random.new()

local v2 = nil
local v3 = false
local v4 = {}

local set = {}

local v5 = {}
local v6 = false

local function key(value: string) -- 6 equivalent calls inferred from this helper
	return string.lower(value)
end

function Looks.prepare()
	if v2 or v3 then
		return
	end

	v3 = true
	task.spawn(function()
		local success, result = pcall(function()
			local friendsAsync = Players:GetFriendsAsync(LocalPlayer.UserId)
			local v7 = { names = {}, ids = {} }

			while true do
				for _, v8 in friendsAsync:GetCurrentPage() do
					if type(v8.Id) == "number" then
						v7.ids[v8.Id] = true
					end

					if type(v8.DisplayName) == "string" then
						local names = v7.names
						names[key(v8.DisplayName)] = true -- inferred equivalent call
					end

					if type(v8.Username) ~= "string" then
						continue
					end

					local names = v7.names
					names[key(v8.Username)] = true -- inferred equivalent call
				end

				if friendsAsync.IsFinished then
					v2 = v7
					break
				end

				friendsAsync:AdvanceToNextPageAsync()
			end
		end)
		v3 = false

		if not success then
			warn("[BotMatch] friends list: " .. tostring(result))
			return
		end

		local v7 = v4
		v4 = {}

		for _, callback in v7 do
			task.spawn(callback)
		end
	end)
end

local function isFriendName(value: string): boolean -- 3 equivalent calls inferred from this helper
	return v2 ~= nil and v2.names[key(value)] == true -- inferred equivalent call
end

local function madeUp(set2)
	local names = Bots.Names
	local integer = random:NextInteger(1, #names)

	for i = 0, #names - 1 do
		local name = names[(integer + i - 1) % #names + 1]

		if not set2[key(name)] and not isFriendName(name) then -- inferred equivalent call
			return name
		end
	end

	return names[integer] .. "_" .. random:NextInteger(10, 99)
end

function Looks.names(p: number)
	Looks.prepare()
	local v7 = os.clock() + Looks.FRIENDS_WAIT

	while not v2 and os.clock() < v7 do
		task.wait()
	end

	local displayName = LocalPlayer.DisplayName
	local set2 = { [string.lower(displayName)] = true }
	local name = LocalPlayer.Name
	set2[string.lower(name)] = true
	local result = {}
	local v8 = v2

	if v8 then
		local players = Players:GetPlayers()

		for i = #players, 2, -1 do
			local integer = random:NextInteger(1, i)
			local player = players[integer]
			local player2 = players[i]
			players[i] = player
			players[integer] = player2
		end

		for _, player in players do
			if p <= #result then
				break
			end

			local displayName2 = player.DisplayName

			if
				player == LocalPlayer
				or (v8.ids[player.UserId] or (isFriendName(displayName2) or set2[string.lower(displayName2)])) -- inferred equivalent call
			then
				continue
			end

			set2[string.lower(displayName2)] = true
			table.insert(result, displayName2)
		end
	end

	while #result < p do
		local v9 = madeUp(set2)
		set2[string.lower(v9)] = true
		table.insert(result, v9)
	end

	for i = #result, 2, -1 do
		local integer = random:NextInteger(1, i)
		local v9 = result[integer]
		local v10 = result[i]
		result[i] = v9
		result[integer] = v10
	end

	table.clear(set)
	local v9 = {}

	for i = 1, p do
		v9[i] = i
	end

	for i = 1, math.round(p * Looks.DRESSED) do
		local integer = random:NextInteger(i, p)
		local v10 = v9[integer]
		local v11 = v9[i]
		v9[i] = v10
		v9[integer] = v11
		set[v9[i]] = true
	end

	return result
end

local function pick(list) -- 6 equivalent calls inferred from this helper
	if #list > 0 then
		return list[random:NextInteger(1, #list)]
	end

	return nil
end

local function randomLoadout()
	local v7 = {}
	local v8 = pick(Locker.items("Hair")) -- inferred equivalent call

	if v8 and random:NextNumber() < 0.85 then
		v7.Hair = v8.name
		v7.HairColor = Locker.HAIR_COLORS[random:NextInteger(1, (math.min(10, #Locker.HAIR_COLORS)))]
	end

	local number = random:NextNumber()
	local v9 = number < 0.5 and "Hat" or number < 0.8 and "Face" or nil
	local v10

	if v9 then
		v10 = pick(Locker.items(v9)) -- inferred equivalent call
	end

	if v9 and v10 then
		v7[v9] = v10.name

		if random:NextNumber() < 0.5 then
			local v11 = v9 .. "Color"
			v7[v11] = pick(Locker.COLORS) -- inferred equivalent call
		end
	end

	if not v7.Hair and not v7.Hat and not v7.Face and v8 then
		v7.Hair = v8.name
	end

	if random:NextNumber() < 0.4 then
		local v11 = pick(Locker.faces()) -- inferred equivalent call

		if v11 and v11.name ~= Locker.DEFAULT_FACE then
			v7.Expression = v11.name
		end
	end

	if random:NextNumber() < 0.6 then
		v7.Skin = pick(Locker.SKIN_TONES) -- inferred equivalent call
	end

	if random:NextNumber() < 0.4 then
		v7.BootColor = pick(Locker.BOOT_COLORS) -- inferred equivalent call
	end

	return Locker.clean(v7)
end

local function size(p, height: number) -- 1 equivalent call inferred from this helper
	p.height = height
	p.gui.Size = UDim2.fromScale(height * 12, height * v)
	p.gui.StudsOffsetWorldSpace = Vector3.new(0, 1.4 + height * v / 2, 0)
end

local function step()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local position = currentCamera.CFrame.Position
	local v7 = math.tan(math.rad(currentCamera.FieldOfView) / 2) * 2

	local v8 = not (module and module.scale) and 1 or module.scale()
	local v9 = math.max(0.018 * v8, 8 / math.max(currentCamera.ViewportSize.Y, 1))
	local v10 = math.max(0.026 * v8, v9)
	local v11 = 0.6 * v8

	for i = #v5, 1, -1 do
		local v12 = v5[i]
		local adornee = v12.gui.Adornee

		if v12.gui.Parent and adornee and adornee:IsA("BasePart") and adornee:IsDescendantOf(workspace) then
			local v13 = (adornee.Position - position).Magnitude * v7
			local height = math.max(math.clamp(v11, v13 * v9, v13 * v10), 0.01)

			if math.abs(height - v12.height) > v12.height * 0.01 then
				size(v12, height) -- inferred equivalent call
			end

			local alpha = not module and 1 or module.alpha(adornee.Position)

			if alpha ~= v12.alpha and (alpha == 0 or alpha == 1 or math.abs(alpha - v12.alpha) >= 0.01) then
				v12.alpha = alpha
				v12.label.TextTransparency = 1 - alpha
				v12.label.TextStrokeTransparency = 1 - alpha * 0.4
			end

			if v12.mark then
				module.paintMark(v12.mark, module.teammateColor(v12.model), alpha)
			end
		else
			v12.gui:Destroy()
			table.remove(v5, i)
		end
	end

	if #v5 == 0 and v6 then
		v6 = false
		RunService:UnbindFromRenderStep("BotMatchNameTags")
	end
end

local function tagFor(instance, text: string)
	local head = instance:FindFirstChild("Head")

	if not (head and head:IsA("BasePart")) then
		return
	end

	for _, v7 in v5 do
		if v7.model == instance then
			v7.label.Text = text
			return
		end
	end

	local botNameTag = Instance.new("BillboardGui")
	botNameTag.Name = "BotNameTag"
	botNameTag.ResetOnSpawn = false
	botNameTag.AlwaysOnTop = true
	botNameTag.LightInfluence = 0
	botNameTag.Active = false
	botNameTag.Adornee = head
	local displayName = Instance.new("TextLabel")
	displayName.Name = "DisplayName"
	displayName.AutoLocalize = false
	displayName.BackgroundTransparency = 1
	displayName.AnchorPoint = Vector2.new(0.5, 1)
	displayName.Position = UDim2.fromScale(0.5, 1)
	displayName.Size = UDim2.fromScale(1, 1 / v)
	displayName.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	displayName.TextScaled = true
	displayName.TextColor3 = color
	displayName.TextStrokeColor3 = color2
	displayName.TextStrokeTransparency = 0.6
	displayName.TextXAlignment = Enum.TextXAlignment.Center
	displayName.TextYAlignment = Enum.TextYAlignment.Bottom
	displayName.Text = text
	displayName.Parent = botNameTag
	local mark

	if module then
		mark = module.mark(botNameTag)
	end

	local v7 = {
		model = instance,
		gui = botNameTag,
		label = displayName,
		height = 0.6,
		alpha = 1,
		mark = mark
	}
	v7.gui.Size = UDim2.fromScale(7.199999999999999, 0.6 * v)
	v7.gui.StudsOffsetWorldSpace = Vector3.new(0, 1.4 + 0.6 * v / 2, 0)

	botNameTag.Parent = LocalPlayer:WaitForChild("PlayerGui")
	table.insert(v5, v7)

	if not v6 then
		v6 = true

		RunService:BindToRenderStep("BotMatchNameTags", Enum.RenderPriority.Last.Value + 100, step)
	end
end

function Looks:dress(name: string, p: number)
	self.Name = name
	self:SetAttribute("DisplayName", name)

	if set[p] then
		local success, result = pcall(function()
			local v7 = randomLoadout()
			Locker.dressSkin(self, v7)
			Locker.dress(self, v7)
		end)

		if not success then
			warn("[BotMatch] dressing a bot: " .. tostring(result))
		end
	end

	tagFor(self, name)

	if not v2 then
		table.insert(v4, function()
			if self.Parent and self:GetAttribute("DisplayName") == name and isFriendName(name) then -- inferred equivalent call
				local set2 = { [key(LocalPlayer.DisplayName)] = true } -- inferred equivalent call

				for _, v7 in v5 do
					set2[key(v7.label.Text)] = true -- inferred equivalent call
				end

				local name2 = madeUp(set2)
				self.Name = name2
				self:SetAttribute("DisplayName", name2)
				tagFor(self, name2)
			end
		end)
	end
end

Looks.tag = tagFor

return Looks