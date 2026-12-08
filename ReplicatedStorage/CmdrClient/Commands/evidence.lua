return {
	Name = "evidence",
	Aliases = {},
	Description = "Shows what the movement watch recorded for one player (a record only: it acts on no one).",
	Group = "Game",
	Args = {
		{
			Type = "string",
			Name = "player",
			Description = "A username, a user id, or a player in this server"
		}
	}
}