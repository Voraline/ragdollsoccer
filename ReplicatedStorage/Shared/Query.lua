local Query = {}

function Query.all(object, p: string)
	return object:QueryDescendants(p)
end

function Query.filter(object, p: string, callback)
	local descendants = object:QueryDescendants(p)

	for i = #descendants, 1, -1 do
		if not callback(descendants[i]) then
			table.remove(descendants, i)
		end
	end

	return descendants
end

function Query.map(object, p: string, callback)
	local descendants = object:QueryDescendants(p)
	local result = table.create(#descendants)

	for k, descendant in descendants do
		result[k] = callback(descendant)
	end

	return result
end

function Query.first(object, p: string)
	return object:QueryDescendants(p)[1]
end

function Query.one(object, p: string)
	local descendants = object:QueryDescendants(p)

	if #descendants ~= 1 then
		error(`expected 1 instance from query; got {#descendants} instances (selector: {p})`, 2)
	end

	return descendants[1]
end

return Query