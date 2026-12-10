-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_35002.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_35002", package.seeall)

local TacAbilityBlueprint_35002 = class("TacAbilityBlueprint_35002", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_35002:createBlueprint()
	local startNode = QBPNode_Start.New(QBPNode_Action.New(self, self._enterNormalForm, QBPEnum.ActionMode.Context))
	local hurtNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnDamageApplied_TacBattle, false)

	hurtNode:next(QBPNode_Action.New(self, self._onDamageApplied, QBPEnum.ActionMode.Context))

	local cooldownNode = QBPNode_EventEntry_Ability.New(TacGameplayAbilityEvent.getCooldownEndedEvent(30012), false)

	cooldownNode:next(QBPNode_Action.New(self, self._tryProduceCoin, QBPEnum.ActionMode.Context))

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._leaveNormalForm, QBPEnum.ActionMode.Context))

	return startNode, hurtNode, cooldownNode, endNode
end

function TacAbilityBlueprint_35002:_enterNormalForm(context)
	local actor = context.context.caster
	local effectSpec = actor.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.form, actor, self.abilityDefine)

	context.handler.dataMap.formEffectId = actor.effect:applyEffectSpecToSelf(effectSpec)

	actor.move:stopMove()
	actor.abilitySystem.basicAttackSpec:requestStopActiveAbilities()

	local coinSpec = actor.abilitySystem:getAbilitySpecByTag(TacGasAssetEnum.Tag.EngineerCoinAbility)

	if not coinSpec:isOnCooldown() then
		local spreadS = (actor.data and actor.data.uid or 0) % 16 * 0.04

		coinSpec:applyCooldown(actor, spreadS)
	end
end

function TacAbilityBlueprint_35002:_tryProduceCoin(context)
	local actor = context.context.caster

	if not context.handler.dataMap.formEffectId or not actor.health:isAlive() then
		return
	end

	local coinSpec = actor.abilitySystem:getAbilitySpecByTag(TacGasAssetEnum.Tag.EngineerCoinAbility)

	if coinSpec:canActivateAbility(actor) then
		coinSpec:activateAbility(coinSpec:createAbility(actor))
	end
end

function TacAbilityBlueprint_35002:_onDamageApplied(context, eventParams)
	local actor = context.context.caster

	if eventParams[1] <= 0 or not actor.health:isAlive() or not context.handler.dataMap.formEffectId then
		return
	end

	local combatSpec = actor.abilitySystem:getAbilitySpecByTag(TacGasAssetEnum.Tag.EngineerCombatFormAbility)

	if not combatSpec:canActivateAbility(actor) then
		return
	end

	self:_leaveNormalForm(context)
	combatSpec:activateAbility(combatSpec:createAbility(actor))
	context:requestStopAbility(false)
end

function TacAbilityBlueprint_35002:_leaveNormalForm(context)
	local dataMap = context.handler.dataMap
	local effectId = dataMap.formEffectId

	if not effectId then
		return
	end

	dataMap.formEffectId = nil

	local actor = context.context.caster

	actor.effect:removeEffect(effectId)

	local coinSpec = actor.abilitySystem:getAbilitySpecByTag(TacGasAssetEnum.Tag.EngineerCoinAbility)

	coinSpec:requestStopActiveAbilities(true)
	coinSpec:cancelCooldown()
end

return TacAbilityBlueprint_35002
