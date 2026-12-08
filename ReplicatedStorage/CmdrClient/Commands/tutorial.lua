return {
	Name = "tutorial",
	Description = "Starts the new player tutorial: for you, or the players named.",
	Group = "Game",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Who to start it for (if left out: you)",
			Optional = true
		}
	}
}