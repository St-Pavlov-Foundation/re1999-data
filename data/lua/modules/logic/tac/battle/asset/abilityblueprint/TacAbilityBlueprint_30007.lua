-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30007.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30007", package.seeall)

local TacAbilityBlueprint_30007 = class("TacAbilityBlueprint_30007", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30007:createBlueprint()
	local damageNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnDamageDealt_TacBattle, false)

	damageNode:next(QBPNode_Action.New(self, self._onDamageDealt, QBPEnum.ActionMode.Context))

	local incomingNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnDamageIncoming_TacBattle, false)

	incomingNode:next(QBPNode_Action.New(self, self._onDamageIncoming, QBPEnum.ActionMode.Context))

	return damageNode, incomingNode
end

function TacAbilityBlueprint_30007:_onDamageDealt(context, eventParams)
	local damage = eventParams[1]
	local caster = context.context.caster

	if not caster.health:isAlive() or not caster.tag:hasTag(TacGasAssetEnum.Tag.LifeSteal) then
		return
	end

	local dataMap = context.handler.dataMap
	local lifeStealEffect = caster.effect:getEffectByHandle(dataMap.lifeStealHandle)

	if not lifeStealEffect then
		lifeStealEffect = caster.effect:getEffectByGrantedTag(TacGasAssetEnum.Tag.LifeSteal)

		if not lifeStealEffect then
			return
		end

		dataMap.lifeStealHandle = lifeStealEffect.handle
	end

	local rate = lifeStealEffect.spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.LifeStealRate)
	local healSpec = caster.effect:createEffectSpec(40003, self.abilityDefine)

	healSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealSourceValue, damage)
	healSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower, rate)
	caster.effect:applyEffectSpecToSelf(healSpec)
end

function TacAbilityBlueprint_30007:_onDamageIncoming(context, eventParams)
	local damage = eventParams[1]
	local caster = context.context.caster

	if damage < caster.attr:getValue(TacGasAssetEnum.Attribute.Hp) or caster.tag:hasTag(TacGasAssetEnum.Tag.DeathProtection) or not caster.tag:hasTag(TacGasAssetEnum.Tag.DeathProtectionReady) then
		return
	end

	local readyEffect = caster.effect:getEffectByGrantedTag(TacGasAssetEnum.Tag.DeathProtectionReady)

	if not readyEffect then
		return
	end

	local duration = readyEffect.spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DeathProtectionDuration)
	local effectSpec = caster.effect:createEffectSpec(41002, nil, duration)

	effectSpec:copySource(readyEffect.spec)
	caster.effect:removeEffect(readyEffect.handle)
	caster.effect:applyEffectSpecToSelf(effectSpec)
end

return TacAbilityBlueprint_30007
