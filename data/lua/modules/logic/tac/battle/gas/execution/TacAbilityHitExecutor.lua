-- chunkname: @modules/logic/tac/battle/gas/execution/TacAbilityHitExecutor.lua

module("modules.logic.tac.battle.gas.execution.TacAbilityHitExecutor", package.seeall)

local TacAbilityHitExecutor = class("TacAbilityHitExecutor")

function TacAbilityHitExecutor:setData(targetEffectSpec, damageDecayFactor, sourceEffectSpec)
	self._executionId = (self._executionId or 0) + 1
	self.targetEffectSpec = targetEffectSpec

	if targetEffectSpec then
		targetEffectSpec:addReference()
	end

	self.sourceEffectSpec = sourceEffectSpec

	if sourceEffectSpec then
		sourceEffectSpec:addReference()
	end

	self.extraTargetEffectSpec = nil
	self.damageDecayFactor = damageDecayFactor or 0
	self._distancePerStep = nil
	self._damageBonusPerStep = nil
	self._launchX, self._launchZ = nil
	self._reservationQuery = nil
	self._reservationKey = nil
	self._reservedTargetUid = nil
end

function TacAbilityHitExecutor:setTargetReservation(query, key, uid)
	self._reservationQuery = query
	self._reservationKey = key
	self._reservedTargetUid = uid
end

function TacAbilityHitExecutor:setExtraTargetEffectSpec(spec)
	if spec == self.extraTargetEffectSpec then
		return
	end

	if spec then
		spec:addReference()
	end

	if self.extraTargetEffectSpec then
		self.extraTargetEffectSpec:removeReference()
	end

	self.extraTargetEffectSpec = spec
end

function TacAbilityHitExecutor:setDistanceBonus(caster, distancePerStep, damageBonusPerStep)
	self._launchX, self._launchZ = caster.data:getPositionXZ()
	self._distancePerStep = distancePerStep
	self._damageBonusPerStep = damageBonusPerStep
end

function TacAbilityHitExecutor:clear()
	self._executionId = (self._executionId or 0) + 1

	if self._reservationQuery then
		self._reservationQuery:releaseTarget(self._reservationKey, self._reservedTargetUid)

		self._reservationQuery = nil
		self._reservationKey = nil
		self._reservedTargetUid = nil
	end

	if self.targetEffectSpec then
		self.targetEffectSpec:removeReference()

		self.targetEffectSpec = nil
	end

	if self.sourceEffectSpec then
		self.sourceEffectSpec:removeReference()

		self.sourceEffectSpec = nil
	end

	self:setExtraTargetEffectSpec(nil)

	self.damageDecayFactor = 0
	self._distancePerStep = nil
	self._damageBonusPerStep = nil
	self._launchX, self._launchZ = nil
end

function TacAbilityHitExecutor:_applyAdjustedMagnitudes(spec, decay, distanceBonus)
	local tags = TacGasAssetEnum.SetByCallerTag

	if decay ~= 1 then
		local multiplier = spec:getSetByCallerMagnitudeOrDefault(tags.DamageMultiplier, 1)

		spec:setSetByCallerMagnitude(tags.DamageMultiplier, multiplier * decay)
	end

	if distanceBonus ~= 1 then
		spec:setSetByCallerMagnitude(tags.DamageSourceValue, spec:getSetByCallerMagnitude(tags.DamageSourceValue) * distanceBonus)

		local maxHpRate = spec:getSetByCallerMagnitudeOrDefault(tags.DamageTargetMaxHpRate, 0)

		if maxHpRate ~= 0 then
			spec:setSetByCallerMagnitude(tags.DamageTargetMaxHpRate, maxHpRate * distanceBonus)
		end

		local flatBonus = spec:getSetByCallerMagnitudeOrDefault(tags.DamageFlatBonus, 0)

		if flatBonus ~= 0 then
			spec:setSetByCallerMagnitude(tags.DamageFlatBonus, flatBonus * distanceBonus)
		end
	end
end

