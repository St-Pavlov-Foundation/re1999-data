-- chunkname: @modules/logic/qgameplay/utils/QSimpleObjectPool.lua

module("modules.logic.qgameplay.utils.QSimpleObjectPool", package.seeall)

local QSimpleObjectPool = class("QSimpleObjectPool")

function QSimpleObjectPool:ctor(objectClass)
	self._class = objectClass
	self._pool = {}
end

function QSimpleObjectPool:release()
	self:clear()

	self._pool = nil
	self._class = nil
end

function QSimpleObjectPool:clear()
	for _, value in ipairs(self._pool) do
		if value.release then
			value:release()
		end
	end

	tabletool.clear(self._pool)
end

function QSimpleObjectPool:get(ctorParams, ...)
	local value = table.remove(self._pool) or self:_create(ctorParams)

	if value.setData then
		value:setData(...)
	end

	return value
end

function QSimpleObjectPool:_create(ctorParams)
	if ctorParams then
		return self._class.New(unpack(ctorParams))
	end

	return self._class.New()
end

function QSimpleObjectPool:prewarm(count, ctorParams)
	for i = #self._pool + 1, count do
		table.insert(self._pool, self:_create(ctorParams))
	end
end

function QSimpleObjectPool:recycle(value)
	if value.clear then
		value:clear()
	end

	table.insert(self._pool, value)
end

return QSimpleObjectPool
