-- chunkname: @modules/logic/qgameplay/behavior/mgr/QActionMgr.lua

module("modules.logic.qgameplay.behavior.mgr.QActionMgr", package.seeall)

local QActionMgr = class("QActionMgr", QComponent)

function QActionMgr:onRelease()
	self.actions = nil
end

return QActionMgr
