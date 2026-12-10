-- chunkname: @modules/logic/tac/battle/asset/calculation/TacCalculation_IntimidationMaxHp.lua

module("modules.logic.tac.battle.asset.calculation.TacCalculation_IntimidationMaxHp", package.seeall)

local TacCalculation_IntimidationMaxHp = class("TacCalculation_IntimidationMaxHp", TacModifierMagnitudeCalculation)

function TacCalculation_IntimidationMaxHp:declareSourceAttributeDependencies()
	return {
		TacGasAssetEnum.Attribute.Attack
	}
end

function TacCalculation_IntimidationMaxHp:calculateMagnitude(spec, target)
	local attack = spec:getSourceAttributeValue(TacGasAssetEnum.Attribute.Attack)
	local rate = spec:getSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.IntimidationMaxHpRate)

	return -attack * rate
end

return TacCalculation_IntimidationMaxHp
