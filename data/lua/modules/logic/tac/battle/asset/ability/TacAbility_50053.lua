-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50053.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50053", package.seeall)

local TacAbility_50053 = class("TacAbility_50053", TacAbilityAsset)

function TacAbility_50053:ctor(...)
	TacAbility_50053.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50053
	self.levelAsset = {
		{
			intervalS = 1,
			attackSpeedBonus = 0.15
		}
	}
	self.effectDefines = {
		growth = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.AttackSpeed,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.AttributeBonus
			})
		}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget)
	}
end

return TacAbility_50053
