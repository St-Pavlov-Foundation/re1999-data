-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41006.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41006", package.seeall)

local TacEffect_41006 = class("TacEffect_41006", TacEffectAsset)

function TacEffect_41006:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource
	self.modifiers = {
		TacGameplayModifierInfo.New({
			value = 0.05,
			attribute = TacGasAssetEnum.Attribute.Attack,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			value = 0.05,
			attribute = TacGasAssetEnum.Attribute.Defense,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		})
	}
end

return TacEffect_41006
