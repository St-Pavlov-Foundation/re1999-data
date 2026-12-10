-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_MeleeBasicAttack.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_MeleeBasicAttack", package.seeall)

local TacAbilityBlueprint_MeleeBasicAttack = class("TacAbilityBlueprint_MeleeBasicAttack", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_MeleeBasicAttack:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self.executeBasicAttack
	}, self._getBasicAttackPlaySpeed)
end

function TacAbilityBlueprint_MeleeBasicAttack:executeBasicAttack(context, hitIndex)
	local abilityContext = context.context
	local actor = abilityContext.caster
	local targetActor = actor.world.targetQuery:getAliveActor(abilityContext.targetUid)

	if not targetActor then
		return
	end

	local abilityDefine = self.abilityDefine
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local effectSpec = self:createDamageEffectSpec(40001, actor, TacGasAssetEnum.Attribute.Attack, levelAsset.damagePower)
	local isFirstHit = hitIndex == nil or hitIndex == 1
	local silenceSpec = isFirstHit and self:_consumeSilenceReadyEffect(actor)

	actor.effect:applyEffectSpecToTarget(effectSpec, targetActor)

	if silenceSpec then
		actor.effect:applyEffectSpecToTarget(silenceSpec, targetActor)
	end

	local knockback = isFirstHit and levelAsset.hitKnockback

	if knockback and actor.tag:hasTag(knockback.requiredTag) and actor.world.targetQuery:isAlive(targetActor) then
		targetActor.impulse:applyKnockbackFrom(actor, knockback)
	end
end

function TacAbilityBlueprint_MeleeBasicAttack:_consumeSilenceReadyEffect(actor)
	local readyTag = TacGasAssetEnum.Tag.BasicAttackSilenceReady

	if not actor.tag:hasTag(readyTag) then
		return
	end

	local readyEffect = actor.effect:getEffectByGrantedTag(readyTag)

	if not readyEffect then
		return
	end

	local readyAsset = readyEffect.effectAsset
	local silenceSpec = actor.effect:createEffectSpec(42011, readyEffect.spec.data, readyAsset.silenceDurationS)

	actor.effect:removeEffect(readyEffect.handle)

	return silenceSpec
end

return TacAbilityBlueprint_MeleeBasicAttack
