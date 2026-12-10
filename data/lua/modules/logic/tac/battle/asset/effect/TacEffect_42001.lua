-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42001.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42001", package.seeall)

local TacEffect_42001 = class("TacEffect_42001", TacEffectAsset)

function TacEffect_42001:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.grantedTags = {
		TacGasAssetEnum.Tag.AttackReduction
	}
	self.cues = {
		TacBattleAssetEnum.CueType.StatusDebuff
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.modifiers = {
		TacGameplayModifierInfo.New({
			coefficient = -1,
			attribute = TacGasAssetEnum.Attribute.Attack,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.ReductionRate
		})
	}
end

return TacEffect_42001
