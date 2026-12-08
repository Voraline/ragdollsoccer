local Clips = {}
Clips.FREE_SLOTS = 5
Clips.SLOTS_PER_PACK = 5
Clips.MAX_SLOTS = 50
Clips.MAX_PACKS = (Clips.MAX_SLOTS - Clips.FREE_SLOTS) // Clips.SLOTS_PER_PACK

Clips.PRODUCT_ID = 3726821398

Clips.MAX_BYTES = 204800
Clips.PIECE = 16384
Clips.STORE = "Clips"
Clips.NAME_MAX = 40

Clips.INFO = "ClipsInfo"
Clips.SAVE = "ClipsSave"
Clips.LOAD = "ClipsLoad"
Clips.DELETE = "ClipsDelete"
Clips.BUY = "ClipsBuy"
Clips.CHANGED = "ClipsChanged"
Clips.BOUGHT = "ClipsBought"

function Clips.slotsFor(p: number)
	return (math.min(Clips.FREE_SLOTS + math.max(p, 0) * Clips.SLOTS_PER_PACK, Clips.MAX_SLOTS))
end

return Clips