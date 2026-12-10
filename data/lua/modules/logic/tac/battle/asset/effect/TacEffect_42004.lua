-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42004.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42004", package.seeall)

local TacEffect_42004 = class("TacEffect_42004", TacEffectAsset)

function TacEffect_42004:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.duration = 5
	self.grantedTags = {
		TacGasAssetEnum.Tag.Root,
		TacGasAssetEnum.Tag.MovementBlocked
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.cues = {
		TacBattleAssetEnum.CueType.TpdsRoot
	}
end

return TacEffect_42004
