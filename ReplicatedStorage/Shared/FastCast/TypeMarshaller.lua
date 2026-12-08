local typeof = typeof
local function typeof2(p)
	local typeName = typeof(p)

	if typeName ~= "table" then
		return typeName
	end

	local metatable = getmetatable(p)

	if typeof(metatable) ~= "table" then
		return typeName
	end

	local __type = metatable.__type
	return if __type == nil then typeName else __type
end

return typeof2