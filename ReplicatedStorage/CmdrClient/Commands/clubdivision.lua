return {
	Name = "clubdivision",
	Aliases = { "setdivision" },
	Description = "Puts a club in a division (1 to 10) at the start of a new season.",
	Group = "Game",
	Args = {
		{ Type = "string", Name = "club", Description = "me (your own club), or a club's id" },
		{
			Type = "integer",
			Name = "division",
			Description = "1 (the top) to 10 (if left out: 10)",
			Optional = true
		}
	}
}