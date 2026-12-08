local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local parent = script.Parent.Parent
local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Button = require((parent:WaitForChild("UI"):WaitForChild("Button")))
local KitNumber = require((Game:WaitForChild("KitNumber")))
local MannequinRig = require((Game:WaitForChild("MannequinRig")))
local BodyLook = require((Game:WaitForChild("BodyLook")))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromHex("171512")
local color2 = Color3.fromHex("fff9eb")
Color3.fromHex("2bffac")
local kit = MannequinRig.PRESETS.Red.Kit
local kit2 = MannequinRig.PRESETS.Blue.Kit
local color3 = Color3.fromHex("F2F2F2")
local rbxassetfontsfamiliesOswaldjson = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)

local function optional(instance, childName: string)
	local moduleScript = instance and instance:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local function quad(list, list2, list3, p: number)
	local v = 1 - p
	return {
		v * v * list[1] + v * 2 * p * list2[1] + p * p * list3[1],
		v * v * list[2] + v * 2 * p * list2[2] + p * p * list3[2]
	}
end

local v = {}
local Kit = {}

for i = 0, 8 do
	table.insert(v, quad({ 92, 8 }, { 145, 30 }, { 198, 8 }, i / 8))
end

local clone = table.clone(v)

for _, v2 in {
	{ 246, 24 },
	{ 288, 86 },
	{ 248, 108 },
	{ 232, 88 },
	{ 234, 222 }
} do
	table.insert(clone, v2)
end

for i = 1, 7 do
	table.insert(clone, quad({ 234, 222 }, { 145, 230 }, { 56, 222 }, i / 8))
end

for _, v2 in {
	{ 56, 222 },
	{ 58, 88 },
	{ 42, 108 },
	{ 2, 86 },
	{ 44, 24 }
} do
	table.insert(clone, v2)
end

local vector2 = Vector2.new(60, 53)
local vector2_2 = Vector2.new(22, 97)

local clone2 = table.clone(v)
local v2 = { 62, 18, 58, 88 }
local v3 = { 228, 18, 232, 88 }

local v4 = { 44, 24, 2, 86 }
local v5 = { 58, 88, 42, 108 }
local v6 = { 2, 86, 42, 108 }
local v7 = { 288, 86, 248, 108 }

for _, v8 in {
	{ 246, 24 },
	{ 274, 64 },
	{ 286, 196 },
	{ 250, 206 },
	{ 232, 88 },
	{ 234, 222 }
} do
	table.insert(clone2, v8)
end

for i = 1, 7 do
	table.insert(clone2, quad({ 234, 222 }, { 145, 230 }, { 56, 222 }, i / 8))
end

for _, v8 in {
	{ 56, 222 },
	{ 58, 88 },
	{ 40, 206 },
	{ 4, 196 },
	{ 16, 64 },
	{ 44, 24 }
} do
	table.insert(clone2, v8)
end

local v8 = { 4, 196, 40, 206 }
local v9 = { 286, 196, 250, 206 }
local vector2_3 = Vector2.new(22, 201)
local v10 = {
	{ 44, 24, 16, 64 },
	{ 16, 64, 4, 196 }
}
local v11 = { 58, 88, 40, 206 }

local function inside(p: number, p2: number, list)
	local v12 = #list
	local v13 = false

	for i = 1, v12 do
		local v14 = list[i][1]
		local v15 = list[i][2]
		local v16 = list[v12][1]
		local v17 = list[v12][2]

		if (p2 < v15) ~= (p2 < v17) and p < (v16 - v14) * (p2 - v15) / (v17 - v15) + v14 then
			v13 = not v13
		end

		v12 = i
	end

	return v13
end

local function segDist(p: number, p2: number, list)
	local item = list[1]
	local item2 = list[2]
	local item3 = list[3]
	local item4 = list[4]
	local v12 = item3 - item
	local v13 = item4 - item2
	local v14 = math.clamp(((p - item) * v12 + (p2 - item2) * v13) / (v12 * v12 + v13 * v13), 0, 1)
	local v15 = item + v12 * v14 - p
	local v16 = item2 + v13 * v14 - p2
	return (math.sqrt(v15 * v15 + v16 * v16))
