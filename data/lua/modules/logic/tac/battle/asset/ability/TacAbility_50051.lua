-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50051.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50051", package.seeall)

local TacAbility_50051 = class("TacAbility_50051", TacAbilityAsset)

function TacAbility_50051:ctor(...)
	TacAbility_50051.super.ctor(self, ...)

	self.assetTags = {
		TacGasAssetEnum.Tag.EngineerCoinGrowthAbility
	}
	self.levelAsset = {
		{
			attributeBonus = 0.25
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
			})
		}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget)
	}
end

return TacAbility_50051
