return {
	Name = "strikes",
	Aliases = {},
	Description = "Shows a player's exploit watchlist entry: strikes, ban, who added them and what happened.",
	Group = "Game",
	Args = {
		{
			Type = "string",
			Name = "player",
			Description = "A username, a user id, or a player in this server"
		}
	}
}