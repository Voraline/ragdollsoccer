local v = {
	Backheel = {
		lift = {
			ankle = Vector3.new(0.2, -1.85, -1.9),
			pole = Vector3.new(0.03856, 0.71796, -0.69501),
			pf = 0.34907,
			foot = CFrame.fromMatrix(
				Vector3.new(0, 0, 0),
				Vector3.new(0.99642, 0.02472, 0.08082),
				Vector3.new(0.00899, 0.91986, -0.39216)
			)
		},
		contact = {
			ankle = Vector3.new(0.30298, -3.16331, -1.64258),
			pole = Vector3.new(0.03237, 0.46303, -0.88575),
			pf = 0.23455,
			foot = CFrame.fromMatrix(Vector3.new(0, 0, 0), Vector3.new(1, 0, 0), Vector3.new(0, 0.99452, -0.10453))
		},
		follow = {
			ankle = Vector3.new(0.25, -1.9, 2.2),
			pole = Vector3.new(0.05643, -0.75244, -0.65624),
			pf = 0.5236,
			foot = CFrame.fromMatrix(
				Vector3.new(0, 0, 0),
				Vector3.new(0.99472, 0.09878, -0.02773),
				Vector3.new(0.02815, -0.52266, -0.85208)
			)
		},
		ball = Vector3.new(0.8, 0, -0.45),
		plant = Vector3.new(-1.25099, 0, 0.25),
		height = 4.45
	},
	RunInside = {
		lift = {
			ankle = Vector3.new(0.35, -2.6, 1.6),
			pole = Vector3.new(0.4915, -0.40748, -0.76967),
			pf = 0.29595,
			foot = CFrame.fromMatrix(
				Vector3.new(0, 0, 0),
				Vector3.new(0.80146, 0.46857, 0.37162),
				Vector3.new(0.32646, 0.17786, -0.92833)
			)
		},
		contact = {
			ankle = Vector3.new(-0.32724, -3.05386, -1.01866),
			pole = Vector3.new(0.26521, 0.2794, -0.92282),
			pf = -0.28048,
			foot = CFrame.fromMatrix(Vector3.new(0, 0, 0), Vector3.new(1, 0, 0), Vector3.new(0, 0.99756, -0.06976))
		},
		follow = {
			ankle = Vector3.new(-0.85, -2.6, -1.9),
			pole = Vector3.new(0.2664, 0.51041, -0.81763),
			pf = 0.1117,
			foot = CFrame.fromMatrix(
				Vector3.new(0, 0, 0),
				Vector3.new(0.93201, -0.36236, 0.00797),
				Vector3.new(0.36242, 0.93196, -0.00966)
			)
		},
		ball = Vector3.new(-0.95, 0, -1.4),
		plant = Vector3.new(0.45822, 0, 1.5),
		height = 4.55
	},
	RunOutside = {
		lift = {
			ankle = Vector3.new(-0.1, -2.3, 1.9),
			pole = Vector3.new(-0.206, -0.61788, -0.75881),
			pf = 0.62463,
			foot = CFrame.fromMatrix(
				Vector3.new(0, 0, 0),
				Vector3.new(0.9569, -0.28009, -0.07675),
				Vector3.new(-0.19146, -0.40968, -0.89191)
			)
		},
		contact = {
			ankle = Vector3.new(-0.17219, -2.77882, -0.38389),
			pole = Vector3.new(-0.14495, 0.14421, -0.97887),
			pf = -0.12331,
			foot = CFrame.fromMatrix(
				Vector3.new(0, 0, 0),
				Vector3.new(0.97815, 0, -0.20791),
				Vector3.new(-0.10396, 0.86603, -0.48907)
			)
		},
		follow = {
			ankle = Vector3.new(0.85, -2.7, -1.4),
			pole = Vector3.new(0.01985, 0.46514, -0.88501),
			pf = 0.44153,
			foot = CFrame.fromMatrix(
				Vector3.new(0, 0, 0),
				Vector3.new(0.97763, 0.19251, 0.08479),
				Vector3.new(-0.11349, 0.8221, -0.55792)
			)
		},
		ball = Vector3.new(1.3, 0, -0.95),
		plant = Vector3.new(-1.75724, 0, 1),
		height = 4.45
	}
}

for _, list in v do
	table.freeze(list.lift)
	table.freeze(list.contact)
	table.freeze(list.follow)
	table.freeze(list)
end

return table.freeze(v)