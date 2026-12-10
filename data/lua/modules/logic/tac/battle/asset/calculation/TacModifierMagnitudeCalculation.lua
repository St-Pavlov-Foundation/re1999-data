-- chunkname: @modules/logic/tac/battle/asset/calculation/TacModifierMagnitudeCalculation.lua

module("modules.logic.tac.battle.asset.calculation.TacModifierMagnitudeCalculation", package.seeall)

local TacModifierMagnitudeCalculation = class("TacModifierMagnitudeCalculation", TacCalculation)

function TacModifierMagnitudeCalculation:calculateMagnitude(spec, target)
	error("TacModifierMagnitudeCalculation:calculateMagnitude must be overridden")
end

return TacModifierMagnitudeCalculation
