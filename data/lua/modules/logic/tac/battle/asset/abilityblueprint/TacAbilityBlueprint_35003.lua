-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_35003.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_35003", package.seeall)

local TacAbilityBlueprint_35003 = class("TacAbilityBlueprint_35003", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_35003:ctor(abilityDefine)
	TacAbilityBlueprint_35003.super.ctor(self, abilityDefine)

	self._enemyFilter = {
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
end

function TacAbilityBlueprint_35003:createBlueprint()
	local enterNode = QBPNode_Action.New(self, self._enterCombatForm, QBPEnum.ActionMode.Context)
	local repeatNode = QBPNode_Repeat.New(self.abilityDefine.updateIntervalS, nil, false, true)

	repeatNode:addRepeat(self, self._checkEnemies)
	enterNode:next(repeatNode)

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._leaveCombatForm, QBPEnum.ActionMode.Context))

	return QBPNode_Start.New(enterNode), endNode
end

function TacAbilityBlueprint_35003:_enterCombatForm(context)
	local actor = context.context.caster
	local effectSpec = actor.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.form, actor, self.abilityDefine)

	context.handler.dataMap.formEffectId = actor.effect:applyEffectSpecToSelf(effectSpec)
end

function TacAbilityBlueprint_35003:_checkEnemies(handler)
	local context = handler.context
	local actor = context.context.caster

	if not actor.health:isAlive() or not handler.dataMap.formEffectId then
		return
	end

	local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)

	if actor.world.targetQuery:countInRange(actor, self._enemyFilter, levelAsset.combatRange, true) > 0 then
		return
	end

	local normalSpec = actor.abilitySystem:getAbilitySpecByTag(TacGasAssetEnum.Tag.EngineerNormalFormAbility)

	if not normalSpec:canActivateAbility(actor) then
		return
	end

	self:_leaveCombatForm(context)
	normalSpec:activateAbility(normalSpec:createAbility(actor))
	context:requestStopAbility(false)
end

function TacAbilityBlueprint_35003:_leaveCombatForm(context)
	local dataMap = context.handler.dataMap
	local effectId = dataMap.formEffectId

	if effectId then
		dataMap.formEffectId = nil

		context.context.caster.effect:removeEffect(effectId)
	end
end

return TacAbilityBlueprint_35003
