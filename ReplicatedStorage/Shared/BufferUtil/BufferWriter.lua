--!native
local DataTypeBuffer = require(script.Parent.DataTypeBuffer)
require(script.Parent.Types)

local BufferWriter = {}
BufferWriter.__index = BufferWriter

function BufferWriter.new(value: number?)
	local v = typeof(value) ~= "number" and 0 or math.clamp(value, 0, 1073741824)

	return (setmetatable({ _buffer = buffer.create(v), _cursor = 0, _size = 0 }, BufferWriter))
end

function BufferWriter:_resizeUpTo(size: number)
	if size > 1073741824 then
		error(`cannot resize buffer to {size} bytes (max size: {1073741824} bytes)`, 3)
	end

	self._size = math.max(self._size, size)

	if size <= buffer.len(self._buffer) then
		return
	end

	local v = math.log(size, 2)

	if math.floor(v) ~= v then
		size = 2 ^ (math.floor(v) + 1)
	end

	local buf = self._buffer
	local buf2 = buffer.create(size)

	buffer.copy(buf2, 0, buf, 0)

	self._buffer = buf2
end

function BufferWriter:WriteInt8(value: number)
	self:_resizeUpTo(self._cursor + 1)
	buffer.writei8(self._buffer, self._cursor, value)
	self._cursor += 1
end

function BufferWriter:WriteUInt8(value: number)
	self:_resizeUpTo(self._cursor + 1)
	buffer.writeu8(self._buffer, self._cursor, value)
	self._cursor += 1
end

function BufferWriter:WriteInt16(value: number)
	self:_resizeUpTo(self._cursor + 2)
	buffer.writei16(self._buffer, self._cursor, value)
	self._cursor += 2
end

function BufferWriter:WriteUInt16(value: number)
	self:_resizeUpTo(self._cursor + 2)
	buffer.writeu16(self._buffer, self._cursor, value)
	self._cursor += 2
end

function BufferWriter:WriteInt32(value: number)
	self:_resizeUpTo(self._cursor + 4)
	buffer.writei32(self._buffer, self._cursor, value)
	self._cursor += 4
end

function BufferWriter:WriteUInt32(value: number)
	self:_resizeUpTo(self._cursor + 4)
	buffer.writeu32(self._buffer, self._cursor, value)
	self._cursor += 4
end

function BufferWriter:WriteFloat32(value: number)
	self:_resizeUpTo(self._cursor + 4)
	buffer.writef32(self._buffer, self._cursor, value)
	self._cursor += 4
end

function BufferWriter:WriteFloat64(value: number)
	self:_resizeUpTo(self._cursor + 8)
	buffer.writef64(self._buffer, self._cursor, value)
	self._cursor += 8
end

function BufferWriter:WriteBool(flag: boolean)
	self:WriteUInt8(flag and 1 or 0)
end

function BufferWriter:WriteString(str: string, count: number?)
	local v

	if count then
		v = math.min(#str, count)
	else
		v = #str
	end

	local v2 = v + 4
	self:_resizeUpTo(self._cursor + v2)
	buffer.writeu32(self._buffer, self._cursor, v)
	buffer.writestring(self._buffer, self._cursor + 4, str, count)
	self._cursor += v2
end

function BufferWriter:WriteStringRaw(str: string, count: number?)
	local v

	if count then
		v = math.min(#str, count)
	else
		v = #str
	end

	self:_resizeUpTo(self._cursor + v)
	buffer.writestring(self._buffer, self._cursor, str, count)
	self._cursor += v
end

function BufferWriter.WriteDataType(p, p2)
	local typeName = typeof(p2)
	local v = DataTypeBuffer.ReadWrite[typeName]

	if not v then
		error(`unsupported data type "{typeName}"`, 2)
	end

	v.write(p, p2)
end

function BufferWriter:Shrink()
	if self._size == buffer.len(self._buffer) then
		return
	end

	local buf = self._buffer
	local buf2 = buffer.create(self._size)

	buffer.copy(buf2, 0, buf, 0, self._size)

	self._buffer = buf2
end

function BufferWriter:GetSize()
	return self._size
end

function BufferWriter:GetCapacity()
	return buffer.len(self._buffer)
end

function BufferWriter:SetCursor(p: number)
	local cursor = math.floor(p)

	if cursor < 0 or self._size < cursor then
		error(`cursor position {cursor} out of range [0, {self._size}]`, 3)
	end

	self._cursor = cursor
end

function BufferWriter:GetCursor()
	return self._cursor
end

function BufferWriter:ResetCursor()
	self._cursor = 0
end

function BufferWriter:GetBuffer()
	return self._buffer
end

function BufferWriter:ToString()
	return buffer.tostring(self._buffer)
end

function BufferWriter.__tostring(_): string
	return "BufferWriter"
end

return BufferWriter