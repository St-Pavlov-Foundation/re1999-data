-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_40003.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_40003", package.seeall)

local TacEffect_40003 = class("TacEffect_40003", TacEffectAsset)

function TacEffect_40003:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Instant
	self.executions = {
		TacCalculation_Heal
	}
end

return TacEffect_40003
