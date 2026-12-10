-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30013.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30013", package.seeall)

local TacAbilityBlueprint_30013 = class("TacAbilityBlueprint_30013", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30013:ctor(abilityDefine)
	TacAbilityBlueprint_30013.super.ctor(self, abilityDefine)

	self._targetFilter = {
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
end

function TacAbilityBlueprint_30013:createBlueprint()
	local repeatNode = QBPNode_Repeat.New(self.abilityDefine.updateIntervalS, nil, true, true)

	repeatNode:addRepeat(self, self._gainShield)

	return QBPNode_Start.New(repeatNode)
end

function TacAbilityBlueprint_30013:_gainShield(handler)
	local abilityContext = handler.context.context
	local actor = abilityContext.caster

	if not actor.health:isAlive() then
		return
	end

	local abilityDefine = self.abilityDefine
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local maxHp = actor.attr:getValue(TacGasAssetEnum.Attribute.MaxHp)
	local remainingCapacity = maxHp * levelAsset.shieldLimitRate - actor.attr:getValue(TacGasAssetEnum.Attribute.Shield)

	if remainingCapacity <= 0 then
		return
	end

	local hasTraining = actor.tag:hasTag(TacGasAssetEnum.Tag.EngineerShieldTraining)
	local maxCount = hasTraining and levelAsset.trainingEnemyCount or 1
	local enemyCount = actor.world.targetQuery:countInRange(actor, self._targetFilter, levelAsset.shieldRange, maxCount)

	if enemyCount > 0 then
		local shieldRate = hasTraining and enemyCount >= levelAsset.trainingEnemyCount and levelAsset.trainingShieldRate or levelAsset.shieldRate
		local shieldValue = math.min(maxHp * shieldRate, remainingCapacity)
		local effectSpec = actor.effect:createEffectSpec(40004, abilityDefine)

		effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.ShieldValue, shieldValue)
		actor.effect:applyEffectSpecToSelf(effectSpec)
	end
end

return TacAbilityBlueprint_30013
