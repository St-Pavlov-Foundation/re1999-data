-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_60022.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_60022", package.seeall)

local TacAbility_60022 = class("TacAbility_60022", TacAbilityAsset)

function TacAbility_60022:ctor(...)
	TacAbility_60022.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_60022
	self.delayS = 20
	self.levelAsset = {
		{
			damageBonus = 0.12
		},
		{
			damageBonus = 0.3
		},
		{
			damageBonus = 0.5
		}
	}
	self.effectDefines = {
		damageBonus = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.ExtraDamageMultiplier,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.DamageBonus
			})
		})
	}
end

return TacAbility_60022
