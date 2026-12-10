-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30013.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30013", package.seeall)

local TacAbility_30013 = class("TacAbility_30013", TacAbilityAsset)

function TacAbility_30013:ctor(...)
	TacAbility_30013.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_30013
	self.updateIntervalS = 1
	self.levelAsset = {
		{
			trainingShieldRate = 0.1,
			trainingEnemyCount = 2,
			shieldRange = 8,
			shieldLimitRate = 0.5,
			shieldRate = 0.05
		}
	}
end

return TacAbility_30013
