-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_EventSend.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_EventSend", package.seeall)

local QBPNode_EventSend = class("QBPNode_EventSend", QBPNode)

function QBPNode_EventSend:ctor(controller, event, ...)
	QBPNode_EventSend.super.ctor(self)

	self.controller = controller
	self.event = event
	self.params = {
		...
	}
	self.paramCount = select("#", ...)
end

function QBPNode_EventSend:executeSync(handler, eventParams)
	self.controller:dispatchEvent(self.event, unpack(self.params, 1, self.paramCount))

	return self.nextNodes
end

return QBPNode_EventSend
