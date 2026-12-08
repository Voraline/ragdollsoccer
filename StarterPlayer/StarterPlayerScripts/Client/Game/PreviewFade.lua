local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BodyLook = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("BodyLook")))

local Settings = script.Parent:FindFirstChild("Settings")
local module

if Settings and Settings:IsA("ModuleScript") then
	module = require(Settings)
else
	module = nil
end

local v = { 2, 10 }

local v2 = { "Foot", "Toe", "Boot", "Shoe" }

local v3 = { "BackgroundTransparency", "TextTransparency", "TextStrokeTransparency" }
local v4 = { "BackgroundTransparency", "ImageTransparency" }
local v5 = { "BackgroundTransparency" }
local v6 = { "Transparency" }
local v7 = {
	Vector3.new(-1, -1, -1),
	Vector3.new(1, -1, -1),
	Vector3.new(-1, 1, -1),
	Vector3.new(1, 1, -1),
	Vector3.new(-1, -1, 1),
	Vector3.new(1, -1, 1),
	Vector3.new(-1, 1, 1),
	Vector3.new(1, 1, 1)
}

local function on(p: string): boolean
	local v8

	if module then
		v8 = module.get(p)
	end

	if v8 == nil then
		return p ~= "PreviewFadeBody"
	end

	return v8 ~= false
end

local v8 = { amount = 0, overAt = -1e999 }
local v9 = { amount = 0, overAt = -1e999 }

local function stepFade(state, flag: boolean, flag2: boolean, now: number, p: number) -- 2 equivalent calls inferred from this helper
	if flag and flag2 then
		state.overAt = now
	end

	if flag2 and now - state.overAt < 0.3 then
		state.amount = math.min(state.amount + p / 0.15, 1)
	else
		state.amount = math.max(state.amount - p / 0.35, 0)
	end

	local amount = state.amount
	return amount * amount * (3 - amount * 2)
end

local v10 = nil
local v11 = nil
local boxHandleAdornments = {}
local v12 = -1e999
local function findStrips(now: number)
	if v10 and v10.Parent and v11 and v11.Parent == v10 and now - v12 < 1 then
		return
	end

	v12 = now
	v10 = nil
	v11 = nil
	table.clear(boxHandleAdornments)
	local kickPreview = workspace:FindFirstChild("KickPreview")
	local own = kickPreview and kickPreview:FindFirstChild("Own")
	local base = own and own:FindFirstChild("Base")

	if not (own and base and base:IsA("BasePart")) then
		return
	end

	v10 = own
	v11 = base

	for _, boxHandleAdornment in own:GetChildren() do
		if boxHandleAdornment:IsA("BoxHandleAdornment") then
			table.insert(boxHandleAdornments, boxHandleAdornment)
		end
	end
end

local v13 = {}
local v14 = {}
local v15 = {}
local function lineOnScreen(currentCamera)
	local v16 = v11

	if not v16 then
		return 0, 0
	end

	local cframe = v16.CFrame
	local position = currentCamera.CFrame.Position
	local lookVector = currentCamera.CFrame.LookVector
	local total = 0
	local maxValue = 0

	for _, v17 in boxHandleAdornments do
		if v17.Transparency > 0.95 or v17.Parent == nil then
			continue
		end

		local v18 = cframe * v17.CFrame
		local v19 = v18.LookVector * (v17.Size.Z / 2)
		local v20 = v18.Position - v19
		local v21 = v18.Position + v19
		local dot = (v20 - position):Dot(lookVector)
		local dot2 = (v21 - position):Dot(lookVector)

		if dot < 0.1 and dot2 < 0.1 then
			continue
		end

		if dot < 0.1 then
			v20 = v20:Lerp(v21, (0.1 - dot) / (dot2 - dot))
		elseif dot2 < 0.1 then
			v21 = v21:Lerp(v20, (0.1 - dot2) / (dot - dot2))
		end

		local worldToScreenPoint = currentCamera:WorldToScreenPoint(v20)
		local worldToScreenPoint2 = currentCamera:WorldToScreenPoint(v21)
		local v22 = total + 1
		local v23 = total + 1
		local v24 = total + 2
		local v25 = total + 2
		local x = worldToScreenPoint.X
		local y = worldToScreenPoint.Y
		local x2 = worldToScreenPoint2.X
		local y2 = worldToScreenPoint2.Y
		v13[v22] = x
		v14[v23] = y
		v13[v24] = x2
		v14[v25] = y2

		local v26 = v17.CFrame.Position.Magnitude + v17.Size.Z / 2
		v15[total / 2 + 1] = v26
		maxValue = math.max(maxValue, v26)
		total += 2
	end

	return total, maxValue
