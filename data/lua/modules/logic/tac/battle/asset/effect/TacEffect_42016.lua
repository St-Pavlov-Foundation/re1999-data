-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42016.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42016", package.seeall)

local TacEffect_42016 = class("TacEffect_42016", TacEffectAsset)

function TacEffect_42016:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.modifiers = {
		TacGameplayModifierInfo.New({
			value = 0.2,
			attribute = TacGasAssetEnum.Attribute.DamageReduction,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		})
	}
end

return TacEffect_42016
