-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30024.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30024", package.seeall)

local TacAbilityBlueprint_30024 = class("TacAbilityBlueprint_30024", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30024:ctor(abilityDefine)
	TacAbilityBlueprint_30024.super.ctor(self, abilityDefine)

	self._targetFilter = {
		overlap = true,
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
end

function TacAbilityBlueprint_30024:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Hit] = self._applyEffects
	})
end

function TacAbilityBlueprint_30024:_applyEffects(context, hitIndex)
	local abilityContext = context.context
	local caster = abilityContext.caster

	if not caster.health:isAlive() then
		return
	end

	caster.world.camera:shake(0.3, 0.5, 1)

	local abilityDefine = self.abilityDefine
	local query = caster.world.targetQuery
	local level = abilityContext.spec.level
	local radius = abilityDefine:getRange(level, caster)
	local dataMap = context.handler.dataMap
	local targets = dataMap.damageTargets or {}

	dataMap.damageTargets = nil

	query:collectCircle(caster.data.campId, caster.data.x, caster.data.z, radius, self._targetFilter, nil, targets)

	if #targets == 0 then
		dataMap.damageTargets = targets

		return
	end

	local hasFinale = caster.tag:hasTag(TacGasAssetEnum.Tag.HeroSlamFinale)
	local hasHeal = caster.tag:hasTag(TacGasAssetEnum.Tag.HeroSlamHeal)
	local levelAsset = abilityDefine:getLevelAsset(level)
	local finalKnockback = hasFinale and hitIndex == abilityDefine.damageCount and levelAsset.finalKnockback
	local stunSpec

	if hitIndex == 1 and hasFinale then
		stunSpec = caster.effect:createEffectSpec(42010, abilityDefine, levelAsset.firstStunS)
	end

	local attributes = TacGasAssetEnum.Attribute
	local damageSpec, lastAttack, lastGeneralMult, lastExtraMult
	local hitCount = 0

	for index = 1, #targets do
		local target = targets[index]

		if query:isAlive(target) then
			local attack = caster.attr:getValue(attributes.Attack)
			local generalMult = caster.attr:getValue(attributes.GeneralDamageMultiplier)
			local extraMult = caster.attr:getValue(attributes.ExtraDamageMultiplier)

			if not damageSpec or attack ~= lastAttack or generalMult ~= lastGeneralMult or extraMult ~= lastExtraMult then
				damageSpec = self:_createImpactDamage(context, hitIndex)
				lastAttack, lastGeneralMult, lastExtraMult = attack, generalMult, extraMult
			end

			caster.effect:applyEffectSpecToTarget(damageSpec, target)

			hitCount = hitCount + 1

			if stunSpec and query:isAlive(target) then
				target.effect:applyEffectSpecToSelf(stunSpec)
			elseif finalKnockback and query:isAlive(target) then
				target.impulse:applyKnockbackFrom(caster, finalKnockback)
			end
		end
	end

	tabletool.clear(targets)

	dataMap.damageTargets = targets

	if hasHeal and hitCount > 0 and caster.health:isAlive() then
		self:_healAfterImpact(context, hitCount)
	end
end

function TacAbilityBlueprint_30024:_createImpactDamage(context, hitIndex)
	local caster = context.context.caster
	local define = self.abilityDefine
	local levelAsset = define:getLevelAsset(context.context.spec.level)
	local power = levelAsset.damagePower

	if hitIndex == define.damageCount and caster.tag:hasTag(TacGasAssetEnum.Tag.HeroSlamFinale) then
		power = power * levelAsset.finalDamageMultiplier
	end

	local spec = self:createDamageEffectSpec(40001, caster, TacGasAssetEnum.Attribute.Attack, power)

	spec.cues = define.hitCues

	return spec
end

function TacAbilityBlueprint_30024:_healAfterImpact(context, hitCount)
	local caster = context.context.caster
	local define = self.abilityDefine
	local levelAsset = define:getLevelAsset(context.context.spec.level)
	local spec = caster.effect:createEffectSpec(40003, define)

	spec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealSourceValue, caster.attr:getValue(TacGasAssetEnum.Attribute.MaxHp))
	spec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower, math.min(hitCount, levelAsset.maxHealTargetsPerHit) * levelAsset.healPerTarget)
	caster.effect:applyEffectSpecToSelf(spec)
end

return TacAbilityBlueprint_30024