end

local function lineDist(p: number, p2: number, list) -- 2 equivalent calls inferred from this helper
	local item = list[1]
	local item2 = list[2]
	local item3 = list[3]
	local item4 = list[4]
	local v12 = item3 - item
	local v13 = item4 - item2
	return math.abs(v12 * (p2 - item2) - v13 * (p - item)) / math.sqrt(v12 * v12 + v13 * v13)
end

local function pastSeam(p: number, p2: number, list, flag: boolean): boolean
	local item = list[1]
	local item2 = list[2]
	local item3 = list[3]
	local item4 = list[4]
	local v12 = (item3 - item) * (p2 - item2) - (item4 - item2) * (p - item)

	if flag then
		return v12 > 0
	end

	return v12 < 0
end

local v12 = {}
local set = {}

local function buildMap(flag: boolean)
	local map = {}
	local v13 = if flag then clone2 else clone
	local lastTime = os.clock()

	for i = 0, 183 do
		for j = 0, 231 do
			local count = 0

			for k = 0, 2 do
				for i2 = 0, 2 do
					if not inside((j + (i2 + 0.5) / 3) * 290 / 232, (i + (k + 0.5) / 3) * 230 / 184, v13) then
						continue
					end

					count += 1
				end
			end

			if not (count > 0) then
				continue
			end

			local v14 = (j + 0.5) * 290 / 232
			local v15 = (i + 0.5) * 230 / 184
			local region = 0
			local v16, v17, v18, v19, v20

			if v14 < 145 then
				local v21 = v2
				local v22 = v21[1]
				local v23 = v21[2]
				local v24 = v21[3]
				local v25 = v21[4]

				if (v24 - v22) * (v15 - v23) - (v25 - v23) * (v14 - v22) > 0 then
					region = 1
				elseif v14 > 145 then
					v16 = v3
					v17 = v16[1]
					v18 = v16[2]
					v19 = v16[3]
					v20 = v16[4]
					region = (v19 - v17) * (v15 - v18) - (v20 - v18) * (v14 - v17) < 0 and 2 or region
				end
			elseif v14 > 145 then
				v16 = v3
				v17 = v16[1]
				v18 = v16[2]
				v19 = v16[3]
				v20 = v16[4]
				region = (v19 - v17) * (v15 - v18) - (v20 - v18) * (v14 - v17) < 0 and 2 or region
			end

			local v21 = 0
			local v22 = 0
			local arm = nil
			local v23 = nil
			local v24

			if region == 0 then
				v24 = Vector3.new((145 - v14) / 89 * 0.68, 6.62 - (v15 - 8) / 214 * 2.47, -0.24)
			else
				local v25

				if region == 1 then
					v25 = v14
				else
					v25 = 290 - v14
				end

				local v26 = if flag then vector2_3 else vector2_2
				local vector = v26 - vector2
				v21 = math.clamp((Vector2.new(v25, v15) - vector2):Dot(vector) / vector:Dot(vector), 0, 1)
				local v27

				if flag then
					v27 = math.min(segDist(v25, v15, v10[1]), segDist(v25, v15, v10[2]))
				else
					v27 = lineDist(v25, v15, v4) -- inferred equivalent call
				end

				local v28 = if flag then v11 else v5
				local v29 = lineDist(v25, v15, v28) -- inferred equivalent call
				v22 = math.clamp((v29 - v27) / math.max(v29 + v27, 0.0001), -1, 1)
				local v30 = v22 * 1.3962634015954636
				local v31 = region == 1 and 1 or -1
				local vector3 = Vector3.new(v31 * 0.6863499879837036, 6.321000099182129, 0)
				local v32 = Vector3.new(v31 * 0.899429976940155, 4.8048200607299805, 0) - vector3
				local v35 = v21 * 0.5599999999999999 + 0.04
				local v36 = 0.2
				local v37

				if flag then
					local v38 = region == 1 and "Left" or "Right"
					arm = v38 .. "UpperArm"
					v37 = Vector3.new(v31 * 0.899429976940155, 4.8048200607299805, 0)
					local v39 = Vector3.new(v31 * 1.0867999792099, 3.4716200828552246, 0) - v37
					local v40 = v32.Magnitude * 0.96
					local v41 = v21 * (v40 + v39.Magnitude * 0.92)
					v35 = 0.04 + v41 / v32.Magnitude
					local unit = v39.Unit
					local vector3_2 = Vector3.new(v31, 0, 0)
					local unit2 = (vector3_2 - unit * vector3_2:Dot(unit)).Unit
					v23 = v37 + v39 * 0.92 + (unit2 * math.sin(v30) - Vector3.new(0, 0, 1) * math.cos(v30)) * 0.17

					if v40 < v41 then
						arm = v38 .. "Forearm"

						v35 = math.min((v41 - v40) / v39.Magnitude, 0.83)
						v32 = v39
						v36 = 0.17
					else
						v37 = vector3
					end
				else
					v37 = vector3
				end

				local unit = v32.Unit
				local vector3_2 = Vector3.new(v31, 0, 0)
				local unit2 = (vector3_2 - unit * vector3_2:Dot(unit)).Unit
				v24 = v37 + v32 * v35 + (unit2 * math.sin(v30) - Vector3.new(0, 0, 1) * math.cos(v30)) * v36
			end

			local minValue = 1e999

			for k = 1, #v - 1 do
				local v25 = v[k]
				local v26 = v[k + 1]
				minValue = math.min(minValue, segDist(v14, v15, { v25[1], v25[2], v26[1], v26[2] }))
			end

			if minValue < 6.5 then
				region = 3
			else
				local v25, v26

				if region == 1 then
					local v27 = if flag then v8 else v6

					if segDist(v14, v15, v27) < 7.5 then
						region = 4
					elseif 1 == 2 then
						v25 = segDist
						v26 = if flag then v9 else v7
						region = v25(v14, v15, v26) < 7.5 and 4 or 1
					end
				elseif region == 2 then
					v25 = segDist
					v26 = if flag then v9 else v7
					region = v25(v14, v15, v26) < 7.5 and 4 or 2
				end
			end

			if region == 4 and v23 then
				arm = (v14 < 145 and "Left" or "Right") .. "Forearm"
				v24 = v23
			elseif region == 3 then
				arm = nil
			end

			map[i * 232 + j] = {
				cov = count / 9,
				region = region,
				p = v24,
				x = v14,
				y = v15,
				t = v21,
				a = v22,
				arm = arm
			}
		end

		if not (os.clock() - lastTime > 0.004) then
			continue
		end

		task.wait()
		lastTime = os.clock()
	end

	return map
