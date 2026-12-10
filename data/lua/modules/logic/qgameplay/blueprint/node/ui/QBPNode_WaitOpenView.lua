-- chunkname: @modules/logic/qgameplay/blueprint/node/ui/QBPNode_WaitOpenView.lua

module("modules.logic.qgameplay.blueprint.node.ui.QBPNode_WaitOpenView", package.seeall)

local QBPNode_WaitOpenView = class("QBPNode_WaitOpenView", QBPNode)

QBPNode_WaitOpenView.isAsync = true

function QBPNode_WaitOpenView:ctor(viewName, viewParam, isImmediate)
	QBPNode_WaitOpenView.super.ctor(self)

	self.viewName = viewName
	self.viewParam = viewParam
	self.isImmediate = isImmediate
end

function QBPNode_WaitOpenView:onExecute(executor)
	local container = ViewMgr.instance:getContainer(self.viewName)

	if container and container:isOpen() and container.viewGO then
		executor:reqComplete()

		return
	end

	executor:bindAsyncEvent(ViewMgr.instance, ViewEvent.OnOpenView, self._onOpenView)
	ViewMgr.instance:openView(self.viewName, self.viewParam, self.isImmediate)
end

function QBPNode_WaitOpenView:_onOpenView(executor, viewName)
	if viewName == self.viewName then
		executor:reqComplete()
	end
end

return QBPNode_WaitOpenView
