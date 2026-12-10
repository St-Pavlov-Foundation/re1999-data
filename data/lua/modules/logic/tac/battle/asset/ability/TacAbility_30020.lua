-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30020.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30020", package.seeall)

local TacAbility_30020 = class("TacAbility_30020", TacAbility_BasicAttack)

function TacAbility_30020:ctor(...)
	TacAbility_30020.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_ProjectileBasicAttack
	self.basicAttackProjectile = {
		projectileType = TacBattleAssetEnum.ProjectileType.JhmjAttack
	}
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30020