end

local function ensureMap(flag: boolean?)
	local v13 = flag == true

	if v12[v13] then
		return
	end

	if set[v13] then
		while not v12[v13] do
			task.wait()
		end
	else
		set[v13] = true
		v12[v13] = buildMap(v13)
	end
end

local function lightAt(data)
	if data.region == 1 or data.region == 2 then
		return 0.92 - data.t * 0.06 - data.a * 0.07 * data.a
	end

	if data.region == 4 then
		return 0.86
	end

	local v13 = math.abs(data.x - 145) / 89
	local v14 = 1.04 - v13 * 0.15 * v13 - (data.y - 8) * 0.06 / 214

	local v15 = math.clamp((v13 - 0.8) / 0.2, 0, 1)
	local v16 = math.clamp(1 - math.abs(data.y - 104) / 32, 0, 1)
	return v14 - v15 * 0.08 * v15 * (3 - v15 * 2) * v16 * v16 * (3 - v16 * 2)
end

local function keyOf(p) -- 2 equivalent calls inferred from this helper
	if p.packed then
		return "kit:" .. p.packed
	end

	if p.plain then
		return "plain:" .. p.plain:ToHex()
	end

	return "team"
end

local v13 = nil
local function paintModules()
	if v13 ~= nil then
		return v13 or nil
	end

	local clubKits = parent:FindFirstChild("ClubKits")
	local painter = clubKits and clubKits:FindFirstChild("Painter")
	local result

	if painter and painter:IsA("ModuleScript") then
		local success
		success, result = pcall(require, painter)

		if not success or type(result) ~= "table" then
			result = nil
		end
	end

	local kitSheet = clubKits and clubKits:FindFirstChild("KitSheet")
	local result2

	if kitSheet and kitSheet:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, kitSheet)

		if not success or type(result2) ~= "table" then
			result2 = nil
		end
	end

	local kitAnim = clubKits and clubKits:FindFirstChild("KitAnim")
	local result3

	if kitAnim and kitAnim:IsA("ModuleScript") then
		local success
		success, result3 = pcall(require, kitAnim)

		if not success or type(result3) ~= "table" then
			result3 = nil
		end
	end

	local bodyOldLook = ReplicatedStorage:GetAttribute("BodyOldLook") == true

	local v14 = not bodyOldLook and ReplicatedStorage:GetAttribute("BodyKitLook") ~= false
	local moduleScript = clubKits
		and clubKits:FindFirstChild(bodyOldLook and "KitLayout" or v14 and "KitLookLayout" or "LookLayout")
	local result4

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local success
		success, result4 = pcall(require, moduleScript)

		if not success or type(result4) ~= "table" then
			result4 = nil
		end
	end

	local clubKits2 = Game and Game:FindFirstChild("ClubKits")
	local result5

	if clubKits2 and clubKits2:IsA("ModuleScript") then
		local success
		success, result5 = pcall(require, clubKits2)

		if not success or type(result5) ~= "table" then
			result5 = nil
		end
	end

	if result and result2 and result5 and type(result2.kitColor) == "function" then
		local partInfo = result2.partInfo("Chest")
		local chest = table.clone(partInfo)
		chest.fullChest = true

		if result4 then
			if result4.fullChest ~= true then
				chest = partInfo
			end
		else
			chest = partInfo
		end

		v13 = {
			Painter = result,
			KitSheet = result2,
			KitAnim = result3,
			Kits = result5,
			layout = result4,
			pieces = {
				Chest = chest,
				Pelvis = result2.partInfo("Pelvis"),
				LeftUpperArm = result2.partInfo("LeftUpperArm"),
				RightUpperArm = result2.partInfo("RightUpperArm"),
				LeftForearm = result2.partInfo("LeftForearm"),
				RightForearm = result2.partInfo("RightForearm")
			}
		}
	else
		v13 = false
	end

	return v13 or nil
