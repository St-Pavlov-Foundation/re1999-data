-- chunkname: @modules/logic/qgameplay/blueprint/node/ui/QBPNode_OpenViewWaitClose.lua

module("modules.logic.qgameplay.blueprint.node.ui.QBPNode_OpenViewWaitClose", package.seeall)

local QBPNode_OpenViewWaitClose = class("QBPNode_OpenViewWaitClose", QBPNode)

QBPNode_OpenViewWaitClose.isAsync = true

function QBPNode_OpenViewWaitClose:ctor(viewName, viewParam, isImmediate)
	QBPNode_OpenViewWaitClose.super.ctor(self)

	self.viewName = viewName
	self.viewParam = viewParam
	self.isImmediate = isImmediate
end

function QBPNode_OpenViewWaitClose:onExecute(executor)
	executor:bindAsyncEvent(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish)
	ViewMgr.instance:openView(self.viewName, self.viewParam, self.isImmediate)
end

function QBPNode_OpenViewWaitClose:_onCloseViewFinish(executor, viewName)
	if viewName == self.viewName then
		executor:reqComplete()
	end
end

return QBPNode_OpenViewWaitClose
