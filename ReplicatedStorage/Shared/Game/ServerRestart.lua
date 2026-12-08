local ServerRestart = {
	PHASE = "ServerRestart",
	AT = "ServerRestartAt",
	SHOW_AT = "ServerRestartShowAt",
	LINE = "ServerRestartLine",
	DEADLINE = "ServerRestartDeadline",
	AFTER_TEXT = "New update! This server restarts after the match.",
	COUNT_TEXT = "Server restarting for an update in %d seconds!",
	ARRIVED_TEXT = "The game has been updated!",
	STUDIO_TEXT = "In the live game everyone moves to an updated server now. Studio can't teleport.",
	TELEPORT_KEY = "updated"
}

function ServerRestart.countLine(p: number)
	return string.format(ServerRestart.COUNT_TEXT, (math.max(1, (math.round(p)))))
end

return ServerRestart