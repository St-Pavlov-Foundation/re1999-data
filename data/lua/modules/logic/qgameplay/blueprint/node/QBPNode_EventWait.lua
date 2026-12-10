-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_EventWait.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_EventWait", package.seeall)

local QBPNode_EventWait = class("QBPNode_EventWait", QBPNode)

QBPNode_EventWait.isAsync = true

function QBPNode_EventWait:ctor(controller, event)
	QBPNode_EventWait.super.ctor(self)

	self.controller = controller
	self.event = event
end

function QBPNode_EventWait:onExecute(executor)
	executor:bindAsyncEvent(self.controller, self.event, self._onEvent)
end

function QBPNode_EventWait:_onEvent(executor)
	executor:reqComplete()
end

return QBPNode_EventWait