function TacAbilityHitExecutor:_applyTargetEffect(target, hitIndex, executionId)
	local spec = self.targetEffectSpec
	local decay = self.damageDecayFactor > 0 and (1 - self.damageDecayFactor)^(hitIndex - 1) or 1
	local distanceBonus = self:_getDistanceBonus(target)

	if decay == 1 and distanceBonus == 1 then
		target.effect:applyEffectSpecToSelf(spec)

		return
	end

	if spec.effectAsset.durationPolicy ~= TacGasAssetEnum.GameplayEffectDurationPolicy.Instant or not spec:isUniqueReference() then
		local cloned = spec:clone()

		self:_applyAdjustedMagnitudes(cloned, decay, distanceBonus)
		target.effect:applyEffectSpecToSelf(cloned)

		return
	end

	local tags = TacGasAssetEnum.SetByCallerTag
	local oldMultiplier = decay ~= 1 and spec:getSetByCallerMagnitudeOrDefault(tags.DamageMultiplier) or nil
	local oldSourceValue, oldMaxHpRate, oldFlatBonus

	if distanceBonus ~= 1 then
		oldSourceValue = spec:getSetByCallerMagnitude(tags.DamageSourceValue)
		oldMaxHpRate = spec:getSetByCallerMagnitudeOrDefault(tags.DamageTargetMaxHpRate)
		oldFlatBonus = spec:getSetByCallerMagnitudeOrDefault(tags.DamageFlatBonus)
	end

	self:_applyAdjustedMagnitudes(spec, decay, distanceBonus)
	target.effect:applyEffectSpecToSelf(spec)

	if self._executionId ~= executionId then
		return
	end

	if decay ~= 1 then
		spec:setSetByCallerMagnitude(tags.DamageMultiplier, oldMultiplier)
	end

	if distanceBonus ~= 1 then
		spec:setSetByCallerMagnitude(tags.DamageSourceValue, oldSourceValue)

		if oldMaxHpRate and oldMaxHpRate ~= 0 then
			spec:setSetByCallerMagnitude(tags.DamageTargetMaxHpRate, oldMaxHpRate)
		end

		if oldFlatBonus and oldFlatBonus ~= 0 then
			spec:setSetByCallerMagnitude(tags.DamageFlatBonus, oldFlatBonus)
		end
	end
end

function TacAbilityHitExecutor:execute(target, hitIndex)
	local executionId = self._executionId
	local world = target.world

	self:_applyTargetEffect(target, hitIndex, executionId)

	if self._executionId ~= executionId then
		return
	end

	if self.extraTargetEffectSpec and world.targetQuery:isAlive(target) then
		target.effect:applyEffectSpecToSelf(self.extraTargetEffectSpec)

		if self._executionId ~= executionId then
			return
		end
	end

	if self.sourceEffectSpec then
		local source = world.targetQuery:getAliveActor(self.sourceEffectSpec.casterUid)

		if source then
			source.effect:applyEffectSpecToSelf(self.sourceEffectSpec)
		end
	end
end

function TacAbilityHitExecutor:executeHealIfInjured(target)
	local attributes = TacGasAssetEnum.Attribute
	local hpBefore = target.attr:getValue(attributes.Hp)

	if not target.health:isAlive() or hpBefore <= 0 or hpBefore >= target.attr:getValue(attributes.MaxHp) then
		return
	end

	local executionId = self._executionId
	local query = target.world.targetQuery

	target.effect:applyEffectSpecToSelf(self.targetEffectSpec)

	if self._executionId ~= executionId then
		return
	end

	if self.extraTargetEffectSpec and query:isAlive(target) and hpBefore < target.attr:getValue(attributes.Hp) then
		target.effect:applyEffectSpecToSelf(self.extraTargetEffectSpec)
	end
end

function TacAbilityHitExecutor:_getDistanceBonus(target)
	if not self._distancePerStep then
		return 1
	end

	local x, z = self._launchX, self._launchZ
	local caster = target.world.targetQuery:getAliveActor(self.targetEffectSpec.casterUid)

	if caster then
		x, z = caster.data:getPositionXZ()
	end

	local dx, dz = target.data.x - x, target.data.z - z
	local steps = math.floor(math.sqrt(dx * dx + dz * dz) / self._distancePerStep)

	return 1 + steps * self._damageBonusPerStep
end

return TacAbilityHitExecutor
