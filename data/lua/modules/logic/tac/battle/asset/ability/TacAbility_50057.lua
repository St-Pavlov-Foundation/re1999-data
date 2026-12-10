-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50057.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50057", package.seeall)

local TacAbility_50057 = class("TacAbility_50057", TacAbilityAsset)

function TacAbility_50057:ctor(...)
	TacAbility_50057.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_50057
	self.effectDefines = {
		defense = TacAttributeEffectAsset.New({
			TacGameplayModifierInfo.New({
				value = -0.35,
				attribute = TacGasAssetEnum.Attribute.Defense,
				modifierType = TacGasAssetEnum.AttributeModifierType.Percent
			})
		}, {
			grantedTags = {
				TacGasAssetEnum.Tag.DefenseReduction
			},
			cues = {
				TacBattleAssetEnum.CueType.StatusDebuff
			}
		})
	}
end

return TacAbility_50057
