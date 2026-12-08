return {
	Name = "aigoalie",
	Description = "AI goalkeepers: alone turns both goals' on (or off if any is on); blue or red turns that team's goal on or off; on or off sets both.",
	Group = "Game",
	Args = {
		{
			Type = "string",
			Name = "goal",
			Description = "blue, red, on or off (leave it out to switch both)",
			Optional = true
		}
	}
}