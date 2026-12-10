-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30012.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30012", package.seeall)

local TacAbility_30012 = class("TacAbility_30012", TacAbilityAsset)

function TacAbility_30012:ctor(...)
	TacAbility_30012.super.ctor(self, ...)

	self.startOnCooldown = true
	self.blueprint = TacAbilityBlueprint_30012
	self.timeline = TacTimeline_Skill1
	self.assetTags = {
		TacGasAssetEnum.Tag.EngineerCoinAbility
	}
	self.activationBlockedTags = {
		TacGasAssetEnum.Tag.Dead,
		TacGasAssetEnum.Tag.EngineerCombatFormAbility
	}
	self.levelAsset = {
		{
			coinShieldRate = 0.1,
			coinCount = 1,
			extraCoinCount = 1,
			extraCoinChance = 0.2,
			productionIntervalsByChessLevel = {
				16,
				15,
				14,
				13,
				12,
				11
			}
		}
	}

	local protection = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = 0.05,
			attribute = TacGasAssetEnum.Attribute.GeneralDamageMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		}),
		TacGameplayModifierInfo.New({
			value = 0.05,
			attribute = TacGasAssetEnum.Attribute.DamageReduction,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		})
	}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget)

	self.effectDefines = {
		protection = protection
	}
end

function TacAbility_30012:getCooldown(level, caster)
	return self:getLevelAsset(level).productionIntervalsByChessLevel[caster.data.level]
end

return TacAbility_30012
