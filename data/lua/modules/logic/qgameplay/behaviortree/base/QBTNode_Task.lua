-- chunkname: @modules/logic/qgameplay/behaviortree/base/QBTNode_Task.lua

module("modules.logic.qgameplay.behaviortree.base.QBTNode_Task", package.seeall)

local QBTNode_Task = class("QBTNode_Task", QBTNode)

function QBTNode_Task:onStart(context)
	return QBTDefine.NodeResult.Succeeded
end

function QBTNode_Task:onAbort(context)
	return QBTDefine.NodeResult.Aborted
end

function QBTNode_Task:onFinish(context, status)
	return
end

function QBTNode_Task:onTick(context, dt)
	return QBTDefine.NodeResult.InProgress
end

function QBTNode_Task:onAbortTick(context, dt)
	return
end

return QBTNode_Task
