-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30009.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30009", package.seeall)

local TacAbility_30009 = class("TacAbility_30009", TacAbility_Active)

function TacAbility_30009:ctor(...)
	TacAbility_30009.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30009
	self.timeline = TacTimeline_Attack
	self.reservationKey = "PriestHealing"
	self.targetSelection = {
		requireMissingHp = true,
		relation = TacGasAssetEnum.TargetRelation.Ally,
		order = TacGasAssetEnum.TargetOrder.LowestHpRatio,
		excludedReservation = self.reservationKey
	}
	self.healCues = {
		TacBattleAssetEnum.CueType.JjmjHeal
	}
	self.healProjectile = {
		projectileType = TacBattleAssetEnum.ProjectileType.JjmjHeal
	}
	self.levelAsset = {
		{
			cdS = 3,
			range = 20,
			twinHealMultiplier = 0.75,
			lowHpHealBonus = 0.35,
			healPower = 0.15,
			lowHpThreshold = 0.5,
			protectionDurationS = 5
		}
	}
end

return TacAbility_30009
