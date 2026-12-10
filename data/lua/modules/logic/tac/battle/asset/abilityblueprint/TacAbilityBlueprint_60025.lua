-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_60025.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_60025", package.seeall)

local TacAbilityBlueprint_60025 = class("TacAbilityBlueprint_60025", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_60025:ctor(abilityDefine)
	TacAbilityBlueprint_60025.super.ctor(self, abilityDefine)

	self._targetFilter = {
		unsorted = true,
		relation = TacGasAssetEnum.TargetRelation.Ally
	}
end

function TacAbilityBlueprint_60025:createBlueprint()
	local apply = QBPNode_Action.New(self, self._applyEffects, QBPEnum.ActionMode.Context)
	local entry = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnAliveChessRemove_TacBattle, false, TacBattleEnum.AbilityEventSource.ActorMgr)

	entry:next(apply)

	local start = QBPNode_Start.New(entry)

	start:next(apply)

	return start
end

function TacAbilityBlueprint_60025:_applyEffects(context, eventParams)
	local campId = context.context.caster.campId

	if eventParams and eventParams[1] and eventParams[1].data.campId ~= campId then
		return
	end

	local targets = context.world.targetQuery:collectAll(campId, self._targetFilter, 2)

	if #targets == 1 then
		local survivor = targets[1]
		local effectSpec = context.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.attributeBonus, nil, self.abilityDefine)

		effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.AttributeBonus, self.abilityDefine:getLevelAsset(context.context.spec.level).attributeBonus)
		survivor.effect:applyEffectSpecToSelf(effectSpec)
		context:requestStopAbility(false)
	end
end

return TacAbilityBlueprint_60025
