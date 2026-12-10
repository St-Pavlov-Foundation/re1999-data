-- chunkname: @modules/logic/qgameplay/utils/QQueue.lua

module("modules.logic.qgameplay.utils.QQueue", package.seeall)

local QQueue = class("QQueue")

function QQueue:ctor()
	self.count = 0
	self._head = 1
	self._tail = 0
	self._capacity = 0
	self._values = {}
end

function QQueue:release()
	self._values = nil
	self.count = nil
	self._head = nil
	self._tail = nil
	self._capacity = nil
end

function QQueue:clear()
	self.count = 0
	self._head = 1
	self._tail = 0
	self._capacity = 0
	self._values = {}
end

function QQueue:enqueue(value)
	if self.count == self._capacity then
		self:_grow()
	end

	self._tail = self._tail % self._capacity + 1
	self._values[self._tail] = value
	self.count = self.count + 1
end

function QQueue:dequeue()
	local value = self._values[self._head]

	self._values[self._head] = nil
	self.count = self.count - 1

	if self.count == 0 then
		self._head = 1
		self._tail = 0
	else
		self._head = self._head % self._capacity + 1
	end

	return value
end

function QQueue:isEmpty()
	return self.count == 0
end

function QQueue:_grow()
	local oldCapacity = self._capacity
	local oldValues = self._values

	self._capacity = math.max(oldCapacity * 2, 1)
	self._values = {}

	for index = 1, self.count do
		local oldIndex = (self._head + index - 2) % oldCapacity + 1

		self._values[index] = oldValues[oldIndex]
	end

	self._head = 1
	self._tail = self.count
end

return QQueue
