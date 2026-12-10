-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41004.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41004", package.seeall)

local TacEffect_41004 = class("TacEffect_41004", TacEffectAsset)

function TacEffect_41004:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 2
	self.overflowEffects = {
		{
			durationS = 3,
			effectId = 42010
		}
	}
	self.denyOverflowApplication = true
	self.clearStackOnOverflow = true
end

return TacEffect_41004
