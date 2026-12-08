local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Game = Shared:WaitForChild("Game")
local Dribble = require(Game:WaitForChild("Dribble"))
local PokeLegs = require(Game:WaitForChild("MannequinAnimation"):WaitForChild("PokeLegs"))
local Net = require(Shared:WaitForChild("Net"))
local Trove = require(Shared:WaitForChild("Trove"))
local Client = script:FindFirstAncestor("Client")
local InputActions = require((Client:WaitForChild("InputActions")))
local MannequinClient = require((script.Parent:WaitForChild("MannequinClient")))
local BallView = require((script.Parent:WaitForChild("BallView")))

local FirstTouch = require((script.Parent:WaitForChild("FirstTouch")))

local Rules = Dribble.Rules
local BALL_RADIUS = Rules.BALL_RADIUS

local v = PokeLegs.REACH + PokeLegs.HOLD + PokeLegs.BACK

local function flat(vector3: Vector3) -- 9 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function numberAttr(instance, attributeName: string) -- 9 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else 0
end

local function characterById(p: number)
	for _, model in CollectionService:GetTagged("MannequinCharacter") do
		if model:IsA("Model") and numberAttr(model, Rules.ATTR_CHARACTER_ID) == p then -- inferred equivalent call
			return model
		end
	end

	return nil
end

local count = 0
local function nextId() -- 1 equivalent call inferred from this helper
	count += 1
	return count
end

