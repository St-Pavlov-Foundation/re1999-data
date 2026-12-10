-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50041.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50041", package.seeall)

local TacAbility_50041 = class("TacAbility_50041", TacAbilityAsset)

function TacAbility_50041:ctor(...)
	TacAbility_50041.super.ctor(self, ...)

	self.autoActivate = true
	self.assetTags = {
		TacGasAssetEnum.Tag.CavalryMoveSpeedDamageAbility
	}
	self.blueprint = TacAbilityBlueprint_50041
	self.levelAsset = {
		{
			moveSpeedBonus = 0.25,
			damageBonusPerMoveSpeed = 2
		}
	}
	self.effectDefines = {
		training = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				attribute = TacGasAssetEnum.Attribute.MoveSpeed,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent,
				magnitudeType = TacGasAssetEnum.ModifierMagnitudeType.SetByCaller,
				passTag = TacGasAssetEnum.SetByCallerTag.MoveSpeedBonus
			})
		})
	}
end

function TacAbility_50041:getMoveSpeedDamage(level, caster)
	return caster.attr:getValue(TacGasAssetEnum.Attribute.MoveSpeed) * self:getLevelAsset(level).damageBonusPerMoveSpeed
end

function TacAbility_50041:onPrepareDamageSpec(effectSpec, level, caster)
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageFlatBonus, self:getMoveSpeedDamage(level, caster))
end

return TacAbility_50041
