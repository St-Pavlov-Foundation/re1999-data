-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_35002.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_35002", package.seeall)

local TacAbility_35002 = class("TacAbility_35002", TacAbilityAsset)

function TacAbility_35002:ctor(...)
	TacAbility_35002.super.ctor(self, ...)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_35002
	self.assetTags = {
		TacGasAssetEnum.Tag.EngineerNormalFormAbility
	}
	self.activationBlockedTags = {
		TacGasAssetEnum.Tag.Dead,
		TacGasAssetEnum.Tag.EngineerNormalForm
	}
	self.effectDefines = {
		form = TacTagEffectAsset.New({
			TacGasAssetEnum.Tag.EngineerNormalForm,
			TacGasAssetEnum.Tag.CombatAIBlocked,
			TacGasAssetEnum.Tag.MovementBlocked
		}, {
			TacBattleAssetEnum.CueType.ChargingUp
		})
	}
end

return TacAbility_35002
