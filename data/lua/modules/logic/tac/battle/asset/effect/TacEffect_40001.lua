-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_40001.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_40001", package.seeall)

local TacEffect_40001 = class("TacEffect_40001", TacEffectAsset)

function TacEffect_40001:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Instant
	self.executions = {
		TacCalculation_Damage
	}
	self.cues = {
		TacBattleAssetEnum.CueType.HitEffect
	}
end

return TacEffect_40001
