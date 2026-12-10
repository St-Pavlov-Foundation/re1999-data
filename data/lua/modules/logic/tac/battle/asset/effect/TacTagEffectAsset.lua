-- chunkname: @modules/logic/tac/battle/asset/effect/TacTagEffectAsset.lua

module("modules.logic.tac.battle.asset.effect.TacTagEffectAsset", package.seeall)

local TacTagEffectAsset = class("TacTagEffectAsset", TacEffectAsset)

function TacTagEffectAsset:onInit(grantedTags, cues)
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.grantedTags = grantedTags
	self.cues = cues
end

return TacTagEffectAsset
