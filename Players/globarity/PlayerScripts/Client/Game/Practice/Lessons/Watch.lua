local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Game = script:FindFirstAncestor("Game")
local Game2 = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Practice = require((Game2:WaitForChild("Practice")))

local Watch = {}
Watch.active = false
Watch.on = nil
Watch.SPRINT = 21
Watch.GOAL_WAIT = 4
Watch.PASS_WAIT = 7
Watch.RING_WAIT = 11
Watch.SHOT_WAIT = 7
Watch.groundY = 0
Watch.LOW = 0.25
Watch.HIGH = 0.5
local count = 0
local function push(kind: string, options)
	if not Watch.active then
		return
	end

	count += 1
	local v = options or {}
	v.seq = count
	v.t = os.clock()
	v.kind = kind
	local on = Watch.on

	if on then
		local success, result = pcall(on, v)

		if not success then
			warn("[Lessons] " .. kind .. ": " .. tostring(result))
		end
	end
end
Watch.push = push

local function optional(instance, childName: string)
	local moduleScript = instance:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

local v = nil
local v2 = nil
local v3 = nil
local v4 = nil
local v5 = nil

function Watch.root()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if characterRoot and characterRoot:IsA("BasePart") then
		return characterRoot
	end

	return nil
end

function Watch.ballPart()
	local part = CollectionService:GetTagged("SoccerBall")[1]
	return if part and part:IsA("BasePart") then part else nil
end

function Watch.ballAt()
	if v2 and type(v2.getPosition) == "function" then
		local success, result = pcall(v2.getPosition)

		if success and typeof(result) == "Vector3" then
			return result
		end
	end

	local ballPart = Watch.ballPart()
	return if ballPart then ballPart.Position else nil
end

local function myId() -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local attribute = character and character:GetAttribute(not v5 and "DribbleId" or v5.ATTR_CHARACTER_ID)

	if type(attribute) == "number" and attribute ~= 0 then
		return attribute
	end

	return nil
end

function Watch.hasBall(): boolean
	local attribute = myId() -- inferred equivalent call
	local ballPart = Watch.ballPart()
	return attribute ~= nil
		and ballPart ~= nil
		and ballPart:GetAttribute(not v5 and "Possessor" or v5.ATTR_POSSESSOR) == attribute
end

function Watch.otherHasBall(): boolean
	local ballPart = Watch.ballPart()
	local attribute = ballPart and ballPart:GetAttribute(not v5 and "Possessor" or v5.ATTR_POSSESSOR)
	return type(attribute) == "number" and attribute ~= 0 and attribute ~= myId() -- inferred equivalent call
end

function Watch.speed()
	local root = Watch.root()

	if not root then
		return 0
	end

	local assemblyLinearVelocity = root.AssemblyLinearVelocity
	return Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude
end

local v6 = nil
function Watch.sprinting()
	if not (v6 and v6.Parent) then
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local mannequin = playerScripts and playerScripts:FindFirstChild("Mannequin")
		local sprint = mannequin and mannequin:FindFirstChild("Sprint")

		if not (sprint and sprint:IsA("InputAction")) then
			sprint = nil
		end

		v6 = sprint
	end

	local v7

	if v6 then
		local success, result = pcall(function()
			return v6:GetState()
		end)
		v7 = success and result == true
	else
		v7 = false
	end

	return Watch.speed() >= Watch.SPRINT or v7 and Watch.speed() >= Watch.SPRINT - 4
end

function Watch.locked()
	if not v or type(v.isLocked) ~= "function" then
		return false
	end

	local success, result = pcall(v.isLocked)
	return success and result == true
end

local function flat(vector3: Vector3) -- 16 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function crossed(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3): boolean
	local function side(vector3_5: Vector3, vector3_6: Vector3, vector3_7: Vector3) -- 4 equivalent calls inferred from this helper
		return (vector3_7.X - vector3_6.X) * (vector3_5.Z - vector3_6.Z) - (vector3_7.Z - vector3_6.Z) * (vector3_5.X - vector3_6.X)
	end

	local v7 = side(vector3, vector3_3, vector3_4) -- inferred equivalent call
	local v8 = side(vector3_2, vector3_3, vector3_4) -- inferred equivalent call
	local v9 = side(vector3_3, vector3, vector3_2) -- inferred equivalent call
	local v10 = side(vector3_4, vector3, vector3_2) -- inferred equivalent call

	if v7 > 0 and v8 <= 0 or v7 < 0 and v8 >= 0 then
		if v9 > 0 and v10 <= 0 then
			return true
		elseif v9 < 0 then
			return v10 >= 0
		else
			return false
		end
	else
		return false
	end
