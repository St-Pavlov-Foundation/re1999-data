-- chunkname: @modules/logic/qgameplay/utils/QStack.lua

module("modules.logic.qgameplay.utils.QStack", package.seeall)

local QStack = class("QStack")

function QStack:ctor()
	self.count = 0
	self._values = {}
end

function QStack:release()
	tabletool.clear(self._values)

	self._values = nil
	self.count = nil
end

function QStack:push(value)
	self.count = self.count + 1
	self._values[self.count] = value
end

function QStack:pop()
	local value = self._values[self.count]

	self._values[self.count] = nil
	self.count = self.count - 1

	return value
end

function QStack:peek()
	return self._values[self.count]
end

function QStack:get(index)
	return self._values[index]
end

function QStack:isEmpty()
	return self.count == 0
end

return QStack
