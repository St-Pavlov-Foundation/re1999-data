-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30018.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30018", package.seeall)

local TacAbility_30018 = class("TacAbility_30018", TacAbility_Active)

function TacAbility_30018:ctor(...)
	TacAbility_30018.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30018
	self.timeline = TacTimeline_Attack
	self.statusEffectId = 42002
	self.extraEffectTag = TacGasAssetEnum.Tag.MageFireballTraining
	self.areaCueType = TacBattleAssetEnum.CueType.TxmjSkill1
	self.hitCues = {
		TacBattleAssetEnum.CueType.TxmjFireHit
	}
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.levelAsset = {
		{
			range = 35,
			statusDamagePower = 0.5,
			damagePower = 1.5,
			cdS = 7,
			extraEffectChance = 0.5,
			targetArea = TacTargetArea.New(TacCircleShape.New(6)),
			impactTimesS = {
				0.2,
				0.36666666666666664,
				0.5333333333333333,
				0.7
			}
		}
	}
end

return TacAbility_30018
