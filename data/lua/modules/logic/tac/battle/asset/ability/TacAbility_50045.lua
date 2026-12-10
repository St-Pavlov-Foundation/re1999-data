-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50045.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50045", package.seeall)

local TacAbility_50045 = class("TacAbility_50045", TacAbilityAsset)

function TacAbility_50045:ctor(...)
	TacAbility_50045.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50045
	self.levelAsset = {
		{
			healRate = 0.4,
			inheritRate = 0.3
		}
	}
	self.effectDefines = {
		inheritance = TacAttributeEffectAsset.New({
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
		})
	}
end

return TacAbility_50045
