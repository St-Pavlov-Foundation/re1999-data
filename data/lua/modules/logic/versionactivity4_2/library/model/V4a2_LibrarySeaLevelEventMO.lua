-- chunkname: @modules/logic/versionactivity4_2/library/model/V4a2_LibrarySeaLevelEventMO.lua

module("modules.logic.versionactivity4_2.library.model.V4a2_LibrarySeaLevelEventMO", package.seeall)

local V4a2_LibrarySeaLevelEventMO = pureTable("V4a2_LibrarySeaLevelEventMO")

function V4a2_LibrarySeaLevelEventMO:init(co)
	self._co = co
	self._isTrigger = false
	self._eventCo = lua_activity255_event.configDict[co.type]
end

function V4a2_LibrarySeaLevelEventMO:onResetEvent()
	self._isTrigger = false
end

function V4a2_LibrarySeaLevelEventMO:onTrigger()
	self._isTrigger = true
end

function V4a2_LibrarySeaLevelEventMO:isTrigger()
	return self._isTrigger
end

function V4a2_LibrarySeaLevelEventMO:getConfig()
	return self._co
end

function V4a2_LibrarySeaLevelEventMO:getEventConfig()
	return self._eventCo
end

return V4a2_LibrarySeaLevelEventMO
