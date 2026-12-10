-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42000.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42000", package.seeall)

local TacEffect_42000 = class("TacEffect_42000", TacEffectAsset)

function TacEffect_42000:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.duration = 3
	self.grantedTags = {
		TacGasAssetEnum.Tag.Inspired
	}
	self.cues = {
		TacBattleAssetEnum.CueType.Inspired
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.modifiers = {
		TacGameplayModifierInfo.New({
			value = 0.3,
			attribute = TacGasAssetEnum.Attribute.Attack,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			value = 0.3,
			attribute = TacGasAssetEnum.Attribute.AttackSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		}),
		TacGameplayModifierInfo.New({
			value = 0.3,
			attribute = TacGasAssetEnum.Attribute.MoveSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.Attack,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.AttackBonus
		}),
		TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.Defense,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.DefenseBonus
		}),
		TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.MaxHp,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.MaxHpBonus
		})
	}
end

return TacEffect_42000
