-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50056.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50056", package.seeall)

local TacAbilityBlueprint_50056 = class("TacAbilityBlueprint_50056", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50056:createBlueprint()
	local deadNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnNegativeActorDead_TacBattle, false, TacBattleEnum.AbilityEventSource.World)

	deadNode:next(QBPNode_Action.New(self, self._onNegativeActorDead, QBPEnum.ActionMode.Context))

	return deadNode
end

function TacAbilityBlueprint_50056:_onNegativeActorDead(context, eventParams)
	local target = eventParams[1]
	local caster = context.context.caster

	if not caster.health:isAlive() or not target.data:isEnemy(caster.data.campId) then
		return
	end

	local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)

	caster.abilitySystem:reduceSkillCooldowns(levelAsset.cooldownReductionS)
end

return TacAbilityBlueprint_50056
