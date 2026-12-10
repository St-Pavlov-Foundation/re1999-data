-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30011.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30011", package.seeall)

local TacAbility_30011 = class("TacAbility_30011", TacAbility_BasicAttack)

function TacAbility_30011:ctor(...)
	TacAbility_30011.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_MeleeBasicAttack
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30011
