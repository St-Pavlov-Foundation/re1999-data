-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30010.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30010", package.seeall)

local TacAbility_30010 = class("TacAbility_30010", TacAbility_Active)

function TacAbility_30010:ctor(...)
	TacAbility_30010.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30010
	self.timeline = TacTimeline_30010
	self.reservationKey = "PriestInspired"
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Ally,
		order = TacGasAssetEnum.TargetOrder.HighestAttack,
		excludedTag = TacGasAssetEnum.Tag.Inspired,
		excludedReservation = self.reservationKey
	}
	self.areaSelection = {
		unsorted = true,
		relation = TacGasAssetEnum.TargetRelation.Ally,
		excludedTag = TacGasAssetEnum.Tag.Inspired
	}
	self.levelAsset = {
		{
			cdS = 5,
			range = 30,
			attributeShareRate = 0.1,
			targetArea = TacTargetArea.New(TacCircleShape.New(6))
		}
	}
end

return TacAbility_30010
