-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30007.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30007", package.seeall)

local TacAbility_30007 = class("TacAbility_30007", TacAbilityAsset)

function TacAbility_30007:ctor()
	TacAbility_30007.super.ctor(self)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_30007
	self.levelAsset = {
		{
			lifeStealRate = 0.4,
			deathProtectionTime = 3
		}
	}
end

function TacAbility_30007:onCreateEffectSpecs(level, caster)
	local levelAsset = self:getLevelAsset(level)
	local lifeStealSpec = caster.effect:createEffectSpec(41000, self)

	lifeStealSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.LifeStealRate, levelAsset.lifeStealRate)

	local deathProtectionReadySpec = caster.effect:createEffectSpec(41001, self)

	deathProtectionReadySpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DeathProtectionDuration, levelAsset.deathProtectionTime)

	return {
		lifeStealSpec,
		deathProtectionReadySpec
	}
end

return TacAbility_30007
