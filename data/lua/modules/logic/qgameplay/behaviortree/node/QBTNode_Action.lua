-- chunkname: @modules/logic/qgameplay/behaviortree/node/QBTNode_Action.lua

module("modules.logic.qgameplay.behaviortree.node.QBTNode_Action", package.seeall)

local QBTNode_Action = class("QBTNode_Action", QBTNode_Task)

function QBTNode_Action:ctor(name, callback)
	QBTNode_Action.super.ctor(self, name)

	self.callback = callback
end

function QBTNode_Action:onStart(context)
	return self.callback(context)
end

return QBTNode_Action