end

Watch.crossed = crossed

local function skillName(attribute)
	if type(attribute) ~= "string" or attribute == "" then
		return nil
	end

	if v3 and type(v3.decode) == "function" then
		local success, result = pcall(v3.decode, attribute)

		if success and type(result) == "table" and type(result.name) == "string" then
			return result.name
		end
	end

	local v7 = string.split(attribute, ";")[1]
	return if v7 ~= "" then v7 else nil
end

local function watchBody(character)
	local v7 = not (v3 and v3.ATTRIBUTE) and "SkillMove" or v3.ATTRIBUTE
	character:GetAttributeChangedSignal(v7):Connect(function()
		local name = skillName(character:GetAttribute(v7))

		if name then
			push("skill", { name = name, speed = Watch.speed(), locked = Watch.locked() })
		end
	end)
	local v8 = not (v4 and v4.ATTRIBUTE) and "KeeperMove" or v4.ATTRIBUTE
	character:GetAttributeChangedSignal(v8):Connect(function()
		local attribute = character:GetAttribute(v8)

		if type(attribute) == "string" and attribute ~= "" then
			push("dive", { dive = string.split(attribute, ";")[1] })
		end
	end)

	local was = character:GetAttribute("AIKeeperAct")
	character:GetAttributeChangedSignal("AIKeeperAct"):Connect(function()
		local aiKeeperAct = character:GetAttribute("AIKeeperAct")
		push("act", {
			act = type(aiKeeperAct) ~= "string" and "" or aiKeeperAct,
			was = was
		})
		was = aiKeeperAct
	end)
	character:GetAttributeChangedSignal("BodyState"):Connect(function()
		if character:GetAttribute("BodyState") == "Diving" then
			push("diving", {})
		end
	end)
end

local function result(value)
	if type(value) ~= "string" then
		return nil
	end

	local v7, v8, v9 = string.match(value, "^(%d+)|([^|]*)|(.*)$")
	return tonumber(v7), v8, v9
end

