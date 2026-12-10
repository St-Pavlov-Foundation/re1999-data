-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41000.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41000", package.seeall)

local TacEffect_41000 = class("TacEffect_41000", TacEffectAsset)

function TacEffect_41000:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.grantedTags = {
		TacGasAssetEnum.Tag.LifeSteal
	}
end

return TacEffect_41000
