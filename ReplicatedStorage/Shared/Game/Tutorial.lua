return {
	REMOTE_STEP = "TutorialStep",
	ONBOARDING = {
		{ key = "Joined", name = "Joined the game (new player)", from = "server" },
		{ key = "Loaded", name = "Tutorial loaded on screen", from = "client" },
		{ key = "DribblePrompt", name = "Dribble 1/3: told to walk to the ball", from = "client" },
		{ key = "DribbleMoved", name = "Dribble 2/3: started moving", from = "client" },
		{ key = "DribbleDone", name = "Dribble 3/3: picked up the ball", from = "client" },
		{ key = "PassPrompt", name = "Pass 1/5: told to pass to the teammate", from = "client" },
		{ key = "PassTool", name = "Pass 2/5: had the kick picked (key 1 on PC)", from = "client" },
		{ key = "PassCharge", name = "Pass 3/5: started charging the pass", from = "client" },
		{ key = "PassKicked", name = "Pass 4/5: passed the ball", from = "client" },
		{ key = "PassDone", name = "Pass 5/5: the teammate got the ball", from = "client" },
		{
			key = "PokePrompt",
			name = "Poke 1/3: told to poke the ball off the opponent",
			from = "client"
		},
		{ key = "PokeTried", name = "Poke 2/3: tried a poke", from = "client" },
		{ key = "PokeDone", name = "Poke 3/3: won the ball", from = "client" },
		{ key = "ShootPrompt", name = "Shoot 1/5: told to shoot into the goal", from = "client" },
		{
			key = "ShootTool",
			name = "Shoot 2/5: had the kick picked (key 1 on PC)",
			from = "client"
		},
		{ key = "ShootCharge", name = "Shoot 3/5: started charging the shot", from = "client" },
		{ key = "ShootKicked", name = "Shoot 4/5: took a shot", from = "client" },
		{ key = "ShootDone", name = "Shoot 5/5: scored", from = "client" },
		{ key = "Finished", name = "Tutorial finished", from = "client" },
		{ key = "LobbyArrow", name = "Lobby 1/3: shown the way to the play zone", from = "client" },
		{ key = "LobbyPicker", name = "Lobby 2/3: opened the team picker", from = "client" },
		{
			key = "LobbyTeam",
			name = "Lobby 3/3: picked a team (test B: put on one)",
			from = "server"
		},
		{ key = "FirstTouch", name = "First match: first time on the ball", from = "server" }
	},
	SKIPPED_FUNNEL = "Tutorial skipped",
	SKIPPED = {
		{ key = "Skipped", name = "Skipped the tutorial", from = "client" },
		{ key = "LobbyArrow", name = "Lobby 1/3: shown the way to the play zone", from = "client" },
		{ key = "LobbyPicker", name = "Lobby 2/3: opened the team picker", from = "client" },
		{
			key = "LobbyTeam",
			name = "Lobby 3/3: picked a team (test B: put on one)",
			from = "server"
		},
		{ key = "FirstTouch", name = "First match: first time on the ball", from = "server" }
	},
	EVENTS = {
		Skipped = "TutorialSkipped",
		Quit = "TutorialQuit",
		Retry = "TutorialRetry",
		Seconds = "TutorialSeconds",
		Replayed = "TutorialReplayed",
		Sprint = "TutorialSprint"
	},
	RETRIES = {
		DribbleLost = "Dribble: lost the ball",
		PassMissed = "Pass: missed the teammate",
		PokeMissed = "Poke: missed the ball",
		ShotMissed = "Shoot: missed the goal",
		ShotSaved = "Shoot: the ball stopped short",
		WalkedIn = "Shoot: dribbled it in instead of shooting"
	},
	SPRINT = { Sprinted = "Sprinted after the ball", Jogged = "Did not sprint" },
	PARTS = {
		{ name = "Dribble", from = "DribblePrompt", to = "DribbleDone" },
		{ name = "Pass", from = "PassPrompt", to = "PassDone" },
		{ name = "Poke", from = "PokePrompt", to = "PokeDone" },
		{ name = "Shoot", from = "ShootPrompt", to = "ShootDone" },
		{ name = "Whole tutorial", from = "Loaded", to = "Finished" },
		{ name = "Lobby way to the team picker", from = "LobbyArrow", to = "LobbyPicker" }
	},
	number = function(items, p: string)
		for k, item in items do
			if item.key == p then
				return k
			end
		end

		return nil
	end
}