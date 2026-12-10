-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42011.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42011", package.seeall)

local TacEffect_42011 = class("TacEffect_42011", TacEffectAsset)

function TacEffect_42011:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.grantedTags = {
		TacGasAssetEnum.Tag.Silence
	}
	self.cues = {
		TacBattleAssetEnum.CueType.TpdsRoot
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
end

return TacEffect_42011
