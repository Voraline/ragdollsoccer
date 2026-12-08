local Placement = {}
Placement.REMOTE = "CharacterPlaced"
Placement.ARRIVED = 1.5
Placement.WATCH_TIME = 4

local function flat(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

local raycastParams = RaycastParams.new()
raycastParams.RespectCanCollide = true
raycastParams.IgnoreWater = true
pcall(function()
	raycastParams.CollisionGroup = "MannequinFootQuery"
end)

function Placement.groundY(vector3: Vector3)
	local raycastResult = workspace:Raycast(
		Vector3.new(vector3.X, vector3.Y + 100, vector3.Z),
		Vector3.new(0, -400, 0),
		raycastParams
	)
	return if raycastResult then raycastResult.Position.Y else vector3.Y
end

function Placement.centreSpot()
	local field_Roblox = workspace:FindFirstChild("Field_Roblox")
	local fieldLines = field_Roblox and field_Roblox:FindFirstChild("FieldLines")

	if fieldLines and fieldLines:IsA("BasePart") then
		local position = fieldLines.Position
		return (Vector3.new(position.X, Placement.groundY(position), position.Z))
	end

	return nil
end

function Placement.standCFrame(instance, vector3: Vector3, vector3_2: Vector3)
	local v = instance:GetAttribute("PelvisHeight")

	if type(v) ~= "number" then
		local root = instance:FindFirstChild("Root")
		v = not (root and root:IsA("BasePart")) and 0 or root.Position.Y - Placement.groundY(root.Position)
	end

	local v2 = flat(vector3_2) -- inferred equivalent call
	local v3 = not (v2.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v2.Unit
	local vector3_3 = Vector3.new(vector3.X, Placement.groundY(vector3) + v, vector3.Z)
	return CFrame.lookAt(vector3_3, vector3_3 + v3)
end

function Placement.jump(instance, cframe: CFrame)
	local root = instance:FindFirstChild("Root")

	if not (root and root:IsA("BasePart")) then
		return
	end

	instance:PivotTo(cframe * root.CFrame:ToObjectSpace(instance:GetPivot()))
	root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
end

function Placement.move(instance, cframe: CFrame)
	Placement.jump(instance, cframe)
	local controllerManager = instance:FindFirstChildOfClass("ControllerManager")

	if controllerManager then
		controllerManager.MovingDirection = Vector3.new(0, 0, 0)
		local v = flat(cframe.LookVector) -- inferred equivalent call

		if v.Magnitude > 0.001 then
			controllerManager.FacingDirection = v.Unit
		end

		local activeController = controllerManager.ActiveController
		controllerManager.ActiveController = nil
		controllerManager.ActiveController = activeController
	end
end

function Placement:settle()
	if not self then
		return
	end

	if self.standNow then
		self:standNow()
	end

	self.pendingPelvis = nil

	self.visPos = nil
	self.lastYaw = nil
	self.lastVel = Vector3.new(0, 0, 0)

	for _, v in {
		"velSpring",
		"accSpring",
		"travelAccSpring",
		"turnSpring",
		"activitySpring",
		"strideSpring",
		"backSpring",
		"dropSpring"
	} do
		local v2 = self[v]

		if type(v2) == "table" and v2.Reset then
			v2:Reset(v2.Current * 0)
		end
	end

	self.lean = Vector2.zero
	self.leanVel = Vector2.zero

	self.heightRaw = nil
	self.heightOffset = 0

	self.dribbleW = 0
	self.cutW = 0
	self.moving = false
	self.stillFor = 0
	self.moveW = 0

	self.gaitSpeed = 0
	self.shares = nil
	local tune = self.tune

	if tune and self.curve then
		self.freqSpring:Reset(self.curve(tune.Cadence, 0))
		self.betaSpring:Reset(self.curve(tune.Duty, 0))
	end

	self:resetFeet(false)
end

return Placement