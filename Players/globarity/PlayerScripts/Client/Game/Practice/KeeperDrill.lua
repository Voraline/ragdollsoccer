local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local parent = script.Parent.Parent
local Game = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game")
local Practice = require((Game:WaitForChild("Practice")))
local Kick = require((Game:WaitForChild("Kick")))
local Dribble = require((Game:WaitForChild("Dribble")))
local MannequinClient = require((parent:WaitForChild("MannequinClient")))
local BallView = require((parent:WaitForChild("BallView")))

local Rules = Kick.Rules
local rules = Dribble.Rules
local attr = Practice.ATTR
local shot = Practice.SHOT
local fade = Practice.FADE
local free = Practice.FREE

local KeeperDrill = {
	MIN_LEAD = 0.1,
	LATE_GRACE = 0.25,
	SEEN_SPEED = 6,
	SEEN_MAX = 0.4,
	SEEN_TAKEOFF = 0.03,
	BALL_OUT = 0.25,
	BALL_IN = 0.3,
	BALL_SHOW_MIN = 0.55,
	BALL_SHOW_MAX = 1.3,
	BALL_STILL = 0.12,
	BALL_PLAYED = 1.2,
	POP_IN = 0.22,
	POP_HOLD = 1.25,
	POP_OUT = 0.35,
	SHINE_TIME = 0.5,
	BUMP = 1.3,
	BUMP_TIME = 0.35
}

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("FFF9EB")
local color3 = Color3.fromHex("171512")

local colorSequence = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("EAEEEC"))
local colorSequence2 = ColorSequence.new(Color3.fromHex("EA979A"), Color3.fromHex("D42E34"))

local v = {}
local v2 = {}

