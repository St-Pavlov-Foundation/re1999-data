-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30002.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30002", package.seeall)

local TacAbilityBlueprint_30002 = class("TacAbilityBlueprint_30002", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30002:createBlueprint()
	local blockedNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnDamageBlocked_TacBattle, false)

	blockedNode:next(QBPNode_Action.New(self, self._onDamageBlocked, QBPEnum.ActionMode.Context))

	return blockedNode
end

function TacAbilityBlueprint_30002:_onDamageBlocked(context, eventParams)
	local blockedDamage = eventParams[1]
	local caster = context.context.caster

	if not caster.health:isAlive() then
		return
	end

	caster.cue:playCue(TacBattleAssetEnum.CueType.MwmjSkill1)

	if not caster.tag:hasTag(TacGasAssetEnum.Tag.BlockHeal) then
		return
	end

	local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)

	if math.random() >= levelAsset.triggerRate then
		return
	end

	local healSpec = caster.effect:createEffectSpec(40003, self.abilityDefine)

	healSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealSourceValue, blockedDamage)
	healSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower, 1)
	caster.effect:applyEffectSpecToSelf(healSpec)
end

return TacAbilityBlueprint_30002
