-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30022.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30022", package.seeall)

local TacAbility_30022 = class("TacAbility_30022", TacAbility_Active)

function TacAbility_30022:ctor(...)
	TacAbility_30022.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30022
	self.timeline = TacTimeline_Attack
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.awakeTargetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest,
		excludedTag = TacGasAssetEnum.Tag.Nightmare
	}
	self.nightmareProjectile = {
		projectileType = TacBattleAssetEnum.ProjectileType.JhmjPiercing
	}
	self.levelAsset = {
		{
			range = 35,
			effectDurationS = 5,
			attackReductionRate = 0.4,
			rootDurationS = 3,
			cdS = 5,
			healingReductionRate = 0.75
		}
	}
end

function TacAbility_30022:findTarget(caster, range)
	if caster.tag:hasTag(TacGasAssetEnum.Tag.WarlockNightmareRoot) then
		local target = caster.world.targetQuery:findBest(caster, self.awakeTargetSelection, range, self.includeTargetRadius)

		if target then
			return target
		end
	end

	return TacAbility_30022.super.findTarget(self, caster, range)
end

return TacAbility_30022
