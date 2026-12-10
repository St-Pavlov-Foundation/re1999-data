-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30004.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30004", package.seeall)

local TacAbility_30004 = class("TacAbility_30004", TacAbility_Active)

function TacAbility_30004:ctor(...)
	TacAbility_30004.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30004
	self.cooldownOnEnd = true
	self.requiresMovement = true
	self.targetSelection = {
		relation = TacGasAssetEnum.TargetRelation.Enemy,
		order = TacGasAssetEnum.TargetOrder.Nearest
	}
	self.levelAsset = {
		{
			trainingCooldownReduction = 0.35,
			range = 20,
			speedAddRatio = 0.5,
			defenseReductionRate = 0.5,
			damagePower = 5,
			preparationDuration = 2,
			knockbackBrakingDeceleration = 400,
			knockbackSpeedLimit = 100,
			cdS = 4,
			trainingKnockbackDistanceBonus = 0.2,
			knockbackSpeed = 80,
			preparationMoveRadius = 10
		}
	}
	self.effectDefines = {
		growth = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				value = 0.1,
				attribute = TacGasAssetEnum.Attribute.Mass,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent
			}),
			TacGameplayModifierInfo.New({
				value = 0.1,
				attribute = TacGasAssetEnum.Attribute.Size,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent
			}),
			TacGameplayModifierInfo.New({
				value = 0.25,
				attribute = TacGasAssetEnum.Attribute.GeneralDamageMultiplier,
				modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
			})
		}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget),
		moveSpeed = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				value = 0,
				attribute = TacGasAssetEnum.Attribute.MoveSpeed,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.MoveSpeedBonus
			})
		})
	}
end

function TacAbility_30004:getCooldown(level, caster)
	local levelAsset = self:getLevelAsset(level)
	local cdS = levelAsset.cdS

	if caster.tag:hasTag(TacGasAssetEnum.Tag.CavalryChargeTraining) then
		cdS = cdS * (1 - levelAsset.trainingCooldownReduction)
	end

	return cdS
end

return TacAbility_30004
