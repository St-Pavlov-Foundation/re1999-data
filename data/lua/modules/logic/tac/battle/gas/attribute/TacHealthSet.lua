-- chunkname: @modules/logic/tac/battle/gas/attribute/TacHealthSet.lua

module("modules.logic.tac.battle.gas.attribute.TacHealthSet", package.seeall)

local TacHealthSet = class("TacHealthSet", QComponent)

function TacHealthSet:applyDamage(operation, casterUid, casterCampId, casterChessType, tags, effectAsset)
	local target = self.parent
	local hp = TacGasAssetEnum.Attribute.Hp

	if not target.health:isAlive() or target.tag:hasTag(TacGasAssetEnum.Tag.Invincible) or target.attr:getValue(hp) <= 0 or operation.rawDamage <= 0 then
		return false
	end

	local operationType = operation.operationType
	local blockedDamage = operation.blockedDamage
	local damage = operation.value
	local isDamage = operationType == TacGasAssetEnum.GameplayEffectOperationType.Damage
	local barrierAbsorbedDamage, shieldAbsorbedDamage = 0, 0

	if isDamage and damage > 0 then
		damage, barrierAbsorbedDamage, shieldAbsorbedDamage = self:_absorbDamage(damage)
	end

	local maxHpBeforeDamage = target.attr:getValue(TacGasAssetEnum.Attribute.MaxHp)
	local isPeriodicDamage = effectAsset ~= nil and (effectAsset.settleIntervalS or 0) > 0
	local oldHp, newHp = target.attr:applyBaseModifier(hp, TacGasAssetEnum.AttributeModifierType.Fixed, -damage)

	damage = oldHp - newHp

	local isKill = oldHp > 0 and newHp <= 0
	local isSameCamp = casterCampId == target.data.campId
	local isCounterDamage = tags[TacGasAssetEnum.Tag.CounterDamage] == true

	self.world:dispatchEvent(TacBattleEvent.OnRecordDamage_TacBattle, damage, barrierAbsorbedDamage, shieldAbsorbedDamage, isKill, casterCampId, casterChessType, target.data.campId, target.data.chessType, casterUid, target.data.uid)

	if isKill then
		local isPursuitLandingDamage = tags[TacGasAssetEnum.Tag.AssassinPursuitLandingDamage] == true

		target:dispatchEvent(TacBattleEvent.OnOutOfHealth_TacBattle, casterUid, isPursuitLandingDamage)
	end

	target:dispatchEvent(TacBattleEvent.OnDamageApplied_TacBattle, damage, casterUid, isCounterDamage, operationType, casterCampId, isSameCamp, maxHpBeforeDamage, isPeriodicDamage, isKill)

	if isDamage then
		local source = self.world.actorMgr:getActor(casterUid)

		if damage > 0 and source then
			source:dispatchEvent(TacBattleEvent.OnDamageDealt_TacBattle, damage)
		end

		if blockedDamage > 0 then
			local isBlocked = target.health:isAlive()

			target:dispatchEvent(TacBattleEvent.OnDamageBlocked_TacBattle, blockedDamage)

			return isBlocked
		end
	end

	return false
end

function TacHealthSet:_absorbDamage(damage)
	local target = self.parent
	local remaining = target.damageAbsorption:absorbDamage(damage)
	local barrierAbsorbedDamage = damage - remaining
	local shieldAbsorbedDamage = self:_absorbShield(remaining)

	damage = remaining - shieldAbsorbedDamage

	if damage > 0 then
		target:dispatchEvent(TacBattleEvent.OnDamageIncoming_TacBattle, damage)

		if target.tag:hasTag(TacGasAssetEnum.Tag.DeathProtection) then
			damage = math.min(damage, math.max(target.attr:getValue(TacGasAssetEnum.Attribute.Hp) - 1, 0))
		end
	end

	return damage, barrierAbsorbedDamage, shieldAbsorbedDamage
end

function TacHealthSet:_absorbShield(damage)
	local shield = self.parent.attr:getValue(TacGasAssetEnum.Attribute.Shield)
	local absorbedDamage = math.min(damage, shield)

	if absorbedDamage > 0 then
		self.parent.attr:applyBaseModifier(TacGasAssetEnum.Attribute.Shield, TacGasAssetEnum.AttributeModifierType.Fixed, -absorbedDamage)
	end

	return absorbedDamage
end

function TacHealthSet:applyHeal(heal, casterUid, casterCampId, casterChessType)
	local target = self.parent
	local hp = TacGasAssetEnum.Attribute.Hp
	local currentHp = target.attr:getValue(hp)

	if not target.health:isAlive() or currentHp <= 0 or currentHp >= target.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) then
		return
	end

	heal = heal * target.attr:getValue(TacGasAssetEnum.Attribute.HealingReceivedMultiplier)

	if heal <= 0 then
		return
	end

	local oldHp, newHp = target.attr:applyBaseModifier(hp, TacGasAssetEnum.AttributeModifierType.Fixed, heal)
	local actualHeal = newHp - oldHp

	if actualHeal > 0 then
		self.world:dispatchEvent(TacBattleEvent.OnHealingApplied_TacBattle, casterCampId, casterChessType, actualHeal, casterUid)
	end
end

return TacHealthSet
