return {
	Name = "suspects",
	Aliases = {},
	Description = "Lists the players the movement watch recorded most (a record only: it acts on no one).",
	Group = "Game",
	Args = {
		{
			Type = "integer",
			Name = "count",
			Description = "How many to list (15 if left out, 50 at the most)",
			Optional = true
		}
	}
}