-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50039.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50039", package.seeall)

local TacAbilityBlueprint_50039 = class("TacAbilityBlueprint_50039", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50039:createBlueprint()
	local hurtNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnDamageApplied_TacBattle, false)

	hurtNode:next(QBPNode_Action.New(self, self._onDamageApplied, QBPEnum.ActionMode.Context))

	return hurtNode
end

function TacAbilityBlueprint_50039:_onDamageApplied(context, eventParams)
	local damage, casterUid, isCounterDamage = eventParams[1], eventParams[2], eventParams[3]
	local caster = context.context.caster

	if damage <= 0 or not caster.health:isAlive() then
		return
	end

	if isCounterDamage then
		return
	end

	local source = caster.world.targetQuery:getAliveActor(casterUid)

	if not source or source == caster then
		return
	end

	if math.random() >= self.abilityDefine:getLevelAsset(context.context.spec.level).triggerRate then
		return
	end

	local damageSpec = self:createDamageEffectSpec(40001, caster, TacGasAssetEnum.Attribute.Defense, self.abilityDefine:getLevelAsset(context.context.spec.level).damagePower)

	damageSpec.tags[TacGasAssetEnum.Tag.CounterDamage] = true

	caster.effect:applyEffectSpecToTarget(damageSpec, source)
end

return TacAbilityBlueprint_50039
