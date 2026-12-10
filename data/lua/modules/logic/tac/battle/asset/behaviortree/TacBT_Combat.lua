-- chunkname: @modules/logic/tac/battle/asset/behaviortree/TacBT_Combat.lua

module("modules.logic.tac.battle.asset.behaviortree.TacBT_Combat", package.seeall)

local TacBT_Combat = class("TacBT_Combat")

function TacBT_Combat:createBehaviorTree()
	local interval = 0.2
	local randomDeviation = 0.05
	local combat = QBTNode_Selector.New("Combat")

	combat.startTickGroup = QBTDefine.TickGroup.PrePhysics

	combat:addService(TacBTNode_SelectAbilityService.New("SelectAbility", interval, randomDeviation))

	local hasAbilityRequest = QBTNode_BlackboardDecorator.New("HasAbilityRequest", TacBattleEnum.BlackboardKey.AbilitySpec, "is_set", nil, QBTDefine.FlowAbortMode.LowerPriority)

	combat:addChild(TacBTNode_UseAbilityTask.New("UseAbility"), {
		hasAbilityRequest
	})

	local chase = QBTNode_Selector.New("Chase")

	chase.startTickGroup = QBTDefine.TickGroup.PrePhysics

	chase:addService(TacBTNode_SelectTargetService.New("SelectTarget", interval, randomDeviation))

	local needsMove = QBTNode_BlackboardDecorator.New("NeedsMove", TacBattleEnum.BlackboardKey.NeedsMove, "==", true, QBTDefine.FlowAbortMode.Both)

	chase:addChild(TacBTNode_MoveToTargetTask.New("MoveToTarget"), {
		needsMove
	})
	chase:addChild(TacBTNode_WaitForDecisionTask.New("WaitForDecision"))
	combat:addChild(chase)

	local root = QBTNode_Selector.New("Root")

	root.startTickGroup = QBTDefine.TickGroup.PrePhysics

	root:addService(TacBTNode_CombatStateService.New("CombatState"))

	local combatEnabled = QBTNode_BlackboardDecorator.New("CombatAIEnabled", TacBattleEnum.BlackboardKey.CombatAIEnabled, "==", true, QBTDefine.FlowAbortMode.Both)

	root:addChild(combat, {
		combatEnabled
	})
	root:addChild(TacBTNode_WaitForDecisionTask.New("WaitForCombat"))

	return root
end

return TacBT_Combat
