return {
	Name = "proserver",
	Aliases = { "protest" },
	Description = "Starts a test 8v8 Pro server and sends you there, with the players named.",
	Group = "Game",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Who else goes (if left out: only you)",
			Optional = true
		}
	}
}