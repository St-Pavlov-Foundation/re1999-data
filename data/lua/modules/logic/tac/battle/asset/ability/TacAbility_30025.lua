-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30025.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30025", package.seeall)

local TacAbility_30025 = class("TacAbility_30025", TacAbility_BasicAttack)

function TacAbility_30025:ctor(...)
	TacAbility_30025.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_MeleeBasicAttack
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30025
