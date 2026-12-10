-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30027.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30027", package.seeall)

local TacAbility_30027 = class("TacAbility_30027", TacAbility_Active)

function TacAbility_30027:ctor(...)
	TacAbility_30027.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30027
	self.timeline = TacTimeline_30027
	self.areaCueType = TacBattleAssetEnum.CueType.ZcahzSkill2
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}

	local radius = 10

	self.levelAsset = {
		{
			cdS = 5,
			range = 15,
			damagePower = 3,
			targetArea = TacTargetArea.New(TacCircleShape.New(radius), {
				offsetX = radius
			})
		}
	}
end

return TacAbility_30027
