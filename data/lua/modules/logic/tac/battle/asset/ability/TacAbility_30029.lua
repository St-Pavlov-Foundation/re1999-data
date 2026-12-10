-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30029.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30029", package.seeall)

local TacAbility_30029 = class("TacAbility_30029", TacAbility_Active)

function TacAbility_30029:ctor(...)
	TacAbility_30029.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30029
	self.timeline = TacTimeline_Attack
	self.areaCueType = TacBattleAssetEnum.CueType.TpdsSkill1
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.levelAsset = {
		{
			cdS = 6,
			range = 40,
			targetArea = TacTargetArea.New(TacCircleShape.New(12))
		}
	}
end

return TacAbility_30029
