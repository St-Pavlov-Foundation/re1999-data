-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50071.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50071", package.seeall)

local TacAbility_50071 = class("TacAbility_50071", TacAbilityAsset)

function TacAbility_50071:ctor(...)
	TacAbility_50071.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50071
	self.levelAsset = {
		{
			cooldownReductionS = 1
		}
	}
end

return TacAbility_50071
