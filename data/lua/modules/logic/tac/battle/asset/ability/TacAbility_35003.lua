-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_35003.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_35003", package.seeall)

local TacAbility_35003 = class("TacAbility_35003", TacAbilityAsset)

function TacAbility_35003:ctor(...)
	TacAbility_35003.super.ctor(self, ...)

	self.blueprint = TacAbilityBlueprint_35003
	self.assetTags = {
		TacGasAssetEnum.Tag.EngineerCombatFormAbility
	}
	self.activationBlockedTags = {
		TacGasAssetEnum.Tag.Dead,
		TacGasAssetEnum.Tag.EngineerCombatFormAbility
	}
	self.updateIntervalS = 1
	self.levelAsset = {
		{
			combatRange = 8
		}
	}
	self.effectDefines = {
		form = TacTagEffectAsset.New({
			TacGasAssetEnum.Tag.EngineerCombatFormAbility
		})
	}
end

return TacAbility_35003