end

local v16 = {}
local v17 = {}
local function farPieces(p: number, p2: number)
	local v18 = p2 * 0.75
	local total = 0

	for i = 1, p, 2 do
		if not (v18 <= v15[(i + 1) / 2]) then
			continue
		end

		local v19 = total + 1
		local v20 = total + 1
		local v21 = total + 2
		local v22 = total + 2
		local v23 = v13[i]
		local v24 = v14[i]
		local v25 = v13[i + 1]
		local v26 = v14[i + 1]
		v16[v19] = v23
		v17[v20] = v24
		v16[v21] = v25
		v17[v22] = v26
		total += 2
	end

	return total
end

local function clipEdge(p: number, p2: number, p3: number, p4: number)
	if p == 0 then
		return p2 >= 0, p3, p4
	end

	local v18 = p2 / p

	if p < 0 then
		if p4 < v18 then
			return false, p3, p4
		end

		return true, math.max(p3, v18), p4
	elseif v18 < p3 then
		return false, p3, p4
	else
		return true, p3, (math.min(p4, v18))
	end
end

local function crosses(list, list2, p: number, p2: number, p3: number, p4: number, p5: number): boolean
	for i = 1, p, 2 do
		local item = list[i]
		local item2 = list2[i]
		local item3 = list[i + 1]
		local item4 = list2[i + 1]

		if
			math.max(item, item3) < p2
			or p4 < math.min(item, item3)
			or math.max(item2, item4) < p3
			or p5 < math.min(item2, item4)
		then
			continue
		end

		local v18 = item3 - item
		local v19 = item4 - item2
		local v20 = -v18
		local v21 = item - p2
		local v22, v23, v24

		if v20 == 0 then
			v22 = v21 >= 0
			v23 = 1
			v24 = 0
		else
			local v25 = v21 / v20

			if v20 < 0 then
				if v25 > 1 then
					v22 = false
					v23 = 1
					v24 = 0
				else
					v24 = math.max(0, v25)
					v22 = true
					v23 = 1
				end
			else
				if v25 < 0 then
					v22 = false
					v23 = 1
				else
					v23 = math.min(1, v25)
					v22 = true
				end

				v24 = 0
			end
		end

		if v22 then
			local v25 = p4 - item

			if v18 == 0 then
				v22 = v25 >= 0
			else
				local v26 = v25 / v18

				if v18 < 0 then
					if v23 < v26 then
						v22 = false
					else
						v24 = math.max(v24, v26)
						v22 = true
					end
				elseif v26 < v24 then
					v22 = false
				else
					v23 = math.min(v23, v26)
					v22 = true
				end
			end
		end

		if v22 then
			local v25 = -v19
			local v26 = item2 - p3

			if v25 == 0 then
				v22 = v26 >= 0
			else
				local v27 = v26 / v25

				if v25 < 0 then
					if v23 < v27 then
						v22 = false
					else
						v24 = math.max(v24, v27)
						v22 = true
					end
				elseif v27 < v24 then
					v22 = false
				else
					v23 = math.min(v23, v27)
					v22 = true
				end
			end
		end

		if v22 then
			local v25 = p5 - item2

			if v19 == 0 then
				v22 = v25 >= 0
			else
				local v26 = v25 / v19

				if v19 < 0 then
					if v23 < v26 then
						v22 = false
					else
						math.max(v24, v26)
						v22 = true
					end
				elseif v26 < v24 then
					v22 = false
				else
					math.min(v23, v26)
					v22 = true
				end
			end
		end

		if v22 then
			return true
		end
	end

	return false
end

local v18 = nil
local descendants = {}
local descendants2 = {}
local v19 = -1e999
local function countedName(name: string): boolean
	for _, v20 in v2 do
		if string.find(name, v20, 1, true) then
			return false
		end
	end

	return true
end

