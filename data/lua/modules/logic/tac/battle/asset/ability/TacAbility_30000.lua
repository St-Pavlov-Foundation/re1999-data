-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30000.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30000", package.seeall)

local TacAbility_30000 = class("TacAbility_30000", TacAbility_BasicAttack)

function TacAbility_30000:ctor(...)
	TacAbility_30000.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_MeleeBasicAttack
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30000
