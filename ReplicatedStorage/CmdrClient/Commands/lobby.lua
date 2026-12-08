return {
	Name = "lobby",
	Description = "Sends players back to the lobby to choose a team again: you, or the players named.",
	Group = "Game",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Who to send back to the lobby (if left out: you)",
			Optional = true
		}
	}
}