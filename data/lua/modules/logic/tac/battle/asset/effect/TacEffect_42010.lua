-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42010.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42010", package.seeall)

local TacEffect_42010 = class("TacEffect_42010", TacEffectAsset)

function TacEffect_42010:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.grantedTags = {
		TacGasAssetEnum.Tag.Stun
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.cues = {
		TacBattleAssetEnum.CueType.Stun
	}
end

return TacEffect_42010
