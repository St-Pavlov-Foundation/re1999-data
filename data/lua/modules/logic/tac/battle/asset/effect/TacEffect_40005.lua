-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_40005.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_40005", package.seeall)

local TacEffect_40005 = class("TacEffect_40005", TacEffectAsset)

function TacEffect_40005:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Instant
	self.executions = {
		TacCalculation_Nightmare
	}
	self.cues = {
		TacBattleAssetEnum.CueType.JhmjSkill2Hit
	}
end

return TacEffect_40005
