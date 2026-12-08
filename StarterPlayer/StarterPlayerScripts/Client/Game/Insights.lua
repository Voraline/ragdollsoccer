local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local Insights = require((Shared:WaitForChild("Game"):WaitForChild("Insights")))

local LocalPlayer = Players.LocalPlayer
local surface = Insights.SURFACE

local function onScreen(instance)
	while instance do
		if instance:IsA("GuiObject") then
			if not instance.Visible then
				return false
			end
		elseif instance:IsA("LayerCollector") then
			return instance.Enabled
		end

		instance = instance.Parent
	end

	return false
end

local function surfaceNow(gameUI)
	if not gameUI then
		return surface.OTHER
	end

	local starterOfferAway = gameUI:FindFirstChild("StarterOfferAway")

	if starterOfferAway and onScreen(starterOfferAway:FindFirstChild("StarterOffer")) then
		return surface.OFFER_AWAY
	end

	local locker = gameUI:FindFirstChild("Locker")

	if locker and onScreen(locker:FindFirstChild("StarterOffer")) then
		return surface.OFFER_LOCKER
	end

	local shop = gameUI:FindFirstChild("Shop")

	if shop and onScreen(shop) then
		if onScreen(shop:FindFirstChild("Gift")) then
			return surface.GIFT
		end

		return surface.SHOP
	end

	if onScreen(gameUI:FindFirstChild("PlayMenu")) then
		return surface.PLAY
	end

	if onScreen(gameUI:FindFirstChild("ServerBrowser")) then
		return surface.SERVERS
	end

	if locker and onScreen(locker) then
		return surface.LOCKER
	end

	return surface.OTHER
end

return {
	OnStart = function()
		if not Insights.ON then
			return
		end

		local remoteEvent = Net:RemoteEvent(Insights.REMOTE)
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local v = surface.OTHER
		local v2 = -1e999
		local function look() -- 2 equivalent calls inferred from this helper
			local v3 = surfaceNow(playerGui:FindFirstChild("GameUI"))

			if v3 == surface.OTHER then
				return if os.clock() - v2 <= 5 then v else surface.OTHER
			else
				local now = os.clock()
				v = v3
				v2 = now
				return v3
			end
		end

		local v3 = 0
		RunService.Heartbeat:Connect(function()
			local now = os.clock()

			if v3 <= now then
				v3 = now + 0.25
				local v4 = surfaceNow(playerGui:FindFirstChild("GameUI"))

				if v4 == surface.OTHER then
					if os.clock() - v2 <= 5 then
						return
					else
						local _other = surface.OTHER
					end
				else
					local now2 = os.clock()
					v = v4
					v2 = now2
				end
			end
		end)
		local function tell(p: string, p2: number, flag: boolean) -- 3 equivalent calls inferred from this helper
			remoteEvent:FireServer("prompt", p, p2, flag == true, look()) -- inferred equivalent call
		end

		if RunService:IsStudio() then
			local insightsDebugClient = Instance.new("BindableFunction")
			insightsDebugClient.Name = "InsightsDebugClient"
			function insightsDebugClient.OnInvoke(p: string, p2: string?, value: number?, flag: boolean?)
				if p ~= "surface" then
					if p ~= "tell" or p2 ~= "Product" and p2 ~= "GamePass" or type(value) ~= "number" then
						return nil
					end

					tell(p2, value, flag == true) -- inferred equivalent call
				end

				return look() -- inferred equivalent call
			end

			insightsDebugClient.Parent = ReplicatedStorage
		end

		MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, p2: number, flag: boolean)
			if p == LocalPlayer then
				tell("GamePass", p2, flag) -- inferred equivalent call
			end
		end)
		MarketplaceService.PromptProductPurchaseFinished:Connect(function(p: number, p2: number, flag: boolean)
			if p == LocalPlayer.UserId then
				tell("Product", p2, flag) -- inferred equivalent call
			end
		end)
	end
}