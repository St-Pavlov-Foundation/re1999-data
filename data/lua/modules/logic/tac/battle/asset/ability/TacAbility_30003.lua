-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30003.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30003", package.seeall)

local TacAbility_30003 = class("TacAbility_30003", TacAbility_BasicAttack)

function TacAbility_30003:ctor(...)
	TacAbility_30003.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_MeleeBasicAttack
	self.levelAsset = {
		{
			damagePower = 1.5
		}
	}
end

return TacAbility_30003
