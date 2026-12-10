-- chunkname: @modules/logic/qgameplay/behaviortree/node/QBTNode_SimpleParallel.lua

module("modules.logic.qgameplay.behaviortree.node.QBTNode_SimpleParallel", package.seeall)

local QBTNode_SimpleParallel = class("QBTNode_SimpleParallel", QBTNode_Composite)

function QBTNode_SimpleParallel:ctor(name, mainTask, backgroundTree, finishMode, services)
	QBTNode_SimpleParallel.super.ctor(self, name, {
		mainTask,
		backgroundTree
	}, services)

	self.finishMode = finishMode or QBTDefine.SimpleParallelMode.Immediate

	assert(isTypeOf(mainTask, QBTNode_Task), "SimpleParallel 的 Main 必须是 Task")
end

function QBTNode_SimpleParallel:getNextChild(prevChild, lastResult)
	if not prevChild then
		return 1
	end

	return nil, lastResult
end

return QBTNode_SimpleParallel
