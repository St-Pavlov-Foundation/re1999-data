-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Action.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Action", package.seeall)

local QBPNode_Action = class("QBPNode_Action", QBPNode)

function QBPNode_Action:ctor(callbackObj, callback, mode, ...)
	QBPNode_Action.super.ctor(self)

	self.callbackObj = callbackObj
	self.callback = callback
	self.mode = mode or QBPEnum.ActionMode.Direct
	self.params = {
		...
	}
	self.paramCount = select("#", ...)
end

function QBPNode_Action:executeSync(handler, eventParams)
	if self.mode == QBPEnum.ActionMode.Context then
		self.callback(self.callbackObj, handler.context, eventParams, unpack(self.params, 1, self.paramCount))
	else
		self.callback(self.callbackObj, unpack(self.params, 1, self.paramCount))
	end

	return self.nextNodes
end

return QBPNode_Action
