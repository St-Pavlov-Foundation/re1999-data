-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41007.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41007", package.seeall)

local TacEffect_41007 = class("TacEffect_41007", TacEffectAsset)

function TacEffect_41007:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.modifiers = {
		TacGameplayModifierInfo.New({
			value = 1,
			attribute = TacGasAssetEnum.Attribute.ExtraDamageMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		}),
		TacGameplayModifierInfo.New({
			value = -0.5,
			attribute = TacGasAssetEnum.Attribute.HealingReceivedMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		})
	}
end

return TacEffect_41007
