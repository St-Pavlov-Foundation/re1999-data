-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30016.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30016", package.seeall)

local TacAbility_30016 = class("TacAbility_30016", TacAbilityAsset)

function TacAbility_30016:ctor(...)
	TacAbility_30016.super.ctor(self, ...)

	self.autoActivate = true
	self.assetTags = {
		TacGasAssetEnum.Tag.ArcherSplitArrowAbility
	}
	self.levelAsset = {
		{
			splitTriggerRate = 0.25,
			trainingDamageMaxHpRate = 0.02,
			splitDamageMultiplier = 0.35,
			trainingHealMaxHpRate = 0.02,
			splitTriggerRatePerGrowth = 0.25,
			technologyGrowthLevels = {
				3,
				6,
				9
			}
		}
	}
	self.effectDefines = {
		splitHeal = TacEffectAsset.New()
	}
	self.effectDefines.splitHeal.executions = {
		TacCalculation_HealMaxHp
	}
end

function TacAbility_30016:getSplitTriggerRate(level, caster)
	local levelAsset = self:getLevelAsset(level)
	local technologyLevel = caster.world:getCamp(caster.data.campId).lineup.techLevel
	local growthCount = 0

	for _, threshold in ipairs(levelAsset.technologyGrowthLevels) do
		if threshold <= technologyLevel then
			growthCount = growthCount + 1
		end
	end

	return levelAsset.splitTriggerRate + growthCount * levelAsset.splitTriggerRatePerGrowth
end

return TacAbility_30016
