-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_35001.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_35001", package.seeall)

local TacAbility_35001 = class("TacAbility_35001", TacAbilityAsset)

function TacAbility_35001:ctor(...)
	TacAbility_35001.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_35001
end

return TacAbility_35001
