-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_WaitDelay.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_WaitDelay", package.seeall)

local QBPNode_WaitDelay = class("QBPNode_WaitDelay", QBPNode)

QBPNode_WaitDelay.isAsync = true

function QBPNode_WaitDelay:ctor(delayTimeS)
	QBPNode_WaitDelay.super.ctor(self)

	self.delayTimeS = delayTimeS
end

function QBPNode_WaitDelay:onExecute(executor)
	executor:bindAsyncRunDelay(self.delayTimeS, self._onDelay)
end

function QBPNode_WaitDelay:_onDelay(executor)
	executor:reqComplete()
end

return QBPNode_WaitDelay
