-- chunkname: @modules/logic/tac/battle/asset/calculation/TacCalculation_Heal.lua

module("modules.logic.tac.battle.asset.calculation.TacCalculation_Heal", package.seeall)

local TacCalculation_Heal = class("TacCalculation_Heal", TacExecutionCalculation)

function TacCalculation_Heal:calculate(spec, target, output)
	local sourceValue = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealSourceValue)
	local power = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower)
	local healMultiplier = spec:getSetByCallerMagnitudeOrDefault(TacGasAssetEnum.SetByCallerTag.HealMultiplier, 1)
	local heal = sourceValue * power * healMultiplier
	local lowHpThreshold = spec:getSetByCallerMagnitudeOrDefault(TacGasAssetEnum.SetByCallerTag.HealLowHpThreshold)

	if lowHpThreshold and target.attr:getValue(TacGasAssetEnum.Attribute.Hp) < target.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) * lowHpThreshold then
		heal = heal * (1 + spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealLowHpBonus))
	end

	output:addHeal(heal)
end

return TacCalculation_Heal
