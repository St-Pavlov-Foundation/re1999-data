-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_60025.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_60025", package.seeall)

local TacAbility_60025 = class("TacAbility_60025", TacAbilityAsset)

function TacAbility_60025:ctor(...)
	TacAbility_60025.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_60025
	self.levelAsset = {
		{
			attributeBonus = 0.45
		},
		{
			attributeBonus = 0.65
		},
		{
			attributeBonus = 1
		}
	}
	self.effectDefines = {
		attributeBonus = TacAttributeEffectAsset.New({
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
		})
	}
end

return TacAbility_60025
