-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50038.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50038", package.seeall)

local TacAbility_50038 = class("TacAbility_50038", TacAbilityAsset)

function TacAbility_50038:ctor(...)
	TacAbility_50038.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50038
	self.levelAsset = {
		{
			stationaryDurationS = 2,
			damageReduction = 0.15,
			damageBonus = 0.35
		}
	}
	self.effectDefines = {
		stationary = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.GeneralDamageMultiplier,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.DamageBonus
			}),
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.DamageReduction,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.ReductionRate
			})
		})
	}
end

return TacAbility_50038
