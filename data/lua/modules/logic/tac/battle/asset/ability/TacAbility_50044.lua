-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50044.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50044", package.seeall)

local TacAbility_50044 = class("TacAbility_50044", TacAbilityAsset)

function TacAbility_50044:ctor(...)
	TacAbility_50044.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50044
	self.killTargetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
end

return TacAbility_50044
