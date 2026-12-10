-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_42002.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_42002", package.seeall)

local TacEffect_42002 = class("TacEffect_42002", TacEffectAsset)

function TacEffect_42002:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.duration = 3
	self.grantedTags = {
		TacGasAssetEnum.Tag.Burn
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.resetPeriodOnRefresh = false
	self.settleIntervalS = 1
	self.executions = {
		TacCalculation_Damage
	}
	self.cues = {
		TacBattleAssetEnum.CueType.HitEffect,
		TacBattleAssetEnum.CueType.TxmjBurn
	}
end

return TacEffect_42002
