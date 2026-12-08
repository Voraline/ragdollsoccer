local AssetService = game:GetService("AssetService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local ArrowMesh = require((script.Parent:WaitForChild("ArrowMesh")))

local color = Color3.fromHex("2BFFAC")
local color2 = Color3.fromHex("171512")
local color3 = Color3.fromHex("FFF9EB")
local rbxassetfontsfamiliesRobotoCondensedjson = Font.new(
	"rbxasset://fonts/families/RobotoCondensed.json",
	Enum.FontWeight.Bold
)

local Arrow = {}

local v = nil
local v2 = nil
local v3 = nil
local renderSteppedConnection = nil
local count = 0

local function buildPart()
	local v4 = nil
	local success, result = pcall(function()
		local editableMesh = AssetService:CreateEditableMesh({})

		if not editableMesh then
			error("no editable mesh (this device's memory for them is used up)")
		end

		v4 = editableMesh
		local positions = ArrowMesh.positions
		local normals = ArrowMesh.normals
		local triangles = ArrowMesh.triangles
		local v5 = {}
		local v6 = {}

		for i = 1, #positions, 3 do
			table.insert(
				v5,
				editableMesh:AddVertex(Vector3.new(positions[i], positions[i + 1], positions[i + 2]) * 1.4)
			)
			table.insert(v6, editableMesh:AddNormal((Vector3.new(normals[i], normals[i + 1], normals[i + 2]))))
		end

		for i = 1, #triangles, 3 do
			local triangle = triangles[i]
			local triangle2 = triangles[i + 1]
			local triangle3 = triangles[i + 2]
			editableMesh:SetFaceNormals(editableMesh:AddTriangle(v5[triangle], v5[triangle2], v5[triangle3]), {
				v6[triangle],
				v6[triangle2],
				v6[triangle3]
			})
		end

		return (AssetService:CreateMeshPartAsync(Content.fromObject(editableMesh), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		}))
	end)

	if success and result then
		result.Name = "TutorialArrow"
		result.Anchored = true
		result.CanCollide = false
		result.CanQuery = false
		result.CanTouch = false
		result.CastShadow = false
		result.Color = color
		result.Material = Enum.Material.SmoothPlastic
		return result, v4
	end

	warn("[Tutorial] the lobby arrow's mesh: " .. tostring(result))

	if v4 then
		v4:Destroy()
	end

	return nil, nil
end

local function zoneTop(instance)
	if instance:IsA("BasePart") then
		return instance.Position + Vector3.new(0, instance.Size.Y / 2, 0), (math.max(instance.Size.X, instance.Size.Z))
	end

	if not instance:IsA("Model") then
		return Vector3.new(0, 0, 0), 0
	end

	local boundingBox, v4 = instance:GetBoundingBox()
	return boundingBox.Position + Vector3.new(0, v4.Y / 2, 0), (math.max(v4.X, v4.Z))
end

local function buildGui(flag: boolean?)
	local tutorialMarker = Instance.new("ScreenGui")
	tutorialMarker.Name = "TutorialMarker"
	tutorialMarker.ResetOnSpawn = false
	tutorialMarker.IgnoreGuiInset = true

	tutorialMarker.ScreenInsets = Enum.ScreenInsets.None
	local gameUI = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("GameUI")
	tutorialMarker.DisplayOrder = not (gameUI and gameUI:IsA("ScreenGui")) and 10 or gameUI.DisplayOrder

	if flag then
		tutorialMarker.DisplayOrder -= 1
	end

	local marker = Instance.new("Frame")
	marker.Name = "Marker"
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	local v4 = flag and 0.07 or 0.085
	marker.Size = UDim2.fromScale(v4, v4)
	marker.BackgroundTransparency = 1
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = marker

	local badge = Instance.new("Frame")
	badge.Name = "Badge"
	badge.AnchorPoint = Vector2.new(0.5, 0.5)
	badge.Position = UDim2.fromScale(0.5, 0.5)
	badge.Size = UDim2.fromScale(0.62, 0.62)
	badge.BackgroundColor3 = color2
	badge.BorderSizePixel = 0
	badge.Parent = marker
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color3
	uiStroke.Thickness = 2
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = badge
	local chevron = Instance.new("Frame")
	chevron.Name = "Chevron"
	chevron.AnchorPoint = Vector2.new(0.5, 0.5)
	chevron.Position = UDim2.fromScale(0.5, 0.5)
	chevron.Size = UDim2.fromScale(1, 1)
	chevron.BackgroundTransparency = 1
	chevron.Parent = badge

	for _, v5 in { -1, 1 } do
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5 + v5 * 0.12020815280171306, 0.47979184719828694)
		frame.Size = UDim2.fromScale(0.14, 0.48)
		frame.Rotation = v5 * 45
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.Parent = chevron
	end

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, 0.86)
	label.Size = UDim2.fromScale(3.2, 0.34)
	label.BackgroundTransparency = 1
	label.FontFace = rbxassetfontsfamiliesRobotoCondensedjson
	label.TextScaled = true
	label.TextColor3 = color3
	label.TextStrokeColor3 = color2
	label.TextStrokeTransparency = 0.35
	label.Text = "PLAY ZONE"
	label.Parent = marker
	marker.Parent = tutorialMarker
	tutorialMarker.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return tutorialMarker, marker, chevron, label
end

local function shows(item)
	while item and not item:IsA("LayerCollector") do
		if item:IsA("GuiObject") and not item.Visible then
			return false
		end

		item = item.Parent
	end

	return item ~= nil and item.Enabled
end

