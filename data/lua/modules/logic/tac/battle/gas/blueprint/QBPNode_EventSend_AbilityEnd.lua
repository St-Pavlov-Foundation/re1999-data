-- chunkname: @modules/logic/tac/battle/gas/blueprint/QBPNode_EventSend_AbilityEnd.lua

module("modules.logic.tac.battle.gas.blueprint.QBPNode_EventSend_AbilityEnd", package.seeall)

local QBPNode_EventSend_AbilityEnd = class("QBPNode_EventSend_AbilityEnd", QBPNode)

function QBPNode_EventSend_AbilityEnd:executeSync(handler)
	handler.context:requestStopAbility(false)
end

function QBPNode_EventSend_AbilityEnd:next(node)
	error(self.__cname .. " 不允许连接后继节点")
end

return QBPNode_EventSend_AbilityEnd
