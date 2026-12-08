return {
	Name = "divehead",
	Description = "Stands you facing the goal in the box and plays you a low bouncing ball, for a diving header.",
	Group = "Game",
	Args = {
		{
			Type = "string",
			Name = "mode",
			Description = "across (if left out): a low ball from out wide; front: a ball bouncing in front of you. A number here is the height",
			Optional = true
		},
		{
			Type = "number",
			Name = "height",
			Description = "How high the ball's centre is above the grass as it comes through (across), or at the top of its first bounce (front), in studs",
			Optional = true
		}
	}
}