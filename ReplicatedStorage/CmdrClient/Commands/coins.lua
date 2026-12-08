return {
	Name = "coins",
	Aliases = { "givecoins" },
	Description = "Gives coins to the players named (a negative amount takes them away).",
	Group = "Game",
	Args = {
		{ Type = "players", Name = "players", Description = "Who gets the coins" },
		{
			Type = "integer",
			Name = "amount",
			Description = "How many coins each (negative takes them away)"
		}
	}
}