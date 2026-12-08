local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local ProMode = require((Game:WaitForChild("ProMode")))
local Pitch = require((Game.ProMode:WaitForChild("Pitch")))

local LocalPlayer = Players.LocalPlayer

local HeldMove = script.Parent.Parent:FindFirstChild("HeldMove")

local SetPiece = {
	ARRIVE = 0.55,
	SLOW = 5,
	SLOWEST = 0.35,
	TURN = 0.6,
	RING_GAP = 0.5,
	BOX_GAP = 2.5,
	LINE_GAP = 0.5,
	THICK = 1.5,
	OUT = 4.5,
	BOX_OUT = 6.5,
	WALLED = 3.6,
	BOX_WALLED = 5.6,
	WALL_HEIGHT = 40,
	SEGMENTS = 28,
	GOAL_DEPTH = 10,
	MOUTH = 4,
	LINE_KEEP = 4,
	LINE_STAND = 1.2,
	STUCK = 0.8,
	MOVED = 4,
	EVERYONE = "*",
	LOCKED = { "Sprint", "Slide", "DiveJump", "KeeperDive" }
}

local child = nil
local mannequin = nil
local v = {}
local v2 = nil
local v3 = ""
local now = nil
local flag = false
local v4 = ""
local position = nil
local v5 = 0
local position2 = nil

local function action(childName: string) -- 2 equivalent calls inferred from this helper
	local inputAction = mannequin and mannequin:FindFirstChild(childName)

	if inputAction and inputAction:IsA("InputAction") then
		return inputAction
	end

	return nil
end

