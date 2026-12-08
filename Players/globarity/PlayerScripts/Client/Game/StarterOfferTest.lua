local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Game = Shared:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local StarterOfferTest = require((Game:WaitForChild("StarterOfferTest")))
local MatchPack = require((Game:WaitForChild("MatchPack")))

local LocalPlayer = Players.LocalPlayer

local v = {
	"TeamSelect",
	"PlayMenu",
	"Shop",
	"Locker",
	"Settings",
	"Clubs",
	"Clips",
	"EmoteWheel",
	"MatchSummary",
	"MatchPack",
	"ServerBrowser",
	"ReturnLobby",
	"PrivateIdEntry",
	"GiftReceived",
	"PlayerCard",
	"EventSignup",
	"Ranked"
}

local function sibling(childName: string)
	local moduleScript = script.Parent:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)
	return if success and type(result) == "table" then result else nil
end

return {
	OnStart = function()
		if not StarterOfferTest.ON then
			return
		end

		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local gameUI = playerGui:WaitForChild("GameUI", 60)
		local locker = gameUI and gameUI:WaitForChild("Locker", 30)
		local starterOffer = locker and locker:WaitForChild("StarterOffer", 30)

		if not (gameUI and locker and starterOffer and locker:IsA("GuiObject") and starterOffer:IsA("GuiObject")) then
			return
		end

		local remoteEvent = Net:RemoteEvent(StarterOfferTest.REMOTE)
		local v2 = nil

		local function holderFor()
			if v2 and v2.Parent then
				return v2
			end

			local starterOfferAway = Instance.new("Frame")
			starterOfferAway.Name = "StarterOfferAway"
			starterOfferAway.BackgroundTransparency = 1
			starterOfferAway.BorderSizePixel = 0
			starterOfferAway.Active = false
			starterOfferAway.Selectable = false
			starterOfferAway.Size = locker.Size
			starterOfferAway.Position = locker.Position
			starterOfferAway.AnchorPoint = locker.AnchorPoint
			starterOfferAway.SizeConstraint = locker.SizeConstraint
			starterOfferAway.ZIndex = locker.ZIndex

			for _, child in locker:GetChildren() do
				if not (child:IsA("UIAspectRatioConstraint") or child:IsA("UISizeConstraint") or child:IsA("UIScale")) then
					continue
				end

				local clone = child:Clone()
				clone.Parent = starterOfferAway
			end

			starterOfferAway.Parent = gameUI
			v2 = starterOfferAway
			return starterOfferAway
		end

		starterOffer:GetPropertyChangedSignal("Visible"):Connect(function()
			if starterOffer.Visible then
				local v3

				if v2 and starterOffer.Parent == v2 then
					v3 = StarterOfferTest.WHERE.AWAY
				else
					v3 = StarterOfferTest.WHERE.LOCKER
				end

				remoteEvent:FireServer("shown", v3)
			elseif v2 and starterOffer.Parent == v2 then
				task.defer(function()
					local passes = script.Parent:FindFirstChild("Passes")
					local result

					if passes and passes:IsA("ModuleScript") then
						local success
						success, result = pcall(require, passes)

						if not success or type(result) ~= "table" then
							result = nil
						end
					end

					if result and type(result.offerAway) == "function" then
						result.offerAway(nil)
					end
				end)
			end
		end)

		if not StarterOfferTest.away(LocalPlayer) then
			return
		end

		local function covered(): boolean
			if LocalPlayer:GetAttribute("InTutorial") == true then
				return true
			end

			local character = LocalPlayer.Character

			if character and character:GetAttribute("Team") ~= nil then
				return true
			end

			for _, childName in v do
				local guiObject = gameUI:FindFirstChild(childName)

				if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
					return true
				end
			end

			local fullTimeLoading = playerGui:FindFirstChild("FullTimeLoading")

			if fullTimeLoading and fullTimeLoading:IsA("LayerCollector") and fullTimeLoading.Enabled then
				return true
			end

			local packOpening = script.Parent:FindFirstChild("PackOpening")
			local result

			if packOpening and packOpening:IsA("ModuleScript") then
				local success
				success, result = pcall(require, packOpening)

				if not success or type(result) ~= "table" then
					result = nil
				end
			end

			return result ~= nil and type(result.isOpen) == "function" and result.isOpen() == true
		end

		local v3 = false
		local v4 = false
		local function afterPack()
			if v3 or v4 then
				return
			end

			v4 = true
			local packOpening = script.Parent:FindFirstChild("PackOpening")
			local result

			if packOpening and packOpening:IsA("ModuleScript") then
				local success
				success, result = pcall(require, packOpening)

				if not success or type(result) ~= "table" then
					result = nil
				end
			end

			local lastTime = os.clock()

			if result and type(result.isOpen) == "function" then
				while not result.isOpen() and os.clock() - lastTime < 3 do
					task.wait(0.2)
				end

				local lastTime2 = os.clock()

				while result.isOpen() and os.clock() - lastTime2 < 90 do
					task.wait(0.2)
				end
			end

			local lastTime2 = os.clock()
			local v5 = nil
			local v6 = false

			while os.clock() - lastTime2 < 45 do
				if covered() then
					v5 = nil
				else
					v5 = v5 or os.clock()

					if os.clock() - v5 >= StarterOfferTest.CLEAR_FOR then
						v6 = true
						break
					end
				end

				task.wait(0.2)
			end

			local passes = script.Parent:FindFirstChild("Passes")
			local result2

			if passes and passes:IsA("ModuleScript") then
				local success
				success, result2 = pcall(require, passes)

				if not success or type(result2) ~= "table" then
					result2 = nil
				end
			end

			if not v6 or not result2 or type(result2.offerAway) ~= "function" then
				v4 = false
				return
			end

			local v7 = holderFor()

			if not result2.offerAway(v7) then
				v4 = false
				return
			end

			v3 = true
			local lastTime3 = os.clock()

			while
				starterOffer.Visible
				and starterOffer.Parent == v7
				and not (os.clock() - lastTime3 >= StarterOfferTest.AWAY_FOR or covered())
			do
				task.wait(0.2)
			end

			result2.offerAway(nil)
			v4 = false
		end

		local RunService = game:GetService("RunService")

		if RunService:IsStudio() then
			local starterOfferTestDebug = Instance.new("BindableFunction")
			starterOfferTestDebug.Name = "StarterOfferTestDebug"
			function starterOfferTestDebug.OnInvoke(p: string): nil | boolean
				if p == "afterPack" then
					task.spawn(afterPack)
					return true
				end

				if p ~= "again" then
					return nil
				end

				v3 = false
				return true
			end

			starterOfferTestDebug.Parent = ReplicatedStorage
		end

		task.spawn(Net.Connect, Net, MatchPack.OPENED, function(p)
			if type(p) == "table" and type(p.results) == "table" then
				task.spawn(afterPack)
			end
		end)
	end
}