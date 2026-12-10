-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50056.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50056", package.seeall)

local TacAbility_50056 = class("TacAbility_50056", TacAbilityAsset)

function TacAbility_50056:ctor(...)
	TacAbility_50056.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50056
	self.levelAsset = {
		{
			cooldownReductionS = 1
		}
	}
end

return TacAbility_50056
