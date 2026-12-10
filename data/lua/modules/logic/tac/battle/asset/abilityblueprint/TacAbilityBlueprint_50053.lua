-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50053.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50053", package.seeall)

local TacAbilityBlueprint_50053 = class("TacAbilityBlueprint_50053", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50053:createBlueprint()
	local attackNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnAbilityActivated_TacBattle, false)

	attackNode:next(QBPNode_Action.New(self, self._onAbilityActivated, QBPEnum.ActionMode.Context))

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._clearAttack, QBPEnum.ActionMode.Context))

	return attackNode, endNode
end

function TacAbilityBlueprint_50053:_onAbilityActivated(context, eventParams)
	local abilityContext = eventParams[1]

	if not abilityContext.spec.abilityDefine.isProactive then
		return
	end

	local dataMap = context.handler.dataMap
	local caster = context.context.caster
	local time = caster.world.simulation.elapsedTime

	if dataMap.targetUid ~= abilityContext.targetUid then
		self:_clearAttack(context)

		dataMap.targetUid = abilityContext.targetUid
		dataMap.lastGrowthTime = time
	end

	if not dataMap.targetUid then
		return
	end

	local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)
	local stackCount = math.floor((time - dataMap.lastGrowthTime) / levelAsset.intervalS)

	if stackCount > 0 then
		dataMap.lastGrowthTime = dataMap.lastGrowthTime + stackCount * levelAsset.intervalS

		local effectSpec = caster.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.growth, caster, self.abilityDefine)

		effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.AttributeBonus, levelAsset.attackSpeedBonus)

		dataMap.growthEffectId = caster.effect:applyEffectSpecToSelf(effectSpec, stackCount)
	end
end

function TacAbilityBlueprint_50053:_clearAttack(context)
	local dataMap = context.handler.dataMap

	context.context.caster.effect:removeEffect(dataMap.growthEffectId)

	dataMap.growthEffectId = nil
	dataMap.targetUid = nil
	dataMap.lastGrowthTime = nil
end

return TacAbilityBlueprint_50053
