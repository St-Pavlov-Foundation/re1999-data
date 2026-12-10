-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41001.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41001", package.seeall)

local TacEffect_41001 = class("TacEffect_41001", TacEffectAsset)

function TacEffect_41001:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.grantedTags = {
		TacGasAssetEnum.Tag.DeathProtectionReady
	}
end

return TacEffect_41001
