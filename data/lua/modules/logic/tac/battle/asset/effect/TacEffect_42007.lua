-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42007.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42007", package.seeall)

local TacEffect_42007 = class("TacEffect_42007", TacEffectAsset)

function TacEffect_42007:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.grantedTags = {
		TacGasAssetEnum.Tag.Nightmare
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.modifiers = {
		TacGameplayModifierInfo.New({
			coefficient = -1,
			attribute = TacGasAssetEnum.Attribute.Attack,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.AttackReductionRate
		}),
		TacGameplayModifierInfo.New({
			coefficient = -1,
			attribute = TacGasAssetEnum.Attribute.HealingReceivedMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.HealingReductionRate
		})
	}
	self.cues = {
		TacBattleAssetEnum.CueType.JhmjNightmareHit,
		TacBattleAssetEnum.CueType.StatusDebuff
	}
end

return TacEffect_42007
