return {
	Name = "keeper",
	Description = "Makes a player the goalkeeper (keeper kit and dives), or back to outfield: you, or the players named.",
	Group = "Game",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Who to switch between goalkeeper and outfield (if left out: you)",
			Optional = true
		}
	}
}