return {
	Name = "watch",
	Aliases = {},
	Description = "Puts a player on the exploit watchlist (they can be kicked for cheating only while kicks are on).",
	Group = "Game",
	Args = {
		{
			Type = "string",
			Name = "player",
			Description = "A username, a user id, or a player in this server"
		},
		{
			Type = "string",
			Name = "reason",
			Description = "speed, spin, teleport or staff (staff if left out)",
			Optional = true
		}
	}
}