local flag = false
function Watch.install()
	if flag then
		return
	end

	flag = true
	local gameCamera = Game:FindFirstChild("GameCamera")
	local result2

	if gameCamera and gameCamera:IsA("ModuleScript") then
		local success
		success, result2 = pcall(require, gameCamera)

		if not success or type(result2) ~= "table" then
			result2 = nil
		end
	end

	v = result2
	local ballView = Game:FindFirstChild("BallView")
	local result3

	if ballView and ballView:IsA("ModuleScript") then
		local success
		success, result3 = pcall(require, ballView)

		if not success or type(result3) ~= "table" then
			result3 = nil
		end
	end

	v2 = result3
	local skillMoves = Game2:FindFirstChild("SkillMoves")
	local result4

	if skillMoves and skillMoves:IsA("ModuleScript") then
		local success
		success, result4 = pcall(require, skillMoves)

		if not success or type(result4) ~= "table" then
			result4 = nil
		end
	end

	v3 = result4
	local keeperDives = Game2:FindFirstChild("KeeperDives")
	local result5

	if keeperDives and keeperDives:IsA("ModuleScript") then
		local success
		success, result5 = pcall(require, keeperDives)

		if not success or type(result5) ~= "table" then
			result5 = nil
		end
	end

	v4 = result5
	local dribble = Game2:FindFirstChild("Dribble")
	local result6

	if dribble then
		local rules = dribble:FindFirstChild("Rules")

		if rules and rules:IsA("ModuleScript") then
			local success
			success, result6 = pcall(require, rules)

			if not success or type(result6) ~= "table" then
				result6 = nil
			end
		end
	end

	v5 = result6
	local dribbleClient = Game:FindFirstChild("DribbleClient")
	local result7

	if dribbleClient and dribbleClient:IsA("ModuleScript") then
		local success
		success, result7 = pcall(require, dribbleClient)

		if not success or type(result7) ~= "table" then
			result7 = nil
		end
	end

	if result7 and type(result7.strike) == "function" then
		local strike = result7.strike
		local strikeFree = result7.strikeFree
		function result7.strike(pos: Vector3, vel: Vector3, vector3: Vector3?, family: string?, p: number)
			local v7 = strike(pos, vel, vector3, family, p)

			if v7 and Watch.active and family ~= nil then
				push("kick", { family = family, free = false, pos = pos, vel = vel })
			end

			return v7
		end

		if type(strikeFree) == "function" then
			function result7.strikeFree(pos: Vector3, vel: Vector3, vector3: Vector3, family: string, p: number)
				local v7 = strikeFree(pos, vel, vector3, family, p)

				if v7 and Watch.active then
					push("kick", { family = family, free = true, pos = pos, vel = vel })
				end

				return v7
			end
		end
	else
		warn("[Lessons] no DribbleClient.strike to watch: kick lessons can't judge")
	end

	if v4 and type(v4.begin) == "function" then
		local begin = v4.begin
		function v4.begin(p, dive: string, ...)
			local v7 = begin(p, dive, ...)

			if v7 and Watch.active and type(p) == "table" and p.model == LocalPlayer.Character then
				push("dive", { dive = dive })
			end

			return v7
		end
	end

	if LocalPlayer.Character then
		watchBody(LocalPlayer.Character)
	end

	LocalPlayer.CharacterAdded:Connect(watchBody)

	for k, attributeName in { free = Practice.FREE.Result, defend = Practice.DEFEND.Result } do
		LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
			local attribute = LocalPlayer:GetAttribute(attributeName)
			local v7, line, v8

			if type(attribute) == "string" then
				local v9
				v9, v7, line = string.match(attribute, "^(%d+)|([^|]*)|(.*)$")
				v8 = tonumber(v9)
			end

			if v8 then
				push(k, { n = v8, result = v7, line = line })
			end
		end)
	end

	for k, v7 in { poke = "PokeReadyAt", slide = "SlideReadyAt" } do
		LocalPlayer:GetAttributeChangedSignal(v7):Connect(function()
			push(k, {})
		end)
	end

	task.spawn(function()
		local child = workspace:WaitForChild(Practice.FOLDER, 30)

		if child then
			local result8 = Practice.ATTR.Result
			child:GetAttributeChangedSignal(result8):Connect(function()
				local attribute = child:GetAttribute(result8)
				local v7, line, v8

				if type(attribute) == "string" then
					local v9
					v9, v7, line = string.match(attribute, "^(%d+)|([^|]*)|(.*)$")
					v8 = tonumber(v9)
				end

				if v8 then
					push("drill", { n = v8, result = v7, line = line })
				end
			end)
		end
	end)

	task.spawn(function()
		local kickCancel = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("KickCancel", 30)
		local cancel = kickCancel and kickCancel:WaitForChild("Cancel", 10)

		if cancel and cancel:IsA("InputAction") then
			cancel.Pressed:Connect(function()
				push("cancel", {})
			end)
		end
	end)
end

local function baseOf(name: string) -- 1 equivalent call inferred from this helper
	local v7 = name:gsub("Lock$", ""):gsub("Sprint$", "")
	return if v7:sub(1, 4) == "Fake" then "Fake" else v7
end

local v7 = {
	Chop = "a chop",
	StepOver = "a step over",
	Elastico = "an elastico",
	Rainbow = "a rainbow flick",
	Roulette = "a roulette",
	Cruyff = "a Cruyff turn",
	KnockOn = "a knock-on",
	Croqueta = "a croqueta",
	Fake = "a fake step over"
}

local v8 = {
	Laced = "a driven shot",
	Power = "a power shot",
	Finesse = "a finesse shot",
	Trivela = "a trivela",
	Chip = "a chip",
	Lofted = "a lofted kick",
	Backheel = "a backheel",
	RunInside = "a running kick",
	RunOutside = "a running kick",
	Volley = "a volley",
	SideVolley = "a volley",
	VolleyPass = "a volley",
	VolleyPush = "a volley",
	Header = "a header",
	JumpHeader = "a header",
	RunningHeader = "a header",
	DivingHeader = "a diving header",
	Bicycle = "a bicycle kick"
}