return {
	OnStart = function()
		local remoteEvent = Net:RemoteEvent("MannequinPoke")

		remoteEvent.OnClientEvent:Connect(function(model, leg, offset, at, value, p, value2)
			if typeof(model) ~= "Instance" or not model:IsA("Model") or model == LocalPlayer.Character then
				return
			end

			if leg ~= 1 and leg ~= 2 or typeof(offset) ~= "Vector3" then
				return
			end

			local animator = MannequinClient.getAnimator(model)

			if not animator then
				return
			end

			if type(value) == "string" then
				if typeof(at) == "Vector3" and typeof(p) == "Vector3" and type(value2) == "number" then
					animator.poke = FirstTouch.remote(model, leg, at, value, p, value2)
				end
			else
				count += 1

				local poke = { id = count, leg = leg, offset = offset }

				if typeof(at) == "Vector3" then
					poke.at = at

					local ball = BallView.getBall()
					local character = LocalPlayer.Character
					local v2

					if character then
						v2 = numberAttr(character, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
					else
						v2 = 0
					end

					local freeState = BallView.freeState()

					if
						ball
						and freeState
						and v2 ~= 0
						and numberAttr(ball, Rules.ATTR_POSSESSOR) == v2 -- inferred equivalent call
						and flat(freeState - at).Magnitude <= 4 -- inferred equivalent call
					then
						local v3 = numberAttr(ball, Rules.ATTR_POSSESSION_ID) -- inferred equivalent call
						local v4 = freeState
						function poke.target(p2: number)
							local freeState2, v5 = BallView.freeState()

							if
								freeState2
								and numberAttr(ball, Rules.ATTR_POSSESSOR) == v2 -- inferred equivalent call
								and numberAttr(ball, Rules.ATTR_POSSESSION_ID) == v3 -- inferred equivalent call
							then
								v4 = freeState2 + flat(v5) * p2 -- inferred equivalent call
							end

							return v4
						end
					end
				end

				animator.poke = poke
			end
		end)

		local v2 = -1e999
		LocalPlayer:SetAttribute("PokeCooldown", 2)
		LocalPlayer:SetAttribute("PokeReadyAt", 0)

		local v3 = nil
		local poke = InputActions.new("Poke", { Priority = 130, Sink = true, Enabled = false })
		poke:Bind("Poke", {
			Bindings = { Enum.KeyCode.Q, Enum.KeyCode.ButtonB },
			Pressed = function()
				if v3 then
					v3()
				end
			end
		})

		local v4 = false

		local poke2 = poke:Get("Poke")
		local function pokeButton()
			for _, inputBinding in poke2:GetChildren() do
				if
					inputBinding:IsA("InputBinding")
					and (inputBinding.KeyCode.Name:match("^Button") or inputBinding.KeyCode.Name:match("^DPad"))
				then
					return inputBinding.KeyCode
				end
			end

			return Enum.KeyCode.ButtonB
		end

		local count2 = 0
		local function control(instance)
			local maid = Trove.new()
			count2 += 1
			local v5 = "#" .. count2
			local root = instance:WaitForChild("Root")
			local controllerManager = instance:WaitForChild("ControllerManager")
			local groundController = controllerManager:WaitForChild("GroundController")
			local v6 = MannequinClient.getAnimator(instance)

			while not v6 and instance.Parent do
				task.wait()
				v6 = MannequinClient.getAnimator(instance)
			end

			if not v6 or LocalPlayer.Character ~= instance then
				return maid
			end

			local v7 = -1e999

			local v8 = Vector3.new(0, 0, 0)
			local v9 = 0

			local function myId() -- 1 equivalent call inferred from this helper
				return numberAttr(instance, Rules.ATTR_CHARACTER_ID) -- inferred equivalent call
			end

			local function opponentOnBall(instance2)
				if not instance2 then
					return nil
				end

				local v10 = numberAttr(instance2, Rules.ATTR_POSSESSOR) -- inferred equivalent call

				if v10 == 0 then
					return nil
				end

				if v10 == myId() then -- inferred equivalent call
					return nil
				end

				local v11 = characterById(v10)

				if not v11 then
					return nil
				end

				local team = instance:GetAttribute("Team")

				if team == nil or v11:GetAttribute("Team") ~= team then
					return v10
				end

				return nil
			end

			local function poke3()
				local ball = BallView.getBall()
				local v10 = opponentOnBall(ball)
				local bodyState = instance:GetAttribute("BodyState")

				if
					not ball
					or not v10
					or bodyState ~= nil and bodyState ~= "Animated"
					or controllerManager.ActiveController ~= groundController
				then
					return
				end

				local now = os.clock()

				if now < v2 then
					return
				end

				local kickS = v6.kickS

				if v6.kick or kickS and not kickS.done or PokeLegs.reaching(v6) then
					return
				end

				local visualOffset = v6.visualOffset
				local v11 = root.Position + (typeof(visualOffset) ~= "Vector3" and Vector3.new(0, 0, 0) or visualOffset)
				local v12 = flat(root.CFrame.LookVector) -- inferred equivalent call
				local v13 = not (v12.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v12.Unit
				local cframe = CFrame.lookAt(v11, v11 + v13)
				local freeState, v14 = BallView.freeState()

				local flag = false
				local v15

				if freeState then
					v15 = freeState + flat(v14) * PokeLegs.CONTACT -- inferred equivalent call
					local v16 = flat(v15 - v11) -- inferred equivalent call
					local magnitude = v16.Magnitude
					local v17 = magnitude < 0.5 or v16.Unit:Dot(v13) >= math.cos(PokeLegs.MAX_TURN)
					local v18 = v15.Y - (BallView.groundBallY(v15) - BALL_RADIUS)

					if magnitude <= PokeLegs.MAX_REACH and v17 and v18 <= PokeLegs.MAX_HEIGHT then
						flag = true
					else
						if magnitude > 0.5 and v17 then
							v13 = v16.Unit
						end

						local v19 = v11 + v13 * (not v17 and 4.6 or math.clamp(magnitude, 2.5, 5.199999999999999))
						v15 = Vector3.new(v19.X, BallView.groundBallY(v19), v19.Z)
					end
				else
					local v16 = v11 + v13 * 4.6
					v15 = Vector3.new(v16.X, BallView.groundBallY(v16), v16.Z)
				end

				local v16 = v15
				local source = BallView.getSource()
				local v17 = not flag
				local function aimAt(p: number)
					if v17 then
						return v16
					end

					local freeState2, v18 = BallView.freeState()

					if
						freeState2
						and BallView.getSource() == source
						and numberAttr(ball, Rules.ATTR_POSSESSOR) == v10 -- inferred equivalent call
					then
						v16 = freeState2 + flat(v18) * p -- inferred equivalent call
						return v16
					end

					v17 = true
					return v16
				end

				local leg = PokeLegs.pickLeg(v6, v15, cframe)
				v6.poke = { id = nextId(), leg = leg, own = true, target = aimAt } -- inferred equivalent call
				v7 = now
				v2 = now + 2
				LocalPlayer:SetAttribute("PokeReadyAt", workspace:GetServerTimeNow() + 2)

				local assemblyLinearVelocity = root.AssemblyLinearVelocity
				local vector3 = Vector3.new(
					assemblyLinearVelocity.X * 0.8,
					assemblyLinearVelocity.Y,
					assemblyLinearVelocity.Z * 0.8
				)

				v9 = 0

				if flag then
					local v18 = flat(v15 - v11) -- inferred equivalent call
					local magnitude = v18.Magnitude
					local v19 = not (magnitude > 0.001) and 0
						or magnitude - 6.2 - math.max(flat(vector3):Dot(v18 / magnitude), 0) * PokeLegs.REACH * 0.8 -- inferred equivalent call

					if v19 > 0 then
						v8 = v18 / magnitude
						v9 = math.min(v19, 1.6) / PokeLegs.REACH
						vector3 += v8 * v9
					end
				end

				root.AssemblyLinearVelocity = vector3

				if v9 > 0 and controllerManager.ActiveController == groundController then
					controllerManager.ActiveController = nil
					controllerManager.ActiveController = groundController
				end

				local pointToObjectSpace = cframe:PointToObjectSpace(v15)
				remoteEvent:FireServer(
					leg,
					Vector3.new(
						pointToObjectSpace.X,
						v15.Y - (BallView.groundBallY(v15) - BALL_RADIUS),
						pointToObjectSpace.Z
					),
					v15
				)
			end
			v3 = poke3
			maid:Add(function()
				if v3 == poke3 then
					v3 = nil
				end

				v4 = false
				poke:SetEnabled(false)
			end)

			maid:BindToRenderStep("PokeControl" .. v5, Enum.RenderPriority.Input.Value + 2, function()
				local v10 = opponentOnBall(BallView.getBall()) ~= nil

				if
					v10 ~= v4
					and not UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, pokeButton())
				then
					v4 = v10
					poke:SetEnabled(v10)
				end

				local v11 = os.clock() - v7

				if v11 < v + 0.3 then
					local v12 = math.clamp((v11 - v) / 0.3, 0, 1)
					local v13 = v12 * 0.44999999999999996 * v12 * (3 - v12 * 2) + 0.55
					controllerManager.BaseMoveSpeed *= v13
				end

				if v9 > 0 then
					if v11 < PokeLegs.REACH then
						local v12 = flat(controllerManager.MovingDirection) * controllerManager.BaseMoveSpeed + v8 * v9 -- inferred equivalent call
						controllerManager.MovingDirection = v12.Unit
						controllerManager.BaseMoveSpeed = v12.Magnitude
					elseif v11 < PokeLegs.REACH + 0.15 then
						local activeController = groundController
						activeController.AccelerationTime = math.min(activeController.AccelerationTime, 0.08)
						activeController.DecelerationTime = math.min(activeController.DecelerationTime, 0.08)
					else
						v9 = 0
					end
				end
			end)
			return maid
		end

		local v5 = nil
		local function onCharacter(character)
			if v5 then
				v5:Destroy()
				v5 = nil
			end

			if character and CollectionService:HasTag(character, "MannequinCharacter") then
				local v6 = control(character)

				if LocalPlayer.Character == character and not v5 then
					v5 = v6
				else
					v6:Destroy()
				end
			end
		end
		LocalPlayer:GetPropertyChangedSignal("Character"):Connect(function()
			onCharacter(LocalPlayer.Character)
		end)
		task.spawn(onCharacter, LocalPlayer.Character)
	end
}