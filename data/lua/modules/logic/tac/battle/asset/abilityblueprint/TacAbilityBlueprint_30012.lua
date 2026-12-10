-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30012.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30012", package.seeall)

local TacAbilityBlueprint_30012 = class("TacAbilityBlueprint_30012", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30012:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._produceCoin
	})
end

function TacAbilityBlueprint_30012:_produceCoin(context)
	local actor = context.context.caster

	if not actor.health:isAlive() or not actor.tag:hasTag(TacGasAssetEnum.Tag.EngineerNormalForm) then
		return
	end

	local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)
	local coinCount = levelAsset.coinCount

	if actor.tag:hasTag(TacGasAssetEnum.Tag.EngineerCoinTraining) and math.random() < levelAsset.extraCoinChance then
		coinCount = coinCount + levelAsset.extraCoinCount
	end

	if actor.data.campId == TacBattleAssetEnum.CampId.Player then
		actor.world.battleData.engineerCoin = actor.world.battleData.engineerCoin + coinCount

		actor.world:dispatchEvent(TacBattleEvent.OnEngineerCoinProduced_TacBattle, actor, coinCount)
	end

	actor.cue:playCue(TacBattleAssetEnum.CueType.PwmjSkill1)

	if actor.tag:hasTag(TacGasAssetEnum.Tag.EngineerCoinProtection) then
		local define = self.abilityDefine
		local shield = actor.effect:createEffectSpec(40004, define)

		shield:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.ShieldValue, actor.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) * levelAsset.coinShieldRate)
		actor.effect:applyEffectSpecToSelf(shield)

		local protection = actor.world.gameplayAbilitySystem:createEffectSpec(define.effectDefines.protection, actor, define)

		actor.effect:applyEffectSpecToSelf(protection)
	end

	local growthSpec = actor.abilitySystem:getAbilitySpecByTag(TacGasAssetEnum.Tag.EngineerCoinGrowthAbility)

	if growthSpec then
		local growthDefine = growthSpec.abilityDefine
		local effectSpec = actor.world.gameplayAbilitySystem:createEffectSpec(growthDefine.effectDefines.growth, actor, growthDefine)

		effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.AttributeBonus, growthDefine:getLevelAsset(growthSpec.level).attributeBonus)
		actor.effect:applyEffectSpecToSelf(effectSpec, coinCount)
	end
end

return TacAbilityBlueprint_30012
