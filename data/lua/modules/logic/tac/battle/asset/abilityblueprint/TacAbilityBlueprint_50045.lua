-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50045.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50045", package.seeall)

local TacAbilityBlueprint_50045 = class("TacAbilityBlueprint_50045", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50045:createBlueprint()
	local defeatedNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnActorDefeated_TacBattle, false)

	defeatedNode:next(QBPNode_Action.New(self, self._onActorDefeated, QBPEnum.ActionMode.Context))

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._removeEffect, QBPEnum.ActionMode.Context))

	return defeatedNode, endNode
end

function TacAbilityBlueprint_50045:_onActorDefeated(context, eventParams)
	local target = eventParams[1]
	local caster = context.context.caster

	if not target.data:isEnemy(caster.data.campId) or not caster.health:isAlive() then
		return
	end

	local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)
	local rate = levelAsset.inheritRate
	local attributes = TacGasAssetEnum.Attribute
	local tags = TacGasAssetEnum.SetByCallerTag
	local dataMap = context.handler.dataMap
	local attackBonus = (dataMap.attackBonus or 0) + target.attr:getValue(attributes.Attack) * rate
	local defenseBonus = (dataMap.defenseBonus or 0) + target.attr:getValue(attributes.Defense) * rate
	local maxHpBonus = (dataMap.maxHpBonus or 0) + target.attr:getValue(attributes.MaxHp) * rate

	dataMap.attackBonus = attackBonus
	dataMap.defenseBonus = defenseBonus
	dataMap.maxHpBonus = maxHpBonus

	local handle = dataMap.inheritanceHandle

	if handle and caster.effect:getEffectByHandle(handle) then
		local magnitudes = dataMap.magnitudes

		if not magnitudes then
			magnitudes = {}
			dataMap.magnitudes = magnitudes
		end

		magnitudes[tags.AttackBonus] = attackBonus
		magnitudes[tags.DefenseBonus] = defenseBonus
		magnitudes[tags.MaxHpBonus] = maxHpBonus

		caster.effect:updateSetByCallerMagnitudes(handle, magnitudes)
	else
		local effectSpec = caster.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.inheritance, caster, self.abilityDefine)

		effectSpec:setSetByCallerMagnitude(tags.AttackBonus, attackBonus)
		effectSpec:setSetByCallerMagnitude(tags.DefenseBonus, defenseBonus)
		effectSpec:setSetByCallerMagnitude(tags.MaxHpBonus, maxHpBonus)

		dataMap.inheritanceHandle = caster.effect:applyEffectSpecToSelf(effectSpec)
	end

	local healSpec = caster.effect:createEffectSpec(40003, self.abilityDefine)

	healSpec:setSetByCallerMagnitude(tags.HealSourceValue, caster.attr:getValue(attributes.MaxHp))
	healSpec:setSetByCallerMagnitude(tags.HealPower, levelAsset.healRate)
	caster.effect:applyEffectSpecToSelf(healSpec)
end

function TacAbilityBlueprint_50045:_removeEffect(context)
	local dataMap = context.handler.dataMap

	if dataMap.inheritanceHandle then
		context.context.caster.effect:removeEffect(dataMap.inheritanceHandle)

		dataMap.inheritanceHandle = nil
	end
end

return TacAbilityBlueprint_50045
