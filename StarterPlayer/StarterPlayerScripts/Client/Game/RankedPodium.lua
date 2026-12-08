local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))
local Locker = require((Game:WaitForChild("Locker")))

local RankedPodium = {
	FOLDER = "RankedPodium",
	TOP = "Top",
	ZONE = "RankedZone",
	STEPS = { "Top1", "Top2", "Top3" },
	POSE = "HandsBehind",
	HOLDER = "PodiumPlayers",
	BODY = "PodiumPlayer",
	NAME_HEIGHT = 0.6,
	NAME_GAP = 0.35,
	NAME_DISTANCE = 90,
	WAIT = 300
}

local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)
local color = Color3.fromRGB(23, 21, 18)

local v = {}
local v2 = false

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local v3 = nil
local function kitNumber() -- 1 equivalent call inferred from this helper
	if v3 ~= nil then
		return v3 or nil
	end

	local kitNumber2 = Game:FindFirstChild("KitNumber")
	local success, result = pcall(require, kitNumber2)

	if not success or type(result) ~= "table" then
		result = false
	end

	v3 = result

	return v3 or nil
end

local function canon(items)
	if type(items) ~= "table" then
		return "-"
	end

	local v4 = {}

	for k in items do
		table.insert(v4, (tostring(k)))
	end

	table.sort(v4)

	for k, v5 in v4 do
		v4[k] = v5 .. "=" .. tostring(items[v5])
	end

	return table.concat(v4, ";")
end

local function entriesOf(attribute)
	local result = {}

	if type(attribute) ~= "string" then
		return result
	end

	local success, result2 = pcall(function()
		return HttpService:JSONDecode(attribute)
	end)

	if not success or type(result2) ~= "table" then
		return result
	end

	for i = 1, #RankedPodium.STEPS do
		local v4 = result2[i]
		local u

		if type(v4) == "table" then
			u = tonumber(v4.u)
		end

		if not u then
			break
		end

		local name

		if type(v4.name) == "string" and v4.name ~= "" then
			name = v4.name
		end

		local look

		if type(v4.look) == "table" then
			look = Locker.clean(v4.look)
		end

		result[i] = {
			u = u,
			name = name,
			look = look,
			key = tostring(u) .. "|" .. (name or "") .. "|" .. canon(look)
		}
	end

	return result
end

local function topOf(folder)
	local maxValue = -1e999

	for _, part in folder:GetDescendants() do
		if not (part:IsA("BasePart") and part.Transparency < 1) then
			continue
		end

		local cframe = part.CFrame
		local halfSize = part.Size / 2
		local v4 = math.abs(cframe.XVector.Y) * halfSize.X + math.abs(cframe.YVector.Y) * halfSize.Y + math.abs(cframe.ZVector.Y) * halfSize.Z
		maxValue = math.max(maxValue, cframe.Position.Y + v4)
	end

	return maxValue
end

local function nameOver(clone, head, instance, name: string)
	local podiumName = Instance.new("BillboardGui")
	podiumName.Name = "PodiumName"
	podiumName.Adornee = head
	podiumName.AlwaysOnTop = false
	podiumName.LightInfluence = 0
	podiumName.Active = false
	podiumName.AutoLocalize = false
	podiumName.MaxDistance = RankedPodium.NAME_DISTANCE

	podiumName.Size = UDim2.fromScale(math.min(instance.Size.X, instance.Size.Z), RankedPodium.NAME_HEIGHT)
	podiumName.StudsOffsetWorldSpace = Vector3.new(
		0,
		topOf(clone) - head.Position.Y + RankedPodium.NAME_GAP + RankedPodium.NAME_HEIGHT / 2,
		0
	)
	podiumName.Enabled = not v2
	local displayName = Instance.new("TextLabel")
	displayName.Name = "DisplayName"
	displayName.AutoLocalize = false
	displayName.BackgroundTransparency = 1
	displayName.Size = UDim2.fromScale(1, 1)
	displayName.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	displayName.TextScaled = true
	displayName.TextColor3 = Color3.new(1, 1, 1)
	displayName.TextStrokeColor3 = color
	displayName.TextStrokeTransparency = 0.6
	displayName.TextXAlignment = Enum.TextXAlignment.Center
	displayName.TextYAlignment = Enum.TextYAlignment.Bottom
	displayName.Text = name
	displayName.Parent = podiumName
	podiumName.Parent = clone
	return podiumName
end

