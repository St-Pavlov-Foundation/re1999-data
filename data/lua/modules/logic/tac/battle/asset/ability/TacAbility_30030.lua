-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30030.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30030", package.seeall)

local TacAbility_30030 = class("TacAbility_30030", TacAbility_Active)

function TacAbility_30030:ctor(...)
	TacAbility_30030.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30030
	self.timeline = TacTimeline_30030
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}

	local radius = 10

	self.levelAsset = {
		{
			cdS = 8,
			range = 40,
			damagePower = 0.9,
			targetArea = TacTargetArea.New(TacCircleShape.New(radius))
		}
	}
end

return TacAbility_30030
