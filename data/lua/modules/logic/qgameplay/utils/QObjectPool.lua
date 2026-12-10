-- chunkname: @modules/logic/qgameplay/utils/QObjectPool.lua

module("modules.logic.qgameplay.utils.QObjectPool", package.seeall)

local QObjectPool = class("QObjectPool")

function QObjectPool:ctor(objectClass, world)
	self._class = objectClass
	self._world = world
	self._pool = {}
end

function QObjectPool:release()
	self:clear()

	self._pool = nil
	self._class = nil
	self._world = nil
end

function QObjectPool:clear()
	for _, value in ipairs(self._pool) do
		value:release()
	end

	tabletool.clear(self._pool)
end

function QObjectPool:get(ctorParams, ...)
	local value = self:_getOrCreate(ctorParams)

	value:enableWithData(...)

	return value
end

function QObjectPool:getWithoutEnable(ctorParams, ...)
	local value = self:_getOrCreate(ctorParams)

	value:setData(...)

	return value
end

function QObjectPool:_getOrCreate(ctorParams)
	return table.remove(self._pool) or self:_create(ctorParams)
end

function QObjectPool:_create(ctorParams)
	local value

	if ctorParams then
		value = self._class.New(unpack(ctorParams))
	else
		value = self._class.New()
	end

	value:setWorld(self._world)
	value:init(false)

	return value
end

function QObjectPool:prewarm(count, ctorParams)
	for i = #self._pool + 1, count do
		table.insert(self._pool, self:_create(ctorParams))
	end
end

function QObjectPool:getCount()
	return #self._pool
end

function QObjectPool:recycle(value)
	value:disable()
	table.insert(self._pool, value)
end

return QObjectPool
