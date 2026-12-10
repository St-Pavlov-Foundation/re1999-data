-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50039.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50039", package.seeall)

local TacAbility_50039 = class("TacAbility_50039", TacAbilityAsset)

function TacAbility_50039:ctor(...)
	TacAbility_50039.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50039
	self.levelAsset = {
		{
			damagePower = 0.6,
			triggerRate = 0.5
		}
	}
end

return TacAbility_50039
