-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41008.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41008", package.seeall)

local TacEffect_41008 = class("TacEffect_41008", TacEffectAsset)

function TacEffect_41008:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.grantedTags = {
		TacGasAssetEnum.Tag.Invincible
	}
end

return TacEffect_41008
