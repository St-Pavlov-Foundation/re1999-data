-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30006.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30006", package.seeall)

local TacAbility_30006 = class("TacAbility_30006", TacAbility_Active)

function TacAbility_30006:ctor(...)
	TacAbility_30006.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_30006
	self.timeline = TacTimeline_30006
	self.activationOwnedTags = {
		TacGasAssetEnum.Tag.MovementBlocked
	}
	self.levelAsset = {
		{
			trainingAttackBonus = 0.4,
			range = 100,
			landingPower = 1,
			trainingDurationS = 8,
			cdS = 3,
			landingRadius = 3,
			maxActivateCount = 1
		}
	}
	self.effectDefines = {
		teleportTraining = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.Attack,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.AttackBonus
			})
		}, TacGasAssetEnum.GameplayEffectDurationPolicy.Duration)
	}
end

return TacAbility_30006
