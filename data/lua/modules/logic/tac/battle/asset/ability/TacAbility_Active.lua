-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_Active.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_Active", package.seeall)

local TacAbility_Active = class("TacAbility_Active", TacAbilityAsset)

function TacAbility_Active:ctor(...)
	TacAbility_Active.super.ctor(self, ...)

	self.isProactive = true
	self.isMoveStop = true
	self.assetTags = {
		TacGasAssetEnum.Tag.InterruptibleByStun
	}
	self.activationBlockedTags = {
		TacGasAssetEnum.Tag.Silence,
		TacGasAssetEnum.Tag.Stun
	}
	self.priority = 1
end

return TacAbility_Active