local v9 = { Low = "low", Mid = "medium", High = "high" }

function Watch.judge(spec, data)
	local kind = spec.kind
	local v10 = { spec = spec, started = os.clock() }
	local miss = spec.miss

	if kind == "reach" then
		local lastTime = -1e999
		function v10.step()
			local root = Watch.root()

			if not root then
				return nil
			end

			if Watch.sprinting() then
				lastTime = os.clock()
			end

			local ring, v11 = data.ring(spec.ring or 1)

			if v11 < flat(root.Position - ring).Magnitude or spec.ball and not Watch.hasBall() then -- inferred equivalent call
				return nil
			end

			if spec.lock and not Watch.locked() then
				return { miss = "Turn on shift lock first." }
			end

			if spec.sprint and os.clock() - lastTime > 0.8 then
				return { miss = "Sprint all the way there." }
			end

			return { ok = true }
		end
	elseif kind == "possess" then
		function v10.step()
			if Watch.hasBall() then
				return { ok = true }
			end

			return nil
		end
	elseif kind == "gates" then
		local v11 = 1
		local v12 = nil
		function v10.step()
			local root = Watch.root()

			if not root then
				return nil
			end

			local v13 = flat(root.Position) -- inferred equivalent call
			local v14 = v12
			v12 = v13

			if not v14 then
				return nil
			end

			local gate, v15 = data.gate(v11)

			if not (gate and v15 and crossed(v14, v13, flat(gate), flat(v15))) then -- inferred equivalent call
				return nil
			end

			if not Watch.hasBall() then
				return { miss = "Take the ball through with you." }
			end

			v11 += 1

			if v11 > data.gates() then
				return { ok = true }
			end

			v10.progress = v11 - 1

			return nil
		end
	elseif kind == "still" then
		local v11 = nil
		function v10.step()
			local root = Watch.root()
			local ring, v12 = data.ring(spec.ring or 1)
			local v13

			if root == nil then
				v13 = false
			else
				v13 = flat(root.Position - ring).Magnitude <= v12 + 1 -- inferred equivalent call
			end

			if v13 and Watch.hasBall() and Watch.speed() < 1.5 then
				v11 = v11 or os.clock()

				if os.clock() - v11 > 0.4 then
					return { ok = true }
				end
			else
				v11 = nil
			end

			return nil
		end
	elseif kind == "cancel" then
		function v10.event(p)
			if p.kind == "cancel" then
				return { ok = true }
			end

			if p.kind == "kick" then
				return { miss = "Cancel it before you let go." }
			end

			return nil
		end
	elseif kind == "skill" or kind == "chain" then
		local t = nil
		function v10.event(data2)
			if data2.kind ~= "skill" then
				return nil
			end

			if kind == "chain" then
				local v11 = t
				t = data2.t

				if v11 and data2.t - v11 <= (spec.within or 1.8) then
					return { ok = true }
				end

				return nil
			else
				local v11 = baseOf(data2.name) -- inferred equivalent call

				if table.find(spec.moves, v11) then
					if spec.pace == "sprint" and not string.find(data2.name, "Sprint") then
						return { miss = "Faster: do it at a full sprint." }
					end

					if spec.pace == "lock" and not string.find(data2.name, "Lock") then
						return { miss = "Turn on shift lock first." }
					end

					return { ok = true }
				else
					local v12

					if type(spec.said) == "table" then
						v12 = spec.said[v11]
					end

					return {
						miss = v12 or "That was " .. (v7[v11] or "another move") .. ". Try again."
					}
				end
			end
		end
	elseif kind == "kick" then
		local v11 = nil
		local v12 = false
		local v13 = nil
		local v14 = false
		local v15 = 0
		function v10.event(data2)
			if data2.kind == "skill" then
				v12 = true
				return nil
			end

			if data2.kind == "goal" then
				if not v11 or spec.out ~= "goal" then
					return nil
				end

				local v16

				if type(data2.goalHeight) == "number" and data2.goalHeight > 0 then
					v16 = data2.goalHeight
				else
					v16 = data.goalHeight()
				end

				if spec.zone == "low" and data2.height > Watch.LOW * v16 then
					return { miss = "Too high. Look down to keep it low." }
				end

				if spec.zone == "high" and data2.height < Watch.HIGH * v16 then
					return { miss = "Too low. Look up to lift it." }
				end

				return { ok = true }
			end

			if data2.kind ~= "kick" then
				return nil
			end

			if v11 then
				if spec.out == "gate" or spec.out == "ring" or spec.out == "land" then
					return {
						miss = miss or "Try again."
					}
				end
			else
				if spec.families and not table.find(spec.families, data2.family) then
					local v16 = v8[data2.family or ""]
					return {
						miss = (not v16 and "" or "That was " .. v16 .. ". ") .. (miss or "Try again.")
					}
				end

				if spec.free and not data2.free then
					return {
						miss = miss or "Kick it first time, without stopping it."
					}
				end

				if spec.skill and not v12 then
					return {
						miss = miss or "Use a skill move first."
					}
				end

				if spec.out == "any" then
					return { ok = true }
				end

				v11 = data2
				v13 = Watch.ballAt()
			end

			return nil
		end

		function v10.step(p: number)
			local v16 = v11

			if v16 then
				local v17 = os.clock() - v16.t

				if spec.out == "goal" then
					if not (Watch.GOAL_WAIT < v17) then
						return nil
					end

					local _zone = spec.zone
					return { miss = "No goal. Try again." }
				else
					local ballAt = Watch.ballAt()

					if not ballAt then
						return nil
					end

					local v18 = v13 or ballAt
					v13 = ballAt

					if Watch.otherHasBall() or v17 > 0.4 and Watch.hasBall() then
						return {
							miss = miss or "Try again."
						}
					end

					if spec.out == "gate" then
						local gate, v19 = data.gate(spec.gate or 1)

						if gate and v19 and crossed(flat(v18), flat(ballAt), flat(gate), flat(v19)) then -- inferred equivalent call
							return { ok = true }
						end
					elseif spec.out == "ring" then
						local ring, v19 = data.ring(spec.ring or 1)
						v15 = not (flat(ballAt - v18).Magnitude / math.max(p, 0.001) < 1.2) and 0 or v15 + p -- inferred equivalent call

						if v15 > 0.3 then
							if flat(ballAt - ring).Magnitude <= v19 + 0.5 then -- inferred equivalent call
								return { ok = true }
							end

							local root = Watch.root()
							local v20

							if root == nil then
								v20 = false
							else
								v20 = flat(ballAt - root.Position).Magnitude < flat(ring - root.Position).Magnitude -- inferred equivalent call
							end

							return {
								miss = v20 and "A little harder." or "A little softer."
							}
						end
					elseif spec.out == "land" then
						local ballPart = Watch.ballPart()
						local v19 = ballAt.Y - Watch.groundY - (not ballPart and 1 or ballPart.Size.Y / 2)

						if v19 > 2 then
							v14 = true
						elseif v14 and v19 < 0.5 then
							local ring, v20 = data.ring(spec.ring or 1)

							if flat(ballAt - ring).Magnitude <= v20 + 1 then -- inferred equivalent call
								return { ok = true }
							end

							local root = Watch.root()
							local v21

							if root == nil then
								v21 = false
							else
								v21 = flat(ballAt - root.Position).Magnitude < flat(ring - root.Position).Magnitude -- inferred equivalent call
							end

							return {
								miss = v21 and "Short. Charge it more." or "Too far. Charge it less."
							}
						end
					end

					local v19

					if spec.out == "ring" then
						v19 = Watch.RING_WAIT
					else
						v19 = Watch.PASS_WAIT
					end

					if v19 < v17 then
						return {
							miss = miss or "Try again."
						}
					end

					return nil
				end
			elseif spec.beaten and Watch.otherHasBall() then
				return { miss = spec.beaten }
			else
				return nil
			end
		end
	elseif kind == "defend" then
		local v11 = false
		local v12 = false
		function v10.event(data2)
			if data2.kind == "poke" then
				v11 = true
			elseif data2.kind == "slide" then
				v12 = true
			elseif data2.kind == "defend" then
				local result2 = data2.result
				local v13 = v11
				local v14 = v12
				v11 = false
				v12 = false

				if result2 == "stop" then
					if spec.used == "poke" and not v13 then
						return {
							miss = miss or "Win it with a poke this time."
						}
					end

					if spec.used == "slide" and not v14 and data2.line ~= "TACKLE!" then
						return {
							miss = miss or "Win it with a slide this time."
						}
					end

					return { ok = true }
				end

				if result2 == "foul" then
					return { miss = "Foul! Get the ball, not the legs." }
				elseif result2 == "goal" then
					return { miss = "Goal. Stay between them and your goal." }
				elseif result2 == "save" then
					return { miss = "Your keeper saved it. Win the ball before the shot." }
				end

				return { retry = true }
			end

			return nil
		end
	elseif kind == "save" then
		local diveSet = {}
		local v11 = false
		local t = nil
		local t2 = nil
		function v10.event(data2)
			if data2.kind == "shot" then
				t2 = data2.t
			elseif data2.kind == "dive" then
				diveSet[data2.dive] = true
				v11 = true

				if data2.dive == "Smother" or data2.dive == "Block" then
					t = data2.t
				end
			elseif data2.kind == "diving" then
				v11 = true
			elseif data2.kind == "free" then
				local result2 = data2.result

				if result2 == "catch" or result2 == "save" then
					if spec.catch and result2 ~= "catch" then
						return { miss = "Saved, but get in line so it goes into your hands." }
					end

					if spec.dive and not diveSet[spec.dive] then
						local v12 = nil

						for k in diveSet do
							v12 = v9[k] or v12
						end

						if v12 then
							return {
								miss = "That was a " .. v12 .. " dive. Use the " .. (v9[spec.dive] or "") .. " one."
							}
						end

						if not v11 then
							return { miss = "Dive for it this time." }
						end
					end

					if spec.smother and not t then
						return { miss = "Smother it: move at the ball and press smother." }
					end

					return { ok = true }
				elseif result2 == "goal" then
					return { miss = "Goal. Try again." }
				else
					return { retry = true }
				end
			end

			return nil
		end

		function v10.step()
			if spec.smother and t and Watch.hasBall() and os.clock() - t < 3 then
				return { ok = true }
			end

			if t2 and os.clock() - t2 > Watch.SHOT_WAIT then
				return { retry = true }
			end

			return nil
		end
	elseif kind == "hands" then
		local v11 = false
		local t = nil
		local v12 = { roll = "a roll", throw = "a throw", punt = "a punt" }
		function v10.event(data2)
			if data2.kind == "shot" then
				t = data2.t
			elseif data2.kind == "free" then
				if data2.result == "catch" then
					v11 = true
				else
					if data2.result == "save" or data2.result == "goal" then
						return { miss = "Catch it first: get in line with the shot." }
					end

					if data2.result == "miss" then
						return { retry = true }
					end
				end
			elseif data2.kind == "act" then
				local act = data2.act

				if act == "hold" then
					v11 = true
					return nil
				end

				if not v11 then
					return nil
				end

				local v13 = act == "" and data2.was == "hold" and "drop" or act

				if v13 == spec.act then
					return { ok = true }
				end

				if v12[v13] then
					return {
						miss = "That was " .. v12[v13] .. ". Try again."
					}
				end

				if v13 == "drop" then
					return { miss = "You dropped it. Try again." }
				end
			end

			return nil
		end

		function v10.step()
			if v11 or not (t and os.clock() - t > Watch.SHOT_WAIT) then
				return nil
			end

			return { retry = true }
		end
	elseif kind == "drill" then
		function v10.event(p)
			if p.kind ~= "drill" then
				return nil
			end

			if p.result == "catch" or p.result == "save" then
				return { ok = true }
			end

			if p.result == "goal" then
				return { miss = "Goal. Here comes the next one." }
			end

			return { retry = true }
		end
	end

	v10.event = v10.event or function(): nil
		return nil
	end

	v10.step = v10.step or function(): nil
		return nil
	end

	return v10
end

return Watch