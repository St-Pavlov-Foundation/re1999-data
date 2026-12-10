-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_40004.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_40004", package.seeall)

local TacEffect_40004 = class("TacEffect_40004", TacEffectAsset)

function TacEffect_40004:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Instant
	self.shieldValue = 1
	self.executions = {
		TacCalculation_Shield
	}
end

return TacEffect_40004
