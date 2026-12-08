local function FullNameToPath(instance)
	return instance:GetFullName():gsub("%.", "/")
end

local Tree = {}

function Tree.Find(instance, value: string, className: string?)
	local parts = value:split("/")
	local child = instance

	for _, childName in parts do
		if childName == "" then
			error(`Invalid path: {value}`, 2)
		end

		child = child:FindFirstChild(childName)

		if child == nil then
			error(`Failed to find {value} in {instance:GetFullName():gsub("%.", "/")}`, 2)
		end
	end

	if className and not child:IsA(className) then
		error(`Got class {child.ClassName}; expected to be of type {className}`, 2)
	end

	return child
end

function Tree.Exists(instance, value: string, className: string?): boolean
	local parts = value:split("/")

	for _, childName in parts do
		if childName == "" then
			error(`Invalid path: {value}`, 2)
		end

		instance = instance:FindFirstChild(childName)

		if instance == nil then
			return false
		end
	end

	return not (className and not instance:IsA(className))
end

function Tree.Await(instance, value: string, p: number?, className: string?)
	local parts = value:split("/")
	local child = instance

	for _, childName in parts do
		if childName == "" then
			error(`Invalid path: {value}`, 2)
		end

		child = child:WaitForChild(childName, p)

		if child == nil then
			error(`Failed to await {value} in {instance:GetFullName():gsub("%.", "/")} (timeout reached)`, 2)
		end
	end

	if className and not child:IsA(className) then
		error(`Got class {child.ClassName}; expected to be of type {className}`, 2)
	end

	return child
end

return Tree