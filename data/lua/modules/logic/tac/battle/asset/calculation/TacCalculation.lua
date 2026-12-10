-- chunkname: @modules/logic/tac/battle/asset/calculation/TacCalculation.lua

module("modules.logic.tac.battle.asset.calculation.TacCalculation", package.seeall)

local TacCalculation = class("TacCalculation")

function TacCalculation:ctor()
	self._sourceAttributeDependencies = self:declareSourceAttributeDependencies()
end

function TacCalculation:declareSourceAttributeDependencies()
	return {}
end

function TacCalculation:getSourceAttributeDependencies()
	return self._sourceAttributeDependencies
end

return TacCalculation
