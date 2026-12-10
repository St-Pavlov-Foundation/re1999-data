-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42006.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42006", package.seeall)

local TacEffect_42006 = class("TacEffect_42006", TacEffectAsset)

function TacEffect_42006:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.grantedTags = {
		TacGasAssetEnum.Tag.HealingReduction
	}
	self.cues = {
		TacBattleAssetEnum.CueType.StatusDebuff
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.modifiers = {
		TacGameplayModifierInfo.New({
			coefficient = -1,
			attribute = TacGasAssetEnum.Attribute.HealingReceivedMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.ReductionRate
		})
	}
end

return TacEffect_42006
