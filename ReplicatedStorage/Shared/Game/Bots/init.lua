local modules = {
	Config = require((script:WaitForChild("Config"))),
	Tactics = require((script:WaitForChild("Tactics"))),
	Names = require((script:WaitForChild("Names")))
}

return table.freeze(modules)