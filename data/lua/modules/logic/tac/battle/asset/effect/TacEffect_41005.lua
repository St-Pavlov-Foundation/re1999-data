-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41005.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41005", package.seeall)

local TacEffect_41005 = class("TacEffect_41005", TacEffectAsset)

function TacEffect_41005:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.grantedTags = {
		TacGasAssetEnum.Tag.BasicAttackSilenceReady
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.silenceEffectId = 42011
	self.silenceDurationS = 6
end

return TacEffect_41005
