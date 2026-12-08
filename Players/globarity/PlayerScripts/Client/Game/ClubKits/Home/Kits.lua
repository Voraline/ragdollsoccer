local parent = script.Parent.Parent.Parent
local ClubCreate = require((parent:WaitForChild("Clubs"):WaitForChild("Scenes"):WaitForChild("ClubCreate")))

local cframe = CFrame.Angles(0, 3.141592653589793, 0)

local function body(p: string, anchor: CFrame)
	for _, body2 in ClubCreate.bodies do
		if body2.name == p then
			local clone = table.clone(body2)
			clone.anchor = anchor
			return clone
		end
	end

	error("ClubCreate has no " .. p)
end

return {
	hold = 0,
	duration = ClubCreate.duration,
	camera = ClubCreate.camera,
	light = ClubCreate.light,
	backdrop = {
		image = "rbxassetid://83269840092707",
		cframe = CFrame.new(
			4.01826477,
			6.66971064,
			13.5442152,
			0.741698682,
			-0.0289842207,
			0.670106709,
			0,
			0.999065936,
			0.0432127416,
			-0.670733213,
			-0.0320508331,
			0.741005898
		),
		half = Vector2.new(1.216656, 0.304164),
		card = 0.176327,
		anchor = Vector2.new(0.474813, 0)
	},
	bodies = { body("Anthem3", CFrame.new(-1.7, 0, 0) * cframe), body("Anthem4", CFrame.new(1.7, 0, 0.3) * cframe) }
}