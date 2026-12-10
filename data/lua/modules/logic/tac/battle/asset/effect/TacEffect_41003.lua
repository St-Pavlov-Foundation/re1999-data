-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41003.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41003", package.seeall)

local TacEffect_41003 = class("TacEffect_41003", TacEffectAsset)

function TacEffect_41003:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.modifiers = {
		TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.BlockValue,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
			passTag = TacGasAssetEnum.SetByCallerTag.BlockValue
		})
	}
end

return TacEffect_41003
