local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProMode = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Game"):WaitForChild("ProMode")))

local LocalPlayer = Players.LocalPlayer

local Pro = {}
Pro.OPEN_DELAY = 1
Pro.LEFT_QUIET = 10

function Pro.OnStart()
	if not ProMode.isPro() then
		return
	end

	local remoteEvent = ReplicatedStorage:WaitForChild(ProMode.REMOTE, 60)

	if not (remoteEvent and remoteEvent:IsA("RemoteEvent")) then
		warn("[Pro] no " .. ProMode.REMOTE .. ": the server's Pro rules aren't on")
		return
	end

	local Hud = require((script:WaitForChild("Hud")))
	local Bodies = require((script:WaitForChild("Bodies")))
	local ThrowIn = require((script:WaitForChild("ThrowIn")))
	local VARView = require((script:WaitForChild("VARView")))
	local HalfTime = require((script:WaitForChild("HalfTime")))
	local Tackles = require((script:WaitForChild("Tackles")))
	local SentOff = require((script:WaitForChild("SentOff")))
	local Cards = require((script:WaitForChild("Cards")))
	local Marker = require((script:WaitForChild("Marker")))
	local SetPiece = require((script:WaitForChild("SetPiece")))
	local BallOut = require((script:WaitForChild("BallOut")))
	local PenaltyLine = require((script:WaitForChild("PenaltyLine")))
	local RunUp = require((script:WaitForChild("RunUp")))
	task.spawn(Hud.start, remoteEvent)
	local mannequinClient = script.Parent:FindFirstChild("MannequinClient")
	local module

	if mannequinClient and mannequinClient:IsA("ModuleScript") then
		module = require(mannequinClient)
	end

	Bodies.start(module)
	Tackles.start(remoteEvent, module)
	SentOff.start()
	task.spawn(Cards.start)
	task.spawn(Marker.start)
	task.spawn(SetPiece.start)
	task.spawn(BallOut.start)
	task.spawn(PenaltyLine.start)
	task.spawn(RunUp.start)
	ThrowIn.start(remoteEvent, Hud)
	VARView.start(remoteEvent)
	HalfTime.start(remoteEvent)

	local lobby = script.Parent:FindFirstChild("Lobby")

	if lobby and lobby:IsA("ModuleScript") then
		local module2 = require(lobby)
		task.spawn(function()
			local flag = false
			local v = true
			local v2 = nil

			while true do
				task.wait(0.5)
				local character = LocalPlayer.Character

				if character then
					if character:GetAttribute("Team") == nil then
						if flag then
							v = true
							flag = false
						end

						local returnedToLobby = LocalPlayer:GetAttribute("ReturnedToLobby")

						if
							v
							and type(returnedToLobby) == "number"
							and workspace:GetServerTimeNow() - returnedToLobby < Pro.LEFT_QUIET
						then
							v = false
						end

						if v and LocalPlayer:GetAttribute("InTutorial") ~= true then
							local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
							local gameUI = playerGui and playerGui:FindFirstChild("GameUI")
							local teamSelect = gameUI and gameUI:FindFirstChild("TeamSelect")
							local playMenu = gameUI and gameUI:FindFirstChild("PlayMenu")

							if
								teamSelect and teamSelect:IsA("GuiObject") and teamSelect.Visible
								or playMenu and playMenu:IsA("GuiObject") and playMenu.Visible
							then
								v = false
								v2 = nil
							else
								local matchSummary = gameUI and gameUI:FindFirstChild("MatchSummary")

								local matchPack = gameUI and gameUI:FindFirstChild("MatchPack")
								local packOpening = playerGui and playerGui:FindFirstChild("PackOpening")

								local afkNotice = gameUI and gameUI:FindFirstChild("AfkNotice")

								if
									matchSummary and matchSummary:IsA("GuiObject") and matchSummary.Visible
									or playerGui and playerGui:FindFirstChild("FullTimeLoading")
									or matchPack and matchPack:IsA("GuiObject") and matchPack.Visible
									or afkNotice and afkNotice:IsA("GuiObject") and afkNotice.Visible
									or packOpening and packOpening:IsA("ScreenGui") and packOpening.Enabled
								then
									v2 = nil
								else
									v2 = v2 or os.clock()

									if os.clock() - v2 >= Pro.OPEN_DELAY and module2.openPicker then
										module2.openPicker()
										v = false
									end
								end
							end
						else
							v2 = nil
						end
					else
						flag = true
						v = false
						v2 = nil
					end
				else
					v2 = nil
				end
			end
		end)
	end

	print("[Pro] 8v8 Pro match on this screen")
end

return Pro