-- chunkname: @modules/logic/qgameplay/base/QWorld.lua

module("modules.logic.qgameplay.base.QWorld", package.seeall)

local QWorld = class("QWorld", QComponent)

function QWorld:ctor(worldType, rootGo, ...)
	QWorld.super.ctor(self, ...)

	self.worldType = worldType
	self.rootGo = rootGo

	self:setWorld(self)
end

function QWorld:onInitData()
	self.blueprintPool = QBPPool.New(self)
	self.timelineMgr = self:addComponentByObject(QTimelineManager.New())
	self.poolMgr = self:addComponentByObject(QPoolMgr.New())

	math.randomseed(os.time())
end

function QWorld:onRelease()
	self.blueprintPool:release()

	self.blueprintPool = nil
	self.poolMgr = nil
	self.timelineMgr = nil
end

function QWorld:onDestroy()
	self.rootGo = nil

	QGameplayController.instance:unregisterWorld(self.worldType)
	QWorld.super.onDestroy(self)
end

function QWorld:canTick()
	return self.isEnable and not self.isDispose and not GameSceneMgr.instance:isClosing()
end

function QWorld:setWorld()
	QWorld.super.setWorld(self, self)
end

return QWorld