local function now() -- 5 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function flat(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local function smooth(p: number) -- 3 equivalent calls inferred from this helper
	return p * p * (3 - p * 2)
end

local function charIdOf(instance) -- 2 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(rules.ATTR_CHARACTER_ID)
	return if type(attribute) == "number" then attribute else 0
end

local function clearKick(state) -- 3 equivalent calls inferred from this helper
	local shown = state.shown
	state.shown = nil

	if shown then
		local animator = MannequinClient.getAnimator(state.model)

		if animator and animator.kick and animator.kick.id == shown.id then
			animator.kick = nil
		end
	end
end

local function onShot(state)
	local model = state.model
	local attribute = model:GetAttribute(shot.Id)

	if type(attribute) ~= "number" or attribute == state.shotId then
		return
	end

	state.shotId = attribute

	if state.charId == 0 then
		state.charId = charIdOf(model) -- inferred equivalent call
	end

	local shown = state.shown
	clearKick(state) -- inferred equivalent call
	local attribute2 = model:GetAttribute(shot.At)

	if type(attribute2) == "number" and not (attribute2 <= 0) then
		local attribute3 = model:GetAttribute(shot.Family)
		local family

		if type(attribute3) == "string" then
			family = Rules.family(attribute3)
		end

		if not family then
			return
		end

		local lateFor = BallView.lateFor(state.charId)
		local v3 = attribute2 + lateFor
		local v4 = now() -- inferred equivalent call

		if v3 < v4 - KeeperDrill.LATE_GRACE then
			return
		end

		local v5 = math.max(v3, v4 + KeeperDrill.MIN_LEAD)

		if BallView.expectStrike then
			BallView.expectStrike(state.charId, attribute2, v5 - lateFor - attribute2)
		end

		local attribute4 = model:GetAttribute(shot.Push)
		local attribute5 = model:GetAttribute(shot.Lift)
		local attribute6 = model:GetAttribute(shot.Apex)

		local spec = {
			id = attribute,
			leg = model:GetAttribute(shot.Leg),
			at = v5 - v4,
			ball = model:GetAttribute(shot.Ball),
			dir = model:GetAttribute(shot.Dir),
			family = family,
			power = model:GetAttribute(shot.Power),
			plant = model:GetAttribute(shot.Plant),
			plantYaw = model:GetAttribute(shot.PlantYaw),
			plantAt = model:GetAttribute(shot.PlantAt),
			lift = 0,
			apex = 0,
			n = 0,
			g = 0
		}

		if not family.header or type(attribute5) ~= "number" then
			attribute5 = nil
		end

		spec.lift = attribute5

		if not family.header or type(attribute6) ~= "number" then
			attribute6 = nil
		end

		spec.apex = attribute6

		if not family.header or typeof(attribute4) ~= "Vector3" then
			attribute4 = nil
		end

		spec.n = attribute4
		local v6

		if family.header then
			v6 = Kick.Header.gravity(family)
		end

		spec.g = v6
		state.shown = {
			id = attribute,
			t = v5,
			at = attribute2,
			seen = { n = 0, sum = 0 },
			spec = spec
		}
	elseif shown and BallView.unexpectStrike then
		BallView.unexpectStrike(state.charId)
	end
end

local function onStamp(state)
	local model = state.model
	local attribute = model:GetAttribute(shot.Sent)
	local attribute2 = model:GetAttribute(shot.From)

	if type(attribute) ~= "number" or typeof(attribute2) ~= "Vector3" or attribute == state.sent then
		return
	end

	state.sent = attribute
	local shown = state.shown
	local root = model:FindFirstChild("Root")

	if not (shown and root and root:IsA("BasePart")) then
		return
	end

	local v3 = now() -- inferred equivalent call
	local plantAt = shown.spec.plantAt

	if shown.t - v3 < (type(plantAt) ~= "number" and 0.3 or plantAt) + KeeperDrill.SEEN_TAKEOFF then
		return
	end

	local v4 = flat(root.AssemblyLinearVelocity) -- inferred equivalent call
	local magnitude = v4.Magnitude

	if magnitude < KeeperDrill.SEEN_SPEED then
		return
	end

	local v5 = v3 - attribute - flat(root.Position - attribute2):Dot(v4) / (magnitude * magnitude) -- inferred equivalent call

	if v5 < 0 or KeeperDrill.SEEN_MAX < v5 then
		return
	end

	local seen = shown.seen
	seen.n += 1
	seen.sum += v5
	local v6 = math.max(shown.at + seen.sum / seen.n, v3 + KeeperDrill.MIN_LEAD)
	shown.t = v6

	if BallView.expectStrike then
		BallView.expectStrike(state.charId, shown.at, v6 - BallView.lateFor(state.charId) - shown.at)
	end
end

local function stepKicks()
	local v3 = now() -- inferred equivalent call

	for k, v4 in v do
		local shown = v4.shown

		if not shown then
			continue
		end

		local animator = MannequinClient.getAnimator(k)

		if not animator then
			continue
		end

		local bodyState = k:GetAttribute("BodyState")

		if bodyState == nil or bodyState == "Animated" then
			if shown.t <= v3 then
				local kickS = animator.kickS

				if
					kickS
					and kickS.id == shown.id
					and not kickS.committed
					and not kickS.done
					and v3 < shown.t + KeeperDrill.LATE_GRACE
				then
					shown.spec.at = KeeperDrill.MIN_LEAD
					animator.kick = shown.spec
				else
					v4.shown = nil

					if animator.kick and animator.kick.id == shown.id then
						animator.kick = nil
					end
				end
			else
				shown.spec.at = shown.t - v3
				animator.kick = shown.spec

				if BallView.expectStrike then
					BallView.expectStrike(v4.charId, shown.at, shown.t - BallView.lateFor(v4.charId) - shown.at)
				end
			end
		else
			clearKick(v4) -- inferred equivalent call
		end
	end
end

local function looks(folder)
	local descendants = {}

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			table.insert(descendants, descendant)
		end
	end

	return descendants
end

local function setLooks(items, localTransparencyModifier: number) -- 3 equivalent calls inferred from this helper
	for _, item in items do
		if item.LocalTransparencyModifier ~= localTransparencyModifier then
			item.LocalTransparencyModifier = localTransparencyModifier
		end
	end
end

local function fadeOf(instance, p: number)
	local attribute = instance:GetAttribute(fade.To)
	local attribute2 = instance:GetAttribute(fade.At)
	local attribute3 = instance:GetAttribute(fade.Time)

	if type(attribute) ~= "number" or type(attribute2) ~= "number" then
		return 1
	end

	local v3 = smooth(math.clamp( -- inferred equivalent call
		(p - attribute2) / math.max(type(attribute3) ~= "number" and 0.45 or attribute3, 0.01),
		0,
		1
	))

	if attribute >= 0.5 then
		return v3
	end

	return 1 - v3
end

local function addFaded(instance)
	if v2[instance] then
		return
	end

	local v3 = {
		inst = instance,
		parts = nil,
		drawn = nil,
		drawnParts = nil,
		v = -1
	}
	v2[instance] = v3

	setLooks(looks(instance), 1) -- inferred equivalent call
	instance.DescendantAdded:Connect(function()
		v3.parts = nil
	end)
end

local function stepFades()
	local v3 = now() -- inferred equivalent call

	for k, v4 in v2 do
		if k.Parent then
			local localTransparencyModifier = fadeOf(k, v3)

			local child = workspace:FindFirstChild(k.Name .. " (drawn)")

			if child ~= v4.drawn then
				v4.drawn = child
				v4.drawnParts = nil
				v4.v = -1
			end

			if not (localTransparencyModifier <= 0) or v4.v ~= 0 then
				v4.v = localTransparencyModifier

				if child then
					if not v4.drawnParts then
						v4.drawnParts = looks(child)
					end

					setLooks(v4.drawnParts, localTransparencyModifier) -- inferred equivalent call
				else
					if not v4.parts then
						v4.parts = looks(k)
					end

					setLooks(v4.parts, localTransparencyModifier) -- inferred equivalent call
				end
			end
		else
			v2[k] = nil
		end
	end
end

local v3 = nil
local flag = false

local function stepBall(folder, p: number)
	local ballView = workspace:FindFirstChild("BallView")

	if not (ballView and ballView:IsA("BasePart")) then
		return
	end

	local inAt = now() -- inferred equivalent call
	local attribute = folder:GetAttribute(Practice.BALL_GONE)

	local v4 = folder:GetAttribute(attr.InGoal) == true
		or (Practice.drillRunning() or folder:GetAttribute(free.Fade) == true)
	local v5 = v3

	if type(attribute) == "number" and (not v5 or v5.gone ~= attribute) then
		v5 = {
			gone = attribute,
			phase = inAt - attribute > KeeperDrill.BALL_SHOW_MAX and "done" or "out",
			from = ballView.Position,
			last = ballView.Position,
			still = 0,
			spot = nil,
			inAt = 0
		}
		v3 = v5
	end

	if v5 and v5.phase ~= "done" then
		if not v4 and v5.phase ~= "in" then
			v5.phase = "in"
			v5.inAt = inAt
		end

		local v6 = inAt - v5.gone
		local position = ballView.Position
		local magnitude = v5.last and (position - v5.last).Magnitude or 0
		v5.last = position
		local localTransparencyModifier

		if v5.phase == "out" then
			localTransparencyModifier = smooth(math.clamp(v6 / KeeperDrill.BALL_OUT, 0, 1)) -- inferred equivalent call

			if KeeperDrill.BALL_OUT <= v6 then
				v5.phase = "away"
			end
		else
			localTransparencyModifier = 1
		end

		if v5.phase == "away" then
			v5.still = not (magnitude < math.max(p * 60, 1) * 0.05) and 0 or v5.still + p
			local v7

			if v5.from == nil or not ((position - v5.from).Magnitude > 2) then
				v7 = false
			else
				v7 = v5.still >= KeeperDrill.BALL_STILL
			end

			if v7 and KeeperDrill.BALL_SHOW_MIN <= v6 or KeeperDrill.BALL_SHOW_MAX <= v6 then
				v5.spot = position

				if folder:GetAttribute(Practice.BALL_HELD) == true then
					v5.phase = "held"
				else
					v5.phase = "in"
					v5.inAt = inAt
				end
			end
		end

		if v5.phase == "held" then
			if
				(position - v5.spot).Magnitude > KeeperDrill.BALL_PLAYED
				or folder:GetAttribute(Practice.BALL_HELD) ~= true
			then
				v5.phase = "done"
				ballView.LocalTransparencyModifier = 0
				flag = false
				return
			end

			localTransparencyModifier = 1
		end

		if v5.phase == "in" then
			local v7 = math.clamp((inAt - v5.inAt) / KeeperDrill.BALL_IN, 0, 1)
			localTransparencyModifier = 1 - smooth(v7) -- inferred equivalent call

			if v7 >= 1 then
				v5.phase = "done"
				ballView.LocalTransparencyModifier = 0
				flag = false
				return
			end
		end

		ballView.LocalTransparencyModifier = localTransparencyModifier
		flag = true
	elseif flag then
		ballView.LocalTransparencyModifier = 0
		flag = false
	end
end

local function startScore(gui, folder, notice)
	local keeperPop = gui:FindFirstChild("KeeperPop")
	local keeperScore = gui:FindFirstChild("KeeperScore")
	local label = keeperPop and keeperPop:FindFirstChild("Label", true)
	local fill = keeperPop and keeperPop:FindFirstChild("Fill", true)
	local uiGradient = fill and fill:FindFirstChildOfClass("UIGradient")
	local shine = keeperPop and keeperPop:FindFirstChild("Shine", true)
	local uiGradient2 = shine and shine:FindFirstChildOfClass("UIGradient")
	local uiScale = keeperPop and keeperPop:FindFirstChildOfClass("UIScale")
	local savesValue = keeperScore and keeperScore:FindFirstChild("SavesValue", true)
	local goalsValue = keeperScore and keeperScore:FindFirstChild("GoalsValue", true)

	local function bump(instance)
		local uiScale2 = instance and instance:FindFirstChildOfClass("UIScale")

		if uiScale2 then
			uiScale2.Scale = KeeperDrill.BUMP
			TweenService:Create(
				uiScale2,
				TweenInfo.new(KeeperDrill.BUMP_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()
		end
	end
	local v4 = {}
	local function showValue(p, instance, attributeName: string) -- 4 equivalent calls inferred from this helper
		local attribute = instance:GetAttribute(attributeName)
		local v5 = type(attribute) ~= "number" and 0 or attribute

		if p then
			p.Text = tostring(v5)

			if v4[p] and v4[p] < v5 then
				bump(p)
			end

			v4[p] = v5
		end
	end

	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer
	local function freeKeeper(): boolean -- 2 equivalent calls inferred from this helper
		return localPlayer:GetAttribute(attr.InGoal) ~= true and Practice.keeperGoal(localPlayer) ~= 0
	end

	local function showBoard()
		local v5 = localPlayer:GetAttribute(attr.InGoal) == true
		local v6 = freeKeeper() -- inferred equivalent call

		if keeperScore then
			keeperScore.Visible = v5 or v6
		end

		if v6 then
			showValue(savesValue, localPlayer, free.Saves) -- inferred equivalent call
			showValue(goalsValue, localPlayer, free.Goals) -- inferred equivalent call
		else
			showValue(savesValue, folder, attr.Saves) -- inferred equivalent call
			showValue(goalsValue, folder, attr.Goals) -- inferred equivalent call
		end
	end

	for _, v5 in { attr.Saves, attr.Goals } do
		folder:GetAttributeChangedSignal(v5):Connect(showBoard)
	end

	for _, v5 in { attr.InGoal, free.Goal, free.Saves, free.Goals } do
		localPlayer:GetAttributeChangedSignal(v5):Connect(showBoard)
	end

	showBoard()

	local count = 0
	local function showPop(p: string, text: string)
		if not (keeperPop and label) then
			notice(text, 1.6)
			return
		end

		local canvasGroup = keeperPop
		count += 1
		local v5 = count
		label.Text = text
		local v6 = p == "goal"
		local textColor = if v6 then color2 else color3
		label.TextColor3 = textColor

		if fill then
			local backgroundColor

			if p == "save" or p == "catch" then
				backgroundColor = color
			elseif v6 then
				backgroundColor = Color3.new(1, 1, 1)
			else
				backgroundColor = color2
			end

			fill.BackgroundColor3 = backgroundColor
		end

		if uiGradient then
			local color4 = if v6 then colorSequence2 else colorSequence
			uiGradient.Color = color4
			uiGradient.Rotation = v6 and 0 or 90
		end

		if uiGradient2 then
			uiGradient2.Offset = Vector2.new(-1, 0)
			TweenService:Create(
				uiGradient2,
				TweenInfo.new(
					KeeperDrill.SHINE_TIME,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.InOut,
					0,
					false,
					KeeperDrill.POP_IN * 0.5
				),
				{ Offset = Vector2.new(1, 0) }
			):Play()
		end

		local v7

		if canvasGroup:IsA("CanvasGroup") then
			v7 = canvasGroup
		else
			v7 = nil
		end

		if v7 then
			v7.GroupTransparency = 1
		end

		if uiScale then
			uiScale.Scale = 0.7
			TweenService:Create(
				uiScale,
				TweenInfo.new(KeeperDrill.POP_IN, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()
		end

		if v7 then
			TweenService:Create(
				v7,
				TweenInfo.new(KeeperDrill.POP_IN * 0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ GroupTransparency = 0 }
			):Play()
		end

		canvasGroup.Visible = true
		task.delay(KeeperDrill.POP_IN + KeeperDrill.POP_HOLD, function()
			if v5 ~= count then
				return
			end

			if not v7 then
				canvasGroup.Visible = false

				return
			end

			local tween = TweenService:Create(
				v7,
				TweenInfo.new(KeeperDrill.POP_OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ GroupTransparency = 1 }
			)
			tween.Completed:Once(function()
				if v5 == count then
					canvasGroup.Visible = false
				end
			end)
			tween:Play()
		end)
	end

	local v5 = nil
	local function onResult(flag2: boolean)
		local attribute = folder:GetAttribute(attr.Result)

		if type(attribute) ~= "string" then
			return
		end

		local v6, v7, text = string.match(attribute, "^(%d+)|(%a+)|(.+)$")
		local v8 = tonumber(v6)

		if not (v8 and v7 and text) then
			return
		end

		local v9 = v5
		v5 = v8

		if flag2 or v9 and v8 <= v9 or localPlayer:GetAttribute(attr.InGoal) ~= true then
			return
		end

		showPop(v7, text)
	end
	folder:GetAttributeChangedSignal(attr.Result):Connect(function()
		onResult(false)
	end)
	local attribute = folder:GetAttribute(attr.Result)

	if type(attribute) == "string" then
		local v6, v7, v8 = string.match(attribute, "^(%d+)|(%a+)|(.+)$")
		local v9 = tonumber(v6)

		if v9 and v7 and v8 then
			v5 = v9
		end
	end

	if v5 == nil then
		v5 = 0
	end

	local v6 = nil
	local function onFreeResult(flag2: boolean)
		local attribute2 = localPlayer:GetAttribute(free.Result)

		if type(attribute2) ~= "string" then
			return
		end

		local v7, v8, text = string.match(attribute2, "^(%d+)|(%a+)|(.+)$")
		local v9 = tonumber(v7)

		if not (v9 and v8 and text) then
			return
		end

		local v10 = v6
		v6 = v9

		if not (flag2 or v10 and v9 <= v10) and freeKeeper() then -- inferred equivalent call
			showPop(v8, text)
		end
	end
	localPlayer:GetAttributeChangedSignal(free.Result):Connect(function()
		onFreeResult(false)
	end)
	local attribute2 = localPlayer:GetAttribute(free.Result)

	if type(attribute2) == "string" then
		local v7, v8, v9 = string.match(attribute2, "^(%d+)|(%a+)|(.+)$")
		local v10 = tonumber(v7)

		if v10 and v8 and v9 then
			v6 = v10
		end
	end

	if v6 == nil then
		v6 = 0
	end
end

local function addBody(instance)
	if v[instance] then
		return
	end

	local v4 = {
		model = instance,
		charId = charIdOf(instance), -- inferred equivalent call
		shotId = 0,
		sent = 0,
		shown = nil
	}
	v[instance] = v4
	addFaded(instance)
	instance:GetAttributeChangedSignal(shot.Id):Connect(function()
		onShot(v4)
	end)
	instance:GetAttributeChangedSignal(shot.Sent):Connect(function()
		onStamp(v4)
	end)
	instance.AncestryChanged:Connect(function()
		if not instance:IsDescendantOf(workspace) then
			clearKick(v4) -- inferred equivalent call
			v[instance] = nil
		end
	end)
	onShot(v4)
end

local function addShooter(model) -- 2 equivalent calls inferred from this helper
	if string.match(model.Name, "^Shooter%d+$") or string.match(model.Name, "^Attacker%d+$") then
		addBody(model)
	end
end

KeeperDrill.addBody = addBody

local v4 = false
local v5 = false

function KeeperDrill.playBodies()
	if not v4 then
		v4 = true
		RunService:BindToRenderStep("PracticeKeeperKicks", Enum.RenderPriority.Input.Value + 3, stepKicks)
	end

	if not v5 then
		v5 = true
		RunService:BindToRenderStep("PracticeBodyFades", Enum.RenderPriority.Last.Value + 20, stepFades)
	end
end

function KeeperDrill.start(data)
	local folder = data.folder

	for _, model in workspace:GetChildren() do
		if model:IsA("Model") then
			addShooter(model) -- inferred equivalent call
		end
	end

	workspace.ChildAdded:Connect(function(model)
		if model:IsA("Model") then
			addShooter(model) -- inferred equivalent call
		end
	end)
	local function addMachine(model) -- 1 equivalent call inferred from this helper
		if model:IsA("Model") and (model.Name == Practice.KEEPER_MACHINE or model.Name == Practice.DEFEND_MACHINE) then
			addFaded(model)
		end
	end

	for _, child in folder:GetChildren() do
		addMachine(child) -- inferred equivalent call
	end

	folder.ChildAdded:Connect(addMachine)

	if not v4 then
		v4 = true
		RunService:BindToRenderStep("PracticeKeeperKicks", Enum.RenderPriority.Input.Value + 3, stepKicks)
	end

	RunService:BindToRenderStep("PracticeKeeperFades", Enum.RenderPriority.Last.Value + 20, function(p: number)
		if not v5 then
			stepFades()
		end

		stepBall(folder, p)
	end)
	startScore(data.gui, folder, data.notice)
end

return KeeperDrill