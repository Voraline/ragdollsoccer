local modules = {
	Families = require(script:WaitForChild("Families")),
	Rules = require(script:WaitForChild("Rules")),
	Flight = require(script:WaitForChild("Flight")),
	Strike = require(script:WaitForChild("Strike")),
	Select = require(script:WaitForChild("Select")),
	Plan = require(script:WaitForChild("Plan")),
	Header = require(script:WaitForChild("Header")),
	Bicycle = require(script:WaitForChild("Bicycle")),
	Dive = require(script:WaitForChild("Dive"))
}

return table.freeze(modules)