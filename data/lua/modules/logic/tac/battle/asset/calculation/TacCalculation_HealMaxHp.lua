-- chunkname: @modules/logic/tac/battle/asset/calculation/TacCalculation_HealMaxHp.lua

module("modules.logic.tac.battle.asset.calculation.TacCalculation_HealMaxHp", package.seeall)

local TacCalculation_HealMaxHp = class("TacCalculation_HealMaxHp", TacExecutionCalculation)

function TacCalculation_HealMaxHp:calculate(spec, target, output)
	local rate = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.HealPower)

	output:addHeal(target.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) * rate)
end

return TacCalculation_HealMaxHp
