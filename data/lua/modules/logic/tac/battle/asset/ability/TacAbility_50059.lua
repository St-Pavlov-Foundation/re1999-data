-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50059.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50059", package.seeall)

local TacAbility_50059 = class("TacAbility_50059", TacAbilityAsset)

function TacAbility_50059:ctor(...)
	TacAbility_50059.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50059
	self.levelAsset = {
		{
			hpLossRate = 0.25,
			transferRange = 5
		}
	}
	self.transferTargetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Ally,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.effectDefines = {
		hpLoss = TacEffectAsset.New()
	}
	self.effectDefines.hpLoss.executions = {
		TacCalculation_Nightmare
	}
end

return TacAbility_50059
