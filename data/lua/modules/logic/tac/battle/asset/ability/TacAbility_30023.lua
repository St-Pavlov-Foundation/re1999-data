-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30023.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30023", package.seeall)

local TacAbility_30023 = class("TacAbility_30023", TacAbility_BasicAttack)

function TacAbility_30023:ctor(...)
	TacAbility_30023.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_MeleeBasicAttack
	self.timeline = TacTimeline_30023
	self.levelAsset = {
		{
			damagePower = 0.6,
			hitKnockback = {
				speed = 16.1,
				maxSpeed = 32.2,
				brakingDeceleration = 125,
				requiredTag = TacGasAssetEnum.Tag.HeroBasicKnockback
			}
		}
	}
end

function TacAbility_30023:getRange(level, caster)
	local range = TacAbility_30023.super.getRange(self, level, caster)

	if caster.tag:hasTag(TacGasAssetEnum.Tag.MovementBlocked) or caster.impulse:isApplyingImpulse() then
		return range
	end

	local slamSpec = caster.abilitySystem:getAbilitySpec(30024)

	if slamSpec and not slamSpec:isOnCooldown() and not slamSpec:isActivationBlocked(caster) then
		return math.min(range, slamSpec.abilityDefine:getRange(slamSpec.level, caster))
	end

	return range
end

return TacAbility_30023
