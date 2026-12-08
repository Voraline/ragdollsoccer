local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TweenUtil = require(Shared:WaitForChild("TweenUtil"))
local Trove = require(Shared:WaitForChild("Trove"))

local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local color = Color3.new(1, 1, 1)
local color2 = Color3.new(0, 0, 0)

return table.freeze({
	bind = function(parent, p)
		local v = Trove.new()
		local fill = parent:FindFirstChild("Fill") or parent
		local scale = parent:FindFirstChild("Scale")

		if not scale then
			scale = Instance.new("UIScale")
			scale.Name = "Scale"
			scale.Parent = parent
		end

		local brackets = parent:FindFirstChild("Brackets")
		local backgroundColor3 = fill.BackgroundColor3
		local size

		if brackets then
			size = brackets.Size
		else
			size = nil
		end

		local function show(guiState)
			local v2 = guiState == Enum.GuiState.Press
			local v3 = guiState == Enum.GuiState.Hover

			if v2 then
				TweenUtil.Play(scale, tweenInfo, { Scale = 0.94 })
				TweenUtil.Play(fill, tweenInfo, {
					BackgroundColor3 = backgroundColor3:Lerp(color2, 0.08)
				})
			else
				TweenUtil.Play(scale, tweenInfo2, {
					Scale = v3 and 1.04 or 1
				})
				local play = TweenUtil.Play
				local backgroundColor

				if v3 then
					backgroundColor = backgroundColor3:Lerp(color, 0.22)
				else
					backgroundColor = backgroundColor3
				end

				play(fill, tweenInfo, { BackgroundColor3 = backgroundColor })
			end

			if brackets and size then
				local v4 = (v3 or v2) and 1.1 or 1
				TweenUtil.Play(brackets, tweenInfo2, {
					Size = UDim2.fromScale(size.X.Scale * v4, size.Y.Scale * v4)
				})
			end
		end

		v:Connect(parent:GetPropertyChangedSignal("GuiState"), function()
			show(parent.GuiState)
		end)

		if p and p.onActivated then
			v:Connect(parent.Activated, p.onActivated)
		end

		show(parent.GuiState)

		return function()
			v:Destroy()
		end
	end
})