-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30024.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30024", package.seeall)

local TacAbility_30024 = class("TacAbility_30024", TacAbility_Active)

function TacAbility_30024:ctor(...)
	TacAbility_30024.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30024
	self.timeline = TacTimeline_30024
	self.priority = 1
	self.includeTargetRadius = true
	self.hitCues = {
		TacBattleAssetEnum.CueType.WpyySlamHit
	}
	self.damageCount = 9
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.levelAsset = {
		{
			firstStunS = 3,
			healPerTarget = 0.01,
			cdS = 15,
			finalDamageMultiplier = 3,
			maxHealTargetsPerHit = 4,
			damagePower = 0.6,
			targetArea = TacTargetArea.New(TacCircleShape.New(27.5)),
			finalKnockback = {
				speed = 25,
				maxSpeed = 50,
				brakingDeceleration = 125
			}
		}
	}
end

function TacAbility_30024:getRange(level, caster)
	return self:getLevelAsset(level).targetArea.shape.radius * caster.data.scale
end

return TacAbility_30024
