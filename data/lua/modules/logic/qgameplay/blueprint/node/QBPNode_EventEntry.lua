-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_EventEntry.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_EventEntry", package.seeall)

local QBPNode_EventEntry = class("QBPNode_EventEntry", QBPNode)

QBPNode_EventEntry.isEventEntry = true
QBPNode_EventEntry.isAsync = true

function QBPNode_EventEntry:ctor(obj, event, once)
	QBPNode_EventEntry.super.ctor(self)

	self.obj = obj
	self.event = event
	self.once = once ~= false
end

function QBPNode_EventEntry:onExecute(executor)
	executor:bindAsyncEvent(self.obj, self.event, self._onEvent)
end

function QBPNode_EventEntry:_onEvent(executor, ...)
	local eventParams

	if select("#", ...) == 0 then
		eventParams = QBPExecutor.EmptyEventParams
	else
		eventParams = {
			...
		}
	end

	if self.once then
		executor.eventParams = eventParams

		executor:reqComplete()
	else
		executor.runner:triggerEntryBranch(executor.handler, self.nextNodes, eventParams)
	end
end

return QBPNode_EventEntry
