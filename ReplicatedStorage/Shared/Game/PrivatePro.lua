local PrivatePro = {
	PASS_ID = 2076243094,
	PASS_NAME = "Private 8v8 Servers",
	GIFT_ID = 3729297476,
	GIFT_KEY = "PrivatePro",
	MAX_PLAYERS = 16,
	REMOTE = "PrivatePro",
	OWNS = "PrivateProOwns",
	SERVER_ATTR = "PrivatePro",
	OWNER_ATTR = "PrivateProOwner",
	OWNER_NAME_ATTR = "PrivateProOwnerName",
	CODE_ATTR = "PrivateProCode",
	TEST_ATTR = "PrivateProTest",
	OWNS_TEST_ATTR = "PrivateProOwnsTest",
	ROW_KIND = "ProPrivate",
	CODE_LENGTH = 5,
	CODE_LETTERS = "BCDFGHJKLMNPQRSTVWXZ",
	BLOCKED = {
		"FCK",
		"FK",
		"FKN",
		"FVCK",
		"PHCK",
		"PHK",
		"SHT",
		"CNT",
		"KNT",
		"CVNT",
		"DCK",
		"CCK",
		"KCK",
		"CK",
		"PSS",
		"BTCH",
		"BCH",
		"WHR",
		"SLT",
		"TWT",
		"WNK",
		"BSTRD",
		"BLLCKS",
		"PRCK",
		"DMN",
		"HLL",
		"CRP",
		"TRD",
		"PP",
		"MF",
		"WTF",
		"FFS",
		"FML",
		"SMD",
		"STFD",
		"GTF",
		"KMS",
		"PNS",
		"VGN",
		"VJ",
		"JZZ",
		"JZ",
		"SPNK",
		"CM",
		"TTS",
		"TTTS",
		"BBS",
		"DLD",
		"CLT",
		"SX",
		"XXX",
		"PRN",
		"NDS",
		"NKD",
		"HRN",
		"BJ",
		"HJ",
		"BDSM",
		"MLF",
		"DTF",
		"NSFW",
		"DDLG",
		"CP",
		"PDF",
		"PD",
		"RP",
		"RPST",
		"MLST",
		"NGR",
		"NGG",
		"NGGR",
		"NJGR",
		"NKR",
		"FG",
		"FGT",
		"FGG",
		"DK",
		"TRN",
		"RTRD",
		"RTD",
		"SPC",
		"SPK",
		"CHNK",
		"KK",
		"KKK",
		"GK",
		"CN",
		"PK",
		"JP",
		"HM",
		"NZ",
		"HTLR",
		"HTL",
		"SS",
		"HH",
		"WP",
		"WPWW",
		"WD",
		"LSD",
		"THC",
		"PCP",
		"MDM",
		"XTC",
		"MTH",
		"CRCK",
		"DRGS",
		"KLL",
		"MRDR"
	},
	BUTTON = "PRIVATE SERVER",
	BROWSER_BUTTON = "CREATE PRIVATE SERVER",
	SOON = "COMING SOON",
	GOING = "Opening your private server...",
	STUDIO = "In the live game this opens your own private 8v8 server. Studio can't teleport.",
	FAILED = "Couldn't open a private server. Try again in a moment.",
	CLOSED = "Pro servers aren't open yet.",
	ROW_LINE = "%s'S PRIVATE SERVER",
	KICKED = "The owner of that private server sent you away.",
	LOCKED = "That private server is locked.",
	LOCKED_ROW = "LOCKED",
	NOT_ALLOWED = "That private server is only for the owner's friends.",
	CODE_CAPTION = "PRIVATE SERVER ID",
	ENTER_BUTTON = "ENTER PRIVATE SERVER ID",
	SHOW_ALL = "SHOW ALL SERVERS",
	ENTER_LINE = "Type the 5 letters from the bottom left corner of their screen.",
	ENTER_SHORT = "A private server ID has 5 letters.",
	FIND = "FIND",
	SEARCH_TITLE = "PRIVATE SERVER %s",
	NOT_FOUND = "NO PRIVATE SERVER WITH THE ID %s RIGHT NOW",
	CODE_GONE = "That private server has closed, or its ID has changed.",
	GIFT_TITLE = "PRIVATE 8V8 SERVERS",
	GIFT_LINE = "UNLIMITED PRIVATE SERVERS"
}

function PrivatePro.isPrivate(): boolean
	return workspace:GetAttribute(PrivatePro.SERVER_ATTR) == true
end

function PrivatePro.owner()
	local attribute = workspace:GetAttribute(PrivatePro.OWNER_ATTR)

	if type(attribute) == "number" and attribute ~= 0 then
		return attribute
	end

	return nil
end

function PrivatePro.code()
	local attribute = workspace:GetAttribute(PrivatePro.CODE_ATTR)

	if type(attribute) == "string" and #attribute == PrivatePro.CODE_LENGTH then
		return attribute
	end

	return nil
end

function PrivatePro.cleanCode(value)
	if type(value) ~= "string" or #value > 40 then
		return nil
	end

	local v = string.upper((string.gsub(value, "[^%a]", "")))
	return if #v == PrivatePro.CODE_LENGTH then v else nil
end

function PrivatePro.codeOk(value: string): boolean
	if #value ~= PrivatePro.CODE_LENGTH then
		return false
	end

	for i = 1, #value do
		if not string.find(PrivatePro.CODE_LETTERS, string.sub(value, i, i), 1, true) then
			return false
		end
	end

	for _, v in PrivatePro.BLOCKED do
		if string.find(value, v, 1, true) then
			return false
		end
	end

	return true
end

return PrivatePro