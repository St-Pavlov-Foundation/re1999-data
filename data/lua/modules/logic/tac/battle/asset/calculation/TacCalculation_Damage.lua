-- chunkname: @modules/logic/tac/battle/asset/calculation/TacCalculation_Damage.lua

module("modules.logic.tac.battle.asset.calculation.TacCalculation_Damage", package.seeall)

local TacCalculation_Damage = class("TacCalculation_Damage", TacExecutionCalculation)

function TacCalculation_Damage:declareSourceAttributeDependencies()
	return {
		TacGasAssetEnum.Attribute.GeneralDamageMultiplier,
		TacGasAssetEnum.Attribute.ExtraDamageMultiplier
	}
end

function TacCalculation_Damage:calculate(spec, target, output)
	local sourceValue = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageSourceValue)
	local power = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamagePower)
	local damageMultiplier = spec:getSetByCallerMagnitudeOrDefault(TacGasAssetEnum.SetByCallerTag.DamageMultiplier, 1)
	local flatBonus = spec:getSetByCallerMagnitudeOrDefault(TacGasAssetEnum.SetByCallerTag.DamageFlatBonus, 0)
	local maxHpRate = spec:getSetByCallerMagnitudeOrDefault(TacGasAssetEnum.SetByCallerTag.DamageTargetMaxHpRate, 0)
	local maxHpDamage = maxHpRate > 0 and target.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) * maxHpRate or 0
	local defense = target.attr:getValue(TacGasAssetEnum.Attribute.Defense)
	local defenseReductionRate = defense / (defense + 30)
	local damageReduction = target.attr:getValue(TacGasAssetEnum.Attribute.DamageReduction)
	local generalDamageMultiplier = spec:getSourceAttributeValue(TacGasAssetEnum.Attribute.GeneralDamageMultiplier)
	local damageBonusPerState = spec:getSetByCallerMagnitudeOrDefault(TacGasAssetEnum.SetByCallerTag.DamageBonusPerNegativeState, 0)

	if damageBonusPerState > 0 and spec.casterCampId ~= target.data.campId then
		local negativeCount = target.tag:getDistinctTagCount(TacGasAssetEnum.Tag.Negative)

		if negativeCount > 0 then
			generalDamageMultiplier = generalDamageMultiplier + damageBonusPerState * negativeCount

			local minValue, maxValue = target.attr:getLimits(TacGasAssetEnum.Attribute.GeneralDamageMultiplier)

			generalDamageMultiplier = math.min(math.max(generalDamageMultiplier, minValue), maxValue)
		end
	end

	local extraDamageMultiplier = spec:getSourceAttributeValue(TacGasAssetEnum.Attribute.ExtraDamageMultiplier)
	local blockValue = target.attr:getValue(TacGasAssetEnum.Attribute.BlockValue)
	local rawDamage = math.max((sourceValue * power * damageMultiplier + flatBonus + maxHpDamage) * generalDamageMultiplier * extraDamageMultiplier, 0)
	local damage = math.max(rawDamage * (1 - defenseReductionRate) * (1 - damageReduction), 0)
	local blockedDamage = math.min(damage, blockValue)

	output:addDamage(damage - blockedDamage, blockedDamage, rawDamage)
end

return TacCalculation_Damage
