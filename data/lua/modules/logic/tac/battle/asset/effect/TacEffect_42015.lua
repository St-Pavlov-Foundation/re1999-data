-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42015.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42015", package.seeall)

local TacEffect_42015 = class("TacEffect_42015", TacEffectAsset)

function TacEffect_42015:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.duration = 5
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.settleIntervalS = 1
	self.periodPhaseSpreadS = 0.2
	self.executions = {
		TacCalculation_HealMaxHp
	}
	self.modifiers = {
		TacGameplayModifierInfo.New({
			value = 0.25,
			attribute = TacGasAssetEnum.Attribute.AttackSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		}),
		TacGameplayModifierInfo.New({
			value = 0.25,
			attribute = TacGasAssetEnum.Attribute.MoveSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		})
	}
end

return TacEffect_42015
