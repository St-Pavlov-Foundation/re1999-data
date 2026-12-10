-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42008.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42008", package.seeall)

local TacEffect_42008 = class("TacEffect_42008", TacEffectAsset)

function TacEffect_42008:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.duration = 4
	self.grantedTags = {
		TacGasAssetEnum.Tag.Intimidation
	}
	self.cues = {
		TacBattleAssetEnum.CueType.StatusDebuff
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource
	self.resetDurationOnRefresh = false
	self.modifiers = {
		TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.MaxHp,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.Calculation,
			calculation = TacCalculation_IntimidationMaxHp
		})
	}
end

return TacEffect_42008
