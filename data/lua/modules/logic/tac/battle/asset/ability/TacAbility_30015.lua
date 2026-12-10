-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30015.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30015", package.seeall)

local TacAbility_30015 = class("TacAbility_30015", TacAbility_Active)

function TacAbility_30015:ctor(...)
	TacAbility_30015.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30015
	self.timeline = TacTimeline_Attack
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.piercingProjectile = {
		projectileType = TacBattleAssetEnum.ProjectileType.FbmjPiercing
	}
	self.levelAsset = {
		{
			damagePower = 2,
			range = 25,
			cdS = 3,
			pierceCount = 1,
			damageDecayFactor = 0.15,
			technologyGrowthLevels = {
				3,
				6,
				9
			}
		}
	}
end

function TacAbility_30015:getRange(level, caster)
	local attackRange = TacGasAssetEnum.Attribute.AttackRange
	local rangeBonus = caster.attr:getValue(attackRange) - caster.attr:getBaseValue(attackRange)

	return self:getLevelAsset(level).range + rangeBonus
end

function TacAbility_30015:getPierceCount(level, caster)
	local levelAsset = self:getLevelAsset(level)
	local technologyLevel = caster.world:getCamp(caster.data.campId).lineup.techLevel
	local pierceCount = levelAsset.pierceCount

	for _, threshold in ipairs(levelAsset.technologyGrowthLevels) do
		if threshold <= technologyLevel then
			pierceCount = pierceCount + 1
		end
	end

	return pierceCount
end

return TacAbility_30015
