-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50050.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50050", package.seeall)

local TacAbility_50050 = class("TacAbility_50050", TacAbilityAsset)

function TacAbility_50050:ctor(...)
	TacAbility_50050.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50050
	self.levelAsset = {
		{
			damageReduction = 0.25
		}
	}
	self.effectDefines = {
		reduction = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.DamageReduction,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.ReductionRate
			})
		})
	}
end

return TacAbility_50050
