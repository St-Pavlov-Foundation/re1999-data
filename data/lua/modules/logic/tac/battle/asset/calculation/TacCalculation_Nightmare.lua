-- chunkname: @modules/logic/tac/battle/asset/calculation/TacCalculation_Nightmare.lua

module("modules.logic.tac.battle.asset.calculation.TacCalculation_Nightmare", package.seeall)

local TacCalculation_Nightmare = class("TacCalculation_Nightmare", TacExecutionCalculation)

function TacCalculation_Nightmare:calculate(spec, target, output)
	local sourceValue = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.NightmareSourceValue)
	local power = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.NightmarePower)

	output:addNightmare(sourceValue * power)
end

return TacCalculation_Nightmare
