-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30001.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30001", package.seeall)

local TacAbility_30001 = class("TacAbility_30001", TacAbilityAsset)

function TacAbility_30001:ctor(...)
	TacAbility_30001.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_30001
	self.updateIntervalS = 1
	self.levelAsset = {
		{
			range = 8
		}
	}
	self.effectDefines = {
		formationBlock = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				value = 1,
				attribute = TacGasAssetEnum.Attribute.BlockValue,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
			})
		}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource)
	}
end

return TacAbility_30001
