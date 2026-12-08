local Insights = {}
Insights.ON = true
Insights.REMOTE = "Insights"
Insights.EVENT = {
	PROMPT = "RobuxPrompt",
	PROBLEM = "PurchaseProblem",
	PRIVATE = "PrivateServer",
	STAY = "PrivateServerStay",
	POKE = "PokeResult"
}

Insights.SURFACE = {
	OFFER_LOCKER = "Starter offer in locker",
	OFFER_AWAY = "Starter offer after pack",
	GIFT = "Shop gift page",
	SHOP = "Shop",
	PLAY = "Play menu",
	SERVERS = "8v8 server list",
	LOCKER = "Locker room",
	OTHER = "Lobby or other",
	UNKNOWN = "Not reported"
}

Insights.PROBLEM = {
	NOT_LOADED = "Not granted: data not loaded",
	NOT_GRANTED = "Not granted: other",
	ERROR = "Error while granting",
	NO_RECEIPT = "No receipt 60 s after buying",
	UNMARKED = "Receipt not saved 20 s on",
	PASS = "Pass not granted 30 s after buying"
}

Insights.STEP = {
	PRESSED = "1 Create pressed",
	FAILED = "Teleport failed",
	OWNER = "2 Owner arrived",
	GUEST = "3 Guest arrived",
	MATCH = "4 Match with 2 or more",
	SEARCH = "ID search"
}

Insights.KNOCK = {
	TAKEN = "Taken",
	CAP = "Refused: past the cap",
	OFF = "Refused: not at the ball",
	REACH = "Refused: body too far",
	SOON = "Refused: too soon",
	OTHER = "Refused: other"
}

function Insights.ping(p: number): string
	if p < 100 then
		return "Ping under 100"
	end

	if p < 200 then
		return "Ping 100 to 199"
	end

	return if p < 300 then "Ping 200 to 299" else "Ping 300 or more"
end

function Insights.speed(p: number): string
	if p < 12 then
		return "Dribbler under 12 studs/s"
	end

	if p < 24 then
		return "Dribbler 12 to 24 studs/s"
	end

	return "Dribbler 24 studs/s or more"
end

function Insights.crowd(p: number): string
	if p <= 1 then
		return "1 player"
	end

	if p <= 3 then
		return "2 to 3 players"
	end

	if p <= 7 then
		return "4 to 7 players"
	end

	return if p <= 11 then "8 to 11 players" else "12 or more players"
end

function Insights.safe(value: string)
	return (string.sub(string.gsub(value, "[,\"'\r\n]", ""), 1, 50))
end

return Insights