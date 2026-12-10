-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30028.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30028", package.seeall)

local TacAbility_30028 = class("TacAbility_30028", TacAbility_BasicAttack)

function TacAbility_30028:ctor(...)
	TacAbility_30028.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_ProjectileBasicAttack
	self.basicAttackProjectile = {
		projectileType = TacBattleAssetEnum.ProjectileType.TpdsAttack
	}
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30028
