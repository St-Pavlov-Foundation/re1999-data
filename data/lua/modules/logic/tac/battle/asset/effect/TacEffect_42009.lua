-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42009.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42009", package.seeall)

local TacEffect_42009 = class("TacEffect_42009", TacEffectAsset)

function TacEffect_42009:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.grantedTags = {
		TacGasAssetEnum.Tag.DefenseReduction
	}
	self.cues = {
		TacBattleAssetEnum.CueType.StatusDebuff
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 4
	self.modifiers = {
		TacGameplayModifierInfo.New({
			coefficient = -1,
			attribute = TacGasAssetEnum.Attribute.Defense,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.ReductionRate
		})
	}
end

return TacEffect_42009