local function findBody(now: number)
	local character = Players.LocalPlayer.Character

	if character == v18 and now - v19 < 1 then
		return
	end

	v18 = character
	v19 = now
	table.clear(descendants)
	table.clear(descendants2)

	if not character then
		return
	end

	local children = { character }
	local child = workspace:FindFirstChild(character.Name .. " (drawn)")

	if child then
		table.insert(children, child)
	end

	for _, folder in children do
		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") then
				if BodyLook.drawn(descendant) then
					table.insert(descendants2, descendant)

					if countedName(descendant.Name) then
						table.insert(descendants, descendant)
					end
				end
			elseif descendant:IsA("Decal") and descendant.Transparency < 1 then
				table.insert(descendants2, descendant)
			end
		end
	end

	table.sort(descendants, function(a, b): boolean
		local size = a.Size
		local size2 = b.Size
		return size.X * size.Y * size.Z > size2.X * size2.Y * size2.Z
	end)
end

local function overBody(currentCamera, p: number, p2: number): boolean
	local position = currentCamera.CFrame.Position
	local lookVector = currentCamera.CFrame.LookVector

	for _, v20 in descendants do
		if v20.Parent == nil or v20.LocalTransparencyModifier > 0.99 then
			continue
		end

		local cframe = v20.CFrame
		local halfSize = v20.Size / 2
		local minX = 1e999
		local minY = 1e999
		local maxX = -1e999
		local maxY = -1e999
		local v21 = false

		for _, v22 in v7 do
			local v23 = cframe * (halfSize * v22)

			if (v23 - position):Dot(lookVector) < 0.1 then
				v21 = true
				break
			else
				local worldToScreenPoint = currentCamera:WorldToScreenPoint(v23)
				minX = math.min(minX, worldToScreenPoint.X)
				minY = math.min(minY, worldToScreenPoint.Y)
				maxX = math.max(maxX, worldToScreenPoint.X)
				maxY = math.max(maxY, worldToScreenPoint.Y)
			end
		end

		if not v21 and crosses(v16, v17, p, minX - p2, minY - p2, maxX + p2, maxY + p2) then
			return true
		end
	end

	return false
end

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })

local function ltm(p) -- 4 equivalent calls inferred from this helper
	return p.LocalTransparencyModifier
end

local function setLtm(p, localTransparencyModifier: number) -- 2 equivalent calls inferred from this helper
	p.LocalTransparencyModifier = localTransparencyModifier
end

local function fadeBody(localTransparencyModifier: number)
	for k, v20 in object2 do
		if k.Parent == nil then
			object2[k] = nil
		else
			local localTransparencyModifier2 = ltm(k) -- inferred equivalent call

			if math.abs(localTransparencyModifier2 - v20) < 0.001 then
				object2[k] = nil
				object[k] = localTransparencyModifier2
			elseif localTransparencyModifier2 == 0 then
				object2[k] = nil
			end
		end
	end

	if localTransparencyModifier <= 0 then
		for k, v20 in object do
			object[k] = nil

			if k.Parent == nil then
				continue
			end

			if math.abs(ltm(k) - v20) < 0.001 then -- inferred equivalent call
				setLtm(k, 0) -- inferred equivalent call
			else
				object2[k] = v20
			end
		end
	else
		for _, v20 in descendants2 do
			if v20.Parent == nil then
				continue
			end

			local localTransparencyModifier2 = ltm(v20) -- inferred equivalent call
			local v21 = object[v20]

			if v21 then
				if math.abs(localTransparencyModifier2 - v21) > 0.001 then
					object[v20] = nil
					object2[v20] = v21
					continue
				end
			elseif localTransparencyModifier2 ~= 0 then
				continue
			end

			if not (v21 == nil or math.abs(v21 - localTransparencyModifier) > 0.002) then
				continue
			end

			setLtm(v20, localTransparencyModifier) -- inferred equivalent call
			object[v20] = ltm(v20) -- inferred equivalent call
		end
	end
end

local folder = nil
local v20 = {}
local v21 = -1e999
local v22 = {}
local v23 = 0
local function findMeter(now: number)
	if folder and folder.Parent and now - v21 < 1 then
		return
	end

	v21 = now
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
	local kickMeter = gameUI and gameUI:FindFirstChild("KickMeter")

	if kickMeter ~= folder then
		table.clear(v22)
		v23 = 0
	end

	if not (kickMeter and kickMeter:IsA("GuiObject")) then
		kickMeter = nil
	end

	folder = kickMeter
	table.clear(v20)

	if folder then
		table.insert(v20, folder)

		for _, guiObject in folder:GetDescendants() do
			if guiObject:IsA("GuiObject") then
				table.insert(v20, guiObject)
			end
		end
	end
end

