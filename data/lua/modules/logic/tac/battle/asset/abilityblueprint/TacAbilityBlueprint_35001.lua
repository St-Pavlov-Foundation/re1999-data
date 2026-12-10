-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_35001.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_35001", package.seeall)

local TacAbilityBlueprint_35001 = class("TacAbilityBlueprint_35001", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_35001:createBlueprint()
	local addedEvent = TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Stun, TacBattleEnum.GameplayTagEventType.Added)
	local added = QBPNode_EventEntry_Ability.New(addedEvent, false)

	added:next(QBPNode_Action.New(self, self._onStunAdded, QBPEnum.ActionMode.Context))

	local removedEvent = TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Stun, TacBattleEnum.GameplayTagEventType.Removed)
	local removed = QBPNode_EventEntry_Ability.New(removedEvent, false)

	removed:next(QBPNode_Action.New(self, self._stopAnimation, QBPEnum.ActionMode.Context))

	local finish = QBPNode_Stop.New()

	finish:next(QBPNode_Action.New(self, self._stopAnimation, QBPEnum.ActionMode.Context))

	return added, removed, finish
end

function TacAbilityBlueprint_35001:_onStunAdded(ability)
	local caster = ability.context.caster

	caster.abilitySystem:interruptAbility(TacGasAssetEnum.Tag.InterruptibleByStun)

	ability.handler.dataMap.animationHandle = caster.animComponent:playAnimation(TacBattleAssetEnum.AnimState.Idle)
end

function TacAbilityBlueprint_35001:_stopAnimation(ability)
	local dataMap = ability.handler.dataMap

	if dataMap.animationHandle then
		ability.context.caster.animComponent:stopAnimation(dataMap.animationHandle)

		dataMap.animationHandle = nil
	end
end

return TacAbilityBlueprint_35001
