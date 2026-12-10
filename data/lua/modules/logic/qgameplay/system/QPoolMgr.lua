-- chunkname: @modules/logic/qgameplay/system/QPoolMgr.lua

module("modules.logic.qgameplay.system.QPoolMgr", package.seeall)

local QPoolMgr = class("QPoolMgr", QComponent)

function QPoolMgr:onInitData()
	self.btContextPool = QSimpleObjectPool.New(QBTContext)
	self.btCallbackPool = QSimpleObjectPool.New(QBTCallback)
	self.timelinePlayerPool = QObjectPool.New(QTimelinePlayer, self.world)
end

function QPoolMgr:onRelease()
	self.timelinePlayerPool:release()

	self.timelinePlayerPool = nil

	self.btContextPool:release()

	self.btContextPool = nil

	self.btCallbackPool:release()

	self.btCallbackPool = nil
end

return QPoolMgr
