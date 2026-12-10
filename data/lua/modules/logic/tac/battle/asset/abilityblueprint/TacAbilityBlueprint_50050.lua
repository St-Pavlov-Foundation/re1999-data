-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50050.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50050", package.seeall)

local TacAbilityBlueprint_50050 = class("TacAbilityBlueprint_50050", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50050:createBlueprint()
	local startNode = QBPNode_Action.New(self, self._updateReduction, QBPEnum.ActionMode.Context)
	local shieldNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Shield), false)

	shieldNode:next(QBPNode_Action.New(self, self._updateReduction, QBPEnum.ActionMode.Context))

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._removeReduction, QBPEnum.ActionMode.Context))

	return QBPNode_Start.New(startNode), shieldNode, endNode
end

function TacAbilityBlueprint_50050:_updateReduction(context)
	local actor = context.context.caster
	local dataMap = context.handler.dataMap

	if actor.attr:getValue(TacGasAssetEnum.Attribute.Shield) > 0 then
		if not dataMap.reductionEffectId then
			local effectSpec = actor.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.reduction, actor, self.abilityDefine)

			effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.ReductionRate, self.abilityDefine:getLevelAsset(context.context.spec.level).damageReduction)

			dataMap.reductionEffectId = actor.effect:applyEffectSpecToSelf(effectSpec)
		end
	else
		self:_removeReduction(context)
	end
end

function TacAbilityBlueprint_50050:_removeReduction(context)
	local dataMap = context.handler.dataMap

	if not dataMap.reductionEffectId then
		return
	end

	context.context.caster.effect:removeEffect(dataMap.reductionEffectId)

	dataMap.reductionEffectId = nil
end

return TacAbilityBlueprint_50050
