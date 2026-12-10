-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50041.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50041", package.seeall)

local TacAbilityBlueprint_50041 = class("TacAbilityBlueprint_50041", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50041:createBlueprint()
	local startNode = QBPNode_Action.New(self, self._applyEffect, QBPEnum.ActionMode.Context)
	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._removeEffect, QBPEnum.ActionMode.Context))

	return QBPNode_Start.New(startNode), endNode
end

function TacAbilityBlueprint_50041:_applyEffect(context)
	local caster = context.context.caster
	local effectSpec = caster.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.training, caster, self.abilityDefine)

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.MoveSpeedBonus, self.abilityDefine:getLevelAsset(context.context.spec.level).moveSpeedBonus)

	context.handler.dataMap.trainingEffectId = caster.effect:applyEffectSpecToSelf(effectSpec)
end

function TacAbilityBlueprint_50041:_removeEffect(context)
	local dataMap = context.handler.dataMap
	local effectId = dataMap.trainingEffectId

	dataMap.trainingEffectId = nil

	context.context.caster.effect:removeEffect(effectId)
end

return TacAbilityBlueprint_50041
