return {
	Name = "unwatch",
	Aliases = {},
	Description = "Takes a player off the exploit watchlist (a ban stays: lift it in the admin panel).",
	Group = "Game",
	Args = {
		{
			Type = "string",
			Name = "player",
			Description = "A username, a user id, or a player in this server"
		}
	}
}