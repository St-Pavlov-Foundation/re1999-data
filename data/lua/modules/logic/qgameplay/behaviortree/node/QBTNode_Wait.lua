-- chunkname: @modules/logic/qgameplay/behaviortree/node/QBTNode_Wait.lua

module("modules.logic.qgameplay.behaviortree.node.QBTNode_Wait", package.seeall)

local QBTNode_Wait = class("QBTNode_Wait", QBTNode_Task)

function QBTNode_Wait:ctor(name, seconds)
	QBTNode_Wait.super.ctor(self, name)

	self.seconds = seconds
end

function QBTNode_Wait:onStart(context)
	context:startDelay(self.seconds, self._onElapsed, self)

	return QBTDefine.NodeResult.InProgress
end

function QBTNode_Wait:_onElapsed(context)
	context:finish(QBTDefine.NodeResult.Succeeded)
end

return QBTNode_Wait