local function build(p: number, p2, instance, p3, parent)
	local characters = ReplicatedStorage:FindFirstChild("Characters")
	local mannequin = characters and characters:FindFirstChild("Mannequin")

	if not (mannequin and mannequin:IsA("Model")) then
		return nil
	end

	local clone = mannequin:Clone()
	clone.Name = RankedPodium.BODY .. p

	for _, descendant in clone:GetDescendants() do
		if not (descendant:IsA("AnimationController") or descendant:IsA("Constraint") or descendant:IsA("NoCollisionConstraint")) then
			continue
		end

		descendant:Destroy()
	end

	local v4 = instance.Position + instance.CFrame.UpVector * (instance.Size.Y / 2)
	local lookVector = instance.CFrame.LookVector
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	local cframe = CFrame.lookAt(v4, v4 + (not (vector3.Magnitude > 0.001) and Vector3.new(1, 0, 0) or vector3.Unit))

	for k, childName in MannequinRig.PARTS do
		local part = clone:FindFirstChild(childName)

		if part and part:IsA("BasePart") and p3[k] then
			part.CFrame = cframe * p3[k]
		end
	end

	BodyLook.follow(clone)

	local look = p2.look

	if look then
		MannequinRig.applyColors(clone, { Skin = Locker.skin(look) })
		Locker.dressSkin(clone, look)
		Locker.dress(clone, look)
		local v5 = kitNumber() -- inferred equivalent call

		if v5 and look.Number then
			pcall(v5.wear, clone, look.Number)
		end
	end

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		elseif descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		end
	end

	local head = clone:FindFirstChild("Head")
	local gui

	if p2.name and head and head:IsA("BasePart") then
		gui = nameOver(clone, head, instance, p2.name)
	end

	clone.Parent = parent
	return { key = "", model = clone, gui = gui }
end

local function setAway(flag: boolean)
	v2 = flag

	for _, v4 in v do
		if v4.gui then
			v4.gui.Enabled = not flag
		end
	end
end

local function findStep(parent, childName: string)
	local v4 = os.clock() + RankedPodium.WAIT

	while os.clock() < v4 do
		local part = parent:FindFirstChild(childName, true)

		if part and part:IsA("BasePart") then
			return part
		end

		task.wait(1)
	end

	return nil
end

local function run(child, child2)
	local steps = {}

	for k, v4 in RankedPodium.STEPS do
		local step = findStep(child, v4)

		if step then
			steps[k] = step
		end
	end

	local folder = Instance.new("Folder")
	folder.Name = RankedPodium.HOLDER
	folder.Parent = child
	local clubZone = script.Parent:FindFirstChild("ClubZone")
	local result

	if clubZone and clubZone:IsA("ModuleScript") then
		local success
		success, result = pcall(require, clubZone)

		if not success or type(result) ~= "table" then
			result = nil
		end
	else
		result = nil
	end

	local v4 = false
	local v5 = false
	local function refresh()
		v5 = false
		local v6 = entriesOf(child2:GetAttribute(RankedPodium.TOP))

		for i = 1, #RankedPodium.STEPS do
			local v7 = steps[i]
			local v8 = v6[i]
			local v9

			if v7 and v8 then
				v9 = v8.key .. "@" .. tostring(v7.CFrame) .. "@" .. tostring(v7.Size)
			end

			local v10 = v[i]

			if not (not v10 or v10.key ~= v9) then
				continue
			end

			if v10 then
				v10.model:Destroy()
				v[i] = nil
			end

			if not (v7 and v8 and v9) then
				continue
			end

			local v11

			if result and result.stillFrame then
				v11 = result.stillFrame(RankedPodium.POSE)
			end

			if v11 then
				local success, result2 = pcall(build, i, v8, v7, v11, folder)

				if success and result2 then
					result2.key = v9
					v[i] = result2
				elseif not success then
					warn("[RankedPodium] " .. tostring(result2))
				end
			elseif not v4 then
				v4 = true
				warn("[RankedPodium] no " .. RankedPodium.POSE .. " pose (Client.Game.ClubZone.Tracks): the podium stays empty")
			end
		end
	end
	local function queue()
		if not v5 then
			v5 = true
			task.defer(refresh)
		end
	end
	child2:GetAttributeChangedSignal(RankedPodium.TOP):Connect(queue)

	for _, v6 in steps do
		v6:GetPropertyChangedSignal("CFrame"):Connect(queue)
		v6:GetPropertyChangedSignal("Size"):Connect(queue)
	end

	refresh()
end

function RankedPodium.OnStart()
	task.spawn(function()
		local child = ReplicatedStorage:WaitForChild(RankedPodium.FOLDER, RankedPodium.WAIT)
		local lobby = workspace:WaitForChild("Lobby", RankedPodium.WAIT)
		local child2 = lobby and lobby:WaitForChild(RankedPodium.ZONE, RankedPodium.WAIT)

		if not (child and child2) then
			return
		end

		local lockerAssets = ReplicatedStorage:WaitForChild("LockerAssets", RankedPodium.WAIT)

		if lockerAssets then
			lockerAssets:WaitForChild("Cosmetics", RankedPodium.WAIT)
			lockerAssets:WaitForChild("Faces", RankedPodium.WAIT)
		end

		if not game:IsLoaded() then
			game.Loaded:Wait()
		end

		local proLobbyView = script.Parent:FindFirstChild("ProLobbyView")
		local result

		if proLobbyView and proLobbyView:IsA("ModuleScript") then
			local success
			success, result = pcall(require, proLobbyView)

			if not success or type(result) ~= "table" then
				result = nil
			end
		end

		if result and result.awayChanged then
			v2 = result.away() == true
			result.awayChanged:Connect(setAway)
		end

		run(child2, child)
	end)
end

return RankedPodium