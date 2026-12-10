-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_40001.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_40001", package.seeall)

local TacAbility_40001 = class("TacAbility_40001", TacAbilityAsset)

function TacAbility_40001:ctor(...)
	TacAbility_40001.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_40001
	self.intervalS = 10
	self.levelAsset = {
		{
			healRate = 0.03
		}
	}
end

return TacAbility_40001
