--!native
local BufferWriter = require(script.Parent.BufferWriter)
local DataTypeBuffer = require(script.Parent.DataTypeBuffer)
require(script.Parent.Types)

local BufferReader = {}
BufferReader.__index = BufferReader

function BufferReader:new()
	if typeof(self) == "string" then
		return BufferReader.fromString(self)
	end

	if typeof(self) == "buffer" then
		return BufferReader.fromBuffer(self)
	end

	if typeof(self) == "table" and getmetatable(self) == BufferWriter then
		return BufferReader.fromBuffer(self:GetBuffer())
	end

	error(`expected string or buffer; got {typeof(self)}`)
end

function BufferReader.fromBuffer(buf: buffer)
	return (setmetatable({ _buffer = buf, _size = buffer.len(buf), _cursor = 0 }, BufferReader))
end

function BufferReader.fromString(str: string)
	return BufferReader.fromBuffer(buffer.fromstring(str))
end

function BufferReader:_assertSize(p: number)
	if self._size < p then
		error("cursor out of bounds", 3)
	end
end

function BufferReader:ReadInt8()
	self:_assertSize(self._cursor + 1)
	local int8 = buffer.readi8(self._buffer, self._cursor)
	self._cursor += 1
	return int8
end

function BufferReader:ReadUInt8()
	self:_assertSize(self._cursor + 1)
	local uInt8 = buffer.readu8(self._buffer, self._cursor)
	self._cursor += 1
	return uInt8
end

function BufferReader:ReadInt16()
	self:_assertSize(self._cursor + 2)
	local int16 = buffer.readi16(self._buffer, self._cursor)
	self._cursor += 2
	return int16
end

function BufferReader:ReadUInt16()
	self:_assertSize(self._cursor + 2)
	local uInt16 = buffer.readu16(self._buffer, self._cursor)
	self._cursor += 2
	return uInt16
end

function BufferReader:ReadInt32()
	self:_assertSize(self._cursor + 4)
	local int32 = buffer.readi32(self._buffer, self._cursor)
	self._cursor += 4
	return int32
end

function BufferReader:ReadUInt32()
	self:_assertSize(self._cursor + 4)
	local uInt32 = buffer.readu32(self._buffer, self._cursor)
	self._cursor += 4
	return uInt32
end

function BufferReader:ReadFloat32()
	self:_assertSize(self._cursor + 4)
	local float32 = buffer.readf32(self._buffer, self._cursor)
	self._cursor += 4
	return float32
end

function BufferReader:ReadFloat64()
	self:_assertSize(self._cursor + 8)
	local float64 = buffer.readf64(self._buffer, self._cursor)
	self._cursor += 8
	return float64
end

function BufferReader:ReadBool(): boolean
	return self:ReadUInt8() == 1
end

function BufferReader:ReadString()
	local uInt32 = self:ReadUInt32()
	self:_assertSize(self._cursor + uInt32)
	local str = buffer.readstring(self._buffer, self._cursor, uInt32)
	self._cursor += uInt32
	return str
end

function BufferReader:ReadStringRaw(p: number)
	local v = math.max(0, (math.floor(p)))
	self:_assertSize(self._cursor + v)
	local stringRaw = buffer.readstring(self._buffer, self._cursor, v)
	self._cursor += v
	return stringRaw
end

function BufferReader.ReadDataType(p, p2)
	local v = DataTypeBuffer.DataTypesToString[p2]

	if not v then
		error("unsupported data type", 2)
	end

	return DataTypeBuffer.ReadWrite[v].read(p)
end

function BufferReader:SetCursor(p: number)
	local cursor = math.floor(p)

	if cursor < 0 or self._size < cursor then
		error(`cursor position {cursor} out of range [0, {self._size}]`, 3)
	end

	self._cursor = cursor
end

function BufferReader:GetCursor()
	return self._cursor
end

function BufferReader:ResetCursor()
	self._cursor = 0
end

function BufferReader:GetSize()
	return self._size
end

function BufferReader:GetBuffer()
	return self._buffer
end

function BufferReader.__tostring(_): string
	return "BufferReader"
end

return BufferReader