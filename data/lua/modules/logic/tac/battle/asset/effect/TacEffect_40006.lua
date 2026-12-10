-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_40006.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_40006", package.seeall)

local TacEffect_40006 = class("TacEffect_40006", TacEffectAsset)

function TacEffect_40006:onInit()
	self.removeEffectQuery = {
		grantedTag = TacGasAssetEnum.Tag.Negative,
		excludedGrantedTag = TacGasAssetEnum.Tag.Knockback
	}
end

return TacEffect_40006