end

local function paintArt(p, buf: buffer)
	local v14

	if p.packed then
		v14 = paintModules()
	end

	local v15 = nil
	local v16 = nil
	local v17 = 0

	if v14 then
		local success, result = pcall(v14.Kits.unpackKit, p.packed)

		if success and result then
			v15 = v14.Painter.paintOf(result)
			v17 = v14.KitSheet.PATTERNS[v15.pattern] or 0
			v16 = {
				shirt = v15.shirt,
				accent = v15.accent,
				shorts = v15.shorts,
				socks = v15.socks,
				trim = false,
				trimColor = v15.trimColor or v15.accent,
				jointColor = v15.jointColor
			}
		end
	end

	local v18

	if v15 == nil or v15.long ~= true then
		v18 = false
	else
		v18 = type(v14.KitSheet.cuffSlot) == "function"
	end

	local clones = {}

	if v18 then
		ensureMap(true)

		for _, v19 in { "LeftForearm", "RightForearm" } do
			local clone3 = table.clone(v14.pieces[v19])
			clone3.cuff = v14.KitSheet.cuffSlot(v14.pieces[v19], v17)
			clones[v19] = clone3
		end
	end

	local v19 = v12[v18]
	local v20 = v14 and v15 and v14.KitSheet.MOVING[v17] == true
	local plain = p.plain
	local lastTime = os.clock()
	buffer.fill(buf, 0, 0)

	for i = 0, 183 do
		for j = 0, 231 do
			local v21 = v19[i * 232 + j]

			if not v21 then
				continue
			end

			local result

			if v21.region == 3 or v21.region == 4 and not v21.arm then
				if v16 then
					result = v16.jointColor or v16.accent
				elseif plain then
					result = plain:Lerp(Color3.new(1, 1, 1), 0.85)
				else
					result = color3
				end
			elseif v16 then
				local v22

				if v21.arm then
					v22 = v21.arm
				elseif v21.region == 1 then
					v22 = "LeftUpperArm"
				elseif v21.region == 2 then
					v22 = "RightUpperArm"
				elseif v21.p.Y < 4.7 and not (v14.layout and v14.layout.shorts) then
					v22 = "Pelvis"
				else
					v22 = "Chest"
				end

				local v23 = clones[v22] or v14.pieces[v22]
				local v24

				if v22 == "Pelvis" and v14.layout ~= nil and type(v14.layout.shirt) == "table" then
					v24 = v14.layout.shirt.Pelvis == true
				else
					v24 = false
				end

				local success
				success, result = pcall(v14.KitSheet.kitColor, v23, v21.p, v17, v16, v24 and -1e999 or nil)

				if not success then
					result = v16.shirt
				end

				if v20 and v14.KitAnim then
					local success2, result2, v25, v26 = pcall(
						v14.KitAnim.still,
						v15,
						v22,
						v23,
						v21.p,
						result.R,
						result.G,
						result.B,
						v24,
						v14.layout
					)

					if success2 then
						result = Color3.new(result2, v25, v26)
					end
				end
			elseif plain then
				result = plain
			else
				result = kit:Lerp(kit2, (math.clamp((v21.x / 290 + v21.y / 230 - 1) * 232 + 0.5, 0, 1)))
			end

			local v22 = lightAt(v21)
			local v23 = (i * 232 + j) * 4
			buffer.writeu8(buf, v23, (math.clamp(math.floor(result.R * v22 * 255 + 0.5), 0, 255)))
			buffer.writeu8(buf, v23 + 1, (math.clamp(math.floor(result.G * v22 * 255 + 0.5), 0, 255)))
			buffer.writeu8(buf, v23 + 2, (math.clamp(math.floor(result.B * v22 * 255 + 0.5), 0, 255)))
			buffer.writeu8(buf, v23 + 3, (math.floor(v21.cov * 255 + 0.5)))
		end

		if not (os.clock() - lastTime > 0.004) then
			continue
		end

		task.wait()
		lastTime = os.clock()
	end
