-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30026.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30026", package.seeall)

local TacAbility_30026 = class("TacAbility_30026", TacAbility_Active)

function TacAbility_30026:ctor(...)
	TacAbility_30026.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30026
	self.timeline = TacTimeline_Skill1
	self.areaCueTypes = {
		TacBattleAssetEnum.CueType.ZcahzSkill1,
		TacBattleAssetEnum.CueType.ZcahzSkill1Ground
	}
	self.levelAsset = {
		{
			cdS = 4,
			areaRadius = 12,
			barrierCapacity = 500,
			areaDurationS = 3
		}
	}
end

return TacAbility_30026
