-- chunkname: @modules/logic/tac/battle/asset/calculation/TacCalculation_Shield.lua

module("modules.logic.tac.battle.asset.calculation.TacCalculation_Shield", package.seeall)

local TacCalculation_Shield = class("TacCalculation_Shield", TacExecutionCalculation)

function TacCalculation_Shield:calculate(spec, target, output)
	local value = spec:getSetByCallerMagnitudeOrDefault(TacGasAssetEnum.SetByCallerTag.ShieldValue, spec.effectAsset.shieldValue)

	output:addAttributeModifier(TacGasAssetEnum.Attribute.Shield, TacGasAssetEnum.AttributeModifierType.Fixed, value)
end

return TacCalculation_Shield
