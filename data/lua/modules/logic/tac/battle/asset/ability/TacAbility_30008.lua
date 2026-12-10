-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30008.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30008", package.seeall)

local TacAbility_30008 = class("TacAbility_30008", TacAbility_BasicAttack)

function TacAbility_30008:ctor(...)
	TacAbility_30008.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_ProjectileBasicAttack
	self.basicAttackProjectile = {
		projectileType = TacBattleAssetEnum.ProjectileType.JjmjAttack
	}
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30008