local function flat(vector3: Vector3) -- 19 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function walk(vector: Vector3)
	local move = action("Move") -- inferred equivalent call

	if not move then
		return
	end

	local cframe = workspace.CurrentCamera.CFrame
	local v6 = flat(cframe.LookVector) -- inferred equivalent call
	local v7 = flat(cframe.RightVector) -- inferred equivalent call
	local v8 = not (v6.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v6.Unit
	local v9 = not (v7.Magnitude > 0.001) and Vector3.new(1, 0, 0) or v7.Unit
	move:Fire(Vector2.new(vector:Dot(v9), vector:Dot(v8)))
end

local function lock(flag2: boolean) -- 9 equivalent calls inferred from this helper
	if flag2 and #v == 0 then
		for _, v6 in SetPiece.LOCKED do
			local inputAction = action(v6) -- inferred equivalent call

			if not (inputAction and inputAction.Enabled) then
				continue
			end

			inputAction.Enabled = false
			table.insert(v, inputAction)
		end
	elseif not flag2 and #v > 0 then
		for _, v6 in v do
			v6.Enabled = true
		end

		table.clear(v)
	end
end

local function release() -- 3 equivalent calls inferred from this helper
	if flag then
		flag = false
		walk(Vector3.new(0, 0, 0))

		if HeldMove and HeldMove:IsA("ModuleScript") then
			local module = require(HeldMove)
			module.resume()
		end
	end

	lock(false) -- inferred equivalent call
end

local function wall(parent, cframe: CFrame, size: Vector3) -- 4 equivalent calls inferred from this helper
	local proKeepOut = Instance.new("Part")
	proKeepOut.Name = "ProKeepOut"
	proKeepOut.Anchored = true
	proKeepOut.CanCollide = true
	proKeepOut.CanQuery = false
	proKeepOut.CanTouch = false
	proKeepOut.CastShadow = false
	proKeepOut.Transparency = 1
	proKeepOut.Size = size
	proKeepOut.CFrame = cframe
	proKeepOut.CollisionGroup = "PlayerBlocker"
	proKeepOut.Parent = parent
end

local function clearWalls() -- 5 equivalent calls inferred from this helper
	if v2 then
		v2:Destroy()
		v2 = nil
	end

	v3 = ""
end

local function ringWalls(proKeepOut, keepAt: Vector3, keepRing: number, groundY: number)
	local segments = SetPiece.SEGMENTS
	local v6 = keepRing + SetPiece.RING_GAP + SetPiece.THICK / 2
	local v7 = 2 * v6 * math.tan(3.141592653589793 / segments) + 0.4
	local v8 = groundY + SetPiece.WALL_HEIGHT / 2

	for i = 1, segments do
		local v9 = (i - 0.5) / segments * 2 * 3.141592653589793
		local vector3 = Vector3.new(math.cos(v9), 0, (math.sin(v9)))
		local v10 = Vector3.new(keepAt.X, v8, keepAt.Z) + vector3 * v6
		wall(proKeepOut, CFrame.lookAt(v10, v10 + vector3), Vector3.new(v7, SetPiece.WALL_HEIGHT, SetPiece.THICK)) -- inferred equivalent call
	end
end

local function boxPlace(vector3: Vector3, p: number, data)
	local local_, v6 = Pitch.local_(vector3)
	local v7 = local_ * p
	local goal = data.goals[p]
	local v8 = not goal and 0 or goal.z - data.centre.Z
	local v9 = not goal and 0 or goal.halfWidth
	local v10 = v7 - data.halfLength
	local v11 = goal ~= nil and v10 > -1 and v10 < SetPiece.GOAL_DEPTH and math.abs(v6 - v8) < v9 + 0.5
	return v7 - (data.halfLength - data.boxDepth), data.boxHalf - math.abs(v6), v10, v11, v8, v9
end

local function onOwnLine(position3: Vector3, p: number, p2): boolean -- 1 equivalent call inferred from this helper
	local _, _, v6, _, v7, v8 = boxPlace(position3, p, p2)
	local _, v9 = Pitch.local_(position3)
	return -SetPiece.LINE_KEEP < v6 and v6 < 1 and math.abs(v9 - v7) < v8 + 1
end

local function lineSpot(p: number, data)
	local goal = data.goals[p]

	if goal then
		return Pitch.at(p * (data.halfLength - SetPiece.LINE_STAND), goal.z - data.centre.Z)
	end

	return nil
end

local function boxWalls(proKeepOut, keepBox: number, data)
	local WALL_HEIGHT = SetPiece.WALL_HEIGHT
	local thick = SetPiece.THICK
	local v6 = data.groundY + WALL_HEIGHT / 2
	local v7 = SetPiece.BOX_GAP + thick / 2
	local v8 = keepBox * (data.halfLength - data.boxDepth - v7)
	local v9 = keepBox * (data.halfLength + SetPiece.LINE_GAP + thick / 2)
	local v10 = data.boxHalf + v7
	local v11 = Pitch.at(v8, 0)
	wall(proKeepOut, CFrame.new(v11.X, v6, v11.Z), Vector3.new(thick, WALL_HEIGHT, 2 * v10 + thick)) -- inferred equivalent call

	for _, v12 in { -1, 1 } do
		local v13 = Pitch.at((v8 + v9) / 2, v12 * v10)
		wall(proKeepOut, CFrame.new(v13.X, v6, v13.Z), Vector3.new(math.abs(v9 - v8) + thick, WALL_HEIGHT, thick)) -- inferred equivalent call
	end

	local goal = data.goals[keepBox]
	local v12 = not goal and 0 or goal.z - data.centre.Z
	local v13 = not goal and 0 or goal.halfWidth

	for _, v14 in { -1, 1 } do
		local v15 = v12 + v14 * v13
		local v16 = v14 * (v10 + thick / 2)
		local v17 = Pitch.at(v9, (v15 + v16) / 2)
		wall(proKeepOut, CFrame.new(v17.X, v6, v17.Z), Vector3.new(thick, WALL_HEIGHT, (math.abs(v16 - v15)))) -- inferred equivalent call
	end
end

local function boxWayOut(vector3: Vector3, keepBox: number, data)
	local v6, v7, v8, v9, v10, v11 = boxPlace(vector3, keepBox, data)
	local local_, v12 = Pitch.local_(vector3)

	if v9 then
		local v13 = v10 + math.clamp(v12 - v10, -math.max(v11 - 2, 0), (math.max(v11 - 2, 0)))
		return Pitch.at(keepBox * (data.halfLength - SetPiece.MOUTH), v13), false
	end

	if v6 < -SetPiece.BOX_WALLED or v7 < -SetPiece.BOX_WALLED or SetPiece.WALLED < v8 then
		return nil, true
	end

	if v8 > -0.5 then
		return Pitch.at(keepBox * (data.halfLength + SetPiece.OUT), v12), false
	end

	if -SetPiece.MOUTH + 0.5 < v8 and math.abs(v12 - v10) < v11 + 1.5 then
		return Pitch.at(keepBox * (data.halfLength - SetPiece.MOUTH), v12), false
	end

	if v6 <= v7 then
		return Pitch.at(keepBox * (data.halfLength - data.boxDepth - SetPiece.BOX_OUT), v12), false
	end

	local v13 = v12 >= 0 and 1 or -1
	return Pitch.at(local_, v13 * (data.boxHalf + SetPiece.BOX_OUT)), false
end

local function wayOut(position3: Vector3, p)
	local keepBox = child:GetAttribute("KeepBox")

	if type(keepBox) == "number" and keepBox ~= 0 then
		return boxWayOut(position3, keepBox, p)
	end

	local keepRing = child:GetAttribute("KeepRing")
	local keepAt = child:GetAttribute("KeepAt")

	if type(keepRing) ~= "number" or keepRing <= 0 or typeof(keepAt) ~= "Vector3" then
		return nil, false
	end

	local v6 = flat(position3 - keepAt) -- inferred equivalent call

	if v6.Magnitude >= keepRing + SetPiece.WALLED then
		return nil, true
	end

	local v7

	if v6.Magnitude > 0.5 then
		v7 = v6.Unit
	else
		v7 = flat(p.centre - keepAt) -- inferred equivalent call
	end

	local v8 = not (v7.Magnitude > 0.1) and Vector3.new(1, 0, 0) or v7.Unit
	local v9 = Pitch.clampIn(keepAt + v8 * (keepRing + SetPiece.OUT), 2)

	if flat(v9 - keepAt).Magnitude < keepRing + SetPiece.WALLED then -- inferred equivalent call
		local v10 = flat(p.centre - keepAt) -- inferred equivalent call
		local v11 = not (v10.Magnitude > 0.1) and Vector3.new(1, 0, 0) or v10.Unit
		v9 = Pitch.clampIn(keepAt + v11 * (keepRing + SetPiece.OUT), 2)
	end

	return v9, false
end

local function walledIn(position3: Vector3, p)
	local keepBox = child:GetAttribute("KeepBox")

	if type(keepBox) == "number" and keepBox ~= 0 then
		local v6, v7, v8, v9 = boxPlace(position3, keepBox, p)

		if not v9 then
			if -SetPiece.BOX_GAP < v6 and -SetPiece.BOX_GAP < v7 then
				return v8 < SetPiece.LINE_GAP
			end

			return false
		end

		return v9
	else
		local keepRing = child:GetAttribute("KeepRing")
		local keepAt = child:GetAttribute("KeepAt")
		return type(keepRing) == "number"
			and typeof(keepAt) == "Vector3"
			and flat(position3 - keepAt).Magnitude < keepRing + SetPiece.RING_GAP -- inferred equivalent call
	end
end

local function step()
	local v6 = Pitch.get()
	local character = LocalPlayer.Character
	local characterRoot = character and character:FindFirstChild("Root")

	if v6 and character and characterRoot and characterRoot:IsA("BasePart") then
		local v7 = character:GetAttribute("BodyState") == nil or character:GetAttribute("BodyState") == "Animated"

		local takerSpot = child:GetAttribute("TakerSpot")
		local v8 = child:GetAttribute("Taker") == LocalPlayer.UserId

		if v8 and typeof(takerSpot) == "Vector3" then
			lock(true)
			local v9 = flat(takerSpot - characterRoot.Position) -- inferred equivalent call

			if not now and v9.Magnitude <= SetPiece.ARRIVE then
				now = os.clock()
			end

			if now or not v7 then
				walk(Vector3.new(0, 0, 0))
			else
				local v10 = math.clamp(v9.Magnitude / SetPiece.SLOW, SetPiece.SLOWEST, 1)
				walk(v9.Unit * v10)
			end

			flag = true
			clearWalls() -- inferred equivalent call
		else
			now = nil

			local team = character:GetAttribute("Team")
			local keepTeam = child:GetAttribute("KeepTeam")
			local keepBox = child:GetAttribute("KeepBox")
			local v9

			if type(keepBox) == "number" then
				v9 = keepBox ~= 0
			else
				v9 = false
			end

			local v10 = character:GetAttribute("Role") == "Goalkeeper"
			local v11 = team == "Blue" or team == "Red"
			local v12

			if v10 then
				if v11 then
					if v9 then
						v12 = ProMode.ownSide(team) == keepBox
					else
						v12 = onOwnLine(characterRoot.Position, ProMode.ownSide(team), v6) -- inferred equivalent call
					end
				else
					v12 = v11
				end
			else
				v12 = v10
			end

			if v11 then
				if team == keepTeam or keepTeam == SetPiece.EVERYONE then
					v11 = not (v8 or v12)
				else
					v11 = false
				end
			end

			if v11 then
				local v13 = string.format(
					"%s|%s|%s|%s",
					tostring(keepTeam),
					tostring(child:GetAttribute("KeepAt")),
					tostring(child:GetAttribute("KeepRing")),
					(tostring(keepBox))
				)

				if v13 ~= v4 then
					v4 = v13
					position = nil
					position2 = nil
				end

				local v14, v15, v16, v17, v18, keepAt, keepRing, v19, proKeepOut, module, now2, v20, module2, v21, module3, v22, v23, module4

				if v2 and v3 == v13 then
					if walledIn(characterRoot.Position, v6) then
						clearWalls() -- inferred equivalent call
						v14, v15 = wayOut(characterRoot.Position, v6)

						if v10 and not (v9 or v15) then
							v16 = ProMode.ownSide(team)
							v17 = v6.goals[v16]

							if v17 then
								v18 = Pitch.at(v16 * (v6.halfLength - SetPiece.LINE_STAND), v17.z - v6.centre.Z)
							end

							keepAt = child:GetAttribute("KeepAt")
							keepRing = child:GetAttribute("KeepRing")

							if v18 and typeof(keepAt) == "Vector3" and type(keepRing) == "number" then
								v19 = v18 - keepAt

								if flat(v19).Magnitude < keepRing + SetPiece.WALLED then -- inferred equivalent call
									v14 = v18
								end
							end
						end

						if v15 then
							proKeepOut = Instance.new("Folder")
							proKeepOut.Name = "ProKeepOut"

							if v9 then
								boxWalls(proKeepOut, keepBox, v6)
							else
								ringWalls(
									proKeepOut,
									child:GetAttribute("KeepAt"),
									child:GetAttribute("KeepRing"),
									v6.groundY
								)
							end

							proKeepOut.Parent = workspace
							v2 = proKeepOut
							v3 = v13
							position = nil
							position2 = nil

							if flag then
								flag = false
								walk(Vector3.new(0, 0, 0))

								if HeldMove and HeldMove:IsA("ModuleScript") then
									module = require(HeldMove)
									module.resume()
								end
							end

							lock(false) -- inferred equivalent call
						elseif v14 then
							now2 = os.clock()

							if position2 then
								v20 = characterRoot.Position - position2

								if flat(v20).Magnitude < SetPiece.MOVED then -- inferred equivalent call
									if flag then
										flag = false
										walk(Vector3.new(0, 0, 0))

										if HeldMove and HeldMove:IsA("ModuleScript") then
											module2 = require(HeldMove)
											module2.resume()
										end
									end

									lock(false) -- inferred equivalent call
									return
								end

								position2 = nil
								position = nil
							end

							if position and v7 then
								v21 = characterRoot.Position - position

								if not (flat(v21).Magnitude >= 1) then -- inferred equivalent call
									if now2 - v5 > SetPiece.STUCK then
										position2 = characterRoot.Position
										position = nil

										if flag then
											flag = false
											walk(Vector3.new(0, 0, 0))

											if HeldMove and HeldMove:IsA("ModuleScript") then
												module3 = require(HeldMove)
												module3.resume()
											end
										end

										lock(false) -- inferred equivalent call
									else
										lock(true)
										flag = true
										v22 = v14 - characterRoot.Position
										v23 = flat(v22) -- inferred equivalent call
										walk(not (v7 and v23.Magnitude > 0.1) and Vector3.new(0, 0, 0) or v23.Unit)
									end

									return
								end
							end

							position = characterRoot.Position
							v5 = now2

							lock(true)
							flag = true
							v22 = v14 - characterRoot.Position
							v23 = flat(v22) -- inferred equivalent call
							walk(not (v7 and v23.Magnitude > 0.1) and Vector3.new(0, 0, 0) or v23.Unit)
						else
							if flag then
								flag = false
								walk(Vector3.new(0, 0, 0))

								if HeldMove and HeldMove:IsA("ModuleScript") then
									module4 = require(HeldMove)
									module4.resume()
								end
							end

							lock(false) -- inferred equivalent call
						end
					else
						release() -- inferred equivalent call
					end
				else
					if v2 then
						clearWalls() -- inferred equivalent call
					end

					v14, v15 = wayOut(characterRoot.Position, v6)

					if v10 and not (v9 or v15) then
						v16 = ProMode.ownSide(team)
						v17 = v6.goals[v16]

						if v17 then
							v18 = Pitch.at(v16 * (v6.halfLength - SetPiece.LINE_STAND), v17.z - v6.centre.Z)
						end

						keepAt = child:GetAttribute("KeepAt")
						keepRing = child:GetAttribute("KeepRing")

						if v18 and typeof(keepAt) == "Vector3" and type(keepRing) == "number" then
							v19 = v18 - keepAt

							if flat(v19).Magnitude < keepRing + SetPiece.WALLED then -- inferred equivalent call
								v14 = v18
							end
						end
					end

					if v15 then
						proKeepOut = Instance.new("Folder")
						proKeepOut.Name = "ProKeepOut"

						if v9 then
							boxWalls(proKeepOut, keepBox, v6)
						else
							ringWalls(
								proKeepOut,
								child:GetAttribute("KeepAt"),
								child:GetAttribute("KeepRing"),
								v6.groundY
							)
						end

						proKeepOut.Parent = workspace
						v2 = proKeepOut
						v3 = v13
						position = nil
						position2 = nil

						if flag then
							flag = false
							walk(Vector3.new(0, 0, 0))

							if HeldMove and HeldMove:IsA("ModuleScript") then
								module = require(HeldMove)
								module.resume()
							end
						end

						lock(false) -- inferred equivalent call
					elseif v14 then
						now2 = os.clock()

						if position2 then
							v20 = characterRoot.Position - position2

							if flat(v20).Magnitude < SetPiece.MOVED then -- inferred equivalent call
								if flag then
									flag = false
									walk(Vector3.new(0, 0, 0))

									if HeldMove and HeldMove:IsA("ModuleScript") then
										module2 = require(HeldMove)
										module2.resume()
									end
								end

								lock(false) -- inferred equivalent call
								return
							end

							position2 = nil
							position = nil
						end

						if position and v7 then
							v21 = characterRoot.Position - position

							if not (flat(v21).Magnitude >= 1) then -- inferred equivalent call
								if now2 - v5 > SetPiece.STUCK then
									position2 = characterRoot.Position
									position = nil

									if flag then
										flag = false
										walk(Vector3.new(0, 0, 0))

										if HeldMove and HeldMove:IsA("ModuleScript") then
											module3 = require(HeldMove)
											module3.resume()
										end
									end

									lock(false) -- inferred equivalent call
								else
									lock(true)
									flag = true
									v22 = v14 - characterRoot.Position
									v23 = flat(v22) -- inferred equivalent call
									walk(not (v7 and v23.Magnitude > 0.1) and Vector3.new(0, 0, 0) or v23.Unit)
								end

								return
							end
						end

						position = characterRoot.Position
						v5 = now2

						lock(true)
						flag = true
						v22 = v14 - characterRoot.Position
						v23 = flat(v22) -- inferred equivalent call
						walk(not (v7 and v23.Magnitude > 0.1) and Vector3.new(0, 0, 0) or v23.Unit)
					else
						if flag then
							flag = false
							walk(Vector3.new(0, 0, 0))

							if HeldMove and HeldMove:IsA("ModuleScript") then
								module4 = require(HeldMove)
								module4.resume()
							end
						end

						lock(false) -- inferred equivalent call
					end
				end
			else
				clearWalls() -- inferred equivalent call
				release() -- inferred equivalent call
				v4 = ""
			end
		end
	else
		release() -- inferred equivalent call
		clearWalls() -- inferred equivalent call
	end
end

local function face()
	local v6 = now
	local takerFace = child:GetAttribute("TakerFace")

	if not v6 or not (os.clock() - v6 < SetPiece.TURN) or typeof(takerFace) ~= "Vector3" then
		return
	end

	local character = LocalPlayer.Character
	local controllerManager = character and character:FindFirstChild("ControllerManager")
	local v7 = flat(takerFace) -- inferred equivalent call

	if controllerManager and controllerManager:IsA("ControllerManager") and v7.Magnitude > 0.001 then
		controllerManager.FacingDirection = v7.Unit
	end
end

function SetPiece.start()
	child = ReplicatedStorage:WaitForChild(ProMode.STATE)
	local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")
	task.spawn(function()
		mannequin = playerScripts:WaitForChild("Mannequin", 60)
	end)
	child:GetAttributeChangedSignal("TakerSpot"):Connect(function()
		now = nil
	end)
	RunService:BindToRenderStep("ProSetPiece", Enum.RenderPriority.Input.Value, step)
	RunService:BindToRenderStep("ProSetPieceFace", Enum.RenderPriority.Input.Value + 2, face)
end

return SetPiece