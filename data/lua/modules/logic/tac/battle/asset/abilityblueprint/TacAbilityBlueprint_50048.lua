-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50048.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50048", package.seeall)

local TacAbilityBlueprint_50048 = class("TacAbilityBlueprint_50048", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50048:createBlueprint()
	local activatedNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnAbilityActivated_TacBattle, false)

	activatedNode:next(QBPNode_Action.New(self, self._onAbilityActivated, QBPEnum.ActionMode.Context))

	return activatedNode
end

function TacAbilityBlueprint_50048:_onAbilityActivated(context, eventParams)
	local abilitySpec = eventParams[1].spec

	if not abilitySpec.abilityDefine.isProactive or abilitySpec:hasTag(TacGasAssetEnum.Tag.BasicAttack) then
		return
	end

	local caster = context.context.caster
	local effectSpec = caster.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.growth, caster, self.abilityDefine)

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.AttributeBonus, self.abilityDefine:getLevelAsset(context.context.spec.level).attributeBonus)
	caster.effect:applyEffectSpecToSelf(effectSpec)
end

return TacAbilityBlueprint_50048
