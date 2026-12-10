-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50048.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50048", package.seeall)

local TacAbility_50048 = class("TacAbility_50048", TacAbilityAsset)

function TacAbility_50048:ctor(...)
	TacAbility_50048.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50048
	self.levelAsset = {
		{
			attributeBonus = 0.06
		}
	}
	self.effectDefines = {
		growth = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.Attack,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.AttributeBonus
			}),
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.Defense,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.AttributeBonus
			}),
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.MaxHp,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.AttributeBonus
			})
		}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget)
	}
end

return TacAbility_50048