end

local function child(instance, childName: string) -- 9 equivalent calls inferred from this helper
	if instance then
		return (instance:FindFirstChild(childName, true))
	end

	return nil
end

local function cleanTyped(text: string) -- 1 equivalent call inferred from this helper
	local v14 = string.gsub(text, "%D", "")

	if #v14 > 2 then
		v14 = string.sub(v14, -2)
	end

	if #v14 == 2 and string.sub(v14, 1, 1) == "0" and v14 ~= "00" then
		return (string.sub(v14, 2))
	end

	return v14
end

function Kit.start(data)
	local page = data.page
	local v14 = child(page, "Shirt") -- inferred equivalent call
	local art = v14 and v14:FindFirstChild("Art")
	local shadow = v14 and v14:FindFirstChild("Shadow")
	local number = v14 and v14:FindFirstChild("Number")
	local caret = v14 and v14:FindFirstChild("Caret")
	local entry = v14 and v14:FindFirstChild("Entry")
	local placeholder = v14 and v14:FindFirstChild("Placeholder")
	local nextSelectionLeft = child(page, "Minus") -- inferred equivalent call
	local nextSelectionRight = child(page, "Plus") -- inferred equivalent call
	local v15 = child(page, "NoNumber") -- inferred equivalent call
	local v16 = child(page, "ClubBanner") -- inferred equivalent call
	local v17 = child(page, "JoinCard") -- inferred equivalent call

	if not (v14 and art and number and entry and nextSelectionLeft and nextSelectionRight and v15 and v16 and v17) then
		warn("[Locker] GameUI.Locker.Pages.Kit is missing a piece: the KIT page is off")
		return nil
	end

	local uiStroke = number:FindFirstChildOfClass("UIStroke")
	number.FontFace = rbxassetfontsfamiliesOswaldjson
	local clubs = parent and parent:FindFirstChild("Clubs")
	local result

	if clubs and clubs:IsA("ModuleScript") then
		local success
		success, result = pcall(require, clubs)

		if not success or type(result) ~= "table" then
			result = nil
		end
	else
		result = nil
	end

	local clubs2 = Game and Game:FindFirstChild("Clubs")
	local result2

	if clubs2 and clubs2:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, clubs2)

		if not success or type(result2) ~= "table" then
			result2 = nil
		end
	else
		result2 = nil
	end

	local clubKits = Game and Game:FindFirstChild("ClubKits")
	local result3

	if clubKits and clubKits:IsA("ModuleScript") then
		local success
		success, result3 = pcall(require, clubKits)

		if not success or type(result3) ~= "table" then
			result3 = nil
		end
	else
		result3 = nil
	end

	local v18 = nil

	if result and type(result.onState) == "function" then
		result.onState(function(p)
			local v19

			if type(p) == "table" and type(p.club) == "table" then
				v19 = p.club
			end

			v18 = v19
		end)
	end

	local function playLook(flag: boolean?)
		if v18 == nil and (not result2 or LocalPlayer:GetAttribute(result2.CLUB_ID) == nil) then
			return {}
		end

		if v18 and type(v18.look) == "table" and type(v18.look.home) == "table" and result3 then
			local success, result4 = pcall(result3.packKit, v18.look.home)

			if success and type(result4) == "string" then
				return { packed = result4 }
			end
		end

		local character = LocalPlayer.Character
		local clubKit = character and character:GetAttribute("ClubKit")

		if type(clubKit) == "string" and clubKit ~= "" then
			return { packed = clubKit }
		end

		if v18 and result2 and result2.validColor and result2.validColor(v18.color) then
			return { plain = result2.color(v18.color) }
		end

		if flag then
			return {}
		end

		return { plain = kit2 }
	end

	local v19 = nil
	local buf = buffer.create(170752)
	local v20 = nil
	local v21 = false
	local v22 = nil
	local v23 = {}
	local function paint(p) -- 1 equivalent call inferred from this helper
		v23 = p
		v22 = keyOf(p) -- inferred equivalent call

		if v21 or v22 == v20 then
			return
		end

		v21 = true
		task.spawn(function()
			while v22 ~= v20 do
				local v24 = v22
				local v25 = v23
				ensureMap()

				if not v19 then
					local success, result4 = pcall(function()
						return AssetService:CreateEditableImage({ Size = Vector2.new(232, 184) })
					end)

					if success and result4 then
						v19 = result4
						local content = Content.fromObject(result4)
						art.ImageContent = content

						if shadow then
							shadow.ImageContent = content
						end
					else
						local v26 = art
						v26.BackgroundTransparency = 0
						local backgroundColor

						if v25.packed and result3 then
							local success2, result5 = pcall(result3.unpackKit, v25.packed)

							if success2 and result5 then
								backgroundColor = result3.rgb(result5, "s")
							else
								backgroundColor = kit2
							end
						else
							backgroundColor = v25.plain or kit2
						end

						v26.BackgroundColor3 = backgroundColor

						v20 = v24
						break
					end
				end

				local success, result4 = pcall(paintArt, v25, buf)

				if success then
					v19:WritePixelsBuffer(Vector2.zero, Vector2.new(232, 184), buf)
					v20 = v24
				else
					warn("[Locker] the KIT page's shirt: " .. tostring(result4))
					break
				end
			end

			v21 = false
		end)
	end

	local flag = false
	local function numberColors(p)
		if p.packed then
			local colors, v24 = KitNumber.colors(nil, p.packed)
			return colors, v24
		end

		if not p.plain then
			return Color3.fromHex("F4F4F2"), nil
		end

		local colors, v24 = KitNumber.colors(nil, nil, p.plain)
		return colors, v24
	end

	local function drawNumber()
		local number2 = data.number()
		local text = not flag and (number2 or "") or entry.Text
		number.Text = text
		local v24 = v23
		local textColor, v25

		if v24.packed then
			textColor, v25 = KitNumber.colors(nil, v24.packed)
		elseif v24.plain then
			textColor, v25 = KitNumber.colors(nil, nil, v24.plain)
		else
			textColor = Color3.fromHex("F4F4F2")
		end

		number.TextColor3 = textColor

		if uiStroke then
			uiStroke.Color = v25 or color
			uiStroke.Transparency = v25 and 0 or 0.55
			uiStroke.Thickness = math.max(1, (math.floor(number.AbsoluteSize.Y * 0.025 + 0.5)))
		end

		if placeholder then
			placeholder.Visible = text == "" and not flag
		end

		local mark = v15:FindFirstChild("Mark", true)

		if mark and mark:IsA("GuiObject") then
			mark.Visible = number2 == nil
		end
	end
	local function setNumber(p: string?) -- 4 equivalent calls inferred from this helper
		local valid = KitNumber.valid(p)

		if valid ~= data.number() then
			data.setNumber(valid)
		end

		drawNumber()
	end

	local flag2 = false
	entry.ClearTextOnFocus = false
	entry.TextTransparency = 1
	entry:GetPropertyChangedSignal("Text"):Connect(function()
		if flag2 then
			return
		end

		local text = cleanTyped(entry.Text) -- inferred equivalent call

		if text ~= entry.Text then
			flag2 = true
			entry.Text = text
			entry.CursorPosition = #text + 1
			flag2 = false
		end

		if flag then
			if text == "" then
				text = nil
			end

			setNumber(text) -- inferred equivalent call
		end
	end)
	entry.Focused:Connect(function()
		flag = true
		flag2 = true
		entry.Text = data.number() or ""
		entry.CursorPosition = #entry.Text + 1
		flag2 = false
		drawNumber()
	end)
	entry.FocusLost:Connect(function()
		flag = false
		drawNumber()
	end)

	if caret then
		RunService.RenderStepped:Connect(function()
			if not (page.Visible and page:IsDescendantOf(game)) then
				return
			end

			local visible = flag and os.clock() % 1.06 < 0.53
			caret.Visible = visible

			if visible then
				local x = number.TextBounds.X
				caret.Position = UDim2.new(
					0.5,
					math.floor(x / 2 + number.AbsoluteSize.Y * 0.04),
					caret.Position.Y.Scale,
					0
				)
			end
		end)
	end

	local function stepper(instance, p: number)
		local count = 0
		local flag3 = false
		Button.bind(instance, {
			onActivated = function()
				if flag3 then
					flag3 = false
					return
				end

				if flag then
					entry:ReleaseFocus()
				end

				setNumber(KitNumber.step(data.number(), p)) -- inferred equivalent call
			end
		})

		instance.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
				return
			end

			count += 1
			local v24 = count
			flag3 = false
			task.delay(0.42, function()
				while count == v24 and instance:IsDescendantOf(game) and page.Visible do
					flag3 = true
					setNumber(KitNumber.step(data.number(), p)) -- inferred equivalent call
					task.wait(0.07)
				end
			end)
		end)
		instance.InputEnded:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
				count += 1
			end
		end)
	end
	stepper(nextSelectionLeft, -1)
	stepper(nextSelectionRight, 1)
	Button.bind(v15, {
		onActivated = function()
			if flag then
				entry:ReleaseFocus()
			end

			setNumber(nil) -- inferred equivalent call
		end
	})

	entry.NextSelectionLeft = nextSelectionLeft
	entry.NextSelectionRight = nextSelectionRight
	nextSelectionLeft.NextSelectionRight = entry
	nextSelectionRight.NextSelectionLeft = entry

	local function drawClub(p)
		local visible = p.packed ~= nil or p.plain ~= nil
		v16.Visible = visible
		v17.Visible = not visible

		if not visible then
			return
		end

		local v24 = child(v16, "Name") -- inferred equivalent call

		if v24 then
			local v25

			if v18 and type(v18.name) == "string" then
				v25 = v18.name
			else
				v25 = LocalPlayer:GetAttribute("ClubName")
			end

			v24.Text = type(v25) ~= "string" and "" or string.upper(v25)
		end

		local v25 = child(v16, "Fill") -- inferred equivalent call
		local uiGradient = v25 and v25:FindFirstChildOfClass("UIGradient")
		local v26 = p.plain

		if p.packed and result3 then
			local success, result4 = pcall(result3.unpackKit, p.packed)

			if success and result4 then
				v26 = result3.rgb(result4, "s")
			end
		end

		if v25 and v26 then
			v25.BackgroundColor3 = Color3.new(1, 1, 1)

			if uiGradient then
				uiGradient.Color = ColorSequence.new(
					v26:Lerp(Color3.new(1, 1, 1), 0.08),
					v26:Lerp(Color3.new(0, 0, 0), 0.38)
				)
			end

			local v27 = result2 and result2.isLight and result2.isLight(v26)

			if v24 then
				local textColor = if v27 then color else color2
				v24.TextColor3 = textColor
			end
		end
	end

	local v24 = child(v17, "Open") -- inferred equivalent call

	if v24 then
		Button.bind(v24, {
			onActivated = function()
				data.leave()

				if result and type(result.open) == "function" then
					task.defer(result.open)
				end
			end
		})
	end

	local v25 = false
	local v26 = nil
	local v27 = nil
	local function tint(instance, kitColor: Color3)
		instance:SetAttribute("KitColor", kitColor)

		for _, childName in MannequinRig.COLOR_SLOTS.Kit do
			local part = instance:FindFirstChild(childName)

			if part and part:IsA("BasePart") then
				BodyLook.setColor(part, kitColor)
			end
		end

		KitNumber.recolor(instance)
	end
	local function wearPlay(p)
		local v28 = playLook()
		v27 = nil

		if v28.packed then
			local kit3 = kit2

			if result3 then
				local success, result4 = pcall(result3.unpackKit, v28.packed)

				if success and result4 then
					kit3 = result3.rgb(result4, "s")
				end
			end

			MannequinRig.applyColors(p, { Kit = kit3, ClubKit = v28.packed })
		elseif v28.plain then
			MannequinRig.applyColors(p, { Kit = v28.plain })
		else
			local teamColor = data.teamColor()
			MannequinRig.applyColors(p, { Kit = teamColor })
			v27 = teamColor
		end

		KitNumber.wear(p, data.number())
	end

	local v28 = nil
	local function refresh()
		local v29 = playLook()
		paint(v29) -- inferred equivalent call
		v23 = v29
		drawClub(v29)
		drawNumber()
		local v30 = keyOf(v29) -- inferred equivalent call

		if v26 and v26.Parent and v30 ~= v28 then
			v28 = v30
			wearPlay(v26)
		end
	end

	if result and type(result.onState) == "function" then
		result.onState(function()
			if v25 then
				task.defer(refresh)
			end
		end)
	end

	LocalPlayer:GetAttributeChangedSignal(not result2 and "ClubId" or result2.CLUB_ID):Connect(function()
		if v25 then
			refresh()
		end
	end)
	number:GetPropertyChangedSignal("AbsoluteSize"):Connect(drawNumber)

	task.delay(8, ensureMap)

	local v29 = {
		shown = function(flag3: boolean, p)
			v25 = flag3

			if not flag3 then
				p = nil
			end

			v26 = p

			if flag3 then
				v28 = nil
				refresh()
			else
				if flag then
					entry:ReleaseFocus()
				end

				v27 = nil
			end
		end,
		dress = function(p)
			if p then
				KitNumber.wear(p, data.number())
			end

			drawNumber()
		end,
		step = function(p)
			if not (v25 and p and v27) then
				return
			end

			local teamColor = data.teamColor()

			if teamColor ~= v27 then
				v27 = teamColor
				tint(p, teamColor)
			end
		end,
		first = function()
			return nextSelectionRight
		end,
		look = function()
			return playLook(true)
		end
	}

	drawNumber()
	return v29
end

Kit.cleanTyped = cleanTyped

return Kit