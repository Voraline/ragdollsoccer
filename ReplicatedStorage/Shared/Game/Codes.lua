return {
	PAGE = "Codes",
	REDEEM = "CodesRedeem",
	MAX_LENGTH = 30,
	normalize = function(value)
		if type(value) == "string" then
			return (string.upper(value):gsub("%s+", ""))
		end

		return ""
	end
}