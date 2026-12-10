-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30005.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30005", package.seeall)

local TacAbility_30005 = class("TacAbility_30005", TacAbility_BasicAttack)

function TacAbility_30005:ctor(...)
	TacAbility_30005.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_MeleeBasicAttack
	self.levelAsset = {
		{
			damagePower = 2.1
		}
	}
end

return TacAbility_30005
