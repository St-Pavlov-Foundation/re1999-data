-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42003.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42003", package.seeall)

local TacEffect_42003 = class("TacEffect_42003", TacEffectAsset)

function TacEffect_42003:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.duration = 3
	self.grantedTags = {
		TacGasAssetEnum.Tag.Cold
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.cues = {
		TacBattleAssetEnum.CueType.TxmjCold
	}
	self.modifiers = {
		TacGameplayModifierInfo.New({
			value = -0.5,
			attribute = TacGasAssetEnum.Attribute.AttackSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		}),
		TacGameplayModifierInfo.New({
			value = -0.5,
			attribute = TacGasAssetEnum.Attribute.MoveSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		})
	}
end

return TacEffect_42003
