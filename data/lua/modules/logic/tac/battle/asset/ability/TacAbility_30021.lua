-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30021.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30021", package.seeall)

local TacAbility_30021 = class("TacAbility_30021", TacAbility_Active)

function TacAbility_30021:ctor(...)
	TacAbility_30021.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30021
	self.timeline = TacTimeline_Skill1
	self.areaCueTypes = {
		TacBattleAssetEnum.CueType.JhmjSkill1
	}
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.areaIntervalS = 1
	self.levelAsset = {
		{
			range = 35,
			areaRadius = 5,
			hpLossRate = 0.25,
			cdS = 5,
			areaDurationS = 5,
			maxHpLossRate = 0.2
		}
	}
end

return TacAbility_30021
