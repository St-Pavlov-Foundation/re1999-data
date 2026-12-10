-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30019.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30019", package.seeall)

local TacAbility_30019 = class("TacAbility_30019", TacAbility_Active)

function TacAbility_30019:ctor(...)
	TacAbility_30019.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30018
	self.timeline = TacTimeline_Attack
	self.statusEffectId = 42003
	self.areaCueType = TacBattleAssetEnum.CueType.TxmjSkill2
	self.hitCues = {
		TacBattleAssetEnum.CueType.TxmjIceHit
	}
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}

	local iceRadius = 8

	self.levelAsset = {
		{
			range = 35,
			damagePower = 1,
			cdS = 8,
			targetArea = TacTargetArea.New(TacCircleShape.New(iceRadius)),
			trainedIceArea = TacTargetArea.New(TacCircleShape.New(iceRadius * 1.5)),
			impactTimesS = {
				0.2,
				0.36666666666666664,
				0.5333333333333333,
				0.7
			}
		}
	}
end

return TacAbility_30019
