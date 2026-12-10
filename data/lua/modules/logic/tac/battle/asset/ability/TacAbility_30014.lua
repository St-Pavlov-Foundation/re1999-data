-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30014.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30014", package.seeall)

local TacAbility_30014 = class("TacAbility_30014", TacAbility_BasicAttack)

function TacAbility_30014:ctor(...)
	TacAbility_30014.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30014
	self.timeline = TacTimeline_30014
	self.basicAttackProjectile = {
		splitCount = 2,
		projectileType = TacBattleAssetEnum.ProjectileType.FbmjAttack
	}
	self.levelAsset = {
		{
			damagePower = 1
		}
	}
end

return TacAbility_30014
