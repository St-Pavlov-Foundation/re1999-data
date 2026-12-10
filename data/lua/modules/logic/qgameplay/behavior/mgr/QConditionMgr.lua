-- chunkname: @modules/logic/qgameplay/behavior/mgr/QConditionMgr.lua

module("modules.logic.qgameplay.behavior.mgr.QConditionMgr", package.seeall)

local QConditionMgr = class("QConditionMgr", QComponent)

function QConditionMgr:onRelease()
	self._conditions = nil
end

function QConditionMgr:check(condition, ...)
	return self._conditions[condition](self, ...)
end

return QConditionMgr