local function draws(guiObject): boolean
	if
		guiObject.BackgroundTransparency < 1
		or (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton"))
		and guiObject.Text ~= ""
		and guiObject.TextTransparency < 1
	then
		return true
	end

	if
		(guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton"))
		and guiObject.Image ~= ""
		and guiObject.ImageTransparency < 1
	then
		return true
	end

	return false
end

local function overMeter(p: number, p2: number): boolean
	if not (folder and folder.Visible) then
		return false
	end

	for _, v24 in v20 do
		if not (v24.Visible and draws(v24)) then
			continue
		end

		local absolutePosition = v24.AbsolutePosition
		local absoluteSize = v24.AbsoluteSize
		local v25 = absoluteSize.X / 2
		local v26 = absoluteSize.Y / 2
		local v27 = absolutePosition.X + v25
		local v28 = absolutePosition.Y + v26

		local absoluteRotation = math.rad(v24.AbsoluteRotation)
		local v29

		if absoluteRotation == 0 then
			v29 = v25
		else
			local v30 = math.abs((math.cos(absoluteRotation)))
			local v31 = math.abs((math.sin(absoluteRotation)))
			v29 = v25 * v30 + v26 * v31
			v26 = v25 * v31 + v26 * v30
		end

		if crosses(v13, v14, p, v27 - v29 - p2, v28 - v26 - p2, v27 + v29 + p2, v28 + v26 + p2) then
			return true
		end
	end

	return false
end

local function propsOf(descendant)
	if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
		return v3
	end

	if descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
		return v4
	end

	if descendant:IsA("GuiObject") then
		return v5
	end

	return if descendant:IsA("UIStroke") then v6 else nil
end

local function fadeMeter(p: number)
	if p == v23 or p > 0 and math.abs(p - v23) < 0.004 then
		return
	end

	v23 = p

	if p <= 0 then
		for k, v24 in v22 do
			for k2, v25 in v24 do
				k[k2] = v25
			end
		end

		table.clear(v22)
	else
		local folder2 = folder

		if not folder2 then
			return
		end

		local descendants3 = folder2:GetDescendants()
		table.insert(descendants3, folder2)

		for _, descendant in descendants3 do
			local v24 = propsOf(descendant)

			if not v24 then
				continue
			end

			local v25 = v22[descendant]

			if not v25 then
				v25 = {}

				for _, v26 in v24 do
					v25[v26] = descendant[v26]
				end

				v22[descendant] = v25
			end

			for k, v26 in v25 do
				descendant[k] = 1 - (1 - v26) * (1 - p)
			end
		end
	end
end

local PreviewFade = {}

function PreviewFade.OnStart()
	RunService:BindToRenderStep("PreviewFade", Enum.RenderPriority.Camera.Value + 6, function(p: number)
		local currentCamera = workspace.CurrentCamera

		if not currentCamera then
			return
		end

		local now = os.clock()
		findStrips(now)
		local v24, v25 = lineOnScreen(currentCamera)
		local previewFadeBody

		if module then
			previewFadeBody = module.get("PreviewFadeBody")
		end

		local v26

		if previewFadeBody == nil then
			v26 = false
		else
			v26 = previewFadeBody ~= false
		end

		local previewFadeMeter

		if module then
			previewFadeMeter = module.get("PreviewFadeMeter")
		end

		local v27 = previewFadeMeter == nil or previewFadeMeter ~= false

		local v28 = false
		local v29

		if v24 > 0 and v26 then
			findBody(now)
			local v30 = farPieces(v24, v25)
			local v31 = if v8.amount > 0 then v[2] else v[1]
			v29 = overBody(currentCamera, v30, v31)
		else
			v29 = false
		end

		if v24 > 0 and v27 then
			findMeter(now)
			local v30 = if v9.amount > 0 then v[2] else v[1]
			v28 = overMeter(v24, v30)
		end

		local localTransparencyModifier = stepFade(v8, v29, v26, now, p) * 0.6 -- inferred equivalent call

		if localTransparencyModifier > 0 then
			findBody(now)
		end

		if localTransparencyModifier > 0 or next(object) ~= nil or next(object2) ~= nil then
			fadeBody(localTransparencyModifier)
		end

		fadeMeter(stepFade(v9, v28, v27, now, p) * 0.5) -- inferred equivalent call
	end)
end

function PreviewFade.state()
	local amount = v8.amount
	local amount2 = v9.amount
	return {
		body = amount * amount * (3 - amount * 2),
		meter = amount2 * amount2 * (3 - amount2 * 2)
	}
end

return PreviewFade