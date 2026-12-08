return {
	hold = 0,
	duration = 0.1,
	camera = {
		fov = 18,
		cframe = CFrame.lookAt(Vector3.new(5, 3.5, 22), Vector3.new(0.4, 2.4, -0.6))
	},
	light = {
		ambient = Color3.fromRGB(150, 150, 150),
		color = Color3.fromRGB(255, 248, 235),
		direction = Vector3.new(-0.45, -0.8, -0.4)
	},
	background = Color3.fromRGB(170, 205, 232),
	sky = { top = Color3.fromRGB(58, 136, 216), horizon = Color3.fromRGB(170, 205, 232), at = 0.62 },
	surroundings = true,
	pitch = CFrame.new(-182.4, 1.0379, 31.5) * CFrame.Angles(0, 1.5707963267948966, 0),
	backdrop = {
		image = "rbxassetid://93951883093573",
		cframe = CFrame.new(
			5.11886406,
			3.68696308,
			20.8493824,
			0.794972122,
			-0.0112969661,
			0.60654074,
			0,
			0.99982655,
			0.0186220091,
			-0.606645942,
			-0.0148039777,
			0.794834256
		),
		half = Vector2.new(1.092853, 0.166489),
		card = 0.158384,
		anchor = Vector2.new(0.46527, -0.038012)
	},
	bodies = {}
}