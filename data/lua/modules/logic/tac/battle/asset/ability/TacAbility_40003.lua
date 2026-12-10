-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_40003.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_40003", package.seeall)

local TacAbility_40003 = class("TacAbility_40003", TacAbilityAsset)
local TacUndeadLifeLossCalculation = class("TacUndeadLifeLossCalculation", TacExecutionCalculation)

function TacUndeadLifeLossCalculation:calculate(_, target, output)
	local attribute = TacGasAssetEnum.Attribute
	local maxHp = target.attr:getValue(attribute.MaxHp)
	local hpLoss = maxHp * 0.04
	local hp = target.attr:getValue(attribute.Hp)

	if math.abs(hp - hpLoss) <= maxHp * 1e-12 then
		hpLoss = hp
	end

	output:addNightmare(hpLoss)
end

function TacAbility_40003:ctor(...)
	TacAbility_40003.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_40003
	self.assetTags = {
		TacGasAssetEnum.Tag.UndeadMirrorAbility
	}
	self.reviveDelayS = 1.5

	local lifeLossEffect = TacEffectAsset.New()

	lifeLossEffect.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	lifeLossEffect.settleIntervalS = 0.5
	lifeLossEffect.executions = {
		TacUndeadLifeLossCalculation
	}
	lifeLossEffect.cues = {
		TacBattleAssetEnum.CueType.Resurrection
	}

	lifeLossEffect:validate()

	self.effectDefines = {
		undeadBonus = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				value = 0.02,
				attribute = TacGasAssetEnum.Attribute.GeneralDamageMultiplier,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
			}),
			TacGameplayModifierInfo.New({
				value = 0.01,
				attribute = TacGasAssetEnum.Attribute.DamageReduction,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
			})
		}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget),
		lifeLoss = lifeLossEffect
	}
end

return TacAbility_40003
