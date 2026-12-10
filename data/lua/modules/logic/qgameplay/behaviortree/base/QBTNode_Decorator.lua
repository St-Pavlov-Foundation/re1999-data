-- chunkname: @modules/logic/qgameplay/behaviortree/base/QBTNode_Decorator.lua

module("modules.logic.qgameplay.behaviortree.base.QBTNode_Decorator", package.seeall)

local QBTNode_Decorator = class("QBTNode_Decorator")

function QBTNode_Decorator:ctor(name, abortMode)
	self.name = name
	self.abortMode = abortMode or QBTDefine.FlowAbortMode.None
end

function QBTNode_Decorator:calculateCondition(blackboard)
	return true
end

return QBTNode_Decorator
