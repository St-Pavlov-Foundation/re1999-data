-- chunkname: @modules/logic/tac/battle/asset/calculation/TacExecutionCalculation.lua

module("modules.logic.tac.battle.asset.calculation.TacExecutionCalculation", package.seeall)

local TacExecutionCalculation = class("TacExecutionCalculation", TacCalculation)

function TacExecutionCalculation:calculate(spec, target, output)
	error("TacExecutionCalculation:calculate must be overridden")
end

return TacExecutionCalculation
