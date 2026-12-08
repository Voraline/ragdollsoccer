local parent = script.Parent.Parent.Parent
local ClubCreate = require((parent:WaitForChild("Clubs"):WaitForChild("Scenes"):WaitForChild("ClubCreate")))

local clone = table.clone(ClubCreate)
clone.hold = 0
clone.backdrop = {
	image = "rbxassetid://124841459136721",
	cframe = CFrame.new(
		7.59265041,
		7.16773176,
		21.693285,
		0.793021739,
		-0.0252865851,
		0.608668387,
		0,
		0.999138236,
		0.0415083021,
		-0.609193444,
		-0.0329169855,
		0.792338252
	),
	half = Vector2.new(1.031212, 0.257803),
	card = 0.149451,
	anchor = Vector2.new(0.32927, 0.005978)
}

return clone