function Arrow.show(p, callback, text: string?, flag: boolean?, items): boolean
	Arrow.hide()
	local v4 = count
	local v5, v6

	if flag then
		v5 = nil
	else
		v5, v6 = buildPart()
	end

	if count == v4 then
		v = v5
		v2 = v6

		if v5 then
			v5.Parent = workspace
		end

		local gui, v7, v8, v9 = buildGui(flag)
		v3 = gui
		local lastTime = os.clock()
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not p.Parent then
				v7.Visible = false
				return
			end

			local currentCamera = workspace.CurrentCamera
			local v10 = zoneTop(p)
			local v11 = os.clock() - lastTime
			local v12 = v10 + Vector3.new(0, math.sin(v11 * 1.3 * 2 * 3.141592653589793) * 0.6 + 7, 0)

			if v5 then
				local v13 = v12 + Vector3.new(0, 2.821, 0)
				v5.CFrame = CFrame.new(v13) * CFrame.Angles(0, v11 * 0.9, 0)
			end

			local viewportSize = currentCamera.ViewportSize
			local v13 = 0.07 * viewportSize.Y
			local v14 = math.max(v13, 0.25 * viewportSize.Y)
			local function onScreen(vector3: Vector3)
				local worldToViewportPoint = currentCamera:WorldToViewportPoint(vector3)

				if
					worldToViewportPoint.Z > 0
					and v13 <= worldToViewportPoint.X
					and worldToViewportPoint.X <= viewportSize.X - v13
					and v13 <= worldToViewportPoint.Y
					and worldToViewportPoint.Y <= viewportSize.Y - v13
				then
					return worldToViewportPoint
				end

				return nil
			end

			local v15

			if flag then
				v15 = v12 - Vector3.new(0, 3.6, 0)
			else
				v15 = v12 + Vector3.new(0, 7.38, 0)
			end

			local v16 = currentCamera:WorldToViewportPoint(v15)

			if not (v16.Z > 0 and v13 <= v16.X and v16.X <= viewportSize.X - v13 and v13 <= v16.Y and v16.Y <= viewportSize.Y - v13) then
				v16 = nil
			end

			if not v16 then
				local worldToViewportPoint = currentCamera:WorldToViewportPoint(v10 + Vector3.new(0, 2, 0))

				if not (worldToViewportPoint.Z > 0 and v13 <= worldToViewportPoint.X and worldToViewportPoint.X <= viewportSize.X - v13 and v13 <= worldToViewportPoint.Y and worldToViewportPoint.Y <= viewportSize.Y - v13) then
					worldToViewportPoint = nil
				end

				v16 = worldToViewportPoint or currentCamera:WorldToViewportPoint(v15)
			end

			local x = v16.X
			local y = v16.Y
			local v17

			if v16.Z > 0 and v13 <= x and x <= viewportSize.X - v13 and v13 <= y then
				v17 = y <= viewportSize.Y - v13
			else
				v17 = false
			end

			local rotation

			if v17 then
				rotation = 0
			else
				local halfViewportSize = viewportSize / 2
				local v18 = Vector2.new(x, y) - halfViewportSize

				if v16.Z <= 0 then
					v18 = -v18
				end

				if v18.Magnitude < 1 then
					v18 = Vector2.new(0, 1)
				end

				local v19 = halfViewportSize.X - v13
				local v20 = halfViewportSize.Y - v13
				local v21 = halfViewportSize + v18 * math.min(
					v19 / math.max(math.abs(v18.X), 0.001),
					v20 / math.max(math.abs(v18.Y), 0.001)
				)
				x = v21.X
				y = v21.Y

				rotation = math.deg((math.atan2(v18.Y, v18.X))) - 90
			end

			if flag then
				if v17 then
					y -= 0.049 * viewportSize.Y
				else
					y = math.min(y, 0.78 * viewportSize.Y)
				end
			end

			local v18 = math.max(y, v14)

			if flag and v17 and items then
				local v19 = 0.07 * viewportSize.Y
				local y2 = GuiService:GetGuiInset().Y

				for _, item in items do
					if not shows(item) then
						continue
					end

					local absolutePosition = item.AbsolutePosition
					local absoluteSize = item.AbsoluteSize
					local v20 = absolutePosition.Y + absoluteSize.Y + y2 + 4

					if not (math.abs(x - (absolutePosition.X + absoluteSize.X / 2)) < absoluteSize.X / 2 + v19 and v18 - v19 / 2 < v20) then
						continue
					end

					if not (v18 + v19 / 2 > absolutePosition.Y + y2) then
						continue
					end

					v18 = v20 + v19 / 2
				end
			end

			v7.Position = UDim2.fromScale(x / viewportSize.X, v18 / viewportSize.Y)
			v8.Rotation = rotation
			v7.Visible = true
			local v19 = callback()

			if text then
				if v9.Text ~= text then
					v9.Text = text
				end
			elseif v19 then
				local v20 = (Vector3.new(v10.X, v19.Y, v10.Z) - v19).Magnitude * 0.213
				v9.Text = string.format("PLAY ZONE  %d M", (math.floor(v20 + 0.5)))
			end
		end)
		return true
	end

	if v5 then
		v5:Destroy()
	end

	if v6 then
		v6:Destroy()
	end

	return false
end

function Arrow.token()
	return count
end

function Arrow.hide()
	count += 1

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v then
		v:Destroy()
		v = nil
	end

	if v2 then
		v2:Destroy()
		v2 = nil
	end

	if v3 then
		v3:Destroy()
		v3 = nil
	end
end

return Arrow