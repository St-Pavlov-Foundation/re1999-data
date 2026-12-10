-- chunkname: @modules/logic/tac/battle/asset/behaviortreenode/common/TacBTNode_WaitForDecisionTask.lua

module("modules.logic.tac.battle.asset.behaviortreenode.common.TacBTNode_WaitForDecisionTask", package.seeall)

local TacBTNode_WaitForDecisionTask = class("TacBTNode_WaitForDecisionTask", QBTNode_Task)

function TacBTNode_WaitForDecisionTask:onStart(context)
	context.owner.parent.move:stopMove()

	return QBTDefine.NodeResult.InProgress
end

return TacBTNode_WaitForDecisionTask
