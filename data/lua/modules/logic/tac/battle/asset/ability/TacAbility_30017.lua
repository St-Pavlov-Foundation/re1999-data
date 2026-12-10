-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30017.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30017", package.seeall)

local TacAbility_30017 = class("TacAbility_30017", TacAbility_BasicAttack)

function TacAbility_30017:ctor(...)
	TacAbility_30017.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_ProjectileBasicAttack
	self.basicAttackProjectile = {
		projectileType = TacBattleAssetEnum.ProjectileType.TxmjAttack
	}
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30017
